part of 'campus_event_scene.dart';

extension _IfHighlightArt on _EventPainter {
  double _highlightProgress(double still, {int? durationMs}) {
    if (progress >= _resultStart) return 1;
    if (sceneAmbientPhase == null) {
      if (timelineMilliseconds == 0) return still;
      return (progress / _resultStart).clamp(0.0, 1.0);
    }
    return (timelineMilliseconds /
            (durationMs ?? spec.ambientLoop.milliseconds - 400))
        .clamp(0.0, 1.0);
  }

  bool _drawIfHighlightAction(Canvas c) {
    switch (spec.activity) {
      case CampusSceneActivity.watchSunset:
        _watchOverpass(c);
      case CampusSceneActivity.boardTrain:
        _passRailGate(c);
      case CampusSceneActivity.leaveCrossing:
        _turnFromCrossing(c);
      case CampusSceneActivity.listenToRain:
        _lieByRainWindow(c);
      default:
        return false;
    }
    return true;
  }

  void _ifGradient(Canvas c, Rect rect, List<Color> colors,
      {bool sideways = false}) {
    c.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: sideways ? Alignment.centerLeft : Alignment.topCenter,
          end: sideways ? Alignment.centerRight : Alignment.bottomCenter,
          colors: colors,
        ).createShader(rect),
    );
  }

  void _drawOverpassSunset(Canvas c, double t) {
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 97), const [
      Color(0xff797a9c),
      Color(0xffb48896),
      Color(0xffd7ac9c),
      Color(0xffe2c399),
    ]);
    const sun = Offset(51, 86);
    c.drawCircle(
        sun,
        43,
        Paint()
          ..shader = ui.Gradient.radial(sun, 43, const [
            Color(0xcaf7dfa3),
            Color(0x67f4dfae),
            Color(0x00f4dfae),
          ], const [
            0.0,
            .37,
            1.0
          ]));
    dot(c, sun.dx, sun.dy, 10, const Color(0xfffff7ce));
    for (final (x, y, width) in const [
      (83.0, 56.0, 61.0),
      (127.0, 67.0, 86.0),
      (214.0, 59.0, 93.0),
      (63.0, 92.0, 73.0),
      (286.0, 75.0, 59.0),
      (24.0, 77.0, 47.0),
    ]) {
      oval(c, x, y, width, 1.8, const Color(0x52f5c4ac));
      oval(c, x - 7, y + 2, width * .58, 1.2, const Color(0x3deeb09f));
    }
    box(c, 0, 105, 300, 30, 0, const Color(0xffa6949c));
    for (var i = 0; i < 31; i++) {
      final x = i * 10.0 - 3;
      final h = 4.0 + (i * 17 % 12);
      box(c, x, 112 - h, 8 + i % 4, h + 8, .4,
          i.isEven ? const Color(0xff9c8b97) : const Color(0xff8f818f));
    }
    fill(
        c,
        _storyPolygon(const [
          Offset(95, 119),
          Offset(144, 115),
          Offset(178, 120),
          Offset(199, 132),
          Offset(45, 132),
        ]),
        const Color(0xffb19092));
    for (var i = 0; i < 10; i++) {
      final y = 119.5 + i * 1.4;
      line(c, 125 - i * 2.0, y, 146 + i * 2.9, y, const Color(0x80e9b393), .7);
    }
    for (var i = 0; i < 27; i++) {
      final x = i * 11.8;
      if (x > 108 && x < 162) continue;
      final y = 119.0 + i * 9 % 8;
      oval(c, x, y, 26, 19 + i % 6,
          i.isEven ? const Color(0xff787a74) : const Color(0xff6b6e70));
      if (i % 4 == 1) {
        box(c, x - 7, y - 4, 14, 8, 0, const Color(0xffbbb0a1));
        fill(
            c,
            _storyPolygon([
              Offset(x - 9, y - 3),
              Offset(x - 1, y - 9),
              Offset(x + 6, y - 8),
              Offset(x + 9, y - 3),
            ]),
            const Color(0xff625e6c));
      }
    }
    const concrete = Color(0xff68657a);
    for (final (x, y, width, bottom) in const [
      (81.0, 107.0, 4.0, 117.0),
      (101.0, 105.0, 5.0, 120.0),
      (132.0, 102.0, 6.0, 122.0),
      (171.0, 99.0, 8.0, 122.0),
      (220.0, 95.0, 10.0, 125.0),
      (278.0, 91.0, 13.0, 128.0),
    ]) {
      fill(
          c,
          _storyPolygon([
            Offset(x - width, y),
            Offset(x + width, y),
            Offset(x + width * .52, y + 8),
            Offset(x + width * .52, bottom),
            Offset(x - width * .52, bottom),
            Offset(x - width * .52, y + 8),
          ]),
          concrete);
    }
    final deck = Path()
      ..moveTo(69, 111)
      ..quadraticBezierTo(78, 100, 303, 89)
      ..lineTo(303, 95)
      ..quadraticBezierTo(86, 104, 69, 112)
      ..close();
    fill(c, deck, const Color(0xff797282));
    outline(
        c,
        Path()
          ..moveTo(69, 111)
          ..quadraticBezierTo(78, 100, 303, 89),
        const Color(0xffddafa0),
        1.15);

    final phase = _highlightProgress(1);
    const lamps = [
      (83.0, 106.0, 3.4),
      (94.0, 104.0, 4.1),
      (108.0, 102.6, 4.8),
      (126.0, 101.0, 5.6),
      (149.0, 99.3, 6.4),
      (177.0, 96.8, 7.6),
      (209.0, 94.7, 8.5),
      (245.0, 92.2, 9.8),
      (285.0, 90.1, 11.0),
    ];
    for (final (i, (x, y, h)) in lamps.indexed) {
      final end = Offset(x - h * .32, y - h);
      outline(
          c,
          Path()
            ..moveTo(x, y)
            ..lineTo(x, y - h * .66)
            ..quadraticBezierTo(x, y - h, end.dx, end.dy),
          const Color(0xff514c60),
          h * .11);
      final on = ((phase - .19 - i * .073) / .048).clamp(0.0, 1.0);
      oval(c, end.dx, end.dy + .4, h * 1.65 * on, h * 1.18 * on,
          const Color(0xffffc685).withValues(alpha: .31 * on));
      dot(c, end.dx, end.dy + .4, .54 + on * h * .105,
          Color.lerp(const Color(0xff625668), const Color(0xffffefb0), on)!);
    }
    box(c, 0, 130, 300, 32, 0, const Color(0xff5e5463));
    _ifGradient(
        c,
        const Rect.fromLTWH(0, 130, 300, 9),
        const [
          Color(0xffc9896f),
          Color(0xffd4a080),
          Color(0xff786e80),
        ],
        sideways: true);
    line(c, 0, 139, 300, 139, const Color(0xff413e50), 1.5);
    box(c, 0, 34, 5.5, 104, 0, const Color(0xff827382));
    line(c, 5.5, 34, 5.5, 129, const Color(0xffeed0b4), .95);
  }

  void _watchOverpass(Canvas c) {
    final p = _highlightProgress(.46, durationMs: 8100);
    if (p >= .95) return;

    final turn = Curves.easeInOut.transform(((p - .14) / .20).clamp(0.0, 1.0));
    final hesitation = math.sin(math.pi * ((p - .17) / .28).clamp(0.0, 1.0));
    final walk = ((p - .41) / .54).clamp(0.0, 1.0);
    final distance =
        180 * campusOneWayTravelProgress(walk);
    final stride = walk == 0 ? 0.0 : campusActorTravelStride(distance, .83) * .49;
    runner(
        c, Offset(141 + distance, 153), false, true, stride, false, character,
        scale: .83,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.sad,
        headYaw: -1 + 2 * turn,
        headTilt: .14 - .20 * hesitation,
        headShift: 1.8,
        frontHand: hesitation > 0 ? CampusHandPose.desk : null);
  }

  void _drawRailStation(Canvas c, double t) {
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 83), const [
      Color(0xff495164),
      Color(0xffded0c2),
      Color(0xffb0a8a1),
    ]);
    for (final y in [39.0, 44.0, 49.0, 54.0, 59.0, 63.0, 67.0, 70.0]) {
      line(c, 0, y, 300, y, const Color(0x986f645f), .7);
    }
    for (final (x, y, w) in const [
      (15.0, 39.0, 66.0),
      (117.0, 39.0, 70.0),
      (222.0, 39.0, 62.0),
      (0.0, 54.0, 44.0),
      (86.0, 54.0, 53.0),
      (171.0, 54.0, 53.0),
      (250.0, 54.0, 48.0),
      (24.0, 65.0, 43.0),
      (224.0, 65.0, 43.0),
    ]) {
      box(c, x, y, w, y < 50 ? 2.4 : 1.5, .5, const Color(0xfffbe9d0));
    }
    _ifGradient(c, const Rect.fromLTWH(0, 73, 300, 36), const [
      Color(0xffa5a7b1),
      Color(0xffceafa0),
    ]);
    for (var i = 0; i < 17; i++) {
      final x = i * 18.0;
      box(c, x, 94 - i * 7 % 14, 15, 21, 0, const Color(0xff777f8a));
      line(c, x, 74, x, 108, const Color(0xff555c68), 1.5);
    }
    line(c, 0, 84, 300, 84, const Color(0xff656874), 1.2);
    box(c, 0, 95, 300, 14, 0, const Color(0xffb7aaa0));
    for (final (x, w) in const [(12.0, 10.0), (91.0, 76.0), (214.0, 14.0)]) {
      box(c, x, 66, w, 44, 0, const Color(0xffc8bab0));
      line(c, x + w - 1, 66, x + w - 1, 110, const Color(0xff9d918a), 1.0);
      for (final y in [76.0, 87.0, 98.0]) {
        line(c, x, y, x + w, y, const Color(0xffb2a39a), .55);
      }
    }
    box(c, 99, 63, 62, 20, 1, const Color(0xff393943));
    for (var row = 0; row < 4; row++) {
      final y = 67.0 + row * 4;
      for (var col = 0; col < 5; col++) {
        final x = 103.0 + col * 11;
        line(c, x, y, x + 3 + (row + col) % 4, y,
            col == 4 ? const Color(0xffb6d88a) : const Color(0xffe3b27a), .9);
      }
    }
    box(c, 171, 71, 40, 10, 1, const Color(0xff445a70));
    final title = TextPainter(
      text: const TextSpan(
          text: '昆山南站',
          style: TextStyle(
              color: Color(0xfff5eee1),
              fontFamily: 'CampusTitle',
              fontWeight: FontWeight.w900,
              fontSize: 7)),
      textDirection: TextDirection.ltr,
    )..layout();
    title.paint(c, Offset(191 - title.width / 2, 76 - title.height / 2));
    title.dispose();
    _ifGradient(c, const Rect.fromLTWH(0, 109, 300, 53), const [
      Color(0xffa59b96),
      Color(0xffddd1c7),
      Color(0xffbbb1ad),
    ]);
    for (final x in [0.0, 39.0, 85.0, 132.0, 184.0, 228.0, 272.0, 313.0]) {
      line(c, 157 + (x - 157) * .62, 109, x, 162, const Color(0x70978b86), .65);
    }
    for (final y in [115.0, 127.0, 144.0]) {
      line(c, 0, y, 300, y, const Color(0x75978b86), .65);
    }
    for (var i = 0; i < 5; i++) {
      final x = 4.0 + i * 15;
      box(c, x, 99, 14, 7, 1.3, const Color(0xff666c82));
      box(c, x, 106, 14, 3, 1, const Color(0xff7d8190));
      line(c, x + 2, 109, x + 3, 113, const Color(0xff655f65), 1);
    }
  }

  void _gateHousing(Canvas c, double x, double y, double s,
      {required bool open}) {
    c.save();
    c.translate(x, y);
    c.scale(s);
    oval(c, 14, 0, 40, 6, const Color(0x36716164));
    box(c, 0, -19, 32, 19, 2, const Color(0xff9295a0));
    box(c, 1, -19, 30, 4, 1.4, const Color(0xffd0cbd0));
    box(c, 0, -16, 7, 15, 1, const Color(0xff657180));
    line(c, 9, -4, 29, -4, const Color(0xffb4b5bb), .75);
    box(c, 2, -22, 9, 5, 1.3, const Color(0xff434653));
    final led = open ? const Color(0xff9ef1ba) : const Color(0xffe49387);
    if (open) {
      outline(
          c,
          Path()
            ..moveTo(4, -19.4)
            ..lineTo(8.8, -19.4)
            ..moveTo(7, -21)
            ..lineTo(9, -19.4)
            ..lineTo(7, -17.9),
          led,
          .75);
    } else {
      line(c, 5, -20.5, 8, -17.8, led, .8);
      line(c, 5, -17.8, 8, -20.5, led, .8);
    }
    c.restore();
  }

  void _passRailGate(Canvas c) {
    final p = _highlightProgress(.61);
    final approach = (p / .34).clamp(0.0, 1.0);
    final pass = ((p - .51) / .43).clamp(0.0, 1.0);
    final reach =
        ((p - .27) / .13).clamp(0.0, 1.0) * ((.62 - p) / .13).clamp(0.0, 1.0);
    final open =
        ((p - .44) / .10).clamp(0.0, 1.0) * ((.98 - p) / .12).clamp(0.0, 1.0);
    final x = 55 + 96 * approach + 78 * pass;
    final y = 151 - 4 * approach - 20 * pass;

    _gateHousing(c, 162, 115, .75, open: false);
    _gateHousing(c, 160, 131, .86, open: open > .12);
    final barrier = 1 - open;
    fill(
        c,
        _storyPolygon([
          const Offset(170, 114),
          Offset(170 + 4 * barrier, 114 + 12 * barrier),
          Offset(170 + 4 * barrier, 123 + 12 * barrier),
          const Offset(170, 123),
        ]),
        const Color(0xb1bc655f));
    runner(c, Offset(x, y), false, true, 0, false, character,
        scale: .77 - .08 * pass,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.backpack,
        expression: CampusSpriteExpression.calm,
        frontHand: reach > 0 ? CampusHandPose.desk : null,
        headTilt: .17 * reach);
    if (reach > .72) {
      box(c, x + 22, y - 18, 5, 3, .65, const Color(0xfff3dfc8));
    }
    fill(
        c,
        _storyPolygon([
          const Offset(182, 137),
          Offset(182 - 4 * barrier, 137 - 10 * barrier),
          Offset(182 - 4 * barrier, 145 - 10 * barrier),
          const Offset(182, 145),
        ]),
        const Color(0xb1bc655f));
    _gateHousing(c, 174, 153, 1, open: open > .12);
  }

  void _drawRedLightCrossing(Canvas c, double t) {
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 93), const [
      Color(0xff858096),
      Color(0xffb29bb0),
      Color(0xffd0aea8),
    ]);
    final facade = _storyPolygon(const [
      Offset(12, 46),
      Offset(118, 49),
      Offset(229, 76),
      Offset(229, 111),
      Offset(12, 124),
    ]);
    fill(c, facade, const Color(0xffd9beb0));
    c.save();
    c.clipPath(facade);
    _ifGradient(c, const Rect.fromLTWH(22, 56, 205, 65), const [
      Color(0xff76788a),
      Color(0xffbeb2a9),
      Color(0xffc79c7b),
    ]);
    for (var i = 0; i < 14; i++) {
      final x = 23.0 + i * 15;
      final top = 53 + i * 1.6;
      final base = 123 - i * .82;
      line(c, x, top, x, base, const Color(0xff645e65), i == 6 ? 3.2 : 1.15);
      if (i % 3 != 0) {
        line(c, x + 3, base - 8, x + 12, base - 8.8, const Color(0xffeccc96),
            1.6);
        line(c, x + 3, top + 14, x + 11, top + 14, const Color(0x9deccba5), .7);
      }
    }
    line(c, 17, 84, 229, 95, const Color(0xff716977), 1.7);
    line(c, 17, 55, 229, 79, const Color(0xffe0c9b6), 4);
    line(c, 17, 118, 229, 107, const Color(0xffd8bdab), 3.4);
    c.restore();
    for (final (x, y, size) in const [
      (36.0, 114.0, 1.1),
      (170.0, 111.0, .84),
      (270.0, 110.0, .62)
    ]) {
      line(c, x, y, x + 5, y - 36 * size, const Color(0xff756557), 3 * size);
      for (var i = 0; i < 6; i++) {
        oval(
            c,
            x + (i % 3 - 1) * 13 * size,
            y - (33 + i * 3) * size,
            28 * size,
            24 * size,
            i.isEven ? const Color(0xff747c66) : const Color(0xff888a6d));
      }
    }
    fill(
        c,
        _storyPolygon(const [
          Offset(0, 123),
          Offset(300, 106),
          Offset(300, 148),
          Offset(0, 143),
        ]),
        const Color(0xff5e596c));
    line(c, 0, 124, 300, 106, const Color(0xffbaaaab), 1.7);
    for (var i = 0; i < 7; i++) {
      final x = 196.0 + i * 14;
      fill(
          c,
          _storyPolygon([
            Offset(x + 9, 113),
            Offset(x + 16, 112),
            Offset(x + 5, 136),
            Offset(x - 4, 135.5),
          ]),
          const Color(0xffded0c9));
    }
    fill(
        c,
        _storyPolygon(const [
          Offset(0, 143),
          Offset(300, 144),
          Offset(300, 162),
          Offset(0, 162),
        ]),
        const Color(0xffc0ada7));
    line(c, 0, 143, 300, 145, const Color(0xffead2bc), 1.5);
    for (var i = 0; i < 12; i++) {
      line(c, i * 27.0, 145, i * 30.0 - 14, 162, const Color(0x5d9c8988), .6);
    }
    line(c, 0, 153, 300, 154, const Color(0x5d9c8988), .65);
    final red = ((_highlightProgress(.55) - .19) / .08).clamp(0.0, 1.0);
    const pole = Color(0xff41434e);
    line(c, 265, 148, 265, 79, pole, 3.4);
    box(c, 257, 75, 16, 27, 3, pole);
    box(c, 259, 77, 12, 22, 2, const Color(0xff30313b));
    oval(c, 265, 83, 23 * red, 22 * red,
        const Color(0xfff66b5b).withValues(alpha: .27 * red));
    final stop =
        Color.lerp(const Color(0xff663e46), const Color(0xffff7163), red)!;
    dot(c, 265, 80, 1.45, stop);
    line(c, 265, 82, 265, 86, stop, 1.4);
    line(c, 262, 83.7, 268, 83.7, stop, 1.2);
    line(c, 263.7, 89, 265, 85, stop, 1.1);
    line(c, 265, 85, 266.5, 89, stop, 1.1);
    dot(c, 265, 95, 2.2,
        red > .05 ? const Color(0xff3e5553) : const Color(0xff87c8a8));
  }

  void _turnFromCrossing(Canvas c) {
    final p = _highlightProgress(.63);
    final waits = storyChoice?.id == 'if_stage3_decline:pride';
    final approachGroup = _cue(p, .07, .71);
    final catchUp = _resultCue('if_stage3_decline:pride');
    final groupX = 291 - 60 * approachGroup - 16 * catchUp;
    final groupY = 132 + 16 * catchUp;
    final wave = math.sin(2 * math.pi * p);
    _drawCrowdMember(c, Offset(groupX + 20, groupY - 4), 3,
        right: false, scale: .64, stride: .26 * wave);
    runner(c, Offset(groupX, groupY), true, false, .43 * wave, false,
        companion ?? character,
        scale: .72,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.raise);
    final approach = (p / .21).clamp(0.0, 1.0);
    final leave = waits ? 0.0 : ((p - .39) / .59).clamp(0.0, 1.0);
    final x = 172 + 30 * approach - 170 * leave * leave;
    final distance = leave > 0 ? leave * leave * 170 : approach * 30;
    final walking = p < .21 || leave > 0 && leave < 1;
    runner(c, Offset(x, 153), false, waits || p < .30,
        walking ? campusActorTravelStride(distance, .87) : 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .87,
        expression: walking
            ? CampusSpriteExpression.stern
            : CampusSpriteExpression.calm,
        headTilt: leave > 0 && leave < 1 ? .11 : 0);
  }

  void _drawRainyDorm(Canvas c, double t) {
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 104), const [
      Color(0xffa39b95),
      Color(0xffb5a79d),
      Color(0xff877d7e),
    ]);
    box(c, 0, 137, 300, 25, 0, const Color(0xff988a85));
    box(c, 0, 136, 300, 3, 0, const Color(0xff746b70));
    box(c, 50, 42, 199, 76, 1.5, const Color(0xff435569));
    const panes = Rect.fromLTWH(55, 47, 189, 64);
    c.save();
    c.clipRect(panes);
    _ifGradient(c, panes, const [
      Color(0xffb5c8d4),
      Color(0xffa1b7c7),
      Color(0xff516b80),
      Color(0xff354e63),
    ]);
    for (final (x, y, w) in const [
      (71.0, 73.0, 32.0),
      (119.0, 82.0, 41.0),
      (185.0, 70.0, 63.0)
    ]) {
      box(c, x, y, w, 42, 0, const Color(0x827b90a0));
      line(c, x, y, x + w, y - 2, const Color(0x888394a3), 2);
      for (var i = 0; i < 4; i++) {
        box(c, x + 3 + i * w / 4, y + 6, w / 6, 7, .3, const Color(0x52536576));
      }
    }
    for (var i = 0; i < 16; i++) {
      oval(c, 53 + i * 12.9, 102 - i * 13 % 11, 25, 17 + i % 4 * 4,
          i.isEven ? const Color(0x8e354e58) : const Color(0x8e46626a));
    }
    final seconds = spriteMotionSeconds;
    final phase = sceneAmbientPhase == null || seconds == null
        ? .32
        : CampusAmbientEffect.rain.phase(seconds);
    for (var i = 0; i < 50; i++) {
      final x = 51 + (i * 41 % 202).toDouble();
      final y = 39 + ((i * 19.0 + phase * 74 * (i.isEven ? 3 : 2)) % 74);
      line(
          c,
          x,
          y,
          x - 2 - i % 3,
          y + 7 + i % 9,
          const Color(0xffd4e5ef).withValues(alpha: .18 + (i % 5) * .045),
          i % 4 == 0 ? .87 : .48);
    }
    for (var i = 0; i < 15; i++) {
      final dy = 50 + ((i * 17.0 + phase * 63) % 63);
      final dx = 59.0 + i * 12.5;
      outline(
          c,
          Path()
            ..moveTo(dx + 1, dy - 6)
            ..quadraticBezierTo(dx - 1, dy - 1, dx, dy + 2),
          const Color(0xaac1d9e6),
          .55);
      oval(c, dx, dy + 2, 1.6, 2.6, const Color(0xa9d0e4ee));
    }
    c.restore();
    box(c, 147, 46, 3.2, 67, 0, const Color(0xff3f5267));
    box(c, 48, 112, 204, 5, 1, const Color(0xff727986));
    line(c, 48, 112, 252, 112, const Color(0xffabb7c3), 1);
    box(c, 0, 35, 27, 109, 1, const Color(0xff7b6458));
    box(c, 4, 53, 21, 87, 1, const Color(0xff9a7d68));
    for (final y in [71.0, 95.0, 120.0]) {
      box(c, 4, y, 23, 2, 0, const Color(0xffb6977f));
      box(c, 7, y - 9, 6, 8, 0, const Color(0xff8b9699));
      box(c, 15, y - 6, 7, 5, 0, const Color(0xffc2a995));
    }
    box(c, 28, 37, 4.8, 112, 1, const Color(0xffb7957d));
    box(c, 44, 51, 4.4, 97, 1, const Color(0xff9a7867));
    for (var i = 0; i < 5; i++) {
      box(c, 31, 64.0 + i * 16.7, 15, 3.2, 1, const Color(0xffb49783));
    }
    for (var i = 0; i < 4; i++) {
      box(c, 245 + i * 3.3, 34, 4, 96 - i * 2, 1,
          i.isEven ? const Color(0xff748393) : const Color(0xff606d7d));
    }
    box(c, 268, 58, 32, 58, 0, const Color(0xffaa7e73));
    line(c, 275, 123, 275, 152, const Color(0xff786357), 2.7);
    box(c, 260, 119, 40, 6, 1, const Color(0xffbc997e));
    line(c, 292, 118, 291, 98, const Color(0xffe3c5ab), 1.5);
    line(c, 291, 98, 280, 93, const Color(0xffe3c5ab), 1.4);
    oval(c, 280, 96, 11, 6.5, const Color(0xfff0d3b4));
    oval(c, 281, 119, 29, 4.5, const Color(0x53ffcf93));
  }

  void _lieByRainWindow(Canvas c) {
    final phase = sceneAmbientPhase;
    final breath = phase == null ? 0.0 : math.sin(phase * 2 * math.pi) * .9;
    oval(c, 154, 151, 174, 10, const Color(0x544a4c60));
    box(c, 67, 125, 171, 23, 4, const Color(0xff9d7d71));
    box(c, 72, 125, 160, 17, 4, const Color(0xffd4c8bd));
    box(c, 104, 125, 44, 14, 4, const Color(0xffd0d8dd));
    line(c, 75, 147, 73, 153, const Color(0xff705b5c), 2.9);
    line(c, 228, 147, 230, 153, const Color(0xff705b5c), 2.9);
    runner(c, Offset(171, 129 + .4 * breath), false, true, 0, false, character,
        lyingDown: true,
        blocking: CampusActorBlocking.fixedMark,
        scale: .98,
        expression: phase != null && phase > .66 && phase < .89
            ? CampusSpriteExpression.calm
            : CampusSpriteExpression.tired,
        frontHand: CampusHandPose.hold,
        rearHand: CampusHandPose.desk);
    box(c, 149, 120 - breath, 78, 24 + breath, 6, const Color(0xff819ca7));
    box(c, 148, 121 - breath, 5, 22 + breath, 2, const Color(0xffadc0c5));
    for (final y in [131.0, 137.0]) {
      line(c, 156, y - breath * .35, 221, y, const Color(0xff98aeb6), .8);
    }
  }

  bool _drawRoommateMilestoneProps(Canvas c) {
    final phase = sceneAmbientPhase ?? .5;
    switch (spec.activity) {
      case CampusSceneActivity.roommateParcels:
        _roommateParcels(c, phase);
      case CampusSceneActivity.roommatePacking:
        _roommatePacking(c, phase);
      default:
        return false;
    }
    return true;
  }

  void _cardboardParcel(Canvas c, double x, double y, double w, double h) {
    fill(
        c,
        _storyPolygon([
          Offset(x, y),
          Offset(x + 7, y - 4),
          Offset(x + w + 7, y - 4),
          Offset(x + w + 7, y + h - 4),
          Offset(x + w, y + h),
          Offset(x, y + h),
        ]),
        const Color(0xffa77959));
    _propBox(c, x, y, w, h, .9, const Color(0xffc59a74));
    fill(
        c,
        _storyPolygon([
          Offset(x, y),
          Offset(x + 7, y - 4),
          Offset(x + w + 7, y - 4),
          Offset(x + w, y),
        ]),
        const Color(0xffe1b88c));
    box(c, x + w * .56, y, 3.2, h * .42, .4, const Color(0xffead0a6));
    box(c, x + 3, y + 4, w * .37, 4, .4, const Color(0xfff2e3cb));
    line(c, x + 4, y + 6, x + w * .37 + 1, y + 6, const Color(0xff826f62), .55);
  }

  void _roommateParcels(Canvas c, double phase) {
    box(c, 249, 52, 45, 83, 2, const Color(0xff816557));
    box(c, 253, 55, 37, 77, 1.3, const Color(0xff9c8d87));
    fill(
        c,
        _storyPolygon(const [
          Offset(255, 55),
          Offset(278, 61),
          Offset(278, 142),
          Offset(255, 132),
        ]),
        const Color(0xffb78f73));
    line(c, 256, 57, 256, 131, const Color(0xffdec2a0), 1.3);
    line(c, 268, 101, 274, 102.5, const Color(0xff5b5055), 1.6);
    oval(c, 231, 143, 48, 8, const Color(0x3d675457));
    _cardboardParcel(c, 212, 128, 32, 15);
    _cardboardParcel(c, 219, 117, 23, 11);
    final point = math.sin(phase * math.pi) * 7;
    runner(c, const Offset(132, 151), false, true, 0, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: spriteExpression(false));
    runner(c, const Offset(181, 147), true, phase > .55, 0, false,
        companion ?? character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.desk, handMotion: point.clamp(0.0, 1.0),
        expression: spriteExpression(true));
  }

  void _roommatePacking(Canvas c, double phase) {
    box(c, 246, 63, 26, 27, 1.4, const Color(0xfff0e5d5));
    box(c, 246, 63, 26, 5, 1.2, const Color(0xffb78378));
    for (var i = 0; i < 4; i++) {
      line(c, 250, 72 + i * 4.0, 269, 72 + i * 4.0, const Color(0xffbaaa9a),
          .55);
    }
    final lift = math.sin(phase * math.pi);
    runner(c, const Offset(113, 148), false, true, 0, false, character,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.desk, handMotion: lift.clamp(0.0, 1.0),
        heldCloth: true,
        expression: spriteExpression(false));
    runner(c, const Offset(207, 148), true, false, 0, false,
        companion ?? character,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.raise,
        expression: spriteExpression(true));

    oval(c, 154, 153, 65, 9, const Color(0x5068545e));
    box(c, 136, 120, 41, 18, 3, const Color(0xff6d7584));
    box(c, 139, 122, 35, 13, 2, const Color(0xff9ba5b0));
    line(c, 143, 130, 170, 130, const Color(0xffd6d8d0), .8);
    box(c, 128, 134, 59, 17, 3, const Color(0xff626d7f));
    box(c, 131, 135, 53, 9, 2, const Color(0xffadb5b9));
    box(c, 135, 135, 19, 6, 1, const Color(0xffca9383));
    box(c, 156, 135, 17, 6, 1, const Color(0xff7e9796));
    line(c, 133, 146, 181, 146, const Color(0xffa1acbc), .9);
    box(c, 151, 150, 13, 3.4, 1, const Color(0xff4a5160));

    final fall =
        Curves.easeInOut.transform(((phase - .08) / .42).clamp(0.0, 1.0));
    c.save();
    c.translate(255 - 67 * fall, 87 + 35 * fall);
    c.rotate(.47 * (1 - fall) - .16 + math.sin(fall * math.pi) * .28);
    box(c, -8, -10, 16, 20, .8, const Color(0xfff2d691));
    for (var i = 0; i < 4; i++) {
      final y = -6.0 + i * 4.2;
      dot(c, -5, y, .65, const Color(0xff9d7957));
      line(c, -2.5, y, 4.5, y, const Color(0xff9d7957), .65);
      if (i < 2) {
        line(c, -6, y - .5, 5.5, y + .65, const Color(0xffaa655f), .7);
      }
    }
    c.restore();
  }
}
