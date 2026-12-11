part of 'campus_event_scene.dart';

extension _StoryActionFixes on _EventPainter {
  double _storyActivityPhase(double t) =>
      sceneAmbientPhase ??
      (t >= _resultStart || timelineMilliseconds <= 0
          ? 0.0
          : (t / _resultStart).clamp(0.0, 1.0));

  double _printCornerPhase(double t) =>
      sceneAmbientPhase == null &&
              (timelineMilliseconds <= 0 || t >= _resultStart)
          ? .72
          : _storyActivityPhase(t);

  void _actionLabel(
      Canvas c, String label, Offset center, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
            color: color, fontSize: size, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(c, center - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  void _drawCounterMicrowave(Canvas c, double phase, {required bool oneShot}) {
    const steel = Color(0xff657679);
    const ink = Color(0xff3d4d4d);
    const screen = Color(0xffe4d5a4);
    const base = Color(0xff6d8279);
    final cycle = oneShot ? phase.clamp(0.0, 1.0) : (phase * 3) % 1.0;
    final countdown = (3 - (cycle * 4).floor()).clamp(0, 3);
    final chime = cycle >= .75 && cycle < 1 ? (cycle - .75) / .25 : 0.0;
    final chimePulse = chime > 0 ? math.sin(chime * math.pi) : 0.0;
    final hum = .5 + .5 * math.sin(phase * 18 * math.pi);
    final flicker = chime > 0
        ? (chime < .28 || (chime > .52 && chime < .76) ? 1.0 : .15)
        : 0.0;
    // Overhead lamp flicker synced to the microwave chime ("顶灯闪了一下").
    if (chime > 0) {
      oval(
        c,
        188,
        52,
        24 + chime * 14,
        9 + chime * 4,
        const Color(0xffffeab0).withValues(alpha: .36 * flicker),
      );
      dot(
        c,
        188,
        53,
        3.1 + chimePulse * 1.1,
        const Color(0xfffff7d6).withValues(alpha: .88 * flicker),
      );
    }
    // A countertop appliance, with the turntable and timer in its own frame.
    oval(c, 155, 151, 82, 4, const Color(0x343f3b36));
    box(c, 118, 126, 74, 23, 1, base);
    box(c, 114, 121, 82, 6, 1, const Color(0xffd5c5af));
    line(c, 155, 127, 155, 148, const Color(0xff62655e), .7);
    for (final x in [122.0, 184.0]) {
      box(c, x, 147, 4, 3, .5, ink);
    }
    // Warm light spill cast onto the countertop while running or chiming.
    oval(
      c,
      151,
      123,
      36 + chimePulse * 10,
      5 + chimePulse * 2,
      const Color(0xfff5d48a)
          .withValues(alpha: .22 + hum * .10 + chimePulse * .28),
    );
    _propBox(c, 132, 95, 48, 26, 2.5, steel);
    box(c, 135, 98, 32, 20, 1.5, ink);
    final cavityColor = Color.lerp(
      Color.lerp(const Color(0xff8e7344), const Color(0xffcfa052), hum)!,
      const Color(0xffffecc2),
      chimePulse * .68,
    )!;
    box(c, 137, 100, 27, 16, 1, cavityColor);
    // Subtle microwave cavity glow & door mesh lines.
    oval(
      c,
      150.5,
      107.5,
      20,
      10,
      const Color(0xfffff0c2).withValues(alpha: .20 + hum * .14 + chimePulse * .35),
    );
    for (final gy in [103.5, 107.5, 111.5]) {
      line(c, 138, gy, 163, gy, const Color(0x283d4d4d), .5);
    }
    final angle = -phase * 6 * math.pi;
    oval(c, 151, 110, 19, 5, const Color(0xffc4af78));
    oval(c, 151 + 4.2 * math.cos(angle), 109 + 1.5 * math.sin(angle),
        8, 4, const Color(0xffeee3c6));
    // Digital timer screen with blinking 0:00 chime alert.
    box(c, 168.5, 98.5, 10, 6.5, .7, ink);
    final timerVisible = countdown > 0 || flicker > .4;
    if (timerVisible) {
      _actionLabel(
        c,
        '0:0$countdown',
        const Offset(173.5, 101.8),
        3.3,
        countdown == 0 ? const Color(0xfffff2b8) : screen,
      );
    }
    // Status LED + counterclockwise timer dial knob.
    dot(
      c,
      173.5,
      107.5,
      1.1,
      countdown == 0
          ? const Color(0xffffe28a).withValues(alpha: .45 + .55 * flicker)
          : Color.lerp(const Color(0xff89b58f), const Color(0xffe7c66d), hum)!,
    );
    dot(c, 173.5, 113.2, 2.2, ink);
    dot(c, 173.5, 113.2, 1.5, const Color(0xffa9bd9a));
    line(
      c,
      173.5,
      113.2,
      173.5 + 1.5 * math.cos(angle),
      113.2 + 1.5 * math.sin(angle),
      ink,
      .75,
    );
    // Chime ("叮") acoustic rings and counterclockwise time-rewind arc.
    if (chimePulse > .05) {
      for (var i = 0; i < 2; i++) {
        final r = 3.2 + chime * (6.0 + i * 3.5);
        outline(
          c,
          Path()
            ..addArc(
              Rect.fromCircle(center: const Offset(176, 95), radius: r),
              -1.35,
              1.15,
            ),
          const Color(0xffffe9a6).withValues(alpha: chimePulse * (.82 - i * .26)),
          1.15 - i * .25,
        );
      }
      const rewindCenter = Offset(152, 85);
      final rewindRadius = 6.2 + chime * 3.2;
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
        1.15,
      );
      // Counterclockwise arrowhead at the leading end of the rewind arc.
      const tipAngle = -.25 - math.pi * 1.35;
      final tip = rewindCenter +
          Offset(math.cos(tipAngle) * rewindRadius,
              math.sin(tipAngle) * rewindRadius);
      line(c, tip.dx, tip.dy, tip.dx - 2.2, tip.dy - 1.4, rewindColor, 1.05);
      line(c, tip.dx, tip.dy, tip.dx + 1.6, tip.dy - 2.1, rewindColor, 1.05);
    }
    final chimeReact = chime > .08 && chime < .38;
    runner(c, const Offset(86, 150), false, true, 0, false, character,
        scale: 1.16, blocking: CampusActorBlocking.fixedMark,
        wideSurprise: false,
        headTilt: -.07 * chimePulse,
        expression: chimeReact
            ? CampusSpriteExpression.bright
            : CampusSpriteExpression.calm);
  }

  Path _actionPolygon(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  void _actionNpc(Canvas c, Offset at,
      {bool right = false,
      double scale = .81,
      bool seated = false,
      double stride = 0,
      CampusHandPose? frontHand,
      CampusSpriteExpression? expression}) {
    if (!hasScenePartner) return;
    runner(c, at, true, right, stride, false, _partner,
        castFriend: companion != null,
        scale: scale,
        seated: seated,
        frontHand: frontHand,
        expression: expression,
        blocking: CampusActorBlocking.fixedMark);
  }

  void _rallyRacket(Canvas c, Offset hand, double swing) {
    c.save();
    c.translate(hand.dx, hand.dy);
    c.rotate(.34 + swing * .48);
    line(c, 0, 0, 0, -11, const Color(0xff4d4455), 1.8);
    outline(
        c,
        Path()
          ..addOval(Rect.fromCenter(
              center: const Offset(0, -17), width: 9, height: 13)),
        const Color(0xff60566d),
        1.5);
    for (final x in [-2.0, 0.0, 2.0]) {
      line(c, x, -21, x, -13, const Color(0xffeae4ca), .6);
    }
    for (final y in [-19.0, -17.0, -15.0]) {
      line(c, -3, y, 3, y, const Color(0xffeae4ca), .6);
    }
    c.restore();
  }

  void _fixedSoundCheck(Canvas c, double p) {
    const plum = Color(0xff594964);
    const gold = Color(0xffefd194);
    final beat = math.sin(p * 8 * math.pi);
    runner(
        c, const Offset(98, 148), false, true, 0, false, character,
        frontHand: CampusHandPose.chest, handMotion: .5 + .5 * beat, scale: .90);
    _actionNpc(c, const Offset(202, 148),
        scale: .90);
    // Slip screw and unused stand remain visible below the meter.
    oval(c, 148, 145, 31, 5, const Color(0xff8e7988));
    line(c, 148, 143, 148, 101, plum, 3.3);
    line(c, 148, 104, 161, 94, plum, 2.1);
    c.save();
    c.translate(160, 95);
    c.rotate(-.5);
    box(c, -10, -3, 13, 6, 2, plum);
    box(c, 0, -4.5, 8, 9, 3, const Color(0xff9393ae));
    line(c, 3, -3, 3, 3, const Color(0xff6a657e), .8);
    c.restore();
    _propBox(c, 123, 62, 55, 26, 4, const Color(0xff3f384d));
    for (var i = 0; i < 8; i++) {
      final levels = (2 +
              (3 + 2 * math.sin(p * 12 * math.pi + i * .92)) *
                  (1 - ((i - 3.5).abs() / 7)))
          .round();
      for (var y = 0; y < 6; y++) {
        box(
            c,
            129.0 + i * 5.4,
            82.0 - y * 2.7,
            3.7,
            1.7,
            .45,
            y >= levels
                ? const Color(0xff635a70)
                : y < 3
                    ? const Color(0xff8cbd9f)
                    : gold);
      }
    }
    for (var i = 0; i < 3; i++) {
      final f = (p + i * .26) * 2 * math.pi;
      _actionNote(
          c,
          Offset(96.0 + i * 49 + 4 * math.sin(f), 85.0 - 7 * math.sin(f)),
          i == 1 ? const Color(0xffe6b273) : const Color(0xffd8a5dc));
    }
  }

  void _actionNote(Canvas c, Offset at, Color color) {
    oval(c, at.dx, at.dy, 8, 5, color);
    line(c, at.dx + 3, at.dy, at.dx + 3, at.dy - 15, color, 1.7);
    line(c, at.dx + 3, at.dy - 15, at.dx + 9, at.dy - 10, color, 2.1);
  }

  void _fixedClosingTime(Canvas c, double p) {
    box(c, 122, 43, 56, 19, 2, const Color(0xff1e2233));
    box(c, 123.5, 44.5, 53, 16, 1.5, const Color(0xff141824));
    final wave = math.sin(p * 2 * math.pi);
    _drawSevenSegClock(c, '12:17', const Offset(150, 52.5),
        lit: const Color(0xfff4c15d),
        dim: const Color(0x22f4c15d),
        colonVisible: wave >= -0.2);
    const guard = Offset(212, 145);
    const guardScale = .85;
    runner(c, guard, true, false, 0, false, _partner,
        scale: guardScale,
        actorStyle: hasScenePartner ? null : campusPersonStyle(null, 'npc:guard'),
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.stern,
        frontHand: CampusHandPose.hold,
        handMotion: .35 + .35 * wave,
        heldProp: (canvas, hand) {
          box(canvas, hand.dx - 2, hand.dy - 7, 10, 13, 1, const Color(0xff5b4a42));
          box(canvas, hand.dx - .5, hand.dy - 5.5, 7, 9.5, .5, const Color(0xfff4ebd6));
          line(canvas, hand.dx + 1, hand.dy - 3, hand.dx + 5.5, hand.dy - 3,
              const Color(0xffb56760), .75);
          line(canvas, hand.dx + 1, hand.dy - .5, hand.dx + 5, hand.dy - .5,
              const Color(0xff7f878f), .65);
        });
    // Peaked security cap with gold badge above the guard's head.
    final capY = guard.dy - 46.5 * guardScale;
    box(c, guard.dx - 7.5, capY - 3.6, 15, 4.4, 1.4, const Color(0xff263448));
    box(c, guard.dx - 10.5, capY - .3, 14, 1.9, .8, const Color(0xff192333));
    dot(c, guard.dx - 1.5, capY - 1.6, 1.15, const Color(0xffe5c174));
    runner(c, const Offset(122, 146), false, true, 0, false, character,
        seated: true, scale: .85, frontHand: CampusHandPose.desk, handMotion: .5 + .5 * wave);
    box(c, 137, 126, 48, 6, 1, const Color(0xff9d8175));
    box(c, 140, 119, 25, 8, 1, const Color(0xfff5e8cf));
    line(c, 143, 122, 161, 122, const Color(0xffa38983), .65);
    line(c, 143, 124, 156, 124, const Color(0xffa38983), .65);
  }


  void _drawSevenSegClock(Canvas c, String text, Offset center,
      {required Color lit, required Color dim, bool colonVisible = true}) {
    const map = {
      '0': 0x3f, '1': 0x06, '2': 0x5b, '3': 0x4f, '4': 0x66,
      '5': 0x6d, '6': 0x7d, '7': 0x07, '8': 0x7f, '9': 0x6f,
    };
    const dw = 6.4, dh = 10.4, gap = 3.0, colonW = 3.2;
    final totalW = text.runes.fold<double>(0, (acc, r) => acc + (r == 58 ? colonW : dw) + gap) - gap;
    var x = center.dx - totalW / 2;
    final top = center.dy - dh / 2;
    for (final ch in text.split('')) {
      if (ch == ':') {
        final col = colonVisible ? lit : dim;
        dot(c, x + colonW / 2, top + dh * 0.30, 1.0, col);
        dot(c, x + colonW / 2, top + dh * 0.72, 1.0, col);
        x += colonW + gap;
        continue;
      }
      final mask = map[ch] ?? 0;
      final mid = top + dh / 2;
      final bot = top + dh;
      final segs = [
        (Offset(x + 1.0, top), Offset(x + dw - 1.0, top)),
        (Offset(x + dw, top + 0.9), Offset(x + dw, mid - 0.7)),
        (Offset(x + dw, mid + 0.7), Offset(x + dw, bot - 0.9)),
        (Offset(x + 1.0, bot), Offset(x + dw - 1.0, bot)),
        (Offset(x, mid + 0.7), Offset(x, bot - 0.9)),
        (Offset(x, top + 0.9), Offset(x, mid - 0.7)),
        (Offset(x + 1.0, mid), Offset(x + dw - 1.0, mid)),
      ];
      for (var i = 0; i < 7; i++) {
        final on = (mask & (1 << i)) != 0;
        line(c, segs[i].$1.dx, segs[i].$1.dy, segs[i].$2.dx, segs[i].$2.dy,
            on ? lit : dim, on ? 1.45 : 1.0);
      }
      x += dw + gap;
    }
  }

  void _fixedSpecimen(Canvas c, double p) {
    final wave = math.sin(p * 4 * math.pi);
    runner(c, const Offset(72, 146), false, true, 0, false, character,
        scale: .87, frontHand: CampusHandPose.raise);
    _propBox(c, 93, 109, 75, 38, 3, const Color(0xff72888d));
    box(c, 97, 116, 67, 27, 2, const Color(0xff95a8a6));
    box(c, 108, 121, 29, 16, 2, const Color(0xff627e84));
    line(c, 140, 129, 154, 129, const Color(0xffd8e3de), 2);
    final lid = _actionPolygon(const [
      Offset(93, 110),
      Offset(107, 97),
      Offset(181, 97),
      Offset(168, 110),
    ]);
    fill(c, lid, const Color(0xffc0ccc8));
    c.save();
    c.translate(117, 100);
    c.skew(-.62, 0);
    c.scale(.62, .26);
    _specimenTray(c, wave);
    c.restore();
    box(c, 194, 60, 93, 83, 5, const Color(0xffeee8d7));
    outline(
        c,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              const Rect.fromLTWH(194, 60, 93, 83), const Radius.circular(5))),
        const Color(0xffa59479),
        1.4);
    // Thin callout and matching gold corner identify the same cabinet surface.
    line(c, 169, 104, 194, 109, const Color(0xffad845c), 1.2);
    dot(c, 169, 104, 2, const Color(0xffd2aa64));
    c.save();
    c.translate(205, 75);
    c.scale(1.22);
    _specimenTray(c, wave);
    c.restore();
  }

  void _fixedCommercialShoot(Canvas c, double p) {
    const cream = Color(0xffeae0cf);
    const sage = Color(0xff637d70);
    if (hasScenePartner) {
      runner(c, const Offset(205, 148), true, false, 0, false,
          _partner,
          castFriend: true, scale: .88,
          expression: CampusSpriteExpression.smile);
    }
    final raise =
        math.pow((1 + math.sin(p * 2 * math.pi - .9)) / 2, 1.7).toDouble();
    final shot = p > .39 && p < .50 ? math.sin((p - .39) / .11 * math.pi) : 0.0;
    final player = Offset(65 + 7 * raise, 151);
    late Offset camera;
    runner(c, player, false, true, 0, false, character,
        scale: .88,
        frontHand: CampusHandPose.raise,
        handMotion: raise,
        onWorldGrip: (grip) => camera = grip,
        expression: raise > .57
            ? CampusSpriteExpression.squeeze
            : CampusSpriteExpression.calm);
    box(c, camera.dx - 5, camera.dy - 4, 14, 8, 1.4, const Color(0xff35454c));
    box(c, camera.dx - 2, camera.dy - 6, 5, 3, 1, const Color(0xff35454c));
    oval(c, camera.dx + 9, camera.dy, 5.5, 6.5, const Color(0xff819297));
    dot(c, camera.dx + 10, camera.dy - 1, 1.2, const Color(0xffbccbc2));
    if (shot > 0) {
      final tint = const Color(0xfffef3cb).withAlpha((230 * shot).round());
      final burst = camera + const Offset(13, -2);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final dir = Offset(math.cos(a), math.sin(a));
        final from = burst + dir * 2;
        final to = burst + dir * (7 + shot * 4);
        line(c, from.dx, from.dy, to.dx, to.dy, tint, 1.5);
      }
    }
    // A short preview of exactly the storefront just photographed.
    if (p > .43 && p < .88) {
      final fadeIn = ((p - .43) / .07).clamp(0.0, 1.0);
      final fadeOut = ((.88 - p) / .12).clamp(0.0, 1.0);
      final alpha = (245 * fadeIn * fadeOut).round();
      c.save();
      c.translate(253, 83 - 4 * fadeIn);
      c.rotate(.09);
      box(c, -27, -16, 54, 42, 2, cream.withAlpha(alpha));
      box(c, -23, -12, 46, 29, 1, sage.withAlpha(alpha));
      box(c, -19, -4, 38, 18, 0, const Color(0xffbcb497).withAlpha(alpha));
      line(c, 6, -4, 6, 14, sage.withAlpha(alpha), 1.4);
      line(c, 14, -4, 14, 14, sage.withAlpha(alpha), 1.4);
      line(c, -18, 10, 3, 10, const Color(0xff765b48).withAlpha(alpha), 2);
      c.restore();
    }
  }

  void _fixedLabBench(Canvas c, double p, {required bool microscope}) {
    final phase = math.sin(p * math.pi * 2);
    final pick = (phase + 1) * .5;
    if (microscope) {
      box(c, 7, 45, 91, 51, 1, const Color(0xff252f4a));
      line(c, 49, 45, 49, 96, const Color(0xffa3a7a8), 1.4);
      dot(c, 76, 57, 3.5, const Color(0xffedddad));
      for (var i = 0; i < 5; i++) {
        box(c, 12.0 + 16 * i, 84, 12, 10, 1, const Color(0xff354059));
        dot(c, 15.0 + 16 * i, 87, .8, const Color(0xffedd08a));
      }
      box(c, 101, 48, 79, 75, 4, const Color(0xffa8b0b1));
      _propBox(c, 110, 56, 60, 40, 2, const Color(0xffc4cbc7));
      box(c, 121, 64, 38, 18, 3, const Color(0xff344653));
      line(c, 126, 72, 152, 72, const Color(0xff9ab99f), 1.1);
      line(c, 126, 75, 142 + pick * 8, 75, const Color(0xff8dacbb), 1.1);
      box(c, 114, 99, 31, 17, 2, const Color(0xff526371));
    } else {
      box(c, 9, 49, 163, 44, 2, const Color(0xffacb9ad));
      for (var i = 0; i < 4; i++) {
        final x = 14.0 + 39 * i;
        box(c, x, 53, 34, 35, 1, const Color(0xffc9d3c8));
        line(c, x + 27, 65, x + 27, 74, const Color(0xff869b90), 1.4);
      }
    }
    final actor = Offset(60 + pick * 7, 149);
    late Offset grip;
    runner(c, actor, false, true, 0, false, character,
        scale: .86,
        frontHand: CampusHandPose.raise,
        handMotion: pick,
        onWorldGrip: (value) => grip = value,
        expression: microscope
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.surprise);
    if (hasScenePartner) {
      _actionNpc(c, const Offset(34, 146),
          right: true, scale: .86, expression: CampusSpriteExpression.stern);
    }
    box(c, 92, 121, 88, 23, 2, const Color(0xff6d8688));
    box(c, 89, 118, 95, 5, 1, const Color(0xffc3c9bf));
    final prop = grip.translate(2, 1);
    if (microscope) {
      for (var i = 0; i < 3; i++) {
        _fixedSampleBox(c, Offset(116.0 + 21 * i, 113), i == 0, size: .52);
      }
      _fixedSampleBox(c, prop, true, size: .55);
    } else {
      _fixedSealedDish(c, prop, .36);
    }
    box(c, 192, 56, 94, 79, 4, const Color(0xffe9e3d5));
    box(c, 197, 61, 84, 69, 3,
        microscope ? const Color(0xffacb4b6) : const Color(0xffc1cdc0));
    line(c, microscope ? 170 : prop.dx + 10, microscope ? 112 : prop.dy, 192,
        101, const Color(0xffc49b63), 1.2);
    dot(c, microscope ? 170 : prop.dx + 10, microscope ? 112 : prop.dy, 2,
        const Color(0xffccab71));
    if (microscope) {
      _propBox(c, 202, 72, 74, 33, 3, const Color(0xff6a7f8b));
      for (var i = 0; i < 3; i++) {
        _fixedSampleBox(c, Offset(215.0 + i * 23, 88), i == 0, size: .90);
      }
      for (var i = 0; i < 3; i++) {
        dot(c, 215.0 + i * 23, 114, 2.4,
            i == 0 ? const Color(0xffd6ac6d) : const Color(0xff83938a));
      }
    } else {
      _fixedSealedDish(c, const Offset(238, 95), 1.20);
    }
  }

  void _fixedSampleBox(Canvas c, Offset at, bool marked,
      {required double size}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    box(c, -10, -7, 20, 14, 2,
        marked ? const Color(0xffe7d4a5) : const Color(0xffc9d2d0));
    box(c, -8, -5, 16, 6, 1, const Color(0xffa0a7a7));
    line(c, -9, 3, 9, 3, const Color(0xff718287), 1.1);
    if (marked) dot(c, 5, -3, 1.8, const Color(0xffc58e4d));
    c.restore();
  }

  void _fixedSealedDish(Canvas c, Offset at, double size) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    oval(c, 0, 3, 47, 34, const Color(0xff9aab9e));
    oval(c, 0, 0, 47, 32, const Color(0xffece9d2));
    oval(c, 0, 0, 40, 26, const Color(0xffc6c796));
    for (final spot in const [
      Offset(-8, -5),
      Offset(0, -7),
      Offset(11, 2),
      Offset(-12, 5),
      Offset(4, 7),
      Offset(8, -2)
    ]) {
      oval(c, spot.dx, spot.dy, 5 + (spot.dx % 3), 4, const Color(0xff7e6486));
    }
    line(c, -16, -6, -9, -10, const Color(0xfffcf9e4), 2);
    c.restore();
  }

  void _fixedFloorPrinter(Canvas c, double p) {
    const body = Color(0xffa4acad);
    const ink = Color(0xff4e646a);
    final feed = Curves.easeInOut.transform(((p - .10) / .33).clamp(0.0, 1.0));
    final take = Curves.easeInOut.transform(((p - .44) / .27).clamp(0.0, 1.0));
    final actor = Offset(119 - take * 9, 147);
    final sheet = Offset(171 - take * 30, 92 + feed * 9 - take * 6);
    box(c, 33, 52, 44, 38, 2, const Color(0xffc9b498));
    _propBox(c, 37, 56, 36, 30, 1, const Color(0xffeee3cc));
    for (var i = 0; i < 4; i++) {
      line(c, 42, 62.0 + i * 5, 59.0 + (i % 2) * 8, 62.0 + i * 5,
          const Color(0xffbba887), .8);
    }
    box(c, 170, 65, 75, 84, 4, body);
    _propBox(c, 169, 66, 77, 22, 3, const Color(0xffc0c6c2));
    box(c, 172, 88, 69, 20, 2, ink);
    box(c, 174, 103, 68, 7, 2, const Color(0xff829196));
    for (var i = 0; i < 2; i++) {
      box(c, 175, 112.0 + i * 15, 64, 12, 2, const Color(0xffbac4c2));
      box(c, 196, 115.0 + i * 15, 21, 2, 1, ink);
    }
    box(c, 174, 147, 9, 4, 1, ink);
    box(c, 232, 147, 9, 4, 1, ink);
    box(c, 218, 73, 17, 8, 2, ink);
    dot(c, 229, 77, 1.25, const Color(0xffb7d5a9));
    var sheetGrip = sheet;
    runner(c, actor, false, true, 0, false, character,
        scale: .88,
        frontHand: p > .19 ? CampusHandPose.hold : CampusHandPose.raise,
        handMotion: take,
        onWorldGrip: (value) {
          if (p > .19) sheetGrip = value;
        },
        expression: take > .66
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm);
    c.save();
    c.translate(sheetGrip.dx, sheetGrip.dy);
    c.rotate(-.30 * take);
    final height = 7 + feed * 15;
    box(c, -3, -height * .4, 14, height, 1, const Color(0xfffaf4e5));
    line(c, 0, -height * .28, 7, -height * .28, const Color(0xff9ba8a0), .7);
    if (feed > .5) {
      line(c, 0, 2, 7, 2, const Color(0xffa8aea1), .6);
      line(c, 0, 5, 6, 5, const Color(0xffa8aea1), .6);
    }
    c.restore();
  }

  void _fixedDialectInterview(Canvas c, double p) {
    // CampusSetting.fieldwork already paints the village houses, road, and hills.
    final speaking = math.sin(p * 2 * math.pi);
    final listening = speaking > .1;
    const student = Offset(105, 147);
    late Offset notesAt;
    runner(c, student, false, true, 0, false, character,
        scale: .89,
        frontHand: CampusHandPose.hold,
        handMotion: (speaking + 1) / 2,
        onWorldGrip: (grip) => notesAt = grip,
        headTilt: .07 + speaking * .05,
        expression: listening
            ? CampusSpriteExpression.calm
            : CampusSpriteExpression.smile);
    c.save();
    c.translate(notesAt.dx, notesAt.dy);
    c.rotate(-.32);
    box(c, -4, -4, 11, 8, 1, const Color(0xfff2ebd8));
    line(c, 1, -3, 1, 3, const Color(0xffbbad90), .55);
    line(c, 2, 0, 5, 0, const Color(0xffab9d81), .55);
    c.restore();
    // Ash gray hair and a plain brown top: this resident is neither a classmate
    // nor a generic crowd figure. Hand/facial motion replaces speech bubbles.
    if (hasScenePartner) {
      runner(c, const Offset(198, 147), true, false, 0, false,
          _partner,
          castFriend: companion != null,
          scale: .89,
          frontHand: CampusHandPose.chest,
          headTilt: -.04 + speaking * .04,
          expression: listening
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.smile);
    }
  }

  void _specimenTray(Canvas c, double wave) {
    const steel = Color(0xff87a1a3);
    box(c, 0, 0, 59, 42, 4, steel);
    box(c, 5, 5, 49, 32, 3, const Color(0xff415b65));
    box(c, 13, 10, 32, 23, 2, const Color(0xff8a9da2));
    oval(c, 29, 21, 19, 15, const Color(0xffd5bb86));
    oval(c, 29, 21, 13, 10, const Color(0xff655b66));
    box(c, 12 + wave * .9, 18, 10, 6, 1, const Color(0xffcad4cd));
    box(c, 36 - wave * .9, 18, 10, 6, 1, const Color(0xffcad4cd));
    dot(c, 51, 33, 2.7, const Color(0xffd2aa64));
    line(c, 40, 20, 43, 23, const Color(0xff657982), 1.1);
    line(c, 40, 23, 43, 20, const Color(0xff657982), 1.1);
  }
}
