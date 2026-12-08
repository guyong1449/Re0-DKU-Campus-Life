import 'dart:math';

import '../models/campus_item.dart';
import '../models/campus_run.dart';
import 'campus_engine.dart';
import 'campus_achievement_engine.dart';
import 'campus_balance_config.dart';
import 'campus_item_catalog.dart';

class CampusShopEngine {
  static const shopLockPrice = CampusBalanceConfig.shopLockPrice;
  static const shopRestockPrice = CampusModifierCaps.shopRestockPrice;
  static const _lockedOfferPrefix = 'lockedShopOffer:';
  static const _lockedOfferPaidPrefix = 'lockedShopOfferPaid:';

  static String _lockedOfferKey(String itemId) => '$_lockedOfferPrefix$itemId';

  static void _clearOfferLock(CampusRun run, String itemId) {
    run.roguelikeCounters.remove(_lockedOfferKey(itemId));
    run.roguelikeCounters.removeWhere(
      (k, _) => k.startsWith(_lockedOfferPaidPrefix) && k.endsWith(':$itemId'),
    );
  }

  static bool isOfferLocked(CampusRun run, String itemId) =>
      (run.roguelikeCounters[_lockedOfferKey(itemId)] ?? 0) == 1;

  static List<String> lockedOfferIds(CampusRun run) => [
        for (final entry in run.roguelikeCounters.entries)
          if (entry.key.startsWith(_lockedOfferPrefix) && entry.value == 1)
            entry.key.substring(_lockedOfferPrefix.length),
      ];

  static bool toggleOfferLock(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    if (item == null || item.price <= 0) return false;
    if (!item.isConsumable && run.ownedItemIds.contains(itemId)) return false;
    final key = _lockedOfferKey(itemId);
    if ((run.roguelikeCounters[key] ?? 0) == 1) {
      _clearOfferLock(run, itemId);
      return true;
    }
    if (run.weeklyShopOfferIds.isNotEmpty &&
        !run.weeklyShopOfferIds.contains(itemId)) {
      return false;
    }
    if (!CampusRoguelikeEngine.spendMoney(run, shopLockPrice)) return false;
    run.roguelikeCounters[key] = 1;
    return true;
  }
  // Kept under the old API name so saves and callers that know these IDs keep
  // working. They are now permanent energy upgrades, not AP upgrades.
  static const actionPointUpgradeIds = <String>[
    'time_block_planner',
    'dual_core_schedule',
  ];
  static const eventCapUpgradeIds = <String>[
    'campus_radar_pass',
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

  static int restocksUsedThisWeek(CampusRun run) =>
      run.roguelikeCounters['shopRestockWeek'] == run.totalWeekPlayed
          ? (run.roguelikeCounters['shopRestocksUsed'] ?? 0)
          : 0;

  static bool canRestockThisWeek(CampusRun run) =>
      restocksUsedThisWeek(run) < CampusModifierCaps.shopMaxRestocksPerWeek;

  static bool restockOffers(CampusRun run, {int? seed}) {
    if (!canRestockThisWeek(run)) return false;
    if (!CampusRoguelikeEngine.spendMoney(run, shopRestockPrice)) return false;
    final usedThisWeek = restocksUsedThisWeek(run) + 1;
    final totalCount = (run.roguelikeCounters['shopRestockCount'] ?? 0) + 1;
    run.roguelikeCounters
      ..['shopRestockWeek'] = run.totalWeekPlayed
      ..['shopRestocksUsed'] = usedThisWeek
      ..['shopRestockCount'] = totalCount;
    refreshWeeklyOffers(
      run,
      seed: seed ?? (run.seed * 31 + run.totalWeekPlayed * 97 + totalCount * 13),
      clearLocks: false,
    );
    return true;
  }

  static List<CampusItem> refreshWeeklyOffers(
    CampusRun run, {
    int? seed,
    bool clearLocks = true,
  }) {
    final random = Random(seed ?? (run.seed * 31 + run.totalWeekPlayed));
    final consumablePool = List<CampusItem>.of(purchasableConsumableCampusItems);
    final consumables = <CampusItem>[];
    for (var i = 0; i < 3 && consumablePool.isNotEmpty; i++) {
      final picked = _drawWeighted(consumablePool, run, random);
      if (picked == null) break;
      consumables.add(picked);
      consumablePool.removeWhere((item) => item.id == picked.id);
    }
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
    while (passives.length < CampusModifierCaps.shopMaxOffersPerRefresh &&
        passivePool.isNotEmpty) {
      final selected = _drawWeighted(passivePool, run, random);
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
      for (final c in consumables)
        if (!isOfferLocked(run, c.id)) c,
      for (final p in passives)
        if (!isOfferLocked(run, p.id)) p,
    ].take(CampusModifierCaps.shopMaxOffersPerRefresh).toList();
    if (clearLocks) {
      run.roguelikeCounters.removeWhere(
        (key, _) =>
            key.startsWith(_lockedOfferPrefix) ||
            key.startsWith(_lockedOfferPaidPrefix),
      );
    }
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
    if (!item.isConsumable && run.ownedItemIds.contains(itemId)) return false;
    final price = ItemModifierPipeline.forRun(run).purchasePrice(item);
    if (!CampusRoguelikeEngine.spendMoney(run, price)) return false;
    _clearOfferLock(run, itemId);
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
    if (itemId == 'dual_core_schedule' &&
        !run.ownedItemIds.contains('time_block_planner')) {
      return false;
    }
    final unlockWeek = switch (itemId) {
      'dual_core_schedule' => 3,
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

  static bool canUseConsumable(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    final count = run.consumables[itemId] ?? 0;
    if (item == null || !item.isConsumable || count <= 0) return false;
    final bonuses = item.statModifiers;
    final energyDelta = bonuses['energy'] ?? 0;
    if (energyDelta < 0 && run.energy < -energyDelta) return false;
    return (bonuses['academic'] ?? 0) != 0 && run.academic < 999 ||
        (bonuses['tech'] ?? 0) != 0 && run.tech < 999 ||
        (bonuses['social'] ?? 0) != 0 && run.social < 999 ||
        energyDelta > 0 &&
            run.energy < CampusRoguelikeEngine.energyMaxForRun(run) ||
        (bonuses['money'] ?? 0) != 0 ||
        (bonuses['sparkIgnitionPercent'] ?? 0) >
            run.counters.sparkIgnitionPercent ||
        (bonuses['sparkIgnitionMultiplierPoints'] ?? 0) >
            run.counters.sparkIgnitionMultiplierPoints;
  }

  static bool useConsumable(CampusRun run, String itemId) {
    if (!canUseConsumable(run, itemId)) return false;
    final item = campusItemsById[itemId]!;
    final count = run.consumables[itemId]!;
    final bonuses = item.statModifiers;
    final energyDelta = bonuses['energy'] ?? 0;
    if (count == 1) {
      run.consumables.remove(itemId);
    } else {
      run.consumables[itemId] = count - 1;
    }
    final ignitionPercent = bonuses['sparkIgnitionPercent'] ?? 0;
    if (ignitionPercent > run.counters.sparkIgnitionPercent) {
      run.counters.sparkIgnitionPercent = ignitionPercent;
    }
    final ignitionPoints = bonuses['sparkIgnitionMultiplierPoints'] ?? 0;
    if (ignitionPoints > run.counters.sparkIgnitionMultiplierPoints) {
      run.counters.sparkIgnitionMultiplierPoints = ignitionPoints;
    }
    final energyCap = CampusRoguelikeEngine.energyMaxForRun(run);
    run
      ..academic += item.statModifiers['academic'] ?? 0
      ..energy = energyDelta > 0
          ? max(run.energy, min(energyCap, run.energy + energyDelta))
          : max(0, run.energy + energyDelta)
      ..tech += item.statModifiers['tech'] ?? 0
      ..social += item.statModifiers['social'] ?? 0;
    CampusRoguelikeEngine.applyMoneyDelta(
      run,
      item.statModifiers['money'] ?? 0,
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
    required this.requirementZh,
    required this.requirementEn,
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
  final String requirementZh;
  final String requirementEn;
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

  static const List<CampusItemSynergy> catalog = <CampusItemSynergy>[
    CampusItemSynergy(
      id: 'focused_pair',
      nameZh: '专注共鸣',
      nameEn: 'Focused Resonance',
      requirementZh: '任意同方向装备 2 件',
      requirementEn: 'Any 2 same-track items',
      effectZh: '火花返还 +3 精力 · 火花倍率 +0.20×',
      effectEn: 'Spark refunds +3 Energy · +0.20× Spark multiplier',
      sparkEnergyRecovery: 3,
      sparkMultiplierPoints: 20,
    ),
    CampusItemSynergy(
      id: 'versatile_trio',
      nameZh: '多元搭配',
      nameEn: 'Balanced Loadout',
      requirementZh: '3 件不同方向装备',
      requirementEn: '3 distinct track items',
      effectZh: '火花返还 +3 精力 · 火花概率 +8% · 触发送 1 次免费换一批任务',
      effectEn: 'Spark refunds +3 Energy · Spark +8% · 1 free task refresh',
      sparkEnergyRecovery: 3,
      inspirationPercent: 8,
      sparkAutoRefreshBoard: true,
    ),
  ];

  static String normalizedTrack(String category) => switch (category) {
        'social_romance' || 'aesthetics_traffic' => 'social',
        _ => category,
      };

  bool matches(List<CampusItem> items, Map<String, int> categoryCounts) {
    final trackCounts = <String, int>{};
    for (final item in items) {
      final track = normalizedTrack(item.category);
      trackCounts.update(track, (v) => v + 1, ifAbsent: () => 1);
    }
    return switch (id) {
      'focused_pair' => trackCounts.values.any((count) => count >= 2),
      'versatile_trio' => items.length >= 3 && trackCounts.length >= 3,
      _ => false,
    };
  }

  static String? categoryLabel(
    String category, {
    required bool isChinese,
    bool isConsumable = false,
  }) {
    if (isConsumable) return isChinese ? '消耗品' : 'Consumable';
    return switch (category) {
      'ai_efficiency' => isChinese ? '效率' : 'Efficiency',
      'hardware_compute' => isChinese ? '算力' : 'Compute',
      'life_endurance' => isChinese ? '续航' : 'Stamina',
      'social_romance' ||
      'aesthetics_traffic' =>
        isChinese ? '社交' : 'Social',
      'home_side_hustle' => isChinese ? '搞钱' : 'Hustle',
      _ => null,
    };
  }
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
