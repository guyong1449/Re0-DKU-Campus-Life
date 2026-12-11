import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../domain/models/game.dart';
import '../domain/models/campus_run.dart';
import '../domain/events/event_registry.dart';

class SaveFromNewerVersionError extends UnsupportedError {
  SaveFromNewerVersionError() : super('Save schema is newer than supported.');
}

class StorageWorker {
  static const schemaVersion = 5;
  static const _legacyCampusVersions = {2, 3};
  static const _legacyPlanningPhases = {
    'enroll', 'message', 'receipt', 'sessionEnd', 'track', 'summer',
  };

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
        try {
          final save = _decode(utf8.decode(bytes), importing: true);
          _scheduleMissingEvents(save);
          return save;
        } on TypeError {
          throw const FormatException('Invalid save contents.');
        } on ArgumentError {
          throw const FormatException('Invalid save values.');
        }
      }, debugName: 'Import save');

  static void _scheduleMissingEvents(GameSave save) {
    for (final run in {
      ...save.campusSlots.values,
      if (save.campus case final active?) active,
    }) {
      if (!run.demo &&
          run.enrolledCourseIds.isNotEmpty &&
          run.phase != CampusPhase.finale &&
          run.roguelikeCounters['campaignComplete'] != 1) {
        ensureWeeklyExtraEventsScheduled(run);
      }
    }
  }

  static Future<GameSave> load(String path) => Isolate.run(() {
        final file = File(path);
        final backup = File('$path.bak');
        if (!file.existsSync() && !backup.existsSync()) return GameSave();
        Object? error;
        for (final candidate in [file, backup]) {
          if (!candidate.existsSync()) continue;
          try {
            final save = _decode(candidate.readAsStringSync());
            _scheduleMissingEvents(save);
            return save;
          } on UnsupportedError {
            rethrow;
          } catch (e) {
            error = e;
          }
        }
        if (error == null) return GameSave();
        throw FormatException('Could not decode a local save: $error');
      }, debugName: 'Storage read');

  static Future<void> write(String path, GameSave save) =>
      Isolate.run(() async {
        final file = File(path);
        final backup = File('$path.bak');
        final temporary = File('$path.tmp');
        final snapshot = _encode(save);
        await file.parent.create(recursive: true);
        await temporary.writeAsString(snapshot, flush: true);
        if (await file.exists()) {
          try {
            // Decode separately so invalid UTF-8 is treated as corrupt save data.
            final raw = utf8.decode(await file.readAsBytes());
            _decode(raw);
            // The validated primary is already durable. Rotate it instead of
            // rewriting it; if promotion is interrupted, load can use .bak.
            await file.rename(backup.path);
          } on FormatException {
            // Keep the last readable backup when the primary snapshot is corrupt.
          } on TypeError {
            // An incomplete snapshot is not a usable backup.
          } on ArgumentError {
            // Invalid data identifiers can make the primary snapshot unreadable.
          }
        }
        await temporary.rename(file.path);
      }, debugName: 'Storage write');

  static GameSave _decode(String raw, {bool importing = false}) {
    final data = jsonDecode(raw) as Json;
    final version = data['schemaVersion'];
    if (version is int && version > schemaVersion) {
      throw SaveFromNewerVersionError();
    }
    final legacyCampus = _legacyCampusVersions.contains(version);
    if (!legacyCampus && version != schemaVersion) {
      throw const FormatException('Unsupported save schema.');
    }
    final payload = data['payload'] as Json;
    if (legacyCampus &&
        (!payload.containsKey('memory') || !payload.containsKey('run'))) {
      throw const FormatException('Invalid legacy campus save.');
    }
    // These versions wrap the same campus snapshots in the older game model.
    // GameSave and CampusRun decode those fields and fill newer defaults.
    if (legacyCampus) {
      _migrateLegacyCampusPayload(payload);
    }
    _validateSlotStructure(payload);
    if (importing) {
      // Imported files may contain private paths from another installation.
      if (payload['appearance'] case final Json appearance) {
        appearance.remove('customPortrait');
      }
    }
    return GameSave.fromJson(payload);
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
        (names is! Json || !names.keys.every(GameSave.isValidCampusSlotId))) {
      throw const FormatException('Invalid save slot names.');
    }
    final order = payload['campusSlotOrder'];
    if (order != null &&
        (order is! List || !order.every(GameSave.isValidCampusSlotId))) {
      throw const FormatException('Invalid save slot order.');
    }
  }

  static void _migrateLegacyCampusPayload(Json payload) {
    payload.putIfAbsent('activeCampusSlot', () => GameSave.campusSlotIds.first);
    final slots = payload['campusSlots'];
    for (final raw in [
      payload['campus'],
      payload['campusDemo'],
      if (slots is Map) ...slots.values,
    ]) {
      if (raw is! Json) continue;
      if (_legacyPlanningPhases.contains(raw['phase'])) {
        raw['phase'] = CampusPhase.plan.name;
      }
      if (raw['crushTargets'] case final Json targets when !raw.containsKey('crushIds')) {
        raw['crushIds'] = targets.keys.toList();
        raw['socialNetwork'] = {
          if (raw['socialNetwork'] case final Json network) ...network,
          ...targets,
        };
      }
    }
  }
}
