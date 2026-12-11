import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/main.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_save_backup_controls.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an external backup can recover unreadable local saves',
      (tester) async {
    final wasMuted = CampusAudio.muted;
    CampusAudio.mutedNotifier.value = true;
    addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
    const channel = MethodChannel('edu.dku.cs306/storage');
    final directory = Directory.systemTemp.createTempSync('cs306-recovery-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}/amcs-save.json';
    final primary = File(path)..writeAsStringSync('{damaged primary');
    final localBackup = File('$path.bak')..writeAsStringSync('{damaged backup');
    final portable = GameSave()
      ..studentName = 'Recovered'
      ..seenAiNotice = true;
    final bytes = utf8.encode(jsonEncode({
      'schemaVersion': StorageWorker.schemaVersion,
      'payload': portable.toJson(),
    }));
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'filesDirectory':
          return directory.path;
        case 'importBackup':
          return bytes;
        default:
          throw MissingPluginException(call.method);
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final controller = GameController();
    addTearDown(controller.dispose);
    await tester.runAsync(controller.boot);
    expect(controller.loadError, GameLoadFailure.unreadableData);

    await tester.pumpWidget(DkuAmcsApp(controller: controller));
    Future<void> waitFor(bool Function() condition) async {
      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (!condition() && DateTime.now().isBefore(deadline)) {
          await tester.pump(const Duration(milliseconds: 20));
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      expect(condition(), isTrue);
      await tester.pump(const Duration(milliseconds: 350));
    }

    final import = find.byKey(const ValueKey('campus-save-import'));
    await waitFor(() => import.evaluate().isNotEmpty);
    expect(find.byKey(const ValueKey('campus-save-export')), findsNothing);
    await tester.tap(import);
    final confirm = find.byKey(const ValueKey('campus-save-confirm-restore'));
    await waitFor(() => confirm.evaluate().isNotEmpty);
    expect(primary.readAsStringSync(), '{damaged primary');
    expect(controller.save, isNull);

    await tester.tap(confirm);
    await waitFor(() => controller.save != null && !controller.busy);
    expect(controller.loadError, isNull);
    expect(controller.clockRunning, isTrue);
    expect(controller.save!.studentName, 'Recovered');
    expect(localBackup.readAsStringSync(), '{damaged backup');
    final restored = await tester.runAsync(() => StorageWorker.load(path));
    expect(restored!.studentName, 'Recovered');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('backup preview can be canceled and overwrite requires approval',
      (tester) async {
    const channel = MethodChannel('edu.dku.cs306/storage');
    final initial = GameSave()..studentName = 'Current name';
    final backup = GameSave()..studentName = 'Name from backup';
    final repository = InMemorySaveRepository(initial);
    final controller = GameController(repository: repository);
    addTearDown(controller.dispose);
    final bytes = utf8.encode(jsonEncode({
      'schemaVersion': StorageWorker.schemaVersion,
      'payload': backup.toJson(),
    }));
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'importBackup');
      return bytes;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.runAsync(controller.boot);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CampusSaveBackupControls(controller: controller)),
    ));
    final import = find.byKey(const ValueKey('campus-save-import'));
    final overwrite = find.byKey(const ValueKey('campus-save-confirm-restore'));

    Future<void> openPreview() async {
      await tester.tap(import);
      for (var attempt = 0; attempt < 50; attempt++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (overwrite.evaluate().isNotEmpty) break;
        await tester.runAsync(() => Future<void>.delayed(
          const Duration(milliseconds: 20),
        ));
      }
      await tester.pumpAndSettle();
      expect(overwrite, findsOneWidget);
      expect(controller.save!.studentName, 'Current name');
    }

    await openPreview();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(overwrite, findsNothing);
    expect(controller.save!.studentName, 'Current name');

    await openPreview();
    await tester.tap(overwrite);
    await tester.pumpAndSettle();
    expect(controller.save!.studentName, 'Name from backup');
    expect((await repository.load()).studentName, 'Name from backup');
  });
}
