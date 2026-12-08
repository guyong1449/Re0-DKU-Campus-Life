import 'campus_approved_events.dart';
import 'campus_balance_config.dart';
import 'dart:convert';
import 'dart:math';

import '../models/campus_appearance.dart';
import '../models/campus_relationship.dart';
import '../models/campus_run.dart';
import '../models/campus_career.dart';
import '../models/course.dart';
import '../models/game.dart';
import 'campus_catalog.dart';
import 'campus_extra_events.dart';
import 'amcs_courses.dart';
import 'campus_requirements.dart';
import 'campus_shop_engine.dart';
import 'campus_weekly_class.dart';
import 'campus_achievement_engine.dart';
import 'campus_task_board.dart';
import 'campus_weekly_rewards.dart';
import 'major_catalog.dart';
import 'scheduler.dart';

class CampusEngine {
  static CampusRun _requireRun(GameSave save, bool demo) =>
      (demo ? save.campusDemo : save.campus) ??
      (throw const FormatException('没有可用的校园存档'));

  static String _requireStringArg(Map<String, dynamic> args, String name) {
    final value = args[name];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('无效的参数：$name');
    }
    return value;
  }

  static void _requirePlayableRun(CampusRun run) {
    if (run.demo ||
        run.phase == CampusPhase.finale ||
        run.roguelikeCounters['campaignComplete'] == 1) {
      throw const FormatException('当前校园存档不能继续行动');
    }
  }

  CampusEngine(this.catalog, this.now);
  final GameCatalog catalog;
  final int now;

  static const slots = CampusRun.maxEnergy;
  static const sessions = 10;
  static const requiredSlots = 3;
  static const switchPrefix = 'switch:';
  static const makeupPrefix = 'makeup:';
  static const _mainStartingProgress = 65;
  static const _otherStartingProgress = 80;
  static const _weeklyRoutinePoints = 2;

  static bool hasInterruption(CampusRun run) {
    if (run.demo || run.facultyRequest != null) return true;
    // Keep the introductory course and relationship encounters. Later quiet
    // weeks move across the four positions, at most one position per term.
    final phase = (run.seed + run.term) % 8;
    final quietWeek = run.term == 0 ? 3 : min(phase, 7 - phase);
    return (run.round - 1) % 4 != quietWeek;
  }

  static int interruptionSlot(CampusRun run) {
    if (run.phase == CampusPhase.message) return run.messageSlot ?? 2;
    if (run.demo) return 2;
    // Reserve two action slots and one possible context switch, even at
    // minimum energy. All regular invitations take at most two action slots.
    return min(1 + (run.seed + run.round) % 3, run.energy - 3);
  }

  static String? _weeklyCompanion(CampusRun run) => run.courses.length > 1
      ? run.courses[1 + run.week % (run.courses.length - 1)]
      : null;

  static List<CampusTask> tasks(CampusRun run, {bool includeMessage = false}) {
    final companion = _weeklyCompanion(run);
    final selected = <String>{
      run.courses.first,
      if (!run.demo) ...[
        if (companion != null && companion != 'PE') companion,
        ...run.courses.skip(1).where((id) => id != 'PE'),
      ],
    };
    final activity = campusWeeklyActivity(run);
    final legacyMakeup = run.messageId == 'makeupReview'
        ? run.pendingDeadlines.firstOrNull
        : null;
    return [
      for (final session in run.pendingDeadlines)
        if (session != legacyMakeup)
          CampusTask(
              '$makeupPrefix$session',
              ('Makeup submission', '补交作业'),
              ('Finish the overdue submission.', '补上已经逾期的提交'),
              'academic',
              2,
              5),
      for (final (i, id) in selected.indexed)
        CampusTask(
            'course:$id',
            run.demo
                ? (i == 0
                    ? ('Main assignment', '专业作业')
                    : ('Coursework', '课程任务'))
                : campusHasMidterm(id) && campusExamWeek(run)
                    ? ('Midterm preparation', '期中备考')
                    : ('Optional practice', '课后加练'),
            campusAssignment(id, run.round + 1),
            'academic',
            run.demo
                ? (i == 0 ? 3 : 2)
                : campusHasMidterm(id) && campusPeak(run)
                    ? campusWorkload(id)
                    : campusHasMidterm(id) &&
                            campusExamWeek(run) &&
                            campusWorkload(id) >= 2
                        ? 2
                        : 1,
            run.demo ? (i == 0 ? 12 : 10) : 3 + campusWorkload(id) * 2,
            course: id),
      if (run.deferredLab && activity.id != plannedLabTask.id) plannedLabTask,
      activity,
      if (!run.demo) ...campusDiningTasks,
      ...campusStoryTasks(run),
      ...campusOutings(run),
      ...campusPeerPlans(run),
      if (includeMessage) campusMessage(run).task,
    ];
  }

  static List<String> locked(CampusRun run) => run.phase == CampusPhase.message
      ? run.schedule.take(interruptionSlot(run)).toList()
      : const [];

  static bool isSwitch(String id) => id.startsWith(switchPrefix);
  static String switchedTo(String id) => id.substring(switchPrefix.length);

  /// Fits whole selections around any slots already spent before the event.
  /// Returns null when at least one selection would be silently truncated.
  static ({List<String> draft, List<String> schedule})? fitSelections(
      CampusRun run, Map<String, int> selections) {
    final prefix = locked(run);
    final tasksById = {
      for (final task
          in tasks(run, includeMessage: run.phase == CampusPhase.message))
        task.id: task,
    };
    final blocks = <List<String>>[];
    for (final entry in selections.entries) {
      final task = tasksById[entry.key];
      if (task == null || entry.value < 1 || entry.value > task.ap) return null;
      final already = prefix.where((id) => id == entry.key).length;
      if (entry.value > already) {
        blocks.add(List.filled(entry.value - already, entry.key));
      }
    }
    final minimumWork = blocks.fold(0, (sum, block) => sum + block.length);
    final minimum = prefix.length + minimumWork + max(0, blocks.length - 1);
    if (minimum > run.energy) return null;

    final work = tasksById.values.toList();
    ({List<String> draft, List<String> schedule})? best;
    var bestEnd = run.energy + 1;
    void visit(List<List<String>> remaining, List<String> draft) {
      if (bestEnd == minimum) return;
      if (remaining.isNotEmpty) {
        for (final block in remaining) {
          visit(remaining.where((other) => other != block).toList(),
              [...draft, ...block]);
        }
        return;
      }
      final schedule =
          arrange(work, draft, prefix: prefix, capacity: run.energy);
      if (selections.entries.any((entry) =>
          schedule.where((id) => id == entry.key).length < entry.value)) {
        return;
      }
      final end = max(prefix.length,
          schedule.lastIndexWhere((id) => id != restTask.id) + 1);
      if (end < bestEnd) {
        best = (draft: draft, schedule: schedule);
        bestEnd = end;
      }
    }

    visit(blocks, []);
    return best;
  }

  static List<String> arrange(List<CampusTask> tasks, List<String> intents,
      {List<String> prefix = const [], int capacity = slots}) {
    final byId = {for (final task in tasks) task.id: task};
    final result = [...prefix];
    String? current;
    final worked = <String, int>{};
    for (final slot in prefix) {
      if (isSwitch(slot)) {
        current = switchedTo(slot);
      } else if (byId.containsKey(slot)) {
        current = slot;
        worked.update(slot, (n) => n + 1, ifAbsent: () => 1);
      }
    }

    for (var i = 0; i < intents.length && result.length < capacity; i++) {
      final id = intents[i];
      if (id == restTask.id) {
        result.add(id);
        continue;
      }
      final task = byId[id];
      if (task == null || (worked[id] ?? 0) >= task.ap) continue;
      final switchCost = current != null && current != id ? 1 : 0;
      final workLength = task.contiguous ? task.ap : 1;
      if (task.contiguous &&
          ((worked[id] ?? 0) > 0 ||
              i + workLength > intents.length ||
              intents.skip(i).take(workLength).any((slot) => slot != id))) {
        continue;
      }
      final start = max(task.from, result.length + switchCost);
      if (start + workLength > min(task.until, capacity)) continue;
      while (result.length < start - switchCost) {
        result.add(restTask.id);
      }
      if (switchCost != 0) result.add('$switchPrefix$id');
      result.addAll(List.filled(workLength, id));
      current = id;
      worked.update(id, (n) => n + workLength, ifAbsent: () => workLength);
      i += workLength - 1;
    }
    return [...result, ...List.filled(capacity - result.length, restTask.id)];
  }

  static List<String> auto(
      CampusRun run, List<CampusTask> tasks, SchedulingStrategy strategy,
      {List<String> prefix = const []}) {
    final work = tasks.where((task) => task.metric == 'academic').toList();
    final ready = [
      for (final (i, task) in work.indexed)
        CourseProcess(
            id: task.id,
            code: task.id,
            name: task.id,
            credits: 4,
            burstW: task.ap,
            difficulty: 2,
            isGroup: false,
            isRequired: true)
          ..mlfqLevel = i == 0 ? 3 : 1,
    ];
    final remaining = {
      for (final task in work)
        task.id:
            max(0, task.ap - prefix.where((slot) => slot == task.id).length),
    };
    final order = CourseScheduler.timeline(
        courses: ready,
        strategy: strategy,
        totalAp: run.energy - prefix.length,
        caps: remaining);
    final candidates = [
      ...order,
      for (final task in tasks.where((task) => task.metric != 'academic'))
        ...List.filled(task.ap, task.id),
    ];
    return arrange(tasks, candidates, prefix: prefix, capacity: run.energy)
        .skip(prefix.length)
        .where((slot) => !isSwitch(slot))
        .toList();
  }

  static List<String> suggested(CampusRun run, String reply) {
    final left = run.schedule
        .skip(interruptionSlot(run))
        .where((id) => !isSwitch(id))
        .toList();
    final event = campusMessage(run).task;
    if (reply == 'skip') return left;
    if (run.demo) {
      final homework = 'course:${run.courses.first}';
      return [
        ...left.where((id) => id == homework),
        ...List.filled(event.ap, event.id),
        ...left.where((id) => id != homework),
      ];
    }
    return [...List.filled(event.ap, event.id), ...left];
  }

  static List<String> replySchedule(
      CampusRun run, String reply, List<CampusTask> work, List<String> draft) {
    if (reply == 'take') {
      return arrange(work, draft, prefix: locked(run), capacity: run.energy);
    }
    final event = campusMessage(run).task.id;
    final intents = draft.where((id) => id != event);
    return arrange(work, intents.toList(),
        prefix: locked(run), capacity: run.energy);
  }

  static bool canTakeSummerPath(CampusRun run, String path) => switch (path) {
        'srs' => run.research >= 8 &&
            (campusLabMember(run) ||
                run.memories.contains('lab:contact') ||
                run.demo && run.memories.contains('labEvidence')),
        'intern' => run.life >= 8,
        'personal' => true,
        _ => false,
      };

  static List<(String, String, int)> outcome(
      CampusRun run, List<CampusTask> tasks, List<String> schedule) {
    final rows = <(String, String, int)>[];
    final companion = _weeklyCompanion(run);
    var romance = run.romanceScore;
    void addRomance(String id, int amount) {
      final updated = (romance + amount).clamp(0, 99);
      rows.add(('affinity:$id', 'romance', updated - romance));
      romance = updated;
    }

    if (!run.demo) {
      for (final course in homeworkCourses(run)) {
        rows.add(('routine:course:$course', 'academic', _weeklyRoutinePoints));
        final cost = homeworkCost(run, course);
        if (cost > 0) rows.add(('homework:$course', 'sanity', -cost));
      }
    }
    for (final task in tasks) {
      final count = schedule.where((id) => id == task.id).length;
      if (task.id.startsWith('outing:')) {
        if (count > 0) {
          rows.add((task.id, 'life', count));
          if (task.contactBond == CampusBond.romance) {
            addRomance(task.id, count);
          }
        }
        continue;
      }
      if (count >= task.ap) {
        rows.add((task.id, task.metric, task.points));
        if ((task.id.startsWith('peerInvite:') ||
                task.id.startsWith('peerMeal:')) &&
            campusPeerRelationship(run, task.id.split(':')[2]) ==
                PeerRelationship.dating) {
          addRomance(task.id, 1);
        }
        if (task.contactBond == CampusBond.romance) {
          final date = campusMessage(run).relationship!;
          addRomance(task.id, date.affinity);
        }
      } else if (task.course != null) {
        if (count > 0) rows.add(('partial:${task.id}', task.metric, count * 2));
        if (run.demo ||
            (campusHasMidterm(task.course!) &&
                campusPeak(run) &&
                (task.course == run.courses.first ||
                    task.course == companion) &&
                campusWorkload(task.course!) >= 2 &&
                count == 0)) {
          rows.add(('late:${task.id}', task.metric, run.demo ? -6 : -2));
        }
      } else if (task.id == plannedLabTask.id && !run.deferredLab) {
        rows.add(('carry:${task.id}', task.metric, 0));
      } else if (task.id.startsWith(makeupPrefix)) {
        rows.add(('pending:${task.id}', task.metric, 0));
      } else if (task.id == run.messageId ||
          task.id == plannedLabTask.id ||
          task.id == campusWeeklyActivity(run).id) {
        rows.add(('expired:${task.id}', task.metric, 0));
      }
    }
    final rest = schedule.where((id) => id == restTask.id).length;
    final delta = rest == 0
        ? -min(1, run.energy - CampusRun.minEnergy)
        : min(rest, CampusRun.maxEnergy - run.energy);
    rows.add((rest == 0 ? 'tired' : 'rest', 'energy', delta));
    final missed = rows.where((row) => row.$1.startsWith('late:')).length;
    final social = rows.any((row) => row.$2 == 'life' && row.$3 > 0);
    final percentScale = run.dailyLife != null;
    final workIds = {
      for (final task in tasks)
        if (task.metric == 'academic' || task.metric == 'research') task.id
    };
    final workSlots = schedule.where(workIds.contains).length;
    final heavy =
        percentScale && workSlots >= 3 && workSlots * 2 >= schedule.length;
    final peak = percentScale && campusPeak(run);
    if (workSlots > 0) {
      final cost = percentScale ? workSlots : (workSlots + 1) ~/ 2;
      rows.add(('sanity:study', 'sanity', -cost));
    }
    if (heavy) rows.add(('sanity:workload', 'sanity', -1));
    if (peak) rows.add(('sanity:peak', 'sanity', -2));
    if (missed > 0) {
      rows.add((
        'sanity:deadlines',
        'sanity',
        percentScale || run.demo ? -missed : -1
      ));
    }
    if (rest >= 2) {
      final recovery = percentScale && !run.demo ? min(3, rest ~/ 2) : 1;
      rows.add(('sanity:rest', 'sanity', recovery));
    }
    if (rest == 0) rows.add(('sanity:overload', 'sanity', -1));
    if (social && (!percentScale || rest > 0)) {
      rows.add(('sanity:social', 'sanity', 1));
    }
    if (!run.demo) {
      final main = 'course:${run.courses.first}';
      final afterMain = schedule.lastIndexOf(main) + 1;
      if (afterMain > 0 &&
          afterMain < schedule.length &&
          !percentScale &&
          schedule[afterMain] == restTask.id &&
          rows.any((row) => row.$1 == main)) {
        rows.add(('sanity:combo', 'sanity', 1));
      }
    }
    if (run.week == 1 &&
        run.requiredProgress != null &&
        projectedDeadline(run, schedule)! < requiredSlots) {
      rows.add(('deadline:checkpoint', 'sanity', -1));
    }
    return rows;
  }

  static int? projectedDeadline(CampusRun run, List<String> schedule) {
    final progress = run.requiredProgress;
    if (progress == null || run.courses.isEmpty) return null;
    final reviewTasks = {
      for (final course in run.courses.where(campusHasMidterm)) 'course:$course'
    };
    return min(
        requiredSlots, progress + schedule.where(reviewTasks.contains).length);
  }

  static Iterable<String> homeworkCourses(CampusRun run) =>
      run.courses.toSet().where((course) => course != 'PE');

  // Older careers use an eight-point sanity meter.
  static int homeworkCost(CampusRun run, String course) {
    if (run.demo || run.dailyLife == null || course == 'PE') return 0;
    return campusExamWeek(run) &&
            campusHasMidterm(course) &&
            campusWorkload(course) == 3
        ? 2
        : 1;
  }

  static int ledgerSanityPoints(CampusRun run, String id, int value) =>
      id.startsWith('homework:') || id.startsWith('activity:')
          ? value
          : weeklySanityPoints(run, value);

  static int weeklySanityPoints(CampusRun run, int units) =>
      run.dailyLife == null ? units : units * 2;

  static Map<String, int> metricChanges(
      CampusRun run, List<(String, String, int)> rows) {
    final current = run.metrics;
    final totals = Map<String, int>.of(current);
    for (final (id, metric, change) in rows) {
      final points =
          metric == 'sanity' ? ledgerSanityPoints(run, id, change) : change;
      totals.update(metric, (value) => value + points);
    }
    if (!run.demo) {
      final scores = _studyWindow(run, rows);
      totals['academic'] =
          (scores.reduce((a, b) => a + b) / scores.length).round();
    }
    if (run.dailyLife != null) {
      totals['academic'] =
          run.study + (totals['academic']! - run.study).clamp(-4, 4);
      final social = totals['life']! - current['life']!;
      final packed = rows.any((row) => row.$1 == 'sanity:overload');
      final dailyChange =
          social > 0 ? (social / 2).ceil().clamp(1, 4) : (packed ? -2 : 0);
      totals['life'] = (current['life']! + dailyChange).clamp(0, 100);
    }
    return {
      for (final entry in totals.entries)
        entry.key: (switch (entry.key) {
              'academic' => entry.value.clamp(0, 100),
              'energy' =>
                entry.value.clamp(CampusRun.minEnergy, CampusRun.maxEnergy),
              'sanity' => entry.value.clamp(0, run.sanityMax),
              _ => max(0, entry.value),
            }) -
            current[entry.key]!,
    };
  }

  static List<int> _studyWindow(
          CampusRun run, List<(String, String, int)> rows) =>
      [
        ...run.recentStudy.skip(max(0, run.recentStudy.length - 3)),
        _weeklyStudy(rows)
      ];

  static int _weeklyStudy(List<(String, String, int)> rows) {
    final points = rows
        .where((row) => row.$2 == 'academic')
        .fold(0, (sum, row) => sum + row.$3);
    return (68 + points * 1.2).round().clamp(0, 100);
  }

  GameSave apply(GameSave save, Json args) {
    final demo = args['demo'] == true;
    final action = args['action'];
    if (action == 'selectSlot') {
      final slotId = args['slotId'];
      if (slotId is! String || !GameSave.isValidCampusSlotId(slotId)) {
        throw const FormatException('请选择有效的存档槽位');
      }
      save.syncActiveCampusSlot();
      save.activeCampusSlot = slotId;
      save.campus = save.campusSlots[slotId];
      if (save.campus case final selected?) {
        syncAchievementState(save, selected, catalog);
      }
      return save;
    }
    if (action == 'saveAsNewSlot') {
      save.syncActiveCampusSlot();
      final sourceSlot = args['sourceSlotId'] as String?;
      final sourceRun = sourceSlot != null
          ? save.campusSlots[sourceSlot]
          : save.campus;
      if (sourceRun == null) {
        throw const FormatException('当前没有可另存的存档');
      }
      final requestedTarget = args['slotId'];
      final targetSlot = GameSave.isValidCampusSlotId(requestedTarget)
          ? requestedTarget as String
          : save.nextAvailableCampusSlotId();
      final cloned = CampusRun.fromJson(
        Map<String, dynamic>.from(sourceRun.toJson()),
      );
      save.campusSlots[targetSlot] = cloned;
      if (args['switchToNew'] == true) {
        save.activeCampusSlot = targetSlot;
        save.campus = cloned;
      }
      return save;
    }
    if (action == 'deleteSlot') {
      final slotId = (args['slotId'] as String?) ?? save.activeCampusSlot;
      if (!GameSave.isValidCampusSlotId(slotId)) {
        throw const FormatException('请选择有效的存档槽位');
      }
      save.syncActiveCampusSlot();
      save.campusSlots.remove(slotId);
      if (save.activeCampusSlot == slotId) {
        save.campus = null;
      }
      return save;
    }
    if (action == 'start') {
      final requestedSlot = args['slotId'];
      if (!demo && requestedSlot is String) {
        if (!GameSave.isValidCampusSlotId(requestedSlot)) {
          throw const FormatException('请选择有效的存档槽位');
        }
        save.syncActiveCampusSlot();
        save.activeCampusSlot = requestedSlot;
      }
      final seed = args['seed'] as int? ?? now;
      final campaignWeeks = args['campaignWeeks'] as int? ?? 24;
      if (!demo && campaignWeeks != 7 && campaignWeeks != 24) {
        throw const FormatException('请选择有效的游戏周数');
      }
      final created = demo
          ? CampusRun(seed, demo: true)
          : CampusRun.fresh(seed, campaignWeeks: campaignWeeks);
      if (demo) {
        save.campusDemo = created
          ..phase = CampusPhase.plan
          ..session = 6
          ..track = 'cs'
          ..courses = ['CS306']
          ..progress = {'CS306': 35};
      } else {
        if (args.containsKey('studentName')) {
          created.studentName = _studentName(args['studentName']);
        }
        created
          ..gender = CampusRun.validGender(args['gender'])
          ..pronouns = CampusRun.validPronouns(args['pronouns'])
          ..endingHintsEnabled = args['endingHintsEnabled'] as bool? ?? true;
        final goal = args['goal'];
        if (const {'open', 'balanced', 'gpa', 'life', 'research', 'romance'}
            .contains(goal)) {
          created.goal = goal as String;
        }
        if (args.containsKey('appearance')) {
          save.appearance = CampusAppearance.fromJson(args['appearance']);
        }
        if (created.gender == 'unspecified') {
          created.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
        final majorId = args['majorId'];
        final traitId = args['traitId'];
        final selectedCourses = args['courseIds'];
        if (majorId is String || traitId is String || selectedCourses is List) {
          if (majorId is! String ||
              !majorPacks.containsKey(majorId) ||
              traitId is! String ||
              !const {
                'perfect_gpa',
                'tech_lover',
                'have_fun',
                'popular_maybe',
              }.contains(traitId) ||
              selectedCourses is! List) {
            throw const FormatException('请选择有效的专业、性格与课程');
          }
          created.majorId = majorId;
          if (!isValidCourseSelection(
            majorId,
            selectedCourses.whereType<String>(),
            sessionIndex: 1,
            progress: created,
          )) {
            throw const FormatException('请选择有效的专业、性格与课程');
          }
          created
            ..traitId = traitId
            ..enrolledCourseIds = selectedCourses.whereType<String>().toList();
          CampusRoguelikeEngine.initializeNewRun(created);
        }
        initializeWeeklyRewardTracking(created);
        final snapshots = save.campusAchievementState['runSnapshots'] as Map?;
        final prefix = 'campus:${save.activeCampusSlot}:$seed:$now';
        var ordinal = 0;
        while (snapshots?.containsKey('$prefix:$ordinal') == true) {
          ordinal++;
        }
        created.achievementRunId = '$prefix:$ordinal';
        syncAchievementState(save, created, catalog);
        CampusRoguelikeEngine.applyMoneyDelta(
          created,
          AchievementBonusSnapshot.fromRun(created)
              .points(AchievementBonusKind.startingMoney),
          countAsEarned: false,
        );
        save.campus = created;
        save.syncActiveCampusSlot();
      }
      return save;
    }
    final run = _requireRun(save, demo);
    switch (action) {
      case 'roguelikeDiscoverScene':
        _requirePlayableRun(run);
        final actionId = args['actionId'];
        final source = args['source'];
        final eventId = args['eventId'];
        final key = args['sceneKey'];
        final event = actionId is String && source is String
            ? selectApprovedCampusEvent(run, actionId, sceneSource: source) : null;
        if (event == null || event.id != eventId || key != event.sceneKeyFor(run) ||
            args['week'] != run.totalWeekPlayed || run.courseSelectionOpen) {
          throw const FormatException('场景已刷新，请重新选择');
        }
        recordApprovedCampusVisit(run, event, actionId as String, key as String);
      case 'roguelikeWeeklyClass':
        _requirePlayableRun(run);
        final id = args['taskId'];
        final buff = id is String ? CampusWeeklyClassEngine.choiceFor(id) : null;
        if (buff == null || args['week'] != run.totalWeekPlayed ||
            !CampusWeeklyClassEngine.needsClass(run)) {
          throw const FormatException('该周课程已完成或不可用');
        }
        prepareWeeklyRewardTracking(run);
        CampusWeeklyClassEngine.settle(run, buff);
        recordWeeklyBreakthroughs(run);
      case 'roguelikeAction':
        _requirePlayableRun(run);
        if (run.enrolledCourseIds.isEmpty) {
          throw const FormatException('当前存档不是 24 周校园模式');
        }
        if (run.courseSelectionOpen) {
          throw const FormatException('请先选好本期课程');
        }
        final taskId = args['taskId'];
        if (taskId is! String ||
            !const {
              'class',
              'research',
              'club',
              'social',
              'life',
              'meal',
              'work',
              'rest'
            }.contains(taskId)) {
          throw const FormatException('请选择有效行动');
        }
        ensureWeeklyExtraEventsScheduled(run);
        prepareWeeklyRewardTracking(run);
        final taskCardId = run.roguelikeCounters.remove('pendingTaskCardId');
        final actionFlipped =
            run.roguelikeCounters.remove('pendingActionFlipped') == 1;
        final advance = CampusRoguelikeEngine.performAction(
          run,
          taskId,
          taskCardId: taskCardId,
          actionFlipped: actionFlipped,
        );
        CampusShopEngine.clearActionRiskInsights(run);
        recordWeeklyBreakthroughs(run);
        if (advance.weekSettled) {
          settleWeeklyRewards(save, run, catalog);
          save.syncActiveCampusSlot();
          return save;
        }
      case 'editCampusProfile':
        if (demo) throw const FormatException('请在正式生涯修改人物档案');
        run.studentName = _studentName(args['studentName']);
        if (args.containsKey('appearance')) {
          save.appearance = CampusAppearance.fromJson(args['appearance']);
          run.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
      case 'renameCampusContact':
        final id = args['contactId'];
        final name = relationshipText(args['name'], 24);
        if (id is! String ||
            name == null ||
            !(campusPeers.containsKey(id) ||
                campusRecurringContacts.containsKey(id) ||
                run.studentHistory.containsKey(id) ||
                {
                  for (final course in {
                    ...run.enrolledCourseIds,
                    ...run.courses
                  })
                    'professor:${run.instructor(course).$2}',
                  for (final name in run.professorEncounters.values)
                    'professor:${name.$2}',
                  'professor:${run.contact(CampusBond.mentor).$2}',
                }.contains(id))) {
          throw const FormatException('请输入 1–24 个字符的人物名字');
        }
        run.contactNames[id] = name;
      case 'roguelikeCourses':
      case 'roguelikeEditCourses':
        final optionalEdit = action == 'roguelikeEditCourses';
        if (demo ||
            !(optionalEdit
                ? run.canEditCurrentCourses
                : run.courseSelectionOpen)) {
          throw const FormatException('当前不需要重选课程');
        }
        final selectedCourses = args['courseIds'];
        if (selectedCourses is! List ||
            !isValidCourseSelection(
              run.majorId,
              selectedCourses.whereType<String>(),
              sessionIndex: run.sessionIndex,
              progress: run,
            )) {
          throw const FormatException('请在当前学分上限内选课');
        }
        run
          ..enrolledCourseIds = selectedCourses.whereType<String>().toList()
          ..roguelikeCounters.remove('courseSelectionRequired');
      case 'ackCampusAchievements':
        markCampusAchievementsSeen(run);
      case 'ackWeekendShopPrompt':
        run.roguelikeCounters.remove('weekendShopPromptPending');
        acknowledgeWeeklyRewards(run);
      case 'roguelikePurchase':
        _requirePlayableRun(run);
        if (!CampusShopEngine.purchase(
            run, _requireStringArg(args, 'itemId'))) {
          throw const FormatException('余额不足或商品不可购买');
        }
      case 'roguelikeToggleLock':
        _requirePlayableRun(run);
        if (!CampusShopEngine.toggleOfferLock(
            run, _requireStringArg(args, 'itemId'))) {
          throw const FormatException('余额不足或商品不可锁定');
        }
      case 'roguelikeExtendSprint':
        CampusRoguelikeEngine.extendSprintToFullCampaign(run);
      case 'roguelikeSelectPrimaryEnding':
        final endingId = args['itemId'];
        if (endingId is String && endingId.isNotEmpty) {
          run.primaryEndingOverrideId = endingId;
        }
      case 'roguelikeEquip':
        _requirePlayableRun(run);
        if (!CampusShopEngine.equip(run, _requireStringArg(args, 'itemId'))) {
          throw const FormatException('当前无法佩戴这件物品');
        }
      case 'roguelikeUnequip':
        _requirePlayableRun(run);
        if (!CampusShopEngine.unequip(run, _requireStringArg(args, 'itemId'))) {
          throw const FormatException('当前无法卸下这件物品');
        }
      case 'roguelikeRiskInsight':
        _requirePlayableRun(run);
        final itemId = args['itemId'];
        final sceneId = args['sceneId'];
        final choiceId = args['choiceId'];
        if (itemId is! String ||
            sceneId is! String ||
            choiceId is! String ||
            !CampusShopEngine.revealRisk(run, itemId, sceneId, choiceId)) {
          throw const FormatException('无法为这个选项使用道具');
        }
      case 'roguelikeUseItem':
        _requirePlayableRun(run);
        if (!CampusShopEngine.useConsumable(
            run, _requireStringArg(args, 'itemId'))) {
          throw const FormatException('当前无法使用这件物品');
        }
      case 'roguelikeTaskBoardRefresh':
        _requirePlayableRun(run);
        if (!CampusTaskBoardEngine.refreshBoard(run)) {
          throw const FormatException('余额不足，暂时不能换一批');
        }
      case 'roguelikeTaskUnlock':
        _requirePlayableRun(run);
        final itemId = args['itemId'];
        if (itemId is! String ||
            !CampusTaskBoardEngine.unlockLockedTask(run, itemId)) {
          throw const FormatException('背包里没有符合品质的解锁道具');
        }
      case 'roguelikeSeasonPlan':
        _requirePlayableRun(run);
        final plan = args['planId'];
        if (plan is! String ||
            !const {
              'want_gpa',
              'grind_hard',
              'play_hard',
              'make_money',
              'take_rest',
              'bored_of_routine',
            }.contains(plan)) {
          throw const FormatException('请选择有效的换季重心');
        }
        run
          ..currentSeasonPlan = plan
          ..chosenSeasonPlans.add(plan);
      case 'rewind':
        final checkpoint = run.checkpoint;
        if (demo || checkpoint == null) {
          throw const FormatException('还没有可回到的检查点');
        }
        save.campus = CampusRun.fromJson(checkpoint)
          ..contactNames.addAll(run.contactNames);
        syncAchievementState(save, save.campus!, catalog);
      case 'researchSetup':
        if (demo ||
            (run.phase != CampusPhase.plan &&
                run.phase != CampusPhase.message)) {
          throw const FormatException('请在正式生涯周计划填写研究方向');
        }
        final topic = relationshipText(args['topic'], 80);
        final course = args['course'];
        final name = relationshipText(args['mentor'], 24);
        final pinned = campusLabMember(run) && run.mentorCourse != null;
        if (topic == null ||
            (run.memories.contains('work:topicExperiment') &&
                topic != run.researchTopic) ||
            (course != null && !campusMentorCourses(run).contains(course)) ||
            (pinned &&
                (course != run.mentorCourse || name != run.mentorName))) {
          throw const FormatException('请填写研究方向并选择已修或在修的课程');
        }
        run.researchTopic = topic;
        if (!pinned) {
          run.mentorCourse = course as String?;
          run.mentorName = name;
        }
      case 'peerRelationship':
        choosePeerRelationship(
            run, args['person'] as String, args['choice'] as String);
      case 'talkToStudent':
        _expect(run, CampusPhase.receipt);
        final meeting = campusStudentEncounters(run)
            .where((e) => e.id == args['id'])
            .firstOrNull;
        if (meeting == null) throw const FormatException('这次活动没有这位同学');
        final records =
            run.studentHistory.putIfAbsent(meeting.person, () => []);
        if (records.any((e) => e.id == meeting.id)) return save;
        final name = campusPeerName(run, meeting.person);
        final first = records.isEmpty;
        records.add(CampusRelationshipEpisode(
            id: meeting.id,
            bond: CampusBond.club,
            contact: name,
            title: meeting.title,
            message: meeting.greeting,
            action: ('Say hello', '聊两句'),
            success: first
                ? ('We chatted and exchanged contacts.', '我们聊了一会儿，走之前加了微信')
                : (
                    'We stayed a little longer to catch up.',
                    '又碰面了，我们留下来多聊了一会儿'
                  ),
            affinity: 1));
      case 'nameStudent':
        if (demo) throw const FormatException('请在正式生涯修改姓名');
        run.studentName = _studentName(args['studentName']);
      case 'bookFaculty':
        if (demo ||
            !(run.phase == CampusPhase.enroll ||
                run.phase == CampusPhase.plan)) {
          throw const FormatException('请在选课或安排本周时预约。');
        }
        if (run.facultyRequest?.id == args['id'] &&
            run.facultyRequest != null) {
          return save;
        }
        final visit = campusFacultyVisits(run)
            .where((v) => v.id == args['id'])
            .firstOrNull;
        if (visit == null || run.facultyRequest != null) {
          throw const FormatException('这项预约不可用。');
        }
        run.facultyRequest = visit;
      case 'cancelFaculty':
        if (run.facultyRequest != null &&
            run.messageId != run.facultyRequest!.id) {
          run.facultyRequest = null;
        }
      case 'relationships':
        if (demo) throw const FormatException('请在正式生涯设置校园关系');
        final raw = args['settings'] as Map;
        final updated = CampusRelationships.fromJson(raw);
        if ((raw['custom'] != null &&
                updated.custom == null &&
                updated.facultyCustom == null) ||
            (raw['facultyCustom'] != null &&
                updated.facultyCustom?.bond != CampusBond.mentor)) {
          throw const FormatException('请填写有效的自定义事件');
        }
        final current = run.relationships;
        final changed = jsonEncode(current.custom?.toJson()) !=
            jsonEncode(updated.custom?.toJson());
        if (changed && current.custom != null) {
          final id = 'relationCustom:${current.customRevision}';
          final previous = campusSharedEpisodes(run, current.custom!.bond)
              .where((episode) => episode.id == id)
              .firstOrNull;
          if (previous != null) run.completedCustomInvites[id] = previous;
        }
        // Older settings forms only submit the peer event.
        if (!raw.containsKey('facultyCustom') &&
            updated.facultyCustom == null) {
          updated.facultyCustom = current.facultyCustom;
        }
        final facultyChanged = jsonEncode(current.facultyCustom?.toJson()) !=
            jsonEncode(updated.facultyCustom?.toJson());
        run.relationships = updated
          ..affinity = Map.of(current.affinity)
          ..customRevision = current.customRevision + (changed ? 1 : 0)
          ..facultyRevision =
              current.facultyRevision + (facultyChanged ? 1 : 0);
      case 'enroll':
        _expect(run, CampusPhase.enroll);
        final offer = campusOffer(run);
        final choice = args['main'] as String;
        final second = args['backup'] as String?;
        if (!offer.choices.contains(choice) ||
            (second != null &&
                (choice == second || !offer.choices.contains(second)))) {
          throw const FormatException('请选择有效的主申课和备选课');
        }
        final crowded = fullSection(run, offer);
        final requests = (args['requests'] as List?)?.cast<String>();
        final captures = (args['captures'] as Map?)?.cast<String, int>();
        final companion = args['companion'] as String?;
        final live = requests != null && captures != null;
        if ((requests == null) != (captures == null) ||
            live &&
                (requests.isEmpty ||
                    requests.length > 4 ||
                    requests.toSet().length != requests.length ||
                    requests.any((id) => !offer.choices.contains(id)) ||
                    captures.entries.any((e) =>
                        !requests.contains(e.key) ||
                        !campusSeatOpen(requests.indexOf(e.key), e.value,
                            crowded: crowded == e.key)) ||
                    !captures.containsKey(choice) ||
                    companion != null && !captures.containsKey(companion)) ||
            companion != null && !live) {
          throw const FormatException('只能从本轮实际抢到的席位中选课');
        }
        final full = !live && choice == crowded;
        run.fullCourse = full ? choice : null;
        if (full && second == null) return save;
        final roster = live
            ? campusSeatPlan(run, offer, choice, companion: companion)
            : offer.plans[full ? second : choice];
        if (roster == null) throw const FormatException('课程组合不符合本段课表要求');
        final enrolled = roster;
        if (campusLoad(catalog, enrolled) != campusSessionLimit(run)) {
          throw const FormatException('课表未达到本段规定学分');
        }
        _saveCheckpoint(run);
        run.waitlist = full
            ? choice
            : live &&
                    crowded != null &&
                    requests.contains(crowded) &&
                    !captures.containsKey(crowded)
                ? crowded
                : null;
        run.rushWaitlist = live && run.waitlist != null;
        run.backup = run.waitlist == null ? null : (full ? second : choice);
        run.courses = enrolled;
        for (final course in run.courses) {
          run.instructor(course);
        }
        final grading = args['grading'];
        run.grading = const {'projects', 'exam'}.contains(grading)
            ? grading as String
            : 'balanced';
        run.progress = {
          for (final (index, id) in run.courses.indexed)
            id: index == 0 ? _mainStartingProgress : _otherStartingProgress,
        };
        run.doingPe = run.pe < 8 && args['pe'] != false;
        run.requiredProgress =
            campusStackedTerm(run) && campusLabMember(run) ? 0 : null;
        run.phase = CampusPhase.plan;
      case 'swap':
        _expect(run, CampusPhase.plan);
        final waiting = run.waitlist;
        if (waiting == null ||
            run.week != 0 ||
            args['swap'] == true && !seatOpens(run)) {
          throw const FormatException('候补选课窗口已经关闭');
        }
        if (args['swap'] == true) {
          final offer = campusOffer(run);
          final retained = run.courses
              .skip(1)
              .where((id) =>
                  campusSeatPlan(run, offer, waiting, companion: id) != null)
              .firstOrNull;
          final plan = run.rushWaitlist
              ? campusSeatPlan(run, offer, waiting, companion: retained)
              : offer.plans[waiting];
          if (plan == null) throw const FormatException('候补课的前置条件变了，请保留备选');
          run.courses = plan;
          for (final course in run.courses) {
            run.instructor(course);
          }
          run.progress = {
            for (final (i, id) in run.courses.indexed)
              id: i == 0 ? _mainStartingProgress : _otherStartingProgress,
          };
        }
        run.rushWaitlist = false;
        run.waitlist = null;
        run.backup = null;
        run.fullCourse = null;
      case 'run':
        _expect(run, CampusPhase.plan);
        final work = tasks(run);
        _saveCheckpoint(run);
        run.rushWaitlist = false;
        run.waitlist = null;
        run.backup = null;
        run.fullCourse = null;
        run.strategy =
            SchedulingStrategy.values.byName(args['strategy'] as String);
        run.schedule = arrange(work, _intents(args), capacity: run.energy);
        if (hasInterruption(run)) {
          final event = campusMessage(run);
          run.messageSlot = interruptionSlot(run);
          run.messageId = event.id;
          run.messageAp = event.task.ap;
          run.pendingRelationship = event.relationship;
          run.recordProfessor(event.relationship);
          run.phase = CampusPhase.message;
        } else {
          _settle(run, work);
        }
      case 'reply':
        _expect(run, CampusPhase.message);
        final reply = args['reply'] as String;
        final event = campusMessage(run);
        if (reply != 'take' && reply != 'skip') {
          throw const FormatException('请选择已显示的事件选项');
        }
        _saveCheckpoint(run);
        final work = tasks(run, includeMessage: true);
        run.schedule = replySchedule(run, reply, work, _intents(args));
        run.reply = reply;
        _remember(run, 'event:${event.id}');
        final makeup = event.id == 'makeupReview'
            ? run.pendingDeadlines.firstOrNull
            : null;
        _settle(run, work);
        final relationship = event.relationship;
        if (relationship != null &&
            run.ledger.any((row) => row.$1 == event.id && row.$3 > 0)) {
          run.relationshipChange = run.relationships.changeFor(relationship);
          run.relationships.affinity.update(
              relationship.bond, (value) => value + run.relationshipChange,
              ifAbsent: () => run.relationshipChange);
          if (event.id.startsWith('relationCustom:') ||
              relationship.bond == CampusBond.mentor) {
            run.completedCustomInvites[event.id] = relationship;
          }
          _remember(run, 'bond:${relationship.bond.name}');
        }
        if (run.facultyRequest?.id == event.id) run.facultyRequest = null;
        if (event.relationship != null) {
          final completed =
              run.ledger.any((row) => row.$1 == event.id && row.$3 > 0);
          run.memories
              .removeWhere((m) => m.startsWith('inviteLater:${event.id}:'));
          _remember(
              run,
              completed
                  ? 'met:${event.id}'
                  : 'inviteLater:${event.id}:${run.round}');
        }
        if (campusPunchlines.containsKey(event.id) &&
            run.ledger.any((row) => row.$1 == event.id && row.$3 > 0)) {
          _remember(run, 'keepsake:${event.id}');
        }
        if (run.ledger.any((row) => row.$1 == event.id && row.$3 > 0)) {
          if (makeup != null) _remember(run, 'cleared:$makeup');
          if (const {'seminar', 'posterBlank', 'hackSprint'}
              .contains(event.id)) {
            _remember(run, 'researchShared');
          }
          if (event.id == 'cultureAfterparty' ||
              event.id == 'farewell' ||
              campusRelationshipFollowUp(event.id)) {
            _remember(run, 'lifeFollowUp');
          }
        }
      case 'activity':
        _expect(run, CampusPhase.receipt);

        final id = args['id'];

        final activity = campusMiniGameFor(run);

        if (activity == null || activity.id != id) {
          throw const FormatException('当前周没有这个活动');
        }

        final reward = 'activity:${activity.id}:${run.round}';

        if (run.memories.contains(reward)) return save;

        final input = args['moves'];
        if (input is! List || input.any((move) => move is! int)) {
          throw const FormatException('无效的移动记录');
        }
        final moves = input.cast<int>();

        final correct = activity.play(moves, run.seed + run.round).points;

        final week = run.careerWeeks[run.round];
        if (week != null) {
          week.interactionId = activity.id;
          week.interactionScore = correct;
        }
        _remember(run, reward);

        _remember(run, 'keepsake:${activity.id}');

        if (correct > 0) {
          final gained = _extraLife(run, correct);

          run.lastMetricChange?.update('life', (value) => value + gained);

          run.ledger.add(('activity:${activity.id}', 'life', correct));
        }

        if (correct == 3 && run.sanity < run.sanityMax) {
          run.sanity++;

          run.lastMetricChange?.update('sanity', (value) => value + 1);

          run.ledger.add(('activity:${activity.id}', 'sanity', 1));
        }

      case 'next':
        if (run.phase == CampusPhase.receipt) {
          run.careerWeeks[run.round]?.stats = Map.of(run.metrics);
          if (run.demo) {
            run.phase = CampusPhase.finale;
          } else if (run.week == 0) {
            run.week = 1;
            _newWeek(run, CampusPhase.plan);
          } else {
            final grades = sessionGrades(run);
            run.transcript.addAll(grades);
            run.careerWeeks[run.round]?.grades = Map.of(grades);
            if (run.doingPe) run.pe = min(8, run.pe + 1);
            run.phase = CampusPhase.sessionEnd;
            if (args['quick'] == true) _afterSession(run);
          }
        } else {
          _expect(run, CampusPhase.sessionEnd);
          _afterSession(run);
        }
      case 'track':
        _expect(run, CampusPhase.track);
        final track = args['track'] as String;
        if (track != 'cs' && track != 'math') {
          throw const FormatException('请选择专业方向');
        }
        final target = args['targetCourse'];
        if (target != null && !campusTargetOptions(track).contains(target)) {
          throw const FormatException('请选择这个方向的目标课');
        }
        run.track = track;
        run.targetCourse = target as String?;
        run.phase = CampusPhase.summer;
      case 'summerFestival':
        _expect(run, CampusPhase.summer);
        final date = summerDragonBoat[campusCalendarYear(run)];
        if (date == null || date.$1 != 6) {
          throw const FormatException('这个暑假没有这场活动');
        }
        if (!run.memories.contains('summerFestival:${run.year}')) {
          _remember(run, 'summerFestival:${run.year}');
          _extraLife(run, 1);
        }
      case 'summer':
        _expect(run, CampusPhase.summer);
        final path = args['path'] as String;
        final showcase = args['showcase'] == true;
        if (!canTakeSummerPath(run, path)) {
          throw const FormatException('请先查看暑期机会要求');
        }
        _saveCheckpoint(run);
        run.summerPaths[run.year] = (path: path, showcase: showcase);
        switch (path) {
          case 'srs':
            run.research += 10;
            _remember(run, 'summerSrs');
            _remember(run, 'lab:baseline');
            if (showcase) _remember(run, 'poster');
          case 'intern':
            _extraLife(run, 8);
            _remember(run, showcase ? 'portfolio' : 'mentor');
          case 'personal':
            run.energy = CampusRun.maxEnergy;
            run.sanity = min(
                run.sanityMax, run.sanity + (run.dailyLife == null ? 2 : 4));
            _remember(run, showcase ? 'project' : 'holiday');
        }
        _newSession(run);
      default:
        throw const FormatException('未知的校园操作');
    }
    if (!demo) {
      final unlocks = syncAchievementState(save, run, catalog);
      if (action == 'roguelikeAction' || action == 'roguelikeWeeklyClass' ||
          action == 'roguelikePurchase' || action == 'roguelikeUseItem' ||
          action == 'roguelikeEquip') {
        recordWeeklyAchievementUnlocks(run, unlocks);
      }
      save.syncActiveCampusSlot();
    }
    return save;
  }

  static bool seatOpens(CampusRun run) => (run.seed + run.session) % 3 != 0;

  static String? fullSection(CampusRun run, CampusOffer offer) {
    if (offer.choices.length < 2) return null;
    if (run.session == 0 && offer.choices.contains('CS101')) return 'CS101';
    final lottery = (run.seed + run.session * 13) % 5;
    return lottery < 2 ? offer.choices[lottery] : null;
  }

  static String _studentName(Object? value) =>
      CampusRun.validStudentName(value) ??
      (throw const FormatException('请输入 1 到 24 个字符的姓名'));

  static Map<String, int> sessionGrades(CampusRun run) {
    final major = run.courses.first;
    return run.progress.map((course, progress) {
      final isMain = course == major;
      final start = isMain ? _mainStartingProgress : _otherStartingProgress;
      // Each session includes two weeks of routine work. Only progress above
      // that amount counts as extra practice towards the final mark.
      final practice = progress - start - 2 * _weeklyRoutinePoints;
      final coursework = practice > 0 ? (practice + 1) ~/ 2 : practice;
      final adjustment = switch (isMain ? run.grading : 'balanced') {
        'projects' => practice >= 6 ? 4 : -2,
        'exam' when run.energy < 5 => -2,
        'exam' when practice > 0 => 5,
        _ => 0,
      };
      final mark = campusBaselineMark(course) + coursework + adjustment;
      return MapEntry(course, mark.clamp(0, 100));
    });
  }

  static void _afterSession(CampusRun run) {
    if (run.session + 1 == sessions) {
      run.phase = CampusPhase.finale;
    } else if (run.session == 3) {
      run.phase = CampusPhase.summer;
    } else if (run.session == 7) {
      run.phase = CampusPhase.summer;
    } else {
      _newSession(run);
    }
  }

  static List<String> _intents(Json args) {
    final draft = List<String>.from(args['draft'] as List);
    if (draft.length > 20) throw const FormatException('计划太长');
    return draft;
  }

  static void _expect(CampusRun run, CampusPhase phase) {
    if (run.phase != phase) throw const FormatException('当前阶段不能执行这个操作');
  }

  static void _remember(CampusRun run, String key) {
    if (!run.memories.contains(key)) run.memories.add(key);
  }

  static void _saveCheckpoint(CampusRun run) {
    if (run.demo) return;
    run.checkpoint =
        jsonDecode(jsonEncode(run.toJson(includeCheckpoint: false))) as Json;
  }

  static int _extraLife(CampusRun run, int points) {
    run.life += points;
    final current = run.dailyLife;
    if (current == null) return points;
    run.dailyLife = min(100, current + min(4, points));
    return run.dailyLife! - current;
  }

  static void _settle(CampusRun run, List<CampusTask> work) {
    run.ledger = outcome(run, work, run.schedule);
    if (!run.demo) {
      final byId = {for (final task in work) task.id: task};
      final spent = <String, int>{};
      var rest = 0;
      var switches = 0;
      for (final slot in run.schedule) {
        if (slot == restTask.id) {
          rest++;
        } else if (isSwitch(slot)) {
          switches++;
        } else {
          spent.update(slot, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      final event = byId[run.messageId];
      run.careerWeeks[run.round] = CampusCareerWeek(
        round: run.round,
        rest: rest,
        switches: switches,
        eventId: run.messageId,
        eventEn: event?.title.$1,
        eventZh: event?.title.$2,
        reply: run.reply,
        actions: [
          for (final entry in spent.entries)
            if (byId[entry.key] case final task?)
              (
                id: task.id,
                en: task.title.$1,
                zh: task.title.$2,
                metric: task.contactBond == CampusBond.romance ||
                        run.ledger.any((row) =>
                            row.$1 == 'affinity:${task.id}' && row.$3 > 0)
                    ? 'romance'
                    : task.metric,
                slots: entry.value
              )
        ],
      );
    }
    run.deferredLab =
        run.ledger.any((row) => row.$1 == 'carry:${plannedLabTask.id}');
    final change = metricChanges(run, run.ledger);
    run
      ..lastMetricChange = change
      ..study += change['academic']!
      ..research += change['research']!
      ..life += run.ledger
          .where((row) => row.$2 == 'life')
          .fold<int>(0, (n, r) => n + r.$3)
      ..energy += change['energy']!
      ..sanity += change['sanity']!;
    if (run.dailyLife != null) run.dailyLife = run.dailyLife! + change['life']!;
    if (!run.demo) {
      run.recentStudy = _studyWindow(run, run.ledger);
      run.requiredProgress = projectedDeadline(run, run.schedule);
      if (run.week == 1 &&
          (run.requiredProgress ?? requiredSlots) < requiredSlots) {
        _remember(run, 'deadline:${run.session}');
      }
    }
    for (final task in work.where((task) => task.id.startsWith('outing:'))) {
      final spent = run.schedule.where((slot) => slot == task.id).length;
      if (spent == 0) continue;
      final bond = task.contactBond!;
      final before = run.relationships.points(bond);
      final after = (before + spent).clamp(0, 99);
      run.relationships.affinity[bond] = after;
      run.completedCustomInvites[task.id] =
          campusOutingMemory(run, task, spent, after - before);
      _remember(run, 'bond:${bond.name}');
      _remember(run, 'met:${task.id}');
    }
    for (final task in work.where((t) => isCampusPeerPlan(t.id))) {
      if (run.ledger.any((r) => r.$1 == task.id && r.$3 > 0)) {
        recordPeerPlan(run, task);
      }
    }
    for (final (id, metric, value) in run.ledger) {
      if (value > 0) {
        final story = campusActivityStory(id);
        if (story != null) _remember(run, 'lifeStory:$story');
        if (const {'sortRush', 'micEncore', 'commonsMaze', 'arcadeSnake'}
            .contains(id)) {
          _remember(run, 'keepsake:$id');
        }
        if (id == 'social' && !run.demo) _remember(run, 'board:${run.round}');
        final milestone = switch (id) {
          'contact' || 'referral' || 'pitch' => 'lab:contact',
          'visit' => 'lab:joined',
          'pilot' || 'baseline' || 'demoLab' => 'lab:baseline',
          'compare' => 'lab:compared',
          'share' => 'lab:shared',
          'studyBuddy' => 'study:partner',
          'teachBack' => 'study:hosted',
          _ => null,
        };
        if (milestone == 'lab:contact' || milestone == 'lab:joined') {
          run.mentorCourse ??= run.courses.firstOrNull;
        }
        if (milestone == 'lab:joined') {
          run.mentorName ??= run.relationships.contacts[CampusBond.mentor];
        }
        if (milestone != null) _remember(run, milestone);
        if (id == 'topicExperiment' || campusPaperStages.contains(id)) {
          _remember(run, 'work:$id');
        }
        if (id == 'paperDecision') _remember(run, 'paper:accepted');
        if (campusLabMember(run) &&
            const {'pilot', 'compare', 'share', 'topicExperiment'}
                .contains(id)) {
          _remember(run, 'lab:mentorActive');
        }
        if (id == 'studyBuddy') {
          _remember(run, 'bond:friendship');
          _remember(run, 'met:studyBuddy');
        }
        if (id == 'share') _remember(run, 'researchShared');
      }
      switch (metric) {
        case 'academic':
          if (id.startsWith(makeupPrefix) && value > 0) {
            _remember(run, 'cleared:${id.substring(makeupPrefix.length)}');
          }
          final course = id.split(':').last;
          if (run.progress.containsKey(course)) {
            run.progress
                .update(course, (score) => (score + value).clamp(0, 100));
          }
        case 'research':
          if (value > 0 &&
              !const {'contact', 'referral', 'pitch', 'visit'}.contains(id)) {
            _remember(run, 'labEvidence');
          }
        case 'life':
          if (id == 'social') _remember(run, 'roommate');
          if (value > 0 && id == 'cultureBooth') {
            _remember(run, 'keepsake:cultureBooth');
          }
      }
    }
    run.phase = CampusPhase.receipt;
  }

  static void _newWeek(CampusRun run, CampusPhase phase) {
    run.phase = phase;
    run.reply = null;
    run.messageId = null;
    run.messageAp = null;
    run.messageSlot = null;
    run.pendingRelationship = null;
    run.relationshipChange = 0;
    run.schedule.clear();
    run.ledger.clear();
    run.lastMetricChange = null;
  }

  static void _newSession(CampusRun run) {
    run.session++;
    run.week = 0;
    run.courses.clear();
    run.progress.clear();
    run.requiredProgress = null;
    _newWeek(run, CampusPhase.enroll);
  }
}

class RoguelikeStats {
  const RoguelikeStats({
    required this.academic,
    required this.energy,
    required this.tech,
    required this.social,
    required this.money,
  });

  final int academic;
  final int energy;
  final int tech;
  final int social;
  final int money;
}

class RoguelikeModifierProfile {
  const RoguelikeModifierProfile({
    this.academicMultiplier = 1,
    this.techMultiplier = 1,
    this.socialMultiplier = 1,
    this.moneyMultiplier = 1,
    this.energyCostMultiplier = 1,
    this.socialCostMultiplier = 1,
    this.restRecoveryBonus = 0,
    this.weekendRecoveryBonus = 0,
    this.energyMax = 100,
    this.activeIfStage2Chance,
  });

  final double academicMultiplier;
  final double techMultiplier;
  final double socialMultiplier;
  final double moneyMultiplier;
  final double energyCostMultiplier;
  final double socialCostMultiplier;
  final int restRecoveryBonus;
  final int weekendRecoveryBonus;
  final int energyMax;
  final double? activeIfStage2Chance;
}

class RoguelikeAdvanceResult {
  const RoguelikeAdvanceResult({
    required this.sessionIndex,
    required this.weekInSession,
    required this.totalWeekPlayed,
    required this.nextActionSlot,
    required this.weekSettled,
    required this.refreshShop,
    required this.checkAchievements,
    required this.requiresSeasonPlan,
    required this.requiresCourseSelection,
    required this.allowanceGranted,
    required this.campaignComplete,
  });

  final int sessionIndex;
  final int weekInSession;
  final int totalWeekPlayed;
  final int nextActionSlot;
  final bool weekSettled;
  final bool refreshShop;
  final bool checkAchievements;
  final bool requiresSeasonPlan;
  final bool requiresCourseSelection;
  final int allowanceGranted;
  final bool campaignComplete;
}

class EnergySafetyResult {
  const EnergySafetyResult({
    required this.energy,
    required this.skipNextActionSlots,
    required this.dormMushroomProgress,
    required this.triggeredSleepIn,
  });

  final int energy;
  final int skipNextActionSlots;
  final int dormMushroomProgress;
  final bool triggeredSleepIn;
}

enum RoguelikePerformanceTier { distracted, normal, exceptional }

class RoguelikePerformanceResult {
  const RoguelikePerformanceResult({
    required this.tier,
    required this.exceptionalChance,
    required this.distractedChance,
    this.sparkMultiplier,
  });

  final RoguelikePerformanceTier tier;
  final double exceptionalChance;
  final double distractedChance;
  final double? sparkMultiplier;

  double get gainMultiplier => switch (tier) {
        RoguelikePerformanceTier.distracted => .60,
        RoguelikePerformanceTier.normal => 1.0,
        RoguelikePerformanceTier.exceptional => sparkMultiplier ??
            CampusTaskBoardEngine.sparkRewardMultiplier(exceptionalChance),
      };

  int get storageCode => switch (tier) {
        RoguelikePerformanceTier.distracted => -1,
        RoguelikePerformanceTier.normal => 0,
        RoguelikePerformanceTier.exceptional => 1,
      };
}

enum CampusRecoveryMeal {
  other(0),
  canteen(CampusBalanceConfig.canteenMealPrice),
  friends(CampusBalanceConfig.friendsMealPrice),
  breakfast(CampusBalanceConfig.breakfastMealPrice);

  const CampusRecoveryMeal(this.price);
  final int price;

  static CampusRecoveryMeal forSource(String? source) => switch (source) {
    'campusBreakfast' => breakfast,
    'noodlePickup' => canteen,
    'peerMeal' => friends,
    _ => other,
  };

  static const pendingKey = 'pendingRecoveryMeal';
}

class CampusRoguelikeEngine {
  /// Unified money mutation entry point with non-negative floor clamp and
  /// consistent `totalMoneyEarned` tracking (set `countAsEarned: false` for refunds).
  static int applyMoneyDelta(
    CampusRun run,
    int delta, {
    bool countAsEarned = true,
  }) {
    if (delta == 0) return 0;
    final before = run.money;
    final next = max(0, before + delta);
    final actual = next - before;
    run.money = next;
    if (countAsEarned && actual > 0) {
      run.totalMoneyEarned += actual;
    }
    return actual;
  }

  /// Unified affordability-checked spend helper.
  static bool spendMoney(CampusRun run, int cost) {
    if (cost < 0) return false;
    if (cost == 0) return true;
    if (run.money < cost) return false;
    run.money -= cost;
    return true;
  }

  static const sessionCount = 10;
  // Legacy pacing constants remain public for source compatibility. The live
  // roguelike loop is energy-driven and no longer ends a week at this limit.
  static const baseActionPointsPerWeek = 5;
  static const maxActionPointsPerWeek = 7;
  // Kept as a source-compatible name for callers that only need the new-run
  // baseline. Runtime pacing must use [weeklyActionPointLimit].
  static const actionSlotsPerWeek = baseActionPointsPerWeek;
  static const curatedCardsPerWeek = 6;
  static const sessionAllowance = CampusBalanceConfig.sessionAllowance;
  static const sprintCampaignWeeks = CampusBalanceConfig.sprintCampaignWeeks;
  static const sprintTransitionStartWeek =
      CampusBalanceConfig.sprintTransitionStartWeek;
  static const sprintTransitionEndWeek =
      CampusBalanceConfig.sprintTransitionEndWeek;
  static const sprintTransitionMultiplier =
      CampusBalanceConfig.sprintTransitionMultiplier;

  static bool isSprintTransitionWeek(CampusRun run) =>
      (run.roguelikeCounters['extendedFromSprint'] ?? 0) == 1 &&
      run.totalWeekPlayed >= sprintTransitionStartWeek &&
      run.totalWeekPlayed <= sprintTransitionEndWeek;

  static double sprintTransitionGainMultiplier(CampusRun run) =>
      isSprintTransitionWeek(run) ? sprintTransitionMultiplier : 1.0;

  /// Seamlessly continues a completed 7-week sprint into the 24-week campaign
  /// while keeping all stats, items, relationships, memories, and IF progress.
  static void extendSprintToFullCampaign(CampusRun run) {
    if (run.campaignWeeks >= totalCampaignWeeks) return;
    run
      ..campaignWeeks = totalCampaignWeeks
      ..sessionIndex = 2
      ..weekInSession = 4
      ..totalWeekPlayed = sprintTransitionStartWeek
      ..phase = CampusPhase.plan
      ..scheduledRandomEventWeek = 0
      ..scheduledRandomEventIds = [];
    run.roguelikeCounters
      ..['campaignComplete'] = 0
      ..['actionSlot'] = 1
      ..['extendedFromSprint'] = 1
      ..['sprintCompleted'] = 1
      ..['courseSelectionRequired'] = 1;
    CampusTaskBoardEngine.resetForNewWeek(run);
    ensureWeeklyExtraEventsScheduled(run);
  }
  static const lightActionEnergyCost =
      CampusBalanceConfig.lightActionEnergyCost;
  static const heavyActionEnergyCost =
      CampusBalanceConfig.heavyActionEnergyCost;
  static const deepRestMaxActions = CampusBalanceConfig.deepRestMaxActions;
  static const normalRestBaseRecovery =
      CampusBalanceConfig.normalRestBaseRecovery;
  static const exhaustedRecoveryRatio =
      CampusBalanceConfig.exhaustedRecoveryRatio;
  static const exhaustedRecoveryFloor =
      CampusBalanceConfig.exhaustedRecoveryFloor;
  static const wellRestedActionCount =
      CampusBalanceConfig.wellRestedActionCount;
  static const lowEnergyHookRouteIds = {
    'sloth',
    'galaxy_railway',
    'wrath',
  };

  static int weeklyActionPointLimit(CampusRun run) => baseActionPointsPerWeek;

  static int maxWeeksInSession(int sessionIndex) {
    _validateSession(sessionIndex);
    return sessionIndex <= 2 ? 4 : 2;
  }

  static List<int> displayedWeeksForSession(int sessionIndex) {
    _validateSession(sessionIndex);
    return sessionIndex <= 2 ? const [1, 3, 5, 7] : const [2, 6];
  }

  static int get totalCampaignWeeks => List.generate(
        sessionCount,
        (index) => maxWeeksInSession(index + 1),
      ).fold(0, (sum, weeks) => sum + weeks);

  static int displayedWeek(int sessionIndex, int weekInSession) {
    final weeks = displayedWeeksForSession(sessionIndex);
    if (weekInSession < 1 || weekInSession > weeks.length) {
      throw RangeError.range(weekInSession, 1, weeks.length, 'weekInSession');
    }
    return weeks[weekInSession - 1];
  }

  static RoguelikeAdvanceResult advanceAfterAction({
    required int sessionIndex,
    required int weekInSession,
    required int totalWeekPlayed,
    required int actionSlot,
    int campaignWeeks = 24,
    int actionPointLimit = baseActionPointsPerWeek,
  }) {
    if (campaignWeeks != sprintCampaignWeeks &&
        campaignWeeks != totalCampaignWeeks) {
      throw ArgumentError.value(
        campaignWeeks,
        'campaignWeeks',
        '仅支持 7 周快局或 24 周主线',
      );
    }
    if (campaignWeeks == sprintCampaignWeeks) {
      return _advanceSprintAfterAction(
        sessionIndex: sessionIndex,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        actionSlot: actionSlot,
        actionPointLimit: actionPointLimit,
      );
    }
    _validateSession(sessionIndex);
    final maxWeeks = maxWeeksInSession(sessionIndex);
    if (weekInSession < 1 || weekInSession > maxWeeks) {
      throw RangeError.range(weekInSession, 1, maxWeeks, 'weekInSession');
    }
    if (totalWeekPlayed < 1 || totalWeekPlayed > totalCampaignWeeks) {
      throw RangeError.range(
        totalWeekPlayed,
        1,
        totalCampaignWeeks,
        'totalWeekPlayed',
      );
    }
    if (actionPointLimit < baseActionPointsPerWeek ||
        actionPointLimit > maxActionPointsPerWeek) {
      throw RangeError.range(
        actionPointLimit,
        baseActionPointsPerWeek,
        maxActionPointsPerWeek,
        'actionPointLimit',
      );
    }
    if (actionSlot < 1 || actionSlot > actionPointLimit) {
      throw RangeError.range(
        actionSlot,
        1,
        actionPointLimit,
        'actionSlot',
      );
    }
    if (actionSlot < actionPointLimit) {
      return RoguelikeAdvanceResult(
        sessionIndex: sessionIndex,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        nextActionSlot: actionSlot + 1,
        weekSettled: false,
        refreshShop: false,
        checkAchievements: false,
        requiresSeasonPlan: false,
        requiresCourseSelection: false,
        allowanceGranted: 0,
        campaignComplete: false,
      );
    }

    final sessionEnded = weekInSession == maxWeeks;
    final campaignComplete = sessionEnded && sessionIndex == sessionCount;
    return RoguelikeAdvanceResult(
      sessionIndex:
          sessionEnded && !campaignComplete ? sessionIndex + 1 : sessionIndex,
      weekInSession: campaignComplete
          ? weekInSession
          : (sessionEnded ? 1 : weekInSession + 1),
      totalWeekPlayed: campaignComplete ? totalWeekPlayed : totalWeekPlayed + 1,
      nextActionSlot: campaignComplete ? actionPointLimit : 1,
      weekSettled: true,
      refreshShop: true,
      checkAchievements: true,
      requiresSeasonPlan: sessionEnded && !campaignComplete,
      requiresCourseSelection: sessionEnded && !campaignComplete,
      allowanceGranted:
          sessionEnded && !campaignComplete ? sessionAllowance : 0,
      campaignComplete: campaignComplete,
    );
  }

  static RoguelikeAdvanceResult _advanceSprintAfterAction({
    required int sessionIndex,
    required int weekInSession,
    required int totalWeekPlayed,
    required int actionSlot,
    required int actionPointLimit,
  }) {
    if (sessionIndex != 1) {
      throw RangeError.range(sessionIndex, 1, 1, 'sessionIndex');
    }
    if (weekInSession < 1 || weekInSession > sprintCampaignWeeks) {
      throw RangeError.range(
        weekInSession,
        1,
        sprintCampaignWeeks,
        'weekInSession',
      );
    }
    if (totalWeekPlayed < 1 || totalWeekPlayed > sprintCampaignWeeks) {
      throw RangeError.range(
        totalWeekPlayed,
        1,
        sprintCampaignWeeks,
        'totalWeekPlayed',
      );
    }
    if (actionPointLimit < baseActionPointsPerWeek ||
        actionPointLimit > maxActionPointsPerWeek) {
      throw RangeError.range(
        actionPointLimit,
        baseActionPointsPerWeek,
        maxActionPointsPerWeek,
        'actionPointLimit',
      );
    }
    if (actionSlot < 1 || actionSlot > actionPointLimit) {
      throw RangeError.range(
        actionSlot,
        1,
        actionPointLimit,
        'actionSlot',
      );
    }
    if (actionSlot < actionPointLimit) {
      return RoguelikeAdvanceResult(
        sessionIndex: 1,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        nextActionSlot: actionSlot + 1,
        weekSettled: false,
        refreshShop: false,
        checkAchievements: false,
        requiresSeasonPlan: false,
        requiresCourseSelection: false,
        allowanceGranted: 0,
        campaignComplete: false,
      );
    }

    final campaignComplete = totalWeekPlayed == sprintCampaignWeeks;
    final midpoint = totalWeekPlayed == 4;
    return RoguelikeAdvanceResult(
      sessionIndex: 1,
      weekInSession: campaignComplete ? sprintCampaignWeeks : weekInSession + 1,
      totalWeekPlayed:
          campaignComplete ? sprintCampaignWeeks : totalWeekPlayed + 1,
      nextActionSlot: campaignComplete ? actionPointLimit : 1,
      weekSettled: true,
      refreshShop: true,
      checkAchievements: true,
      requiresSeasonPlan: midpoint,
      requiresCourseSelection: false,
      allowanceGranted: midpoint ? sessionAllowance : 0,
      campaignComplete: campaignComplete,
    );
  }

  static RoguelikeStats initialStatsForTrait(String traitId) {
    final cfg = campusTraitConfigFor(traitId);
    return RoguelikeStats(
      academic: cfg.initialAcademic,
      energy: cfg.initialEnergy,
      tech: cfg.initialTech,
      social: cfg.initialSocial,
      money: cfg.initialMoney,
    );
  }

  static void initializeNewRun(CampusRun run) {
    final stats = initialStatsForTrait(run.traitId);
    run.roguelikeCounters['weekStartEnergy'] = stats.energy;
    run
      ..academic = stats.academic
      ..energy = stats.energy
      ..tech = stats.tech
      ..social = stats.social
      ..money = run.campaignWeeks == sprintCampaignWeeks
          ? stats.money + CampusBalanceConfig.sprintStartingMoneyBonus
          : stats.money;
    CampusTaskBoardEngine.ensureBoard(run);
    ensureWeeklyExtraEventsScheduled(run);
  }

  static const mealRecoveryEnergy = CampusBalanceConfig.mealRecoveryEnergy;
  static const mealRecoveryHintThreshold =
      CampusBalanceConfig.mealRecoveryHintThreshold;
  static const weeklyRecoveryMeals = CampusBalanceConfig.weeklyRecoveryMeals;

  static int recoveryMealsUsed(CampusRun run) =>
      run.roguelikeCounters['recoveryMealWeek'] == run.totalWeekPlayed
          ? run.roguelikeCounters['recoveryMealsUsed'] ?? 0 : 0;

  static bool canUseRecoveryMeal(CampusRun run, CampusRecoveryMeal meal) =>
      meal != CampusRecoveryMeal.other &&
      recoveryMealsUsed(run) < weeklyRecoveryMeals;

  static int recoveryMealPrice(CampusRun run, CampusRecoveryMeal meal) =>
      canUseRecoveryMeal(run, meal) ? meal.price : 0;


  /// Multiplier on class energy cost derived from enrolled courses' workload (1..5).
  static double classWorkloadEnergyMultiplier(CampusRun run) {
    if (run.enrolledCourseIds.isEmpty) return 1.0;
    final total = run.enrolledCourseIds
        .fold<int>(0, (sum, id) => sum + courseWorkload(id));
    final avg = total / run.enrolledCourseIds.length;
    return (1.0 + (avg - CampusBalanceConfig.courseWorkloadMidpoint) * CampusBalanceConfig.courseWorkloadSlope).clamp(CampusBalanceConfig.courseWorkloadMinMultiplier, CampusBalanceConfig.courseWorkloadMaxMultiplier);
  }

  /// High academic/tech mastery lowers the energy cost of matching heavy actions.
  static int masteryEnergyDiscount(CampusRun run, String actionId) =>
      switch (actionId) {
        'class' => run.academic >= CampusBalanceConfig.masteryTier2Threshold
            ? CampusBalanceConfig.masteryAcademicResearchTier2Discount
            : run.academic >= CampusBalanceConfig.masteryTier1Threshold
                ? CampusBalanceConfig.masteryTier1Discount
                : 0,
        'research' => run.tech >= CampusBalanceConfig.masteryTier2Threshold
            ? CampusBalanceConfig.masteryAcademicResearchTier2Discount
            : run.tech >= CampusBalanceConfig.masteryTier1Threshold
                ? CampusBalanceConfig.masteryTier1Discount
                : 0,
        'work' => max(run.academic, run.tech) >=
                CampusBalanceConfig.masteryTier2Threshold
            ? CampusBalanceConfig.masteryWorkTier2Discount
            : max(run.academic, run.tech) >=
                    CampusBalanceConfig.masteryTier1Threshold
                ? CampusBalanceConfig.masteryTier1Discount
                : 0,
        _ => 0,
      };

  /// Energy charged by the action itself, before dialogue effects or recovery.
  static int actionEnergyCost(
    CampusRun run,
    String actionId, {
    ItemModifierPipeline? pipeline,
    CampusRecoveryMeal meal = CampusRecoveryMeal.other,
  }) {
    if (actionId == 'rest' ||
        (actionId == 'meal' && canUseRecoveryMeal(run, meal))) {
      return 0;
    }
    final baseCost = switch (actionId) {
      'class' =>
        (heavyActionEnergyCost * classWorkloadEnergyMultiplier(run)).round(),
      'research' || 'work' => heavyActionEnergyCost,
      _ => lightActionEnergyCost,
    };
    final cost = max(
      CampusBalanceConfig.minActionEnergyCost,
      discountedEnergyCost(run, baseCost, pipeline: pipeline) -
          masteryEnergyDiscount(run, actionId),
    );
    return actionId == 'research' && WeeklyClassBuff.practice.remaining(run) > 0
        ? max(CampusBalanceConfig.minActionEnergyCost,
            cost - WeeklyClassBuff.labEnergyDiscount)
        : cost;
  }

  static int discountedEnergyCost(CampusRun run, int baseCost, {
    ItemModifierPipeline? pipeline,
  }) {
    final base = (pipeline ?? ItemModifierPipeline.forRun(run)).energyCost(
      baseCost: baseCost,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    final steadyMind = (run.roguelikeCounters['steadyMindWeek'] ?? 0) > 0;
    return max(0, base - (steadyMind ? CampusBalanceConfig.steadyMindEnergyDiscount : 0));
  }

  static int energyMaxForRun(CampusRun run) {
    final profile = modifierProfile(
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    return (profile.energyMax +
                CampusShopEngine.ownedPacingUpgradeModifier(run, 'energyMax'))
            .clamp(1, CampusBalanceConfig.energyCapMaxBeforeAchievements) +
        AchievementBonusSnapshot.fromRun(run)
            .points(AchievementBonusKind.energyMax);
  }

  /// A dialogue and its associated action share exactly one spark roll.
  /// The pending record stays on the draft until the action is saved.
  static RoguelikePerformanceResult prepareActionPerformance(
    CampusRun run,
    String actionId, {
    Random? rng,
  }) {
    final counters = run.roguelikeCounters;
    counters.removeWhere((key, _) =>
        key.startsWith('sparkBase:') || key.startsWith('sparkGain:'));
    final slot = counters['actionSlot'] ?? 1;
    final actionRandom = rng ??
        Random(stableActionSeed(
          runSeed: run.seed,
          totalWeekPlayed: run.totalWeekPlayed,
          actionSlot: slot,
          actionId: actionId,
        ));
    final chance = CampusTaskBoardEngine.inspirationChance(
      run,
      isStudy: actionId == 'class',
    );
    final sparkPipeline = ItemModifierPipeline.forRun(run);
    final equipment = sparkPipeline.sparkMultiplierBonus +
        sparkPipeline.lowEnergySparkMultiplierBonus(run.energy);
    final achievement = AchievementBonusSnapshot.fromRun(run)
        .fraction(AchievementBonusKind.researchSpark);
    final ignition = (counters['sparkIgnitionMultiplierPoints'] ?? 0) / 100;
    final base = CampusTaskBoardEngine.sparkRewardMultiplier(chance);
    final multiplier = CampusTaskBoardEngine.totalSparkMultiplier(run, chance);
    counters
      ..remove('sparkIgnitionPercent')
      ..remove('sparkIgnitionMultiplierPoints');
    final performance = rollActionPerformance(
      energyBeforeAction: run.energy,
      inspirationChance: chance,
      sparkMultiplier: multiplier,
      rng: actionRandom,
    );
    counters
      ..['pendingSparkRoll'] = 1
      ..['lastActionPerformance'] = performance.storageCode
      ..['lastInspirationPercent'] = (chance * 100).round()
      ..['lastInspirationBps'] = (chance * 10000).round()
      ..['sparkMissStreak'] = performance.storageCode == 1
          ? 0
          : ((counters['sparkMissStreak'] ?? 0) + 1).clamp(0, CampusSparkAndTaskBalance.maxSparkMissStreak)
      ..['lastSparkMultiplier'] = (multiplier * 100).round()
      ..['lastSparkBase'] = (base * 100).round()
      ..['lastSparkEquipment'] = (equipment * 100).round()
      ..['lastSparkAchievement'] = (achievement * 100).round()
      ..['lastSparkIgnition'] = (ignition * 100).round();
    return performance;
  }

  static RoguelikeAdvanceResult performAction(
    CampusRun run,
    String actionId, {
    Random? rng,
    int? taskCardId,
    bool actionFlipped = false,
    CampusRecoveryMeal meal = CampusRecoveryMeal.other,
  }) {
    CampusEngine._requirePlayableRun(run);
    if (!const {
      'class',
      'research',
      'club',
      'social',
      'life',
      'meal',
      'work',
      'rest'
    }.contains(actionId)) {
      throw ArgumentError.value(actionId, 'actionId', '未知校园行动');
    }
    final taskCard = taskCardId == null
        ? null
        : CampusTaskBoardEngine.cardForAction(run, taskCardId, actionId);
    if (taskCardId != null && taskCard == null) {
      throw const FormatException('这张任务卡已经失效，请重新选择');
    }
    run.lastSurpriseDropItemId = null;
    run.roguelikeCounters
      ..['lastActionGain'] = 0
      ..['lastActionEnergyCost'] = 0;
    final pipeline = ItemModifierPipeline.forRun(run);
    final approved = run.roguelikeCounters.remove(approvedCoreChoiceApplied) == 1;
    final pendingMeal = run.roguelikeCounters.remove(CampusRecoveryMeal.pendingKey);
    if (pendingMeal != null && pendingMeal >= 0 && pendingMeal < CampusRecoveryMeal.values.length) {
      meal = CampusRecoveryMeal.values[pendingMeal];
    }
    final mealPrice = actionId == 'meal' && !approved ? recoveryMealPrice(run, meal) : 0;
    if (mealPrice > run.money) throw const FormatException('生活费不够这顿饭');
    final actionCost = approved ? 0 : actionEnergyCost(run, actionId, pipeline: pipeline, meal: meal);
    final preDialogueEnergy = run.roguelikeCounters.remove('preDialogueEnergy');
    if (actionId != 'rest' && (preDialogueEnergy ?? run.energy) < actionCost) {
      run.roguelikeCounters.remove('pendingSparkRoll');
      return _settleEnergyDrivenWeek(run, exhausted: true);
    }
    if (actionId == 'rest') {
      run.memories.add('roguelike:rest');
      return _settleEnergyDrivenWeek(run, exhausted: false);
    }
    final energyBeforeAction = preDialogueEnergy ?? run.energy;
    var slot = run.roguelikeCounters['actionSlot'] ?? 1;
    final wellRested = (run.roguelikeCounters['wellRestedActions'] ?? 0) > 0;
    final hotStreak = (run.roguelikeCounters['hotStreakActions'] ?? 0) > 0 &&
        (actionId == 'class' || actionId == 'research');
    final actionRandom = rng ??
        Random(stableActionSeed(
          runSeed: run.seed,
          totalWeekPlayed: run.totalWeekPlayed,
          actionSlot: slot,
          actionId: actionId,
        ));
    final counters = run.roguelikeCounters;
    final sparkEligible = actionId != 'rest' && actionId != 'meal';
    final performance = !sparkEligible
        ? const RoguelikePerformanceResult(tier: RoguelikePerformanceTier.normal,
            exceptionalChance: 0, distractedChance: 0)
        : counters['pendingSparkRoll'] == 1
        ? RoguelikePerformanceResult(
            tier: switch (counters['lastActionPerformance']) {
              1 => RoguelikePerformanceTier.exceptional,
              -1 => RoguelikePerformanceTier.distracted,
              _ => RoguelikePerformanceTier.normal,
            },
            exceptionalChance: (counters['lastInspirationBps'] ?? 0) / 10000,
            distractedChance: 0,
            sparkMultiplier: (counters['lastSparkMultiplier'] ??
                    (CampusSparkAndTaskBalance.baseSparkMultiplier * 100).round()) /
                100,
          )
        : prepareActionPerformance(run, actionId, rng: actionRandom);
    counters.remove('pendingSparkRoll');
    final spark = performance.tier == RoguelikePerformanceTier.exceptional
        ? performance.gainMultiplier
        : 1.0;
    final academicAction = actionId == 'class' || actionId == 'research';
    final notesBoosted = academicAction && WeeklyClassBuff.notes.remaining(run) > 0;
    final baselinePerformance =
        (performance.tier == RoguelikePerformanceTier.distracted
                ? CampusBalanceConfig.distractedPerformanceMultiplier
                : 1.0) *
            sprintTransitionGainMultiplier(run);
    int applySpark(String stat, int base) =>
        CampusTaskBoardEngine.boostPositiveReward(run, stat, base, spark,
            eligibleAtZero: true);
    run.roguelikeCounters.update(
      'performance${performance.tier.name}',
      (value) => value + 1,
      ifAbsent: () => 1,
    );

    var actionGain = 0;
    final sprint = run.campaignWeeks == sprintCampaignWeeks;
    final studyGain = CampusBalanceConfig.baseStudyGain(sprint: sprint);
    final socialGain = CampusBalanceConfig.baseSocialGain(sprint: sprint);
    switch (actionId) {
      case 'class':
        if (!approved) {
        actionGain = pipeline.positiveStatGain(
          stat: 'academic',
          baseGain: studyGain,
          currentValue: run.academic,
          energyBeforeAction: energyBeforeAction,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
          performanceMultiplier: baselinePerformance *
              (hotStreak ? CampusBalanceConfig.hotStreakMultiplier : 1.0) *
              (notesBoosted ? WeeklyClassBuff.notesMultiplier : 1.0),
          rng: actionRandom,
        );
        actionGain = applySpark('academic', actionGain);
        run.academic += actionGain;
        }
        run.roguelikeCounters.update(
          'studyActionCount',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.roguelikeCounters['classThisWeek'] = 1;
        break;
      case 'research':
        if (!approved) {
        actionGain = pipeline.positiveStatGain(
          stat: 'tech',
          baseGain: studyGain,
          currentValue: run.tech,
          energyBeforeAction: energyBeforeAction,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
          performanceMultiplier: baselinePerformance *
              (hotStreak ? CampusBalanceConfig.hotStreakMultiplier : 1.0) *
              (notesBoosted ? WeeklyClassBuff.notesMultiplier : 1.0),
          rng: actionRandom,
        );
        actionGain = applySpark('tech', actionGain);
        run.tech += actionGain;
        }
        run.roguelikeCounters.update(
          'researchPosterCoreEvents',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.roguelikeCounters.update(
          'researchActionCount',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.roguelikeCounters.update(
          'researchActionsThisWeek',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        break;
      case 'club' || 'social' || 'life' || 'meal':
        final simpleCanteenMeal = mealPrice > 0 && meal == CampusRecoveryMeal.canteen;
        if (!approved && !simpleCanteenMeal) {
        actionGain = pipeline.positiveStatGain(
          stat: 'social',
          baseGain: socialGain,
          currentValue: run.social,
          energyBeforeAction: energyBeforeAction,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
          performanceMultiplier: baselinePerformance,
          rng: actionRandom,
        );
        actionGain = applySpark('social', actionGain);
        run.social += actionGain;
        }
        if (!simpleCanteenMeal) {
        run.roguelikeCounters.update(
          'socialActionCount',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.roguelikeCounters.update(
          'lifeTravelClubActions',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.roguelikeCounters.update(
          'campusLifeActionCount',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        }
        if (actionId == 'meal') {
          run.roguelikeCounters.update(
            'mealOutingCount',
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        break;
      case 'work':
        actionGain = (pipeline.moneyGain(
                  baseGain: CampusBalanceConfig.baseWorkMoney(sprint: sprint),
                  traitId: run.traitId,
                  currentSeasonPlan: run.currentSeasonPlan,
                ) *
                baselinePerformance)
            .round();
        actionGain = applySpark('money', actionGain);
        actionGain = AchievementBonusSnapshot.enhancedPayout(run, actionGain,
            source: 'work:money');
        applyMoneyDelta(run, actionGain);
        break;
      case 'rest':
        // Handled before the performance roll because resting ends the week.
        break;
    }
    var comboAdvanced = false;
    final matchedCards = CampusTaskBoardEngine.matchingActiveCards(
      run,
      actionId,
      primaryCardId: taskCard?.id,
    );
    if (matchedCards.isNotEmpty) {
      final didFlip = actionFlipped ||
          performance.tier == RoguelikePerformanceTier.distracted;
      var totalTaskReward = 0;
      int? firstComboBefore;
      var latestComboAfter = run.flowCombo;
      for (final matched in matchedCards) {
        final completion = CampusTaskBoardEngine.completeTask(
          run,
          matched,
          sparkMultiplier: spark,
          flipped: didFlip,
        );
        firstComboBefore ??= completion.comboBefore;
        latestComboAfter = completion.comboAfter;
        totalTaskReward += completion.rewardAmount;
      }
      run.roguelikeCounters
        ..['lastTaskComboBefore'] = firstComboBefore ?? 0
        ..['lastTaskComboAfter'] = latestComboAfter
        ..['lastTaskRewardAmount'] = totalTaskReward
        ..['lastTasksCompletedCount'] = matchedCards.length;
      comboAdvanced = latestComboAfter > (firstComboBefore ?? 0);
    } else if (actionFlipped ||
        performance.tier == RoguelikePerformanceTier.distracted) {
      run.flowCombo = 0;
    }
    if (performance.tier == RoguelikePerformanceTier.exceptional ||
        comboAdvanced) {
      run.roguelikeCounters.update(
        'inspirationOrComboCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (!approved) {
    final drop = CampusTaskBoardEngine.rollDirectedDrop(
      run,
      actionId,
      inspired: performance.tier == RoguelikePerformanceTier.exceptional,
    );
    final surprise = CampusTaskBoardEngine.rollSurpriseDrop(run, actionId);
    run.roguelikeCounters['lastDailyDrop'] = drop.dropped ? 1 : 0;
    run.roguelikeCounters['lastSurpriseDrop'] = surprise.dropped ? 1 : 0;
    } else {
      counters['lastDailyDrop'] = 0;
      counters['lastSurpriseDrop'] = 0;
    }
    run.roguelikeCounters
      ..['lastActionGain'] = actionGain
      ..['lastActionEnergyCost'] = actionCost;
    run.energy -= actionCost;
    if (performance.tier == RoguelikePerformanceTier.exceptional) {
      final sparkEnergy = pipeline.sparkEnergyRecoveryBonus;
      if (sparkEnergy > 0) {
        final cap = energyMaxForRun(run);
        if (run.energy < cap) run.energy = min(cap, run.energy + sparkEnergy);
      }
      final sparkMoney = pipeline.sparkMoneyBonus;
      if (sparkMoney > 0) {
        applyMoneyDelta(run, sparkMoney);
      }
      if (pipeline.sparkAutoRefreshBoard) {
        CampusTaskBoardEngine.grantFreeRefresh(run);
        run.roguelikeCounters['lastSparkAutoRefreshed'] = 1;
      }
    }
    if (mealPrice > 0) {
      final used = recoveryMealsUsed(run);
      counters
        ..['recoveryMealWeek'] = run.totalWeekPlayed
        ..['recoveryMealsUsed'] = used + 1;
      applyMoneyDelta(run, -mealPrice, countAsEarned: false);
      final cap = energyMaxForRun(run);
      if (run.energy < cap) run.energy = min(cap, run.energy + mealRecoveryEnergy);
    }
    if (notesBoosted) WeeklyClassBuff.notes.consume(run);
    if (actionId == 'research') WeeklyClassBuff.practice.consume(run);
    if (wellRested) {
      final remaining =
          max(0, (run.roguelikeCounters['wellRestedActions'] ?? 0) - 1);
      if (remaining == 0) {
        run.roguelikeCounters.remove('wellRestedActions');
      } else {
        run.roguelikeCounters['wellRestedActions'] = remaining;
      }
    }
    if (hotStreak) {
      final remaining =
          max(0, (run.roguelikeCounters['hotStreakActions'] ?? 0) - 1);
      if (remaining == 0) {
        run.roguelikeCounters.remove('hotStreakActions');
      } else {
        run.roguelikeCounters['hotStreakActions'] = remaining;
      }
    }
    run.memories.add('roguelike:$actionId');
    if (actionId != 'class' && actionId != 'research') {
      run.roguelikeCounters['weekHadNonAcademic'] = 1;
    }
    if (run.energy <= 0) {
      return _settleEnergyDrivenWeek(run, exhausted: true);
    }
    run.roguelikeCounters['actionSlot'] = slot + 1;
    return RoguelikeAdvanceResult(
      sessionIndex: run.sessionIndex,
      weekInSession: run.weekInSession,
      totalWeekPlayed: run.totalWeekPlayed,
      nextActionSlot: slot + 1,
      weekSettled: false,
      refreshShop: false,
      checkAchievements: false,
      requiresSeasonPlan: false,
      requiresCourseSelection: false,
      allowanceGranted: 0,
      campaignComplete: false,
    );
  }

  static int actionsTakenThisWeek(CampusRun run) =>
      max(0, (run.roguelikeCounters['actionSlot'] ?? 1) - 1);

  static bool isDeepRestEligible(CampusRun run) =>
      actionsTakenThisWeek(run) <= deepRestMaxActions;

  static int weekStartEnergyForRun(CampusRun run) {
    final cap = energyMaxForRun(run);
    final stored = run.roguelikeCounters['weekStartEnergy'] ??
        run.roguelikeCounters['lastWeekRestoredEnergy'];
    final baseline =
        stored ?? max(run.energy, initialStatsForTrait(run.traitId).energy);
    return baseline.clamp(1, cap);
  }

  static int exhaustedRecoveryPreview(CampusRun run) {
    final cap = energyMaxForRun(run);
    final recovered = (cap * exhaustedRecoveryRatio).round();
    return min(cap, max(exhaustedRecoveryFloor, recovered));
  }

  static int restEnergyPreview(CampusRun run) {
    final cap = energyMaxForRun(run);
    if (isDeepRestEligible(run)) return cap;
    final base = ItemModifierPipeline.forRun(run).restRecovery(
      baseRecovery: normalRestBaseRecovery, traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan, isWeekend: true);
    final ratio = cap > 0 ? (run.energy / cap).clamp(0.0, 1.0) : 0.0;
    final linearGain = max(base, (base * (0.90 + 0.30 * (1.0 - ratio))).round());
    return min(cap, run.energy + linearGain +
        CampusShopEngine.ownedPacingUpgradeModifier(run, 'weeklyRestBonus'));
  }

  static RoguelikeAdvanceResult _settleEnergyDrivenWeek(
    CampusRun run, {
    required bool exhausted,
  }) {
    final settledWeek = run.totalWeekPlayed;
    final missedDeadline = run.pendingExtraEvents.any((pending) =>
        pending.dueWeek <= settledWeek &&
        !run.memories.contains('extraEvent:${pending.eventId}'));
    final endingEnergy = run.energy;
    final energyMax = energyMaxForRun(run);
    final earlyRest = !exhausted && isDeepRestEligible(run);
    if (exhausted) {
      run
        ..energy = exhaustedRecoveryPreview(run)
        ..flowCombo = 0
        ..roguelikeCounters.remove('wellRestedActions');
      run.roguelikeCounters
        ..update(
          'dormMushroomProgress',
          (value) => value + 1,
          ifAbsent: () => 1,
        )
        ..update(
          'emergencyRecoveryCount',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
    } else if (earlyRest) {
      run
        ..energy = energyMax
        ..roguelikeCounters['wellRestedActions'] = wellRestedActionCount;
    } else {
      run
        ..energy = restEnergyPreview(run)
        ..roguelikeCounters.remove('wellRestedActions');
    }
    run.roguelikeCounters
      ..['lastWeekEndReason'] = exhausted
          ? 3
          : earlyRest
              ? 1
              : 2
      ..['lastWeekEndingEnergy'] = endingEnergy
      ..['lastWeekRestoredEnergy'] = run.energy
      ..['weekStartEnergy'] = run.energy;

    final pacing = advanceAfterAction(
      sessionIndex: run.sessionIndex,
      weekInSession: run.weekInSession,
      totalWeekPlayed: run.totalWeekPlayed,
      actionSlot: baseActionPointsPerWeek,
      campaignWeeks: run.campaignWeeks,
      actionPointLimit: baseActionPointsPerWeek,
    );
    run
      ..sessionIndex = pacing.sessionIndex
      ..weekInSession = pacing.weekInSession
      ..totalWeekPlayed = pacing.totalWeekPlayed;
    run.roguelikeCounters['actionSlot'] = pacing.nextActionSlot;
    if (pacing.weekSettled) {
      final counters = run.roguelikeCounters;
      final attendedThisWeek = counters.remove('classThisWeek') ?? 0;
      counters['attendanceStreak'] =
          attendedThisWeek >= 1 && !missedDeadline
              ? (counters['attendanceStreak'] ?? 0) + 1
              : 0;
      if (attendedThisWeek == 0) {
        final missed = (counters['missedStudyWeeks'] ?? 0) + 1;
        counters['missedStudyWeeks'] = missed;
        final penalty = missed >= 2 ? CampusBalanceConfig.missedStudyRepeatPenalty : CampusBalanceConfig.missedStudyFirstPenalty;
        run.academic = max(0, run.academic - penalty);
      } else {
        counters['missedStudyWeeks'] = 0;
      }
      if ((counters.remove('researchActionsThisWeek') ?? 0) >= 3) {
        counters.update('intensiveResearchWeeks', (value) => value + 1,
            ifAbsent: () => 1);
      }
      if (earlyRest) {
        counters.update('wellRestedWeeks', (value) => value + 1,
            ifAbsent: () => 1);
      }
      run.roguelikeCounters.remove('steadyMindWeek');
      for (final buff in WeeklyClassBuff.values) {
        run.roguelikeCounters.remove(buff.key);
      }
      CampusShopEngine.refreshWeeklyOffers(run);
      run.roguelikeCounters['weekendShopPromptPending'] = 1;
      if (run.roguelikeCounters.remove('weekHadNonAcademic') == null) {
        run.roguelikeCounters.update(
          'academicOnlyWeeks',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      } else {
        run.roguelikeCounters['academicOnlyWeeks'] = 0;
      }
      if (pacing.campaignComplete) {
        run
          ..flowCombo = 0
          ..taskBoard = []
          ..lockedTaskCard = null;
      } else {
        CampusTaskBoardEngine.resetForNewWeek(run);
        ensureWeeklyExtraEventsScheduled(run);
      }
    }
    if (pacing.allowanceGranted > 0) {
      applyMoneyDelta(run, pacing.allowanceGranted, countAsEarned: false);
    }
    if (pacing.requiresCourseSelection) {
      run.completedCourseIds.addAll(run.enrolledCourseIds);
      run.roguelikeCounters['courseSelectionRequired'] = 1;
    }
    if (pacing.campaignComplete) {
      run.completedCourseIds.addAll(run.enrolledCourseIds);
      run
        ..phase = CampusPhase.finale
        ..roguelikeCounters['campaignComplete'] = 1;
    }
    return pacing;
  }

  static RoguelikeModifierProfile modifierProfile({
    required String traitId,
    String? currentSeasonPlan,
  }) {
    final trait = campusTraitConfigFor(traitId);
    final plan = campusSeasonPlanConfigs[currentSeasonPlan];
    final academicMultiplier =
        trait.academicMultiplier * (plan?.academicMultiplier ?? 1.0);
    final techMultiplier =
        trait.techMultiplier * (plan?.techMultiplier ?? 1.0);
    final socialMultiplier =
        trait.socialMultiplier * (plan?.socialMultiplier ?? 1.0);
    final moneyMultiplier =
        trait.moneyMultiplier * (plan?.moneyMultiplier ?? 1.0);
    final energyCostMultiplier =
        trait.energyCostMultiplier * (plan?.energyCostMultiplier ?? 1.0);
    final socialCostMultiplier = trait.socialCostMultiplier;
    final restRecoveryBonus = plan?.restRecoveryBonus ?? 0;
    final weekendRecoveryBonus = trait.weekendRecoveryBonus;
    final energyMax = trait.energyMax;
    final activeIfStage2Chance = plan?.activeIfStage2Chance;

    return RoguelikeModifierProfile(
      academicMultiplier: academicMultiplier,
      techMultiplier: techMultiplier,
      socialMultiplier: socialMultiplier,
      moneyMultiplier: moneyMultiplier,
      energyCostMultiplier: energyCostMultiplier,
      socialCostMultiplier: socialCostMultiplier,
      restRecoveryBonus: restRecoveryBonus,
      weekendRecoveryBonus: weekendRecoveryBonus,
      energyMax: energyMax,
      activeIfStage2Chance: activeIfStage2Chance,
    );
  }

  static int positiveStatGain({
    required String stat,
    required int baseGain,
    required int currentValue,
    required int energyBeforeAction,
    required String traitId,
    String? currentSeasonPlan,
    bool isRegularSmallAction = true,
    double externalMultiplier = 1,
    double performanceMultiplier = 1,
    double growthChanceBonus = 0,
    Random? rng,
  }) {
    if (baseGain <= 0) return baseGain;
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    final statMultiplier = switch (stat) {
      'academic' => profile.academicMultiplier,
      'tech' => profile.techMultiplier,
      'social' => profile.socialMultiplier,
      'money' => profile.moneyMultiplier,
      _ => 1.0,
    };
    final adjusted = baseGain *
        statMultiplier *
        externalMultiplier *
        performanceMultiplier;
    return max(1, adjusted.round());
  }

  static double regularGrowthChance({
    required int currentValue,
    required int energyBeforeAction,
    String? currentSeasonPlan,
    bool isRegularSmallAction = true,
    double externalBonus = 0,
  }) =>
      1.0;

  static RoguelikePerformanceResult rollActionPerformance({
    required int energyBeforeAction,
    double equipmentChanceBonus = 0,
    double? inspirationChance,
    double? sparkMultiplier,
    Random? rng,
  }) {
    var exceptionalChance = inspirationChance ??
        CampusTaskBoardEngine.baseInspirationChance + equipmentChanceBonus;
    var distractedChance = .15;
    if (energyBeforeAction >= 75) {
      distractedChance -= .06;
    } else if (energyBeforeAction <= 25) {
      distractedChance += .20;
    }
    exceptionalChance = exceptionalChance.clamp(0.0, 1.0);
    final clampedDistracted = distractedChance.clamp(.06, .42);
    if (energyBeforeAction <= CampusBalanceConfig.riskLowEnergyThreshold) {
      distractedChance = max(
        CampusBalanceConfig.lowEnergyMinDistractedChance,
        min(clampedDistracted, 1 - exceptionalChance),
      );
      exceptionalChance = min(exceptionalChance, 1 - distractedChance);
    } else {
      // Keep the shown spark rate attainable above the fatigue threshold.
      distractedChance = min(clampedDistracted, 1 - exceptionalChance);
    }
    final roll = (rng ?? Random()).nextDouble();
    final tier = roll < distractedChance
        ? RoguelikePerformanceTier.distracted
        : roll < distractedChance + exceptionalChance || exceptionalChance == 1
            ? RoguelikePerformanceTier.exceptional
            : RoguelikePerformanceTier.normal;
    return RoguelikePerformanceResult(
      tier: tier,
      exceptionalChance: exceptionalChance,
      distractedChance: distractedChance,
      sparkMultiplier: sparkMultiplier,
    );
  }

  static int stableActionSeed({
    required int runSeed,
    required int totalWeekPlayed,
    required int actionSlot,
    required String actionId,
  }) {
    var actionCode = 17;
    for (final unit in actionId.codeUnits) {
      actionCode = (actionCode * 37 + unit) & 0x7fffffff;
    }
    return (runSeed * 1000003 +
            totalWeekPlayed * 1009 +
            actionSlot * 97 +
            actionCode) &
        0x7fffffff;
  }

  static int moneyGain({
    required int baseGain,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseGain <= 0) return baseGain;
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseGain * profile.moneyMultiplier * externalMultiplier).round();
  }

  static int energyCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseCost <= 0) return 0;
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseCost * profile.energyCostMultiplier * externalMultiplier)
        .ceil();
  }

  static int restRecovery({
    required int baseRecovery,
    required String traitId,
    String? currentSeasonPlan,
    bool isWeekend = false,
    int externalBonus = 0,
  }) {
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return baseRecovery +
        profile.restRecoveryBonus +
        (isWeekend ? profile.weekendRecoveryBonus : 0) +
        externalBonus;
  }

  static int socialCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseCost * profile.socialCostMultiplier * externalMultiplier)
        .ceil();
  }

  static Map<String, double> dialogueHookWeightMultipliers(int energy) =>
      Map.unmodifiable({
        for (final routeId in lowEnergyHookRouteIds)
          routeId: energy <= exhaustedRecoveryFloor ? 1.20 : 1.0,
      });

  static double ifRouteTriggerChance({
    required double baseChance,
    required int routeStage,
    String? currentSeasonPlan,
  }) {
    final boundedBase = baseChance.clamp(0.0, 1.0);
    if (currentSeasonPlan == 'bored_of_routine' && routeStage == 2) {
      return campusSeasonPlanConfigs['bored_of_routine']?.activeIfStage2Chance ?? 0.95;
    }
    return boundedBase;
  }

  static EnergySafetyResult resolveEnergySafety(int settledEnergy) {
    if (settledEnergy > 0) {
      return EnergySafetyResult(
        energy: settledEnergy.clamp(0, 146),
        skipNextActionSlots: 0,
        dormMushroomProgress: 0,
        triggeredSleepIn: false,
      );
    }
    return const EnergySafetyResult(
      energy: 65,
      skipNextActionSlots: 0,
      dormMushroomProgress: 1,
      triggeredSleepIn: true,
    );
  }

  static double gpaForAcademic(int academic) {
    final bounded = academic.clamp(0, CampusBalanceConfig.gpaAcademicScaleMax);
    return min(4.0, 2.0 + bounded / CampusBalanceConfig.gpaAcademicScaleMax * 2.0);
  }

  static void _validateSession(int sessionIndex) {
    if (sessionIndex < 1 || sessionIndex > sessionCount) {
      throw RangeError.range(sessionIndex, 1, sessionCount, 'sessionIndex');
    }
  }
}
