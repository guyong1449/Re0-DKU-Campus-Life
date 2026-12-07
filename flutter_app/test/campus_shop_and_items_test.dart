import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('51-item modern campus catalog', () {
    test('contains all 29 passives and 22 consumables at specified prices', () {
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
        'campus_cat_charm': 0,
        'campus_skateboard': 150,
        'electric_scooter': 320,
        'duke_hoodie': 160,
        'external_ssd': 280,
        'pomodoro_timer': 280,
        'neck_massager': 380,
        'gan_fast_charger': 480,
        'iced_americano': 25,
        'dayuwan_takoyaki': 30,
        'energy_drink': 35,
        'blind_box_figure': 45,
        'pocket_mint_tin': 20,
        'saturday_rail_ticket': 65,
        'familymart_oden': 0,
        'milk_tea_coupon': 25,
        'free_coffee_stamp': 0,
        'delivery_coupon': 0,
        'butter_croissant': 22,
        'fresh_sandwich': 28,
        'iced_lemon_tea': 18,
        'convenience_onigiri': 16,
        'drip_coffee_bag': 32,
        'usbc_adapter': 35,
        'cat_treat_stick': 15,
        'clear_umbrella': 30,
        'hand_warmer_pack': 18,
        'steam_eye_mask': 0,
        'club_free_sticker_pack': 0,
        'dorm_snack_stash': 0,
      };

      expect(campusItems, hasLength(54));
      expect(campusItemsById, hasLength(54));
      expect(permanentCampusItems, hasLength(32));
      expect(consumableCampusItems, hasLength(22));
      expect(purchasableConsumableCampusItems, hasLength(16));
      expect(campusItems.map((item) => item.id).toSet(), expectedPrices.keys);
      for (final entry in expectedPrices.entries) {
        final item = campusItemsById[entry.key]!;
        expect(item.price, entry.value, reason: entry.key);
        expect(item.nameZh, isNotEmpty, reason: entry.key);
        expect(item.flavorTextZh, isNotEmpty, reason: entry.key);
      }
      expect(
        permanentCampusItems.where((item) => item.price == 0).map((e) => e.id),
        [
          'cross_major_timetable',
          'local_open_model',
          'senior_usb_drive',
          'campus_cat_charm',
        ],
      );
    });
  });

  group('mini shop', () {
    test('refreshes four stage-scaled offers with mixed rarities', () {
      final run = CampusRun(17)
        ..traitId = 'tech_lover'
        ..currentSeasonPlan = 'grind_hard'
        ..ownedItemIds = ['ai_coding_assistant'];

      final offers = CampusShopEngine.refreshWeeklyOffers(run, seed: 1234);

      expect(offers, hasLength(4));
      expect(offers.where((item) => item.isConsumable), hasLength(1));
      final passives = offers.where((item) => !item.isConsumable).toList();
      expect(passives, hasLength(3));
      expect(passives.first.id, 'time_block_planner');
      expect(
        offers.where((item) => item.rarity == CampusItemRarity.common),
        hasLength(2),
      );
      expect(
        offers.where((item) => item.rarity == CampusItemRarity.rare),
        hasLength(2),
      );
      expect(passives.every((item) => item.price > 0), isTrue);
      expect(passives.every((item) => !run.ownedItemIds.contains(item.id)),
          isTrue);
      expect(run.weeklyShopOfferIds, offers.map((item) => item.id));

      run.totalWeekPlayed = 10;
      final midOffers = CampusShopEngine.refreshWeeklyOffers(run, seed: 1234);
      expect(midOffers, hasLength(4));
      expect(
        midOffers.where((item) => item.rarity == CampusItemRarity.epic),
        hasLength(1),
      );

      run.totalWeekPlayed = 18;
      final lateOffers = CampusShopEngine.refreshWeeklyOffers(run, seed: 1234);
      expect(lateOffers, hasLength(4));
      expect(
        lateOffers.where((item) => item.rarity == CampusItemRarity.epic),
        hasLength(2),
      );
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

      expect(CampusShopEngine.purchase(run, 'ai_membership'), isTrue);
      expect(run.equippedItemIds, [
        'literature_manager',
        'custom_mechanical_keyboard',
        'ai_membership',
      ]);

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
    test('enforces three slots but allows midweek changes', () {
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

      final saved = run.toJson()
        ..['itemLoadoutLocked'] = true
        ..['totalWeekPlayed'] = 4;
      final restored = CampusRun.fromJson(saved);
      expect(restored.totalWeekPlayed, 4);
      expect(restored.equippedItemIds, hasLength(3));
      expect(CampusShopEngine.unequip(restored, 'ai_membership'), isTrue);
      expect(
        CampusShopEngine.equip(restored, 'noise_cancelling_headphones'),
        isTrue,
      );
      expect(restored.equippedItemIds, hasLength(3));
    });

    test('new saves do not write the legacy loadout lock', () {
      expect(
          CampusRun.fresh(32).toJson(), isNot(contains('itemLoadoutLocked')));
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
      expect(pipeline.ifAffinityMultiplier('romance'), 1.0);
      final affinity = ItemModifierPipeline([
        campusItemsById['noise_cancelling_headphones']!,
      ]);
      expect(affinity.ifAffinityMultiplier('pride'), 1.15);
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

    test('late-game spark relics gate by week and stack additive bonuses', () {
      final standard = CampusRun.fresh(41)..money = 2000;
      expect(CampusShopEngine.purchase(standard, 'pomodoro_timer'), isFalse);
      expect(CampusShopEngine.purchase(standard, 'neck_massager'), isFalse);
      expect(CampusShopEngine.purchase(standard, 'gan_fast_charger'), isFalse);

      standard.totalWeekPlayed = 6;
      expect(CampusShopEngine.purchase(standard, 'pomodoro_timer'), isTrue);
      expect(CampusShopEngine.purchase(standard, 'neck_massager'), isFalse);

      standard.totalWeekPlayed = 12;
      expect(CampusShopEngine.purchase(standard, 'neck_massager'), isTrue);
      expect(CampusShopEngine.purchase(standard, 'gan_fast_charger'), isFalse);

      standard.totalWeekPlayed = 17;
      expect(CampusShopEngine.purchase(standard, 'gan_fast_charger'), isTrue);

      final pipeline = ItemModifierPipeline.forRun(standard);
      expect(pipeline.sparkMultiplierBonus, closeTo(1.20, 0.001));
      expect(pipeline.lowEnergySparkMultiplierBonus(35), closeTo(0.25, 0.001));
      expect(pipeline.lowEnergySparkMultiplierBonus(45), 0);
      expect(pipeline.sparkEnergyRecoveryBonus, 4);
      expect(pipeline.sparkMoneyBonus, 25);

      final sprint = CampusRun.fresh(42, campaignWeeks: 7)
        ..money = 2000
        ..totalWeekPlayed = 5;
      expect(CampusShopEngine.purchase(sprint, 'pomodoro_timer'), isTrue);
      expect(CampusShopEngine.purchase(sprint, 'neck_massager'), isFalse);
      expect(CampusShopEngine.purchase(sprint, 'gan_fast_charger'), isFalse);
    });
  });
}
