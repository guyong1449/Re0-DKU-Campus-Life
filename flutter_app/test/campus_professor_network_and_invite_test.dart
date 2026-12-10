import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/scheduled_story_rules.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_people_invite_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_role_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _localizedApp(Widget child, {Locale locale = const Locale('zh')}) =>
    MaterialApp(
      theme: appTheme,
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: child),
    );

void main() {
  group('CampusRun professor accumulation & research mentor lock', () {
    test('knownProfessors and hasMetProfessor accumulate across terms', () {
      final run = CampusRun.fresh(306)
        ..enrolledCourseIds = ['CS101', 'MATH105'];
      final cs101Prof = run.instructor('CS101');
      final math105Prof = run.instructor('MATH105');

      expect(run.knownProfessors().keys, containsAll([cs101Prof.$2, math105Prof.$2]));
      expect(run.hasMetProfessor(cs101Prof.$2), isTrue);
      expect(run.hasMetProfessor('professor:${math105Prof.$2}'), isTrue);

      // Term rollover: move old courses to completedCourseIds and enroll in a new course.
      run.completedCourseIds.addAll(run.enrolledCourseIds);
      run.enrolledCourseIds = ['CS201'];
      final cs201Prof = run.instructor('CS201');

      final known = run.knownProfessors();
      expect(
        known.keys,
        containsAll([cs101Prof.$2, math105Prof.$2, cs201Prof.$2]),
      );
      expect(known[cs101Prof.$2]?.courses, contains('CS101'));
      expect(known[math105Prof.$2]?.courses, contains('MATH105'));
      expect(known[cs201Prof.$2]?.courses, contains('CS201'));
      expect(run.hasMetProfessor(cs101Prof.$2), isTrue);
      expect(run.hasMetProfessor(math105Prof.$2), isTrue);
      expect(run.hasMetProfessor(cs201Prof.$2), isTrue);
    });

    test('research action binds mentorName and restricts emailing to single mentor',
        () {
      final run = CampusRun.fresh(404)
        ..enrolledCourseIds = ['CS101', 'MATH105']
        ..energy = 80;
      final cs101Prof = run.instructor('CS101');
      final math105Prof = run.instructor('MATH105');

      expect(run.hasStartedResearch, isFalse);
      expect(run.researchMentorKey, isNull);
      expect(run.canEmailProfessor(cs101Prof.$2), isTrue);
      expect(run.canEmailProfessor(math105Prof.$2), isTrue);

      final scene = DialogueScene(
        sceneId: 'test_research_bind',
        speakerNameEn: cs101Prof.$1,
        speakerNameZh: cs101Prof.$2,
        linesEn: const ['Let us review your research notes.'],
        linesZh: const ['来看看你这周的科研笔记。'],
        expressionTag: 'focused',
        choices: [
          DialogueChoice(
            choiceId: 'discuss',
            labelEn: 'Discuss experiment plan',
            labelZh: '讨论实验方案',
            resultTextEn: 'Plan confirmed.',
            resultTextZh: '方案敲定了。',
          ),
        ],
      );

      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'research',
          scene: scene,
          choice: scene.choices.first,
          sceneSource: 'research',
          contact: CampusEncounterContact(
            id: 'professor:${cs101Prof.$2}',
            bond: CampusBond.mentor,
            name: cs101Prof,
          ),
        ),
      )!;

      expect(prepared.draft.mentorName, cs101Prof.$2);

      // Persist through JSON round-trip and mark research started.
      final restored = CampusRun.fromJson(prepared.draft.toJson())
        ..counters.researchActionCount = 1;
      expect(restored.hasStartedResearch, isTrue);
      expect(restored.researchMentorKey, cs101Prof.$2);
      expect(restored.canEmailProfessor(cs101Prof.$2), isTrue);
      expect(restored.canEmailProfessor('professor:${cs101Prof.$2}'), isTrue);
      expect(restored.canEmailProfessor(math105Prof.$2), isFalse);
      expect(restored.canEmailProfessor('professor:${math105Prof.$2}'), isFalse);
    });

    test(
        'paper chain, professor:@active, and officeMap stay bound to research mentor across term rollover',
        () {
      final run = CampusRun.fresh(709)
        ..completedCourseIds.add('CS101')
        ..enrolledCourseIds = ['MATH105'];
      final mentorProf = run.instructor('CS101');
      final newTermProf = run.instructor('MATH105');
      expect(mentorProf.$2, isNot(newTermProf.$2));

      run
        ..mentorName = mentorProf.$2
        ..counters.researchActionCount = 2;

      final expectedContactId = 'professor:${mentorProf.$2}';
      expect(run.researchMentorKey, mentorProf.$2);
      expect(run.canEmailProfessor(mentorProf.$2), isTrue);
      expect(run.canEmailProfessor(newTermProf.$2), isFalse);

      // Paper chain scenes with professor:@active bind to the locked mentor.
      for (final storyId in const ['acad:paperDraft', 'acad:paperReply']) {
        final scene = approvedCampusEventsById[storyId]!.dialogueFor(run);
        expect(scene.contactId, expectedContactId);
        expect(scene.speakerNameZh, mentorProf.$2);
        expect(scene.speakerNameEn, mentorProf.$1);
        for (final choice in scene.choices) {
          expect(choice.requiredContactId, expectedContactId);
        }
      }

      // Event contact lookup for professor:@active resolves to the same mentor.
      final contact = campusContactById(run, 'professor:@active');
      expect(contact.id, expectedContactId);
      expect(contact.name.$2, mentorProf.$2);

      // Regular dialogue scene using professor:@active (officeMap) stays bound to mentor.
      final officeScene = resolvePostAnimationDialogue(
        run,
        'officeMap',
        includeIfRoutes: false,
        includeMilestones: false,
        includeStageOne: false,
      );
      expect(officeScene.contactId, expectedContactId);
      expect(officeScene.speakerNameZh, mentorProf.$2);
    });

    test(
        'direct professor visit records lastProfessorVisitWeek, locks all professors for the week, and resets next week',
        () {
      final run = CampusRun.fresh(812)
        ..enrolledCourseIds = ['CS101', 'MATH105']
        ..energy = 80;
      final mentorProf = run.instructor('CS101');
      final otherProf = run.instructor('MATH105');
      expect(mentorProf.$2, isNot(otherProf.$2));

      // Before research starts, both professors are emailable.
      expect(run.hasVisitedProfessorThisWeek, isFalse);
      expect(run.canEmailProfessor(mentorProf.$2), isTrue);
      expect(run.canEmailProfessor(otherProf.$2), isTrue);

      // Bind research mentor and start research so otherProf is mentor-locked.
      run
        ..mentorName = mentorProf.$2
        ..counters.researchActionCount = 1;
      expect(run.isProfessorMentorLocked(mentorProf.$2), isFalse);
      expect(run.isProfessorMentorLocked(otherProf.$2), isTrue);
      expect(run.canEmailProfessor(mentorProf.$2), isTrue);
      expect(run.canEmailProfessor(otherProf.$2), isFalse);

      final scene = DialogueScene(
        sceneId: 'test_weekly_professor_visit',
        speakerNameEn: mentorProf.$1,
        speakerNameZh: mentorProf.$2,
        linesEn: const ['Thanks for stopping by office hours.'],
        linesZh: const ['欢迎来答疑时间聊聊。'],
        expressionTag: 'neutral',
        choices: [
          DialogueChoice(
            choiceId: 'ask',
            labelEn: 'Ask about this week\'s problem set',
            labelZh: '请教本周作业思路',
            resultTextEn: 'The explanation cleared things up.',
            resultTextZh: '听完思路清晰了很多。',
          ),
        ],
      );

      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'study',
          scene: scene,
          choice: scene.choices.first,
          sceneSource: 'study',
          pendingTargetContactId: 'professor:${mentorProf.$2}',
          contact: CampusEncounterContact(
            id: 'professor:${mentorProf.$2}',
            bond: CampusBond.mentor,
            name: mentorProf,
          ),
        ),
      )!;

      // Visiting a professor locks ALL professors (including the bound mentor) this week.
      expect(
        prepared.draft.counters.lastProfessorVisitWeek,
        prepared.draft.totalWeekPlayed,
      );
      expect(prepared.draft.hasVisitedProfessorThisWeek, isTrue);
      expect(prepared.draft.canEmailProfessor(mentorProf.$2), isFalse);
      expect(
        prepared.draft.canEmailProfessor('professor:${mentorProf.$2}'),
        isFalse,
      );
      expect(prepared.draft.canEmailProfessor(otherProf.$2), isFalse);

      // Persists across JSON round-trip and re-enables eligible professors next week.
      final restored = CampusRun.fromJson(prepared.draft.toJson());
      expect(
        restored.counters.lastProfessorVisitWeek,
        prepared.draft.totalWeekPlayed,
      );
      expect(restored.hasVisitedProfessorThisWeek, isTrue);
      expect(restored.canEmailProfessor(mentorProf.$2), isFalse);

      restored.totalWeekPlayed += 1;
      expect(restored.hasVisitedProfessorThisWeek, isFalse);
      expect(restored.canEmailProfessor(mentorProf.$2), isTrue);
      expect(restored.canEmailProfessor(otherProf.$2), isFalse);

      // Before research starts, advancing the week re-enables all known professors.
      final preResearch = CampusRun.fresh(813)
        ..enrolledCourseIds = ['CS101', 'MATH105'];
      final profA = preResearch.instructor('CS101');
      final profB = preResearch.instructor('MATH105');
      preResearch.counters.lastProfessorVisitWeek = preResearch.totalWeekPlayed;
      expect(preResearch.hasVisitedProfessorThisWeek, isTrue);
      expect(preResearch.canEmailProfessor(profA.$2), isFalse);
      expect(preResearch.canEmailProfessor(profB.$2), isFalse);

      preResearch.totalWeekPlayed += 1;
      expect(preResearch.hasVisitedProfessorThisWeek, isFalse);
      expect(preResearch.canEmailProfessor(profA.$2), isTrue);
      expect(preResearch.canEmailProfessor(profB.$2), isTrue);
    });
  });

  group('CampusNetworkSheet invite placement & research mentor lock UI', () {
    testWidgets(
        'classmate Message button is directly visible at top of collapsed card and not duplicated on expand',
        (tester) async {
      final run = CampusRun.fresh(306)
        ..socialNetwork['roommate'] =
            CampusNetworkNode(level: 1, familiarityPoints: 10)
        ..studentHistory['roommate'] = [];
      String? invitedId;

      await tester.pumpWidget(_localizedApp(
        CampusNetworkSheet(
          run: run,
          onInvite: (id, name, isProf) => invitedId = id,
        ),
      ));
      await tester.pumpAndSettle();

      final inviteFinder = find.byKey(const ValueKey('campus-invite-roommate'));
      expect(inviteFinder, findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.text('发消息'), findsNothing);
      expect(find.text('Message'), findsNothing);
      final inviteButton = tester.widget<IconButton>(inviteFinder);
      expect(inviteButton.tooltip, '发消息');
      expect(
        find.descendant(
          of: inviteFinder,
          matching: find.byIcon(Icons.chat_bubble_outline_rounded),
        ),
        findsOneWidget,
      );

      final roommateName = run.classmateName('roommate').$2;
      final buttonLeft = tester.getTopLeft(inviteFinder).dx;
      final nameRight = tester.getTopRight(find.text(roommateName)).dx;
      expect(buttonLeft, greaterThan(nameRight));

      await tester.tap(inviteFinder);
      await tester.pumpAndSettle();
      expect(invitedId, 'roommate');

      // Expanding the card does not duplicate the invite button.
      await tester.tap(find.text(roommateName));
      await tester.pumpAndSettle();
      expect(inviteFinder, findsOneWidget);
    });

    testWidgets(
        'faculty tab retains previous-term professors, puts research mentor first, and locks other professors',
        (tester) async {
      final run = CampusRun.fresh(512)
        ..completedCourseIds.add('CS101')
        ..enrolledCourseIds = ['MATH105'];
      final oldProf = run.instructor('CS101');
      final newProf = run.instructor('MATH105');

      // Bind research mentor to the second professor (newProf) and start research.
      run
        ..mentorName = newProf.$2
        ..counters.researchActionCount = 1;

      final invited = <String>[];
      await tester.pumpWidget(_localizedApp(
        CampusNetworkSheet(
          run: run,
          onInvite: (id, name, isProf) => invited.add(id),
        ),
      ));
      await tester.pumpAndSettle();

      // Switch to Faculty tab.
      await tester.tap(find.text('教授'));
      await tester.pumpAndSettle();

      final mentorCard = find.byKey(ValueKey('campus-professor-${newProf.$2}'));
      final otherCard = find.byKey(ValueKey('campus-professor-${oldProf.$2}'));
      expect(mentorCard, findsOneWidget);
      expect(otherCard, findsOneWidget);

      // Research mentor is sorted first and tagged as Mentor.
      expect(
        tester.getTopLeft(mentorCard).dy,
        lessThan(tester.getTopLeft(otherCard).dy),
      );
      expect(
        find.descendant(
          of: mentorCard,
          matching: find.widgetWithText(CampusRoleBadge, 'Mentor'),
        ),
        findsOneWidget,
      );

      // Mentor email button is visible without expanding, pure-icon, and enabled.
      final mentorButtonFinder =
          find.byKey(ValueKey('campus-invite-professor:${newProf.$2}'));
      final otherButtonFinder =
          find.byKey(ValueKey('campus-invite-professor:${oldProf.$2}'));
      expect(mentorButtonFinder, findsOneWidget);
      expect(otherButtonFinder, findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.text('发邮件'), findsNothing);
      expect(find.text('Email'), findsNothing);

      final mentorButton = tester.widget<IconButton>(mentorButtonFinder);
      final otherButton = tester.widget<IconButton>(otherButtonFinder);
      expect(mentorButton.onPressed, isNotNull);
      expect(mentorButton.tooltip, '发邮件');
      expect(otherButton.onPressed, isNull);
      expect(
        find.descendant(
          of: mentorButtonFinder,
          matching: find.byIcon(Icons.mail_outline_rounded),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: otherButtonFinder,
          matching: find.byIcon(Icons.lock_outline_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: otherCard, matching: find.text('仅限科研导师')),
        findsNothing,
      );

      // Tapping mentor button triggers invite; tapping locked button does nothing.
      await tester.tap(otherButtonFinder);
      await tester.pumpAndSettle();
      expect(invited, isEmpty);

      await tester.tap(mentorButtonFinder);
      await tester.pumpAndSettle();
      expect(invited, ['professor:${newProf.$2}']);
    });

    testWidgets(
        'people invite sheet disables non-mentor professor rows after research starts',
        (tester) async {
      final run = CampusRun.fresh(618)
        ..enrolledCourseIds = ['CS101', 'MATH105'];
      final mentorProf = run.instructor('CS101');
      final otherProf = run.instructor('MATH105');
      run
        ..mentorName = mentorProf.$2
        ..memories.add('roguelike:research');

      final invited = <String>[];
      await tester.pumpWidget(_localizedApp(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showCampusPeopleInviteSheet(
              context,
              readClassmates: (_) => const [],
              readProfessors: (_) => [
                (
                  id: mentorProf.$2,
                  name: mentorProf.$2,
                  role: 'Mentor',
                  canEmail: run.canEmailProfessor(mentorProf.$2),
                ),
                (
                  id: otherProf.$2,
                  name: otherProf.$2,
                  role: 'MATH105',
                  canEmail: run.canEmailProfessor(otherProf.$2),
                ),
              ],
              readRun: () => run,
              readAppearance: () => const CampusAppearance(),
              onInvite: ({
                required targetId,
                required displayName,
                required isProfessor,
                required isCrush,
              }) =>
                  invited.add(targetId),
              onCustomize: (id,
                      {name, role, lookName, isCrush, sprite}) async =>
                  false,
            ),
            child: const Text('Open'),
          ),
        ),
      ));

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final mentorRow =
          find.byKey(ValueKey('campus-invite-professor-${mentorProf.$2}'));
      final otherRow =
          find.byKey(ValueKey('campus-invite-professor-${otherProf.$2}'));
      expect(mentorRow, findsOneWidget);
      expect(otherRow, findsOneWidget);
      expect(
        find.descendant(
          of: otherRow,
          matching: find.byIcon(Icons.lock_outline_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('仅限科研导师'), findsNothing);

      await tester.tap(otherRow);
      await tester.pumpAndSettle();
      expect(invited, isEmpty);

      await tester.tap(mentorRow);
      await tester.pumpAndSettle();
      expect(invited, [mentorProf.$2]);
      expect(find.text('发邮件'), findsNothing);
      expect(find.text('Email'), findsNothing);
    });

    testWidgets(
        'edit and message icon buttons never overlap subtitle or title at 360px with 1.3x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final run = CampusRun.fresh(306);
      run
        ..enrolledCourseIds = ['CS101', 'MATH105']
        ..socialNetwork['maya'] =
            CampusNetworkNode(level: 1, familiarityPoints: 10)
        ..studentHistory['maya'] = [
          CampusRelationshipEpisode(
            id: 'peer:maya',
            bond: CampusBond.friendship,
            contact: run.classmateName('maya'),
            title: const ('Study together', '一起学习'),
            message: const ('Studied together.', '一起学习了。'),
            action: const ('Study', '学习'),
            success: const ('Studied well', '学得不错'),
            affinity: 3,
          ),
        ];
      final prof = run.instructor('CS101');
      final invited = <String>[];
      var renamed = false;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.3),
          ),
          child: _localizedApp(
            CampusNetworkSheet(
              run: run,
              onRename: (id, name) async {
                renamed = true;
                return true;
              },
              onInvite: (id, name, isProf) => invited.add(id),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final mayaCard = find.byKey(const ValueKey('campus-classmate-maya'));
      final mayaEdit = find.byKey(const ValueKey('campus-rename-maya'));
      final mayaInvite = find.byKey(const ValueKey('campus-invite-maya'));
      final mayaName = find.descendant(
        of: mayaCard,
        matching: find.text(run.classmateName('maya').$2),
      );
      final mayaSubtitle = find.descendant(
        of: mayaCard,
        matching: find.textContaining('1 次互动'),
      );

      expect(mayaEdit, findsOneWidget);
      expect(mayaInvite, findsOneWidget);
      expect(mayaName, findsOneWidget);
      expect(mayaSubtitle, findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.text('发消息'), findsNothing);
      expect(find.text('Message'), findsNothing);

      final editRect = tester.getRect(mayaEdit);
      final inviteRect = tester.getRect(mayaInvite);
      final titleRect = tester.getRect(mayaName);
      final subtitleRect = tester.getRect(mayaSubtitle);

      expect(editRect.overlaps(subtitleRect), isFalse);
      expect(editRect.overlaps(titleRect), isFalse);
      expect(editRect.overlaps(inviteRect), isFalse);
      expect(inviteRect.overlaps(subtitleRect), isFalse);

      // Tapping message icon triggers invite callback.
      await tester.tap(mayaInvite);
      await tester.pumpAndSettle();
      expect(invited, ['maya']);

      // Tapping edit icon opens editor and allows closing back to sheet.
      await tester.tap(mayaEdit);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsWidgets);
      Navigator.of(tester.element(find.byType(TextField).first)).pop();
      await tester.pumpAndSettle();
      expect(renamed, isFalse);

      // Switch to Faculty tab and verify professor card pure-icon & zero overlap.
      await tester.tap(find.text('教授'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final profId = 'professor:${prof.$2}';
      final profCard = find.byKey(ValueKey('campus-professor-${prof.$2}'));
      final profEdit = find.byKey(ValueKey('campus-rename-$profId'));
      final profInvite = find.byKey(ValueKey('campus-invite-$profId'));
      final profName = find.descendant(
        of: profCard,
        matching: find.text(prof.$2),
      );
      final profSubtitle = find.descendant(
        of: profCard,
        matching: find.textContaining('CS101'),
      );

      expect(profEdit, findsOneWidget);
      expect(profInvite, findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.text('发邮件'), findsNothing);
      expect(find.text('Email'), findsNothing);

      final profEditRect = tester.getRect(profEdit);
      final profInviteRect = tester.getRect(profInvite);
      final profTitleRect = tester.getRect(profName);
      final profSubtitleRect = tester.getRect(profSubtitle);

      expect(profEditRect.overlaps(profSubtitleRect), isFalse);
      expect(profEditRect.overlaps(profTitleRect), isFalse);
      expect(profEditRect.overlaps(profInviteRect), isFalse);
      expect(profInviteRect.overlaps(profSubtitleRect), isFalse);

      await tester.tap(profInvite);
      await tester.pumpAndSettle();
      expect(invited, ['maya', profId]);
    });

    testWidgets(
        'long names, role badges, affinity badges, and dual icon buttons never overlap on narrow 360px screen',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const longClassmateName = '林知行同学超长自定义备注姓名测试一二三四';
      const longProfName = 'Prof. Bartholomew Alexander Kensington III';
      final run = CampusRun.fresh(306);
      run
        ..enrolledCourseIds = ['CS101']
        ..contactNames['maya'] = longClassmateName
        ..contactRoles['maya'] = '实验室科研搭子'
        ..socialNetwork['maya'] =
            CampusNetworkNode(level: 3, familiarityPoints: 42)
        ..studentHistory['maya'] = [];
      final prof = run.instructor('CS101');
      final profId = 'professor:${prof.$2}';
      run.contactNames[profId] = longProfName;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.3),
          ),
          child: _localizedApp(
            CampusNetworkSheet(
              run: run,
              onRename: (id, name) async => true,
              onInvite: (id, name, isProf) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final mayaCard = find.byKey(const ValueKey('campus-classmate-maya'));
      final mayaEdit = find.byKey(const ValueKey('campus-rename-maya'));
      final mayaInvite = find.byKey(const ValueKey('campus-invite-maya'));
      final mayaName =
          find.descendant(of: mayaCard, matching: find.text(longClassmateName));
      final mayaBadge =
          find.descendant(of: mayaCard, matching: find.byType(CampusRoleBadge));
      final mayaAffinity =
          find.byKey(const ValueKey('contact-affinity-maya'));

      final editRect = tester.getRect(mayaEdit);
      final inviteRect = tester.getRect(mayaInvite);
      final nameRect = tester.getRect(mayaName);
      final badgeRect = tester.getRect(mayaBadge);
      final affinityRect = tester.getRect(mayaAffinity);

      expect(editRect.overlaps(inviteRect), isFalse);
      for (final btnRect in [editRect, inviteRect]) {
        expect(btnRect.overlaps(nameRect), isFalse);
        expect(btnRect.overlaps(badgeRect), isFalse);
        expect(btnRect.overlaps(affinityRect), isFalse);
      }

      // Switch to Faculty tab and check long professor name + badge + affinity + dual buttons.
      await tester.tap(find.text('教授'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final profCard = find.byKey(ValueKey('campus-professor-${prof.$2}'));
      final profEdit = find.byKey(ValueKey('campus-rename-$profId'));
      final profInvite = find.byKey(ValueKey('campus-invite-$profId'));
      final profName =
          find.descendant(of: profCard, matching: find.text(longProfName));
      final profBadge =
          find.descendant(of: profCard, matching: find.byType(CampusRoleBadge));
      final profAffinity =
          find.byKey(ValueKey('contact-affinity-$profId'));

      final profEditRect = tester.getRect(profEdit);
      final profInviteRect = tester.getRect(profInvite);
      final profNameRect = tester.getRect(profName);
      final profBadgeRect = tester.getRect(profBadge);
      final profAffinityRect = tester.getRect(profAffinity);

      expect(profEditRect.overlaps(profInviteRect), isFalse);
      for (final btnRect in [profEditRect, profInviteRect]) {
        expect(btnRect.overlaps(profNameRect), isFalse);
        expect(btnRect.overlaps(profBadgeRect), isFalse);
        expect(btnRect.overlaps(profAffinityRect), isFalse);
      }
    });

    testWidgets(
        'CampusNetworkSheet locks and grays out all professor cards when visited this week',
        (tester) async {
      final run = CampusRun.fresh(904)
        ..enrolledCourseIds = ['CS101', 'MATH105'];
      final mentorProf = run.instructor('CS101');
      final otherProf = run.instructor('MATH105');
      run
        ..mentorName = mentorProf.$2
        ..counters.researchActionCount = 1
        ..counters.lastProfessorVisitWeek = run.totalWeekPlayed;

      final invited = <String>[];
      await tester.pumpWidget(_localizedApp(
        CampusNetworkSheet(
          run: run,
          onInvite: (id, name, isProf) => invited.add(id),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('教授'));
      await tester.pumpAndSettle();

      for (final prof in [mentorProf, otherProf]) {
        final cardFinder = find.byKey(ValueKey('campus-professor-${prof.$2}'));
        final buttonFinder =
            find.byKey(ValueKey('campus-invite-professor:${prof.$2}'));
        expect(cardFinder, findsOneWidget);
        expect(buttonFinder, findsOneWidget);

        final card = tester.widget<Card>(
          find.descendant(of: cardFinder, matching: find.byType(Card)),
        );
        expect(card.color, surfaceCardMuted);

        final button = tester.widget<IconButton>(buttonFinder);
        expect(button.onPressed, isNull);
        expect(button.tooltip, '本周已找过教授');
        expect(
          find.descendant(
            of: buttonFinder,
            matching: find.byIcon(Icons.lock_outline_rounded),
          ),
          findsOneWidget,
        );

        await tester.tap(buttonFinder);
        await tester.pumpAndSettle();
      }
      expect(invited, isEmpty);
    });

    testWidgets(
        'people invite sheet locks and grays out all professor rows when visited this week',
        (tester) async {
      final run = CampusRun.fresh(905)
        ..enrolledCourseIds = ['CS101', 'MATH105'];
      final profA = run.instructor('CS101');
      final profB = run.instructor('MATH105');
      run.counters.lastProfessorVisitWeek = run.totalWeekPlayed;

      final invited = <String>[];
      await tester.pumpWidget(_localizedApp(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showCampusPeopleInviteSheet(
              context,
              readClassmates: (_) => const [],
              readProfessors: (_) => [
                (
                  id: profA.$2,
                  name: profA.$2,
                  role: 'CS101',
                  canEmail: run.canEmailProfessor(profA.$2),
                ),
                (
                  id: profB.$2,
                  name: profB.$2,
                  role: 'MATH105',
                  canEmail: run.canEmailProfessor(profB.$2),
                ),
              ],
              readRun: () => run,
              readAppearance: () => const CampusAppearance(),
              onInvite: ({
                required targetId,
                required displayName,
                required isProfessor,
                required isCrush,
              }) =>
                  invited.add(targetId),
              onCustomize: (id,
                      {name, role, lookName, isCrush, sprite}) async =>
                  false,
            ),
            child: const Text('Open'),
          ),
        ),
      ));

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      for (final prof in [profA, profB]) {
        final rowFinder =
            find.byKey(ValueKey('campus-invite-professor-${prof.$2}'));
        expect(rowFinder, findsOneWidget);

        final material = tester.widget<Material>(rowFinder);
        expect(material.color, surfaceCardMuted);

        final lockIconFinder = find.descendant(
          of: rowFinder,
          matching: find.byIcon(Icons.lock_outline_rounded),
        );
        expect(lockIconFinder, findsOneWidget);

        final tooltip = tester.widget<Tooltip>(
          find.ancestor(of: lockIconFinder, matching: find.byType(Tooltip)),
        );
        expect(tooltip.message, '本周已找过教授');

        await tester.tap(rowFinder);
        await tester.pumpAndSettle();
      }
      expect(invited, isEmpty);
    });
  });
}
