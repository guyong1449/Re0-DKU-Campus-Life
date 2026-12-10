import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'campus_character_fx_colors.dart' show CampusFailFxPreset;
import 'campus_character_fx_failure_shapes.dart' show drawCampusFxSpiral;
import 'campus_character_fx_settlement_timing.dart' show settlementMarkOpacity;

void drawCampusSettlementFailureMood(
  Canvas canvas,
  Size size,
  double t,
  double unit,
  CampusFailFxPreset preset,
) {
  switch (preset) {
    case CampusFailFxPreset.whiteOutlinedSpirals:
      _paintFailWhiteOutlinedSpirals(canvas, size, t, unit);
    case CampusFailFxPreset.gloomZigzags:
      _paintFailGloomZigzags(canvas, size, t, unit);
    case CampusFailFxPreset.sweatdrops:
      _paintFailSweatdrops(canvas, size, t, unit);
  }
}

/// Failure preset 1: White-outlined dizzy spirals & hollow rings (白色描边圈圈).
void _paintFailWhiteOutlinedSpirals(
  Canvas canvas,
  Size size,
  double t,
  double unit,
) {
  const spots = [
    (.17, .24, .18, 1.95, .072, 1.0),
    (.84, .21, .64, 1.92, .064, -1.0),
    (.21, .50, 1.18, 1.72, .048, 1.0),
  ];
  const colors = [Color(0xff4c84e8), Color(0xff7b6ee8), Color(0xff3aa7d6)];
  for (final (i, (x, y, delay, life, rFrac, dir)) in spots.indexed) {
    final alpha = settlementMarkOpacity(t, delay, life);
    if (alpha <= 0) continue;
    final age = t - delay;
    final center = Offset(
      size.width * x + math.sin(age * 2.4 + i) * 2.2,
      size.height * y - age * 2.5,
    );
    final maxR = unit * rFrac * (0.86 + 0.16 * Curves.easeOutCubic.transform((age / .5).clamp(0.0, 1.0)));
    final rot = age * 2.1 * dir + i;
    // White sticker outer outline
    drawCampusFxSpiral(
      canvas,
      center: center,
      maxRadius: maxR,
      rotation: rot,
      turns: 2.1,
      paint: Paint()
        ..color = Colors.white.withValues(alpha: alpha * .96)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round,
    );
    // Inner cool periwinkle/sky-blue spiral
    drawCampusFxSpiral(
      canvas,
      center: center,
      maxRadius: maxR,
      rotation: rot,
      turns: 2.1,
      paint: Paint()
        ..color = colors[i % colors.length].withValues(alpha: alpha * .94)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1
        ..strokeCap = StrokeCap.round,
    );
  }
  // Two companion white-outlined mini rings
  for (final (i, delay) in [.42, 1.02].indexed) {
    final alpha = settlementMarkOpacity(t, delay, 1.78);
    if (alpha <= 0) continue;
    final age = t - delay;
    final pos = Offset(
      size.width * (i == 0 ? .86 : .14),
      size.height * (i == 0 ? .46 : .38) - age * 2.0,
    );
    final r = unit * (i == 0 ? .034 : .028);
    canvas.drawCircle(
      pos,
      r,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * .95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );
    canvas.drawCircle(
      pos,
      r,
      Paint()
        ..color = const Color(0xff4c84e8).withValues(alpha: alpha * .90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }
}

/// Failure preset 2: Crisp zigzag gloom lines (折线).
void _paintFailGloomZigzags(
  Canvas canvas,
  Size size,
  double t,
  double unit,
) {
  for (final (i, delay) in [.18, .48, .86, 1.14].indexed) {
    final alpha = settlementMarkOpacity(t, delay, 1.96 - .10 * i);
    if (alpha <= 0) continue;
    final age = t - delay;
    final extension = Curves.easeOutCubic.transform((age / .48).clamp(0.0, 1.0));
    final x = size.width * (.16 + .056 * i);
    final y = size.height * (.14 + .026 * (i % 2)) + 3.2 * age;
    final len = unit * (.18 + .03 * (i % 3)) * (.22 + .78 * extension);
    _drawZigzagLine(
      canvas,
      start: Offset(x, y),
      length: len,
      amplitude: 3.0 + (i % 2) * 0.8,
      segments: 5,
      vertical: true,
      paint: Paint()
        ..color = Colors.white.withValues(alpha: alpha * .92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    _drawZigzagLine(
      canvas,
      start: Offset(x, y),
      length: len,
      amplitude: 3.0 + (i % 2) * 0.8,
      segments: 5,
      vertical: true,
      paint: Paint()
        ..color = (i.isEven ? const Color(0xff278ed9) : const Color(0xff5b78e8))
            .withValues(alpha: alpha * .94)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }
  // Two short horizontal/tilted accent zigzags on upper-right flank
  for (final (i, delay) in [.60, 1.24].indexed) {
    final alpha = settlementMarkOpacity(t, delay, 1.72);
    if (alpha <= 0) continue;
    final age = t - delay;
    final pos = Offset(
      size.width * (.82 + .04 * i),
      size.height * (.24 + .18 * i) + age * 2.5,
    );
    final len = unit * .14;
    _drawZigzagLine(
      canvas,
      start: pos,
      length: len,
      amplitude: 2.6,
      segments: 4,
      vertical: false,
      paint: Paint()
        ..color = Colors.white.withValues(alpha: alpha * .92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    _drawZigzagLine(
      canvas,
      start: pos,
      length: len,
      amplitude: 2.6,
      segments: 4,
      vertical: false,
      paint: Paint()
        ..color = const Color(0xff3aa7d6).withValues(alpha: alpha * .92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }
}

/// Failure preset 3: Glossy white-bordered anime sweatdrops (水滴).
void _paintFailSweatdrops(
  Canvas canvas,
  Size size,
  double t,
  double unit,
) {
  const drops = [
    (.84, .23, .22, 1.92, .052),
    (.91, .42, .80, 1.84, .038),
    (.17, .32, 1.24, 1.78, .042),
  ];
  for (final (i, (xFrac, yFrac, delay, life, rFrac)) in drops.indexed) {
    final alpha = settlementMarkOpacity(t, delay, life);
    if (alpha <= 0) continue;
    final age = t - delay;
    final center = Offset(
      size.width * xFrac,
      size.height * yFrac + age * (7.5 + i * 1.2),
    );
    final radius = unit * rFrac;
    final x = center.dx;
    final y = center.dy;
    final drop = Path()
      ..moveTo(x, y - radius * 1.3)
      ..cubicTo(
        x + radius * 1.03,
        y - radius * .03,
        x + radius,
        y + radius,
        x,
        y + radius,
      )
      ..cubicTo(
        x - radius,
        y + radius,
        x - radius * 1.03,
        y - radius * .03,
        x,
        y - radius * 1.3,
      )
      ..close();
    // White outer sticker halo
    canvas.drawPath(
      drop,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * .95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeJoin = StrokeJoin.round,
    );
    // Sky-blue fill + crisp cobalt outline + glossy highlight dot
    canvas.drawPath(
      drop,
      Paint()..color = const Color(0xff5cb8f5).withValues(alpha: alpha * .95),
    );
    canvas.drawPath(
      drop,
      Paint()
        ..color = const Color(0xff278ed9).withValues(alpha: alpha * .92)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      Offset(x - radius * .24, y + radius * .24),
      radius * .22,
      Paint()..color = Colors.white.withValues(alpha: alpha * .94),
    );
  }
}

void _drawZigzagLine(
  Canvas canvas, {
  required Offset start,
  required double length,
  required double amplitude,
  required int segments,
  required bool vertical,
  required Paint paint,
}) {
  final path = Path();
  for (var i = 0; i <= segments; i++) {
    final frac = i / segments;
    final primary = frac * length;
    final zig = i == 0 || i == segments
        ? 0.0
        : (i.isOdd ? amplitude : -amplitude);
    final x = vertical ? start.dx + zig : start.dx + primary - length * 0.5;
    final y = vertical ? start.dy + primary : start.dy + zig;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  canvas.drawPath(path, paint);
}
