import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
