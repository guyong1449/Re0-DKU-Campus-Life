import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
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
      CampusItem.product('ai_membership'),
      isNot(CampusItem.product('ai_coding_assistant')),
    );
    expect(
      CampusItem.product('noise_cancelling_headphones'),
      isNot(CampusItem.product('niche_fragrance')),
    );
    expect(
      CampusItem.productColor('ai_membership'),
      isNot(CampusItem.productColor('niche_fragrance')),
    );
  });

  testWidgets('shop cards fit 360dp with 1.3x text and expand flavor text',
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
    expect(find.text('Available this week.'), findsNothing);
    expect(find.text('本周 1 件消耗品 + 2 件佩戴品'), findsNothing);
    expect(find.byType(CampusItemIcon), findsNWidgets(3));

    await tester.tap(
      find.byKey(const ValueKey('shop-item-latex_notion_library')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(campusItemsById['latex_notion_library']!.flavorTextZh),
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
    expect(find.text('Equip it in an open slot.'), findsNothing);

    final fourth = find.byKey(
      const ValueKey('inventory-item-noise_cancelling_headphones'),
    );
    await tester.ensureVisible(fourth);
    await tester.tap(fourth);
    await tester.pump();
    expect(find.text('先点上方槽位卸下一件'), findsOneWidget);
    expect(run.equippedItemIds, hasLength(3));

    await tester.tap(find.byKey(const ValueKey('inventory-slot-0')));
    await tester.pump();
    expect(run.equippedItemIds, hasLength(2));
    expect(run.equippedItemIds, isNot(contains('ai_membership')));
  });

  testWidgets('achievement badges stay three-column and reveal one condition',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AchievementState(
      progressValues: const {'deadline_master': 3},
      unlockedLevels: const {'deadline_master': 1},
    );
    await tester.pumpWidget(_app(CampusAchievementPage(state: state)));
    await tester.pumpAndSettle();

    final grid = tester.widget<GridView>(
      find.byKey(const ValueKey('achievement-badge-grid')),
    );
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 3);
    final prideIcon = tester.widget<Icon>(find
        .descendant(
          of: find.byKey(const ValueKey('achievement-if_badge_pride')),
          matching: find.byType(Icon),
        )
        .first);
    final greedIcon = tester.widget<Icon>(find
        .descendant(
          of: find.byKey(const ValueKey('achievement-if_badge_greed')),
          matching: find.byType(Icon),
        )
        .first);
    expect(prideIcon.icon, isNot(greedIcon.icon));

    await tester.tap(
      find.byKey(const ValueKey('achievement-deadline_master')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('累计完成 5 次极限卡点'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('achievement-detail-deadline_master')),
      findsOneWidget,
    );
  });
}
