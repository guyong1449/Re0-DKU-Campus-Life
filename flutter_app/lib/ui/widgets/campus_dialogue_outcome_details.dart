import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

class CampusDialogueSettlementBuffChip extends StatelessWidget {
  const CampusDialogueSettlementBuffChip({
    super.key,
    required this.label,
    required this.icon,
    required this.stat,
    this.content,
  });

  final String label;
  final IconData icon;
  final String stat;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final color = campusStatInk(stat);
    final inner = content ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  style: TextStyle(
                      color: color, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
          ],
        );
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        excludeSemantics: content != null,
        child: CampusDialogueSettlementTag.stat(
          margin: const EdgeInsets.only(bottom: 6),
          stat: stat,
          child: inner,
        ),
      ),
    );
  }
}

class CampusDialogueSettlementReveal extends StatelessWidget {
  const CampusDialogueSettlementReveal({
    super.key,
    required this.delayMs,
    required this.child,
  });

  final int delayMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const animMs = 145;
    final delay = math.min(delayMs, 35);
    final totalMs = delay + animMs;
    final start = delay / totalMs;
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: totalMs),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        final t = ((value - start) / (1 - start)).clamp(0.0, 1.0);
        final pop = Curves.easeOutBack.transform(t);
        final fade = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - fade)),
            child: Transform.scale(
              scale: .92 + .08 * pop,
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class CampusDialogueOutcomeStateBar extends StatelessWidget {
  const CampusDialogueOutcomeStateBar({
    super.key,
    required this.outcome,
  });

  final DialogueRiskOutcome? outcome;

  @override
  Widget build(BuildContext context) {
    final ink = switch (outcome) {
      DialogueRiskOutcome.success => seafoam,
      DialogueRiskOutcome.nearMiss => energyAccent,
      DialogueRiskOutcome.miss => alert,
      null => seafoam,
    };
    final label = switch (outcome) {
      DialogueRiskOutcome.success => CampusTerms.success,
      DialogueRiskOutcome.nearMiss => CampusTerms.closeCall,
      DialogueRiskOutcome.miss => CampusTerms.missed,
      null => CampusTerms.completed,
    };
    return Row(
      key: const ValueKey('dialogue-outcome-state'),
      children: [
        Container(
          width: 28,
          height: 4,
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            color: ink,
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class CampusDialogueOutcomeDeltaPills extends StatelessWidget {
  const CampusDialogueOutcomeDeltaPills({
    super.key,
    required this.changes,
    this.includeWrapperKey = true,
    this.keyPrefix = 'dialogue-delta',
  });

  final Map<String, int> changes;
  final bool includeWrapperKey;
  final String keyPrefix;

  static String statLabel(BuildContext context, String stat, int value) {
    final amount = value > 0 ? '+$value' : '$value';
    if (stat == 'money') return value > 0 ? '+¥$value' : '-¥${value.abs()}';
    final mark = CampusStatMark.forKey(stat);
    final name = mark != null
        ? context.choose(mark.en, mark.zh)
        : stat == 'affinity'
            ? context.choose('Affinity', '好感')
            : stat;
    return '$amount $name';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      key: includeWrapperKey ? const ValueKey('dialogue-outcome-deltas') : null,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (i, entry) in changes.entries.indexed)
          CampusDialogueSettlementReveal(
            delayMs: i * 55,
            child: CampusDialogueOutcomeDeltaPill(
              key: ValueKey('$keyPrefix-${entry.key}'),
              label: statLabel(context, entry.key, entry.value),
              stat: entry.key,
              value: entry.value,
            ),
          ),
      ],
    );
  }
}

/// Shared frame for settlement attributes, Spark, affinity, and buffs.
class CampusDialogueSettlementTag extends StatelessWidget {
  const CampusDialogueSettlementTag({
    super.key,
    required this.style,
    required this.child,
    this.margin,
  });

  CampusDialogueSettlementTag.stat({
    super.key,
    required String stat,
    required this.child,
    this.margin,
  }) : style = CampusTagStyle.stat(stat);

  final CampusTagStyle style;
  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) => CampusTag(
        style: style,
        margin: margin,
        child: child,
      );
}

class CampusDialogueOutcomeDeltaPill extends StatelessWidget {
  const CampusDialogueOutcomeDeltaPill({
    super.key,
    required this.label,
    required this.stat,
    required this.value,
    this.beforeValue,
    this.displayText,
  });

  final String label;
  final String stat;
  final int value;
  final int? beforeValue;
  final String? displayText;

  @override
  Widget build(BuildContext context) {
    final accent = campusStatInk(stat);
    final mark = CampusStatMark.forKey(stat);
    final amountText = displayText ??
        (beforeValue != null
            ? (stat == 'money'
                ? (value > 0
                    ? '¥$beforeValue + $value'
                    : '¥$beforeValue − ${value.abs()}')
                : (value > 0
                    ? '$beforeValue + $value'
                    : '$beforeValue − ${value.abs()}'))
            : (stat == 'money'
                ? (value > 0 ? '+¥$value' : '−¥${value.abs()}')
                : (value > 0 ? '+$value' : '−${value.abs()}')));
    final iconData = mark?.icon;
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: CampusDialogueSettlementTag.stat(
          stat: stat,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconData != null) ...[
                Icon(iconData, size: 13.5, color: accent),
                const SizedBox(width: 4),
              ],
              Text(
                mark != null ? amountText : label,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
