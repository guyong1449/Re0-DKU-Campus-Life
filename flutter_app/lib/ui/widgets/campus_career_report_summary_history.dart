import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_career.dart';
import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';

import 'campus_item_icon.dart';

typedef CareerReportWeekHistory = ({
  Map<String, int> totals,
  Map<String, int> actionCounts,
  Map<String, int> eventCounts,
  List<(int, CampusWeekAction)> allActions,
  int restSlots,
  int switchSlots,
  int eventTaken,
  int eventSkipped,
  List<CampusCareerWeek> miniGameWeeks,
  List<CareerReportCourseRecord> weekGradeRecords,
});

typedef CareerReportTranscript = ({
  Map<int, List<CareerReportCourseRecord>> termOnlyGrades,
  List<CareerReportCourseRecord> undatedTranscript,
  int? bestScoreValue,
  List<MapEntry<String, int>> bestGrades,
  int passedCount,
  int transcriptCount,
  Set<String> completedCourses,
  int completedCredits,
});

typedef CareerReportStatistics = ({
  Map<String, (String, Color)> timePalette,
  Map<String, int> allTimeSlots,
  int totalSlots,
  List<MapEntry<String, int>> frequentActions,
  int totalEvents,
});

typedef CareerReportArchive = ({
  List<String> completedPaperStages,
  Map<String, CampusItemArt> dedupKeepsakes,
});

extension CampusCareerReportSummaryHistory on CampusCareerReportData {
  CareerReportWeekHistory collectWeekHistory(
    BuildContext context,
    List<CampusCareerWeek> weeks,
  ) {
    final tr = context.choose;
    // Aggregate time, event, and interaction statistics.
    final totals = <String, int>{};
    final actionCounts = <String, int>{};
    final eventCounts = <String, int>{};
    final allActions = <(int, CampusWeekAction)>[];
    var restSlots = 0;
    var switchSlots = 0;
    var eventTaken = 0;
    var eventSkipped = 0;
    final miniGameWeeks = <CampusCareerWeek>[];
    final weekGradeRecords = <CareerReportCourseRecord>[];

    for (final week in weeks) {
      restSlots += week.rest;
      switchSlots += week.switches;
      if (week.reply == 'take') eventTaken++;
      if (week.reply == 'skip') eventSkipped++;
      if (week.eventId != null) {
        final key =
            tr(week.eventEn ?? week.eventId!, week.eventZh ?? week.eventId!);
        eventCounts.update(key, (n) => n + 1, ifAbsent: () => 1);
      }
      if (week.interactionId != null &&
          campusMiniGames.containsKey(week.interactionId)) {
        miniGameWeeks.add(week);
      }
      for (final a in week.actions) {
        allActions.add((week.round, a));
        totals.update(a.metric, (n) => n + a.slots, ifAbsent: () => a.slots);
        actionCounts.update(actionTitle(context, a), (n) => n + 1,
            ifAbsent: () => 1);
      }
      for (final entry in week.grades.entries) {
        weekGradeRecords.add(CareerReportCourseRecord(
          courseId: entry.key,
          score: entry.value,
          round: week.round,
          term: termOfRound(week.round),
        ));
      }
    }
    return (
      totals: totals,
      actionCounts: actionCounts,
      eventCounts: eventCounts,
      allActions: allActions,
      restSlots: restSlots,
      switchSlots: switchSlots,
      eventTaken: eventTaken,
      eventSkipped: eventSkipped,
      miniGameWeeks: miniGameWeeks,
      weekGradeRecords: weekGradeRecords,
    );
  }

  CareerReportTranscript collectReportTranscript(
    CareerReportWeekHistory history,
    RoguelikeEnding? currentEnding,
  ) {
    // Reconcile transcript entries without fabricating missing timestamps.
    final lastWeekGradeScore = <String, int>{
      for (final g in history.weekGradeRecords) g.courseId: g.score,
    };
    final lastCourseStudyRound = <String, int>{};
    for (final (round, action) in history.allActions) {
      if (action.id.startsWith('course:')) {
        lastCourseStudyRound[action.id.substring(7)] = round;
      }
    }
    final termOnlyGrades = <int, List<CareerReportCourseRecord>>{};
    final undatedTranscript = <CareerReportCourseRecord>[];
    for (final entry in run.transcript.entries) {
      final recordedScore = lastWeekGradeScore[entry.key];
      if (recordedScore == entry.value) continue;
      if (recordedScore != null) {
        undatedTranscript.add(CareerReportCourseRecord(
          courseId: entry.key,
          score: entry.value,
        ));
        continue;
      }
      final studiedRound = lastCourseStudyRound[entry.key];
      if (studiedRound != null && studiedRound > 0) {
        final t = termOfRound(studiedRound);
        termOnlyGrades.putIfAbsent(t, () => []).add(CareerReportCourseRecord(
              courseId: entry.key,
              score: entry.value,
              term: t,
            ));
      } else {
        undatedTranscript.add(CareerReportCourseRecord(
          courseId: entry.key,
          score: entry.value,
        ));
      }
    }

    // Track highest score across transcript and weekly grade records.
    final combinedBestScores = <String, int>{...run.transcript};
    for (final g in history.weekGradeRecords) {
      if (g.score > (combinedBestScores[g.courseId] ?? -1)) {
        combinedBestScores[g.courseId] = g.score;
      }
    }
    final rankedScores = combinedBestScores.entries.toList()
      ..sort((a, b) => b.value != a.value
          ? b.value.compareTo(a.value)
          : a.key.compareTo(b.key));
    final bestScoreValue =
        rankedScores.isEmpty ? null : rankedScores.first.value;
    final bestGrades = bestScoreValue == null
        ? const <MapEntry<String, int>>[]
        : rankedScores.where((e) => e.value == bestScoreValue).toList();

    final passedTranscript =
        run.transcript.entries.where((e) => e.value >= 60).toList();
    final earnedCredits = passedTranscript.fold<int>(
        0, (sum, entry) => sum + reportCourseCredits(entry.key));
    final transcriptCount = run.transcript.length;
    final completedCourses = <String>{
      ...run.completedCourseIds,
      ...run.enrolledCourseIds,
    };
    final completedCredits = currentEnding == null
        ? earnedCredits
        : completedCourses.fold<int>(
            0, (sum, id) => sum + reportCourseCredits(id));
    return (
      termOnlyGrades: termOnlyGrades,
      undatedTranscript: undatedTranscript,
      bestScoreValue: bestScoreValue,
      bestGrades: bestGrades,
      passedCount: passedTranscript.length,
      transcriptCount: transcriptCount,
      completedCourses: completedCourses,
      completedCredits: completedCredits,
    );
  }

  CareerReportStatistics collectReportStatistics(
    BuildContext context,
    CareerReportWeekHistory history,
  ) {
    final tr = context.choose;
    final timePalette = <String, (String, Color)>{
      'academic': (tr('Study', '学业'), careerReportStudyBlue),
      'research': (tr('Research', '科研'), careerReportTeal),
      'life': (tr('Campus life', '校园生活'), careerReportLifeTerra),
      'romance': (tr('Romance', '恋爱'), careerReportRomanceRose),
      'rest': (tr('Rest', '休息'), careerReportRestSage),
      'switch': (tr('Switch', '切换'), careerReportSwitchSlate),
    };
    final allTimeSlots = <String, int>{
      ...history.totals,
      'rest': history.restSlots,
      'switch': history.switchSlots,
    };
    final totalSlots = allTimeSlots.values.fold<int>(0, (a, b) => a + b);
    final frequentActions = history.actionCounts.entries
        .where((e) => e.value >= 2)
        .toList()
      ..sort((a, b) => b.value != a.value
          ? b.value.compareTo(a.value)
          : a.key.compareTo(b.key));
    final totalEvents = history.eventCounts.values.fold<int>(0, (a, b) => a + b);
    return (
      timePalette: timePalette,
      allTimeSlots: allTimeSlots,
      totalSlots: totalSlots,
      frequentActions: frequentActions,
      totalEvents: totalEvents,
    );
  }

  CareerReportArchive collectReportArchive(BuildContext context) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final completedPaperStages = campusPaperStages
        .where((s) => run.memories.contains('work:$s'))
        .toList();
    final dedupKeepsakes = <String, CampusItemArt>{};
    for (final keepsake in keepsakes) {
      dedupKeepsakes.putIfAbsent(
          label(keepsake), () => keepsakeIcons[keepsake] ?? CampusItemArt.gift);
    }
    return (
      completedPaperStages: completedPaperStages,
      dedupKeepsakes: dedupKeepsakes,
    );
  }
}
