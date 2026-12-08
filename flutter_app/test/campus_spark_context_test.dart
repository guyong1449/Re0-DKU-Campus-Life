import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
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

  test('Spark hard pity guarantees the roll without adding overflow', () {
    final run = CampusRun.fresh(40)..energy = 90;
    expect(CampusSparkEngine.inspirationChance(run), .20);
    run.counters.sparkMissStreak = 3;
    expect(CampusSparkEngine.inspirationChance(run), closeTo(.41, 1e-9));
    run.counters.sparkMissStreak = 4;
    final parts = CampusSparkEngine.inspirationBreakdown(run);
    expect(parts.hardPity, isTrue);
    expect(parts.chance, 1.0);
    expect(parts.rawChance, closeTo(.48, 1e-9));
    final performance = CampusSparkEngine.prepareActionPerformance(run, 'life');
    expect(performance.sparkContext!.triggered, isTrue);
    expect(performance.sparkContext!.breakdown.overflow, 0);
    expect(run.counters.sparkMissStreak, 0);
    run.counters.sparkIgnitionPercent = 100;
    expect(CampusSparkEngine.sparkBreakdown(run, 1).overflow, closeTo(.20, 1e-9));
  });

  test('Clutch triggers strictly below 30 and Hit has three recovery tiers', () {
    final run = CampusRun.fresh(40)..energy = 30;
    for (final (hit, recovered) in [(0, 2), (2, 3), (3, 3), (4, 4), (5, 4), (6, 5), (8, 5)]) {
      run.flowCombo = hit;
      expect(CampusSparkEngine.sparkEnergyRecoveryForRun(run), recovered);
      expect(CampusSparkEngine.inspirationBreakdown(run).combo, closeTo(.03 * hit, 1e-9));
    }
    run.flowCombo = 1;
    expect(CampusSparkEngine.flowComboMultiplierBonus(run), 0.0);
    run.flowCombo = 2;
    expect(CampusSparkEngine.flowComboMultiplierBonus(run), .05);
    CampusShopEngine.grantItem(run, 'neck_massager');
    expect(CampusShopEngine.equip(run, 'neck_massager'), isTrue);
    final pipeline = ItemModifierPipeline.forRun(run);
    expect(pipeline.sparkEnergyRecoveryBonus, 8);
    expect(pipeline.lowEnergySparkMultiplierBonus(30), 0);
    expect(pipeline.lowEnergySparkMultiplierBonus(29), .20);
    expect(CampusSparkEngine.inspirationBreakdown(run).lowEnergy, 0);
    expect(CampusSparkEngine.sparkEnergyRecoveryForRun(run), 11);
    run.energy = 29;
    expect(CampusSparkEngine.inspirationBreakdown(run).lowEnergy, .08);
    expect(CampusSparkEngine.sparkEnergyRecoveryForRun(run), 12);
  });

  test('Hit cash-out clears stacks, pays rewards, and grants a drop at six', () {
    final run = CampusRun.fresh(40)..energy = 30;
    final moneyBefore = run.money;
    run.flowCombo = 2;
    expect(CampusTaskBoardEngine.cashOutFlowCombo(run), isNull);
    expect(run.flowCombo, 2);
    run.flowCombo = 3;
    final three = CampusTaskBoardEngine.cashOutFlowCombo(run)!;
    expect(three.bankedStacks, 3);
    expect(three.moneyGained, 45);
    expect(three.energyGained, 3);
    expect(three.droppedItemId, isNull);
    expect(run.money, moneyBefore + 45);
    expect(run.energy, 33);
    expect(run.flowCombo, 0);
    run.flowCombo = 6;
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    run.energy = cap - 1;
    final six = CampusTaskBoardEngine.cashOutFlowCombo(run, rng: Random(0))!;
    expect(six.energyGained, 1);
    expect(six.moneyGained, 90);
    expect(run.flowCombo, 0);
    expect(campusSurpriseDropPool, contains(six.droppedItemId));
    expect(run.ownedItemIds.contains(six.droppedItemId) ||
        (run.consumables[six.droppedItemId] ?? 0) == 1, isTrue);
  });

  test('Hit cash-out uses the campus scheduler save path', () async {
    final run = CampusRun.fresh(40)
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 30
      ..flowCombo = 3;
    final moneyBefore = run.money;
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final result = await SchedulerWorker.execute(
      catalog, GameSave()..campus = run, GameAction.campus,
      {'action': 'cashOutFlowCombo'}, 1001,
    );
    final loaded = CampusRun.fromJson(result.save.campus!.toJson());
    expect(loaded.flowCombo, 0);
    expect(loaded.money, moneyBefore + 45);
    expect(loaded.energy, 33);
  });

  test('Heat Pack spends energy only when the cost can be paid', () {
    final run = CampusRun.fresh(40)..energy = 4;
    CampusShopEngine.grantItem(run, 'hand_warmer_pack');
    expect(CampusShopEngine.useConsumable(run, 'hand_warmer_pack'), isFalse);
    expect(run.energy, 4);
    expect(run.consumables['hand_warmer_pack'], 1);
    run.energy = 32;
    expect(CampusShopEngine.useConsumable(run, 'hand_warmer_pack'), isTrue);
    expect(run.energy, 27);
    expect(run.counters.sparkIgnitionPercent, 18);
    expect(CampusSparkEngine.inspirationBreakdown(run).lowEnergy, .08);
  });

  test('all seven equipment profiles reach the modifier pipeline', () {
    ItemModifierPipeline equip(List<String> ids) {
      final run = CampusRun.fresh(40);
      for (final id in ids) {
        expect(campusItemsById[id], isNotNull);
        CampusShopEngine.grantItem(run, id);
        expect(CampusShopEngine.equip(run, id), isTrue);
      }
      return ItemModifierPipeline.forRun(run);
    }
    // Isolate each profile: a mixed loadout can also activate existing
    // synergies, which this item rebalancing deliberately does not change.
    expect(equip(['latex_notion_library']).sparkMultiplierBonus, .12);
    expect(equip(['pomodoro_timer']).sparkMultiplierBonus, .25);
    final charger = equip(['gan_fast_charger']);
    expect(charger.moneyGainMultiplier, 1.45);
    expect(charger.inspirationChanceBonus, .08);
    expect(charger.sparkMoneyBonus, 20);
    final coffee = equip(['coffee_monthly_pass']);
    expect(coffee.inspirationChanceBonus, .05);
    expect(coffee.sparkEnergyRecoveryBonus, 1);
    expect(equip(['cross_major_timetable']).inspirationChanceBonus, .07);
    final planner = equip(['time_block_planner']);
    expect(planner.sparkMultiplierBonus, .18);
    expect(planner.sparkEnergyRecoveryBonus, 2);
    expect(equip(['neck_massager']).sparkEnergyRecoveryBonus, 8);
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
