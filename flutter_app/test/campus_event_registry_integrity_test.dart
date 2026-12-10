import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:flutter/material.dart';

import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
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
          if (selectApprovedCampusEvent(CampusRun.fresh(seed), action,
                  sceneSource: source)
              case final event? when event.workshop)
            event.id,
      };
    }
    expect(selected['class'], {'workshop:code', 'workshop:reading', 'workshop:interview'});
    expect(selected['life'], {'workshop:film', 'workshop:photo'});
    expect(selected['research'], {'workshop:research'});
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
