import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_weekly_rewards.dart';

enum CampusAcknowledgement { achievements, weekendShop }

class CampusMetaHandler {
  const CampusMetaHandler(this.catalog);
  final GameCatalog catalog;

  static void acknowledge(CampusRun run, CampusAcknowledgement notice) {
    switch (notice) {
      case CampusAcknowledgement.achievements:
        markCampusAchievementsSeen(run);
      case CampusAcknowledgement.weekendShop:
        run.roguelikeCounters.remove('weekendShopPromptPending');
        acknowledgeWeeklyRewards(run);
    }
  }

  void finishAction(GameSave save, CampusRun run, {required bool awardInWeeklyRecap}) {
    final unlocks = syncAchievementState(save, run, catalog);
    if (awardInWeeklyRecap) recordWeeklyAchievementUnlocks(run, unlocks);
    save.syncActiveCampusSlot();
  }
}
