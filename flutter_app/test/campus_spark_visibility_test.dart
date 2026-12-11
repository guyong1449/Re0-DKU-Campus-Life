import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_spark_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_hud.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_nav_fx.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_outcome_settlement.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_settlement_view_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapNarrowApp({
  required Locale locale,
  required Widget child,
}) {
  return MaterialApp(
    theme: appTheme,
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('zh')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.3),
      ),
      child: inner!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets(
      'HUD Spark capsule shows pity progress when missStreak > 0 and pulses on hard pity at 360x780 @ 1.3x',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..counters.sparkMissStreak = 2;

    await tester.pumpWidget(_wrapNarrowApp(
      locale: const Locale('zh'),
      child: CampusDashboardHud(
        run: run,
        timeLabel: 'W2 · Mon',
        onHome: () {},
        showWeekDetails: true,
        onSparkTap: () {},
      ),
    ));
    await tester.pump();

    final sparkTile = find.byKey(const ValueKey('campus-spark-stat'));
    expect(sparkTile, findsOneWidget);
    expect(
      find.descendant(
        of: sparkTile,
        matching: find.byKey(const ValueKey('campus-stat-sub-badge')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sparkTile,
        matching: find.text(
          '保底 2/${CampusSparkAndTaskBalance.sparkHardPityStreak}',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sparkTile,
        matching: find.byKey(const ValueKey('campus-stat-highlight-pulse')),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    // Reach hard pity -> highlightPulse activates, subBadge clears, and English locale fits without overflow.
    run.counters.sparkMissStreak =
        CampusSparkAndTaskBalance.sparkHardPityStreak;
    await tester.pumpWidget(_wrapNarrowApp(
      locale: const Locale('en'),
      child: CampusDashboardHud(
        run: run,
        timeLabel: 'W2 · Mon',
        onHome: () {},
        showWeekDetails: true,
        onSparkTap: () {},
      ),
    ));
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      find.descendant(
        of: sparkTile,
        matching: find.byKey(const ValueKey('campus-stat-highlight-pulse')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sparkTile,
        matching: find.byKey(const ValueKey('campus-stat-sub-badge')),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'HUD Combo capsule activates CampusSyncGlowPulse when next task triggers milestone payout',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = CampusRun.fresh(7, campaignWeeks: 24)..flowCombo = 1;

    await tester.pumpWidget(_wrapNarrowApp(
      locale: const Locale('zh'),
      child: CampusDashboardHud(
        run: run,
        timeLabel: 'W3 · Tue',
        onHome: () {},
        showWeekDetails: true,
        onSparkTap: () {},
      ),
    ));
    await tester.pump();

    final hitBadge = find.byKey(const ValueKey('campus-hud-spark-combo'));
    expect(hitBadge, findsOneWidget);
    expect(
      find.descendant(
        of: hitBadge,
        matching: find.byKey(const ValueKey('campus-hit-cashout-pulse')),
      ),
      findsNothing,
    );

    // 1 step before first milestone (combo == 2 -> next is 3/6)
    run.flowCombo = CampusSparkAndTaskBalance.flowComboMilestoneFirst - 1;
    await tester.pumpWidget(_wrapNarrowApp(
      locale: const Locale('zh'),
      child: CampusDashboardHud(
        run: run,
        timeLabel: 'W3 · Tue',
        onHome: () {},
        showWeekDetails: true,
        onSparkTap: () {},
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));

    final firstPulseFinder = find.descendant(
      of: hitBadge,
      matching: find.byKey(const ValueKey('campus-hit-cashout-pulse')),
    );
    expect(firstPulseFinder, findsOneWidget);
    final firstPulse = tester.widget<CampusSyncGlowPulse>(firstPulseFinder);
    expect(firstPulse.active, isTrue);
    expect(firstPulse.color, flameComboAccent);
    expect(tester.takeException(), isNull);

    // 1 step before second milestone (combo == 5 -> next is 6/6)
    run.flowCombo = CampusSparkAndTaskBalance.flowComboMilestoneSecond - 1;
    await tester.pumpWidget(_wrapNarrowApp(
      locale: const Locale('en'),
      child: CampusDashboardHud(
        run: run,
        timeLabel: 'W3 · Tue',
        onHome: () {},
        showWeekDetails: true,
        onSparkTap: () {},
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));

    expect(firstPulseFinder, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Settlement renders Spark xMultiplier badge and opens breakdown dialog on tap without overflow at 360x780 @ 1.3x',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = CampusRun.fresh(99, campaignWeeks: 24)..flowCombo = 3;
    final breakdown = CampusSparkEngine.sparkBreakdown(run, 0.35);
    final multLabel =
        CampusSparkEngine.sparkMultiplierLabel(breakdown.totalMultiplier);

    await tester.pumpWidget(_wrapNarrowApp(
      locale: const Locale('zh'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: CampusDialogueOutcomeSettlement(
          contact: null,
          run: run,
          settlement: CampusDialogueSettlement(
            statChanges: const {'academic': 4, 'energy': -10},
            spark: multLabel,
            sparkBreakdown: breakdown,
            sparkGains: const {'academic': (2, 4)},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final sparkBadge = find.byKey(const ValueKey('campus-inspired-result'));
    expect(sparkBadge, findsOneWidget);
    expect(
      find.descendant(
        of: sparkBadge,
        matching: find.text('${CampusTerms.spark} ×$multLabel'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('${CampusTerms.spark} ×$multLabel'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('campus-spark-breakdown-dialog')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('campus-spark-breakdown-total')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
