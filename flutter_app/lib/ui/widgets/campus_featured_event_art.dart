part of 'campus_event_scene.dart';

extension _FeaturedEventArt on _EventPainter {
  void _foldingFan(
      Canvas c, Offset at, double radius, double tilt, Color paper) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(tilt);
    final edge = Rect.fromCircle(center: Offset.zero, radius: radius);
    final fan = Path()
      ..moveTo(0, 0)
      ..arcTo(edge, -2.66, 2.18, false)
      ..close();
    fill(c, fan, paper);
    const rib = Color(0xff9d705f);
    for (var i = 0; i < 9; i++) {
      final a = -2.66 + 2.18 * i / 8;
      line(c, 0, 0, radius * math.cos(a), radius * math.sin(a),
          rib.withValues(alpha: .66), .62);
    }
    dot(c, 0, 0, 1.4, rib);
    c.restore();
  }

  void _featuredLabel(
      Canvas c, String text, Offset at, double size, Color color) {
    final label = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'CampusTitle',
            fontSize: size,
            color: color,
          )),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(c, at - Offset(label.width / 2, label.height / 2));
    label.dispose();
  }

  void _practiceSleeve(Canvas c, Offset at, double swing,
      {required bool right}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(right ? 1 : -1, 1);
    final cloth = Path()
      ..moveTo(-5, 0)
      ..quadraticBezierTo(2, 2, 3 + swing, 10)
      ..quadraticBezierTo(4 + swing, 14, 11 + swing, 14 - swing)
      ..lineTo(8 + swing, 20 - swing)
      ..quadraticBezierTo(-1, 18, -6, 11)
      ..close();
    fill(c, cloth, const Color(0xfff0dfc8));
    outline(
        c,
        Path()
          ..moveTo(-3, 5)
          ..quadraticBezierTo(1, 16, 7 + swing, 16 - swing),
        const Color(0xffc5a898),
        .8);
    c.restore();
  }

  void _kunquRehearsal(Canvas c, double phase) {
    const lacquer = Color(0xff99564f);
    const timber = Color(0xff68484a);
    const warmTrim = Color(0xffce9b70);
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 128), const [
      Color(0xff584344),
      Color(0xffa77f6f),
      Color(0xffbe9278),
    ]);
    box(c, 43, 50, 214, 72, 2, timber);
    box(c, 50, 56, 200, 63, 1, const Color(0xffd1b496));
    for (var i = 0; i < 15; i++) {
      final x = 54.0 + i * 13.7;
      line(c, x, 57, x, 117, const Color(0xffa78572), .8);
    }
    for (final y in [62.0, 70.0, 104.0, 113.0]) {
      line(c, 52, y, 248, y, const Color(0xffa78572), 1);
    }
    oval(c, 150, 89, 108, 57, const Color(0xffba936e));
    oval(c, 150, 89, 102, 52, const Color(0xffe0c7a4));
    for (final (x, y, w, h) in const [
      (113.0, 98.0, 37.0, 18.0),
      (142.0, 102.0, 42.0, 13.0),
      (181.0, 98.0, 36.0, 19.0),
    ]) {
      oval(c, x, y, w, h, const Color(0xffa9a386));
    }
    box(c, 0, 121, 300, 41, 0, const Color(0xffb78065));
    for (final y in [124.0, 135.0, 146.0, 156.0]) {
      line(c, 19, y, 281, y, const Color(0xff996955), .8);
    }
    for (final x in [19.0, 268.0]) {
      box(c, x - 3, 116, 19, 20, 2, timber);
      box(c, x, 37, 13, 90, 2, lacquer);
      line(c, x + 2, 39, x + 2, 123, const Color(0xffc2826f), 1);
      box(c, x - 3, 126, 19, 6, 1.2, warmTrim);
    }
    for (final right in [false, true]) {
      c.save();
      c.translate(right ? 270 : 30, 34);
      c.scale(right ? -1 : 1, 1);
      fill(
          c,
          Path()
            ..moveTo(0, 6)
            ..lineTo(47, 6)
            ..quadraticBezierTo(42, 40, 11, 62)
            ..lineTo(18, 83)
            ..lineTo(0, 86)
            ..close(),
          const Color(0xff864951));
      outline(
          c,
          Path()
            ..moveTo(36, 7)
            ..quadraticBezierTo(30, 44, 10, 63),
          const Color(0xffa96363),
          1.6);
      line(c, 3, 61, 13, 62, warmTrim, 2);
      line(c, 10, 63, 13, 72, warmTrim, 1.1);
      c.restore();
    }
    box(c, 12, 35, 276, 10, 1, timber);
    line(c, 20, 44, 280, 44, warmTrim, 1.5);
    box(c, 122, 38, 56, 17, 1.4, const Color(0xff564749));
    box(c, 124, 40, 52, 13, 1, const Color(0xff986f58));
    _featuredLabel(c, '昆曲', const Offset(150, 46), 8, const Color(0xfff9ddb0));

    _storyWorktop(c, 220, 118, 34, const Color(0xff965b4b));
    line(c, 222, 115, 257, 112, const Color(0xffdbac70), 3.1);
    for (var i = 0; i < 7; i++) {
      dot(c, 227 + i * 3.5, 114.7 - i * .30, .65, timber);
    }
    final lead = math.sin(phase * 4 * math.pi);
    final follow = math.sin((phase - .14) * 4 * math.pi);
    final guide = Offset(180 + 8 * lead, 148);
    final player = Offset(108 + 8 * follow, 150);
    runner(c, player, false, true, follow * .37, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .91,
        bagOverride: _SpriteBag.none,
        expression: follow > .34
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.chest);
    runner(c, guide, true, false, lead * .37, false, companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .94,
        bagOverride: _SpriteBag.none,
        expression: lead > .08
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.smile,
        frontHand: CampusHandPose.raise,
        rearHand: CampusHandPose.hold);
    _practiceSleeve(
        c, player + Offset(9 + 3 * follow, -22 - 7 * follow), 4 * follow,
        right: true);
    if (hasScenePartner) {
      final hand = guide + Offset(-14 - 3 * lead, -27 - 8 * lead);
      _practiceSleeve(c, hand, 6 * lead, right: false);
      _foldingFan(c, hand, 13, -.35 + .42 * lead, const Color(0xffc97366));
    }
    box(c, 0, 156, 300, 6, 0, timber);
    line(c, 0, 156, 300, 156, warmTrim, 1.5);
  }

  void _operaHeadpiece(Canvas c, double x, double y, double s) {
    c.save();
    c.translate(x, y);
    c.scale(s);
    oval(c, 0, 2, 21, 14, const Color(0xff544959));
    for (var i = 0; i < 5; i++) {
      final dx = -8 + i * 4.0;
      final dy = -5 + dx.abs() * .23;
      dot(c, dx, dy, 2.7, const Color(0xffc87e69));
      dot(c, dx, dy - .6, .9, const Color(0xfff2d39b));
    }
    for (final dx in [-8.0, 8.0]) {
      line(c, dx, 4, dx, 10, const Color(0xffe8c799), 1);
    }
    c.restore();
  }

  void _kunquExhibit(Canvas c, double phase) {
    const frame = Color(0xff6d5158);
    const brass = Color(0xffd3ac82);
    _storyFloor(c, const Color(0xff9c8388), const Color(0xffb69c8d),
        horizon: 127);
    box(c, 15, 42, 96, 98, 2, frame);
    _ifGradient(c, const Rect.fromLTWH(19, 46, 88, 83), const [
      Color(0xffe3bb91),
      Color(0xffa68777),
      Color(0xffd1ac82),
    ]);
    final robe = _storyPolygon(const [
      Offset(56, 62),
      Offset(69, 62),
      Offset(82, 71),
      Offset(96, 84),
      Offset(85, 94),
      Offset(75, 85),
      Offset(80, 120),
      Offset(44, 120),
      Offset(48, 85),
      Offset(35, 93),
      Offset(27, 83),
      Offset(45, 69),
    ]);
    fill(c, robe, const Color(0xff668487));
    outline(
        c,
        Path()
          ..moveTo(55, 64)
          ..lineTo(66, 80)
          ..lineTo(54, 114),
        const Color(0xffdeba8a),
        1.8);
    for (final right in [false, true]) {
      final x = right ? 91.0 : 32.0;
      fill(
          c,
          _storyPolygon([
            Offset(x - 4, 81),
            Offset(x + 4, 84),
            Offset(x + 7, 103),
            Offset(x - 2, 99),
          ]),
          const Color(0xfff3dfc6));
    }
    for (var i = 0; i < 13; i++) {
      final x = 53 + (i * 13 % 20).toDouble();
      final y = 83 + (i * 9 % 33).toDouble();
      dot(c, x, y, 1.5,
          i.isEven ? const Color(0xffe2b487) : const Color(0xffc78382));
    }
    outline(c, Path()..addRect(const Rect.fromLTWH(19, 46, 88, 83)), brass, 1);
    line(c, 26, 51, 24, 113, const Color(0x66fff2ce), .9);
    box(c, 127, 88, 67, 45, 1.8, frame);
    box(c, 130, 90, 61, 30, 1, const Color(0xffc3ac98));
    _foldingFan(c, const Offset(146, 115), 14, -.13, const Color(0xfff1d1a3));
    box(c, 165, 95, 20, 23, .8, const Color(0xffe9c9a2));
    outline(c, Path()..addRect(const Rect.fromLTWH(167, 97, 16, 19)),
        const Color(0xffb67963), .6);
    for (var i = 0; i < 4; i++) {
      line(c, 170 + i * 3, 103, 170 + i * 3, 112, frame, .5);
    }
    box(c, 83, 116, 19, 6, 1, frame);
    _operaHeadpiece(c, 92, 108, .65);
    box(c, 199, 56, 87, 46, 2, frame);
    box(c, 202, 59, 81, 40, 1, const Color(0xffd4b39b));
    box(c, 208, 64, 20, 29, .7, const Color(0xff876a72));
    oval(c, 218, 88, 14, 7, const Color(0xff688489));
    oval(c, 218, 80, 9, 11, const Color(0xffe0bbaa));
    _operaHeadpiece(c, 218, 76, .63);
    for (final (x, color) in const [
      (244.0, Color(0xffb76d60)),
      (266.0, Color(0xffebd8bd)),
    ]) {
      oval(c, x, 79, 14, 19, color);
      outline(
          c,
          Path()
            ..moveTo(x - 5, 76)
            ..lineTo(x, 79)
            ..lineTo(x + 5, 76)
            ..moveTo(x - 4, 83)
            ..quadraticBezierTo(x, 86, x + 4, 83),
          const Color(0xff544755),
          1.35);
    }
    final point = math.sin(phase * math.pi);
    runner(c, const Offset(149, 153), false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .82,
        expression: CampusSpriteExpression.calm,
        headTilt: -.13 * point,
        frontHand: CampusHandPose.desk);
    runner(c, const Offset(190, 151), true, phase < .40 ? false : true, 0,
        false, companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .84,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
  }

  void _bistroPlate(Canvas c, Offset at, double size, Color food,
      {int pieces = 5}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    oval(c, 0, 1, 32, 13, const Color(0xff997e69));
    oval(c, 0, 0, 31, 12, const Color(0xffefe6d3));
    oval(c, 0, 0, 24, 8.5, const Color(0xffcfb89f));
    for (var i = 0; i < pieces; i++) {
      final angle = i * 2 * math.pi / pieces;
      oval(c, 7 * math.cos(angle), 2.7 * math.sin(angle), 7, 4.5, food);
    }
    c.restore();
  }

  void _bistroReview(Canvas c, double phase) {
    const table = Color(0xff986952);
    final look = Curves.easeInOut
            .transform(((phase - .32) / .22).clamp(0.0, 1.0)) *
        (1 - Curves.easeInOut.transform(((phase - .87) / .13).clamp(0.0, 1.0)));
    final hand = Offset(111 - 10 * look, 110 - 4 * look);
    if (look < .92) {
      fill(
          c,
          _storyPolygon([
            hand + const Offset(4, -3),
            const Offset(130, 127),
            const Offset(207, 135),
          ]),
          const Color(0xfff7d899).withValues(alpha: .28 * (1 - look)));
    }
    box(c, 93, 125, 127, 10, 2, table);
    line(c, 102, 132, 99, 153, table, 3.1);
    line(c, 211, 132, 214, 153, table, 3.1);
    oval(c, 158, 124, 132, 23, const Color(0xffc39975));
    _bistroPlate(c, const Offset(132, 122), 1.05, const Color(0xff75916e));
    _bistroPlate(c, const Offset(180, 128), 1.15, const Color(0xffe0ac72),
        pieces: 4);
    _bistroPlate(c, const Offset(183, 117), .75, const Color(0xffe6c49a),
        pieces: 3);
    oval(c, 151, 128, 22, 8, const Color(0xfff0e7ce));
    fill(
        c,
        Path()
          ..moveTo(141, 127)
          ..quadraticBezierTo(150, 121, 160, 126)
          ..lineTo(164, 124)
          ..lineTo(164, 130)
          ..lineTo(160, 128)
          ..quadraticBezierTo(150, 133, 141, 127),
        const Color(0xffb9795e));
    dot(c, 145, 126.6, .52, const Color(0xff5f565e));
    runner(c, const Offset(83, 150), false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .92,
        bagOverride: _SpriteBag.none,
        expression: look > .65
            ? CampusSpriteExpression.stern
            : CampusSpriteExpression.calm,
        headTilt: .10 + look * .14,
        frontHand: CampusHandPose.hold);
    c.save();
    c.translate(hand.dx, hand.dy);
    c.rotate(.44 * (1 - look));
    box(c, -3.4, -8, 9.8, 16, 1.5, const Color(0xff4c3f48));
    if (look > .52) {
      box(c, -2.3, -6.4, 7.5, 11.6, .7, const Color(0xfff0dbc7));
      box(c, -1.4, -4.7, 5.5, 2.6, .45, const Color(0xffbf917d));
      line(c, -.9, .3, 3.8, .3, const Color(0xff7f8e7e), .65);
      line(c, .2, 2.2, 4.1, 2.2, const Color(0xff7f8e7e), .65);
      dot(c, 7, -9, 1.5, const Color(0xffe8a26f));
    } else {
      dot(c, 3.8, -5.2, 1.1, const Color(0xffffe7ac));
    }
    c.restore();
  }

  void _gelImaging(Canvas c, double phase) {
    const caseInk = Color(0xff424759);
    const metal = Color(0xff8e9ca3);
    const tray = Color(0xff7d9da8);
    _storyWorktop(c, 83, 126, 135, const Color(0xffb6b5ab));
    box(c, 109, 76, 82, 51, 3, caseInk);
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
        scale: .9,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.sad,
        headTilt: .13,
        frontHand: CampusHandPose.hold, handMotion: point.clamp(0.0, 1.0));
    runner(c, const Offset(185, 150), true, false, 0, false,
        companion ?? character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
  }

  void _cultureFair(Canvas c, double phase) {
    const wood = Color(0xffa07563);
    const textile = Color(0xffab6975);
    const colors = [
      Color(0xffbb7372),
      Color(0xffd6ae65),
      Color(0xff7a9d8c),
      Color(0xff777c9f),
      Color(0xffca9375),
    ];
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 101), const [
      Color(0xff86acce),
      Color(0xffdce9e9),
    ]);
    box(c, 48, 43, 203, 62, 0, const Color(0xffdaceb8));
    for (var i = 0; i < 12; i++) {
      box(c, 55 + i * 16, 52, 12, 50, .6, const Color(0xff5d7287));
      box(c, 55 + i * 16, 52, 12, 21, .6, const Color(0xff4a6076));
      line(c, 55 + i * 16, 73, 67 + i * 16, 73, const Color(0xffdfdbcb), 1.2);
    }
    _ifGradient(c, const Rect.fromLTWH(0, 109, 300, 53), const [
      Color(0xffb6c9a2),
      Color(0xff99b583),
    ]);
    for (final (x, width) in [(48.0, 77.0), (168.0, 111.0), (250.0, 74.0)]) {
      oval(c, x, x == 168 ? 148 : 130, width, 4.5, const Color(0x30667e56));
    }
    for (final (left, baseline) in [(6.0, 135.0), (18.0, 150.0)]) {
      for (var i = 0; left + i * 18 < 293; i++) {
        final x = left + i * 18 + (i % 3) * 1.5;
        final y = baseline - (i % 4) * 1.6;
        final bend = math.sin(phase * 2 * math.pi - i * .62) * .85;
        final height = 2.0 + i % 3 * .5;
        line(c, x, y, x - 1.5 + bend, y - height, const Color(0xff778f64), .6);
        line(c, x, y, x + 1.8 + bend, y - height * .8, const Color(0xffbed1a8), .65);
      }
    }
    box(c, 0, 155, 300, 7, 0, const Color(0xffd4c3a5));
    line(c, 0, 155, 300, 155, const Color(0xff8da778), .7);
    for (final (x, color) in [(14.0, colors[3]), (216.0, colors[2])]) {
      _propBox(c, x, 86, 69, 43, 1.6, wood);
      box(c, x + 3, 88, 63, 27, 1, const Color(0xffb8a08a));
      fill(
          c,
          _storyPolygon([
            Offset(x - 4, 93),
            Offset(x + 4, 79),
            Offset(x + 65, 79),
            Offset(x + 74, 93),
          ]),
          color);
      box(c, x, 113, 69, 14, 1, color);
      for (var i = 0; i < 3; i++) {
        oval(c, x + 14 + i * 19, 112, 13, 5, const Color(0xffead6ae));
      }
    }
    for (final (index, y) in [42.0, 57.0].indexed) {
      outline(
          c,
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(150, y + 35, 300, y),
          const Color(0xff917973),
          .85);
      for (var i = 0; i < 16; i++) {
        final x = 8.0 + i * 19;
        final sag = y + 70 * (x / 300) * (1 - x / 300);
        final wind = math.sin(phase * 2 * math.pi - i * .43 - index * .9);
        fill(
            c,
            _storyPolygon([
              Offset(x, sag),
              Offset(x + 11, sag + .6),
              Offset(x + 5 + 2.4 * wind, sag + 8.8 + .8 * wind),
            ]),
            colors[(i + 2 * index) % colors.length]);
      }
    }
    final p = sceneAmbientPhase == null ? .46 : phase % 1;
    final cycleSeconds = CampusAmbientLoop.breathing.milliseconds / 1000;
    void glint(Offset anchor, double age, double radius, Color color) {
      final alpha = CampusSceneCueTiming.opacity(age);
      if (alpha == 0) return;
      final drift = age / CampusSceneCueTiming.duration;
      _drawSceneGlint(c, anchor.dx + drift * 2, anchor.dy - drift * 7,
          radius, color.withValues(alpha: color.a * alpha));
    }
    final enter = _cue(p, .02, .24);
    final leave = campusOneWayTravelProgress((p - .57) / .42);
    final give = _cue(p, .19, .39);
    const volunteer = Offset(169, 135);
    final player = Offset(-24 + 171 * enter + 176 * leave, 153 - 8 * enter + 8 * leave);
    Offset? hostGrip;
    late Offset playerGrip;
    runner(c, volunteer, true, false, 0, false,
        companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .88,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.smile,
        frontHand: CampusHandPose.hold, handMotion: give,
        onWorldGrip: (grip) => hostGrip = grip);
    box(c, 119, 122, 97, 25, 1.7, textile);
    _propBox(c, 116, 119, 104, 6, 1.3, wood);
    for (var i = 0; i < 7; i++) {
      line(c, 124 + i * 13, 125, 124 + i * 13, 145,
          colors[(i + 1) % colors.length], 2);
    }
    oval(c, 192, 117, 28, 9.5, const Color(0xffb48b66));
    for (var i = 0; i < 5; i++) {
      line(c, 181 + i * 5, 115, 182 + i * 5, 120, const Color(0xffe5c29b), .75);
    }
    for (final x in [201.0, 210.0]) {
      box(c, x, 108, 5, 11, 1.6, const Color(0xff8b9c96));
      line(c, x + .6, 110, x + 4.4, 110, const Color(0xffd3d9ba), .62);
    }
    final walk = (enter > 0 && enter < 1) || (leave > 0 && leave < 1);
    final reach = _cue(p, .25, .39);
    runner(c, player, false, true,
        walk ? campusActorTravelStride((player.dx + 24) * .58, .89) : 0,
        false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .89,
        expression: CampusSpriteExpression.smile,
        frontHand: hasScenePartner && p > .25
            ? CampusHandPose.hold
            : null,
        handMotion: reach,
        onWorldGrip: (grip) => playerGrip = grip);
    if (hostGrip case final host?) {
      final plate = (p < .39 ? host : playerGrip).translate(0, -1);
      if (p >= .39 || give > 0) {
        c.save();
        if (p < .39) {
          c.clipRect(const Rect.fromLTRB(0, 34, 300, 126));
        }
        _bistroPlate(c, plate, .82, const Color(0xffdfa877), pieces: 4);
        c.restore();
      }
      if (sceneAmbientPhase != null) {
        final age = (p - .36) * cycleSeconds;
        final rimAlpha = CampusSceneCueTiming.opacity(age);
        if (rimAlpha > 0) {
          final rise = age / CampusSceneCueTiming.duration * 5;
          _drawSceneGlint(c, plate.dx + 11, plate.dy - 3 - rise, 2.9,
              const Color(0xffffedbd).withValues(alpha: rimAlpha));
        }
        glint(plate + const Offset(27, -12), age - .13, 2.3, const Color(0xffffe8ab));
        glint(plate + const Offset(34, -18), age - .29, 1.8, const Color(0xddeed2a0));
      }
    }
    if (sceneAmbientPhase != null) {
      glint(const Offset(74, 56), p * cycleSeconds - .85, 2.2, const Color(0xbaf9e8c9));
      glint(const Offset(225, 62), p * cycleSeconds - 1.72, 2.2, const Color(0xbaf9e8c9));
    }
  }

  void _recordingInterrupted(Canvas c, double phase) {
    final noise = math.pow(math.sin(phase * 2 * math.pi), 6).toDouble();
    const ink = Color(0xff4c4b55);
    const signal = Color(0xffbf726b);
    // Noise comes from the corridor, not the wardrobe inside the room.
    for (var i = 0; i < 3; i++) {
      final r = 10 + i * 10 + noise * 5;
      c.drawArc(
          Rect.fromCircle(center: const Offset(305, 97), radius: r),
          2.63,
          1.02,
          false,
          Paint()
            ..color = signal.withValues(alpha: noise * (.81 - i * .15))
            ..strokeWidth = 1.3
            ..style = PaintingStyle.stroke);
    }
    // Place the laptop and short USB mic on the dorm loft's existing desk.
    const screen = Color(0xffe7d9ca);
    box(c, 83, 84, 29, 20, 1.7, ink);
    box(c, 85, 86, 25, 15, .7, screen);
    box(c, 82, 104, 34, 3, .8, const Color(0xff858086));
    final wave = Path()..moveTo(87, 94);
    for (var i = 1; i <= 13; i++) {
      wave.lineTo(87 + i * 1.6,
          94 + math.sin(i * 1.9 + phase * 43) * (1 + noise * 4.4));
    }
    outline(c, wave, Color.lerp(const Color(0xff78948c), signal, noise)!, .8);
    line(c, 70, 106, 78, 106, ink, 1.3);
    line(c, 74, 100, 74, 105, ink, 1.1);
    box(c, 71, 93, 6, 8, 2.4, ink);
    line(c, 72.5, 95.5, 75.5, 95.5, const Color(0xffaca7a5), .65);
    runner(c, const Offset(58, 134), false, true, 0, false, character,
        scale: .79,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: noise > .48
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.talk,
        frontHand: CampusHandPose.raise,
        headTilt: -.10 * noise);
    runner(c, const Offset(123, 137), true, noise > .48, 0, false,
        companion ?? character,
        scale: .81,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: noise > .48
            ? CampusSpriteExpression.stern
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.desk);
  }

  void _takeoutCartons(Canvas c) {
    _storyWorktop(c, 219, 131, 63, const Color(0xff886961));
    for (final (x, y, width) in const [
      (223.0, 122.0, 26.0),
      (247.0, 126.0, 28.0)
    ]) {
      fill(
          c,
          _storyPolygon([
            Offset(x, y),
            Offset(x + 3, y - 4),
            Offset(x + width - 2, y - 4),
            Offset(x + width, y),
            Offset(x + width - 3, y + 7),
            Offset(x + 3, y + 7),
          ]),
          const Color(0xffd5baa0));
      box(c, x, y - 1, width, 3, .8, const Color(0xfff0e2ce));
      box(c, x + 10, y - 3, 6, 4, .45, const Color(0xffbd8275));
    }
  }

  void _delegatePlacard(Canvas c, String name, Offset at, Color paper) {
    _propFill(
        c,
        _storyPolygon([
          at + const Offset(-15, 4),
          at + const Offset(-12, -5),
          at + const Offset(13, -5),
          at + const Offset(15, 4),
        ]),
        paper);
    _featuredLabel(
        c, name, at + const Offset(0, -.7), 5, const Color(0xff4b5262));
  }

  void _fixedMahjong(Canvas c, double p, {bool tabletopRpg = false}) {
    const wood = Color(0xffa08069);
    const green = Color(0xff668e79);
    final shuffle = math.sin(p * 6 * math.pi);
    if (!tabletopRpg) box(c, 26, 56, 248, 13, 3, const Color(0xffd8c2a5));
    // The open seat stays empty while the player decides whether to join.
    _mahjongChair(c, 147, 86);
    _mahjongChair(c, 78, 115);
    _mahjongChair(c, 220, 115);
    if (tabletopRpg) {
      runner(c, const Offset(81, 120), false, true, 0, false, character,
          seated: true, scale: .71, gesture: 3 + shuffle * 2);
    } else {
      _drawCrowdMember(c, const Offset(81, 120), 3,
          right: true, seated: true, scale: .71, gesture: 3 + shuffle * 2);
    }
    _actionNpc(c, const Offset(218, 120),
        seated: true, scale: .71, gesture: 3 - shuffle * 2);
    // Third member of the trio, a distinct room host rather than a clone.
    if (hasScenePartner) {
      runner(c, const Offset(145, 94), false, true, 0, false, character,
          crowdStyle: campusPersonStyle(null, 'crowd:$_crowdSeed:2'),
          seated: true,
          scale: .69,
          paintGroundShadow: false);
    }
    line(c, 111, 123, 111, 142, wood, 4);
    line(c, 187, 123, 187, 142, wood, 4);
    fill(
        c,
        _actionPolygon(const [
          Offset(110, 96),
          Offset(187, 96),
          Offset(203, 124),
          Offset(94, 124),
        ]),
        wood);
    fill(
        c,
        _actionPolygon(const [
          Offset(113, 99),
          Offset(183, 99),
          Offset(196, 121),
          Offset(101, 121),
        ]),
        green);
    if (tabletopRpg) {
      const paper = Color(0xfff4ecd9);
      for (final (x, y) in [(114.0, 108.0), (172.0, 108.0), (143.0, 100.0)]) {
        box(c, x, y, 14, 9, 1, paper);
        line(c, x + 2, y + 3, x + 11, y + 3, const Color(0xff85948a), .6);
        line(c, x + 2, y + 6, x + 9, y + 6, const Color(0xff85948a), .6);
      }
      for (final (i, color) in const [Color(0xffbf884c), Color(0xff93b4bf),
          Color(0xffab747c)].indexed) {
        final x = 143.0 + i * 8 + shuffle * (i == 1 ? .9 : .25);
        final y = 112.0 + (i % 2) * 2;
        fill(c, Path()..moveTo(x,y-3)..lineTo(x+3,y)
          ..lineTo(x+1,y+3)..lineTo(x-2,y+3)..lineTo(x-3,y)..close(), color);
        dot(c,x,y,.7,paper);
      }
    } else {
      for (var i = 0; i < 7; i++) {
        box(c, 117.0 + i * 9, 102 + shuffle * (i % 2), 7, 4, 1,
            const Color(0xfff0e8d4));
        box(c, 116.0 + i * 9, 114 - shuffle * (i % 2), 7, 4, 1,
            const Color(0xfff0e8d4));
        dot(c, 120.0 + i * 9, 116 - shuffle * (i % 2), .7,
            const Color(0xff5f8670));
      }
      for (var i = 0; i < 3; i++) {
        final x = 136 + i * 8 + shuffle * (i - 1);
        box(c, x, 108, 5, 3.8, .8, const Color(0xfff0e8d4));
      }
    }
    _mahjongChair(c, 146, 147);
    if (!tabletopRpg) {
      runner(c, const Offset(41, 149), false, true, 0, false, character,
          scale: .79, gesture: 2 + shuffle * .7, blocking: CampusActorBlocking.fixedMark);
    }
  }

  void _mahjongChair(Canvas c, double x, double y) {
    const wood = Color(0xffa87f62);
    line(c, x - 9, y, x - 9, y + 11, wood, 2.3);
    line(c, x + 9, y, x + 9, y + 11, wood, 2.3);
    box(c, x - 12, y - 13, 24, 15, 3, const Color(0xffc29776));
    line(c, x - 8, y - 8, x + 8, y - 8, const Color(0xffead1af), 1.2);
    box(c, x - 12, y, 24, 4, 2, wood);
  }

  void _drawMarginCall(Canvas c, double p) {
    const dark = Color(0xff263748);
    const decline = Color(0xffd98387);
    const labels = Color(0xffbac9c9);
    const grid = Color(0xff45596b);
    box(c, 0, 34, 300, 128, 0, const Color(0xffd0cfcb));
    box(c, 0, 126, 300, 36, 0, const Color(0xffa0a7a5));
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
        scale: .92,
        gesture: 4 + drop * 2,
        expression: drop > .45
            ? CampusSpriteExpression.squeeze
            : CampusSpriteExpression.surprise);
    if (hasScenePartner) {
      runner(c, const Offset(46, 148), true, true, 0, false,
          companion ?? character,
          seated: true, scale: .82, gesture: 3 - drop * 2);
    }
    box(c, 109, 140, 128, 6, 1, const Color(0xff8b8076));
  }

  void _drawRegressionCheck(Canvas c, double phase) {
    final wave = math.sin(phase * 2 * math.pi);
    _storyWorktop(c, 124, 124, 130, const Color(0xffd0b390));
    _propBox(c, 149, 95, 56, 28, 2, const Color(0xff4f565a));
    box(c, 152, 98, 50, 21, 1, const Color(0xffe3ebe5));
    line(c, 156, 108, 198, 108, const Color(0xff9aa9a0), .7);
    line(c, 160, 108 + wave * 7, 194, 108 - wave * 7,
        wave < 0 ? const Color(0xffb87660) : const Color(0xff739589), 1.4);
    box(c, 171, 122, 12, 2, 1, const Color(0xff4f565a));
    runner(c, const Offset(113, 147), false, true, 0, false, character,
        seated: true, gesture: 3 + wave * 1.6);
    if (hasScenePartner) {
      runner(c, const Offset(244, 146), true, false, 0, false,
          companion ?? character, seated: true, gesture: 3 - wave * 1.6);
    }
  }

  void _drawDoublesRally(Canvas c, {required bool showDeuceScore}) {
    const ink = Color(0xff465468);
    const mesh = Color(0x8c5a6272);
    const shuttleColor = Color(0xfffff7da);
    if (showDeuceScore) {
      box(c, 110, 42, 80, 29, 4, ink);
      box(c, 116, 46, 68, 20, 2, const Color(0xff576878));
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
          partner ? companion ?? character : character,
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
            _rallyRacket(canvas, hand, 1, swing);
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
          npc ? companion ?? character : character,
          scale: scale,
          blocking: CampusActorBlocking.fixedMark,
          expression: swing > .72 ? CampusSpriteExpression.squeeze : null,
          frontHand: CampusHandPose.hold,
          heldProp: (canvas, hand) => _rallyRacket(canvas, hand, 1, swing));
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

  void _drawTutoringTable(Canvas c, double phase) {
    final beat = math.sin(phase * 2 * math.pi);
    _drawCrowdMember(c, const Offset(237, 129), 2, right: false, scale: .73,
        seated: true, gesture: 1 + beat);
    _storyWorktop(c, 103, 124, 93, const Color(0xffb99c82));
    for (final (i, color) in [const Color(0xff879d9c), const Color(0xffb49b91),
        const Color(0xffbab181)].indexed) {
      box(c, 126.0 + 16 * i, 118, 14, 6, .7, color);
      line(c, 129.0 + 16 * i, 120, 136.0 + 16 * i, 120,
          const Color(0xfff6edd8), .6);
    }
    runner(c, const Offset(93, 146), false, true, 0, false, character,
        seated: true, blocking: CampusActorBlocking.fixedMark, gesture: 2 + beat);
    if (hasScenePartner) {
      runner(c, const Offset(207, 144), true, false, 0, false,
          companion ?? character, scale: .79, seated: true, blocking: CampusActorBlocking.fixedMark,
          gesture: 2 - beat);
    }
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
        seated: true, blocking: CampusActorBlocking.fixedMark, scale: .8, gesture: 2 + tick);
    _drawCrowdMember(c, const Offset(106, 120), 1, right: false,
        scale: .76, seated: true, gesture: 2 - tick, authoredBackground: true);
    _drawCrowdMember(c, const Offset(200, 142), 2, right: false,
        scale: .79, gesture: 2 + math.cos(phase * math.pi * 2), authoredBackground: true);
  }

  void _drawInPersonLabMeeting(Canvas c, double phase) {
    const wood = Color(0xffb19176);
    const ink = Color(0xff5d6e74);
    box(c, 0, 34, 300, 128, 0, const Color(0xffe6e8df));
    box(c, 0, 111, 300, 51, 0, const Color(0xffb0b5a4));
    box(c, 79, 46, 143, 49, 2, const Color(0xfff9f5e9));
    line(c, 151, 84, 206, 84, ink, .7);
    line(c, 151, 60, 151, 84, ink, .7);
    for (final (i, h) in [6.0, 10.0, 7.0, 18.0].indexed) {
      box(c, 156 + i * 11.5, 84 - h, 6, h, .8, const Color(0xff8ca49c));
    }
    _meetingText(c, 'Lab meeting', const Offset(91, 54), 10, ink);
    _drawCrowdMember(c, const Offset(247, 108), 2,
        right: false, scale: .8, gesture: 3 + math.sin(phase * 2 * math.pi));
    for (final (x, spot) in [(72.0, 119.0), (135.0, 142.0), (217.0, 142.0)]) {
      _storyWorktop(c, x - 26, spot - 12, 61, wood);
      box(c, x - 5, spot - 17, 12, 5, .6, const Color(0xfff6eed7));
    }
    _drawCrowdMember(c, const Offset(75, 122), 0, right: true, scale: .66, seated: true);
    runner(c, const Offset(123, 152), false, true, 0, false, character,
        scale: .78, seated: true, gesture: 2 + math.sin(phase * 2 * math.pi),
        blocking: CampusActorBlocking.fixedMark);
    if (hasScenePartner) {
      runner(c, const Offset(209, 151), true, false, 0, false,
          companion ?? character, scale: .79, seated: true, blocking: CampusActorBlocking.fixedMark);
    }
  }

  void _drawLibraryDisagreement(Canvas c, double phase) {
    const frame = Color(0xff797665);
    const wood = Color(0xffaa937f);
    box(c, 239, 61, 38, 78, 1, frame);
    box(c, 241, 64, 34, 71, 1, const Color(0xff5c6471));
    // One pass: put the laptop down, then walk out towards the hall.
    final seconds = timelineMilliseconds / 1000;
    final walk = ((seconds - .85) / 1.7).clamp(0.0, 1.0);
    final travel = campusOneWayTravelProgress(walk);
    final xpos = 177 + 98 * travel;
    if (hasScenePartner && walk < 1) {
      runner(c, Offset(xpos, 144), true, walk > 0, 0 < walk && walk < 1
          ? campusActorTravelStride(travel * 98, .85) : 0, false,
          companion ?? character, scale: .85, blocking: CampusActorBlocking.fixedMark,
          expression: CampusSpriteExpression.stern);
    }
    final close = ((seconds - .25) / .48).clamp(0.0, 1.0);
    final h = 17 - 14 * close;
    _storyWorktop(c, 91, 123, 82, wood);
    _propBox(c, 129, 120 - h, 27, h, 1, const Color(0xff506172));
    box(c, 125, 120, 33, 3, 1, const Color(0xff475662));
    runner(c, const Offset(88, 147), false, true, 0, false, character,
        seated: true, scale: .84, blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.sad);
  }

  void _drawRailWaitingStory(Canvas c, double phase, {required bool working}) {
    const steel = Color(0xff697d82);
    const concrete = Color(0xffc4baa8);
    const wood = Color(0xffad9279);
    box(c, 0, 34, 300, 128, 0, const Color(0xffe7e8df));
    box(c, 0, 113, 300, 49, 0, concrete);
    for (final x in [12.0, 82.0, 152.0, 222.0]) {
      box(c, x, 48, 62, 49, 1, steel);
      box(c, x + 3, 51, 56, 43, 1,
          working ? const Color(0xffc3d4d6) : const Color(0xff8594a9));
      line(c, x + 31, 52, x + 31, 94, const Color(0xffe3ded0), 1.2);
    }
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
    _drawCrowdMember(c, const Offset(56, 136), 1, right: true, scale: .67, seated: true, authoredBackground: true);
    _drawCrowdMember(c, const Offset(243, 136), 2, right: false, scale: .69, seated: true, authoredBackground: true);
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
      _storyWorktop(c, 208, 117, 61, wood);
      _propOval(c, 239, 115, 38, 7, const Color(0xff685a50));
      for (final x in [227.0, 236.0, 245.0]) {
        box(c, x, 109, 7, 6, 1.5, const Color(0xffc28f62));
        box(c, x + 1, 110, 5, 4, 1, const Color(0xffedcca0));
      }
      runner(c, const Offset(150, 144), false, true, 0, false, character,
          scale: .85, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.hold,
          heldProp: (canvas, hand) {
            box(canvas, hand.dx - 2, hand.dy - 6, 5, 8, 1, steel);
            box(canvas, hand.dx - 1, hand.dy - 5, 3, 5, .5, const Color(0xffc6d9d8));
          });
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

  void _drawWrathTaskLog(Canvas c, double phase) {
    const ink = Color(0xff53646b);
    final pulse = math.sin(2 * math.pi * phase);
    _storyWorktop(c, 99, 124, 106, const Color(0xffaf997e));
    _propBox(c, 126, 91, 51, 28, 2, ink);
    box(c, 129, 94, 45, 22, 1, const Color(0xffdce8df));
    for (var i = 0; i < 3; i++) {
      final y = 99.0 + i * 5;
      box(c, 133, y, 3, 3, .4, i == 2 ? const Color(0xffc08072) : _campusBlue);
      line(c, 140, y + 1.2, 166 - i * 4.0, y + 1.2, ink, .7);
    }
    box(c, 119, 119, 65, 4, .8, ink);
    if (hasScenePartner) {
      runner(c, const Offset(205, 149), true, false, 0, false,
          companion ?? character, seated: true, scale: .84, blocking: CampusActorBlocking.fixedMark,
          headTilt: -.08 + .05 * pulse, expression: CampusSpriteExpression.talk);
    }
    runner(c, const Offset(97, 148), false, true, 0, false, character,
        seated: true, scale: .86, blocking: CampusActorBlocking.fixedMark, gesture: 2 + pulse,
        expression: CampusSpriteExpression.stern);
  }

  void _drawPassingClassmates(Canvas c, double phase) {
    // Others cross the doorway and leave; no permanent partner is invented.
    if (sceneAmbientPhase != null && progress < _resultStart) {
      const from = -32.0, to = 332.0, period = 6.8, pace = .34;
      for (var i = 0; i < 2; i++) {
        final f = campusOneWayFormationPhase(timelineMilliseconds / 1000, i,
            distance: to - from, period: period, minPixelSpacing: 46,
            paceVariation: pace, speed: spriteMotionSpeed, castCount: 2);
        if (f < 0 || f >= 1) continue;
        final walk = campusWalkingRoutePose(f * period,
            period: period, route: CampusWalkingRoute.offscreenWrap,
            from: from, to: to, paceVariation: pace, spriteScale: .66, gaitSlot: i);
        _drawCrowdMember(c, Offset(walk.x, 128 + i * 6.0), i,
            right: true, scale: .66, stride: walk.stride,
            authoredBackground: true);
      }
    }
    runner(c, const Offset(104, 151), false, true, 0, false, character,
        scale: .87, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.hold,
        heldProp: (canvas, hand) => _heldStoryPhone(canvas, hand, angle: .14));
  }

  void _drawNeighbouringCanteenTable(Canvas c, double p) {
    const wood = Color(0xffb09077);
    // Off-centre tables are deliberate: the protagonist overhears another group.
    for (final (x, y, w) in [(48.0, 133.0, 80.0), (169.0, 124.0, 107.0)]) {
      _storyWorktop(c, x, y, w, wood);
      for (var i = 0; i < (x < 100 ? 1 : 3); i++) {
        final cx = x + 24 + 28.0 * i;
        oval(c, cx, y - 2, 14, 5.0, const Color(0xfff6edcf));
        dot(c, cx - 2, y - 2, 1.5, const Color(0xff95a06d));
        dot(c, cx + 2, y - 3, 1.5, const Color(0xffc58d70));
      }
    }
    for (final (x, y, slot) in [(179.0, 136.0, 0), (221.0, 108.0, 1), (269.0, 137.0, 2)]) {
      _drawCrowdMember(c, Offset(x, y), slot, right: slot == 0,
          scale: .69, seated: true,
          gesture: 2 + math.sin((p + slot * .16) * 2 * math.pi),
          authoredBackground: true);
    }
    runner(c, const Offset(77, 150), false, true, 0, false, character,
        scale: .85, seated: true, blocking: CampusActorBlocking.fixedMark, food: _HeldFood.chopsticks,
        bite: _biteBetween(p, .17, .68));
  }

  void _drawFieldworkConsent(Canvas c, double phase) {
    final pulse = math.sin(phase * math.pi * 2);
    _drawCrowdMember(c, const Offset(75, 141), 3, right: true,
        scale: .74, gesture: 2 + pulse);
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
          companion ?? character, scale: .86, blocking: CampusActorBlocking.fixedMark,
          headTilt: -.14 + .05 * pulse, expression: CampusSpriteExpression.sad);
    }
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
    } else if (id == 'esports_boosting' || id == 'esports_scrim_invite') {
      final trial = id == 'esports_scrim_invite';
      box(c, 228, 78, 18, 10, .8, const Color(0xffeee8d5));
      _meetingText(c, trial ? 'TRIAL' : 'DM', const Offset(231, 78), 4.5, frame);
      line(c, 231, 85, 244, 85,
          trial ? const Color(0xff778d79) : const Color(0xffa16872), .7);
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
    runner(c, const Offset(216, 120), false, true, 0, false, character,
        seated: true, scale: .82, gesture: 2 + pulse,
        frontHand: CampusHandPose.chest, blocking: CampusActorBlocking.fixedMark);
    if (withRoommate && hasScenePartner) {
      runner(c, const Offset(269, 122), true, false, 0, false,
          companion ?? character, seated: true, scale: .80, gesture: 2 - pulse,
          frontHand: CampusHandPose.chest, blocking: CampusActorBlocking.fixedMark);
    }
  }

  void _delegatePlacards(Canvas c, double phase) {
    const paper = Color(0xffecd9b5);
    double liftFor(int slot) {
      final wave = math.sin((phase - slot * .07) * 2 * math.pi);
      return Curves.easeOut.transform(wave.clamp(0.0, 1.0));
    }

    void placardAtGrip(
        Canvas canvas, Offset hand, String label, bool right, Color stock) {
      canvas.save();
      // Keep the solid placard next to the grip, outside the face,
      // and unmirror the text when its holder faces left.
      canvas.translate(hand.dx + 13, hand.dy - 4);
      if (!right) canvas.scale(-1, 1);
      _delegatePlacard(canvas, label, Offset.zero, stock);
      canvas.restore();
    }

    for (final (i, (x, label)) in const [
      (62.0, 'JPN'),
      (111.0, 'FRA'),
      (175.0, 'BRA'),
      (235.0, 'KEN'),
    ].indexed) {
      final right = i.isEven;
      final lift = liftFor(i + 2);
      _drawCrowdMember(c, Offset(x, 105), i,
          right: right,
          scale: .48,
          seated: true,
          handPose: CampusHandPose.raise,
          handMotion: lift,
          heldProp: (canvas, hand) => placardAtGrip(
              canvas, hand, label, right, const Color(0xffd3c2a4)));
    }
    _storyWorktop(c, 53, 130, 85, const Color(0xffb79c83));
    _storyWorktop(c, 159, 130, 86, const Color(0xffb79c83));
    final floor = campusFloorFor(setting);
    runner(c, floor.frontRow(87), false, true, 0, false, character,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        scale: CampusActorDepth.mid.scale,
        expression: CampusSpriteExpression.stern,
        frontHand: CampusHandPose.raise, handMotion: liftFor(0),
        heldProp: (canvas, hand) => placardAtGrip(canvas, hand, 'CHN', true, paper));
    runner(c, floor.frontRow(215), true, false, 0, false,
        companion ?? character,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        scale: CampusActorDepth.mid.scale,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.raise, handMotion: liftFor(1),
        heldProp: (canvas, hand) => placardAtGrip(canvas, hand, 'MEX', false, paper));
  }
}
