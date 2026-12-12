import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_presentation.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_footprints.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _walkChoice = 'walk_bay:baySunset';
const _walkScene = 'outcome:baySunset:walk';
const _appearance = CampusAppearance();

final _catalog = GameCatalog(
  File('assets/curriculum.json').readAsStringSync(),
  File('assets/events.json').readAsStringSync(),
);

CampusRun _runInWeekFive() => CampusRun.fresh(42, campaignWeeks: 7)
  ..weekInSession = 5
  ..totalWeekPlayed = 5
  ..goal = 'balanced'
  ..energy = 50
  ..money = 200
  ..enrolledCourseIds = ['CS101'];

({CampusRun run, CampusRecordedScene visual}) _settle(
  CampusRun run, {
  required String action,
  required String source,
  required DialogueScene dialogue,
  required DialogueChoice choice,
  String? target,
  bool recordVisual = true,
  CampusStoryEffect? storyEffect,
}) {
  final presentation = CampusDashboardScenePresentation(
    run: () => run,
    sceneSession: CampusDashboardSceneSession((_) {}),
    weekSession: CampusDashboardWeekSession(),
  ).eventPresentation(
    CampusDashboardActiveScene.action(
      task: CampusTask(source, ('', ''), ('', ''), 'life', 1, 1,
          sceneSource: source),
      dialogue: dialogue,
      actionId: action,
      occurrence: 1,
      targetContactId: target,
    ),
    choiceId: choice.choiceId,
  );
  final visual = CampusRecordedScene(
    sceneKey: presentation.visualTask.visualKey,
    choiceId: choice.choiceId,
    variant: dialogue.visualVariant,
    styleKey: presentation.contact?.styleKey,
    guestStyleKey: presentation.guest?.styleKey,
  );
  final prepared = CampusActionCoordinator.prepareChoice(
    CampusActionRequest(
      previousRun: run,
      actionId: action,
      scene: dialogue,
      choice: choice,
      sceneSource: source,
      pendingTargetContactId: target,
      recordedScene: recordVisual ? visual : null,
      storyEffect: storyEffect,
    ),
  );
  expect(prepared, isNotNull);
  return (run: prepared!.draft, visual: visual);
}

Future<CampusRun> _reload(WidgetTester tester, CampusRun run) async =>
    (await tester.runAsync(() async {
      final backup = await StorageWorker.exportBackup(GameSave()..campus = run);
      return (await StorageWorker.readBackup(backup)).campus!;
    }))!;

Future<CampusSceneStill> _reportStill(
  WidgetTester tester,
  CampusRun run,
  String sceneKey,
) async {
  run
    ..totalWeekPlayed = 7
    ..weekInSession = 7
    ..phase = CampusPhase.finale;
  // The report reserves its cover action and uses another action for an inline
  // frame. A later ordinary action makes the week-five action the inline frame.
  run.careerWeeks[6] = CampusCareerWeek(
    round: 6,
    actions: const [
      (
        id: 'noodlePickup',
        en: 'Lunch',
        zh: '午饭',
        metric: 'life',
        slots: 1,
        visual: null
      ),
    ],
    rest: 0,
    switches: 0,
  );
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: CampusCareerReport(run: run, catalog: _catalog),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.takeException(), isNull);
  final frame = find.byWidgetPredicate(
    (widget) => widget is CampusSceneStill && widget.task.visualKey == sceneKey,
  );
  expect(frame, findsOneWidget);
  return tester.widget<CampusSceneStill>(frame);
}

Future<CampusLiveEventViewport> _openReplay(
  WidgetTester tester,
  CampusRun run,
  CampusSceneReplay replay,
) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: CampusFootprints(
            key: UniqueKey(), run: run, appearance: _appearance),
      ),
    ),
  ));
  await tester.tap(find.byKey(const ValueKey('campus-footprints-group-3')));
  await tester.pump();
  final card = find.byKey(ValueKey('footprint:replay:${replay.key}'));
  await Scrollable.ensureVisible(tester.element(card));
  await tester.pump();
  await tester.tap(card);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  expect(tester.takeException(), isNull);
  final dialog =
      find.byKey(ValueKey('footprint-dialog-footprint:replay:${replay.key}'));
  return tester.widget<CampusLiveEventViewport>(
    find.descendant(of: dialog, matching: find.byType(CampusLiveEventViewport)),
  );
}

void main() {
  for (final target in <String?>[null, 'maya']) {
    testWidgets(
        'boardwalk history preserves the settled cast (${target ?? 'solo'})',
        (tester) async {
      final run = _runInWeekFive();
      final dialogue = resolvePostAnimationDialogue(run, 'life',
          sceneSource: 'baySunset', includeMilestones: false);
      final choice = dialogue.choices
          .singleWhere((choice) => choice.choiceId == _walkChoice);
      final settled = _settle(run,
          action: 'life',
          source: 'baySunset',
          dialogue: dialogue,
          choice: choice,
          target: target);
      final expectedStyle =
          target == null ? null : campusContactById(run, target).styleKey;
      expect(settled.visual.sceneKey, _walkScene);
      expect(settled.visual.styleKey, expectedStyle);
      final replay = CampusSceneReplay(
        visual: settled.visual,
        title: (choice.labelEn, choice.labelZh),
        occurrence: 1,
      );
      settled.run.sceneReplays[replay.key] = replay;
      if (target != null) {
        final soloReplay = CampusSceneReplay(
          visual: const CampusRecordedScene(
            sceneKey: _walkScene,
            choiceId: _walkChoice,
          ),
          title: replay.title,
          occurrence: 1,
        );
        settled.run.sceneReplays[soloReplay.key] = soloReplay;
        expect(settled.run.sceneReplays, hasLength(2));
      }

      final restored = await _reload(tester, settled.run);
      final activity = restored.careerWeeks[5]!.actions.single;
      expect(activity.id, 'baySunset');
      expect(activity.visual!.toJson(), settled.visual.toJson());
      final still = await _reportStill(tester, restored, _walkScene);
      expect(still.settledChoiceId, _walkChoice);
      expect(still.spec!.isSolo, target == null);
      expect(
          still.npc?.profile?.canonicalKey,
          expectedStyle == null
              ? null
              : campusPersonStyle(restored, expectedStyle)
                  .profile!
                  .canonicalKey);
      final playback = await _openReplay(
          tester, restored, restored.sceneReplays[replay.key]!);
      expect(playback.task.visualKey, still.task.visualKey);
      expect(playback.settledChoiceId, still.settledChoiceId);
      expect(playback.spec!.isSolo, still.spec!.isSolo);
      expect(playback.npc?.profile?.canonicalKey,
          still.npc?.profile?.canonicalKey);
    });
  }

  testWidgets('a legacy paired boardwalk replay restores the walking branch',
      (tester) async {
    final run = _runInWeekFive();
    final style = campusContactById(run, 'maya').styleKey;
    final replay = CampusSceneReplay.fromJson({
      'sceneKey': 'peerInvite:baySunset',
      'choiceId': _walkChoice,
      'styleKey': style,
      'title': ['Boardwalk', '木栈道'],
      'occurrence': 1,
    })!;
    expect(replay.resolved, isFalse);
    run.sceneReplays[replay.key] = replay;
    final restored = await _reload(tester, run);
    final playback =
        await _openReplay(tester, restored, restored.sceneReplays[replay.key]!);
    expect(playback.task.visualKey, _walkScene);
    expect(playback.spec!.isSolo, isFalse);
    expect(playback.npc?.profile?.canonicalKey,
        campusPersonStyle(restored, style).profile!.canonicalKey);
  });

  testWidgets('the report keeps the workshop version visited that week',
      (tester) async {
    final run = _runInWeekFive();
    final workshop = approvedCampusEventsById['workshop:code']!;
    final sceneKey = workshop.sceneKeyFor(run);
    recordApprovedCampusVisit(run, workshop, 'class', sceneKey);
    final dialogue = workshop.dialogueFor(run);
    final choice = dialogue.choices.firstWhere((choice) =>
        CampusActionCoordinator.canChoose(run, dialogue, choice,
            actionId: 'class', sceneSource: sceneKey));
    final settled = _settle(run,
        action: 'class', source: sceneKey, dialogue: dialogue, choice: choice);
    final restored = await _reload(tester, settled.run);

    final still = await _reportStill(tester, restored, sceneKey);
    expect(restored.careerWeeks[5]!.actions.single.id, workshop.id);
    expect(workshop.sceneKeyFor(restored), isNot(sceneKey));
    expect(still.settledChoiceId, choice.choiceId);
    expect(restored.sceneSeenCount(sceneKey), 1);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CampusFootprints(run: restored, appearance: _appearance),
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('campus-footprints-group-0')));
    await tester.pump();
    final footprintKey = 'footprint:${workshop.id}:$sceneKey';
    expect(find.byKey(ValueKey(footprintKey)), findsOneWidget);
    expect(
      find.byKey(ValueKey(
          'footprint:${workshop.id}:${workshop.sceneKeyFor(restored)}')),
      findsNothing,
    );
    await tester.tap(find.byKey(ValueKey(footprintKey)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final scene = tester.widget<CampusEventScene>(find.descendant(
      of: find.byKey(ValueKey('footprint-dialog-$footprintKey')),
      matching: find.byType(CampusEventScene),
    ));
    expect(scene.task.visualKey, still.task.visualKey);
    expect(tester.takeException(), isNull);
  });

  testWidgets('old milestone history resolves the original character',
      (tester) async {
    const contactId = 'mentor_club';
    const sceneKey = 'network_milestone:mentor_club:1';
    final run = _runInWeekFive();
    run.socialNetwork[contactId] =
        CampusNetworkNode(level: 1, pendingMilestoneLevels: [1]);
    CampusStoryEffect? effect;
    final dialogue = resolvePostAnimationDialogue(run, 'social',
        sceneSource: sceneKey, onStoryEffect: (value) => effect = value);
    final settled = _settle(run,
        action: 'social',
        source: sceneKey,
        dialogue: dialogue,
        choice: dialogue.choices.last,
        recordVisual: false,
        storyEffect: effect);
    final restored = await _reload(tester, settled.run);

    expect(restored.careerWeeks[5]!.actions.single.visual, isNull);
    final still = await _reportStill(tester, restored, sceneKey);
    final style = campusContactById(restored, contactId).styleKey;
    expect(still.spec!.isSolo, isFalse);
    expect(still.npc?.profile?.canonicalKey,
        campusPersonStyle(restored, style).profile!.canonicalKey);
  });
}
