import 'package:dku_amcs_os_simulator/domain/engine/campus_activity_tab_map.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_option.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_actions_tab.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_activity_areas.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_option_card.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_options.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IF sceneSource parsing & tab ownership', () {
    test('parseIfRouteSceneSource validates all routes and stages fail-fast',
        () {
      for (final route in campusIfRoutes) {
        for (final stage in const [1, 2, 3]) {
          final parsed = parseIfRouteSceneSource('if_route:${route.id}:$stage');
          expect(parsed.routeId, equals(route.id));
          expect(parsed.stage, equals(stage));
          expect(
            tabForIfOpportunity('if_route:${route.id}:$stage'),
            equals(CampusActivityTab.special),
          );
        }
      }

      for (final invalid in const [
        '',
        'meal',
        'if_route:',
        'if_route:unknown_route:1',
        'if_route:advent:0',
        'if_route:advent:4',
        'if_route:advent:abc',
        'if_route:advent:3:extra',
      ]) {
        expect(
          () => parseIfRouteSceneSource(invalid),
          throwsStateError,
          reason: 'Invalid sceneSource "$invalid" must fail fast',
        );
        expect(
          () => tabForIfOpportunity(invalid),
          throwsStateError,
          reason: 'Invalid IF opportunity "$invalid" must fail fast',
        );
      }
    });

    test(
        'resolvePostAnimationDialogue does not let advent Stage 3 hijack meal and enforces fail-fast on suppressed if_route',
        () {
      final run = CampusRun.fresh(306, campaignWeeks: 24)
        ..majorId = 'amcs'
        ..totalWeekPlayed = 20
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..academic = 350
        ..tech = 350
        ..social = 20
        ..energy = 80;
      run.ifProgress['advent'] = IfRouteProgress(stage: 2);
      run.roguelikeCounters['adventCount'] =
          CampusIfRouteBalance.adventStage3MinCount;

      final mealScene = resolvePostAnimationDialogue(
        run,
        'meal',
      );
      expect(mealScene.sceneId, isNot(equals('if_advent_stage3')));
      expect(mealScene.ifRouteId, isNull);

      final adventScene = resolvePostAnimationDialogue(
        run,
        'class',
        sceneSource: 'if_route:advent:3',
      );
      expect(adventScene.sceneId, equals('if_advent_stage3'));
      expect(adventScene.ifRouteId, equals('advent'));
      expect(
        adventScene.choices.map((c) => c.choiceId).toList(),
        equals(['if_stage3_enter:advent', 'if_stage3_decline:advent']),
      );

      expect(
        () => resolvePostAnimationDialogue(
          run,
          'class',
          sceneSource: 'if_route:advent:3',
          suppressStoryMilestone: true,
        ),
        throwsStateError,
      );
      expect(
        () => resolvePostAnimationDialogue(
          run,
          'class',
          sceneSource: 'if_route:advent:3',
          includeIfRoutes: false,
        ),
        throwsStateError,
      );
    });
  });

  testWidgets(
      'IF opportunities (including advent and meal-tagged routes) belong exclusively to Special tab, badges match 1-to-1, and tapping enters the exact IF scene',
      (tester) async {
    final run = CampusRun.fresh(306, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 20
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 350
      ..tech = 350
      ..social = 20
      ..energy = 80;
    run.ifProgress['advent'] = IfRouteProgress(stage: 2);
    run.roguelikeCounters['adventCount'] =
        CampusIfRouteBalance.adventStage3MinCount;
    run.ifProgress['pride'] = IfRouteProgress(stage: 2);
    run.ifProgress['sloth'] = IfRouteProgress(stage: 2);
    run.roguelikeCounters['sleepCount'] =
        CampusIfRouteBalance.slothStage3OverrideTotal;
    run.ifProgress['vainglory'] = IfRouteProgress(stage: 2);
    run.roguelikeCounters['vaingloryACount'] =
        CampusIfRouteBalance.vaingloryStage3SingleTrackCount;

    final chrome = CampusDashboardChromeSession();
    final sceneSession = CampusDashboardSceneSession((_) {});
    final weekSession = CampusDashboardWeekSession();
    var selectedArea = CampusActivityTab.special;
    late Map<String, List<CampusDashboardActionOption>> capturedTabOptions;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final options = CampusDashboardOptions(
                context: context,
                mealPrice: (_, __) => 0,
                mealRecoveryPreview: () => 20,
                run: () => run,
              );
              final sceneEntry = CampusDashboardSceneEntry(
                busy: () => false,
                chromeSession: chrome,
                context: context,
                discoverDispatch: () => null,
                options: options,
                openFriendMeal: (_, {int? taskCardId}) {},
                readSettledRun: () => () => run,
                run: () => run,
                sceneSession: sceneSession,
                setBusy: (_) {},
                updateDashboard: (fn) => setState(fn),
                weekSession: weekSession,
              );
              final optionCard = CampusDashboardOptionCard(
                actionCardSummary: options.actionCardSummary,
                activityTagForOption: options.activityTagForOption,
                armOrEnter: (_, enter) => enter(),
                busy: () => false,
                isArmed: (_) => false,
                context: context,
                mealPrice: (_, __) => 0,
                pickCrushInviteTarget: (_) async {},
                resolveOptionScene: options.resolveOptionScene,
                run: () => run,
                startAction: sceneEntry.startAction,
                weekSession: weekSession,
              );
              final areas = CampusDashboardActivityAreas(
                actionCard: optionCard.actionCard,
                areaHasUsefulBackpackItem: (_) => false,
                campusPeopleInvitePanel: (_, {String? areaId}) =>
                    const SizedBox.shrink(),
                context: context,
                recoveryPanel: (
                  restOption, {
                  List<CampusDashboardActionOption> extraOptions = const [],
                  Widget Function(CampusDashboardActionOption, {bool flat})?
                      actionCard,
                  bool includeMeals = true,
                  bool includeRest = true,
                  String groupKey = 'recovery',
                }) =>
                    Column(
                      children: [
                        for (final extra in extraOptions)
                          (actionCard ?? optionCard.actionCard)(extra,
                              flat: true),
                      ],
                    ),
                run: () => run,
                selectActivityArea: (id) => setState(() => selectedArea = id),
                selectedActivityArea: () => selectedArea,
              );
              final tab = CampusDashboardActionsTab(
                actionCard: optionCard.actionCard,
                buildAreas: ({required restOption, required tabOptions}) {
                  capturedTabOptions = tabOptions;
                  return areas.buildAreas(
                    restOption: restOption,
                    tabOptions: tabOptions,
                  );
                },
                socialActions: options.socialActions,
                activityAmbientCue: () => 0,
                advanceAmbientCue: () {},
                appearance: () => const CampusAppearance(),
                baseActions: options.baseActions,
                busy: () => false,
                campusTabActive: () => false,
                catalog: () => null,
                context: context,
                disarmOnScroll: () {},
                editProfile: () => null,
                eventOption: options.eventOption,
                listEnergyLabel: options.listEnergyLabel,
                readyStoryActions: options.readyStoryActions,
                recoveryShortcut: () => null,
                routeLabel: () => 'CS',
                run: () => run,
                scrollDisarmToken: () => 0,
                shopAction: (_, __, {bool itemFeedback = false}) async => false,
                startCourseEditor: () {},
                startTaskCard: (_) {},
              );
              return tab.campusActivities();
            },
          ),
        ),
      ),
    );
    await tester.pump();

    const expectedIfSources = <String>{
      'if_route:advent:3',
      'if_route:pride:3',
      'if_route:sloth:3',
      'if_route:vainglory:3',
    };

    // Every IF opportunity appears ONLY in CampusActivityTab.special, never in food/rest/study/research/etc.
    for (final tabId in CampusActivityTab.all) {
      final list = capturedTabOptions[tabId]!;
      final ifCards = list
          .where((o) => o.entryKind == CampusDashboardEntryKind.ifOpportunity)
          .toList();
      if (tabId == CampusActivityTab.special) {
        expect(
          ifCards.map((o) => o.sceneSource).toSet(),
          equals(expectedIfSources),
          reason: 'Special tab must contain all ready IF opportunities',
        );
      } else {
        expect(
          ifCards,
          isEmpty,
          reason: 'Daily tab $tabId must never contain IF opportunities',
        );
      }

      // Badge count for every tab strictly equals non-ordinary cards rendered in that tab (1-to-1).
      final expectedBadgeCount = list
          .where((o) => o.entryKind != CampusDashboardEntryKind.ordinary)
          .length;
      final badgeFinder = find.byKey(ValueKey('activity-area-badge-$tabId'));
      if (expectedBadgeCount == 0) {
        expect(badgeFinder, findsNothing,
            reason: 'Tab $tabId has 0 non-ordinary cards and must show no badge');
      } else {
        expect(badgeFinder, findsOneWidget,
            reason: 'Tab $tabId must show a badge for its non-ordinary cards');
        expect(
          find.descendant(
            of: badgeFinder,
            matching: find.text('$expectedBadgeCount'),
          ),
          findsOneWidget,
          reason:
              'Badge on tab $tabId must equal $expectedBadgeCount (1-to-1)',
        );
      }
    }

    // Ordinary study/research cards remain intact.
    expect(
      capturedTabOptions[CampusActivityTab.study]!
          .where((o) =>
              o.entryKind == CampusDashboardEntryKind.ordinary &&
              o.sceneSource == 'gcc')
          .length,
      1,
    );
    expect(
      capturedTabOptions[CampusActivityTab.research]!
          .where((o) =>
              o.entryKind == CampusDashboardEntryKind.ordinary &&
              o.sceneSource == 'lab')
          .length,
      1,
    );

    // Tapping the Advent IF card inside Special enters if_advent_stage3 directly.
    final adventCard =
        find.byKey(const ValueKey('weekly-system-push-card-if-if_route:advent:3'));
    expect(adventCard, findsOneWidget);
    await tester.ensureVisible(adventCard);
    await tester.tap(adventCard);
    await tester.pump();

    expect(sceneSession.active, isNotNull);
    expect(sceneSession.active!.dialogue.sceneId, equals('if_advent_stage3'));
    expect(sceneSession.active!.dialogue.ifRouteId, equals('advent'));
    expect(
      sceneSession.active!.dialogue.choices.map((c) => c.choiceId).toList(),
      equals(['if_stage3_enter:advent', 'if_stage3_decline:advent']),
    );

    // Tapping meal-tagged IF cards (sloth & vainglory) enters their exact IF scenes.
    sceneSession.close();
    final slothCard =
        find.byKey(const ValueKey('weekly-system-push-card-if-if_route:sloth:3'));
    expect(slothCard, findsOneWidget);
    await tester.ensureVisible(slothCard);
    await tester.tap(slothCard);
    await tester.pump();

    expect(sceneSession.active, isNotNull);
    expect(sceneSession.active!.dialogue.sceneId, equals('if_sloth_stage3'));
    expect(sceneSession.active!.dialogue.ifRouteId, equals('sloth'));

    sceneSession.close();
    final vaingloryCard = find.byKey(
      const ValueKey('weekly-system-push-card-if-if_route:vainglory:3'),
    );
    expect(vaingloryCard, findsOneWidget);
    await tester.ensureVisible(vaingloryCard);
    await tester.tap(vaingloryCard);
    await tester.pump();

    expect(sceneSession.active, isNotNull);
    expect(sceneSession.active!.dialogue.sceneId, equals('if_vainglory_stage3'));
    expect(sceneSession.active!.dialogue.ifRouteId, equals('vainglory'));

    // Switching to Food tab renders zero IF cards and never lets IF routes hijack ordinary meals.
    sceneSession.close();
    final foodTab = find.byKey(const ValueKey('activity-area-tab-food'));
    expect(foodTab, findsOneWidget);
    await tester.tap(foodTab);
    await tester.pump();

    expect(
      find.byKey(const ValueKey('weekly-system-push-card-if-if_route:advent:3')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('weekly-system-push-card-if-if_route:sloth:3')),
      findsNothing,
    );
    expect(
      find.byKey(
          const ValueKey('weekly-system-push-card-if-if_route:vainglory:3')),
      findsNothing,
    );
  });

  testWidgets(
      'Stage 1/2/3 IF opportunities (including midnight-screen sloth_stream and galaxy_railway) route only to Special, align badges, and keep Food ordinary meals unhijacked',
      (tester) async {
    final run = CampusRun.fresh(309, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..totalWeekPlayed = CampusIfRouteBalance.stage2MinWeekFull
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 120
      ..tech = 120
      ..social = 60
      ..energy = CampusIfRouteBalance.galaxyStage1MaxEnergy;
    // Stage 1 eligible: galaxy_railway (meal-tagged)
    run.memories.add('mem:listened_stream');
    // Stage 2 eligible: sloth with sloth_stream midnight-screen variant (meal-tagged)
    run.ifProgress['sloth'] = IfRouteProgress(stage: 1);
    run.roguelikeCounters['streamCount'] = 5;
    run.roguelikeCounters['sleepCount'] = 1;

    final chrome = CampusDashboardChromeSession();
    final sceneSession = CampusDashboardSceneSession((_) {});
    final weekSession = CampusDashboardWeekSession();
    var selectedArea = CampusActivityTab.special;
    late CampusDashboardOptions capturedOptions;
    late CampusDashboardSceneEntry capturedSceneEntry;
    late Map<String, List<CampusDashboardActionOption>> capturedTabOptions;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final options = CampusDashboardOptions(
                context: context,
                mealPrice: (_, __) => 0,
                mealRecoveryPreview: () => 20,
                run: () => run,
              );
              capturedOptions = options;
              final sceneEntry = CampusDashboardSceneEntry(
                busy: () => false,
                chromeSession: chrome,
                context: context,
                discoverDispatch: () => null,
                options: options,
                openFriendMeal: (_, {int? taskCardId}) {},
                readSettledRun: () => () => run,
                run: () => run,
                sceneSession: sceneSession,
                setBusy: (_) {},
                updateDashboard: (fn) => setState(fn),
                weekSession: weekSession,
              );
              capturedSceneEntry = sceneEntry;
              final optionCard = CampusDashboardOptionCard(
                actionCardSummary: options.actionCardSummary,
                activityTagForOption: options.activityTagForOption,
                armOrEnter: (_, enter) => enter(),
                busy: () => false,
                isArmed: (_) => false,
                context: context,
                mealPrice: (_, __) => 0,
                pickCrushInviteTarget: (_) async {},
                resolveOptionScene: options.resolveOptionScene,
                run: () => run,
                startAction: sceneEntry.startAction,
                weekSession: weekSession,
              );
              final areas = CampusDashboardActivityAreas(
                actionCard: optionCard.actionCard,
                areaHasUsefulBackpackItem: (_) => false,
                campusPeopleInvitePanel: (_, {String? areaId}) =>
                    const SizedBox.shrink(),
                context: context,
                recoveryPanel: (
                  restOption, {
                  List<CampusDashboardActionOption> extraOptions = const [],
                  Widget Function(CampusDashboardActionOption, {bool flat})?
                      actionCard,
                  bool includeMeals = true,
                  bool includeRest = true,
                  String groupKey = 'recovery',
                }) =>
                    Column(
                      children: [
                        for (final extra in extraOptions)
                          (actionCard ?? optionCard.actionCard)(extra,
                              flat: true),
                      ],
                    ),
                run: () => run,
                selectActivityArea: (id) => setState(() => selectedArea = id),
                selectedActivityArea: () => selectedArea,
              );
              final tab = CampusDashboardActionsTab(
                actionCard: optionCard.actionCard,
                buildAreas: ({required restOption, required tabOptions}) {
                  capturedTabOptions = tabOptions;
                  return areas.buildAreas(
                    restOption: restOption,
                    tabOptions: tabOptions,
                  );
                },
                socialActions: options.socialActions,
                activityAmbientCue: () => 0,
                advanceAmbientCue: () {},
                appearance: () => const CampusAppearance(),
                baseActions: options.baseActions,
                busy: () => false,
                campusTabActive: () => false,
                catalog: () => null,
                context: context,
                disarmOnScroll: () {},
                editProfile: () => null,
                eventOption: options.eventOption,
                listEnergyLabel: options.listEnergyLabel,
                readyStoryActions: options.readyStoryActions,
                recoveryShortcut: () => null,
                routeLabel: () => 'CS',
                run: () => run,
                scrollDisarmToken: () => 0,
                shopAction: (_, __, {bool itemFeedback = false}) async => false,
                startCourseEditor: () {},
                startTaskCard: (_) {},
              );
              return tab.campusActivities();
            },
          ),
        ),
      ),
    );
    await tester.pump();

    // Food tab has zero IF opportunities; Special tab contains sloth Stage 2 and galaxy_railway Stage 1.
    expect(
      capturedTabOptions[CampusActivityTab.food]!
          .where((o) => o.entryKind == CampusDashboardEntryKind.ifOpportunity),
      isEmpty,
    );
    final specialIfSources = capturedTabOptions[CampusActivityTab.special]!
        .where((o) => o.entryKind == CampusDashboardEntryKind.ifOpportunity)
        .map((o) => o.sceneSource)
        .toSet();
    expect(
      specialIfSources,
      containsAll(<String>{
        'if_route:sloth:2',
        'if_route:galaxy_railway:1',
      }),
    );

    // Badge count on Special matches its non-ordinary card count 1-to-1.
    final specialBadge =
        find.byKey(const ValueKey('activity-area-badge-special'));
    expect(specialBadge, findsOneWidget);
    expect(
      find.descendant(
        of: specialBadge,
        matching: find.text('${specialIfSources.length}'),
      ),
      findsOneWidget,
    );

    // Tapping sloth Stage 2 enters if_sloth_stage2 with sloth_stream variant.
    final slothStage2Card =
        find.byKey(const ValueKey('weekly-system-push-card-if-if_route:sloth:2'));
    expect(slothStage2Card, findsOneWidget);
    await tester.ensureVisible(slothStage2Card);
    await tester.tap(slothStage2Card);
    await tester.pump();

    expect(sceneSession.active, isNotNull);
    expect(sceneSession.active!.dialogue.sceneId, equals('if_sloth_stage2'));
    expect(sceneSession.active!.dialogue.visualVariant, equals('sloth_stream'));

    // Tapping galaxy_railway Stage 1 enters if_galaxy_railway_stage1.
    sceneSession.close();
    final galaxyStage1Card = find.byKey(
      const ValueKey('weekly-system-push-card-if-if_route:galaxy_railway:1'),
    );
    expect(galaxyStage1Card, findsOneWidget);
    await tester.ensureVisible(galaxyStage1Card);
    await tester.tap(galaxyStage1Card);
    await tester.pump();

    expect(sceneSession.active, isNotNull);
    expect(
      sceneSession.active!.dialogue.sceneId,
      equals('if_galaxy_railway_stage1'),
    );

    // Entering an ordinary meal action (noodlePickup) while meal-tagged IF routes are ready
    // must still enter regular:noodlePickup rather than being hijacked by any IF route.
    sceneSession.close();
    final noodleMeal = capturedOptions
        .recoveryMeals(tester.element(find.byType(Scaffold)))
        .firstWhere((o) => o.sceneSource == 'noodlePickup');
    await capturedSceneEntry.startAction(noodleMeal);
    await tester.pump();

    expect(sceneSession.active, isNotNull);
    expect(sceneSession.active!.dialogue.sceneId, equals('regular:noodlePickup'));
    expect(sceneSession.active!.dialogue.ifRouteId, isNull);
  });
}
