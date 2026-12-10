part of 'campus_task_board.dart';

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

class CampusFlowComboMilestoneResult {
  const CampusFlowComboMilestoneResult({
    required this.milestoneStacks,
    required this.moneyGained,
    required this.energyGained,
    this.droppedItemId,
  });

  final int milestoneStacks;
  final int moneyGained;
  final int energyGained;
  final String? droppedItemId;

  bool get resetsCycle =>
      milestoneStacks >= CampusSparkAndTaskBalance.flowComboMilestoneSecond;
}

class CampusTaskCompletionResult {
  const CampusTaskCompletionResult({
    required this.card,
    required this.comboBefore,
    required this.comboAfter,
    required this.rewardStat,
    required this.rewardAmount,
    this.milestone,
  });

  final CampusTaskCard card;
  final int comboBefore;
  final int comboAfter;
  final String? rewardStat;
  final int rewardAmount;
  final CampusFlowComboMilestoneResult? milestone;
}
