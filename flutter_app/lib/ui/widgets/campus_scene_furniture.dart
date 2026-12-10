part of 'campus_event_scene.dart';

// Each configured desk carries the actual surface used by its set painter.
const _dormLoftDesk = Rect.fromLTWH(29, 107, 111, 4);
const _dormDeskLeftSeat = Offset(58, 134);
const _dormDeskRightSeat = Offset(123, 137);

/// The plane that actually supports props, in the same projected coordinates
/// as the furniture. Art drawn at a contact point has local (0, 0) at its base.
class _SceneTabletop {
  const _SceneTabletop(this.bounds, {this.backInset = 0});

  static const foreground = _SceneTabletop(
    Rect.fromLTRB(117, 116, 183, 126),
    backInset: 7,
  );

  final Rect bounds;
  final double backInset;

  Offset contact({double across = .5, double depth = .6}) {
    assert(across >= 0 && across <= 1 && depth >= 0 && depth <= 1);
    final inset = backInset * (1 - depth);
    return Offset(
      bounds.left + inset + (bounds.width - 2 * inset) * across,
      bounds.top + bounds.height * depth,
    );
  }

  Path get outline => Path()
    ..moveTo(bounds.left + backInset, bounds.top)
    ..lineTo(bounds.right - backInset, bounds.top)
    ..lineTo(bounds.right, bounds.bottom)
    ..lineTo(bounds.left, bounds.bottom)
    ..close();

  void place(
    Canvas canvas,
    void Function(Canvas) paint, {
    double across = .5,
    double depth = .6,
    Offset artContact = Offset.zero,
  }) {
    final offset = contact(across: across, depth: depth) - artContact;
    canvas.save();
    try {
      canvas.translate(offset.dx, offset.dy);
      paint(canvas);
    } finally {
      canvas.restore();
    }
  }
}

/// A chair and its occupant use the same projected floor point and depth.
typedef _SceneSeat = ({Offset feet, double scale});

/// A seated sprite uses a registered chair, or furniture the scene explicitly
/// supplies (bench, vehicle, fixed theatre row). Standing/lying poses opt out.
enum _SeatSupport { chair, builtIn, ground }

extension _EventFurniture on _CampusBrushes {
  void _drawEventTable(
    Canvas c, {
    CampusForegroundTableStyle style = CampusForegroundTableStyle.diningWood,
  }) {
    const surface = _SceneTabletop.foreground;
    final tabletop = surface.outline;
    _occupyProp(c, surface.bounds);
    switch (style) {
      case CampusForegroundTableStyle.diningWood:
        const top = Color(0xffbc906a), edge = Color(0xff885d47);
        for (final x in [127.0, 173.0]) {
          box(c, x, 128, 3, 18, 1, edge);
          oval(c, x + 2, 147, 8, 2, const Color(0x407c6b58));
        }
        fill(c, tabletop, top);
        box(c, 117, 125, 66, 4, 1, edge);
      case CampusForegroundTableStyle.kitchenPrepIsland:
        const top = Color(0xffdfd8ca),
            edge = Color(0xffb5aa98),
            cabinet = Color(0xff6b827b),
            panel = Color(0xff596f68),
            base = Color(0xff4a5d57);
        oval(c, 150, 147, 62, 3, const Color(0x3852493f));
        box(c, 123, 127, 54, 17, 1, cabinet);
        box(c, 126, 130, 22, 10, 1, panel);
        box(c, 152, 130, 22, 10, 1, panel);
        box(c, 122, 143, 56, 3, 0.8, base);
        fill(c, tabletop, top);
        box(c, 117, 125, 66, 4, 1, edge);
      case CampusForegroundTableStyle.studyDesk:
        const top = Color(0xffcfb088),
            edge = Color(0xff8f6e53),
            frame = Color(0xff5a676f);
        for (final x in [125.0, 172.0]) {
          box(c, x, 128, 2.8, 18, 0.8, frame);
          oval(c, x + 1.4, 147, 7, 2, const Color(0x38665a4e));
        }
        box(c, 127, 133, 46, 2.5, 0.6, const Color(0xff6f7c83));
        fill(c, tabletop, top);
        box(c, 117, 125, 66, 4, 1, edge);
      case CampusForegroundTableStyle.cafeBistro:
        const top = Color(0xffa37658),
            edge = Color(0xff6c4b39),
            iron = Color(0xff4c5358);
        oval(c, 150, 147, 24, 3, const Color(0x4054453a));
        box(c, 148, 128, 4, 18, 1, iron);
        oval(c, 150, 145.5, 22, 3.2, iron);
        fill(c, tabletop, top);
        box(c, 117, 125, 66, 4, 1, edge);
      case CampusForegroundTableStyle.labBench:
        const top = Color(0xff7f9694),
            edge = Color(0xff4f6266),
            steel = Color(0xff5b6c73);
        for (final x in [125.0, 172.0]) {
          box(c, x, 128, 3.2, 18, 0.8, steel);
          oval(c, x + 1.6, 147, 8, 2, const Color(0x3849555b));
        }
        box(c, 126, 138, 48, 2.4, 0.6, edge);
        fill(c, tabletop, top);
        box(c, 117, 125, 66, 4, 1, edge);
      case CampusForegroundTableStyle.foldingBooth:
        const top = Color(0xffe4d8be),
            edge = Color(0xffb5a383),
            apron = Color(0xff739388),
            legs = Color(0xff68747a);
        for (final x in [126.0, 171.5]) {
          box(c, x, 128, 2.5, 18, 0.7, legs);
          oval(c, x + 1.2, 147, 7, 2, const Color(0x385f574b));
        }
        box(c, 121, 128, 58, 9, 1, apron);
        fill(c, tabletop, top);
        box(c, 117, 125, 66, 4, 1, edge);
    }
  }

  void _drawEventChair(Canvas c, double x, {double feetY = 146}) {
    final painter = this;
    if (painter is _EventPainter) painter._registerSeat(c, Offset(x, feetY));
    final seatY = feetY - 18;
    const wood = Color(0xff8a6957);
    box(c, x - 8, seatY, 16, 8, 1.5, wood);
    for (final dx in [-6.0, 5.0]) {
      line(c, x + dx, seatY + 7, x + dx, feetY, const Color(0xff735342), 2);
    }
  }

  void _drawSceneChair(Canvas c, _SceneSeat seat) {
    final (feet: feet, scale: scale) = seat;
    final painter = this;
    if (painter is _EventPainter) painter._registerSeat(c, feet);
    c.save();
    c.translate(feet.dx, feet.dy);
    c.scale(scale);
    const wood = Color(0xff8a6957);
    box(c, -10, -27, 20, 18, 2, const Color(0xffba9274));
    line(c, -7, -21, 7, -21, const Color(0xffdcc0a0), 1.2);
    box(c, -11, -13, 22, 4, 1.5, wood);
    for (final x in [-8.0, 8.0]) {
      line(c, x, -10, x, 0, const Color(0xff735342), 2);
    }
    c.restore();
  }
}

extension _SceneDeskRig on _EventPainter {
  void _drawSceneDesk(Canvas c, Rect top, double feetY, Color topColor) {
    const legs = Color(0xff967b69);
    for (final x in [top.left + 5, top.right - 8]) {
      box(c, x, top.bottom, 3, math.max(0.0, feetY - top.bottom), .8, legs);
    }
    _propBox(c, top.left, top.top, top.width, top.height, 1.5, topColor);
  }

  void _drawDeskSeatPair(Canvas c, {
    required double deskX, required double deskY, required double deskWidth,
    required double feetY, required double leftSeatX,
    double? rightSeatX, double scale = 1,
    required Color topColor,
    required void Function(Canvas) drawActors,
    required void Function(Canvas, _SceneTabletop) drawDeskProps,
  }) {
    final top = Rect.fromLTWH(deskX, deskY, deskWidth, 5);
    drawActors(c);
    _drawSceneDesk(c, top, feetY, topColor);
    drawDeskProps(c, _SceneTabletop(top));
  }

  void _drawRecordingDeskRig(Canvas c, {
    required double leftSeatX, required double? rightSeatX,
    required double deskX, required double deskWidth, required double deskY,
    required double feetY, required double scale, required double phase,
    required bool leftTalking, required bool rightTalking,
    required bool showMonitor, required bool showScript, required Color topColor,
    required void Function(Canvas) drawActors,
  }) {
    _drawDeskSeatPair(c,
      deskX: deskX, deskY: deskY, deskWidth: deskWidth, feetY: feetY,
      leftSeatX: leftSeatX, rightSeatX: rightSeatX, scale: scale,
      topColor: topColor, drawActors: drawActors,
      drawDeskProps: (canvas, top) {
        const ink = Color(0xff536671);
        final center = top.bounds.center.dx;
        final surfaceY = top.contact(depth: 0).dy;
        for (final (x, talking) in [
          (top.bounds.left + 12, leftTalking),
          if (rightSeatX != null) (top.bounds.right - 12, rightTalking),
        ]) {
          box(canvas, x - 4, surfaceY - 2, 8, 2.5, 1, ink);
          line(canvas, x, surfaceY - 2, x, surfaceY - 11, ink, 1.25);
          oval(canvas, x, surfaceY - 12, 6.8, 5.2, ink);
          if (talking) dot(canvas, x + 2, surfaceY - 4, .9, const Color(0xff80b9a0));
        }
        if (showMonitor) {
          _propBox(canvas, center - 14, surfaceY - 21, 28, 18, 1.4, ink);
          box(canvas, center - 12, surfaceY - 19, 24, 13, .6, const Color(0xffd9e5dd));
          final wave = Path()..moveTo(center - 10, surfaceY - 13);
          for (var i = 1; i <= 10; i++) {
            wave.lineTo(center - 10 + i * 2, surfaceY - 13 +
                2.1 * math.sin((phase * 2 * math.pi) + i * 1.7));
          }
          outline(canvas, wave, const Color(0xff699689), .8);
          box(canvas, center - 5, surfaceY - 3, 10, 3, .55, ink);
        }
        if (showScript) {
          box(canvas, center - 8, surfaceY - 3, 16, 4, .55, const Color(0xffefe4ca));
          line(canvas, center - 6, surfaceY - 1, center + 5, surfaceY - 1, ink, .55);
        }
      });
  }
}
