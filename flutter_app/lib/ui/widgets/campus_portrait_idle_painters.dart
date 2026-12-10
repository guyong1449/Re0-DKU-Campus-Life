part of 'campus_portrait.dart';

class _PortraitIdleBackdropPainter extends CustomPainter {
  _PortraitIdleBackdropPainter({
    required this.clock,
    required this.tapClock,
    required this.tapActive,
    required this.tapSeed,
    required this.look,
    required this.appearance,
    this.exportFxSeed,
  }) : super(repaint: Listenable.merge([clock, tapClock]));

  final AnimationController clock;
  final Animation<double> tapClock;
  final bool tapActive;
  final int tapSeed;
  final CampusPortraitLook look;
  final CampusAppearance appearance;
  final int? exportFxSeed;

  ({double progress, double fade, int variant, int seed})? _activeWindow(
      int ms) {
    final effectTime = ms % (4 * campusPortraitIdleCycleMs);
    final cycle = effectTime ~/ campusPortraitIdleCycleMs;

    ({double progress, double fade, int variant, int seed})? eval(
      double t,
      double startMs,
      double endMs,
      int slot,
      double scale,
    ) {
      if (t < startMs || t > endMs) return null;
      final u = ((t - startMs) / (endMs - startMs)).clamp(0.0, 1.0);
      final easeIn = Curves.easeOutCubic.transform((u / 0.22).clamp(0.0, 1.0));
      final easeOut = 1.0 -
          Curves.easeInCubic.transform(((u - 0.56) / 0.44).clamp(0.0, 1.0));
      final fade = (easeIn * easeOut * scale).clamp(0.0, 1.0);
      if (fade <= 0.01) return null;
      final seed = (cycle + 1) * 131 + slot * 37 + look.index * 17;
      final variant = (seed ^ (seed >> 2)) % 4;
      return (progress: u, fade: fade, variant: variant, seed: seed);
    }

    if (effectTime < campusPortraitIdleCycleMs) {
      final greeting = eval(effectTime.toDouble(), 0, 2800, 0, 0.92);
      if (greeting != null) return greeting;
    }
    final window = _portraitExpressionWindow(look, ms);
    if (window == null) return null;
    final start = window.start.toDouble();
    final slot = _idleLooksWithoutBlink.containsKey(look) ? window.beat % 2 : 1;
    return eval(ms.toDouble(), start, window.end.toDouble(), slot + 1,
        slot == 0 ? .75 : 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    ({double progress, double fade, int variant, int seed})? win;
    if (exportFxSeed != null) {
      final seed = exportFxSeed!;
      win = (
        progress: 0.42,
        fade: 0.92,
        variant: (seed ^ (seed >> 2)) % 4,
        seed: seed,
      );
    } else if (tapActive) {
      final u = tapClock.value.clamp(0.0, 1.0);
      if (u > 0.0 && u < 1.0) {
        final easeIn =
            Curves.easeOutCubic.transform((u / 0.22).clamp(0.0, 1.0));
        final easeOut = 1.0 -
            Curves.easeInCubic.transform(((u - 0.56) / 0.44).clamp(0.0, 1.0));
        final fade = (easeIn * easeOut).clamp(0.0, 1.0);
        if (fade > 0.01) {
          final seed = tapSeed * 131 + look.index * 17 + 7;
          win = (
            progress: u,
            fade: fade,
            variant: (seed ^ (seed >> 2)) % 4,
            seed: seed,
          );
        }
      }
    }
    win ??= _activeWindow(clock.lastElapsedDuration?.inMilliseconds ?? 0);
    if (win == null) return;

    final u = win.progress;
    final fade = win.fade;
    final scatter = Curves.easeOutCubic.transform(u);
    final colors = campusAppearanceFxTriad(appearance);
    final center = Offset(size.width * 0.50, size.height * 0.36);
    final rng = math.Random(win.seed);

    // Keep idle backdrop strictly in the upper half (never spilling below chest).
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
          -size.width, -size.height, size.width * 2, size.height * 0.80),
    );
    try {
      // Crisp-edged light pastel disc: center more opaque -> outer edge gently
      // translucent with a subtle analogous tint shift, stopping at a clear edge.
      final discR = size.width * (0.34 + 0.06 * scatter);
      final innerTint = Color.lerp(Colors.white, colors[0], 0.36)!;
      final edgeTint = Color.lerp(Colors.white, colors[1], 0.30)!;
      canvas.drawCircle(
        center,
        discR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              innerTint.withValues(alpha: 0.26 * fade),
              Color.lerp(innerTint, edgeTint, 0.55)!
                  .withValues(alpha: 0.16 * fade),
              edgeTint.withValues(alpha: 0.08 * fade),
            ],
            stops: const [0.0, 0.62, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: discR)),
      );
      canvas.drawCircle(
        center,
        discR,
        Paint()
          ..color = colors[0].withValues(alpha: 0.22 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

      ({double u, double fade})? stagger(int i, int total) {
        final start = total <= 1 ? 0.06 : 0.04 + (i / (total - 1)) * 0.28;
        const span = 0.64;
        final raw = (u - start) / span;
        if (raw <= 0.0 || raw >= 1.0) return null;
        final iu = raw.clamp(0.0, 1.0);
        final iIn = Curves.easeOutSine.transform((iu / 0.26).clamp(0.0, 1.0));
        final iOut = 1.0 -
            Curves.easeInCubic.transform(((iu - 0.52) / 0.48).clamp(0.0, 1.0));
        final iFade = (iIn * iOut * fade).clamp(0.0, 1.0);
        if (iFade <= 0.01) return null;
        return (u: iu, fade: iFade);
      }

      switch (win.variant) {
        case 0:
          // Larger, staggered stars mixed with soft music notes & sparkle dots
          const count = 8;
          for (var i = 0; i < count; i++) {
            final angle = -math.pi * 1.04 +
                i * (math.pi * 1.14 / (count - 1)) +
                (rng.nextDouble() - 0.5) * 0.20;
            final distExtra = 0.22 + rng.nextDouble() * 0.20;
            final starBase = 7.0 + rng.nextDouble() * 4.2;
            final c = colors[(i + rng.nextInt(3)) % colors.length];
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final dist = size.width * (0.29 + distExtra * drift);
            final pos = center +
                Offset(
                  math.cos(angle) * dist,
                  math.sin(angle) * dist * 0.88 - drift * 10,
                );
            if (i == 2 || i == 6) {
              drawCampusFxNote(
                canvas,
                pos,
                8.2 + (i % 2) * 1.6,
                c.withValues(alpha: 0.60 * item.fade),
              );
            } else if (i == 4) {
              canvas.drawCircle(
                pos,
                4.2 + drift * 1.4,
                Paint()
                  ..color = c.withValues(alpha: 0.50 * item.fade)
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.6,
              );
            } else {
              drawCampusFxStar(
                canvas,
                pos,
                starBase * (0.86 + 0.22 * item.fade),
                Paint()..color = c.withValues(alpha: 0.64 * item.fade),
              );
            }
          }
        case 1:
          // Drifting varied petals interleaved with twinkling stars & bubbles
          const count = 8;
          for (var i = 0; i < count; i++) {
            final side = i.isEven ? -1.0 : 1.0;
            final spreadBase = 0.24 + rng.nextDouble() * 0.30;
            final yStart = -0.34 + rng.nextDouble() * 0.28;
            final yFall = 15 + rng.nextDouble() * 12;
            final rotSpeed = 1.4 + rng.nextDouble() * 1.0;
            final petalScale = 0.88 + rng.nextDouble() * 0.36;
            final c = colors[(i + 1) % colors.length];
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final pos = center +
                Offset(
                  side * size.width * spreadBase * drift +
                      math.sin(item.u * math.pi * 2 + i) * 4.5,
                  size.height * yStart + drift * yFall,
                );
            if (i == 1 || i == 5) {
              drawCampusFxStar(
                canvas,
                pos,
                6.8 + (i % 2) * 2.2,
                Paint()..color = c.withValues(alpha: 0.62 * item.fade),
              );
            } else if (i == 6) {
              drawCampusFxNote(
                canvas,
                pos,
                8.4,
                c.withValues(alpha: 0.56 * item.fade),
              );
            } else {
              canvas.save();
              canvas.translate(pos.dx, pos.dy);
              canvas.rotate(item.u * rotSpeed * side + i);
              canvas.drawOval(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: 13.0 * petalScale,
                  height: 6.6 * petalScale,
                ),
                Paint()..color = c.withValues(alpha: 0.60 * item.fade),
              );
              canvas.restore();
            }
          }
        case 2:
          // Layered bubbles mixed with bright stars & floating hearts
          const count = 8;
          for (var i = 0; i < count; i++) {
            final angle = -math.pi * 1.02 +
                i * (math.pi * 1.10 / (count - 1)) +
                (rng.nextDouble() - 0.5) * 0.22;
            final distExtra = 0.24 + rng.nextDouble() * 0.18;
            final rBase = 4.2 + rng.nextDouble() * 3.8;
            final c = colors[i % colors.length];
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final dist = size.width * (0.28 + distExtra * drift);
            final pos = center +
                Offset(
                  math.cos(angle) * dist,
                  math.sin(angle) * dist * 0.86 - drift * (11 + i * 1.4),
                );
            final r = rBase * (0.82 + 0.26 * drift);
            if (i == 1 || i == 6) {
              drawCampusFxStar(
                canvas,
                pos,
                7.2 + (i % 2) * 2.0,
                Paint()..color = c.withValues(alpha: 0.62 * item.fade),
              );
            } else if (i == 4) {
              drawCampusFxHeart(
                canvas,
                pos,
                6.2,
                Paint()..color = c.withValues(alpha: 0.58 * item.fade),
              );
            } else if (i == 2 || i == 5) {
              canvas.drawCircle(
                pos,
                r,
                Paint()
                  ..color = c.withValues(alpha: 0.52 * item.fade)
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.6,
              );
            } else {
              canvas.drawCircle(
                pos,
                r,
                Paint()..color = c.withValues(alpha: 0.48 * item.fade),
              );
            }
          }
        default:
          // Expanding ring + staggered larger music notes interleaved with stars & petals
          final ringT = Curves.easeOutCubic.transform(u);
          canvas.drawCircle(
            center,
            size.width * (0.34 + 0.25 * ringT),
            Paint()
              ..color =
                  colors[1].withValues(alpha: 0.26 * fade * (1 - ringT * 0.45))
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
          const count = 7;
          for (var i = 0; i < count; i++) {
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final side = i.isEven ? -1.0 : 1.0;
            final spread = 0.28 + (i % 3) * 0.08 + 0.16 * drift;
            final yBase = -0.28 + (i % 4) * 0.11;
            final pos = center +
                Offset(
                  side * size.width * spread +
                      math.sin(item.u * math.pi * 1.6 + i) * 3.5,
                  size.height * yBase - drift * (13 + (i % 3) * 4),
                );
            final c = colors[(i + 1) % colors.length];
            if (i == 1 || i == 4) {
              drawCampusFxStar(
                canvas,
                pos,
                7.6 + (i % 2) * 2.2,
                Paint()..color = c.withValues(alpha: 0.64 * item.fade),
              );
            } else if (i == 5) {
              canvas.save();
              canvas.translate(pos.dx, pos.dy);
              canvas.rotate(item.u * 1.8 * side + i);
              canvas.drawOval(
                const Rect.fromLTWH(-6.4, -3.2, 12.8, 6.4),
                Paint()..color = c.withValues(alpha: 0.56 * item.fade),
              );
              canvas.restore();
            } else {
              drawCampusFxNote(
                canvas,
                pos,
                8.4 + (i % 3) * 1.4,
                c.withValues(alpha: 0.64 * item.fade),
              );
            }
          }
      }
    } finally {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PortraitIdleBackdropPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.appearance != appearance ||
      oldDelegate.tapActive != tapActive ||
      oldDelegate.tapSeed != tapSeed ||
      oldDelegate.exportFxSeed != exportFxSeed;
}
