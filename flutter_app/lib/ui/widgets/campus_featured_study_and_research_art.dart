part of 'campus_event_scene.dart';

extension _FeaturedStudyAndResearchArt on _EventPainter {
  void _gelImaging(Canvas c, double phase) {
    const caseInk = Color(0xff424759);
    const metal = Color(0xff8e9ca3);
    const tray = Color(0xff7d9da8);
    _storyWorktop(c, 83, 126, 135, const Color(0xffb6b5ab));
    _propBox(c, 109, 76, 82, 51, 3, caseInk);
    box(c, 112, 79, 76, 44, 2, metal);
    box(c, 117, 83, 52, 31, 2, const Color(0xff2d2b42));
    for (var i = 0; i < 4; i++) {
      final x = 122.0 + i * 11;
      box(c, x, 86, 10, 24, .4, const Color(0xff464059));
      line(c, x + 1.9, 87, x + 1.9, 109, const Color(0xff524863), .5);
    }
    box(c, 123, 98, 8, 2.2, .6, const Color(0xffd5bce9));
    box(c, 145, 98.4, 10, 1.35, .5, const Color(0xff8f739f));
    box(c, 174, 84, 9, 5.2, .7, const Color(0xffa7cbbb));
    line(c, 174, 96, 183, 96, caseInk, .8);
    line(c, 174, 100, 183, 100, caseInk, .8);
    box(c, 117, 117, 65, 4, 1, const Color(0xff606b7a));
    box(c, 112, 127, 76, 13, 1.9, tray);
    box(c, 116, 123, 68, 11, 2, const Color(0xffa9c9cc));
    box(c, 120, 125, 60, 6, 1, const Color(0xff6f848f));
    box(c, 132, 126, 27, 5, .6, const Color(0xffb2a5c0));
    dot(c, 117, 124.5, 2, const Color(0xffb86f6c));
    dot(c, 183, 124.5, 2, caseInk);
    outline(
        c,
        Path()
          ..moveTo(117, 125)
          ..quadraticBezierTo(99, 126, 92, 134),
        const Color(0xffa57073),
        1.2);
    outline(
        c,
        Path()
          ..moveTo(183, 125)
          ..quadraticBezierTo(207, 125, 212, 132),
        caseInk,
        1.2);
    final point = Curves.easeInOut.transform(math.sin(phase * math.pi).abs());
    runner(c, const Offset(86, 151), false, true, 0, false, character,
        scale: .89,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.sad,
        headTilt: .13,
        frontHand: CampusHandPose.hold, handMotion: point.clamp(0.0, 1.0));
    runner(c, const Offset(185, 150), true, false, 0, false,
        _partner,
        scale: .89,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
  }

  void _drawMarginCall(Canvas c, double p) {
    const dark = Color(0xff263748);
    const decline = Color(0xffd98387);
    const labels = Color(0xffbac9c9);
    const grid = Color(0xff45596b);
    box(c, 114, 47, 168, 82, 4, const Color(0xff667682));
    box(c, 119, 52, 158, 72, 2, dark);
    // Fictional price and margin fields only: red ticks and the depleted balance
    // explain the simulated margin call without decorative success indicators.
    for (var i = 0; i < 4; i++) {
      final y = 67.0 + 13 * i;
      line(c, 146, y, 235, y, grid, .7);
      _actionLabel(c, const ['0%', '−4%', '−8%', '−12%'][i], Offset(133, y),
          5.8, labels);
    }
    final drop = math.pow((1 - math.cos(p * 2 * math.pi)) / 2, .8).toDouble();
    final prices = [
      67.0,
      70.0,
      68.0,
      76.0,
      73.0,
      84.0,
      94.0,
      99 + drop * 3,
      106 + drop * 3
    ];
    final trace = Path()..moveTo(148, prices.first);
    for (var i = 1; i < prices.length; i++) {
      final y = prices[i];
      final x = 148.0 + i * 10.5;
      trace.lineTo(x, y);
      if (i > 2) {
        final rise = y - prices[i - 1];
        line(c, x, math.min(y, prices[i - 1]) - 2, x,
            math.max(y, prices[i - 1]) + 2, decline.withAlpha(151), .7);
        box(c, x - 1.2, math.min(y, prices[i - 1]), 2.4,
            math.max(1.2, rise.abs()), .2, decline.withAlpha(124));
      }
    }
    outline(c, trace, decline, 1.35);
    dot(c, 232, prices.last, 2, decline);
    line(c, 240, 63, 240, 113, grid, .8);
    _actionLabel(c, '−12.8%', const Offset(258, 79), 8, decline);
    _actionLabel(c, '¥0.00', const Offset(258, 101), 8.9, decline);
    box(c, 186, 129, 23, 8, 2, const Color(0xff677480));
    box(c, 170, 136, 49, 4, 2, const Color(0xff677480));
    runner(c, Offset(90 - drop * 5, 150), false, true, 0, false, character,
        seated: true,
        scale: .86,
        expression: drop > .45
            ? CampusSpriteExpression.squeeze
            : CampusSpriteExpression.surprise);
    if (hasScenePartner) {
      runner(c, const Offset(46, 149), true, true, 0, false,
          _partner,
          seated: true, scale: .86);
    }
    box(c, 109, 140, 128, 6, 1, const Color(0xff8b8076));
  }

  void _drawRegressionCheck(Canvas c, double phase) {
    final wave = math.sin(phase * 2 * math.pi);
    _storyWorktop(c, 124, 124, 130, const Color(0xffd0b390));
    _propBox(c, 149, 95, 56, 28, 2, const Color(0xff4f565a));
    _propBox(c, 152, 98, 50, 21, 1, const Color(0xffe3ebe5));
    line(c, 156, 108, 198, 108, const Color(0xff9aa9a0), .7);
    line(c, 160, 108 + wave * 7, 194, 108 - wave * 7,
        wave < 0 ? const Color(0xffb87660) : const Color(0xff739589), 1.4);
    box(c, 171, 122, 12, 2, 1, const Color(0xff4f565a));
    runner(c, const Offset(113, 147), false, true, 0, false, character,
        seated: true, frontHand: CampusHandPose.desk, handMotion: .5 + .5 * wave);
    if (hasScenePartner) {
      runner(c, const Offset(244, 146), true, false, 0, false,
          _partner, seated: true, frontHand: CampusHandPose.desk, handMotion: .5 - .5 * wave);
    }
  }

  void _drawTutoringTable(Canvas c, double phase) {
    final beat = math.sin(phase * 2 * math.pi);
    // Full home-study interior over the seminar room backdrop.
    box(c, 0, 34, 300, 92, 0, const Color(0xfff1e7d5));
    box(c, 0, 124, 300, 38, 0, const Color(0xffd7c2a3));
    line(c, 0, 124, 300, 124, const Color(0xffb69b7e), 1.4);
    // Left home bookshelf.
    box(c, 16, 48, 42, 76, 2, const Color(0xff9f8168));
    for (final sy in [62.0, 80.0, 98.0, 114.0]) {
      line(c, 19, sy, 55, sy, const Color(0xff775f4c), 1.3);
      for (var k = 0; k < 4; k++) {
        final col = const [Color(0xff7a9596), Color(0xffb87b6f), Color(0xffc9b27a), Color(0xff6b7c8c)][k];
        box(c, 22.0 + k * 7.5, sy - 11, 5.5, 10, .5, col);
      }
    }
    // Right residential window with soft curtains.
    box(c, 214, 46, 62, 48, 2, const Color(0xffd8e4e3));
    line(c, 245, 46, 245, 94, const Color(0xffb69b7e), 1.4);
    line(c, 214, 70, 276, 70, const Color(0xffb69b7e), 1.2);
    box(c, 210, 44, 10, 56, 1.5, const Color(0xffc9b8a3));
    box(c, 270, 44, 10, 56, 1.5, const Color(0xffc9b8a3));
    // Warm desk lamp glow.
    oval(c, 150, 114, 68, 22, const Color(0x28ffd999));
    line(c, 113, 123, 113, 98, const Color(0xff6c6b69), 1.6);
    box(c, 107, 94, 15, 6, 2, const Color(0xffd8b177));
    // Tutoring desk with 3 tall subject stacks of error-question workbooks.
    _storyWorktop(c, 98, 124, 104, const Color(0xffb99c82));
    for (final (i, color) in [
      const Color(0xff7b9699),
      const Color(0xffb88378),
      const Color(0xffb8aa74),
    ].indexed) {
      final sx = 123.0 + 20 * i;
      for (var layer = 0; layer < 3; layer++) {
        final by = 119.0 - layer * 5.2;
        box(c, sx, by, 16, 4.6, .6, color);
        line(c, sx + 2, by + 2.2, sx + 14, by + 2.2, const Color(0xfff6edd8), .55);
        box(c, sx + 14.5, by + .8, 2.4, 1.8, .3, const Color(0xffcf6c62));
      }
    }
    const left = (feet: Offset(94, 146), scale: .84);
    const right = (feet: Offset(206, 146), scale: .84);
    runner(c, left.feet, false, true, 0, false, character,
        scale: left.scale, seated: true, blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.tired,
        frontHand: CampusHandPose.desk, handMotion: .5 + .5 * beat);
    if (hasScenePartner) {
      runner(c, right.feet, true, false, 0, false,
          _partner, scale: right.scale, seated: true, blocking: CampusActorBlocking.fixedMark,
          expression: CampusSpriteExpression.talk,
          frontHand: CampusHandPose.desk, handMotion: .5 - .5 * beat);
    }
  }

  void _drawInPersonLabMeeting(Canvas c, double phase) {
    const wood = Color(0xffb19176);
    const ink = Color(0xff5d6e74);
    box(c, 79, 46, 143, 49, 2, const Color(0xfff9f5e9));
    line(c, 151, 84, 206, 84, ink, .7);
    line(c, 151, 60, 151, 84, ink, .7);
    for (final (i, h) in [6.0, 10.0, 7.0, 18.0].indexed) {
      box(c, 156 + i * 11.5, 84 - h, 6, h, .8, const Color(0xff8ca49c));
    }
    _meetingText(c, 'Lab meeting', const Offset(91, 54), 10, ink);
    const facilitator = (feet: Offset(248, 132), scale: .72);
    const rear = (feet: Offset(75, 133), scale: .72);
    const frontLeft = (feet: Offset(123, 152), scale: .80);
    const frontRight = (feet: Offset(209, 152), scale: .80);
    _drawCrowdMember(c, facilitator.feet, 2,
        right: false, scale: facilitator.scale, handPose: CampusHandPose.raise,
        handMotion: .5 + .5 * math.sin(phase * 2 * math.pi));
    final seats = [if (hasScenePartner) rear, frontLeft, if (hasScenePartner) frontRight];
    for (final seat in seats) {
      final top = seat.feet.dy - 18;
      _storyWorktop(c, seat.feet.dx - 28, top, 61, wood);
      box(c, seat.feet.dx + 5, top - 5, 12, 5, .6, const Color(0xfff6eed7));
    }
    _drawCrowdMember(c, rear.feet, 0, right: true, scale: rear.scale, seated: true);
    runner(c, frontLeft.feet, false, true, 0, false, character,
        scale: frontLeft.scale, seated: true, frontHand: CampusHandPose.desk,
        handMotion: .5 + .5 * math.sin(phase * 2 * math.pi));
    if (hasScenePartner) {
      runner(c, frontRight.feet, true, false, 0, false,
          _partner, scale: frontRight.scale, seated: true);
    }
  }

  void _drawDiscussionDesk(Canvas c, Offset left, Offset right, double scale) {
    final depth = 5 * scale;
    final leftBack = left.translate(6 * scale, -depth);
    final rightBack = right.translate(-3 * scale, -depth);
    final edge = Offset(0, 3.5 * scale);
    for (final (foot, height) in [(left, 24.0), (right, 21.0)]) {
      final legX = foot.dx + (foot == left ? 4 : -4) * scale;
      line(c, legX, foot.dy + 2 * scale, legX, foot.dy + height * scale,
          const Color(0xff7c8279), 2.5 * scale);
    }
    fill(c, _storyPolygon([left, right, right + edge, left + edge]),
        const Color(0xffa78463));
    final top = _storyPolygon([leftBack, rightBack, right, left]);
    fill(c, top, const Color(0xffdfbc8b));
    outline(c, top, const Color(0xffb19571), .7 * scale);
  }

  void _drawLibraryDisagreement(Canvas c) {
    const door = _discussionRoomDoor;
    final doorway = door.opening;
    final latchFloor = doorway.bottom + door.latchBottomOffset;
    final progress = openingMotionProgress();
    final walk = campusRainDoorBlocking(progress, discussionRoom: true);
    final opening = door.openingPath;
    final view = opening.getBounds();
    c.save();
    c.clipPath(opening);
    c.drawRect(
      view,
      Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff172a42), Color(0xff395c78)],
      ).createShader(view),
    );
    fill(c, _storyPolygon(const [
      Offset(157, 106), Offset(169, 97), Offset(184, 103),
      Offset(208, 94), Offset(208, 126), Offset(157, 126),
    ]), const Color(0xff21384d));
    fill(c, _storyPolygon(const [
      Offset(157, 109), Offset(208, 117), Offset(208, 135), Offset(157, 125),
    ]), const Color(0xff2e485e));
    line(c, 161, 114, 181, 117, const Color(0xff47677c), .8);
    line(c, 181, 121, 204, 125, const Color(0xff526f80), .7);
    c.restore();
    outline(c, opening, const Color(0xffa2947e), 4);

    _drawSceneChair(c, (feet: const Offset(35, 135), scale: .59));
    _drawDiscussionDesk(c, const Offset(16, 128), const Offset(61, 121), .59);
    _drawSceneChair(c, (feet: const Offset(69, 147), scale: .80));
    _drawSceneChair(c, (feet: const Offset(129, 146), scale: .76));

    final through = ((walk.x - doorway.left) / doorway.width).clamp(0.0, 1.0);
    final approach = ((walk.x - 129) / (doorway.left - 129)).clamp(0.0, 1.0);
    final scale = .85 - .12 * through;
    if (hasScenePartner && walk.x - 23 * scale < doorway.right) {
      c.save();
      c.clipPath(Path()
        ..addRect(Rect.fromLTRB(0, 34, doorway.left, 162))
        ..addPath(opening, Offset.zero));
      runner(
        c, Offset(walk.x, 146 - 23 * approach - 9 * through), true, true,
        walk.walking ? campusActorTravelStride(walk.x - 129, .85) : 0,
        false, _partner,
        scale: scale,
        expression: CampusSpriteExpression.stern,
        authoredExpression: true,
        showSceneCue: through == 0,
      );
      c.restore();
    }
    door.paintLeaf(c, walk.doorOpen);
    line(c, doorway.left, latchFloor, doorway.right, doorway.bottom,
        const Color(0xffb7a98d), 1.5);

    final slam = ((progress - .74) / .09).clamp(0.0, 1.0);
    if (slam > 0 && slam < 1) {
      final flash = const Color(0xff9e8265).withValues(alpha: 1 - slam);
      line(c, 153, 86, 145 - 4 * slam, 81, flash, 1.4);
      line(c, 152, 102, 142 - 3 * slam, 102, flash, 1.4);
    }
    final close = Curves.easeIn.transform((progress / .10).clamp(0.0, 1.0));
    final h = 17 - 14 * close;
    _drawDiscussionDesk(c, const Offset(74, 128), const Offset(152, 119), 1);
    fill(c, _storyPolygon([
      Offset(90, 122 - h), Offset(117, 119 - h),
      const Offset(117, 119), const Offset(90, 122),
    ]), const Color(0xff506172));
    fill(c, _storyPolygon(const [
      Offset(89, 121), Offset(117, 118), Offset(121, 120), Offset(91, 124),
    ]), const Color(0xff475662));
    runner(c, Offset(walk.playerX, 147), false, true,
        walk.chasing ? campusActorTravelStride(walk.playerX - 69, .84) : 0,
        false, character,
        seated: progress < .36, seatSupport: _SeatSupport.builtIn, scale: .84,
        authoredExpression: this.progress < _resultStart,
        frontHand: walk.chasing ? CampusHandPose.raise : null,
        handMotion: walk.chasing ? .65 : 0,
        expression: walk.chasing
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.sad);
  }

  void _drawWrathTaskLog(Canvas c, double phase) {
    const ink = Color(0xff53646b);
    final pulse = math.sin(2 * math.pi * phase);
    _storyWorktop(c, 99, 124, 106, const Color(0xffaf997e));
    _propBox(c, 126, 91, 51, 28, 2, ink);
    _propBox(c, 129, 94, 45, 22, 1, const Color(0xffdce8df));
    for (var i = 0; i < 3; i++) {
      final y = 99.0 + i * 5;
      box(c, 133, y, 3, 3, .4, i == 2 ? const Color(0xffc08072) : _campusBlue);
      line(c, 140, y + 1.2, 166 - i * 4.0, y + 1.2, ink, .7);
    }
    box(c, 119, 119, 65, 4, .8, ink);
    if (hasScenePartner) {
      runner(c, const Offset(205, 149), true, false, 0, false,
          _partner, seated: true, scale: .85, blocking: CampusActorBlocking.fixedMark,
          headTilt: -.08 + .05 * pulse, expression: CampusSpriteExpression.talk);
    }
    runner(c, const Offset(97, 148), false, true, 0, false, character,
        seated: true, scale: .85, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.desk, handMotion: .5 + .5 * pulse,
        expression: CampusSpriteExpression.stern);
  }

  void _drawBehaviorReplicationCheck(Canvas c, double p) {
    const frame = Color(0xff4a5863);
    const screenBg = Color(0xff2d3944);
    const pilotCol = Color(0xff89b5a0);
    const formalCol = Color(0xffd08479);
    final pulse = .5 + .5 * math.sin(p * 2 * math.pi);
    final leftTalk = math.sin(p * 2 * math.pi) >= 0;
    // Central lab desk + split-screen monitor comparing pilot vs formal runs.
    _storyWorktop(c, 92, 126, 116, const Color(0xffa9937e));
    box(c, 144, 118, 12, 8, 1, frame);
    box(c, 134, 124, 32, 2.5, .8, frame);
    _propBox(c, 106, 74, 88, 46, 2.4, frame);
    box(c, 109, 77, 82, 40, 1.2, screenBg);
    line(c, 150, 80, 150, 114, const Color(0xff5a6d7a), .8);
    _meetingText(c, chinese ? '预实验' : 'PILOT', const Offset(116, 79), 5.6, pilotCol);
    _meetingText(c, chinese ? '正式' : 'FORMAL', const Offset(156, 79), 5.6, formalCol);
    for (final (i, h) in [10.0, 15.0, 21.0].indexed) {
      box(c, 115.0 + i * 10, 111 - h, 6, h, .7, pilotCol);
    }
    for (final (i, h) in [19.0, 11.0, 7.0].indexed) {
      box(c, 157.0 + i * 10, 111 - h, 6, h, .7, formalCol);
    }
    dot(c, 186, 82, 1.7 + .4 * pulse, formalCol);
    // Open lab protocol sheet resting on the bench.
    box(c, 122, 121, 18, 5, .5, const Color(0xfff3ebd8));
    line(c, 125, 123.5, 136, 123.5, const Color(0xff8e9996), .6);
    // Equal-scale researchers discussing the diverging results.
    runner(c, const Offset(84, 150), false, true, 0, false, character,
        scale: .85,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        frontHand: CampusHandPose.desk,
        handMotion: leftTalk ? pulse : .2,
        expression: leftTalk
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.stern);
    if (hasScenePartner) {
      runner(c, const Offset(216, 150), true, false, 0, false, _partner,
          scale: .85,
          seated: true,
          blocking: CampusActorBlocking.fixedMark,
          frontHand: CampusHandPose.desk,
          handMotion: leftTalk ? .2 : pulse,
          expression: leftTalk
              ? CampusSpriteExpression.calm
              : CampusSpriteExpression.talk);
    }
  }

  void _drawFieldworkConsent(Canvas c, double phase) {
    final pulse = math.sin(phase * math.pi * 2);
    _drawCrowdMember(c, const Offset(75, 141), 3, right: true,
        scale: .74);
    runner(c, const Offset(139, 150), false, true, 0, false, character,
        scale: .85, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.hold,
        heldProp: (canvas, grip) {
          box(canvas, grip.dx - 1.0, grip.dy - 6, 9, 11, .6,
              const Color(0xfffaf2dd));
          for (final y in [-3.0, -1.0, 1.0]) {
            line(canvas, grip.dx + 1, grip.dy + y, grip.dx + 6, grip.dy + y,
                const Color(0xff899990), .65);
          }
        });
    if (hasScenePartner) {
      runner(c, const Offset(191, 147), true, false, 0, false,
          _partner, scale: .86, blocking: CampusActorBlocking.fixedMark,
          headTilt: -.14 + .05 * pulse, expression: CampusSpriteExpression.sad);
    }
  }
}

extension _CampusLakeWaterSampling on _EventPainter {
  void _drawDayuwanWaterSample(Canvas c, double t) {

    final ambient = sceneAmbientPhase;
    final phase = ambient ?? (timelineMilliseconds > 0 ? t : .40);
    final reach = (.5 - .5 * math.cos(phase * math.pi * 2));

    const hero = Offset(119, 142);
    const other = Offset(183, 142);
    final partnerReach = .5 - .5 * math.cos((phase + .28) * math.pi * 2);
    runner(c, hero, false, true, 0, false, character,
        frontHand: CampusHandPose.hold,
        handMotion: reach,
        heldProp: (canvas, grip) => _drawSampleBottle(
          canvas, grip.translate(0, -8), const Color(0xffdd985f),
        ),
        headTilt: reach * .11,
        expression: reach > .75
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm);
    if (hasScenePartner) {
      runner(c, other, true, false, 0, false, _partner,
          frontHand: CampusHandPose.hold,
          handMotion: partnerReach,
          heldProp: (canvas, grip) => _drawSampleBottle(
            canvas, grip.translate(0, -8), const Color(0xff779dc0),
          ),
          headTilt: .07,
          expression: reach > .75
              ? CampusSpriteExpression.squeeze
              : CampusSpriteExpression.calm);
    }

    if (ambient != null && reach > .47) {
      // Wind tugs at the loose sticky label, not the player's placement.
      final gust = math.sin(((reach - .47) / .53) * math.pi) * 6;
      final flyerX = 148 + gust * 1.25;
      final flyerY = 118 - gust * .7;
      line(c, flyerX - 5, flyerY, flyerX - 1, flyerY - .3,
          const Color(0xbbe9ede1), .65);
      box(c, flyerX, flyerY - .8, 5.3, 2.4, .6, const Color(0xfff4d5a0));
    }
    // Narrow foreground clusters are painted last, but below feet and well
    // outside the cast and sample props, so no stems cover the action.
    _drawLakePlants(c, phase);
  }



  void _drawSampleBottle(Canvas c, Offset o, Color label) {
    box(c, o.dx, o.dy + 1.6, 4.8, 8.4, 1.3, const Color(0xffeef3e4));
    box(c, o.dx + .55, o.dy + 5, 3.7, 4, .6, const Color(0xffacc8c0));
    box(c, o.dx + .25, o.dy + 4.4, 4.3, 2.0, .4, label);
    box(c, o.dx + .75, o.dy, 3.3, 2.25, .55, const Color(0xff647573));
  }

  void _drawLakePlants(Canvas c, double p) {
    for (var i = 0; i < 14; i++) {
      final x = i < 7 ? 5 + i * 6.1 : 252 + (i - 7) * 6.8;
      final height = 6.0 + (i * 7 % 16);
      final sway = math.sin(p * math.pi * 2 + i * .57) * 1.8;
      final y = 162 - height;
      final stem = i.isEven ? const Color(0xff78967a) : const Color(0xff91a887);
      outline(
          c,
          Path()
            ..moveTo(x, 162)
            ..quadraticBezierTo(x + (i % 3) * 2, y + 5, x + sway, y),
          stem,
          1.6);
      if (i % 3 == 0) {
        final petal =
            i.isEven ? const Color(0xffe8cc87) : const Color(0xffdcab9f);
        oval(c, x + sway, y - .1, 4.1, 2.8, petal);
        dot(c, x + sway, y - .1, .65, const Color(0xfff5e9bd));
      }
    }
  }
}
