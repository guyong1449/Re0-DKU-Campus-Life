import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_icon.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_task_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('task board fits 360dp, refreshes three slots and unlocks common',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final run = CampusRun.fresh(101)
      ..money = 100
      ..consumables = {'iced_americano': 1};
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final lockedId = run.lockedTaskCard!.id;
    final originalIds = run.taskBoard.map((card) => card.id).toSet();

    await tester.pumpWidget(_app(
      CampusTaskBoard(
        run: run,
        onTask: (_) {},
        onRefresh: () async => CampusTaskBoardEngine.refreshBoard(
          run,
          rng: const _FixedRandom(intValue: 1),
        ),
        onUnlock: (itemId) async =>
            CampusTaskBoardEngine.unlockLockedTask(run, itemId),
      ),
    ));
    await tester.pump();

    expect(find.byKey(const ValueKey('campus-task-board')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-inspiration-rate')), findsOneWidget);
    expect(_normalTaskCards(), findsNWidgets(3));
    final board = find.byKey(const ValueKey('campus-task-board'));
    final refresh = find.byKey(const ValueKey('campus-task-refresh'));
    expect(CampusTaskBoardEngine.refreshPrice(run), 0);
    expect(tester.widget<OutlinedButton>(refresh).onPressed, isNotNull);
    expect(
        find.descendant(of: refresh, matching: find.byIcon(Icons.sync_rounded)),
        findsOneWidget);

    expect(tester.getTopRight(refresh).dx,
        closeTo(tester.getTopRight(board).dx, .01));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('campus-task-spark-help')));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.textContaining('12%')),
        findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.textContaining('6 ')),
        findsOneWidget);
    await tester
        .tap(find.descendant(of: dialog, matching: find.byType(TextButton)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('campus-task-refresh')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(run.taskBoard, hasLength(3));
    expect(run.taskBoard.map((card) => card.id).toSet(), isNot(originalIds));
    expect(run.lockedTaskCard?.id, lockedId);
    expect(run.money, 100);

    await tester.ensureVisible(
      find.byKey(ValueKey('campus-locked-task-action-$lockedId')),
    );
    await tester.tap(
      find.byKey(ValueKey('campus-locked-task-action-$lockedId')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(run.lockedTaskCard?.unlocked, isTrue);
    expect(run.consumables['iced_americano'], isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rare locked task shows star rarity and unlocks by holding gear',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final run = CampusRun.fresh(103, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..ownedItemIds = ['local_open_model'];
    CampusTaskBoardEngine.ensureBoard(
      run,
      rng: const _FixedRandom(doubleValue: 0),
    );
    expect(run.lockedTaskCard?.rarity, CampusItemRarity.rare);
    final lockedId = run.lockedTaskCard!.id;

    await tester.pumpWidget(_app(
      CampusTaskBoard(
        run: run,
        onTask: (_) {},
        onRefresh: () async => true,
        onUnlock: (itemId) async =>
            CampusTaskBoardEngine.unlockLockedTask(run, itemId),
      ),
    ));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(ValueKey('campus-locked-task-action-$lockedId')),
    );
    final lockedCard = find.byKey(ValueKey('campus-locked-task-$lockedId'));
    final badge = find.descendant(
        of: lockedCard, matching: find.byType(CampusItemRarityBadge));
    expect(tester.widget<CampusItemRarityBadge>(badge).rarity,
        CampusItemRarity.rare);
    expect(
        find.descendant(
            of: lockedCard, matching: find.byIcon(Icons.auto_awesome_rounded)),
        findsWidgets);

    await tester.tap(
      find.byKey(ValueKey('campus-locked-task-action-$lockedId')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(run.lockedTaskCard?.unlocked, isTrue);
    expect(run.ownedItemIds, contains('local_open_model'));
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('zh'),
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
