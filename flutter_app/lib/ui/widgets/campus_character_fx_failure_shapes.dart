import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Dedicated Japanese anime/manga-emoticon fail/miss FX:
/// - Closed soft solid pastel backdrop disc + closed decorative outer ring with saturated diamonds
/// - Animated ramen-noodle wavy gloom squiggles ("泡面扭扭捏捏线条")
/// - Rotating anime dizzy spirals ("日系表情包圈圈 / ぐるぐる"), sweatdrops, and saturated accent marks
void drawCampusFailMoodFx(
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
