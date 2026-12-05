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
    final style = friend ? npcStyle : null;
    final look = (friend ? style?.portrait : playerLook) ??
        CampusAppearance(character: character).look;
    final palette = look.spritePalette;
    final hair = palette.hair;
    final skin = palette.skin;
    const eyes = Color(0xff221f22);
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
    box(c, -8, -24, 16, 16, 4, _ink);
    box(c, -7, -24, 14, 14, 4, palette.shirt);
    fill(
        c,
        Path()
          ..moveTo(-6, -24)
          ..lineTo(6, -24)
          ..lineTo(1, -18)
          ..close(),
        palette.collar);
    if (style != null) {
      if (style.skirt) {
        fill(
            c,
            Path()
              ..moveTo(-7, -14)
              ..lineTo(6, -14)
              ..lineTo(seated ? 12 : 9, -7)
              ..lineTo(-9, -7)
              ..close(),
            legs);
        line(c, -7, -8, seated ? 10 : 7, -8,
            Color.lerp(legs, Colors.white, .32)!, 1);
      }
      if (style.neckline == 1) {
        fill(
            c,
            Path()
              ..moveTo(0, -21)
              ..lineTo(3, -21)
              ..lineTo(2, -19)
              ..lineTo(4, -14)
              ..lineTo(2, -12)
              ..lineTo(0, -14)
              ..lineTo(1, -19)
              ..close(),
            palette.collar);
      } else if (style.neckline == 2) {
        line(c, -6, -22, -2, -17, palette.collar, 2);
        line(c, 6, -22, -2, -17, palette.collar, 2);
        line(c, -2, -17, -4, -13, palette.collar, 2.5);
      }
    }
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
    c.save();
    c.translate(0, -24);
    c.scale(senior ? .90 : (style?.isWoman == true ? .97 : 1.0),
        senior ? .96 : 1.0);
    c.translate(0, 24);
    if (style?.tiedHair ??
        (friend &&
            bond != CampusBond.friendship &&
            bond != CampusBond.mentor)) {
      dot(c, -12, -39, style == null ? 6.8 : 4.8 + style.hairShape * .55, hair);
      dot(c, -14, -40, 2.3, const Color(0xffeaa75f));
    }
    oval(c, 0, -34, 29, 28, _ink);
    oval(c, 0, -34, 27, 26, hair);
    oval(c, 1.6, -33, 23, 21, skin);
    dot(c, -9, -32, 2.5, skin);
    final bangs = Path()
      ..moveTo(-12, -33)
      ..quadraticBezierTo(-16, -51, 1, -48)
      ..quadraticBezierTo(12, -48, 14, -38)
      ..quadraticBezierTo(8, -37, 4, -42)
      ..lineTo(4, -38)
      ..lineTo(-1, -41)
      ..quadraticBezierTo(-6, -34, -9, -35)
      ..lineTo(-11, -29)
      ..close();
    c.save();
    c.translate(0, -43);
    c.scale(1, style == null ? 1 : .82 + .045 * style.hairShape);
    c.translate(0, 43);
    fill(c, bangs, hair);
    c.restore();
    outline(
        c,
        Path()
          ..moveTo(-9, -42)
          ..quadraticBezierTo(-6, -46, 0, -46),
        const Color(0x66ffffff),
        1.1);
    if (style?.earrings == true) {
      dot(c, -9.8, -30, 1.55, _ink);
      dot(c, -9.8, -29.5, 1.20, const Color(0xffffda84));
    }
    if (joyful) {
      outline(
          c,
          Path()
            ..moveTo(-2, -33)
            ..quadraticBezierTo(0, -36, 2, -33)
            ..moveTo(7, -33)
            ..quadraticBezierTo(8.5, -35.5, 10, -33),
          eyes,
          1.4);
    } else {
      oval(c, 0, -33, 2.5, 3.6, eyes);
      oval(c, 8.5, -33.3, 2.3, 3.4, eyes);
    }
    if (style?.glasses ?? (bond == CampusBond.mentor)) {
      final glasses = Path()
        ..addOval(
            Rect.fromCenter(center: const Offset(0, -33), width: 7, height: 6))
        ..addOval(Rect.fromCenter(
            center: const Offset(8.5, -33), width: 7, height: 6))
        ..moveTo(3.5, -33)
        ..lineTo(5, -33);
      outline(c, glasses, _ink, 1);
    }
    oval(c, -3, -30.2, 4, 2, const Color(0xffdf907b));
    oval(c, 10, -30.5, 3.2, 1.7, const Color(0xffdf907b));
    if (bite > .8) {
      oval(c, 5, -29, 3.7, 3, eyes);
    } else {
      outline(
          c,
          Path()
            ..moveTo(3, -29.6)
            ..quadraticBezierTo(5, -27.5, 6.8, -30),
          _ink,
          1.1);
    }
    c.restore();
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

// Hair, skin, shirt and collar colors matched to each portrait.
extension _CampusSpritePalette on CampusPortraitLook {
  ({Color hair, Color skin, Color shirt, Color collar}) get spritePalette {
    final (hair, skin, shirt, collar) = switch (this) {
      CampusPortraitLook.f03 => (
          0xff47465b,
          0xfff2d8c7,
          0xffe4e8eb,
          0xfff5eee6
        ),
      CampusPortraitLook.f04 => (
          0xff8d6c77,
          0xfff0cdbf,
          0xff222d40,
          0xff87394e
        ),
      CampusPortraitLook.f20 => (
          0xff352d38,
          0xfff2d0c7,
          0xffdcd7dc,
          0xff942e47
        ),
      CampusPortraitLook.m03 => (
          0xff695959,
          0xffefd4c3,
          0xff28272d,
          0xff3b363b
        ),
      CampusPortraitLook.m09 => (
          0xff817578,
          0xffead1c3,
          0xff55564d,
          0xffcbc0bd
        ),
      CampusPortraitLook.m14 => (
          0xff92745e,
          0xffedcdb8,
          0xff635a58,
          0xff29282b
        ),
      CampusPortraitLook.m16 => (
          0xff969087,
          0xffecd0c1,
          0xffaaa09d,
          0xffeee3dc
        ),
      CampusPortraitLook.f01 => (
          0xff775f5c,
          0xfff2d8c9,
          0xffa59a87,
          0xff995b5a
        ),
      CampusPortraitLook.f06 => (
          0xff293448,
          0xfff3d8d2,
          0xff2e3645,
          0xffe4e2e2
        ),
      CampusPortraitLook.f07 => (
          0xffa39883,
          0xfff0d6c3,
          0xff343741,
          0xffeeebe7
        ),
      CampusPortraitLook.m01 => (
          0xff976e58,
          0xffedcbb5,
          0xff57534f,
          0xffe1dad9
        ),
      CampusPortraitLook.m05 => (
          0xff64495b,
          0xffeccfc8,
          0xff282b34,
          0xffa38d58
        ),
      CampusPortraitLook.m06 => (
          0xff313a51,
          0xffeacbc3,
          0xff252830,
          0xffb09f72
        ),
      CampusPortraitLook.f11 => (
          0xffb78f9e,
          0xfff0cfc8,
          0xffaa8493,
          0xffe6d6ca
        ),
      CampusPortraitLook.m15 => (
          0xffae987d,
          0xffedd2c6,
          0xffbfbac0,
          0xff6496a0
        ),
      CampusPortraitLook.f05 => (
          0xff7d8d74,
          0xfff1d9cc,
          0xff303237,
          0xff76616b
        ),
      CampusPortraitLook.m04 => (
          0xff8eacc1,
          0xffead4cb,
          0xff395977,
          0xff33323d
        ),
      CampusPortraitLook.m07Black => (
          0xff33353e,
          0xffeed5ce,
          0xff334568,
          0xff6b748b
        ),
      CampusPortraitLook.m07White => (
          0xffcfbeb9,
          0xffeed5cf,
          0xff46464e,
          0xff6e6a72
        ),
      CampusPortraitLook.f09Black => (
          0xff433846,
          0xfff4d6ce,
          0xffd6c8df,
          0xffa784b2
        ),
      CampusPortraitLook.f09White => (
          0xffc9bfd6,
          0xfff4d6d2,
          0xff343346,
          0xff687895
        ),
    };
    return (
      hair: Color(hair),
      skin: Color(skin),
      shirt: Color(shirt),
      collar: Color(collar),
    );
  }
}
