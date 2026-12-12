import 'package:flutter/material.dart';

import '../../domain/engine/amcs_courses.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusMilestoneCopyCatalog;
import '../../domain/engine/campus_requirements.dart';
import '../../domain/events/event_registry.dart'
    show approvedCampusEventsById, campusEventRegistry;
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_event_contact.dart'
    show campusContactById, campusResolveStoryCast;
import 'campus_event_scene.dart'
    show CampusNpcStyle, CampusSceneSpec, campusPersonStyle, campusSceneNpc;
import 'campus_scene_registry.dart'
    show campusRecordedSceneSpec, campusSceneBindingsById, campusSceneSpec;
import 'scene_registry/dining_and_locations.dart' show campusFirstMeetingSceneKeys;

extension CampusCareerReportLabels on CampusCareerReportData {
  String? resolvedSceneKey(String id) {
    if (approvedCampusEventsById[id] case final scheduled?) {
      return scheduled.sceneKeyFor(run);
    }
    final legacy = switch (id.split(':')) {
      [final type, _, _, final venue]
          when const {'peerMeal', 'peerInvite', 'peerStudy'}.contains(type) =>
        '$type:$venue',
      ['outing', _, _, _] => campusLegacyOutingSceneKey(run.seed, id),
      ['facultyCustom', _] => 'facultyCustom',
      ['relationCustom', _] => 'relationCustom',
      ['makeup', _] => 'course:makeup',
      _ => campusFirstMeetingSceneKeys[id],
    };
    return campusSceneBindingsById.containsKey(legacy) ? legacy : null;
  }

  CampusTask taskForAction(CampusWeekAction a) {
    if (a.visual == null) {
      final task = campusRouteTasks[a.id];
      if (task != null) return task;
    }
    return CampusTask(
        a.id,
        (a.en, a.zh),
        ('', ''),
        a.metric,
        a.slots,
        0,
        sceneSource:
            a.id.startsWith('peerInvite:') ? a.id.split(':').last : null,
        sceneKey: a.visual?.sceneKey ?? resolvedSceneKey(a.id),
      );
  }

  (CampusSceneSpec, CampusNpcStyle?) stillCastForTask(
    CampusTask task, {
    CampusRecordedScene? visual,
  }) {
    final spec = visual == null
        ? campusSceneSpec(task, run: run)
        : campusRecordedSceneSpec(task, visual);
    if (spec.isSolo) return (spec, null);
    if (visual?.styleKey case final id?) {
      return (spec, campusPersonStyle(run, id));
    }
    if (spec.visualContactId case final id?) {
      return (spec, campusPersonStyle(run, id));
    }
    if (CampusMilestoneCopyCatalog.parseSceneId(task.visualKey)
        case (:final nodeId, roleId: _, level: _)) {
      final contact = campusContactById(run, nodeId);
      return (spec, campusPersonStyle(run, contact.styleKey));
    }
    if (task.id.startsWith('peerMeal:') ||
        task.id.startsWith('peerInvite:') ||
        task.id.startsWith('peerStudy:')) {
      final parts = task.id.split(':');
      final peerId = parts.length >= 3
          ? parts[2]
          : (task.sceneSource?.isNotEmpty == true
              ? task.sceneSource!
              : parts.last);
      if (run.people.byId(peerId) != null) {
        final contact = campusContactById(run, peerId);
        return (spec, campusPersonStyle(run, contact.styleKey));
      }
      return (
        spec,
        campusSceneNpc(run, task, person: parts.length >= 3 ? peerId : null),
      );
    }
    if (task.id.startsWith('course:') || task.id.startsWith('classroom:')) {
      final prefixLen = task.id.startsWith('course:') ? 7 : 10;
      final courseId = task.id.substring(prefixLen);
      final instructor = run.instructor(courseId);
      final contact = campusContactById(
        run,
        'professor:${instructor.$2}',
        fallbackName: instructor,
      );
      return (spec, campusPersonStyle(run, contact.styleKey));
    }
    final replayKey = task.sceneKey ?? task.id;
    for (final replay in run.sceneReplays.values) {
      if (replay.visual.sceneKey == replayKey && replay.visual.styleKey != null) {
        return (spec, campusPersonStyle(run, replay.visual.styleKey!));
      }
    }
    if (campusEventRegistry.byId[task.id] case final story?) {
      final contact = campusResolveStoryCast(
        run,
        story.dialogueFor(run),
        story.cast,
        isSolo: spec.isSolo,
      );
      if (contact != null) {
        return (spec, campusPersonStyle(run, contact.styleKey));
      }
    }
    if (task.id == 'dateWalk' ||
        task.id == 'dateInvite' ||
        task.id == 'dateTogether' ||
        task.id == 'relationship:rival:dating') {
      final partnerId = run.romancePartnerIds.firstOrNull ??
          run.crushIds.firstOrNull ??
          run.activeCrushId;
      return (spec, campusPersonStyle(run, partnerId));
    }
    return (spec, campusSceneNpc(run, task));
  }

  CampusNpcStyle? stillGuestFor(CampusRecordedScene? visual) {
    final key = visual?.guestStyleKey;
    return key == null ? null : campusPersonStyle(run, key);
  }

  String actionTitle(BuildContext context, CampusWeekAction a) {
    final name = context.choose(a.en, a.zh);
    if (a.id.startsWith('course:')) {
      final courseId = a.id.substring(7);
      return '${courseName(context, courseId)} · $name';
    }
    return name;
  }

  String courseName(BuildContext context, String id) {
    final zh = campusCore[id]?.$2.$2 ?? catalog.courses[id]?.name ?? id;
    final en =
        amcsCourses[id]?.title ?? campusCore[id]?.$2.$1 ??
        catalog.courses[id]?.nameEn ?? id;
    return context.choose(en, zh);
  }

  int reportCourseCredits(String id) =>
      amcsCourses[id]?.credits ??
      campusCore[id]?.$3 ??
      catalog.courses[id]?.credits ??
      0;

  String bestCoursesLine(
      BuildContext context, List<MapEntry<String, int>> bestGrades) {
    final tr = context.choose;
    final names = [
      for (final e in bestGrades.take(2)) courseName(context, e.key),
    ].join(tr(' / ', '、'));
    if (bestGrades.length <= 2) return names;
    return '$names${tr(" and ${bestGrades.length - 2} more", " 等 ${bestGrades.length} 门")}';
  }

  double? computeWeightedGpa(List<CareerReportCourseRecord> records) {
    var credits = 0;
    var points = 0.0;
    for (final r in records) {
      final c = reportCourseCredits(r.courseId);
      credits += c;
      points += c * campusGrade(r.score).points;
    }
    if (credits == 0) return null;
    return points / credits;
  }

  bool get _usesCampaignTerms =>
      run.campaignWeeks == 24 && run.enrolledCourseIds.isNotEmpty;

  int termOfRound(int round) => _usesCampaignTerms
      ? CampusRun.termForCampaignWeek(round)
      : (round - 1) ~/ 4;

  ({int yearNum, String cnYear, String enTerm, String zhTerm}) _termCopy(
      int term) {
    final yearIndex = term ~/ 2;
    const cnYears = ['大一', '大二', '大三', '大四'];
    return (
      yearNum: yearIndex + 1,
      cnYear: yearIndex < cnYears.length
          ? cnYears[yearIndex]
          : '第 ${yearIndex + 1} 学年',
      enTerm: term.isEven ? 'Fall' : 'Spring',
      zhTerm: term.isEven ? '上' : '下',
    );
  }

  String termTitle(BuildContext context, int term) {
    final meta = _termCopy(term);
    return context.choose(
      'Year ${meta.yearNum} · ${meta.enTerm}',
      '${meta.cnYear}${meta.zhTerm}学期',
    );
  }

  String termWeekRange(BuildContext context, int term) {
    final weeks = _usesCampaignTerms
        ? CampusRun.campaignTermWeeks(term)
        : (term * 4 + 1, term * 4 + 4);
    final start = weeks.$1.toString().padLeft(2, '0');
    final end = weeks.$2.toString().padLeft(2, '0');
    return context.choose('Weeks $start–$end', '第 $start–$end 周');
  }

  String termCalendarSpan(BuildContext context, int term) {
    final yearNum = term ~/ 2 + 1;
    final calYear = term.isEven ? 2025 + yearNum : 2026 + yearNum;
    return term.isEven
        ? context.choose('Sep–Dec $calYear', '$calYear年9月–12月')
        : context.choose('Jan–May $calYear', '$calYear年1月–5月');
  }

  String weekCalendarLabel(BuildContext context, int round) {
    final sessionInYear = ((round - 1) ~/ 2) % 4 + 1;
    final (en, zh) = campusMonthLabel(run, round: round);
    return 'S$sessionInYear · ${context.choose(en, zh)}';
  }

  String _shortRoundTag(BuildContext context, int round) =>
      context.choose('Week $round', '第 $round 周');

  String shortTermWeekTag(BuildContext context, int round) {
    final meta = _termCopy(termOfRound(round));
    return context.choose(
      'Y${meta.yearNum} ${meta.enTerm} · W$round',
      '${meta.cnYear}${meta.zhTerm} · 第 $round 周',
    );
  }

  String festivalDateLabel(BuildContext context, DateTime date) {
    const enMonths = {
      1: 'Jan',
      2: 'Feb',
      3: 'Mar',
      4: 'Apr',
      5: 'May',
      6: 'Jun',
      7: 'Jul',
      8: 'Aug',
      9: 'Sep',
      10: 'Oct',
      11: 'Nov',
      12: 'Dec',
    };
    return context.choose(
      '${enMonths[date.month] ?? date.month} ${date.day}',
      '${date.month}月${date.day}日',
    );
  }

  Color metricColor(String metric) => switch (metric) {
        'academic' => careerReportStudyBlue,
        'research' => careerReportTeal,
        'life' => careerReportLifeTerra,
        'romance' => careerReportRomanceRose,
        _ => careerReportMuted,
      };

  String metricLabel(BuildContext context, String metric) => switch (metric) {
        'academic' => context.choose('Study', '学业'),
        'research' => context.choose('Research', '科研'),
        'life' => context.choose('Campus life', '校园活动'),
        'romance' => context.choose('Romance', '恋爱'),
        _ => context.choose('Activity', '活动'),
      };

  Widget paperCard({
    required Widget child,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    Color color = Colors.transparent,
  }) =>
      Container(
        padding: padding,
        color: color,
        child: child,
      );

  Widget accentCard({
    required Color accent,
    required Widget child,
    double width = 1.5,
    Color color = Colors.transparent,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(12, 2, 0, 2),
  }) =>
      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border(
            left: BorderSide(
              color: accent.withValues(alpha: 0.42),
              width: width,
            ),
          ),
        ),
        child: child,
      );

  Widget collapsibleSection({
    required String title,
    String? tag,
    required Widget child,
    bool initiallyExpanded = false,
    Key? sectionKey,
  }) =>
      CampusCollapsibleReportSection(
        key: sectionKey,
        title: title,
        tag: tag,
        initiallyExpanded: initiallyExpanded,
        child: child,
      );

  Widget flowTag({
    required String label,
    String? value,
    IconData? icon,
    Color? accent,
    Color? fill,
  }) {
    final tone = accent ?? careerReportInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fill ?? careerReportTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: tone.withValues(alpha: 0.84)),
            const SizedBox(width: 5),
          ] else if (accent != null) ...[
            Container(
              width: 5.5,
              height: 5.5,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: careerReportLabelStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: careerReportMuted,
              letterSpacing: 0.2,
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 5),
            Text(
              value,
              style: careerReportLabelStyle.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: accent == careerReportCrimson ||
                        accent == careerReportCrimsonDeep
                    ? careerReportCrimsonDeep
                    : careerReportInk,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget sectionBanner(
    String title, [
    String? tag,
    String? index,
    Widget? trailing,
  ]) {
    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: careerReportRule, width: 0.65),
        ),
      ),
      child: Row(
        crossAxisAlignment: trailing != null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.baseline,
        textBaseline: trailing != null ? null : TextBaseline.alphabetic,
        children: [
          if (index != null) ...[
            Text(
              index,
              style: careerReportLabelStyle.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.0,
                color: charDeepPrimary.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              style: careerReportTitleStyle.copyWith(
                fontSize: 16.5,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.9,
                color: careerReportInk,
              ),
            ),
          ),
          if (tag != null) ...[
            const SizedBox(width: 8),
            Text(
              tag,
              style: careerReportLabelStyle.copyWith(
                color: careerReportMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget subHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        title,
        style: careerReportTitleStyle.copyWith(
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.8,
          color: careerReportForestDeep,
        ),
      ),
    );
  }

  Widget statTile(String value, String caption, {required Color accent}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 82),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: careerReportTitleStyle.copyWith(
              fontSize: 25,
              height: 1.08,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.3,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: careerReportLabelStyle.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: careerReportMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget gradePill(
    BuildContext context,
    int score, {
    bool highlighted = false,
    bool passed = true,
  }) {
    final letter = campusGrade(score).letter;
    final useCrimson = !passed || highlighted;
    final fg = useCrimson ? careerReportCrimsonDeep : careerReportTeal;
    return Text(
      '$letter · $score${context.choose("/100", " 分")}',
      style: careerReportLabelStyle.copyWith(
        color: fg,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget emptyNotice(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: careerReportBodyStyle.copyWith(color: careerReportMuted),
      ),
    );
  }

  Widget sceneCaptionBar(
    BuildContext context,
    int round,
    CampusWeekAction action, {
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    double fontSize = 11.5,
  }) =>
      Container(
        decoration: const BoxDecoration(
          color: careerReportPaper,
          border: Border(
            bottom: BorderSide(color: careerReportRule, width: 0.6),
          ),
        ),
        child: Padding(
          padding: padding,
          child: Text(
            '${_shortRoundTag(context, round)} · ${actionTitle(context, action)}',
            style: careerReportLabelStyle.copyWith(
              color: careerReportMuted,
              fontSize: fontSize,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
}

class CampusCollapsibleReportSection extends StatefulWidget {
  const CampusCollapsibleReportSection({
    super.key,
    required this.title,
    required this.child,
    this.tag,
    this.initiallyExpanded = false,
  });

  final String title;
  final String? tag;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<CampusCollapsibleReportSection> createState() =>
      _CampusCollapsibleReportSectionState();
}

class _CampusCollapsibleReportSectionState
    extends State<CampusCollapsibleReportSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: careerReportCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: careerReportRule, width: 0.8),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              CampusAudio.playSoftTap();
              setState(() => _expanded = !_expanded);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 2.4,
                    height: 15,
                    decoration: BoxDecoration(
                      color: careerReportForest,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: careerReportTitleStyle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.6,
                        color: careerReportInk,
                      ),
                    ),
                  ),
                  if (widget.tag != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      widget.tag!,
                      style: careerReportLabelStyle.copyWith(
                        color: careerReportForestDeep,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 19,
                    color: careerReportMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 10),
          widget.child,
        ],
      ],
    );
  }
}
