import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_week_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

final _catalog = GameCatalog('{"courses":[]}', '[]');

CampusRun _run({int week = 1}) {
  final run = CampusRun.fresh(71, campaignWeeks: 7)
    ..enrolledCourseIds = ['MATH105', 'CS101']
    ..totalWeekPlayed = week
    ..weekInSession = week;
  CampusRoguelikeEngine.initializeNewRun(run);
  final dueEvents = run.pendingExtraEvents
      .where((event) => event.dueWeek <= week)
      .map((event) => event.eventId)
      .toList();
  for (final eventId in dueEvents) {
    completeCampusExtraEvent(run, eventId);
  }
  return run
    ..academic = 30
    ..energy = 95;
}

Future<CampusRun> _resolveClass(CampusRun run, WeeklyClassBuff choice) async =>
    (await SchedulerWorker.execute(
      _catalog,
      GameSave()..campus = run,
      GameAction.campus,
      {
        'action': 'roguelikeWeeklyClass',
        'taskId': choice.choiceId,
        'week': run.totalWeekPlayed,
      },
      0,
    ))
        .save
        .campus!;

Future<CampusRun> _action(
  CampusRun run,
  String actionId, {
  CampusPreparedAction? prepared,
}) async =>
    (await SchedulerWorker.execute(
      _catalog,
      GameSave()..campus = run,
      GameAction.campus,
      {
        'action': 'roguelikeAction',
        'taskId': actionId,
        if (prepared != null) 'settlement': prepared.settlement,
      },
      0,
      campusDraft: prepared?.draft,
    ))
        .save
        .campus!;

void main() {
  test('skipping the first of two classes records one class and no actions',
      () async {
    final start = _run()..counters.attendanceStreak = 2;
    final skipped = await _resolveClass(start, WeeklyClassBuff.skip);
    expect(skipped.academic - start.academic,
        CampusBalanceConfig.weeklyClassSkipAcademicPenalty);
    expect(CampusWeeklyClassEngine.completedCount(skipped), 1);
    expect(CampusWeeklyClassEngine.attendedCount(skipped), 0);
    final attended = await _resolveClass(skipped, WeeklyClassBuff.notes);
    expect(CampusWeeklyClassEngine.completedCount(attended), 2);
    expect(CampusWeeklyClassEngine.needsClass(attended), isFalse);
    expect(CampusWeeklyClassEngine.attendedCount(attended), 1);

    final settled = await _action(attended, 'rest');
    expect(settled.roguelikeCounters['lastWeekClassesAttended'], 1);
    expect(settled.roguelikeCounters['lastWeekActionsTaken'], 0);
    expect(settled.roguelikeCounters['lastWeekMissedStudyDelta'], 0);
    expect(settled.counters.attendanceStreak, 3);
    expect(CampusWeeklyClassEngine.attendedCount(settled), 0);
  });

  test('ordinary study preserves the two classes in a saved week', () async {
    var run = await _resolveClass(_run(), WeeklyClassBuff.practice);
    run = await _resolveClass(run, WeeklyClassBuff.notes);
    run = await _action(CampusRun.fromJson(run.toJson()), 'class');
    expect(run.counters.actionSlot, 2);

    final settled = await _action(run, 'rest');
    expect(settled.roguelikeCounters['lastWeekClassesAttended'], 2);
    expect(settled.roguelikeCounters['lastWeekActionsTaken'], 1);
    expect(settled.roguelikeCounters['lastWeekMissedStudyDelta'], 0);
  });

  test('ordinary study protects the streak without recording class attendance',
      () async {
    var run = _run()..counters.attendanceStreak = 2;
    run = await _resolveClass(run, WeeklyClassBuff.skip);
    run = await _resolveClass(run, WeeklyClassBuff.skip);
    final missed = await _action(run, 'rest');
    expect(missed.roguelikeCounters['lastWeekClassesAttended'], 0);
    expect(missed.roguelikeCounters['lastWeekMissedStudyDelta'], lessThan(0));
    expect(missed.counters.attendanceStreak, 0);

    final studied = await _action(run, 'class');
    final settled = await _action(studied, 'rest');
    expect(settled.roguelikeCounters['lastWeekClassesAttended'], 0);
    expect(settled.roguelikeCounters['lastWeekMissedStudyDelta'], 0);
    expect(settled.counters.attendanceStreak, 3);
  });

  test('ordinary study also preserves the legacy attendance count', () async {
    final oldRun = _run()..roguelikeCounters['classThisWeek'] = 2;
    final studied = await _action(CampusRun.fromJson(oldRun.toJson()), 'class');
    final settled = await _action(studied, 'rest');
    expect(settled.roguelikeCounters['lastWeekClassesAttended'], 2);
    expect(settled.roguelikeCounters['lastWeekMissedStudyDelta'], 0);
  });

  for (final week in [2, 7]) {
    test('week $week counts the action only if it can start', () async {
      final run = await _action(_run(week: week), 'work')
        ..flowCombo = 0
        ..counters.sparkMissStreak = 0;
      final cost = CampusActionRules.actionEnergyCost(run, 'work');
      final recovery = CampusWeekSettlement.exhaustedRecoveryPreview(run);
      final scene = campusRegularDialogueScene('fair')!;
      final choice = scene.choices
          .singleWhere((choice) => choice.choiceId == 'pack_up:fair');
      expect(run.counters.actionSlot, 2);
      for (final canStart in [true, false]) {
        run.energy = canStart ? cost : cost - 1;
        final prepared = CampusActionCoordinator.prepareChoice(
          CampusActionRequest(
            previousRun: run,
            actionId: 'work',
            scene: scene,
            choice: choice,
            sceneSource: 'fair',
            rng: Random(1),
          ),
        )!;
        expect(prepared.exhaustedBeforeAction, !canStart);

        final settled = await _action(run, 'work', prepared: prepared);
        expect(settled.roguelikeCounters['lastWeekEndReason'], 3,
            reason: 'canStart=$canStart, remaining energy=${settled.energy}');
        expect(settled.roguelikeCounters['lastWeekEndingEnergy'], 0);
        expect(settled.roguelikeCounters['lastWeekActionsTaken'],
            canStart ? 2 : 1);
        expect(settled.energy, recovery);
        expect(settled.counters.actionSlot, week == 7 ? 2 : 1);
        expect(settled.phase == CampusPhase.finale, week == 7);
      }
    });
  }
}
