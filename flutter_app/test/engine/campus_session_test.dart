import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_session_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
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

  Json plan(String focus, List<String> activities, [String? opportunity]) => {
        'focus': focus,
        'activities': activities,
        if (opportunity != null) 'opportunity': opportunity,
      };

  test('same seed yields different seven-week results and unlocks', () {
    const seed = 1729;
    final academic = GameSave();
    final mixed = GameSave();
    send(academic, 'start', {'seed': seed, 'focus': 'coursework'});
    send(mixed, 'start', {'seed': seed, 'focus': 'project'});
    final academicRun = academic.campusSession!;
    final mixedRun = mixed.campusSession!;
    final mixedPlans = [
      plan('project', ['project', 'project', 'rest']),
      plan('project', ['project', 'club', 'rest']),
      plan('campus', ['club', 'club', 'rest']),
      plan('campus', ['club', 'study', 'rest']),
      plan('campus', ['study', 'study', 'rest']),
      plan('campus', ['study', 'rest'], 'showcase'),
      plan('campus', ['study', 'rest'], 'studyTogether'),
    ];
    for (var week = 1; week <= CampusSession.weeks; week++) {
      expect(academicRun.week, week);
      expect(mixedRun.week, week);
      if (week == 6 || week == 7) {
        expect(CampusSessionEngine.opportunity(academicRun, week), isNull);
        expect(
          CampusSessionEngine.opportunity(mixedRun, week)?.name,
          mixedPlans[week - 1]['opportunity'],
        );
      }
      send(academic, 'confirm', plan('coursework', ['study', 'study', 'rest']));
      send(mixed, 'confirm', mixedPlans[week - 1]);
      expect(academicRun.phase, SessionPhase.review);
      expect(mixedRun.phase, SessionPhase.review);
      send(academic, 'next');
      send(mixed, 'next');
    }
    expect(academicRun.phase, SessionPhase.readingDay);
    expect(mixedRun.phase, SessionPhase.readingDay);
    send(academic, 'finish', {'choice': 'revise'});
    send(mixed, 'finish', {'choice': 'revise'});
    expect(academicRun.phase, SessionPhase.finished);
    expect(mixedRun.phase, SessionPhase.finished);
    expect(academicRun.assignmentSubmitted, isTrue);
    expect(mixedRun.assignmentSubmitted, isFalse);
    expect(academicRun.finalsMark, greaterThan(mixedRun.finalsMark!));
    expect(academicRun.showcased, isFalse);
    expect(mixedRun.showcased, isTrue);
    expect(mixedRun.studiedTogether, isTrue);
    expect(academicRun.goalMet && mixedRun.goalMet, isTrue);
    expect(academic.campus, isNull);
    expect(mixed.campus, isNull);

    final obsoleteWeek = command(mixed, 'confirm', mixedPlans.last);
    send(mixed, 'start', {'seed': seed, 'focus': 'project'});
    expect(mixed.campusSession!.id, isNot(mixedRun.id));
    expect(
      () => engine.apply(mixed, GameAction.campusSession, obsoleteWeek),
      throwsFormatException,
    );
  });

  test('only valid plans commit, even across worker save and reload', () async {
    final directory =
        await Directory.systemTemp.createTemp('campus-session-test-');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/save.json';
    final save = GameSave();
    send(save, 'start', {'focus': 'coursework'});
    final before = save.toJson();
    for (final invalid in [
      plan('coursework', ['study']),
      plan('coursework', ['study', 'study', 'rest', 'rest']),
      plan('coursework', ['study', 'rest'], 'showcase'),
      {
        ...plan('coursework', ['study', 'study']),
        'mealId': 'dining:noodles'
      },
      {
        ...plan('coursework', ['study', 'rest']),
        'mealId': 'dining:unavailable'
      },
    ]) {
      expect(() => send(save, 'confirm', invalid), throwsFormatException);
      expect(save.toJson(), before);
    }
    final rest = plan('coursework', ['study', 'rest'], 'adjustCourses');
    final confirm =
        command(save, 'confirm', {...rest, 'mealId': 'dining:noodles'});
    final committed = await SchedulerWorker.execute(
        catalog, save, GameAction.campusSession, confirm, 1001);
    expect(save.toJson(), before);
    await StorageWorker.write(path, committed);
    final reloaded = await StorageWorker.load(path);
    expect(reloaded.toJson(), committed.toJson());
    final session = reloaded.campusSession!;
    expect(session.week, 1);
    expect(session.phase, SessionPhase.review);
    expect(session.lastResult!.activities,
        [SessionActivity.study, SessionActivity.rest]);
    expect(session.lastResult!.opportunity, SessionOpportunity.adjustCourses);
    expect(session.lastResult!.mealId, 'dining:noodles');
    final regularRest = GameSave.fromJson(before);
    send(regularRest, 'confirm', rest);
    expect(session.lastResult!.change,
        regularRest.campusSession!.lastResult!.change);
    expect(session.preparation, 6);
    expect(
      () => engine.apply(reloaded, GameAction.campusSession, confirm),
      throwsFormatException,
    );
    final next = command(reloaded, 'next');
    engine.apply(reloaded, GameAction.campusSession, next);
    expect(() => engine.apply(reloaded, GameAction.campusSession, next),
        throwsFormatException);
    expect(session.week, 2);
    expect(session.phase, SessionPhase.planning);
    expect(session.preparation, 6);
  });

  test('pre-Session saves keep both older modes and student profile', () {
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
    expect(payload, isNot(contains('campusSession')));
    expect(payload, isNot(contains('studentName')));
    final loaded = GameSave.fromJson(payload);
    expect(loaded.studentName, '林小满');
    expect(loaded.campusSession, isNull);
    send(loaded, 'start', {'focus': 'campus'});
    expect(loaded.run!.toJson(), payload['run']);
    expect(loaded.campus!.toJson(), payload['campus']);
    engine.apply(loaded, GameAction.studentName, {'studentName': '周小满'});
    final reloaded = GameSave.fromJson(loaded.toJson());
    expect(reloaded.studentName, '周小满');
    expect(reloaded.campus!.studentName, '周小满');
    engine.apply(reloaded, GameAction.campus, {
      'action': 'enroll',
      'main': 'CS101',
      'backup': 'MATH105',
    });
    expect(reloaded.campus!.phase, CampusPhase.plan);
    expect(reloaded.studentName, '周小满');
    expect(reloaded.campusSession!.week, 1);
  });

  test('showcase and peer review require progress before the week starts', () {
    final save = GameSave();
    send(save, 'start', {'focus': 'project'});
    final session = save.campusSession!
      ..week = 6
      ..project = CampusSessionEngine.milestoneTarget - 1
      ..support = CampusSessionEngine.partnerTarget - 1;
    expect(
      () => send(
          save, 'confirm', plan('project', ['project', 'rest'], 'showcase')),
      throwsFormatException,
    );
    send(save, 'confirm', plan('project', ['project', 'rest']));
    expect(session.milestoneMet, isTrue);
    expect(session.showcased, isFalse);
    send(save, 'next');
    expect(
      () => send(
          save, 'confirm', plan('campus', ['club', 'rest'], 'studyTogether')),
      throwsFormatException,
    );
    send(save, 'confirm', plan('campus', ['club', 'rest']));
    expect(session.support,
        greaterThanOrEqualTo(CampusSessionEngine.partnerTarget));
    expect(session.studiedTogether, isFalse);
  });

  test('a recovery slot restores study efficiency in the following week', () {
    final save = GameSave();
    send(save, 'start', {'focus': 'coursework'});
    final session = save.campusSession!;
    send(
        save, 'confirm', plan('coursework', ['project', 'project', 'project']));
    expect(session.energy, lessThan(CampusSessionEngine.steadyEnergy));
    send(save, 'next');
    final recovery = plan('coursework', ['study', 'rest']);
    send(save, 'confirm', recovery);
    final tiredPrep = session.lastResult!.change.preparation;
    expect(
        session.energy, greaterThanOrEqualTo(CampusSessionEngine.steadyEnergy));
    send(save, 'next');
    send(save, 'confirm', recovery);
    expect(session.lastResult!.change.preparation, greaterThan(tiredPrep));
  });

  test('the mid-Session draft draws distinct opportunities and a quiet week',
      () {
    List<SessionOpportunity?> draw(CampusSession session) => [
          for (var week = 3; week <= 5; week++)
            CampusSessionEngine.opportunity(session, week),
        ];
    final allDraws = <String>{};
    for (var seed = 1; seed <= 16; seed++) {
      final save = GameSave();
      send(save, 'start', {'seed': seed, 'focus': 'project'});
      final order = draw(save.campusSession!);
      expect(order.whereType<SessionOpportunity>().toSet(), hasLength(2));
      expect(order.where((opportunity) => opportunity == null), hasLength(1));
      expect(draw(GameSave.fromJson(save.toJson()).campusSession!), order);
      allDraws.add(order.join(','));
    }
    expect(allDraws.length, greaterThan(1));
  });

  test('late lab moves one time slot to follow-up the next week only', () {
    final selected = GameSave();
    send(selected, 'start', {'seed': 1, 'focus': 'project'});
    var session = selected.campusSession!;
    for (var seed = 1; seed <= 24; seed++) {
      final trial =
          CampusSession(id: 1, seed: seed, focus: SessionFocus.project);
      final week = [3, 4, 5]
          .where((week) =>
              CampusSessionEngine.opportunity(trial, week) ==
              SessionOpportunity.lateLab)
          .firstOrNull;
      if (week != null) {
        session = trial..week = week;
        break;
      }
    }
    expect(CampusSessionEngine.opportunity(session, session.week),
        SessionOpportunity.lateLab);
    selected.campusSession = session;
    final skipped = GameSave.fromJson(selected.toJson());
    send(skipped, 'confirm', plan('project', ['study', 'rest']));
    send(skipped, 'next');
    expect(skipped.campusSession!.weekBudget, 3);
    send(selected, 'confirm', plan('project', ['study', 'rest'], 'lateLab'));
    expect(session.project, 5);
    expect(session.weekBudget, 3);
    final reopened = GameSave.fromJson(selected.toJson());
    send(reopened, 'next');
    expect(reopened.campusSession!.weekBudget, 2);
    expect(
      () =>
          send(reopened, 'confirm', plan('project', ['study', 'rest', 'rest'])),
      throwsFormatException,
    );
    send(reopened, 'confirm', plan('project', ['study', 'rest']));
    send(reopened, 'next');
    expect(reopened.campusSession!.weekBudget, 3);
  });
}
