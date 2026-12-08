import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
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

  test('clock IRQ ticks track active campus play time and stop at finale', () {
    final run = CampusRun.fresh(306);
    final controller = GameController()
      ..save = (GameSave()..campus = run)
      ..foreground = true
      ..playVisible = false;
    addTearDown(controller.dispose);

    // Home screen should not count as active run play time.
    controller.handleClockTick(1000);
    expect(controller.campusPlaySeconds, 0);

    // Active play in foreground increments once per tick.
    controller.playVisible = true;
    controller.handleClockTick(2000);
    controller.handleClockTick(3000);
    expect(controller.campusPlaySeconds, 2);
    expect(run.roguelikeCounters['playSeconds'], 2);

    // Background pauses timing.
    controller.foreground = false;
    controller.handleClockTick(4000);
    expect(controller.campusPlaySeconds, 2);

    // Finale stops timing.
    controller.foreground = true;
    run.phase = CampusPhase.finale;
    controller.handleClockTick(5000);
    expect(controller.campusPlaySeconds, 2);
  });

  testWidgets('career report displays total play duration in finale banner',
      (tester) async {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final run = CampusRun.fresh(306)
      ..studentName = '林知远'
      ..phase = CampusPhase.finale
      ..roguelikeCounters['playSeconds'] = 754;

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: SingleChildScrollView(
          child: CampusCareerReport(run: run, catalog: catalog),
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('career-report-play-duration')),
        findsOneWidget);
    expect(find.text('本局用时 12分34秒'), findsOneWidget);
  });
}
