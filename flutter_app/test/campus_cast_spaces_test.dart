import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('music, contact and dinner use the same person across a save reload',
      () {
    final run = CampusRun.fresh(1252)..week = 1;
    final concert = campusRouteTasks['clubMusical']!;
    final who = campusActivityPeer(run, concert.id)!;
    final look = campusPersonStyle(run, 'peer:$who');
    expect(campusSceneNpc(run, concert), look);
    final loaded = CampusRun.fromJson(run.toJson());
    final dinner =
        CampusTask('peerMeal:12:$who:goobne', ('', ''), ('', ''), 'life', 1, 1);
    expect(campusSceneNpc(loaded, dinner), look);
  });

  test('each class uses the assigned professor including a secondary course',
      () {
    final run = CampusRun.fresh(1252)..courses = ['CS101', 'WOC201', 'CS208'];
    final spaces = <CampusSetting>{};
    for (final course in run.courses) {
      final task = CampusTask(
          'classroom:$course', ('', ''), ('', ''), 'academic', 0, 0,
          course: course);
      final name = run.instructor(course).$2;
      expect(
          campusSceneNpc(run, task), campusPersonStyle(run, 'professor:$name'));
      spaces.add(eventSetting(task));
    }
    expect(spaces, {
      CampusSetting.tieredHall,
      CampusSetting.seminarRoom,
      CampusSetting.lecture
    });
  });

  test('weekly workshops use compatible rooms and survive a save reload', () {
    final run = CampusRun.fresh(782);
    final all = <String>{};
    final initial = campusWorkshopPlans(run).map((t) => t.id).toList();
    for (var week = 0; week < 36; week++) {
      run.session = week ~/ 2;
      run.week = week % 2;
      final plans = campusWorkshopPlans(run).toList();
      expect(plans.length, 2);
      expect(plans.map((t) => t.id.split('/')[1]).toSet().length, 2);
      final loaded = CampusRun.fromJson(run.toJson());
      expect(
          campusWorkshopPlans(loaded).map((t) => t.id), plans.map((t) => t.id));
      for (final task in plans) {
        expect(all.add(task.id), isTrue);
        expect(eventSetting(task).name, task.id.split('/')[2]);
        final who = campusActivityPeer(run, task.id);
        expect(campusPeers.containsKey(who), isTrue);
        expect(
            campusSceneNpc(loaded, task), campusPersonStyle(run, 'peer:$who'));
      }
    }
    expect(all, campusWorkshopEditions.keys.toSet());
    expect(all.length, 72);
    expect(campusWorkshopPlans(CampusRun.fresh(385)).map((t) => t.id),
        isNot(orderedEquals(initial)));
  });

  test('the campus listings rotate without repeats for twelve weeks', () {
    final run = CampusRun.fresh(762);
    final seen = <String>{};
    for (var w = 0; w < 12; w++) {
      run.session = w ~/ 2;
      run.week = w % 2;
      final list = campusProgrammePlans(run).toList();
      expect(list.length, 2);
      for (final t in list) {
        expect(seen.add(t.id), isTrue);
      }
    }
    expect(seen, campusProgrammes.keys.toSet());
  });

  test(
      'active environments are represented and glasses are a minority for faculty',
      () {
    final events = [
      for (final (_, task) in campusActivityIndex()) task,
      for (final event in campusExtraEvents)
        CampusTask(
            event.id, (event.titleEn, event.titleZh), ('', ''), 'life', 1, 0,
            sceneSource: event.sceneSource),
    ];
    final spaces = events.map(eventSetting).toSet();
    // Arcade date now uses a cabinet in the dorm. The old standalone hall
    // remains available as artwork, but is no longer an active event venue.
    // These legacy backdrops are still drawable but have no active route.
    expect(CampusSetting.values.toSet().difference(spaces),
        {CampusSetting.arcade, CampusSetting.lab, CampusSetting.hackathon,
         CampusSetting.roofGarden});
    expect(spaces.length, greaterThanOrEqualTo(50));
    final looks = [
      for (var code = 0; code < 184320; code += 7) CampusNpcStyle(code, true)
    ];
    final rate = looks.where((style) => style.glasses).length / looks.length;
    expect(rate, closeTo(.25, .002));
    expect(looks.map((s) => s.bag).toSet(), {0, 1, 2});
    // Faculty outfits belong to the portrait, not an event seed.
    final facultyPortraits = looks.map((style) => style.portrait).toSet();
    expect(facultyPortraits, hasLength(3));
    for (final portrait in facultyPortraits) {
      final matching = looks.where((style) => style.portrait == portrait);
      expect(matching.map((style) => style.trousers).toSet(), hasLength(1));
    }
  });

  test('scene overrides follow the activity instead of its generic source', () {
    final entries = campusActivityIndex().map((row) => row.$2).toList();
    final garden = entries.singleWhere(
        (task) => task.id == 'sortRush' && task.sceneSource == 'commonsMaze');
    expect(eventSetting(garden), CampusSetting.garden);
    expect(eventSetting(sortTask), CampusSetting.market);
    for (final (id, setting) in [
      ('materials_sem_queue', CampusSetting.materialsLab),
      ('bio_culture_crash', CampusSetting.biologyLab),
      ('fieldwork_dialect', CampusSetting.fieldwork),
      ('library_tea_room', CampusSetting.teaRoom),
    ]) {
      final event = campusExtraEventsById[id]!;
      expect(
          eventSetting(CampusTask(
              id, (event.titleEn, event.titleZh), ('', ''), 'life', 1, 0,
              sceneSource: event.sceneSource)),
          setting);
    }
  });
}
