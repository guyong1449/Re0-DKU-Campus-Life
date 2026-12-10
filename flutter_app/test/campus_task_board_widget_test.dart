import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_icon.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_task_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'task board fits 360dp, refreshes active slots and unlocks common',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final run = CampusRun.fresh(101)
      ..totalWeekPlayed = 2
      ..money = 100
      ..consumables = {'iced_americano': 1};
    CampusTaskBoardEngine.ensureBoard(run, rng: const _FixedRandom());
    final lockedId = run.lockedTaskCard!.id;
    final originalIds = run.taskBoard.map((card) => card.id).toSet();
    final startedCards = <int>[];

    await tester.pumpWidget(_app(
      CampusTaskBoard(
        run: run,
        onTask: (card) => startedCards.add(card.id),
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

    expect(tester.getTopRight(refresh).dx,
        closeTo(tester.getTopRight(board).dx, .01));
    expect(tester.takeException(), isNull);

    final firstId = run.taskBoard.first.id;
    final task = find.byKey(ValueKey('campus-task-card-$firstId'));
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

    await tester.tap(find.byKey(const ValueKey('campus-task-refresh')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(run.taskBoard, hasLength(originalIds.length));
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
    await tester.tap(
      find.byKey(ValueKey('campus-locked-task-action-$lockedId')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(run.lockedTaskCard?.unlocked, isTrue);
    expect(run.consumables['iced_americano'], isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'rare locked task shows one item icon and unlocks by holding gear',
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
    final itemIcon = find.descendant(
        of: lockedCard, matching: find.byType(CampusProductIcon));
    expect(itemIcon, findsOneWidget);
    expect(
        tester.widget<CampusProductIcon>(itemIcon).item.id, 'local_open_model');
    expect(
        find.descendant(
            of: lockedCard, matching: find.byType(CampusItemRarityBadge)),
        findsNothing);

    await tester.tap(
      find.byKey(ValueKey('campus-locked-task-action-$lockedId')),
    );
    await tester.pump();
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
