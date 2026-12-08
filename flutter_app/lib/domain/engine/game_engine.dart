import 'dart:math';

import '../models/campus_appearance.dart';
import '../models/campus_run.dart';
import '../models/course.dart';
import '../models/game.dart';
import 'campus_engine.dart';
import 'campus_session_engine.dart';
import 'ending_engine.dart';
import 'scheduler.dart';

enum GameAction {
  campus,
  campusSession,
  aiNotice,
  studentName,
  language,
  appearance,
  start,
  register,
  strategy,
  advance,
  resolve,
  fastForward,
  next,
  chooseTrack,
  profile,
  purchase,
  archive
}

class GameEngine {
  final GameCatalog catalog;
  final int nowMs;
  GameEngine(this.catalog, this.nowMs);

  GameSave apply(GameSave save, GameAction action, [Json args = const {}]) {
    final run = save.run;
    switch (action) {
      case GameAction.campus:
        return CampusEngine(catalog, nowMs).apply(save, args);
      case GameAction.campusSession:
        CampusSessionEngine.apply(save, args, nowMs);
      case GameAction.aiNotice:
        save.seenAiNotice = true;
      case GameAction.studentName:
        final name = CampusRun.validStudentName(args['studentName']);
        if (name == null) {
          throw const FormatException('请输入 1 到 24 个字符的名字');
        }
        save.studentName = name;
      case GameAction.language:
        save.language = args['language'] == 'zh' ? 'zh' : 'en';
      case GameAction.appearance:
        save.appearance = CampusAppearance.fromJson(args['appearance']);
        if (save.campus != null) {
          save.campus!.gender =
              save.appearance.look.isWoman ? 'woman' : 'man';
        }
      case GameAction.start:
        final bonuses = List<String>.from(args['bonuses'] as List);
        if (bonuses.length > 2 ||
            bonuses.toSet().length != bonuses.length ||
            bonuses.any((id) => (save.bonuses[id] ?? 0) <= 0)) {
          throw const FormatException('最多携带两项已解锁的加成。');
        }
        for (final id in bonuses) {
          save.bonuses[id] = save.bonuses[id]! - 1;
        }
        save.run = RunState(
          difficulty:
              GameDifficulty.values.byName(args['difficulty'] as String),
          targetGpa: (args['target'] as num).toDouble().clamp(2, 4),
          bonuses: bonuses,
          seed: (args['seed'] as int?) ?? nowMs,
        );
        _offer(save.run!);
        _log(save.run!, '游戏已建立，回合与学期进度将自动保存。');
      case GameAction.profile:
        final name = (args['nickname'] as String).trim();
        final year = args['enrollment'] as int;
        if (name.isEmpty ||
            name.runes.length > 24 ||
            year < 2000 ||
            year > 2099) {
          throw const FormatException('请输入昵称（最多 24 字）和有效的四位入学年份。');
        }
        save.nickname = name;
        save.enrollment = year;
      case GameAction.purchase:
        final id = args['id'] as String;
        final price = bonusPrices[id];
        if (price == null ||
            save.memory < price ||
            (save.bonuses[id] ?? 0) > 0) {
          throw const FormatException('无法购买该加成，请检查余额或库存。');
        }
        save.memory -= price;
        save.bonuses[id] = 1;
      case GameAction.archive:
        final id = args['id'] as int;
        if (!save.seen.contains(id) ||
            save.archive.contains(id) ||
            save.memory < 10) {
          throw const FormatException('需要遇到过该卡并拥有 10 MP。');
        }
        save.memory -= 10;
        save.archive.add(id);
      default:
        if (run == null) throw const FormatException('请先开始一局。');
        _play(save, run, action, args);
    }
    return save;
  }

  void _play(GameSave save, RunState run, GameAction action, Json args) {
    switch (action) {
      case GameAction.register:
        _require(run, GamePhase.registration);
        _register(run, args['requiredChoice'] as String?,
            List<String>.from(args['electives'] as List));
      case GameAction.strategy:
        _require(run, GamePhase.planner);
        run.strategy =
            SchedulingStrategy.values.byName(args['strategy'] as String);
        _plan(run);
      case GameAction.advance:
        _require(run, GamePhase.planner);
        _draw(save, run,
            Map<String, int>.from(args['allocation'] as Map? ?? const {}));
      case GameAction.resolve:
        _require(run, GamePhase.event);
        _resolve(save, run, args['accept'] as bool);
      case GameAction.fastForward:
        _require(run, GamePhase.planner);
        var allocation =
            Map<String, int>.from(args['allocation'] as Map? ?? const {});
        while (run.phase == GamePhase.planner) {
          _draw(save, run, allocation);
          if (run.phase == GamePhase.event) {
            _resolve(save, run, defaultChoice(run));
          }
          allocation = {};
        }
      case GameAction.next:
        _require(run, GamePhase.summary);
        if (run.semester == 7) {
          _finish(
              save,
              run,
              EndingEvaluator.evaluate(
                sanity: run.sanity,
                cumulativeGpa: run.cumulativeGpa,
                avgSleep: run.averageSleep,
                hasAnyF:
                    run.transcript.values.any((grade) => grade.letter == 'F'),
                academicWarnings: run.warnings,
                canteenEvents: run.canteen,
                declinedTrack: false,
                seenEventCount: save.seen.length,
                hasGraduatedBefore: save.graduated,
              ));
        } else if (run.semester == 1) {
          run.phase = GamePhase.track;
        } else {
          _nextSemester(run);
        }
      case GameAction.chooseTrack:
        _require(run, GamePhase.track);
        final track = args['track'] as String?;
        if (track == null) {
          _finish(save, run, EndingType.runaway);
        } else {
          run.track = Track.values.byName(track);
          _nextSemester(run);
        }
      default:
        throw StateError('Unexpected game action: $action');
    }
  }

  void _require(RunState run, GamePhase phase) {
    if (run.phase != phase) throw const FormatException('当前阶段无法执行该操作。');
  }

  void _offer(RunState run) {
    final category = run.track == Track.math ? 'math_elec' : 'cs_elec';
    final previous = run.transcript.values.map((grade) => grade.id).toSet();
    final pool = catalog.courses.values
        .where((c) => c.category == category && !previous.contains(c.id))
        .map((c) => c.id)
        .toList()
      ..shuffle(Random(run.seed + run.semester * 7159));
    if (run.bonuses.contains('course') && !previous.contains('EASTER')) {
      pool.insert(0, 'EASTER');
    }
    run.offered = [...pool.take(3), 'PE'];
  }

  void _register(RunState run, String? requiredChoice, List<String> electives) {
    final plan = run.plan;
    if ((plan.choice.isNotEmpty && !plan.choice.contains(requiredChoice)) ||
        (plan.choice.isEmpty && requiredChoice != null) ||
        electives.length != run.electiveSlots ||
        electives.toSet().length != electives.length ||
        !electives.every(run.offered.contains)) {
      throw const FormatException('请按本学期要求完成选课。');
    }
    run.courses = [
      for (final id in plan.requiredCourses)
        catalog.courses[id]!.enroll(requiredCourse: true),
      if (requiredChoice != null)
        catalog.courses[requiredChoice]!.enroll(requiredCourse: true),
      if (run.nextRetake case final id?)
        catalog.courses[id]!.enroll(requiredCourse: true),
      for (final id in electives)
        catalog.courses[id]!.enroll(requiredCourse: false),
    ];
    _log(run,
        '${semesterNames[run.semester]}选课完成，${run.courses.length} 门课程进入就绪队列。');
    _openPlanner(run);
  }

  void _nextSemester(RunState run) {
    run.semester++;
    run.turn = 1;
    run.phase = GamePhase.registration;
    run.delayedCourse = null;
    run.courses = [];
    run.slices = [];
    _offer(run);
  }

  void _openPlanner(RunState run) {
    run.phase = GamePhase.planner;
    run.deadline = run.difficulty == GameDifficulty.hell ? nowMs + 60000 : null;
    _plan(run);
  }

  void _plan(RunState run) {
    run.slices = CourseScheduler.timeline(
        courses: run.courses,
        strategy: run.strategy,
        totalAp: 8,
        caps: run.caps);
    final allocation = countSlices(run.slices);
    for (final c in run.courses) {
      c.assignedAp = allocation[c.id] ?? 0;
    }
  }

  static Map<String, int> countSlices(Iterable<String> slices) {
    final result = <String, int>{};
    for (final id in slices) {
      result.update(id, (n) => n + 1, ifAbsent: () => 1);
    }
    return result;
  }

  static List<String> applyManualPlan(RunState run, Map<String, int> draft) {
    if (draft.isEmpty) return [...run.slices];
    final baseline = countSlices(run.slices);
    final desired = {for (final c in run.courses) c.id: draft[c.id] ?? 0};
    final added = desired.entries
        .fold(0, (sum, e) => sum + max(0, e.value - (baseline[e.key] ?? 0)));
    final used = desired.values.fold(0, (sum, n) => sum + n);
    if (!draft.keys.every(desired.containsKey) ||
        used > 8 ||
        added > 3 ||
        desired.entries
            .any((e) => e.value < 0 || e.value > (run.caps[e.key] ?? 3))) {
      throw const FormatException('分配必须符合 AP 总量、单课上限和 3 AP 改派限制。');
    }
    final remaining = {...desired};
    final slices = <String>[];
    for (final id in run.slices) {
      if (remaining[id]! > 0) {
        slices.add(id);
        remaining[id] = remaining[id]! - 1;
      }
    }
    for (final c in run.courses) {
      slices.addAll(List.filled(remaining[c.id]!, c.id));
    }
    return slices;
  }

  void _draw(GameSave save, RunState run, Map<String, int> allocation) {
    run.slices = applyManualPlan(run, allocation);
    run.event = _pick(run);
    run.deadline = null;
    final id = run.event;
    if (id == null) {
      _settle(save, run, accept: false);
    } else {
      run.eventCounts.update(id, (n) => n + 1, ifAbsent: () => 1);
      save.seen.add(id);
      run.phase = GamePhase.event;
    }
  }

  int? _pick(RunState run) {
    if (run.turn == 2) return 14;
    if (run.semester == 1 && run.turn == 4) return 8;
    final eligible = catalog.events.values.where((card) {
      final maxDraws = card.id == 5 || card.id == 12 ? 1 : 2;
      if ((run.eventCounts[card.id] ?? 0) >= maxDraws) return false;
      return switch (card.trigger) {
        'turn_2_4' => run.turn > 1,
        'has_group' => run.courses.any((c) => c.isGroup),
        'sleep_gt_40' => run.sleep > 40,
        'turn_3' || 'after_turn2' => run.turn == 3,
        'turn_1' => run.turn == 1 &&
            run.courses.any((c) => !c.isRequired) &&
            run.courses.length > 1,
        'any' => true,
        _ => false,
      };
    }).toList();
    if (eligible.isEmpty) return null;
    final rng = Random(run.seed + run.semester * 19 + run.turn * 313);
    return eligible[rng.nextInt(eligible.length)].id;
  }

  static bool defaultChoice(RunState run) => !const {5, 11}.contains(run.event);

  void _resolve(GameSave save, RunState run, bool accept) {
    if (run.event == 8 && !accept) {
      _finish(save, run, EndingType.runaway);
      return;
    }
    if (run.event == 5 && accept && run.sleep <= 40) {
      throw const FormatException('睡眠不足，无法通宵。');
    }
    _settle(save, run, accept: accept);
  }

  void _settle(GameSave save, RunState run, {required bool accept}) {
    final event = run.event;
    var slices = [...run.slices];
    var efficiency = 1.0;
    final previousDelay = run.delayedCourse;
    run.delayedCourse = null;
    int penalty(int points) =>
        (points * (run.difficulty == GameDifficulty.hell ? 1.5 : 1)).round();
    final rng = Random(run.seed + run.rounds * 101);
    final target = run.courses.isEmpty
        ? null
        : run.courses[rng.nextInt(run.courses.length)];
    final name = event == null ? '' : catalog.events[event]!.name;
    if (accept) {
      switch (event) {
        case 1:
          if (target != null) target.targetMultiplier *= 1 + penalty(20) / 100;
        case 2:
          final group = run.courses.firstWhere((c) => c.isGroup);
          group.progress *= 1 - penalty(30) / 100;
        case 3:
          slices = slices.take(8 - penalty(2)).toList();
        case 4:
          _shiftSleep(run, 10);
          slices = slices.take(8 - penalty(1)).toList();
          run.canteen++;
        case 5:
          final low =
              run.courses.reduce((a, b) => a.progress <= b.progress ? a : b);
          low.progress = min(120, low.progress + gain(low, 2));
          _shiftSleep(run, -penalty(25));
          run.sanity = max(0, run.sanity - penalty(30));
        case 6:
          if (target != null) {
            final cap =
                max(1, (target.id == previousDelay ? 4 : 3) - penalty(1));
            var used = 0;
            slices =
                slices.where((id) => id != target.id || ++used <= cap).toList();
            run.delayedCourse = target.id;
          }
        case 7:
          for (final c in run.courses) {
            c.missedMidterm =
                (c.midtermProgress ?? c.progress) < 40 + penalty(10);
          }
        case 9:
          _shiftSleep(run, run.forecast >= 3.5 ? 15 : -penalty(10));
        case 10:
          slices = slices.take(8 - penalty(3)).toList();
        case 11:
          slices = slices.take(8 - penalty(1)).toList();
          _shiftSleep(run, -penalty(5));
          run.canteen++;
        case 12:
          final dropped = run.courses.firstWhere((c) => !c.isRequired);
          run.courses.remove(dropped);
          slices.removeWhere((id) => id == dropped.id);
          _log(run, '${dropped.name} 已退课。');
        case 13:
          efficiency = 1.2;
        case 15:
          save.hint = true;
      }
    }

    final allocation = countSlices(slices);
    for (final c in run.courses) {
      final ap = allocation[c.id] ?? 0;
      c.assignedAp = ap;
      c.progress = min(120, c.progress + gain(c, ap, efficiency));
      c.zeroStreak = ap == 0 && c.progress < 100 ? c.zeroStreak + 1 : 0;
      if (c.zeroStreak == 3) {
        c.progress *= 0.90;
        c.zeroStreak = 0;
        run.starvations++;
        _log(run, '饥饿警告 · ${c.name} 连续三个回合没有 AP，进度减少 10%。');
      }
      c.laggingTurns = c.progress < run.turn * 22 ? c.laggingTurns + 1 : 0;
      if (c.laggingTurns >= 2 && c.mlfqLevel > 1) {
        c.mlfqLevel--;
        c.laggingTurns = 0;
      }
      if (run.turn == 2) {
        c.midtermProgress = c.progress;
        c.missedMidterm = c.progress < 40;
      }
    }

    if (slices.length >= 8) _shiftSleep(run, -5);
    if (slices.length <= 4) _shiftSleep(run, event == 10 && accept ? 2 : 5);
    if (event == 14 && run.courses.any((c) => c.missedMidterm)) {
      _shiftSleep(run, -penalty(10));
    }
    if (run.sleep < 30) run.sanity = max(0, run.sanity - 3);
    if (run.sleep >= 70 && run.sanity > 0) {
      run.sanity = min(100, run.sanity + 2);
    }
    run.sleepTotal += run.sleep;
    run.apTotal += slices.length;
    run.rounds++;
    _log(
        run,
        '${semesterNames[run.semester]} · 第 ${run.turn} 回合 · ${slices.length} AP'
        '${event == null ? '' : ' · $name${!accept ? '（跳过）' : ''}'}');
    run.event = null;
    if (run.sanity <= 0) {
      _finish(save, run, EndingType.kernelPanic);
    } else if (run.turn == 4) {
      _closeSemester(save, run);
    } else {
      run.turn++;
      _openPlanner(run);
    }
  }

  static double gain(CourseProcess c, int ap, [double efficiency = 1]) =>
      ap *
      c.efficiency *
      efficiency /
      (c.burstW * 1.65 * c.targetMultiplier) *
      100;

  void _closeSemester(GameSave save, RunState run) {
    final grades = run.courses.map(CourseGrade.new).toList();
    final term = SemesterResult(run.semester, grades);
    run.history.add(term);
    for (final grade in grades.where((g) => g.requiredCourse)) {
      if (grade.letter != 'F') {
        run.retakes.remove(grade.id);
      } else if (!run.retakes.contains(grade.id)) {
        run.retakes.add(grade.id);
      } else {
        run.retakes.remove(grade.id);
        run.retakes.add(grade.id);
      }
    }
    run.phase = GamePhase.summary;
    if (term.gpa < 1) {
      run.warnings++;
      run.sanity = max(0, run.sanity - 10);
      _log(run, '学期 GPA 低于 1.0，收到第 ${run.warnings} 次学业警告。');
    }
    if (run.sanity <= 0) {
      _finish(save, run, EndingType.kernelPanic);
    } else if (run.warnings >= 3) {
      _finish(save, run, EndingType.runaway);
    }
  }

  void _finish(GameSave save, RunState run, EndingType ending) {
    if (run.phase == GamePhase.ending) return;
    run.phase = GamePhase.ending;
    run.ending = ending;
    run.deadline = null;
    run.reward = EndingEvaluator.computeMemoryPoints(run.cumulativeGpa, ending);
    save.memory += run.reward;
    if (ending != EndingType.kernelPanic && ending != EndingType.runaway) {
      save.graduated = true;
    }
    final day = DateTime.fromMillisecondsSinceEpoch(nowMs)
        .toIso8601String()
        .split('T')
        .first;
    save.endings.putIfAbsent(ending.name, () => day);
  }

  void _shiftSleep(RunState run, int delta) {
    final absorbed = delta < 0 ? min(run.buffer, -delta) : 0;
    run.buffer -= absorbed;
    run.sleep = (run.sleep + delta + absorbed).clamp(0, 100);
  }

  void _log(RunState run, String message) {
    run.log.insert(0, message);
    if (run.log.length > 40) run.log.removeLast();
  }
}
