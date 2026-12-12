import 'dart:math';

import '../models/campus_item.dart';
import '../models/campus_run.dart';
import 'campus_achievement_engine.dart';
import 'campus_balance_config.dart';
import 'campus_copy_config.dart';
import 'campus_fallback_policy.dart';
import 'campus_item_catalog.dart';
import 'campus_gameplay.dart';
import 'campus_gameplay_action_rules.dart';

part 'campus_item_synergies.dart';
part 'campus_item_modifier_pipeline.dart';

class CampusShopEngine {
  static const shopLockPrice = CampusBalanceConfig.shopLockPrice;
  static const shopRestockPrice = CampusModifierCaps.shopRestockPrice;
  static const _lockedOfferPrefix = 'lockedShopOffer:';
  static const _stockInitializedKey = 'shopStockInitialized';

  static CampusItem _requireItem(String domain, String itemId) =>
      campusItemsById[itemId] ??
      CampusFallbackPolicy.failMissingConfig(
        domain,
        'Unknown itemId "$itemId"',
      );

  static String _lockedOfferKey(String itemId) => '$_lockedOfferPrefix$itemId';

  static void _clearOfferLock(CampusRun run, String itemId) {
    run.roguelikeCounters.remove(_lockedOfferKey(itemId));
  }

  static bool isOfferLocked(CampusRun run, String itemId) =>
      CampusFallbackPolicy.counterOrZero(
        run.roguelikeCounters, _lockedOfferKey(itemId),
      ) == 1;

  static List<String> lockedOfferIds(CampusRun run) => [
        for (final entry in run.roguelikeCounters.entries)
          if (entry.key.startsWith(_lockedOfferPrefix) && entry.value == 1)
            entry.key.substring(_lockedOfferPrefix.length),
      ];

  static bool toggleOfferLock(CampusRun run, String itemId) {
    final item = _requireItem('shop.toggleOfferLock', itemId);
    if (item.price <= 0) return false;
    if (!item.isConsumable && run.ownedItemIds.contains(itemId)) return false;
    final key = _lockedOfferKey(itemId);
    if (isOfferLocked(run, itemId)) {
      _clearOfferLock(run, itemId);
      CampusActionRules.applyMoneyDelta(
        run,
        shopLockPrice,
        countAsEarned: false,
      );
      return true;
    }
    final offers = offersForWeek(run);
    if (!offers.any((offer) => offer.id == itemId)) return false;
    if (!CampusActionRules.spendMoney(run, shopLockPrice)) return false;
    _recordOffers(run, offers);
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
          .map((id) => _requireItem('shop.pacingUpgrade', id).statModifiers[modifier] ?? 0)
          .fold(0, (sum, value) => sum + value);

  static int ownedEventCapUpgradeBonus(CampusRun run) => eventCapUpgradeIds
      .where(run.ownedItemIds.contains)
      .map((id) =>
          _requireItem('shop.eventCapUpgrade', id).statModifiers['weeklyEventCapBonus'] ?? 0)
      .fold(0, (sum, value) => sum + value);

  static int restocksUsedThisWeek(CampusRun run) =>
      run.roguelikeCounters['shopRestockWeek'] == run.totalWeekPlayed
          ? CampusFallbackPolicy.counterOrZero(
              run.roguelikeCounters, 'shopRestocksUsed',
            )
          : 0;

  static int restockLimitForWeek(CampusRun run) {
    final unlockWeek =
        run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks
        ? CampusModifierCaps.shopSecondRestockSprintWeek
        : CampusModifierCaps.shopSecondRestockCampaignWeek;
    return run.totalWeekPlayed < unlockWeek
        ? 1
        : CampusModifierCaps.shopMaxRestocksPerWeek;
  }

  static int restocksRemainingThisWeek(CampusRun run) =>
      max(0, restockLimitForWeek(run) - restocksUsedThisWeek(run));

  static bool canRestockThisWeek(CampusRun run) =>
      restocksRemainingThisWeek(run) > 0;

  static bool restockOffers(CampusRun run, {int? seed}) {
    if (!canRestockThisWeek(run)) return false;
    if (!CampusActionRules.spendMoney(run, shopRestockPrice)) return false;
    final usedThisWeek = restocksUsedThisWeek(run) + 1;
    final totalCount = CampusFallbackPolicy.counterOrZero(
      run.roguelikeCounters, 'shopRestockCount',
    ) + 1;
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

  static List<CampusItem> offersForWeek(CampusRun run) {
    final savedIds = run.weeklyShopOfferIds.toSet();
    final uninitialized = savedIds.isEmpty &&
        run.roguelikeCounters[_stockInitializedKey] != 1;
    if (uninitialized ||
        savedIds.length > CampusModifierCaps.shopMaxOffersPerRefresh) {
      return _drawOffers(run, Random(run.seed * 31 + run.totalWeekPlayed));
    }
    final saved = [
      for (final id in savedIds)
        if (_requireItem('shop.weeklyOffer', id) case final item when
            item.price > 0 &&
                _isActionPointUpgradeAvailable(run, id) &&
                (item.isConsumable || !run.ownedItemIds.contains(id)))
          item,
    ];
    return List.unmodifiable(saved);
  }

  static void _recordOffers(CampusRun run, Iterable<CampusItem> offers) {
    run.weeklyShopOfferIds = [for (final item in offers) item.id];
    run.roguelikeCounters[_stockInitializedKey] = 1;
  }

  static List<CampusItem> refreshWeeklyOffers(
    CampusRun run, {
    int? seed,
    bool clearLocks = true,
  }) {
    final offers = _drawOffers(
      run, Random(seed ?? (run.seed * 31 + run.totalWeekPlayed)),
    );
    if (clearLocks) {
      run.roguelikeCounters.removeWhere(
        (key, _) => key.startsWith(_lockedOfferPrefix),
      );
    }
    _recordOffers(run, offers);
    return offers;
  }

  static List<CampusItem> _drawOffers(CampusRun run, Random random) {
    const cap = CampusModifierCaps.shopMaxOffersPerRefresh;
    final offers = <CampusItem>[
      for (final id in lockedOfferIds(run))
        if (_requireItem('shop.lockedOffer', id) case final item when
            item.price > 0 && _isActionPointUpgradeAvailable(run, id))
          if (item.isConsumable || !run.ownedItemIds.contains(id)) item,
    ].take(cap).toList();
    final selected = {for (final item in offers) item.id};
    final consumables = purchasableConsumableCampusItems
        .where((item) => !selected.contains(item.id))
        .toList();
    final equipment = purchasablePermanentCampusItems
        .where((item) =>
            !selected.contains(item.id) &&
            !run.ownedItemIds.contains(item.id) &&
            _isActionPointUpgradeAvailable(run, item.id))
        .toList();

    final isRestock = restocksUsedThisWeek(run) > 0;
    final previous = isRestock ? run.weeklyShopOfferIds.toSet() : <String>{};
    void addFrom(List<CampusItem> candidates, List<CampusItem> pool) {
      if (offers.length >= cap) return;
      final fresh = candidates.where((item) => !previous.contains(item.id)).toList();
      final item = _drawWeighted(fresh.isEmpty ? candidates : fresh, run, random);
      if (item == null) return;
      offers.add(item);
      pool.remove(item);
    }

    if (!offers.any((item) => item.isConsumable)) {
      addFrom(consumables, consumables);
    }
    final targetRarities = List<CampusItemRarity>.of(_stagePassiveRarities(run));
    final progression = [
      for (final group in const [eventCapUpgradeIds, actionPointUpgradeIds])
        if (!offers.any((item) => group.contains(item.id)))
          if (equipment.where((item) => group.contains(item.id)).firstOrNull
              case final upgrade?)
            upgrade,
    ];
    // Reserve one slot for progression so ordinary gear still gets shelf space.
    if (offers.length < cap && progression.isNotEmpty) {
      final cycle = run.totalWeekPlayed + restocksUsedThisWeek(run);
      final upgrade = progression[cycle % progression.length];
      offers.add(upgrade);
      equipment.remove(upgrade);
      targetRarities.remove(upgrade.rarity);
    }
    for (final rarity in targetRarities) {
      if (offers.length >= cap || equipment.isEmpty) break;
      final matching = equipment.where((item) => item.rarity == rarity).toList();
      addFrom(matching.isEmpty ? equipment : matching, equipment);
    }
    while (offers.length < cap && consumables.isNotEmpty) {
      addFrom(consumables, consumables);
    }
    return List.unmodifiable(offers);
  }

  static List<CampusItemRarity> _stagePassiveRarities(CampusRun run) {
    final week = run.totalWeekPlayed;
    if (run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks) {
      if (week <= CampusModifierCaps.shopRaritySprintEarlyMaxWeek) {
        return const [
          CampusItemRarity.common,
          CampusItemRarity.rare,
          CampusItemRarity.rare,
        ];
      }
      if (week <= CampusModifierCaps.shopRaritySprintMidMaxWeek) {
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
    if (week <= CampusModifierCaps.shopRarityFullEarlyMaxWeek) {
      return const [
        CampusItemRarity.common,
        CampusItemRarity.common,
        CampusItemRarity.rare,
      ];
    }
    if (week <= CampusModifierCaps.shopRarityFullMidMaxWeek) {
      return const [
        CampusItemRarity.common,
        CampusItemRarity.rare,
        CampusItemRarity.rare,
      ];
    }
    if (week <= CampusModifierCaps.shopRarityFullLateMaxWeek) {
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
    final item = _requireItem('shop.purchase', itemId);
    if (item.price <= 0) return false;
    if (!_isActionPointUpgradeAvailable(run, itemId)) return false;
    if (!item.isConsumable && run.ownedItemIds.contains(itemId)) return false;
    final offers = offersForWeek(run);
    if (!offers.any((offer) => offer.id == itemId)) return false;
    final price = ItemModifierPipeline.forRun(run).purchasePrice(item);
    final nextCount =
        item.isConsumable ? _nextConsumableCount(run, itemId) : null;
    if (item.isConsumable && nextCount == null) return false;
    if (!CampusActionRules.spendMoney(run, price)) return false;
    _recordOffers(run, offers.where((offer) => offer.id != itemId));
    _clearOfferLock(run, itemId);
    if (price < item.price) {
      run.roguelikeCounters.update(
        'discountedPurchases',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (nextCount != null) {
      run.consumables[itemId] = nextCount;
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
    final isSprint =
        run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks;
    final unlockTable = isSprint
        ? CampusModifierCaps.shopItemUnlockWeeksSprint
        : CampusModifierCaps.shopItemUnlockWeeksFull;
    final unlockWeek = unlockTable[itemId] ?? 0;
    return run.totalWeekPlayed >= unlockWeek;
  }

  static void _autoEquipPurchasedItem(CampusRun run, String itemId) {
    equip(run, itemId);
  }

  static int? _nextConsumableCount(CampusRun run, String itemId) {
    final current = max(0, run.consumables[itemId] ?? 0);
    final next = current + 1;
    return next > current ? next : null;
  }

  static bool hasRoomForItemGrant(CampusRun run, String itemId) =>
      !_requireItem('shop.hasRoomForItemGrant', itemId).isConsumable ||
      _nextConsumableCount(run, itemId) != null;

  static bool grantItem(CampusRun run, String itemId) {
    final item = _requireItem('shop.grantItem', itemId);
    if (item.isConsumable) {
      final nextCount = _nextConsumableCount(run, itemId);
      if (nextCount == null) return false;
      run.consumables[itemId] = nextCount;
    } else if (!run.ownedItemIds.contains(itemId)) {
      run.ownedItemIds.add(itemId);
      _clearOfferLock(run, itemId);
    }
    return true;
  }

  static bool canUseConsumable(CampusRun run, String itemId) {
    final item = _requireItem('shop.canUseConsumable', itemId);
    final count = run.consumables[itemId] ?? 0;
    if (!item.isConsumable || count <= 0) return false;
    final bonuses = item.statModifiers;
    final energyDelta = bonuses['energy'] ?? 0;
    if (energyDelta < 0 && run.energy < -energyDelta) return false;
    return (bonuses['academic'] ?? 0) != 0 && run.academic < CampusBalanceConfig.maxCoreStat ||
        (bonuses['tech'] ?? 0) != 0 && run.tech < CampusBalanceConfig.maxCoreStat ||
        (bonuses['social'] ?? 0) != 0 && run.social < CampusBalanceConfig.maxCoreStat ||
        energyDelta > 0 &&
            run.energy < CampusActionRules.energyMaxForRun(run) ||
        (bonuses['money'] ?? 0) != 0 ||
        (bonuses['sparkIgnitionPercent'] ?? 0) >
            run.counters.sparkIgnitionPercent ||
        (bonuses['sparkIgnitionMultiplierPoints'] ?? 0) >
            run.counters.sparkIgnitionMultiplierPoints;
  }

  static bool useConsumable(CampusRun run, String itemId) {
    if (!canUseConsumable(run, itemId)) return false;
    final item = _requireItem('shop.useConsumable', itemId);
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
    final energyCap = CampusActionRules.energyMaxForRun(run);
    run
      ..academic = (run.academic + (item.statModifiers['academic'] ?? 0))
          .clamp(0, CampusBalanceConfig.maxCoreStat)
      ..energy = energyDelta > 0
          ? max(run.energy, min(energyCap, run.energy + energyDelta))
          : max(0, run.energy + energyDelta)
      ..tech = (run.tech + (item.statModifiers['tech'] ?? 0))
          .clamp(0, CampusBalanceConfig.maxCoreStat)
      ..social = (run.social + (item.statModifiers['social'] ?? 0))
          .clamp(0, CampusBalanceConfig.maxCoreStat);
    CampusActionRules.applyMoneyDelta(
      run,
      item.statModifiers['money'] ?? 0,
    );
    return true;
  }

  static bool equip(CampusRun run, String itemId) {
    final item = _requireItem('shop.equip', itemId);
    if (item.isConsumable || !run.ownedItemIds.contains(itemId)) {
      return false;
    }

    final alreadyEquipped = run.equippedItemIds.contains(itemId);

    if (alreadyEquipped) return true;

    final equipped = run.equipItem(itemId);
    if (equipped && !alreadyEquipped) _recordEquipmentEquip(run);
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
    var weight = CampusModifierCaps.shopOfferBaseWeight;
    final modifiers = item.statModifiers;
    if (run.traitId == 'perfect_gpa' &&
        (modifiers['academicPercent'] ?? 0) > 0) {
      weight += CampusModifierCaps.shopOfferTraitMatchBonus;
    }
    if (run.traitId == 'tech_lover' && (modifiers['techPercent'] ?? 0) > 0) {
      weight += CampusModifierCaps.shopOfferTraitMatchBonus;
    }
    if (run.traitId == 'have_fun' &&
        ((modifiers['restBonus'] ?? 0) > 0 ||
            (modifiers['energyCostReductionPercent'] ?? 0) > 0)) {
      weight += CampusModifierCaps.shopOfferTraitMatchBonus;
    }
    if (run.traitId == 'popular_maybe' &&
        (modifiers['socialPercent'] ?? 0) > 0) {
      weight += CampusModifierCaps.shopOfferTraitMatchBonus;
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
      weight += CampusModifierCaps.shopOfferSeasonPlanMatchBonus;
    }
    return weight;
  }
}
