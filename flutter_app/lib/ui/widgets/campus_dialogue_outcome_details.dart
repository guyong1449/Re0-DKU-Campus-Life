part of 'campus_dialogue_overlay.dart';

class _SettlementBuffChip extends StatelessWidget {
  const _SettlementBuffChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => _SettlementTag(
        margin: const EdgeInsets.only(bottom: 6),
        fill: sparkMist,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
}

class _StaggeredSettlementReveal extends StatelessWidget {
  const _StaggeredSettlementReveal({
    required this.delayMs,
    required this.child,
  });

  final int delayMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) return child;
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

class _OutcomeStateBar extends StatelessWidget {
  const _OutcomeStateBar({required this.outcome});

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
      DialogueRiskOutcome.success => context.choose('Success', '成功'),
      DialogueRiskOutcome.nearMiss => context.choose('Close call', '险胜'),
      DialogueRiskOutcome.miss => context.choose('Missed', '失手'),
      null => context.choose('Completed', '已完成'),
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

({double opacity, double scale, double dx, double dy}) _outcomeCardVisual(
    DialogueRiskOutcome? outcome, double progress) {
  final reveal = Curves.easeOutCubic.transform(progress);
  final shake = switch (outcome) {
    DialogueRiskOutcome.nearMiss => 1.2,
    DialogueRiskOutcome.miss => 2.0,
    _ => 0.0,
  };
  return (
    opacity: reveal,
    scale: 1 +
        (outcome == DialogueRiskOutcome.success ? .012 : 0) *
            math.sin(progress * math.pi),
    dx: math.sin(progress * math.pi * 6) * shake * (1 - progress),
    dy: 4 * (1 - reveal),
  );
}

class _OutcomeDeltaPills extends StatelessWidget {
  const _OutcomeDeltaPills({
    required this.changes,
    this.includeWrapperKey = true,
  });

  final Map<String, int> changes;
  final bool includeWrapperKey;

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
          _StaggeredSettlementReveal(
            delayMs: i * 55,
            child: _OutcomeDeltaPill(
              key: ValueKey('dialogue-delta-${entry.key}'),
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
class _SettlementTag extends StatelessWidget {
  const _SettlementTag({
    super.key,
    required this.fill,
    required this.child,
    this.margin,
  });

  final Color fill;
  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xffa5cbed)),
        ),
        child: child,
      );
}

class _OutcomeDeltaPill extends StatelessWidget {
  const _OutcomeDeltaPill({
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
    final fill = campusStatFill(stat);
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
        child: _SettlementTag(
          fill: fill,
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
