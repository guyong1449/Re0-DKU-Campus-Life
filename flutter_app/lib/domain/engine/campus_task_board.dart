import '../models/campus_spark_context.dart';
import 'campus_engine.dart';
import 'dart:math';

import '../models/campus_item.dart';
import '../models/campus_run.dart';
import '../models/campus_task_card.dart';
import '../models/campus_activity.dart';
import 'campus_balance_config.dart';
import 'campus_item_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_shop_engine.dart';
import 'campus_achievement_engine.dart';

class CampusTaskTemplate {
  const CampusTaskTemplate({
    required this.id,
    required this.actionId,
    required this.titleZh,
    required this.titleEn,
    required this.detailZh,
    required this.detailEn,
    required this.rarity,
    this.rewardStat,
    this.rewardAmount = 0,
  });

  final String id;
  final String actionId;
  final String titleZh;
  final String titleEn;
  final String detailZh;
  final String detailEn;
  final CampusItemRarity rarity;
  final String? rewardStat;
  final int rewardAmount;

  CampusActivityDomain get activityDomain =>
      campusActivityDomainFor(actionId);
}

const campusTaskTemplates = <String, CampusTaskTemplate>{
  'weekly_class': CampusTaskTemplate(
    id: 'weekly_class',
    actionId: 'class',
    titleZh: '认真上一节主课',
    titleEn: 'Finish a core class',
    detailZh: '课程行动 ×1',
    detailEn: 'Class action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'academic',
  ),
  'weekly_research': CampusTaskTemplate(
    id: 'weekly_research',
    actionId: 'research',
    titleZh: '推进一轮实验',
    titleEn: 'Advance an experiment',
    detailZh: '科研行动 ×1',
    detailEn: 'Research action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'tech',
  ),
  'weekly_social': CampusTaskTemplate(
    id: 'weekly_social',
    actionId: 'social',
    titleZh: '找朋友聊一会儿',
    titleEn: 'Catch up with someone',
    detailZh: '社交行动 ×1',
    detailEn: 'Social action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
  ),
  'weekly_meal': CampusTaskTemplate(
    id: 'weekly_meal',
    actionId: 'meal',
    titleZh: '好好吃顿饭',
    titleEn: 'Make time for a meal',
    detailZh: '用餐行动 ×1',
    detailEn: 'Meal action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
  ),
  'weekly_work': CampusTaskTemplate(
    id: 'weekly_work',
    actionId: 'work',
    titleZh: '去值一班岗',
    titleEn: 'Take a campus shift',
    detailZh: '打工行动 ×1',
    detailEn: 'Work action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'money',
  ),
  'weekly_life': CampusTaskTemplate(
    id: 'weekly_life',
    actionId: 'life',
    titleZh: '出去逛逛放松',
    titleEn: 'Head out for a break',
    detailZh: '校园生活 ×1',
    detailEn: 'Campus life ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
  ),
  'common_print_run': CampusTaskTemplate(
    id: 'common_print_run',
    actionId: 'class',
    titleZh: '截止前交定稿',
    titleEn: 'Submit final draft',
    detailZh: '普通补给开启 · 学业 +4',
    detailEn: 'Common supply · Academic +4',
    rarity: CampusItemRarity.common,
    rewardStat: 'academic',
    rewardAmount: 4,
  ),
  'common_meal_intro': CampusTaskTemplate(
    id: 'common_meal_intro',
    actionId: 'meal',
    titleZh: '约饭认识新朋友',
    titleEn: 'Meal & new friend',
    detailZh: '普通补给开启 · 人际 +4',
    detailEn: 'Common supply · Social +4',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
    rewardAmount: 4,
  ),
  'rare_gpu_night': CampusTaskTemplate(
    id: 'rare_gpu_night',
    actionId: 'research',
    titleZh: '趁机跑一轮实验',
    titleEn: 'Run an idle-node job',
    detailZh: '稀有道具开启 · 技能 +8',
    detailEn: 'Rare item · Skill +8',
    rarity: CampusItemRarity.rare,
    rewardStat: 'tech',
    rewardAmount: 8,
  ),
  'rare_audit_session': CampusTaskTemplate(
    id: 'rare_audit_session',
    actionId: 'class',
    titleZh: '旁听跨专业课',
    titleEn: 'Cross-major audit',
    detailZh: '稀有道具开启 · 学业 +8',
    detailEn: 'Rare item · Academic +8',
    rarity: CampusItemRarity.rare,
    rewardStat: 'academic',
    rewardAmount: 8,
  ),
};

class CampusDailyDropResult {
  const CampusDailyDropResult({
    this.itemId,
    this.guaranteed = false,
    this.inspired = false,
  });

  final String? itemId;
  final bool guaranteed;
  final bool inspired;

  bool get dropped => itemId != null;
}

class CampusSurpriseDropResult {
  const CampusSurpriseDropResult({this.itemId});

  final String? itemId;

  bool get dropped => itemId != null;
}

class CampusFlowComboCashOutResult {
  const CampusFlowComboCashOutResult({
    required this.bankedStacks,
    required this.moneyGained,
    required this.energyGained,
    this.droppedItemId,
  });

  final int bankedStacks;
  final int moneyGained;
  final int energyGained;
  final String? droppedItemId;
}

class CampusTaskCompletionResult {
  const CampusTaskCompletionResult({
    required this.card,
    required this.comboBefore,
    required this.comboAfter,
    required this.rewardStat,
    required this.rewardAmount,
  });

  final CampusTaskCard card;
  final int comboBefore;
  final int comboAfter;
  final String? rewardStat;
  final int rewardAmount;
}

class CampusTaskBoardEngine {
  static const normalSlotCount = CampusSparkAndTaskBalance.normalSlotCount;
  static const paidRefreshCost = CampusSparkAndTaskBalance.paidRefreshCost;
  static const baseDropChance = CampusSparkAndTaskBalance.baseDropChance;
  static const rareDropChance = CampusSparkAndTaskBalance.rareDropChance;
  static const surpriseDropChance = CampusSparkAndTaskBalance.surpriseDropChance;
  static const surpriseRareChance = CampusSparkAndTaskBalance.surpriseRareChance;
  static const _normalTemplateIds = <String>[
    'weekly_class',
    'weekly_research',
    'weekly_social',
    'weekly_meal',
    'weekly_work',
    'weekly_life',
  ];
  static const _commonLockedTemplateIds = <String>[
    'common_print_run',
    'common_meal_intro',
  ];
  static const _rareLockedTemplateIds = <String>[
    'rare_gpu_night',
    'rare_audit_session',
  ];

  static CampusTaskTemplate templateFor(CampusTaskCard card) =>
      campusTaskTemplates[card.templateId]!;

  static int refreshPrice(CampusRun run) =>
      run.taskBoardRefreshWeek != run.totalWeekPlayed ||
              run.taskBoardRefreshCount == 0
          ? 0
          : paidRefreshCost;

  static bool canShowLockedTask(CampusRun run) {
    if (run.totalWeekPlayed <= 1) return false;
    final hasActedThisWeek = run.counters.actionSlot > 1;
    final hasSupply = run.consumables.values.any((count) => count > 0) ||
        run.ownedItemIds.isNotEmpty;
    return hasActedThisWeek || hasSupply;
  }

  static void ensureBoard(CampusRun run, {Random? rng}) {
    if (run.taskBoardWeek != run.totalWeekPlayed) {
      run
        ..taskBoardWeek = run.totalWeekPlayed
        ..taskBoardRefreshWeek = run.totalWeekPlayed
        ..taskBoardRefreshCount = 0
        ..taskBoard = []
        ..lockedTaskCard = null;
    }
    _refillNormalCards(run, rng: rng);
    if (canShowLockedTask(run)) {
      run.lockedTaskCard ??= _drawLockedCard(run, rng: rng);
    } else if (run.lockedTaskCard != null && !run.lockedTaskCard!.unlocked) {
      run.lockedTaskCard = null;
    }
  }

  static void resetForNewWeek(CampusRun run, {Random? rng}) {
    run
      ..taskBoardWeek = 0
      ..lastCompletedTaskCardId = null;
    ensureBoard(run, rng: rng);
  }

  static void grantFreeRefresh(CampusRun run) {
    ensureBoard(run);
    run
      ..taskBoardRefreshWeek = run.totalWeekPlayed
      ..taskBoardRefreshCount = 0;
  }

  static bool refreshBoard(CampusRun run, {Random? rng}) {
    ensureBoard(run, rng: rng);
    final price = refreshPrice(run);
    if (!CampusRoguelikeEngine.spendMoney(run, price)) return false;
    run
      ..taskBoard = []
      ..taskBoardRefreshWeek = run.totalWeekPlayed
      ..taskBoardRefreshCount += 1;
    _refillNormalCards(run, rng: rng);
    return true;
  }

  static bool unlockLockedTask(CampusRun run, String itemId) {
    ensureBoard(run);
    final card = run.lockedTaskCard;
    final item = campusItemsById[itemId];
    if (card == null || card.unlocked || item == null) return false;
    if (card.rarity == CampusItemRarity.common) {
      final count = run.consumables[itemId] ?? 0;
      if (!item.isConsumable ||
          item.rarity != CampusItemRarity.common ||
          count <= 0) {
        return false;
      }
      if (count == 1) {
        run.consumables.remove(itemId);
      } else {
        run.consumables[itemId] = count - 1;
      }
    } else {
      if (item.rarity == CampusItemRarity.common) return false;
      if (item.isConsumable) {
        final count = run.consumables[itemId] ?? 0;
        if (count <= 0) return false;
        if (count == 1) {
          run.consumables.remove(itemId);
        } else {
          run.consumables[itemId] = count - 1;
        }
      } else if (!run.ownedItemIds.contains(itemId)) {
        return false;
      }
    }
    run.lockedTaskCard = card.copyWith(unlocked: true);
    return true;
  }

  static String? unlockItemId(CampusRun run, CampusTaskCard card) {
    if (card.rarity == CampusItemRarity.common) {
      for (final entry in run.consumables.entries) {
        final item = campusItemsById[entry.key];
        if (entry.value > 0 &&
            item?.isConsumable == true &&
            item?.rarity == CampusItemRarity.common) {
          return entry.key;
        }
      }
      return null;
    }
    for (final id in run.ownedItemIds) {
      if (campusItemsById[id]?.rarity != null &&
          campusItemsById[id]?.rarity != CampusItemRarity.common) {
        return id;
      }
    }
    for (final entry in run.consumables.entries) {
      if (entry.value > 0 &&
          campusItemsById[entry.key]?.rarity != null &&
          campusItemsById[entry.key]?.rarity != CampusItemRarity.common) {
        return entry.key;
      }
    }
    return null;
  }

  static CampusTaskCard? cardForAction(
    CampusRun run,
    int cardId,
    String actionId,
  ) {
    ensureBoard(run);
    for (final card in run.taskBoard) {
      if (card.id == cardId &&
          (card.actionId == actionId ||
              campusActivityDomainsMatch(card.actionId, actionId))) {
        return card;
      }
    }
    final locked = run.lockedTaskCard;
    if (locked?.id == cardId &&
        (locked?.actionId == actionId ||
            campusActivityDomainsMatch(locked!.actionId, actionId)) &&
        locked?.unlocked == true) {
      return locked;
    }
    return null;
  }

  static List<CampusTaskCard> matchingActiveCards(
    CampusRun run,
    String actionId, {
    int? primaryCardId,
    bool ensureInitialized = true,
  }) {
    if (ensureInitialized) ensureBoard(run);
    final matches = <CampusTaskCard>[];
    for (final card in run.taskBoard) {
      if (card.actionId == actionId ||
          campusActivityDomainsMatch(card.actionId, actionId)) {
        matches.add(card);
      }
    }
    final locked = run.lockedTaskCard;
    if (locked != null &&
        locked.unlocked &&
        (locked.actionId == actionId ||
            campusActivityDomainsMatch(locked.actionId, actionId))) {
      matches.add(locked);
    }
    if (primaryCardId != null) {
      matches.sort((a, b) {
        if (a.id == primaryCardId) return -1;
        if (b.id == primaryCardId) return 1;
        return 0;
      });
    }
    return matches;
  }

  static int _taskReward(
    CampusRun run,
    CampusTaskCard card,
    int combo, {
    Map<String, int>? previewCarry,
    double sparkMultiplier = 1,
    CampusSparkContext? sparkContext,
  }) {
    final template = templateFor(card);
    final stat = template.rewardStat;
    final bonus = combo * (stat == 'money'
        ? CampusSparkAndTaskBalance.taskComboMoneyPerStack
        : CampusSparkAndTaskBalance.taskComboStatPerStack);
    final base = template.rewardAmount + bonus;
    if (stat == null) return base;
    return AchievementBonusSnapshot.enhancedPayout(
      run,
      CampusSparkEngine.boostPositiveReward(run, stat, base, sparkMultiplier,
          sparkContext: sparkContext),
      source: 'task:$stat',
      previewCarry: previewCarry,
    );
  }

  /// Base payout without a Spark. A failed risky choice pays no task reward.
  static Map<String, int> previewMatchingTaskRewards(
    CampusRun run,
    String actionId, {
    int? primaryCardId,
  }) {
    final cards = matchingActiveCards(run, actionId,
        primaryCardId: primaryCardId, ensureInitialized: false);
    const cap = CampusSparkAndTaskBalance.maxFlowCombo;
    var combo = run.flowCombo.clamp(0, cap);
    final totals = <String, int>{};
    final previewCarry = <String, int>{};
    for (final card in cards) {
      final stat = templateFor(card).rewardStat;
      if (stat != null) {
        final amount = _taskReward(run, card, combo, previewCarry: previewCarry);
        totals.update(stat, (value) => value + amount, ifAbsent: () => amount);
      }
      combo = min(cap, combo + 1);
    }
    return Map.unmodifiable(totals);
  }

  static ({int stacks, int money, int energy, bool dropsItem})?
      previewCashOut(CampusRun run) {
    if (run.flowCombo < CampusSparkAndTaskBalance.flowComboCashOutMinStacks) {
      return null;
    }
    final stacks = run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
    return (
      stacks: stacks,
      money: stacks * CampusSparkAndTaskBalance.flowComboCashOutMoneyPerStack,
      energy: min(stacks,
          max(0, CampusRoguelikeEngine.energyMaxForRun(run) - run.energy)),
      dropsItem: stacks >= CampusSparkAndTaskBalance.flowComboCashOutDropThreshold,
    );
  }

  static CampusTaskCompletionResult completeTask(
    CampusRun run,
    CampusTaskCard card, {
    required bool flipped,
    Random? rng,
    double sparkMultiplier = 1,
    CampusSparkContext? sparkContext,
  }) {
    final template = templateFor(card);
    final comboBefore = run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
    var rewardAmount = 0;
    if (flipped) {
      run.flowCombo = 0;
    } else {
      rewardAmount = _taskReward(run, card, comboBefore,
          sparkMultiplier: sparkMultiplier, sparkContext: sparkContext);
      _applyReward(run, template.rewardStat, rewardAmount);
      run.flowCombo = min(CampusSparkAndTaskBalance.maxFlowCombo, comboBefore + 1);
      if (template.id == 'rare_gpu_night') {
        run.roguelikeCounters.update(
          'completedGpuExperiments',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      }
    }
    if (run.lockedTaskCard?.id == card.id) {
      run.lockedTaskCard = null;
    } else {
      run.taskBoard.removeWhere((candidate) => candidate.id == card.id);
      _refillNormalCards(run, rng: rng);
    }
    run.lastCompletedTaskCardId = card.id;
    return CampusTaskCompletionResult(
      card: card,
      comboBefore: comboBefore,
      comboAfter: run.flowCombo,
      rewardStat: template.rewardStat,
      rewardAmount: rewardAmount,
    );
  }

  static CampusFlowComboCashOutResult? cashOutFlowCombo(
    CampusRun run, {
    Random? rng,
  }) {
    final preview = previewCashOut(run);
    if (preview == null) return null;
    run.flowCombo = 0;
    CampusRoguelikeEngine.applyMoneyDelta(run, preview.money);
    run.energy += preview.energy;

    String? droppedItemId;
    if (preview.dropsItem) {
      droppedItemId = _pickPoolDrop(
        run,
        campusSurpriseDropPool,
        1,
        rng ?? _surpriseRandom(run, 'cashOutFlowCombo'),
        guaranteedRare: true,
      );
      if (droppedItemId != null) CampusShopEngine.grantItem(run, droppedItemId);
    }
    return CampusFlowComboCashOutResult(
      bankedStacks: preview.stacks,
      moneyGained: preview.money,
      energyGained: preview.energy,
      droppedItemId: droppedItemId,
    );
  }

  static List<String> dropPoolForAction(String actionId) =>
      campusDirectedDropPools[actionId] ?? const [];

  static CampusDailyDropResult rollDirectedDrop(
    CampusRun run,
    String actionId, {
    required bool inspired,
    Random? rng,
  }) {
    final pool = dropPoolForAction(actionId);
    if (pool.isEmpty) return const CampusDailyDropResult();
    final random = rng ?? _dropRandom(run, actionId);
    final pity = run.dailyDropMisses >= 2;
    final shouldDrop = inspired || pity || random.nextDouble() < baseDropChance;
    if (!shouldDrop) {
      run
        ..dailyDropMisses += 1
        ..lastDailyDropItemId = null
        ..lastDailyDropGuaranteed = false;
      return const CampusDailyDropResult();
    }
    final itemId = _pickPoolDrop(run, pool, rareDropChance, random);
    if (itemId == null) return const CampusDailyDropResult();
    CampusShopEngine.grantItem(run, itemId);
    run
      ..dailyDropMisses = 0
      ..lastDailyDropItemId = itemId
      ..lastDailyDropGuaranteed = inspired || pity;
    return CampusDailyDropResult(
      itemId: itemId,
      guaranteed: inspired || pity,
      inspired: inspired,
    );
  }

  static CampusSurpriseDropResult rollSurpriseDrop(
    CampusRun run,
    String actionId, {
    Random? rng,
  }) {
    run.lastSurpriseDropItemId = null;
    if (!campusDirectedDropPools.containsKey(actionId)) {
      return const CampusSurpriseDropResult();
    }
    final random = rng ?? _surpriseRandom(run, actionId);
    if (random.nextDouble() >= surpriseDropChance) {
      return const CampusSurpriseDropResult();
    }
    final itemId = _pickPoolDrop(run, campusSurpriseDropPool, surpriseRareChance, random);
    if (itemId == null) return const CampusSurpriseDropResult();
    CampusShopEngine.grantItem(run, itemId);
    run.lastSurpriseDropItemId = itemId;
    return CampusSurpriseDropResult(itemId: itemId);
  }

  static String? _pickPoolDrop(
    CampusRun run, Iterable<String> pool, double rareChance, Random rng, {
    bool guaranteedRare = false,
  }) {
    final common = <String>[];
    final rare = <String>[];
    for (final id in pool) {
      final item = campusItemsById[id];
      if (item == null) continue;
      if (item.rarity == CampusItemRarity.common) {
        common.add(id);
      } else if (!run.ownedItemIds.contains(id) &&
          (!guaranteedRare || (run.consumables[id] ?? 0) == 0)) {
        rare.add(id);
      }
    }
    final useRare = rare.isNotEmpty &&
        (guaranteedRare ||
            rng.nextDouble() <
                rareChance +
                    AchievementBonusSnapshot.fromRun(run)
                        .fraction(AchievementBonusKind.rareDrop));
    final candidates = useRare ? rare : common;
    return candidates.isEmpty ? null : candidates[rng.nextInt(candidates.length)];
  }

  static bool isResearchTaskUnlocked(CampusRun run) => run.totalWeekPlayed >= 3;

  static void _refillNormalCards(CampusRun run, {Random? rng}) {
    final random = rng ?? _boardRandom(run, 17 + run.nextTaskCardId);
    final allowResearch = isResearchTaskUnlocked(run);
    while (run.taskBoard.length < normalSlotCount) {
      final used = run.taskBoard.map((card) => card.templateId).toSet();
      final choices = _normalTemplateIds
          .where((id) =>
              !used.contains(id) &&
              (allowResearch || campusTaskTemplates[id]?.actionId != 'research'))
          .toList();
      final templateId = choices[random.nextInt(choices.length)];
      final template = campusTaskTemplates[templateId]!;
      run.taskBoard.add(CampusTaskCard(
        id: run.nextTaskCardId++,
        templateId: template.id,
        actionId: template.actionId,
        rarity: template.rarity,
        offeredWeek: run.totalWeekPlayed,
      ));
    }
  }

  static CampusTaskCard _drawLockedCard(CampusRun run, {Random? rng}) {
    final random = rng ?? _boardRandom(run, 83 + run.nextTaskCardId);
    final rareUnlocked =
        run.totalWeekPlayed >= (run.campaignWeeks == 7 ? 3 : 5);
    final rarity = rareUnlocked && random.nextDouble() < .45
        ? CampusItemRarity.rare
        : CampusItemRarity.common;
    final rawPool = rarity == CampusItemRarity.rare
        ? _rareLockedTemplateIds
        : _commonLockedTemplateIds;
    final pool = isResearchTaskUnlocked(run)
        ? rawPool
        : rawPool
            .where((id) => campusTaskTemplates[id]?.actionId != 'research')
            .toList();
    final template = campusTaskTemplates[pool[random.nextInt(pool.length)]]!;
    return CampusTaskCard(
      id: run.nextTaskCardId++,
      templateId: template.id,
      actionId: template.actionId,
      rarity: template.rarity,
      offeredWeek: run.totalWeekPlayed,
      requiresUnlock: true,
      unlocked: false,
    );
  }

  static void _applyReward(CampusRun run, String? stat, int amount) {
    if (stat == null || amount <= 0) return;
    switch (stat) {
      case 'academic':
        run.academic += amount;
      case 'tech':
        run.tech += amount;
      case 'social':
        run.social += amount;
      case 'money':
        run.roguelikeCounters['lastOverflowCash'] =
            CampusRoguelikeEngine.applyMoneyDelta(
                run, amount * CampusBalanceConfig.overflowItemCashValue);
    }
  }

  static Random _boardRandom(CampusRun run, int salt) => Random(
        run.seed * 1009 + run.totalWeekPlayed * 97 + salt * 31,
      );

  static Random _dropRandom(CampusRun run, String actionId) => Random(
        run.seed * 1543 +
            run.totalWeekPlayed * 193 +
            run.counters.actionSlot * 37 +
            switch (actionId) {
              'class' => 11,
              'research' => 23,
              'social' => 31,
              'meal' => 41,
              'work' => 53,
              _ => 67,
            },
      );

  static Random _surpriseRandom(CampusRun run, String actionId) => Random(
        run.seed * 1999 +
            run.totalWeekPlayed * 211 +
            run.counters.actionSlot * 43 +
            switch (actionId) {
              'class' => 101,
              'research' => 211,
              'social' => 307,
              'meal' => 401,
              'work' => 503,
              _ => 601,
            },
      );
}
