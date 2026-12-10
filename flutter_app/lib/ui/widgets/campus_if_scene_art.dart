part of 'campus_event_scene.dart';

extension _IfHighlightArt on _EventPainter {
  double _highlightProgress(double still) {
    if (progress >= _resultStart) return 1;
    if (sceneAmbientPhase == null && timelineMilliseconds == 0) return still;
    const span = _resultStart - campusEntranceEnd - .02;
    return ((progress - campusEntranceEnd - .01) / span).clamp(0.0, 1.0);
  }

  void _ifGradient(Canvas c, Rect rect, List<Color> colors,
      {bool sideways = false}) {
    if (const bool.fromEnvironment('CAMPUS_AUDIT_BACKDROPS') &&
        colors.every((color) => color.a == 1)) {
      auditOpaquePaint(c, rect);
    }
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
      if (i % 5 == 2) {
        oval(c, x + 2, y - 5, 16, 10, const Color(0xff84867f));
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
      final on = ((phase - .19 - i * .053) / .048).clamp(0.0, 1.0);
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

  double _ifSceneExitProgress(double still) {
    final choice = storyChoice;
    if (progress >= _resultStart && choice != null) {
      return choice.phase.clamp(0.0, 1.0);
    }
    return _highlightProgress(still);
  }

  double _sceneTravel(double p, double start, double end) =>
      campusOneWayTravelProgress(((p - start) / (end - start)).clamp(0.0, 1.0));

  double _sceneStride(double distance, double total, double scale) =>
      distance <= 0 || distance >= total
          ? 0
          : campusActorTravelStride(distance, scale);

  void _watchOverpass(Canvas c, {bool remain = false}) {
    final p = _ifSceneExitProgress(.46);
    final stays = remain || storyChoice?.id == 'if_stage3_enter:galaxy_railway';
    final turn = Curves.easeInOut.transform(_cue(p, .48, .60));
    final distance = stays ? 0.0 : 194 * _sceneTravel(p, .58, 1);
    final face = p < .25
        ? CampusSpriteExpression.calm
        : p < .49 || stays
            ? CampusSpriteExpression.sad
            : CampusSpriteExpression.smile;
    runner(c, Offset(141 + distance, 153), false, true,
        _sceneStride(distance, 194, .83), false, character,
        scale: .83,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: face,
        authoredExpression: true,
        headYaw: -1 + 2 * turn,
        headTilt: p >= .25 && p < .49 ? -.07 : .04,
        headShift: 1.8);
  }

  void _submitThenListen(Canvas c) => _renderIfDormDesk(c, listen: true);
  void _rewriteSharedDocument(Canvas c) => _renderIfDormDesk(c, listen: false);

  void _renderIfDormDesk(Canvas c, {required bool listen}) {
    final p = _highlightProgress(.61);
    final typing = listen ? p < .24 : p < .86;
    final saved = p >= (listen ? .25 : .86);
    final mutedCursors = p > .34;
    final rewritten = p >= .49;
    final puttingOn = listen && p >= .56 && p < .68;
    final headphonesOn = listen && p >= .68;
    const feet = Offset(76, 131);
    // Existing dorm desk surface spans x 29–140 at y 107.
    _propBox(c, 94, 82, 28, 22, 1.6, const Color(0xff485565));
    box(c, 96, 84, 24, 18.5, 1, const Color(0xffd8e3e3));
    box(c, 91, 104, 34, 2.5, .9, const Color(0xff8d9698));
    if (listen && saved) {
      for (var i = 0; i < 3; i++) {
        final y = 90.0 + i * 3.2;
        line(c, 99, y, 117 - i * 4, y, const Color(0xff749597), .8);
      }
      if (headphonesOn) {
        for (var i = 0; i < 4; i++) {
          final x = 109.0 + i * 2;
          final h = 1.1 + 1.7 * (.5 + .5 * math.sin(p * 21 + i * 1.3));
          line(c, x, 97 - h, x, 97 + h, const Color(0xff447582), .65);
        }
      }
    } else {
      final rows = listen || p < .35
          ? 5
          : rewritten
              ? 2 + ((p - .49) * 10).clamp(0, 3).floor()
              : 1;
      for (var i = 0; i < rows; i++) {
        final y = 87.0 + i * 2.75;
        line(c, 98.5, y, 117 - (i * 3 % 5), y,
            const Color(0xff8196a3), .68);
      }
      if (!listen && !mutedCursors) {
        line(c, 108, 89, 108, 91, const Color(0xffc78c85), 1.1);
        line(c, 114, 94, 114, 96, const Color(0xff84a796), 1.1);
      }
      final cursorY = 87 + 2.75 * (rows - 1);
      if (!saved && (p * 14).floor().isEven) {
        line(c, 109, cursorY - 1.1, 109, cursorY + 1.2,
            const Color(0xff456e91), .8);
      }
    }
    if (listen) {
      c.save();
      c.clipRect(const Rect.fromLTRB(192, 47, 232, 94));
      oval(c, 206, 85, 39, 11, const Color(0x42b9c5bc));
      oval(c, 222, 86, 21, 8, const Color(0x38f3d49c));
      outline(c, _storyPolygon(const [
        Offset(197, 80), Offset(207, 79), Offset(207, 85), Offset(197, 85),
      ]), const Color(0x4cc1d4dd), .6);
      c.restore();
    } else {
      // Keep Pride S2 late-night window dark without the greenish midnight room cast.
      c.save();
      c.clipRect(const Rect.fromLTRB(192, 47, 232, 94));
      box(c, 192, 47, 40, 47, 0, const Color(0xff233349));
      for (var i = 0; i < 7; i++) {
        final x = 194 + i * 5.0;
        box(c, x, 81 + (i % 3) * 3, 3.8, 12 - (i % 3) * 3, .3,
            const Color(0xff3c4c63));
        if (i.isEven) dot(c, x + 1.7, 87, .63, const Color(0xffffd78b));
      }
      dot(c, 225, 55, 3.2, const Color(0xffe6e6ec));
      line(c, 212, 47, 212, 94, const Color(0xfff2e9da), 1);
      line(c, 192, 72, 232, 72, const Color(0xfff2e9da), 1);
      c.restore();
    }
    final pose = puttingOn
        ? CampusHandPose.raise
        : typing
            ? CampusHandPose.desk
            : null;
    runner(c, feet, false, true, 0, false, character,
        seated: true,
        scale: .86,
        blocking: CampusActorBlocking.fixedMark,
        expression: listen && headphonesOn
            ? CampusSpriteExpression.smile
            : !listen && !saved
                ? CampusSpriteExpression.stern
                : CampusSpriteExpression.calm,
        authoredExpression: true,
        headTilt: typing ? .12 : -.06,
        frontHand: pose,
        handMotion: typing ? .5 + .5 * math.sin(p * 69) : 0,
        heldProp: puttingOn ? (canvas, at) => _ifHeadphones(canvas, at, .42) : null);
    if (headphonesOn) {
      _ifHeadphones(c, const Offset(76.6, 102.6), .86, tilt: -.06);
    }
  }

  void _ifHeadphones(Canvas c, Offset at, double scale, {double tilt = 0}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(tilt);
    c.scale(scale);
    const ink = Color(0xff515666);
    const cushion = Color(0xff788092);
    outline(c, Path()
      ..moveTo(-11.8, .5)..cubicTo(-11.8, -14.8, 11.8, -14.8, 11.8, .5), ink, 1.9);
    oval(c, -12.0, 1.2, 3.6, 6.8, ink);
    oval(c, 12.0, 1.2, 3.6, 6.8, ink);
    oval(c, -11.4, 1.2, 1.5, 4.6, cushion);
    oval(c, 11.4, 1.2, 1.5, 4.6, cushion);
    c.restore();
  }

  void _wrathIcedAmericanoHandoff(Canvas c, double p) {
    final step = _cue(p, .05, .44);
    final takesCup = p >= .52;
    final settle = _cue(p, .56, .82);
    final nod = math.sin(math.pi * _cue(p, .60, .86));
    final us = Offset(108 + 24 * step, 150);
    final them = Offset(185 - 27 * step, 150);
    void icedAmericano(Canvas canvas, Offset grip) {
      line(canvas, grip.dx + .9, grip.dy - 11.2, grip.dx + .2, grip.dy - 6.8,
          const Color(0xff4a545c), .85);
      box(canvas, grip.dx - 3.3, grip.dy - 7.0, 6.6, 11.2, 1.2,
          const Color(0xff5b3e30));
      box(canvas, grip.dx - 2.6, grip.dy - 6.0, 2.2, 2.0, .4,
          const Color(0xcce2eef2));
      box(canvas, grip.dx + .3, grip.dy - 5.4, 2.0, 1.9, .4,
          const Color(0xcce2eef2));
      box(canvas, grip.dx - 3.4, grip.dy - 2.5, 6.8, 3.8, .5,
          const Color(0xffd7c1a3));
      oval(canvas, grip.dx, grip.dy - 6.9, 7.0, 1.8, const Color(0xffe9e4d8));
    }
    final walking = step > 0 && step < 1;
    runner(c, them, true, false,
        walking ? campusActorTravelStride(27 * step, .90) : 0, false,
        _partner, scale: .90, blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none, authoredExpression: true,
        expression: !takesCup
            ? CampusSpriteExpression.calm
            : settle < .65
                ? CampusSpriteExpression.talk
                : CampusSpriteExpression.smile,
        headTilt: .11 * nod,
        frontHand: takesCup
            ? (settle < .45 ? CampusHandPose.chest : null)
            : CampusHandPose.hold,
        heldProp: takesCup ? null : icedAmericano);
    runner(c, us, false, true,
        walking ? campusActorTravelStride(24 * step, .92) : 0, false, character,
        scale: .92, blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none, authoredExpression: true,
        expression: takesCup
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        headTilt: takesCup ? .08 * nod : 0,
        frontHand: CampusHandPose.hold,
        heldProp: takesCup ? icedAmericano : null);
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
    if (setting == CampusSetting.dorm) {
      // Rain belongs to the real loft window; the existing mattress is the bed.
      const window = Rect.fromLTRB(193, 48, 231, 93);
      _drawSceneRain(c, window, drops: 16);
      runner(c, Offset(69, 63 + breath * .25), false, true, 0, false, character,
          lyingDown: true, blocking: CampusActorBlocking.fixedMark, scale: .74,
          authoredExpression: true, expression: CampusSpriteExpression.tired);
      box(c, 56, 54 - breath, 72, 12 + breath, 3, const Color(0xff899b93));
      return;
    }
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
        authoredExpression: true,
        expression: CampusSpriteExpression.tired,
        frontHand: CampusHandPose.hold,
        rearHand: CampusHandPose.desk);
    box(c, 149, 120 - breath, 78, 24 + breath, 6, const Color(0xff819ca7));
    box(c, 148, 121 - breath, 5, 22 + breath, 2, const Color(0xffadc0c5));
    for (final y in [131.0, 137.0]) {
      line(c, 156, y - breath * .35, 221, y, const Color(0xff98aeb6), .8);
    }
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
        _partner,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.desk, handMotion: point.clamp(0.0, 1.0),
        expression: spriteExpression(true));
  }

  void _roommatePacking(Canvas c, double phase) {
    _propBox(c, 246, 63, 26, 27, 1.4, const Color(0xfff0e5d5));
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
        _partner,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.raise,
        expression: spriteExpression(true));

    oval(c, 154, 153, 65, 9, const Color(0x5068545e));
    _propBox(c, 136, 120, 41, 18, 3, const Color(0xff6d7584));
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
