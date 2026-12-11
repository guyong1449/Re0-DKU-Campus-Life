import 'dart:ui';

import 'campus_scene_cue_timing.dart';
import 'campus_scene_palette.dart';

double campusSceneCueRise(double age) =>
    age / CampusSceneCueTiming.duration * 6;

void paintCampusSceneGlint(
    Canvas canvas, Offset at, double radius, Color tint) {
  final x = at.dx;
  final y = at.dy;
  final path = Path()
    ..moveTo(x, y - radius)
    ..lineTo(x + radius * .65, y)
    ..lineTo(x, y + radius)
    ..lineTo(x - radius * .65, y)
    ..close();
  canvas.drawPath(path, Paint()..color = CampusScenePalette.accent(tint));
}

void drawCampusSceneSmileCue(
  Canvas canvas,
  Offset at, {
  required double towardActor,
  required double opacity,
}) {
  if (opacity <= 0) return;
  final shade = CampusScenePalette.warmStar.withValues(alpha: opacity * .90);
  paintCampusSceneGlint(canvas, at + Offset(towardActor, 0), 4.4, shade);
  canvas.drawCircle(
      at + Offset(-5.3 * towardActor, -3), 1.15, Paint()..color = shade);
}
