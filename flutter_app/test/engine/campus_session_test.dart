import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_session_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_session.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GameCatalog catalog;
  late GameEngine engine;

  setUpAll(() {
    catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    engine = GameEngine(catalog, 1000);
  });

  Json command(GameSave save, String action, [Json body = const {}]) => {
        'action': action,
        if (save.campusSession case final session?) ...{
          'id': session.id,
          'week': session.week,
        },
        ...body,
      };

  void send(GameSave save, String action, [Json body = const {}]) =>
      engine.apply(save, GameAction.campusSession, command(save, action, body));

  Json plan(List<String> activities, [String? opportunity]) => {
        'activities': activities,
        if (opportunity != null) 'opportunity': opportunity,
      };

  test('seven weeks use one lightweight planning loop', () {
    final save = GameSave();
    send(save, 'start', {'seed': 1729});
    final session = save.campusSession!;

    for (var week = 1; week <= CampusSession.weeks; week++) {
      expect(session.week, week);
      expect(session.phase, SessionPhase.planning);
      expect(session.weekBudget, CampusSession.timeSlots);
      final opportunity = CampusSessionEngine.opportunity(session, week);
      send(
        save,
        'confirm',
        plan(
          ['study', 'project'],
          opportunity?.name,
        ),
      );
      expect(session.phase, SessionPhase.review);
      send(save, 'next');
    }

    expect(session.phase, SessionPhase.finished);
    expect(session.preparation, greaterThan(0));
    expect(session.project, greaterThan(0));
    expect(session.support, greaterThan(0));

    final obsoleteWeek = command(save, 'confirm', plan(['study', 'rest']));
    send(save, 'start', {'seed': 1729});
    expect(save.campusSession!.id, isNot(session.id));
    expect(
      () => engine.apply(save, GameAction.campusSession, obsoleteWeek),
      throwsFormatException,
    );
  });

  test('plans validate slots, opportunities, meals, and duplicate commits',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('campus-session-test-');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/save.json';
    final save = GameSave();
    send(save, 'start');
    final before = save.toJson();

    for (final invalid in [
      plan(['study']),
      plan(['study', 'study', 'rest', 'rest']),
      plan(['study', 'rest'], 'showcase'),
      {
        ...plan(['study', 'study']),
        'mealId': 'dining:noodles'
      },
      {
        ...plan(['study', 'rest']),
        'mealId': 'dining:unavailable'
      },
    ]) {
      expect(() => send(save, 'confirm', invalid), throwsFormatException);
      expect(save.toJson(), before);
    }

    final valid = {
      ...plan(['study', 'rest'], 'adjustCourses'),
      'mealId': 'dining:noodles',
    };
    final confirm = command(save, 'confirm', valid);
    final committed = await SchedulerWorker.execute(
      catalog,
      save,
      GameAction.campusSession,
      confirm,
      1001,
    );
    expect(save.toJson(), before);
    await StorageWorker.write(path, committed);
    final reloaded = await StorageWorker.load(path);
    expect(reloaded.toJson(), committed.toJson());
    final session = reloaded.campusSession!;
    expect(session.phase, SessionPhase.review);
    expect(session.preparation, 5);
    expect(session.lastResult!.mealId, 'dining:noodles');
    expect(
      () => engine.apply(reloaded, GameAction.campusSession, confirm),
      throwsFormatException,
    );

    final next = command(reloaded, 'next');
    engine.apply(reloaded, GameAction.campusSession, next);
    expect(
      () => engine.apply(reloaded, GameAction.campusSession, next),
      throwsFormatException,
    );
    expect(session.week, 2);
    expect(session.phase, SessionPhase.planning);
  });

  test('older saves keep other modes and load without removed session rules',
      () {
    final old = GameSave();
    engine.apply(old, GameAction.start, {
      'difficulty': 'normal',
      'target': 3.5,
      'bonuses': <String>[],
    });
    engine.apply(old, GameAction.campus, {
      'action': 'start',
      'goal': 'open',
      'studentName': '林小满',
    });
    final payload = old.toJson();
    final loaded = GameSave.fromJson(payload);
    expect(loaded.studentName, '林小满');
    send(loaded, 'start');
    expect(loaded.run!.toJson(), payload['run']);
    expect(loaded.campus!.toJson(), payload['campus']);

    final legacy = loaded.campusSession!.toJson()
      ..addAll({
        'phase': 'readingDay',
        'focus': 'coursework',
        'shortenedWeek': 4,
        'assignmentSubmitted': true,
        'milestoneMet': true,
        'partnerTarget': 10,
        'readingChoice': 'revise',
        'finalsMark': 88,
      });
    final migrated = CampusSession.fromJson(legacy);
    expect(migrated.phase, SessionPhase.finished);
    expect(migrated.weekBudget, CampusSession.timeSlots);
    expect(migrated.toJson(), isNot(contains('focus')));
    expect(migrated.toJson(), isNot(contains('shortenedWeek')));
  });

  test('the mid-session draw is deterministic and keeps one quiet week', () {
    List<SessionOpportunity?> draw(CampusSession session) => [
          for (var week = 3; week <= 5; week++)
            CampusSessionEngine.opportunity(session, week),
        ];
    final allDraws = <String>{};
    for (var seed = 1; seed <= 16; seed++) {
      final session = CampusSession(id: seed, seed: seed);
      final order = draw(session);
      expect(order.whereType<SessionOpportunity>().toSet(), hasLength(2));
      expect(order.where((opportunity) => opportunity == null), hasLength(1));
      expect(draw(CampusSession.fromJson(session.toJson())), order);
      allDraws.add(order.join(','));
    }
    expect(allDraws.length, greaterThan(1));
  });

  test('late lab adds project progress without changing next week budget', () {
    CampusSession? withLateLab;
    for (var seed = 1; seed <= 24 && withLateLab == null; seed++) {
      final trial = CampusSession(id: seed, seed: seed);
      for (final week in [3, 4, 5]) {
        if (CampusSessionEngine.opportunity(trial, week) ==
            SessionOpportunity.lateLab) {
          withLateLab = trial..week = week;
          break;
        }
      }
    }
    final save = GameSave()..campusSession = withLateLab!;
    send(save, 'confirm', plan(['study', 'rest'], 'lateLab'));
    expect(save.campusSession!.project, 3);
    send(save, 'next');
    expect(save.campusSession!.weekBudget, CampusSession.timeSlots);
  });
}
