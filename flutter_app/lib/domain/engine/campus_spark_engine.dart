import 'dart:math';

import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import 'campus_achievement_engine.dart';
import 'campus_balance_config.dart';
import 'campus_shop_engine.dart';

enum RoguelikePerformanceTier { normal, exceptional }

class RoguelikePerformanceResult {
  const RoguelikePerformanceResult({
    required this.tier,
    required this.exceptionalChance,
    this.sparkMultiplier,
    this.sparkContext,
  });

  final RoguelikePerformanceTier tier;
  final double exceptionalChance;
  final double? sparkMultiplier;
  final CampusSparkContext? sparkContext;

  double get gainMultiplier => switch (tier) {
        RoguelikePerformanceTier.normal => 1.0,
        RoguelikePerformanceTier.exceptional => sparkMultiplier ??
            CampusSparkEngine.sparkRewardMultiplier(exceptionalChance),
      };
}

abstract final class CampusSparkEngine {
  static const baseInspirationChance =
      CampusSparkAndTaskBalance.baseInspirationChance;
  static const wellRestedInspirationBonus =
      CampusSparkAndTaskBalance.wellRestedInspirationBonus;
  static const comboInspirationBonus =
      CampusSparkAndTaskBalance.comboInspirationBonus;
  static const sparkMissStreakBonus =
      CampusSparkAndTaskBalance.sparkMissStreakBonus;
  static const sparkHardPityStreak = CampusSparkAndTaskBalance.sparkHardPityStreak;
  static const baseSparkMultiplier =
      CampusSparkAndTaskBalance.baseSparkMultiplier;
  static const maxSparkMultiplier =
      CampusSparkAndTaskBalance.maxSparkMultiplier;

  static int stableActionSeed({
    required int runSeed,
    required int totalWeekPlayed,
    required int actionSlot,
    required String actionId,
  }) {
    var actionCode = 17;
    for (final unit in actionId.codeUnits) {
      actionCode = (actionCode * 37 + unit) & 0x7fffffff;
    }
    return (runSeed * 1000003 +
            totalWeekPlayed * 1009 +
            actionSlot * 97 +
            actionCode) &
        0x7fffffff;
  }

  static bool canRollSpark(String actionId) =>
      actionId != 'rest' && actionId != 'meal';

  /// A dialogue and its associated action share exactly one spark roll.
  static RoguelikePerformanceResult prepareActionPerformance(
    CampusRun run,
    String actionId, {
    Random? rng,
  }) {
    final slot = run.counters.actionSlot;
    final actionRandom = rng ??
        Random(stableActionSeed(
          runSeed: run.seed,
          totalWeekPlayed: run.totalWeekPlayed,
          actionSlot: slot,
          actionId: actionId,
        ));
    final parts = inspirationBreakdown(run, isStudy: actionId == 'class');
    final rawChance = parts.rawChance;
    final chance = parts.chance;
    final breakdown = sparkBreakdown(run, chance,
        isStudy: actionId == 'class', rawChance: rawChance);
    run.counters
      ..sparkIgnitionPercent = null
      ..sparkIgnitionMultiplierPoints = null;
    final performance = rollActionPerformance(
      energyBeforeAction: run.energy,
      inspirationChance: chance,
      sparkMultiplier: breakdown.totalMultiplier,
      rng: actionRandom,
    );
    run.counters.sparkMissStreak =
        performance.tier == RoguelikePerformanceTier.exceptional
            ? 0
            : (run.counters.sparkMissStreak + 1)
                .clamp(0, CampusSparkAndTaskBalance.maxSparkMissStreak);
    return RoguelikePerformanceResult(
      tier: performance.tier,
      exceptionalChance: performance.exceptionalChance,
      sparkMultiplier: performance.sparkMultiplier,
      sparkContext: CampusSparkContext(
        triggered: performance.tier == RoguelikePerformanceTier.exceptional,
        chance: chance,
        rawChance: rawChance,
        breakdown: breakdown,
      ),
    );
  }

  static RoguelikePerformanceResult rollActionPerformance({
    required int energyBeforeAction,
    double equipmentChanceBonus = 0,
    double? inspirationChance,
    double? sparkMultiplier,
    Random? rng,
  }) {
    final exceptionalChance =
        (inspirationChance ?? baseInspirationChance + equipmentChanceBonus)
            .clamp(0.0, 1.0);
    final roll = (rng ?? Random()).nextDouble();
    final tier = roll < exceptionalChance || exceptionalChance == 1
        ? RoguelikePerformanceTier.exceptional
        : RoguelikePerformanceTier.normal;
    return RoguelikePerformanceResult(
      tier: tier,
      exceptionalChance: exceptionalChance,
      sparkMultiplier: sparkMultiplier,
    );
  }

  static double inspirationChance(
    CampusRun run, {
    double? equipmentBonus,
    bool isStudy = false,
  }) =>
      inspirationBreakdown(run,
              equipmentBonus: equipmentBonus, isStudy: isStudy)
          .chance;

  static ({
    double chance,
    double rawChance,
    bool hardPity,
    double base,
    double earlyRest,
    double lowEnergy,
    double combo,
    double gearAndDrink,
    double missStreak,
  }) inspirationBreakdown(CampusRun run,
      {double? equipmentBonus, bool isStudy = false}) {
    final ignition = run.counters.sparkIgnitionPercent / 100;
    final earlyRest =
        run.counters.wellRestedActions > 0 ? wellRestedInspirationBonus : 0.0;
    final lowEnergy =
        run.energy < CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold
            ? CampusSparkAndTaskBalance.lowEnergyAdrenalineBonus
            : 0.0;
    final combo =
        run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo) *
            comboInspirationBonus;
    final gearAndDrink = (equipmentBonus ?? equipmentInspirationBonus(run)) +
        (isStudy
            ? AchievementBonusSnapshot.fromRun(run)
                .fraction(AchievementBonusKind.academicSpark)
            : 0.0) +
        ignition;
    final missStreak = run.counters.sparkMissStreak
            .clamp(0, CampusSparkAndTaskBalance.maxSparkMissStreak) *
        sparkMissStreakBonus;
    final hardPity = run.counters.sparkMissStreak >= sparkHardPityStreak;
    final rawChance =
        max(0.0, baseInspirationChance + earlyRest + lowEnergy + combo + gearAndDrink + missStreak);
    return (
      chance: hardPity ? 1.0 : rawChance.clamp(0.0, 1.0),
      rawChance: rawChance,
      hardPity: hardPity,
      base: baseInspirationChance,
      earlyRest: earlyRest,
      lowEnergy: lowEnergy,
      combo: combo,
      gearAndDrink: gearAndDrink,
      missStreak: missStreak,
    );
  }

  static double sparkRewardMultiplier(double chance) => baseSparkMultiplier;

  static String sparkMultiplierLabel(double value) => value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0$'), '')
      .replaceFirst(RegExp(r'\.0$'), '');

  static double equipmentInspirationBonus(CampusRun run) {
    final pipeline = ItemModifierPipeline.forRun(run);
    return max(0.0, pipeline.inspirationChanceBonus);
  }

  static double flowComboMultiplierBonus(CampusRun run) {
    final combo =
        run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
    if (combo < CampusSparkAndTaskBalance.flowComboMultiplierThreshold) {
      return 0.0;
    }
    return (combo -
            CampusSparkAndTaskBalance.flowComboMultiplierThreshold +
            1) *
        CampusSparkAndTaskBalance.flowComboMultiplierPerStack;
  }

  static double rawInspirationChance(CampusRun run,
      {double? equipmentBonus, bool isStudy = false}) {
    return inspirationBreakdown(run,
        equipmentBonus: equipmentBonus, isStudy: isStudy).rawChance;
  }

  static double totalSparkMultiplier(
    CampusRun run,
    double chance, {
    bool isStudy = false,
  }) {
    return sparkBreakdown(run, chance, isStudy: isStudy).totalMultiplier;
  }

  static CampusSparkBreakdown sparkBreakdown(
    CampusRun run,
    double chance, {
    bool isStudy = false,
    double? rawChance,
  }) {
    final pipeline = ItemModifierPipeline.forRun(run);
    final base = sparkRewardMultiplier(chance);
    final overflow = max(0.0,
            (rawChance ?? rawInspirationChance(run, isStudy: isStudy)) - 1.0) *
        CampusSparkAndTaskBalance.overflowChanceToMultiplierRatio;
    final flowCombo = flowComboMultiplierBonus(run);
    final equipment = pipeline.sparkMultiplierBonus +
        pipeline.lowEnergySparkMultiplierBonus(run.energy);
    final achievement = AchievementBonusSnapshot.fromRun(run)
        .fraction(AchievementBonusKind.researchSpark);
    final ignition = run.counters.sparkIgnitionMultiplierPoints / 100;
    return CampusSparkBreakdown(
      base: base,
      overflow: overflow,
      flowCombo: flowCombo,
      equipment: equipment,
      achievement: achievement,
      ignition: ignition,
      totalMultiplier: max(
          baseSparkMultiplier,
          base +
              overflow +
              flowCombo +
              pipeline.sparkMultiplierBonus +
              pipeline.lowEnergySparkMultiplierBonus(run.energy) +
              achievement +
              ignition),
    );
  }

  static int sparkEnergyRecoveryForRun(
    CampusRun run, {
    ItemModifierPipeline? pipeline,
    int? energyBeforeAction,
  }) {
    final gear =
        (pipeline ?? ItemModifierPipeline.forRun(run)).sparkEnergyRecoveryBonus;
    final comboBonus = switch (run.flowCombo) {
      >= CampusSparkAndTaskBalance.flowComboEnergyRecoveryTier3Threshold =>
        CampusSparkAndTaskBalance.flowComboEnergyRecoveryTier3Bonus,
      >= CampusSparkAndTaskBalance.flowComboEnergyRecoveryTier2Threshold =>
        CampusSparkAndTaskBalance.flowComboEnergyRecoveryTier2Bonus,
      >= CampusSparkAndTaskBalance.flowComboEnergyRecoveryTier1Threshold =>
        CampusSparkAndTaskBalance.flowComboEnergyRecoveryTier1Bonus,
      _ => 0,
    };
    final lowEnergyBonus = (energyBeforeAction ?? run.energy) <
            CampusModifierCaps.lowEnergySparkThreshold
        ? CampusSparkAndTaskBalance.lowEnergySparkRecoveryBonus
        : 0;
    final total = CampusSparkAndTaskBalance.baseSparkEnergyRecovery +
        comboBonus +
        lowEnergyBonus +
        gear;
    return total.clamp(0, CampusModifierCaps.sparkEnergyRecoveryCap);
  }

  static const sparkStats = {'academic', 'tech', 'social', 'money', 'affinity'};

  /// Called at the reward boundary, before stat caps and independent of costs.
  static int boostPositiveReward(
    CampusRun run,
    String stat,
    int base,
    double multiplier, {
    bool eligibleAtZero = false,
    CampusSparkContext? sparkContext,
  }) {
    if (multiplier <= 1 ||
        !sparkStats.contains(stat) ||
        (base <= 0 && !(base == 0 && eligibleAtZero))) {
      return base;
    }
    final minBump = multiplier >= 1.5 ? 2 : 1;
    final result = max(base + minBump, (base * multiplier).round());
    sparkContext?.recordReward(stat, base, result);
    return result;
  }
}
