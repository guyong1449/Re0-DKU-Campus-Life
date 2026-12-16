import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_save_slots_card.dart';
import 'package:dku_amcs_os_simulator/ui/campus_home_page.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _HomeController extends GameController {
  void stopClock() {
    clockRunning = false;
    notifyListeners();
  }

  @override
  Future<bool> dispatch(GameAction action, [Json args = const {}]) async {
    expect(args['action'], 'selectSlot');
    save!.activeCampusSlot = args['slotId'] as String;
    notifyListeners();
    return true;
  }
}

Finder _id(String key) => find.byKey(ValueKey(key));

void main() {
  for (final language in ['en', 'zh']) {
    testWidgets('Home controls, runtime metrics and empty slots in $language',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = _HomeController()
        ..save = GameSave()
        ..storageCalls = 1234
        ..storageMs = 123.4
        ..clockRunning = true;
      final savedRun = CampusRun.fresh(123);
      controller.save!.campusSlots['slot_2'] = savedRun;
      addTearDown(controller.dispose);
      var switched = false;
      await tester.pumpWidget(MaterialApp(
        theme: appTheme,
        locale: Locale(language),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: MediaQuery(
          data: const MediaQueryData(
              size: Size(360, 640), textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            bottomNavigationBar: const SizedBox(height: 80),
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, __) => CampusHome(
                controller: controller,
                onPlay: (_) => fail('Selecting a slot must not launch a run'),
                onToggleLanguage: () => switched = true,
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(_id('campus-language-toggle'));
      expect(switched, isTrue);
      final toggle = _id('campus-isolate-monitor-toggle');
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final row in ['main', 'scheduler', 'storage', 'clock']) {
        final bounds = tester.getRect(_id('isolate-row-$row'));
        expect(bounds.top, greaterThanOrEqualTo(0));
        expect(bounds.bottom, lessThanOrEqualTo(560));
      }
      expect(find.textContaining('123.4 ms'), findsOneWidget);
      expect(find.textContaining('0.0 ms'), findsNothing);
      final pulse = _id('campus-clock-pulse');
      controller.handleClockTick(controller.clock.value + 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(tester.widget<ScaleTransition>(pulse).scale.value, greaterThan(1));
      expect(find.textContaining(language == 'zh' ? '心跳 1 次' : 'Ticks 1'),
          findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.widget<ScaleTransition>(pulse).scale.value, 1);
      controller.stopClock();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.pause_circle_outline), findsOneWidget);
      expect(find.textContaining('4/4'), findsNothing);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(_id('isolate-row-clock'), findsNothing);
      final slot = _id('campus-save-slot-slot_3');
      await tester.ensureVisible(slot);
      await tester.pumpAndSettle();
      for (final restart in [true, false]) {
        final slots = tester
            .widget<CampusSaveSlotsCard>(find.byType(CampusSaveSlotsCard));
        (restart ? slots.onRestartSlot : slots.onDeleteSlot)('slot_2');
        await tester.pumpAndSettle();
        final dialog = find.byType(AlertDialog);
        expect(dialog, findsOneWidget);
        final cancel =
            find.descendant(of: dialog, matching: find.byType(TextButton));
        expect(
            find.descendant(
                of: cancel,
                matching: find.text(language == 'zh' ? '取消' : 'Cancel')),
            findsOneWidget);
        await tester.tap(cancel);
        await tester.pumpAndSettle();
        expect(dialog, findsNothing);
        expect(controller.save!.campusSlots['slot_2'], same(savedRun));
      }
      await tester.tap(slot);
      await tester.pumpAndSettle();
      expect(controller.save!.activeCampusSlot, 'slot_3');
      expect(_id('campus-home-primary').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
