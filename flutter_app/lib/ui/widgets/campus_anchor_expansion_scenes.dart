part of 'campus_event_scene.dart';

extension _CampusAnchorScenePainter on _EventPainter {
  void _drawAuthoredAnchor(Canvas c, double t) {
    const ink = Color(0xff3e3a35);
    const paper = Color(0xfff3eee2);
    const sage = Color(0xff8aa899);
    const clay = Color(0xffc97b63);
    const gold = Color(0xffe3c578);
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .48 : t);
    final wave = math.sin(p * math.pi * 2);
    final pulse = (1 + wave) / 2;
    final night = sceneLighting == CampusSceneLighting.midnight ||
        sceneLighting == CampusSceneLighting.evening;
    final seat = night ? const Color(0xff767489) : const Color(0xff939f8b);

    void chair(double x, double y) {
      box(c, x - 11, y - 26, 17, 17, 2, seat);
      box(c, x - 10, y - 9, 20, 3.5, 1.2, seat);
      line(c, x - 8, y - 7, x - 9, y, ink, .8);
      line(c, x + 8, y - 7, x + 9, y, ink, .8);
    }

    void table(double x, double width, {double y = 132}) {
      const ground = 151.0;
      final top = setting == CampusSetting.readingWindows
          ? const Color(0xffeeeae0)
          : (night ? const Color(0xff927b79) : const Color(0xffb49373));
      oval(c, x + width / 2, ground, width + 4, 4, const Color(0x41705c50));
      for (final xx in [x + 3, x + width - 5]) {
        box(c, xx, y + 3, 2, ground - y - 3, .45, ink);
      }
      box(c, x, y, width, 4.5, 1.3, top);
      line(c, x + 1, y + 4.2, x + width - 1, y + 4.2, ink, .6);
    }

    void lamp(double x, double y) {
      if (night) {
        final center = Offset(x - 17, y - 13);
        c.drawOval(
            Rect.fromCenter(center: center, width: 121, height: 89),
            Paint()
              ..shader = ui.Gradient.radial(center, 59, const [
                Color(0x70f6bb75),
                Color(0x33ec9b70),
                Color(0x00ec9b70)
              ], [
                0,
                .49,
                1
              ]));
        oval(c, x - 13, y + 3, 55, 6, const Color(0x2de3c578));
      }
      line(c, x, y, x, y - 27, sage, 1.5);
      line(c, x, y - 27, x - 9, y - 30, sage, 1.3);
      box(c, x - 15, y - 31, 11, 4, 1.5, gold);
      box(c, x - 4, y, 8, 1.5, .7, ink);
    }

    Offset actor(double x,
        {bool partner = false,
        bool sitting = true,
        CampusHandPose hand = CampusHandPose.desk,
        double y = 151}) {
      const scale = .86;
      final at = Offset(x, y);
      final right = !partner;
      var grip = at;
      if (!partner || hasScenePartner) {
        runner(c, at, partner, right, 0, false,
            partner ? _partner : character,
            castFriend: partner && companion != null,
            seated: sitting,
            blocking: CampusActorBlocking.fixedMark,
            scale: scale,
            frontHand: hand,
            handMotion: (pulse + 1) / 2,
            onWorldGrip: (value) => grip = value,
            naturalPalette: true,
            expression: spriteExpression(partner));
      }
      return grip;
    }

    void rule(double x, double y, double w, Color color) {
      box(c, x, y, w, 1.15, .5, color);
    }

    void notebook(double x, double y, {double width = 24}) {
      _propBox(c, x, y, width, 7, 1, paper);
      line(c, x + width * .5, y, x + width * .5, y + 6, sage, .65);
      rule(x + 3, y + 2, width * .32, clay);
      rule(x + width * .58, y + 4, width * .29, sage);
    }

    void phone(Offset contact, {required String mode}) {
      final x = contact.dx - 1.1, y = contact.dy - 10;
      _propBox(c, x, y, 7.8, 13.4, 1.65, ink);
      box(c, x + .8, y + 1, 6.2, 10.6, 1, paper);
      if (mode == 'stream') {
        dot(c, x + 2, y + 3, .7, clay);
      } else if (mode == 'trip') {
        line(c, x + 2, y + 6, x + 5, y + 3, clay, .65);
        dot(c, x + 5.1, y + 2.8, .7, sage);
      } else {
        rule(x + 2, y + 3, 3.5, sage);
      }
      rule(x + 2, y + 7.5, 2.6 + pulse, sage);
      rule(x + 2, y + 9.5, 3.6, clay);
    }

    void laptop(double x, double y, {String mode = 'notes', double drift = 0}) {
      final gaming = mode == 'game' || mode == 'replay';
      final width = gaming ? 30.0 : 26.0;
      _propBox(c, x, y - 15, width, 14, 1.6, ink);
      box(c, x + 1.5, y - 13.5, width - 3, 11, .8, paper);
      box(c, x - 2, y - 1.6, width + 4, 2.6, .75, const Color(0xff554f49));
      if (gaming) {
        // Desk contacts, keyboard and mouse are intentionally visible.
        box(c, x + 1, y - .7, width - 2, 1.5, .35, const Color(0xff85969e));
        for (var i = 0; i < 6; i++) {
          box(c, x + 3 + i * 4.0, y - .5, 2.6, .65, .2, ink);
        }
        oval(c, x + width + 5, y, 3.2, 1.9, ink);
        line(c, x + 4, y - 5, x + 22, y - 11, sage, .6);
        dot(c, x + 5 + 11 * ((p + drift) % 1), y - 7, 1.4, clay);
        dot(c, x + 18, y - 9, 1, sage);
        if (mode == 'replay') rule(x + 3, y - 4, 4 + p * 16, gold);
      } else if (mode == 'graph') {
        line(c, x + 5, y - 9, x + 11, y - 7, sage, .7);
        line(c, x + 11, y - 7, x + 19, y - 10, sage, .7);
        dot(c, x + 5, y - 9, 1.3, clay);
        dot(c, x + 11, y - 7, 1.3, sage);
        dot(c, x + 19, y - 10, 1.4, gold);
      } else {
        for (var i = 0; i < 3; i++) {
          rule(x + 4, y - 11.5 + 3 * i, i == 1 ? 12 + 5 * pulse : 14,
              i == 1 ? clay : sage);
        }
      }
    }

    void cup(Offset hand, Color color) {
      final x = hand.dx - 1.5, y = hand.dy - 7.5;
      box(c, x, y, 6.7, 9, 1.25, color);
      box(c, x - .5, y, 7.5, 1.2, .5, paper);
      line(c, x + 4, y - 3, x + 3.5, y, ink, .65);
    }

    switch (id) {
      case 'late_study_stream_first':
        lamp(135, 130);
        chair(72, 151);
        actor(72, hand: CampusHandPose.hold);
        table(77, 68);
        notebook(89, 126);
        line(c, 120, 111, 120, 131, ink, 1);
        line(c, 116, 131, 124, 131, ink, 1);
        phone(const Offset(118, 116), mode: 'stream');
        break;
      case 'podcast_comment_dm':
        lamp(99, 133);
        table(91, 23, y: 134);
        chair(69, 151);
        phone(actor(69, hand: CampusHandPose.chest), mode: 'message');
        break;
      case 'top_student_notes_share':
        chair(62, 151);
        chair(142, 151);
        actor(62, hand: CampusHandPose.hold);
        actor(142, partner: true, hand: CampusHandPose.hold);
        table(69, 67);
        notebook(76 + 8 * pulse, 126);
        notebook(109, 126, width: 19);
        break;
      case 'copy_mentor_schedule':
        final hand = actor(84, sitting: false, hand: CampusHandPose.desk);
        actor(132,
            partner: true, sitting: false, hand: CampusHandPose.hold);
        // An upright, pocket-size notebook held by its bottom corner.
        box(c, hand.dx - 2, hand.dy - 10, 7, 11, 1, const Color(0xff6f8a80));
        rule(hand.dx, hand.dy - 7, 3, paper);
        break;
      case 'library_opposite_seat':
        chair(74, 151);
        chair(164, 151);
        actor(74, hand: CampusHandPose.hold);
        actor(164, partner: true, hand: CampusHandPose.hold);
        table(80, 78);
        notebook(84, 126);
        notebook(131, 126, width: 19);
        // The note stays on the tabletop while the hand nudges it.
        box(c, 108 + 8 * Curves.easeInOut.transform(pulse), 129, 7, 3, .5,
            gold);
        break;
      case 'extra_iced_coffee':
        final x = 74 + pulse * 2;
        final first =
            actor(x, sitting: false, hand: CampusHandPose.hold);
        final second = actor(104,
            partner: true, sitting: false, hand: CampusHandPose.hold);
        // At the reach peak the two palms meet. Keep the cup on a palm
        // throughout the pass instead of tweening it in open space.
        cup(hasScenePartner && pulse >= .94 ? second : first, gold);
        final carry = Offset(x, 151) +
            campusSpriteAmbientOffset(
                phase: sceneAmbientPhase, companion: false, actorPoint: null);
        cup(carry + const Offset(-6.3, -13.8), sage);
        if (hasScenePartner) {
          final books = const Offset(104, 151) +
              campusSpriteAmbientOffset(
                  phase: sceneAmbientPhase, companion: true, actorPoint: null);
          for (var i = 0; i < 3; i++) {
            box(c, books.dx + 2, books.dy - 15 - i * 2.6, 9, 2.3, .5,
                i.isEven ? clay : sage);
          }
        }
        break;
      case 'local_model_breakthrough':
      case 'semester_notes_rag':
        lamp(127, 132);
        chair(73, 151);
        actor(73, hand: CampusHandPose.hold);
        table(80, 56);
        laptop(88, 132, mode: id == 'semester_notes_rag' ? 'graph' : 'notes');
        notebook(112, 127, width: 18);
        break;
      case 'friday_suzhou_impulse':
        lamp(110, 130);
        table(103, 25);
        chair(75, 151);
        phone(actor(75, hand: CampusHandPose.chest), mode: 'trip');
        break;
    }
  }

}

extension _CampusOnlineMeetingScene on _EventPainter {
  void _meetingText(
      Canvas c, String text, Offset position, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(c, position);
    painter.dispose();
  }
}

extension _CampusTutoringArrivalScene on _EventPainter {
  void _drawKunshanParentTutoring(Canvas c) {

    // One pass: approach, parent opens the door, greeting, then the student
    // peeks out. The hosted scene holds its final arrangement afterwards.
    final p = openingMotionProgress(milliseconds: 2300);
    double beat(double from, double to) =>
        ((p - from) / (to - from)).clamp(0.0, 1.0);
    final approach = Curves.easeOut.transform(beat(0, .3));
    final open = Curves.easeInOut.transform(beat(.27, .48));
    final greet = beat(.50, .77);
    final peek = Curves.easeOut.transform(beat(.70, .90));

    const wood = Color(0xffad795c);
    const trims = Color(0xff86654d);
    const interior = Color(0xffffe7b7);
    const door = CampusSceneDoor(
      opening: Rect.fromLTRB(175, 47, 233, 133),
      hingeRight: false, swing: 46, skew: 8,
      panel: wood, edge: trims, handle: Color(0xffe8c491),
      panelDetail: Color(0x557e5941),
    );
    // The landing faces a warm apartment entry and its front room.
    box(c, 0, 34, 300, 102, 0, const Color(0xffd3c4ae));
    box(c, 0, 134, 300, 28, 0, const Color(0xffa8998a));
    box(c, 0, 131, 300, 4, 0, const Color(0xff978674));
    box(c, 0, 34, 52, 97, 0, const Color(0xffb4aea2));
    line(c, 52, 34, 52, 131, const Color(0xff948b80), 1.1);
    for (final x in [18.0, 83.0, 147.0, 219.0, 271.0]) {
      line(c, x, 135, x + 8, 162, const Color(0x62928274), .75);
    }
    box(c, 34, 53, 40, 45, 1, const Color(0xff837d74));
    box(c, 37, 56, 34, 39, 1, const Color(0xffaeb8b5));
    line(c, 54, 56, 54, 95, const Color(0xff8b9189), 1);
    line(c, 37, 78, 71, 78, const Color(0xff8b9189), 1);
    box(c, 88, 95, 45, 4, 1, trims);
    box(c, 92, 98, 3, 21, 1, trims);
    box(c, 127, 98, 3, 21, 1, trims);
    box(c, 101, 87, 9, 8, 2, const Color(0xffb07c67));
    oval(c, 105, 86, 10, 7, const Color(0xff86947a));
    oval(c, 110, 82, 7, 5, const Color(0xff86947a));

    // A household number plate, entry mat, shoe cabinet and warm lamp.
    box(c, 147, 43, 18, 9, 2, const Color(0xff766a59));
    _meetingText(c, '302', const Offset(149, 43), 7, const Color(0xfff5e3bb));
    box(c, 171, 43, 66, 94, 3, trims);
    box(c, 175, 47, 58, 86, .5, interior);
    box(c, 181, 107, 50, 24, 1, const Color(0xffe3b988));
    box(c, 189, 62, 21, 23, 1, const Color(0xffc89a72));
    box(c, 191, 64, 17, 19, 1, const Color(0xffbec3a2));
    line(c, 199.5, 64, 199.5, 83, const Color(0xffe0cf9f), .8);
    line(c, 191, 73.5, 208, 73.5, const Color(0xffe0cf9f), .8);
    _storyWorktop(c, 180, 105, 28, const Color(0xffbe9270));
    box(c, 188, 103, 10, 2, .5, const Color(0xff777f72));
    box(c, 211, 96, 20, 22, 2, const Color(0xffb98563));
    line(c, 213, 102, 229, 102, const Color(0xffecd5b5), .8);
    line(c, 213, 109, 229, 109, const Color(0xffecd5b5), .8);
    line(c, 221, 47, 221, 61, trims, .8);
    oval(c, 221, 66, 20, 15, const Color(0x44fff7d9));
    box(c, 217, 62, 8, 3, 1.4, const Color(0xfff7f0d1));
    box(c, 163, 137, 76, 7, 3, const Color(0xff9c8879));
    box(c, 172, 138, 55, 1.3, .5, const Color(0xffbaab97));
    box(c, 146, 78, 10, 15, 2, const Color(0xffb79e84));
    dot(c, 151, 86, 1.7, const Color(0xffeee2cf));

    c.save();
    c.clipRect(door.opening);
    if (peek > 0) {
      runner(c, Offset(236 - 12 * peek, 132), false, false, 0, false, character,
          scale: .74,
          crowdStyle: campusPersonStyle(null, 'crowd:$_crowdSeed:1'),
          expression: CampusSpriteExpression.surprise,
          headTilt: -.10,
          paintGroundShadow: false);
    }
    if (open > .14 && hasScenePartner) {
      final wave = greet > 0 && greet < 1 ? math.sin(math.pi * greet) : 0.0;
      runner(c, const Offset(204, 134), true, false, 0, false,
          _partner,
          scale: 1.11,
          expression: CampusSpriteExpression.smile,
          frontHand: CampusHandPose.raise,
          handMotion: wave,
          paintGroundShadow: false,
          showSceneCue: false);
    }
    c.restore();

    door.paintLeaf(c, open);

    final moving = approach > 0 && approach < 1;
    final step = moving ? campusActorTravelStride(63 * approach, 1) * .70 : 0.0;
    final wave = greet > 0 && greet < 1 ? math.sin(math.pi * greet) : 0.0;
    final hero = Offset(72 + 63 * approach, 145);
    runner(c, hero, false, true, step, false, character,
        expression: greet > 0
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        frontHand: wave > 0 ? CampusHandPose.hold : null);
  }
}
