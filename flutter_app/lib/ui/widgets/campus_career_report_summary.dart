import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_cover.dart';
import 'campus_career_report_highlights.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_career_report_summary_card.dart';
import 'campus_career_report_summary_chronicle.dart';
import 'campus_career_report_summary_history.dart';
import 'campus_career_report_summary_week_timeline.dart';

extension CampusCareerReportSummary on CampusCareerReportData {
  Widget buildReport(BuildContext context) {
    final tr = context.choose;
    final ending = campusEnding(catalog, run);
    final currentEnding = previewEndingId != null
        ? r101EndingFor(previewEndingId!, run)
        : (run.phase == CampusPhase.finale &&
            run.enrolledCourseIds.isNotEmpty
        ? evaluateRoguelikeEnding(run)
        : null);
    final summary = campusRouteSummary(catalog, run);
    final weeks = run.careerWeeks.values.toList()
      ..sort((a, b) => a.round.compareTo(b.round));
    final weekByRound = <int, CampusCareerWeek>{
      for (final w in weeks) w.round: w,
    };

    final focus = switch (run.goal) {
      'open' => switch (ending) {
          CampusEnding.academic => 'gpa',
          CampusEnding.research => 'research',
          CampusEnding.romance => 'romance',
          CampusEnding.life => 'life',
          CampusEnding.balanced || CampusEnding.open => 'balanced',
        },
      'gpa' || 'research' || 'romance' || 'life' || 'balanced' => run.goal,
      final unknown => CampusFallbackPolicy.failMissingConfig(
          'career_report_summary',
          'Unknown run.goal "$unknown".',
        ),
    };

    final history = collectWeekHistory(context, weeks);
    final transcript = collectReportTranscript(history, currentEnding);
    final weekTimeline = collectReportWeekTimeline(
      context,
      weekByRound: weekByRound,
      focus: focus,
      summary: summary,
      bestScoreValue: transcript.bestScoreValue,
    );

    // Pick cover scene and up to two distinct mid-scroll still frames.
    final routeMetric = focus == 'gpa' ? 'academic' : focus;
    final coverAction =
        pickCoverAction(focus, routeMetric, weeks, history.allActions);
    final fallbackSceneId = switch (ending) {
      CampusEnding.romance => 'dateWalk',
      CampusEnding.research => 'pilot',
      CampusEnding.academic => 'homework',
      CampusEnding.life => 'club',
      CampusEnding.balanced || CampusEnding.open => 'lakeWalk',
    };
    final coverTask = coverAction == null
        ? CampusTask(fallbackSceneId, ('', ''), ('', ''), routeMetric, 0, 0)
        : taskForAction(coverAction.$2);

    final inlineFrames = <int, CampusWeekAction>{};
    final usedSceneKeys = <String>{
      coverAction?.$2.visual?.sceneKey ?? campusRecurringEventKey(coverTask.id),
    };
    for (final (round, action) in history.allActions) {
      final t = termOfRound(round);
      if ((t == 1 || t == 3) &&
          !inlineFrames.keys.any((r) => termOfRound(r) == t) &&
          usedSceneKeys.add(action.visual?.sceneKey ?? campusRecurringEventKey(action.id))) {
        inlineFrames[round] = action;
      }
    }

    // Build opening narrative & real highlights.
    final (headlineQuote, narrativeBody) = currentEnding != null
        ? (
            tr(currentEnding.posterQuoteEn, currentEnding.posterQuoteZh),
            tr(currentEnding.monologueEn, currentEnding.monologueZh),
          )
        : buildOpeningNarrative(
            context,
            focus: focus,
            summary: summary,
            weeks: weeks,
          );
    final headlineQuoteSource = currentEnding != null
        ? tr(currentEnding.posterQuoteSourceEn,
            currentEnding.posterQuoteSourceZh)
        : '';
    final highlights = buildHighlights(
      context,
      focus: focus,
      summary: summary,
      weeks: weeks,
      weekGradeRecords: history.weekGradeRecords,
      bestGrades: transcript.bestGrades,
      miniGameWeeks: history.miniGameWeeks,
      peers: weekTimeline.peers,
    );

    // Determine visible terms in chronological order.
    var maxTerm = 4;
    for (final r in weekTimeline.buckets.keys) {
      maxTerm = math.max(maxTerm, termOfRound(r));
    }
    for (final t in transcript.termOnlyGrades.keys) {
      maxTerm = math.max(maxTerm, t);
    }

    final hasAnyTimeline = weekTimeline.buckets.isNotEmpty ||
        transcript.termOnlyGrades.isNotEmpty ||
        run.summerPaths.isNotEmpty ||
        run.memories.any((m) => m.startsWith('summerFestival:'));

    final statistics = collectReportStatistics(context, history);
    final archive = collectReportArchive(context);
    final allProfessors = <RelationshipCopy, int>{};
    for (final p in run.professorEncounters.values) {
      allProfessors.update(p, (n) => n + 1, ifAbsent: () => 1);
    }
    final major = majorPack(run.majorId);

    return ColoredBox(
      color: careerReportPaper,
      child: DefaultTextStyle(
        style: careerReportBodyStyle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── 1. TOP HERO BANNER (Character Palette + Portrait + Chibi + Ending Scene) ──
            buildHeroBanner(
                context, ending, currentEnding, summary, coverAction, coverTask),

            buildReportCardBody(
              context,
              headlineQuote: showEndingQuote ? headlineQuote : '',
              headlineQuoteSource: showEndingQuote ? headlineQuoteSource : '',
              narrativeBody: showEndingMonologue ? narrativeBody : '',
              isHiddenIf: currentEnding != null && currentEnding.isHiddenIf,
            ),
            if (cardEndKey != null) buildReportCardCutoff(context, major),
            buildReportChronicle(
              context,
              summary: summary,
              currentEnding: currentEnding,
              highlights: highlights,
              weeks: weeks,
              history: history,
              transcript: transcript,
              weekTimeline: weekTimeline,
              inlineFrames: inlineFrames,
              hasAnyTimeline: hasAnyTimeline,
              maxTerm: maxTerm,
              statistics: statistics,
              archive: archive,
              allProfessors: allProfessors,
            ),
          ],
        ),
      ),
    );
  }
}
