part of 'campus_event_scene.dart';

enum _EndingBeat {
  warmDrink,
  silenceAlarm,
  labCurve,
  stayAfterPresentation,
  pinGroupPhoto,
  stretchAndLeave,
  phoneByPillow,
  headphonesWalk,
  newPaper,
  lastSubmit,
  replyWithSmile,
  reviewNotes,
  scarfWalk,
  saveGroupPhoto,
  typeNextQuestion,
  distantLights,
  hearTeammate,
  carrySuitcase,
  sprintClose,
  carryDrinks,
  checkBalance,
  slothStream,
  streamerSunsetWalk,
  carryBackpack,
  lawnPicnicCat,
  draftFirstPaper,
  slothRainWindow,
  slothSleepWindow,
  slothGameDesk,
}

extension _EndingMotion on _EventPainter {
  bool _endingBackdrop(Canvas c, double t) {
    if (id == 'ending:unresolvable') {
      _drawUnresolvableMistLake(c, t);
      return true;
    }
    if (id == 'ending:college_daily_life') {
      _drawCollegeDailyPicnicLawn(c, t);
      return true;
    }
    if (id == 'ending:if_gluttony') {
      _drawGluttonyStudyDesk(c, t);
      return true;
    }
    return false;
  }

  /// Bespoke poetic 3-tone canvas for "不可解" (unresolvable):
  /// 1) Mist paper blue-grey sky & water (#CFDCE4 -> #F1ECE3)
  /// 2) Soft slate-ink DKU pavilion & distant academic silhouette (#7B929C / #B0BFC7)
  /// 3) Warm distant study-window & lakeside lamp micro-glow (#F5DCB0)
  void _drawUnresolvableMistLake(Canvas c, double t) {
    // Soft twilight paper-mist sky with generous negative space.
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 76), const [
      Color(0xffcfdce4),
      Color(0xffe2e7e7),
      Color(0xfff1ece3),
    ]);
    // Distant mist horizon veil.
    oval(c, 188, 92, 176, 28, const Color(0x44f8f2e7));
    oval(c, 82, 86, 132, 22, const Color(0x30eef2f2));

    // Distant DKU academic wing silhouette on the right, hushed in mist.
    fill(
      c,
      Path()
        ..moveTo(156, 77)
        ..lineTo(156, 66)
        ..lineTo(240, 56)
        ..lineTo(298, 60)
        ..lineTo(300, 108)
        ..lineTo(156, 108)
        ..close(),
      const Color(0xffc9d3d7),
    );
    box(c, 166, 71, 118, 31, .4, const Color(0xff9db0b9));
    for (var col = 0; col < 9; col++) {
      final x = 172.0 + col * 12.6;
      line(c, x, 71, x, 102, const Color(0x88dce4e6), .6);
    }
    for (final y in const [81.0, 91.5]) {
      line(c, 166, y, 284, y, const Color(0x88dce4e6), .6);
    }
    // A few warm late-evening study windows glowing softly in the distance.
    for (final (wx, wy) in const [
      (185.0, 82.0),
      (210.0, 72.0),
      (235.5, 82.0),
    ]) {
      oval(c, wx + 5.5, wy + 4, 18, 11, const Color(0x2cf5dcb0));
      box(c, wx + .8, wy + .8, 10.6, 7.6, .4, const Color(0xccf4dab0));
    }

    // Minimalist DKU lotus-pavilion silhouette anchored cleanly on the left (x: 2..132).
    const startX = 2.0;
    const span = 26.0;
    final farRoof = Path()..moveTo(startX, 70);
    final nearRoof = Path()..moveTo(startX, 74);
    for (var i = 0; i < 5; i++) {
      final x = startX + i * span;
      farRoof.quadraticBezierTo(x + span * .50, 83, x + span, 70.0);
      nearRoof.quadraticBezierTo(x + span * .50, 88, x + span, 74.0);
    }
    final pavilionGlass = Path()
      ..addRect(const Rect.fromLTRB(5, 78, 131, 109));
    fill(c, pavilionGlass, const Color(0xff8fa3ac));
    c.save();
    c.clipPath(pavilionGlass);
    for (var i = 0; i < 12; i++) {
      final x = 8.0 + i * 11.0;
      line(c, x, 78, x, 109, const Color(0x66dbe3e5), .55);
    }
    c.restore();
    outline(c, farRoof, const Color(0xff9bb0b8), 2.1);
    for (var i = 0; i < 5; i++) {
      final x = startX + span * (i + .5);
      final pillar = Path()
        ..moveTo(x - 1.6, 109)
        ..cubicTo(x - 1.1, 96, x - 4.7, 89, x - 10.2, 81)
        ..lineTo(x - 8.4, 80)
        ..quadraticBezierTo(x - 1.3, 88, x, 95)
        ..quadraticBezierTo(x + 1.3, 88, x + 8.4, 80)
        ..lineTo(x + 10.2, 81)
        ..cubicTo(x + 4.7, 89, x + 1.1, 96, x + 1.6, 109)
        ..close();
      fill(c, pillar, const Color(0xffe4e2da));
    }
    outline(c, nearRoof, const Color(0xff7b929c), 2.2);

    // Quiet mist-blue water surface with delicate horizontal reflections.
    _ifGradient(c, const Rect.fromLTWH(0, 109, 300, 32), const [
      Color(0xffc2d1d7),
      Color(0xffd5dfe0),
    ]);
    line(c, 0, 109, 300, 109, const Color(0xaae8e9e4), .9);
    for (final (rx, ry, rw) in const [
      (28.0, 116.0, 36.0),
      (92.0, 122.0, 44.0),
      (166.0, 118.0, 32.0),
      (228.0, 128.0, 38.0),
      (64.0, 132.0, 28.0),
    ]) {
      line(c, rx, ry, rx + rw, ry, const Color(0x66f4efe6), .75);
    }
    // Warm water shimmer beneath distant windows & lakeside lamp.
    for (var i = 0; i < 4; i++) {
      final wy = 114.0 + i * 5.2;
      final w = 14.0 - i * 1.8;
      line(c, 254 - w, wy, 254 + w, wy, const Color(0x66f3ddb2), .9);
    }
    // Sparse, poetic lily-leaf silhouettes (replaces cluttered ovals).
    for (final (lx, ly, lw) in const [
      (42.0, 126.0, 9.0),
      (56.0, 129.0, 7.0),
      (148.0, 125.0, 8.5),
      (208.0, 121.0, 7.5),
    ]) {
      oval(c, lx, ly, lw, lw * .36, const Color(0x998fa599));
    }

    // Slender lakeside lamppost on the right with warm evening halo.
    line(c, 254, 141, 254, 88, const Color(0xff6f818a), 1.45);
    line(c, 254, 89, 248, 86, const Color(0xff6f818a), 1.1);
    final pulse = 0.88 + 0.12 * math.sin(t * math.pi * 2);
    oval(
      c,
      248,
      87,
      30 * pulse,
      22 * pulse,
      const Color(0x38f5dcb0),
    );
    oval(
      c,
      248,
      87,
      12 * pulse,
      9 * pulse,
      const Color(0x70f8e4be),
    );
    dot(c, 248, 87, 2.0, const Color(0xfffff2d6));

    // Subtle drifting light motes in the dusk mist.
    for (var i = 0; i < 5; i++) {
      final phase = (t * 0.45 + i * 0.21) % 1.0;
      final mx = 46.0 + i * 48.0 + math.sin(phase * math.pi * 2) * 5.0;
      final my = 96.0 - phase * 22.0 + (i % 2) * 6.0;
      final alpha = (math.sin(phase * math.pi) * 0.55).clamp(0.0, 0.55);
      dot(
        c,
        mx,
        my,
        1.15,
        const Color(0xfff6e5c3).withValues(alpha: alpha),
      );
    }

    // Warm paper-limestone foreground walkway.
    _ifGradient(c, const Rect.fromLTWH(0, 141, 300, 21), const [
      Color(0xffe4ddd0),
      Color(0xffd9d0c2),
    ]);
    line(c, 0, 141, 300, 141, const Color(0xfff5f0e6), 1.2);
  }

  void _drawEndingMotion(Canvas c, _EndingBeat beat) {
    final p = _highlightProgress(.57);
    switch (beat) {
      case _EndingBeat.warmDrink:
        _endingMeetUnderLight(c, p);
      case _EndingBeat.labCurve:
        _endingLab(c, p);
      case _EndingBeat.stayAfterPresentation:
      case _EndingBeat.saveGroupPhoto:
        _endingStayTogether(c, p, photo: beat == _EndingBeat.saveGroupPhoto);
      case _EndingBeat.stretchAndLeave:
      case _EndingBeat.headphonesWalk:
      case _EndingBeat.scarfWalk:
      case _EndingBeat.hearTeammate:
      case _EndingBeat.sprintClose:
      case _EndingBeat.carryDrinks:
      case _EndingBeat.checkBalance:
      case _EndingBeat.streamerSunsetWalk:
        _endingWalk(c, p, beat);
      case _EndingBeat.carrySuitcase:
        _passRailGate(c, suitcase: true, still: .57);
      case _EndingBeat.carryBackpack:
        _passRailGate(c, suitcase: false, still: .57);
      case _EndingBeat.distantLights:
        _watchOverpass(c, remain: true);
      case _EndingBeat.newPaper:
        _drawLibrarySunsetGlazing(c);
        final travel = 243 * _sceneTravel(p, .48, 1);
        runner(c, Offset(90 + travel, 150), false, true,
            _sceneStride(travel, 243, .87), false, character,
            scale: .87,
            blocking: CampusActorBlocking.fixedMark,
            frontHand: CampusHandPose.hold,
            heldProp: (canvas, grip) => _heldStoryPhone(canvas, grip),
            expression: CampusSpriteExpression.calm);
      case _EndingBeat.typeNextQuestion:
        _endingAdventLab(c, p);
      case _EndingBeat.lawnPicnicCat:
        _endingLawnPicnicCat(c, p);
      case _EndingBeat.draftFirstPaper:
        _endingDraftFirstPaper(c, p);
      case _EndingBeat.slothRainWindow:
        _lieByRainWindow(c);
      case _EndingBeat.slothSleepWindow:
        _endingSlothSleepWindow(c, p);
      case _EndingBeat.slothGameDesk:
        _endingSlothDesk(c, p, stream: false);
      case _EndingBeat.slothStream:
        _endingSlothDesk(c, p, stream: true);
      case _EndingBeat.silenceAlarm:
      case _EndingBeat.pinGroupPhoto:
      case _EndingBeat.phoneByPillow:
      case _EndingBeat.lastSubmit:
      case _EndingBeat.replyWithSmile:
      case _EndingBeat.reviewNotes:
        _endingDorm(c, p, beat);
    }
  }

  void _endingDrink(Canvas c, Offset at) {
    box(c, at.dx - 3, at.dy - 8, 6, 9, .75, const Color(0xffbb956e));
    line(c, at.dx - 3, at.dy - 7, at.dx + 3, at.dy - 7, const Color(0xfff2e0c5),
        1);
    final steam = (spriteMotionSeconds ?? 1) % 1.6;
    oval(c, at.dx + steam, at.dy - 9 - 2 * steam, 2.5, 2,
        const Color(0xfff5e8cd).withValues(alpha: .45 * (1 - steam / 1.6)));
  }

  void _endingMeetUnderLight(Canvas c, double p) {
    final reach = _sceneTravel(p, 0, .44);
    final after = _sceneTravel(p, .58, 1);
    final x = 18 + 113 * reach + 203 * after;
    const y = 152.0;



    final take = p > .52 && hasScenePartner;
    _milestonePairActor(c, Offset(x, y), p, false,
        seated: false,
        right: true,
        stride: after > 0
            ? _sceneStride(203 * after, 203, .84)
            : _sceneStride(113 * reach, 113, .84),
        face: take ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
        hand: take ? CampusHandPose.hold : null,
        prop: take ? _endingDrink : null);
    if (!hasScenePartner) return;
    _milestonePairActor(c, Offset(162 + 203 * after, y - 4), p, true,
        seated: false,
        right: after > 0,
        stride: _sceneStride(203 * after, 203, .81),
        smile: true,
        hand: CampusHandPose.hold, prop: (canvas, at) {
      _endingDrink(canvas, at);
      if (!take) _endingDrink(canvas, at + const Offset(4, 2));
    });
  }

  void _endingAdventLab(Canvas c, double p) {
    final touch = _cue(p, .18, .74);
    oval(c, 105, 78, 56, 26, const Color(0x2893a8d6));
    _propBox(c, 91, 70, 29, 14, .8, const Color(0xff2c3844));
    final rows = touch < .35 ? 2 : (touch < .68 ? 3 : 4);
    for (var i = 0; i < rows; i++) {
      final y = 73.0 + i * 2.8;
      final w = i == rows - 1 ? 8.0 + 13.0 * touch : 14.0 + (i % 2) * 7.0;
      line(
        c,
        94,
        y,
        94 + w,
        y,
        i == rows - 1 ? const Color(0xffcde2e6) : const Color(0xff7fa3b0),
        .85,
      );
    }
    if (sceneAmbientPhase == null ||
        (timelineMilliseconds / 420).floor().isEven) {
      final cursorX = 95.5 + 8.0 + 13.0 * touch;
      final cursorY = 73.0 + (rows - 1) * 2.8;
      line(c, cursorX, cursorY - 1.2, cursorX, cursorY + 1.2,
          const Color(0xfff0ddc3), 1.0);
    }
    _milestonePaper(c, const Offset(129, 89), width: 12);
    runner(c, const Offset(76, 119), false, true, 0, false, character,
        seated: true,
        scale: .82,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: CampusSpriteExpression.calm,
        headTilt: .10 - touch * .06,
        frontHand: CampusHandPose.desk,
        handMotion: touch);
  }

  void _endingLab(Canvas c, double p) {
    final reveal = _cue(p, .14, .73);
    _propBox(c, 91, 70, 29, 14, .8, const Color(0xffd1e4e5));
    final samples = [
      0.0,
      .06,
      .08,
      .22,
      .19,
      .38,
      .34,
      .68,
      .73,
      .66,
      .91,
      .86
    ];
    for (var i = 1; i < samples.length && i < reveal * samples.length; i++) {
      line(c, 93 + (i - 1) * 2.1, 82 - samples[i - 1] * 11, 93 + i * 2.1,
          82 - samples[i] * 11, const Color(0xff518ca3), .75);
    }
    _milestonePaper(c, const Offset(129, 89), width: 12);
    runner(c, const Offset(76, 119), false, true, 0, false, character,
        seated: true,
        scale: .82,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: p < .45
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.smile,
        headTilt: .19 - reveal * .18,
        frontHand: p < .72 ? CampusHandPose.desk : CampusHandPose.hold,
        heldProp: p < .72 ? null : _endingDrink);
  }

  void _endingStayTogether(Canvas c, double p, {required bool photo}) {
    final leave = _sceneTravel(p, photo ? .54 : .65, 1);
    // All three or four actors keep their blocking while leaving the shot.
    // Sending each to the same endpoint collapses the group at the right edge.
    final span = 342 - (photo ? 91.0 : 107.0);
    final distance = span * leave;
    double stride(double scale) => _sceneStride(distance, span, scale);
    final x = photo ? 129.0 : 107.0;
    final forward = p > .58;
    _milestonePairActor(c, Offset(x + distance, 151), p, false,
        seated: false,
        right: true,
        smile: true,
        stride: stride(.84),
        hand: forward ? CampusHandPose.hold : null,
        prop: forward ? (canvas, hand) => _heldStoryPhone(canvas, hand) : null);
    if (hasScenePartner) {
      _milestonePairActor(c, Offset(170 + distance, 148), p, true,
          seated: false,
          right: leave > 0,
          stride: stride(.81),
          smile: true);
    }
    _drawCrowdMember(c, Offset(218 + distance, 143), 5,
        scale: .74,
        right: leave > 0,
        cheerful: true,
        stride: stride(.74),
        authoredBackground: true);
    if (photo) {
      _drawCrowdMember(c, Offset(91 + distance, 146), 6,
          scale: .70,
          right: leave > 0,
          cheerful: true,
          stride: stride(.70),
          authoredBackground: true);
    }
  }

  void _endingWalk(Canvas c, double p, _EndingBeat beat) {
    final departure = _sceneTravel(p, .31, 1);
    final approach = _sceneTravel(p, 0, .17);
    final distance = 57 * approach + 222 * departure;
    final contents = p > .37 && p < .72;
    final stride = departure > 0
        ? _sceneStride(222 * departure, 222, .87)
        : _sceneStride(57 * approach, 57, .87);
    runner(c, Offset(62 + distance, 152), false, true, stride, false, character,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression:
            beat == _EndingBeat.scarfWalk || beat == _EndingBeat.headphonesWalk
                ? CampusSpriteExpression.stern
                : p > .45
                    ? CampusSpriteExpression.smile
                    : CampusSpriteExpression.calm,
        frontHand: switch (beat) {
          _EndingBeat.carryDrinks => CampusHandPose.hold,
          _EndingBeat.hearTeammate || _EndingBeat.checkBalance when contents =>
            CampusHandPose.hold,
          _EndingBeat.scarfWalk ||
          _EndingBeat.headphonesWalk when p > .17 && p < .36 =>
            CampusHandPose.chest,
          _EndingBeat.stretchAndLeave when p > .17 && p < .31 =>
            CampusHandPose.raise,
          _ => null,
        },
        heldProp: switch (beat) {
          _EndingBeat.carryDrinks => (canvas, hand) {
            _endingDrink(canvas, hand - const Offset(2, 0));
            _endingDrink(canvas, hand + const Offset(3, 1));
          },
          _EndingBeat.hearTeammate || _EndingBeat.checkBalance when contents =>
            (canvas, hand) =>
              _heldStoryPhone(canvas, hand),
          _ => null,
        });
    if (beat == _EndingBeat.sprintClose) {
      // The bell lets the hallway fill; extras take the same route on a
      // deeper lane, not the player's feet or the old running track.
      const first = -32.0, span = 340 - first;
      for (final (slot, x) in const [(4, first), (5, 41.0)]) {
        final distance = span * _sceneTravel(p, .05, .88);
        _drawCrowdMember(c, Offset(x + distance, 139), slot,
            right: true, scale: .72, authoredBackground: true,
            stride: _sceneStride(distance, span, .72));
      }
    }
    if (beat == _EndingBeat.headphonesWalk && p > .32) {
      _ifHeadphones(c, Offset(63.0 + distance, 123.3), .87);
    }
    if (beat == _EndingBeat.headphonesWalk && hasScenePartner) {
      final approach = 88 * _sceneTravel(p, .08, .38);
      final departure = 278 * _sceneTravel(p, .58, 1);
      final stride = departure > 0
          ? _sceneStride(departure, 278, .81)
          : _sceneStride(approach, 88, .81);
      runner(c, Offset(-28 + approach + departure, 145), true, true,
          stride, false, _partner,
          castFriend: true, scale: .81, blocking: CampusActorBlocking.fixedMark,
          authoredExpression: true,
          expression: p >= .25 && p < .55
              ? CampusSpriteExpression.talk : CampusSpriteExpression.calm,
          frontHand: p >= .25 && p < .55 ? CampusHandPose.raise : null);
    }
  }

  void _endingNoticeOnDesk(Canvas c, Offset point, double p) {
    final x = point.dx, y = point.dy;
    _propBox(c, x - 3, y - 6, 6, 7, 1, const Color(0xff53636c));
    box(c, x - 2.2, y - 5, 4.4, 5, .45,
        p > .45 ? const Color(0xffb1c8c6) : const Color(0xff73858f));
  }

  /// Flat editorial lawn picnic backdrop for "男子/女子大学生的日常"
  /// (ending:college_daily_life): warm paper sky, soft sage DKU meadow,
  /// gentle tree canopy shade, and sunlit warmth.
  void _drawCollegeDailyPicnicLawn(Canvas c, double t) {
    // 60% warm paper-cream sky fading softly to sunlit sage horizon.
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 62), const [
      Color(0xfffaf4e8),
      Color(0xfff2ebdc),
      Color(0xffe4ecd9),
    ]);
    // Soft afternoon sun glow in the upper right.
    final pulse = 0.92 + 0.08 * math.sin(t * math.pi * 2);
    oval(c, 248, 52, 54 * pulse, 34 * pulse, const Color(0x38f6d9a2));
    dot(c, 248, 52, 8.5, const Color(0x99fff4d4));
    // Quiet cream clouds.
    oval(c, 118, 50, 52, 9.5, const Color(0x99fffaf0));
    oval(c, 188, 58, 44, 7.5, const Color(0x88fffaf0));

    // Distant DKU academic silhouette nestled behind soft trees.
    fill(
      c,
      Path()
        ..moveTo(148, 92)
        ..lineTo(148, 76)
        ..lineTo(222, 72)
        ..lineTo(264, 75)
        ..lineTo(264, 92)
        ..close(),
      const Color(0xffdad6c8),
    );
    box(c, 156, 80, 96, 10, .4, const Color(0xffc3cdc3));
    for (var i = 0; i < 6; i++) {
      line(c, 168.0 + i * 15, 80, 168.0 + i * 15, 90,
          const Color(0x99f7f2e6), .7);
    }

    // Distant treeline silhouettes in calm muted sage.
    for (final (x, y, w, h, col) in const [
      (28.0, 88.0, 56.0, 26.0, Color(0xff9eb89a)),
      (78.0, 90.0, 48.0, 22.0, Color(0xffadc4a5)),
      (124.0, 91.0, 42.0, 18.0, Color(0xffb6cba9)),
      (256.0, 88.0, 52.0, 24.0, Color(0xff9db798)),
      (288.0, 90.0, 40.0, 22.0, Color(0xff8ca98a)),
    ]) {
      oval(c, x, y, w, h, col);
    }

    // Layered rolling campus lawn (30% calm meadow sage).
    fill(
      c,
      Path()
        ..moveTo(0, 96)
        ..quadraticBezierTo(90, 88, 180, 95)
        ..quadraticBezierTo(245, 99, 300, 93)
        ..lineTo(300, 162)
        ..lineTo(0, 162)
        ..close(),
      const Color(0xffb8cda8),
    );
    _ifGradient(c, const Rect.fromLTWH(0, 104, 300, 58), const [
      Color(0xffaac39d),
      Color(0xff97b48d),
    ]);
    // Soft sunlight pool across the central picnic meadow.
    oval(c, 152, 134, 188, 34, const Color(0x2cf7e8bf));

    // Overhanging leafy canopy on top-left corner for framing & dapple.
    oval(c, 16, 42, 68, 36, const Color(0xff7e9e80));
    oval(c, 52, 38, 48, 24, const Color(0xff92b090));
    oval(c, 6, 62, 34, 24, const Color(0xff8aa989));
    // Tinted sage tree shade on the far left lawn (no muddy gray/black).
    oval(c, 34, 118, 66, 15, const Color(0x36658268));

    // Subtle tiny meadow clover/blossom accents & drifting warm pollen.
    for (final (fx, fy) in const [
      (34.0, 138.0),
      (52.0, 148.0),
      (246.0, 134.0),
      (266.0, 147.0),
      (224.0, 118.0),
    ]) {
      dot(c, fx, fy, 1.35, const Color(0xfffaf1d6));
      dot(c, fx + 3.2, fy + 1.4, 1.0, const Color(0xffe6b88e));
    }
    for (var i = 0; i < 4; i++) {
      final phase = (t * 0.4 + i * 0.27) % 1.0;
      final mx = 62.0 + i * 58.0 + math.sin(phase * math.pi * 2) * 5.0;
      final my = 96.0 - phase * 18.0 + (i % 2) * 7.0;
      final alpha = (math.sin(phase * math.pi) * 0.48).clamp(0.0, 0.48);
      dot(c, mx, my, 1.15, const Color(0xfffff2cf).withValues(alpha: alpha));
    }
  }

  void _endingLawnPicnicCat(Canvas c, double p) {
    final reach = _cue(p, .22, .62);
    final pet = reach * (1 - _cue(p, .82, 1.0) * .25);
    final phase = sceneAmbientPhase ?? p;

    // Grounded soft sage shadow under the picnic blanket.
    oval(c, 150, 151, 174, 14, const Color(0x345e7b62));

    // Warm cream picnic blanket in clean trapezoid perspective.
    final blanket = _storyPolygon(const [
      Offset(84, 121),
      Offset(216, 121),
      Offset(238, 155),
      Offset(62, 155),
    ]);
    fill(c, blanket, const Color(0xfffaf3e3));
    c.save();
    c.clipPath(blanket);
    // Delicate gingham stripes in muted sage & warm linen.
    for (final y in const [127.0, 136.0, 145.0, 152.0]) {
      line(c, 58, y, 242, y, const Color(0x409ab298), 2.4);
    }
    for (var i = 0; i < 7; i++) {
      final topX = 94.0 + i * 19.0;
      final botX = 76.0 + i * 25.0;
      line(c, topX, 121, botX, 155, const Color(0x33c69974), 2.2);
    }
    c.restore();
    outline(c, blanket, const Color(0xffe1d4bd), .9);

    // Woven picnic basket on the left side of the blanket (10% warm accent).
    oval(c, 96, 135, 24, 5.5, const Color(0x2e85644b));
    outline(
      c,
      Path()
        ..moveTo(88, 125)
        ..cubicTo(88, 114, 104, 114, 104, 125),
      const Color(0xff9f6d4c),
      1.6,
    );
    _propBox(c, 84, 124, 24, 11, 2.0, const Color(0xffc78e64));
    box(c, 83, 123, 26, 3.2, 1.2, const Color(0xffd8a47b));
    for (var i = 0; i < 3; i++) {
      line(c, 87, 128.5 + i * 2.4, 105, 128.5 + i * 2.4,
          const Color(0xffa6704c), .65);
    }
    // Soft cream napkin corner peeking out of the basket.
    fill(
      c,
      _storyPolygon(const [
        Offset(101, 125),
        Offset(108, 125),
        Offset(106, 131),
      ]),
      const Color(0xfff7efe0),
    );

    // Snack plate & two warm campus drinks in the center of the blanket.
    oval(c, 150, 145, 20, 6.5, const Color(0xfff4ecdc));
    oval(c, 150, 145, 16, 4.6, const Color(0xffe6d9c2));
    dot(c, 147, 144.5, 2.2, const Color(0xffd78c62));
    dot(c, 153, 145.2, 2.0, const Color(0xffc97564));
    // Iced milk-tea cup beside the plate.
    _propBox(c, 132, 138, 6.2, 8.2, 1.1, const Color(0xffd8ae82));
    box(c, 131.5, 137.4, 7.2, 1.8, .7, const Color(0xfff7efe0));
    line(c, 135.4, 133.5, 134.8, 137.5, const Color(0xff5b6a64), .8);

    // Player seated comfortably on the blanket facing the campus cat.
    runner(
      c,
      const Offset(124, 146),
      false,
      true,
      0,
      false,
      character,
      seated: true,
      scale: .85,
      blocking: CampusActorBlocking.fixedMark,
      bagOverride: _SpriteBag.none,
      authoredExpression: true,
      expression: CampusSpriteExpression.smile,
      headTilt: .08 + .08 * pet,
      frontHand: CampusHandPose.desk,
      handMotion: pet,
    );

    // Cute campus ginger-and-white cat sitting on the blanket facing the player.
    _drawPicnicCat(c, const Offset(180, 146), phase, p > .46);
  }

  void _drawPicnicCat(Canvas c, Offset at, double phase, bool happy) {
    final sway = math.sin(phase * math.pi * 2);
    const fur = Color(0xffd99557);
    const cream = Color(0xfff7efe0);
    const stripe = Color(0xffad6c44);
    const innerEar = Color(0xffe5b19c);
    const ink = Color(0xff4a433e);

    c.save();
    c.translate(at.dx, at.dy);

    // Soft grounded shadow on the picnic blanket.
    oval(c, 2, 2.6, 26, 4.8, const Color(0x2c78634f));

    // Gently swaying tail on the right.
    outline(
      c,
      Path()
        ..moveTo(8, -1.5)
        ..quadraticBezierTo(18, -1.0, 20 + sway * 1.4, -10.5 - sway * 2.2),
      fur,
      2.6,
    );

    // Sitting plump cat body & soft cream chest.
    oval(c, 1.5, -5.5, 18.5, 12.0, fur);
    oval(c, -4.5, -4.2, 8.5, 8.0, cream);
    // Subtle ginger back stripes.
    for (var i = 0; i < 3; i++) {
      line(c, 1.5 + i * 2.6, -10.2, 2.4 + i * 2.6, -7.2, stripe, 1.0);
    }
    // Tidy cream front paws.
    oval(c, -5.5, 1.0, 4.4, 2.4, cream);
    oval(c, -1.2, 1.2, 4.4, 2.4, cream);

    // Expressive head tilting gently toward the player's hand.
    c.save();
    c.translate(-6.0, -11.5);
    c.rotate(happy ? -.08 + sway * .03 : sway * .02);
    // Triangular ears.
    for (final (ex, tipX) in const [(-4.2, -5.0), (2.4, 3.6)]) {
      fill(
        c,
        Path()
          ..moveTo(ex - 2.4, -3.5)
          ..lineTo(tipX, -10.2)
          ..lineTo(ex + 2.6, -4.0)
          ..close(),
        fur,
      );
      fill(
        c,
        Path()
          ..moveTo(ex - 1.1, -4.2)
          ..lineTo(tipX, -8.3)
          ..lineTo(ex + 1.2, -4.5)
          ..close(),
        innerEar,
      );
    }
    // Round head + soft cream muzzle.
    oval(c, -0.8, -1.2, 13.4, 11.0, fur);
    oval(c, -2.0, 1.2, 7.2, 4.4, cream);
    // Forehead tabby marks.
    line(c, -1.8, -5.4, -1.8, -3.5, stripe, .75);
    line(c, -0.2, -5.7, -0.2, -3.6, stripe, .75);
    line(c, 1.4, -5.3, 1.4, -3.5, stripe, .75);
    // Eyes: happy curved squint when petted, gentle round eyes otherwise.
    if (happy || sway < -.88) {
      outline(
        c,
        Path()
          ..moveTo(-5.0, -1.2)
          ..quadraticBezierTo(-3.8, -2.5, -2.6, -1.2),
        ink,
        .85,
      );
      outline(
        c,
        Path()
          ..moveTo(-0.6, -1.2)
          ..quadraticBezierTo(0.6, -2.5, 1.8, -1.2),
        ink,
        .85,
      );
    } else {
      dot(c, -3.8, -1.4, .85, ink);
      dot(c, 0.5, -1.4, .85, ink);
    }
    // Tiny nose & whiskers.
    dot(c, -1.9, .4, .6, const Color(0xffcc7e72));
    line(c, -6.5, .4, -9.2, .1, const Color(0x886b5e54), .45);
    line(c, -6.4, 1.5, -9.0, 2.1, const Color(0x886b5e54), .45);
    c.restore();

    // Subtle floating warm purr/heart accent when the player pets the cat.
    if (happy) {
      final lift = (phase * 1.4) % 1.0;
      final alpha = (math.sin(lift * math.pi) * 0.65).clamp(0.0, 0.65);
      final heartColor = const Color(0xffc97a63).withValues(alpha: alpha);
      final hy = -26.0 - lift * 6.0;
      dot(c, -7.2, hy, 1.3, heartColor);
      dot(c, -5.0, hy, 1.3, heartColor);
      fill(
        c,
        _storyPolygon([
          Offset(-8.4, hy + .5),
          Offset(-3.8, hy + .5),
          Offset(-6.1, hy + 3.1),
        ]),
        heartColor,
      );
    }

    c.restore();
  }

  /// Bespoke non-dorm library reading-window backdrop for "暴食 IF"
  /// (ending:if_gluttony): warm paper-cream walls, tall dusk reading windows,
  /// calm side bookshelves, and warm amber desk-lamp atmosphere.
  void _drawGluttonyStudyDesk(Canvas c, double t) {
    // Warm cream-parchment library interior walls.
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 96), const [
      Color(0xffefe6d6),
      Color(0xffe5d8c4),
    ]);
    // Quiet warm-oak reading floor.
    _ifGradient(c, const Rect.fromLTWH(0, 128, 300, 34), const [
      Color(0xffcbbba4),
      Color(0xffbfa990),
    ]);
    line(c, 0, 128, 300, 128, const Color(0xffa7937c), 1.2);

    // Tall library reading window spanning the calm evening view.
    const windowRect = Rect.fromLTWH(34, 38, 232, 62);
    box(c, 31, 35, 238, 68, 1.6, const Color(0xff9b856f));
    c.save();
    c.clipRect(windowRect);
    _ifGradient(c, windowRect, const [
      Color(0xff5b7287),
      Color(0xff8499a8),
      Color(0xffd5b698),
    ]);
    // Soft twilight cloud ribbon & distant DKU campus roofline.
    oval(c, 198, 60, 74, 11, const Color(0x40f2cfa7));
    fill(
      c,
      Path()
        ..moveTo(46, 100)
        ..lineTo(46, 84)
        ..lineTo(132, 80)
        ..lineTo(132, 100)
        ..close(),
      const Color(0x885c6f7e),
    );
    fill(
      c,
      Path()
        ..moveTo(176, 100)
        ..lineTo(176, 82)
        ..lineTo(256, 78)
        ..lineTo(256, 100)
        ..close(),
      const Color(0x88566978),
    );
    // Warm glowing distant study windows.
    for (final (wx, wy) in const [
      (68.0, 88.0),
      (94.0, 87.0),
      (204.0, 86.0),
      (228.0, 85.0),
    ]) {
      box(c, wx, wy, 7, 4.5, .4, const Color(0xccf3d6a2));
    }
    // Clean library window mullions.
    for (final mx in const [92.0, 150.0, 208.0]) {
      line(c, mx, 38, mx, 100, const Color(0xffe9dfd0), 1.6);
    }
    line(c, 34, 68, 266, 68, const Color(0xffe9dfd0), 1.2);
    c.restore();
    // Window sill.
    box(c, 28, 100, 244, 4, 1, const Color(0xffb9a188));

    // Neat low-clutter library bookshelves flanking the window.
    for (final bx in const [4.0, 272.0]) {
      box(c, bx, 40, 24, 88, 1, const Color(0xff9f846b));
      for (var row = 0; row < 4; row++) {
        final sy = 46.0 + row * 19.0;
        box(c, bx + 2.5, sy, 19, 15, .5, const Color(0xff776455));
        for (var k = 0; k < 4; k++) {
          final bh = 10.0 + (k + row) % 4;
          box(
            c,
            bx + 4 + k * 4.1,
            sy + 14.5 - bh,
            3.2,
            bh,
            .3,
            const [
              Color(0xff7d998d),
              Color(0xffc99e75),
              Color(0xffd7cbb8),
              Color(0xff6b8293),
            ][(row + k) % 4],
          );
        }
      }
    }

    // Gentle breathing warm pool from the right-side banker's desk lamp.
    final pulse = 0.88 + 0.12 * math.sin(t * math.pi * 2);
    oval(c, 200, 106, 86 * pulse, 32 * pulse, const Color(0x28f6d79a));
  }

  /// "论文初稿动笔" animation for ending:if_gluttony:
  /// Open thesis first-draft sheet with progressive writing lines,
  /// reference stack, outline laptop, and warm banker's lamp on a grounded oak desk.
  void _endingDraftFirstPaper(Canvas c, double p) {
    final writeProgress = _cue(p, .14, .86);
    final handBeat = writeProgress < 1 && writeProgress > 0
        ? .35 + .45 * math.sin(p * 34).abs()
        : .2;

    // Grounded library chair behind the player.
    box(c, 92, 118, 22, 15, 2.5, const Color(0xff6e7f78));
    line(c, 95, 133, 94, 149, const Color(0xff5b514a), 2.0);
    line(c, 111, 133, 112, 149, const Color(0xff5b514a), 2.0);

    // Player seated at the library desk, leaning in to write the first draft.
    runner(
      c,
      const Offset(104, 140),
      false,
      true,
      0,
      false,
      character,
      seated: true,
      scale: .86,
      blocking: CampusActorBlocking.fixedMark,
      bagOverride: _SpriteBag.none,
      authoredExpression: true,
      expression: p < .36
          ? CampusSpriteExpression.calm
          : CampusSpriteExpression.smile,
      headTilt: .15 - .04 * _cue(p, .72, .94),
      frontHand: CampusHandPose.desk,
      handMotion: handBeat,
    );

    // Solid foreground oak reading table grounded on the floor (y = 112..152).
    _drawGroundedEndingDesk(c, 42, 112, 216, floorY: 152);

    // Left stack of reference papers with muted sticky tabs (from prior reading).
    _propBox(c, 52, 105, 26, 7, .9, const Color(0xffe9dec9));
    box(c, 54, 101.5, 24, 4, .7, const Color(0xfff5ecda));
    box(c, 77, 102.5, 3.2, 1.8, .3, const Color(0xff84a193));
    box(c, 77, 106.2, 3.2, 1.8, .3, const Color(0xffc98969));
    // Warm ceramic mug beside the references.
    _propBox(c, 83, 104, 6.5, 8, 1.2, const Color(0xffc78e68));
    outline(
      c,
      Path()..addArc(const Rect.fromLTWH(88.2, 105.5, 3.2, 4.4), -1.5, 3.0),
      const Color(0xffc78e68),
      1.0,
    );

    // Open laptop showing thesis outline sections at center-left.
    _propBox(c, 114, 92, 27, 18, 1.3, const Color(0xff4c5963));
    box(c, 116, 94, 23, 14, .7, const Color(0xffdfeae7));
    box(c, 112, 110, 31, 2.2, .7, const Color(0xff879498));
    box(c, 118, 96.2, 11, 1.6, .3, const Color(0xff5b7c86));
    for (var i = 0; i < 3; i++) {
      line(c, 118, 100.2 + i * 2.4, 134 - i * 2.5, 100.2 + i * 2.4,
          const Color(0xff8aa2a6), .75);
    }

    // Centerpiece: open paper first-draft manuscript being written line by line!
    _propBox(c, 152, 102, 46, 10.5, 1.0, const Color(0xfffbf5e8));
    line(c, 175, 102.5, 175, 112.0, const Color(0xffdfd2bc), .75);
    // Left page: outline header & bullet notes.
    box(c, 155, 104.2, 12, 1.3, .3, const Color(0xff516c66));
    for (var i = 0; i < 3; i++) {
      line(c, 155, 107.0 + i * 1.6, 171 - i * 2, 107.0 + i * 1.6,
          const Color(0xff9aa59d), .6);
    }
    // Right page: first-draft paragraph filling in progressively.
    box(c, 178, 104.0, 14, 1.4, .3, const Color(0xff9e5a4c));
    const totalLines = 4;
    final scaled = writeProgress * totalLines;
    var penX = 178.0;
    var penY = 106.6;
    for (var i = 0; i < totalLines; i++) {
      final lineFill = (scaled - i).clamp(0.0, 1.0);
      if (lineFill <= 0) break;
      final ly = 106.6 + i * 1.45;
      final maxW = i == totalLines - 1 ? 12.0 : 16.5;
      final endX = 178.0 + maxW * lineFill;
      line(c, 178, ly, endX, ly, const Color(0xff3e4a47), .7);
      penX = endX;
      penY = ly;
    }
    // Fountain pen touching the active line of the first draft.
    line(c, penX, penY, penX + 6.5, penY - 7.5, const Color(0xff34474e), 1.45);
    dot(c, penX, penY, .65, const Color(0xffc99a5b));

    // Sleek library banker's lamp on the right edge of the oak desk.
    box(c, 224, 110, 14, 2.2, .8, const Color(0xff8f7458));
    line(c, 231, 110, 231, 95, const Color(0xff9c8060), 1.6);
    line(c, 231, 95, 221, 93, const Color(0xff9c8060), 1.4);
    fill(
      c,
      _storyPolygon(const [
        Offset(213, 96),
        Offset(217, 90.5),
        Offset(227, 90.5),
        Offset(229, 96),
      ]),
      const Color(0xff4f7a68),
    );
    oval(c, 221, 97, 13, 3.2, const Color(0xbbffe5a8));
    oval(c, 206, 108, 42, 7.5, const Color(0x32f6d79a));
  }

  /// Reuses the refined rainy-window + cozy bed composition (_lieByRainWindow)
  /// with a softly dimming phone beside the pillow for ending:if_sloth:sloth_sleep.
  void _endingSlothSleepWindow(Canvas c, double p) {
    _lieByRainWindow(c);
    final dim = _cue(p, .35, .78);
    // Small phone resting beside the pillow on the bed surface.
    _propBox(c, 121, 127.5, 9.5, 3.2, .9, const Color(0xff4a5562));
    box(
      c,
      122.2,
      128.1,
      7.1,
      1.6,
      .4,
      Color.lerp(const Color(0xffb6d2d8), const Color(0xff5e6c78), dim)!,
    );
    if (dim < .85) {
      oval(
        c,
        125.8,
        127.6,
        14,
        4.5,
        const Color(0xffcce3ea).withValues(alpha: .26 * (1 - dim)),
      );
    }
  }

  /// Draws a complete, grounded flat-editorial desk with front apron, four
  /// perspective legs resting on [floorY], and a soft tinted contact shadow.
  void _drawGroundedEndingDesk(
    Canvas c,
    double x,
    double topY,
    double width, {
    double floorY = 150,
  }) {
    final legH = floorY - (topY + 5);
    oval(c, x + width / 2, floorY + 1, width + 10, 6.5, const Color(0x30584d4b));
    // Recessed rear legs for clean depth.
    box(c, x + 12, topY + 5, 3.0, legH - 4, .5, const Color(0xff786051));
    box(c, x + width - 15, topY + 5, 3.0, legH - 4, .5,
        const Color(0xff786051));
    // Front legs & modesty apron.
    box(c, x + 5, topY + 5, 4.0, legH, .6, const Color(0xff8b6f5c));
    box(c, x + width - 9, topY + 5, 4.0, legH, .6, const Color(0xff8b6f5c));
    box(c, x + 8, topY + 5, width - 16, 5.5, .6, const Color(0xff987a66));
    // Tabletop slab with subtle warm highlight edge.
    box(c, x, topY, width, 5.2, 1.2, const Color(0xffb5947a));
    line(c, x + 1.5, topY + .6, x + width - 1.5, topY + .6,
        const Color(0xffd7bda6), .95);
  }

  /// Grounded desk animation in front of the refined rainy-window backdrop for
  /// ending:if_sloth:sloth_game and ending:if_sloth:sloth_stream, ensuring the
  /// monitor, props, and character always rest on a solid foreground table.
  void _endingSlothDesk(Canvas c, double p, {required bool stream}) {
    final touch = _cue(p, .22, .74);

    // Grounded chair behind the character.
    box(c, 70, 118, 22, 14, 2.4, const Color(0xff607380));
    line(c, 74, 132, 73, 149, const Color(0xff4e525c), 2.0);
    line(c, 88, 132, 89, 149, const Color(0xff4e525c), 2.0);

    // Character seated cleanly behind the foreground desk.
    runner(
      c,
      const Offset(82, 138),
      false,
      true,
      0,
      false,
      character,
      seated: true,
      scale: .85,
      blocking: CampusActorBlocking.fixedMark,
      bagOverride: _SpriteBag.none,
      authoredExpression: true,
      expression: stream && touch > .55
          ? CampusSpriteExpression.calm
          : CampusSpriteExpression.tired,
      headTilt: .10,
      frontHand: CampusHandPose.desk,
      handMotion: .35 + .45 * math.sin(p * (stream ? 16 : 36)).abs(),
    );

    // Complete grounded desk (solves the missing-table issue at the root).
    _drawGroundedEndingDesk(c, 54, 112, 108, floorY: 150);

    // Monitor/laptop resting flush on the desk surface (y = 112).
    _ifDeskDisplay(c, const Offset(116, 112), rows: stream ? 2 : 0);
    if (stream) {
      // Live stream chat lines & upright phone stand on the tabletop.
      box(c, 106, 95, 13, 8.5, .5, const Color(0xff84a5b2));
      for (var i = 0; i < 3; i++) {
        line(c, 121, 96.5 + i * 2.4, 127, 96.5 + i * 2.4,
            const Color(0xff9bb5b8), .7);
      }
      _endingNoticeOnDesk(c, const Offset(142, 112), p);
      // Small desk mic standing on the tabletop.
      line(c, 134, 112, 134, 104, const Color(0xff525c66), 1.1);
      oval(c, 134, 102.5, 3.8, 5.2, const Color(0xff495560));
    } else {
      // Game match HUD screen & glowing aura + controller/mug on tabletop.
      box(c, 105, 95, 22, 12, .5, const Color(0xff3e5466));
      box(c, 107, 97, 8, 2, .4, const Color(0xff88b7a5));
      box(c, 117, 97, 8, 2, .4, const Color(0xffc98972));
      dot(c, 116, 102.5, 1.5, const Color(0xffe9d4a2));
      // Compact gamepad resting on the desk beside the monitor.
      _propBox(c, 136, 108.5, 10, 3.5, 1.4, const Color(0xff566370));
      dot(c, 138.5, 110.2, .65, const Color(0xff9ac2b5));
      dot(c, 143.5, 110.2, .65, const Color(0xffd7a47b));
      // Warm mug on the right edge of the desk.
      _propBox(c, 149, 105.5, 5.5, 6.5, 1.0, const Color(0xffc89974));
    }
  }

  void _endingDorm(Canvas c, double p, _EndingBeat beat) {
    final touch = _cue(p, .26, .68);
    final deskPhone = beat == _EndingBeat.phoneByPillow;
    final photo = beat == _EndingBeat.pinGroupPhoto;
    final reply = beat == _EndingBeat.replyWithSmile;
    final notes = beat == _EndingBeat.reviewNotes;
    final alarm = beat == _EndingBeat.silenceAlarm;
    final stream = beat == _EndingBeat.slothStream;
    if (!deskPhone && setting != CampusSetting.dorm) {
      _drawGroundedEndingDesk(c, 52, 107, 104, floorY: 149);
    }
    if (photo) {
      _milestonePaper(c, const Offset(111, 107), width: 23);
      c.save();
      c.translate(103 + 8 * touch, 102);
      _propBox(c, 0, -5, 13, 8, .35, const Color(0xffe6dfcf));
      box(c, 1, -4, 11, 5.4, .2, const Color(0xff839bac));
      for (final x in [3.0, 6.0, 9.0]) {
        dot(c, x, -1.8, .7, const Color(0xffe2be9a));
      }
      c.restore();
    } else if (deskPhone || reply || alarm || stream) {
      if (touch > .75 || alarm || stream) {
        _endingNoticeOnDesk(
            c, deskPhone ? const Offset(112, 61) : const Offset(108, 107), p);
      }
      if (alarm || stream) {
        _ifDeskDisplay(c, const Offset(90, 107), rows: touch < .45 ? 5 : 2);
      }
    } else {
      _ifDeskDisplay(c, const Offset(109, 107), rows: touch < .45 ? 3 : 5);
    }
    final gripPhone = deskPhone && touch < .75 || reply;
    runner(
        c,
        deskPhone ? const Offset(101, 54) : const Offset(79, 131),
        false,
        true,
        0,
        false,
        character,
        seated: !deskPhone,
        lyingDown: deskPhone,
        scale: deskPhone ? .62 : .85,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: true,
        expression: deskPhone && touch >= .75
            ? CampusSpriteExpression.tired
            : photo || reply || alarm
                ? CampusSpriteExpression.smile
                : CampusSpriteExpression.calm,
        frontHand: gripPhone
            ? CampusHandPose.hold
            : deskPhone && touch >= .75
                ? null
                : CampusHandPose.desk,
        handMotion: notes ? touch * (1 - _cue(p, .64, .82)) : touch,
        heldProp: gripPhone
            ? (canvas, grip) => _heldStoryPhone(canvas, grip)
            : null);

  }
}
