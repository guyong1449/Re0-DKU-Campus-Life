import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('save as new slot rejects occupied targets and can copy to empty slots',
      () async {
    final catalog = GameCatalog('{"courses":[]}', '[]');
    final active = CampusRun.fresh(306)
      ..studentName = 'First'
      ..totalWeekPlayed = 3;
    final other = CampusRun.fresh(307)
      ..studentName = 'Second'
      ..totalWeekPlayed = 5;
    final save = GameSave()
      ..campus = active
      ..campusSlots['slot_2'] = other
      ..campusSlotNames = {'slot_1': 'First slot', 'slot_2': 'Second slot'}
      ..campusSlotOrder = ['slot_2', 'slot_1', 'slot_3'];
    final activeProgress = active.toJson();
    final otherProgress = other.toJson();
    final names = Map<String, String>.of(save.campusSlotNames);
    final order = List<String>.of(save.campusSlotOrder);

    for (final (source, target) in [('slot_1', 'slot_2'), ('slot_2', 'slot_1')]) {
      // Keep the active run outside the slot map until the handler syncs it.
      expect(save.campusSlots.containsKey('slot_1'), isFalse);
      await expectLater(
        SchedulerWorker.execute(catalog, save, GameAction.campus, {
          'action': 'saveAsNewSlot',
          'sourceSlotId': source,
          'slotId': target,
        }, 1001),
        throwsA(isA<CampusActionError>()),
      );
      expect(save.activeCampusSlot, 'slot_1');
      expect(save.campus!.toJson(), activeProgress);
      expect(save.campusSlots['slot_2']!.toJson(), otherProgress);
      expect(save.campusSlotNames, names);
      expect(save.campusSlotOrder, order);
    }

    final automatic = await SchedulerWorker.execute(
      catalog,
      save,
      GameAction.campus,
      {'action': 'saveAsNewSlot', 'sourceSlotId': 'slot_2'},
      1001,
    );
    expect(automatic.save.activeCampusSlot, 'slot_1');
    expect(automatic.save.campusSlots['slot_3']!.toJson(), otherProgress);
    expect(automatic.save.campusSlotNames['slot_3'], 'Second slot (Copy)');
    expect(automatic.save.campusSlotOrder, ['slot_2', 'slot_3', 'slot_1']);

    final explicit = await SchedulerWorker.execute(
      catalog,
      automatic.save,
      GameAction.campus,
      {'action': 'saveAsNewSlot', 'slotId': 'slot_4', 'switchToNew': true},
      1001,
    );
    expect(explicit.save.activeCampusSlot, 'slot_4');
    expect(explicit.save.campus!.toJson(), activeProgress);
    expect(explicit.save.campusSlots['slot_1']!.toJson(), activeProgress);
    expect(explicit.save.campusSlotNames['slot_4'], 'First slot (Copy)');
  });

  test('renaming and buying persist, and their backup can replace all slots',
      () async {
    const itemId = 'energy_drink';
    final run = CampusRun.fresh(306)
      ..studentName = 'Original'
      ..weeklyShopOfferIds = [itemId]
      ..money = campusItemsById[itemId]!.price;
    final initial = GameSave()
      ..campus = run
      ..campusSlots['slot_2'] = (CampusRun.fresh(307)..studentName = 'Second')
      ..campusSlotNames['slot_2'] = 'Second slot';
    final repository = InMemorySaveRepository(initial);
    final controller = GameController(repository: repository);
    addTearDown(controller.dispose);
    await controller.boot();
    expect(controller.save!.language, 'zh');
    expect(await controller.dispatch(GameAction.studentName, {
      'studentName': '小云',
    }), isTrue);
    expect(await controller.dispatch(GameAction.campus, {
      'action': 'roguelikePurchase',
      'itemId': itemId,
    }), isTrue);
    final persisted = await repository.load();
    expect(persisted.campus!.studentName, '小云');
    expect(persisted.campus!.money, 0);
    expect(persisted.campus!.consumables[itemId], 1);
    expect(persisted.campusSlots['slot_2']!.studentName, 'Second');
    expect(await controller.dispatch(GameAction.campus, {
      'action': 'roguelikePurchase',
      'itemId': itemId,
    }), isFalse);
    final backup = await StorageWorker.exportBackup(persisted);
    final restored = await StorageWorker.readBackup(backup);
    final expected = controller.save!;
    expect(await controller.restoreBackup(restored, expected: initial), isFalse);
    expect(await controller.dispatch(GameAction.studentName, {
      'studentName': 'Changed after export',
    }), isTrue);
    expect(await controller.restoreBackup(restored, expected: expected), isFalse);
    expect(await controller.restoreBackup(restored, expected: controller.save!), isTrue);
    expect((await repository.load()).toJson(), persisted.toJson());
  });

  test('loaded active run and its slot share changes from the scheduler',
      () async {
    final directory = await Directory.systemTemp.createTemp('cs306-slot-');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/save.json';
    final active = CampusRun.fresh(302)..studentName = 'Active';
    final stale = CampusRun.fresh(303)..studentName = 'Stale duplicate';
    final other = CampusRun.fresh(301)..studentName = 'Other';
    final payload = {
      'activeCampusSlot': 'slot_2',
      'campus': active.toJson(),
      'campusSlots': {'slot_1': other.toJson(), 'slot_2': stale.toJson()},
    };
    Future<void> writePayload() => File(path).writeAsString(jsonEncode({
          'schemaVersion': StorageWorker.schemaVersion,
          'payload': payload,
        }));

    await writePayload();
    final loaded = await StorageWorker.load(path);
    expect(loaded.campus!.studentName, 'Active');
    expect(loaded.campusSlots['slot_2'], same(loaded.campus));

    final renamed = await SchedulerWorker.execute(
      GameCatalog('{"courses":[]}', '[]'),
      loaded,
      GameAction.studentName,
      {'studentName': 'Renamed'},
      1001,
    );
    expect(renamed.save.campus!.studentName, 'Renamed');
    expect(renamed.save.campusSlots['slot_2']!.studentName, 'Renamed');
    expect(renamed.save.campusSlots['slot_1']!.studentName, 'Other');

    await StorageWorker.write(path, renamed.save);
    final persisted = await StorageWorker.load(path);
    expect(persisted.campus!.studentName, 'Renamed');
    expect(persisted.campusSlots['slot_2'], same(persisted.campus));
    expect(persisted.campusSlots['slot_1']!.studentName, 'Other');

    payload.remove('campus');
    await writePayload();
    final slotOnly = await StorageWorker.load(path);
    expect(slotOnly.campus!.studentName, 'Stale duplicate');
    expect(slotOnly.campusSlots['slot_2'], same(slotOnly.campus));
  });

  test('copies a save at the integer slot limit and reloads both runs', () async {
    const lastSlot = 'slot_9223372036854775807';
    final directory = await Directory.systemTemp.createTemp('cs306-slot-');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/save.json';
    final save = GameSave()
      ..activeCampusSlot = lastSlot
      ..campus = (CampusRun.fresh(307)..studentName = 'Original')
      ..campusSlots = {
        for (var slot = 1; slot <= 4; slot++) 'slot_$slot': CampusRun.fresh(slot),
      }
      ..campusSlotOrder = ['slot_4', lastSlot];
    await StorageWorker.write(path, save);
    final loaded = await StorageWorker.load(path);
    expect(loaded.campusSlots[lastSlot], same(loaded.campus));
    expect(loaded.nextNewCampusSlotId(additionalSlotIds: ['slot_5']), 'slot_6');
    loaded.campusSlotOrder.add('slot_5');
    expect(loaded.nextNewCampusSlotId(), 'slot_6');
    loaded.campusSlotOrder.removeLast();

    final copied = await SchedulerWorker.execute(
      GameCatalog('{"courses":[]}', '[]'),
      loaded,
      GameAction.campus,
      {'action': 'saveAsNewSlot', 'switchToNew': true},
      1001,
    );
    expect(copied.save.activeCampusSlot, 'slot_5');
    expect(copied.save.campusSlotOrder, ['slot_4', lastSlot, 'slot_5']);
    await StorageWorker.write(path, copied.save);
    final restarted = await StorageWorker.load(path);
    expect(restarted.activeCampusSlot, 'slot_5');
    expect(restarted.campus!.studentName, 'Original');
    expect(
      restarted.campusSlots[lastSlot]!.toJson(),
      restarted.campus!.toJson(),
    );
    expect(restarted.campusSlots['slot_4']!.seed, 4);
  });

  test('portable backups share the local format and reject unreadable files',
      () async {
    final old = GameSave()..language = 'en';
    final backup = await StorageWorker.exportBackup(old);
    expect((await StorageWorker.readBackup(backup)).language, 'en');
    expect(GameSave.fromJson({}).language, 'zh');
    await expectLater(
      StorageWorker.readBackup(utf8.encode('{broken')),
      throwsFormatException,
    );
    final document = jsonDecode(utf8.decode(backup)) as Json;
    document['schemaVersion'] = StorageWorker.schemaVersion + 1;
    await expectLater(
      StorageWorker.readBackup(utf8.encode(jsonEncode(document))),
      throwsA(isA<SaveFromNewerVersionError>()),
    );
  });

  for (final schema in [2, 3]) {
    test('rejects legacy schema $schema saves without deleting files on disk',
        () async {
      final directory = await Directory.systemTemp.createTemp('cs306-legacy-');
      addTearDown(() => directory.delete(recursive: true));
      final path = '${directory.path}/amcs-save.json';
      final run = CampusRun.fresh(57, campaignWeeks: 7)
        ..studentName = '旧档'
        ..totalWeekPlayed = 3;
      final old = GameSave()
        ..language = 'en'
        ..activeCampusSlot = 'slot_2'
        ..campus = run;
      final payload = {...old.toJson(), 'memory': 0, 'run': null};
      if (schema == 2) {
        payload.remove('activeCampusSlot');
        payload.remove('campusSlots');
        (payload['campus'] as Json)['phase'] = 'enroll';
      }
      final raw = jsonEncode({
        'schemaVersion': schema,
        'payload': payload,
      });
      await File(path).writeAsString(raw);

      await expectLater(StorageWorker.load(path), throwsFormatException);
      await expectLater(
        StorageWorker.readBackup(utf8.encode(raw)),
        throwsFormatException,
      );
      expect(await File(path).exists(), isTrue);
      expect(await File(path).readAsString(), raw);

      final fallback = GameSave()..studentName = 'Schema 5 backup';
      final backupBytes = await StorageWorker.exportBackup(fallback);
      await File('$path.bak').writeAsBytes(backupBytes);
      final recovered = await StorageWorker.load(path);
      expect(recovered.studentName, 'Schema 5 backup');
      expect(await File(path).readAsString(), raw);
    });
  }

  test('controller boots and saves a dispatched action through its repository',
      () async {
    final repository = InMemorySaveRepository();
    final controller = GameController(repository: repository);
    addTearDown(controller.dispose);
    await controller.boot();
    expect(controller.loadError, isNull);
    expect(
        await controller.dispatch(GameAction.campus, {
          'action': 'start',
          'studentName': 'Ruo',
          'seed': 306,
        }),
        isTrue);
    final persisted = await repository.load();
    expect(persisted.campus?.seed, 306);
    expect(persisted.campus?.studentName, 'Ruo');
    expect(persisted.toJson(), controller.save!.toJson());
    expect(persisted.toJson(), isNot(contains('run')));
  });
  test('uses the rotated backup if promotion of the new save was interrupted',
      () async {
    final temp = await Directory.systemTemp.createTemp('cs306-test-');
    addTearDown(() => temp.delete(recursive: true));
    final path = '${temp.path}/save.json';
    final oldSave = GameSave()..studentName = 'Last committed';
    final newSave = GameSave()..studentName = 'New';
    await StorageWorker.write(path, oldSave);
    await File(path).rename('$path.bak');
    await File('$path.tmp').writeAsString('interrupted');

    expect((await StorageWorker.load(path)).studentName, 'Last committed');
    await StorageWorker.write(path, newSave);
    expect((await StorageWorker.load(path)).studentName, 'New');
    expect(await File('$path.bak').exists(), isTrue);
  });

  test('an invalid slot falls back to the backup without rotating corrupt data',
      () async {
    final directory = await Directory.systemTemp.createTemp('cs306-slot-');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/save.json';
    final original = GameSave()
      ..campus = (CampusRun.fresh(41)..studentName = 'Primary')
      ..campusSlots['slot_2'] = (CampusRun.fresh(42)..studentName = 'Second');
    await StorageWorker.write(path, original);
    await StorageWorker.write(path, original);
    final backup = File('$path.bak');
    final goodBackup = await backup.readAsString();
    final corruptDocument = jsonDecode(await File(path).readAsString()) as Json;
    final payload = corruptDocument['payload'] as Json;
    (payload['campusSlots'] as Json)['slot_2'] = 'damaged';
    final corrupt = jsonEncode(corruptDocument);
    await File(path).writeAsString(corrupt);

    await expectLater(StorageWorker.readBackup(utf8.encode(corrupt)),
        throwsFormatException);
    final loaded = await StorageWorker.load(path);
    expect(loaded.campusSlots['slot_2']?.studentName, 'Second');
    loaded.studentName = 'Resumed';
    await StorageWorker.write(path, loaded);
    expect(await backup.readAsString(), goodBackup);
    final resumed = await StorageWorker.load(path);
    expect(resumed.studentName, 'Resumed');
    expect(resumed.campusSlots['slot_2']?.studentName, 'Second');
  });

  test('out-of-range slots cannot displace a good local snapshot', () async {
    const invalidSlot = 'slot_9223372036854775808';
    final directory = await Directory.systemTemp.createTemp('cs306-slot-');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/save.json';
    final primary = File(path);
    final backup = File('$path.bak');
    await StorageWorker.write(path, GameSave()..studentName = 'Backup');
    await StorageWorker.write(path, GameSave()..studentName = 'Primary');
    final goodPrimary = await primary.readAsString();
    final goodBackup = await backup.readAsString();

    final run = CampusRun.fresh(42);
    for (final (invalidSave, field, value) in [
      (
        GameSave()..activeCampusSlot = invalidSlot,
        'activeCampusSlot',
        invalidSlot,
      ),
      (
        GameSave()..campusSlots[invalidSlot] = run,
        'campusSlots',
        {invalidSlot: run.toJson()},
      ),
      (
        GameSave()..campusSlotNames[invalidSlot] = 'Invalid',
        'campusSlotNames',
        {invalidSlot: 'Invalid'},
      ),
      (
        GameSave()..campusSlotOrder.add(invalidSlot),
        'campusSlotOrder',
        [invalidSlot],
      ),
    ]) {
      await expectLater(
        StorageWorker.write(path, invalidSave),
        throwsFormatException,
      );
      await expectLater(
        StorageWorker.exportBackup(invalidSave),
        throwsFormatException,
      );
      expect(await primary.readAsString(), goodPrimary);
      expect(await backup.readAsString(), goodBackup);
      expect(await File('$path.tmp').exists(), isFalse);

      final document = jsonDecode(goodPrimary) as Json;
      (document['payload'] as Json)[field] = value;
      final corrupt = jsonEncode(document);
      await primary.writeAsString(corrupt);
      await expectLater(
        StorageWorker.readBackup(utf8.encode(corrupt)),
        throwsFormatException,
      );
      final recovered = await StorageWorker.load(path);
      expect(recovered.studentName, 'Backup');
      expect(recovered.orderedCampusSlotIds, GameSave.campusSlotIds);
      await StorageWorker.write(path, GameSave()..studentName = 'Primary');
      expect(await backup.readAsString(), goodBackup);
    }
  });

  for (final corrupt in ['invalid JSON', 'invalid UTF-8']) {
    test('reads the last good backup after $corrupt', () async {
      final temp = await Directory.systemTemp.createTemp('cs306-test-');
      addTearDown(() => temp.delete(recursive: true));
      final path = '${temp.path}/save.json';
      final initial = GameSave()..studentName = 'First';
      final next = GameSave()..studentName = 'Next';
      await StorageWorker.write(path, initial);
      await StorageWorker.write(path, next);
      final backup = File('$path.bak');
      final good = await backup.readAsString();
      if (corrupt == 'invalid UTF-8') {
        await File(path).writeAsBytes([0xff, 0xfe, 0xfa]);
      } else {
        await File(path).writeAsString('{corrupt');
      }
      expect((await StorageWorker.load(path)).studentName, 'First');
      await StorageWorker.write(path, next);
      expect((await StorageWorker.load(path)).studentName, 'Next');
      expect(await backup.readAsString(), good);
    });
  }

  for (final (label, error, expectedFailure) in [
    (
      'SaveFromNewerVersionError',
      SaveFromNewerVersionError(),
      GameLoadFailure.newerSave,
    ),
    (
      'FormatException',
      const FormatException('corrupt save payload'),
      GameLoadFailure.unreadableData,
    ),
  ]) {
    test(
        'GameController.boot surfaces $label without wiping or overwriting the save',
        () async {
      final repository = _ThrowingSaveRepository(error);
      final controller = GameController(repository: repository);
      addTearDown(controller.dispose);
      await controller.boot();
      expect(controller.loadError, expectedFailure);
      expect(controller.save, isNull);
      expect(repository.saveCalls, 0);
    });
  }
}

class _ThrowingSaveRepository implements SaveRepository {
  _ThrowingSaveRepository(this.error);

  final Object error;
  int saveCalls = 0;

  @override
  Future<GameSave> load() async => throw error;

  @override
  Future<void> save(GameSave state) async {
    saveCalls++;
  }
}
