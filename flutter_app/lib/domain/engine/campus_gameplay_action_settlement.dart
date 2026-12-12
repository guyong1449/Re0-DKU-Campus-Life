import 'dart:math';

import '../models/campus_action_error.dart';
import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import 'campus_gameplay_action_payout.dart';
import 'campus_gameplay_action_rules.dart';
import 'campus_gameplay_models.dart';
import 'campus_shop_engine.dart';
import 'campus_spark_engine.dart';
import 'campus_task_board.dart';
import 'campus_week_settlement.dart';
import 'campus_weekly_class.dart';

RoguelikeAdvanceResult performCampusAction(
  CampusRun run,
  String actionId, {
  Random? rng,
  CampusActionSettlement settlement = const CampusActionSettlement(),
}) {
  ensureCampusRunPlayable(run);
  final action = CampusPlayableTask.fromWireId(actionId);
  if (action == null) {
    throw ArgumentError.value(actionId, 'actionId', '未知校园行动');
  }
  final taskCardId = settlement.taskCardId;
  final taskCard = taskCardId == null
      ? null
      : CampusTaskBoardEngine.cardForAction(run, taskCardId, actionId);
  if (taskCardId != null && taskCard == null) {
    throw const CampusActionError(
      'This task card has expired, please pick another',
      '这张任务卡已经失效，请重新选择',
    );
  }
  run.lastSurpriseDropItemId = null;
  final pipeline = ItemModifierPipeline.forRun(run);
  final approved = settlement.approvedChoiceApplied;
  final choiceOnlyRewards = settlement.choiceOnlyRewards;
  final meal = settlement.meal;
  final mealPrice = action == CampusPlayableTask.meal &&
          !approved && !choiceOnlyRewards
      ? CampusActionRules.recoveryMealPrice(run, meal)
      : 0;
  if (mealPrice > run.money) {
    throw const CampusActionError(
      'Not enough money for this meal',
      '生活费不够这顿饭',
    );
  }
  if (action == CampusPlayableTask.rest && !settlement.ifScene) {
    run.addMemory('roguelike:rest');
    return CampusWeekSettlement.settle(run, exhausted: false);
  }

  final actionCost = action == CampusPlayableTask.rest
      ? 0
      : settlement.actionEnergyCost ??
          (approved
              ? CampusActionRules.weeklyFatigueSurcharge(run)
              : CampusActionRules.actionEnergyCost(
                  run,
                  actionId,
                  pipeline: pipeline,
                  meal: meal,
                ));
  final energyBeforeAction = settlement.energyBeforeChoice ?? run.energy;
  final forcedExhaustion =
      action != CampusPlayableTask.rest && energyBeforeAction < actionCost;

  final slot = run.counters.actionSlot;
  final wellRested = run.counters.wellRestedActions > 0;
  final actionRandom = rng ??
      Random(CampusSparkEngine.stableActionSeed(
        runSeed: run.seed,
        totalWeekPlayed: run.totalWeekPlayed,
        actionSlot: slot,
        actionId: actionId,
      ));
  final performance = !choiceOnlyRewards && CampusSparkEngine.canRollSpark(actionId)
      ? settlement.performance ??
          CampusSparkEngine.prepareActionPerformance(run, actionId,
              rng: actionRandom)
      : const RoguelikePerformanceResult(
          tier: RoguelikePerformanceTier.normal,
          exceptionalChance: 0,
        );
  final sparkMultiplier = performance.gainMultiplier;
  run.roguelikeCounters.update(
    'performance${performance.tier.name}',
    (value) => value + 1,
    ifAbsent: () => 1,
  );
  final payoutResult = choiceOnlyRewards
      ? (actionGain: 0, notesBoosted: false)
      : applyCampusActionPayout(
          run,
          actionId,
          energyBeforeAction: energyBeforeAction,
          statsBeforeAction: settlement.statsBeforeChoice,
          mealPrice: mealPrice,
          meal: meal,
          approved: approved,
          pipeline: pipeline,
          rng: actionRandom,
          sparkMultiplier: sparkMultiplier,
          sparkContext: performance.sparkContext,
        );
  final actionGain = payoutResult.actionGain;
  final notesBoosted = payoutResult.notesBoosted;
  // Spark recovery uses the Combo count before task completion changes it.
  final sparkEnergy = CampusSparkEngine.sparkEnergyRecoveryForRun(
    run,
    pipeline: pipeline,
    energyBeforeAction: energyBeforeAction,
  );
  final taskResult = (choiceOnlyRewards || settlement.ifScene)
      ? (comboAdvanced: false, milestones: const <CampusFlowComboMilestoneResult>[])
      : _completeActionTasks(
          run,
          actionId,
          primaryCardId: taskCard?.id,
          sparkMultiplier: sparkMultiplier,
          sparkContext: performance.sparkContext,
          flipped: settlement.actionFlipped,
          rng: rng,
        );
  final inspired = performance.tier == RoguelikePerformanceTier.exceptional;
  if (inspired || taskResult.comboAdvanced) run.counters.inspirationOrComboCount++;
  _settleActionDrops(run, actionId,
      approved: approved || choiceOnlyRewards, inspired: inspired);

  run.energy = max(0, run.energy - actionCost);
  if (inspired) _applySparkBonuses(run, pipeline, sparkEnergy);
  if (mealPrice > 0) _payForRecoveryMeal(run, mealPrice);
  _consumeActionBuffs(
    run,
    actionId,
    notesBoosted: notesBoosted,
    wellRested: wellRested,
  );

  run.addMemory('roguelike:$actionId');
  if (!CampusActionRules.isAcademicAction(actionId)) {
    run.roguelikeCounters['weekHadNonAcademic'] = 1;
  }
  final metrics = (
    actionEnergyCost: actionCost,
    actionGain: actionGain,
    hitMilestones: taskResult.milestones,
  );

  if (action != CampusPlayableTask.rest && (forcedExhaustion || run.energy <= 0)) {
    run.energy = 0;
    return CampusWeekSettlement.settle(
      run,
      exhausted: true,
      additionalCompletedActions: 1,
    ).withMetrics(metrics);
  }
  run.counters.actionSlot = slot + 1;
  return RoguelikeAdvanceResult(
    sessionIndex: run.sessionIndex,
    weekInSession: run.weekInSession,
    totalWeekPlayed: run.totalWeekPlayed,
    nextActionSlot: slot + 1,
    weekSettled: false,
    refreshShop: false,
    checkAchievements: false,
    requiresSeasonPlan: false,
    requiresCourseSelection: false,
    allowanceGranted: 0,
    campaignComplete: false,
    metrics: metrics,
  );
}

({bool comboAdvanced, List<CampusFlowComboMilestoneResult> milestones})
    _completeActionTasks(
  CampusRun run,
  String actionId, {
  required int? primaryCardId,
  required double sparkMultiplier,
  required CampusSparkContext? sparkContext,
  required bool flipped,
  Random? rng,
}) {
  final matchedCards = CampusTaskBoardEngine.matchingActiveCards(
    run,
    actionId,
    primaryCardId: primaryCardId,
  );
  if (matchedCards.isEmpty) {
    if (flipped) run.flowCombo = 0;
    return (comboAdvanced: false, milestones: const <CampusFlowComboMilestoneResult>[]);
  }

  var totalTaskReward = 0;
  int? firstComboBefore;
  var latestComboAfter = run.flowCombo;
  final milestones = <CampusFlowComboMilestoneResult>[];
  for (final matched in matchedCards) {
    final completion = CampusTaskBoardEngine.completeTask(
      run,
      matched,
      sparkMultiplier: sparkMultiplier,
      sparkContext: sparkContext,
      flipped: flipped,
      rng: rng,
    );
    firstComboBefore ??= completion.comboBefore;
    latestComboAfter = completion.comboAfter;
    totalTaskReward += completion.rewardAmount;
    if (completion.milestone case final milestone?) {
      milestones.add(milestone);
    }
  }
  run.roguelikeCounters
    ..['lastTaskComboBefore'] = firstComboBefore ?? 0
    ..['lastTaskComboAfter'] = latestComboAfter
    ..['lastTaskRewardAmount'] = totalTaskReward
    ..['lastTasksCompletedCount'] = matchedCards.length;
  return (
    comboAdvanced: !flipped && matchedCards.isNotEmpty,
    milestones: List.unmodifiable(milestones),
  );
}

void _settleActionDrops(
  CampusRun run,
  String actionId, {
  required bool approved,
  required bool inspired,
}) {
  if (approved) {
    run.roguelikeCounters
      ..['lastDailyDrop'] = 0
      ..['lastSurpriseDrop'] = 0;
    return;
  }
  final drop = CampusTaskBoardEngine.rollDirectedDrop(
    run,
    actionId,
    inspired: inspired,
  );
  final surprise = CampusTaskBoardEngine.rollSurpriseDrop(run, actionId);
  run.roguelikeCounters
    ..['lastDailyDrop'] = drop.dropped ? 1 : 0
    ..['lastSurpriseDrop'] = surprise.dropped ? 1 : 0;
}

void _applySparkBonuses(
  CampusRun run,
  ItemModifierPipeline pipeline,
  int sparkEnergy,
) {
  if (sparkEnergy > 0) _restoreActionEnergy(run, sparkEnergy);
  final sparkMoney = pipeline.sparkMoneyBonus;
  if (sparkMoney > 0) CampusActionRules.applyMoneyDelta(run, sparkMoney);
  if (pipeline.sparkAutoRefreshBoard) {
    CampusTaskBoardEngine.grantFreeRefresh(run);
  }
}

void _payForRecoveryMeal(CampusRun run, int mealPrice) {
  final used = CampusActionRules.recoveryMealsUsed(run);
  run.roguelikeCounters
    ..['recoveryMealWeek'] = run.totalWeekPlayed
    ..['recoveryMealsUsed'] = used + 1;
  CampusActionRules.applyMoneyDelta(run, -mealPrice, countAsEarned: false);
  _restoreActionEnergy(run, CampusActionRules.mealRecoveryEnergy);
}

void _restoreActionEnergy(CampusRun run, int recovery) {
  final cap = CampusActionRules.energyMaxForRun(run);
  if (run.energy < cap) run.energy = min(cap, run.energy + recovery);
}

void _consumeActionBuffs(
  CampusRun run,
  String actionId, {
  required bool notesBoosted,
  required bool wellRested,
}) {
  if (notesBoosted) WeeklyClassBuff.notes.consume(run);
  if (actionId == 'research') WeeklyClassBuff.practice.consume(run);
  if (wellRested && CampusSparkEngine.canRollSpark(actionId)) {
    final remaining = max(0, run.counters.wellRestedActions - 1);
    run.counters.wellRestedActions = remaining == 0 ? null : remaining;
  }
}
