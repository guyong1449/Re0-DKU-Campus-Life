part of 'campus_event_scene.dart';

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
      runner(c, const Offset(204, 134), true, false, 0, false,
          companion ?? character,
          scale: 1.11,
          expression: CampusSpriteExpression.smile,
          frontHand: CampusHandPose.raise,
          handMotion: wave,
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
    final step = moving ? campusActorTravelStride(63 * approach, 1) * .70 : 0.0;
    final wave = greet > 0 && greet < 1 ? math.sin(math.pi * greet) : 0.0;
    final hero = Offset(72 + 63 * approach, 145);
    runner(c, hero, false, true, step, false, character,
        expression: greet > 0
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        frontHand: wave > 0 ? CampusHandPose.hold : null);
    return true;
  }
}
