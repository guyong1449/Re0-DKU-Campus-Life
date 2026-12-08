import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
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
    expect(CampusRoguelikeEngine.isSprintTransitionWeek(run), isTrue);
    expect(CampusRoguelikeEngine.sprintTransitionGainMultiplier(run), 0.75);

    run.totalWeekPlayed = 11;
    expect(CampusRoguelikeEngine.isSprintTransitionWeek(run), isTrue);
    run.totalWeekPlayed = 12;
    expect(CampusRoguelikeEngine.isSprintTransitionWeek(run), isFalse);
    expect(CampusRoguelikeEngine.sprintTransitionGainMultiplier(run), 1.0);
  });

  test('weekly extra event cap starts at 3 and upgrades to 4 and 5 via shop',
      () {
    final run = CampusRun(202)
      ..totalWeekPlayed = 6
      ..money = 1000;
    expect(weeklyExtraEventCap(run), 3);

    final offers1 = CampusShopEngine.refreshWeeklyOffers(run, seed: 11);
    expect(offers1.map((i) => i.id), contains('campus_radar_pass'));
    expect(CampusShopEngine.purchase(run, 'campus_radar_pass'), isTrue);
    expect(weeklyExtraEventCap(run), 4);
    expect(run.equippedItemIds, contains('campus_radar_pass'));

    final offers2 = CampusShopEngine.refreshWeeklyOffers(run, seed: 12);
    expect(offers2.map((i) => i.id), contains('multithread_calendar'));
    expect(CampusShopEngine.purchase(run, 'multithread_calendar'), isTrue);
    expect(weeklyExtraEventCap(run), 5);
    expect(run.equippedItemIds, contains('multithread_calendar'));

    run
      ..scheduledRandomEventWeek = 0
      ..scheduledRandomEventIds = [];
    final scheduled =
        campusExtraEventsForWeek(run, week: 6, rng: const _ZeroRandom());
    expect(scheduled.length, inInclusiveRange(4, 5));
  });

  test('multiple IF routes complete Stage 3 and return to main story', () {
    final run = CampusRun(303)
      ..totalWeekPlayed = 18
      ..academic = 195
      ..tech = 170
      ..social = 100
      ..energy = 40
      ..roguelikeCounters['adventCount'] = 2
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
      ..academic = 360
      ..tech = 320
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

  test('single action completes multiple matching active task cards at once',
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

    CampusRoguelikeEngine.performAction(run, 'research', taskCardId: 1);
    expect(run.roguelikeCounters['lastTasksCompletedCount'], 2);
    expect(run.lockedTaskCard, isNull);
  });
}
