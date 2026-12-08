part of 'campus_dialogue_overlay.dart';

class _UnlockStarsPainter extends CustomPainter {
  const _UnlockStarsPainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final burst = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - Curves.easeInQuad.transform(progress)).clamp(0.0, 1.0);
    if (fade <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [seafoam, eventGold, accent];
    const angles = [-2.55, -1.75, -0.75, 0.35, 1.45, 2.55];
    for (var i = 0; i < angles.length; i++) {
      final angle = angles[i];
      final dist = (10.0 + (i.isEven ? 11.0 : 7.5)) * burst;
      final pos =
          center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final r = (i.isEven ? 4.4 : 3.2) * (0.75 + 0.35 * (1.0 - progress));
      final star = Path()
        ..moveTo(pos.dx, pos.dy - r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - r)
        ..close();
      canvas.drawPath(
        star,
        Paint()
          ..color = colors[i % colors.length].withValues(alpha: fade * 0.92),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _UnlockStarsPainter old) =>
      old.progress != progress || old.accent != accent;
}

class _LootDropJuiceCard extends StatefulWidget {
  const _LootDropJuiceCard({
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
  State<_LootDropJuiceCard> createState() => _LootDropJuiceCardState();
}

class _LootDropJuiceCardState extends State<_LootDropJuiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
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
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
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
      old.clock != clock || old.rarity != rarity || old.seed != seed;
}

class _SparkBurstBadge extends StatefulWidget {
  const _SparkBurstBadge(
      {super.key, required this.label, required this.accent, this.onTap});

  final String label;
  final Color accent;
  final VoidCallback? onTap;

  @override
  State<_SparkBurstBadge> createState() => _SparkBurstBadgeState();
}

class _SparkBurstBadgeState extends State<_SparkBurstBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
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
    final reduced = MediaQuery.disableAnimationsOf(context);
    final pill = Semantics(
      label: widget.onTap == null
          ? widget.label
          : '${widget.label} · ${context.choose('Show breakdown', '查看倍率拆解')}',
      button: widget.onTap == null ? null : true,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: _SettlementTag(
            fill: sparkMist,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 14, color: widget.accent),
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
    if (reduced) return pill;
    return AnimatedBuilder(
      animation: _fx,
      builder: (context, child) {
        final popT = (_fx.value / 0.36).clamp(0.0, 1.0);
        final scale = 0.80 + 0.20 * Curves.easeOutBack.transform(popT);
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
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final fade = (1.0 - Curves.easeInQuad.transform(t)).clamp(0.0, 1.0);
    final burst = Curves.easeOutCubic.transform(t);
    final center = Offset(size.width * 0.5, size.height * 0.45);
    for (var i = 0; i < 10; i++) {
      final angle = (i / 10) * math.pi * 2;
      final r1 = (size.width * 0.34 + 6) * burst;
      final r2 = r1 + 7.5 * (1.0 - t * 0.4);
      final p1 =
          center + Offset(math.cos(angle) * r1, math.sin(angle) * (r1 * 0.45));
      final p2 =
          center + Offset(math.cos(angle) * r2, math.sin(angle) * (r2 * 0.45));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = accent.withValues(alpha: fade * .9)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkRaysPainter old) =>
      old.clock != clock || old.accent != accent;
}

/// A settlement supplies its own resting mood; animation lives in the shared portrait.
class _AnimatedOutcomePortrait extends StatelessWidget {
  const _AnimatedOutcomePortrait({
    super.key,
    required this.size,
    required this.appearance,
    required this.expression,
    required this.outcome,
  });

  final double size;
  final CampusAppearance appearance;
  final CampusExpression expression;
  final DialogueRiskOutcome? outcome;

  @override
  Widget build(BuildContext context) {
    final look = appearance.look;
    final failure = _isFailureMood(outcome, expression);
    final mood = CampusPortraitMood.fromExpression(expression);
    final hasOutcomeMood = failure
        ? switch (mood) {
            CampusPortraitMood.sad || CampusPortraitMood.tired ||
            CampusPortraitMood.angry || CampusPortraitMood.surprised => true,
            _ => false,
          }
        : switch (mood) {
            CampusPortraitMood.smile || CampusPortraitMood.openSmile ||
            CampusPortraitMood.joy => true,
            _ => false,
          };
    final baseFrame = hasOutcomeMood
        ? campusReactionFrame(look, expression)
        : failure
            ? look.frameForMood(CampusPortraitMood.sad)
            : look.welcomeSmileFrame;
    return CampusHalfPortrait(
      key: ValueKey(('settlement-portrait', outcome, expression)),
      size: size,
      resultHeight: size,
      appearance: appearance,
      baseFrame: baseFrame,
      cheerful: !failure,
      variationFrames: failure
          ? [
              look.frameForMood(CampusPortraitMood.sad),
              look.frameForMood(CampusPortraitMood.tired),
            ]
          : look.happyPortraitFrames.toList(),
      hitKey: const ValueKey('dialogue-outcome-portrait-head-hit'),
    );
  }
}
