import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_page.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_inventory_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_icon.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: Scaffold(body: child),
      ),
    );

void main() {
  test('shop products use distinct item icons and real effect labels', () {
    expect(
      CampusItemArt.product('ai_membership'),
      isNot(CampusItemArt.product('ai_coding_assistant')),
    );
    expect(
      CampusItemArt.product('noise_cancelling_headphones'),
      isNot(CampusItemArt.product('niche_fragrance')),
    );
    expect(
      CampusItemArt.productColor('ai_membership'),
      isNot(CampusItemArt.productColor('niche_fragrance')),
    );
  });

  testWidgets('shop cards fit 360dp with 1.3x text and expand their effects',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(43)
      ..money = 1000
      ..weeklyShopOfferIds = [
        'latex_notion_library',
        'portable_high_refresh_monitor',
        'dayuwan_takoyaki',
      ];

    await tester.pumpWidget(_app(CampusMiniShopSheet(run: run)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CampusItemIcon), findsNWidgets(3));

    final card = find.byKey(const ValueKey('shop-item-latex_notion_library'));
    final details = find.byKey(
      const ValueKey('shop-item-detail-latex_notion_library'),
    );
    expect(details, findsNothing);
    await tester.tap(card.hitTestable());
    await tester.pumpAndSettle();
    expect(details, findsOneWidget);
    expect(
      find.descendant(
        of: details,
        matching: find.byKey(
          const ValueKey('shop-item-detailed-bonuses-latex_notion_library'),
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('owned-item grid equips, slots unequip, and full loadout hints',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(44)
      ..ownedItemIds = [
        'ai_membership',
        'ai_coding_assistant',
        'literature_manager',
        'noise_cancelling_headphones',
      ];
    for (final id in run.ownedItemIds.take(3)) {
      expect(CampusShopEngine.equip(run, id), isTrue);
    }

    await tester.pumpWidget(_app(CampusInventorySheet(run: run)));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNothing);
    final list = find.descendant(
      of: find.byKey(const ValueKey('inventory-item-grid')),
      matching: find.byType(Scrollable),
    );
    final expand = find.byKey(
      const ValueKey('owned-expand-noise_cancelling_headphones'),
    );
    await tester.scrollUntilVisible(expand, 80, scrollable: list);
    await Scrollable.ensureVisible(tester.element(expand), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(expand.hitTestable());
    await tester.pumpAndSettle();
    final equip =
        find.byKey(const ValueKey('equip-noise_cancelling_headphones'));
    await Scrollable.ensureVisible(tester.element(equip), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(equip.hitTestable());
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(run.equippedItemIds, hasLength(3));
    expect(run.equippedItemIds, isNot(contains('noise_cancelling_headphones')));

    final firstSlot = find.byKey(const ValueKey('inventory-slot-0'));
    await tester.ensureVisible(firstSlot);
    await tester.pump();
    await tester.tap(firstSlot);
    await tester.pump();
    expect(run.equippedItemIds, hasLength(2));
    expect(run.equippedItemIds, isNot(contains('ai_membership')));
  });

  testWidgets(
      'achievement cards show attained tiers and reward details at 360dp',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AchievementState(
      progressValues: const {'deadline_master': 3},
      unlockedLevels: const {'deadline_master': 1},
    );
    await tester.pumpWidget(_app(CampusAchievementPage(state: state)));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('achievement-deadline_master'));
    final level =
        find.byKey(const ValueKey('achievement-level-deadline_master'));
    expect(tester.widget<Text>(level).data, 'Lv.1/5');
    expect(
        find.descendant(
            of: card, matching: find.byType(LinearProgressIndicator)),
        findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('3 / 5')),
        findsOneWidget);
    expect(
        find.byKey(const ValueKey('achievement-tier-total')), findsOneWidget);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    final details =
        find.byKey(const ValueKey('achievement-detail-deadline_master'));
    expect(
      find.descendant(of: details, matching: find.byIcon(Icons.check_circle)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: details, matching: find.byIcon(Icons.lock_outline)),
      findsNWidgets(4),
    );
    expect(tester.takeException(), isNull);
  });
}
