import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../domain/models/game.dart';

class SaveFromNewerVersionError extends UnsupportedError {
  SaveFromNewerVersionError() : super('Save schema is newer than supported.');
}

class StorageWorker {
  static const schemaVersion = 5;

  static String _encode(GameSave save) {
    // toJson synchronizes the active slot and would replace an invalid ID.
    _validateActiveSlot(save.activeCampusSlot);
    final payload = save.toJson();
    _validateSlotStructure(payload);
    return jsonEncode({'schemaVersion': schemaVersion, 'payload': payload});
  }

  static Future<Uint8List> exportBackup(GameSave save) =>
      Isolate.run(() => utf8.encode(_encode(save)), debugName: 'Export save');

  static Future<GameSave> readBackup(Uint8List bytes) => Isolate.run(() {
        return _decode(utf8.decode(bytes), importing: true);
      }, debugName: 'Import save');

  static Future<GameSave> load(String path) => Isolate.run(() {
        final file = File(path);
        final backup = File('$path.bak');
        if (!file.existsSync() && !backup.existsSync()) return GameSave();
        Object? error;
        for (final candidate in [file, backup]) {
          if (!candidate.existsSync()) continue;
          try {
            return _decode(candidate.readAsStringSync());
          } on UnsupportedError {
            rethrow;
          } catch (e) {
            error = e;
          }
        }
        if (error == null) return GameSave();
        throw FormatException('Could not decode a local save: $error');
      }, debugName: 'Storage read');

  static final Map<String, Future<void>> _writeQueues = {};
  static int _writeNonce = 0;

  static Future<void> write(String path, GameSave save) {
    final previous = _writeQueues[path] ?? Future<void>.value();
    final nonce = ++_writeNonce;
    late final Future<void> current;
    current = previous
        .catchError((Object _) {})
        .then((_) => _writeSnapshot(path, save, nonce))
        .whenComplete(() {
      if (identical(_writeQueues[path], current)) {
        _writeQueues.remove(path);
      }
    });
    _writeQueues[path] = current;
    return current;
  }

  static Future<void> _writeSnapshot(String path, GameSave save, int nonce) =>
      Isolate.run(() async {
        final file = File(path);
        final backup = File('$path.bak');
        final temporary = File(
          '$path.${DateTime.now().microsecondsSinceEpoch}.$nonce.tmp',
        );
        final snapshot = _encode(save);
        await file.parent.create(recursive: true);
        try {
          await temporary.writeAsString(snapshot, flush: true);
          var validPrimary = false;
          if (await file.exists()) {
            try {
              // Decode separately so invalid UTF-8 is treated as corrupt save data.
              final raw = utf8.decode(await file.readAsBytes());
              _decode(raw);
              validPrimary = true;
            } on FormatException {
              // Keep the last readable backup when the primary is corrupt.
            }
          }
          // A future backup may be the only recoverable save. Never rotate
          // over it or hide it behind a fresh save after a failed load.
          final newerBackup = await _isNewerBackup(backup);
          if (!validPrimary && newerBackup) throw SaveFromNewerVersionError();
          if (validPrimary && !newerBackup) await file.rename(backup.path);
          await temporary.rename(file.path);
        } catch (_) {
          if (await temporary.exists()) {
            try {
              await temporary.delete();
            } catch (_) {}
          }
          rethrow;
        }
      }, debugName: 'Storage write');

  static Future<bool> _isNewerBackup(File backup) async {
    if (!await backup.exists()) return false;
    try {
      final data = jsonDecode(utf8.decode(await backup.readAsBytes()));
      return data is Json && _isNewerVersion(data['schemaVersion']);
    } on FormatException {
      return false;
    }
  }

  static bool _isNewerVersion(Object? version) =>
      version is int && version > schemaVersion;

  static GameSave _decode(String raw, {bool importing = false}) {
    try {
      final data = jsonDecode(raw) as Json;
      final version = data['schemaVersion'];
      if (_isNewerVersion(version)) {
        throw SaveFromNewerVersionError();
      }
      if (version != schemaVersion) {
        throw const FormatException('Unsupported save schema.');
      }
      final payload = data['payload'] as Json;
      _validateSlotStructure(payload);
      if (importing) {
        if (payload['appearance'] is Json) {
          // Imported files may contain private paths from another installation.
          (payload['appearance'] as Json).remove('customPortrait');
        }
        void stripRunPortraits(Object? run) {
          if (run is Json) run.remove('contactPortraits');
        }

        stripRunPortraits(payload['campus']);
        if (payload['campusSlots'] case final Json slots) {
          for (final run in slots.values) {
            stripRunPortraits(run);
          }
        }
        stripRunPortraits(payload['campusDemo']);
      }
      return GameSave.fromJson(payload);
    } on TypeError {
      throw const FormatException('Invalid save contents.');
    } on ArgumentError catch (error) {
      throw FormatException(
          'Invalid save value: ${error.message ?? error.name}');
    } on StateError catch (error) {
      throw FormatException('Invalid save state: ${error.message}');
    }
  }

  static void _validateActiveSlot(Object? id) {
    if (!GameSave.isValidCampusSlotId(id)) {
      throw const FormatException('Invalid active save slot.');
    }
  }

  static void _validateSlotStructure(Json payload) {
    final activeSlot = payload['activeCampusSlot'];
    _validateActiveSlot(activeSlot);
    final rawSlots = payload['campusSlots'];
    if (rawSlots != null && rawSlots is! Json) {
      throw const FormatException('Invalid save slots.');
    }
    final slots = rawSlots as Json? ?? const {};
    for (final entry in slots.entries) {
      if (!GameSave.isValidCampusSlotId(entry.key) || entry.value is! Json) {
        throw const FormatException('Invalid save slot.');
      }
    }
    final campus = payload['campus'];
    if ((campus != null && campus is! Json) ||
        (!payload.containsKey('campus') && !slots.containsKey(activeSlot))) {
      throw const FormatException('Invalid active campus run.');
    }
    final names = payload['campusSlotNames'];
    if (names != null &&
        (names is! Json ||
            !names.keys.every(GameSave.isValidCampusSlotId) ||
            !names.values.every((value) => value is String))) {
      throw const FormatException('Invalid save slot names.');
    }
    final order = payload['campusSlotOrder'];
    if (order != null &&
        (order is! List || !order.every(GameSave.isValidCampusSlotId))) {
      throw const FormatException('Invalid save slot order.');
    }
  }
}
