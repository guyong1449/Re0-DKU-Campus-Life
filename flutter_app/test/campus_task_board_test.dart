import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all expanded items are present in directed or surprise sources', () {
    final directed =
        campusDirectedDropPools.values.expand((ids) => ids).toSet();
    const expandedIds = {
      'pocket_mint_tin',
      'familymart_oden',
      'milk_tea_coupon',
      'free_coffee_stamp',
      'delivery_coupon',
      'butter_croissant',
      'fresh_sandwich',
      'iced_lemon_tea',
      'convenience_onigiri',
      'drip_coffee_bag',
      'usbc_adapter',
      'cat_treat_stick',
      'clear_umbrella',
      'hand_warmer_pack',
      'steam_eye_mask',
      'club_free_sticker_pack',
      'dorm_snack_stash',
      'campus_cat_charm',
      'duo_show_ticket',
    };
    final currentDrops = directed.union(campusSurpriseDropPool.toSet());
    expect(currentDrops, containsAll(expandedIds));
    expect(CampusTaskBoardEngine.dropPoolForAction('social'),
        CampusTaskBoardEngine.dropPoolForAction('meal'));
    expect(CampusTaskBoardEngine.dropPoolForAction('rest'), isEmpty);
  });

  test('all new common drops can be used for their immediate effects', () {
    const ids = [
      'pocket_mint_tin',
      'familymart_oden',
      'milk_tea_coupon',
      'free_coffee_stamp',
      'delivery_coupon',
      'butter_croissant',
      'fresh_sandwich',
      'iced_lemon_tea',
      'convenience_onigiri',
      'drip_coffee_bag',
      'usbc_adapter',
      'cat_treat_stick',
      'clear_umbrella',
      'hand_warmer_pack',
      'steam_eye_mask',
      'club_free_sticker_pack',
      'dorm_snack_stash',
    ];
    for (final id in ids) {
      final item = campusItemsById[id]!;
      final run = CampusRun.fresh(9)
        ..academic = 20
        ..tech = 20
        ..social = 20
        ..energy = 20
        ..money = 100
        ..consumables = {id: 1};
      final before =
          (run.academic, run.tech, run.social, run.energy, run.money);

      expect(CampusShopEngine.useConsumable(run, id), isTrue, reason: id);
      expect(run.consumables[id], isNull, reason: id);
      expect(run.academic, before.$1 + (item.statModifiers['academic'] ?? 0));
      expect(run.tech, before.$2 + (item.statModifiers['tech'] ?? 0));
      expect(run.social, before.$3 + (item.statModifiers['social'] ?? 0));
      expect(run.energy, before.$4 + (item.statModifiers['energy'] ?? 0));
      expect(run.money, before.$5 + (item.statModifiers['money'] ?? 0));
    }
  });

  test('board hides locked card in week 1 and preserves it on week 2 refresh',
      () {
    final week1 = CampusRun.fresh(11)..money = 100;
    CampusTaskBoardEngine.ensureBoard(week1, rng: const _FixedRandom());
    expect(week1.lockedTaskCard, isNull);

    final run = CampusRun.fresh(11)
      ..totalWeekPlayed = 2
      ..money = 100
      ..consumables = {'iced_americano': 1};
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final lockedId = run.lockedTaskCard?.id;
    final originalIds = run.taskBoard.map((card) => card.id).toSet();

    expect(run.taskBoard, hasLength(4));
    expect(run.lockedTaskCard, isNotNull);
    expect(CampusTaskBoardEngine.refreshPrice(run), 0);
    expect(
      CampusTaskBoardEngine.refreshBoard(run,
          rng: const _FixedRandom(intValue: 1)),
      isTrue,
    );
    expect(run.money, 100);
    expect(run.taskBoard, hasLength(4));
    expect(run.taskBoard.map((card) => card.id).toSet(), isNot(originalIds));
    expect(run.lockedTaskCard?.id, lockedId);
    expect(CampusTaskBoardEngine.refreshPrice(run), 25);

    expect(
      CampusTaskBoardEngine.refreshBoard(run,
          rng: const _FixedRandom(intValue: 2)),
      isTrue,
    );
    expect(run.money, 75);
    expect(run.lockedTaskCard?.id, lockedId);
  });

  test('completing a task refills immediately and stacks flow combo', () {
    final run = CampusRun.fresh(23);
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final completed = run.taskBoard.first;

    final result = CampusTaskBoardEngine.completeTask(
      run,
      completed,
      flipped: false,
      rng: const _FixedRandom(intValue: 2),
    );

    expect(run.taskBoard, hasLength(4));
    expect(run.taskBoard.map((card) => card.id), isNot(contains(completed.id)));
    expect(result.comboBefore, 0);
    expect(result.comboAfter, 1);
    expect(run.flowCombo, 1);

    // Weeks 1-2 exclude research tasks; week 3 unlocks research tasks.
    expect(
      run.taskBoard.any((card) => card.actionId == 'research'),
      isFalse,
    );
    run.totalWeekPlayed = 3;
    run.flowCombo = 0;
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    CampusTaskBoardEngine.completeTask(
      run,
      run.taskBoard.first,
      flipped: false,
      rng: const _FixedRandom(intValue: 2),
    );
    final next = run.taskBoard.firstWhere(
      (card) => CampusTaskBoardEngine.templateFor(card).rewardStat == 'tech',
    );
    final techBefore = run.tech;
    CampusTaskBoardEngine.completeTask(
      run,
      next,
      flipped: false,
      rng: const _FixedRandom(),
    );
    expect(run.tech, techBefore + 2);
    expect(run.flowCombo, 2);

    final flipped = run.taskBoard.first;
    CampusTaskBoardEngine.completeTask(
      run,
      flipped,
      flipped: true,
      rng: const _FixedRandom(),
    );
    expect(run.flowCombo, 0);
  });

  test('common locked task consumes any common consumable', () {
    final run = CampusRun.fresh(31)
      ..totalWeekPlayed = 2
      ..consumables = {'iced_americano': 1, 'pocket_mint_tin': 2};
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final locked = run.lockedTaskCard!;
    expect(locked.rarity, CampusItemRarity.common);
    expect(locked.unlocked, isFalse);

    expect(
      CampusTaskBoardEngine.unlockLockedTask(run, 'iced_americano'),
      isTrue,
    );
    expect(run.consumables['iced_americano'], isNull);
    expect(run.lockedTaskCard?.unlocked, isTrue);
  });

  test(
      'rare locked task unlocks by holding rare equipment without consuming it',
      () {
    final run = CampusRun.fresh(41, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..ownedItemIds = ['local_open_model'];
    CampusTaskBoardEngine.ensureBoard(
      run,
      rng: const _FixedRandom(doubleValue: 0, intValue: 0),
    );
    expect(run.lockedTaskCard?.rarity, CampusItemRarity.rare);

    expect(
      CampusTaskBoardEngine.unlockLockedTask(run, 'local_open_model'),
      isTrue,
    );
    expect(run.ownedItemIds, contains('local_open_model'));
    expect(run.lockedTaskCard?.unlocked, isTrue);
  });

  test('directed drops use 35 percent, inspiration guarantee and third pity',
      () {
    final run = CampusRun.fresh(53);
    const miss = _FixedRandom(doubleValue: .99);

    expect(
      CampusTaskBoardEngine.rollDirectedDrop(
        run,
        'class',
        inspired: false,
        rng: miss,
      ).dropped,
      isFalse,
    );
    expect(
      CampusTaskBoardEngine.rollDirectedDrop(
        run,
        'class',
        inspired: false,
        rng: miss,
      ).dropped,
      isFalse,
    );
    final pity = CampusTaskBoardEngine.rollDirectedDrop(
      run,
      'class',
      inspired: false,
      rng: miss,
    );
    expect(pity.itemId, 'pocket_mint_tin');
    expect(pity.guaranteed, isTrue);
    expect(run.dailyDropMisses, 0);

    final inspired = CampusTaskBoardEngine.rollDirectedDrop(
      run,
      'research',
      inspired: true,
      rng: const _FixedRandom(doubleValue: .99),
    );
    expect(inspired.itemId, 'iced_americano');
    expect(inspired.guaranteed, isTrue);
    expect(inspired.inspired, isTrue);
  });

  test('surprise drop is independent from directed pity and can find cat charm',
      () {
    final run = CampusRun.fresh(63)..dailyDropMisses = 2;
    final miss = CampusTaskBoardEngine.rollSurpriseDrop(
      run,
      'class',
      rng: const _FixedRandom(doubleValue: .99),
    );
    expect(miss.dropped, isFalse);
    expect(run.dailyDropMisses, 2);

    final common = CampusTaskBoardEngine.rollSurpriseDrop(
      run,
      'work',
      rng: _SequenceRandom(doubles: [.01, .99], intValue: 0),
    );
    expect(common.itemId, 'familymart_oden');
    expect(run.consumables['familymart_oden'], 1);
    expect(run.dailyDropMisses, 2);

    final rare = CampusTaskBoardEngine.rollSurpriseDrop(
      run,
      'meal',
      rng: _SequenceRandom(doubles: [.01, .01], intValue: 0),
    );
    expect(rare.itemId, 'campus_cat_charm');
    expect(run.ownedItemIds, contains('campus_cat_charm'));
    expect(run.lastSurpriseDropItemId, 'campus_cat_charm');
    expect(run.dailyDropMisses, 2);
  });

  test('production action completes, refills and guarantees inspired drop', () {
    final run = CampusRun.fresh(67)..energy = 80;
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final card = run.taskBoard.firstWhere((card) => card.actionId == 'class');

    final advance = CampusRoguelikeEngine.performAction(
      run,
      'class',
      taskCardId: card.id,
      rng: const _FixedRandom(doubleValue: .10),
    );

    expect(advance.weekSettled, isFalse);
    expect(run.taskBoard, hasLength(4));
    expect(run.taskBoard.map((candidate) => candidate.id),
        isNot(contains(card.id)));
    expect(run.flowCombo, 1);
    expect(run.lastDailyDropItemId, isNotNull);
    expect(run.lastDailyDropGuaranteed, isTrue);
    expect(run.roguelikeCounters['lastActionPerformance'], 1);
  });

  test('week settlement clears combo and deals a fresh board', () {
    final run = CampusRun.fresh(69)
      ..energy = CampusRoguelikeEngine.heavyActionEnergyCost;
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    run.flowCombo = 2;
    final card = run.taskBoard.firstWhere((card) => card.actionId == 'class');

    final advance = CampusRoguelikeEngine.performAction(
      run,
      'class',
      taskCardId: card.id,
      rng: const _FixedRandom(doubleValue: .50),
    );

    expect(advance.weekSettled, isTrue);
    expect(run.totalWeekPlayed, 2);
    expect(run.flowCombo, 0);
    expect(run.taskBoardWeek, 2);
    expect(run.taskBoard, hasLength(4));
    expect(run.lockedTaskCard, isNotNull);
  });

  test('task board state survives JSON round trip', () {
    final run = CampusRun.fresh(71)..consumables = {'energy_drink': 1};
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    run
      ..flowCombo = 2
      ..dailyDropMisses = 1
      ..lastSurpriseDropItemId = 'familymart_oden';
    final restored = CampusRun.fromJson(run.toJson());

    expect(restored.taskBoard.map((card) => card.toJson()),
        run.taskBoard.map((card) => card.toJson()));
    expect(restored.lockedTaskCard?.toJson(), run.lockedTaskCard?.toJson());
    expect(restored.flowCombo, 2);
    expect(restored.dailyDropMisses, 1);
    expect(restored.lastSurpriseDropItemId, 'familymart_oden');
  });
}

class _SequenceRandom implements Random {
  _SequenceRandom({required List<double> doubles, this.intValue = 0})
      : _doubles = List.of(doubles);

  final List<double> _doubles;
  final int intValue;

  @override
  bool nextBool() => nextDouble() >= .5;

  @override
  double nextDouble() => _doubles.removeAt(0);

  @override
  int nextInt(int max) => intValue % max;
}

class _FixedRandom implements Random {
  const _FixedRandom({this.doubleValue = .99, this.intValue = 0});

  final double doubleValue;
  final int intValue;

  @override
  bool nextBool() => doubleValue >= .5;

  @override
  double nextDouble() => doubleValue;

  @override
  int nextInt(int max) => intValue % max;
}
