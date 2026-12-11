import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_portrait_reactions.dart' show CampusFaceBeat;
import '../../domain/engine/campus_task_board.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_spark_context.dart';

class CampusDialogueSettlement {
  const CampusDialogueSettlement({
    this.choiceId,
    this.expression = CampusExpression.neutral,
    this.statChanges = const {},
    this.exhaustedBeforeAction = false,
    this.endedWeekFromExhaustion = false,
    this.weekChanges = const {},
    this.drops = const [],
    this.risk,
    this.spark,
    this.sparkBreakdown,
    this.sparkGains = const {},
    this.wellRestedBuff = false,
    this.hitMilestones = const [],
    this.showSparkTip = false,
    this.surprise = false,
    this.weeklyClassBuff,
    this.weeklyClassBuffKind,
    this.dropSourceDomain,
    this.achievements = const [],
    this.affinityChange = 0,
    this.contactAffinity = const [],
    this.giftItemId,
    this.giftContactName,
    this.rewardsRun,
  });

  final String? choiceId;
  final CampusExpression expression;
  final Map<String, int> statChanges, weekChanges;
  final bool exhaustedBeforeAction;
  final bool endedWeekFromExhaustion;
  final List<(String, int)> drops;
  final DialogueRiskResolution? risk;
  final String? spark;
  final CampusSparkBreakdown? sparkBreakdown;
  final Map<String, (int, int)> sparkGains;
  final bool wellRestedBuff;
  final List<CampusFlowComboMilestoneResult> hitMilestones;
  final bool showSparkTip;
  final bool surprise;
  final (String, String)? weeklyClassBuff;
  final WeeklyClassBuff? weeklyClassBuffKind;
  final (String, String)? dropSourceDomain;
  final List<AchievementUnlockToast> achievements;
  final int affinityChange;
  final List<((String, String), int)> contactAffinity;
  final String? giftItemId;
  final (String, String)? giftContactName;
  final CampusRun? rewardsRun;

  CampusFaceBeat get faceBeat =>
      faceBeatFor(risk?.outcome, exhausted: exhaustedBeforeAction);

  static CampusFaceBeat faceBeatFor(DialogueRiskOutcome? outcome,
          {required bool exhausted}) =>
      exhausted
          ? CampusFaceBeat.miss
          : switch (outcome) {
              DialogueRiskOutcome.nearMiss => CampusFaceBeat.nearMiss,
              DialogueRiskOutcome.miss => CampusFaceBeat.miss,
              _ => CampusFaceBeat.success,
            };
}
