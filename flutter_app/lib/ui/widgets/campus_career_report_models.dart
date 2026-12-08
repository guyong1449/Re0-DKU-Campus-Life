part of 'campus_career_report.dart';

enum _EntryKind {
  action,
  courseAction,
  event,
  interaction,
  peerMeet,
  professor,
  grade,
}

class _TimelineEntry {
  const _TimelineEntry({
    required this.kind,
    required this.title,
    required this.accent,
    required this.icon,
    this.subtitle,
    this.badge,
    this.dateTag,
    this.highlight = false,
    this.useTitleFont = false,
    this.courseCode,
    this.credits,
    this.score,
  });

  final _EntryKind kind;
  final String title;
  final String? subtitle;
  final String? badge;
  final String? dateTag;
  final Color accent;
  final IconData icon;
  final bool highlight;
  final bool useTitleFont;
  final String? courseCode;
  final int? credits;
  final int? score;
}

class _HighlightMoment {
  const _HighlightMoment({
    required this.order,
    required this.timeLabel,
    required this.text,
    required this.tag,
    required this.dedupKey,
  });

  final int order;
  final String? timeLabel;
  final String text;
  final String tag;
  final String dedupKey;
}

class _CourseRecord {
  const _CourseRecord({
    required this.courseId,
    required this.score,
    this.round,
    this.term,
  });

  final String courseId;
  final int score;
  final int? round;
  final int? term;
}

class _WeekBucket {
  _WeekBucket(this.round, this.week);

  final int round;
  final CampusCareerWeek? week;
  final List<_TimelineEntry> entries = [];
  int get rest => week?.rest ?? 0;
  int get switches => week?.switches ?? 0;
}
