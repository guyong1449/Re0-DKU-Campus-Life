part of 'campus_event_scene.dart';

extension _SpecificStoryProps on _EventPainter {
  double _specificStoryScripted(double t) =>
      sceneAmbientPhase == null && timelineMilliseconds <= 0
          ? 1.0
          : (t / _resultStart).clamp(0.0, 1.0);

  void _drawEncryptedUsb(Canvas c, double t) {
    final progress = sceneAmbientPhase == null
        ? _specificStoryScripted(t)
        : campusLiveForwardProgress(spec, timelineMilliseconds / 1000);
    _storyUsb(c, progress);
  }

  void _drawLibraryRainWalk(Canvas c, double t) {
    final scripted = _specificStoryScripted(t);
    final ambient = sceneAmbientPhase ?? (scripted < 1 ? scripted : 0.0);
    final walk = sceneAmbientPhase == null
        ? scripted
        : campusLiveForwardProgress(spec, timelineMilliseconds / 1000);
    _storyGlassEntry(c, ambient, walk);
  }

  void _drawAiBluffReport(Canvas c, double t) {
    final scripted = _specificStoryScripted(t);
    final ambient = sceneAmbientPhase ?? (scripted < 1 ? scripted : 0.0);
    _storyAiAssignment(c, ambient);
  }


  _SceneTabletop _storyWorktop(
      Canvas c, double x, double y, double width, Color top) {
    final surface = _SceneTabletop(Rect.fromLTWH(x, y, width, 7));
    box(c, x + 5, surface.bounds.bottom - 4, 3, 27, .8, const Color(0xffa7a8a5));
    box(c, x + width - 8, surface.bounds.bottom - 4, 3, 27, .8,
        const Color(0xffa7a8a5));
    _propBox(c, surface.bounds.left, surface.bounds.top, surface.bounds.width,
        surface.bounds.height, 2, top);
    line(c, x + 2, surface.bounds.bottom - 1, x + width - 2,
        surface.bounds.bottom - 1, const Color(0x52757369), 1);
    return surface;
  }
  Path _storyPolygon(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  static const _usbPickupCurve = Cubic(0.16, 1.0, 0.3, 1.0);
  static const _usbStandCurve = Cubic(0.23, 1.0, 0.32, 1.0);
  static final _usbBookLeftPage = Path()
    ..moveTo(-14, -6.5)
    ..lineTo(-17, -13.5)
    ..lineTo(-2, -12.5)
    ..lineTo(1, -6.5)
    ..close();
  static final _usbBookRightPage = Path()
    ..moveTo(1, -6.5)
    ..lineTo(1, -14.5)
    ..lineTo(16, -12.5)
    ..lineTo(17, -6.5)
    ..close();

  void _storyUsb(Canvas c, double p) {
    const desk = _SceneTabletop(_dormLoftDesk);
    // Rest the open reference book squarely on the clear center-right of the
    // loft desk top (y = 107), clear of both the left book stack (43..65) and
    // the desk lamp (118..131).
    final book = desk.contact(across: .61, depth: 0);
    c.save();
    c.translate(book.dx, book.dy);
    oval(c, 1, .2, 32, 2.2, const Color(0x28776248));
    box(c, -15, -4.5, 32, 4.5, 1, const Color(0xff946353));
    box(c, -14, -6.5, 30, 4.5, .8, const Color(0xfff0e2c5));
    fill(c, _usbBookLeftPage, const Color(0xfffbf2dc));
    fill(c, _usbBookRightPage, const Color(0xffe8d7b4));
    line(c, 1, -6.5, 1, -13.5, const Color(0xffc9b79c), .7);
    for (var i = 0; i < 3; i++) {
      line(c, -13, -11.5 + i * 1.6, -4, -10.5 + i * 1.6,
          const Color(0xffb5a389), .65);
    }
    for (var i = 0; i < 2; i++) {
      line(c, 4, -11.5 + i * 1.8, 13, -10.7 + i * 1.8,
          const Color(0xffbba98e), .6);
    }
    c.restore();

    const slideStart = .06,
        edge = .24,
        landed = .44,
        bounceEnd = .52,
        bendStart = .58,
        pickup = .77,
        standEnd = .93;
    const feet = Offset(165, 151);
    const scale = .91;
    final tucked = book + const Offset(9.0, -5.8);
    final tableEdge = Offset(desk.bounds.right + 1.5, desk.bounds.top - 1.5);
    final floor = feet + const Offset(-9.3, -.8);
    final slide = _cue(p, slideStart, edge);
    final fall = ((p - edge) / (landed - edge)).clamp(0.0, 1.0);
    final bounce = ((p - landed) / (bounceEnd - landed)).clamp(0.0, 1.0);
    final bendDown = _usbPickupCurve
        .transform(((p - bendStart) / (pickup - bendStart)).clamp(0.0, 1.0));
    final standUp = _usbStandCurve
        .transform(((p - pickup) / (standEnd - pickup)).clamp(0.0, 1.0));
    final reach = p < pickup ? bendDown : 1.0 - standUp;
    final inspect = _cue(p, .84, .98);
    final holding = p >= pickup;

    if (!holding) {
      late final Offset usb;
      late final double angle;
      if (p < edge) {
        usb = Offset(
          ui.lerpDouble(tucked.dx, tableEdge.dx, slide)!,
          ui.lerpDouble(
              tucked.dy, tableEdge.dy, Curves.easeIn.transform(slide))!,
        );
        angle = ui.lerpDouble(-.12, .28, slide)!;
      } else if (p < landed) {
        usb = Offset(
          ui.lerpDouble(
              tableEdge.dx, floor.dx, Curves.easeOut.transform(fall))!,
          ui.lerpDouble(tableEdge.dy, floor.dy, fall * fall)!,
        );
        angle = .28 * (1 - fall) + math.sin(fall * math.pi) * .95;
      } else if (p < bounceEnd) {
        final hop = math.sin(bounce * math.pi);
        usb = Offset(floor.dx, floor.dy - hop * 4.2);
        angle = -.18 * hop;
      } else {
        usb = floor;
        angle = 0;
      }

      if (p >= landed) {
        final hop = p < bounceEnd ? math.sin(bounce * math.pi) : 0.0;
        oval(c, floor.dx + 1, floor.dy + 2.8, 12 - hop * 2.5, 2 - hop * .35,
            const Color(0x38776248).withValues(alpha: .22 - hop * .07));
      } else if (fall > .35) {
        final shadow = ((fall - .35) / .65).clamp(0.0, 1.0);
        oval(c, usb.dx + 1, floor.dy + 2.8, 6 + 6 * shadow, 1.2 + .8 * shadow,
            const Color(0x38776248).withValues(alpha: .22 * shadow));
      }

      c.save();
      c.translate(usb.dx, usb.dy);
      c.rotate(angle);
      _oldUsb(c, Offset.zero);
      c.restore();
    }

    final lookDown =
        .06 + .16 * _cue(p, .34, .56) - .12 * _cue(p, pickup, standEnd);
    runner(c, feet, false, false, 0, false, character,
        scale: scale,
        floorReach: reach,
        headTilt: lookDown,
        authoredExpression: true,
        expression: p >= .18 && p < .54
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.desk,
        handMotion: inspect,
        heldProp: holding ? (canvas, grip) => _oldUsb(canvas, grip) : null);
  }

  void _storyGlassEntry(Canvas c, double ambient, double walk) {
    for (var i = 0; i < 25; i++) {
      final x = (i * 67) % 310 - 5.0;
      final y = 34 + ((i * 43 + 151 * ambient) % 126);
      line(c, x, y, x - 3.0, y + 8, const Color(0x7c9bb1ce), .75);
    }
    for (var i = 0; i < 5; i++) {
      final x = 12.0 + (i * 74) % 280;
      oval(c, x, 143.0 + (i * 3) % 19, 19, 2, const Color(0xff424d67));
    }
    final distance = 24 * Curves.easeOut.transform(walk);
    final stride = walk > 0 && walk < 1
        ? campusActorTravelStride(distance, .82) * (1 - walk)
        : 0.0;
    runner(c, Offset(101 + distance, 145), false, true,
        stride, false, character,
        expression: CampusSpriteExpression.squeeze, scale: .82);
    if (hasScenePartner) {
      runner(c, Offset(145 + distance, 145), true, true, -stride, false,
          _partner,
          bond: bond, scale: .82);
    }
  }

  void _storyAiAssignment(Canvas c, double ambient) {
    box(c, 196, 46, 85, 67, 3, const Color(0xffd9d8cb));
    box(c, 200, 50, 77, 58, 1, const Color(0xffe8e9df));
    for (var i = 0; i < 4; i++) {
      line(c, 208, 62.0 + i * 9, 245.0 + (i % 2) * 19, 62.0 + i * 9,
          const Color(0xffb9c7bd), 1.2);
    }
    runner(c, const Offset(109, 151), false, true, 0, false, character,
        seated: true,
        frontHand: CampusHandPose.desk,
      handMotion: .5 + .5 * math.sin(ambient * math.pi * 4),
        expression: CampusSpriteExpression.stern,
        scale: .93);
    _storyWorktop(c, 125, 122, 117, const Color(0xffb89d87));
    fill(
        c,
        _storyPolygon(const [
          Offset(140, 114),
          Offset(191, 107),
          Offset(205, 119),
          Offset(149, 126),
        ]),
        const Color(0xfffcf8e6));
    for (var i = 0; i < 3; i++) {
      line(c, 148.0 + i * 3, 115.0 + i * 2, 184.0 + i * 5, 111.0 + i * 2,
          const Color(0xffa89986), .85);
    }
    for (var i = 0; i < 3; i++) {
      final wave = (ambient + i * .27) * 2 * math.pi;
      c.save();
      c.translate(144 + i * 39 + math.sin(wave) * 5,
          85 - (i % 2) * 14 + math.cos(wave) * 6);
      c.rotate(math.sin(wave) * .14);
      box(c, -13, -13, 26, 26, 7,
          const [Color(0xffe8ebfc), Color(0xfff8e2d0), Color(0xffece4ff)][i]);
      switch (i) {
        case 0:
          final cloud = Path()
            ..moveTo(-8, 4)
            ..cubicTo(-13, 0, -7, -5, -4, -4)
            ..cubicTo(-3, -12, 7, -10, 7, -3)
            ..cubicTo(13, -3, 12, 6, 6, 6)
            ..lineTo(-6, 6)
            ..close();
          fill(c, cloud, const Color(0xff5755ab));
          line(c, -5, 0, -3, 2, Colors.white, 1);
          line(c, -3, 2, -5, 4, Colors.white, 1);
          line(c, 0, 4, 5, 4, Colors.white, 1);
        case 1:
          for (var ray = 0; ray < 12; ray++) {
            final angle = ray * math.pi / 6;
            final length = 6.4 + (ray * 11 % 4);
            line(
                c,
                math.cos(angle) * 1.2,
                math.sin(angle) * 1.2,
                math.cos(angle) * length,
                math.sin(angle) * length,
                const Color(0xffc26948),
                1.6);
          }
        case 2:
          const ink = Color(0xff7650bf);
          final star = <Offset>[];
          for (var spoke = 0; spoke < 12; spoke++) {
            final angle = spoke * math.pi / 6 - math.pi / 2;
            final length = spoke.isEven ? 10.0 : 4.1;
            star.add(
                Offset(math.cos(angle) * length, math.sin(angle) * length));
          }
          outline(c, _storyPolygon(star), ink, 1.6);
          dot(c, 0, 0, 2, ink);
      }
      c.restore();
    }
  }

  void _storyStudyChair(Canvas c, double x, double y) {
    box(c, x - 10, y - 17, 19, 17, 3, const Color(0xffeae9e8));
    box(c, x - 10, y, 23, 4, 1, const Color(0xfff3f0ef));
    for (final dx in [-8.0, 10.0]) {
      line(c, x + dx, y + 3, x + dx, y + 13, const Color(0xffaeacb2), 1.7);
    }
  }
}
