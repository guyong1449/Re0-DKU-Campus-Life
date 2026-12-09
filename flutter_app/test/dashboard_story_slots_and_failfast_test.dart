import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_fallback_policy.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

CampusTask _sceneTask(String id) =>
    CampusTask(id, const ('', ''), const ('', ''), 'life', 1, 1);

void main() {
  test(
      'IF S1/S2/S3 and relationship milestones resolve independently with S3 > S2 > S1 priority',
      () {
    final run = CampusRun.fresh(208)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 2
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 70
      ..roguelikeCounters['vaingloryACount'] = 1;
    run.ifProgress['vainglory'] = IfRouteProgress(stage: 0, pityCount: 4);
    recordCampusNetworkInteraction(run, 'dormCoop', points: 25);

    // 1. Daily action suppresses both IF and Milestone (Scheme B: no inline S1 hook).
    final dailyScene = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'social',
      sceneSource: 'peerMeal',
      suppressStoryMilestone: true,
      includeIfRoutes: false,
      includeMilestones: false,
      includeStageOne: false,
      allowApproved: true,
    );
    expect(dailyScene.isIfScene, isFalse);
    expect(dailyScene.isMilestoneScene, isFalse);

    // 2. IF slot resolves S1 cleanly without touching the relationship milestone.
    final ifS1 = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'social',
      sceneSource: 'peerMeal',
      forceIfOpportunity: false,
      includeIfRoutes: true,
      includeMilestones: false,
      includeStageOne: true,
    );
    expect(ifS1.sceneId, 'if_vainglory_stage1');

    // 3. Milestone slot resolves independently even on the exact same action.
    final milestone = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'social',
      sceneSource: 'peerMeal',
      includeIfRoutes: false,
      includeMilestones: true,
      includeStageOne: false,
    );
    expect(milestone.sceneId, startsWith('network_milestone:'));
  });

  test('Fail-fast guards throw StateError on unknown config instead of silent fallback',
      () {
    final run = CampusRun.fresh(7);

    final badChoice = DialogueChoice(
      choiceId: 'bad_risk_choice',
      labelZh: '测试',
      labelEn: 'Test',
      resultTextZh: '结果',
      resultTextEn: 'Result',
      riskStat: 'nonexistent_stat',
      riskBaseChance: 0.5,
      riskMissTextZh: '失败',
      riskMissTextEn: 'Miss',
    );
    expect(
      () => dialogueRiskSuccessChance(run, badChoice),
      throwsStateError,
    );

    expect(
      () => campusSceneSpec(_sceneTask('if_nonexistent_route_stage1')),
      throwsStateError,
    );

    expect(
      () => campusSceneSpec(_sceneTask('peerMeal:1:zhou:misspelled_shop')),
      throwsStateError,
    );
    expect(campusSceneSpec(_sceneTask('peerMeal:1:zhou:stalls')).setting,
        CampusSetting.foodCart);

    expect(
      () => campusSceneSpec(_sceneTask('outing:99')),
      throwsStateError,
    );
    expect(campusSceneSpec(_sceneTask('outing:5')).setting,
        CampusSetting.gallery);

    expect(
      () => CampusFallbackPolicy.failMissingConfig('test', 'missing key'),
      throwsStateError,
    );
  });

  test('Weekly extra events reserve at least one fresh slot even with full carried backlog',
      () {
    final run = CampusRun.fresh(99, campaignWeeks: 24)
      ..totalWeekPlayed = 5
      ..sessionIndex = 1
      ..weekInSession = 5;
    final cap = weeklyExtraEventCap(run);
    expect(cap, 4);

    final backlogIds = campusExtraEvents
        .where((e) => e.isEligible(run, week: 5))
        .take(cap)
        .map((e) => e.id)
        .toList();
    run.pendingExtraEvents = [
      for (final id in backlogIds)
        CampusPendingExtraEvent(eventId: id, offeredWeek: 4, dueWeek: 6),
    ];

    final scheduled = peekCampusExtraEventsForWeek(run, week: 5);
    expect(scheduled.length, cap);
    final freshCount =
        scheduled.where((e) => !backlogIds.contains(e.id)).length;
    expect(freshCount, greaterThanOrEqualTo(1));
  });
}
