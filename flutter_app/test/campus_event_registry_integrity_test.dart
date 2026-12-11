import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:flutter/material.dart';

import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/events/scheduled_story.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('a duplicate enrolled ID does not schedule the same course twice', () {
    final run = CampusRun.fresh(306)
      ..enrolledCourseIds = ['CS101', 'CS101', 'MATH105'];
    expect(CampusWeeklyClassEngine.majorCourses(run), ['CS101', 'MATH105']);
    final restored = CampusRun.fromJson(run.toJson());
    expect(restored.enrolledCourseIds, ['CS101', 'MATH105']);
  });

  test('all six Workshop themes remain reachable from real action entries', () {
    final selected = <String, Set<String>>{};
    for (final (action, source) in
        [('class', 'gcc'), ('life', 'baySunset'), ('research', 'lab')]) {
      selected[action] = {
        for (var seed = 0; seed < 100; seed++)
          if (selectApprovedCampusEvent(action == 'research' ? (CampusRun.fresh(seed)..memories.add('lab:joined')) : CampusRun.fresh(seed), action,
                  sceneSource: source)
              case final event? when event.workshop)
            event.id,
      };
    }
    expect(selected['class'], {'workshop:code', 'workshop:reading', 'workshop:interview'});
    expect(selected['life'], {'workshop:film', 'workshop:photo'});
    expect(selected['research'], {'workshop:research'});
  });

  test('research outputs require lab membership and project work in causal order', () {
    final fresh = CampusRun.fresh(306)..week = 6;
    expect(approvedClubFlow.contains('acad:algoRelay'), isTrue);
    expect(approvedResearchFlow.contains('acad:algoRelay'), isFalse);
    expect(approvedResearchFlow.contains('acad:mathModel'), isTrue);
    expect(isApprovedEventUnlockedForWeek(fresh, 'workshop:research'), isFalse);
    expect(isApprovedEventUnlockedForWeek(fresh, 'acad:srsPoster'), isFalse);
    expect(isApprovedEventUnlockedForWeek(fresh, 'acad:ballroomConference'), isFalse);
    expect(isApprovedEventUnlockedForWeek(fresh, 'acad:cctTheaterTalk'), isFalse);
    expect(isApprovedEventUnlockedForWeek(fresh, 'acad:makerShow'), isFalse);
    expect(nextApprovedPaperEvent(fresh), isNull);

    final soloProject = CampusRun.fresh(306)
      ..week = 6
      ..roguelikeCounters['researchActionCount'] = 1;
    expect(isApprovedEventUnlockedForWeek(soloProject, 'acad:makerShow'), isTrue);
    expect(isApprovedEventUnlockedForWeek(soloProject, 'acad:srsPoster'), isFalse);
    expect(isApprovedEventUnlockedForWeek(soloProject, 'acad:ballroomConference'), isFalse);
    expect(soloProject.researchMentorKey, isNull);
    expect(campusEventTitles['desk']?.$2, '跑一组实验');

    final joinedOnly = CampusRun.fresh(306)
      ..week = 6
      ..memories.add('lab:joined');
    expect(isApprovedEventUnlockedForWeek(joinedOnly, 'workshop:research'), isTrue);
    expect(nextApprovedPaperEvent(joinedOnly), isNull);
    expect(isApprovedEventUnlockedForWeek(joinedOnly, 'acad:srsPoster'), isFalse);
    expect(isApprovedEventUnlockedForWeek(joinedOnly, 'acad:ballroomConference'), isFalse);
    expect(isApprovedEventUnlockedForWeek(joinedOnly, 'acad:cctTheaterTalk'), isFalse);

    final joinedWithProject = CampusRun.fresh(306)
      ..week = 6
      ..memories.addAll(['lab:joined', 'lab:baseline'])
      ..roguelikeCounters['researchActionCount'] = 2;
    expect(nextApprovedPaperEvent(joinedWithProject), isNotNull);
    expect(isApprovedEventUnlockedForWeek(joinedWithProject, 'acad:srsPoster'), isTrue);
    expect(isApprovedEventUnlockedForWeek(joinedWithProject, 'acad:ballroomConference'), isTrue);
    expect(isApprovedEventUnlockedForWeek(joinedWithProject, 'acad:cctTheaterTalk'), isTrue);
  });

  test('reopening the same workshop only records one scene visit per week', () {
    final run = CampusRun.fresh(306);
    final event = approvedCampusEventsById['workshop:code']!;
    final scene = event.sceneKeyFor(run);
    recordApprovedCampusVisit(run, event, 'life', scene);
    expect(event.sceneKeyFor(run), scene);
    recordApprovedCampusVisit(run, event, 'life', scene);
    expect(run.sceneSeenCount(event.id), 1);
    expect(run.sceneSeenCount(scene), 1);
    expect(event.sceneKeys.where((key) => run.sceneSeenCount(key) > 0), [scene]);
  });

  test('registry keeps scene keys, copy, and preserved event populations', () {
    final registry = campusEventRegistry;
    final run = CampusRun.fresh(306);
    expect(registry.byId.length, campusExtraEvents.length + approvedCampusEvents.length);
    for (final e in campusExtraEvents) {
      final registered = registry.byId[e.id]!;
      expect(registered, same(e));
      expect(e.dialogue.sceneId, e.id);
      expect(campusSceneRegistry.containsKey(e.id), isTrue, reason: e.id);
      final resolved = registered.dialogueFor(run);
      expect(resolved.toJson(), e.dialogueFor(run).toJson());
    }
    for (final e in approvedCampusEvents) {
      final registered = registry.byId[e.id]!;
      expect(registered, same(e));
      expect(registered.location, e.location);
      expect(registered.dialogueFor(run).toJson(), e.dialogueFor(run).toJson());
    }
  });

  test('every story dialogue choice resolves cleanly and avoids base drawer hijack on outcome switches', () {
    final run = CampusRun.fresh(306);
    for (final story in campusEventRegistry.byId.values) {
      final scene = story.dialogueFor(run);
      final keys = story is ScheduledCampusStory ? story.sceneKeys : [story.id];
      for (final key in keys) {
        final entry = CampusTask(key, story.title, ('', ''), 'life', 0, 0);
        final task = story is ScheduledCampusStory
            ? entry
            : campusVisualTaskForDialogue(entry, scene.sceneId);
        final baseSpec = campusSceneForDialogue(task, scene);
        for (final choice in scene.choices) {
          final outcomeSpec = campusResolveDialogueScene(
            task,
            scene,
            choiceId: choice.choiceId,
          );
          final switched = outcomeSpec.setting != baseSpec.setting ||
              outcomeSpec.activity != baseSpec.activity ||
              outcomeSpec.act != baseSpec.act;
          if (switched) {
            expect(
              campusUsesAuthoredSceneDrawerForSpec(task.visualKey, outcomeSpec),
              isFalse,
              reason:
                  'Outcome choice "${choice.choiceId}" on "${story.id}" ($key) switched scene but was hijacked by base authored drawer.',
            );
          }
        }
      }
    }

    // Explicit guard: moving dorm_voiceover_noise to another venue must not
    // lock rendering back to its pre-choice _recordingInterrupted drawer.
    final dormBase = campusSceneRegistry['dorm_voiceover_noise']!;
    expect(
      campusUsesAuthoredSceneDrawerForSpec('dorm_voiceover_noise', dormBase),
      isTrue,
    );
    const movedClassroom = CampusSceneSpec(
      CampusSetting.seminarRoom,
      CampusSceneActivity.record,
      EventAct.repair,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Recording partner', '配音搭档'),
      playback: CampusScenePlayback.pingPong,
    );
    expect(
      campusUsesAuthoredSceneDrawerForSpec(
        'dorm_voiceover_noise',
        movedClassroom,
      ),
      isFalse,
    );
  });

  for (final story in campusEventRegistry.byId.values) {
    final keys = story is ScheduledCampusStory ? story.sceneKeys : [story.id];
    for (final key in keys) {
      testWidgets('authored cast reaches the painter: ${story.id} · $key', (tester) async {
      final run = CampusRun.fresh(306);
      final scene = story.dialogueFor(run);
      final entry = CampusTask(key, story.title, ('', ''), 'life', 0, 0);
      final task = story is ScheduledCampusStory
          ? entry
          : campusVisualTaskForDialogue(entry, scene.sceneId);
      final spec = campusSceneSpec(task);
      final partner = campusResolveStoryCast(run, scene, story.cast,
          isSolo: spec.isSolo);
      final style = partner == null ? null : campusPersonStyle(run, partner.styleKey);
      await tester.pumpWidget(MaterialApp(
        home: Center(child: SizedBox(width: 300, height: 128,
          child: CampusLiveEventViewport(
            task: task, spec: spec, appearance: const CampusAppearance(),
            npc: style, requirePairedCast: true, solo: spec.isSolo,
          ),
        )),
      ));
      var partnerPainted = false;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 240));
        expect(tester.takeException(), isNull);
        final dynamic painter = tester.widget<CustomPaint>(find.descendant(
          of: find.byType(CampusLiveEventViewport), matching: find.byType(CustomPaint)
        ).last).painter;
        partnerPainted |= (painter.paintedResolvedPartnerCount as int) > 0;
      }
      expect(partnerPainted, !spec.isSolo);
      });
    }
  }
}
