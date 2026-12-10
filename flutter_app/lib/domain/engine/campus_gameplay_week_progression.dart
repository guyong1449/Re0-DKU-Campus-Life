import 'campus_balance_config.dart';
import 'campus_gameplay_models.dart';

abstract final class CampusWeekProgression {
  static const sessionCount = 10;
  static const sprintCampaignWeeks = CampusBalanceConfig.sprintCampaignWeeks;
  static const sessionAllowance = CampusBalanceConfig.sessionAllowance;

  static int maxWeeksInSession(int sessionIndex) {
    _validateSession(sessionIndex);
    return sessionIndex <= 2 ? 4 : 2;
  }

  static List<int> displayedWeeksForSession(int sessionIndex) {
    _validateSession(sessionIndex);
    return sessionIndex <= 2 ? const [1, 3, 5, 7] : const [2, 6];
  }

  static int get totalCampaignWeeks => List.generate(
        sessionCount,
        (index) => maxWeeksInSession(index + 1),
      ).fold(0, (sum, weeks) => sum + weeks);

  static int displayedWeek(int sessionIndex, int weekInSession) {
    final weeks = displayedWeeksForSession(sessionIndex);
    if (weekInSession < 1 || weekInSession > weeks.length) {
      throw RangeError.range(weekInSession, 1, weeks.length, 'weekInSession');
    }
    return weeks[weekInSession - 1];
  }

  static RoguelikeAdvanceResult advanceWeek({
    required int sessionIndex,
    required int weekInSession,
    required int totalWeekPlayed,
    required int currentActionSlot,
    int campaignWeeks = 24,
  }) {
    if (campaignWeeks != sprintCampaignWeeks &&
        campaignWeeks != totalCampaignWeeks) {
      throw ArgumentError.value(
        campaignWeeks,
        'campaignWeeks',
        '仅支持 7 周快局或 24 周主线',
      );
    }
    if (campaignWeeks == sprintCampaignWeeks) {
      return _advanceSprintWeek(
        sessionIndex: sessionIndex,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        currentActionSlot: currentActionSlot,
      );
    }
    _validateSession(sessionIndex);
    final maxWeeks = maxWeeksInSession(sessionIndex);
    if (weekInSession < 1 || weekInSession > maxWeeks) {
      throw RangeError.range(weekInSession, 1, maxWeeks, 'weekInSession');
    }
    if (totalWeekPlayed < 1 || totalWeekPlayed > totalCampaignWeeks) {
      throw RangeError.range(
        totalWeekPlayed,
        1,
        totalCampaignWeeks,
        'totalWeekPlayed',
      );
    }
    final sessionEnded = weekInSession == maxWeeks;
    final campaignComplete = sessionEnded && sessionIndex == sessionCount;
    return RoguelikeAdvanceResult(
      sessionIndex:
          sessionEnded && !campaignComplete ? sessionIndex + 1 : sessionIndex,
      weekInSession: campaignComplete
          ? weekInSession
          : (sessionEnded ? 1 : weekInSession + 1),
      totalWeekPlayed: campaignComplete ? totalWeekPlayed : totalWeekPlayed + 1,
      nextActionSlot: campaignComplete ? currentActionSlot : 1,
      weekSettled: true,
      refreshShop: true,
      checkAchievements: true,
      requiresSeasonPlan: sessionEnded && !campaignComplete,
      requiresCourseSelection: sessionEnded && !campaignComplete,
      allowanceGranted:
          sessionEnded && !campaignComplete ? sessionAllowance : 0,
      campaignComplete: campaignComplete,
    );
  }

  static RoguelikeAdvanceResult _advanceSprintWeek({
    required int sessionIndex,
    required int weekInSession,
    required int totalWeekPlayed,
    required int currentActionSlot,
  }) {
    if (sessionIndex != 1) {
      throw RangeError.range(sessionIndex, 1, 1, 'sessionIndex');
    }
    if (weekInSession < 1 || weekInSession > sprintCampaignWeeks) {
      throw RangeError.range(
        weekInSession,
        1,
        sprintCampaignWeeks,
        'weekInSession',
      );
    }
    if (totalWeekPlayed < 1 || totalWeekPlayed > sprintCampaignWeeks) {
      throw RangeError.range(
        totalWeekPlayed,
        1,
        sprintCampaignWeeks,
        'totalWeekPlayed',
      );
    }
    final campaignComplete = totalWeekPlayed == sprintCampaignWeeks;
    final midpoint = totalWeekPlayed == 4;
    return RoguelikeAdvanceResult(
      sessionIndex: 1,
      weekInSession: campaignComplete ? sprintCampaignWeeks : weekInSession + 1,
      totalWeekPlayed:
          campaignComplete ? sprintCampaignWeeks : totalWeekPlayed + 1,
      nextActionSlot: campaignComplete ? currentActionSlot : 1,
      weekSettled: true,
      refreshShop: true,
      checkAchievements: true,
      requiresSeasonPlan: midpoint,
      requiresCourseSelection: false,
      allowanceGranted: midpoint ? sessionAllowance : 0,
      campaignComplete: campaignComplete,
    );
  }

  static void _validateSession(int sessionIndex) {
    if (sessionIndex < 1 || sessionIndex > sessionCount) {
      throw RangeError.range(sessionIndex, 1, sessionCount, 'sessionIndex');
    }
  }
}
