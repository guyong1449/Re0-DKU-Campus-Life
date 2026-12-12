import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_career.dart';
import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_entries.dart' show CampusCareerReportEntries;
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_career_report_timeline_rows.dart'
    show CampusCareerReportTimelineRows, CampusCareerReportTimelineWeeks;
import 'campus_event_scene.dart';

export 'campus_career_report_timeline_rows.dart' show CampusCareerReportTimelineRows;

extension CampusCareerReportTimeline on CampusCareerReportData {
  List<Widget> buildTermChapter(
    BuildContext context, {
    required int term,
    required Map<int, CareerReportWeekBucket> buckets,
    required List<CareerReportCourseRecord> termOnlyGrades,
    required Map<int, CampusWeekAction> inlineFrames,
    required int? bestScoreValue,
    required String? targetCourse,
  }) {
    final tr = context.choose;
    final startRound = term * 4 + 1;
    final endRound = term * 4 + 4;
    final termBuckets = <CareerReportWeekBucket>[
      for (var r = startRound; r <= endRound; r++)
        if (buckets[r] case final b?) b,
    ];
    if (termBuckets.isEmpty && termOnlyGrades.isEmpty) {
      return const [];
    }

    // Collect semester grades and activity counts for the matching term summary.
    final termGrades = <CareerReportCourseRecord>[
      for (final b in termBuckets)
        if (b.week != null)
          for (final e in b.week!.grades.entries)
            CareerReportCourseRecord(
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
        if (entry.kind == CareerReportEntryKind.action ||
            entry.kind == CareerReportEntryKind.courseAction) {
          actionTotal++;
        } else if (entry.kind == CareerReportEntryKind.event) {
          eventTotal++;
        } else if (entry.kind == CareerReportEntryKind.interaction && entry.highlight) {
          perfectCount++;
        }
      }
    }

    final termCredits = termGrades
        .where((g) => g.score >= 60)
        .fold<int>(0, (sum, g) => sum + reportCourseCredits(g.courseId));
    final bestInTerm = termGrades.isEmpty
        ? null
        : termGrades.reduce((a, b) => b.score > a.score ? b : a);

    return [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 12),
        child: Container(
          padding: const EdgeInsets.only(bottom: 7),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: careerReportRule, width: 0.6),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  termTitle(context, term),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: careerReportTitleStyle.copyWith(
                    color: careerReportForestDeep,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${termWeekRange(context, term)} · ${termCalendarSpan(context, term)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: careerReportLabelStyle.copyWith(
                    color: careerReportMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      for (final bucket in termBuckets) ...[
        buildTimelineWeekBlock(context, bucket),
        if (inlineFrames[bucket.round] case final frameAction?)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 16),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: careerReportRule, width: 0.6),
                  bottom: BorderSide(color: careerReportRule, width: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Builder(builder: (_) {
                    final frameTask = taskForAction(frameAction);
                    final (stillSpec, stillNpc) = stillCastForTask(frameTask, visual: frameAction.visual);
                    return CampusSceneStill(
                      task: frameTask,
                      run: run,
                      appearance: appearance,
                      spec: stillSpec,
                      npc: stillNpc,
                      guest: stillGuestFor(frameAction.visual),
                      settledChoiceId: frameAction.visual?.choiceId,
                    );
                  }),
                  sceneCaptionBar(
                    context,
                    bucket.round,
                    frameAction,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      if (termOnlyGrades.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 0, 4),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: careerReportStudyBlue.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('Term courses', '本学期成绩'),
                  style: careerReportLabelStyle.copyWith(
                    color: careerReportStudyBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                for (final record in termOnlyGrades)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: buildTimelineRow(
                      context,
                      buildGradeEntry(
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
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(
                color: careerReportRuleStrong,
                width: 1.5,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  '${termTitle(context, term)} · Summary',
                  '${termTitle(context, term)}小结',
                ),
                style: careerReportTitleStyle.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: careerReportInk,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (termGrades.isNotEmpty)
                    Text(
                      tr(
                        '${termGrades.length} courses · $termCredits cr',
                        '结课 ${termGrades.length} 门 · $termCredits 学分',
                      ),
                      style: careerReportBodyStyle.copyWith(
                        color: careerReportInk,
                        fontSize: 12.8,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  if (actionTotal > 0 || eventTotal > 0)
                    Text(
                      tr(
                        '$actionTotal actions · $eventTotal events${perfectCount > 0 ? " · $perfectCount perfect" : ""}',
                        '$actionTotal 项安排 · $eventTotal 次事件${perfectCount > 0 ? " · 满分 $perfectCount 次" : ""}',
                      ),
                      style: careerReportLabelStyle.copyWith(
                        color: careerReportMuted,
                        fontSize: 12.5,
                      ),
                    ),
                ],
              ),
              if (bestInTerm != null) ...[
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Top mark: ${courseName(context, bestInTerm.courseId)} (${bestInTerm.score})',
                    '最高分：${courseName(context, bestInTerm.courseId)} ${bestInTerm.score} 分',
                  ),
                  style: careerReportLabelStyle.copyWith(
                    color: careerReportCrimsonDeep,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  Widget buildSummerChapter(BuildContext context, int year) {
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
      padding: const EdgeInsets.only(bottom: 16),
      child: accentCard(
        accent: careerReportCrimson,
        width: 1.5,
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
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
                    child: Icon(Icons.sailing, size: 16, color: careerReportTeal),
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
                      style: careerReportActionStyle.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
            if (pathLabel != null) ...[
              const SizedBox(height: 6),
              Text(
                pathLabel,
                style: careerReportActionStyle.copyWith(fontSize: 15),
              ),
              if (showcaseLabel != null) ...[
                const SizedBox(height: 3),
                Text(
                  showcaseLabel,
                  style: careerReportLabelStyle.copyWith(
                    color: careerReportCrimsonDeep,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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
