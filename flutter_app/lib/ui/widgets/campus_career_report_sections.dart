part of 'campus_career_report.dart';

extension _CareerReportSections on CampusCareerReport {
  Widget _buildRoguelikeOverviewCard(
    BuildContext context, {
    required List<String> completedCourses,
    required int completedCredits,
  }) {
    final tr = context.choose;
    final counters = run.counters;
    final unlockedIfs = run.ifProgress.entries
        .where((e) => e.value.stage == 3 && !e.value.declinedStage3)
        .length;
    final eventTiles = <(IconData, String, String, Color)>[
      (
        Icons.menu_book_rounded,
        tr('Study', '课业行动'),
        '${counters.studyActionCount}',
        _charPrimary,
      ),
      (
        Icons.science_rounded,
        tr('Research', '科研推进'),
        '${counters.researchActionCount}',
        _charSecondary,
      ),
      (
        Icons.groups_rounded,
        tr('Campus life', '校园社交'),
        '${counters.campusLifeActionCount}',
        _charTertiary,
      ),
      (
        Icons.bolt_rounded,
        tr('Random events', '随机事件'),
        '${counters.randomEventHandledCount}',
        careerReportAmber,
      ),
      (
        Icons.auto_awesome_rounded,
        tr('Sparks / Combos', '灵感与连击'),
        '${counters.inspirationOrComboCount}',
        _charPrimary,
      ),
      (
        Icons.backpack_outlined,
        tr('Items / IFs', '道具 · IF'),
        '${run.ownedItemIds.length} · $unlockedIfs',
        _charSecondary,
      ),
    ];

    return _paperCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        key: const ValueKey('campus-report-academic-record'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _roguelikeCoreStat(
                  icon: Icons.school_rounded,
                  label: tr('Academic', '学业'),
                  value: '${run.academic}',
                  accent: _charPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _roguelikeCoreStat(
                  icon: Icons.memory_rounded,
                  label: tr('Skill', '技能'),
                  value: '${run.tech}',
                  accent: _charSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _roguelikeCoreStat(
                  icon: Icons.favorite_rounded,
                  label: tr('Social', '人际'),
                  value: '${run.social}',
                  accent: _charTertiary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _roguelikeCoreStat(
                  icon: Icons.account_balance_wallet_rounded,
                  label: tr('Funds', '余额'),
                  value: '¥${run.money}',
                  accent: careerReportAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: _cardBorderColor),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (_, constraints) {
              final columns = constraints.maxWidth >= 420 ? 3 : 2;
              return Column(
                children: [
                  for (var i = 0; i < eventTiles.length; i += columns) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var c = 0; c < columns; c++) ...[
                          if (c > 0) const SizedBox(width: 8),
                          Expanded(
                            child: i + c < eventTiles.length
                                ? _roguelikeStatChip(
                                    icon: eventTiles[i + c].$1,
                                    label: eventTiles[i + c].$2,
                                    value: eventTiles[i + c].$3,
                                    accent: eventTiles[i + c].$4,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
          if (run.totalMoneyEarned > 0 || completedCourses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: _cardBorderColor),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  tr(
                    'Courses ${completedCourses.length} ($completedCredits cr)',
                    '已修课程 ${completedCourses.length} 门 · $completedCredits 学分',
                  ),
                  style: TextStyle(
                    color: _charDeepPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (run.totalMoneyEarned > 0)
                  Text(
                    tr(
                      '· Total earned ¥${run.totalMoneyEarned}',
                      '· 累计赚取 ¥${run.totalMoneyEarned}',
                    ),
                    style: const TextStyle(
                      color: careerReportMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            if (completedCourses.isNotEmpty) ...[
              const SizedBox(height: 7),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final id in completedCourses.take(8))
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: _cardTint,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _charPrimary.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Text(
                        campusCode(catalog, id)
                            .replaceFirst('COMPSCI ', 'CS '),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: careerReportInk,
                        ),
                      ),
                    ),
                  if (completedCourses.length > 8)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: _cardTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '+${completedCourses.length - 8}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: careerReportMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _roguelikeCoreStat({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    final deep = Color.lerp(careerReportInk, accent, 0.72)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: Color.lerp(Colors.white, accent, 0.11),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: accent.withValues(alpha: 0.34)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: deep),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: careerReportInk,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: deep,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roguelikeStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    final deep = Color.lerp(careerReportInk, accent, 0.72)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _cardTint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _cardBorderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: deep),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: careerReportInk,
                    height: 1.15,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: careerReportMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoguelikeEventFallback(
    BuildContext context, {
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final entries = <_TimelineEntry>[];
    for (final entry in run.ifProgress.entries) {
      if (entry.value.stage <= 0) continue;
      final ending = roguelikeEndingCatalog['if_${entry.key}'] ??
          roguelikeEndingCatalog[entry.key];
      final title = ending == null
          ? entry.key
          : tr(ending.titleEn, ending.titleZh);
      entries.add(_TimelineEntry(
        kind: _EntryKind.event,
        title: title,
        subtitle: entry.value.declinedStage3
            ? tr('Reached stage ${entry.value.stage}/3 (declined)',
                '推进至阶段 ${entry.value.stage}/3（已婉拒）')
            : tr('IF route stage ${entry.value.stage}/3',
                '隐藏支线推进至 ${entry.value.stage}/3'),
        badge: 'IF ${entry.value.stage}/3',
        accent: _charSecondary,
        icon: Icons.auto_awesome_rounded,
        highlight: entry.value.stage >= 3 && !entry.value.declinedStage3,
      ));
    }
    for (final peer in peers.take(6)) {
      final latest = peer.value.last;
      entries.add(_TimelineEntry(
        kind: _EntryKind.peerMeet,
        title: '${label(latest.contact)} · ${label(latest.title)}',
        subtitle: label(latest.action),
        badge: tr('${peer.value.length} encounters', '${peer.value.length} 次交集'),
        accent: _charPrimary,
        icon: Icons.people_outline_rounded,
      ));
    }
    if (entries.isEmpty) {
      return _emptyNotice(tr(
        'Completed ${run.totalWeekPlayed} weeks at DKU.',
        '在 DKU 度过了完整的 ${run.totalWeekPlayed} 周校园历程。',
      ));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildTimelineRow(context, entry),
          ),
      ],
    );
  }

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
                child: SizedBox.square(
                  dimension: 8,
                  child: ColoredBox(color: _charPrimary),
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
                        style: TextStyle(
                          color: _charDeepPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (item.timeLabel != null)
                        Text(
                          item.timeLabel!,
                          style: TextStyle(
                            color: _charDeepSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.text,
                    style: _actionStyle.copyWith(fontSize: 14.2),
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
              style: careerReportTitleStyle.copyWith(
                  fontSize: 16, color: careerReportInk),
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
                  style:
                      const TextStyle(color: careerReportMuted, fontSize: 13),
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
              style: careerReportTitleStyle.copyWith(
                  fontSize: 15, color: careerReportInk),
            ),
            const SizedBox(height: 3),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${campusCode(catalog, summary.targetCourse)} · ${_courseCredits(summary.targetCourse)} ${tr("credits", "学分")}',
                  style:
                      const TextStyle(color: careerReportMuted, fontSize: 13),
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
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: careerReportAmber.withAlpha(120)),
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
      color: _cardTint,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          for (final (name, value, color) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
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
