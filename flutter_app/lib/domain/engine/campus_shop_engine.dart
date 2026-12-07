import 'dart:math';

import '../models/campus_item.dart';
import '../models/campus_run.dart';
import 'campus_engine.dart';
import 'campus_achievement_engine.dart';
import 'campus_balance_config.dart';
import 'campus_item_catalog.dart';

class CampusShopEngine {
  static const riskInsightBonus = riskInsightBonusPoints / 100;
  static const shopLockPrice = CampusBalanceConfig.shopLockPrice;
  static const _lockedOfferPrefix = 'lockedShopOffer:';
  static const _lockedOfferPaidPrefix = 'lockedShopOfferPaid:';

  static bool isOfferLocked(CampusRun run, String itemId) =>
      (run.roguelikeCounters['$_lockedOfferPrefix$itemId'] ?? 0) == 1;

  static List<String> lockedOfferIds(CampusRun run) => [
        for (final entry in run.roguelikeCounters.entries)
          if (entry.key.startsWith(_lockedOfferPrefix) && entry.value == 1)
            entry.key.substring(_lockedOfferPrefix.length),
      ];

  static bool toggleOfferLock(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    if (item == null || item.price <= 0) return false;
    if (!item.isConsumable && run.ownedItemIds.contains(itemId)) return false;
    final key = '$_lockedOfferPrefix$itemId';
    final paidKey = '$_lockedOfferPaidPrefix${run.totalWeekPlayed}:$itemId';
    if ((run.roguelikeCounters[key] ?? 0) == 1) {
      run.roguelikeCounters.remove(key);
      // Refund the lock fee if unlocked in the same week so toggling never drains money.
      if ((run.roguelikeCounters[paidKey] ?? 0) == 1) {
        CampusRoguelikeEngine.applyMoneyDelta(
          run,
          shopLockPrice,
          countAsEarned: false,
        );
        run.roguelikeCounters.remove(paidKey);
      }
      return true;
    }
    if (!CampusRoguelikeEngine.spendMoney(run, shopLockPrice)) return false;
    run.roguelikeCounters[key] = 1;
    run.roguelikeCounters[paidKey] = 1;
    return true;
  }
  static const riskInsightBonusPoints = 20;
  // Kept under the old API name so saves and callers that know these IDs keep
  // working. They are now permanent energy upgrades, not AP upgrades.
  static const actionPointUpgradeIds = <String>[
    'time_block_planner',
    'dual_core_schedule',
  ];
  static const eventCapUpgradeIds = <String>[
    'campus_radar_pass',
    'multithread_calendar',
  ];
  static const permanentAccountUpgradeIds = <String>[
    ...actionPointUpgradeIds,
    ...eventCapUpgradeIds,
  ];

  static int ownedPacingUpgradeModifier(
    CampusRun run,
    String modifier,
  ) =>
      actionPointUpgradeIds
          .where(run.ownedItemIds.contains)
          .map((id) => campusItemsById[id]?.statModifiers[modifier] ?? 0)
          .fold(0, (sum, value) => sum + value);

  static int ownedEventCapUpgradeBonus(CampusRun run) => eventCapUpgradeIds
      .where(run.ownedItemIds.contains)
      .map((id) =>
          campusItemsById[id]?.statModifiers['weeklyEventCapBonus'] ?? 0)
      .fold(0, (sum, value) => sum + value);

  static List<CampusItem> refreshWeeklyOffers(
    CampusRun run, {
    int? seed,
  }) {
    final random = Random(seed ?? (run.seed * 31 + run.totalWeekPlayed));
    final consumable = _drawWeighted(
      purchasableConsumableCampusItems,
      run,
      random,
    );
    final passivePool = purchasablePermanentCampusItems
        .where((item) =>
            !run.ownedItemIds.contains(item.id) &&
            _isActionPointUpgradeAvailable(run, item.id))
        .toList();
    final passives = <CampusItem>[];
    final targetRarities = List<CampusItemRarity>.of(_stagePassiveRarities(run));
    for (final upgradeIds in const [
      actionPointUpgradeIds,
      eventCapUpgradeIds,
    ]) {
      final pendingUpgrade = upgradeIds
          .where((id) =>
              !run.ownedItemIds.contains(id) &&
              _isActionPointUpgradeAvailable(run, id))
          .map((id) => campusItemsById[id])
          .whereType<CampusItem>()
          .firstOrNull;
      if (pendingUpgrade != null) {
        passives.add(pendingUpgrade);
        passivePool.removeWhere((item) => item.id == pendingUpgrade.id);
        if (!targetRarities.remove(pendingUpgrade.rarity) &&
            targetRarities.isNotEmpty) {
          targetRarities.removeAt(0);
        }
      }
    }
    for (final targetRarity in targetRarities) {
      if (passivePool.isEmpty) break;
      final tierPool =
          passivePool.where((item) => item.rarity == targetRarity).toList();
      final candidatePool = tierPool.isNotEmpty ? tierPool : passivePool;
      final selected = _drawWeighted(candidatePool, run, random);
      if (selected == null) break;
      passives.add(selected);
      passivePool.removeWhere((item) => item.id == selected.id);
    }
    final offers = <CampusItem>[
      for (final lockedId in lockedOfferIds(run))
        if (campusItemsById[lockedId] case final lockedItem?)
          if (lockedItem.price > 0 &&
              (lockedItem.isConsumable || !run.ownedItemIds.contains(lockedId)))
            lockedItem,
      if (consumable != null &&
          !isOfferLocked(run, consumable.id))
        consumable,
      for (final p in passives)
        if (!isOfferLocked(run, p.id)) p,
    ].take(4).toList();
    run.roguelikeCounters
        .removeWhere((key, _) => key.startsWith(_lockedOfferPrefix));
    run.weeklyShopOfferIds = [for (final item in offers) item.id];
    return List.unmodifiable(offers);
  }

  static List<CampusItem> _legacyOffersTail(
      CampusRun run, CampusItem? consumable, List<CampusItem> passives) {
    final offers = <CampusItem>[
      if (consumable != null) consumable,
      ...passives,
    ];
    run.weeklyShopOfferIds = [for (final item in offers) item.id];
    return List.unmodifiable(offers);
  }

  static List<CampusItemRarity> _stagePassiveRarities(CampusRun run) {
    final week = run.totalWeekPlayed;
    if (run.campaignWeeks == 7) {
      if (week <= 2) {
        return const [
          CampusItemRarity.common,
          CampusItemRarity.rare,
          CampusItemRarity.rare,
        ];
      }
      if (week <= 5) {
        return const [
          CampusItemRarity.rare,
          CampusItemRarity.rare,
          CampusItemRarity.epic,
        ];
      }
      return const [
        CampusItemRarity.rare,
        CampusItemRarity.epic,
        CampusItemRarity.epic,
      ];
    }
    if (week <= 2) {
      return const [
        CampusItemRarity.common,
        CampusItemRarity.rare,
        CampusItemRarity.rare,
      ];
    }
    if (week <= 8) {
      return const [
        CampusItemRarity.rare,
        CampusItemRarity.rare,
        CampusItemRarity.epic,
      ];
    }
    return const [
      CampusItemRarity.rare,
      CampusItemRarity.epic,
      CampusItemRarity.epic,
    ];
  }

  static bool purchase(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    if (item == null || item.price <= 0) return false;
    if (!_isActionPointUpgradeAvailable(run, itemId)) return false;
    if (itemId == 'dual_core_schedule' &&
        !run.ownedItemIds.contains('time_block_planner')) {
      return false;
    }
    if (itemId == 'multithread_calendar' &&
        !run.ownedItemIds.contains('campus_radar_pass')) {
      return false;
    }
    if (!item.isConsumable && run.ownedItemIds.contains(itemId)) return false;
    final price = ItemModifierPipeline.forRun(run).purchasePrice(item);
    if (!CampusRoguelikeEngine.spendMoney(run, price)) return false;
    run.roguelikeCounters.remove('$_lockedOfferPrefix$itemId');
    if (price < item.price) {
      run.roguelikeCounters.update(
        'discountedPurchases',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (item.isConsumable) {
      run.consumables.update(itemId, (count) => count + 1, ifAbsent: () => 1);
    } else {
      run.ownedItemIds.add(itemId);
      _autoEquipPurchasedItem(run, itemId);
    }
    run.roguelikeCounters.update(
      item.isConsumable ? 'consumablesPurchased' : 'equipmentPurchased',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    run.roguelikeCounters.update(
      'shopPurchaseCount',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return true;
  }

  static bool _isActionPointUpgradeAvailable(CampusRun run, String itemId) {
    if (itemId == 'multithread_calendar' &&
        !run.ownedItemIds.contains('campus_radar_pass')) {
      return false;
    }
    final unlockWeek = switch (itemId) {
      'dual_core_schedule' => 3,
      'multithread_calendar' => 2,
      'pomodoro_timer' => 1,
      'neck_massager' => 3,
      'gan_fast_charger' => 4,
      _ => 0,
    };
    return run.totalWeekPlayed >= unlockWeek;
  }

  static void _autoEquipPurchasedItem(CampusRun run, String itemId) {
    equip(run, itemId);
  }

  static bool grantItem(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    if (item == null) return false;
    if (item.isConsumable) {
      run.consumables.update(itemId, (count) => count + 1, ifAbsent: () => 1);
    } else if (!run.ownedItemIds.contains(itemId)) {
      run.ownedItemIds.add(itemId);
    }
    return true;
  }

  static bool useConsumable(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    final count = run.consumables[itemId] ?? 0;
    if (item == null || !item.isConsumable || count <= 0) return false;
    final bonuses = item.statModifiers;
    final useful = (bonuses['academic'] ?? 0) != 0 && run.academic < 999 ||
        (bonuses['tech'] ?? 0) != 0 && run.tech < 999 ||
        (bonuses['social'] ?? 0) != 0 && run.social < 999 ||
        (bonuses['energy'] ?? 0) != 0 &&
            run.energy < CampusRoguelikeEngine.energyMaxForRun(run) ||
        (bonuses['money'] ?? 0) != 0 ||
        (bonuses['sparkIgnitionPercent'] ?? 0) >
            (run.roguelikeCounters['sparkIgnitionPercent'] ?? 0) ||
        (bonuses['sparkIgnitionMultiplierPoints'] ?? 0) >
            (run.roguelikeCounters['sparkIgnitionMultiplierPoints'] ?? 0);
    if (!useful) return false;
    if (count == 1) {
      run.consumables.remove(itemId);
    } else {
      run.consumables[itemId] = count - 1;
    }
    for (final key in [
      'sparkIgnitionPercent',
      'sparkIgnitionMultiplierPoints'
    ]) {
      final amount = bonuses[key] ?? 0;
      if (amount > (run.roguelikeCounters[key] ?? 0)) {
        run.roguelikeCounters[key] = amount;
      }
    }
    final energyDelta = item.statModifiers['energy'] ?? 0;
    final energyCap = CampusRoguelikeEngine.energyMaxForRun(run);
    run
      ..academic += item.statModifiers['academic'] ?? 0
      ..energy = energyDelta > 0
          ? max(run.energy, min(energyCap, run.energy + energyDelta))
          : run.energy + energyDelta
      ..tech += item.statModifiers['tech'] ?? 0
      ..social += item.statModifiers['social'] ?? 0
      ..academic += 0;
    CampusRoguelikeEngine.applyMoneyDelta(
      run,
      item.statModifiers['money'] ?? 0,
    );
    run
      ..totalMoneyEarned += max(0, item.statModifiers['money'] ?? 0);
    return true;
  }

  static CampusItem? firstRiskInsightConsumable(CampusRun run) {
    for (final item in consumableCampusItems) {
      if ((run.consumables[item.id] ?? 0) > 0) return item;
    }
    return null;
  }

  static String _insightKey(CampusRun run, String sceneId, String choiceId) =>
      'riskInsight:${run.totalWeekPlayed}:${run.roguelikeCounters['actionSlot'] ?? 1}:$sceneId:$choiceId';

  static bool hasRiskInsight(CampusRun run, String sceneId, String choiceId) =>
      run.roguelikeCounters[_insightKey(run, sceneId, choiceId)] == 1;

  static bool revealRisk(
    CampusRun run,
    String itemId,
    String sceneId,
    String choiceId,
  ) {
    if (sceneId.isEmpty ||
        choiceId.isEmpty ||
        hasRiskInsight(run, sceneId, choiceId) ||
        !consumeForRiskInsight(run, itemId)) {
      return false;
    }
    run.roguelikeCounters[_insightKey(run, sceneId, choiceId)] = 1;
    return true;
  }

  static void clearActionRiskInsights(CampusRun run) => run.roguelikeCounters
      .removeWhere((key, _) => key.startsWith('riskInsight:'));

  static bool consumeForRiskInsight(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    final count = run.consumables[itemId] ?? 0;
    if (item == null || !item.isConsumable || count <= 0) return false;
    if (count == 1) {
      run.consumables.remove(itemId);
    } else {
      run.consumables[itemId] = count - 1;
    }
    run.roguelikeCounters.update(
      'riskInsightConsumablesUsed',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return true;
  }

  static bool equip(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    if (item == null ||
        item.isConsumable ||
        !run.ownedItemIds.contains(itemId)) {
      return false;
    }
    final equipped = run.equipItem(itemId);
    if (equipped) _recordEquipmentEquip(run);
    return equipped;
  }

  static void _recordEquipmentEquip(CampusRun run) {
    run.roguelikeCounters.update(
      'equipmentEquipCount',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }

  static bool unequip(CampusRun run, String itemId) => run.unequipItem(itemId);

  static CampusItem? _drawWeighted(
    List<CampusItem> candidates,
    CampusRun run,
    Random random,
  ) {
    if (candidates.isEmpty) return null;
    final weights = [for (final item in candidates) _offerWeight(item, run)];
    final totalWeight = weights.fold<int>(0, (sum, weight) => sum + weight);
    var roll = random.nextInt(totalWeight);
    for (var index = 0; index < candidates.length; index++) {
      roll -= weights[index];
      if (roll < 0) return candidates[index];
    }
    return candidates.last;
  }

  static int _offerWeight(CampusItem item, CampusRun run) {
    var weight = 100;
    final modifiers = item.statModifiers;
    if (run.traitId == 'perfect_gpa' &&
        (modifiers['academicPercent'] ?? 0) > 0) {
      weight += 25;
    }
    if (run.traitId == 'tech_lover' && (modifiers['techPercent'] ?? 0) > 0) {
      weight += 25;
    }
    if (run.traitId == 'have_fun' &&
        ((modifiers['restBonus'] ?? 0) > 0 ||
            (modifiers['energyCostReductionPercent'] ?? 0) > 0)) {
      weight += 25;
    }
    if (run.traitId == 'popular_maybe' &&
        (modifiers['socialPercent'] ?? 0) > 0) {
      weight += 25;
    }
    final favoredKey = switch (run.currentSeasonPlan) {
      'want_gpa' => 'academicPercent',
      'grind_hard' => 'techPercent',
      'play_hard' => 'socialPercent',
      'make_money' => 'moneyGainPercent',
      'take_rest' => 'energyCostReductionPercent',
      _ => null,
    };
    if (favoredKey != null && (modifiers[favoredKey] ?? 0) > 0) {
      weight += 20;
    }
    return weight;
  }
}

class CampusItemSynergy {
  const CampusItemSynergy({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.effectZh,
    required this.effectEn,
    this.sparkEnergyRecovery = 0,
    this.sparkMoneyBonus = 0,
    this.sparkMultiplierPoints = 0,
    this.inspirationPercent = 0,
    this.sparkAutoRefreshBoard = false,
    this.statPercentBonuses = const {},
    this.energyCostReductionPercent = 0,
    this.moneyGainPercent = 0,
  });

  final String id;
  final String nameZh;
  final String nameEn;
  final String effectZh;
  final String effectEn;
  final int sparkEnergyRecovery;
  final int sparkMoneyBonus;
  final int sparkMultiplierPoints;
  final int inspirationPercent;
  final bool sparkAutoRefreshBoard;
  final Map<String, int> statPercentBonuses;
  final int energyCostReductionPercent;
  final int moneyGainPercent;
}

class ItemModifierPipeline {
  factory ItemModifierPipeline(Iterable<CampusItem> items) =>
      ItemModifierPipeline._(List.unmodifiable(items.take(3)));

  factory ItemModifierPipeline.forRun(CampusRun run) => ItemModifierPipeline._(
      List.unmodifiable([
        for (final itemId in run.equippedItemIds)
          if (campusItemsById[itemId] case final item?)
            if (!item.isConsumable) item,
      ].take(3)),
      achievementBonuses: AchievementBonusSnapshot.fromRun(run));

  const ItemModifierPipeline._(this.items, {this.achievementBonuses});

  final AchievementBonusSnapshot? achievementBonuses;
  double get achievementDiscount =>
      achievementBonuses?.fraction(AchievementBonusKind.shopDiscount) ?? 0;

  final List<CampusItem> items;

  Set<String> get unlockedChoiceTags => Set.unmodifiable({
        for (final item in items)
          if (item.unlockedChoiceTag case final tag?) tag,
      });

  bool unlocksChoice(String tag) => unlockedChoiceTags.contains(tag);

  List<CampusItemSynergy> get activeSynergies {
    final counts = <String, int>{};
    for (final item in items) {
      counts.update(item.category, (v) => v + 1, ifAbsent: () => 1);
    }
    final socialCount =
        (counts['social_romance'] ?? 0) + (counts['aesthetics_traffic'] ?? 0);
    final result = <CampusItemSynergy>[];
    if ((counts['ai_efficiency'] ?? 0) >= 2) {
      result.add(const CampusItemSynergy(
        id: 'ai_efficiency_overclock',
        nameZh: '效率超频',
        nameEn: 'Efficiency Overclock',
        effectZh: '火花返还 +4 精力并送 1 次免费换一批任务 · 火花倍率 +0.25×',
        effectEn: 'Spark refunds +4 Energy & grants 1 free task refresh · +0.25× Spark',
        sparkEnergyRecovery: 4,
        sparkMultiplierPoints: 25,
        sparkAutoRefreshBoard: true,
      ));
    }
    if ((counts['hardware_compute'] ?? 0) >= 2) {
      result.add(const CampusItemSynergy(
        id: 'hardware_resonance',
        nameZh: '算力共振',
        nameEn: 'Compute Resonance',
        effectZh: '火花返还 +4 精力与 +¥25 并送 1 次免费换一批 · 技能 +18%',
        effectEn: 'Spark refunds +4 Energy, +¥25 & 1 free refresh · Skill +18%',
        sparkEnergyRecovery: 4,
        sparkMoneyBonus: 25,
        sparkAutoRefreshBoard: true,
        statPercentBonuses: {'tech': 18},
      ));
    }
    if ((counts['life_endurance'] ?? 0) >= 2) {
      result.add(const CampusItemSynergy(
        id: 'endurance_perpetual',
        nameZh: '续航永动机',
        nameEn: 'Perpetual Stamina',
        effectZh: '火花返还 +5 精力 · 行动精力消耗再降 10%',
        effectEn: 'Spark refunds +5 Energy · Action Energy cost -10%',
        sparkEnergyRecovery: 5,
        energyCostReductionPercent: 10,
      ));
    }
    if (socialCount >= 2) {
      result.add(const CampusItemSynergy(
        id: 'social_magnet',
        nameZh: '人气磁场',
        nameEn: 'Social Magnet',
        effectZh: '火花送 1 次免费换一批 · 人际 +18% · 火花概率 +10%',
        effectEn: 'Spark grants 1 free refresh · Social +18% · Spark +10%',
        inspirationPercent: 10,
        sparkAutoRefreshBoard: true,
        statPercentBonuses: {'social': 18},
      ));
    }
    if ((counts['home_side_hustle'] ?? 0) >= 2) {
      result.add(const CampusItemSynergy(
        id: 'hustle_flywheel',
        nameZh: '搞钱飞轮',
        nameEn: 'Side-Hustle Flywheel',
        effectZh: '火花返还 +4 精力与 +¥35 · 金钱收益 +20%',
        effectEn: 'Spark refunds +4 Energy & +¥35 · Money gain +20%',
        sparkEnergyRecovery: 4,
        sparkMoneyBonus: 35,
        moneyGainPercent: 20,
      ));
    }
    if (items.length >= 3 && counts.length >= 3) {
      result.add(const CampusItemSynergy(
        id: 'versatile_trio',
        nameZh: '跨界全能',
        nameEn: 'Cross-Track Flow',
        effectZh: '火花返还 +3 精力并送 1 次免费换一批 · 火花概率 +8%',
        effectEn: 'Spark refunds +3 Energy & 1 free refresh · Spark +8%',
        sparkEnergyRecovery: 3,
        inspirationPercent: 8,
        sparkAutoRefreshBoard: true,
      ));
    }
    return List.unmodifiable(result);
  }

  bool get sparkAutoRefreshBoard =>
      activeSynergies.any((s) => s.sparkAutoRefreshBoard);

  int _synergyStatPercent(String stat) => activeSynergies.fold<int>(
        0,
        (sum, s) => sum + (s.statPercentBonuses[stat] ?? 0),
      );

  double statMultiplier(String stat) =>
      1 + (_sumModifier('${stat}Percent') + _synergyStatPercent(stat)).clamp(0, CampusModifierCaps.statPercentCap) / 100;

  double performanceChanceBonus(String stat) {
    final key = switch (stat) {
      'money' => 'moneyGainPercent',
      'energy' => 'energyCostReductionPercent',
      _ => '${stat}Percent',
    };
    return _boundedPercent(key, maximum: CampusModifierCaps.performanceChancePercentCap) / 200;
  }

  double riskChanceBonus(String stat) {
    final statBonus = performanceChanceBonus(stat);
    final generalBonus =
        _boundedPercent('riskChancePercent', maximum: CampusModifierCaps.riskChancePercentCap) / 100;
    return (statBonus + generalBonus).clamp(0, CampusModifierCaps.totalRiskChanceBonusCap);
  }

  double opportunityWeightMultiplier(String stat) =>
      1 + performanceChanceBonus(stat) * 3;

  double get crossMajorEventWeightMultiplier =>
      1 + _boundedPercent('crossMajorEventWeightPercent', maximum: CampusModifierCaps.crossMajorWeightPercentCap) / 100;

  double get moneyGainMultiplier =>
      1 + (_sumModifier('moneyGainPercent') + activeSynergies.fold<int>(0, (s, x) => s + x.moneyGainPercent)).clamp(0, CampusModifierCaps.moneyGainPercentCap) / 100;

  double get energyCostMultiplier =>
      1 - (_sumModifier('energyCostReductionPercent') + activeSynergies.fold<int>(0, (s, x) => s + x.energyCostReductionPercent)).clamp(0, CampusModifierCaps.energyCostReductionPercentCap) / 100;

  double get socialCostMultiplier =>
      1 - _boundedPercent('socialCostReductionPercent', maximum: CampusModifierCaps.socialCostReductionPercentCap) / 100;

  double get shopPriceMultiplier =>
      (1 - _boundedPercent('shopDiscountPercent', maximum: CampusModifierCaps.shopDiscountPercentCap) / 100) *
      (1 - achievementDiscount);

  double get inspirationChanceBonus =>
      (_sumModifier('inspirationPercent') + activeSynergies.fold<int>(0, (s, x) => s + x.inspirationPercent)).clamp(0, CampusModifierCaps.inspirationPercentCap) / 100;

  double get sparkMultiplierBonus =>
      (_sumModifier('sparkMultiplierPoints') + activeSynergies.fold<int>(0, (s, x) => s + x.sparkMultiplierPoints)).clamp(0, CampusModifierCaps.sparkMultiplierPointsCap) / 100;

  double lowEnergySparkMultiplierBonus(int energy) => energy < 40
      ? _sumModifier('lowEnergySparkMultiplierPoints').clamp(0, 50) / 100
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
