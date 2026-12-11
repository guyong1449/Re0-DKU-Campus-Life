import 'package:dku_amcs_os_simulator/domain/engine/campus_character_rosters.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_social.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_lifecycle_handler.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_social_handler.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_npc_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Same-gender roommate hard constraint', () {
    test(
        'initial and random dynamic roommates always match player gender across seeds',
        () {
      for (final gender in const ['woman', 'man']) {
        final expectedWoman = gender == 'woman';
        for (var seed = 1; seed <= 30; seed++) {
          final run = CampusRun.fresh(seed)
            ..gender = gender
            ..roommateBySession[1] = 'roommate';

          // Session 1 initial roommate
          expect(run.activeRoommateId, 'roommate');
          expect(run.classmateIsWoman('roommate'), expectedWoman,
              reason: 'initial roommate gender mismatch ($gender, seed $seed)');
          expect(run.contactIsWoman('roommate'), expectedWoman);
          final initialStyle = campusPersonStyle(run, 'contact-roommate');
          expect(initialStyle.isWoman, expectedWoman);
          expect(initialStyle.portrait?.isWoman, expectedWoman);

          // Sessions 2..10 random new roommates
          final seenNamesEn = <String>{run.classmateName('roommate').$1};
          for (var session = 2; session <= 10; session++) {
            run.sessionIndex = session;
            run.totalWeekPlayed = (session - 1) * 6 + 1;
            run.weekInSession = 1;
            final assigned = run.bindRoommateForSession(
              session: session,
              randomNew: true,
            );
            expect(CampusClassmateRoster.isDynamicRoommateSlot(assigned), isTrue);
            expect(run.activeRoommateId, assigned);
            expect(run.hasMetClassmate(assigned), isTrue);
            expect(run.socialNetwork.containsKey(assigned), isTrue);
            expect(run.classmateIsWoman(assigned), expectedWoman,
                reason:
                    'dynamic roommate $assigned gender mismatch ($gender, seed $seed)');
            expect(run.contactIsWoman(assigned), expectedWoman);

            final style = campusPersonStyle(run, 'contact-$assigned');
            expect(style.isWoman, expectedWoman);
            expect(style.portrait?.isWoman, expectedWoman);
            expect(style.staffRole, 'roommate');

            final nameEn = run.classmateName(assigned).$1;
            expect(seenNamesEn.add(nameEn), isTrue,
                reason: 'duplicate roommate name $nameEn on seed $seed');
          }
        }
      }
    });
  });

  group('New-semester roommate selection UI', () {
    testWidgets(
        'shows only same-gender friends + random option in Session 2 and submits chosen roommate',
        (tester) async {
      final wasMuted = CampusAudio.muted;
      CampusAudio.mutedNotifier.value = true;
      addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final run = CampusRun.fresh(306)
        ..gender = 'woman'
        ..sessionIndex = 2
        ..totalWeekPlayed = 7
        ..weekInSession = 1
        ..enrolledCourseIds = ['MATH105', 'EAP101A']
        ..counters.actionSlot = 1
        ..counters.courseSelectionRequired = true
        ..roommateBySession[1] = 'roommate';

      for (final slot in CampusClassmateRoster.canonicalSlots) {
        run.socialNetwork.putIfAbsent(
          slot,
          () => CampusNetworkNode(level: 2, familiarityPoints: 20),
        );
      }

      final sameSexFriend = CampusClassmateRoster.canonicalSlots.firstWhere(
        (id) => id != 'roommate' && run.contactIsWoman(id) == true,
      );
      final oppositeFriend = CampusClassmateRoster.canonicalSlots.firstWhere(
        (id) => id != 'roommate' && run.contactIsWoman(id) == false,
      );

      String? submittedRoommateId;
      bool? submittedRandom;
      List<String>? submittedCourses;

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: appTheme,
        home: Scaffold(
          body: CampusCourseSelectionPanel(
            run: run,
            majorId: run.majorId,
            sessionIndex: run.sessionIndex,
            initialCourseIds: run.enrolledCourseIds,
            onComplete: (ids) async {
              submittedCourses = ids;
            },
            onCompleteWithRoommate: (
              ids, {
              String? roommateId,
              bool randomNewRoommate = false,
            }) async {
              submittedCourses = ids;
              submittedRoommateId = roommateId;
              submittedRandom = randomNewRoommate;
            },
          ),
        ),
      ));
      await tester.pump();

      expect(find.byKey(const ValueKey('session-roommate-selector')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('session-roommate-option-roommate')),
          findsOneWidget);
      expect(
          find.byKey(ValueKey('session-roommate-option-$sameSexFriend')),
          findsOneWidget);
      expect(
          find.byKey(ValueKey('session-roommate-option-$oppositeFriend')),
          findsNothing);
      expect(find.byKey(const ValueKey('session-roommate-option-random')),
          findsOneWidget);

      // Select same-sex friend and confirm.
      await tester.tap(
          find.byKey(ValueKey('session-roommate-option-$sameSexFriend')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('session-course-confirm')));
      await tester.pump();

      expect(submittedCourses, isNotEmpty);
      expect(submittedRoommateId, sameSexFriend);
      expect(submittedRandom, isFalse);

      // Now select random new roommate and confirm.
      await tester
          .tap(find.byKey(const ValueKey('session-roommate-option-random')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('session-course-confirm')));
      await tester.pump();

      expect(submittedRoommateId, isNull);
      expect(submittedRandom, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
