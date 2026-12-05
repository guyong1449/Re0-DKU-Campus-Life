import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('30-item modern campus catalog', () {
    test('contains all 24 passives and 6 consumables at specified prices', () {
      const expectedPrices = {
        'ai_membership': 180,
        'ai_coding_assistant': 200,
        'literature_manager': 160,
        'latex_notion_library': 120,
        'cross_major_timetable': 0,
        'time_block_planner': 150,
        'dual_core_schedule': 260,
        'noise_cancelling_headphones': 220,
        'custom_mechanical_keyboard': 240,
        'portable_high_refresh_monitor': 300,
        'cloud_gpu_pack': 260,
        'local_open_model': 0,
        'coffee_monthly_pass': 120,
        'bike_monthly_pass': 80,
        'delivery_saver_pass': 90,
        'magnetic_power_bank': 110,
        'retro_ccd_camera': 260,
        'handheld_gimbal': 240,
        'niche_fragrance': 180,
        'duo_show_ticket': 140,
        'galgame_guide': 95,
        'senior_usb_drive': 0,
        'stream_fan_badge': 60,
        'esports_accelerator': 220,
        'iced_americano': 25,
        'dayuwan_takoyaki': 30,
        'energy_drink': 35,
        'blind_box_figure': 45,
        'printing_voucher': 20,
        'saturday_rail_ticket': 65,
      };

      expect(campusItems, hasLength(30));
      expect(campusItemsById, hasLength(30));
      expect(permanentCampusItems, hasLength(24));
      expect(consumableCampusItems, hasLength(6));
      expect(campusItems.map((item) => item.id).toSet(), expectedPrices.keys);
      for (final entry in expectedPrices.entries) {
        final item = campusItemsById[entry.key]!;
        expect(item.price, entry.value, reason: entry.key);
        expect(item.nameZh, isNotEmpty, reason: entry.key);
        expect(item.flavorTextZh, isNotEmpty, reason: entry.key);
      }
      expect(
        permanentCampusItems.where((item) => item.price == 0).map((e) => e.id),
        ['cross_major_timetable', 'local_open_model', 'senior_usb_drive'],
      );
    });
  });

  group('mini shop', () {
    test('refreshes one consumable and two unowned purchasable passives', () {
      final run = CampusRun(17)
        ..traitId = 'tech_lover'
        ..currentSeasonPlan = 'grind_hard'
        ..ownedItemIds = ['ai_coding_assistant'];

      final offers = CampusShopEngine.refreshWeeklyOffers(run, seed: 1234);

      expect(offers, hasLength(3));
      expect(offers.where((item) => item.isConsumable), hasLength(1));
      final passives = offers.where((item) => !item.isConsumable).toList();
      expect(passives, hasLength(2));
      expect(passives.first.id, 'time_block_planner');
      expect(passives.every((item) => item.price > 0), isTrue);
      expect(passives.every((item) => !run.ownedItemIds.contains(item.id)),
          isTrue);
      expect(run.weeklyShopOfferIds, offers.map((item) => item.id));
    });

    test('second AP upgrade unlocks midway in both campaign lengths', () {
      final standard = CampusRun.fresh(25)
        ..money = 1000
        ..ownedItemIds = ['time_block_planner'];
      expect(
        CampusShopEngine.refreshWeeklyOffers(standard, seed: 1)
            .map((item) => item.id),
        isNot(contains('dual_core_schedule')),
      );
      expect(
          CampusShopEngine.purchase(standard, 'dual_core_schedule'), isFalse);
      standard.totalWeekPlayed = 12;
      expect(
        CampusShopEngine.refreshWeeklyOffers(standard, seed: 1)
            .map((item) => item.id),
        contains('dual_core_schedule'),
      );

      final sprint = CampusRun.fresh(26, campaignWeeks: 7)
        ..money = 1000
        ..ownedItemIds = ['time_block_planner']
        ..totalWeekPlayed = 4;
      expect(
        CampusShopEngine.refreshWeeklyOffers(sprint, seed: 1)
            .map((item) => item.id),
        contains('dual_core_schedule'),
      );
    });

    test('purchase deducts money and consumables apply once', () {
      final run = CampusRun(21)
        ..energy = 80
        ..money = 300;

      expect(CampusShopEngine.purchase(run, 'ai_membership'), isTrue);
      expect(run.money, 120);
      expect(run.ownedItemIds, ['ai_membership']);
      expect(run.equippedItemIds, ['ai_membership']);
      expect(CampusShopEngine.purchase(run, 'ai_membership'), isFalse);

      expect(CampusShopEngine.purchase(run, 'iced_americano'), isTrue);
      expect(run.money, 95);
      expect(run.consumables['iced_americano'], 1);
      expect(CampusShopEngine.useConsumable(run, 'iced_americano'), isTrue);
      expect(run.energy, 98);
      expect(run.consumables.containsKey('iced_americano'), isFalse);
      expect(CampusShopEngine.useConsumable(run, 'iced_americano'), isFalse);

      expect(CampusShopEngine.purchase(run, 'local_open_model'), isFalse);
      expect(CampusShopEngine.grantItem(run, 'local_open_model'), isTrue);
      expect(run.ownedItemIds, contains('local_open_model'));
    });

    test('purchased wearables auto-equip into an open slot', () {
      final run = CampusRun.fresh(22)
        ..money = 1000
        ..ownedItemIds = [
          'literature_manager',
          'custom_mechanical_keyboard',
        ];
      expect(CampusShopEngine.equip(run, 'literature_manager'), isTrue);
      expect(CampusShopEngine.equip(run, 'custom_mechanical_keyboard'), isTrue);
      CampusShopEngine.lockLoadoutForWeeklyActions(run);

      expect(CampusShopEngine.purchase(run, 'ai_membership'), isTrue);
      expect(run.equippedItemIds, [
        'literature_manager',
        'custom_mechanical_keyboard',
        'ai_membership',
      ]);
      expect(run.itemLoadoutLocked, isTrue);

      expect(CampusShopEngine.purchase(run, 'ai_coding_assistant'), isTrue);
      expect(run.ownedItemIds, contains('ai_coding_assistant'));
      expect(run.equippedItemIds, isNot(contains('ai_coding_assistant')));
      expect(run.equippedItemIds, hasLength(CampusRun.maxEquippedItems));
    });

    test('equipped shop discount is applied to purchases', () {
      final run = CampusRun(23)
        ..money = 300
        ..ownedItemIds = ['delivery_saver_pass'];
      expect(CampusShopEngine.equip(run, 'delivery_saver_pass'), isTrue);

      expect(CampusShopEngine.purchase(run, 'ai_membership'), isTrue);
      expect(run.money, 129);
    });
  });

  group('three-slot loadout', () {
    test('enforces three slots and persists the weekly action lock', () {
      final run = CampusRun.fresh(31)
        ..ownedItemIds = [
          'ai_membership',
          'ai_coding_assistant',
          'literature_manager',
          'noise_cancelling_headphones',
        ];
      expect(CampusShopEngine.equip(run, 'ai_membership'), isTrue);
      expect(CampusShopEngine.equip(run, 'ai_coding_assistant'), isTrue);
      expect(CampusShopEngine.equip(run, 'literature_manager'), isTrue);
      expect(
        CampusShopEngine.equip(run, 'noise_cancelling_headphones'),
        isFalse,
      );
      expect(run.equippedItemIds, hasLength(3));

      CampusShopEngine.lockLoadoutForWeeklyActions(run);
      expect(CampusShopEngine.unequip(run, 'ai_membership'), isFalse);
      expect(run.unequipItem('ai_membership'), isFalse);
      run.equippedItemIds = ['noise_cancelling_headphones'];
      expect(run.equippedItemIds, hasLength(3));

      final restored = CampusRun.fromJson(run.toJson());
      expect(restored.itemLoadoutLocked, isTrue);
      expect(CampusShopEngine.unequip(restored, 'ai_membership'), isFalse);

      CampusShopEngine.unlockLoadoutForNewWeek(restored);
      expect(CampusShopEngine.unequip(restored, 'ai_membership'), isTrue);
      expect(
        CampusShopEngine.equip(restored, 'noise_cancelling_headphones'),
        isTrue,
      );
      expect(restored.equippedItemIds, hasLength(3));
    });

    test('old saves default to an unlocked loadout', () {
      final json = CampusRun.fresh(32).toJson()..remove('itemLoadoutLocked');
      expect(CampusRun.fromJson(json).itemLoadoutLocked, isFalse);
    });
  });

  group('ItemModifierPipeline', () {
    test('combines items with Phase 2 trait and season modifiers', () {
      final pipeline = ItemModifierPipeline([
        campusItemsById['ai_membership']!,
        campusItemsById['literature_manager']!,
        campusItemsById['latex_notion_library']!,
      ]);

      expect(pipeline.items, hasLength(3));
      expect(pipeline.statMultiplier('academic'), 1.23);
      expect(pipeline.unlocksChoice('ask_ai_to_review'), isTrue);
      expect(
        pipeline.positiveStatGain(
          stat: 'academic',
          baseGain: 10,
          currentValue: 60,
          energyBeforeAction: 80,
          traitId: 'perfect_gpa',
          currentSeasonPlan: 'want_gpa',
        ),
        17,
      );
    });

    test('stacks discounts and affinity without crossing safety caps', () {
      final pipeline = ItemModifierPipeline([
        campusItemsById['delivery_saver_pass']!,
        campusItemsById['niche_fragrance']!,
        campusItemsById['duo_show_ticket']!,
      ]);

      expect(
        pipeline.socialCost(baseCost: 100, traitId: 'popular_maybe'),
        64,
      );
      expect(pipeline.ifAffinityMultiplier('romance'), 1.15);
      expect(pipeline.purchasePrice(campusItemsById['ai_membership']!), 171);

      final extreme = CampusItem(
        id: 'extreme',
        nameZh: '压力测试物品',
        nameEn: 'Stress Test Item',
        category: 'test',
        price: 100,
        flavorTextZh: '只用于验证叠加边界。',
        statModifiers: const {
          'academicPercent': 500,
          'energyCostReductionPercent': 500,
          'socialCostReductionPercent': 500,
          'shopDiscountPercent': 500,
        },
      );
      final capped = ItemModifierPipeline([extreme, extreme, extreme, extreme]);
      expect(capped.items, hasLength(3));
      expect(capped.statMultiplier('academic'), 2.0);
      expect(capped.energyCostMultiplier, 0.4);
      expect(capped.socialCostMultiplier, 0.25);
      expect(capped.shopPriceMultiplier, 0.5);
      expect(capped.energyCost(baseCost: 10, traitId: 'neutral'), 4);
      expect(capped.purchasePrice(extreme), 50);
    });
  });
}
