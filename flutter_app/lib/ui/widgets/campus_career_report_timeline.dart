part of 'campus_career_report.dart';

extension _CareerReportTimeline on CampusCareerReport {
  List<Widget> _buildTermChapter(
    BuildContext context, {
    required int term,
    required Map<int, _WeekBucket> buckets,
    required List<_CourseRecord> termOnlyGrades,
    required Map<int, CampusWeekAction> inlineFrames,
    required int? bestScoreValue,
    required String? targetCourse,
  }) {
    final tr = context.choose;
    final startRound = term * 4 + 1;
    final endRound = term * 4 + 4;
    final termBuckets = <_WeekBucket>[
      for (var r = startRound; r <= endRound; r++)
        if (buckets[r] case final b?) b,
    ];
    if (termBuckets.isEmpty && termOnlyGrades.isEmpty) {
      return const [];
    }

    // Collect semester grades and activity counts for the matching term summary.
    final termGrades = <_CourseRecord>[
      for (final b in termBuckets)
        if (b.week != null)
          for (final e in b.week!.grades.entries)
            _CourseRecord(
              courseId: e.key,
              score: e.value,
              round: b.round,
              term: term,
            ),
      ...termOnlyGrades,
    ];
    var actionTotal = 0;
    var eventTotal = 0;
    var perfectCount = 0;
    for (final b in termBuckets) {
      for (final entry in b.entries) {
        if (entry.kind == _EntryKind.action ||
            entry.kind == _EntryKind.courseAction) {
          actionTotal++;
        } else if (entry.kind == _EntryKind.event) {
          eventTotal++;
        } else if (entry.kind == _EntryKind.interaction && entry.highlight) {
          perfectCount++;
        }
      }
    }

    final termCredits = termGrades
        .where((g) => g.score >= 60)
        .fold<int>(0, (sum, g) => sum + _courseCredits(g.courseId));
    final termGpa = _computeWeightedGpa(termGrades);
    final bestInTerm = termGrades.isEmpty
        ? null
        : termGrades.reduce((a, b) => b.score > a.score ? b : a);

    return [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 10),
        child: Container(
          color: careerReportInk,
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(
                      width: 10, height: 10, child: ColoredBox(color: careerReportGold)),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _termTitle(context, term),
                      style: careerReportTitleStyle.copyWith(color: _paper, fontSize: 19),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${_termWeekRange(context, term)} · ${_termCalendarSpan(context, term)}',
                style: const TextStyle(
                  color: careerReportGold,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      for (final bucket in termBuckets) ...[
        _buildWeekBlock(context, bucket),
        if (inlineFrames[bucket.round] case final frameAction?)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 14),
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: careerReportRule)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CampusSceneStill(
                    task: _taskForAction(frameAction),
                    run: run,
                    appearance: appearance,
                  ),
                  _sceneCaptionBar(context, bucket.round, frameAction),
                ],
              ),
            ),
          ),
      ],
      if (termOnlyGrades.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: _studyBlue, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('Courses recorded for this term', '本学期修读成绩（未记具体周）'),
                  style: const TextStyle(
                    color: _studyBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                for (final record in termOnlyGrades)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildTimelineRow(
                      context,
                      _buildGradeEntry(
                        context,
                        record.courseId,
                        record.score,
                        isBest: bestScoreValue != null &&
                            record.score == bestScoreValue,
                        isTarget: targetCourse == record.courseId,
                        termOnly: true,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      // Term-end summary echoing the chapter above.
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _accentCard(
          accent: careerReportInk,
          color: careerReportTint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  '${_termTitle(context, term)} · Summary',
                  '${_termTitle(context, term)}小结',
                ),
                style: _actionStyle.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: careerReportInk,
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  if (termGrades.isNotEmpty)
                    Text(
                      tr(
                        '${termGrades.length} courses · $termCredits credits${termGpa == null ? "" : " · Term GPA ${termGpa.toStringAsFixed(2)}"}',
                        '结课 ${termGrades.length} 门 · 获得 $termCredits 学分${termGpa == null ? "" : " · 学期 GPA ${termGpa.toStringAsFixed(2)}"}',
                      ),
                      style: const TextStyle(
                        color: careerReportInk,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (actionTotal > 0 || eventTotal > 0)
                    Text(
                      tr(
                        '$actionTotal activities · $eventTotal events${perfectCount > 0 ? " · $perfectCount perfect" : ""}',
                        '完成 $actionTotal 项安排 · 经历 $eventTotal 次事件${perfectCount > 0 ? " · 满分互动 $perfectCount 次" : ""}',
                      ),
                      style: const TextStyle(color: careerReportMuted, fontSize: 13),
                    ),
                ],
              ),
              if (bestInTerm != null) ...[
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Top mark this term: ${_courseName(context, bestInTerm.courseId)} (${bestInTerm.score})',
                    '本学期最高分：${_courseName(context, bestInTerm.courseId)} ${bestInTerm.score} 分',
                  ),
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildWeekBlock(BuildContext context, _WeekBucket bucket) {
    final tr = context.choose;
    final hasHighlight = bucket.entries.any((e) => e.highlight);
    final footerBits = <String>[
      if (bucket.rest > 0)
        tr('Rest ${bucket.rest} slots', '休息 ${bucket.rest} 格'),
      if (bucket.switches > 0)
        tr('Task changes ${bucket.switches}', '切换任务 ${bucket.switches} 次'),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: hasHighlight ? careerReportAmber : _teal.withAlpha(130),
              width: 3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    color: hasHighlight ? careerReportAmber : careerReportInk,
                    child: Text(
                      tr(
                        'W${bucket.round.toString().padLeft(2, "0")}',
                        '第 ${bucket.round.toString().padLeft(2, "0")} 周',
                      ),
                      style: const TextStyle(
                        color: _paper,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    _weekCalendarLabel(context, bucket.round),
                    style: const TextStyle(
                      color: careerReportMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (bucket.entries.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  tr('Kept this week for rest', '这一周留给了休息'),
                  style: _actionStyle.copyWith(color: careerReportMuted),
                ),
              )
            else
              for (final entry in bucket.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildTimelineRow(context, entry),
                ),
            if (footerBits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  footerBits.join(' · '),
                  style: const TextStyle(color: careerReportMuted, fontSize: 12.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineRow(BuildContext context, _TimelineEntry entry) {
    final tr = context.choose;
    if (entry.kind == _EntryKind.grade) {
      final passed = (entry.score ?? 0) >= 60;
      return _accentCard(
        accent: entry.highlight ? careerReportAmber : _studyBlue,
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: 8),
                  child: Icon(
                    entry.icon,
                    size: 17,
                    color: entry.highlight ? careerReportAmber : _studyBlue,
                  ),
                ),
                Expanded(
                  child: Text(
                    entry.title,
                    style: careerReportTitleStyle.copyWith(
                      fontSize: 16,
                      color: careerReportInk,
                      height: 1.32,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(
                    [
                      if (entry.courseCode != null) entry.courseCode!,
                      if (entry.credits != null && entry.credits! > 0)
                        tr('${entry.credits} credits', '${entry.credits} 学分'),
                      if (entry.subtitle != null) entry.subtitle!,
                    ].join(' · '),
                    style: const TextStyle(
                      color: careerReportMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  _gradePill(
                    context,
                    entry.score ?? 0,
                    highlighted: entry.highlight,
                    passed: passed,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return _accentCard(
      accent: entry.highlight ? careerReportAmber : entry.accent,
      width: 3,
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 9),
            child: Icon(
              entry.icon,
              size: 18,
              color: entry.highlight ? careerReportAmber : entry.accent,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.dateTag != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      entry.dateTag!,
                      style: const TextStyle(
                        color: _teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                Text(
                  entry.title,
                  style: entry.useTitleFont
                      ? careerReportTitleStyle.copyWith(fontSize: 15.5, color: careerReportInk)
                      : _actionStyle,
                ),
                if (entry.subtitle != null || entry.badge != null) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (entry.subtitle != null)
                        Text(
                          entry.subtitle!,
                          style: const TextStyle(
                            color: careerReportMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      if (entry.badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          color: entry.highlight
                              ? careerReportAmber.withAlpha(28)
                              : entry.accent.withAlpha(24),
                          child: Text(
                            entry.badge!,
                            style: TextStyle(
                              color: entry.highlight ? careerReportAmber : entry.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummerChapter(BuildContext context, int year) {
    final tr = context.choose;
    final summer = run.summerPaths[year];
    final hasFestival = run.memories.contains('summerFestival:$year');
    final calYear = 2025 + year + 1;
    final dragonDate = summerDragonBoat[calYear];
    final summerTitle =
        tr('Summer after Year $year', year == 1 ? '大一暑假' : '大二暑假');

    String? pathLabel;
    String? showcaseLabel;
    if (summer != null) {
      pathLabel = switch (summer.path) {
        'srs' => tr('Summer Research Scholars (SRS)', '暑期科研项目（SRS）'),
        'intern' => tr('Summer internship', '暑期实习'),
        _ => tr('Personal project or break', '个人项目或休整'),
      };
      if (summer.showcase) {
        showcaseLabel = switch (summer.path) {
          'srs' => tr('Presented research poster', '完成暑期科研海报展示'),
          'intern' => tr('Saved internship portfolio case', '将实习项目收入作品集'),
          _ => tr('Completed a personal project', '完成了一个个人小项目'),
        };
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _accentCard(
        accent: careerReportAmber,
        width: 4,
        color: const Color(0xffeae6cf),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$summerTitle · $calYear',
              style: careerReportTitleStyle.copyWith(fontSize: 16.5, color: careerReportInk),
            ),
            if (hasFestival) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2, right: 7),
                    child: Icon(Icons.sailing, size: 16, color: _teal),
                  ),
                  Expanded(
                    child: Text(
                      dragonDate != null
                          ? tr(
                              'Jun ${dragonDate.$2} · Shared zongzi for Dragon Boat Festival',
                              '${dragonDate.$1}月${dragonDate.$2}日 · 端午一起吃粽子',
                            )
                          : tr('Shared zongzi for Dragon Boat Festival',
                              '端午一起吃粽子'),
                      style: _actionStyle.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
            if (pathLabel != null) ...[
              const SizedBox(height: 6),
              Text(
                pathLabel,
                style: _actionStyle.copyWith(fontSize: 15),
              ),
              if (showcaseLabel != null) ...[
                const SizedBox(height: 3),
                Text(
                  showcaseLabel,
                  style: const TextStyle(
                    color: careerReportAmber,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
