import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import '../domain/models/game.dart';
import '../domain/models/campus_run.dart';
import '../domain/events/event_registry.dart';

class SaveFromNewerVersionError extends UnsupportedError {
  SaveFromNewerVersionError() : super('Save schema is newer than supported.');
}

class _ObsoleteSave implements Exception {
  const _ObsoleteSave();
}

class StorageWorker {
  static const schemaVersion = 5;

  static Future<GameSave> load(String path) => Isolate.run(() {
        final file = File(path);
        final backup = File('$path.bak');
        if (!file.existsSync() && !backup.existsSync()) return GameSave();
        Object? error;
        for (final candidate in [file, backup]) {
          if (!candidate.existsSync()) continue;
          try {
            final save = _decode(candidate.readAsStringSync());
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
            return save;
          } on _ObsoleteSave {
            continue;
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
        await file.parent.create(recursive: true);
        await temporary.writeAsString(
            jsonEncode({
              'schemaVersion': schemaVersion,
              'payload': save.toJson(),
            }),
            flush: true);
        if (await file.exists()) {
          try {
            // Decode separately so invalid UTF-8 is treated as corrupt save data.
            final raw = utf8.decode(await file.readAsBytes());
            _decode(raw);
            // The validated primary is already durable. Rotate it instead of
            // rewriting it; if promotion is interrupted, load can use .bak.
            await file.rename(backup.path);
          } on _ObsoleteSave {
            // Never keep an obsolete snapshot as a usable backup.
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

  static GameSave _decode(String raw) {
    final data = jsonDecode(raw) as Json;
    final version = data['schemaVersion'];
    if (version is int && version > schemaVersion) {
      throw SaveFromNewerVersionError();
    }
    if (version == null || (version is int && version < schemaVersion)) {
      // FALLBACK_POLICY[legacy-save]: Pre-v5 saves start from a clean slot.
      throw const _ObsoleteSave();
    }
    if (version != schemaVersion) {
      throw const FormatException('Invalid save schema.');
    }
    final payload = data['payload'] as Json;
    if (!payload.containsKey('activeCampusSlot') || !payload.containsKey('campus')) {
      throw const FormatException('Save payload is missing required fields.');
    }
    return GameSave.fromJson(payload);
  }
}
