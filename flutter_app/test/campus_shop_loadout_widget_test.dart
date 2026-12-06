import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_inventory_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final chinese in [false, true]) {
    final language = chinese ? 'zh' : 'en';
    testWidgets('midweek shop and loadout fit at 360dp/1.3x in $language',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const first = 'portable_high_refresh_monitor';
      const replacement = 'noise_cancelling_headphones';
      final item = campusItemsById[first]!;
      final name = chinese ? item.nameZh : item.nameEn;
      final run = CampusRun.fresh(174)
        ..totalWeekPlayed = 3
        ..money = 1000
        ..ownedItemIds = [first, replacement]
        ..equippedItemIds = [first]
        ..weeklyShopOfferIds = [
          'iced_americano',
          'literature_manager',
          'printing_voucher',
        ];
      await tester.pumpWidget(MaterialApp(
        locale: Locale(language),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('zh')],
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: StatefulBuilder(builder: (context, setState) {
              return ListView(
                key: const ValueKey('shop-loadout-test-scroll'),
                children: [
                  CampusMiniShopSheet(run: run, embedded: true),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CampusEquippedSlots(
                      run: run,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  CampusOwnedItemGrid(
                    run: run,
                    shrinkWrap: true,
                    onChanged: () => setState(() {}),
                  ),
                ],
              );
            }),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.bySemanticsLabel(
          chinese ? '装备槽 1：$name。卸下' : 'Equipment slot 1: $name. Unequip',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('buy-printing_voucher')), findsNothing);
      final shopCard = tester.widget<Card>(
        find.byKey(const ValueKey('shop-item-iced_americano')),
      );
      expect(shopCard.color, panelInk);
      expect(shopCard.elevation, 0);
      expect(
        find.byTooltip(
            chinese ? '下一次行动：火花概率 +30点' : 'Next action: spark chance +30 pp'),
        findsOneWidget,
      );
      final slot = find.byKey(const ValueKey('inventory-slot-0'));
      await tester.ensureVisible(slot);
      await tester.tap(slot);
      await tester.pumpAndSettle();
      expect(run.equippedItemIds, isEmpty);
      expect(
        find.bySemanticsLabel(chinese ? '装备槽 1，空' : 'Equipment slot 1, empty'),
        findsOneWidget,
      );

      final owned = find.byKey(const ValueKey('owned-expand-$replacement'));
      await tester.ensureVisible(owned);
      await tester.tap(owned);
      await tester.pumpAndSettle();
      final equip = find.byKey(const ValueKey('equip-$replacement'));
      await tester.drag(
        find.byKey(const ValueKey('shop-loadout-test-scroll')),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      await tester.tap(equip.hitTestable());
      await tester.pumpAndSettle();
      expect(run.totalWeekPlayed, 3);
      expect(run.equippedItemIds, [replacement]);
      expect(tester.takeException(), isNull);
    }, semanticsEnabled: true);
  }
}
