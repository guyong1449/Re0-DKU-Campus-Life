part of 'campus_event_scene.dart';

extension _CampusPersonSpriteFace on _CampusPersonSprite {
  void _drawSpriteEyes(Canvas c, CampusSpriteExpression face, Color iris,
      ({double width, double height, double y})? frame) {
    final eye = Color.lerp(iris, const Color(0xff242625), .68)!;
    if (frame != null) {
      oval(c, 0, frame.y, frame.width, frame.height, eye);
      oval(c, 8.5, frame.y, frame.width, frame.height, eye);
      return;
    }
    switch (face) {
      case CampusSpriteExpression.squeeze:
        outline(
            c,
            Path()
              ..moveTo(-2.2, -34.7)
              ..lineTo(2.1, -33)
              ..lineTo(-2.2, -31.3)
              ..moveTo(10.7, -34.7)
              ..lineTo(6.4, -33)
              ..lineTo(10.7, -31.3),
            eye,
            1.15);
      case CampusSpriteExpression.blink:
        line(c, -1.8, -32.4, 1.8, -32.4, eye, 1.2);
        line(c, 6.7, -32.4, 10.3, -32.4, eye, 1.2);
      case CampusSpriteExpression.bright:
        outline(
            c,
            Path()
              ..moveTo(-2.0, -32.5)
              ..quadraticBezierTo(0, -30.6, 2.0, -32.5)
              ..moveTo(6.5, -32.5)
              ..quadraticBezierTo(8.5, -30.6, 10.5, -32.5),
            eye,
            1.18);
      case CampusSpriteExpression.tired:
        outline(
            c,
            Path()
              ..moveTo(-1.9, -32.8)
              ..quadraticBezierTo(0, -31.9, 1.9, -32.7)
              ..moveTo(6.6, -32.7)
              ..quadraticBezierTo(8.5, -31.8, 10.4, -32.8),
            eye,
            1.05);
      case CampusSpriteExpression.sad:
        oval(c, 0, -32.6, 2.1, 2.7, eye);
        oval(c, 8.5, -32.6, 2.1, 2.7, eye);
      case CampusSpriteExpression.stern:
        line(c, -1.8, -33.7, 1.7, -32.1, eye, 1.22);
        line(c, 6.8, -32.1, 10.3, -33.7, eye, 1.22);
      case CampusSpriteExpression.smirk:
        oval(c, .95, -32.8, 2.5, 1.8, eye);
        oval(c, 9.45, -32.8, 2.5, 1.8, eye);
      case CampusSpriteExpression.calm ||
            CampusSpriteExpression.smile ||
            CampusSpriteExpression.grin ||
            CampusSpriteExpression.surprise ||
            CampusSpriteExpression.talk:
        dot(c, 0, -33, 1.50, eye);
        dot(c, 8.5, -33, 1.50, eye);
    }
  }

  void _drawSpriteFacialHair(
      Canvas c, CampusFacialHair style, Color skin, Color hair) {
    final beardInk = Color.lerp(hair, skin, .20)!;
    if (style == CampusFacialHair.goatee) {
      final tuft = Path()
        ..moveTo(2.75, -26.30)
        ..quadraticBezierTo(4.10, -25.68, 5.95, -26.12)
        ..quadraticBezierTo(5.70, -24.55, 4.44, -23.91)
        ..quadraticBezierTo(3.00, -24.30, 2.75, -26.30)
        ..close();
      fill(c, tuft, beardInk);
    }
    if (style == CampusFacialHair.jawStubble) {
      final jawPatch = Path()
        ..moveTo(-5.35, -26.05)
        ..quadraticBezierTo(-3.82, -25.15, -2.30, -25.06)
        ..quadraticBezierTo(-.60, -24.55, 1.05, -25.04)
        ..quadraticBezierTo(2.82, -24.42, 4.56, -25.27)
        ..quadraticBezierTo(6.42, -25.37, 8.38, -26.98)
        ..quadraticBezierTo(7.12, -24.37, 4.34, -23.63)
        ..quadraticBezierTo(.70, -22.66, -2.73, -24.00)
        ..quadraticBezierTo(-4.36, -24.65, -5.35, -26.05)
        ..close();
      fill(c, jawPatch, Color.lerp(beardInk, skin, .33)!);
    }
    if (style == CampusFacialHair.shortBeard ||
        style == CampusFacialHair.fullBeard) {
      final tuft = Path()
        ..moveTo(1.65, -25.30)
        ..quadraticBezierTo(2.80, -24.74, 3.48, -25.48)
        ..quadraticBezierTo(4.28, -24.99, 5.93, -25.42)
        ..quadraticBezierTo(5.70, -24.48, 4.82, -23.96)
        ..lineTo(4.59, -24.28)
        ..quadraticBezierTo(4.05, -23.76, 3.38, -23.60)
        ..quadraticBezierTo(2.28, -24.10, 1.65, -25.30)
        ..close();
      fill(c, tuft, beardInk);
    }
    if (style == CampusFacialHair.mustache ||
        style == CampusFacialHair.fullBeard) {
      final mustache = Path()
        ..moveTo(1.98, -30.19)
        ..quadraticBezierTo(2.94, -31.07, 4.19, -30.80)
        ..quadraticBezierTo(3.76, -30.05, 1.98, -30.19)
        ..close()
        ..moveTo(5.55, -30.80)
        ..quadraticBezierTo(6.80, -31.07, 7.68, -30.19)
        ..quadraticBezierTo(5.92, -30.05, 5.55, -30.80)
        ..close();
      fill(c, mustache, beardInk);
    }
  }

  void _drawSpriteMouth(
      Canvas c, CampusSpriteExpression face, double bite, double motion) {
    if (bite > .8) {
      oval(c, 4.8, -28.8, 2.55, 1.85, _ink);
      return;
    }
    if (motion > .12 &&
        (face == CampusSpriteExpression.talk ||
            face == CampusSpriteExpression.grin ||
            face == CampusSpriteExpression.surprise ||
            face == CampusSpriteExpression.smile ||
            face == CampusSpriteExpression.tired ||
            face == CampusSpriteExpression.squeeze)) {
      final round = face == CampusSpriteExpression.surprise ||
          face == CampusSpriteExpression.squeeze;
      oval(
          c,
          4.9,
          -28.6 + motion * .35,
          round ? 1.8 + motion * 1.65 : 2.6 + motion * 2.0,
          .85 + motion * 2.35,
          _ink);
      return;
    }
    switch (face) {
      case CampusSpriteExpression.grin:
        fill(
            c,
            Path()
              ..moveTo(3.05, -29.1)
              ..quadraticBezierTo(4.8, -28.85, 6.55, -29.1)
              ..quadraticBezierTo(6.05, -27, 4.8, -27)
              ..quadraticBezierTo(3.55, -27, 3.05, -29.1)
              ..close(),
            _ink);
      case CampusSpriteExpression.talk:
        oval(c, 4.9, -28.5, 2.5, 1.25, _ink);
      case CampusSpriteExpression.surprise:
        dot(c, 4.8, -28.45, .97, _ink);
      case CampusSpriteExpression.smirk:
        outline(
            c,
            Path()
              ..moveTo(3.6, -28.65)
              ..quadraticBezierTo(5.45, -29, 6.6, -29.75),
            _ink,
            .92);
      case CampusSpriteExpression.stern:
        line(c, 3.4, -28.55, 6.1, -28.55, _ink, .92);
      case CampusSpriteExpression.sad:
        outline(
            c,
            Path()
              ..moveTo(3.0, -27.8)
              ..quadraticBezierTo(4.7, -30.6, 6.65, -27.9),
            _ink,
            1.0);
      case CampusSpriteExpression.tired:
        outline(
            c,
            Path()
              ..moveTo(3.55, -28)
              ..quadraticBezierTo(4.7, -29.8, 6.15, -28.15),
            _ink,
            .92);
      case CampusSpriteExpression.squeeze:
        outline(
            c,
            Path()
              ..moveTo(3.05, -28.7)
              ..quadraticBezierTo(3.85, -27.65, 4.75, -28.65)
              ..quadraticBezierTo(5.5, -29.35, 6.45, -28.55),
            _ink,
            .92);
      case CampusSpriteExpression.smile ||
            CampusSpriteExpression.bright:
        outline(
            c,
            Path()
              ..moveTo(3.05, -29.05)
              ..quadraticBezierTo(4.8, -27.25, 6.55, -29.15),
            _ink,
            .95);
      case CampusSpriteExpression.calm || CampusSpriteExpression.blink:
        line(c, 4.1, -28.55, 5.6, -28.55, _ink, .85);
    }
  }

  void _drawEatingHand(
      Canvas c, _HeldFood food, double bite, Offset restingHand, Color skin) {
    final hand = _nearTorsoHand(
        Offset.lerp(restingHand, const Offset(11, -26.5), bite)!);
    final item = hand + Offset(7 - 12 * bite, -3.5);
    switch (food) {
      case _HeldFood.lollipop:
        line(c, hand.dx, hand.dy, item.dx, item.dy, const Color(0xfff3e7d0),
            1.8);
        dot(c, item.dx, item.dy, 4.4, const Color(0xff955466));
        dot(c, item.dx, item.dy, 3.8, const Color(0xffd58494));
        c.save();
        c.translate(item.dx, item.dy);
        outline(
            c,
            Path()
              ..moveTo(-3.1, -.2)
              ..cubicTo(-2.4, -3.8, 2.9, -2.9, 2.4, .2)
              ..quadraticBezierTo(1.6, 2.6, -.2, 1.5)
              ..quadraticBezierTo(-1.9, .6, -.5, -.7),
            const Color(0xfff8d5af),
            1.1);
        c.restore();
      case _HeldFood.sandwich:
      case _HeldFood.pizza:
        c.save();
        c.translate(item.dx, item.dy);
        final bread = Path()
          ..moveTo(-4, 2.5)
          ..lineTo(0, -3.3)
          ..lineTo(5, 2.5)
          ..close();
        fill(c, bread, const Color(0xffe6ba7c));
        outline(c, bread, const Color(0xffa77550), .9);
        if (food == _HeldFood.pizza) {
          dot(c, 0, -.2, 1, const Color(0xffb9634c));
          dot(c, 1.5, 1.4, .9, const Color(0xffb9634c));
        } else {
          line(c, -2, 1.4, 3, 1.4, const Color(0xff769359), 1.1);
        }
        c.restore();
      case _HeldFood.drumstick:
        line(c, hand.dx, hand.dy, item.dx, item.dy, const Color(0xfff5e3bc), 2);
        oval(c, item.dx, item.dy, 8, 5, const Color(0xffb77b40));
        oval(c, item.dx, item.dy - 1, 6, 3, const Color(0xffd59855));
      case _HeldFood.chopsticks:
        line(c, hand.dx, hand.dy - 1, item.dx, item.dy, const Color(0xff9b6e49),
            1);
        line(c, hand.dx, hand.dy + 1, item.dx, item.dy + 1,
            const Color(0xffb28155), 1);
        dot(c, item.dx, item.dy + 2, 1.6, const Color(0xffe2bf7d));
      case _HeldFood.fork:
        line(c, hand.dx, hand.dy, item.dx, item.dy, const Color(0xffe2ddcf),
            1.6);
        dot(c, item.dx, item.dy, 1.8, const Color(0xffce9c5c));
    }
    _roundHand(c, hand, skin, 2.45);
  }
}

bool campusSpriteBlinkState(
    {required bool isBlinking,
    required bool? actorBlink,
    required bool fallbackBlink}) {
  return actorBlink ?? (isBlinking || fallbackBlink);
}

@visibleForTesting
Offset campusSpriteAmbientOffset(
    {required double? phase,
    required bool companion,
    required Offset? actorPoint}) {
  if (actorPoint != null) return actorPoint;
  if (phase == null) return Offset.zero;
  final wave = math.sin((phase + (companion ? .28 : 0)) * 2 * math.pi);
  return Offset(0, wave * .65);
}
