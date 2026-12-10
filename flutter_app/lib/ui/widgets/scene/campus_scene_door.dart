import 'dart:ui';

/// The opening belongs to the set. Contents and actors are painted before
/// the leaf so an open door reveals the adjoining space, not another wall.
class CampusSceneDoor {
  const CampusSceneDoor({
    required this.opening,
    required this.hingeRight,
    required this.swing,
    required this.skew,
    required this.panel,
    required this.edge,
    required this.handle,
    this.panelDetail,
    this.latchTopOffset = 0,
    this.latchBottomOffset = 0,
  });

  final Rect opening;
  final bool hingeRight;
  final double swing;
  final double skew;
  final Color panel;
  final Color edge;
  final Color handle;
  final Color? panelDetail;
  final double latchTopOffset;
  final double latchBottomOffset;

  ({Offset hingeTop, Offset latchTop, Offset latchBottom, Offset hingeBottom})
      _corners(double openness) {
    final xHinge = hingeRight ? opening.right : opening.left;
    final direction = hingeRight ? 1.0 : -1.0;
    final xLatch = xHinge - (opening.width - swing * openness) * direction;
    final inset = skew * openness;
    final depth = 1 - swing / opening.width * openness;
    return (
      hingeTop: Offset(xHinge, opening.top),
      latchTop: Offset(xLatch, opening.top + latchTopOffset * depth + inset),
      latchBottom: Offset(xLatch, opening.bottom + latchBottomOffset * depth - inset),
      hingeBottom: Offset(xHinge, opening.bottom),
    );
  }

  Path _outline(
    ({Offset hingeTop, Offset latchTop, Offset latchBottom, Offset hingeBottom})
        corners,
  ) =>
      Path()
        ..moveTo(corners.hingeTop.dx, corners.hingeTop.dy)
        ..lineTo(corners.latchTop.dx, corners.latchTop.dy)
        ..lineTo(corners.latchBottom.dx, corners.latchBottom.dy)
        ..lineTo(corners.hingeBottom.dx, corners.hingeBottom.dy)
        ..close();

  Path get openingPath => _outline(_corners(0));

  void paintLeaf(Canvas canvas, double openFraction) {
    final corners = _corners(openFraction.clamp(0.0, 1.0));
    final leaf = _outline(corners);
    final xHinge = corners.hingeTop.dx;
    final xLatch = corners.latchTop.dx;
    final direction = hingeRight ? 1.0 : -1.0;

    canvas.drawPath(leaf, Paint()..color = panel);
    canvas.drawPath(
      leaf,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    if (panelDetail case final detail? when (xHinge - xLatch).abs() > 12) {
      canvas.drawLine(
        Offset(xLatch + 2 * direction, corners.latchTop.dy + 12),
        Offset(xHinge - 2 * direction, opening.top + 12),
        Paint()
          ..color = detail
          ..strokeWidth = .75,
      );
    }
    canvas.drawCircle(
      Offset(xLatch + 3 * direction, opening.top + opening.height * .53 +
          (corners.latchTop.dy - opening.top) * .47 +
          (corners.latchBottom.dy - opening.bottom) * .53),
      1.55,
      Paint()..color = handle,
    );
  }
}
