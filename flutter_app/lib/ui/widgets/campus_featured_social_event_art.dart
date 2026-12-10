part of 'campus_event_scene.dart';

extension _FeaturedSocialEventArt on _EventPainter {
  void _recordingInterrupted(Canvas c, double phase) {
    final t = (phase + 1) % 1;
    final quiet = t < .21 || t > .81;
    final startled = t >= .49 && t < .63;
    final noise = t >= .46 && t < .70
        ? math.sin((t - .46) / .24 * math.pi)
        : 0.0;
    const desk = _dormLoftDesk;
    final laptopX = desk.center.dx - 1.5;
    final micX = laptopX - 9;
    final top = desk.top;
    const ink = Color(0xff4c4b55);
    const signal = Color(0xffbf726b);

    // Only the equipment display reacts to noise. No floating corridor prop.
    _propBox(c, laptopX, top - 23, 29, 20, 1.7, ink);
    box(c, laptopX + 2, top - 21, 25, 15, .7, const Color(0xffe7d9ca));
    box(c, laptopX - 1, top - 3, 34, 3, .8, const Color(0xff858086));
    final wave = Path()..moveTo(laptopX + 4, top - 13);
    for (var i = 1; i <= 13; i++) {
      wave.lineTo(laptopX + 4 + i * 1.6,
          top - 13 + math.sin(i * 1.9 + t * 43) * (1 + noise * 4.1));
    }
    outline(c, wave, Color.lerp(const Color(0xff78948c), signal, noise)!, .8);
    line(c, micX - 4, top - 1, micX + 4, top - 1, ink, 1.3);
    line(c, micX, top - 7, micX, top - 2, ink, 1.1);
    box(c, micX - 3, top - 14, 6, 8, 2.4, ink);
    dot(c, micX, top - 10, .8, startled ? signal : const Color(0xff7cc7a4));

    runner(c, _dormDeskLeftSeat, false, true, 0, false, character,
        scale: .80, seated: true,
        authoredExpression: progress < _resultStart,
        expression: startled
            ? CampusSpriteExpression.surprise
            : quiet || t >= .63
                ? CampusSpriteExpression.calm
                : CampusSpriteExpression.talk,
        headTilt: -.10 * noise);
    if (hasScenePartner) {
      runner(c, _dormDeskRightSeat, true, startled, 0, false, _partner,
          scale: .80, seated: true,
          authoredExpression: progress < _resultStart,
          expression: startled
              ? CampusSpriteExpression.stern
              : t >= .63 && t < .81
                  ? CampusSpriteExpression.talk
                  : CampusSpriteExpression.calm);
    }
  }

  void _fixedMahjong(Canvas c, double p, {bool tabletopRpg = false}) {
    const wood = Color(0xffa08069);
    const green = Color(0xff668e79);
    final shuffle = math.sin(p * 6 * math.pi);
    const front = (feet: Offset(146, 155), scale: .79);
    const left = (feet: Offset(82, 142), scale: .78);
    const right = (feet: Offset(217, 142), scale: .78);
    const back = (feet: Offset(147, 125), scale: .73);
    if (hasScenePartner) {
      _drawCrowdMember(c, back.feet, 2, right: true, scale: back.scale,
          seated: true, handPose: CampusHandPose.desk, handMotion: .5 - .5 * shuffle);
    }

    // The top overlaps the back player's knees, not their entire chair.
    line(c, 111, 130, 111, 152, wood, 4);
    line(c, 187, 130, 187, 152, wood, 4);
    fill(c, _actionPolygon(const [
      Offset(111, 110), Offset(187, 110),
      Offset(204, 134), Offset(94, 134),
    ]), wood);
    fill(c, _actionPolygon(const [
      Offset(114, 113), Offset(184, 113),
      Offset(197, 130), Offset(101, 130),
    ]), green);

    if (tabletopRpg) {
      runner(c, left.feet, false, true, 0, false, character,
          seated: true, scale: left.scale,
          frontHand: CampusHandPose.desk, handMotion: .5 + .5 * shuffle);
    } else {
      _drawCrowdMember(c, left.feet, 3,
          right: true, seated: true, scale: left.scale,
          handPose: CampusHandPose.desk, handMotion: .5 + .5 * shuffle);
    }
    _actionNpc(c, right.feet, seated: true, scale: right.scale,
        frontHand: CampusHandPose.desk);
    if (tabletopRpg) {
      const paper = Color(0xfff4ecd9);
      for (final (x, y) in [(114.0, 120.0), (172.0, 120.0), (143.0, 114.0)]) {
        box(c, x, y, 14, 9, 1, paper);
        line(c, x + 2, y + 3, x + 11, y + 3, const Color(0xff85948a), .6);
        line(c, x + 2, y + 6, x + 9, y + 6, const Color(0xff85948a), .6);
      }
      for (final (i, color) in const [Color(0xffbf884c), Color(0xff93b4bf),
          Color(0xffab747c)].indexed) {
        final x = 143.0 + i * 8 + shuffle * (i == 1 ? .9 : .25);
        final y = 122.0 + (i % 2) * 2;
        fill(c, Path()..moveTo(x,y-3)..lineTo(x+3,y)
          ..lineTo(x+1,y+3)..lineTo(x-2,y+3)..lineTo(x-3,y)..close(), color);
        dot(c,x,y,.7,paper);
      }
    } else {
      for (var i = 0; i < 7; i++) {
        box(c, 117.0 + i * 9, 115 + shuffle * (i % 2), 7, 4, 1,
            const Color(0xfff0e8d4));
        box(c, 116.0 + i * 9, 124 - shuffle * (i % 2), 7, 4, 1,
            const Color(0xfff0e8d4));
        dot(c, 120.0 + i * 9, 126 - shuffle * (i % 2), .7,
            const Color(0xff5f8670));
      }
      for (var i = 0; i < 3; i++) {
        final x = 136 + i * 8 + shuffle * (i - 1);
        box(c, x, 119, 5, 3.8, .8, const Color(0xfff0e8d4));
      }
    }
    _drawSceneChair(c, front);
    if (!tabletopRpg) {
      runner(c, const Offset(41, 149), false, true, 0, false, character,
          scale: .79, blocking: CampusActorBlocking.fixedMark);
    }
  }

  void _drawDoublesRally(Canvas c, {required bool showDeuceScore}) {
    const ink = Color(0xff465468);
    const mesh = Color(0x8c5a6272);
    const shuttleColor = Color(0xfffff7da);
    if (showDeuceScore) {
      box(c, 110, 42, 80, 29, 4, ink);
      _propBox(c, 116, 46, 68, 20, 2, const Color(0xff576878));
      _drawFourDigitScore(c, 127, 49, '20:20', const Color(0xfff8d88c), 1.4);
    }

    // The far and near posts divide the sides along the depth of one court.
    for (var i = 0; i <= 4; i++) {
      final y = i * 4.0;
      line(c, 148, 80 + y, 152, 124 + y, mesh, .7);
    }
    for (var i = 0; i <= 8; i++) {
      final depth = i / 8;
      final x = 148 + 4 * depth;
      final y = 80 + 44 * depth;
      line(c, x, y, x, y + 16, mesh, .65);
    }
    line(c, 148, 80, 152, 124, const Color(0xffedead8), 1.65);
    line(c, 148, 80, 148, 103, ink, 1.5);
    line(c, 152, 124, 152, 148, ink, 1.5);

    // Back-left -> front-right -> front-left -> back-right -> back-left.
    // One clock controls ball flight, each hitter's pose and their footwork.
    const order = [1, 2, 0, 3];
    final moving = sceneAmbientPhase != null && progress < _resultStart;
    final turn = moving ? (timelineMilliseconds / 1100) % order.length : .5;
    final shot = turn.floor();
    final flight = turn - shot;
    final racketHeads = List<Offset>.filled(4, Offset.zero);
    void player(Offset home, int slot,
        {required bool right, bool partner = false, double scale = .78}) {
      final strike = ((turn - order.indexOf(slot) + 2) % order.length) - 2;
      final prep = moving
          ? math.pow((1 - strike.abs() / .40).clamp(0.0, 1.0), 2).toDouble()
          : 0.0;
      final bend = moving ? math.exp(-math.pow((strike - .04) / .19, 2)) : 0.0;
      final swing = -.55 + 1.45 * bend;
      final lunge = (right ? 1 : -1) * 8 * prep;
      final stride = prep == 0 || strike.abs() < .025
          ? 0.0
          : campusActorTravelStride(lunge.abs(), scale);
      runner(c, home.translate(lunge, 0), partner, right, stride, false,
          partner ? _partner : character,
          crowdStyle: slot >= 2
              ? campusPersonStyle(null, 'crowd:$_crowdSeed:$slot')
              : null,
          scale: scale,
          blocking: CampusActorBlocking.fixedMark,
          expression: bend > .70 ? CampusSpriteExpression.squeeze : null,
          frontHand: CampusHandPose.hold,
          heldProp: (canvas, hand) {
            final angle = .34 + swing * .48;
            final head = hand + Offset(17 * math.sin(angle), -17 * math.cos(angle));
            racketHeads[slot] = _scenePoint(canvas, head);
            _rallyRacket(canvas, hand, swing);
          });
    }

    if (hasScenePartner) {
      player(const Offset(57, 138), 1, right: true, partner: true);
    }
    player(const Offset(195, 121), 2, right: false, scale: .68);
    player(const Offset(105, 124), 0, right: true, scale: .72);
    player(const Offset(246, 145), 3, right: false);
    if (!hasScenePartner) return;

    final from = racketHeads[order[shot]];
    final to = racketHeads[order[(shot + 1) % order.length]];
    final shuttle = Offset.lerp(from, to, flight)! -
        Offset(0, 29 * 4 * flight * (1 - flight));
    final facing = to.dx > from.dx ? 1 : -1;
    line(c, shuttle.dx - facing * 5, shuttle.dy - 2.3,
        shuttle.dx, shuttle.dy, shuttleColor, 1.35);
    dot(c, shuttle.dx, shuttle.dy, 2.15, shuttleColor);
  }

  void _drawStoryRally(Canvas c, double phase) {
    const ink = Color(0xff465468);
    for (var row = 0; row < 6; row++) {
      final y = 100.0 + row * 3;
      line(c, 144, y, 156, y, const Color(0x8c5a6272), .6);
    }
    for (final x in [144.0, 148.0, 152.0, 156.0]) {
      line(c, x, 100, x, 115, const Color(0x8c5a6272), .6);
    }
    line(c, 144, 100, 156, 100, const Color(0xffedead8), 1.65);
    line(c, 144, 99, 144, 125, ink, 1.4);
    line(c, 156, 99, 156, 125, ink, 1.4);
    final moving = sceneAmbientPhase != null && progress < _resultStart;
    void player(Offset at, int slot, {required bool right, bool npc = false,
        double scale = .82}) {
      final beat = 2 * math.pi * phase - slot * .88;
      final shift = moving ? 5 * math.sin(beat) : 0.0;
      final move = moving ? campusActorTravelStride(shift.abs(), scale) : 0.0;
      final swing = math.sin(beat * 2);
      runner(c, at.translate(shift, 0), npc, right, move, false,
          npc ? _partner : character,
          scale: scale,
          blocking: CampusActorBlocking.fixedMark,
          expression: swing > .72 ? CampusSpriteExpression.squeeze : null,
          frontHand: CampusHandPose.hold,
          heldProp: (canvas, hand) => _rallyRacket(canvas, hand, swing));
    }
    if (hasScenePartner) {
      player(const Offset(216, 147), 1, right: false, npc: true);
    }
    player(const Offset(89, 148), 0, right: true);
    final sweep = phase * math.pi * 4;
    final shuttle = Offset(150 + 75 * math.cos(sweep), 93 - 14 * math.sin(sweep).abs());
    dot(c, shuttle.dx, shuttle.dy, 2.2, const Color(0xfff7edcc));
    line(c, shuttle.dx, shuttle.dy, shuttle.dx + 5 * math.sin(sweep),
        shuttle.dy - 2.5, const Color(0xfff7edcc), 1.4);
  }

  void _drawScrimAtClub(Canvas c, double phase) {
    const deskY = 94.0;
    const frame = Color(0xff536c72);
    final tick = math.sin(phase * math.pi * 2);
    for (final x in [40.0, 75.0]) {
      box(c, x, deskY - 17, 22, 15, 1, frame);
      box(c, x + 2, deskY - 15, 18, 11, .7, const Color(0xff9fbcaf));
      box(c, x - 1, deskY - 2, 24, 2, .6, frame);
      dot(c, x + 11 + tick * 4, deskY - 10, 1.5, _campusBlue);
    }
    runner(c, const Offset(62, 123), false, true, 0, false, character,
        seated: true, blocking: CampusActorBlocking.fixedMark, scale: .8,
        frontHand: CampusHandPose.desk, handMotion: .5 + .5 * tick);
    _drawCrowdMember(c, const Offset(106, 120), 1, right: false,
        scale: .76, seated: true,
        handPose: CampusHandPose.desk, handMotion: .5 - .5 * tick,
        authoredBackground: true);
    _drawCrowdMember(c, const Offset(200, 142), 2, right: false,
        scale: .79, authoredBackground: true);
  }

  void _drawRailWaitingStory(Canvas c, double phase, {required bool working}) {
    const steel = Color(0xff697d82);
    const wood = Color(0xffad9279);
    box(c, 93, 44, 113, working ? 22 : 28, 2, const Color(0xff4e626d));
    if (working) {
      _meetingText(c, 'Delayed · Waiting Hall',
          const Offset(108, 49), 9, const Color(0xffeee9d7));
    } else {
      _meetingText(c, 'SHANGHAI  ·  EXIT', const Offset(111, 45), 7,
          const Color(0xffeee9d7));
      _meetingText(c, 'KUNSHAN SOUTH  ·  24 MIN', const Offset(102, 55), 7,
          const Color(0xffefcf99));
    }
    for (final x in [32.0, 92.0, 152.0, 218.0]) {
      box(c, x, 114, 49, 10, 2, wood);
      line(c, x + 5, 124, x + 5, 136, steel, 2);
      line(c, x + 43, 124, x + 43, 136, steel, 2);
    }
    _drawCrowdMember(c, const Offset(56, 136), 1, right: true, scale: .67, seated: true, seatSupport: _SeatSupport.builtIn, authoredBackground: true);
    _drawCrowdMember(c, const Offset(243, 136), 2, right: false, scale: .69, seated: true, seatSupport: _SeatSupport.builtIn, authoredBackground: true);
    final tap = math.sin(phase * 4 * math.pi);
    if (working) {
      runner(c, const Offset(150, 140), false, true, 0, false, character,
          seated: true, scale: .86, blocking: CampusActorBlocking.fixedMark,
          frontHand: CampusHandPose.hold, handMotion: tap.clamp(0.0, 1.0),
          heldProp: (canvas, hand) {
            box(canvas, hand.dx - 2, hand.dy - 7, 16, 9, .7, steel);
            box(canvas, hand.dx - 4, hand.dy + 1, 17, 2, .6, steel);
          });
    } else {
      // Platform glass and parked high-speed train waiting behind the boarding gate.
      box(c, 152, 74, 148, 34, 1, const Color(0xff425461));
      box(c, 154, 76, 144, 30, .5, const Color(0xff5b707d));
      final nose = _actionPolygon(const [
        Offset(162, 104),
        Offset(175, 84),
        Offset(298, 84),
        Offset(298, 104),
      ]);
      fill(c, nose, const Color(0xffe7e4dc));
      line(c, 169, 96, 298, 96, const Color(0xffb85e54), 1.8);
      for (final wx in [186.0, 206.0, 226.0, 246.0, 266.0, 284.0]) {
        box(c, wx, 87.5, 13, 5.5, 1.1, const Color(0xff3c4c59));
      }
      // Warm toast stand on the left concourse.
      _storyWorktop(c, 18, 117, 61, wood);
      _propOval(c, 49, 115, 38, 7, const Color(0xff685a50));
      for (final x in [37.0, 46.0, 55.0]) {
        box(c, x, 109, 7, 6, 1.5, const Color(0xffc28f62));
        box(c, x + 1, 110, 5, 4, 1, const Color(0xffedcca0));
      }
      // Ticket gate (rear housing) + retractable flaps opening as player arrives.
      final step = Curves.easeOut.transform((phase * 1.45).clamp(0.0, 1.0));
      final gateOpen = Curves.easeInOut.transform(((phase - .45) / .28).clamp(0.0, 1.0));
      final walking = step > .02 && step < .98;
      box(c, 168, 116, 18, 28, 2, const Color(0xff6b7c85));
      box(c, 170, 118, 14, 7, 1, const Color(0xff3d4d58));
      dot(c, 177, 121.5, 1.8,
          gateOpen > .35 ? const Color(0xff7ed0a3) : const Color(0xffe5b869));
      final flapH = 12.0 * (1 - gateOpen * .82);
      if (flapH > 1.2) {
        box(c, 173, 127, 8, flapH, 1, const Color(0xffbe6a62));
      }
      final playerX = 98.0 + 48.0 * step;
      runner(c, Offset(playerX, 145), false, true,
          walking ? campusActorTravelStride(48.0 * step, .84) : 0, false, character,
          scale: .84, blocking: CampusActorBlocking.fixedMark,
          frontHand: CampusHandPose.hold,
          handMotion: gateOpen,
          heldProp: (canvas, hand) {
            box(canvas, hand.dx - 2, hand.dy - 6, 5, 8, 1, steel);
            box(canvas, hand.dx - 1, hand.dy - 5, 3, 5, .5, const Color(0xffc6d9d8));
          });
      // Foreground ticket gate housing framing the lane.
      box(c, 164, 134, 22, 22, 2, const Color(0xff5a6b75));
      box(c, 167, 136, 16, 4.5, 1, const Color(0xff8fa3ad));
    }
  }

  void _drawCrossroadMessages(Canvas c, double phase) {
    const ink = Color(0xff485b68);
    const phone = Color(0xffdbe4d4);
    runner(c, const Offset(146, 150), false, true, 0, false, character,
        scale: .88, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.chest,
        expression: CampusSpriteExpression.stern,
        heldProp: (canvas, hand) {
          box(canvas, hand.dx - 2, hand.dy - 11, 8, 13, 1.4, ink);
          box(canvas, hand.dx - .8, hand.dy - 9.5, 5.6, 9.5, .7, phone);
          line(canvas, hand.dx, hand.dy - 7.5, hand.dx + 4, hand.dy - 7.5, ink, .6);
          for (final (i, color) in const [Color(0xff9c7377), Color(0xff6e8b98)].indexed) {
            final opacity = .65 + .3 * math.sin(phase * 2 * math.pi - i * .8);
            box(canvas, hand.dx + 8 + 5 * i, hand.dy - 19 + 6 * i, 8, 4, 1.2,
                color.withValues(alpha: opacity));
          }
        });
  }

  void _drawPassingClassmates(Canvas c, double phase) {
    const from = 340.0, to = -40.0, period = 6.8, pace = .34;
    final seconds = timelineMilliseconds / 1000;
    final p = _highlightProgress(.50);
    final seen = p >= .31 && p < .58;
    if (sceneAmbientPhase != null && progress < _resultStart) {
      for (var i = 0; i < 2; i++) {
        final f = campusOneWayFormationPhase(seconds, i,
            distance: from - to, period: period, minPixelSpacing: 46,
            paceVariation: pace, speed: spriteMotionSpeed, castCount: 2);
        if (f < 0 || f >= 1) continue;
        final walk = campusWalkingRoutePose(f * period,
            period: period, route: CampusWalkingRoute.offscreenWrap,
            from: from, to: to, paceVariation: pace, spriteScale: .66, gaitSlot: i);
        _drawCrowdMember(c, Offset(walk.x, 133 + i * 6.0), i,
            right: false, scale: .66, stride: walk.stride,
            authoredBackground: true, cheerful: f > .28 && f < .5);
      }
    }
    const start = -32.0, length = 367.0;
    final distance = length * _sceneTravel(p, 0, 1);
    runner(c, Offset(start + distance, 152), false, true,
        _sceneStride(distance, length, .87), false, character,
        scale: .87, blocking: CampusActorBlocking.fixedMark,
        expression: seen ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
        authoredExpression: true, headYaw: seen ? -.42 : 0);
  }

  void _dormEsportsTrial(Canvas c, double phase, {int notice = 0, bool withRoommate = false}) {
    // The dorm background already paints a desk at (203, 94).
    const desk = Offset(203, 94);
    const frame = Color(0xff52636b);
    const screen = Color(0xffa8cbbd);
    final pulse = math.sin(phase * math.pi * 2);
    box(c, desk.dx + 22, desk.dy - 18, 26, 15, 1.5, frame);
    box(c, desk.dx + 24, desk.dy - 16, 22, 11, .5, screen);
    box(c, desk.dx + 21, desk.dy - 3, 29, 3, 1, frame);
    line(c, desk.dx + 27, desk.dy - 8, desk.dx + 43, desk.dy - 8, frame, .7);
    dot(c, desk.dx + 35 + pulse * 5, desk.dy - 11, 1.4, _campusBlue);
    if (id == 'esports_replay_review') {
      box(c, 230, 80, 17, 7, .6, frame);
      line(c, 232, 85, 245, 85, const Color(0xffa8cbbd), .6);
      for (final x in [237.0, 239.0]) {
        line(c, x, 81, x, 83.5, const Color(0xffeee9d7), .75);
      }
    } else if (id == 'roommate_game_queue') {
      box(c, 228, 78, 18, 10, .8, const Color(0xffeee8d5));
      _meetingText(c, '3 / 4', const Offset(231, 78.5), 4.6, frame);
      line(c, 231, 85, 244, 85, const Color(0xff778d79), .7);
    } else if (id == 'esports_boosting' || id == 'esports_scrim_invite') {
      final trial = id == 'esports_scrim_invite';
      box(c, 228, 78, 18, 10, .8, const Color(0xffeee8d5));
      _meetingText(c, trial ? 'TRIAL' : 'DM', const Offset(231, 78), 4.5, frame);
      line(c, 231, 85, 244, 85,
          trial ? const Color(0xff778d79) : const Color(0xffa16872), .7);
    } else if (notice == 3) {
      final accepted = storyChoice?.id == 'if_stage3_enter:esports';
      final declined = storyChoice?.id == 'if_stage3_decline:esports';
      if (!declined) {
        box(c, 228, 79, 18, 9, .8, const Color(0xffeee8d5));
        _meetingText(c, accepted ? 'READY' : 'TRIAL', const Offset(230, 80), 4.1, frame);
      }
      if (accepted) {
        box(c, 230, 91, 9, 4, .7, const Color(0xffead8b8));
      }
    } else if (notice != 0) {
      final opacity = (.48 + .52 * (phase * 2).clamp(0.0, 1.0));
      box(c, 228, 79, 19, 8, 1, const Color(0xfff1ebe1).withValues(alpha: opacity));
      if (notice == 1) {
        dot(c, 231, 82, 1.3, _campusBlue);
        line(c, 235, 82, 244, 82, frame, .65);
      } else {
        for (final y in [81.0, 83.0, 85.0]) {
          line(c, 232, y, 244, y, frame, .55);
        }
      }
    }
    if (id == 'roommate_game_queue') {
      // 3 roommates calling the player in for a 4-stack dorm squad.
      _drawCrowdMember(c, const Offset(88, 138), 0,
          right: true, scale: .82, seated: true, authoredBackground: true);
      _drawCrowdMember(c, const Offset(138, 138), 1,
          right: true, scale: .82, handPose: CampusHandPose.raise,
          handMotion: .5 + .5 * pulse, authoredBackground: true, cheerful: true);
    }
    const seat = (feet: Offset(216, 120), scale: .82);
    runner(c, seat.feet, false, true, 0, false, character,
        seated: true, scale: .82,
        frontHand: CampusHandPose.chest, blocking: CampusActorBlocking.fixedMark);
    if (id == 'esports_scrim_invite') {
      runner(c, const Offset(264, 122), true, false, 0, false,
          _partner, scale: .82,
          actorStyle: hasScenePartner ? null : campusPersonStyle(null, 'roommate'),
          expression: pulse > 0
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.smile,
          frontHand: CampusHandPose.raise,
          handMotion: .5 + .5 * pulse,
          blocking: CampusActorBlocking.fixedMark);
    } else if (withRoommate && hasScenePartner) {
      runner(c, const Offset(265, 122), true, false, 0, false,
          _partner, scale: .82,
          frontHand: id == 'roommate_game_queue'
              ? CampusHandPose.raise
              : CampusHandPose.chest,
          handMotion: id == 'roommate_game_queue' ? .5 - .5 * pulse : 0,
          blocking: CampusActorBlocking.fixedMark);
    }
  }
}
