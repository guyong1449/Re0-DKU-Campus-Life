import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      locale: const Locale('zh'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: child,
    );

void main() {
  testWidgets('first shop purchase immediately shows achievement unlocks',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final item = campusItemsById['ai_membership']!;
    final run = CampusRun.fresh(731)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..weeklyShopOfferIds = [item.id];

    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      onShopAction: (action, id) async => switch (action) {
        'roguelikePurchase' => CampusShopEngine.purchase(run, id),
        _ => false,
      },
    )));
    await tester.tap(
      find.byType(NavigationDestination).at(CampusTab.shop.index),
    );
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();

    final strip = find.byKey(const ValueKey('achievement-unlock-strip'));
    expect(tester.widget<Semantics>(strip).properties.liveRegion, isTrue);
    expect(
      find.descendant(
        of: strip,
        matching: find.byIcon(Icons.shopping_bag_rounded),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
          of: strip, matching: find.byIcon(Icons.checkroom_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: strip, matching: find.textContaining('第一件装备 Lv.1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: strip, matching: find.textContaining('勤工俭学 Lv.1')),
      findsOneWidget,
    );
    expect(run.ownedItemIds, contains(item.id));
    expect(run.equippedItemIds, contains(item.id));
    expect(tester.takeException(), isNull);
  });
}
