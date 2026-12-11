import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import 'campus_activity_icons.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_event_contact.dart';

extension CampusCareerReportEntries on CampusCareerReportData {
  CareerReportTimelineEntry buildActionEntry(
    BuildContext context,
    CampusWeekAction action,
    DateTime? festivalDate,
  ) {
    final tr = context.choose;
    final task = taskForAction(action);
    final icon = campusActivityIcon(task);
    final slotsText = tr('${action.slots} slots', '${action.slots} 格');

    if (action.id.startsWith('course:')) {
      final courseId = action.id.substring(7);
      final rawName = tr(action.en, action.zh);
      return CareerReportTimelineEntry(
        kind: CareerReportEntryKind.courseAction,
        title: courseName(context, courseId),
        subtitle: '${campusCode(catalog, courseId)} · $rawName',
        badge: slotsText,
        accent: careerReportStudyBlue,
        icon: Icons.menu_book_outlined,
        useTitleFont: true,
      );
    }

    final accent = metricColor(action.metric);
    final categoryLabel = metricLabel(context, action.metric);
    final dateTag =
        festivalDate == null ? null : festivalDateLabel(context, festivalDate);
    final isResearchMilestone =
        campusPaperStages.contains(action.id) || action.id == 'topicExperiment';

    return CareerReportTimelineEntry(
      kind: CareerReportEntryKind.action,
      title: actionTitle(context, action),
      subtitle: categoryLabel,
      badge: slotsText,
      dateTag: dateTag,
      accent: accent,
      icon: icon,
      highlight: isResearchMilestone,
    );
  }

  String? _resolveEventContactName(
    BuildContext context, {
    String? contactId,
    RelationshipCopy? contact,
  }) {
    if (contactId != null && contactId.trim().isNotEmpty) {
      final resolved =
          run.displayNameFor(contactId, chinese: context.isChinese).trim();
      if (resolved.isNotEmpty) return resolved;
    }
    if (contact == null) return null;
    for (final entry in run.studentHistory.entries) {
      if (entry.value.any((ep) => ep.contact == contact)) {
        final resolved =
            run.displayNameFor(entry.key, chinese: context.isChinese).trim();
        if (resolved.isNotEmpty) return resolved;
      }
    }
    final profKey = contact.$2.trim();
    if (profKey.isNotEmpty) {
      final profId = 'professor:$profKey';
      final prof = run.person(profId);
      if (prof.isCustomName ||
          prof.courses.isNotEmpty ||
          prof.isResearchMentor) {
        final resolved = prof.displayName(chinese: context.isChinese).trim();
        if (resolved.isNotEmpty) return resolved;
      }
    }
    return campusContactDisplayName(contact, context.isChinese);
  }

  CareerReportTimelineEntry buildEventEntry(
    BuildContext context,
    CampusCareerWeek week, {
    int? slots,
    String? metric,
    String? contactId,
    RelationshipCopy? contact,
  }) {
    final tr = context.choose;
    final id = week.eventId!;
    final title = tr(week.eventEn ?? id, week.eventZh ?? id);
    final replyLabel = switch (week.reply) {
      'take' => slots != null
          ? tr('Accepted · $slots slots', '接受 · $slots 格')
          : tr('Accepted', '接受'),
      'skip' => tr('Declined', '婉拒'),
      _ => tr('Event', '遇到事件'),
    };
    final contactName = _resolveEventContactName(
      context,
      contactId: contactId,
      contact: contact,
    );
    final subtitleParts = <String>[
      tr('Campus event', '临时事件'),
      if (contactName != null && contactName.isNotEmpty) contactName,
    ];
    final task = CampusTask(
      id,
      (week.eventEn ?? id, week.eventZh ?? id),
      ('', ''),
      metric ?? 'life',
      slots ?? 1,
      sceneKey: resolvedSceneKey(id),
      0,
    );
    final isHighlight = week.reply == 'take' && careerReportFunEventPriority.contains(id);

    return CareerReportTimelineEntry(
      kind: CareerReportEntryKind.event,
      title: title,
      subtitle: subtitleParts.join(' · '),
      badge: replyLabel,
      accent: week.reply == 'skip' ? careerReportMuted : careerReportAmber,
      // Old timeline records can store a result status, not a scene ID.
      icon: switch (id) {
        'accepted' || 'completed' => Icons.check_circle_outline,
        'skipped' || 'declined' || 'missed' => Icons.event_busy_outlined,
        _ => campusActivityIcon(task),
      },
      highlight: isHighlight,
    );
  }

  CareerReportTimelineEntry buildGradeEntry(
    BuildContext context,
    String courseId,
    int score, {
    required bool isBest,
    required bool isTarget,
    bool termOnly = false,
  }) {
    final tr = context.choose;
    final subtitle = termOnly
        ? tr('Recorded by term', '本学期修读')
        : isTarget
            ? tr('Target course', '目标课程')
            : tr('Course result', '结课考核');
    return CareerReportTimelineEntry(
      kind: CareerReportEntryKind.grade,
      title: courseName(context, courseId),
      subtitle: subtitle,
      accent: careerReportStudyBlue,
      icon: Icons.school_outlined,
      highlight: isBest || isTarget,
      useTitleFont: true,
      courseCode: campusCode(catalog, courseId),
      credits: reportCourseCredits(courseId),
      score: score,
    );
  }
}

const careerReportFunEventPriority = <String>{
  'posterBlank',
  'washerUnion',
  'dumplingAlibi',
  'gpuAuction',
  'diceThesis',
  'hackSprint',
  'shuttle',
  'cultureAfterparty',
  'farewell',
  'cat',
  'boardLost',
  'takeout',
  'ac',
  'music',
  'band',
  'seminar',
  'exhibit',
};
