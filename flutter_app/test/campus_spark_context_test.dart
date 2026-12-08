import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('typed counters retain serialized keys and defaults do not write', () {
    final run = CampusRun.fresh(40);
    final before = Map<String, int>.of(run.roguelikeCounters);
    expect(run.counters.actionSlot, before['actionSlot'] ?? 1);
    expect(run.roguelikeCounters, before);
    run.counters
      ..actionSlot = 3
      ..sparkMissStreak = 2
      ..courseSelectionRequired = true;
    final loaded = CampusRun.fromJson(run.toJson());
    expect(loaded.counters.actionSlot, 3);
    expect(loaded.counters.sparkMissStreak, 2);
    expect(loaded.roguelikeCounters['courseSelectionRequired'], 1);
    loaded.counters.courseSelectionRequired = false;
    expect(loaded.roguelikeCounters, isNot(contains('courseSelectionRequired')));
  });

  test('scheduler returns the same roll and the merged ledger outside saves',
      () async {
    final run = CampusRun.fresh(40)
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 90;
    run.counters
      ..sparkIgnitionPercent = 100
      ..sparkIgnitionMultiplierPoints = 35;
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    final performance =
        CampusSparkEngine.prepareActionPerformance(run, 'research');
    final spark = performance.sparkContext!;
    expect(spark.triggered, isTrue);
    expect(spark.chance, 1);
    expect(spark.rawChance, greaterThan(1));
    expect(spark.breakdown.overflow, greaterThan(0));
    expect(
      spark.breakdown.sources.fold(0.0, (sum, part) => sum + part.amount),
      closeTo(spark.breakdown.totalMultiplier, 1e-9),
    );
    expect(run.counters.sparkIgnitionPercent, 0);
    spark.recordReward('tech', 2, 4);

    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final result = await SchedulerWorker.execute(
      catalog,
      GameSave()..campus = run,
      GameAction.campus,
      {
        'action': 'roguelikeAction',
        'taskId': 'research',
        'settlement': CampusActionSettlement(
          energyBeforeChoice: run.energy,
          performance: performance,
        ),
      },
      1001,
    );

    final saved = result.save.campus!;
    expect(saved.roguelikeCounters['performanceexceptional'], 1);
    expect(saved.counters.sparkMissStreak, 0);
    expect(spark.base['tech'], 2);
    expect(spark.boosted['tech'], 4);
    expect(result.sparkContext!.base['tech'], greaterThan(2));
    expect(result.sparkContext!.boosted['tech'], greaterThan(4));
    expect(
      saved.roguelikeCounters.keys.where((key) =>
          key.startsWith('sparkBase:') ||
          key.startsWith('sparkGain:') ||
          key == 'pendingSparkRoll' ||
          key == 'lastSparkMultiplier'),
      isEmpty,
    );
  });

  test('the normal first-per-week free refresh rule is unchanged', () {
    final run = CampusRun.fresh(40);
    expect(CampusTaskBoardEngine.refreshPrice(run), 0);
    run
      ..taskBoardRefreshWeek = run.totalWeekPlayed
      ..taskBoardRefreshCount = 1;
    expect(CampusTaskBoardEngine.refreshPrice(run), greaterThan(0));
    run.taskBoardRefreshWeek = run.totalWeekPlayed - 1;
    expect(CampusTaskBoardEngine.refreshPrice(run), 0);
  });
}
