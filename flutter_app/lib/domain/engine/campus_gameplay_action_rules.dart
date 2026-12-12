import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_achievement_engine.dart';
import 'campus_balance_config.dart';
import 'campus_fallback_policy.dart';
import 'campus_gameplay_models.dart';
import 'campus_shop_engine.dart';
import 'campus_weekly_class.dart';
import 'major_catalog.dart';

abstract final class CampusActionRules {
  static String weeklyEventDoneKey(String actionId, String sceneSource) =>
      'weeklyEventDone:$actionId:$sceneSource';

  static bool weeklyEventDone(CampusRun run, String actionId, String source) =>
      run.roguelikeCounters[weeklyEventDoneKey(actionId, source)] ==
      run.totalWeekPlayed;

  /// Returns whether [choice] under [actionId] should settle only its own
  /// authored effects—skipping base action payouts, action counters, Spark
  /// rolls, task board completions, and drops.
  static bool usesChoiceOnlyRewards({
    required String? actionId,
    required bool storyChoiceOnlyRewards,
    required DialogueChoice choice,
  }) {
    if (storyChoiceOnlyRewards || choice.choiceOnlyRewards) return true;
    final choiceMoneyDelta =
        choice.moneyDelta + (choice.statDeltas['money'] ?? 0);
    // A spending choice inside a work action cannot simultaneously pay base
    // work wages, count as a work shift, or complete work task cards.
    if (actionId == 'work' && choiceMoneyDelta < 0) return true;
    return false;
  }
  /// Unified money mutation entry point with non-negative floor clamp and
  /// consistent `totalMoneyEarned` tracking (set `countAsEarned: false` for refunds).
  static int applyMoneyDelta(
    CampusRun run,
    int delta, {
    bool countAsEarned = true,
  }) {
    if (delta == 0) return 0;
    final before = run.money;
    final next = max(0, before + delta);
    final actual = next - before;
    run.money = next;
    if (countAsEarned && actual > 0) {
      run.totalMoneyEarned += actual;
    }
    return actual;
  }

  static bool spendMoney(CampusRun run, int cost) {
    if (cost < 0) return false;
    if (cost == 0) return true;
    if (run.money < cost) return false;
    run.money -= cost;
    return true;
  }

  static const lightActionEnergyCost =
      CampusBalanceConfig.lightActionEnergyCost;
  static const heavyActionEnergyCost =
      CampusBalanceConfig.heavyActionEnergyCost;
  static const sprintTransitionStartWeek =
      CampusBalanceConfig.sprintTransitionStartWeek;
  static const sprintTransitionEndWeek =
      CampusBalanceConfig.sprintTransitionEndWeek;
  static const sprintTransitionMultiplier =
      CampusBalanceConfig.sprintTransitionMultiplier;

  static bool isSprintTransitionWeek(CampusRun run) =>
      CampusFallbackPolicy.counterOrZero(
            run.roguelikeCounters,
            'extendedFromSprint',
          ) ==
          1 &&
      run.totalWeekPlayed >= sprintTransitionStartWeek &&
      run.totalWeekPlayed <= sprintTransitionEndWeek;

  static double sprintTransitionGainMultiplier(CampusRun run) =>
      isSprintTransitionWeek(run) ? sprintTransitionMultiplier : 1.0;

  static const mealRecoveryEnergy = CampusBalanceConfig.mealRecoveryEnergy;
  static const mealRecoveryHintThreshold =
      CampusBalanceConfig.mealRecoveryHintThreshold;
  static const weeklyRecoveryMeals = CampusBalanceConfig.weeklyRecoveryMeals;

  static int recoveryMealsUsed(CampusRun run) =>
      run.roguelikeCounters['recoveryMealWeek'] == run.totalWeekPlayed
          ? CampusFallbackPolicy.counterOrZero(
              run.roguelikeCounters,
              'recoveryMealsUsed',
            )
          : 0;

  static bool canUseRecoveryMeal(CampusRun run, CampusRecoveryMeal meal) =>
      meal != CampusRecoveryMeal.other &&
      recoveryMealsUsed(run) < weeklyRecoveryMeals;

  static int recoveryMealPrice(CampusRun run, CampusRecoveryMeal meal) =>
      canUseRecoveryMeal(run, meal) ? meal.price : 0;

  /// Multiplier on class energy cost derived from enrolled courses' workload (1..5).
  static double classWorkloadEnergyMultiplier(CampusRun run) {
    if (run.enrolledCourseIds.isEmpty) return 1.0;
    final total = run.enrolledCourseIds
        .fold<int>(0, (sum, id) => sum + courseWorkload(id));
    final avg = total / run.enrolledCourseIds.length;
    return (1.0 +
            (avg - CampusBalanceConfig.courseWorkloadMidpoint) *
                CampusBalanceConfig.courseWorkloadSlope)
        .clamp(CampusBalanceConfig.courseWorkloadMinMultiplier,
            CampusBalanceConfig.courseWorkloadMaxMultiplier);
  }

  /// High academic/tech mastery lowers the energy cost of matching heavy actions.
  static int masteryEnergyDiscount(CampusRun run, String actionId) {
    final stat = switch (actionId) {
      'class' => run.academic,
      'research' => run.tech,
      'work' => max(run.academic, run.tech),
      _ => -1,
    };
    if (stat < 0) return 0;
    final isSprint =
        run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks;
    final tier2 = CampusBalanceConfig.masteryTier2ThresholdFor(sprint: isSprint);
    if (stat >= tier2) {
      return actionId == 'work'
          ? CampusBalanceConfig.masteryWorkTier2Discount
          : CampusBalanceConfig.masteryAcademicResearchTier2Discount;
    }
    final tier1 = CampusBalanceConfig.masteryTier1ThresholdFor(sprint: isSprint);
    return stat >= tier1 ? CampusBalanceConfig.masteryTier1Discount : 0;
  }

  /// Progressive energy surcharge once a single week exceeds the soft action
  /// threshold, keeping late-game surge turns thrilling without infinite loops.
  static int weeklyFatigueSurcharge(CampusRun run) {
    final actionsTaken = max(0, run.counters.actionSlot - 1);
    final excess = actionsTaken - CampusBalanceConfig.weeklyFatigueSoftThreshold;
    if (excess < 0) return 0;
    final baseSurcharge =
        (excess + 1) * CampusBalanceConfig.weeklyFatigueEnergyStep;
    final steepExcess =
        actionsTaken - CampusBalanceConfig.weeklyFatigueSteepThreshold;
    return steepExcess < 0 ? baseSurcharge : baseSurcharge + (steepExcess + 1);
  }

  /// Energy charged by the action itself, before dialogue effects or recovery.
  static int actionEnergyCost(
    CampusRun run,
    String actionId, {
    ItemModifierPipeline? pipeline,
    CampusRecoveryMeal meal = CampusRecoveryMeal.other,
  }) {
    if (actionId == 'rest' ||
        (actionId == 'meal' && canUseRecoveryMeal(run, meal))) {
      return 0;
    }
    final baseCost = switch (actionId) {
      'class' =>
        (heavyActionEnergyCost * classWorkloadEnergyMultiplier(run)).round(),
      'research' || 'work' => heavyActionEnergyCost,
      'social' || 'club' || 'meal' || 'life' =>
        lightActionEnergyCost,
      _ => CampusFallbackPolicy.failMissingConfig(
          'actionRules.energyCost',
          'Unknown actionId "$actionId"',
        ),
    };
    final discounted = max(
      CampusBalanceConfig.minActionEnergyCost,
      discountedEnergyCost(run, baseCost, pipeline: pipeline) -
          masteryEnergyDiscount(run, actionId),
    );
    final afterLab = actionId == 'research' &&
            WeeklyClassBuff.practice.remaining(run) > 0
        ? max(CampusBalanceConfig.minActionEnergyCost,
            discounted - WeeklyClassBuff.labEnergyDiscount)
        : discounted;
    return afterLab + weeklyFatigueSurcharge(run);
  }

  static int discountedEnergyCost(
    CampusRun run,
    int baseCost, {
    ItemModifierPipeline? pipeline,
  }) {
    final base = (pipeline ?? ItemModifierPipeline.forRun(run)).energyCost(
      baseCost: baseCost,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    return max(0, base);
  }

  static int energyMaxForRun(CampusRun run) {
    final profile = modifierProfile(
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    return (profile.energyMax +
                CampusShopEngine.ownedPacingUpgradeModifier(run, 'energyMax'))
            .clamp(1, CampusBalanceConfig.energyCapMaxBeforeAchievements) +
        AchievementBonusSnapshot.fromRun(run)
            .points(AchievementBonusKind.energyMax);
  }

  static RoguelikeModifierProfile modifierProfile({
    required String traitId,
    String? currentSeasonPlan,
  }) {
    final trait = campusTraitConfigFor(traitId);
    CampusSeasonPlanConfig? plan;
    if (currentSeasonPlan != null) {
      plan = campusSeasonPlanConfigs[currentSeasonPlan];
      if (plan == null) {
        CampusFallbackPolicy.failMissingConfig(
          'actionRules.seasonPlan',
          'Unknown currentSeasonPlan "$currentSeasonPlan"',
        );
      }
    }
    final academicMultiplier =
        trait.academicMultiplier * (plan?.academicMultiplier ?? 1.0);
    final techMultiplier = trait.techMultiplier * (plan?.techMultiplier ?? 1.0);
    final socialMultiplier =
        trait.socialMultiplier * (plan?.socialMultiplier ?? 1.0);
    final moneyMultiplier =
        trait.moneyMultiplier * (plan?.moneyMultiplier ?? 1.0);
    final energyCostMultiplier =
        trait.energyCostMultiplier * (plan?.energyCostMultiplier ?? 1.0);
    final socialCostMultiplier = trait.socialCostMultiplier;
    final restRecoveryBonus = plan?.restRecoveryBonus ?? 0;
    final weekendRecoveryBonus = trait.weekendRecoveryBonus;
    final energyMax = trait.energyMax;

    return RoguelikeModifierProfile(
      academicMultiplier: academicMultiplier,
      techMultiplier: techMultiplier,
      socialMultiplier: socialMultiplier,
      moneyMultiplier: moneyMultiplier,
      energyCostMultiplier: energyCostMultiplier,
      socialCostMultiplier: socialCostMultiplier,
      restRecoveryBonus: restRecoveryBonus,
      weekendRecoveryBonus: weekendRecoveryBonus,
      energyMax: energyMax,
    );
  }

  static bool isAcademicAction(String actionId) =>
      actionId == 'class' || actionId == 'research';

  static bool usesNotesBoost(CampusRun run, String actionId) =>
      isAcademicAction(actionId) && WeeklyClassBuff.notes.remaining(run) > 0;

  static bool isSimplePaidMeal(
          String actionId, int price, CampusRecoveryMeal meal) =>
      actionId == 'meal' &&
      price > 0 &&
      (meal == CampusRecoveryMeal.canteen ||
          meal == CampusRecoveryMeal.breakfast);
}
