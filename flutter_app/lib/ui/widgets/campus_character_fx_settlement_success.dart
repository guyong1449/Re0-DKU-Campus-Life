import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import 'campus_character_fx_bursts.dart'
    show drawCampusFxHeart, drawCampusFxNote, drawCampusFxStar;
import 'campus_character_fx_colors.dart'
    show campusAppearanceFxTriad, campusCharacterFxTriad;
import 'campus_character_fx_settlement_timing.dart' show settlementMarkOpacity;

void drawCampusSettlementSuccessMood(
  Canvas canvas,
  Size size,
  double t,
  double unit,
  int cycleIndex, {
  required CampusPortraitLook? look,
  CampusAppearance? appearance,
  required int seed,
}) {
  final palette = appearance != null
      ? campusAppearanceFxTriad(appearance)
      : look != null
      ? campusCharacterFxTriad(look)
      : const [
          Color(0xff38c985),
          Color(0xff36b9d8),
          Color(0xffa7d948),
          Color(0xffffc857),
        ];
  final primary = palette[0];
  final accent = palette[1];
  final third = palette[2];
  final sparkle = palette[3];
  final center = Offset(size.width * .52, size.height * .48);
  final alpha = settlementMarkOpacity(t, .28, 2.72);
  final bloom = Curves.easeOutCubic.transform((t / 3.4).clamp(0.0, 1.0));

  // 1. Luminous pastel radial bloom + delicate eccentric outer rings (02:11 aesthetic)
  if (alpha > 0) {
    final innerTint = Color.lerp(Colors.white, primary, 0.42)!;
    final edgeTint = Color.lerp(Colors.white, accent, 0.34)!;
    final discR = unit * (.42 + .06 * bloom);
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            innerTint.withValues(alpha: .36 * alpha),
            Color.lerp(innerTint, edgeTint, .55)!
                .withValues(alpha: .20 * alpha),
            edgeTint.withValues(alpha: .0),
          ],
          stops: const [0.0, 0.64, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: discR)),
    );
    final ringOffsets = [
      Offset(-unit * .03, -unit * .02 - bloom * 2.5),
      Offset(unit * .035, unit * .015 - bloom * 4.0),
    ];
    for (var i = 0; i < 2; i++) {
      final r = discR * (0.94 + i * 0.18 + bloom * 0.05);
      final rc = center + ringOffsets[i];
      final c = i == 0 ? primary : accent;
      canvas.drawCircle(
        rc,
        r,
        Paint()
          ..color = c.withValues(alpha: alpha * (i == 0 ? .28 : .20))
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 0 ? 1.8 : 1.2,
      );
      final a = -math.pi * .82 + i * 1.55 + bloom * .28;
      final p = rc + Offset(math.cos(a) * r, math.sin(a) * r);
      _drawDiamond(
        canvas,
        p,
        (2.8 - i * .4),
        Paint()..color = palette[(i + 2) % palette.length].withValues(alpha: alpha * .74),
      );
    }
  }

  // 2. Shared rotating foreground presets (all characters share all 4 styles)
  final presetIndex = (seed.abs() + cycleIndex) % 4;
  const spots = [
    (.11, .24, .12, 1.66, .064),
    (.87, .18, .48, 1.78, .072),
    (.16, .54, .96, 1.76, .052),
    (.89, .50, 1.40, 1.78, .062),
    (.27, .12, 1.82, 1.46, .050),
    (.76, .34, .74, 1.68, .056),
  ];

  for (final (i, (x, y, start, life, radius)) in spots.indexed) {
    final tweak = ((seed * 31 + i * 17 + cycleIndex * 11) % 13 - 6) * .009;
    final age = t - start - tweak;
    final opacity = settlementMarkOpacity(t, start + tweak, life);
    if (opacity <= 0) continue;
    final drift = math.sin(age * (2.6 + i * .38) + i * 1.2);
    final pos = Offset(
      x * size.width + drift * 1.6,
      y * size.height - age * 3.0 + drift * 1.6,
    );
    final c = palette[i % palette.length];
    final r = radius * unit * (.94 + drift * .07);

    switch (presetIndex) {
      case 0:
        // Signature bubbles & hollow rings + 4-point stars (from 02:11 screenshot)
        if (i % 3 == 0) {
          canvas.drawCircle(
            pos,
            r * 1.05,
            Paint()..color = c.withValues(alpha: opacity * .22),
          );
          canvas.drawCircle(
            pos,
            r * 1.05,
            Paint()
              ..color = c.withValues(alpha: opacity * .82)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
        } else if (i % 3 == 1) {
          canvas.drawCircle(
            pos,
            r * .78,
            Paint()..color = c.withValues(alpha: opacity * .84),
          );
        } else {
          drawCampusFxStar(
            canvas,
            pos,
            r * 1.05,
            Paint()..color = sparkle.withValues(alpha: opacity * .92),
          );
        }
      case 1:
        // Staggered 4-point stars & diamonds (preserving current f6a1c5a feel)
        if (i.isEven) {
          drawCampusFxStar(
            canvas,
            pos,
            r * 1.05,
            Paint()..color = c.withValues(alpha: opacity * .94),
          );
        } else {
          _drawDiamond(
            canvas,
            pos,
            r * .85,
            Paint()..color = c.withValues(alpha: opacity * .86),
          );
        }
      case 2:
        // Floating confetti petals & crisp dots
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(age * 1.3 + i * .8);
        if (i.isEven) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: r * 1.9, height: r * 1.0),
            Paint()..color = c.withValues(alpha: opacity * .84),
          );
        } else {
          canvas.drawCircle(
            Offset.zero,
            r * .65,
            Paint()..color = third.withValues(alpha: opacity * .86),
          );
        }
        canvas.restore();
      default:
        // Mini hearts, music notes & stars
        if (i % 3 == 0) {
          drawCampusFxHeart(
            canvas,
            pos,
            r * .95,
            Paint()..color = c.withValues(alpha: opacity * .86),
          );
        } else if (i % 3 == 1) {
          drawCampusFxNote(
            canvas,
            pos,
            r * 1.05,
            c.withValues(alpha: opacity * .86),
          );
        } else {
          drawCampusFxStar(
            canvas,
            pos,
            r * .92,
            Paint()..color = sparkle.withValues(alpha: opacity * .92),
          );
        }
    }
  }
}

void _drawDiamond(Canvas canvas, Offset p, double d, Paint paint) {
  final path = Path()
    ..moveTo(p.dx, p.dy - d)
    ..lineTo(p.dx + d * 0.72, p.dy)
    ..lineTo(p.dx, p.dy + d)
    ..lineTo(p.dx - d * 0.72, p.dy)
    ..close();
  canvas.drawPath(path, paint);
}
