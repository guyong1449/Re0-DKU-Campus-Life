import 'dart:math' as math;
import 'dart:ui';

import '../../../domain/models/campus_appearance.dart';

/// Open at the bottom so the existing sprite eyes stay legible.
Path campusUpperRimGlassesOutline(
  Rect leftLens,
  Rect rightLens,
  CampusGlassesShape shape,
) {
  final path = Path();
  for (final lens in [leftLens, rightLens]) {
    if (shape == CampusGlassesShape.round || shape == CampusGlassesShape.oval) {
      path.addArc(lens, math.pi - .22, math.pi + .44);
      continue;
    }
    final radius = lens.shortestSide * switch (shape) {
      CampusGlassesShape.dShape => .31,
      CampusGlassesShape.softSquare => .27,
      CampusGlassesShape.rectangular || CampusGlassesShape.tintedRectangle => .19,
      _ => .23,
    };
    final tipY = lens.center.dy + lens.height * .13;
    final turnY = tipY - lens.height * .13;
    final tipInset = lens.width * (shape == CampusGlassesShape.dShape ? .10 : .07);
    path
      ..moveTo(lens.left + tipInset, tipY)
      ..quadraticBezierTo(lens.left, tipY, lens.left, turnY)
      ..lineTo(lens.left, lens.top + radius)
      ..quadraticBezierTo(lens.left, lens.top, lens.left + radius, lens.top)
      ..lineTo(lens.right - radius, lens.top)
      ..quadraticBezierTo(lens.right, lens.top, lens.right, lens.top + radius)
      ..lineTo(lens.right, turnY)
      ..quadraticBezierTo(lens.right, tipY, lens.right - tipInset, tipY);
  }
  final bridgeY = leftLens.center.dy - leftLens.height * .09;
  return path
    ..moveTo(leftLens.right, bridgeY)
    ..lineTo(rightLens.left, bridgeY);
}
