import '../models/campus_spark_context.dart';
import 'campus_engine.dart';
import 'dart:math';

import '../models/campus_item.dart';
import '../models/campus_run.dart';
import '../models/campus_task_card.dart';
import '../models/campus_activity.dart';
import 'campus_balance_config.dart';
import 'campus_fallback_policy.dart';
import 'campus_item_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_shop_engine.dart';
import 'campus_achievement_engine.dart';
import 'campus_gameplay_action_rules.dart';

part 'campus_task_templates.dart';
part 'campus_task_board_results.dart';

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

  static CampusTaskTemplate templateFor(CampusTaskCard card) =>
      campusTaskTemplates[card.templateId] ??
      CampusFallbackPolicy.failMissingConfig(
        'taskBoard.template',
        'Unknown task templateId "${card.templateId}"',
      );

  static int refreshPrice(CampusRun run) =>
      run.taskBoardRefreshWeek != run.totalWeekPlayed ||
              run.taskBoardRefreshCount == 0
          ? 0
          : paidRefreshCost;

  static bool canShowLockedTask(CampusRun run) => false;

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
    run.lockedTaskCard = null;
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
    if (!CampusActionRules.spendMoney(run, price)) return false;
    run
      ..taskBoard = []
      ..taskBoardRefreshWeek = run.totalWeekPlayed
      ..taskBoardRefreshCount += 1;
    _refillNormalCards(run, rng: rng);
    return true;
  }

  static bool unlockLockedTask(CampusRun run, String itemId) => false;

  static String? unlockItemId(CampusRun run, CampusTaskCard card) => null;

  static CampusTaskCard? cardForAction(
    CampusRun run,
    int cardId,
    String actionId,
  ) {
    ensureBoard(run);
    for (final card in run.taskBoard) {
      if (card.id == cardId && _matchesAction(card, actionId)) {
        return card;
      }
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
      if (_matchesAction(card, actionId)) {
        matches.add(card);
      }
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

  static bool _matchesAction(CampusTaskCard card, String actionId) =>
      card.actionId == actionId ||
      (card.actionId != 'meal' &&
          actionId != 'meal' &&
          campusActivityDomainsMatch(card.actionId, actionId));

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
    final base = stat == 'money'
        ? template.rewardAmount *
                CampusSparkAndTaskBalance.taskMoneyRewardUnit +
            combo * CampusSparkAndTaskBalance.taskComboMoneyPerStack
        : template.rewardAmount +
            (combo ~/ CampusSparkAndTaskBalance.taskComboStatStacksPerPoint) *
                CampusSparkAndTaskBalance.taskComboStatPerStack;
    if (stat == null) return base;
    return AchievementBonusSnapshot.enhancedPayout(
      run,
      CampusSparkEngine.boostPositiveReward(run, stat, base, sparkMultiplier,
          sparkContext: sparkContext),
      source: 'task:$stat',
      previewCarry: previewCarry,
    );
  }

  /// Structured preview of matching Task Board rewards and any Flow Combo
  /// milestones that will trigger on this action (kept separate from action
  /// base deltas). A failed risky choice pays no task reward.
  static CampusTaskBoardPreview previewMatchingTasks(
    CampusRun run,
    String actionId, {
    int? primaryCardId,
    int? energyBeforeTasks,
  }) {
    final cards = matchingActiveCards(run, actionId,
        primaryCardId: primaryCardId, ensureInitialized: false);
    if (cards.isEmpty) return const CampusTaskBoardPreview();
    const cap = CampusSparkAndTaskBalance.maxFlowCombo;
    var combo = run.flowCombo.clamp(0, cap);
    var energy = energyBeforeTasks ?? run.energy;
    final taskRewards = <String, int>{};
    final milestones = <CampusFlowComboMilestonePreview>[];
    final previewCarry = <String, int>{};
    for (final card in cards) {
      final stat = templateFor(card).rewardStat;
      if (stat != null) {
        final amount = _taskReward(run, card, combo, previewCarry: previewCarry);
        if (amount != 0) {
          taskRewards.update(stat, (value) => value + amount,
              ifAbsent: () => amount);
        }
      }
      final nextCombo = min(cap, combo + 1);
      final milestoneStacks = _milestoneAt(nextCombo);
      if (milestoneStacks != null) {
        const money = CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward;
        final energyGained = _milestoneEnergyGain(run, energy);
        final resetCombo =
            milestoneStacks == CampusSparkAndTaskBalance.flowComboMilestoneSecond;
        milestones.add(CampusFlowComboMilestonePreview(
          milestoneStacks: milestoneStacks,
          moneyGained: money,
          energyGained: energyGained,
          dropsRareItem: resetCombo,
        ));
        energy += energyGained;
      }
      combo = milestoneStacks == CampusSparkAndTaskBalance.flowComboMilestoneSecond
          ? 0
          : nextCombo;
    }
    return CampusTaskBoardPreview(
      taskRewards: Map.unmodifiable(taskRewards),
      milestones: List.unmodifiable(milestones),
      matchedCount: cards.length,
    );
  }

  /// Base payout without a Spark. A failed risky choice pays no task reward.
  static Map<String, int> previewMatchingTaskRewards(
    CampusRun run,
    String actionId, {
    int? primaryCardId,
    int? energyBeforeTasks,
  }) {
    final preview = previewMatchingTasks(
      run,
      actionId,
      primaryCardId: primaryCardId,
      energyBeforeTasks: energyBeforeTasks,
    );
    final totals = Map<String, int>.of(preview.taskRewards);
    void add(String stat, int amount) {
      if (amount != 0) {
        totals.update(stat, (value) => value + amount, ifAbsent: () => amount);
      }
    }
    for (final milestone in preview.milestones) {
      add('money', milestone.moneyGained);
      add('energy', milestone.energyGained);
    }
    return Map.unmodifiable(totals);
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
    CampusFlowComboMilestoneResult? milestone;
    if (flipped) {
      run.flowCombo = 0;
    } else {
      rewardAmount = _taskReward(run, card, comboBefore,
          sparkMultiplier: sparkMultiplier, sparkContext: sparkContext);
      _applyReward(run, template.rewardStat, rewardAmount);
      final nextCombo = min(CampusSparkAndTaskBalance.maxFlowCombo, comboBefore + 1);
      final milestoneStacks = _milestoneAt(nextCombo);
      final resetCombo =
          milestoneStacks == CampusSparkAndTaskBalance.flowComboMilestoneSecond;
      if (milestoneStacks != null) {
        milestone = _grantFlowComboMilestone(
          run,
          milestoneStacks: milestoneStacks,
          dropRareItem: resetCombo,
          rng: rng,
        );
      }
      run.flowCombo = resetCombo ? 0 : nextCombo;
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
      milestone: milestone,
    );
  }

  static int? _milestoneAt(int combo) {
    const first = CampusSparkAndTaskBalance.flowComboMilestoneFirst;
    const second = CampusSparkAndTaskBalance.flowComboMilestoneSecond;
    if (combo == first) return first;
    return combo >= second ? second : null;
  }

  static int _milestoneEnergyGain(CampusRun run, int energy) => min(
        CampusSparkAndTaskBalance.flowComboMilestoneEnergyReward,
        max(0, CampusActionRules.energyMaxForRun(run) - energy),
      );

  static CampusFlowComboMilestoneResult _grantFlowComboMilestone(
    CampusRun run, {
    required int milestoneStacks,
    required bool dropRareItem,
    Random? rng,
  }) {
    const money = CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward;
    CampusActionRules.applyMoneyDelta(run, money);
    final energyGained = _milestoneEnergyGain(run, run.energy);
    run.energy += energyGained;

    String? droppedItemId;
    if (dropRareItem) {
      droppedItemId = _pickPoolDrop(
        run,
        campusSurpriseDropPool,
        1,
        rng ?? _surpriseRandom(run, 'flowComboMilestone$milestoneStacks'),
        guaranteedRare: true,
      );
      if (droppedItemId != null) CampusShopEngine.grantItem(run, droppedItemId);
    }
    return CampusFlowComboMilestoneResult(
      milestoneStacks: milestoneStacks,
      moneyGained: money,
      energyGained: energyGained,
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
    final pity = run.dailyDropMisses >= CampusSparkAndTaskBalance.dailyDropPityMisses;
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
      if (item == null) {
        CampusFallbackPolicy.failMissingConfig(
          'taskBoard.dropPool',
          'Unknown itemId "$id" in drop pool',
        );
      }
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

  static bool isResearchTaskUnlocked(CampusRun run) =>
      run.totalWeekPlayed >= CampusSparkAndTaskBalance.researchTaskUnlockWeek;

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
        CampusActionRules.applyMoneyDelta(run, amount);
      default:
        CampusFallbackPolicy.failMissingConfig(
          'taskBoard.rewardStat',
          'Unknown task rewardStat "$stat"',
        );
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
