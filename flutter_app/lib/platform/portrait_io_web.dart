import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

abstract final class Platform {
  static const pathSeparator = '/';
  static const isAndroid = false;
  static const isWindows = false;
  static const environment = <String, String>{};
}

class FileSystemException implements Exception {
  const FileSystemException(this.message, [this.path]);
  final String message;
  final String? path;

  @override
  String toString() => 'FileSystemException: $message ($path)';
}

const _root = '/portraits';
const _temp = '$_root/tmp';
const _store = 'files';
// Only keys are resident. A trailing slash denotes a directory marker.
final _keys = {'$_root/', '$_temp/'};
// Selected images and downloaded packs must not survive a cancelled session.
final _scratch = <String, web.Blob>{};
bool _temporary(String path) => path.startsWith('$_temp/');
Future<web.IDBDatabase>? _pending;

Future<void> initializePortraitStorage() async {
  await _database();
}

Future<web.IDBDatabase> _database() =>
    _pending ??= _open().onError((error, stack) {
      _pending = null;
      Error.throwWithStackTrace(error!, stack);
    });

Future<web.IDBDatabase> _open() async {
  final ready = Completer<web.IDBDatabase>();
  final request = web.window.indexedDB.open('re0-dku-portraits', 1);
  request.onupgradeneeded = ((web.Event _) {
    (request.result as web.IDBDatabase).createObjectStore(_store);
  }).toJS;
  request.onsuccess = ((web.Event _) {
    ready.complete(request.result as web.IDBDatabase);
  }).toJS;
  request.onerror = ((web.Event _) {
    ready.completeError(
        FileSystemException('Cannot open portraits: ${request.error}'));
  }).toJS;
  final db = await ready.future;
  db.onversionchange = ((web.Event _) {
    db.close();
    _pending = null;
  }).toJS;
  db.onclose = ((web.Event _) {
    _pending = null;
  }).toJS;
  try {
    final keys =
        await _transaction(db, 'readonly', (store) => store.getAllKeys());
    _keys
      ..removeWhere((key) => !_temporary(key))
      ..addAll(['$_root/', '$_temp/'])
      ..addAll((keys as JSArray<JSString>).toDart.map((key) => key.toDart));
    return db;
  } catch (_) {
    db.close();
    rethrow;
  }
}

// IndexedDB can abort after a request succeeds (e.g. quota exceeded).
// Only expose changes to existsSync() once the transaction commits.
Future<JSAny?> _transaction(
  web.IDBDatabase db,
  String mode,
  web.IDBRequest Function(web.IDBObjectStore) start, {
  void Function(web.IDBObjectStore, JSAny?)? then,
}) {
  final tx = db.transaction(_store.toJS, mode);
  final store = tx.objectStore(_store);
  final done = Completer<JSAny?>();
  final request = start(store);
  if (then != null) {
    request.onsuccess = ((web.Event _) {
      try {
        then(store, request.result);
      } catch (e, stack) {
        done.completeError(e, stack);
        tx.abort();
      }
    }).toJS;
  }
  tx.oncomplete = ((web.Event _) {
    done.complete(request.result);
  }).toJS;
  tx.onabort = ((web.Event _) {
    if (!done.isCompleted) {
      done.completeError(
          FileSystemException('Portrait storage failed: ${tx.error}'));
    }
  }).toJS;
  return done.future;
}

void _checkPath(String path) {
  if (!path.startsWith('$_root/') ||
      path.contains('\\') ||
      path.contains('\x00') ||
      path
          .substring(1)
          .split('/')
          .any((s) => s.isEmpty || s == '.' || s == '..')) {
    throw FileSystemException('Invalid portrait path', path);
  }
}

void _checkTarget(String path) {
  _checkPath(path);
  if (!_keys.contains(path.substring(0, path.lastIndexOf('/') + 1)) ||
      _keys.contains('$path/')) {
    throw FileSystemException('Invalid file destination', path);
  }
}

class Directory {
  const Directory(this.path);
  final String path;
  static const systemTemp = Directory(_temp);

  bool existsSync() => _keys.contains('$path/');
  Future<bool> exists() async {
    await initializePortraitStorage();
    return existsSync();
  }

  Future<Directory> create({bool recursive = false}) async {
    final db = await _database();
    if (existsSync()) return this;
    _checkPath(path);
    final missing = <String>[];
    var current = path;
    while (!_keys.contains('$current/')) {
      if (_keys.contains(current) || (!recursive && missing.isNotEmpty)) {
        throw FileSystemException('Cannot create directory', path);
      }
      missing.add('$current/');
      current = current.substring(0, current.lastIndexOf('/'));
    }
    if (!_temporary(path)) {
      await _transaction(db, 'readwrite', (store) {
        late web.IDBRequest last;
        for (final key in missing) {
          last = store.put(true.toJS, key.toJS);
        }
        return last;
      });
    }
    _keys.addAll(missing);
    return this;
  }

  Future<Directory> createTemp([String prefix = '']) async {
    final random = Random.secure();
    final suffix =
        List.generate(4, (_) => random.nextInt(1 << 30).toRadixString(36))
            .join();
    return Directory('$path/$prefix$suffix').create();
  }

  Future<Directory> delete({bool recursive = false}) async {
    final db = await _database();
    _checkPath(path);
    if (path == _temp || !existsSync()) {
      throw FileSystemException('Cannot delete directory', path);
    }
    final prefix = '$path/';
    final keys = _keys.where((k) => k.startsWith(prefix)).toList();
    if (!recursive && keys.length > 1) {
      throw FileSystemException('Directory not empty', path);
    }
    if (_temporary(path)) {
      for (final key in keys) {
        _scratch.remove(key);
      }
    } else {
      await _transaction(db, 'readwrite', (store) {
        late web.IDBRequest last;
        for (final key in keys) {
          last = store.delete(key.toJS);
        }
        return last;
      });
    }
    _keys.removeAll(keys);
    return this;
  }
}

class File {
  const File(this.path);
  final String path;
  Uri get uri => Uri.file(path, windows: false);

  bool existsSync() => !path.endsWith('/') && _keys.contains(path);
  Future<bool> exists() async {
    await initializePortraitStorage();
    return existsSync();
  }

  web.Blob _require(JSAny? value) {
    if (value == null) throw FileSystemException('File not found', path);
    return value as web.Blob;
  }

  Future<web.Blob> _blob() async {
    _checkPath(path);
    if (_temporary(path)) return _require(_scratch[path]);
    return _require(await _transaction(
        await _database(), 'readonly', (store) => store.get(path.toJS)));
  }

  Future<int> length() async => (await _blob()).size;
  Future<Uint8List> readAsBytes() async => _bytes(await _blob());
  Future<String> readAsString() async => utf8.decode(await readAsBytes());

  Stream<List<int>> openRead() async* {
    final blob = await _blob();
    const chunk = 256 * 1024;
    for (var offset = 0; offset < blob.size; offset += chunk) {
      yield await _bytes(blob.slice(offset, min(offset + chunk, blob.size)));
    }
  }

  Future<RandomAccessFile> open() async => RandomAccessFile._(await _blob());

  Future<File> writeAsBytes(List<int> bytes, {bool flush = false}) async {
    final db = await _database();
    _checkTarget(path);
    final buffer = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final blob = web.Blob([buffer.toJS].toJS);
    await _put(db, blob);
    return this;
  }

  Future<void> _put(web.IDBDatabase db, web.Blob blob) async {
    if (_temporary(path)) {
      _scratch[path] = blob;
    } else {
      await _transaction(
          db, 'readwrite', (store) => store.put(blob, path.toJS));
    }
    _keys.add(path);
  }

  Future<File> writeAsString(String text, {bool flush = false}) =>
      writeAsBytes(utf8.encode(text), flush: flush);

  Future<File> copy(String target) => _transfer(target, move: false);
  Future<File> rename(String target) => _transfer(target, move: true);

  Future<File> _transfer(String target, {required bool move}) async {
    final db = await _database();
    _checkPath(path);
    _checkTarget(target);
    if (_temporary(path) || _temporary(target)) {
      final dest = File(target);
      await dest._put(db, await _blob());
      if (move && path != target) await delete();
      return dest;
    }
    await _transaction(db, 'readwrite', (store) => store.get(path.toJS),
        then: (store, data) {
      store.put(_require(data), target.toJS);
      if (move && path != target) store.delete(path.toJS);
    });
    if (move) _keys.remove(path);
    _keys.add(target);
    return File(target);
  }

  Future<File> delete() async {
    final db = await _database();
    _checkPath(path);
    if (!existsSync()) throw FileSystemException('File not found', path);
    if (_temporary(path)) {
      _scratch.remove(path);
    } else {
      await _transaction(db, 'readwrite', (store) => store.delete(path.toJS));
    }
    _keys.remove(path);
    return this;
  }
}

Future<Uint8List> _bytes(web.Blob blob) async =>
    (await blob.arrayBuffer().toDart).toDart.asUint8List();

class RandomAccessFile {
  RandomAccessFile._(this._data);
  web.Blob? _data;
  int _offset = 0;
  web.Blob get _blob =>
      _data ?? (throw const FileSystemException('File closed'));

  Future<int> length() async => _blob.size;
  Future<Uint8List> read(int count) async {
    if (count < 0) throw ArgumentError.value(count);
    final end = min(_offset + count, _blob.size);
    final bytes = await _bytes(_blob.slice(_offset, end));
    _offset = end;
    return bytes;
  }

  Future<void> close() async {
    _data = null;
  }
}
