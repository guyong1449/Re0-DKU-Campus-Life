@TestOn('browser')
library;

import 'dart:convert';

import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:dku_amcs_os_simulator/workers/storage_native.dart'
    if (dart.library.js_interop) 'package:dku_amcs_os_simulator/workers/storage_web.dart'
    as db;
import 'package:flutter_test/flutter_test.dart';

void main() {
  final prefix = DateTime.now().microsecondsSinceEpoch;
  final newer = jsonEncode({'schemaVersion': StorageWorker.schemaVersion + 1});
  Future<void> seed(String key, String raw) =>
      db.write(key, raw, 0, (_, __) => false);

  test('commits in order, recovers the previous save and imports JSON',
      () async {
    final key = '$prefix-recovery';
    final first = GameSave()..studentName = '昆山';
    final second = GameSave()..studentName = 'Duke';
    await Future.wait([
      StorageWorker.write(key, first),
      StorageWorker.write(key, second),
    ]);
    expect((await StorageWorker.load(key)).studentName, 'Duke');
    await seed(key, '{');
    final recovered = await StorageWorker.load(key);
    expect(recovered.studentName, '昆山');
    final bytes = await StorageWorker.exportBackup(recovered);
    expect((await StorageWorker.readBackup(bytes)).studentName, '昆山');
    await expectLater(StorageWorker.readBackup(utf8.encode(newer)),
        throwsA(isA<SaveFromNewerVersionError>()));
  });

  for (final source in ['primary', 'missing', 'corrupt']) {
    test('protects a newer save with $source primary', () async {
      final key = '$prefix-$source';
      if (source == 'corrupt') await seed(key, '{');
      await seed(source == 'primary' ? key : '$key.bak', newer);
      await expectLater(
          StorageWorker.load(key), throwsA(isA<SaveFromNewerVersionError>()));
      await expectLater(StorageWorker.write(key, GameSave()),
          throwsA(isA<SaveFromNewerVersionError>()));
      await expectLater(
          StorageWorker.load(key), throwsA(isA<SaveFromNewerVersionError>()));
    });
  }

  test('advances a valid primary while preserving a newer backup', () async {
    final key = '$prefix-valid';
    await StorageWorker.write(key, GameSave());
    await seed('$key.bak', newer);
    await StorageWorker.write(key, GameSave()..studentName = 'DKU');
    expect((await StorageWorker.load(key)).studentName, 'DKU');
    expect(await db.read(key, (candidates) => candidates.last), newer);
  });
}
