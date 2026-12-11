import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_stat_value.dart';

extension CampusCareerReportOverview on CampusCareerReportData {
  Widget buildRoguelikeOverviewCard(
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
        tr('Study', '课业'),
        '${counters.studyActionCount}',
        careerReportStudyBlue,
      ),
      (
        Icons.science_rounded,
        tr('Research', '科研'),
        '${counters.researchActionCount}',
        careerReportTeal,
      ),
      (
        Icons.groups_rounded,
        tr('Social', '社交'),
        '${counters.campusLifeActionCount}',
        careerReportLifeTerra,
      ),
      (
        Icons.bolt_rounded,
        tr('Events', '随机事件'),
        '${counters.randomEventHandledCount}',
        careerReportCrimson,
      ),
      (
        Icons.auto_awesome_rounded,
        CampusSparkCopy.careerReportLabel(isZh: context.isChinese),
        '${counters.inspirationOrComboCount}',
        careerReportCrimsonDeep,
      ),
      (
        Icons.backpack_outlined,
        tr('Items / IF', '道具 / IF'),
        '${run.ownedItemIds.length} · $unlockedIfs',
        careerReportForest,
      ),
    ];

    final coreStats = <(IconData, String, String, Color, String?)>[
      (
        CampusStatMark.academic.icon,
        tr('Academic', '学业'),
        '${run.academic}',
        careerReportStudyBlue,
        null,
      ),
      (
        CampusStatMark.tech.icon,
        tr('Skill', '技能'),
        '${run.tech}',
        careerReportTeal,
        null,
      ),
      (
        CampusStatMark.social.icon,
        tr('Social', '人际'),
        '${run.social}',
        careerReportLifeTerra,
        null,
      ),
      (
        CampusStatMark.money.icon,
        tr('Funds', '余额'),
        '¥${run.money}',
        careerReportCrimson,
        run.totalMoneyEarned > 0
            ? tr('Earned ¥${run.totalMoneyEarned}',
                '累计 ¥${run.totalMoneyEarned}')
            : null,
      ),
    ];

    final sortedCourseCodes = completedCourses
        .map((id) => campusCode(catalog, id).replaceFirst('COMPSCI ', 'CS '))
        .toList()
      ..sort(_compareCourseCodes);

    return Column(
      key: const ValueKey('campus-report-academic-record'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < coreStats.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 0.6,
                    height: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: careerReportRule,
                  ),
                Expanded(
                  child: _roguelikeCoreStat(
                    icon: coreStats[i].$1,
                    label: coreStats[i].$2,
                    value: coreStats[i].$3,
                    accent: coreStats[i].$4,
                    note: coreStats[i].$5,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Divider(
          height: 1,
          thickness: 0.5,
          color: careerReportRule.withValues(alpha: 0.72),
        ),
        for (var i = 0; i < eventTiles.length; i += 2) ...[
          if (i > 0)
            Divider(
              height: 1,
              thickness: 0.5,
              color: careerReportRule.withValues(alpha: 0.55),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.5),
            child: Row(
              children: [
                Expanded(
                  child: _compactStatCell(
                    icon: eventTiles[i].$1,
                    label: eventTiles[i].$2,
                    value: eventTiles[i].$3,
                    accent: eventTiles[i].$4,
                  ),
                ),
                Container(
                  width: 0.6,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: careerReportRule.withValues(alpha: 0.72),
                ),
                Expanded(
                  child: i + 1 < eventTiles.length
                      ? _compactStatCell(
                          icon: eventTiles[i + 1].$1,
                          label: eventTiles[i + 1].$2,
                          value: eventTiles[i + 1].$3,
                          accent: eventTiles[i + 1].$4,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
        if (sortedCourseCodes.isNotEmpty) ...[
          Divider(
            height: 1,
            thickness: 0.5,
            color: careerReportRule.withValues(alpha: 0.72),
          ),
          const SizedBox(height: 10),
          Text(
            tr(
              'Courses ${sortedCourseCodes.length} · $completedCredits cr',
              '已修 ${sortedCourseCodes.length} 门 · $completedCredits 学分',
            ),
            style: careerReportLabelStyle.copyWith(
              color: careerReportInk,
              fontSize: 12.2,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final code in sortedCourseCodes)
                Text(
                  code,
                  style: careerReportLabelStyle.copyWith(
                    fontSize: 11.8,
                    fontWeight: FontWeight.w400,
                    color: careerReportMuted,
                    letterSpacing: 0.3,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _compactStatCell({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    return Row(
      children: [
        Icon(icon, size: 13.5, color: accent.withValues(alpha: 0.84)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: careerReportLabelStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: careerReportMuted,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: careerReportLabelStyle.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: accent == careerReportCrimson ||
                    accent == careerReportCrimsonDeep
                ? careerReportCrimsonDeep
                : careerReportInk,
          ),
        ),
      ],
    );
  }

  Widget _roguelikeCoreStat({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    String? note,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: careerReportTitleStyle.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: accent == careerReportCrimson
                  ? careerReportCrimsonDeep
                  : careerReportInk,
              height: 1.12,
              letterSpacing: 0.2,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: careerReportLabelStyle.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: careerReportMuted,
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              note,
              maxLines: 1,
              style: careerReportLabelStyle.copyWith(
                fontSize: 10.2,
                fontWeight: FontWeight.w400,
                color: careerReportMuted.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

int _compareCourseCodes(String a, String b) {
  final pattern = RegExp(r'^([A-Za-z]+)\s*(\d+)(.*)$');
  final ma = pattern.firstMatch(a.trim());
  final mb = pattern.firstMatch(b.trim());
  if (ma != null && mb != null) {
    final subjectCmp = ma.group(1)!.toUpperCase().compareTo(
          mb.group(1)!.toUpperCase(),
        );
    if (subjectCmp != 0) return subjectCmp;
    final numA = int.tryParse(ma.group(2)!) ?? 0;
    final numB = int.tryParse(mb.group(2)!) ?? 0;
    final numCmp = numA.compareTo(numB);
    if (numCmp != 0) return numCmp;
    return ma.group(3)!.compareTo(mb.group(3)!);
  }
  return a.toUpperCase().compareTo(b.toUpperCase());
}
