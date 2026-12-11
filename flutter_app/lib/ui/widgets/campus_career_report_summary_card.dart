import 'package:flutter/material.dart';

import '../../domain/models/major_pack.dart';
import '../language.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';

extension CampusCareerReportSummaryCard on CampusCareerReportData {
  Widget buildReportCardBody(
    BuildContext context, {
    required String headlineQuote,
    required String headlineQuoteSource,
    required String narrativeBody,
    required bool isHiddenIf,
  }) {
    final accent = charDeepPrimary;
    final quoteInk = charDeepPrimary;

    if (headlineQuote.isEmpty && narrativeBody.isEmpty) {
      return const SizedBox(height: 6);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headlineQuote.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(12, 2, 0, 2),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: accent.withValues(alpha: 0.55),
                    width: 2,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    headlineQuote,
                    style: careerReportBodyStyle.copyWith(
                      fontSize: context.isChinese ? 15.2 : 14.5,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                      color: quoteInk,
                      height: 1.6,
                      letterSpacing: context.isChinese ? 0.3 : 0.2,
                    ),
                  ),
                  if (headlineQuoteSource.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      headlineQuoteSource,
                      textAlign: TextAlign.right,
                      style: careerReportLabelStyle.copyWith(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w400,
                        color: careerReportMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (narrativeBody.isNotEmpty) const SizedBox(height: 16),
          ],
          if (narrativeBody.isNotEmpty)
            Text(
              narrativeBody,
              style: careerReportBodyStyle.copyWith(
                fontSize: 14.2,
                height: 1.78,
                color: careerReportInk,
              ),
            ),
        ],
      ),
    );
  }

  Widget buildReportCardCutoff(BuildContext context, MajorPack major) {
    return Container(
      key: cardEndKey,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            const Expanded(
              child: SizedBox(
                height: 0.6,
                child: ColoredBox(color: careerReportRule),
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (constraints.maxWidth - 48).clamp(0.0, double.infinity),
              ),
              child: Text(
                'Re:DKU · ${context.gameTitle}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: careerReportLabelStyle.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w400,
                  color: careerReportMuted.withValues(alpha: 0.85),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: SizedBox(
                height: 0.6,
                child: ColoredBox(color: careerReportRule),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
