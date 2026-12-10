import 'package:flutter/material.dart';

import '../language.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';

extension CampusCareerReportTimelineWeeks on CampusCareerReportData {
  Widget buildTimelineWeekBlock(
      BuildContext context, CareerReportWeekBucket bucket) {
    final tr = context.choose;
    final hasHighlight = bucket.entries.any((e) => e.highlight);
    final footerBits = <String>[
      if (bucket.rest > 0) tr('Rest ${bucket.rest}', '休息 ${bucket.rest} 格'),
      if (bucket.switches > 0)
        tr('Switch ${bucket.switches}', '切换 ${bucket.switches} 次'),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Container(
        padding: const EdgeInsets.only(left: 13),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: hasHighlight
                  ? careerReportCrimson.withValues(alpha: 0.55)
                  : careerReportRule,
              width: 1.0,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    tr(
                      'W${bucket.round.toString().padLeft(2, "0")}',
                      '第 ${bucket.round.toString().padLeft(2, "0")} 周',
                    ),
                    style: careerReportLabelStyle.copyWith(
                      color: hasHighlight
                          ? careerReportCrimsonDeep
                          : careerReportForestDeep,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      weekCalendarLabel(context, bucket.round),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: careerReportLabelStyle.copyWith(
                        color: careerReportMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (bucket.entries.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  tr('Rest week', '休整周'),
                  style: careerReportActionStyle.copyWith(
                    color: careerReportMuted,
                    fontSize: 13.5,
                  ),
                ),
              )
            else
              for (var i = 0; i < bucket.entries.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 7),
                    child: Divider(
                      height: 1,
                      thickness: 0.45,
                      color: careerReportRule,
                    ),
                  ),
                buildTimelineRow(context, bucket.entries[i]),
              ],
            if (footerBits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  footerBits.join(' · '),
                  style: careerReportLabelStyle.copyWith(
                    color: careerReportMuted,
                    fontSize: 11.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension CampusCareerReportTimelineRows on CampusCareerReportData {
  Widget buildTimelineRow(
      BuildContext context, CareerReportTimelineEntry entry) {
    final tr = context.choose;
    if (entry.kind == CareerReportEntryKind.grade) {
      final passed = (entry.score ?? 0) >= 60;
      final accent =
          entry.highlight || !passed ? careerReportCrimson : careerReportStudyBlue;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3, right: 8),
                child: Icon(
                  entry.icon,
                  size: 14.5,
                  color: accent.withValues(alpha: 0.85),
                ),
              ),
              Expanded(
                child: Text(
                  entry.title,
                  style: careerReportTitleStyle.copyWith(
                    fontSize: 14.8,
                    color: careerReportInk,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              gradePill(
                context,
                entry.score ?? 0,
                highlighted: entry.highlight,
                passed: passed,
              ),
            ],
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(left: 22.5),
            child: Text(
              [
                if (entry.courseCode != null) entry.courseCode!,
                if (entry.credits != null && entry.credits! > 0)
                  tr('${entry.credits} cr', '${entry.credits} 学分'),
                if (entry.subtitle != null) entry.subtitle!,
              ].join(' · '),
              style: careerReportLabelStyle.copyWith(
                color: careerReportMuted,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      );
    }

    final accent = entry.highlight ? careerReportCrimson : entry.accent;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3, right: 8),
          child: Icon(
            entry.icon,
            size: 15,
            color: accent.withValues(alpha: 0.82),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.dateTag != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    entry.dateTag!,
                    style: careerReportLabelStyle.copyWith(
                      color: careerReportCrimsonDeep,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              Text(
                entry.title,
                style: entry.useTitleFont
                    ? careerReportTitleStyle.copyWith(
                        fontSize: 14.5, color: careerReportInk)
                    : careerReportActionStyle.copyWith(fontSize: 14),
              ),
              if (entry.subtitle != null || entry.badge != null) ...[
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (entry.subtitle != null)
                      Text(
                        entry.subtitle!,
                        style: careerReportLabelStyle.copyWith(
                          color: careerReportMuted,
                          fontSize: 12,
                        ),
                      ),
                    if (entry.badge != null)
                      Text(
                        entry.badge!,
                        style: careerReportLabelStyle.copyWith(
                          color: entry.highlight
                              ? careerReportCrimsonDeep
                              : careerReportForestDeep,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
