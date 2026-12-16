import 'dart:convert';
import 'dart:typed_data';

import '../domain/models/game.dart';
import 'storage_native.dart' if (dart.library.js_interop) 'storage_web.dart'
    as backend;

class SaveFromNewerVersionError extends UnsupportedError {
  SaveFromNewerVersionError() : super('Save schema is newer than supported.');
}

class StorageWorker {
  static const schemaVersion = 5;

  static String encodeSnapshot(GameSave save) {
    // toJson synchronizes the active slot and would replace an invalid ID.
    _validateActiveSlot(save.activeCampusSlot);
    final payload = save.toJson();
    _validateSlotStructure(payload);
    return jsonEncode({'schemaVersion': schemaVersion, 'payload': payload});
  }

  static Future<Uint8List> exportBackup(GameSave save) =>
      backend.run(() => utf8.encode(encodeSnapshot(save)), debugName: 'Export save');

  static Future<GameSave> readBackup(Uint8List bytes) => backend.run(() {
        return _decode(utf8.decode(bytes), importing: true);
      }, debugName: 'Import save');

  static Future<GameSave> load(String path) => backend.run(
      () => backend.read(path, (candidates) {
            var found = false;
            for (final raw in candidates) {
              if (raw == null) continue;
              found = true;
              try {
                return _decode(raw);
              } on FormatException {
                // Try the backup only for corrupt data. A newer schema must surface.
              }
            }
            if (!found) return GameSave();
            throw const FormatException('Could not decode a local save.');
          }),
      debugName: 'Storage read');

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
      backend.run(
          () => backend.write(path, encodeSnapshot(save), nonce, _shouldRotate),
          debugName: 'Storage write');

  // Never rotate over a newer backup, or hide it behind a fresh save
  // when the primary cannot be recovered.
  static bool _shouldRotate(String? primary, String? backup) {
    var validPrimary = false;
    if (primary != null) {
      try {
        _decode(primary);
        validPrimary = true;
      } on FormatException {
        // Keep the last readable backup.
      }
    }
    if (backup != null) {
      try {
        final data = jsonDecode(backup);
        if (data is Json && _isNewerVersion(data['schemaVersion'])) {
          if (!validPrimary) throw SaveFromNewerVersionError();
          return false;
        }
      } on FormatException {
        // A corrupt backup may be replaced by a valid primary.
      }
    }
    return validPrimary;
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
