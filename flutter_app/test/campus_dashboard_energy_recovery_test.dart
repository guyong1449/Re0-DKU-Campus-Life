import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _week = 3;
const _recoveryThreshold = CampusBalanceConfig.mealRecoveryHintThreshold;

CampusRun _run(int energy, {bool openFestival = false}) {
  final run = CampusRun.fresh(71, campaignWeeks: 7)
    ..majorId = 'amcs'
    ..enrolledCourseIds = ['MATH105', 'CS101']
    ..totalWeekPlayed = _week
    ..weekInSession = _week
    ..money = 300
    ..energy = energy
    ..scheduledRandomEventWeek = _week
    ..scheduledRandomEventIds = ['ev_presentation_2am'];
  run.roguelikeCounters['weeklyClassDoneWeek'] = _week;
  if (!openFestival) run.roguelikeCounters['autoFestivalShownWeek'] = _week;
  return run;
}

Widget _dashboard(CampusRun run, Locale locale) => MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
    );

void main() {
  setUp(() {
    final wasMuted = CampusAudio.muted;
    CampusAudio.mutedNotifier.value = true;
    addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
  });

  for (final locale in [const Locale('zh'), const Locale('en')]) {
    testWidgets('rest shows next week’s settled energy before entry in $locale',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final run = _run(6)..counters.actionSlot = 3;
      final scene = campusRegularDialogueScene('rest')!;
      final energyByChoice = {
        for (final choice in scene.choices)
          choice.choiceId: () {
            final prepared =
                CampusActionCoordinator.prepareChoice(CampusActionRequest(
              previousRun: run,
              actionId: 'rest',
              scene: scene,
              choice: choice,
              sceneSource: 'rest',
            ))!;
            performCampusAction(
              prepared.draft,
              'rest',
              settlement: prepared.settlement,
            );
            return prepared.draft.energy;
          }(),
      };
      final cap = CampusActionRules.energyMaxForRun(run);
      final sleep = energyByChoice['rest_sleep:rest']!;
      final other = energyByChoice['rest_plan:rest']!;
      expect(sleep, greaterThan(other));
      expect(run.energy, 6);

      await tester.pumpWidget(_dashboard(run, locale));
      final restTab = find.byKey(const ValueKey('activity-area-tab-rest'));
      await tester.ensureVisible(restTab);
      await tester.tap(restTab);
      await tester.pump();
      final rest = find.byKey(const ValueKey('weekly-action-card-rest'));
      final forecast = find.descendant(
        of: rest,
        matching: find.byKey(const ValueKey('campus-rest-next-week-energy')),
      );
      await tester.ensureVisible(rest);
      final chinese = locale.languageCode == 'zh';
      expect(
          tester.widget<Text>(forecast).data,
          chinese
              ? '下周精力 · 早睡 $sleep · 其他 $other（上限 $cap）'
              : 'Next week’s energy · Early sleep $sleep · Other $other (max $cap)');
      expect(
        find.descendant(
          of: rest,
          matching: find.text(chinese ? '结束本周' : 'Ends this week'),
        ),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('campus-active-event')), findsNothing);

      final restingEarly = _run(6)
        ..counters.actionSlot = CampusBalanceConfig.deepRestMaxActions + 1;
      await tester.pumpWidget(_dashboard(restingEarly, locale));
      expect(tester.widget<Text>(forecast).data,
          chinese ? '下周精力 $cap / $cap' : 'Next week’s energy $cap / $cap');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('rest does not promise another week when the run is ending',
      (tester) async {
    final run = _run(60)
      ..weekInSession = 7
      ..totalWeekPlayed = 7;
    run.roguelikeCounters
      ..['weeklyClassDoneWeek'] = 7
      ..['autoFestivalShownWeek'] = 7;
    await tester.pumpWidget(_dashboard(run, const Locale('zh')));
    final restTab = find.byKey(const ValueKey('activity-area-tab-rest'));
    await tester.ensureVisible(restTab);
    await tester.tap(restTab);
    await tester.pump();
    final rest = find.byKey(const ValueKey('weekly-action-card-rest'));
    expect(
        find.descendant(of: rest, matching: find.text('结束本局')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-rest-next-week-energy')),
        findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (locale, subtitle, shortcutLabel, recoveryAction) in [
    (const Locale('zh'), '安静的校园', '去吃饭补精力', 'meal-campusBreakfast'),
    (const Locale('en'), 'Quiet campus', 'Food & Recovery', 'rest'),
  ]) {
    testWidgets('festival subtitle reaches the stage right edge in $locale',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_dashboard(_run(60, openFestival: true), locale));
      await tester.pump();

      final location = find.text(subtitle);
      expect(location, findsOneWidget);
      final scene = find.byType(CampusLiveEventViewport);
      expect(scene, findsOneWidget);
      expect(tester.getRect(location).right,
          closeTo(tester.getRect(scene).right, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the recovery shortcut reaches usable choices in $locale',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final shortcut = find.byKey(const ValueKey('activity-low-energy-jump'));
      final recovery = find.byKey(const ValueKey('campus-recovery-panel'));
      final board = find.byKey(const ValueKey('campus-task-board'));
      final studyTab = find.byKey(const ValueKey('activity-area-tab-study'));
      final restTab = find.byKey(const ValueKey('activity-area-tab-rest'));

      await tester.pumpWidget(_dashboard(_run(_recoveryThreshold + 1), locale));
      expect(shortcut, findsNothing);
      await tester.pumpWidget(_dashboard(_run(_recoveryThreshold), locale));
      expect(shortcut, findsOneWidget);
      await tester.ensureVisible(shortcut);
      expect(shortcut.hitTestable(), findsOneWidget);
      expect(find.descendant(of: shortcut, matching: find.text(shortcutLabel)),
          findsOneWidget);
      final heading = find.byKey(const ValueKey('campus-activity-heading'));
      expect(tester.getRect(shortcut).top,
          greaterThanOrEqualTo(tester.getRect(heading).bottom - 1));
      expect(tester.getRect(shortcut).bottom,
          lessThan(tester.getTopLeft(board).dy));
      expect(recovery, findsOneWidget);

      await tester.ensureVisible(studyTab);
      await tester.tap(studyTab);
      await tester.pump();
      expect(recovery, findsNothing);
      await tester.ensureVisible(shortcut);
      await tester.tap(shortcut);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 280));

      final breakfast =
          find.byKey(const ValueKey('weekly-action-card-meal-campusBreakfast'));
      final rest = find.byKey(const ValueKey('weekly-action-card-rest'));
      expect(recovery, findsOneWidget);
      expect(breakfast.hitTestable(), findsOneWidget,
          reason: 'The jump should bring the first meal into the viewport');
      if (recoveryAction == 'rest') {
        await tester.ensureVisible(restTab);
        await tester.tap(restTab);
        await tester.pump();
        expect(rest, findsOneWidget);
      }
      final choice = find.byKey(ValueKey('weekly-action-card-$recoveryAction'));
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 160)));
      final enter =
          find.descendant(of: choice, matching: find.byType(FilledButton));
      await tester.tap(enter);
      await tester.pump();
      expect(find.byKey(const ValueKey('campus-active-event')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'weekly random events route to their target activity tab with short low-energy label',
      (tester) async {
    const locale = Locale('zh');
    final studyTab = find.byKey(const ValueKey('activity-area-tab-study'));
    final studyBadge = find.byKey(const ValueKey('activity-area-badge-study'));
    final studyGroup = find.byKey(const ValueKey('campus-action-group-study'));
    final card =
        find.byKey(const ValueKey('weekly-event-card-ev_presentation_2am'));
    final warning =
        find.descendant(of: card, matching: find.text('Low Energy'));

    await tester.pumpWidget(_dashboard(_run(3), locale));
    expect(studyBadge, findsOneWidget);
    await tester.ensureVisible(studyTab);
    await tester.tap(studyTab);
    await tester.pump();
    expect(studyGroup, findsOneWidget);
    expect(find.descendant(of: studyGroup, matching: card), findsOneWidget);
    expect(warning, findsOneWidget);
    expect(find.textContaining('强行完成'), findsNothing);

    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pump();
    expect(find.descendant(of: card, matching: find.text('Enter')),
        findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('进入')), findsNothing);

    await tester.pumpWidget(_dashboard(_run(60), locale));
    expect(card, findsOneWidget);
    expect(warning, findsNothing);
  });
}
