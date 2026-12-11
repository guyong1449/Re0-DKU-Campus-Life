import 'dart:math';

import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import 'campus_achievement_engine.dart';
import 'campus_balance_config.dart';
import 'campus_gameplay_action_rules.dart';
import 'campus_gameplay_models.dart';
import 'campus_shop_engine.dart';
import 'campus_spark_engine.dart';
import 'campus_weekly_class.dart';

String? campusActionPayoutStat(String actionId) => switch (actionId) {
      'class' => 'academic',
      'research' => 'tech',
      'work' => 'money',
      'club' || 'social' || 'life' || 'meal' => 'social',
      _ => null,
    };

({int payout, bool notesBoosted}) resolveBaseCampusActionPayout(
  CampusRun run,
  String actionId, {
  required int energyBeforeAction,
  required int mealPrice,
  required CampusRecoveryMeal meal,
  required bool approved,
  required ItemModifierPipeline pipeline,
  Random? rng,
  RoguelikeStats? statsBeforeAction,
}) {
  if (approved) return (payout: 0, notesBoosted: false);
  final sprint = run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks;
  final performance = CampusActionRules.sprintTransitionGainMultiplier(run);
  if (actionId == 'work') {
    final payout = (pipeline.moneyGain(
              baseGain: CampusBalanceConfig.baseWorkMoney(sprint: sprint),
              traitId: run.traitId,
              currentSeasonPlan: run.currentSeasonPlan,
            ) *
            performance)
        .round();
    return (payout: payout, notesBoosted: false);
  }
  final subject = campusActionPayoutStat(actionId);
  if (subject == null ||
      CampusActionRules.isSimplePaidMeal(actionId, mealPrice, meal)) {
    return (payout: 0, notesBoosted: false);
  }
  final academic = CampusActionRules.isAcademicAction(actionId);
  final baseGain = academic
      ? CampusBalanceConfig.baseStudyGain(sprint: sprint)
      : CampusBalanceConfig.baseSocialGain(sprint: sprint);
  final currentValue = switch (subject) {
    'academic' => statsBeforeAction?.academic ?? run.academic,
    'tech' => statsBeforeAction?.tech ?? run.tech,
    _ => statsBeforeAction?.social ?? run.social,
  };
  int compute(double multiplier) => pipeline.positiveStatGain(
        stat: subject,
        baseGain: baseGain,
        currentValue: currentValue,
        energyBeforeAction: energyBeforeAction,
        traitId: run.traitId,
        currentSeasonPlan: run.currentSeasonPlan,
        performanceMultiplier: multiplier,
        rng: rng,
      );

  final unboosted = compute(performance);
  if (!CampusActionRules.usesNotesBoost(run, actionId)) {
    return (payout: unboosted, notesBoosted: false);
  }
  final boosted = compute(performance * WeeklyClassBuff.notesMultiplier);
  return (payout: boosted, notesBoosted: boosted > unboosted);
}

int baseCampusActionPayout(
  CampusRun run,
  String actionId, {
  required int energyBeforeAction,
  required int mealPrice,
  required CampusRecoveryMeal meal,
  required bool approved,
  required ItemModifierPipeline pipeline,
  Random? rng,
  RoguelikeStats? statsBeforeAction,
}) =>
    resolveBaseCampusActionPayout(
      run,
      actionId,
      energyBeforeAction: energyBeforeAction,
      mealPrice: mealPrice,
      meal: meal,
      approved: approved,
      pipeline: pipeline,
      rng: rng,
      statsBeforeAction: statsBeforeAction,
    ).payout;

void _incrementCounter(CampusRun run, String key) {
  run.roguelikeCounters.update(key, (value) => value + 1, ifAbsent: () => 1);
}

({int actionGain, bool notesBoosted}) applyCampusActionPayout(
  CampusRun run,
  String actionId, {
  required int energyBeforeAction,
  required int mealPrice,
  required CampusRecoveryMeal meal,
  required bool approved,
  required ItemModifierPipeline pipeline,
  required Random rng,
  required double sparkMultiplier,
  required CampusSparkContext? sparkContext,
  RoguelikeStats? statsBeforeAction,
}) {
  final resolved = resolveBaseCampusActionPayout(
    run,
    actionId,
    energyBeforeAction: energyBeforeAction,
    mealPrice: mealPrice,
    meal: meal,
    approved: approved,
    statsBeforeAction: statsBeforeAction,
    pipeline: pipeline,
    rng: rng,
  );
  final basePayout = resolved.payout;
  int applySpark(String stat) => CampusSparkEngine.boostPositiveReward(
        run,
        stat,
        basePayout,
        sparkMultiplier,
        eligibleAtZero: true,
        sparkContext: sparkContext,
      );

  var actionGain = 0;
  switch (actionId) {
    case 'class':
      if (!approved) {
        actionGain = applySpark('academic');
        run.academic += actionGain;
      }
      run.counters.studyActionCount++;
      CampusWeeklyClassEngine.recordStudyActivity(run);
    case 'research':
      if (!approved) {
        actionGain = applySpark('tech');
        run.tech += actionGain;
      }
      _incrementCounter(run, 'researchPosterCoreEvents');
      run.counters.researchActionCount++;
      _incrementCounter(run, 'researchActionsThisWeek');
    case 'club' || 'social' || 'life' || 'meal':
      if (!CampusActionRules.isSimplePaidMeal(actionId, mealPrice, meal)) {
        if (!approved) {
          actionGain = applySpark('social');
          run.social += actionGain;
        }
        run.counters.socialActionCount++;
        if (!approved && actionId != 'meal') {
          _incrementCounter(run, 'lifeTravelClubActions');
        }
        run.counters.campusLifeActionCount++;
      }
      if (actionId == 'meal') run.counters.mealOutingCount++;
    case 'work':
      if (!approved) {
        actionGain = AchievementBonusSnapshot.enhancedPayout(
          run,
          applySpark('money'),
          source: 'work:money',
        );
        CampusActionRules.applyMoneyDelta(run, actionGain);
      }
      _incrementCounter(run, 'workActionCount');
  }
  return (actionGain: actionGain, notesBoosted: resolved.notesBoosted);
}
