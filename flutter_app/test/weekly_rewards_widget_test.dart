import 'dart:async';

import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_action_handler.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_week_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_rewards.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/events/queued_story.dart'
    show courseRegistrationEventId;
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_meta_handler.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_choice_widgets.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _nav = ValueKey('campus-play-navigation');
const _shop = ValueKey('shop-page');

Widget _app(
  CampusRun run, {
  bool chinese = true,
  bool reduce = false,
  Future<bool> Function(CampusWeekRecapIdentity)? acknowledge,
  GameCatalog? catalog,
  Future<CampusActionMetrics?> Function(
    String taskId,
    CampusRun expectedRun,
    CampusRun draft,
    CampusActionSettlement? settlement,
  )? settleAction,
  CampusRun Function()? readRun,
}) =>
    MaterialApp(
      theme: appTheme,
      locale: Locale(chinese ? 'zh' : 'en'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: reduce,
        ),
        child: child!,
      ),
      home: CampusRoguelikeDashboard(
        run: run
          ..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
        appearance: const CampusAppearance(),
        catalog: catalog,
        onHome: () {},
        onAction: (_) async => true,
        onSettleAction: settleAction,
        readSettledRun: readRun,
        onWeekendShopPromptSeen: acknowledge,
      ),
    );

CampusRun _settledWeekRun({
  int campaignWeeks = 7,
  int startingWeek = 1,
  int academicDelta = 6,
  int techDelta = 4,
  int socialDelta = 0,
  int moneyDelta = -35,
  bool attendedClass = true,
  bool triggerAchievement = false,
  bool triggerBreakthrough = false,
}) {
  final run = CampusRun.fresh(71, campaignWeeks: campaignWeeks)
    ..majorId = 'amcs'
    ..enrolledCourseIds = ['MATH105', 'CS101']
    ..academic = triggerBreakthrough ? 72 : 50
    ..tech = triggerAchievement ? 74 : 25
    ..social = 30
    ..money = 300
    ..energy = 60
    ..totalWeekPlayed = startingWeek
    ..weekInSession = startingWeek;
  final save = GameSave()
    ..campusAchievementState = {
      'unlockedLevels': {'money_maker': 1, 'code_sleepless': 1},
    };
  initializeWeeklyRewardTracking(run);
  run
    ..academic += academicDelta
    ..tech += techDelta
    ..social += socialDelta
    ..money += moneyDelta
    ..counters.actionSlot = 3;
  if (attendedClass) {
    run.roguelikeCounters['classThisWeek'] = 1;
  }
  if (triggerAchievement) {
    run.tech = 75;
  }
  if (triggerBreakthrough) {
    run.academic = 76;
  }
  CampusWeekSettlement.settle(run, exhausted: false);
  settleWeeklyRewards(save, run);
  return run;
}

int _tab(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byKey(_nav)).selectedIndex;

Future<void> _pumpDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  test('weekly recap confirmation guards the pending week, run and slot', () async {
    final catalog = GameCatalog('{"courses":[]}', '[]');
    final engine = GameEngine(catalog, 0);
    final run = _settledWeekRun(startingWeek: 2, triggerBreakthrough: true)
      ..achievementRunId = 'run-2';
    final save = GameSave()..campus = run;
    save.syncActiveCampusSlot();
    final current = campusWeekRecapIdentity(run, save.activeCampusSlot);
    final error = throwsA(isA<CampusActionError>());
    Map<String, dynamic> command(CampusWeekRecapIdentity? recap) => {
          'action': 'ackWeekendShopPrompt',
          if (recap != null) 'recap': recap,
        };

    expect(current.week, 2);
    expect(pendingWeeklyBreakthroughs(run), isNotEmpty);
    run.roguelikeCounters.remove('weekendShopPromptPending');
    final rewardsWithoutPrompt = Map.of(run.roguelikeCounters);
    expect(() => engine.apply(save, GameAction.campus, command(current)), error);
    expect(run.roguelikeCounters, rewardsWithoutPrompt);

    run.roguelikeCounters['weekendShopPromptPending'] = 1;
    final pending = Map.of(run.roguelikeCounters);
    final previous = campusWeekRecapIdentity(
      _settledWeekRun(startingWeek: 1)..achievementRunId = run.achievementRunId,
      save.activeCampusSlot,
    );
    final wrongRun = campusWeekRecapIdentity(
      _settledWeekRun(startingWeek: 2)..achievementRunId = 'run-1',
      save.activeCampusSlot,
    );
    final wrongSlot = campusWeekRecapIdentity(run, 'slot_2');
    for (final stale in [null, previous, wrongRun, wrongSlot]) {
      expect(() => engine.apply(save, GameAction.campus, command(stale)), error);
      expect(run.roguelikeCounters, pending);
    }

    final acknowledged = (await SchedulerWorker.execute(
      catalog, save, GameAction.campus, command(current), 0,
    )).save;
    final savedRun = acknowledged.campus!;
    expect(savedRun.roguelikeCounters['weekRecapSeen'], 1);
    expect(savedRun.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(pendingWeeklyBreakthroughs(savedRun), isEmpty);
    expect(acknowledged.campusSlots[save.activeCampusSlot], same(savedRun));
    final confirmed = Map.of(savedRun.roguelikeCounters);
    expect(() => engine.apply(acknowledged, GameAction.campus, command(current)), error);
    expect(savedRun.roguelikeCounters, confirmed);
  });

  test('legacy recap week uses saved details or derives the completed week', () {
    final engine = GameEngine(GameCatalog('{"courses":[]}', '[]'), 0);
    for (final week in [2, 7]) {
      final run = _settledWeekRun(startingWeek: week);
      final save = GameSave()..campus = run;
      expect(run.achievementRunId, isNull);
      run.roguelikeCounters.remove('lastSettledWeek');
      expect(campusWeekRecapWeek(run), week);
      run.roguelikeCounters.remove('lastWeekSettledWeek');
      final expected = campusWeekRecapIdentity(run, save.activeCampusSlot);
      expect(expected.week, week);
      expect(expected.seed, run.seed);
      final wrongSeed = (slotId: expected.slotId, runId: expected.runId,
          seed: expected.seed + 1, demo: expected.demo, week: expected.week);
      expect(() => engine.apply(save, GameAction.campus, {
        'action': 'ackWeekendShopPrompt', 'recap': wrongSeed,
      }), throwsA(isA<CampusActionError>()));
      engine.apply(save, GameAction.campus, {
        'action': 'ackWeekendShopPrompt', 'recap': expected,
      });
      expect(run.roguelikeCounters['weekRecapSeen'], 1);
    }
  });

  test('CampusWeekSettlement records weekly deltas across consecutive weeks',
      () {
    for (final weeks in [7, 24]) {
      final run = CampusRun.fresh(99, campaignWeeks: weeks)
        ..majorId = 'amcs'
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..academic = 50
        ..tech = 20
        ..social = 30
        ..money = 300
        ..energy = 65;
      final save = GameSave();

      // Week 1
      prepareWeeklyRewardTracking(run);
      run
        ..academic += 8
        ..tech += 5
        ..money -= 40
        ..counters.actionSlot = 3
        ..roguelikeCounters['classThisWeek'] = 1;
      performCampusAction(run, 'rest');
      settleWeeklyRewards(save, run);

      expect(run.totalWeekPlayed, 2);
      expect(run.roguelikeCounters['lastWeekSettledWeek'], 1);
      expect(run.roguelikeCounters['lastWeekActionsTaken'], 2);
      expect(run.roguelikeCounters['lastWeekClassesAttended'], 1);
      expect(run.roguelikeCounters['lastWeekAcademicDelta'], 8);
      expect(run.roguelikeCounters['lastWeekTechDelta'], 5);
      expect(run.roguelikeCounters['lastWeekSocialDelta'], 0);
      expect(run.roguelikeCounters['lastWeekMoneyDelta'], -40);
      expect(run.roguelikeCounters['weekendShopPromptPending'], 1);

      CampusMetaHandler.acknowledge(run, CampusAcknowledgement.weekendShop);
      expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
      expect(run.roguelikeCounters['weekRecapSeen'], 1);

      // Week 2
      prepareWeeklyRewardTracking(run);
      run
        ..social += 7
        ..money += 90
        ..counters.actionSlot = 4
        ..roguelikeCounters['classThisWeek'] = 2;
      performCampusAction(run, 'rest');
      settleWeeklyRewards(save, run);

      expect(run.totalWeekPlayed, 3);
      expect(run.roguelikeCounters['lastWeekSettledWeek'], 2);
      expect(run.roguelikeCounters['lastWeekActionsTaken'], 3);
      expect(run.roguelikeCounters['lastWeekClassesAttended'], 2);
      expect(run.roguelikeCounters['lastWeekAcademicDelta'], 0);
      expect(run.roguelikeCounters['lastWeekSocialDelta'], 7);
      expect(run.roguelikeCounters['lastWeekMoneyDelta'], 90);
      expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
      expect(run.roguelikeCounters.containsKey('weekRecapSeen'), isFalse);
    }
  });

  testWidgets(
      'weekly summary shows on Week 1 and Week 2 even without achievements',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _settledWeekRun(campaignWeeks: 7, startingWeek: 1);
    await tester.pumpWidget(_app(run));
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-settlement-recap')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-recap-stat-deltas')),
        findsOneWidget);
    expect(find.text('第 1 周总结'), findsOneWidget);
    expect(_tab(tester), 0);
    expect(tester.takeException(), isNull);

    // Tapping outside does not dismiss the weekly settlement dialog.
    await tester.tapAt(const Offset(5, 5));
    await _pumpDialog(tester);
    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await tester.pumpAndSettle();
    expect(_tab(tester), 2);
    expect(find.byKey(_shop), findsOneWidget);
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);

    // Simulate Week 2 ending on the same run: recap MUST still show.
    prepareWeeklyRewardTracking(run);
    run
      ..academic += 5
      ..money += 50
      ..counters.actionSlot = 3
      ..roguelikeCounters['classThisWeek'] = 1;
    CampusWeekSettlement.settle(run, exhausted: false);
    settleWeeklyRewards(GameSave(), run);
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;

    await tester.pumpWidget(_app(run));
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-settlement-recap')),
        findsOneWidget);
    expect(find.text('第 2 周总结'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await tester.pumpAndSettle();
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(_tab(tester), 2);
  });

  test('an earlier registration does not clear a later registration deadline',
      () {
    for (final completesWeekSeven in [false, true]) {
      final run = CampusRun.fresh(71, campaignWeeks: 24)
        ..totalWeekPlayed = 3
        ..weekInSession = 3
        ..enrolledCourseIds = ['MATH105'];
      ensureWeeklyExtraEventsScheduled(run);
      completeCampusExtraEvent(run, courseRegistrationEventId);
      run
        ..totalWeekPlayed = 7
        ..weekInSession = 3
        ..sessionIndex = 2
        ..counters.attendanceStreak = 2;
      run.roguelikeCounters['classThisWeek'] = 1;
      ensureWeeklyExtraEventsScheduled(run);
      run.pendingExtraEvents
          .removeWhere((event) => event.eventId != courseRegistrationEventId);
      expect(run.pendingExtraEvents.single.dueWeek, 7);
      if (completesWeekSeven) {
        completeCampusExtraEvent(run, courseRegistrationEventId);
      }
      CampusWeekSettlement.settle(run, exhausted: false);
      expect(run.counters.lastWeekMissedDeadline, completesWeekSeven ? 0 : 1);
      expect(run.counters.attendanceStreak, completesWeekSeven ? 3 : 0);
    }
  });

  testWidgets('the final sprint week keeps its recap until confirmation',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = _settledWeekRun(startingWeek: 7);
    final catalog = GameCatalog('{"courses":[]}', '[]');

    expect(run.phase, CampusPhase.finale);
    await tester.pumpWidget(_app(run, catalog: catalog));
    await _pumpDialog(tester);

    final recap = find.byKey(const ValueKey('weekend-achievements-dialog'));
    expect(recap, findsOneWidget);
    expect(find.descendant(of: recap, matching: find.text('第 7 周总结')),
        findsOneWidget);
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);

    await tester.binding.handlePopRoute();
    await _pumpDialog(tester);
    expect(recap, findsOneWidget);
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
    expect(run.roguelikeCounters['weekRecapSeen'], isNull);

    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await _pumpDialog(tester);

    expect(recap, findsNothing);
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(run.roguelikeCounters['weekRecapSeen'], 1);
    expect(find.byKey(const ValueKey('campus-finale-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '24-week session boundary shows recap, breakthroughs, achievements and opens Courses',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _settledWeekRun(
      campaignWeeks: 24,
      startingWeek: 4,
      triggerAchievement: true,
      triggerBreakthrough: true,
    );
    await tester.pumpWidget(_app(run));
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-settlement-recap')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-recap-breakthroughs')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-achievement-recap')),
        findsOneWidget);
    expect(find.text('第 4 周总结'), findsOneWidget);
    expect(_tab(tester), 0);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await _pumpDialog(tester);
    expect(_tab(tester), 1);
    expect(pendingWeeklyBreakthroughs(run), isEmpty);
    expect(pendingWeeklyAchievementUnlocks(run), isEmpty);
  });

  testWidgets('English weekly summary stays localized with reduced motion',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _settledWeekRun(
      campaignWeeks: 7,
      startingWeek: 3,
      triggerAchievement: true,
      triggerBreakthrough: true,
    );
    await tester.pumpWidget(_app(run, chinese: false, reduce: true));
    await _pumpDialog(tester);

    final recap = find.byKey(const ValueKey('weekend-achievements-dialog'));
    expect(recap, findsOneWidget);
    expect(find.text('Week 3 Recap'), findsOneWidget);
    for (final node
        in find.descendant(of: recap, matching: find.byType(Text)).evaluate()) {
      final text = node.widget as Text;
      expect(text.data, isNot(matches(RegExp(r'[\u3400-\u9fff]'))));
      expect(text.maxLines, isNull);
    }
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await tester.pumpAndSettle();
    expect(_tab(tester), 2);
  });

  testWidgets('failed save does not move the player or discard pending rewards',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _settledWeekRun(campaignWeeks: 7, startingWeek: 1);
    final attempts = <CampusWeekRecapIdentity>[];
    await tester.pumpWidget(_app(run, acknowledge: (recap) async {
      attempts.add(recap);
      return false;
    }));
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await _pumpDialog(tester);

    final retry = find.byKey(const ValueKey('campus-weekend-save-retry'));
    final recap = campusWeekRecapIdentity(run, null);
    expect(attempts, [recap]);
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await _pumpDialog(tester);
    expect(attempts, [recap, recap]);
    expect(retry, findsOneWidget);
    expect(_tab(tester), 0);
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
  });

  testWidgets('a replaced weekly recap opens without retrying the old one',
      (tester) async {
    final first = _settledWeekRun(startingWeek: 1);
    final second = _settledWeekRun(startingWeek: 2);
    var current = first;
    final oldSave = Completer<bool>();
    final attempts = <CampusWeekRecapIdentity>[];
    await tester.pumpWidget(StatefulBuilder(
      builder: (context, update) => _app(
        current,
        readRun: () => current,
        acknowledge: (recap) async {
          attempts.add(recap);
          if (recap.week == 1) {
            update(() => current = second);
            return oldSave.future;
          }
          CampusMetaHandler.acknowledge(second, CampusAcknowledgement.weekendShop);
          return true;
        },
      ),
    ));
    await _pumpDialog(tester);
    final close = find.byKey(const ValueKey('weekend-achievements-close'));
    expect(find.text('第 1 周总结'), findsOneWidget);
    await tester.tap(close);
    await _pumpDialog(tester);
    oldSave.complete(false);
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('campus-weekend-save-retry')), findsNothing);
    expect(find.text('第 2 周总结'), findsOneWidget);
    expect(attempts.map((recap) => recap.week), [1]);
    expect(second.roguelikeCounters['weekendShopPromptPending'], 1);
    await tester.tap(close);
    await _pumpDialog(tester);
    expect(attempts.map((recap) => recap.week), [1, 2]);
    expect(second.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(_tab(tester), 2);
  });

  testWidgets('HUD recap toggle opens last week recap without blocking future weeks',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _settledWeekRun(campaignWeeks: 7, startingWeek: 1);
    run.roguelikeCounters.remove('weekendShopPromptPending');
    await tester.pumpWidget(_app(run));
    await _pumpDialog(tester);

    await tester.tap(find.byKey(const ValueKey('campus-week-recap-toggle')));
    await _pumpDialog(tester);
    expect(find.byKey(const ValueKey('weekly-recap-dialog')), findsOneWidget);
    expect(find.text('第 1 周总结'), findsOneWidget);
    expect(run.roguelikeCounters.containsKey('weekRecapSeen'), isFalse);

    await tester.tap(find.byKey(const ValueKey('weekly-recap-close')));
    await _pumpDialog(tester);
    expect(find.byKey(const ValueKey('weekly-recap-dialog')), findsNothing);
  });

  testWidgets(
      'weekly recap hides missed deadline, keeps exhaustion pill energy-styled, and shows Combo before->after',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _settledWeekRun(campaignWeeks: 7, startingWeek: 4);
    run.roguelikeCounters
      ..['lastWeekMissedDeadline'] = 1
      ..['lastWeekEndReason'] = 3
      ..['lastWeekEndingEnergy'] = 0
      ..['lastWeekRestoredEnergy'] = 32
      ..['lastWeekFlowComboDelta'] = -1
      ..['lastWeekPostSettlementFlowCombo'] = 2;

    await tester.pumpWidget(_app(run));
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekly-settlement-recap')),
        findsOneWidget);
    expect(find.text('错过截止事件'), findsNothing);
    expect(find.text('Missed deadline'), findsNothing);
    expect(find.text('力竭休整'), findsOneWidget);
    expect(find.text('0→32'), findsOneWidget);
    expect(find.text('Combo ×3→×2'), findsOneWidget);
    expect(find.text('(-1)'), findsOneWidget);
    expect(find.text('Combo -1'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test(
      '24-week session boundary settlement excludes allowanceGranted from lastWeekMoneyDelta',
      () {
    final run = CampusRun.fresh(99, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..sessionIndex = 7
      ..weekInSession = 2
      ..totalWeekPlayed = 18
      ..money = 300
      ..energy = 60;

    prepareWeeklyRewardTracking(run);
    run
      ..money += 12
      ..counters.actionSlot = 3
      ..roguelikeCounters['classThisWeek'] = 1;

    final pacing = CampusWeekSettlement.settle(run, exhausted: false);

    expect(pacing.allowanceGranted, greaterThan(0));
    expect(pacing.requiresCourseSelection, isTrue);
    expect(run.money, 312 + pacing.allowanceGranted);
    expect(run.roguelikeCounters['lastWeekMoneyDelta'], 12);
    expect(run.roguelikeCounters['lastWeekAllowanceDelta'],
        pacing.allowanceGranted);
  });

  testWidgets(
      'session boundary settlement keeps Campus tab behind weekly recap until Continue opens Courses',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = CampusRun.fresh(71, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 50
      ..tech = 25
      ..social = 30
      ..money = 300
      ..energy = 60
      ..sessionIndex = 1
      ..weekInSession = 4
      ..totalWeekPlayed = 4
      ..counters.actionSlot = 3;
    run.roguelikeCounters
      ..['weeklyClassDoneWeek'] = 4
      ..['autoFestivalShownWeek'] = 4
      ..['classThisWeek'] = 1;
    initializeWeeklyRewardTracking(run);

    var current = run;
    final handler = CampusActionHandler(GameCatalog('{"courses":[]}', '[]'));
    await tester.pumpWidget(StatefulBuilder(
      builder: (context, update) => _app(
        current,
        readRun: () => current,
        settleAction: (taskId, expectedRun, draft, settlement) async {
          expect(expectedRun, same(current));
          CampusActionMetrics? metrics;
          handler.apply(
            GameSave(),
            draft,
            SettleCampusAction(
              CampusPlayableTask.fromWireId(taskId),
              () => settlement ?? const CampusActionSettlement(),
            ),
            onActionSettled: (result) => metrics = result,
          );
          update(() => current = draft);
          return metrics;
        },
      ),
    ));
    await _pumpDialog(tester);
    expect(_tab(tester), 0);

    final restTab = find.byKey(const ValueKey('activity-area-tab-rest'));
    await tester.ensureVisible(restTab);
    await tester.tap(restTab);
    await tester.pump();

    final restCard = find.byKey(const ValueKey('weekly-action-card-rest'));
    await tester.ensureVisible(restCard);
    await tester.tap(restCard);
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 160)));
    await tester.tap(
        find.descendant(of: restCard, matching: find.byType(FilledButton)));
    await _pumpDialog(tester);

    final choice = find.byType(CampusDialogueChoiceButton).first;
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    final continueButton = find.byKey(const ValueKey('dialogue-continue'));
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await _pumpDialog(tester);
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);
    expect(_tab(tester), 0);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await _pumpDialog(tester);

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsNothing);
    expect(_tab(tester), 1);
    expect(tester.takeException(), isNull);
  });
}
