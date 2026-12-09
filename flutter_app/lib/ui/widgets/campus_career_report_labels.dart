part of 'campus_career_report.dart';

extension _CareerReportLabels on CampusCareerReport {
  CampusTask _taskForAction(CampusWeekAction a) =>
      campusRouteTasks[a.id] ??
      CampusTask(
        a.id,
        (a.en, a.zh),
        ('', ''),
        a.metric,
        a.slots,
        0,
        sceneSource:
            a.id.startsWith('peerInvite:') ? a.id.split(':').last : null,
      );

  String _actionTitle(BuildContext context, CampusWeekAction a) {
    final name = context.choose(a.en, a.zh);
    if (a.id.startsWith('course:')) {
      final courseId = a.id.substring(7);
      return '${_courseName(context, courseId)} · $name';
    }
    return name;
  }

  String _courseName(BuildContext context, String id) {
    final zh = campusCore[id]?.$2.$2 ?? catalog.courses[id]?.name ?? id;
    final en =
        amcsCourses[id]?.title ?? campusCore[id]?.$2.$1 ??
        catalog.courses[id]?.nameEn ?? id;
    return context.choose(en, zh);
  }

  int _courseCredits(String id) =>
      amcsCourses[id]?.credits ??
      campusCore[id]?.$3 ??
      catalog.courses[id]?.credits ??
      0;

  String _bestCoursesLine(
      BuildContext context, List<MapEntry<String, int>> bestGrades) {
    final tr = context.choose;
    final names = [
      for (final e in bestGrades.take(2)) _courseName(context, e.key),
    ].join(tr(' / ', '、'));
    if (bestGrades.length <= 2) return names;
    return '$names${tr(" and ${bestGrades.length - 2} more", " 等 ${bestGrades.length} 门")}';
  }

  double? _computeWeightedGpa(List<_CourseRecord> records) {
    var credits = 0;
    var points = 0.0;
    for (final r in records) {
      final c = _courseCredits(r.courseId);
      credits += c;
      points += c * campusGrade(r.score).points;
    }
    if (credits == 0) return null;
    return points / credits;
  }

  bool get _usesCampaignTerms =>
      run.campaignWeeks == 24 && run.enrolledCourseIds.isNotEmpty;

  int _termOfRound(int round) => _usesCampaignTerms
      ? CampusRun.termForCampaignWeek(round)
      : (round - 1) ~/ 4;

  ({int yearNum, String cnYear, String enTerm, String zhTerm}) _termCopy(
      int term) {
    final yearIndex = term ~/ 2;
    const cnYears = ['大一', '大二', '大三', '大四'];
    return (
      yearNum: yearIndex + 1,
      cnYear: yearIndex < cnYears.length
          ? cnYears[yearIndex]
          : '第 ${yearIndex + 1} 学年',
      enTerm: term.isEven ? 'Fall' : 'Spring',
      zhTerm: term.isEven ? '上' : '下',
    );
  }

  String _termTitle(BuildContext context, int term) {
    final meta = _termCopy(term);
    return context.choose(
      'Year ${meta.yearNum} · ${meta.enTerm}',
      '${meta.cnYear}${meta.zhTerm}学期',
    );
  }

  String _termWeekRange(BuildContext context, int term) {
    final weeks = _usesCampaignTerms
        ? CampusRun.campaignTermWeeks(term)
        : (term * 4 + 1, term * 4 + 4);
    final start = weeks.$1.toString().padLeft(2, '0');
    final end = weeks.$2.toString().padLeft(2, '0');
    return context.choose('Weeks $start–$end', '第 $start–$end 周');
  }

  String _termCalendarSpan(BuildContext context, int term) {
    final yearNum = term ~/ 2 + 1;
    final calYear = term.isEven ? 2025 + yearNum : 2026 + yearNum;
    return term.isEven
        ? context.choose('Sep–Dec $calYear', '$calYear年9月–12月')
        : context.choose('Jan–May $calYear', '$calYear年1月–5月');
  }

  String _weekCalendarLabel(BuildContext context, int round) {
    final sessionInYear = ((round - 1) ~/ 2) % 4 + 1;
    final (en, zh) = campusMonthLabel(run, round: round);
    return 'S$sessionInYear · ${context.choose(en, zh)}';
  }

  String _shortRoundTag(BuildContext context, int round) =>
      context.choose('Week $round', '第 $round 周');

  String _shortTermWeekTag(BuildContext context, int round) {
    final meta = _termCopy(_termOfRound(round));
    return context.choose(
      'Y${meta.yearNum} ${meta.enTerm} · W$round',
      '${meta.cnYear}${meta.zhTerm} · 第 $round 周',
    );
  }

  String _festivalDateLabel(BuildContext context, DateTime date) {
    const enMonths = {
      1: 'Jan',
      2: 'Feb',
      4: 'Apr',
      5: 'May',
      6: 'Jun',
      9: 'Sep',
      10: 'Oct',
      11: 'Nov',
      12: 'Dec',
    };
    return context.choose(
      '${enMonths[date.month] ?? date.month} ${date.day}',
      '${date.month}月${date.day}日',
    );
  }

  Color _metricColor(String metric) => switch (metric) {
        'academic' => _studyBlue,
        'research' => _teal,
        'life' => _lifeTerra,
        'romance' => _romanceRose,
        _ => careerReportMuted,
      };

  String _metricLabel(BuildContext context, String metric) => switch (metric) {
        'academic' => context.choose('Study', '学业'),
        'research' => context.choose('Research', '科研'),
        'life' => context.choose('Campus life', '校园活动'),
        'romance' => context.choose('Romance', '恋爱'),
        _ => context.choose('Activity', '活动'),
      };

  Widget _paperCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    Color color = _card,
  }) =>
      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _cardBorderColor),
        ),
        child: child,
      );

  Widget _accentCard({
    required Color accent,
    required Widget child,
    double width = 3.5,
    Color color = _card,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(13, 11, 13, 11),
  }) =>
      Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _cardBorderColor),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: accent, width: width)),
            ),
            child: child,
          ),
        ),
      );

  Widget _sectionBanner(String title, [String? tag]) {
    return Container(
      padding: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: _charPrimary.withValues(alpha: 0.42), width: 1.8),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 10,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 18,
                decoration: BoxDecoration(
                  color: _charPrimary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Text(title,
                  style: careerReportTitleStyle.copyWith(
                      fontSize: 20, color: careerReportInk)),
            ],
          ),
          if (tag != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: _charPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tag,
                style: TextStyle(
                  color: _charDeepPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _subHeader(String title) {
    return Row(
      children: [
        const SizedBox(width: 4, height: 15, child: ColoredBox(color: careerReportAmber)),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: careerReportTitleStyle.copyWith(fontSize: 17, color: careerReportInk),
          ),
        ),
      ],
    );
  }

  Widget _statTile(String value, String caption, {required Color accent}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 82),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 30,
              height: 1.05,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: careerReportMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradePill(
    BuildContext context,
    int score, {
    bool highlighted = false,
    bool passed = true,
  }) {
    final letter = campusGrade(score).letter;
    final bg = !passed
        ? const Color(0xfff4dedb)
        : highlighted
            ? const Color(0xfff6e7c4)
            : const Color(0xffe1ece8);
    final fg = !passed
        ? const Color(0xff96362d)
        : highlighted
            ? careerReportAmber
            : _teal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: fg.withAlpha(110)),
      ),
      child: Text(
        '$letter · $score${context.choose("/100", " 分")}',
        style: TextStyle(
          color: fg,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _emptyNotice(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12), border: Border.all(color: _cardBorderColor),
      ),
      child: Text(text, style: const TextStyle(color: careerReportMuted)),
    );
  }
}
