import '../models/campus_action_error.dart';
import '../models/campus_run.dart';
import 'campus_balance_config.dart';
import 'campus_spark_engine.dart';
import 'campus_task_board.dart';

void ensureCampusRunPlayable(CampusRun run) {
  if (run.demo ||
      run.phase == CampusPhase.finale ||
      run.roguelikeCounters['campaignComplete'] == 1) {
    throw const CampusActionError(
        "This save cannot take further actions", "当前校园存档不能继续行动");
  }
}

class RoguelikeStats {
  const RoguelikeStats({
    required this.academic,
    required this.energy,
    required this.tech,
    required this.social,
    required this.money,
  });

  final int academic;
  final int energy;
  final int tech;
  final int social;
  final int money;
}

class RoguelikeModifierProfile {
  const RoguelikeModifierProfile({
    this.academicMultiplier = 1,
    this.techMultiplier = 1,
    this.socialMultiplier = 1,
    this.moneyMultiplier = 1,
    this.energyCostMultiplier = 1,
    this.socialCostMultiplier = 1,
    this.restRecoveryBonus = 0,
    this.weekendRecoveryBonus = 0,
    this.energyMax = 100,
    this.activeIfStage2Chance,
  });

  final double academicMultiplier;
  final double techMultiplier;
  final double socialMultiplier;
  final double moneyMultiplier;
  final double energyCostMultiplier;
  final double socialCostMultiplier;
  final int restRecoveryBonus;
  final int weekendRecoveryBonus;
  final int energyMax;
  final double? activeIfStage2Chance;
}

typedef CampusActionMetrics = ({
  int actionEnergyCost,
  int actionGain,
  List<CampusFlowComboMilestoneResult> hitMilestones,
});

const emptyCampusActionMetrics = (
  actionEnergyCost: 0,
  actionGain: 0,
  hitMilestones: <CampusFlowComboMilestoneResult>[],
);

enum CampusPlayableTask {
  lessons,
  research,
  club,
  social,
  life,
  meal,
  work,
  rest;

  String get wireId => this == lessons ? 'class' : name;

  static CampusPlayableTask? fromWireId(String? id) =>
      values.where((task) => task.wireId == id).firstOrNull;
}

class RoguelikeAdvanceResult {
  const RoguelikeAdvanceResult({
    required this.sessionIndex,
    required this.weekInSession,
    required this.totalWeekPlayed,
    required this.nextActionSlot,
    required this.weekSettled,
    required this.refreshShop,
    required this.checkAchievements,
    required this.requiresSeasonPlan,
    required this.requiresCourseSelection,
    required this.allowanceGranted,
    required this.campaignComplete,
    this.metrics = emptyCampusActionMetrics,
  });

  final int sessionIndex;
  final int weekInSession;
  final int totalWeekPlayed;
  final int nextActionSlot;
  final bool weekSettled;
  final bool refreshShop;
  final bool checkAchievements;
  final bool requiresSeasonPlan;
  final bool requiresCourseSelection;
  final int allowanceGranted;
  final bool campaignComplete;
  final CampusActionMetrics metrics;

  RoguelikeAdvanceResult withMetrics(CampusActionMetrics metrics) =>
      RoguelikeAdvanceResult(
        sessionIndex: sessionIndex,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        nextActionSlot: nextActionSlot,
        weekSettled: weekSettled,
        refreshShop: refreshShop,
        checkAchievements: checkAchievements,
        requiresSeasonPlan: requiresSeasonPlan,
        requiresCourseSelection: requiresCourseSelection,
        allowanceGranted: allowanceGranted,
        campaignComplete: campaignComplete,
        metrics: metrics,
      );
}

enum CampusRecoveryMeal {
  other(0),
  canteen(CampusBalanceConfig.canteenMealPrice),
  friends(CampusBalanceConfig.friendsMealPrice),
  breakfast(CampusBalanceConfig.breakfastMealPrice);

  const CampusRecoveryMeal(this.price);
  final int price;

  static CampusRecoveryMeal forSource(String? source) => switch (source) {
        'campusBreakfast' => breakfast,
        'noodlePickup' => canteen,
        'peerMeal' => friends,
        _ => other,
      };
}

/// Inputs from the chosen dialogue that are needed only for this settlement.
/// Sent to the scheduler with the draft, never stored in the run counters.
class CampusActionSettlement {
  const CampusActionSettlement({
    this.taskCardId,
    this.actionFlipped = false,
    this.meal = CampusRecoveryMeal.other,
    this.approvedChoiceApplied = false,
    this.choiceOnlyRewards = false,
    this.skipTaskBoard = false,
    this.energyBeforeChoice,
    this.actionEnergyCost,
    this.statsBeforeChoice,
    this.performance,
  });

  final int? taskCardId;
  final bool actionFlipped;
  final CampusRecoveryMeal meal;
  final bool approvedChoiceApplied;
  // Authored transactions use the selected choice, not wages, tasks, or drops.
  final bool choiceOnlyRewards;
  final bool skipTaskBoard;
  final int? energyBeforeChoice;
  final int? actionEnergyCost;
  final RoguelikeStats? statsBeforeChoice;
  final RoguelikePerformanceResult? performance;
}
