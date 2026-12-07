import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const eventId = 'familymart_oden_midnight'; // Stable key in existing saves.
  const task = CampusTask(
      eventId, ('Late-night oden', '深夜关东煮'), ('', ''), 'life', 1, 0,
      sceneSource: 'noodlePickup'); // A stale routing hint must not win.
  test('oden service no longer shares a pickup or microwave foreground', () {
    final scene = campusSceneSpec(task);
    expect(scene.setting, CampusSetting.convenienceStore);
    expect(scene.activity, CampusSceneActivity.serveOden);
    expect(scene.isSolo, isFalse);
    for (final id in ['takeout_mystery', 'locker_wrong_meal_code', 'takeout']) {
      final pickup = campusSceneRegistry[id]!;
      expect(pickup.activity, CampusSceneActivity.pickup);
      expect(pickup.setting, CampusSetting.deliveryLocker);
      expect(pickup.isSolo, isTrue);
    }
    for (final id in ['canteen_microwave_rewind', 'canteenMicrowaveRewind']) {
      final microwave = campusSceneRegistry[id]!;
      expect(microwave.activity, CampusSceneActivity.microwave);
      expect(microwave.setting, CampusSetting.dining);
      expect(microwave.isSolo, isTrue);
    }
  });

  testWidgets('oden foreground animates the real contact at narrow width',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(101);
    final event = campusExtraEventsById[eventId]!;
    final dialogue = event.dialogueFor(run);
    final contact = campusEventContact(run, dialogue) ??
        campusAuthoredEventContact(
            run, dialogue, campusSceneSpec(task).speaker);
    expect(contact?.styleKey, 'contact-crush');
    await tester.pumpWidget(MaterialApp(
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: false,
        ),
        child: page!,
      ),
      home: Scaffold(
        body: CampusEventScene(
          task: task,
          title: task.title.$1,
          reward: '',
          appearance: const CampusAppearance(),
          npc: campusPersonStyle(run, contact!.styleKey),
          live: true,
          index: 0,
          total: 1,
          reduced: false,
          onEnd: () {},
          onSkip: () {},
        ),
      ),
    ));
    for (final time in [250, 440, 850, 1400, 1700]) {
      await tester.pump(Duration(milliseconds: time));
      expect(
          find.byKey(const ValueKey('campus-scene-cast-pair')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
