import 'dart:math';

import '../models/campus_run.dart';
import 'campus_balance_config.dart';
import '../events/event_registry.dart';
import 'campus_shop_engine.dart';
import 'campus_task_board.dart';
import 'campus_weekly_class.dart';
import 'campus_gameplay_action_rules.dart';
import 'campus_gameplay_models.dart';
import 'campus_gameplay_week_progression.dart';

abstract final class CampusWeekSettlement {
  static int actionsTakenThisWeek(CampusRun run) =>
      max(0, run.counters.actionSlot - 1);

  static bool isDeepRestEligible(CampusRun run) =>
      actionsTakenThisWeek(run) <= CampusBalanceConfig.deepRestMaxActions;

  static int exhaustedRecoveryPreview(CampusRun run) {
    final cap = CampusActionRules.energyMaxForRun(run);
    final recovered =
        (cap * CampusBalanceConfig.exhaustedRecoveryRatio).round();
    return min(cap, max(CampusBalanceConfig.exhaustedRecoveryFloor, recovered));
  }

  static int restEnergyPreview(CampusRun run, {int? energyBeforeRest}) {
    final energy = energyBeforeRest ?? run.energy;
    final cap = CampusActionRules.energyMaxForRun(run);
    if (isDeepRestEligible(run)) return cap;
    final base = ItemModifierPipeline.forRun(run).restRecovery(
        baseRecovery: CampusBalanceConfig.normalRestBaseRecovery,
        traitId: run.traitId,
        currentSeasonPlan: run.currentSeasonPlan,
        isWeekend: true);
    final ratio = cap > 0 ? (energy / cap).clamp(0.0, 1.0) : 0.0;
    final linearGain = (base *
            (CampusBalanceConfig.normalRestRecoveryBaseFactor +
                CampusBalanceConfig.normalRestRecoveryEnergyRatioSlope * ratio))
        .round();
    return min(
        cap,
        energy +
            linearGain +
            CampusShopEngine.ownedPacingUpgradeModifier(
                run, 'weeklyRestBonus'));
  }

  /// Academic change applied by week settlement without study activity.
  static int missedStudyLoss(CampusRun run, {int? currentAcademic}) {
    if ((run.roguelikeCounters[CampusWeeklyClassEngine.studyActivityKey] ?? 0) >
        0) {
      return 0;
    }
    final penalty = run.counters.missedStudyWeeks >= 1
        ? CampusBalanceConfig.missedStudyRepeatPenalty
        : CampusBalanceConfig.missedStudyFirstPenalty;
    return min(currentAcademic ?? run.academic, penalty);
  }

  static RoguelikeAdvanceResult settle(
    CampusRun run, {
    required bool exhausted,
    int additionalCompletedActions = 0,
  }) {
    final settledWeek = run.totalWeekPlayed;
    final actionsTaken = actionsTakenThisWeek(run) + additionalCompletedActions;
    final missedDeadline = hasMissedCampusExtraEventDeadline(run, settledWeek);
    final endingEnergy = run.energy;
    final comboBefore = run.flowCombo;
    final energyMax = CampusActionRules.energyMaxForRun(run);
    final earlyRest = !exhausted && isDeepRestEligible(run);
    if (exhausted) {
      run
        ..energy = exhaustedRecoveryPreview(run)
        ..flowCombo = run.flowCombo > 0 ? (run.flowCombo + 1) ~/ 2 : 0
        ..counters.wellRestedActions = null;
      run.roguelikeCounters
        ..update(
          'dormMushroomProgress',
          (value) => value + 1,
          ifAbsent: () => 1,
        )
        ..update(
          'emergencyRecoveryCount',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
    } else {
      const comboDecay = CampusSparkAndTaskBalance.weeklyRestFlowComboDecay;
      if (earlyRest) {
        run
          ..energy = energyMax
          ..flowCombo = max(0, run.flowCombo - comboDecay)
          ..counters.wellRestedActions =
              CampusBalanceConfig.wellRestedActionCount;
      } else {
        run
          ..energy = restEnergyPreview(run)
          ..flowCombo = max(0, run.flowCombo - comboDecay)
          ..counters.wellRestedActions = null;
      }
    }
    run.roguelikeCounters
      ..['lastWeekEndReason'] = exhausted
          ? 3
          : earlyRest
              ? 1
              : 2
      ..['lastWeekEndingEnergy'] = endingEnergy
      ..['lastWeekRestoredEnergy'] = run.energy
      ..['lastWeekEnergyRecoveryDelta'] = run.energy - endingEnergy
      ..['lastWeekEarlyRestSpark'] = earlyRest ? 1 : 0;
    run.counters.weekStartEnergy = run.energy;

    final pacing = CampusWeekProgression.advanceWeek(
      sessionIndex: run.sessionIndex,
      weekInSession: run.weekInSession,
      totalWeekPlayed: run.totalWeekPlayed,
      currentActionSlot: run.counters.actionSlot,
      campaignWeeks: run.campaignWeeks,
    );
    run
      ..sessionIndex = pacing.sessionIndex
      ..weekInSession = pacing.weekInSession
      ..totalWeekPlayed = pacing.totalWeekPlayed;
    run.counters.actionSlot = pacing.nextActionSlot;
    final counters = run.roguelikeCounters;
    final missedStudy = missedStudyLoss(run);
    final attendedThisWeek = CampusWeeklyClassEngine.attendedCount(run);
    final studiedThisWeek =
        (counters.remove(CampusWeeklyClassEngine.studyActivityKey) ?? 0) > 0;
    counters.remove(CampusWeeklyClassEngine.attendanceCountKey);
    run.counters.attendanceStreak = studiedThisWeek && !missedDeadline
        ? run.counters.attendanceStreak + 1
        : 0;
    if (!studiedThisWeek) {
      final missed = run.counters.missedStudyWeeks + 1;
      run.counters.missedStudyWeeks = missed;
      run.academic -= missedStudy;
    } else {
      run.counters.missedStudyWeeks = 0;
    }
    counters
      ..['lastWeekMissedStudyDelta'] =
          studiedThisWeek ? 0 : -missedStudy
      ..['lastWeekAllowanceDelta'] = pacing.allowanceGranted;
    if ((counters.remove('researchActionsThisWeek') ?? 0) >=
        CampusBalanceConfig.intensiveResearchWeeklyActionsThreshold) {
      counters.update('intensiveResearchWeeks', (value) => value + 1,
          ifAbsent: () => 1);
    }
    if (earlyRest) {
      counters.update('wellRestedWeeks', (value) => value + 1,
          ifAbsent: () => 1);
    }
    for (final buff in WeeklyClassBuff.values) {
      run.roguelikeCounters.remove(buff.key);
    }
    CampusShopEngine.refreshWeeklyOffers(run);
    run.roguelikeCounters.remove('weekRecapSeen');
    run.roguelikeCounters..['weekendShopPromptPending'] = 1..remove('weekRecapSeen');
    if (run.roguelikeCounters.remove('weekHadNonAcademic') == null) {
      run.roguelikeCounters.update(
        'academicOnlyWeeks',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    } else {
      run.roguelikeCounters['academicOnlyWeeks'] = 0;
    }
    if (pacing.campaignComplete) {
      run
        ..flowCombo = 0
        ..taskBoard = []
        ..lockedTaskCard = null;
    } else {
      CampusTaskBoardEngine.resetForNewWeek(run);
      ensureWeeklyExtraEventsScheduled(run);
    }
    if (pacing.allowanceGranted > 0) {
      CampusActionRules.applyMoneyDelta(run, pacing.allowanceGranted,
          countAsEarned: false);
    }
    void recordWeeklyDelta(
        String startKey, String deltaKey, int currentValue) {
      final startValue = counters[startKey];
      if (startValue == null) {
        counters.remove(deltaKey);
      } else {
        counters[deltaKey] = currentValue - startValue;
      }
    }

    counters
      ..['lastSettledWeek'] = settledWeek
      ..['lastWeekSettledWeek'] = settledWeek
      ..['lastWeekFlowComboDelta'] = run.flowCombo - comboBefore
      ..['lastWeekPostSettlementFlowCombo'] = run.flowCombo
      ..['lastWeekActionsTaken'] = actionsTaken
      ..['lastWeekClassesAttended'] = attendedThisWeek
      ..['lastWeekMissedDeadline'] = missedDeadline ? 1 : 0;
    recordWeeklyDelta(
        'weeklyRewardStart:academic', 'lastWeekAcademicDelta', run.academic);
    recordWeeklyDelta(
        'weeklyRewardStart:tech', 'lastWeekTechDelta', run.tech);
    recordWeeklyDelta(
        'weeklyRewardStart:social', 'lastWeekSocialDelta', run.social);
    recordWeeklyDelta(
        'weeklySummaryStart:money', 'lastWeekMoneyDelta', run.money - pacing.allowanceGranted);
    if (pacing.requiresCourseSelection) {
      run.completedCourseIds.addAll(run.enrolledCourseIds);
      run.counters.courseSelectionRequired = true;
    }
    if (pacing.campaignComplete) {
      run.completedCourseIds.addAll(run.enrolledCourseIds);
      run
        ..phase = CampusPhase.finale
        ..roguelikeCounters['campaignComplete'] = 1;
    }
    return pacing;
  }
}
