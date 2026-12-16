import 'dart:convert';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart'
    show CampusTask;
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_presentation.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_faculty_directory.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final faculty =
      CampusFacultyDirectory.all.firstWhere((p) => p.nameEn != p.nameZh);
  final id = 'professor:${faculty.nameZh}';
  final alias = 'professor:${faculty.nameEn}';

  CampusRun enrolled() => CampusRun.fresh(306)
    ..enrolledCourseIds = ['CS101']
    ..assignCourseInstructor('CS101', faculty.nameEn);

  CampusRun reload(CampusRun run) =>
      CampusRun.fromJson(jsonDecode(jsonEncode(run.toJson())));

  test('people list separates attendance from course and appearance candidates',
      () {
    final run = CampusRun.fresh(306)
      ..enrolledCourseIds = ['MATH105', 'EAP101A', 'WRI101']
      ..assignCourseInstructor('MATH105', faculty.nameZh)
      ..assignCourseInstructor('WRI101', 'Imported Instructor');
    final random = run.instructor('EAP101A').$2;
    run.applyContactPatch('professor:$random',
        const CampusContactPatch(name: 'Taylor'));
    expect(run.knownProfessors().keys,
        unorderedEquals([random, 'Imported Instructor']));
    expect(run.metProfessors(), isEmpty);
    run.recordClassAttendance('EAP101A');
    expect(reload(run).metProfessors().keys, [random]);
    run.recordClassAttendance('WRI101');
    run.recordClassAttendance('MATH105');
    expect(reload(run).metProfessors().keys,
        unorderedEquals([random, 'Imported Instructor', faculty.nameZh]));

    final skipped = enrolled()..completedCourseIds.add('CS101');
    expect(reload(skipped).metProfessors(), isEmpty);
    final legacy = skipped.toJson()..remove('attendedFacultyCourses');
    expect(CampusRun.fromJson(legacy).metProfessors().keys, [faculty.nameZh]);
  });

  test('directory preview, enrollment and skipping do not meet a professor',
      () {
    final run = enrolled();
    expect(run.assignedFacultyKey('CS101'), faculty.nameZh);
    expect(run.person(alias).id, id);
    expect(
        run.instructorDisplayName('CS101'), (faculty.nameEn, faculty.nameZh));
    expect(CampusWeeklyClassEngine.buildSession(run).dialogue.contactId, id);
    expect(run.knownProfessors(), isEmpty);
    expect(run.toJson(), isNot(contains('attendedFacultyCourses')));
    expect(run.toJson(), isNot(contains('contactSprites')));
    expect(
        CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.skip), isNotNull);
    expect(reload(run).knownProfessors(), isEmpty);
  });

  test('attendance survives instructor changes and saves only met faculty', () {
    final run = enrolled();
    expect(
        CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.notes), isNotNull);
    run.assignCourseInstructor('CS101', CampusFacultyDirectory.all.last.nameZh);
    final restored = reload(run);
    expect(restored.knownProfessors().keys, [faculty.nameZh]);
    expect(restored.hasMetProfessor(alias), isTrue);
    expect(restored.person(alias).courses, {'CS101'});
  });

  test('customization, asking and resetting use one professor identity', () {
    final run = enrolled();
    expect(
        resolveCampusActorProfile(run, alias).spriteOverride, faculty.sprite);
    expect(run.person(id).hasCustomizations, isFalse);
    final glasses = faculty.sprite.glasses != true;
    run.applyContactPatch(
        alias,
        CampusContactPatch(
          name: 'Taylor',
          sprite: CampusContactSpriteOverride(glasses: glasses),
        ));
    expect(run.knownProfessors(), isEmpty);
    expect(CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.ask), isNotNull);
    final restored = reload(run);
    expect(restored.studentHistory[id], hasLength(1));
    expect(restored.knownProfessors().keys, [faculty.nameZh]);
    expect(restored.person(id).nameEn, 'Taylor');
    expect(resolveCampusActorProfile(restored, id).spriteOverride,
        faculty.sprite.copyWith(glasses: glasses));
    restored.people.clearContactCustomizations(alias);
    expect(restored.person(id).nameZh, faculty.nameZh);
    expect(
        resolveCampusActorProfile(restored, id).spriteOverride, faculty.sprite);
    expect(restored.contactSprites, isEmpty);
  });

  for (final (action, source) in [
    ('class', 'officeMap'),
    ('class', 'approved:acad:guestLecture'),
    ('research', 'lab'),
    ('social', 'alumniCoffee'),
    ('social', 'approved:acad:profLunch'),
  ]) {
    test('mail to an unfamiliar professor uses the selected contact in $source',
        () {
      final run = CampusRun.fresh(306)
        ..enrolledCourseIds = ['CS101']
        ..energy = 65
        ..totalWeekPlayed = 4;
      final target = campusContactById(run, alias);
      final scene = resolvePostAnimationDialogue(run, action,
              sceneSource: source,
              includeMilestones: false,
              suppressStoryMilestone: true)
          .withContact(
              target.id, target.displayName(false), target.displayName(true));
      expect(scene.speakerNameZh, faculty.nameZh);
      expect(scene.speakerNameEn, faculty.nameEn);
      final key =
          approvedCampusEventsById[scene.sceneId]?.sceneKeyFor(run) ?? source;
      final active = CampusDashboardActiveScene.action(
        task: CampusTask(key, ('', ''), ('', ''), 'academic', 1, 1,
            sceneSource: key),
        dialogue: scene,
        actionId: action,
        occurrence: 1,
        targetContactId: target.id,
      );
      final presenter = CampusDashboardScenePresentation(
        run: () => run,
        sceneSession: CampusDashboardSceneSession((_) {}),
        weekSession: CampusDashboardWeekSession(),
      );
      final opening = presenter.eventPresentation(active);
      final contact = opening.contact!;
      expect(contact.person?.id, id);
      expect(opening.style?.spriteOverride, faculty.sprite);
      expect(run.hasMetProfessor(alias), isFalse);
      expect(run.canEmailProfessor(id), isTrue);
      final prepared =
          CampusActionCoordinator.prepareChoice(CampusActionRequest(
        previousRun: run,
        actionId: action,
        scene: scene,
        choice: scene.choices.first,
        sceneSource: key,
        pendingTargetContactId: active.targetContactId,
        contact: CampusEncounterContact(
            id: contact.id,
            rosterId: contact.person?.id,
            bond: contact.bond,
            name: contact.name),
      ))!;
      final restored = reload(prepared.draft);
      expect(restored.hasMetProfessor(alias), isTrue);
      expect(restored.studentHistory[id], hasLength(1));
      expect(restored.canEmailProfessor(CampusFacultyDirectory.all.last.nameZh),
          isFalse);
      expect(run.hasMetProfessor(id), isFalse);
      expect(run.canEmailProfessor(id), isTrue);
    });
  }
}
