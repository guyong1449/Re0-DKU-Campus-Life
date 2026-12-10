import 'dart:async';
import 'dart:convert';

import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart'
    show CampusActionMetrics, CampusActionSettlement, CampusRecoveryMeal;
import 'package:dku_amcs_os_simulator/domain/engine/campus_social.dart'
    show recordCampusNetworkInteraction;
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_items_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_option.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_people.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_nav_fx.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_notices.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_options.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_meta_handler.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_entry.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_settlement.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_weekly_routine.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_rewards_toast.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_routine_intro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('weekend storage failure holds the next week until retry saves',
      (tester) async {
    final context = await _dashboardContext(tester);
    final run = CampusRun.fresh(41)..totalWeekPlayed = 2;
    run.roguelikeCounters['weekendShopPromptPending'] = 1;
    final chrome = CampusDashboardChromeSession()
      ..selectedTab = CampusTab.campus;
    final session = CampusDashboardWeekSession();
    final toasts = CampusWeekNotices();
    addTearDown(toasts.dispose);
    var writes = 0;
    final notices = CampusDashboardNotices(
      actionSlot: () => 0,
      busy: () => false,
      chromeSession: chrome,
      context: context,
      courseSelectionRequired: () => false,
      run: () => run,
      scheduleWeeklyClass: () {},
      takeJustMet: () => null,
      updateDashboard: (update) => update(),
      weekNotices: toasts,
      weekSession: session,
      weekendAcknowledge: () => () async {
        if (++writes == 1) return false;
        CampusMetaHandler.acknowledge(run, CampusAcknowledgement.weekendShop);
        return true;
      },
    );
    notices.scheduleWeekendShopPrompt();
    await tester.pumpAndSettle();

    expect(writes, 1);
    expect(chrome.selectedTab, CampusTab.campus);
    expect(session.weekendPromptScheduled, isTrue);
    expect(run.roguelikeCounters['weekRecapSeen'], isNull);
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);

    await tester.tap(find.byKey(const ValueKey('campus-weekend-save-retry')));
    await tester.pumpAndSettle();
    expect(writes, 2);
    expect(run.roguelikeCounters['weekRecapSeen'], 1);
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(chrome.selectedTab, CampusTab.shop);
    expect(session.weekendPromptScheduled, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Dashboard picks the highest IF stage and routes story cards independently',
      (tester) async {
    final context = await _dashboardContext(tester);
    final run = CampusRun.fresh(208, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..totalWeekPlayed = CampusIfRouteBalance.stage1MinWeekFull
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 70
      ..roguelikeCounters['vaingloryACount'] =
          CampusIfRouteBalance.vaingloryStage1MinTotal;
    run.ifProgress['vainglory'] = IfRouteProgress(stage: 0, pityCount: 4);
    recordCampusNetworkInteraction(run, 'dormCoop', points: 25);
    final originalRun = jsonEncode(run.toJson());

    final options = _dashboardOptions(context, run);
    final ordinary = options
        .baseActions(context)
        .singleWhere((option) => option.actionId == 'social');
    final dailyScene = options.resolveOptionScene(ordinary);
    expect(dailyScene.isIfScene, isFalse);
    expect(dailyScene.isMilestoneScene, isFalse);

    final slots = options.readyStoryActions(context);
    expect(slots.map((option) => option.entryKind), [
      CampusDashboardEntryKind.ifOpportunity,
      CampusDashboardEntryKind.milestone,
    ]);
    expect(options.resolveOptionScene(slots[0]).sceneId, 'if_vainglory_stage1');
    expect(options.resolveOptionScene(slots[1]).sceneId,
        startsWith('network_milestone:'));
    expect(slots[0].selectionKey, isNot(slots[1].selectionKey));
    expect(jsonEncode(run.toJson()), originalRun);

    run
      ..totalWeekPlayed = CampusIfRouteBalance.stage2MinWeekFull
      ..academic = CampusIfRouteBalance.prideStage1AcademicFull;
    run.ifProgress['vainglory'] = IfRouteProgress(stage: 1);
    final s2 = options.readyStoryActions(context).first;
    CampusStoryEffect? effect;
    final s2Scene = options.resolveOptionScene(
      s2,
      onStoryEffect: (value) => effect = value,
    );
    expect(s2Scene.sceneId, 'if_vainglory_stage2');
    expect(effect, isNull);
    expect(run.ifProgress['vainglory']?.stage, 1);
    final draft = CampusRun.fromJson(run.toJson());
    applyDialogueChoice(draft, s2Scene, s2Scene.choices.first);
    expect(draft.ifProgress['vainglory']?.stage, 2);

    run
      ..totalWeekPlayed = CampusIfRouteBalance.stage3MinWeekFull
      ..roguelikeCounters['gameCount'] =
          CampusIfRouteBalance.slothStage3OverrideTotal;
    run.ifProgress['sloth'] = IfRouteProgress(stage: 2);
    final s3 = options.readyStoryActions(context).first;
    expect(options.resolveOptionScene(s3).sceneId, 'if_sloth_stage3');

    // Use a queued event whose authored venue differs from its event ID.
    final queued = campusExtraEvents.firstWhere((e) => e.sceneSource != e.id);
    final entry = options.eventOption(queued);
    expect(entry.entryKind, CampusDashboardEntryKind.queued);
    expect(options.resolveOptionScene(entry).sceneId, queued.id);
  });

  testWidgets('a settled week shows weekly recap dialog and acknowledges on confirm', (tester) async {
    final context = await _dashboardContext(tester);
    final run = CampusRun.fresh(31)..totalWeekPlayed = 2;
    run.roguelikeCounters.addAll({
      'lastWeekEndReason': 3,
      'lastWeekEndingEnergy': 0,
      'lastWeekRestoredEnergy': 20,
      'weekendShopPromptPending': 1,
    });
    final chrome = CampusDashboardChromeSession()..selectedTab = CampusTab.campus;
    final week = CampusDashboardWeekSession();
    final notices = CampusWeekNotices();
    addTearDown(notices.dispose);
    var acknowledgements = 0;
    final module = CampusDashboardNotices(
      actionSlot: () => 1,
      busy: () => false,
      chromeSession: chrome,
      context: context,
      courseSelectionRequired: () => false,
      run: () => run,
      scheduleWeeklyClass: () {},
      takeJustMet: () => null,
      updateDashboard: (update) => update(),
      weekNotices: notices,
      weekSession: week,
      weekendAcknowledge: () => () async {
        acknowledgements++;
        return true;
      },
    );
    module.scheduleWeekendShopPrompt();
    await tester.pumpAndSettle();
    expect(acknowledgements, 0);
    expect(find.byKey(const ValueKey('weekly-settlement-recap')), findsOneWidget);
    expect(find.byKey(const ValueKey('weekend-achievements-dialog')), findsOneWidget);
    expect(hasCampusWeekSettlementRecap(run), isTrue);
    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await tester.pumpAndSettle();
    expect(acknowledgements, 1);
    expect(chrome.selectedTab, CampusTab.shop);
  });

  testWidgets('friend dinner opens Relationships and confirms the preselected friend',
      (tester) async {
    final run = CampusRun.fresh(31)
      ..totalWeekPlayed = 3
      ..energy = 70;
    run.contactNames['roommate'] = 'Known Roommate';
    final chrome = CampusDashboardChromeSession()
      ..selectedTab = CampusTab.campus;
    final week = CampusDashboardWeekSession();
    var busy = false;
    final sessions = CampusDashboardSceneSession((value) => busy = value);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(builder: (context, update) {
          final options = _dashboardOptions(context, run);
          late final CampusDashboardSceneEntry entry;
          final people = CampusDashboardPeople(
            appearance: () => const CampusAppearance(),
            busy: () => busy,
            chromeSession: chrome,
            selectTab: (index) => update(() => chrome.selectedTab = CampusTab.values[index]),
            context: context,
            customizeDispatch: () => null,
            run: () => run,
            startAction: (option, {taskCardId, targetContactId}) =>
                entry.startAction(option, taskCardId: taskCardId, targetContactId: targetContactId),
            updateDashboard: update,
            weekSession: week,
          );
          entry = CampusDashboardSceneEntry(
            busy: () => busy,
            chromeSession: chrome,
            context: context,
            discoverDispatch: () => null,
            options: options,
            openFriendMeal: people.openFriendMeal,
            readSettledRun: () => null,
            run: () => run,
            sceneSession: sessions,
            setBusy: (value) => busy = value,
            updateDashboard: update,
            weekSession: week,
          );
          if (chrome.selectedTab == CampusTab.collection) {
            return CampusAchievementItemsPage(
              run: run,
              achievementState: AchievementState(),
              showNetwork: true,
              showItems: false,
              peopleOpenRequest: chrome.peopleOpenRequest,
              peopleContent: people.friendMealPicker(),
            );
          }
          final dinner = options.socialActions(context).firstWhere((o) => o.isFriendMeal);
          return TextButton(
            onPressed: () => entry.startAction(dinner, taskCardId: 33),
            child: Text(dinner.title),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Dinner with friends at Dayu Bay'));
    await tester.pumpAndSettle();
    expect(find.text('Relationships'), findsOneWidget);
    final picker = find.byKey(const ValueKey('campus-friend-meal-contact'));
    expect(tester.widget<DropdownButton<String>>(picker).value, 'roommate');
    expect(sessions.active, isNull);
    await tester.tap(find.byKey(const ValueKey('campus-friend-meal-confirm')));
    await tester.pumpAndSettle();
    expect(sessions.active?.targetContactId, 'roommate');
    expect(sessions.active?.dialogue.contactId, 'roommate');
    expect(sessions.active?.taskCardId, 33);
    expect(chrome.selectedTab, CampusTab.campus);
  });

  testWidgets('Task board opens an ordinary meal with its original card ID',
      (tester) async {
    final context = await _dashboardContext(tester);
    final run = CampusRun.fresh(31)
      ..totalWeekPlayed = 3
      ..energy = 25
      ..roguelikeCounters['recoveryMealWeek'] = 3
      ..roguelikeCounters['recoveryMealsUsed'] =
          CampusActionRules.weeklyRecoveryMeals;
    var busy = false;
    final sessions = CampusDashboardSceneSession((value) => busy = value);
    final options = _dashboardOptions(context, run);
    final entry = CampusDashboardSceneEntry(
      busy: () => busy,
      chromeSession: CampusDashboardChromeSession(),
      context: context,
      discoverDispatch: () => null,
      options: options,
      openFriendMeal: (_, {taskCardId}) {},
      readSettledRun: () => null,
      run: () => run,
      sceneSession: sessions,
      setBusy: (value) => busy = value,
      updateDashboard: (update) => update(),
      weekSession: CampusDashboardWeekSession(),
    );
    entry.startTaskCard(const CampusTaskCard(
      id: 33,
      templateId: 'meal',
      actionId: 'meal',
      rarity: CampusItemRarity.common,
      offeredWeek: 3,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Choose a meal'), findsOneWidget);
    expect(find.textContaining('−¥'), findsNothing);
    expect(find.textContaining('+'), findsNothing);
    expect(find.textContaining('−'), findsNWidgets(3));
    await tester.tap(find.text('Breakfast before class'));
    await tester.pumpAndSettle();
    final active = sessions.active;
    expect(active?.taskCardId, 33);
    expect(active?.actionId, 'meal');
    expect(active?.task.sceneSource, 'campusBreakfast');
    expect(busy, isTrue);
    expect(active?.isSettled, isFalse);
    sessions.close();
    expect(sessions.active, isNull);
    expect(busy, isFalse);
  });

  testWidgets(
      'Core class keeps its scene through a failed save and chains a festival',
      (tester) async {
    final context = await _dashboardContext(tester);
    var run = CampusRun.fresh(41)
      ..enrolledCourseIds = ['CS101']
      ..energy = 100;
    var busy = false;
    final sessions = CampusDashboardSceneSession((value) => busy = value);
    final chrome = CampusDashboardChromeSession()
      ..selectedTab = CampusTab.campus;
    final notices = CampusWeekNotices();
    addTearDown(notices.dispose);
    final firstSave = Completer<CampusActionMetrics?>();
    var rejectSave = true;
    Future<CampusActionMetrics?> save(
      String choiceId,
      CampusRun expectedRun,
      CampusRun draft, [
      CampusActionSettlement? settlement,
    ]) async {
      expect(expectedRun, same(run));
      if (rejectSave) return firstSave.future;
      final choice = CampusWeeklyClassEngine.choiceFor(choiceId)!;
      final metrics = CampusWeeklyClassEngine.settle(draft, choice);
      if (metrics != null) run = draft;
      return metrics;
    }

    final weekly = CampusDashboardWeeklyRoutine(
      busy: () => busy,
      chromeSession: chrome,
      commitActionDraft: save,
      context: context,
      courseSelectionRequired: () => false,
      readSettledRun: () => null,
      run: () => run,
      sceneSession: sessions,
      updateDashboard: (update) => update(),
      weekSession: CampusDashboardWeekSession(),
    );
    final settlement = CampusDashboardSceneSettlement(
      achievementState: AchievementState.new,
      canAffordMealChoice: (_) => true,
      chainNextWeeklyRoutine: weekly.openNextWeeklyScene,
      chromeSession: chrome,
      commitActionDraft: save,
      context: context,
      courseSelectionRequired: () => false,
      eventPresentation: (_, {choiceId}) =>
          throw StateError('Unexpected action cast'),
      maybeShowLowEnergyNotice: (_) {},
      readSettledRun: () => null,
      run: () => run,
      sceneSession: sessions,
      scheduleWeekendShopPrompt: () {},
      setJustMet: (_) {},
      settledAchievementUnlocks: (_, __) => [],
      updateDashboard: (update) => update(),
      weekNotices: notices,
    );
    weekly.applyWeeklyRoutineIntroOrClassState();
    expect(sessions.showingRoutineIntro, isTrue);
    (weekly.buildWeeklyRoutineIntro() as CampusWeeklyRoutineIntroCard)
        .onEnter();
    final active = sessions.active!;
    expect(active.weeklyClass?.courseId, 'CS101');
    expect(sessions.showingRoutineIntro, isFalse);
    final choice = active.dialogue.choices.firstWhere(
        (choice) => choice.choiceId == WeeklyClassBuff.notes.choiceId);
    final pending = settlement.applyChoice(choice);
    expect(active.isSettling, isTrue);
    expect(active.settlement, isNull);
    settlement.closeEvent();
    expect(sessions.active, same(active));
    firstSave.complete(null);
    expect(await pending, isNull);
    expect(active.canSettle, isTrue);
    expect(CampusWeeklyClassEngine.needsClass(run), isTrue);

    rejectSave = false;
    expect(await settlement.applyChoice(choice), isNotNull);
    expect(active.canClose, isTrue);
    expect(CampusWeeklyClassEngine.needsClass(run), isFalse);
    settlement.closeEvent();

    final festival = sessions.active!;
    expect(festival.isWeeklyFestival, isTrue);
    expect(festival.weeklyClass, isNull);
    expect(festival.settlement, isNull);
    expect(busy, isTrue);
    expect(run.roguelikeCounters['autoFestivalShownWeek'], isNull);
    final draft = CampusRun.fromJson(run.toJson());
    festival.storyEffect!(draft, 1, null);
    expect(
        draft.roguelikeCounters['autoFestivalShownWeek'], run.totalWeekPlayed);
  });
}

Future<BuildContext> _dashboardContext(WidgetTester tester) async {
  late BuildContext context;
  await tester.pumpWidget(MaterialApp(
    home: Builder(builder: (value) {
      context = value;
      return const Scaffold();
    }),
  ));
  return context;
}

CampusDashboardOptions _dashboardOptions(BuildContext context, CampusRun run) =>
    CampusDashboardOptions(
      context: context,
      mealPrice: (action, source) => action == 'meal'
          ? CampusActionRules.recoveryMealPrice(
              run, CampusRecoveryMeal.forSource(source))
          : 0,
      mealRecoveryPreview: () => CampusActionRules.mealRecoveryEnergy,
      run: () => run,
    );
