part of 'campus_career_report.dart';

extension _CareerReportSections on CampusCareerReport {
  Widget _buildHighlightRow(_HighlightMoment item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: _paperCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5, right: 10),
              child: Transform.rotate(
                angle: math.pi / 4,
                child: const SizedBox.square(
                  dimension: 8,
                  child: ColoredBox(color: careerReportAmber),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        item.tag,
                        style: const TextStyle(
                          color: careerReportAmber,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (item.timeLabel != null)
                        Text(
                          item.timeLabel!,
                          style: const TextStyle(
                            color: _teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.text,
                    style: _actionStyle.copyWith(fontSize: 14.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcademicCard(
    BuildContext context, {
    required CampusRouteSummary summary,
    required int earnedCredits,
    required int passedCount,
    required int transcriptCount,
    required List<MapEntry<String, int>> bestGrades,
    required bool currentRun,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final eapPassed = run.transcript.entries
        .where((e) => e.key.startsWith('EAP') && e.value >= 60)
        .length;
    final corePassed = run.transcript.entries
        .where((e) => e.key.startsWith('CCORE') && e.value >= 60)
        .length;
    final targetScore = run.transcript[summary.targetCourse];

    return _paperCard(
      child: Column(
        key: const ValueKey('campus-report-academic-record'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _statTile(
                currentRun
                    ? CampusRoguelikeEngine.gpaForAcademic(run.academic)
                        .toStringAsFixed(2)
                    : summary.gpa?.toStringAsFixed(2) ?? '—',
                currentRun ? tr('Estimated GPA', '折算 GPA') : 'GPA',
                accent: careerReportInk,
              ),
              _statTile(
                '$earnedCredits',
                tr('Credits', '已修学分'),
                accent: _teal,
              ),
              _statTile(
                '$passedCount',
                currentRun
                    ? tr('Courses completed', '已修完课程')
                    : transcriptCount > passedCount
                        ? tr('Passed / $transcriptCount',
                            '通过 / 共 $transcriptCount 门')
                        : tr('Courses passed', '通过课程'),
                accent: _studyBlue,
              ),
            ],
          ),
          if (bestGrades.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: careerReportRule),
            const SizedBox(height: 10),
            Text(
              tr('Highest course mark', '单科最高成绩'),
              style: const TextStyle(
                color: careerReportAmber,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _bestCoursesLine(context, bestGrades),
              style: careerReportTitleStyle.copyWith(fontSize: 16, color: careerReportInk),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  bestGrades
                      .take(2)
                      .map((e) => campusCode(catalog, e.key))
                      .join(' / '),
                  style: const TextStyle(color: careerReportMuted, fontSize: 13),
                ),
                _gradePill(context, bestGrades.first.value, highlighted: true),
              ],
            ),
          ],
          if (run.goal == 'gpa' && targetScore != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: careerReportRule),
            const SizedBox(height: 8),
            Text(
              tr('Target course', '目标专业课'),
              style: const TextStyle(
                color: _teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _courseName(context, summary.targetCourse),
              style: careerReportTitleStyle.copyWith(fontSize: 15, color: careerReportInk),
            ),
            const SizedBox(height: 3),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${campusCode(catalog, summary.targetCourse)} · ${_courseCredits(summary.targetCourse)} ${tr("credits", "学分")}',
                  style: const TextStyle(color: careerReportMuted, fontSize: 13),
                ),
                _gradePill(context, targetScore),
              ],
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: careerReportRule),
          const SizedBox(height: 8),
          Text(
            tr(
              'EAP $eapPassed/4 · Common Core $corePassed/3 · PE ${run.pe}/8',
              'EAP $eapPassed/4 · 通识课 $corePassed/3 · 体育章 ${run.pe}/8',
            ),
            style: const TextStyle(
              color: careerReportMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (summary.bonus.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final extra in summary.bonus)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: careerReportTint,
                      border: Border.all(color: careerReportAmber.withAlpha(120)),
                    ),
                    child: Text(
                      label(extra),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: careerReportAmber,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScoreStrip(BuildContext context) {
    final tr = context.choose;
    final items = <(String, int, Color)>[
      (tr('Study', '学业'), run.study, _studyBlue),
      (tr('Research', '科研'), run.research, _teal),
      (tr('Campus life', '校园活动'), run.life, _lifeTerra),
      (tr('Romance', '恋爱'), run.romanceScore, _romanceRose),
    ];
    return _paperCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: careerReportTint,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          for (final (name, value, color) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 4,
                  height: 16,
                  child: ColoredBox(color: color),
                ),
                const SizedBox(width: 6),
                Text(
                  '$name  $value',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: careerReportInk,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
