part of 'campus_event_scene.dart';

extension _CampusIfTransitArt on _EventPainter {
  void _drawTransportHall(Canvas c, {required bool airport}) {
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
    _propBox(c, 99, 63, 62, 20, 1, const Color(0xff393943));
    for (var row = 0; row < 4; row++) {
      final y = 67.0 + row * 4;
      for (var col = 0; col < 5; col++) {
        final x = 103.0 + col * 11;
        line(c, x, y, x + 3 + (row + col) % 4, y,
            col == 4 ? const Color(0xffb6d88a) : const Color(0xffe3b27a), .9);
      }
    }
    box(c, 171, 71, 40, 10, 1, const Color(0xff445a70));
    if (airport) {
      const ink = Color(0xfff5eee1);
      line(c, 184, 78, 197, 73, ink, 1.4);
      line(c, 188, 76, 185, 73, ink, 1.2);
      line(c, 191, 75, 189, 71.8, ink, 1.15);
      line(c, 191, 75, 194, 79.5, ink, 1.15);
    } else {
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
    }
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

  void _passRailGate(Canvas c, {bool suitcase = false, double still = .61}) {
    final p = _ifSceneExitProgress(still);
    final approach = _sceneTravel(p, 0, .34);
    final pass = _sceneTravel(p, .49, .71);
    final exit = _sceneTravel(p, .71, 1);
    final reach =
        ((p - .27) / .13).clamp(0.0, 1.0) * ((.62 - p) / .13).clamp(0.0, 1.0);
    final open =
        ((p - .44) / .10).clamp(0.0, 1.0) * ((.98 - p) / .12).clamp(0.0, 1.0);
    final x = 55 + 96 * approach + 78 * pass + 106 * exit;
    final y = 151 - 4 * approach - 20 * pass - 2 * exit;
    final actorScale = .77 - .08 * pass;
    final stride = p < .34
        ? _sceneStride(96 * approach, 96, .77)
        : p >= .49 && p < 1
            ? campusActorTravelStride(78 * pass + 106 * exit, .72)
            : 0.0;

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
    if (suitcase) {
      final sx = x - 16 * actorScale;
      final sy = y - 16 * actorScale;
      line(c, x - 3 * actorScale, y - 20 * actorScale, sx + 4 * actorScale,
          sy + 2 * actorScale, const Color(0xff667782), 1.0 * actorScale);
      _propBox(c, sx - 6 * actorScale, sy + 1 * actorScale, 11 * actorScale,
          13 * actorScale, 1.8 * actorScale, const Color(0xff8198aa));
      dot(c, sx - 4 * actorScale, sy + 14.5 * actorScale, 1.3 * actorScale,
          const Color(0xff4d616c));
      dot(c, sx + 3 * actorScale, sy + 14.5 * actorScale, 1.3 * actorScale,
          const Color(0xff4d616c));
    }
    runner(c, Offset(x, y), false, true, stride, false, character,
        scale: actorScale,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: suitcase ? _SpriteBag.none : _SpriteBag.backpack,
        expression: p < .49
            ? CampusSpriteExpression.calm
            : CampusSpriteExpression.smile,
        authoredExpression: true,
        frontHand: reach > 0 ? CampusHandPose.desk : null,
        heldProp: reach > .72
            ? (c, hand) => box(c, hand.dx - 2, hand.dy - 2, 5, 3, .65,
                const Color(0xfff3dfc8))
            : null,
        headTilt: .17 * reach);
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

  void _leaveDormOnce(Canvas c) {
    final p = _ifSceneExitProgress(0);
    final distance = 174 * _sceneTravel(p, .18, 1);
    runner(c, Offset(153 + distance, 149), false, true,
        _sceneStride(distance, 174, .82), false, character,
        scale: .82, blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: p < .18 ? CampusSpriteExpression.tired : CampusSpriteExpression.calm,
        authoredExpression: true);
  }

  void _drawRedLightCrossing(Canvas c, double t) {
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 93), const [
      Color(0xff7e8696),
      Color(0xffb9aab1),
      Color(0xffd9c0b5),
    ]);
    final facade = _storyPolygon(const [
      Offset(12, 46),
      Offset(118, 49),
      Offset(229, 76),
      Offset(229, 111),
      Offset(12, 124),
    ]);
    // Close the existing building's far end with its return wall. The
    // facade used to end at a clipped vertical slice with no side of the roof.
    fill(c, _storyPolygon(const [
      Offset(229, 76), Offset(253, 69), Offset(253, 107), Offset(229, 111),
    ]), const Color(0xffb7a6a1));
    fill(c, _storyPolygon(const [
      Offset(118, 49), Offset(145, 43), Offset(253, 69), Offset(229, 76),
    ]), const Color(0xffe0c9b6));
    line(c, 229, 77, 253, 70, const Color(0xfff0d4bb), 1.1);
    line(c, 229, 94, 253, 88, const Color(0xff84737b), 1.1);
    line(c, 229, 109, 253, 105, const Color(0xffd8bdab), 1.3);
    fill(c, facade, const Color(0xffd9beb0));
    c.save();
    c.clipPath(facade);
    _ifGradient(c, const Rect.fromLTWH(12, 46, 217, 78), const [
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
    _propBox(c, 257, 75, 16, 27, 3, pole);
    box(c, 259, 77, 12, 22, 2, const Color(0xff30313b));
    oval(c, 265, 83, 21 * red, 20 * red,
        const Color(0xffcf6a5b).withValues(alpha: .20 * red));
    final stop =
        Color.lerp(const Color(0xff66444a), const Color(0xffd96b5c), red)!;
    dot(c, 265, 80, 1.45, stop);
    line(c, 265, 82, 265, 86, stop, 1.4);
    line(c, 262, 83.7, 268, 83.7, stop, 1.2);
    line(c, 263.7, 89, 265, 85, stop, 1.1);
    line(c, 265, 85, 266.5, 89, stop, 1.1);
    dot(c, 265, 95, 2.2,
        red > .05 ? const Color(0xff3e5553) : const Color(0xff87c8a8));
  }

  void _turnFromCrossing(Canvas c) {
    final p = _ifSceneExitProgress(.63);
    final waits = storyChoice?.id == 'if_stage3_decline:pride';
    final approach = 30 * _sceneTravel(p, 0, .21);
    final leaveAt = waits ? .58 : .41;
    final leave = 241 * _sceneTravel(p, leaveAt, waits ? .93 : .80);
    final x = 172 + approach - leave;
    final playerStride = p <= .21
        ? _sceneStride(approach, 30, .87)
        : _sceneStride(leave, 241, .87);
    final catchUp = 70 * _sceneTravel(p, .03, waits ? .43 : .40);
    final follow = 261 * _sceneTravel(p, waits ? .62 : .56, .98);
    final lastFollow = 282 * _sceneTravel(p, waits ? .68 : .61, 1);
    final groupY = 133 + 13 * _cue(p, .29, .54);
    final wave = p >= .15 && p < .39;
    _drawCrowdMember(c, Offset(312 - catchUp - lastFollow, groupY - 3), 3,
        right: false,
        scale: .64,
        stride: p <= .43
            ? _sceneStride(catchUp, 70, .64)
            : _sceneStride(lastFollow, 282, .64),
        cheerful: waits && p >= .41);
    runner(c, Offset(291 - catchUp - follow, groupY), true, false,
        p <= .43 ? _sceneStride(catchUp, 70, .72) : _sceneStride(follow, 261, .72),
        false, character,
        scale: .72,
        blocking: CampusActorBlocking.fixedMark,
        expression: p >= .42 && waits
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        authoredExpression: true,
        frontHand: wave ? CampusHandPose.raise : null);
    // Signal the change of direction while both feet are still on the mark.
    final turnAt = leaveAt - .055;
    final lookBack = p >= .22 && p < turnAt;
    runner(c, Offset(x, 153), false, p < turnAt,
        playerStride, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .87,
        expression: p < .22
            ? CampusSpriteExpression.calm
            : waits && p >= .43
                ? CampusSpriteExpression.smile
                : p < .39
                    ? CampusSpriteExpression.surprise
                    : CampusSpriteExpression.stern,
        authoredExpression: true,
        headYaw: lookBack ? .75 : 0,
        headTilt: leave > 0 ? .08 : 0);
  }
}
