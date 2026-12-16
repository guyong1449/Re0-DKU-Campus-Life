import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_presentation.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (slot, key, setting) in const [
    ('che', 'peerInvite', CampusSetting.cafe),
    ('maya', 'firstMeet:genEd', CampusSetting.seminarRoom),
    ('he', 'firstMeet:libraryAtrium', CampusSetting.atrium),
    ('yan', 'firstMeet:dayuBayLawn', CampusSetting.lake),
  ]) {
    testWidgets('first meeting with $slot opens the authored venue',
        (tester) async {
      final previousMute = CampusAudio.muted;
      CampusAudio.mutedNotifier.value = true;
      addTearDown(() => CampusAudio.mutedNotifier.value = previousMute);
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final run = CampusRun(306, demo: true, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..weekInSession = 3
        ..energy = 50
        ..enrolledCourseIds = ['CS101'];
      await tester.pumpWidget(MaterialApp(
        home: CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          onHome: () {},
          onDiscoverScene: (_, __, ___, ____, _____) async => true,
          onSettleAction: (_, __, ___, ____) async => emptyCampusActionMetrics,
          onWeekendShopPromptSeen: (_) async => true,
        ),
      ));
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await tester.pump(const Duration(milliseconds: 350));
      }

      await tap(find.byKey(const ValueKey('activity-area-tab-social')));
      await tap(
          find.byKey(ValueKey('weekly-action-card-social-peerInvite:$slot')));
      final enter = find.widgetWithText(FilledButton, 'Enter');
      expect(enter, findsOneWidget);
      // The 150 ms double-tap guard uses DateTime.now(), not the pump clock.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 175)));
      await tap(enter);
      await tester.pump(const Duration(milliseconds: 350));

      final event = find.byKey(const ValueKey('campus-active-event'));
      expect(event, findsOneWidget);
      final scene = find.descendant(
        of: event,
        matching: find.byType(CampusLiveEventViewport),
      );
      expect(scene, findsOneWidget);
      final viewport = tester.widget<CampusLiveEventViewport>(scene);
      expect(viewport.task.visualKey, key);
      expect(viewport.spec?.setting, setting);
      expect(viewport.npc, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }

  for (final id in const [
    'outing:gardenWalk',
    'outing:poolSwim',
    'outing:pianoRoom',
    'outing:galleryTour',
  ]) {
    testWidgets('an invitation to $id keeps its scene and draws the friend',
        (tester) async {
      final run = CampusRun.fresh(306);
      const friend = 'maya';
      final friendKey = campusContactById(run, friend).styleKey;
      final presenter = CampusDashboardScenePresentation(
        run: () => run,
        sceneSession: CampusDashboardSceneSession((_) {}),
        weekSession: CampusDashboardWeekSession(),
      );
      final story = approvedCampusEventsById[id]!;
      final scene = story.dialogueFor(run);
      final sceneKey = story.sceneKeyFor(run);
      final task = CampusTask(
        sceneKey,
        story.title,
        ('', ''),
        'life',
        1,
        1,
        sceneSource: sceneKey,
        sceneKey: sceneKey,
      );
      CampusDashboardActiveScene active(String? target) =>
          CampusDashboardActiveScene.action(
            task: task,
            dialogue: scene,
            actionId: 'life',
            occurrence: 1,
            targetContactId: target,
          );

      final base = presenter.eventPresentation(active(null));
      final invitation = active(friend);
      final opening = presenter.eventPresentation(invitation);
      final result = presenter.eventPresentation(invitation,
          choiceId: scene.choices.first.choiceId);
      expect(result.visualTask.visualKey, sceneKey);
      expect(result.spec.isSolo, isFalse);
      expect(opening.spec.setting, base.spec.setting);
      final guided = id == 'outing:galleryTour';
      if (guided) {
        expect(result.contact?.styleKey, base.contact!.styleKey);
        expect(result.guest?.styleKey, friendKey);
      } else {
        expect(base.spec.isSolo, isTrue);
        expect(result.contact?.styleKey, friendKey);
        expect(result.guest, isNull);
      }

      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox(
            width: 300,
            height: 128,
            child: CampusLiveEventViewport(
              task: result.visualTask,
              spec: result.spec,
              appearance: const CampusAppearance(),
              npc: result.style,
              guest: result.guest == null
                  ? null
                  : campusPersonStyle(run, friendKey),
              requirePairedCast: true,
            ),
          ),
        ),
      ));
      var paintedCast = false;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 240));
        final dynamic painter = tester
            .widget<CustomPaint>(find
                .descendant(
                  of: find.byType(CampusLiveEventViewport),
                  matching: find.byType(CustomPaint),
                )
                .last)
            .painter;
        paintedCast |= (painter.paintedResolvedPartnerCount as int) > 0 &&
            (!guided || (painter.paintedNonPlayerCount as int) >= 2);
      }
      expect(paintedCast, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
