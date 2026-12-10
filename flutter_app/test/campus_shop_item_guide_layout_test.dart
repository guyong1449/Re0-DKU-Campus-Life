import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_bonuses.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
