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
  test('catalog exposes common consumables and rare equipment with real names',
      () {
    expect(
      consumableCampusItems.every(
        (item) => item.rarity == CampusItemRarity.common,
      ),
      isTrue,
    );
    expect(
      permanentCampusItems.map((item) => item.rarity).toSet(),
      {CampusItemRarity.common, CampusItemRarity.rare},
    );
    expect(campusItemsById['coffee_monthly_pass']?.rarity,
        CampusItemRarity.common);
    expect(campusItemsById['cloud_gpu_pack']?.rarity, CampusItemRarity.rare);
    expect(campusItemsById['senior_usb_drive']?.rarity, CampusItemRarity.rare);
    expect(campusItemsById['local_open_model']?.nameZh, '闲置显卡配额');
    expect(campusItemsById['local_open_model']?.nameEn, 'Idle Lab GPU Quota');
    expect(campusItemsById['cross_major_timetable']?.nameZh, '手冲咖啡滤杯套装');
    expect(
      campusItemsById['cross_major_timetable']?.nameEn,
      'Pour-Over Coffee Kit',
    );
    expect(campusItemsById['dayuwan_takoyaki']?.nameZh, '全家便利店章鱼小丸子');
    expect(campusItemsById['pocket_mint_tin']?.nameZh, '薄荷糖铁盒');
    expect(campusItemsById['duo_show_ticket']?.nameZh, '拍立得相纸盒');
    const commonIds = {
      'pocket_mint_tin',
      'lawson_oden',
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
    };
    const rareIds = {
      'campus_cat_charm',
      'duo_show_ticket',
      'electric_scooter',
      'external_ssd',
    };
    const expected =
        <String, ({String zh, String en, Map<String, int> modifiers})>{
      'dayuwan_takoyaki': (
        zh: '全家便利店章鱼小丸子',
        en: 'FamilyMart Takoyaki',
        modifiers: {'energy': 12, 'social': 2},
      ),
      'pocket_mint_tin': (
        zh: '薄荷糖铁盒',
        en: 'Pocket Mint Tin',
        modifiers: {'academic': 4, 'energy': 6, 'sparkIgnitionPercent': 15},
      ),
      'lawson_oden': (
        zh: '全家便利店深夜关东煮',
        en: 'Late-Night FamilyMart Oden',
        modifiers: {'energy': 12, 'social': 3},
      ),
      'milk_tea_coupon': (
        zh: '珍珠奶茶',
        en: 'Bubble Milk Tea',
        modifiers: {
          'social': 5,
          'energy': 12,
          'sparkIgnitionMultiplierPoints': 30,
        },
      ),
      'free_coffee_stamp': (
        zh: '咖啡券',
        en: 'Coffee Voucher',
        modifiers: {'energy': 16, 'sparkIgnitionPercent': 20},
      ),
      'delivery_coupon': (
        zh: '外卖券',
        en: 'Delivery Coupon',
        modifiers: {'energy': 12, 'money': 20},
      ),
      'butter_croissant': (
        zh: '黄油牛角面包',
        en: 'Butter Croissant',
        modifiers: {'energy': 10, 'academic': 3},
      ),
      'fresh_sandwich': (
        zh: '现做三明治',
        en: 'Fresh Deli Sandwich',
        modifiers: {'energy': 22},
      ),
      'iced_lemon_tea': (
        zh: '冰镇柠檬茶',
        en: 'Iced Lemon Tea',
        modifiers: {'energy': 10, 'tech': 3},
      ),
      'convenience_onigiri': (
        zh: '便利店热饭团',
        en: 'Warm Onigiri',
        modifiers: {'energy': 12},
      ),
      'drip_coffee_bag': (
        zh: '手冲挂耳咖啡',
        en: 'Pour-Over Drip Coffee',
        modifiers: {'energy': 24},
      ),
      'usbc_adapter': (
        zh: 'Type-C 转接头',
        en: 'USB-C Adapter',
        modifiers: {'tech': 4, 'academic': 3},
      ),
      'cat_treat_stick': (
        zh: '便利店猫条',
        en: 'Campus Cat Treat',
        modifiers: {'social': 5, 'energy': 6},
      ),
      'clear_umbrella': (
        zh: '透明折叠伞',
        en: 'Clear Folding Umbrella',
        modifiers: {'energy': 8, 'academic': 3},
      ),
      'hand_warmer_pack': (
        zh: '暖宝宝贴',
        en: 'Heat Pack',
        modifiers: {'energy': 10, 'sparkIgnitionPercent': 20},
      ),
      'steam_eye_mask': (
        zh: '蒸汽热敷眼罩',
        en: 'Warm Steam Eye Mask',
        modifiers: {'energy': 14, 'sparkIgnitionMultiplierPoints': 15},
      ),
      'club_free_sticker_pack': (
        zh: '社团限定贴纸包',
        en: 'Club Limited Sticker Pack',
        modifiers: {'social': 5, 'money': 20},
      ),
      'dorm_snack_stash': (
        zh: '室友分享的零食袋',
        en: "Roommate's Snack Stash",
        modifiers: {'energy': 12, 'social': 4},
      ),
      'campus_cat_charm': (
        zh: 'Duke 毛绒熊熊',
        en: 'Duke Plush Bear',
        modifiers: {
          'inspirationPercent': 8,
          'sparkMultiplierPoints': 15,
          'socialPercent': 5,
        },
      ),
      'campus_skateboard': (
        zh: '滑板',
        en: 'Campus Skateboard',
        modifiers: {'energyCostReductionPercent': 6},
      ),
      'electric_scooter': (
        zh: '电动滑板车',
        en: 'Electric Scooter',
        modifiers: {'energyCostReductionPercent': 14},
      ),
      'duke_hoodie': (
        zh: 'Duke 校园卫衣',
        en: 'Duke Campus Hoodie',
        modifiers: {'socialPercent': 6, 'energyCostReductionPercent': 4},
      ),
      'external_ssd': (
        zh: '外接固态硬盘',
        en: 'External SSD',
        modifiers: {'techPercent': 12},
      ),
    };
    for (final id in commonIds) {
      final item = campusItemsById[id]!;
      expect(item.rarity, CampusItemRarity.common, reason: id);
      expect(item.isConsumable, isTrue, reason: id);
    }
    for (final id in rareIds) {
      final item = campusItemsById[id]!;
      expect(item.rarity, CampusItemRarity.rare, reason: id);
      expect(item.isConsumable, isFalse, reason: id);
    }
    for (final entry in expected.entries) {
      final item = campusItemsById[entry.key]!;
      expect(item.nameZh, entry.value.zh, reason: entry.key);
      expect(item.nameEn, entry.value.en, reason: entry.key);
      expect(item.statModifiers, entry.value.modifiers, reason: entry.key);
    }
  });

  test('all expanded items are present in directed or surprise sources', () {
    final directed =
        campusDirectedDropPools.values.expand((ids) => ids).toSet();
    const expandedIds = {
      'pocket_mint_tin',
      'lawson_oden',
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
      'lawson_oden',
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

  test('board keeps three normal slots and refresh preserves the locked card',
      () {
    final run = CampusRun.fresh(11)..money = 100;
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final lockedId = run.lockedTaskCard?.id;
    final originalIds = run.taskBoard.map((card) => card.id).toSet();

    expect(run.taskBoard, hasLength(3));
    expect(run.lockedTaskCard, isNotNull);
    expect(CampusTaskBoardEngine.refreshPrice(run), 0);
    expect(
      CampusTaskBoardEngine.refreshBoard(run,
          rng: const _FixedRandom(intValue: 1)),
      isTrue,
    );
    expect(run.money, 100);
    expect(run.taskBoard, hasLength(3));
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

    expect(run.taskBoard, hasLength(3));
    expect(run.taskBoard.map((card) => card.id), isNot(contains(completed.id)));
    expect(result.comboBefore, 0);
    expect(result.comboAfter, 1);
    expect(run.flowCombo, 1);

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
    expect(run.tech, techBefore + 1);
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

  test('inspiration chance exposes base, well-rested, combo and equipment', () {
    final run = CampusRun.fresh(61);
    expect(CampusTaskBoardEngine.inspirationChance(run), closeTo(.12, .0001));
    run
      ..flowCombo = 2
      ..roguelikeCounters['wellRestedActions'] = 1;
    expect(
      CampusTaskBoardEngine.inspirationChance(run, equipmentBonus: .05),
      closeTo(.44, .0001),
    );
    run
      ..ownedItemIds = ['campus_cat_charm']
      ..equippedItemIds = ['campus_cat_charm']
      ..flowCombo = 0
      ..roguelikeCounters.remove('wellRestedActions');
    expect(
      CampusTaskBoardEngine.inspirationChance(run),
      closeTo(.225, .0001),
    );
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
    expect(common.itemId, 'lawson_oden');
    expect(run.consumables['lawson_oden'], 1);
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
    expect(run.taskBoard, hasLength(3));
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
    expect(run.taskBoard, hasLength(3));
    expect(run.lockedTaskCard, isNotNull);
  });

  test('task board state survives JSON round trip', () {
    final run = CampusRun.fresh(71)..consumables = {'energy_drink': 1};
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    run
      ..flowCombo = 2
      ..dailyDropMisses = 1
      ..lastSurpriseDropItemId = 'lawson_oden';
    final restored = CampusRun.fromJson(run.toJson());

    expect(restored.taskBoard.map((card) => card.toJson()),
        run.taskBoard.map((card) => card.toJson()));
    expect(restored.lockedTaskCard?.toJson(), run.lockedTaskCard?.toJson());
    expect(restored.flowCombo, 2);
    expect(restored.dailyDropMisses, 1);
    expect(restored.lastSurpriseDropItemId, 'lawson_oden');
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
