import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<T> run<T>(FutureOr<T> Function() task, {required String debugName}) =>
    Future.sync(task);

const _store = 'saves';

Future<web.IDBDatabase> _open() {
  final result = Completer<web.IDBDatabase>();
  final request = web.window.indexedDB.open('re0-dku', 1);
  request.onupgradeneeded = ((web.Event _) {
    (request.result as web.IDBDatabase).createObjectStore(_store);
  }).toJS;
  request.onsuccess = ((web.Event _) {
    result.complete(request.result as web.IDBDatabase);
  }).toJS;
  request.onerror = ((web.Event _) {
    result
        .completeError(StateError('Cannot open game saves: ${request.error}'));
  }).toJS;
  return result.future;
}

// Perform validation and rotation inside the same transaction, even when
// another tab saves concurrently. Resolve only after the commit succeeds.
Future<T> _transaction<T>(String path, String mode,
    T Function(web.IDBObjectStore, String?, String?) action) async {
  final db = await _open();
  try {
    final tx = db.transaction(_store.toJS, mode);
    final store = tx.objectStore(_store);
    final primary = store.get(path.toJS);
    final backup = store.get('$path.bak'.toJS);
    final done = Completer<T>();
    late T value;
    tx.oncomplete = ((web.Event _) {
      done.complete(value);
    }).toJS;
    tx.onabort = ((web.Event _) {
      if (!done.isCompleted) {
        done.completeError(StateError('Save transaction failed: ${tx.error}'));
      }
    }).toJS;
    // Requests execute in order. Queue writes synchronously in this callback
    // while IndexedDB still considers the transaction active.
    backup.onsuccess = ((web.Event _) {
      try {
        value = action(store, (primary.result as JSString?)?.toDart,
            (backup.result as JSString?)?.toDart);
      } catch (error, stack) {
        done.completeError(error, stack);
        tx.abort();
      }
    }).toJS;
    return await done.future;
  } finally {
    db.close();
  }
}

Future<T> read<T>(String path, T Function(Iterable<String?>) decode) =>
    _transaction(
        path, 'readonly', (_, primary, backup) => decode([primary, backup]));

/// Never replace a save or its recovery copy when two tabs first open together.
Future<bool> createIfAbsent(String path, String snapshot) =>
    _transaction(path, 'readwrite', (store, primary, backup) {
      if (primary != null || backup != null) return false;
      store.add(snapshot.toJS, path.toJS);
      return true;
    });

Future<void> write(String path, String snapshot, int nonce,
        bool Function(String?, String?) shouldRotate) =>
    _transaction<void>(path, 'readwrite', (store, primary, backup) {
      if (shouldRotate(primary, backup)) {
        store.put(primary!.toJS, '$path.bak'.toJS);
      }
      store.put(snapshot.toJS, path.toJS);
    });
