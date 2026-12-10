import 'package:flutter/material.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import 'campus_career_report_cards.dart';
import 'campus_career_report_highlights.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_sections.dart';
import 'campus_career_report_style.dart';
import 'campus_career_report_summary_history.dart';
import 'campus_career_report_summary_week_timeline.dart';
import 'campus_career_report_timeline.dart';
import 'campus_ending_export.dart';
import 'campus_ending_gallery.dart';

extension CampusCareerReportSummaryChronicle on CampusCareerReportData {
  Widget buildReportChronicle(
    BuildContext context, {
    required CampusRouteSummary summary,
    required RoguelikeEnding? currentEnding,
    required List<CareerReportHighlightMoment> highlights,
    required List<CampusCareerWeek> weeks,
    required CareerReportWeekHistory history,
    required CareerReportTranscript transcript,
    required CareerReportWeekTimeline weekTimeline,
    required Map<int, CampusWeekAction> inlineFrames,
    required bool hasAnyTimeline,
    required int maxTerm,
    required CareerReportStatistics statistics,
    required CareerReportArchive archive,
    required Map<RelationshipCopy, int> allProfessors,
  }) {
    final tr = context.choose;
    var chapter = 0;
    String nextChapter() {
      chapter++;
      return chapter.toString().padLeft(2, '0');
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyedSubtree(
            key: const ValueKey('report-section-overview'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                sectionBanner(
                  currentEnding != null
                      ? tr('Run overview', '本局档案')
                      : tr('Academic record', '学业成绩'),
                  null,
                  nextChapter(),
                  CampusExportScope.isExporting(context)
                      ? null
                      : overviewTrailing,
                ),
                if (currentEnding != null)
                  buildRoguelikeOverviewCard(
                    context,
                    completedCourses: transcript.completedCourses.toList()
                      ..sort(),
                    completedCredits: transcript.completedCredits,
                  )
                else
                  buildAcademicCard(
                    context,
                    summary: summary,
                    earnedCredits: transcript.completedCredits,
                    passedCount: transcript.passedCount,
                    transcriptCount: transcript.transcriptCount,
                    bestGrades: transcript.bestGrades,
                    currentRun: false,
                  ),
                if (highlights.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  subHeader(tr('Highlights', '本局高光')),
                  const SizedBox(height: 10),
                  for (var i = 0; i < highlights.take(3).length; i++) ...[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(
                          height: 1,
                          thickness: 0.5,
                          color: careerReportRule,
                        ),
                      ),
                    buildHighlightRow(highlights[i]),
                  ],
                ],
              ],
            ),
          ),

          if (hasAnyTimeline || currentEnding != null) ...[
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const ValueKey('report-section-timeline'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionBanner(
                    tr('Timeline', '校园时间线'),
                    weeks.isNotEmpty
                        ? tr('${weeks.length}w', '${weeks.length} 周')
                        : null,
                    nextChapter(),
                  ),
                  if (!hasAnyTimeline)
                    buildRoguelikeEventFallback(context,
                        peers: weekTimeline.peers)
                  else
                    for (var term = 0; term <= maxTerm; term++) ...[
                      ...buildTermChapter(
                        context,
                        term: term,
                        buckets: weekTimeline.buckets,
                        termOnlyGrades:
                            transcript.termOnlyGrades[term] ?? const [],
                        inlineFrames: inlineFrames,
                        bestScoreValue: transcript.bestScoreValue,
                        targetCourse:
                            run.goal == 'gpa' ? summary.targetCourse : null,
                      ),
                      if (term == 1 &&
                          (run.summerPaths.containsKey(1) ||
                              run.memories.contains('summerFestival:1')))
                        buildSummerChapter(context, 1),
                      if (term == 3 &&
                          (run.summerPaths.containsKey(2) ||
                              run.memories.contains('summerFestival:2')))
                        buildSummerChapter(context, 2),
                    ],
                ],
              ),
            ),
          ],

          // ── 4. UNDATED ARCHIVE (Legacy save only) ──
          if (transcript.undatedTranscript.isNotEmpty) ...[
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const ValueKey('report-section-undated'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionBanner(
                    tr('Other courses', '其他课程成绩'),
                    null,
                    nextChapter(),
                  ),
                  for (final record in transcript.undatedTranscript)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: buildTimelineRow(
                        context,
                        buildGradeEntry(
                          context,
                          record.courseId,
                          record.score,
                          isBest: transcript.bestScoreValue != null &&
                              record.score == transcript.bestScoreValue,
                          isTarget: run.goal == 'gpa' &&
                              record.courseId == summary.targetCourse,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // ── 5. TIME ALLOCATION ──
          if (statistics.totalSlots > 0 ||
              statistics.frequentActions.isNotEmpty) ...[
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const ValueKey('report-section-time'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionBanner(
                    tr('Time & actions', '时间分布'),
                    statistics.totalSlots > 0
                        ? tr('${statistics.totalSlots} slots',
                            '共 ${statistics.totalSlots} 格')
                        : null,
                    nextChapter(),
                  ),
                  buildStatsCard(
                    context,
                    allTimeSlots: statistics.allTimeSlots,
                    totalSlots: statistics.totalSlots,
                    timePalette: statistics.timePalette,
                    frequentActions: statistics.frequentActions,
                  ),
                  if (currentEnding == null) ...[
                    const SizedBox(height: 10),
                    buildScoreStrip(context),
                  ],
                ],
              ),
            ),
          ],

          // ── 6. PEOPLE MET ──
          if (weekTimeline.peers.isNotEmpty ||
              allProfessors.isNotEmpty ||
              run.romancePartnerIds.isNotEmpty ||
              run.socialNetwork.values
                  .any((n) => n.familiarityPoints > 0 || n.level > 0)) ...[
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const ValueKey('report-section-people'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionBanner(
                    tr('People', '遇见的人'),
                    null,
                    nextChapter(),
                  ),
                  buildCuratedPeopleCard(
                    context,
                    peers: weekTimeline.peers,
                    allProfessors: allProfessors,
                    undatedProfessors: weekTimeline.undatedProfessors,
                  ),
                ],
              ),
            ),
          ],

          // ── 7. RESEARCH & KEEPSAKES ARCHIVE ──
          if (run.researchTopic != null ||
              archive.completedPaperStages.isNotEmpty ||
              archive.dedupKeepsakes.isNotEmpty) ...[
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const ValueKey('report-section-archive'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionBanner(
                    tr('Research & keepsakes', '课题与纪念物'),
                    null,
                    nextChapter(),
                  ),
                  buildArchiveCard(
                    context,
                    completedPaperStages: archive.completedPaperStages,
                    keepsakes: archive.dedupKeepsakes,
                  ),
                ],
              ),
            ),
          ],

          // ── 8. ENDING COLLECTION GALLERY (Below card cutoff, hidden in export) ──
          if (!CampusExportScope.isExporting(context)) ...[
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const ValueKey('report-section-gallery'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionBanner(
                    tr('Endings', '结局图鉴'),
                    null,
                    nextChapter(),
                  ),
                  CampusEndingGallery(
                    run: run,
                    appearance: appearance,
                    showFeaturedHeader: false,
                    unlockedEndingIds: unlockedEndingIds,
                    selectedEndingId: currentEnding?.id,
                    onSelectEnding: onSelectEnding,
                  ),
                ],
              ),
            ),
          ],

          // ── SCROLL FOOTER SEAL ──
          const SizedBox(height: 24),
          buildFooterSeal(context),
        ],
      ),
    );
  }
}
