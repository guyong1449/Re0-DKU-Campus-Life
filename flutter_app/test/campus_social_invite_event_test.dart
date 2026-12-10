import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_activity_tab_map.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_social.dart'
    show recordCampusContactInteraction;
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_option.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_actions_tab.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_option_card.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_options.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Social / Friends shows Invite cards for pending milestones and consumes on settlement',
      (tester) async {
    var run = CampusRun.fresh(306, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 4
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 80;

    // Trigger Lv.1 pending milestones for roommate and study_partner.
    recordCampusContactInteraction(run.socialNetwork, 'roommate', 'social', 10);
    recordCampusContactInteraction(
        run.socialNetwork, 'study_partner', 'class', 10);
    expect(run.hasMetClassmate('roommate'), isTrue);
    expect(run.hasMetClassmate('study_partner'), isTrue);
    expect(run.socialNetwork['roommate']?.pendingMilestoneLevels, contains(1));
    expect(
        run.socialNetwork['study_partner']?.pendingMilestoneLevels, contains(1));

    final chrome = CampusDashboardChromeSession();
    final sceneSession = CampusDashboardSceneSession((_) {});
    final weekSession = CampusDashboardWeekSession();
    var capturedSocialOptions = <CampusDashboardActionOption>[];

    late CampusDashboardOptions options;
    late CampusDashboardSceneEntry sceneEntry;

    Widget buildHarness() => MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                options = CampusDashboardOptions(
                  context: context,
                  mealPrice: (_, __) => 0,
                  mealRecoveryPreview: () => 20,
                  run: () => run,
                );
                sceneEntry = CampusDashboardSceneEntry(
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
                  updateDashboard: (fn) => fn(),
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
                final tab = CampusDashboardActionsTab(
                  actionCard: optionCard.actionCard,
                  buildAreas: ({required restOption, required tabOptions}) {
                    final socialFriendsOptions =
                        tabOptions[CampusActivityTab.friends] ?? const [];
                    capturedSocialOptions = socialFriendsOptions;
                    return [
                      for (final opt in socialFriendsOptions)
                        optionCard.actionCard(opt),
                    ];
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
                  shopAction: (_, __, {bool itemFeedback = false}) async =>
                      false,
                  startCourseEditor: () {},
                  startTaskCard: (_) {},
                );
                return tab.campusActivities();
              },
            ),
          ),
        );

    await tester.pumpWidget(buildHarness());
    await tester.pump();

    final roommateName = run.classmateName('roommate').$1;
    final studyPartnerName = run.classmateName('study_partner').$1;
    final inviteOptions = capturedSocialOptions
        .where((o) => o.entryKind == CampusDashboardEntryKind.milestone)
        .toList();
    expect(inviteOptions, hasLength(2));
    expect(inviteOptions.first.title, 'Invite · $roommateName');
    final firstOrdinaryIndex = capturedSocialOptions.indexWhere(
      (o) => o.entryKind == CampusDashboardEntryKind.ordinary,
    );
    final lastInviteIndex = capturedSocialOptions.lastIndexWhere(
      (o) => o.entryKind == CampusDashboardEntryKind.milestone,
    );
    expect(firstOrdinaryIndex, greaterThan(lastInviteIndex));
    expect(
      inviteOptions.map((o) => o.sceneSource),
      containsAll([
        CampusMilestoneCopyCatalog.sceneId('roommate', 1),
        CampusMilestoneCopyCatalog.sceneId('study_partner', 1),
      ]),
    );
    expect(find.text('Invite · $roommateName'), findsOneWidget);
    expect(find.text('Invite · $studyPartnerName'), findsOneWidget);
    expect(find.textContaining('Special story event'), findsNothing);
    expect(find.textContaining('特殊剧情事件'), findsNothing);
    expect(
      find.byKey(
        const ValueKey('weekly-system-push-card-network_milestone:roommate:1'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey(
            'weekly-system-push-card-network_milestone:study_partner:1'),
      ),
      findsOneWidget,
    );

    // Enter study_partner invite (tests bypassing _milestoneMatchesAction for 'social').
    final partnerOption = inviteOptions.firstWhere(
      (o) => o.sceneSource == 'network_milestone:study_partner:1',
    );
    await sceneEntry.startAction(partnerOption);
    final active = sceneSession.active!;
    expect(active.dialogue.sceneId, 'network_milestone:study_partner:1');
    expect(active.targetContactId, 'study_partner');
    expect(active.storyEffect, isNotNull);

    final prepared = CampusActionCoordinator.prepareChoice(
      CampusActionRequest(
        previousRun: run,
        actionId: active.actionId!,
        scene: active.dialogue,
        choice: active.dialogue.choices.first,
        sceneSource: active.task.sceneSource!,
        pendingEventId: active.eventId,
        pendingTaskCardId: active.taskCardId,
        pendingTargetContactId: active.targetContactId,
        storyEffect: active.storyEffect,
      ),
    )!;
    expect(
      prepared.draft.socialNetwork['study_partner']?.pendingMilestoneLevels,
      isEmpty,
    );

    // Commit draft and rebuild: study_partner invite card disappears, roommate remains.
    run = prepared.draft;
    sceneSession.close();
    await tester.pumpWidget(buildHarness());
    await tester.pump();

    expect(find.text('Invite · $studyPartnerName'), findsNothing);
    expect(find.text('Invite · $roommateName'), findsOneWidget);

    // Explicit network_milestone source with no pending level fails fast.
    expect(
      () => resolvePostAnimationDialogue(
        run,
        'social',
        sceneSource: 'network_milestone:study_partner:1',
        includeMilestones: true,
      ),
      throwsStateError,
    );
  });

  testWidgets('Social / Friends shows no Invite cards when no milestone is pending',
      (tester) async {
    final run = CampusRun.fresh(307, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 2
      ..enrolledCourseIds = ['MATH105']
      ..energy = 80;
    recordCampusContactInteraction(run.socialNetwork, 'roommate', 'social', 2);
    expect(run.hasMetClassmate('roommate'), isTrue);
    expect(run.socialNetwork['roommate']?.pendingMilestoneLevels, isEmpty);

    var capturedSocialOptions = <CampusDashboardActionOption>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              final options = CampusDashboardOptions(
                context: context,
                mealPrice: (_, __) => 0,
                mealRecoveryPreview: () => 20,
                run: () => run,
              );
              final tab = CampusDashboardActionsTab(
                actionCard: (
                  opt, {
                  bool flat = false,
                  bool locked = false,
                  String? lockedLabel,
                }) =>
                    Text(opt.title, key: ValueKey(opt.sceneSource)),
                buildAreas: ({required restOption, required tabOptions}) {
                  final socialFriendsOptions =
                      tabOptions[CampusActivityTab.friends] ?? const [];
                  capturedSocialOptions = socialFriendsOptions;
                  return [
                    for (final opt in socialFriendsOptions) Text(opt.title),
                  ];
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

    expect(
      capturedSocialOptions
          .where((o) => o.entryKind == CampusDashboardEntryKind.milestone),
      isEmpty,
    );
    expect(find.textContaining('Invite · '), findsNothing);
  });
}
