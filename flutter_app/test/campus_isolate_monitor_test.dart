import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_isolate_monitor_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('isolate monitor starts collapsed and shows live 4-isolate stats',
      (tester) async {
    final controller = GameController()
      ..foreground = true
      ..clockRunning = true
      ..schedulerCalls = 5
      ..schedulerMs = 4.2
      ..storageCalls = 6
      ..storageMs = 2.7
      ..irqCalls = 12;
    addTearDown(controller.dispose);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: CampusIsolateMonitorCard(controller: controller),
        ),
      ),
    ));

    expect(find.text('实时线程监视器'), findsOneWidget);
    expect(find.text('4/4 Isolates'), findsOneWidget);
    expect(find.byKey(const ValueKey('isolate-row-main')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('campus-isolate-monitor-toggle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('isolate-row-main')), findsOneWidget);
    expect(find.byKey(const ValueKey('isolate-row-scheduler')), findsOneWidget);
    expect(find.byKey(const ValueKey('isolate-row-storage')), findsOneWidget);
    expect(find.byKey(const ValueKey('isolate-row-clock')), findsOneWidget);
    expect(find.text('前台'), findsOneWidget);
    expect(find.text('5 次 · 4.2 ms'), findsOneWidget);
    expect(find.text('6 次 · 2.7 ms'), findsOneWidget);
    expect(find.text('12 次心跳'), findsOneWidget);

    controller.irqCalls = 13;
    controller.clock.value = controller.clock.value + 1000;
    await tester.pump();
    expect(find.text('13 次心跳'), findsOneWidget);
  });
}
