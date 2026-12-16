import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

class _Files implements SaveRepository {
  _Files(this.path);
  final String path;

  @override
  Future<GameSave> load() => StorageWorker.load(path);

  @override
  Future<void> save(GameSave state) => StorageWorker.write(path, state);
}

class _PausedWrite extends InMemorySaveRepository {
  final started = Completer<GameSave>();
  final release = Completer<void>();

  @override
  Future<void> save(GameSave state) async {
    if (!started.isCompleted) {
      started.complete(state);
      await release.future;
    }
    await super.save(state);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('local save recovery', () {
    late Directory folder;
    late File primary;
    late File backup;
    late _Files repository;
    final newer = jsonEncode({
      'schemaVersion': StorageWorker.schemaVersion + 1,
      'payload': {'unknown': true}
    });

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('campus-runtime-');
      primary = File('${folder.path}/save.json');
      backup = File('${primary.path}.bak');
      repository = _Files(primary.path);
    });
    tearDown(() async {
      for (final file in folder.listSync()) {
        await file.delete();
      }
      await folder.delete();
    });

    for (final source in ['primary', 'missing primary', 'corrupt primary']) {
      test('protects newer save with $source', () async {
        if (source == 'primary') {
          await primary.writeAsString(newer);
          await backup
              .writeAsBytes(await StorageWorker.exportBackup(GameSave()));
        } else {
          if (source == 'corrupt primary') await primary.writeAsString('{');
          await backup.writeAsString(newer);
        }
        final previous =
            await primary.exists() ? await primary.readAsBytes() : null;
        final previousBackup = await backup.readAsBytes();
        final controller = GameController(repository: repository);
        addTearDown(controller.dispose);
        await controller.boot();
        expect(controller.loadError, GameLoadFailure.newerSave);
        expect(controller.canStartFreshSave, isFalse);
        expect(await controller.startFreshSave(), isFalse);
        expect(controller.canRestoreBackup, isFalse);
        await expectLater(repository.save(GameSave()),
            throwsA(isA<SaveFromNewerVersionError>()));
        expect(await primary.exists() ? await primary.readAsBytes() : null,
            previous);
        expect(await backup.readAsBytes(), previousBackup);
        expect(folder.listSync().where((file) => file.path.endsWith('.tmp')),
            isEmpty);
      });
    }

    test('a usable primary can advance without rotating over a newer backup',
        () async {
      await repository.save(GameSave()..language = 'zh');
      await backup.writeAsString(newer);
      await repository.save(GameSave()..language = 'en');
      expect((await repository.load()).language, 'en');
      expect(await backup.readAsString(), newer);
    });

    test('corrupt files still allow an explicit fresh start', () async {
      await primary.writeAsBytes([255]);
      await backup.writeAsString('{');
      final controller = GameController(repository: repository);
      addTearDown(controller.dispose);
      await controller.boot();
      expect(controller.loadError, GameLoadFailure.unreadableData);
      expect(controller.canStartFreshSave, isTrue);
      expect(await controller.startFreshSave(), isTrue);
      expect(controller.storageCalls, 1);
      expect(controller.loadError, isNull);
      expect((await repository.load()).toJson(), controller.save!.toJson());
    });
  });

  for (final fail in [true, false]) {
    test(
        'clock remains observable through a ${fail ? "failed" : "successful"} write',
        () async {
      final repository = _PausedWrite();
      final original = GameSave()..campus = CampusRun.fresh(306);
      final controller = GameController(repository: repository)
        ..catalog = GameCatalog('{"courses":[]}', '[]')
        ..save = original
        ..playVisible = true;
      addTearDown(controller.dispose);
      final readings = <int>[];
      controller.clock
          .addListener(() => readings.add(controller.campusPlaySeconds));
      controller.handleClockTick(1);
      final pending =
          controller.dispatch(GameAction.language, {'language': 'zh'});
      controller.handleClockTick(2);
      final next =
          await repository.started.future.timeout(const Duration(seconds: 5));
      expect(next.campus!.roguelikeCounters['playSeconds'], 2);
      expect(controller.save, same(original));
      expect(controller.campusPlaySeconds, 2);
      expect(controller.schedulerCalls, 1);
      expect(controller.storageCalls, 0);
      controller.handleClockTick(3);
      expect(readings, [1, 2, 2]);
      expect(await controller.dispatch(GameAction.aiNotice), isFalse);
      if (fail) {
        repository.release.completeError(StateError('write failed'));
      } else {
        repository.release.complete();
      }
      expect(await pending, !fail);
      expect(controller.save, same(fail ? original : next));
      expect(controller.campusPlaySeconds, 2);
      expect(controller.storageCalls, fail ? 0 : 1);
      if (fail) {
        expect(controller.storageMs, 0);
        expect(
            await controller.dispatch(GameAction.language, {'language': 'zh'}),
            isTrue);
      }
      expect((await repository.load()).campus!.roguelikeCounters['playSeconds'],
          2);
      final metrics = (
        controller.schedulerCalls,
        controller.schedulerMs,
        controller.storageCalls,
        controller.storageMs
      );
      final run = controller.save!.campus!;
      final draft = CampusRun.fromJson(run.toJson());
      draft.roguelikeCounters['playSeconds'] = 1;
      final rejected =
          controller.dispatchCampusSettlement('invalid_task', run, draft, null);
      controller.handleClockTick(4);
      expect(await rejected, isNull);
      expect(draft.roguelikeCounters['playSeconds'], 1);
      expect(controller.campusPlaySeconds, 3);
      expect((
        controller.schedulerCalls,
        controller.schedulerMs,
        controller.storageCalls,
        controller.storageMs
      ), metrics);
      controller.foreground = false;
      controller.handleClockTick(5);
      expect(readings, [1, 2, 2, 3, 3]);
    });
  }
}
