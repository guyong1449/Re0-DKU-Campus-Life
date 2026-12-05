part of 'campus_event_scene.dart';

mixin _CampusPersonSprite on _CampusBrushes {
  // Local coordinates follow the torso through mirroring and scaling.
  Offset _nearTorsoHand(Offset position) => Offset(
        position.dx.clamp(-12.0, 12.0),
        position.dy.clamp(-27.0, -12.0),
      );

  void _roundHand(Canvas c, Offset position, Color skin, double radius) {
    final hand = _nearTorsoHand(position);
    dot(c, hand.dx, hand.dy, radius, skin);
  }

  void runner(Canvas c, Offset at, bool friend, bool right, double stride,
      bool joyful, CampusCharacter character,
      {CampusBond? bond,
      bool castFriend = false,
      bool seated = false,
      double scale = 1,
      double gesture = 0,
      Offset? frontHand,
      _MealPlate? plate,
      _HeldFood? food,
      double bite = 0}) {
    final portrait = scenePortrait(friend: friend, joyful: joyful || bite > .8);
    if (portrait == null) return;
    final style = friend ? npcStyle : null;
    const skin = Color(0xfff1c4ac);
    oval(c, at.dx, at.dy + scale, 37 * scale, 7 * scale,
        const Color(0x32776248));
    c.save();
    c.translate(at.dx, at.dy - stride.abs() * 1.7 * scale);
    c.scale(right ? scale : -scale, scale);
    final s = stride * 6;
    final legs = style?.trousers ?? _ink;
    if (seated) {
      for (final side in [-1.0, 1.0]) {
        final knee = 6 + side * 4;
        line(c, side * 3, -12, knee, -10, legs, 4);
        line(c, knee, -10, knee + 1, -2, legs, 3.5);
        box(c, knee - 1, -3, 7, 3.5, 1.5, const Color(0xfffaf4db));
      }
    } else {
      line(c, -4, -10, -6 - s, -3, legs, 4);
      line(c, 3, -10, 4 + s, -2, legs, 4);
      box(c, -9 - s, -4, 8, 4, 1.7, const Color(0xfffaf4db));
      box(c, 2 + s, -3, 8, 4, 1.7, const Color(0xfffaf4db));
    }
    // Same sprite rig for every person; the feet stay anchored in every pose.
    final senior = style?.faculty ?? false;
    c.scale(senior ? 1.08 : 1.0, senior ? 1.09 : 1.0);
    if (style == null || style.bag == 1) {
      box(
          c,
          -12,
          -23,
          9,
          14,
          3,
          style?.trim ??
              (friend ? const Color(0xff7194a0) : const Color(0xffba744b)));
    }
    if (style?.bag == 2) {
      // The free hand carries the bag. At a table it rests beside the chair.
      final top = seated ? -6.0 : -10.5 + stride;
      final bx = seated ? -15.0 : -11.0;
      outline(
          c,
          Path()
            ..moveTo(bx - 2.5, top)
            ..quadraticBezierTo(bx, top - 7, bx + 2.5, top),
          style!.trim,
          1.4);
      box(c, bx - 5, top, 10, 6.5, 1.6, style.trim);
      if (!seated) {
        _roundHand(c, Offset(bx, top - 3), skin, 2);
      }
    }
    c.drawImageRect(
      portrait,
      Rect.fromLTWH(
          0, 0, portrait.width.toDouble(), portrait.height.toDouble()),
      const Rect.fromLTWH(-19, -48, 38, 38),
      _paint..filterQuality = FilterQuality.medium,
    );
    // Hands follow the torso, including when the sprite turns or takes a seat.
    final handLift = (-16 - stride * 1.6 - gesture).clamp(-23.0, -13.0);
    final carryingPlate = plate != null && plate.placement < 1;
    final restingHand = carryingPlate
        ? Offset(11, -24 + 3 * plate.placement)
        : frontHand ??
            Offset(joyful ? 9 : 7.8 + stride * .7, joyful ? -24 : handLift);
    if (food == null && !carryingPlate) {
      _roundHand(c, restingHand, skin, 2.45);
    }
    if (style?.bag != 2 || seated) {
      _roundHand(c, Offset(-7.3, -16 + stride * .9), skin, 2);
    }
    if (plate != null) {
      final center = Offset.lerp(
          const Offset(18, -27), const Offset(26, -24), plate.placement)!;
      _drawCampusDish(c, plate.dish, plate.time, center,
          onTable: !carryingPlate);
    }
    if (carryingPlate) _roundHand(c, restingHand, skin, 2.45);
    if (food != null) _drawEatingHand(c, food, bite, restingHand, skin);
    c.restore();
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
