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
    const guide = Offset(180, 148);
    const player = Offset(108, 150);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .92,
        bagOverride: _SpriteBag.none,
        expression: follow > .34
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.chest);
    _practiceSleeve(
        c, player + Offset(9 + 3 * follow, -22 - 7 * follow), 4 * follow,
        right: true);
    if (hasScenePartner) {
      runner(c, guide, true, false, 0, false, _partner,
          blocking: CampusActorBlocking.fixedMark,
          scale: .92,
          bagOverride: _SpriteBag.none,
          expression: lead > .08
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.smile,
          frontHand: CampusHandPose.raise,
          rearHand: CampusHandPose.hold);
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
    _propBox(c, 127, 88, 67, 45, 1.8, frame);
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
    _propBox(c, 199, 56, 87, 46, 2, frame);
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
        scale: .84,
        expression: CampusSpriteExpression.calm,
        headTilt: -.13 * point,
        frontHand: CampusHandPose.desk);
    if (hasScenePartner) {
      runner(c, const Offset(190, 151), true, phase < .40 ? false : true, 0,
          false, _partner,
          blocking: CampusActorBlocking.fixedMark,
          scale: .84,
          expression: CampusSpriteExpression.talk,
          frontHand: CampusHandPose.hold);
    }
  }
}
