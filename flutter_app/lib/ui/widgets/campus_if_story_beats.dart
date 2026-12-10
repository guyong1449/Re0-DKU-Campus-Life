part of 'campus_event_scene.dart';

enum _IfStoryBeat {
  lastSlide,
  libraryReflection,
  alarmGoesQuiet,
  unexpectedLine,
  aheadOfThePrompt,
  oneWeekBack,
  nextWeeksReading,
  emptyHour,
  stalledLecture,
  travelAlbum,
  resaleTicket,
  restaurantBill,
  dismissReminder,
}

extension _IfStoryBeats on _EventPainter {
  void _drawIfStoryBeat(Canvas c, _IfStoryBeat beat) {
    final p = _highlightProgress(.58);
    switch (beat) {
      case _IfStoryBeat.lastSlide:
        _ifLastSlide(c, p);
      case _IfStoryBeat.libraryReflection:
        _ifLibraryReflection(c, p);
      case _IfStoryBeat.alarmGoesQuiet:
        _ifAlarmGoesQuiet(c, p);
      case _IfStoryBeat.unexpectedLine:
        _ifDigitalDesk(c, p, graph: false);
      case _IfStoryBeat.aheadOfThePrompt:
        _ifDigitalDesk(c, p, graph: true);
      case _IfStoryBeat.oneWeekBack:
        _ifMicrowaveCalendar(c, p);
      case _IfStoryBeat.nextWeeksReading:
        _ifLibraryPlanning(c, p, practiceExam: false);
      case _IfStoryBeat.emptyHour:
        _ifLibraryPlanning(c, p, practiceExam: true);
      case _IfStoryBeat.stalledLecture:
        _ifDormLecture(c, p);
      case _IfStoryBeat.travelAlbum:
        _ifDormAlbum(c, p);
      case _IfStoryBeat.resaleTicket:
      case _IfStoryBeat.restaurantBill:
      case _IfStoryBeat.dismissReminder:
        _ifPhoneDecision(c, p, beat);
    }
  }

  void _ifLastSlide(Canvas c, double p) {
    final turn = _cue(p, .21, .57);
    final applause = p < .23;
    // Align the projection screen on the tiered lecture hall wall with "翻回第七页，视线停在那一步没人提问的推导上".
    box(c, 100, 48, 100, 34, 1, const Color(0xfff5f1e4));
    box(c, 104, 51, 24, 4.2, .8, const Color(0xff526a7a));
    line(c, 105, 60, 158, 60, const Color(0xff6b7d85), 1);
    line(c, 105, 66, 172, 66, const Color(0xff6b7d85), 1);
    box(c, 104, 70, 70, 5.2, .8, const Color(0x33c27a5b));
    line(c, 105, 72.6, 172, 72.6, const Color(0xff9b5d47), 1.15);
    line(c, 180, 54, 195, 54, const Color(0xff8c9b99), .85);
    line(c, 187.5, 54, 187.5, 76, const Color(0xff8c9b99), .85);
    // Seated audience in the tiered lecture rows.
    const audience = [
      (pos: Offset(74, 104), right: true, scale: .56),
      (pos: Offset(224, 104), right: false, scale: .56),
      (pos: Offset(260, 93), right: false, scale: .52),
    ];
    for (final (i, seat) in audience.indexed) {
      final clap = applause && p > .04 + i * .04;
      _drawCrowdMember(c, seat.pos, i,
          right: seat.right,
          scale: seat.scale,
          seated: true,
          authoredBackground: true,
          cheerful: applause,
          handPose: clap ? CampusHandPose.chest : null,
          handMotion: clap ? .5 + .5 * math.sin(42 * p + i * 1.9) : 0);
    }
    // Lecture handout / notes resting on the front-left podium.
    _propBox(c, 22, 99, 22, 4.2, .8, const Color(0xffe8e1cd));
    line(c, 33, 99.6, 33, 102.8, const Color(0xff9a9282), .55);
    for (var i = 0; i < 3; i++) {
      line(c, 24, 100.1 + i * .8, 31.0 - i, 100.1 + i * .8,
          const Color(0xff809096), .45);
    }
    if (turn > 0 && turn < 1) {
      final curl = math.sin(math.pi * turn);
      fill(
          c,
          _storyPolygon([
            const Offset(33, 102.8),
            Offset(33 + 9 * (1 - turn * 2), 102.8 - 6.5 * curl),
            Offset(33 + 9 * (1 - turn * 2), 99.0 - 5.8 * curl),
            const Offset(33, 99.2),
          ]),
          const Color(0xfff7efda));
    }
    // Presenter standing beside the lecturer podium facing the hall / notes.
    runner(c, const Offset(66, 134), false, false, 0, false, character,
        scale: .82,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: turn < .15
            ? CampusSpriteExpression.calm
            : CampusSpriteExpression.stern,
        headTilt: .25 * turn,
        frontHand: CampusHandPose.desk,
        handMotion: turn);
  }

  void _drawLibrarySunsetGlazing(Canvas c, {bool soft = false}) {
    const windowRect = Rect.fromLTWH(0, 34, 300, 54);
    c.save();
    c.clipRect(windowRect);
    c.drawRect(
      windowRect,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(150, 34),
          const Offset(150, 88),
          soft
              ? const [
                  Color(0xff9a8194),
                  Color(0xffd79b7e),
                  Color(0xfff1c790),
                ]
              : const [
                  Color(0xff8c6d85),
                  Color(0xffd88a68),
                  Color(0xfff4be7d),
                ],
          const [0.0, 0.56, 1.0],
        ),
    );
    // Low sun glow near the right horizon.
    oval(c, 240, 74, 58, 22,
        const Color(0xffffe5ad).withValues(alpha: soft ? .34 : .46));
    dot(c, 240, 75, 9.5,
        const Color(0xfffff2cf).withValues(alpha: soft ? .55 : .74));
    // Soft dusk cloud bands.
    oval(c, 68, 51, 56, 9,
        const Color(0xffe6a98b).withValues(alpha: soft ? .34 : .44));
    oval(c, 166, 46, 66, 10,
        const Color(0xffeab18d).withValues(alpha: soft ? .30 : .40));
    oval(c, 212, 60, 44, 7,
        const Color(0xfff3c396).withValues(alpha: soft ? .32 : .42));
    // Subtle window mullions.
    for (final x in [57.0, 115.0, 173.0, 231.0]) {
      line(c, x, 34, x, 88, const Color(0x30fff0d6), .75);
    }
    line(c, 0, 58, 300, 58, const Color(0x28fff0d6), .75);
    c.restore();
    // Re-draw white structural columns and mezzanine rail in front of the glazing.
    for (final x in [28.0, 86.0, 144.0, 202.0, 260.0]) {
      box(c, x, 34, 8, 56, 0, const Color(0xfff3e5d2));
      box(c, x + 6.5, 34, 1.5, 56, 0, const Color(0x45d68a5c));
    }
    box(c, 0, 88, 300, 2.2, 0, const Color(0xffb58d6c));
    // Re-draw the five triangular pendant lights cleanly over the sunset sky.
    for (final x in [48.0, 106.0, 164.0, 222.0, 280.0]) {
      line(c, x, 34, x, 46, const Color(0xff6b5b59), .9);
      fill(
        c,
        _storyPolygon([
          Offset(x - 5.5, 51),
          Offset(x, 45.5),
          Offset(x + 5.5, 51),
        ]),
        const Color(0xfff5e6cc),
      );
      oval(c, x, 52, 8.5, 3.2,
          const Color(0xffffe2a6).withValues(alpha: soft ? .28 : .38));
    }
    // Warm slanted sunset light shafts across the reading floor.
    for (final startX in [64.0, 142.0, 214.0]) {
      fill(
        c,
        _storyPolygon([
          Offset(startX, 90),
          Offset(startX + 34, 90),
          Offset(startX + 8, 152),
          Offset(startX - 28, 152),
        ]),
        const Color(0xfff5c182).withValues(alpha: soft ? .10 : .15),
      );
    }
  }

  void _ifLibraryReflection(Canvas c, double p) {
    _drawLibrarySunsetGlazing(c);
    const warmGlass = Rect.fromLTRB(161, 55, 199, 77);
    // Light reflected in just one pane; the existing window frame remains.
    c.drawRect(
        warmGlass,
        Paint()
          ..shader = ui.Gradient.linear(
              warmGlass.topLeft,
              warmGlass.bottomRight,
              const [Color(0x10ffe5b6), Color(0x82ffe3aa)]));
    for (final x in [171.0, 183.0, 194.0]) {
      line(c, x - 3, 63, x + 3, 63, const Color(0x58fff0b7), .9);
    }
    _ifDeskDisplay(c, const Offset(102, 94), rows: 5);
    final rub = _cue(p, .34, .47) * (1 - _cue(p, .56, .70));
    if (p >= .45) _ifDeskGlasses(c, const Offset(80, 92));
    runner(c, const Offset(128, 124), false, false, 0, false, character,
        seated: true,
        scale: .84,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: p < .65
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.calm,
        frontHand: rub > 0 ? CampusHandPose.raise : CampusHandPose.desk,
        handMotion: rub,
        headYaw: p >= .65 ? .75 : -.2,
        headTilt: .21 - .34 * _cue(p, .62, .82));
    if (p < .37) _ifDeskGlasses(c, const Offset(121, 93), scale: .8);
  }

  void _ifDeskGlasses(Canvas c, Offset at, {double scale = 1}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(scale);
    const ink = Color(0xff494b57);
    for (final x in [-2.2, 2.2]) {
      outline(
          c,
          Path()
            ..addOval(
                Rect.fromCenter(center: Offset(x, 0), width: 3.8, height: 2.3)),
          ink,
          .62);
    }
    line(c, -.5, 0, .5, 0, ink, .55);
    c.restore();
  }

  void _ifDeskDisplay(Canvas c, Offset base, {required int rows}) {
    final x = base.dx, y = base.dy;
    _propBox(c, x - 14, y - 20, 28, 18, 1.4, const Color(0xff505e68));
    box(c, x - 12, y - 18, 24, 14, .7, const Color(0xffd7e5e5));
    for (var i = 0; i < rows; i++) {
      final lineY = y - 16 + i * 2.1;
      line(c, x - 9, lineY, x + 8 - (i * 3 % 5), lineY, const Color(0xff7b9ba7),
          .66);
    }
    box(c, x - 16, y - 2, 32, 2, .7, const Color(0xff889a9f));
  }

  void _ifDigitalDesk(Canvas c, double p, {required bool graph}) {
    final replyReady = p >= (graph ? .33 : .49);
    // Content slots onto the stock Digital Hub monitor (second seat).
    _propBox(c, 91, 70, 29, 14, .6, const Color(0xffd8e7e5));
    if (graph && replyReady) {
      final plotted = _cue(p, .30, .59);
      for (var i = 0; i < 7; i++) {
        if (i / 6 > plotted) break;
        final x = 94.0 + i * 3.7;
        final y = 81 - i * 1.42 - (i.isOdd ? .9 : 0);
        if (i > 0) {
          final previous = 81 - (i - 1) * 1.42 - (i.isEven ? .9 : 0);
          line(c, x - 3.7, previous, x, y, const Color(0xff477e9a), .85);
        }
        if (i == 6) dot(c, x, y, .8, const Color(0xff56948e));
      }
    } else {
      for (var i = 0; i < (replyReady ? 4 : 3); i++) {
        final y = 73.0 + i * 2.8;
        if (i == 3) box(c, 93, y - 1, 24, 2, .5, const Color(0xffaacdbf));
        line(c, 94, y, 117 - i * 2, y, const Color(0xff6f8c95), .62);
      }
    }
    if (!graph) {
      c.save();
      c.clipRect(const Rect.fromLTRB(22, 55, 71, 73));
      oval(c, 46, 64, 47, 8, const Color(0x4acddbd9));
      c.restore();
    }
    final recoil = _cue(p, .44, .65);
    final seat = (feet: Offset(72 - 4 * recoil, 120), scale: .77);
    runner(c, seat.feet, false, true, 0, false, character,
        seated: true,
        scale: .77,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: !replyReady
            ? CampusSpriteExpression.stern
            : graph
                ? CampusSpriteExpression.calm
                : CampusSpriteExpression.sad,
        headTilt: .17 - .37 * recoil,
        frontHand: replyReady ? CampusHandPose.chest : CampusHandPose.desk,
        handMotion: replyReady ? 0 : .5 + .5 * math.sin(61 * p));
  }

  void _ifMicrowaveCalendar(Canvas c, double p) {
    const appliance = Color(0xff6a7978);
    final finished = p >= .57;
    final trayTurn = -math.min(p / .57, 1.0) * 6 * math.pi;
    final hum = .5 + .5 * math.sin(p * 6 * math.pi);
    final chime = _cue(p, .50, .86);
    final chimePulse = chime > 0 && chime < 1 ? math.sin(chime * math.pi) : 0.0;
    final flash = math.sin(_cue(p, .50, .70) * math.pi) * .35;
    final flicker = chime > 0 && chime < 1
        ? .45 + .55 * math.sin(chime * math.pi)
        : 0.0;
    // Draw clean pendant lampshades over both ceiling light cords (x=52, x=188).
    for (final (x, warm) in [(52.0, false), (188.0, true)]) {
      final glowAlpha = warm
          ? (.16 + .20 * flicker)
          : .14;
      oval(
        c,
        x,
        54,
        warm ? 22 + chimePulse * 8 : 16,
        warm ? 7.5 + chimePulse * 2.5 : 5.5,
        (warm ? const Color(0xffffeab0) : const Color(0xffe6f0ea))
            .withValues(alpha: glowAlpha),
      );
      // Socket cap and trapezoidal pendant lampshade.
      box(c, x - 2.4, 43.2, 4.8, 2.2, .5, const Color(0xff5a6666));
      fill(
        c,
        _storyPolygon([
          Offset(x - 4.0, 45.2),
          Offset(x + 4.0, 45.2),
          Offset(x + 9.2, 51.6),
          Offset(x - 9.2, 51.6),
        ]),
        const Color(0xff677574),
      );
      line(c, x - 8.6, 51.4, x + 8.6, 51.4, const Color(0xffcad4cf), .85);
      // Warm bulb peeking beneath the shade rim.
      oval(
        c,
        x,
        52.4,
        4.6,
        2.2,
        (warm ? const Color(0xfffff4cc) : const Color(0xffeaf2ec))
            .withValues(alpha: warm ? (.72 + .24 * flicker) : .62),
      );
    }
    if (flicker > 0) {
      oval(
        c,
        188,
        56,
        24 + chimePulse * 8,
        8.0 + chimePulse * 2.5,
        const Color(0xffffeab0).withValues(alpha: .20 * flicker),
      );
    }
    oval(c, 188, 55, 16, 5,
        const Color(0xff676254).withValues(alpha: flash * .28));
    box(c, 124, 123, 78, 25, 1.2, const Color(0xff7e8d80));
    box(c, 121, 119, 84, 5, 1, const Color(0xffe4d5b8));
    oval(
      c,
      158,
      121,
      34 + chimePulse * 10,
      4.8 + chimePulse * 1.8,
      const Color(0xfff5d48a).withValues(
        alpha: finished ? .12 + chimePulse * .32 : .24 + hum * .10,
      ),
    );
    _propBox(c, 142, 98, 43, 21, 2.1, appliance);
    final cavityColor = Color.lerp(
      finished
          ? const Color(0xff6a6655)
          : Color.lerp(const Color(0xff8e7344), const Color(0xffcfa052), hum)!,
      const Color(0xffffecc2),
      chimePulse * .68,
    )!;
    box(c, 144, 100, 29, 16, 1, cavityColor);
    oval(
      c,
      158,
      108,
      20,
      9.5,
      const Color(0xfffff0c2).withValues(
        alpha: finished ? chimePulse * .42 : .18 + hum * .14,
      ),
    );
    oval(c, 158, 111, 21, 4.6, const Color(0xffb6a36e));
    oval(c, 158 + math.cos(trayTurn) * 3.5, 110 + math.sin(trayTurn), 9, 4,
        const Color(0xffe9d8a3));
    box(c, 175, 100, 8, 5.2, .6, const Color(0xff3d4d4d));
    final countdown = finished ? 0 : (3 - (p / .57 * 3).floor()).clamp(1, 3);
    if (!finished || flicker > .4 || p > .78) {
      _actionLabel(
        c,
        '0:0$countdown',
        const Offset(179, 102.6),
        2.9,
        finished ? const Color(0xfffff2b8) : const Color(0xffe6c88d),
      );
    }
    dot(
      c,
      179,
      108.5,
      1.0,
      finished
          ? const Color(0xffffe28a).withValues(alpha: .45 + .55 * flicker)
          : Color.lerp(const Color(0xff89b58f), const Color(0xffe7c66d), hum)!,
    );
    dot(c, 179, 113, 1.9, const Color(0xff3d4d4d));
    dot(c, 179, 113, 1.3, const Color(0xffa9bd9a));
    line(
      c,
      179,
      113,
      179 + 1.3 * math.cos(trayTurn),
      113 + 1.3 * math.sin(trayTurn),
      const Color(0xff3d4d4d),
      .7,
    );
    if (chimePulse > .05) {
      for (var i = 0; i < 2; i++) {
        final r = 3.0 + chime * (5.8 + i * 3.2);
        outline(
          c,
          Path()
            ..addArc(
              Rect.fromCircle(center: const Offset(183, 97), radius: r),
              -1.35,
              1.15,
            ),
          const Color(0xffffe9a6)
              .withValues(alpha: chimePulse * (.82 - i * .26)),
          1.1 - i * .25,
        );
      }
      const rewindCenter = Offset(160, 87);
      final rewindRadius = 6.0 + chime * 3.0;
      final rewindColor =
          const Color(0xffcfe8df).withValues(alpha: chimePulse * .88);
      outline(
        c,
        Path()
          ..addArc(
            Rect.fromCircle(center: rewindCenter, radius: rewindRadius),
            -.25,
            -math.pi * 1.35,
          ),
        rewindColor,
        1.1,
      );
      const tipAngle = -.25 - math.pi * 1.35;
      final tip = rewindCenter +
          Offset(math.cos(tipAngle) * rewindRadius,
              math.sin(tipAngle) * rewindRadius);
      line(c, tip.dx, tip.dy, tip.dx - 2.1, tip.dy - 1.3, rewindColor, 1.0);
      line(c, tip.dx, tip.dy, tip.dx + 1.5, tip.dy - 2.0, rewindColor, 1.0);
    }
    runner(c, const Offset(111, 150), false, true, 0, false, character,
        scale: .92,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: finished
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm,
        headYaw: finished ? -.18 : .65,
        headTilt: finished ? .20 : 0,
        frontHand: finished ? CampusHandPose.hold : null,
        heldProp: !finished
            ? null
            : (canvas, at) {
                _heldStoryPhone(canvas, at);
                final offset = p < .72 ? 0.0 : 2.35;
                box(canvas, at.dx - 2.1, at.dy - 3.9, 3.7, 5.7, .55,
                    const Color(0xffdde8e6));
                line(canvas, at.dx - 1.6, at.dy - 2.5, at.dx + 1.1, at.dy - 2.5,
                    const Color(0xff738c9a), .45);
                dot(canvas, at.dx - .4, at.dy + .7 - offset, .56,
                    const Color(0xff5e82aa));
              });
  }

  void _ifLibraryPlanning(Canvas c, double p, {required bool practiceExam}) {
    if (!practiceExam && sceneLighting == CampusSceneLighting.evening) {
      _drawLibrarySunsetGlazing(c, soft: true);
    }
    final turn = _cue(p, .41, .66);
    const before = Color(0xffc7dcd8), after = Color(0xffe0bd87);
    if (practiceExam) {
      _ifCalendarSheet(c, const Offset(192, 94), compact: turn > .62);
      if (turn > 0) {
        final x = 239 - 23 * turn;
        _propBox(c, x, 86, 20, 8, .8, const Color(0xfff5ebd7));
        for (var i = 0; i < 4; i++) {
          final y = 88 + i * 1.35;
          line(c, x + 2, y, x + (i.isEven ? 15 : 11), y,
              const Color(0xff8fa2a4), .45);
        }
      }
    } else {
      _ifDeskDisplay(c, const Offset(207, 94), rows: 1);
      _propBox(c, 221, 88, 14, 6, .6, const Color(0xfff1e7ce));
      line(c, 225, 90, 232, 90, const Color(0xff849b9e), .55);
      if (p > .19) {
        line(c, 222, 91, 223, 92, const Color(0xff6f9883), .65);
        line(c, 223, 92, 225, 89.8, const Color(0xff6f9883), .65);
      }
      box(c, 211, 82, 6, 4, .7, after);
      box(c, 198 + 14 * turn, 80, 4, 5, .6, before);
    }
    runner(c, const Offset(177, 123), false, true, 0, false, character,
        seated: true,
        scale: .84,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: p < .41 && practiceExam
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.calm,
        headYaw: practiceExam ? -.55 * (1 - turn) : .25,
        headTilt: .03 + turn * .16,
        frontHand: practiceExam && turn == 0 ? null : CampusHandPose.desk,
        handMotion: turn);
  }

  void _ifCalendarSheet(Canvas c, Offset at, {bool compact = false}) {
    final x = at.dx, y = at.dy;
    _propBox(c, x, y - 9, compact ? 13 : 19, 9, .6, const Color(0xfff4e8d1));
    const fills = [Color(0xff8facc7), Color(0xffd2a092), Color(0xff9bbb9e)];
    final columns = compact ? 3 : 5;
    for (var col = 0; col < columns; col++) {
      for (var row = 0; row < 2; row++) {
        box(c, x + 1.5 + col * 3.1, y - 7.5 + row * 3, 2.45, 2.0, .25,
            fills[(col + 2 * row) % fills.length]);
      }
    }
  }

  void _ifDormLecture(Canvas c, double p) {
    final look = _cue(p, .35, .67);
    _ifDeskDisplay(c, const Offset(109, 107), rows: 0);
    box(c, 99, 90, 20, 12, .6,
        p < .38 ? const Color(0xff566b7a) : const Color(0xff7c9ca7));
    if (p < .38) {
      outline(
          c,
          Path()
            ..arcTo(const Rect.fromLTWH(106, 93, 5.8, 5.8), p * 30, 4.3, true),
          const Color(0xffe4e9da),
          .85);
    }
    c.save();
    c.clipRect(const Rect.fromLTRB(192, 47, 232, 94));
    box(c, 192, 47, 40, 47, 0,
        const Color(0xff20394f).withValues(alpha: .69 * look));
    dot(c, 222, 55, 2.4, const Color(0xffe1dccb).withValues(alpha: look));
    c.restore();
    runner(c, const Offset(82, 131), false, true, 0, false, character,
        seated: true,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: p < .37
            ? CampusSpriteExpression.stern
            : CampusSpriteExpression.tired,
        headYaw: .15 + .75 * look,
        headTilt: .16 - .32 * look,
        frontHand: p < .42 ? CampusHandPose.desk : null,
        handMotion: p < .42 ? .5 : 0);
  }

  void _ifDormAlbum(Canvas c, double p) {
    _ifCalendarSheet(c, const Offset(113, 107));
    final swipe = _cue(p, .27, .5);
    const seat = (feet: Offset(92, 131), scale: .87);
    runner(c, seat.feet, false, true, 0, false, character,
        seated: true,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: p < .35
            ? CampusSpriteExpression.calm
            : CampusSpriteExpression.smile,
        headTilt: .14 + .10 * swipe,
        frontHand: CampusHandPose.hold,
        handMotion: swipe, heldProp: (canvas, at) {
      _heldStoryPhone(canvas, at);
      const colors = [Color(0xff9bbb9e), Color(0xffc6a385), Color(0xff7194ae)];
      for (var i = 0; i < 4; i++) {
        final phase = (i + (swipe * 3).floor()) % colors.length;
        box(canvas, at.dx - 1.9 + (i % 2) * 2, at.dy - 3.5 + (i ~/ 2) * 2.7,
            1.55, 2.1, .25, colors[phase]);
      }
    });
  }

  void _ifPhoneDecision(Canvas c, double p, _IfStoryBeat beat) {
    final restaurant = beat == _IfStoryBeat.restaurantBill;
    final ticket = beat == _IfStoryBeat.resaleTicket;
    final choice = _cue(p, .37, .52);
    final off = restaurant && p > .86;
    if (restaurant) {
      // QR stand sits on the existing right-hand bistro table.
      _propBox(c, 219, 97, 7, 10, .6, const Color(0xff6b899b));
      box(c, 220, 98, 5, 6, .3, const Color(0xfff1e8d4));
      for (var y = 0; y < 4; y++) {
        for (var x = 0; x < 4; x++) {
          if ((2 * x + 3 * y + x * y) % 5 < 3) {
            box(c, 220.6 + x * .9, 98.8 + y * .9, .7, .7, 0,
                const Color(0xff4d6470));
          }
        }
      }
    }
    final distance = restaurant ? 132 * _sceneTravel(p, .53, 1) : 0.0;
    runner(c, restaurant ? Offset(203 + distance, 144) : const Offset(87, 131),
        false, true, _sceneStride(distance, 132, .89), false, character,
        seated: !restaurant,
        scale: .89,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: p < .32
            ? CampusSpriteExpression.calm
            : p < .61 || restaurant
                ? CampusSpriteExpression.stern
                : CampusSpriteExpression.smile,
        headTilt: off ? 0 : .14,
        frontHand: off ? null : CampusHandPose.hold,
        handMotion: off ? 0 : choice,
        heldProp: off
            ? null
            : (canvas, hand) {
                _heldStoryPhone(canvas, hand);
                if (restaurant && p < .45) {
                  line(
                      canvas,
                      hand.dx - 1.9,
                      hand.dy - 2.4 + choice * 3.6,
                      hand.dx + 1.8,
                      hand.dy - 2.4 + choice * 3.6,
                      const Color(0xff5eaaae),
                      .64);
                  return;
                }
                if (ticket) {
                  box(canvas, hand.dx - 2, hand.dy - 3.6, 4, 3.3, .55,
                      const Color(0xff97a9bb));
                  if (p > .62) {
                    dot(canvas, hand.dx + 1.15, hand.dy - 3.1, .73,
                        const Color(0xffce886f));
                  }
                } else {
                  if (restaurant || choice < .93) {
                    final swipe = restaurant ? 0.0 : choice * 2.3;
                    box(canvas, hand.dx - 1.95 + swipe, hand.dy - 3.55,
                        3.9 - swipe, 1.45, .34, const Color(0xffc69484));
                  }
                  box(canvas, hand.dx - 1.95, hand.dy - 1.35, 3.9, 1.5, .34,
                      const Color(0xffabc9ad));
                }
              });
  }

  void _ifAlarmGoesQuiet(Canvas c, double p) {
    final tick = p < .53 ? math.sin(p * math.pi * 16) : 0.0;
    const alarm = Offset(108, 76);
    _propBox(
        c, alarm.dx + tick - 4, alarm.dy - 6, 8, 9, 2, const Color(0xffc08f75));
    dot(c, alarm.dx + tick, alarm.dy - 1.6, 2.45, const Color(0xffead6ae));
    line(c, alarm.dx + tick, alarm.dy - 1.6, alarm.dx + tick + 1.1,
        alarm.dy - 3.2, const Color(0xff594d4a), .57);
    box(c, 65, 104, 9, 2.5, .8, const Color(0xff59636a));
    box(c, 65.8, 104.2, 6.9, 1.2, .4, const Color(0xff86ad9d));
    final breath = sceneAmbientPhase == null
        ? 0.0
        : .55 * math.sin(sceneAmbientPhase! * 2 * math.pi);
    runner(c, Offset(101, 54 + breath), false, true, 0, false, character,
        lyingDown: true,
        scale: .63,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: CampusSpriteExpression.tired);
    box(c, 86, 49 - breath, 39, 9 + breath, 2, const Color(0xff8ba298));
  }
}
