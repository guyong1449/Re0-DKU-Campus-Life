import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_fallback_policy.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_activity.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedRandom implements Random {
  const _FixedRandom(this.value);

  final double value;

  @override
  bool nextBool() => value < .5;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor().clamp(0, max - 1);
}

bool _hasHook(Iterable<DialogueChoice> choices, String routeId) =>
    choices.any((choice) => choice.choiceId == 'if_stage1_hook:$routeId');

CampusTask _sceneTask(String id, {String? sceneKey}) =>
    CampusTask(id, const ('', ''), const ('', ''), 'life', 1, 1,
        sceneKey: sceneKey);

void main() {
  test('the authored evening boardwalk always shows its black cat', () {
    const task = CampusTask('baySunset', ('', ''), ('', ''), 'life', 1, 1);
    final spec = campusSceneSpec(task);
    expect(spec.isSolo, isTrue);
    expect(campusSceneLighting(task), CampusSceneLighting.evening);
    for (var occurrence = 1; occurrence <= 12; occurrence++) {
      expect(campusAmbientCatCoat(task.id, spec.setting, occurrence),
          CampusAmbientCatCoat.black);
    }
  });

  test('all playable risk choices provide explicit bilingual results', () {
    final run = CampusRun.fresh(2);
    final scenes = [
      for (final id in CampusRoutineCopyCatalog.byId.keys)
        if (campusRegularDialogueScene(id) case final scene?) scene,
      for (final event in campusExtraEvents) event.dialogue,
      for (final event in approvedCampusEventsById.values) event.dialogueFor(run),
    ];
    final missing = <String>[];
    for (final scene in scenes) {
      for (final choice in scene.choices.where((choice) => choice.isRisky)) {
        final results = [
          choice.resultTextZh, choice.resultTextEn, choice.riskNearTextZh,
          choice.riskNearTextEn, choice.riskMissTextZh, choice.riskMissTextEn,
        ];
        if (results.any((value) => value == null || value.trim().isEmpty)) {
          missing.add('${scene.sceneId}/${choice.choiceId}');
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('core action routes resolve authored scenes without a generic template', () {
    for (final (action, scene) in [
      ('class', 'gcc'), ('research', 'lab'), ('social', 'peerMeal'),
      ('meal', 'noodlePickup'), ('club', 'expo'), ('life', 'baySunset'),
      ('work', 'fair'), ('rest', 'rest'), ('life', 'dormCoop'), ('life', 'travel'),
      ('research', 'offlineDemo'), ('meal', 'campusBreakfast'), ('meal', 'dateMeet'),
    ]) {
      final run = CampusRun.fresh(1);
      expect(resolvePostAnimationDialogue(run, action, sceneSource: scene).sceneId,
          'regular:$scene');
      if (action != 'life' || scene == 'baySunset') {
        final canonical = resolvePostAnimationDialogue(run, action);
        expect(campusRegularDialogueScene(canonical.sceneId.split(':').last),
            isNotNull);
      }
    }
    expect(() => resolvePostAnimationDialogue(CampusRun.fresh(1), 'class',
        sceneSource: 'missing-scene'), throwsStateError);
  });

  test('a cross-major draw survives repeated previews, scheduling and load',
      () {
    CampusRun? original;
    QueuedCampusStory? crossMajor;
    for (var seed = 1; seed <= 2000 && crossMajor == null; seed++) {
      final run = CampusRun.fresh(seed, campaignWeeks: 7)
        ..majorId = 'amcs'
        ..totalWeekPlayed = 1;
      for (final event in ensureWeeklyExtraEventsScheduled(run)) {
        if (event.majorIds.length > 1 &&
            !event.majorIds.contains(run.majorId)) {
          original = run;
          crossMajor = event;
          break;
        }
      }
    }
    expect(crossMajor, isNotNull,
        reason: 'fixture must draw a non-major event');
    final id = crossMajor!.id;
    for (final run in [original!, CampusRun.fromJson(original.toJson())]) {
      expect(peekCampusExtraEventsForWeek(run).map((event) => event.id),
          contains(id));
      expect(ensureWeeklyExtraEventsScheduled(run).map((event) => event.id),
          contains(id));
      expect(peekCampusExtraEventsForWeek(run).map((event) => event.id),
          contains(id));
      run.memories.add('completedWeeklyEvent:${run.totalWeekPlayed}:$id');
      expect(peekCampusExtraEventsForWeek(run).map((event) => event.id),
          isNot(contains(id)));
    }
  });

  test('club activities credit the mentor rather than the senior', () {
    final run = CampusRun.fresh(1);
    expect(campusNetworkNodeForAction('help'), 'mentor_club');
    expect(campusNetworkNodeForAction('officeMap'), isNull);
    expect(campusNetworkNodeForAction('baseline'), 'senior');
    recordCampusNetworkInteraction(run, 'help');
    expect(run.socialNetwork['mentor_club']!.familiarityPoints, 15);
    expect(run.socialNetwork['senior']?.familiarityPoints ?? 0, 0);
    final actions = campusNetworkTaskIds.values.expand((ids) => ids).toList();
    expect(actions.toSet(), hasLength(actions.length));
  });

  for (final stage in [2, 3]) {
    test('Stage $stage prefers combined progress over earlier catalog order',
        () {
      final run = CampusRun.fresh(32, campaignWeeks: 7)
        ..totalWeekPlayed = stage == 2 ? 3 : 6
        ..academic = 90
        ..tech = 90
        ..energy = 40
        ..ifProgress = {
          'greed': IfRouteProgress(stage: stage - 1),
          'gluttony': IfRouteProgress(stage: stage - 1),
        }
        ..roguelikeCounters.addAll({
          'greedCount': 3,
          'imitationCount': 1,
          'gluttonyCount': 4,
        });
      final scene = resolvePostAnimationDialogue(
        run,
        'class',
        forceIfOpportunity: true,
      );
      expect(scene.sceneId, 'if_gluttony_stage$stage');
    });
  }

  test('equipped affinity breaks equal scores and unmodified ties are stable',
      () {
    CampusRun setup() => CampusRun.fresh(33, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 1),
        'advent': IfRouteProgress(stage: 1),
      }
      ..roguelikeCounters.addAll({'prideCount': 2, 'adventCount': 2});
    final stable = setup();
    expect(
        resolvePostAnimationDialogue(stable, 'class', forceIfOpportunity: true)
            .sceneId,
        'if_pride_stage2');
    final equipped = setup()..equippedItemIds = ['ai_membership'];
    expect(
        resolvePostAnimationDialogue(equipped, 'class',
                forceIfOpportunity: true)
            .sceneId,
        'if_advent_stage2');
  });

  test('planner boost takes precedence over higher progress and affinity', () {
    final run = CampusRun.fresh(34, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..energy = 35
      ..ownedItemIds = ['time_block_planner', 'noise_cancelling_headphones']
      ..equippedItemIds = ['noise_cancelling_headphones']
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 1),
        'greed': IfRouteProgress(stage: 1),
      }
      ..roguelikeCounters.addAll({
        'prideCount': 8,
        'plannerAcademicWeeks': 1,
      });
    expect(campusPlannerIfBoost(run, 'greed'), isTrue);
    expect(
        resolvePostAnimationDialogue(run, 'class', forceIfOpportunity: true)
            .sceneId,
        'if_greed_stage2');
  });

  test('IF affinities have valid route IDs and are equipment-only', () {
    final run = CampusRun.fresh(2);
    for (final item in campusItemsById.values) {
      final route = item.ifAffinityRouteId;
      if (route == null) continue;
      expect(campusIfRoutesById, contains(route), reason: item.id);
      expect(item.isConsumable, isFalse, reason: item.id);
      run.ownedItemIds.add(item.id);
      run.equippedItemIds = [];
      expect(ItemModifierPipeline.forRun(run).ifAffinityMultiplier(route), 1);
      run.equippedItemIds = [item.id];
      expect(ItemModifierPipeline.forRun(run).ifAffinityMultiplier(route),
          closeTo(1.15, .001),
          reason: item.id);
    }
    run.equippedItemIds = ['campus_skateboard', 'electric_scooter'];
    expect(ItemModifierPipeline.forRun(run).ifAffinityMultiplier('wanderer'),
        closeTo(1.30, .001));
  });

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

  test(
      'Fail-fast guards throw StateError on unknown config instead of silent fallback',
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
    expect(
        campusSceneSpec(_sceneTask('peerMeal:1:zhou:stalls',
                sceneKey: 'peerMeal:stalls'))
            .setting,
        CampusSetting.foodCart);

    expect(
      () => campusSceneSpec(_sceneTask('outing:99')),
      throwsStateError,
    );
    expect(
        campusSceneSpec(
                _sceneTask('outing:5', sceneKey: 'outing:friendPhotoShow'))
            .setting,
        CampusSetting.gallery);

    expect(
      () => CampusFallbackPolicy.failMissingConfig('test', 'missing key'),
      throwsStateError,
    );
  });

  test(
      'Weekly extra events reserve at least one fresh slot even with full carried backlog',
      () {
    final run = CampusRun.fresh(99, campaignWeeks: 24)
      ..totalWeekPlayed = 5
      ..sessionIndex = 1
      ..weekInSession = 5;
    final cap = weeklyExtraEventCap(run);
    expect(cap, 6);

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

  test('activity tags keep legacy ids while exposing shared domains', () {
    expect(
      campusActivityDomainFor('meal', sceneSource: 'peerMeal'),
      CampusActivityDomain.social,
    );
    expect(
      campusActivityDomainFor('meal', sceneSource: 'campusBreakfast'),
      CampusActivityDomain.life,
    );
    expect(
      campusActivityDomainFor('meal', sceneSource: 'noodlePickup'),
      CampusActivityDomain.life,
    );
    expect(campusActivityDomainFor('dateMeet'), CampusActivityDomain.social);
    expect(campusActivityTagFor(actionId: 'research').labelZh, '日常');
    expect(
      campusActivityTagFor(actionId: 'research', isStory: true).labelZh,
      '剧情推进',
    );
  });

  test('academic year gates advanced events while experience boosts weight',
      () {
    final run = CampusRun.fresh(231, campaignWeeks: 7)
      ..majorId = 'behavioral'
      ..totalWeekPlayed = 1;
    final invite = campusExtraEventsById['reaction_time_calibration']!;
    final research = campusExtraEventsById['ev_outlier']!;
    expect(invite.isEligible(run), isFalse);
    expect(research.isEligible(run), isFalse);
    final inviteWeight = campusEventDrawWeight(run, invite);
    final researchWeight = campusEventDrawWeight(run, research);
    run.roguelikeCounters['socialActionCount'] = 1;
    expect(invite.isEligible(run), isFalse);
    expect(campusEventDrawWeight(run, invite), greaterThan(inviteWeight));
    run.totalWeekPlayed = 3;
    expect(invite.isEligible(run), isTrue);
    run.roguelikeCounters['researchActionCount'] = 1;
    expect(research.isEligible(run), isFalse);
    expect(campusEventDrawWeight(run, research), greaterThan(researchWeight));
    run.totalWeekPlayed = 5;
    expect(research.isEligible(run), isTrue);
  });

  test('daily activity does not consume a ready network milestone', () {
    final run = CampusRun.fresh(232)
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    recordCampusNetworkInteraction(run, 'dormCoop', points: 25);
    final daily = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'class',
      sceneSource: 'gcc',
      suppressStoryMilestone: true,
    );
    expect(daily.sceneId, 'regular:gcc');
    final story = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'social',
      sceneSource: 'peerMeal',
      forceIfOpportunity: true,
    );
    expect(story.sceneId, startsWith('network_milestone:'));
  });

  test('dual planner boosts greed only after every bonus AP goes to study', () {
    final run = CampusRun.fresh(301)
      ..totalWeekPlayed = 3
      ..energy = 40
      ..ownedItemIds = ['time_block_planner', 'dual_core_schedule']
      ..roguelikeCounters['actionSlot'] = 6;

    final first = resolvePostAnimationDialogue(
      run,
      'gcc',
      rng: const _FixedRandom(.99),
    );
    expect(_hasHook(first.choices, 'greed'), isFalse);

    run.roguelikeCounters['actionSlot'] = 7;
    final second = resolvePostAnimationDialogue(
      run,
      'lab',
      rng: const _FixedRandom(.70),
    );
    expect(_hasHook(second.choices, 'greed'), isTrue);
    expect(run.roguelikeCounters['plannerAcademicWeeks'], 1);
  });

  test('planner study pattern raises greed Stage 2 chance', () {
    final run = CampusRun.fresh(302)
      ..totalWeekPlayed = 3
      ..energy = 40
      ..ownedItemIds = ['time_block_planner']
      ..roguelikeCounters['actionSlot'] = 6;
    resolvePostAnimationDialogue(run, 'gcc', rng: const _FixedRandom(.99));

    run
      ..totalWeekPlayed = 10
      ..ifProgress = {'greed': IfRouteProgress(stage: 1)}
      ..lockedIfRouteId = 'greed';
    final stage2 = resolvePostAnimationDialogue(
      run,
      'baseline',
      rng: const _FixedRandom(.90),
    );
    expect(stage2.sceneId, 'if_greed_stage2');
  });

  test('repeated high-energy bonus AP leisure boosts sloth', () {
    final run = CampusRun.fresh(303)
      ..totalWeekPlayed = 3
      ..energy = 85
      ..ownedItemIds = ['time_block_planner']
      ..roguelikeCounters['actionSlot'] = 6;
    final first = resolvePostAnimationDialogue(
      run,
      'lessonOffline',
      rng: const _FixedRandom(.99),
    );
    expect(_hasHook(first.choices, 'sloth'), isFalse);

    run
      ..totalWeekPlayed = 4
      ..roguelikeCounters['actionSlot'] = 6;
    final second = resolvePostAnimationDialogue(
      run,
      'lessonOffline',
      rng: const _FixedRandom(.70),
    );
    expect(_hasHook(second.choices, 'sloth'), isTrue);
    expect(run.roguelikeCounters['plannerLeisureExtraTotal'], 2);
  });
}
