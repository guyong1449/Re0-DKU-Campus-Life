import '../../models/campus_action_error.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_weekly_rewards.dart';

enum CampusAcknowledgement {
  achievements,
  weekendShop,
}

typedef CampusWeekRecapIdentity = ({
  String? slotId,
  String? runId,
  int seed,
  bool demo,
  int week,
});

int campusWeekRecapWeek(CampusRun run) {
  final finishedCampaign = run.phase == CampusPhase.finale &&
      run.totalWeekPlayed == run.campaignWeeks;
  return (run.roguelikeCounters['lastSettledWeek'] ??
          run.counters.lastWeekSettledWeek ??
          (finishedCampaign ? run.totalWeekPlayed : run.totalWeekPlayed - 1))
      .clamp(1, run.campaignWeeks);
}

CampusWeekRecapIdentity campusWeekRecapIdentity(CampusRun run, String? slotId) => (
      slotId: run.demo ? null : slotId,
      runId: run.achievementRunId,
      seed: run.seed,
      demo: run.demo,
      week: campusWeekRecapWeek(run),
    );

CampusWeekRecapIdentity? pendingCampusWeekRecap(CampusRun? run, String? slotId) =>
    run != null && run.roguelikeCounters['weekendShopPromptPending'] == 1
        ? campusWeekRecapIdentity(run, slotId)
        : null;

class CampusMetaHandler {
  const CampusMetaHandler(this.catalog);
  final GameCatalog catalog;

  static void acknowledgeWeekendRecap(
      GameSave save, CampusRun run, Object? expectedRecap) {
    final pendingRecap = pendingCampusWeekRecap(run, save.activeCampusSlot);
    if (expectedRecap is! CampusWeekRecapIdentity || expectedRecap != pendingRecap) {
      throw const CampusActionError(
        'This weekly recap is no longer waiting for confirmation.',
        '这份周小结已不再等待确认。',
      );
    }
    acknowledge(run, CampusAcknowledgement.weekendShop);
  }

  static void acknowledge(CampusRun run, CampusAcknowledgement notice) {
    switch (notice) {
      case CampusAcknowledgement.achievements:
        markCampusAchievementsSeen(run);
      case CampusAcknowledgement.weekendShop:
        run.roguelikeCounters.remove('weekendShopPromptPending');
        run.roguelikeCounters['weekRecapSeen'] = 1;
        acknowledgeWeeklyRewards(run);
    }
  }

  void finishAction(GameSave save, CampusRun run, {required bool awardInWeeklyRecap}) {
    final unlocks = syncAchievementState(save, run, catalog);
    if (awardInWeeklyRecap) recordWeeklyAchievementUnlocks(run, unlocks);
    save.syncActiveCampusSlot();
  }
}
