import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/ending_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/scheduler.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync());
  final engine = GameEngine(catalog, 1796256000000);
  GameSave begin({String difficulty = 'normal', int seed = 42}) => engine.apply(
      GameSave(),
      GameAction.start,
      {'difficulty': difficulty, 'target': 3.5, 'bonuses': [], 'seed': seed});
  void register(GameSave save) {
    final run = save.run!;
    engine.apply(save, GameAction.register, {
      'requiredChoice': run.plan.choice.firstOrNull,
      'electives': run.offered.take(run.electiveSlots).toList(),
    });
  }

  for (final track in Track.values) {
    test('${track.name} completes eight semesters and posts its reward once',
        () {
      final save = begin();
      final run = save.run!;
      for (var term = 0; term < 8; term++) {
        register(save);
        if (term == 2) {
          expect(run.courses.map((c) => c.id),
              contains(track == Track.cs ? 'CS203' : 'MATH203'));
        }
        engine.apply(save, GameAction.fastForward);
        expect(run.phase, GamePhase.summary);
        expect(run.rounds, (term + 1) * 4);
        engine.apply(save, GameAction.next);
        if (run.phase == GamePhase.track) {
          engine.apply(save, GameAction.chooseTrack, {'track': track.name});
        }
      }
      expect(run.phase, GamePhase.ending);
      expect(save.graduated, isTrue);
      expect(save.memory, run.reward);
      expect(() => engine.apply(save, GameAction.next), throwsFormatException);
      expect(save.memory, run.reward);
    });
  }

  test(
      'round robin time slices preserve order, rest remains possible, invalid AP is rejected',
      () {
    final save = begin();
    register(save);
    final run = save.run!;
    expect(run.slices,
        [...run.courses.map((c) => c.id), ...run.courses.map((c) => c.id)]);
    final schedules = {
      for (final strategy in SchedulingStrategy.values)
        CourseScheduler.timeline(
                courses: run.courses, strategy: strategy, totalAp: 8)
            .join(','),
    };
    expect(schedules, hasLength(4));
    expect(() => GameEngine.applyManualPlan(run, {run.courses.first.id: 4}),
        throwsFormatException);
    expect(GameEngine.applyManualPlan(run, {run.courses.first.id: 0}), isEmpty);
  });

  test('pending event can be serialized and resolved once after restart', () {
    final save = begin();
    register(save);
    engine.apply(save, GameAction.advance);
    expect(save.run!.phase, GamePhase.event);
    final restored =
        GameSave.fromJson(jsonDecode(jsonEncode(save.toJson())) as Json);
    expect(restored.run!.event, save.run!.event);
    engine.apply(restored, GameAction.resolve, {'accept': true});
    expect(restored.run!.rounds, 1);
    expect(() => engine.apply(restored, GameAction.resolve, {'accept': true}),
        throwsFormatException);
  });

  test('worker returns a new snapshot and storage survives a damaged primary',
      () async {
    final temp = await Directory.systemTemp.createTemp('cs306-test-');
    addTearDown(() => temp.delete(recursive: true));
    final path = '${temp.path}/save.json';
    final initial = begin();
    register(initial);
    final result = await SchedulerWorker.execute(
        catalog, initial, GameAction.advance, {}, 1796256000000);
    expect(initial.run?.phase, GamePhase.planner);
    expect(result.run?.phase, GamePhase.event);
    await StorageWorker.write(path, initial);
    await StorageWorker.write(path, result);
    expect((await StorageWorker.load(path)).run!.event, result.run!.event);
    await File(path).writeAsString('{corrupt');
    expect((await StorageWorker.load(path)).run?.phase, GamePhase.planner);
    await StorageWorker.write(path, result);
    expect((await StorageWorker.load(path)).run?.phase, GamePhase.event);
  });

  test('retains a readable backup after invalid UTF-8 in the primary', () async {
    final temp = await Directory.systemTemp.createTemp('cs306-invalid-utf8-');
    addTearDown(() => temp.delete(recursive: true));
    final path = '${temp.path}/save.json';
    final backup = File('$path.bak');
    final initial = begin();
    register(initial);
    final next = await SchedulerWorker.execute(
        catalog, initial, GameAction.advance, {}, 1796256000000);
    await StorageWorker.write(path, initial);
    await StorageWorker.write(path, next);
    final goodBackup = await backup.readAsString();

    await File(path).writeAsBytes([0xff, 0xfe, 0xfa], flush: true);
    expect((await StorageWorker.load(path)).run?.phase, GamePhase.planner);
    await StorageWorker.write(path, next);

    expect((await StorageWorker.load(path)).run?.phase, GamePhase.event);
    expect(await backup.readAsString(), goodBackup);
  });

  test('choice-group registration and retakes share the available slots', () {
    final save = begin();
    final run = save.run!
      ..semester = 3
      ..track = Track.cs
      ..retakes = ['MATH101'];
    run.offered = ['PE'];
    expect(run.electiveSlots, 0);
    expect(
        () => engine.apply(save, GameAction.register,
            {'requiredChoice': 'MATH401', 'electives': []}),
        throwsFormatException);
    register(save);
    expect(run.courses.map((c) => c.id),
        containsAll(['CS308', 'MATH302', 'CS306', 'MATH101']));
  });

  test('hell mode clock starts when a plan becomes actionable', () {
    final save = begin(difficulty: 'hell');
    expect(save.run!.deadline, isNull);
    register(save);
    expect(save.run!.deadline, engine.nowMs + 60000);
    engine.apply(save, GameAction.advance);
    expect(save.run!.deadline, isNull);
  });

  test('ending thresholds, optional hidden ending and decline are distinct',
      () {
    EndingType ending(
            {int sanity = 100,
            double gpa = 2.7,
            int canteen = 0,
            bool failed = false,
            bool hidden = false}) =>
        EndingEvaluator.evaluate(
            sanity: sanity,
            cumulativeGpa: gpa,
            avgSleep: 80,
            hasAnyF: failed,
            academicWarnings: 0,
            canteenEvents: canteen,
            declinedTrack: false,
            seenEventCount: hidden ? 15 : 14,
            hasGraduatedBefore: true);
    expect(ending(sanity: 0), EndingType.kernelPanic);
    expect(ending(gpa: 1.4), EndingType.runaway);
    expect(ending(gpa: 3.8), EndingType.perfectGpa);
    expect(ending(), EndingType.happyFish);
    expect(ending(failed: true, canteen: 4), EndingType.canteenKing);
    expect(ending(failed: true), EndingType.normalGraduation);
    expect(ending(hidden: true), EndingType.hiddenScheduler);
  });
}
