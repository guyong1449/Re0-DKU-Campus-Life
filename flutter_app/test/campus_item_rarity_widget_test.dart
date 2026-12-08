import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_icon.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_inventory_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const expandedItemIds = [
    'cross_major_timetable',
    'duo_show_ticket',
    'campus_cat_charm',
    'campus_skateboard',
    'electric_scooter',
    'duke_hoodie',
    'external_ssd',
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

  test('expanded item ids use dedicated visual symbols', () {
    final visuals = expandedItemIds.map(CampusItemArt.product).toSet();
    expect(visuals, hasLength(expandedItemIds.length));
    expect(CampusItemArt.product('cross_major_timetable'),
        isNot(CampusItemArt.product('dual_core_schedule')));
    expect(visuals, isNot(contains(CampusItemArt.gift)));
  });

  testWidgets('flat shop uses rarity color and two taps to purchase',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final run = CampusRun.fresh(131)
      ..money = 500
      ..weeklyShopOfferIds = ['iced_americano', 'ai_membership'];
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            child: CampusMiniShopSheet(run: run, embedded: true),
          ),
        ),
      ),
    ));
    await tester.pump();

    expect(
        find.byKey(const ValueKey('shop-item-iced_americano')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('shop-item-ai_membership')), findsOneWidget);
    final rarityShadow =
        find.byKey(const ValueKey('shop-rarity-stripe-iced_americano'));
    expect(rarityShadow, findsOneWidget);
    final rarityDecoration =
        tester.widget<DecoratedBox>(rarityShadow).decoration as BoxDecoration;
    expect(rarityDecoration.gradient, isNotNull);
    expect(rarityDecoration.boxShadow, isNotEmpty);
    expect(rarityDecoration.boxShadow!.single.blurRadius, greaterThan(0));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('shop-item-iced_americano')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CampusStatValue &&
              widget.stat == CampusStatMark.spark &&
              widget.value == 30 &&
              widget.suffix == '%',
        ),
      ),
      findsOneWidget,
    );
    expect(find.byType(CampusItemRarityBadge), findsNothing);
    final price = find.byKey(const ValueKey('buy-iced_americano'));
    await tester.tap(price);
    await tester.pump();
    expect(run.money, 500);
    expect(run.consumables['iced_americano'], isNull);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.tap(price);
    await tester.pump();
    expect(run.consumables['iced_americano'], isNull);
    await tester.tap(price);
    await tester.pumpAndSettle();
    expect(run.consumables['iced_americano'], 1);
    expect(run.money, 475);
    final rareProductIcon = find.descendant(
      of: find.byKey(const ValueKey('shop-item-ai_membership')),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is CampusProductIcon && widget.item.id == 'ai_membership',
      ),
    );
    expect(rareProductIcon, findsOneWidget);
    expect(
      find.descendant(of: rareProductIcon, matching: find.byType(Positioned)),
      findsNWidgets(2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('owned equipment expands team event weight without equipping',
      (tester) async {
    const id = 'cross_major_timetable';
    final run = CampusRun.fresh(132)..ownedItemIds = [id];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CampusOwnedItemGrid(run: run)),
    ));
    expect(find.byKey(const ValueKey('owned-bonuses-$id')), findsNothing);
    expect(
        find.byWidgetPredicate((widget) =>
            widget is CampusStatValue &&
            widget.stat == CampusStatMark.crossMajor &&
            widget.value == 20),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('owned-expand-$id')));
    await tester.pumpAndSettle();
    expect(run.equippedItemIds, isEmpty);
    expect(find.byKey(const ValueKey('owned-bonuses-$id')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('equip-$id')));
    await tester.pumpAndSettle();
    expect(run.equippedItemIds, [id]);
  });

  testWidgets('standalone product icon keeps only the rarity frame',
      (tester) async {
    final item = campusItemsById['ai_membership']!;
    await tester.pumpWidget(MaterialApp(
      home: Center(child: CampusProductIcon(item: item, size: 48)),
    ));

    final icon = find.byType(CampusProductIcon);
    expect(icon, findsOneWidget);
    expect(find.descendant(of: icon, matching: find.byType(Positioned)),
        findsNWidgets(2));
  });

  testWidgets('expanded paper icons and rarity badges fit 360dp at 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 1000),
          textScaler: TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in expandedItemIds)
                  SizedBox(
                    width: 104,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CampusProductIcon(item: campusItemsById[id]!),
                        const SizedBox(height: 4),
                        CampusItemRarityBadge(
                          rarity: campusItemsById[id]!.rarity,
                          isChinese: false,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pump();

    expect(
        find.byType(CampusProductIcon), findsNWidgets(expandedItemIds.length));
    expect(find.byType(CampusItemRarityBadge),
        findsNWidgets(expandedItemIds.length));
    expect(tester.takeException(), isNull);
  });
}
