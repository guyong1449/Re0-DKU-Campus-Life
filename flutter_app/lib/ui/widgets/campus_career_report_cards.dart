import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_ending_export.dart';
import 'campus_event_scene.dart' show CampusMiniWalk;
import 'campus_item_icon.dart';

class _TimeDistributionSegment {
  const _TimeDistributionSegment({
    required this.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String key;
  final String label;
  final int value;
  final Color color;
}

class _TimeDistributionColorBar extends StatelessWidget {
  const _TimeDistributionColorBar({
    required this.segments,
    required this.totalSlots,
  });

  final List<_TimeDistributionSegment> segments;
  final int totalSlots;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('career-report-time-color-bar'),
      height: 4.5,
      child: CustomPaint(
        painter: _TimeDistributionBarPainter(
          segments: segments,
          totalSlots: totalSlots,
        ),
        size: const Size(double.infinity, 4.5),
      ),
    );
  }
}

class _TimeDistributionBarPainter extends CustomPainter {
  const _TimeDistributionBarPainter({
    required this.segments,
    required this.totalSlots,
  });

  final List<_TimeDistributionSegment> segments;
  final int totalSlots;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty || totalSlots <= 0 || size.width <= 0) return;

    const gap = 1.5;
    final radius = Radius.circular(size.height / 2);
    final outerRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(outerRect, radius));

    final totalGap = gap * (segments.length - 1);
    final usableWidth = (size.width - totalGap).clamp(1.0, double.infinity);
    var cursor = 0.0;
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final rawWidth = usableWidth * (seg.value / totalSlots);
      final segWidth =
          i == segments.length - 1 ? (size.width - cursor) : rawWidth;
      final segRect = Rect.fromLTWH(cursor, 0, segWidth, size.height);
      canvas.drawRect(segRect, Paint()..color = seg.color);
      cursor += segWidth + gap;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TimeDistributionBarPainter oldDelegate) {
    if (oldDelegate.totalSlots != totalSlots ||
        oldDelegate.segments.length != segments.length) {
      return true;
    }
    for (var i = 0; i < segments.length; i++) {
      if (oldDelegate.segments[i].value != segments[i].value ||
          oldDelegate.segments[i].color != segments[i].color) {
        return true;
      }
    }
    return false;
  }
}

extension CampusCareerReportCards on CampusCareerReportData {
  Widget buildStatsCard(
    BuildContext context, {
    required Map<String, int> allTimeSlots,
    required int totalSlots,
    required Map<String, (String, Color)> timePalette,
    required List<MapEntry<String, int>> frequentActions,
  }) {
    final tr = context.choose;
    final activeSegments = <_TimeDistributionSegment>[
      for (final entry in allTimeSlots.entries.where((e) => e.value > 0))
        _TimeDistributionSegment(
          key: entry.key,
          label: timePalette[entry.key]?.$1 ?? entry.key,
          value: entry.value,
          color: timePalette[entry.key]?.$2 ?? careerReportMuted,
        ),
    ]..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (totalSlots > 0 && activeSegments.isNotEmpty) ...[
          _TimeDistributionColorBar(
            segments: activeSegments,
            totalSlots: totalSlots,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < activeSegments.length; i += 2) ...[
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
                    child: _timeTableCell(
                      label: activeSegments[i].label,
                      value: activeSegments[i].value,
                      percent:
                          ((activeSegments[i].value * 100) / totalSlots).round(),
                      color: activeSegments[i].color,
                    ),
                  ),
                  Container(
                    width: 0.6,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: careerReportRule.withValues(alpha: 0.72),
                  ),
                  Expanded(
                    child: i + 1 < activeSegments.length
                        ? _timeTableCell(
                            label: activeSegments[i + 1].label,
                            value: activeSegments[i + 1].value,
                            percent: ((activeSegments[i + 1].value * 100) /
                                    totalSlots)
                                .round(),
                            color: activeSegments[i + 1].color,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ],
        if (frequentActions.isNotEmpty) ...[
          const SizedBox(height: 14),
          subHeader(tr('Most repeated', '最常做的事')),
          const SizedBox(height: 7),
          for (var i = 0; i < frequentActions.take(4).length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 0.5,
                color: careerReportRule.withValues(alpha: 0.72),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      frequentActions[i].key,
                      style: careerReportActionStyle.copyWith(fontSize: 13.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '×${frequentActions[i].value}',
                    style: careerReportLabelStyle.copyWith(
                      color: careerReportCrimsonDeep,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _timeTableCell({
    required String label,
    required int value,
    required int percent,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 3,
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
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '$value · $percent%',
              maxLines: 1,
              softWrap: false,
              style: careerReportLabelStyle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: careerReportInk,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPeopleCard(
    BuildContext context, {
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
    required Map<RelationshipCopy, int> allProfessors,
    required List<RelationshipCopy> undatedProfessors,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final rows = <(String, String, Color)>[
      for (final p in peers)
        if (p.value.isNotEmpty)
        (
          label(p.value.last.contact),
          [
            tr('${p.value.length} times', '${p.value.length} 次往来'),
            if (campusPeerRelationship(run, p.key) == PeerRelationship.dating)
              tr('Dating', '交往中')
            else if (campusPeerRelationship(run, p.key) ==
                PeerRelationship.friends)
              tr('Friends', '好朋友'),
          ].join(' · '),
          campusPeerRelationship(run, p.key) == PeerRelationship.dating
              ? careerReportCrimson
              : careerReportTeal,
        ),
      for (final prof in allProfessors.entries)
        (
          label(prof.key),
          [
            tr('Faculty', '教授'),
            '×${prof.value}',
          ].join(' · '),
          careerReportStudyBlue,
        ),
    ];

    return paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 7),
                child: Divider(height: 1, color: careerReportRule),
              ),
            _personLine(
              name: rows[i].$1,
              detail: rows[i].$2,
              accent: rows[i].$3,
            ),
          ],
        ],
      ),
    );
  }

  Widget _personLine({
    required String name,
    required String detail,
    required Color accent,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(right: 9),
          decoration: BoxDecoration(
            color: accent,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: Text(
            name,
            style: careerReportActionStyle.copyWith(fontSize: 14),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          detail,
          style: careerReportLabelStyle.copyWith(
            color: accent == careerReportCrimson
                ? careerReportCrimsonDeep
                : careerReportMuted,
            fontSize: 12.5,
            fontWeight: accent == careerReportCrimson
                ? FontWeight.w500
                : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget buildArchiveCard(
    BuildContext context, {
    required List<String> completedPaperStages,
    required Map<String, CampusItemArt> keepsakes,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    return paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (run.researchTopic case final topic?) ...[
            Text(
              tr('Research topic', '研究课题'),
              style: careerReportLabelStyle.copyWith(
                color: careerReportTeal,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              topic,
              style: careerReportTitleStyle.copyWith(
                  fontSize: 15.5, color: careerReportInk),
            ),
            if (completedPaperStages.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                completedPaperStages
                    .map((s) => campusRouteTasks[s]?.title)
                    .nonNulls
                    .map(label)
                    .join(' → '),
                style: careerReportLabelStyle.copyWith(
                  color: careerReportMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
            if (keepsakes.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: careerReportRule),
              const SizedBox(height: 10),
            ],
          ],
          if (keepsakes.isNotEmpty) ...[
            Text(
              tr('Keepsakes', '纪念物'),
              style: careerReportLabelStyle.copyWith(
                color: careerReportForestDeep,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final item in keepsakes.entries)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: careerReportTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      CampusItemIcon(item.value, size: 17),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          item.key,
                          style: careerReportLabelStyle.copyWith(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w400,
                            color: careerReportInk,
                          ),
                        ),
                      ),
                    ]),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget buildFooterSeal(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: careerReportRule, width: 0.65)),
      ),
      child: Center(
        child: IgnorePointer(
          child: CampusMiniWalk(
            key: const ValueKey('career-report-footer-sprite'),
            appearance: appearance,
            cue: run.seed + 7,
            active: !CampusExportScope.isExporting(context),
          ),
        ),
      ),
    );
  }
}
