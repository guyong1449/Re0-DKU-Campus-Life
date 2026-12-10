import 'dart:ui';

/// Shared canvas operations; scene-specific audits opt in via the paint hook.
mixin CampusCanvasBrushes {
  void auditOpaquePaint(Canvas canvas, Rect bounds) {}

  final _paint = Paint()..isAntiAlias = true;
  void fill(Canvas c, Path path, Color color) {
    if (const bool.fromEnvironment('CAMPUS_AUDIT_BACKDROPS') &&
        color.a == 1) {
      final bounds = path.getBounds();
      // Stroke-like shapes or decorations with a full-width bounding box are
      // not backdrops. Require the path to fill its interior as well.
      if (bounds.width >= 290 && bounds.height >= 100 &&
          path.contains(bounds.deflate(4).topLeft) &&
          path.contains(bounds.deflate(4).topRight) &&
          path.contains(bounds.deflate(4).bottomLeft) &&
          path.contains(bounds.deflate(4).bottomRight) &&
          path.contains(bounds.center)) {
        auditOpaquePaint(c, bounds);
      }
    }
    c.drawPath(
      path,
      _paint
        ..style = PaintingStyle.fill
        ..color = color,
    );
  }

  void outline(Canvas c, Path path, Color color, double width) => c.drawPath(
      path,
      _paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color);
  void dot(Canvas c, double x, double y, double r, Color color) => c.drawCircle(
      Offset(x, y),
      r,
      _paint
        ..style = PaintingStyle.fill
        ..color = color);
  void oval(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          _paint
            ..style = PaintingStyle.fill
            ..color = color);
  void box(Canvas c, double x, double y, double w, double h, double r,
      Color color) {
    if (const bool.fromEnvironment('CAMPUS_AUDIT_BACKDROPS') &&
        color.a == 1) {
      auditOpaquePaint(c, Rect.fromLTWH(x, y, w, h));
    }
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      _paint
        ..style = PaintingStyle.fill
        ..color = color,
    );
  }

  void line(Canvas c, double x, double y, double a, double b, Color color,
          double width) =>
      outline(
          c,
          Path()
            ..moveTo(x, y)
            ..lineTo(a, b),
          color,
          width);
}
