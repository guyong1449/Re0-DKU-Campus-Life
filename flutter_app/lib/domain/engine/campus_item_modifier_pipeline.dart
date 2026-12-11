part of 'campus_shop_engine.dart';

class ItemModifierPipeline {
  factory ItemModifierPipeline(Iterable<CampusItem> items) =>
      ItemModifierPipeline._(
          List.unmodifiable(items.take(CampusModifierCaps.maxEquippedItems)));

  factory ItemModifierPipeline.forRun(CampusRun run) => ItemModifierPipeline._(
      List.unmodifiable([
        for (final itemId in run.equippedItemIds)
          if (CampusShopEngine._requireItem('item.equipped', itemId)
              case final item when !item.isConsumable)
            item,
      ].take(CampusModifierCaps.maxEquippedItems)),
      achievementBonuses: AchievementBonusSnapshot.fromRun(run),
      friendBonuses: CampusFriendPassiveSnapshot.fromRun(run));

  const ItemModifierPipeline._(
    this.items, {
    this.achievementBonuses,
    this.friendBonuses,
  });

  final AchievementBonusSnapshot? achievementBonuses;
  final CampusFriendPassiveSnapshot? friendBonuses;
  double get achievementDiscount =>
      achievementBonuses?.fraction(AchievementBonusKind.shopDiscount) ?? 0;

  final List<CampusItem> items;

  List<CampusItemSynergy> get activeSynergies {
    final counts = <String, int>{};
    for (final item in items) {
      counts.update(item.category, (v) => v + 1, ifAbsent: () => 1);
    }
    return List.unmodifiable([
      for (final synergy in CampusItemSynergy.catalog)
        if (synergy.matches(items, counts)) synergy,
    ]);
  }

  List<CampusItemSynergy> synergiesUnlockedBy(CampusItem candidate) {
    if (candidate.isConsumable ||
        items.isEmpty ||
        items.length >= CampusModifierCaps.maxEquippedItems ||
        items.any((e) => e.id == candidate.id)) {
      return const [];
    }
    final currentIds = activeSynergies.map((s) => s.id).toSet();
    final next = ItemModifierPipeline([...items, candidate]).activeSynergies;
    return List.unmodifiable([
      for (final s in next)
        if (!currentIds.contains(s.id)) s,
    ]);
  }

  int get totalSynergyBonusPercent => activeSynergies.fold<int>(
        0,
        (sum, s) => sum + s.headlineBonusPercent,
      );

  bool get sparkAutoRefreshBoard =>
      activeSynergies.any((s) => s.sparkAutoRefreshBoard);

  int _synergyStatPercent(String stat) => activeSynergies.fold<int>(
        0,
        (sum, s) => sum + (s.statPercentBonuses[stat] ?? 0),
      );

  double statMultiplier(String stat) => stat == 'money'
      ? moneyGainMultiplier
      : 1 +
          (_sumModifier('${stat}Percent') +
                  _synergyStatPercent(stat) +
                  (friendBonuses?.statPercent(stat) ?? 0))
                  .clamp(0, CampusModifierCaps.statPercentCap) /
              100;

  double performanceChanceBonus(String stat) {
    final key = switch (stat) {
      'money' => 'moneyGainPercent',
      'energy' => 'energyCostReductionPercent',
      'academic' || 'tech' || 'social' => '${stat}Percent',
      _ => CampusFallbackPolicy.failMissingConfig(
          'item.performanceChanceStat',
          'Unknown stat "$stat"',
        ),
    };
    return _boundedPercent(key, maximum: CampusModifierCaps.performanceChancePercentCap) /
        CampusModifierCaps.performanceChanceDivisor;
  }

  double riskChanceBonus(String stat) {
    final statBonus = performanceChanceBonus(stat);
    final generalBonus =
        _boundedPercent('riskChancePercent', maximum: CampusModifierCaps.riskChancePercentCap) / 100;
    return (statBonus + generalBonus).clamp(0, CampusModifierCaps.totalRiskChanceBonusCap);
  }

  double opportunityWeightMultiplier(String stat) =>
      1 +
      performanceChanceBonus(stat) *
          CampusModifierCaps.opportunityWeightMultiplierFactor;

  double get crossMajorEventWeightMultiplier =>
      1 + _boundedPercent('crossMajorEventWeightPercent', maximum: CampusModifierCaps.crossMajorWeightPercentCap) / 100;

  double get moneyGainMultiplier =>
      1 +
      (_sumModifier('moneyGainPercent') +
              activeSynergies.fold<int>(0, (s, x) => s + x.moneyGainPercent) +
              (friendBonuses?.moneyGainPercent ?? 0))
          .clamp(0, CampusModifierCaps.moneyGainPercentCap) /
          100;

  double get energyCostMultiplier =>
      1 - (_sumModifier('energyCostReductionPercent') + activeSynergies.fold<int>(0, (s, x) => s + x.energyCostReductionPercent)).clamp(0, CampusModifierCaps.energyCostReductionPercentCap) / 100;

  double get socialCostMultiplier =>
      1 -
      (_sumModifier('socialCostReductionPercent') +
              (friendBonuses?.socialCostReductionPercent ?? 0))
          .clamp(0, CampusModifierCaps.socialCostReductionPercentCap) /
          100;

  double get shopPriceMultiplier =>
      (1 - _boundedPercent('shopDiscountPercent', maximum: CampusModifierCaps.shopDiscountPercentCap) / 100) *
      (1 - achievementDiscount);

  double get inspirationChanceBonus =>
      max(
        0,
        _sumModifier('inspirationPercent') +
            activeSynergies.fold<int>(0, (s, x) => s + x.inspirationPercent),
      ) /
      100;

  double get sparkMultiplierBonus =>
      max(
        0,
        _sumModifier('sparkMultiplierPoints') +
            activeSynergies.fold<int>(0, (s, x) => s + x.sparkMultiplierPoints),
      ) /
      100;

  double lowEnergySparkMultiplierBonus(int energy) =>
      energy < CampusModifierCaps.lowEnergySparkThreshold
          ? max(0, _sumModifier('lowEnergySparkMultiplierPoints')) / 100
          : 0;

  int get sparkEnergyRecoveryBonus =>
      (_sumModifier('sparkEnergyRecovery') + activeSynergies.fold<int>(0, (s, x) => s + x.sparkEnergyRecovery)).clamp(0, CampusModifierCaps.sparkEnergyRecoveryCap);

  int get sparkMoneyBonus => (_sumModifier('sparkMoneyBonus') + activeSynergies.fold<int>(0, (s, x) => s + x.sparkMoneyBonus)).clamp(0, CampusModifierCaps.sparkMoneyBonusCap);

  int get restRecoveryBonus => _sumModifier('restBonus').clamp(0, CampusModifierCaps.restBonusCap);

  double ifAffinityMultiplier(String routeId) {
    final matches =
        items.where((item) => item.ifAffinityRouteId == routeId).length;
    return 1 + min(matches * CampusModifierCaps.ifAffinityPerItem, CampusModifierCaps.ifAffinityBonusCap);
  }

  int positiveStatGain({
    required String stat,
    required int baseGain,
    required int currentValue,
    required int energyBeforeAction,
    required String traitId,
    String? currentSeasonPlan,
    bool isRegularSmallAction = true,
    double performanceMultiplier = 1,
    Random? rng,
  }) =>
      CampusRoguelikeEngine.positiveStatGain(
        stat: stat,
        baseGain: baseGain,
        currentValue: currentValue,
        energyBeforeAction: energyBeforeAction,
        traitId: traitId,
        currentSeasonPlan: currentSeasonPlan,
        isRegularSmallAction: isRegularSmallAction,
        externalMultiplier: statMultiplier(stat),
        performanceMultiplier: performanceMultiplier,
        growthChanceBonus: performanceChanceBonus(stat),
        rng: rng,
      );

  int moneyGain({
    required int baseGain,
    required String traitId,
    String? currentSeasonPlan,
  }) =>
      CampusRoguelikeEngine.moneyGain(
        baseGain: baseGain,
        traitId: traitId,
        currentSeasonPlan: currentSeasonPlan,
        externalMultiplier: moneyGainMultiplier,
      );

  int energyCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
  }) =>
      CampusRoguelikeEngine.energyCost(
        baseCost: baseCost,
        traitId: traitId,
        currentSeasonPlan: currentSeasonPlan,
        externalMultiplier: energyCostMultiplier,
      );

  int socialCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
  }) =>
      CampusRoguelikeEngine.socialCost(
        baseCost: baseCost,
        traitId: traitId,
        currentSeasonPlan: currentSeasonPlan,
        externalMultiplier: socialCostMultiplier,
      );

  int restRecovery({
    required int baseRecovery,
    required String traitId,
    String? currentSeasonPlan,
    bool isWeekend = false,
  }) =>
      CampusRoguelikeEngine.restRecovery(
        baseRecovery: baseRecovery,
        traitId: traitId,
        currentSeasonPlan: currentSeasonPlan,
        isWeekend: isWeekend,
        externalBonus: restRecoveryBonus +
            (friendBonuses?.restRecoveryBonus ?? 0) +
            (achievementBonuses?.points(AchievementBonusKind.restRecovery) ??
                0),
      );

  int purchasePrice(CampusItem item) =>
      max(0, (item.price * shopPriceMultiplier).ceil());

  int _sumModifier(String key) => items.fold<int>(
        0,
        (sum, item) => sum + (item.statModifiers[key] ?? 0),
      );

  int _boundedPercent(String key, {required int maximum}) =>
      _sumModifier(key).clamp(0, maximum);
}
