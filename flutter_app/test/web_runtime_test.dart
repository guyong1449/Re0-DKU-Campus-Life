import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_spark_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scheduling snapshots a run, draft and reward ledger before publishing',
      () async {
    final state = GameSave()..campus = CampusRun.fresh(306, campaignWeeks: 7);
    state.campus!.roguelikeCounters['playSeconds'] = 30;
    final draft = CampusRun.fresh(306, campaignWeeks: 7);
    final performance =
        CampusSparkEngine.prepareActionPerformance(draft, 'class');
    final ledger = performance.sparkContext!..recordReward('academic', 2, 3);
    final result = await SchedulerWorker.execute(
      GameCatalog('{"courses":[]}', '[]'),
      state,
      GameAction.language,
      {
        'language': 'en',
        'settlement': CampusActionSettlement(performance: performance)
      },
      123,
      campusDraft: draft,
    );
    expect(state.language, 'zh');
    expect(result.save.language, 'en');
    expect(result.save.campus!.roguelikeCounters['playSeconds'], 30);
    expect(draft.roguelikeCounters['playSeconds'], isNot(30));
    result.save.campus!.roguelikeCounters['playSeconds'] = 120;
    expect(state.campus!.roguelikeCounters['playSeconds'], 30);
    expect(result.sparkContext!.boosted, ledger.boosted);
    result.sparkContext!.recordReward('academic', 4, 5);
    expect(ledger.boosted['academic'], 3);
  });
}
