part of 'campus_event_scene.dart';

extension _CampusOnlineMeetingScene on _EventPainter {
  bool drawOnlineMeetingScene(Canvas c, double t) {
    if (id != 'senior_group_meeting_invite') return false;

    const charcoal = Color(0xff292e3b);
    const slate = Color(0xff3e475b);
    const paper = Color(0xfffdfbf5);
    const silver = Color(0xffd6dcea);
    const sage = Color(0xff8aa899);
    const blue = Color(0xff8da6d5);

    // A screen-share view, not a second shot of the room. The centered slide
    // dominates the composition; camera-off attendees occupy a narrow strip.
    box(c, 0, 34, 300, 128, 0, const Color(0xff5b6071));
    box(c, 18, 38, 264, 120, 9, const Color(0xff414653));
    box(c, 21, 40, 258, 115, 7, charcoal);
    for (final (i, color) in [
      const Color(0xffc97b63),
      const Color(0xffe3c578),
      sage,
    ].indexed) {
      dot(c, 29 + i * 6.0, 46, 1.45, color);
    }

    box(c, 31, 52, 171, 87, 3, slate);
    box(c, 43, 54, 147, 83, 1.3, paper);
    box(c, 43, 54, 147, 4, 1, sage);
    _meetingText(c, 'Research update', const Offset(52, 62), 13, charcoal);
    box(c, 52, 80, 51, 2.5, 1.25, const Color(0xff789086));
    box(c, 52, 85, 37, 2, 1, const Color(0xffbac5ba));
    for (var i = 0; i < 3; i++) {
      dot(c, 54, 97 + i * 9.0, 1.65, const Color(0xffbf806d));
      box(c, 59, 96 + i * 9.0, 30 + (i % 2) * 8.0, 2, 1,
          const Color(0xffb3bcb3));
    }

    const frame = Color(0xffeaece6);
    const axis = Color(0xffb9c3bd);
    box(c, 111, 79, 70, 48, 4, frame);
    line(c, 119, 117, 173, 117, axis, 1);
    line(c, 119, 87, 119, 117, axis, 1);
    for (final (index, height) in [10.0, 18.0, 15.0, 25.0].indexed) {
      box(c, 124 + index * 12.0, 117 - height, 7, height, 1.2,
          index.isEven ? sage : blue);
    }
    // The presenter's pointer moves over the slide without displacing the
    // participant tiles or requiring a camera-on human figure.
    final phase = sceneAmbientPhase;
    if (phase != null) {
      final x = 145 + math.sin(phase * 2 * math.pi) * 12;
      final y = 102 + math.sin(phase * 4 * math.pi) * 2;
      dot(c, x, y, 3.0, const Color(0x28c97b63));
      dot(c, x, y, 1.25, const Color(0xffc97b63));
    }

    _meetingTile(c, 52, 'M', 'Mei', const Color(0xff547267), speaking: true);
    _meetingTile(c, 81, 'L', 'Dr. Lin', const Color(0xff6b6182));
    _meetingTile(c, 110, 'A', 'Alex', const Color(0xff536b90));

    // Compact, recognizable meeting controls beneath the presentation.
    for (final x in [108.0, 128.0, 148.0, 168.0]) {
      dot(c, x, 147, 5, slate);
    }
    box(c, 106.7, 143.9, 2.6, 4.5, 1.3, silver);
    line(c, 108, 148.4, 108, 150.5, silver, .7);
    line(c, 104.2, 143.7, 111.4, 150, const Color(0xffe2a291), .8);
    box(c, 125, 145, 4.6, 3.6, .75, silver);
    fill(
        c,
        Path()
          ..moveTo(129, 146)
          ..lineTo(131, 145)
          ..lineTo(131, 149)
          ..lineTo(129, 148)
          ..close(),
        silver);
    line(c, 124.5, 143.8, 131.5, 150, const Color(0xffe2a291), .8);
    box(c, 144.7, 144.5, 6.6, 4.8, .9, sage);
    line(c, 148, 146, 148, 149.5, charcoal, .8);
    line(c, 146.4, 147.3, 148, 146, charcoal, .8);
    line(c, 148, 146, 149.6, 147.3, charcoal, .8);
    box(c, 165.2, 144.7, 5.6, 4.2, 1.2, silver);
    return true;
  }

  void _meetingTile(Canvas c, double y, String initial, String name, Color icon,
      {bool speaking = false}) {
    const tileBack = Color(0xff424c60);
    if (speaking) {
      box(c, 207, y - 1, 61, 27, 3, const Color(0xff9eb9a1));
      box(c, 208, y, 59, 25, 2, tileBack);
    } else {
      box(c, 207, y, 61, 25, 3, tileBack);
    }
    dot(c, 219, y + 12.5, 8, icon);
    _meetingText(c, initial, Offset(216, y + 6.8), 9, Colors.white);
    _meetingText(c, name, Offset(231, y + 6.5), 9.5, const Color(0xfff5f4f3));
    if (!speaking) {
      line(c, 258, y + 19, 264, y + 19, const Color(0xffd0adab), .7);
    }
  }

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
  bool drawTutoringArrivalScene(Canvas c, double t) {
    if (id != 'kunshan_parent_tutoring') return false;

    // One pass: approach, parent opens the door, greeting, then the student
    // peeks out. The hosted scene holds its final arrangement afterwards.
    final ambient = sceneAmbientPhase;
    final p = (ambient != null
            ? timelineMilliseconds / 2300
            : timelineMilliseconds > 0
                ? t * 1.55
                : 1.0)
        .clamp(0.0, 1.0);
    double beat(double from, double to) =>
        ((p - from) / (to - from)).clamp(0.0, 1.0);
    final approach = Curves.easeOut.transform(beat(0, .3));
    final open = Curves.easeInOut.transform(beat(.27, .48));
    final greet = beat(.50, .77);
    final peek = Curves.easeOut.transform(beat(.70, .90));

    // The building hallway and residential entry, rather than a classroom.
    const wall = Color(0xffeee2cf);
    const wood = Color(0xffad795c);
    const trims = Color(0xff86654d);
    const interior = Color(0xffffe7b7);
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 122, 300, 40, 0, const Color(0xffc0afa0));
    box(c, 0, 119, 300, 5, 0, const Color(0xffbda58f));
    for (final (i, x) in [12.0, 74.0, 138.0, 217.0, 281.0].indexed) {
      line(c, x, 124, x + (i - 2) * 11, 162, const Color(0x448d7a72), .9);
    }
    // A household number plate, entry mat, shoe cabinet and warm lamp.
    box(c, 147, 43, 18, 9, 2, const Color(0xff766a59));
    _meetingText(c, '302', const Offset(149, 43), 7, const Color(0xfff5e3bb));
    box(c, 171, 43, 66, 94, 3, trims);
    box(c, 175, 47, 58, 86, .5, interior);
    box(c, 181, 107, 50, 24, 1, const Color(0xffe3b988));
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
    c.clipRect(const Rect.fromLTWH(175, 47, 58, 86));
    if (peek > 0) {
      runner(c, Offset(236 - 12 * peek, 132), false, false, 0, false, character,
          scale: .74,
          crowdStyle: campusPersonStyle(null, 'crowd:$_crowdSeed:1'),
          expression: CampusSpriteExpression.surprise,
          headTilt: -.10,
          paintGroundShadow: false);
    }
    if (open > .14) {
      final wave = greet > 0 && greet < 1 ? math.sin(math.pi * greet) : 0.0;
      runner(c, const Offset(204, 134), false, false, 0, false, character,
          scale: 1.11,
          crowdStyle: campusPersonStyle(null, 'professor:door-host'),
          expression: CampusSpriteExpression.smile,
          frontHand: Offset(9, -22 - wave * 5),
          paintGroundShadow: false);
    }
    c.restore();

    // Door swings inward in perspective: fixed hinge, moving latch side.
    final doorX = 230 - 43 * open;
    final door = Path()
      ..moveTo(175, 48)
      ..lineTo(doorX, 49 + 7 * open)
      ..lineTo(doorX, 131 - 9 * open)
      ..lineTo(175, 133)
      ..close();
    fill(c, door, wood);
    outline(c, door, trims, 1.15);
    if (doorX > 190) {
      line(c, 181, 62, doorX - 5, 63 + 6 * open, const Color(0x55f3cbac), 1);
    }
    dot(c, doorX - 3, 92, 1.5, const Color(0xffe8c491));

    final moving = approach > 0 && approach < 1;
    final step = moving ? math.sin(approach * 5 * math.pi) * .70 : 0.0;
    final wave = greet > 0 && greet < 1 ? math.sin(math.pi * greet) : 0.0;
    final hero = Offset(72 + 63 * approach, 145);
    runner(c, hero, false, true, step, false, character,
        expression: greet > 0
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        frontHand: wave > 0 ? Offset(10 + wave, -20 - wave * 8) : null);
    return true;
  }
}
