import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_week_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_rewards_toast.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only explicit taps dismiss future low energy notices',
      (tester) async {
    final notices = CampusWeekNotices();
    addTearDown(notices.dispose);
    var count = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ValueListenableBuilder(
      valueListenable: notices,
      builder: (_, value, child) => value ?? const SizedBox(),
    ))));
    void show() {
      notices.lowEnergyReminder(tester.element(find.byType(Scaffold)),
          onDismiss: () => count++, speaker: 'A', line: 'B');
    }

    show();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(count, 0);
    expect(notices.value, isNull);
    show();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const ValueKey('campus-low-energy-chatter')));
    await tester.pump();
    expect(count, 1);
    expect(notices.value, isNull);
  });

  for (final lang in ['zh', 'en']) {
    testWidgets('dismissal persists and rest previews week settlement in $lang',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = InMemorySaveRepository();
      final controller = GameController(repository: repo);
      addTearDown(controller.dispose);
      final run = CampusRun(306, demo: true, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..weekInSession = 3
        ..energy = 25
        ..enrolledCourseIds = ['CS101'];
      run.counters.actionSlot = 2;
      controller.save = GameSave()..campus = run;
      Future<void> open(CampusRun current) => tester.pumpWidget(MaterialApp(
            locale: Locale(lang),
            supportedLocales: [Locale(lang)],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: 1.3,
              maxScaleFactor: 1.3,
              child: child!,
            ),
            home: CampusRoguelikeDashboard(
              key: ObjectKey(current),
              run: current,
              appearance: const CampusAppearance(),
              onHome: () {},
              onSaveHintPreference: controller.saveHintPreference,
              onDiscoverScene: (_, __, ___, ____, _____) async => true,
              onSettleAction: (_, __, ___, ____) async =>
                  emptyCampusActionMetrics,
              onWeekendShopPromptSeen: (_) async => true,
            ),
          ));
      Future<void> tap(String key) async {
        final item = find.byKey(ValueKey(key));
        await Scrollable.ensureVisible(tester.element(item), alignment: .5);
        await tester.pump();
        await tester.tap(item);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
      }

      await open(run);
      await tap('activity-low-energy-dismiss');
      final loaded = (await repo.load()).campus!..totalWeekPlayed = 4;
      loaded.counters.actionSlot = lang == 'zh' ? 1 : 6;
      await open(loaded);
      expect(find.byKey(const ValueKey('activity-low-energy-dismiss')),
          findsNothing);
      await tap('activity-area-tab-rest');
      final preview = tester
          .widget<Text>(find.byKey(const ValueKey('rest-energy-preview')));
      final expected = CampusWeekSettlement.restEnergyPreview(loaded);
      expect(preview.data, contains('$expected'));
      expect(preview.data, contains('+${expected - loaded.energy}'));
    });
  }
}
