import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_invariants.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('campus invariants reject invalid combo and leaked settlement keys', () {
    final run = CampusRun.fresh(306);
    assertCampusRunInvariants(run);
    run.flowCombo = 999;
    expect(
        () => assertCampusRunInvariants(run), throwsA(isA<AssertionError>()));
    run.flowCombo = 0;
    for (final key in [
      'lastActionGain',
      'lastActionEnergyCost',
      'pendingSparkRoll',
      'lastSparkChance',
      'sparkBase:tech',
      'sparkGain:money'
    ]) {
      run.roguelikeCounters[key] = 0;
      expect(
          () => assertCampusRunInvariants(run), throwsA(isA<AssertionError>()));
      run.roguelikeCounters.remove(key);
    }
  });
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
    for (final (hit, recovered) in [(0, 1), (2, 2), (3, 2), (4, 3), (5, 3), (6, 4)]) {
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
    expect(CampusSparkEngine.sparkEnergyRecoveryForRun(run), 10);
    run.energy = 29;
    expect(CampusSparkEngine.inspirationBreakdown(run).lowEnergy, .08);
    expect(CampusSparkEngine.sparkEnergyRecoveryForRun(run), 11);
  });

  test('Hit auto-milestone pays rewards at 3 and drops rare + resets at 6', () {
    final run = CampusRun.fresh(40)..energy = 30;
    const card = CampusTaskCard(
      id: 901,
      templateId: 'weekly_class',
      actionId: 'class',
      rarity: CampusItemRarity.common,
      offeredWeek: 1,
    );
    run.taskBoard = [card];
    run.flowCombo = 1;
    final two = CampusTaskBoardEngine.completeTask(
      run,
      card,
      flipped: false,
      rng: Random(0),
    );
    expect(two.comboAfter, 2);
    expect(two.milestone, isNull);
    expect(run.flowCombo, 2);

    final moneyBefore3 = run.money;
    final energyBefore3 = run.energy;
    run.taskBoard = [card];
    final three = CampusTaskBoardEngine.completeTask(
      run,
      card,
      flipped: false,
      rng: Random(0),
    );
    expect(three.comboAfter, 3);
    expect(three.milestone, isNotNull);
    expect(three.milestone!.milestoneStacks, 3);
    expect(three.milestone!.moneyGained, 30);
    expect(three.milestone!.energyGained, 3);
    expect(three.milestone!.droppedItemId, isNull);
    expect(run.money, moneyBefore3 + 30);
    expect(run.energy, energyBefore3 + 3);
    expect(run.flowCombo, 3);

    run.flowCombo = 5;
    final cap = CampusActionRules.energyMaxForRun(run);
    run.energy = cap - 1;
    final moneyBefore6 = run.money;
    run.taskBoard = [card];
    final six = CampusTaskBoardEngine.completeTask(
      run,
      card,
      flipped: false,
      rng: Random(0),
    );
    expect(six.comboAfter, 0);
    expect(six.milestone, isNotNull);
    expect(six.milestone!.milestoneStacks, 6);
    expect(six.milestone!.moneyGained, 30);
    expect(six.milestone!.energyGained, 1);
    expect(run.money, moneyBefore6 + 30);
    expect(run.energy, cap);
    expect(run.flowCombo, 0);
    expect(campusSurpriseDropPool, contains(six.milestone!.droppedItemId));
    expect(
      run.ownedItemIds.contains(six.milestone!.droppedItemId) ||
          (run.consumables[six.milestone!.droppedItemId] ?? 0) == 1,
      isTrue,
    );
  });

  test('Hit auto-milestone flows through the campus scheduler save path', () async {
    const card = CampusTaskCard(
      id: 902,
      templateId: 'weekly_class',
      actionId: 'class',
      rarity: CampusItemRarity.common,
      offeredWeek: 1,
    );
    final run = CampusRun.fresh(40)
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 60
      ..flowCombo = 2
      ..taskBoardWeek = 1
      ..taskBoard = [card];
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    final moneyBefore = run.money;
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
        'taskId': 'class',
        'settlement': const CampusActionSettlement(taskCardId: 902),
      },
      1001,
    );
    final loaded = CampusRun.fromJson(result.save.campus!.toJson());
    expect(loaded.flowCombo, 3);
    expect(result.hitMilestones, hasLength(1));
    expect(result.hitMilestones.single.milestoneStacks, 3);
    expect(result.hitMilestones.single.moneyGained, 30);
    expect(result.hitMilestones.single.energyGained, 3);
    expect(loaded.money, greaterThanOrEqualTo(moneyBefore + 30));
  });

  testWidgets('CampusFlowComboBadge renders 6-segment progress and omits cash-out', (tester) async {
    final run = CampusRun.fresh(40)..flowCombo = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            const CampusFlowComboBadge(combo: 0),
            const CampusFlowComboBadge(combo: 1),
            const CampusFlowComboBadge(combo: 4),
            CampusTaskBoard(
              run: run,
              onTask: (_) {},
              onRefresh: () async => false,
              onUnlock: (_) async => false,
            ),
          ],
        ),
      ),
    ));
    expect(find.text('Combo 0/3'), findsAtLeastNWidgets(2));
    expect(find.text('Combo 1/3 +3%'), findsOneWidget);
    expect(find.text('Combo 4/6 +12%'), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-hit-progress-bar')), findsNWidgets(4));
    expect(find.byKey(const ValueKey('campus-hit-seg-6')), findsNWidgets(4));
    expect(find.byKey(const ValueKey('campus-hit-cashout-button')), findsNothing);
  });

  test('Heat Pack restores energy and grants Spark ignition', () {
    final run = CampusRun.fresh(40)..energy = 20;
    CampusShopEngine.grantItem(run, 'hand_warmer_pack');
    expect(CampusShopEngine.useConsumable(run, 'hand_warmer_pack'), isTrue);



    expect(run.energy, 26);
    expect(run.consumables.containsKey('hand_warmer_pack'), isFalse);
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
