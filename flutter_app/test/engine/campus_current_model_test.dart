import 'package:dku_amcs_os_simulator/domain/engine/amcs_courses.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_npc_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync());
  final engine = GameEngine(catalog, 42);
  GameSave send(GameSave save, String action, [Json args = const {}]) =>
      engine.apply(save, GameAction.campus, {'action': action, ...args});

  GameSave replay(GameSave state) =>
      GameSave.fromJson(jsonDecode(jsonEncode(state.toJson())) as Json);

  test('all 21 wataokiba portraits and result frames exist on disk', () {
    expect(CampusPortraitLook.values, hasLength(21));
    for (final look in CampusPortraitLook.values) {
      for (final frame in CampusPortraitFrame.values) {
        expect(File(look.asset(frame)).existsSync(), isTrue,
            reason: look.asset(frame));
        expect(File(look.resultAsset(frame)).existsSync(), isTrue,
            reason: look.resultAsset(frame));
      }
    }
  });

  test('interviewer, shop clerk and faculty mentor have independent looks', () {
    final run = CampusRun(43);
    final interviewer = run.actorProfile('professor:mock-interviewer');
    final clerk = run.actorProfile('npc:clerk');
    final mentor = List.generate(
      16,
      (seed) => CampusRun(seed).actorProfile('professor:mentor'),
    ).firstWhere(
      (profile) => profile.npcAppearance == CampusNpcAppearance.facultyMentor,
    );
    expect(interviewer.npcAppearance, CampusNpcAppearance.interviewer);
    expect(interviewer.isWoman, isTrue);
    expect(clerk.npcAppearance, CampusNpcAppearance.shopClerk);
    expect(clerk.isWoman, isFalse);
    expect(mentor.isWoman, isFalse);
    expect(
      [interviewer.portraitLook, clerk.portraitLook, mentor.portraitLook],
      everyElement(isNull),
    );
    final styles =
        [interviewer, clerk, mentor].map(CampusNpcStyle.fromProfile).toList();
    expect(styles.map((style) => style.shirt).toSet(), hasLength(3));
    for (final style in styles) {
      for (final playerLook in CampusPortraitLook.values) {
        expect(style.avoidingPlayerLook(playerLook), same(style));
      }
    }
  });

  test('four yukata characters retain separate names and save IDs', () {
    const characters = [
      CampusPortraitLook.m07Black,
      CampusPortraitLook.m07White,
      CampusPortraitLook.f09Black,
      CampusPortraitLook.f09White,
    ];
    expect(characters.map((look) => look.english).toSet(), hasLength(4));
    expect(characters.map((look) => look.chinese).toSet(), hasLength(4));
    final ids = <String>{};
    for (final look in characters) {
      final json = CampusAppearance(portraitLook: look).toJson();
      ids.add(json['portraitLook'] as String);
      expect(CampusAppearance.fromJson(json).look, look);
    }
    expect(ids, {'m07Black', 'm07White', 'f09Black', 'f09White'});
  });

  test('visual collision avoidance also covers shared facial artwork', () {
    const style = CampusNpcStyle(
      306,
      false,
      namedPortrait: CampusPortraitLook.m07White,
    );
    final resolved = style.avoidingPlayerLook(CampusPortraitLook.m07Black);
    expect(resolved.portrait, isNot(isIn([
      CampusPortraitLook.m07Black,
      CampusPortraitLook.m07White,
    ])));
    expect(resolved.isWoman, style.isWoman);
    expect(resolved, style.avoidingPlayerLook(CampusPortraitLook.m07White));
    expect(resolved.avoidingPlayerLook(CampusPortraitLook.m07Black),
        same(resolved));
    expect(style.avoidingPlayerLook(CampusPortraitLook.m14), same(style));
  });

  test('appearance is saved at start and can change without resetting campus',
      () {
    final save = send(GameSave(), 'start', {
      'goal': 'research',
      'appearance': {'hoodie': 'forest', 'scarf': 'caramel'},
    });
    final first = replay(save);
    expect(first.appearance.toJson(),
        {'character': 'brunet', 'hoodie': 'forest', 'scarf': 'caramel'});
    final before = first.campus!.toJson();
    engine.apply(first, GameAction.appearance, {
      'appearance': {
        'character': 'bubblegum',
        'hoodie': 'blue',
        'scarf': 'black'
      },
    });
    final updated = replay(first);
    expect(updated.appearance.toJson(),
        {'character': 'bubblegum', 'hoodie': 'blue', 'scarf': 'black'});
    expect(before['gender'], 'man');
    expect(updated.campus!.gender, 'man');
    expect(updated.campus!.toJson(), before);
    final legacy = GameSave.fromJson(updated.toJson()..remove('appearance'));
    expect(legacy.appearance.toJson(),
        {'character': 'brunet', 'hoodie': 'cocoa', 'scarf': 'none'});
  });

  test('faculty names are distinct, mixed and survive a round trip', () {
    final run = CampusRun.fresh(35)..courses = ['MATH105', 'EAP101A', 'WRIT'];
    final names = run.courses.map(run.instructor).toList();
    expect(names.toSet(), hasLength(3));
    expect(names.any((n) => CampusFacultyRoster.heritageFor(n.$1) != null),
        isTrue);
    expect(names.any((n) => CampusFacultyRoster.heritageFor(n.$1) == null),
        isTrue);
    expect(names.every((n) => !RegExp('[A-Za-z]').hasMatch(n.$2)), isTrue);
    run.professorEncounters['profCoffee'] = names.first;
    final restored = CampusRun.fromJson(run.toJson());
    expect(restored.professorEncounters.values.single, names.first);
    expect(restored.courses.reversed.map(restored.instructor), names.reversed);
    expect(CampusRun.fresh(36).instructor('MATH105'), isNot(names.first));
  });

  test('campus student name survives reload', () {
    final save = send(GameSave(), 'start', {'studentName': ' 林小满 '});
    expect(replay(save).campus!.studentName, '林小满');
    expect(() => send(save, 'editCampusProfile', {'studentName': ' '}),
        throwsFormatException);
    send(save, 'editCampusProfile', {'studentName': '林同学'});
    expect(replay(save).campus!.studentName, '林同学');
  });

  test('worksheet handles OR, AND, corequisites, anti-requisites and aliases',
      () {
    final run = CampusRun(43);
    expect(campusGates(run, 'CS201'), isEmpty);
    expect(campusGates(run, 'CS203', ['MATH202']), isEmpty);
    expect(campusGates(run, 'CS308', ['CS201']), hasLength(2));
    run.transcript
        .addAll({'CS201': 90, 'MATH101': 90, 'MATH206': 90, 'STAT102': 95});
    expect(campusGates(run, 'PHYS121'), isEmpty);
    expect(campusGates(run, 'CS308'), isEmpty);
    expect(campusGates(run, 'CS101').map((gate) => gate.kind),
        everyElement(GateKind.excluded));
    expect(campusGates(run, 'MATH302'), hasLength(2));
    expect(campusGates(run, 'CCORE202').map((gate) => gate.kind),
        contains(GateKind.year));
    run.transcript.addAll({'MATH201': 88, 'MATH202': 91, 'MATH405': 88});
    expect(campusGates(run, 'MATH302'), isEmpty);
    expect(campusGates(run, 'CS309').map((gate) => gate.kind),
        [GateKind.excluded]);
  });

  test(
      'official courses are searchable across tracks, and PE uses no regular credits',
      () {
    expect(amcsCourses.length, 51);
    expect(amcsCourses.values.every((c) => c.credits == 4), isTrue);
    expect(amcsCourses['MATH413']!.codes, contains('COMPSCI 413'));
    expect(campusLoad(catalog, ['CS101', 'EAP101A', 'WRIT', 'PE']), 8);
    expect(campusLoad(catalog, ['CS201', 'MATH105', 'EAP101B', 'PE']), 10);
  });

  test('course search matches code and both localized titles', () {
    expect(courseMatchesQuery('CS101', 'COMPSCI 101'), isTrue);
    expect(courseMatchesQuery('CS101', '计算机科学导论'), isTrue);
    expect(courseMatchesQuery('CS101', 'Introduction to Computer Science'),
        isTrue);
    expect(courseMatchesQuery('CS101', 'visual china'), isFalse);
    expect(courseIdsForDivision('arts_humanities'), contains('GCHINA108'));
  });

  test('physical education is zero credit and does not consume the cap', () {
    expect(courseCredits('PE101'), 0);
    expect(selectedCourseCredits(const ['MATH105', 'CS101', 'PE101']), 8);
    expect(selectedCourseCredits(const ['PE101']), 0);
  });
}
