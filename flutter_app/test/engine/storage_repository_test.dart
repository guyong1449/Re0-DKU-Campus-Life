import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
}
