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
}) {
  final sprint = run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks;
  final performance = CampusActionRules.sprintTransitionGainMultiplier(run);
  if (approved) return 0;
  if (actionId == 'work') {
    return (pipeline.moneyGain(
              baseGain: CampusBalanceConfig.baseWorkMoney(sprint: sprint),
              traitId: run.traitId,
              currentSeasonPlan: run.currentSeasonPlan,
            ) *
            performance)
        .round();
  }
  // Approved events return 0 above before action-specific payouts.
  final subject = switch (actionId) {
    'class' => 'academic',
    'research' => 'tech',
    'club' || 'social' || 'life' || 'meal' => 'social',
    _ => null,
  };
  if (subject == null ||
      CampusActionRules.isSimplePaidMeal(actionId, mealPrice, meal)) {
    return 0;
  }
  final academic = CampusActionRules.isAcademicAction(actionId);
  final multiplier = performance *
      (CampusActionRules.usesNotesBoost(run, actionId)
          ? WeeklyClassBuff.notesMultiplier
          : 1.0);
  return pipeline.positiveStatGain(
    stat: subject,
    baseGain: academic
        ? CampusBalanceConfig.baseStudyGain(sprint: sprint)
        : CampusBalanceConfig.baseSocialGain(sprint: sprint),
    currentValue: switch (subject) {
      'academic' => statsBeforeAction?.academic ?? run.academic,
      'tech' => statsBeforeAction?.tech ?? run.tech,
      _ => statsBeforeAction?.social ?? run.social,
    },
    energyBeforeAction: energyBeforeAction,
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
    performanceMultiplier: multiplier,
    rng: rng,
  );
}

int applyCampusActionPayout(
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
  final basePayout = baseCampusActionPayout(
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
      run.roguelikeCounters.update(
        'classThisWeek',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    case 'research':
      if (!approved) {
        actionGain = applySpark('tech');
        run.tech += actionGain;
      }
      run.roguelikeCounters.update(
        'researchPosterCoreEvents',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      run.counters.researchActionCount++;
      run.roguelikeCounters.update(
        'researchActionsThisWeek',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    case 'club' || 'social' || 'life' || 'meal':
      if (!CampusActionRules.isSimplePaidMeal(actionId, mealPrice, meal)) {
        if (!approved) {
          actionGain = applySpark('social');
          run.social += actionGain;
        }
        run.counters.socialActionCount++;
        if (!approved && actionId != 'meal') {
          run.roguelikeCounters.update(
          'lifeTravelClubActions',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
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
      run.roguelikeCounters.update(
        'workActionCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
  }
  return actionGain;
}
