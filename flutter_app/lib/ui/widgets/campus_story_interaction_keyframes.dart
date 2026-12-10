part of 'campus_event_scene.dart';

extension _StoryInteractionKeyframes on _EventPainter {
  void _foldClothesAfterDark(Canvas c, double p) {
    const lit = 1.0;
    const fold = 0.0;
    box(c, 0, 34, 300, 128, 0,
        const Color(0xff293544).withValues(alpha: .34 - .17 * lit));
    const glow = Offset(108, 119);
    c.drawCircle(
        glow,
        49,
        Paint()
          ..shader = ui.Gradient.radial(glow, 49, [
            const Color(0xffffd393).withValues(alpha: .22),
            const Color(0x00ffd393),
          ]));
    _storyWorktop(c, 100, 132, 94, const Color(0xff8e726a));
    // Two steady instant-noodle cups and a kettle resting on the dorm desk.
    for (final x in const [135.0, 158.0]) {
      fill(
          c,
          _storyPolygon([
            Offset(x - 6, 122),
            Offset(x + 6, 122),
            Offset(x + 4.6, 132),
            Offset(x - 4.6, 132),
          ]),
          const Color(0xffead9bc));
      box(c, x - 6.6, 121, 13.2, 2.2, .7, const Color(0xffc97a63));
      line(c, x - 4.4, 127, x + 4.4, 127, const Color(0xffc97a63), 1.3);
      line(c, x + 1, 121, x + 6, 117, const Color(0xff9c7c63), .9);
    }
    box(c, 174, 118, 11, 14, 2, const Color(0xffb8c2c4));
    box(c, 175.5, 116, 8, 2.4, .8, const Color(0xff5e655f));
    outline(
        c,
        Path()
          ..moveTo(185, 121)
          ..quadraticBezierTo(189, 125, 185, 129),
        const Color(0xff5e655f),
        1.2);
    line(c, 109, 132, 109, 105, const Color(0xff5e655f), 1.8);
    box(c, 102, 100, 16, 6.7, 2,
        Color.lerp(const Color(0xff798384), const Color(0xffe4bf88), lit)!);
    const player = Offset(83, 149);
    const roommate = Offset(220, 147);
    Offset? clothGrip;
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .88,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.tired,
        frontHand: CampusHandPose.desk);
    runner(c, roommate, true, false, 0, false, _partner,
        blocking: CampusActorBlocking.fixedMark,
        scale: .88,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold,
        handMotion: fold,
        rearHand: CampusHandPose.hold,
        rearHandMotion: fold,
        );
    if (clothGrip case final grip?) {
      const w = 15 - 7 * fold;
      final cloth = grip.translate(-w * .56, -3);
      fill(
          c,
          _storyPolygon([
            cloth + const Offset(-w - 2, -5),
            cloth + const Offset(-5, -9),
            cloth + const Offset(6, -9),
            cloth + const Offset(w + 2, -5),
            cloth + const Offset(w, 1),
            cloth + const Offset(w - 3, fold * -1 + 7),
            cloth + const Offset(-w + 3, fold * -1 + 7),
            cloth + const Offset(-w, 1),
          ]),
          const Color(0xff9db4a9));
      line(c, cloth.dx - w + 5, cloth.dy + 2, cloth.dx + w - 4, cloth.dy + 2,
          const Color(0xffc8d3c1), .7);
    }
  }

  void _carryClubBox(Canvas c, double p) {
    final move = _cue(p, .11, .94);
    final dx = 80 * move;
    final gait = move > 0 && move < 1 ? campusActorTravelStride(dx, .88) : 0.0;
    final lift = math.sin(p * 12.5) * .9;
    final boxCenter = Offset(106 + dx, 127 + lift);
    final lead = boxCenter + const Offset(28, 22);
    final follow = boxCenter + const Offset(-28, 23);
    Offset? rearGrip;
    late Offset frontGrip;
    runner(c, lead, true, true, gait, false, _partner,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        rearHand: CampusHandPose.hold,
        onRearWorldGrip: (grip) => rearGrip = grip);
    runner(c, follow, false, true, gait, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.hold,
        onWorldGrip: (grip) => frontGrip = grip);
    final rightGrip = rearGrip ?? frontGrip.translate(22, 0);
    final center = Offset.lerp(frontGrip, rightGrip, .5)!;
    final width = (rightGrip.dx - frontGrip.dx).abs() + 3;
    _cardboardParcel(c, center.dx - width / 2, center.dy - 8, width, 17);
  }

  void _swapShowOrder(Canvas c, double p) {
    final swap = _cue(p, .26, .76);
    const player = Offset(100, 150), stageMate = Offset(203, 150);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .9,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
    runner(c, stageMate, true, false, 0, false, _partner,
        blocking: CampusActorBlocking.fixedMark,
        scale: .9,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
    box(c, 133, 92, 45, 43, 2, const Color(0xff7d6869));
    box(c, 136, 96, 39, 36, 1, const Color(0xffe9d8bc));
    for (final (i, color)
        in const [Color(0xffb48583), Color(0xff859a99)].indexed) {
      final y = 105.0 + (i == 0 ? 9 * swap : 9 * (1 - swap));
      final x = 140.0 + (i == 0 ? -4 : 4) * math.sin(math.pi * swap);
      box(c, x, y, 28, 6, .7, color);
      _featuredLabel(c, i == 0 ? '01' : '02', Offset(x + 6, y + 3.2), 4.7,
          const Color(0xfff6ecce));
      line(c, x + 12, y + 3, x + 24, y + 3, const Color(0xffede2c8), .72);
    }
    line(c, 140, 126, 170, 126, const Color(0xffa59487), .75);
  }

  void _returnThroughCampusGate(Canvas c, double p) {
    final before = _cue(p, .04, .32);
    final after = _cue(p, .62, .98);
    final tap = _cue(p, .30, .43) * (1 - _cue(p, .52, .64));
    final distance = 58 * before + 104 * after;
    final walking = before > 0 && before < 1 || after > 0 && after < 1;
    final player = Offset(68 + distance, 151);
    box(c, 148, 121, 7, 26, 1, const Color(0xff566274));
    box(c, 145, 118, 13, 10, 1.3, const Color(0xff465466));
    dot(c, 151, 122, 1.4,
        tap > .86 ? const Color(0xffb1d891) : const Color(0xffa8846d));
    runner(c, player, false, true,
        walking ? campusActorTravelStride(distance, .88) : 0, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        headTilt: .17 * tap,
        frontHand: CampusHandPose.hold,
        handMotion: tap,
        heldProp: tap > .12
            ? (canvas, grip) => box(canvas, grip.dx - 1, grip.dy - 1.7,
                5, 3.3, .6, const Color(0xffd7cead))
            : null);
  }

  void _compareCourseSheets(Canvas c, double p) {
    const player = Offset(95, 148), senior = Offset(201, 147);
    final point = math.sin(p * math.pi);
    _storyWorktop(c, 102, 129, 96, const Color(0xffaa8268));
    for (final (i, x) in [126.0, 158.0].indexed) {
      box(c, x - 7, 114 + i * 3, 23, 15, .65, const Color(0xffede0c6));
      for (var row = 0; row < 3; row++) {
        line(c, x - 3, 119 + i * 3 + 2.7 * row, x + 11, 119 + i * 3 + 2.7 * row,
            row == i ? const Color(0xffc1847a) : const Color(0xff999c88), .67);
      }
    }
    runner(c, player, false, true, 0, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        frontHand: CampusHandPose.hold, handMotion: point.clamp(0.0, 1.0));
    runner(c, senior, true, false, 0, false, _partner,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
  }

  void _majorRoundtableBoard(Canvas c, double p) {
    const ink = Color(0xff5b646d);
    _propBox(c, 109, 52, 83, 55, 1.7, ink);
    box(c, 112, 55, 77, 49, 1.1, const Color(0xffe5dcc4));
    line(c, 115, 104, 112, 129, ink, 1.5);
    line(c, 185, 104, 189, 129, ink, 1.5);
    _featuredLabel(c, chinese ? '跨专业沙龙' : 'Major roundtable',
        const Offset(150, 62), 6, ink);
    for (final (i, color) in const [
      Color(0xff8fa6ab),
      Color(0xffbc857d),
      Color(0xffbba46f),
    ].indexed) {
      final x = 119.0 + i * 21;
      box(c, x, 72, 18, 14, .9, color);
      line(c, x + 3, 77, x + 14, 77, const Color(0xffefe3d1), .8);
      line(c, x + 9, 87, 150, 95, ink, .65);
    }
    box(c, 144, 93, 12, 6, .7, const Color(0xff8fa796));
    _drawCrowdMember(c, const Offset(116, 140), 9,
        right: true, scale: .65, seated: true);
    _drawCrowdMember(c, const Offset(181, 140), 10,
        right: false, scale: .65, seated: true);
    oval(c, 150, 134, 122, 20, const Color(0xff9a796c));
    _occupyProp(c, const Rect.fromLTWH(89, 122.5, 122, 15));
    oval(c, 150, 130, 122, 15, const Color(0xffc2a58c));
    for (final x in [127.0, 149.0, 171.0]) {
      box(c, x - 7, 127, 14, 5.7, .6, const Color(0xffe8dac3));
    }
    final point = math.sin(p * math.pi);
    runner(c, const Offset(90, 151), false, true, 0, false, character,
        scale: .92,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        frontHand: CampusHandPose.hold, handMotion: point.clamp(0.0, 1.0));
    runner(c, const Offset(211, 150), true, false, 0, false,
        _partner,
        scale: .9,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.chest);
  }

  void _monitorAtCampusGate(Canvas c, double p) {
    const wood = Color(0xffa98d70);
    const ink = Color(0xff53646a);
    const surfaceY = 130.0;
    final check = .5 - .5 * math.cos(p * math.pi * 2);
    // The monitor rests on its shipping carton outside the gate.
    box(c, 129, surfaceY, 41, 20, 1.8, wood);
    line(c, 148, surfaceY + 1, 148, surfaceY + 19, const Color(0xffddc7a4), 1.4);
    box(c, 126, 102, 48, 22, 1.5, ink);
    box(c, 129, 104, 42, 17, 1,
        Color.lerp(const Color(0xff758386), const Color(0xffd9ebdf), check)!);
    line(c, 150, 124, 150, 128, ink, 2);
    box(c, 141, 127, 18, 3, .6, ink);
    dot(c, 171, 122, .8, const Color(0xffa2c880));
    const player = Offset(109, 151), seller = Offset(198, 151);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        expression: check < .5 ? CampusSpriteExpression.calm : CampusSpriteExpression.smile,
        frontHand: CampusHandPose.desk);
    runner(c, seller, true, false, 0, false, _partner,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
  }

  void _policyWhiteboard(Canvas c, double p, {bool deliberation = false}) {
    final beat = .5 - .5 * math.cos(p * math.pi * 2);
    const ink = Color(0xff4b7f77);
    const alert = Color(0xffb47667);
    if (deliberation) {
      _drawSeminarWhiteboardContent(c, (c, area) {
        final top = area.top + 4;
        for (var i = 0; i < 3; i++) {
          final x = area.left + 4 + i * 17;
          box(c, x, top, 13, 3, .8, const Color(0xffd7e8df));
          line(c, x + 6, top + 4, x + 6, top + 12, ink, .8);
          line(c, x + 2, top + 10, x + 10, top + 10 - 3 * beat, alert, 1.1);
        }
      });
    } else {
      _drawRollingWhiteboardScene(c, p);
      box(c, 98, 74, 105, 58, 0, const Color(0xfffbfdf7));
      for (final (x, y, w) in [(104.0, 81.0, 23.0), (146.0, 81.0, 39.0),
          (113.0, 111.0, 22.0), (158.0, 111.0, 31.0)]) {
        box(c, x, y, w, 8, 1.6, const Color(0xffd7e8df));
        line(c, x + 3, y + 4, x + w - 4, y + 4, ink, .75);
      }
      line(c, 127, 85, 145, 85, ink, 1);
      line(c, 165, 90, 175, 110, alert, 1.35 + beat * .8);
      line(c, 135, 115, 158, 115, ink, 1);
      dot(c, 170, 99, 2 + beat, alert);
    }
    const player = Offset(80, 151), peer = Offset(222, 151);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
    runner(c, peer, true, false, 0, false, _partner,
        blocking: CampusActorBlocking.fixedMark,
        expression: beat > .6 ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
  }

  void _communityInterview(Canvas c, double p, {required bool historicalPhoto}) {
    final glance = .5 - .5 * math.cos(p * math.pi * 2);
    final student = historicalPhoto ? const Offset(104, 147) : const Offset(83, 144);
    final companionAt = historicalPhoto ? const Offset(200, 146) : const Offset(210, 144);
    if (!historicalPhoto) {
      // All three feet are on the paving. The middle actor is the resident;
      // the plot's senior stays the resolved companion at the right.
      final reply = .5 - .5 * math.cos((p + .2) * math.pi * 2);
      runner(c, const Offset(150, 142), false, false, 0, false, character,
          actorStyle: campusPersonStyle(null, 'npc:community-host'),
          scale: .83, blocking: CampusActorBlocking.fixedMark,
          headTilt: -.04 + .09 * reply,
          expression: reply > .41
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.smile,
          frontHand: CampusHandPose.desk);
    }
    runner(c, student, false, true, 0, false, character,
        scale: .90, blocking: CampusActorBlocking.fixedMark,
        headTilt: .07 + .07 * glance,
        expression: glance > .58
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold,
        heldProp: (canvas, grip) =>
            _drawInterviewPaper(canvas, grip, glance, photo: historicalPhoto));
    final nod = .5 - .5 * math.cos((p + .38) * math.pi * 2);
    runner(c, companionAt, true, false, 0, false, _partner,
        scale: .88, blocking: CampusActorBlocking.fixedMark,
        headTilt: -.05 + .09 * nod,
        expression: nod > .54
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.desk);
  }

  void _drawInterviewPaper(Canvas c, Offset grip, double phase,
      {required bool photo}) {
    c.save();
    c.translate(grip.dx - .8, grip.dy - 3.8);
    c.rotate(-.08 + .14 * phase);
    const paper = Color(0xfffaf0d7);
    box(c, -1, -6, 17, 11, 1, const Color(0xff8c7d64));
    box(c, -.6, -5.6, 16.2, 10.2, .8, paper);
    if (photo) {
      box(c, 1, -4, 13, 6.8, .4, const Color(0xffb9a994));
      outline(c, Path()
          ..moveTo(2, 1.6)..lineTo(7, -2.3)..lineTo(12, 1.2),
          const Color(0xff7d796a), .75);
    } else {
      const fold = Color(0xffd3c4a6);
      line(c, 5, -5, 5, 3.7, fold, .6);
      line(c, 10.5, -5, 10.5, 3.7, fold, .6);
      box(c, .8, -3.8, 3.2, 2.5, .55, const Color(0xffbdc99b));
      outline(c, Path()
          ..moveTo(2, 1.8)..lineTo(5, -.1)..lineTo(8, 1.1)
          ..lineTo(11.1, -2.3)..lineTo(13.6, -.7),
          const Color(0xff758e7d), .8);
      dot(c, 13.6, -.7, .87 + .2 * phase, const Color(0xffb86e60));
    }
    c.restore();
  }
}
