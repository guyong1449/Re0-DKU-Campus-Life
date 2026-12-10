import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import 'campus_activity_icons.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_highlights.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';

typedef CareerReportWeekTimeline = ({
  Map<int, CareerReportWeekBucket> buckets,
  List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
  List<RelationshipCopy> undatedProfessors,
});

extension CampusCareerReportSummaryWeekTimeline on CampusCareerReportData {
  CareerReportWeekTimeline collectReportWeekTimeline(
    BuildContext context, {
    required Map<int, CampusCareerWeek> weekByRound,
    required String focus,
    required CampusRouteSummary summary,
    required int? bestScoreValue,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    // Parse professor encounters with exact rounds vs. legacy undated entries.
    final profByRoundEvent = <(int, String), RelationshipCopy>{};
    final extraProfByRound = <int, List<(String, RelationshipCopy)>>{};
    final undatedProfessors = <RelationshipCopy>[];
    for (final entry in run.professorEncounters.entries) {
      final slash = entry.key.indexOf('/');
      final parsedRound =
          slash > 0 ? int.tryParse(entry.key.substring(0, slash)) : null;
      if (parsedRound != null && parsedRound > 0) {
        final eventId = entry.key.substring(slash + 1);
        final w = weekByRound[parsedRound];
        if (w != null && w.eventId == eventId) {
          profByRoundEvent[(parsedRound, eventId)] = entry.value;
        } else {
          extraProfByRound
              .putIfAbsent(parsedRound, () => [])
              .add((eventId, entry.value));
        }
      } else {
        undatedProfessors.add(entry.value);
      }
    }

    // Parse student history entries that carry an exact round without duplicating
    // actions already recorded in careerWeeks.
    final peerMeetsByRound = <int, List<CampusRelationshipEpisode>>{};
    final fallbackPeerPlansByRound = <int, List<CampusRelationshipEpisode>>{};
    final peers = run.studentHistory.entries
        .where((entry) => entry.value.isNotEmpty)
        .toList();
    for (final entry in peers) {
      for (final ep in entry.value) {
        final parts = ep.id.split(':');
        if (ep.id.startsWith('meet:')) {
          final r = int.tryParse(parts.elementAtOrNull(1) ?? '');
          if (r != null && r > 0) {
            peerMeetsByRound.putIfAbsent(r, () => []).add(ep);
          }
        } else if (isCampusPeerPlan(ep.id)) {
          final r = int.tryParse(parts.elementAtOrNull(1) ?? '');
          if (r != null && r > 0) {
            final recorded =
                weekByRound[r]?.actions.any((action) => action.id == ep.id) ??
                    false;
            if (!recorded) {
              fallbackPeerPlansByRound.putIfAbsent(r, () => []).add(ep);
            }
          }
        }
      }
    }

    // Assemble chronological week buckets.
    final allRounds = <int>{
      ...weekByRound.keys,
      ...extraProfByRound.keys,
      ...peerMeetsByRound.keys,
      ...fallbackPeerPlansByRound.keys,
    }.where((r) => r > 0).toList()
      ..sort();

    final buckets = <int, CareerReportWeekBucket>{};
    for (final round in allRounds) {
      final w = weekByRound[round];
      final bucket = CareerReportWeekBucket(round, w);
      var eventEmitted = false;
      final profForEvent =
          (w?.eventId != null) ? profByRoundEvent[(round, w!.eventId!)] : null;

      if (w != null) {
        final festivalDates = {
          for (final (id, date) in campusFestivals(run, round: round)) id: date,
        };
        final actions = w.actions.toList();
        final dated = actions.indexed
            .where((item) => festivalDates.containsKey(item.$2.id))
            .toList();
        final sortedDates = dated.toList()
          ..sort((a, b) {
            final byDate =
                festivalDates[a.$2.id]!.compareTo(festivalDates[b.$2.id]!);
            return byDate == 0 ? a.$1.compareTo(b.$1) : byDate;
          });
        for (var i = 0; i < dated.length; i++) {
          actions[dated[i].$1] = sortedDates[i].$2;
        }

        for (final action in actions) {
          if (!eventEmitted && w.eventId != null && action.id == w.eventId) {
            bucket.entries.add(buildEventEntry(
              context,
              w,
              slots: action.slots,
              metric: action.metric,
              contact: profForEvent,
            ));
            eventEmitted = true;
            continue;
          }
          bucket.entries.add(
            buildActionEntry(context, action, festivalDates[action.id]),
          );
        }

        if (!eventEmitted && w.eventId != null) {
          bucket.entries.add(buildEventEntry(
            context,
            w,
            contact: profForEvent,
          ));
        }

        if (w.interactionId != null &&
            campusMiniGames.containsKey(w.interactionId)) {
          final game = campusMiniGames[w.interactionId]!;
          final perfect = w.interactionScore == 3;
          bucket.entries.add(CareerReportTimelineEntry(
            kind: CareerReportEntryKind.interaction,
            title: label(game.title),
            badge: perfect
                ? tr('3/3', '满分 3/3')
                : '${w.interactionScore}/3',
            accent: perfect ? careerReportCrimson : careerReportGameViolet,
            icon: campusActivityIcon(
                CampusTask(game.id, game.title, ('', ''), 'life', 1, 0)),
            highlight: perfect,
          ));
        }
      }

      for (final ep in fallbackPeerPlansByRound[round] ?? const []) {
        final isDating = ep.bond == CampusBond.romance;
        bucket.entries.add(CareerReportTimelineEntry(
          kind: CareerReportEntryKind.action,
          title: label(ep.title),
          subtitle: label(ep.contact),
          badge: isDating ? tr('Romance', '恋爱') : tr('Social', '社交'),
          accent: isDating ? careerReportRomanceRose : careerReportLifeTerra,
          icon: isDating ? Icons.favorite_outline : Icons.people_outline,
        ));
      }

      for (final ep in peerMeetsByRound[round] ?? const []) {
        bucket.entries.add(CareerReportTimelineEntry(
          kind: CareerReportEntryKind.peerMeet,
          title: tr('Met ${label(ep.contact)}', '认识了${label(ep.contact)}'),
          subtitle: label(ep.title),
          accent: careerReportTeal,
          icon: Icons.person_add_alt_1_outlined,
          highlight: focus == 'romance',
        ));
      }

      for (final (eventId, contact)
          in extraProfByRound[round] ?? const <(String, RelationshipCopy)>[]) {
        final title = campusEventTitles[eventId];
        bucket.entries.add(CareerReportTimelineEntry(
          kind: CareerReportEntryKind.professor,
          title: title == null
              ? tr('Met ${label(contact)}', '与${label(contact)}交流')
              : label(title),
          subtitle: label(contact),
          badge: tr('Faculty', '教授'),
          accent: careerReportStudyBlue,
          icon: Icons.school_outlined,
        ));
      }

      if (w != null && w.grades.isNotEmpty) {
        for (final entry in w.grades.entries) {
          bucket.entries.add(buildGradeEntry(
            context,
            entry.key,
            entry.value,
            isBest: bestScoreValue != null && entry.value == bestScoreValue,
            isTarget: run.goal == 'gpa' && entry.key == summary.targetCourse,
          ));
        }
      }

      if (bucket.entries.isNotEmpty || bucket.rest > 0 || bucket.switches > 0) {
        buckets[round] = bucket;
      }
    }
    return (
      buckets: buckets,
      peers: peers,
      undatedProfessors: undatedProfessors,
    );
  }
}
