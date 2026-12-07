import 'dart:math';

import '../models/campus_item.dart';
import '../models/campus_run.dart';
import 'campus_engine.dart';
import 'campus_achievement_engine.dart';
import 'campus_item_catalog.dart';

class CampusShopEngine {
  static const riskInsightBonus = riskInsightBonusPoints / 100;
  static const riskInsightBonusPoints = 20;
  // Kept under the old API name so saves and callers that know these IDs keep
  // working. They are now permanent energy upgrades, not AP upgrades.
  static const actionPointUpgradeIds = <String>[
    'time_block_planner',
    'dual_core_schedule',
  ];

  static int ownedPacingUpgradeModifier(
    CampusRun run,
    String modifier,
  ) =>
      actionPointUpgradeIds
          .where(run.ownedItemIds.contains)
          .map((id) => campusItemsById[id]?.statModifiers[modifier] ?? 0)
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
    final pendingActionPointUpgrade = actionPointUpgradeIds
        .where((id) =>
            !run.ownedItemIds.contains(id) &&
            _isActionPointUpgradeAvailable(run, id))
        .map((id) => campusItemsById[id])
        .whereType<CampusItem>()
        .firstOrNull;
    if (pendingActionPointUpgrade != null) {
      passives.add(pendingActionPointUpgrade);
      passivePool.removeWhere(
        (item) => item.id == pendingActionPointUpgrade.id,
      );
    }
    while (passives.length < 2 && passivePool.isNotEmpty) {
      final usedRarities = {for (final item in passives) item.rarity};
      final diversePool = usedRarities.isEmpty
          ? passivePool
          : passivePool
              .where((item) => !usedRarities.contains(item.rarity))
              .toList();
      final candidatePool = diversePool.isNotEmpty ? diversePool : passivePool;
      final selected = _drawWeighted(candidatePool, run, random);
      if (selected == null) break;
      passives.add(selected);
      passivePool.removeWhere((item) => item.id == selected.id);
    }
    final offers = <CampusItem>[
      if (consumable != null) consumable,
      ...passives,
    ];
    run.weeklyShopOfferIds = [for (final item in offers) item.id];
    return List.unmodifiable(offers);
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
    if (run.money < price) return false;
    run.money -= price;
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
    final unlockWeek = switch (itemId) {
      'dual_core_schedule' => run.campaignWeeks == 7 ? 4 : 12,
      'pomodoro_timer' => run.campaignWeeks == 7 ? 5 : 6,
      'neck_massager' => run.campaignWeeks == 7 ? 99 : 12,
      'gan_fast_charger' => run.campaignWeeks == 7 ? 99 : 17,
      _ => 0,
    };
    return run.totalWeekPlayed >= unlockWeek;
  }

  static void _autoEquipPurchasedItem(CampusRun run, String itemId) {
    if (actionPointUpgradeIds.contains(itemId)) {
      return;
    }
    equip(run, itemId);
  }

  static bool grantItem(CampusRun run, String itemId) {
    final item = campusItemsById[itemId];
    if (item == null || itemId == 'printing_voucher') return false;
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
    final useful = (bonuses['academic'] ?? 0) != 0 && run.academic < 100 ||
        (bonuses['tech'] ?? 0) != 0 && run.tech < 100 ||
        (bonuses['social'] ?? 0) != 0 && run.social < 100 ||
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
      ..money += item.statModifiers['money'] ?? 0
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
        actionPointUpgradeIds.contains(itemId) ||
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

  double statMultiplier(String stat) =>
      1 + _boundedPercent('${stat}Percent', maximum: 100) / 100;

  double performanceChanceBonus(String stat) {
    final key = switch (stat) {
      'money' => 'moneyGainPercent',
      'energy' => 'energyCostReductionPercent',
      _ => '${stat}Percent',
    };
    return _boundedPercent(key, maximum: 30) / 200;
  }

  double riskChanceBonus(String stat) {
    final statBonus = performanceChanceBonus(stat);
    final generalBonus =
        _boundedPercent('riskChancePercent', maximum: 20) / 100;
    return (statBonus + generalBonus).clamp(0, .20);
  }

  double opportunityWeightMultiplier(String stat) =>
      1 + performanceChanceBonus(stat) * 3;

  double get crossMajorEventWeightMultiplier =>
      1 + _boundedPercent('crossMajorEventWeightPercent', maximum: 60) / 100;

  double get moneyGainMultiplier =>
      1 + _boundedPercent('moneyGainPercent', maximum: 100) / 100;

  double get energyCostMultiplier =>
      1 - _boundedPercent('energyCostReductionPercent', maximum: 60) / 100;

  double get socialCostMultiplier =>
      1 - _boundedPercent('socialCostReductionPercent', maximum: 75) / 100;

  double get shopPriceMultiplier =>
      (1 - _boundedPercent('shopDiscountPercent', maximum: 50) / 100) *
      (1 - achievementDiscount);

  double get inspirationChanceBonus =>
      _sumModifier('inspirationPercent').clamp(0, 45) / 100;

  double get sparkMultiplierBonus =>
      _sumModifier('sparkMultiplierPoints').clamp(0, 120) / 100;

  double lowEnergySparkMultiplierBonus(int energy) => energy < 40
      ? _sumModifier('lowEnergySparkMultiplierPoints').clamp(0, 50) / 100
      : 0;

  int get sparkEnergyRecoveryBonus =>
      _sumModifier('sparkEnergyRecovery').clamp(0, 10);

  int get sparkMoneyBonus => _sumModifier('sparkMoneyBonus').clamp(0, 60);

  int get restRecoveryBonus => _sumModifier('restBonus').clamp(0, 30);

  double ifAffinityMultiplier(String routeId) {
    final matches =
        items.where((item) => item.ifAffinityRouteId == routeId).length;
    return 1 + min(matches * 0.15, 0.45);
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
