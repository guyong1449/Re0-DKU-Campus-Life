import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_item.dart';
import '../language.dart';
import 'campus_character_fx_palette.dart';
import 'campus_dialogue_outcome_details.dart';

class CampusDialogueLootDropCard extends StatefulWidget {
  const CampusDialogueLootDropCard({
    super.key,
    required this.rarity,
    required this.surprise,
    required this.seed,
    required this.child,
  });

  final CampusItemRarity rarity;
  final bool surprise;
  final int seed;
  final Widget child;

  @override
  State<CampusDialogueLootDropCard> createState() => _LootDropJuiceCardState();
}

class _LootDropJuiceCardState extends State<CampusDialogueLootDropCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _fx.forward();
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fx,
      builder: (context, child) {
        final popT = (_fx.value / 0.35).clamp(0.0, 1.0);
        final scale = 0.86 + 0.14 * Curves.easeOutBack.transform(popT);
        return Transform.scale(
          scale: scale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _LootBurstPainter(
                        clock: _fx,
                        rarity: widget.rarity,
                        surprise: widget.surprise,
                        seed: widget.seed,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _LootBurstPainter extends CustomPainter {
  _LootBurstPainter({
    required this.clock,
    required this.rarity,
    required this.surprise,
    required this.seed,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final CampusItemRarity rarity;
  final bool surprise;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final fade = (1.0 - Curves.easeInQuad.transform(t)).clamp(0.0, 1.0);
    final burst = Curves.easeOutCubic.transform(t);
    final colors = switch (rarity) {
      CampusItemRarity.epic => const [
          Color(0xff9b72cf),
          Color(0xffffd166),
          Color(0xffff8fa3),
        ],
      CampusItemRarity.rare => const [
          Color(0xff38b287),
          Color(0xffffd166),
          Color(0xff56b4fc),
        ],
      CampusItemRarity.common => const [
          Color(0xff4ea8de),
          Color(0xffffd166),
          Color(0xff6fd6b3),
        ],
    };
    final count = rarity == CampusItemRarity.common && !surprise ? 8 : 14;
    final origin = Offset(22, size.height * 0.45);
    final rng = math.Random(seed);
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.3;
      final dist = (16.0 + rng.nextDouble() * 26.0) * burst;
      final pos = origin +
          Offset(math.cos(angle) * dist * 1.45, math.sin(angle) * dist);
      final c = (surprise && i % 3 == 0)
          ? const Color(0xffffd166)
          : colors[i % colors.length];
      final paint = Paint()..color = c.withValues(alpha: fade * 0.96);
      if (i.isEven) {
        final r = (3.4 + (i % 3) * 1.1) * (0.7 + 0.35 * (1 - t));
        drawCampusFxStar(canvas, pos, r, paint);
      } else {
        canvas.drawCircle(pos, 2.3 + (i % 2) * 0.9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LootBurstPainter old) =>
      old.clock != clock ||
      old.rarity != rarity ||
      old.surprise != surprise ||
      old.seed != seed;
}

class CampusDialogueSparkBurstBadge extends StatefulWidget {
  const CampusDialogueSparkBurstBadge({
    super.key,
    required this.label,
    this.semanticLabel,
    required this.accent,
    this.onTap,
  });

  final String label;
  final String? semanticLabel;
  final Color accent;
  final VoidCallback? onTap;

  @override
  State<CampusDialogueSparkBurstBadge> createState() => _SparkBurstBadgeState();
}

class _SparkBurstBadgeState extends State<CampusDialogueSparkBurstBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    _fx.forward();
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accessibleLabel = widget.semanticLabel ?? widget.label;
    final pill = Semantics(
      label: widget.onTap == null
          ? accessibleLabel
          : '$accessibleLabel · ${context.choose('Show breakdown', '查看拆解')}',
      button: widget.onTap == null ? null : true,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: CampusDialogueSettlementTag.stat(
            stat: 'spark',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 14.5, color: widget.accent),
                const SizedBox(width: 4),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (widget.onTap != null) ...[
                  const SizedBox(width: 3),
                  Icon(Icons.expand_more_rounded, size: 13, color: widget.accent),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: _fx,
      builder: (context, child) {
        final popT = (_fx.value / 0.36).clamp(0.0, 1.0);
        final scale = 0.78 + 0.22 * Curves.easeOutBack.transform(popT);
        return Transform.scale(
          scale: scale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                        painter: _SparkRaysPainter(_fx, widget.accent)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: pill,
    );
  }
}

class _SparkRaysPainter extends CustomPainter {
  _SparkRaysPainter(this.clock, this.accent) : super(repaint: clock);
  final Color accent;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = clock.value.clamp(0.0, 1.0);
    final burstFade = t > 0 && t < 1
        ? (1.0 - Curves.easeInQuad.transform(t)).clamp(0.0, 1.0)
        : 0.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(11)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25 + burstFade * 1.15
        ..color = accent.withValues(alpha: 0.42 + burstFade * 0.54),
    );
    if (t <= 0 || t >= 1) return;
    final burst = Curves.easeOutCubic.transform(t);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(4.5 * burst),
        const Radius.circular(13),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * (1.0 - t * 0.5)
        ..color = const Color(0xffffd166).withValues(alpha: burstFade * 0.72),
    );
    final center = Offset(size.width * 0.5, size.height * 0.48);
    for (var i = 0; i < 12; i++) {
      final angle = (i / 12) * math.pi * 2;
      final r1 = (size.width * 0.34 + 5.5) * burst;
      final r2 = r1 + (i.isEven ? 9.5 : 6.5) * (1.0 - t * 0.38);
      final p1 =
          center + Offset(math.cos(angle) * r1, math.sin(angle) * (r1 * 0.46));
      final p2 =
          center + Offset(math.cos(angle) * r2, math.sin(angle) * (r2 * 0.46));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = (i.isEven ? accent : const Color(0xffffd166))
              .withValues(alpha: burstFade * .94)
          ..strokeWidth = i.isEven ? 2.2 : 1.7
          ..strokeCap = StrokeCap.round,
      );
      if (i % 3 == 0) {
        drawCampusFxStar(
          canvas,
          p2,
          (3.2 + (i % 2) * 1.1) * (0.75 + 0.3 * (1.0 - t)),
          Paint()
            ..color = const Color(0xffffd166).withValues(alpha: burstFade * .95),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparkRaysPainter old) =>
      old.clock != clock || old.accent != accent;
}
