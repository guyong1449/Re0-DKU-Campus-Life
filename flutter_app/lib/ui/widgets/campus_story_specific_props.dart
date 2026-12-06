part of 'campus_event_scene.dart';

extension _SpecificStoryProps on _EventPainter {
  bool drawSpecificStoryScene(Canvas c, double t) {
    final scripted = sceneAmbientPhase == null && timelineMilliseconds <= 0
        ? 1.0
        : (t / _resultStart).clamp(0.0, 1.0);
    final ambient = sceneAmbientPhase ?? (scripted < 1 ? scripted : 0.0);
    final p = Curves.easeInOut.transform(
      sceneAmbientPhase == null || t >= _resultStart
          ? scripted
          : (timelineMilliseconds / 2550).clamp(0.0, 1.0),
    );
    switch (id) {
      case 'encrypted_usb':
        _storyUsb(c, p);
      case 'library_rain_walk':
        _storyGlassEntry(c, ambient);
      case 'ai_bluff_report':
        _storyAiAssignment(c, ambient);
      case 'roommate_game_queue':
      case 'esports_scrim_invite':
        _storyNightStudyRoom(c, ambient);
      default:
        return false;
    }
    return true;
  }

  void _storyFloor(Canvas c, Color wall, Color floor, {double horizon = 122}) {
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, horizon, 300, 162 - horizon, 0, floor);
    line(c, 0, horizon, 300, horizon, floor.withAlpha(192), 2);
  }

  Path _storyPolygon(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  void _storyWorktop(Canvas c, double x, double y, double width, Color top) {
    box(c, x + 5, y + 3, 3, 27, .8, const Color(0xffa7a8a5));
    box(c, x + width - 8, y + 3, 3, 27, .8, const Color(0xffa7a8a5));
    box(c, x, y, width, 7, 2, top);
    line(c, x + 2, y + 6, x + width - 2, y + 6, const Color(0x52757369), 1);
  }

  void _storyBookshelves(Canvas c) {
    for (final x in [10.0, 205.0]) {
      box(c, x, 47, 84, 72, 2, const Color(0xffa18470));
      box(c, x + 3, 50, 78, 65, 1, const Color(0xffd4bca1));
      const spine = [
        Color(0xffaa746e),
        Color(0xff8b9a91),
        Color(0xff8a91a2),
        Color(0xffcf9e69),
      ];
      for (var row = 0; row < 3; row++) {
        final shelf = 70.0 + row * 21;
        for (var i = 0; i < 10; i++) {
          final height = 9 + ((i * 7 + row * 3) % 9);
          box(c, x + 5 + i * 7, shelf - height, 5, height.toDouble(), .8,
              spine[(i + row * 5) % spine.length]);
        }
        box(c, x + 3, shelf, 78, 2.5, 0, const Color(0xffa18470));
      }
    }
  }

  void _storyUsb(Canvas c, double p) {
    _storyFloor(c, const Color(0xffeee2cd), const Color(0xffcbb89d));
    _storyBookshelves(c);
    box(c, 111, 49, 78, 55, 1, const Color(0xffc6d1ca));
    line(c, 150, 49, 150, 104, const Color(0xff9eaea7), 1);
    runner(c, const Offset(121, 151), false, true, 0, false, character,
        scale: .91,
        expression: p > .42 && p < .79
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm,
        gesture: p < .4 ? 2 + p * 7 : 5,
        frontHand: p >= .82 ? const Offset(29, -47) : null);
    _storyWorktop(c, 130, 119, 117, const Color(0xffbe9d7e));
    c.save();
    c.translate(153, 116);
    c.rotate(-.39 * (1 - (p / .53).clamp(0.0, 1.0)));
    box(c, -15, -5, 32, 6, 1, const Color(0xff946353));
    box(c, -14, -8, 30, 6, .8, const Color(0xfff0e2c5));
    fill(
        c,
        _storyPolygon(const [
          Offset(-14, -8),
          Offset(-17, -17),
          Offset(-2, -16),
          Offset(1, -8),
        ]),
        const Color(0xfffbf2dc));
    fill(
        c,
        _storyPolygon(const [
          Offset(1, -8),
          Offset(1, -20),
          Offset(16, -18),
          Offset(17, -8),
        ]),
        const Color(0xffe8d7b4));
    for (var i = 0; i < 3; i++) {
      line(c, -13, -14.0 + i * 2, -4, -13.0 + i * 2, const Color(0xffb5a389),
          .65);
    }
    c.restore();
    final fall = ((p - .25) / .49).clamp(0.0, 1.0);
    final catchUp =
        Curves.easeInOut.transform(((p - .85) / .15).clamp(0.0, 1.0));
    final ux = 153.0 + fall * 30 - catchUp * 36;
    final uy = 101.0 + 16 * fall * fall - catchUp * 10;
    if (p > .23) {
      c.save();
      c.translate(ux, uy);
      c.rotate(math.sin(fall * math.pi) * .96);
      box(c, -5, -2.1, 8, 4.2, .9, const Color(0xff314852));
      box(c, 3, -1.45, 3, 2.9, .4, const Color(0xffd1d7cc));
      dot(c, -3, 0, .63, const Color(0xffe7b969));
      c.restore();
    }
  }

  void _storyGlassEntry(Canvas c, double ambient) {
    _storyFloor(c, const Color(0xff202e47), const Color(0xff25334e));
    box(c, 76, 40, 224, 98, 0, const Color(0xff38465d));
    for (var pane = 0; pane < 5; pane++) {
      final x = 86.0 + 40 * pane;
      box(c, x, 53, 37, 73, 0, const Color(0xff697077));
      box(c, x + 2, 55, 33, 67, 0, const Color(0xff66656a));
      if (pane == 1 || pane == 2) {
        box(c, x + 2, 76, 33, 45, 0, const Color(0xff887666));
        for (var i = 0; i < 3; i++) {
          line(c, x + 3, 85.0 + i * 10, x + 33, 85.0 + i * 10,
              const Color(0xff635f61), 2);
        }
        box(c, x + 3, 54, 31, 70, 0, const Color(0x226c97b7));
        box(c, x + (pane == 1 ? 31 : 3), 88, 2, 11, 1, const Color(0xffcbc6af));
      } else {
        box(c, x + 2, 55, 33, 67, 0, const Color(0x554a6d97));
      }
      line(c, x + 5, 83, x + 28, 62, const Color(0x567992b8), 1.4);
      line(c, x + 9, 86, x + 30, 66, const Color(0x327992b8), .8);
    }
    box(c, 76, 47, 224, 6, 0, const Color(0xff243452));
    box(c, 76, 126, 224, 7, 0, const Color(0xff4e5264));
    box(c, 128, 133, 77, 3, 0, const Color(0xff7a6b60));
    fill(
        c,
        _storyPolygon(const [
          Offset(127, 136),
          Offset(201, 136),
          Offset(235, 161),
          Offset(104, 161),
        ]),
        const Color(0x21787465));
    for (var i = 0; i < 25; i++) {
      final x = (i * 67) % 310 - 5.0;
      final y = 34 + ((i * 43 + 151 * ambient) % 126);
      line(c, x, y, x - 3.0, y + 8, const Color(0x7c9bb1ce), .75);
    }
    for (var i = 0; i < 5; i++) {
      final x = 12.0 + (i * 74) % 280;
      oval(c, x, 143.0 + (i * 3) % 19, 19, 2, const Color(0xff424d67));
    }
    final gait = math.sin(ambient * math.pi * 4);
    runner(c, Offset(101 + 8 * gait, 145), false, true,
        math.sin(ambient * math.pi * 8) * .65, false, character,
        expression: CampusSpriteExpression.squeeze, scale: .82);
    if (hasScenePartner) {
      runner(c, Offset(145 + 5 * gait, 145), true, true, gait * .4, false,
          companion ?? character,
          bond: bond, scale: .8);
    }
  }

  void _storyAiAssignment(Canvas c, double ambient) {
    _storyFloor(c, const Color(0xffe9e4d8), const Color(0xffc9bda8));
    box(c, 196, 46, 85, 67, 3, const Color(0xffd9d8cb));
    box(c, 200, 50, 77, 58, 1, const Color(0xffe8e9df));
    for (var i = 0; i < 4; i++) {
      line(c, 208, 62.0 + i * 9, 245.0 + (i % 2) * 19, 62.0 + i * 9,
          const Color(0xffb9c7bd), 1.2);
    }
    runner(c, const Offset(109, 151), false, true, 0, false, character,
        seated: true,
        gesture: 3 + 2 * math.sin(ambient * math.pi * 4),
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

  void _storyNightStudyRoom(Canvas c, double ambient) {
    _storyFloor(c, const Color(0xffc6c4cc), const Color(0xff9696a3),
        horizon: 128);
    box(c, 117, 36, 174, 93, 1, const Color(0xff6e758b));
    box(c, 120, 39, 168, 89, 0, const Color(0xff183059));
    final moon = Paint()..color = const Color(0xffd8e3ec);
    c.drawCircle(const Offset(258, 57), 5, moon);
    for (var i = 0; i < 12; i++) {
      final x = 124 + i * 14.0;
      final h = 6 + (i * 9) % 14.0;
      box(c, x, 121 - h, 11, h, 0, const Color(0xff2b4163));
      if (i % 3 != 1) {
        dot(c, x + 3, 126 - h, .85, const Color(0xffe7b771));
      }
    }
    line(c, 203, 39, 203, 128, const Color(0xff526382), 2);
    // Continuous translucent fabric, with no opening between the panels.
    box(c, 120, 41, 168, 87, 0, const Color(0x94f3f2ea));
    for (var i = 0; i < 21; i++) {
      final x = 120.5 + i * 8;
      final fold = Path()
        ..moveTo(x, 42)
        ..quadraticBezierTo(x + 3, 78, x + .4, 126)
        ..lineTo(x + 3.3, 126)
        ..quadraticBezierTo(x + 5.7, 81, x + 2, 42)
        ..close();
      fill(c, fold,
          i.isEven ? const Color(0xaef7f6f0) : const Color(0x44f3f1ed));
    }
    line(c, 118, 40, 290, 40, const Color(0xffe4ded5), 2);
    line(c, 122, 127, 287, 127, const Color(0xb5eff2f8), 1);
    fill(
        c,
        _storyPolygon(const [
          Offset(37, 47),
          Offset(73, 47),
          Offset(117, 151),
          Offset(2, 151),
        ]),
        const Color(0x16fff0c8));
    box(c, 36, 42, 39, 5, 2, const Color(0xfff8eccf));
    _storyWorktop(c, 13, 106, 79, const Color(0xffeeece7));
    _storyStudyChair(c, 42, 121);
    _storyStudyChair(c, 91, 139);
    if (hasScenePartner) {
      _storyStudyChair(c, 238, 132);
      runner(c, const Offset(236, 144), hasScenePartner, false, 0, false,
          companion ?? character,
          bond: bond,
          seated: true,
          scale: .77,
            expression: spriteExpression(true));
    }
    runner(c, const Offset(98, 148), false, true, 0, false, character,
        seated: true,
        scale: .87,
        expression: CampusSpriteExpression.stern,
        gesture: 2 + 2 * math.sin(ambient * math.pi * 6));
    _storyWorktop(c, 105, 123, 121, const Color(0xfff4f0eb));
    box(c, 146, 95, 40, 24, 2, const Color(0xff677086));
    box(c, 148, 97, 36, 19, 1, const Color(0xff293e62));
    line(c, 150, 113, 180, 101, const Color(0xff6a8da0), 1.0);
    line(c, 150, 103, 180, 114, const Color(0xff5e728d), 1.0);
    dot(c, 157 + 19 * ambient, 107 - 3 * math.sin(ambient * math.pi), 1.45,
        const Color(0xffe7bf78));
    box(c, 164, 118, 4, 6, 0, const Color(0xff626879));
    box(c, 158, 122, 16, 2, 1, const Color(0xff73798a));
    box(c, 135, 126, 20, 3, 1, const Color(0xff8b8c99));
  }

  void _storyStudyChair(Canvas c, double x, double y) {
    box(c, x - 10, y - 17, 19, 17, 3, const Color(0xffeae9e8));
    box(c, x - 10, y, 23, 4, 1, const Color(0xfff3f0ef));
    for (final dx in [-8.0, 10.0]) {
      line(c, x + dx, y + 3, x + dx, y + 13, const Color(0xffaeacb2), 1.7);
    }
  }
}
