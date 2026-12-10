import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_nav_fx.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_presentation.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_settlement.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_stage.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_rewards_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Envy IF S2 and S3 enter choice bind the microwave rewind scene', () {
    final s1 = campusSceneSpec(
        const CampusTask('if_envy_stage1', ('S1', 'S1'), ('', ''), 'life', 0, 0));
    expect(s1.setting, CampusSetting.coveredWalk);
    expect(s1.activity, CampusSceneActivity.meet);
    expect(s1.isSolo, isFalse);

    final s2 = campusSceneSpec(
        const CampusTask('if_envy_stage2', ('S2', 'S2'), ('', ''), 'life', 0, 0));
    expect(s2.setting, CampusSetting.dining);
    expect(s2.activity, CampusSceneActivity.microwave);
    expect(s2.lighting, CampusSceneLighting.midnight);
    expect(s2.isSolo, isTrue);

    final s3Enter = campusSceneSpec(
      const CampusTask('if_envy_stage3', ('S3', 'S3'), ('', ''), 'life', 0, 0),
      choiceId: 'if_stage3_enter:envy',
    );
    expect(s3Enter.setting, CampusSetting.dining);
    expect(s3Enter.activity, CampusSceneActivity.microwave);
    expect(s3Enter.playback, CampusScenePlayback.forward);
    expect(s3Enter.resultMotionMilliseconds, s3Enter.primaryMotionMilliseconds);
    expect(s3Enter.lighting, CampusSceneLighting.midnight);
    expect(s3Enter.isSolo, isTrue);
    expect(s3Enter.drawer, CampusSceneDrawer.shared);
  });

  testWidgets('Envy S3 completes its result motion once', (tester) async {
    const task = CampusTask('if_envy_stage3', ('S3', 'S3'), ('', ''), 'life', 0, 0);
    const choiceId = 'if_stage3_enter:envy';
    final spec = campusSceneSpec(task, choiceId: choiceId);
    final period = Duration(milliseconds: spec.primaryMotionMilliseconds);
    var completed = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CampusLiveEventViewport(
          task: task,
          appearance: const CampusAppearance(),
          settledChoiceId: choiceId,
          spec: spec,
          onResultMotionEnd: () => completed++,
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(period - const Duration(milliseconds: 1));
    expect(completed, 0);
    await tester.pump(const Duration(milliseconds: 17));
    expect(completed, 1);
    await tester.pump(period * 2);
    expect(completed, 1);
  });

  test('campusHasEnvyRewind unlocks strictly at Envy IF stage >= 2', () {
    final stage0 = CampusRun.fresh(306)
      ..memories.add('mem:microwave_rewind')
      ..roguelikeCounters['envyCount'] = 2;
    expect(campusHasEnvyRewind(stage0), isFalse);

    final stage1 = CampusRun.fresh(306)
      ..memories.add('mem:microwave_rewind')
      ..ifProgress['envy'] = IfRouteProgress(stage: 1);
    expect(campusHasEnvyRewind(stage1), isFalse);

    final stage2 = CampusRun.fresh(306)
      ..ifProgress['envy'] = IfRouteProgress(stage: 2);
    expect(campusHasEnvyRewind(stage2), isTrue);
  });

  testWidgets(
      'Rewind exit button appears only at Envy stage >= 2 and closes without settling',
      (tester) async {
    Future<(CampusDashboardSceneSession, bool, int)> pumpEventCard(
      CampusRun run,
    ) async {
      var busy = false;
      var commitCalls = 0;
      final sessions = CampusDashboardSceneSession((value) => busy = value);
      final chrome = CampusDashboardChromeSession()
        ..selectedTab = CampusTab.campus;
      final notices = CampusWeekNotices();
      addTearDown(notices.dispose);
      const task = CampusTask(
        'meal',
        ('Late Dinner', '晚饭'),
        ('Grab a quick bite.', '吃顿晚饭。'),
        'meal',
        0,
        0,
        sceneSource: 'meal',
      );
      final dialogue = DialogueScene(
        sceneId: 'regular:meal',
        speakerNameEn: 'Canteen',
        speakerNameZh: '食堂',
        expressionTag: 'warm',
        linesEn: const ['Steam rises from the tray.'],
        linesZh: const ['餐盘上冒着热气。'],
        choices: [
          DialogueChoice(
            choiceId: 'meal:a',
            labelEn: 'Eat',
            labelZh: '开吃',
            resultTextEn: 'Warm meal.',
            resultTextZh: '吃饱了。',
          ),
        ],
      );
      final active = CampusDashboardActiveScene.action(
        task: task,
        dialogue: dialogue,
        actionId: 'meal',
        occurrence: 1,
      );
      sessions.open(active);
      final presentation = CampusDashboardScenePresentation(
        run: () => run,
        playerIsWoman: () => true,
        sceneSession: sessions,
        weekSession: CampusDashboardWeekSession(),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                final settlement = CampusDashboardSceneSettlement(
                  achievementState: AchievementState.new,
                  canAffordMealChoice: (_) => true,
                  chainNextWeeklyRoutine: () => false,
                  chromeSession: chrome,
                  commitActionDraft: (_, __, ___, [____]) async {
                    commitCalls++;
                    return null;
                  },
                  context: context,
                  courseSelectionRequired: () => false,
                  eventPresentation: presentation.eventPresentation,
                  maybeShowLowEnergyNotice: (_) {},
                  readSettledRun: () => null,
                  run: () => run,
                  sceneSession: sessions,
                  scheduleWeekendShopPrompt: () {},
                  setJustMet: (_) {},
                  settledAchievementUnlocks: (_, __) => const [],
                  updateDashboard: (update) => update(),
                  weekNotices: notices,
                );
                final stage = CampusDashboardSceneStage(
                  appearance: () => const CampusAppearance(),
                  applyChoice: settlement.applyChoice,
                  campusTabActive: () => true,
                  canAffordMealChoice: (_) => true,
                  choicePreview: (_) => const CampusChoicePreview(),
                  closeEvent: settlement.closeEvent,
                  context: context,
                  eventPresentation: presentation.eventPresentation,
                  quickSkipWeeklyClasses: () async {},
                  rewindExitEvent: settlement.rewindExitEvent,
                  run: () => run,
                  updateDashboard: (update) => update(),
                  shopAction: (_, __, {itemFeedback = true}) async => false,
                );
                return stage.activeEventPage(active);
              },
            ),
          ),
        ),
      );
      await tester.pump();
      return (sessions, busy, commitCalls);
    }

    // stage == 0: no rewind exit button.
    final run0 = CampusRun.fresh(306)..memories.add('mem:microwave_rewind');
    await pumpEventCard(run0);
    expect(find.byKey(const ValueKey('campus-event-rewind-exit')), findsNothing);

    // stage == 1: still no rewind exit button.
    final run1 = CampusRun.fresh(306)
      ..ifProgress['envy'] = IfRouteProgress(stage: 1);
    await pumpEventCard(run1);
    expect(find.byKey(const ValueKey('campus-event-rewind-exit')), findsNothing);

    // stage == 2: rewind exit button appears and closes safely without settling.
    final run2 = CampusRun.fresh(306)
      ..ifProgress['envy'] = IfRouteProgress(stage: 2);
    final (sessions2, _, commitCalls2) = await pumpEventCard(run2);
    final button = find.byKey(const ValueKey('campus-event-rewind-exit'));
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(sessions2.active, isNull);
    expect(commitCalls2, 0);
  });
}
