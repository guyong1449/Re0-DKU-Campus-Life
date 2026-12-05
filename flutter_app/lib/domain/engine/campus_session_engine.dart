import 'dart:math';

import '../models/campus_run.dart';
import '../models/campus_session.dart';
import '../models/game.dart';
import 'campus_catalog.dart' show campusDiningTasks;

class CampusSessionEngine {
  static const milestoneTarget = 10;
  static const partnerTarget = 8;
  static const assignmentTarget = 5;
  static const steadyEnergy = 6;
  static const surprises = [
    SessionOpportunity.lunchWithTa,
    SessionOpportunity.lateLab,
    SessionOpportunity.clubCover,
  ];

  static SessionDeadline? deadline(int week) => switch (week) {
        1 => SessionDeadline.addDrop,
        2 => SessionDeadline.firstAssignment,
        6 => SessionDeadline.milestone,
        7 => SessionDeadline.lastClass,
        _ => null,
      };

  static SessionOpportunity? opportunity(CampusSession session, int week) =>
      switch (week) {
        1 => SessionOpportunity.adjustCourses,
        3 || 4 || 5 => _surprise(session.seed, week),
        6 when session.project >= milestoneTarget =>
          SessionOpportunity.showcase,
        7 when session.support >= partnerTarget =>
          SessionOpportunity.studyTogether,
        _ => null,
      };

  static SessionOpportunity? _surprise(int seed, int week) {
    // Draw the same two distinct opportunities whenever this run is reopened.
    final random = Random(seed);
    final quietWeek = 3 + random.nextInt(3);
    if (week == quietWeek) return null;
    final deck = [...surprises]..shuffle(random);
    return deck[week - 3];
  }

  static void apply(GameSave save, Json args, int nowMs) {
    final session = save.campusSession;
    if (args['action'] == 'start') {
      if (session != null &&
          (session.phase != SessionPhase.finished ||
              args['id'] != session.id)) {
        throw const FormatException('当前 Session 已经开始');
      }
      final focus = _read(SessionFocus.values, args['focus']);
      save.campusSession = CampusSession(
        id: max(nowMs, (session?.id ?? 0) + 1),
        seed: args['seed'] as int? ?? nowMs,
        focus: focus,
      );
      return;
    }
    if (session == null ||
        args['id'] != session.id ||
        args['week'] != session.week) {
      throw const FormatException('进度已更新，请重新打开本周');
    }
    switch (args['action']) {
      case 'confirm':
        _require(session, SessionPhase.planning);
        _confirm(session, args);
      case 'next':
        _require(session, SessionPhase.review);
        session.lastResult = null;
        if (session.shortenedWeek == session.week) session.shortenedWeek = null;
        if (session.week == CampusSession.weeks) {
          session.phase = SessionPhase.readingDay;
        } else {
          session.week++;
          session.phase = SessionPhase.planning;
        }
      case 'finish':
        _require(session, SessionPhase.readingDay);
        _finish(session, _read(SessionReadingChoice.values, args['choice']));
      default:
        throw const FormatException('当前操作无法执行');
    }
  }

  static T _read<T extends Enum>(List<T> values, Object? name) =>
      values.where((value) => value.name == name).firstOrNull ??
      (throw const FormatException('请选择可用的行动'));

  static void _require(CampusSession session, SessionPhase phase) {
    if (session.phase != phase) {
      throw const FormatException('这一步已经确认');
    }
  }

  static void _confirm(CampusSession session, Json args) {
    final selected = args['activities'];
    final extra = args['opportunity'] == null
        ? null
        : _read(SessionOpportunity.values, args['opportunity']);
    if (selected is! List) throw const FormatException('请安排本周时间');
    final slots = selected.length + (extra == null ? 0 : 1);
    if (slots < CampusSession.minAllocation || slots > session.weekBudget) {
      throw const FormatException('行动安排超出本周时间预算');
    }
    if (extra != null && extra != opportunity(session, session.week)) {
      throw const FormatException('本周还没有这个机会');
    }
    final activities = [
      for (final name in selected) _read(SessionActivity.values, name),
    ];
    final focus = _read(SessionFocus.values, args['focus']);
    int count(SessionActivity activity) =>
        activities.where((selected) => selected == activity).length;
    final study = count(SessionActivity.study);
    final project = count(SessionActivity.project);
    final club = count(SessionActivity.club);
    final rest = count(SessionActivity.rest);
    final meal = args['mealId'];
    if (meal != null &&
        (rest == 0 || !campusDiningTasks.any((dish) => dish.id == meal))) {
      throw const FormatException('请先安排一格恢复，再选择食堂菜品');
    }
    final sustainable = session.energy >= steadyEnergy;
    final workRate = sustainable ? 3 : 2;
    final catchUp =
        session.week == 5 && !session.assignmentSubmitted && study > 0;
    final adjusted = extra == SessionOpportunity.adjustCourses;
    final teamwork = extra == SessionOpportunity.studyTogether;
    final taTip = extra == SessionOpportunity.lunchWithTa;
    final lateLab = extra == SessionOpportunity.lateLab;
    final coveredClub = extra == SessionOpportunity.clubCover;
    final nextPreparation = session.preparation +
        study * workRate +
        (study > 0 && focus == SessionFocus.coursework ? 1 : 0) +
        (adjusted ? 2 : 0) +
        (catchUp ? 2 : 0) +
        (taTip ? 3 : 0) +
        (teamwork ? 4 : 0);
    final nextProject = session.project +
        project * workRate +
        (project > 0 && focus == SessionFocus.project ? 1 : 0) +
        (lateLab ? 5 : 0) +
        (coveredClub ? 1 : 0);
    final nextSupport = session.support +
        club * 2 +
        (club > 0 && focus == SessionFocus.campus ? 1 : 0) +
        (taTip ? 1 : 0) +
        (coveredClub ? 3 : 0);
    final nextEnergy =
        (session.energy + rest * 3 - (slots - rest) + (adjusted ? 1 : 0))
            .clamp(CampusRun.minEnergy, CampusRun.maxEnergy);

    session.lastResult = SessionWeekResult(
      activities: activities,
      opportunity: extra,
      mealId: meal as String?,
      change: (
        preparation: nextPreparation - session.preparation,
        project: nextProject - session.project,
        support: nextSupport - session.support,
        energy: nextEnergy - session.energy,
      ),
    );
    session
      ..preparation = nextPreparation
      ..project = nextProject
      ..support = nextSupport
      ..energy = nextEnergy
      ..focus = focus
      ..phase = SessionPhase.review;
    if (lateLab) session.shortenedWeek = session.week + 1;
    if (session.week == 2) {
      session.assignmentSubmitted = nextPreparation >= assignmentTarget;
    }
    if (session.week == 6) {
      session.milestoneMet = nextProject >= milestoneTarget;
      session.showcased = extra == SessionOpportunity.showcase;
    }
    if (teamwork) session.studiedTogether = true;
  }

  static void _finish(CampusSession session, SessionReadingChoice choice) {
    final revised = choice == SessionReadingChoice.revise;
    session.readingChoice = choice;
    session.preparation += revised ? 3 : 0;
    session.energy =
        min(CampusRun.maxEnergy, session.energy + (revised ? 0 : 3));
    final variation = Random(session.seed).nextInt(5) - 2;
    // `clamp` keeps the num type; the mark is stored as an int.
    session.finalsMark = (57 +
            min(28, session.preparation) +
            (session.energy - CampusRun.minEnergy) * 2 +
            (session.assignmentSubmitted ? 4 : -4) +
            variation)
        .clamp(0, 100)
        .toInt();
    session.phase = SessionPhase.finished;
  }
}
