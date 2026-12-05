import 'dart:async';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_session.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/main.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/campus_session_page.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _SessionController extends GameController {
  _SessionController(this.engine) {
    save = GameSave();
  }

  final GameEngine engine;
  Completer<void>? pendingWrite;
  int confirmations = 0;

  @override
  Future<bool> dispatch(GameAction action, [Json args = const {}]) async {
    if (busy) return false;
    busy = true;
    notifyListeners();
    try {
      if (action == GameAction.campusSession && args['action'] == 'confirm') {
        confirmations++;
      }
      final next =
          engine.apply(GameSave.fromJson(save!.toJson()), action, args);
      if (pendingWrite case final pending?) await pending.future;
      save = GameSave.fromJson(next.toJson());
      return true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

void main() {
  final catalog = GameCatalog(
    File('assets/curriculum.json').readAsStringSync(),
    File('assets/events.json').readAsStringSync(),
  );
  final engine = GameEngine(catalog, 1729);
  final primary = find.byKey(const ValueKey('session-primary'));

  void narrow(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget app(String language, Widget home) => MaterialApp(
        theme: appTheme,
        locale: Locale(language),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: home,
      );

  Widget home(_SessionController controller) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Scaffold(
          body: CampusHome(
            controller: controller,
            onPlay: (_) {},
            onSession: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => CampusSessionPage(controller)),
            ),
          ),
        ),
      );

  Future<void> tap(WidgetTester tester, Finder target) async {
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(target, 120,
          scrollable: find.byType(Scrollable).last);
    }
    if (target.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
    }
    await tester.tap(target.hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('app entry commits week one to disk and reopens its recap',
      (tester) async {
    narrow(tester);
    const storage = MethodChannel('edu.dku.cs306/storage');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final directory = Directory.systemTemp.createTempSync('campus-app-test-');
    addTearDown(() => directory.deleteSync(recursive: true));
    messenger.setMockMethodCallHandler(storage, (call) {
      expect(call.method, 'filesDirectory');
      return Future.value(directory.path);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(storage, null));
    final appEntry = find.byKey(const ValueKey('campus-home-primary'));

    Future<void> waitFor(Finder finder) async {
      final timer = Stopwatch()..start();
      while (finder.evaluate().isEmpty && timer.elapsed.inSeconds < 8) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(finder, findsOneWidget);
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() async {
      await tester.pumpWidget(const DkuAmcsApp());
      await waitFor(appEntry);
      await tap(tester, appEntry);
      await tester.tap(find.text('Start'));
      await waitFor(find.byKey(const ValueKey('session-start-coursework')));
      await tap(tester, find.byKey(const ValueKey('session-start-coursework')));
      await tester.tap(primary);
      await waitFor(find.text('Week 1 / 7'));
      await tap(tester, find.byKey(const ValueKey('session-add-study')));
      await tap(tester, find.byKey(const ValueKey('session-add-rest')));
      await tap(tester, find.byKey(const ValueKey('session-dining')));
      await tap(
          tester, find.byKey(const ValueKey('session-dish-dining:noodles')));
      await tester.tap(primary);
      await waitFor(find.text('What changed'));

      final loaded =
          await StorageWorker.load('${directory.path}/amcs-save.json');
      expect(loaded.campusSession!.week, 1);
      expect(loaded.campusSession!.phase, SessionPhase.review);
      expect(loaded.campusSession!.preparation, 4);
      expect(loaded.campusSession!.lastResult!.mealId, 'dining:noodles');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const DkuAmcsApp());
      await waitFor(appEntry);
      await tap(tester, appEntry);
      expect(find.text('Week 1 / 7 recap'), findsOneWidget);
      expect(find.text('Finals prep +4'), findsOneWidget);
      expect(find.text('Recovery at the dining hall · Noodle soup'),
          findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  for (final language in ['en', 'zh']) {
    testWidgets('seven weeks, reading days and finals at 360 dp ($language)',
        (tester) async {
      narrow(tester);
      final controller = _SessionController(engine);
      addTearDown(controller.dispose);
      final open = find.byKey(const ValueKey('campus-home-primary'));
      final study = find.byKey(const ValueKey('session-add-study'));
      final rest = find.byKey(const ValueKey('session-add-rest'));
      final dining = find.byKey(const ValueKey('session-dining'));
      final dish = find.byKey(const ValueKey('session-dish-dining:salad'));
      await tester.pumpWidget(app(language, home(controller)));
      await tap(tester, open);
      await tap(tester, find.text(language == 'zh' ? '开始' : 'Start'));
      await tap(tester, find.byKey(const ValueKey('session-start-coursework')));
      await tap(tester, primary);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
      expect(find.byIcon(Icons.apps_rounded), findsNothing);
      expect(dining, findsNothing);
      expect(tester.widget<FilledButton>(primary).onPressed, isNull);

      await tap(tester, study);
      expect(tester.widget<FilledButton>(primary).onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, open);
      expect(controller.save!.campusSession!.week, 1);
      expect(controller.save!.campusSession!.preparation, 0);
      expect(tester.widget<FilledButton>(primary).onPressed, isNull);

      for (var week = 1; week <= CampusSession.weeks; week++) {
        expect(controller.save!.campusSession!.week, week);
        expect(controller.save!.campusSession!.phase, SessionPhase.planning);
        expect(find.text(language == 'zh' ? '第 $week / 7 周' : 'Week $week / 7'),
            findsOneWidget);
        await tap(tester, study);
        await tap(tester, study);
        await tap(tester, rest);
        if (week == 1) {
          await tap(tester, dining);
          await tap(tester, dish);
          expect(tester.widget<ChoiceChip>(dish).selected, isTrue);
          expect(
              find.text(language == 'zh'
                  ? '剩余 0 / 3 格 · 分配 2–3 格'
                  : '0 of 3 slots left · Use 2–3'),
              findsOneWidget);
          await tap(tester, dining);
          expect(dish, findsNothing);
          await tap(tester, dining);
          expect(tester.widget<ChoiceChip>(dish).selected, isFalse);
          await tap(tester, dish);
          await tap(tester, find.byKey(const ValueKey('session-remove-rest')));
          expect(dish, findsNothing);
          await tap(tester, rest);
        }
        expect(tester.widget<IconButton>(rest).onPressed, isNull);
        expect(tester.getBottomLeft(primary).dy, lessThanOrEqualTo(640));
        if (week == 1) {
          final gate = Completer<void>();
          controller.pendingWrite = gate;
          await tester.tap(primary);
          await tester.tap(primary);
          await tester.pump();
          expect(controller.confirmations, 1);
          expect(controller.save!.campusSession!.phase, SessionPhase.planning);
          gate.complete();
          controller.pendingWrite = null;
          // Render the result without advancing the clock past the tap guard.
          await tester.pump();
          await tester.pump();
          expect(controller.save!.campusSession!.phase, SessionPhase.review);
          expect(tester.widget<FilledButton>(primary).onPressed, isNull);
          await tester.tap(primary);
          expect(controller.save!.campusSession!.week, 1);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tap(tester, open);
          expect(controller.save!.campusSession!.lastResult!.mealId, isNull);
        } else {
          await tap(tester, primary);
        }
        expect(controller.save!.campusSession!.phase, SessionPhase.review);
        expect(controller.save!.campusSession!.week, week);
        expect(find.text(language == 'zh' ? '本周变化' : 'What changed'),
            findsOneWidget);
        await tester.pump(const Duration(milliseconds: 350));
        await tap(tester, primary);
      }
      expect(controller.confirmations, 7);
      expect(controller.save!.campusSession!.phase, SessionPhase.readingDay);
      await tap(tester, find.byKey(const ValueKey('session-reading-revise')));
      await tap(tester, primary);
      expect(controller.save!.campusSession!.phase, SessionPhase.finished);
      expect(find.text(language == 'zh' ? 'Session 结算' : 'Session results'),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'home starts with defaults and keeps appearance optional at 360 dp',
      (tester) async {
    narrow(tester);
    final controller = _SessionController(engine);
    addTearDown(controller.dispose);
    final primaryHome = find.byKey(const ValueKey('campus-home-primary'));
    final input = find.byKey(const ValueKey('campus-student-name'));
    await tester.pumpWidget(app('zh', home(controller)));
    expect(find.text('7 周模式'), findsOneWidget);
    expect(find.text('24 周模式'), findsOneWidget);
    expect(find.text('选择开局目标'), findsNothing);
    expect(find.text('活动图鉴'), findsNothing);
    expect(find.text('捏人换装'), findsNothing);
    await tap(tester, primaryHome);
    expect(tester.widget<TextFormField>(input).initialValue, 'Alex');
    await tap(tester, find.text('开始'));
    expect(controller.save!.studentName, 'Alex');
    expect(controller.save!.appearance.toJson(),
        const CampusAppearance().toJson());

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, primaryHome);
    await tester.enterText(input, '林小满');
    await tap(tester, find.byKey(const ValueKey('campus-start-appearance')));
    final hoodie = find.byKey(const ValueKey('wardrobe-look:m03'));
    await tap(tester, hoodie);
    await tap(tester, find.text('开始校园生活'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('开始'));
    controller.save = GameSave.fromJson(controller.save!.toJson());
    expect(controller.save!.appearance.portraitLook, CampusPortraitLook.m03);
    expect(controller.save!.studentName, '林小满');
    expect(tester.takeException(), isNull);
  });
}
