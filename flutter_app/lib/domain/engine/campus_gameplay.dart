import 'dart:math';

import '../events/event_registry.dart';
import '../models/campus_action_error.dart';
import '../models/campus_run.dart';
import 'campus_balance_config.dart';
import 'campus_fallback_policy.dart';
import 'campus_gameplay_action_rules.dart';
import 'campus_gameplay_models.dart';
import 'campus_gameplay_week_progression.dart';
import 'campus_task_board.dart';

class CampusRoguelikeEngine {
  // Legacy pacing constants remain public for source compatibility. The live
  // roguelike loop is energy-driven and no longer ends a week at this limit.
  static const baseActionPointsPerWeek = 5;
  static const maxActionPointsPerWeek = 7;
  // Kept as a source-compatible name for callers that only need the new-run
  // baseline. Runtime pacing must use [weeklyActionPointLimit].
  static const actionSlotsPerWeek = baseActionPointsPerWeek;
  static const curatedCardsPerWeek = 6;
  /// Seamlessly continues a completed 7-week sprint into the 24-week campaign
  /// while keeping all stats, items, relationships, memories, and IF progress.
  static void extendSprintToFullCampaign(CampusRun run) {
    if (run.campaignWeeks >= CampusWeekProgression.totalCampaignWeeks) return;
    if (run.campaignWeeks != CampusWeekProgression.sprintCampaignWeeks ||
        run.phase != CampusPhase.finale ||
        run.totalWeekPlayed != run.campaignWeeks) {
      throw const CampusActionError(
        'Finish the seven-week sprint before continuing to the full campaign.',
        '完成七周快局后才能继续长线。',
      );
    }
    run
      ..campaignWeeks = CampusWeekProgression.totalCampaignWeeks
      ..sessionIndex = 2
      ..weekInSession = 4
      ..totalWeekPlayed = CampusActionRules.sprintTransitionStartWeek
      ..phase = CampusPhase.plan
      ..scheduledRandomEventWeek = 0
      ..scheduledRandomEventIds = [];
    run.roguelikeCounters.removeWhere((key, _) =>
        key == 'weekendShopPromptPending' ||
        key == 'weekRecapSeen' ||
        key == 'lastSettledWeek' ||
        key.startsWith('lastWeek'));
    run.roguelikeCounters
      ..['campaignComplete'] = 0
      ..['extendedFromSprint'] = 1
      ..['sprintCompleted'] = 1;
    run.counters
      ..actionSlot = 1
      ..courseSelectionRequired = true;
    CampusTaskBoardEngine.resetForNewWeek(run);
    ensureWeeklyExtraEventsScheduled(run);
  }

  static const deepRestMaxActions = CampusBalanceConfig.deepRestMaxActions;
  static const normalRestBaseRecovery =
      CampusBalanceConfig.normalRestBaseRecovery;
  static const exhaustedRecoveryRatio =
      CampusBalanceConfig.exhaustedRecoveryRatio;
  static const exhaustedRecoveryFloor =
      CampusBalanceConfig.exhaustedRecoveryFloor;
  static const wellRestedActionCount =
      CampusBalanceConfig.wellRestedActionCount;
  static const lowEnergyHookRouteIds = {
    'sloth',
    'galaxy_railway',
    'wrath',
  };

  static int weeklyActionPointLimit(CampusRun run) => baseActionPointsPerWeek;

  static RoguelikeStats initialStatsForTrait(String traitId) {
    final cfg = campusTraitConfigFor(traitId);
    return RoguelikeStats(
      academic: cfg.initialAcademic,
      energy: cfg.initialEnergy,
      tech: cfg.initialTech,
      social: cfg.initialSocial,
      money: cfg.initialMoney,
    );
  }

  static void initializeNewRun(CampusRun run) {
    final stats = initialStatsForTrait(run.traitId);
    run.counters.weekStartEnergy = stats.energy;
    run.roommateBySession.putIfAbsent(1, () => 'roommate');
    run
      ..academic = stats.academic
      ..energy = stats.energy
      ..tech = stats.tech
      ..social = stats.social
      ..money = run.campaignWeeks == CampusWeekProgression.sprintCampaignWeeks
          ? stats.money + CampusBalanceConfig.sprintStartingMoneyBonus
          : stats.money;
    CampusTaskBoardEngine.ensureBoard(run);
    ensureWeeklyExtraEventsScheduled(run);
  }

  static int positiveStatGain({
    required String stat,
    required int baseGain,
    required int currentValue,
    required int energyBeforeAction,
    required String traitId,
    String? currentSeasonPlan,
    bool isRegularSmallAction = true,
    double externalMultiplier = 1,
    double performanceMultiplier = 1,
    double growthChanceBonus = 0,
    Random? rng,
  }) {
    if (baseGain <= 0) return baseGain;
    final profile = CampusActionRules.modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    final statMultiplier = switch (stat) {
      'academic' => profile.academicMultiplier,
      'tech' => profile.techMultiplier,
      'social' => profile.socialMultiplier,
      'money' => profile.moneyMultiplier,
      _ => 1.0,
    };
    final adjusted =
        baseGain * statMultiplier * externalMultiplier * performanceMultiplier;
    return CampusBalanceConfig.resolvePositiveDelta(adjusted);
  }

  static int moneyGain({
    required int baseGain,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseGain <= 0) return baseGain;
    final profile = CampusActionRules.modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseGain * profile.moneyMultiplier * externalMultiplier).round();
  }

  static int energyCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseCost <= 0) return 0;
    final profile = CampusActionRules.modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseCost * profile.energyCostMultiplier * externalMultiplier)
        .ceil();
  }

  static int restRecovery({
    required int baseRecovery,
    required String traitId,
    String? currentSeasonPlan,
    bool isWeekend = false,
    int externalBonus = 0,
  }) {
    final profile = CampusActionRules.modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return baseRecovery +
        profile.restRecoveryBonus +
        (isWeekend ? profile.weekendRecoveryBonus : 0) +
        externalBonus;
  }

  static int socialCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseCost <= 0) return 0;
    final profile = CampusActionRules.modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseCost * profile.socialCostMultiplier * externalMultiplier)
        .ceil();
  }

  static Map<String, double> dialogueHookWeightMultipliers(int energy) =>
      Map.unmodifiable({
        for (final routeId in lowEnergyHookRouteIds)
          routeId: energy <= exhaustedRecoveryFloor
              ? CampusIfRouteBalance.lowEnergyHookWeightMultiplier
              : 1.0,
      });

  static double ifRouteTriggerChance({
    required double baseChance,
    required int routeStage,
    String? currentSeasonPlan,
  }) {
    final boundedBase = baseChance.clamp(0.0, 1.0);
    if (currentSeasonPlan == 'bored_of_routine' && routeStage == 2) {
      return campusSeasonPlanConfigs['bored_of_routine']
              ?.activeIfStage2Chance ??
          CampusFallbackPolicy.failMissingConfig(
            'ifRoute.stage2Chance',
            'Missing activeIfStage2Chance for season plan "bored_of_routine"',
          );
    }
    return boundedBase;
  }

  static double gpaForAcademic(int academic) {
    final bounded = academic.clamp(0, CampusBalanceConfig.gpaAcademicScaleMax);
    return min(
      CampusBalanceConfig.gpaMax,
      CampusBalanceConfig.gpaMin +
          bounded /
              CampusBalanceConfig.gpaAcademicScaleMax *
              CampusBalanceConfig.gpaRange,
    );
  }
}
