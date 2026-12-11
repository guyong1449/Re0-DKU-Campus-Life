import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_bonuses.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('purchase waits for explicit confirmation without a time limit',
      (tester) async {
    const itemId = 'energy_drink';
    final price = campusItemsById[itemId]!.price;
    final run = CampusRun.fresh(42)
      ..money = price
      ..weeklyShopOfferIds = [itemId];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CampusMiniShopSheet(run: run, embedded: true)),
    ));
    final buy = find.byKey(const ValueKey('buy-energy_drink'));
    final confirm = find.byKey(const ValueKey('campus-shop-confirm-purchase'));
    await tester.tap(buy);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(run.money, price);
    expect(run.consumables[itemId], isNull);

    await tester.tap(buy);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(confirm, findsOneWidget);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(run.money, 0);
    expect(run.consumables[itemId], 1);
    expect(tester.widget<FilledButton>(buy).onPressed, isNull);
  });

  for (final locale in [const Locale('zh'), const Locale('en')]) {
    testWidgets(
      'item guide dialog renders cleanly at 360dp and 1.3x text scale (${locale.languageCode})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final run = CampusRun.fresh(42);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              locale: locale,
              supportedLocales: const [Locale('en'), Locale('zh')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: Scaffold(
                body: CampusMiniShopSheet(run: run, embedded: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('mini-shop-guide-button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('mini-shop-guide-dialog')),
            findsOneWidget);
        expect(find.byType(CampusSynergyEffects),
            findsNWidgets(CampusItemSynergy.catalog.length));
        expect(find.text(CampusTerms.gotIt), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(CampusTerms.gotIt));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('mini-shop-guide-dialog')),
            findsNothing);
      },
    );
  }
}
