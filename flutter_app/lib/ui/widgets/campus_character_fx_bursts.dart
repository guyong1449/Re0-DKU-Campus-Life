import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import 'campus_character_fx_colors.dart';
import 'campus_character_fx_failure_shapes.dart' show drawCampusFailMoodFx;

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
  final discR = baseRadius * (0.88 + 0.12 * bloom);
  canvas.drawCircle(
    center,
    discR,
    Paint()
      ..shader = RadialGradient(
        colors: [
          innerTint.withValues(alpha: fade * 0.34),
          Color.lerp(innerTint, edgeTint, 0.55)!
              .withValues(alpha: fade * 0.21),
          edgeTint.withValues(alpha: fade * 0.08),
        ],
        stops: const [0.0, 0.62, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: discR)),
  );
  // Refined eccentric translucent rings (inspired by the 02:11 halo) with
  // twinkling ring-mounted diamonds & 4-point stars.
  final ringShift = Offset(
    (rng.nextDouble() - 0.5) * baseRadius * 0.14,
    (rng.nextDouble() - 0.5) * baseRadius * 0.10 - t * 2.5,
  );
  for (var i = 0; i < 2; i++) {
    final r = discR * (0.98 + i * 0.20 + bloom * 0.06);
    final ringCenter = center + ringShift * (i == 0 ? 0.5 : 1.0);
    final ringColor = i == 0 ? primary : accent;
    canvas.drawCircle(
      ringCenter,
      r,
      Paint()
        ..color = ringColor.withValues(alpha: fade * (i == 0 ? 0.28 : 0.20))
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == 0 ? 1.8 : 1.2,
    );
    final a = -math.pi * 0.78 + i * 1.45 + t * 0.25;
    final p = ringCenter + Offset(math.cos(a) * r, math.sin(a) * r);
    if (i == 0) {
      drawCampusFxStar(
        canvas,
        p,
        3.8,
        Paint()..color = hi.withValues(alpha: fade * 0.72),
      );
    } else {
      const d = 2.8;
      final diamond = Path()
        ..moveTo(p.dx, p.dy - d)
        ..lineTo(p.dx + d * 0.72, p.dy)
        ..lineTo(p.dx, p.dy + d)
        ..lineTo(p.dx - d * 0.72, p.dy)
        ..close();
      canvas.drawPath(
        diamond,
        Paint()..color = accent.withValues(alpha: fade * 0.68),
      );
    }
  }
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
  CampusAppearance? appearance,
  required CampusFxPreset preset,
  required double t,
  required int seed,
  required bool foreground,
  double scale = 1.0,
  bool mutedBlue = false,
}) {
  if (size.isEmpty || t <= 0 || t >= 1) return;
  final rawColors = appearance != null
      ? campusAppearanceFxTriad(appearance)
      : campusCharacterFxTriad(look);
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
      drawCampusFailMoodFx(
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
            HSLColor.fromColor(colors.first).withSaturation(.78).withLightness(.62);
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
