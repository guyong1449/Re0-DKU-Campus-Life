import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_spark_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_task_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'task board fits 360dp, arms and starts normal tasks, and refreshes active slots',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final run = CampusRun.fresh(101)
      ..totalWeekPlayed = 2
      ..money = 100;
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    expect(run.lockedTaskCard, isNull);
    expect(CampusTaskBoardEngine.canShowLockedTask(run), isFalse);
    final originalIds = run.taskBoard.map((card) => card.id).toSet();
    final startedCards = <int>[];

    await tester.pumpWidget(StatefulBuilder(
      builder: (context, setState) => _app(
        CampusTaskBoard(
          run: run,
          costLabelForAction: (_) => 'BOLT:-12',
          onTask: (card) => startedCards.add(card.id),
          onRefresh: () async {
            final refreshed = CampusTaskBoardEngine.refreshBoard(
              run,
              rng: const _FixedRandom(intValue: 1),
            );
            setState(() {});
            return refreshed;
          },
          onUnlock: (_) async => false,
        ),
      ),
    ));
    await tester.pump();

    expect(find.byKey(const ValueKey('campus-task-board')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-flow-combo-badge')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-inspiration-rate')), findsNothing);
    expect(find.byKey(const ValueKey('campus-task-spark-help')), findsNothing);
    expect(_normalTaskCards(), findsNWidgets(run.taskBoard.length));
    final board = find.byKey(const ValueKey('campus-task-board'));
    final refresh = find.byKey(const ValueKey('campus-task-refresh'));
    expect(CampusTaskBoardEngine.refreshPrice(run), 0);
    expect(tester.widget<OutlinedButton>(refresh).onPressed, isNotNull);
    expect(
        find.descendant(of: refresh, matching: find.byIcon(Icons.sync_rounded)),
        findsOneWidget);
    expect(find.descendant(of: refresh, matching: find.text('免费')),
        findsOneWidget);

    expect(tester.getTopRight(refresh).dx,
        closeTo(tester.getTopRight(board).dx, .01));
    expect(tester.takeException(), isNull);

    final firstId = run.taskBoard.first.id;
    final task = find.byKey(ValueKey('campus-task-card-$firstId'));
    expect(find.byKey(ValueKey('campus-task-cost-$firstId')), findsOneWidget);
    await tester.tapAt(tester.getTopLeft(task) + const Offset(48, 18));
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 160)));
    await tester.tapAt(tester.getTopLeft(task) + const Offset(48, 18));
    await tester.pump();
    expect(startedCards, isEmpty);
    await tester
        .tap(find.descendant(of: task, matching: find.byType(FilledButton)));
    await tester.pump();
    expect(startedCards, [firstId]);
    expect(tester.takeException(), isNull);

    await tester.tap(refresh);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(run.taskBoard, hasLength(originalIds.length));
    expect(run.taskBoard.map((card) => card.id).toSet(), isNot(originalIds));
    expect(run.lockedTaskCard, isNull);
    expect(run.money, 100);
    expect(
      CampusTaskBoardEngine.refreshPrice(run),
      CampusTaskBoardEngine.paidRefreshCost,
    );
    expect(
      find.descendant(
        of: refresh,
        matching: find.text('¥${CampusTaskBoardEngine.paidRefreshCost}'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'task board shows gear spark refund badge at 360dp and disables unaffordable paid refresh',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sparkGear = campusItemsById.values.firstWhere(
      (item) =>
          !item.isConsumable &&
          ((item.statModifiers['sparkMoneyBonus'] ?? 0) > 0 ||
              (item.statModifiers['sparkEnergyRecovery'] ?? 0) > 0),
    );
    final run = CampusRun.fresh(103, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..flowCombo = 2
      ..money = 0
      ..ownedItemIds = [sparkGear.id]
      ..equippedItemIds = [sparkGear.id];
    CampusTaskBoardEngine.ensureBoard(
      run,
      rng: const _FixedRandom(doubleValue: 0),
    );
    run
      ..taskBoardRefreshWeek = run.totalWeekPlayed
      ..taskBoardRefreshCount = 1;

    final pipeline = ItemModifierPipeline.forRun(run);
    final expectedEnergy =
        CampusSparkEngine.sparkEnergyRecoveryForRun(run, pipeline: pipeline);
    final expectedMoney = pipeline.sparkMoneyBonus;
    expect(expectedEnergy > 0 || expectedMoney > 0, isTrue);

    await tester.pumpWidget(_app(
      CampusTaskBoard(
        run: run,
        onTask: (_) {},
        onRefresh: () async => true,
        onUnlock: (_) async => false,
      ),
    ));
    await tester.pump();

    final badge = find.byKey(const ValueKey('campus-spark-refund-badge'));
    expect(badge, findsOneWidget);
    expect(
      find.descendant(
        of: badge,
        matching: find.byIcon(CampusStatMark.spark.icon),
      ),
      findsOneWidget,
    );
    if (expectedEnergy > 0) {
      expect(
        find.descendant(
          of: badge,
          matching: find.byIcon(CampusStatMark.energy.icon),
        ),
        findsOneWidget,
      );
    }
    if (expectedMoney > 0) {
      expect(
        find.descendant(
          of: badge,
          matching: find.byIcon(CampusStatMark.money.icon),
        ),
        findsOneWidget,
      );
    }

    final refresh = find.byKey(const ValueKey('campus-task-refresh'));
    expect(tester.widget<OutlinedButton>(refresh).onPressed, isNull);
    expect(_normalTaskCards(), findsNWidgets(run.taskBoard.length));
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ),
      ),
    );

Finder _normalTaskCards() => find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> &&
          key.value.startsWith('campus-task-card-');
    });

class _FixedRandom implements Random {
  const _FixedRandom({this.doubleValue = .99, this.intValue = 0});

  final double doubleValue;
  final int intValue;

  @override
  bool nextBool() => doubleValue >= .5;

  @override
  double nextDouble() => doubleValue;

  @override
  int nextInt(int max) => intValue % max;
}
