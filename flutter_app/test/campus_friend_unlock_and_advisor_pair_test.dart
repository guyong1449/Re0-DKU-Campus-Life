import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart'
    show CampusTask;
import 'package:dku_amcs_os_simulator/domain/engine/campus_social.dart'
    show campusFriendSlotForEncounterContact;
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_option.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_options.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_entry.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_presentation.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_scene_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DialogueScene _testScene(String id, {String choiceId = 'c1'}) => DialogueScene(
      sceneId: id,
      speakerNameEn: 'Friend',
      speakerNameZh: '朋友',
      expressionTag: 'friendly',
      linesEn: const ['Let us hang out.'],
      linesZh: const ['一起去逛逛吧。'],
      choices: [
        DialogueChoice(
          choiceId: choiceId,
          labelEn: 'Sure',
          labelZh: '好呀',
          resultTextEn: 'Great time.',
          resultTextZh: '聊得很开心。',
          statDeltas: const {'social': 2, 'energy': -4},
        ),
      ],
    );

void main() {
  group('Bug 1: friend encounter unlock logic', () {
    test('role and story-person friend events unlock distinct canonical classmates',
        () {
      var run = CampusRun.fresh(306, campaignWeeks: 24)
        ..majorId = 'amcs'
        ..totalWeekPlayed = 3
        ..energy = 80;

      final firstScene = _testScene('badminton_court_opening');
      final firstPrepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'social',
          scene: firstScene,
          choice: firstScene.choices.first,
          sceneSource: 'badminton_court_opening',
          contact: const CampusEncounterContact(
            id: 'role:badminton_court_opening:court-partner',
            bond: CampusBond.friendship,
            name: ('Court partner', '球友'),
          ),
        ),
      );
      expect(firstPrepared, isNotNull);
      expect(firstPrepared!.addedEpisode, isTrue);
      expect(firstPrepared.firstMeeting, isTrue);

      final firstSlot = campusFriendSlotForEncounterContact(
        run,
        'role:badminton_court_opening:court-partner',
        bond: CampusBond.friendship,
        actionId: 'social',
        sceneSource: 'badminton_court_opening',
      );
      expect(firstSlot, isNotNull);
      expect(firstPrepared.draft.hasMetClassmate(firstSlot!), isTrue);
      expect(
        firstPrepared.episode?.contact,
        equals(firstPrepared.draft.classmateName(firstSlot)),
      );

      // A second distinct friend event unlocks a second distinct unmet slot.
      run = firstPrepared.draft;
      final secondScene = _testScene('canteen_last_dumplings', choiceId: 'c2');
      final secondPrepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'social',
          scene: secondScene,
          choice: secondScene.choices.first,
          sceneSource: 'canteen_last_dumplings',
          contact: const CampusEncounterContact(
            id: 'story-person:canteen_last_dumplings:friend',
            bond: CampusBond.friendship,
            name: ('Friend', '朋友'),
          ),
        ),
      );
      expect(secondPrepared, isNotNull);
      expect(secondPrepared!.firstMeeting, isTrue);
      final secondSlot = campusFriendSlotForEncounterContact(
        run,
        'story-person:canteen_last_dumplings:friend',
        bond: CampusBond.friendship,
        actionId: 'social',
        sceneSource: 'canteen_last_dumplings',
      );
      expect(secondSlot, isNotNull);
      expect(secondSlot, isNot(equals(firstSlot)));
      expect(secondPrepared.draft.hasMetClassmate(secondSlot!), isTrue);
    });

    test('mentors and non-student NPC roles never unlock classmate slots', () {
      final run = CampusRun.fresh(306, campaignWeeks: 24)
        ..majorId = 'amcs'
        ..totalWeekPlayed = 3
        ..energy = 80;

      expect(
        campusFriendSlotForEncounterContact(
          run,
          'professor:Prof. Lin',
          bond: CampusBond.mentor,
        ),
        isNull,
      );
      expect(
        campusFriendSlotForEncounterContact(
          run,
          'npc:clerk',
          bond: CampusBond.friendship,
        ),
        isNull,
      );
      expect(
        campusFriendSlotForEncounterContact(
          run,
          'role:cafe:cafe_owner',
          bond: CampusBond.friendship,
        ),
        isNull,
      );
      expect(
        campusFriendSlotForEncounterContact(
          run,
          'role:one_off_guest',
          bond: CampusBond.friendship,
        ),
        isNull,
      );
      expect(
        campusFriendSlotForEncounterContact(
          run,
          'role:acad:ecoHumanities:instructor',
          bond: CampusBond.friendship,
        ),
        isNull,
      );

      final scene = _testScene('cafe_chat');
      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'social',
          scene: scene,
          choice: scene.choices.first,
          sceneSource: 'cafe_chat',
          contact: const CampusEncounterContact(
            id: 'role:cafe:cafe_owner',
            bond: CampusBond.friendship,
            name: ('Cafe owner', '咖啡店主'),
          ),
        ),
      );
      expect(prepared, isNotNull);
      expect(prepared!.firstMeeting, isFalse);
    });
  });

  group('Bug 2: advisor & targeted invite paired animations', () {
    test('acad:paperDraft and acad:paperReply resolve paired advisor cast', () {
      final run = CampusRun.fresh(306, campaignWeeks: 24)
        ..majorId = 'amcs'
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..totalWeekPlayed = 8;

      for (final id in const ['acad:paperDraft', 'acad:paperReply']) {
        final story = campusEventRegistry.byId[id] as ScheduledCampusStory?;
        expect(story, isNotNull, reason: 'Missing scheduled story $id');
        final dialogue = story!.dialogueFor(run);
        final visualTask = campusVisualTaskForDialogue(
          CampusTask(
            story.scene ?? id,
            story.title,
            story.title,
            'research',
            1,
            1,
            sceneSource: story.scene ?? id,
          ),
          dialogue.sceneId,
        );
        final spec = campusSceneForDialogue(visualTask, dialogue);
        expect(spec.isSolo, isFalse, reason: '$id should render paired');
        final contact = campusResolveStoryCast(
          run,
          dialogue,
          story.cast,
          isSolo: spec.isSolo,
        );
        expect(contact, isNotNull, reason: '$id should resolve advisor contact');
        expect(contact!.bond, CampusBond.mentor);
      }
    });

    test('officeMap spec uses Professor speaker', () {
      final spec = campusSceneSpec(
        const CampusTask(
          'officeMap',
          ('Office Hours', '办公时间'),
          ('Chat', '交流'),
          'academic',
          1,
          1,
          sceneSource: 'officeMap',
        ),
      );
      expect(spec.isSolo, isFalse);
      expect(spec.speaker, equals(('Professor', '教授')));
    });

    testWidgets(
        'targeted professor and friend invites stay paired and are not hijacked by approved solo events',
        (tester) async {
      final run = CampusRun.fresh(306, campaignWeeks: 24)
        ..majorId = 'amcs'
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..totalWeekPlayed = 5
        ..energy = 80;
      final instructor = run.instructor('CS101');
      final profId = 'professor:${instructor.$2}';

      final chrome = CampusDashboardChromeSession();
      final sceneSession = CampusDashboardSceneSession((_) {});
      final weekSession = CampusDashboardWeekSession();
      late CampusDashboardOptions options;
      late CampusDashboardSceneEntry sceneEntry;
      late CampusDashboardScenePresentation presentation;

      await tester.pumpWidget(
        MaterialApp(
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
                presentation = CampusDashboardScenePresentation(
                  run: () => run,
                  playerIsWoman: () => false,
                  sceneSession: sceneSession,
                  weekSession: weekSession,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      // 1. Targeted professor invite via officeMap / lab / alumniCoffee must stay paired.
      for (final (actionId, sceneSource) in const [
        ('class', 'officeMap'),
        ('research', 'lab'),
        ('social', 'alumniCoffee'),
      ]) {
        await sceneEntry.startAction(
          (
            actionId: actionId,
            title: 'Meet Professor',
            detail: 'Office hours',
            icon: Icons.school_outlined,
            sceneSource: sceneSource,
            color: Colors.teal,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
          targetContactId: profId,
        );
        final active = sceneSession.active;
        expect(active, isNotNull);
        expect(
          approvedCampusEventsById.containsKey(active!.dialogue.sceneId),
          isFalse,
          reason: '$sceneSource targeted invite should not be hijacked',
        );
        final p = presentation.eventPresentation(active);
        expect(p.spec.isSolo, isFalse);
        expect(p.contact?.id, equals(profId));
        expect(p.style, isNotNull);
      }

      // 2. Targeted friend invite on solo-by-default baySunset upgrades to paired.
      await sceneEntry.startAction(
        (
          actionId: 'life',
          title: 'Walk with friend',
          detail: 'Walk by the bay',
          icon: Icons.park_outlined,
          sceneSource: 'baySunset',
          color: Colors.brown,
          eventId: null,
          entryKind: CampusDashboardEntryKind.ordinary,
        ),
        targetContactId: 'roommate',
      );
      final activeWalk = sceneSession.active!;
      final openingWalk = presentation.eventPresentation(activeWalk);
      expect(openingWalk.spec.isSolo, isFalse);
      expect(openingWalk.contact?.id, equals('roommate'));
      expect(openingWalk.style, isNotNull);

      // And selecting a choice keeps the paired presentation.
      final choiceWalk = presentation.eventPresentation(
        activeWalk,
        choiceId: activeWalk.dialogue.choices.first.choiceId,
      );
      expect(choiceWalk.spec.isSolo, isFalse);
      expect(choiceWalk.contact?.id, equals('roommate'));
      expect(choiceWalk.style, isNotNull);
    });
  });
}
