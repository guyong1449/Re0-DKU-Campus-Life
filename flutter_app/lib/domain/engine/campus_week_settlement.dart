import 'dart:math';

import '../models/campus_run.dart';
import 'campus_balance_config.dart';
import 'campus_engine.dart';
import '../events/event_registry.dart';
import 'campus_shop_engine.dart';
import 'campus_task_board.dart';
import 'campus_weekly_class.dart';

abstract final class CampusWeekSettlement {
  static int actionsTakenThisWeek(CampusRun run) =>
      max(0, run.counters.actionSlot - 1);

  static bool isDeepRestEligible(CampusRun run) =>
      actionsTakenThisWeek(run) <= CampusBalanceConfig.deepRestMaxActions;

  static int exhaustedRecoveryPreview(CampusRun run) {
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    final recovered =
        (cap * CampusBalanceConfig.exhaustedRecoveryRatio).round();
    return min(cap, max(CampusBalanceConfig.exhaustedRecoveryFloor, recovered));
  }

  static int restEnergyPreview(CampusRun run, {int? energyBeforeRest}) {
    final energy = energyBeforeRest ?? run.energy;
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    if (isDeepRestEligible(run)) return cap;
    final base = ItemModifierPipeline.forRun(run).restRecovery(
        baseRecovery: CampusBalanceConfig.normalRestBaseRecovery,
        traitId: run.traitId,
        currentSeasonPlan: run.currentSeasonPlan,
        isWeekend: true);
    final ratio = cap > 0 ? (energy / cap).clamp(0.0, 1.0) : 0.0;
    final linearGain = (base * (0.65 + 0.55 * ratio)).round();
    return min(
        cap,
        energy +
            linearGain +
            CampusShopEngine.ownedPacingUpgradeModifier(
                run, 'weeklyRestBonus'));
  }

  /// Academic change applied by week settlement when no class was attended.
  static int missedStudyLoss(CampusRun run, {int? currentAcademic}) {
    if ((run.roguelikeCounters['classThisWeek'] ?? 0) > 0) return 0;
    final penalty = run.counters.missedStudyWeeks >= 1
        ? CampusBalanceConfig.missedStudyRepeatPenalty
        : CampusBalanceConfig.missedStudyFirstPenalty;
    return min(currentAcademic ?? run.academic, penalty);
  }

  static RoguelikeAdvanceResult settle(
    CampusRun run, {
    required bool exhausted,
  }) {
    final settledWeek = run.totalWeekPlayed;
    final missedDeadline = run.pendingExtraEvents.any((pending) =>
        pending.dueWeek <= settledWeek &&
        !run.memories.contains('extraEvent:${pending.eventId}'));
    final endingEnergy = run.energy;
    final energyMax = CampusRoguelikeEngine.energyMaxForRun(run);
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
    } else if (earlyRest) {
      run
        ..energy = energyMax
        ..counters.wellRestedActions =
            CampusBalanceConfig.wellRestedActionCount;
    } else {
      run
        ..energy = restEnergyPreview(run)
        ..counters.wellRestedActions = null;
    }
    run.roguelikeCounters
      ..['lastWeekEndReason'] = exhausted
          ? 3
          : earlyRest
              ? 1
              : 2
      ..['lastWeekEndingEnergy'] = endingEnergy
      ..['lastWeekRestoredEnergy'] = run.energy;
    run.counters.weekStartEnergy = run.energy;

    final pacing = CampusRoguelikeEngine.advanceAfterAction(
      sessionIndex: run.sessionIndex,
      weekInSession: run.weekInSession,
      totalWeekPlayed: run.totalWeekPlayed,
      actionSlot: CampusRoguelikeEngine.baseActionPointsPerWeek,
      campaignWeeks: run.campaignWeeks,
      actionPointLimit: CampusRoguelikeEngine.baseActionPointsPerWeek,
    );
    run
      ..sessionIndex = pacing.sessionIndex
      ..weekInSession = pacing.weekInSession
      ..totalWeekPlayed = pacing.totalWeekPlayed;
    run.counters.actionSlot = pacing.nextActionSlot;
    if (pacing.weekSettled) {
      final counters = run.roguelikeCounters;
      final missedStudy = missedStudyLoss(run);
      final attendedThisWeek = counters.remove('classThisWeek') ?? 0;
      run.counters.attendanceStreak = attendedThisWeek >= 1 && !missedDeadline
          ? run.counters.attendanceStreak + 1
          : 0;
      if (attendedThisWeek == 0) {
        final missed = run.counters.missedStudyWeeks + 1;
        run.counters.missedStudyWeeks = missed;
        run.academic -= missedStudy;
      } else {
        run.counters.missedStudyWeeks = 0;
      }
      if ((counters.remove('researchActionsThisWeek') ?? 0) >= 3) {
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
      run.roguelikeCounters['weekendShopPromptPending'] = 1;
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
    }
    if (pacing.allowanceGranted > 0) {
      CampusRoguelikeEngine.applyMoneyDelta(run, pacing.allowanceGranted,
          countAsEarned: false);
    }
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
