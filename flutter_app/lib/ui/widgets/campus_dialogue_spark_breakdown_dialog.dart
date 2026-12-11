import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_spark_engine.dart';
import '../../domain/models/campus_spark_context.dart';
import '../language.dart';
import '../theme.dart';

class CampusSparkHintBanner extends StatelessWidget {
  const CampusSparkHintBanner({
    super.key,
    required this.text,
    this.onTap,
  });

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: sparkMist.withValues(alpha: .62),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sparkAccent.withValues(alpha: .32)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            size: 15,
            color: sparkAccent,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: gameInk,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.35,
              ),
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: sparkAccent,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

String _sparkGainStatLabel(BuildContext context, String stat) => switch (stat) {
      'academic' => context.choose('Academic', '学业'),
      'tech' || 'skill' => context.choose('Skill', '技能'),
      'social' => context.choose('Social', '人际'),
      'money' => context.choose('Money', '金钱'),
      'affinity' => context.choose('Affinity', '好感'),
      'energy' => context.choose('Energy', '精力'),
      _ => CampusFallbackPolicy.failMissingConfig(
          'spark_breakdown',
          'Unknown spark gain stat key "$stat".',
        ),
    };

String _sparkGainDeltaLabel(String stat, int base, int boosted) {
  final prefix = stat == 'money' ? '+¥' : '+';
  return '$prefix$base → $prefix$boosted';
}

Future<void> showCampusSparkBreakdownDialog(
  BuildContext context,
  CampusSparkBreakdown breakdown, {
  Map<String, (int, int)> sparkGains = const {},
}) {
  String factor(double value) => CampusSparkEngine.sparkMultiplierLabel(value);
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-spark-breakdown-dialog'),
      scrollable: true,
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Text(
        dialog.choose('${CampusTerms.spark} breakdown', '${CampusTerms.spark} 拆解'),
        style: campusHeading.copyWith(color: sparkAccent, fontSize: 17),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, source) in breakdown.sources.indexed)
            if (source.amount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(dialog.choose(source.en, source.zh))),
                    const SizedBox(width: 12),
                    Text(index == 0
                        ? '×${factor(source.amount)}'
                        : '+${factor(source.amount)}×'),
                  ],
                ),
              ),
          const Divider(color: cardLine),
          Row(
            children: [
              Expanded(child: Text(dialog.choose('Total', '总计'))),
              const SizedBox(width: 12),
              Text(
                '×${factor(breakdown.totalMultiplier)}',
                key: const ValueKey('campus-spark-breakdown-total'),
                style: const TextStyle(
                  color: sparkAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (sparkGains.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(color: cardLine),
            const SizedBox(height: 6),
            Text(
              dialog.choose('Boosted gains', '本次放大明细'),
              style: const TextStyle(
                color: softInk,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            for (final entry in sparkGains.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_sparkGainStatLabel(dialog, entry.key)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _sparkGainDeltaLabel(
                        entry.key,
                        entry.value.$1,
                        entry.value.$2,
                      ),
                      style: const TextStyle(
                        color: sparkAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: const Text(CampusTerms.close),
        ),
      ],
    ),
  );
}
