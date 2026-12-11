import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starting achievement cash is excluded from the first weekly recap',
      () async {
    final catalog = GameCatalog('{"courses":[]}', '[]');
    final save = GameSave()
      ..campusAchievementState = {
        'unlockedLevels': {'event_handler': 2},
      };
    const traitId = 'perfect_gpa';

    final started = await SchedulerWorker.execute(
      catalog,
      save,
      GameAction.campus,
      {
        'action': 'start',
        'seed': 306,
        'majorId': 'amcs',
        'traitId': traitId,
        'courseIds': ['MATH105'],
      },
      1000,
    );

    final startingMoney =
        CampusRoguelikeEngine.initialStatsForTrait(traitId).money +
            2 * CampusAchievementBalance.startingMoneyPerTier;
    expect(started.save.campus!.money, startingMoney);

    final settled = await SchedulerWorker.execute(
      catalog,
      started.save,
      GameAction.campus,
      {'action': 'roguelikeAction', 'taskId': 'rest'},
      1001,
    );

    final run = settled.save.campus!;
    expect(run.totalWeekPlayed, 2);
    expect(run.money, startingMoney);
    expect(run.counters.lastWeekMoneyDelta, 0);
  });
}
