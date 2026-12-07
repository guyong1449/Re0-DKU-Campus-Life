import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';

/// Shared multi-preset character FX styles so every character can randomly
/// trigger varied firework, off-center tree-ring, petal, bubble, star, and dot bursts.
enum CampusFxPreset {
  treeRings,
  fireworkBurst,
  confettiPetals,
  bubblePop,
  ribbonArcs,
  heartsFloat,
  musicNotes,
  mixedFestival,
}

/// Harmonized analogous-hue flat 2D anime FX palette per character look:
/// [0] main body tone (matches hair/outfit hue family)
/// [1] cool/warm neighboring analogous accent (±25°–40° hue shift)
/// [2] opposite neighboring analogous accent (for rich non-monochrome variety)
/// [3] luminous soft sparkle highlight
List<Color> campusCharacterFxTriad(CampusPortraitLook look) => switch (look) {
      // Orchid-pink + lavender-violet + warm peach-coral + butter-gold
      CampusPortraitLook.f20 ||
      CampusPortraitLook.f03 ||
      CampusPortraitLook.f11 =>
        const [
          Color(0xffe06db8), // Vivid orchid-pink main
          Color(0xff9b72e8), // Soft lavender-violet neighbor
          Color(0xffff9b7a), // Warm peach-coral neighbor
          Color(0xffffd166), // Airy butter-gold sparkle
        ],
      // Terracotta-coral + warm apricot + dusty berry-rose + sunlit cream
      CampusPortraitLook.f01 ||
      CampusPortraitLook.f04 ||
      CampusPortraitLook.f05 =>
        const [
          Color(0xffd97062), // Terracotta-coral main
          Color(0xfff2a65a), // Warm apricot-amber neighbor
          Color(0xffe37da3), // Dusty berry-rose neighbor
          Color(0xffffd685), // Sunlit cream-gold sparkle
        ],
      // Clear azure + fresh aqua-mint + soft periwinkle-iris + ice-cyan
      CampusPortraitLook.f06 ||
      CampusPortraitLook.m01 ||
      CampusPortraitLook.m05 ||
      CampusPortraitLook.m06 ||
      CampusPortraitLook.m15 =>
        const [
          Color(0xff429dff), // Clear azure main
          Color(0xff2ec4b6), // Fresh aqua-mint neighbor
          Color(0xff8474ff), // Soft periwinkle-iris neighbor
          Color(0xff9ce5ff), // Airy ice-cyan highlight
        ],
      // Fresh emerald-mint + sky-turquoise + bright lime-sprout + sunlit lemon
      CampusPortraitLook.f07 ||
      CampusPortraitLook.m09 ||
      CampusPortraitLook.m16 =>
        const [
          Color(0xff38c985), // Fresh emerald-mint main
          Color(0xff36b9d8), // Clear sky-turquoise neighbor
          Color(0xffa7d948), // Bright lime-sprout neighbor
          Color(0xffffc857), // Warm sunlit-lemon sparkle
        ],
      // Vivid periwinkle-indigo + cerulean-blue + orchid-lilac + moonlight
      CampusPortraitLook.m03 ||
      CampusPortraitLook.m07Black ||
      CampusPortraitLook.f09Black =>
        const [
          Color(0xff6f68ff), // Vivid periwinkle-indigo main
          Color(0xff3da9fc), // Bright cerulean-blue neighbor
          Color(0xffc96dd8), // Soft orchid-lilac neighbor
          Color(0xffa6b1ff), // Airy moonlight highlight
        ],
      // Vibrant amber-gold + tangerine-coral + lemon-honey + soft peach
      _ => const [
          Color(0xffffa62b), // Vibrant amber-gold main
          Color(0xffff755c), // Warm tangerine-coral neighbor
          Color(0xfff4d35e), // Bright lemon-honey neighbor
          Color(0xffffb870), // Soft peach-apricot sparkle
        ],
    };

/// Primary hue shade for legacy callers.
HSLColor campusCharacterFxShade(CampusPortraitLook look) =>
    HSLColor.fromColor(campusCharacterFxTriad(look).first);

/// Analogous neighboring-hue tone with crisp visibility for layered anime bursts.
Color campusFxTone(HSLColor base, int index, {double opacity = 1}) {
  final i = index % 4;
  final hueShift = switch (i) {
    0 => 0.0,
    1 => -24.0,
    2 => 26.0,
    _ => 14.0,
  };
  final lightShift = switch (i) {
    0 => 0.0,
    1 => -0.04,
    2 => 0.09,
    _ => 0.04,
  };
  final color = base
      .withHue((base.hue + hueShift) % 360)
      .withLightness((base.lightness + lightShift).clamp(0.36, 0.86))
      .toColor();
  return color.withValues(alpha: (opacity * 0.94).clamp(0.0, 1.0));
}

/// Draws a crisp-edged pastel translucent halo behind a character portrait:
/// - Light pastel solid disc fading gently in translucency toward a defined crisp edge
/// - Subtle analogous tint shift across the disc without Gaussian-blur washes
/// - Clean outer ring accents & scattered sparkles
void drawCampusFxBackdropHalo(
  Canvas canvas, {
  required Offset center,
  required double baseRadius,
  required double t,
  required double bloom,
  required double fade,
  required int seed,
  required Color primary,
  required Color accent,
  Color? highlight,
}) {
  final rng = math.Random(seed * 313 + 7);
  final hi = highlight ?? Color.lerp(const Color(0xfffffbf4), accent, 0.55)!;
  final innerTint = Color.lerp(Colors.white, primary, 0.44)!;
  final edgeTint = Color.lerp(Colors.white, accent, 0.38)!;

  // Crisp-edged light pastel disc: center more opaque -> outer edge translucent,
  // stopping cleanly at a defined edge rather than blurring out to 0.
  final discR = baseRadius * (0.86 + 0.10 * bloom);
  canvas.drawCircle(
    center,
    discR,
    Paint()
      ..shader = RadialGradient(
        colors: [
          innerTint.withValues(alpha: fade * 0.28),
          Color.lerp(innerTint, edgeTint, 0.55)!
              .withValues(alpha: fade * 0.17),
          edgeTint.withValues(alpha: fade * 0.09),
        ],
        stops: const [0.0, 0.62, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: discR)),
  );
  // Single subtle perimeter line on the pastel disc (no stacked outer rings)
  canvas.drawCircle(
    center,
    discR,
    Paint()
      ..color = primary.withValues(alpha: fade * 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1,
  );
  // Keep halo minimal so staggered foreground motifs stay uncluttered.
  final _ = (rng, hi);
}

/// Computes a staggered per-particle progress & fade so motifs emerge gently
/// one after another instead of piling together all at once.
({double u, double fade})? _staggeredItem(double t, int index, int total) {
  final start = 0.12 + (total <= 1 ? 0.0 : (index / (total - 1)) * 0.24);
  const span = 0.60;
  final raw = (t - start) / span;
  if (raw <= 0.0 || raw >= 1.0) return null;
  final u = raw.clamp(0.0, 1.0);
  final fadeIn = Curves.easeOutSine.transform((u / 0.26).clamp(0.0, 1.0));
  final fadeOut =
      1.0 - Curves.easeInCubic.transform(((u - 0.52) / 0.48).clamp(0.0, 1.0));
  final fade = (fadeIn * fadeOut).clamp(0.0, 1.0);
  if (fade <= 0.01) return null;
  return (u: u, fade: fade);
}

/// Draws a full preset firework/aura burst (backdrop or foreground layer).
void drawCampusFxPresetBurst(
  Canvas canvas,
  Size size, {
  required CampusPortraitLook look,
  required CampusFxPreset preset,
  required double t,
  required int seed,
  required bool foreground,
  double scale = 1.0,
  bool mutedBlue = false,
}) {
  if (size.isEmpty || t <= 0 || t >= 1) return;
  final rawColors = campusCharacterFxTriad(look);
  final colors = mutedBlue
      ? [
          for (final c in rawColors)
            HSLColor.fromColor(c)
                .withHue(235)
                .withSaturation(.34)
                .withLightness(.68)
                .toColor(),
        ]
      : rawColors;
  final primary = colors[0];
  final accent = colors[1];
  final highlight = colors[2];
  final rng = math.Random(seed * 997 + preset.index * 53 + (foreground ? 17 : 3));
  final easeIn = Curves.easeOutCubic.transform((t / 0.28).clamp(0.0, 1.0));
  // Silky bell-curve envelope: gentle fade-in -> calm float -> slow dissolve
  // -> brief transparent breath before next cycle (zero abrupt cut).
  final double fade;
  if (t < 0.28) {
    fade = Curves.easeOutSine.transform((t / 0.28).clamp(0.0, 1.0));
  } else if (t < 0.52) {
    fade = 1.0;
  } else if (t < 0.92) {
    fade = 1.0 - Curves.easeInOutCubic.transform(((t - 0.52) / 0.40).clamp(0.0, 1.0));
  } else {
    fade = 0.0;
  }
  if (fade <= 0.002) return;
  final bloom = Curves.easeOutSine.transform(t);
  final center = Offset(size.width * 0.50, size.height * 0.36);
  final unit = math.min(size.width, size.height) * scale;

  // Keep all portrait FX strictly above the character's chest/bottom cutoff.
  canvas.save();
  canvas.clipRect(
    Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height * 0.86),
  );
  try {
    if (mutedBlue) {
      _drawAnimeFailMoodFx(
        canvas,
        size,
        center: center,
        unit: unit,
        t: t,
        bloom: bloom,
        fade: fade,
        seed: seed,
        foreground: foreground,
        scale: scale,
      );
      return;
    }

    if (!foreground) {
      drawCampusFxBackdropHalo(
        canvas,
        center: center,
        baseRadius: unit * (0.28 + 0.05 * bloom),
        t: t,
        bloom: bloom,
        fade: fade,
        seed: seed + preset.index * 19,
        primary: primary,
        accent: accent,
        highlight: highlight,
      );
      return;
    }

    // Foreground festive particles per preset — lightly staggered in the upper
    // arc around the head/shoulders so motifs stay calm and never drop below chest.
    const count = 4;
    switch (preset) {
      case CampusFxPreset.treeRings:
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.02 +
              (i / (count - 1)) * math.pi * 1.04 +
              (rng.nextDouble() - 0.5) * 0.25;
          final distScale = 0.24 + rng.nextDouble() * 0.14;
          final radius = (3.2 + rng.nextDouble() * 1.4) * scale;
          final item = _staggeredItem(t, i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = unit * distScale * (0.55 + 0.45 * drift);
          final pos = center +
              Offset(math.cos(angle) * dist, math.sin(angle) * dist - item.u * 6);
          final c = colors[i % colors.length];
          if (i == 0) {
            canvas.drawCircle(
              pos,
              radius,
              Paint()
                ..color = c.withValues(alpha: item.fade * 0.44)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.3 * scale,
            );
          } else {
            canvas.drawCircle(
              pos,
              radius * 0.65,
              Paint()..color = c.withValues(alpha: item.fade * 0.52),
            );
          }
        }
      case CampusFxPreset.fireworkBurst:
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.02 +
              (i / (count - 1)) * math.pi * 1.04 +
              (rng.nextDouble() - 0.5) * 0.22;
          final r1Base = 0.18 + rng.nextDouble() * 0.05;
          final r2Extra = 0.09 + rng.nextDouble() * 0.06;
          final starR = (3.4 + rng.nextDouble() * 1.4) * scale;
          final item = _staggeredItem(t, i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final r1 = unit * r1Base * drift;
          final r2 = r1 + unit * r2Extra * (1.0 - item.u * 0.35);
          final p1 = center + Offset(math.cos(angle) * r1, math.sin(angle) * r1);
          final p2 = center + Offset(math.cos(angle) * r2, math.sin(angle) * r2);
          final c = colors[i % colors.length];
          canvas.drawLine(
            p1,
            p2,
            Paint()
              ..color = c.withValues(alpha: item.fade * 0.48)
              ..strokeWidth = 1.5 * scale
              ..strokeCap = StrokeCap.round,
          );
          if (i.isEven) {
            drawCampusFxStar(
              canvas,
              p2,
              starR,
              Paint()..color = c.withValues(alpha: item.fade * 0.56),
            );
          } else {
            canvas.drawCircle(
              p2,
              2.2 * scale,
              Paint()..color = c.withValues(alpha: item.fade * 0.52),
            );
          }
        }
      case CampusFxPreset.confettiPetals:
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.02 +
              (i / (count - 1)) * math.pi * 1.04 +
              (rng.nextDouble() - 0.5) * 0.24;
          final distScale = 0.24 + rng.nextDouble() * 0.14;
          final item = _staggeredItem(t, i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = unit * distScale * (0.55 + 0.45 * drift);
          final sway = math.sin(item.u * math.pi * 2 + i) * 3.5 * scale;
          final pos = center +
              Offset(math.cos(angle) * dist + sway,
                  math.sin(angle) * dist + item.u * 4 * scale);
          final c = colors[i % colors.length];
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(item.u * 1.6 + i * 0.9);
          if (i.isEven) {
            canvas.drawOval(
              Rect.fromCenter(
                  center: Offset.zero, width: 6.6 * scale, height: 3.6 * scale),
              Paint()..color = c.withValues(alpha: item.fade * 0.52),
            );
          } else {
            final d = 3.4 * scale;
            final diamond = Path()
              ..moveTo(0, -d)
              ..lineTo(d * 0.72, 0)
              ..lineTo(0, d)
              ..lineTo(-d * 0.72, 0)
              ..close();
            canvas.drawPath(
                diamond, Paint()..color = c.withValues(alpha: item.fade * 0.54));
          }
          canvas.restore();
        }
      case CampusFxPreset.bubblePop:
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.00 +
              (i / (count - 1)) * math.pi * 1.00 +
              (rng.nextDouble() - 0.5) * 0.22;
          final distScale = 0.22 + rng.nextDouble() * 0.14;
          final rBase = (2.8 + rng.nextDouble() * 2.4) * scale;
          final item = _staggeredItem(t, i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = unit * distScale * (0.55 + 0.45 * drift);
          final pos = center +
              Offset(math.cos(angle) * dist,
                  math.sin(angle) * dist - item.u * 8 * scale);
          final r = rBase * (0.78 + 0.24 * drift);
          final c = colors[i % colors.length];
          if (i == 0) {
            canvas.drawCircle(
              pos,
              r,
              Paint()..color = c.withValues(alpha: item.fade * 0.20),
            );
            canvas.drawCircle(
              pos,
              r,
              Paint()
                ..color = c.withValues(alpha: item.fade * 0.46)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.2 * scale,
            );
          } else {
            canvas.drawCircle(
              pos,
              r * 0.68,
              Paint()..color = c.withValues(alpha: item.fade * 0.46),
            );
          }
        }
      case CampusFxPreset.ribbonArcs:
        for (var i = 0; i < 3; i++) {
          final angle = -math.pi * 0.95 +
              (i / 2) * math.pi * 0.90 +
              (rng.nextDouble() - 0.5) * 0.20;
          final distScale = 0.26 + rng.nextDouble() * 0.12;
          final item = _staggeredItem(t, i, 3);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = unit * distScale * (0.60 + 0.40 * drift);
          final pos = center +
              Offset(math.cos(angle) * dist,
                  math.sin(angle) * dist - item.u * 6 * scale);
          drawCampusFxStar(
            canvas,
            pos,
            (3.2 + (i % 2) * 1.0) * scale,
            Paint()
              ..color =
                  colors[i % colors.length].withValues(alpha: item.fade * 0.54),
          );
        }
      case CampusFxPreset.heartsFloat:
        final heartBase =
            campusCharacterFxShade(look).withSaturation(.78).withLightness(.62);
        for (var i = 0; i < 3; i++) {
          final xFrac = 0.22 + i * 0.28 + (rng.nextDouble() - 0.5) * 0.06;
          final yFrac = 0.18 + rng.nextDouble() * 0.18;
          final item = _staggeredItem(t, i, 3);
          if (item == null) continue;
          final sway = math.sin(item.u * math.pi * 1.8 + i * 1.4) * 3.0 * scale;
          final pos = Offset(
            size.width * xFrac + sway,
            size.height * yFrac - item.u * 10 * scale,
          );
          drawCampusFxHeart(
            canvas,
            pos,
            (3.6 + (i % 2) * 1.0) * scale * (0.82 + 0.22 * easeIn),
            Paint()..color = campusFxTone(heartBase, i, opacity: item.fade * .54),
          );
        }
      case CampusFxPreset.musicNotes:
        for (var i = 0; i < 2; i++) {
          final xFrac = 0.24 + i * 0.52 + (rng.nextDouble() - 0.5) * 0.06;
          final yFrac = 0.20 + rng.nextDouble() * 0.16;
          final item = _staggeredItem(t, i, 2);
          if (item == null) continue;
          final sway = math.sin(item.u * math.pi * 1.5 + i * 1.7) * 2.2 * scale;
          final pos = Offset(
            size.width * xFrac + sway,
            size.height * yFrac - item.u * 9 * scale,
          );
          drawCampusFxNote(
            canvas,
            pos,
            (4.4 + (i % 2) * 1.0) * scale,
            colors[i % colors.length].withValues(alpha: item.fade * 0.50),
          );
        }
      case CampusFxPreset.mixedFestival:
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.02 +
              (i / (count - 1)) * math.pi * 1.04 +
              (rng.nextDouble() - 0.5) * 0.24;
          final distScale = 0.24 + rng.nextDouble() * 0.14;
          final item = _staggeredItem(t, i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = unit * distScale * (0.55 + 0.45 * drift);
          final pos = center +
              Offset(math.cos(angle) * dist,
                  math.sin(angle) * dist - item.u * 6 * scale);
          final c = colors[i % colors.length];
          if (i.isEven) {
            drawCampusFxStar(
              canvas,
              pos,
              (3.4 + (i % 2) * 0.8) * scale,
              Paint()..color = c.withValues(alpha: item.fade * 0.54),
            );
          } else {
            canvas.drawCircle(
              pos,
              (2.4 + (i % 2) * 0.8) * scale,
              Paint()..color = c.withValues(alpha: item.fade * 0.50),
            );
          }
        }
    }
  } finally {
    canvas.restore();
  }
}

/// Reusable character FX layer (for settlement portraits).
/// Plays a single calm, staggered preset burst and stops cleanly when [repeat] is false.
class CampusCharacterFxLayer extends StatefulWidget {
  const CampusCharacterFxLayer({
    super.key,
    required this.look,
    this.seed = 0,
    this.scale = 1.0,
    this.mutedBlue = false,
    this.foreground = false,
    this.repeat = false,
    this.duration = const Duration(milliseconds: 2200),
  });

  final CampusPortraitLook look;
  final int seed;
  final double scale;
  final bool mutedBlue;
  final bool foreground;
  final bool repeat;
  final Duration duration;

  @override
  State<CampusCharacterFxLayer> createState() => _CampusCharacterFxLayerState();
}

class _CampusCharacterFxLayerState extends State<CampusCharacterFxLayer>
    with SingleTickerProviderStateMixin {
  static const _cycleSlots = 8;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: widget.repeat ? widget.duration * _cycleSlots : widget.duration,
  );
  bool _playedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        !MediaQuery.disableAnimationsOf(context) && TickerMode.of(context);
    if (!animate) {
      if (_clock.isAnimating) _clock.stop();
      return;
    }
    if (widget.repeat) {
      if (!_clock.isAnimating) _clock.repeat();
    } else if (!_playedOnce) {
      _playedOnce = true;
      _clock.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CampusAmbientFxPainter(
            clock: _clock,
            look: widget.look,
            seed: widget.seed,
            scale: widget.scale,
            mutedBlue: widget.mutedBlue,
            foreground: widget.foreground,
            repeat: widget.repeat,
            reduced: reduced,
            slots: _cycleSlots,
          ),
        ),
      ),
    );
  }
}

class _CampusAmbientFxPainter extends CustomPainter {
  _CampusAmbientFxPainter({
    required this.clock,
    required this.look,
    required this.seed,
    required this.scale,
    required this.mutedBlue,
    required this.foreground,
    required this.repeat,
    required this.reduced,
    required this.slots,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final CampusPortraitLook look;
  final int seed;
  final double scale;
  final bool mutedBlue;
  final bool foreground;
  final bool repeat;
  final bool reduced;
  final int slots;

  void _paintWave(Canvas canvas, Size size, int cycleIndex, double localT) {
    if (localT <= 0.0 || localT >= 1.0) return;
    final rng = math.Random(seed * 71 + cycleIndex * 131 + look.index * 17);
    final preset =
        CampusFxPreset.values[rng.nextInt(CampusFxPreset.values.length)];
    final waveSeed = seed + cycleIndex * 29;
    drawCampusFxPresetBurst(
      canvas,
      size,
      look: look,
      preset: preset,
      t: localT,
      seed: waveSeed,
      foreground: false,
      scale: scale,
      mutedBlue: mutedBlue,
    );
    if (foreground) {
      drawCampusFxPresetBurst(
        canvas,
        size,
        look: look,
        preset: preset,
        t: localT,
        seed: waveSeed,
        foreground: true,
        scale: scale,
        mutedBlue: mutedBlue,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (reduced) {
      _paintWave(canvas, size, 0, 0.36);
      return;
    }
    if (!repeat) {
      _paintWave(canvas, size, 0, clock.value);
      return;
    }
    final pos = clock.value * slots;
    final cycleIndex = pos.floor();
    _paintWave(canvas, size, cycleIndex, pos - cycleIndex);
  }

  @override
  bool shouldRepaint(covariant _CampusAmbientFxPainter old) =>
      old.clock != clock ||
      old.look != look ||
      old.seed != seed ||
      old.scale != scale ||
      old.mutedBlue != mutedBlue ||
      old.foreground != foreground ||
      old.repeat != repeat ||
      old.reduced != reduced ||
      old.slots != slots;
}

/// Dedicated Japanese anime/manga-emoticon fail/miss FX:
/// - Closed soft solid pastel backdrop disc + closed decorative outer ring with saturated diamonds
/// - Animated ramen-noodle wavy gloom squiggles ("泡面扭扭捏捏线条")
/// - Rotating anime dizzy spirals ("日系表情包圈圈 / ぐるぐる"), sweatdrops, and saturated accent marks
void _drawAnimeFailMoodFx(
  Canvas canvas,
  Size size, {
  required Offset center,
  required double unit,
  required double t,
  required double bloom,
  required double fade,
  required int seed,
  required bool foreground,
  required double scale,
}) {
  const softDisc = Color(0xffdce6f8); // Soft closed pastel ice-periwinkle
  const indigo = Color(0xff4d6de3); // Saturated cobalt-indigo
  const violet = Color(0xff8f6ce8); // Vivid analogous lavender-violet
  const aqua = Color(0xff3db5c6); // Saturated cool slate-aqua
  const berry = Color(0xffe86f8c); // Pop accent for cute anime marks
  final palette = [indigo, violet, aqua, berry];
  final rng = math.Random(seed * 613 + (foreground ? 29 : 7));

  if (!foreground) {
    // 1. Closed soft solid pastel circle (no broken arcs, no side bar)
    final discR = unit * (0.52 + 0.16 * bloom);
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            softDisc.withValues(alpha: fade * 0.72),
            const Color(0xffe6e0f8).withValues(alpha: fade * 0.42),
            const Color(0xffe6e0f8).withValues(alpha: 0.0),
          ],
          stops: const [0.45, 0.82, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: discR)),
    );

    // 2. Closed outer decorative ring + saturated diamond/dot pattern around it
    final ringR = unit * (0.56 + 0.18 * bloom);
    canvas.drawCircle(
      center,
      ringR,
      Paint()
        ..color = indigo.withValues(alpha: fade * 0.36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * scale,
    );
    canvas.drawCircle(
      center,
      ringR * 1.13,
      Paint()
        ..color = violet.withValues(alpha: fade * 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3 * scale,
    );
    for (var i = 0; i < 8; i++) {
      final a = (i / 8) * math.pi * 2 + t * 0.35;
      final p = center + Offset(math.cos(a) * ringR, math.sin(a) * ringR);
      final c = palette[i % palette.length];
      if (i.isEven) {
        final d = (3.4 + (i % 3) * 0.7) * scale;
        final diamond = Path()
          ..moveTo(p.dx, p.dy - d)
          ..lineTo(p.dx + d * 0.72, p.dy)
          ..lineTo(p.dx, p.dy + d)
          ..lineTo(p.dx - d * 0.72, p.dy)
          ..close();
        canvas.drawPath(diamond, Paint()..color = c.withValues(alpha: fade * 0.78));
      } else {
        canvas.drawCircle(
          p,
          2.3 * scale,
          Paint()..color = c.withValues(alpha: fade * 0.72),
        );
      }
    }

    // 3. Wavy ramen-noodle gloom squiggle lines drifting downward on both flanks
    for (var i = 0; i < 6; i++) {
      final side = i.isEven ? -1.0 : 1.0;
      final lane = i ~/ 2;
      final startX = center.dx + side * unit * (0.34 + lane * 0.11);
      final startY = center.dy - unit * (0.36 - lane * 0.08) + t * 14 * scale;
      final len = unit * (0.28 + (i % 2) * 0.10);
      drawCampusFxNoodleSquiggle(
        canvas,
        start: Offset(startX, startY),
        length: len,
        amplitude: (3.2 + (i % 2) * 1.2) * scale,
        waves: 3.0 + (i % 2),
        phase: t * math.pi * 4.5 + i * 1.3,
        vertical: true,
        paint: Paint()
          ..color = palette[i % 3].withValues(alpha: fade * 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 * scale
          ..strokeCap = StrokeCap.round,
      );
    }
    return;
  }

  // Foreground: Japanese anime/sticker emoticon accents
  // 1. Rotating anime dizzy spirals (ぐるぐる圈圈)
  final spiralSpots = [
    Offset(size.width * 0.17, size.height * 0.24 - t * 6 * scale),
    Offset(size.width * 0.83, size.height * 0.22 - t * 8 * scale),
    Offset(size.width * 0.22, size.height * 0.64 + t * 5 * scale),
  ];
  for (var i = 0; i < spiralSpots.length; i++) {
    final c = palette[i % palette.length];
    final bob = Offset(math.sin(t * math.pi * 2 + i) * 3.0 * scale, 0);
    drawCampusFxSpiral(
      canvas,
      center: spiralSpots[i] + bob,
      maxRadius: (7.5 + (i % 2) * 2.2) * scale * (0.82 + 0.22 * bloom),
      rotation: t * math.pi * 2.2 * (i.isEven ? 1 : -1) + i,
      paint: Paint()
        ..color = c.withValues(alpha: fade * 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * scale
        ..strokeCap = StrokeCap.round,
    );
  }

  // 2. Cute horizontal/tilted ramen-noodle squiggles (扭扭捏捏波浪纹)
  for (var i = 0; i < 3; i++) {
    final side = i == 1 ? 1.0 : -1.0;
    final pos = Offset(
      center.dx + side * unit * (0.36 + rng.nextDouble() * 0.10),
      size.height * (0.36 + i * 0.16) + math.sin(t * math.pi * 2 + i) * 3 * scale,
    );
    drawCampusFxNoodleSquiggle(
      canvas,
      start: pos,
      length: (18.0 + i * 3.0) * scale,
      amplitude: 2.8 * scale,
      waves: 2.5,
      phase: t * math.pi * 5.0 + i * 1.7,
      vertical: false,
      paint: Paint()
        ..color = palette[(i + 1) % palette.length].withValues(alpha: fade * 0.84)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * scale
        ..strokeCap = StrokeCap.round,
    );
  }

  // 3. Glossy anime sweatdrops sliding gently down
  final dropSpots = [
    Offset(size.width * 0.78, size.height * 0.36 + t * 14 * scale),
    Offset(size.width * 0.24, size.height * 0.42 + t * 11 * scale),
  ];
  for (var i = 0; i < dropSpots.length; i++) {
    drawCampusFxSweatdrop(
      canvas,
      center: dropSpots[i],
      size: (6.4 - i * 1.0) * scale,
      fillColor: const Color(0xff9ce6ff).withValues(alpha: fade * 0.92),
      strokeColor: indigo.withValues(alpha: fade * 0.86),
    );
  }

  // 4. Tiny playful cross-marks & saturated mini-rings
  for (var i = 0; i < 4; i++) {
    final angle = -math.pi * 0.85 + i * 0.58 + (rng.nextDouble() - 0.5) * 0.2;
    final dist = unit * (0.44 + rng.nextDouble() * 0.14) * (0.8 + 0.25 * bloom);
    final pos = center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
    final c = palette[(i + 2) % palette.length];
    if (i.isEven) {
      final r = 3.2 * scale;
      final p = Paint()
        ..color = c.withValues(alpha: fade * 0.85)
        ..strokeWidth = 1.8 * scale
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(pos + Offset(-r, -r), pos + Offset(r, r), p);
      canvas.drawLine(pos + Offset(r, -r), pos + Offset(-r, r), p);
    } else {
      canvas.drawCircle(
        pos,
        3.4 * scale,
        Paint()
          ..color = c.withValues(alpha: fade * 0.80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 * scale,
      );
    }
  }
}

void drawCampusFxSpiral(
  Canvas canvas, {
  required Offset center,
  required double maxRadius,
  required double rotation,
  required Paint paint,
  double turns = 2.35,
}) {
  final path = Path();
  const steps = 42;
  for (var i = 0; i <= steps; i++) {
    final frac = i / steps;
    final angle = rotation + frac * turns * math.pi * 2;
    final r = maxRadius * frac;
    final x = center.dx + math.cos(angle) * r;
    final y = center.dy + math.sin(angle) * r;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  canvas.drawPath(path, paint);
}

void drawCampusFxNoodleSquiggle(
  Canvas canvas, {
  required Offset start,
  required double length,
  required double amplitude,
  required double waves,
  required double phase,
  required bool vertical,
  required Paint paint,
}) {
  final path = Path();
  const steps = 28;
  for (var i = 0; i <= steps; i++) {
    final frac = i / steps;
    final primary = frac * length;
    final wiggle = math.sin(frac * waves * math.pi * 2 + phase) * amplitude;
    final x = vertical ? start.dx + wiggle : start.dx + primary - length * 0.5;
    final y = vertical ? start.dy + primary : start.dy + wiggle;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  canvas.drawPath(path, paint);
}

void drawCampusFxSweatdrop(
  Canvas canvas, {
  required Offset center,
  required double size,
  required Color fillColor,
  required Color strokeColor,
}) {
  final path = Path()
    ..moveTo(center.dx, center.dy - size * 1.15)
    ..cubicTo(
      center.dx + size * 0.85,
      center.dy - size * 0.1,
      center.dx + size * 0.9,
      center.dy + size * 0.95,
      center.dx,
      center.dy + size * 0.95,
    )
    ..cubicTo(
      center.dx - size * 0.9,
      center.dy + size * 0.95,
      center.dx - size * 0.85,
      center.dy - size * 0.1,
      center.dx,
      center.dy - size * 1.15,
    )
    ..close();
  canvas.drawPath(path, Paint()..color = fillColor);
  canvas.drawPath(
    path,
    Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4,
  );
  canvas.drawCircle(
    Offset(center.dx - size * 0.22, center.dy + size * 0.22),
    size * 0.18,
    Paint()..color = Colors.white.withValues(alpha: 0.90),
  );
}

void drawCampusFxStar(Canvas canvas, Offset center, double radius, Paint paint) {
  final x = center.dx;
  final y = center.dy;
  canvas.drawPath(
    Path()
      ..moveTo(x, y - radius)
      ..quadraticBezierTo(x, y, x + radius, y)
      ..quadraticBezierTo(x, y, x, y + radius)
      ..quadraticBezierTo(x, y, x - radius, y)
      ..quadraticBezierTo(x, y, x, y - radius)
      ..close(),
    paint,
  );
}

void drawCampusFxHeart(Canvas canvas, Offset c, double s, Paint paint) {
  final path = Path()
    ..moveTo(c.dx, c.dy + s * 0.65)
    ..cubicTo(c.dx - s * 1.2, c.dy - s * 0.15, c.dx - s * 0.75,
        c.dy - s * 1.05, c.dx, c.dy - s * 0.35)
    ..cubicTo(c.dx + s * 0.75, c.dy - s * 1.05, c.dx + s * 1.2,
        c.dy - s * 0.15, c.dx, c.dy + s * 0.65)
    ..close();
  canvas.drawPath(path, paint);
}

void drawCampusFxNote(Canvas canvas, Offset c, double s, Color color) {
  final fill = Paint()..color = color;
  final stroke = Paint()
    ..color = color
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  canvas.drawOval(
    Rect.fromCenter(center: c, width: s * 0.72, height: s * 0.52),
    fill,
  );
  final stemTop = Offset(c.dx + s * 0.30, c.dy - s * 1.25);
  canvas.drawLine(Offset(c.dx + s * 0.30, c.dy - s * 0.05), stemTop, stroke);
  final flag = Path()
    ..moveTo(stemTop.dx, stemTop.dy)
    ..quadraticBezierTo(
      stemTop.dx + s * 0.65,
      stemTop.dy + s * 0.2,
      stemTop.dx + s * 0.45,
      stemTop.dy + s * 0.65,
    );
  canvas.drawPath(flag, stroke);
}
