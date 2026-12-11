import 'dart:convert';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

class _ZeroRandom implements Random {
  const _ZeroRandom();
  @override
  bool nextBool() => true;
  @override
  double nextDouble() => 0.0;
  @override
  int nextInt(int max) => 0;
}

void main() {
  test('scheduler rejects sprint extension in the first week of planning',
      () async {
    final catalog = GameCatalog('{"courses":[]}', '[]');
    final save = GameSave()..campus = CampusRun.fresh(101, campaignWeeks: 7);
    const args = {'action': 'roguelikeExtendSprint'};
    final before = jsonEncode(save.toJson());

    await expectLater(
      SchedulerWorker.execute(catalog, save, GameAction.campus, args, 0),
      throwsA(isA<CampusActionError>()),
    );
    expect(jsonEncode(save.toJson()), before);

    expect(
      () => GameEngine(catalog, 0).apply(save, GameAction.campus, args),
      throwsA(isA<CampusActionError>()),
    );
    expect(jsonEncode(save.toJson()), before);
  });

  test('7-week sprint extends seamlessly to 24 weeks with W8-W11 soft landing',
      () {
    final run = CampusRun(101, campaignWeeks: 7)
      ..academic = 82
      ..tech = 70
      ..social = 65
      ..money = 680
      ..totalWeekPlayed = 7
      ..phase = CampusPhase.finale
      ..ownedItemIds = ['time_block_planner']
      ..ifProgress = {'pride': IfRouteProgress(stage: 2)};

    CampusRoguelikeEngine.extendSprintToFullCampaign(run);

    expect(run.campaignWeeks, 24);
    expect(run.totalWeekPlayed, 8);
    expect(run.sessionIndex, 2);
    expect(run.weekInSession, 4);
    expect(run.phase, CampusPhase.plan);
    expect(run.academic, 82);
    expect(run.ownedItemIds, contains('time_block_planner'));
    expect(run.ifProgress['pride']?.stage, 2);
    expect(CampusActionRules.isSprintTransitionWeek(run), isTrue);
    expect(CampusActionRules.sprintTransitionGainMultiplier(run), 0.75);

    final extended = jsonEncode(run.toJson());
    CampusRoguelikeEngine.extendSprintToFullCampaign(run);
    expect(jsonEncode(run.toJson()), extended);

    run.totalWeekPlayed = 11;
    expect(CampusActionRules.isSprintTransitionWeek(run), isTrue);
    run.totalWeekPlayed = 12;
    expect(CampusActionRules.isSprintTransitionWeek(run), isFalse);
    expect(CampusActionRules.sprintTransitionGainMultiplier(run), 1.0);
  });

  test('campus radar pass increases the weekly event cap by one', () {
    final run = CampusRun(202)
      ..totalWeekPlayed = 6
      ..money = 1000;
    final initialCap = weeklyExtraEventCap(run);
    expect(initialCap, campusBaseWeeklyExtraEventCap);

    final offers1 = CampusShopEngine.refreshWeeklyOffers(run, seed: 11);
    expect(offers1.map((i) => i.id), contains('campus_radar_pass'));
    expect(CampusShopEngine.purchase(run, 'campus_radar_pass'), isTrue);
    expect(weeklyExtraEventCap(run), initialCap + 1);
    expect(run.equippedItemIds, contains('campus_radar_pass'));

    run
      ..scheduledRandomEventWeek = 0
      ..scheduledRandomEventIds = [];
    final scheduled =
        campusExtraEventsForWeek(run, week: 6, rng: const _ZeroRandom());
    expect(scheduled.length, inInclusiveRange(initialCap, initialCap + 1));
  });

  test('multiple IF routes complete Stage 3 and return to main story', () {
    final run = CampusRun(303)
      ..totalWeekPlayed = CampusIfRouteBalance.stage3MinWeekFull
      ..academic = CampusIfRouteBalance.prideStage3AcademicFull
      ..tech = CampusIfRouteBalance.adventStage3TechFull
      ..social = CampusIfRouteBalance.prideStage3MaxSocialFull
      ..energy = 40
      ..roguelikeCounters['adventCount'] =
          CampusIfRouteBalance.adventStage3MinCount
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 2),
        'advent': IfRouteProgress(stage: 2),
      };

    final firstS3 = resolvePostAnimationDialogue(
      run,
      'class',
      rng: const _ZeroRandom(),
    );
    expect(firstS3.sceneId, anyOf('if_pride_stage3', 'if_advent_stage3'));
    applyDialogueChoice(run, firstS3, firstS3.choices.first);
    expect(run.enteredIfRouteIds, hasLength(1));
    expect(run.lockedIfRouteId, isNull);

    final secondS3 = resolvePostAnimationDialogue(
      run,
      'research',
      rng: const _ZeroRandom(),
    );
    expect(secondS3.sceneId, anyOf('if_pride_stage3', 'if_advent_stage3'));
    expect(secondS3.sceneId, isNot(firstS3.sceneId));
    applyDialogueChoice(run, secondS3, secondS3.choices.first);
    expect(run.enteredIfRouteIds, hasLength(2));
    expect(run.enteredIfRouteIds, containsAll(['pride', 'advent']));

    // After both IFs finish, player returns to ordinary story dialogue.
    final backToMain = resolvePostAnimationDialogue(
      run,
      'class',
      rng: const _ZeroRandom(),
    );
    expect(backToMain.sceneId, isNot(startsWith('if_')));
  });

  test(
      'composite endings auto-pick primary, keep secondary arcs, and allow switching',
      () {
    final run = CampusRun(404)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = CampusEndingBalance.academicPeakFull
      ..tech = CampusEndingBalance.techPeakFull
      ..social = 110
      ..memories.add('roguelike:lab')
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 3),
        'advent': IfRouteProgress(stage: 3),
      }
      ..enteredIfRouteIds = ['pride', 'advent']
      ..enteredIfRouteId = 'advent';

    final report = evaluateCompositeRoguelikeEnding(run);
    expect(report.primaryEnding.id, 'advent');
    expect(
      report.secondaryArcs.map((e) => e.id),
      containsAll(['if_pride', 'this_war_of_mine', 'dream_within_dream']),
    );

    // Switch primary cover freely.
    run.primaryEndingOverrideId = 'this_war_of_mine';
    final switched = evaluateCompositeRoguelikeEnding(run);
    expect(switched.primaryEnding.id, 'this_war_of_mine');
    expect(
      switched.secondaryArcs.map((e) => e.id),
      containsAll(['advent', 'if_pride', 'dream_within_dream']),
    );

    // All composite endings unlock in AchievementState at once.
    final achievements = AchievementState();
    updateAchievements(achievements, run);
    expect(
      achievements.unlockedEndingIds,
      containsAll(
          ['advent', 'if_pride', 'this_war_of_mine', 'dream_within_dream']),
    );
  });

  test('encrypted_usb opens in year 2 and 85+ stat gain keeps +1 floor', () {
    final usb = campusExtraEventsById['encrypted_usb']!;
    final year2 = CampusRun(505)
      ..sessionIndex = 3
      ..totalWeekPlayed = 9
      ..tech = 40
      ..socialNetwork['senior'] = CampusNetworkNode(level: 2);
    expect(year2.campusActivityYear, 2);
    expect(usb.isEligible(year2), isTrue);

    final gain = CampusRoguelikeEngine.positiveStatGain(
      stat: 'academic',
      baseGain: 3,
      currentValue: 90,
      energyBeforeAction: 50,
      traitId: 'perfect_gpa',
      rng: Random(999),
    );
    expect(gain, greaterThanOrEqualTo(1));
  });

  test('a retired locked card in an old save does not pay task rewards',
      () {
    final run = CampusRun.fresh(606)
      ..energy = 80
      ..taskBoardWeek = 1
      ..taskBoard = [
        const CampusTaskCard(
          id: 1,
          templateId: 'weekly_research',
          actionId: 'research',
          rarity: CampusItemRarity.common,
          offeredWeek: 1,
        ),
      ]
      ..lockedTaskCard = const CampusTaskCard(
        id: 2,
        templateId: 'rare_gpu_night',
        actionId: 'research',
        rarity: CampusItemRarity.rare,
        offeredWeek: 1,
        unlocked: true,
      );

    performCampusAction(run, 'research',
        settlement: const CampusActionSettlement(taskCardId: 1));
    expect(run.roguelikeCounters['lastTasksCompletedCount'], 1);
    expect(run.roguelikeCounters['completedGpuExperiments'], isNull);
    expect(run.lockedTaskCard, isNull);
  });
}
