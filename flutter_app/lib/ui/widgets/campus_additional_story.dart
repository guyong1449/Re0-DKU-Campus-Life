part of 'campus_event_scene.dart';

({double x, double bend, double stride, double wheel}) campusBayRidePose(
    double phase) {
  final p = phase % 1;
  final x = -48 + 396 * campusOneWayTravelProgress(p);
  return (
    x: x,
    bend: 3.5 * math.sin(2 * math.pi * p),
    stride: .65 * math.sin((x + 48) / 396 * math.pi * 26),
    wheel: (x + 48) / 10.5,
  );
}

extension _AdditionalCampusStory on _EventPainter {
  void _drawFoldedGallery(Canvas c) {
    const floor = Color(0xffb8aa9a), panel = Color(0xfffbf9f1);
    const frame = Color(0xff6a746d);
    final phase = sceneAmbientPhase;
    box(c, 0, 34, 300, 128, 0, const Color(0xffe7e2d9));
    box(c, 0, 113, 300, 49, 0, floor);
    for (final (x, y, w, h, color) in const [
      (24.0, 49.0, 43.0, 30.0, Color(0xff9fbea9)),
      (124.0, 47.0, 47.0, 32.0, Color(0xffd1a388)),
      (228.0, 47.0, 45.0, 28.0, Color(0xff9fb2c8)),
    ]) {
      box(c, x, y, w, h, 1, frame);
      box(c, x + 2, y + 2, w - 4, h - 4, 0, panel);
      box(c, x + 5, y + 5, w - 10, h - 10, 1, color);
      oval(c, x + w * .65, y + h * .37, 8, 6, panel);
    }
    void fold(double x, double y) {
      fill(
          c,
          Path()
            ..moveTo(x, y)
            ..lineTo(x + 18, y - 5)
            ..lineTo(x + 39, y)
            ..lineTo(x + 39, y + 48)
            ..lineTo(x + 18, y + 41)
            ..lineTo(x, y + 48)
            ..close(),
          panel);
      line(c, x + 18, y - 5, x + 18, y + 41, const Color(0xffc0c4bd), 1.2);
      box(c, x + 3, y + 9, 11, 17, 1, const Color(0xff839c9a));
      box(c, x + 22, y + 8, 13, 16, 1, const Color(0xffbeaa92));
      box(c, x + 5, y + 29, 8, 2, 1, const Color(0xffa9ada4));
      box(c, x + 24, y + 27, 9, 2, 1, const Color(0xffa9ada4));
    }

    fold(22, 72);
    fold(90, 69);
    fold(194, 73);
    fold(249, 71);
    void walk(bool other) {
      final elapsed = phase == null
          ? .26 * campusRegularWalkPeriod(spriteLoopSeconds)
          : campusGroupWalkElapsed(timelineMilliseconds / 1000, other ? 1 : 0,
              speed: spriteMotionSpeed);
      final pose = campusWalkingRoutePose(
        elapsed,
        period: campusRegularWalkPeriod(spriteLoopSeconds),
        route: CampusWalkingRoute.turnBack,
        from: other ? 185.0 : 57.0,
        to: other ? 249.0 : 119.0,
      );
      final looking = phase == null || pose.stride == 0.0;
      runner(
          c,
          Offset(phase == null ? (other ? 217.0 : 88.0) : pose.x,
              other ? 145 : 151),
          other,
          pose.right,
          phase == null ? 0.0 : pose.stride,
          false,
          other ? companion ?? character : character,
          castFriend: other,
          lockPosition: true,
          expression: looking
              ? CampusSpriteExpression.smile
              : CampusSpriteExpression.calm,
          frontHand: looking ? const Offset(12, -23) : null,
          headTilt: looking ? -.13 : 0);
    }

    if (hasScenePartner) walk(true);
    walk(false);
  }

  void _drawOneWayBayRide(Canvas c) {
    final phase = sceneAmbientPhase;
    void rider(bool friend) {
      final travel = phase == null
          ? null
          : campusOneWayFormationPhase(
              timelineMilliseconds / 1000, friend ? 1 : 0,
              distance: 396, period: spriteLoopSeconds,
              minPixelSpacing: 74, speed: spriteMotionSpeed);
      if (travel != null && travel < 0) return;
      final pose = travel == null
          ? (x: friend ? 96.0 : 169.0, bend: 0.0, stride: 0.0, wheel: 0.0)
          : campusBayRidePose(travel);
      final x = pose.x, y = (friend ? 140.0 : 147.0) + pose.bend;
      if (x < -40 || x > 341) return;
      const steel = Color(0xff38545a);
      final frame = friend ? const Color(0xff77aaa3) : const Color(0xffd5965d);
      for (final dx in [-16.0, 16.0]) {
        oval(c, x + dx, y + 3, 21, 21, steel);
        oval(c, x + dx, y + 3, 18.3, 18.3, const Color(0xffbb927a));
        final w = pose.wheel;
        for (var s = 0; s < 4; s++) {
          final a = w + s * math.pi / 4;
          line(c, x + dx - 8 * math.cos(a), y + 3 - 8 * math.sin(a),
              x + dx + 8 * math.cos(a), y + 3 + 8 * math.sin(a), steel, .55);
        }
      }
      final seat = Offset(x - 2, y - 8);
      final crank = Offset(x + 1, y + 3);
      final angle = pose.wheel * .57 + .50;
      final arm = Offset(4.8 * math.cos(angle), 4.8 * math.sin(angle));
      final near = crank + arm, far = crank - arm;
      line(c, crank.dx, crank.dy, far.dx, far.dy, steel, 1.05);
      line(c, far.dx - 2.6, far.dy, far.dx + 2.6, far.dy, steel, 1);
      var grip = seat;
      runner(c, seat, friend, true, 0, false,
          friend ? companion ?? character : character,
          castFriend: friend,
          scale: .88,
          seated: true,
          pedalFeet: ((near - seat) / .88, (far - seat) / .88),
          lockPosition: true,
          frontHand: const Offset(12, -18),
          onGrip: (canvas, local) {
            grip = _scenePoint(canvas, local);
          },
          paintGroundShadow: false);
      line(c, x - 16, y + 3, x - 7, y - 12, frame, 2);
      line(c, x - 7, y - 12, x + 16, y + 3, frame, 2);
      line(c, x - 16, y + 3, x + 1, y + 3, frame, 2);
      line(c, x + 1, y + 3, x + 12, y - 15, frame, 2);
      line(c, x + 16, y + 3, x + 12, y - 15, frame, 2);
      line(c, x + 12, y - 15, grip.dx, grip.dy, steel, 1.5);
      line(c, crank.dx, crank.dy, near.dx, near.dy, steel, 1.15);
      line(c, near.dx - 2.8, near.dy, near.dx + 2.8, near.dy, steel, 1.1);
    }

    if (hasScenePartner) rider(true);
    rider(false);
  }

  void _drawPickupCabinetWithInset(Canvas c, double t) {
    // The live clock already accounts for repeated-encounter speed.
    final phase = sceneAmbientPhase != null
        ? (timelineMilliseconds % 3800) / 3800
        : timelineMilliseconds > 0
            ? (t / _resultStart).clamp(0.0, 1.0)
            : .55;
    final opening = phase < .46
        ? Curves.easeInOut.transform(((phase - .13) / .27).clamp(0.0, 1.0))
        : 1 -
            Curves.easeInOut.transform(((phase - .64) / .23).clamp(0.0, 1.0));
    // The reveal is the only expression beat. Reaching and closing don't
    // trigger a separate face, so the same character reads through the loop.
    final face = phase >= .40 && phase < .52
        ? CampusSpriteExpression.surprise
        : CampusSpriteExpression.calm;
    final night = sceneLighting == CampusSceneLighting.evening ||
        sceneLighting == CampusSceneLighting.midnight;
    final ink = night ? const Color(0xff283f50) : const Color(0xff33535b);
    final locker = night ? const Color(0xff527982) : const Color(0xff6d9c9e);
    final cream = night ? const Color(0xffdbceb8) : const Color(0xfff4e5c7);
    final lime = night ? const Color(0xff769a92) : const Color(0xff87aa80);

    // Both views share one hinged door. The bag is behind it at all times:
    // the panel reveals the existing bag instead of popping it into frame.
    void bay(Rect rect, {required bool inset}) {
      c.save();
      c.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(1)));
      c.translate(rect.left, rect.top);
      c.scale(rect.width / 85, rect.height / 42);
      box(c, 0, 0, 85, 42, 0, ink);
      box(c, 6, 4, 74, 32, 1, const Color(0xff768c89));
      box(c, 6, 34, 74, 7, 1, const Color(0xff95a59a));
      if (id != 'takeout_locker_empty') {
        outline(
            c,
            Path()
              ..moveTo(39, 19)
              ..quadraticBezierTo(49, 3, 59, 19),
            cream,
            1.5);
        box(c, 33, 17, 32, 19, 3, const Color(0xffdfbaa0));
        box(c, 40, 22, 17, 7, 1, const Color(0xffbb6a52));
        for (var i = 0; i < 3; i++) {
          dot(c, 43 + i * 5.0, 25.5, 1, const Color(0xfff6d18d));
        }
      }
      final edge = 85 * math.cos(opening * 1.46);
      final skew = opening * 5;
      fill(
          c,
          Path()
            ..moveTo(0, 0)
            ..lineTo(edge, skew)
            ..lineTo(edge, 42 - skew)
            ..lineTo(0, 42)
            ..close(),
          inset ? locker : cream);
      line(c, edge - 1, skew + 1, edge - 1, 41 - skew, ink, 1);
      final handle = edge * .83;
      line(c, handle, 17, handle, 25, ink, math.max(1.2, 3 - 1.7 * opening));
      c.restore();
    }

    box(c, 85, 74, 68, 63, 2, locker);
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 2; col++) {
        if (row == 1 && col == 1) continue;
        final x = 89.0 + 31 * col, y = 78.0 + 18 * row;
        box(c, x, y, 29, 16, 1, cream);
        box(c, x + 21, y + 7, 4, 1.5, .5, ink);
      }
    }
    box(c, 120, 95, 29, 17, 1, lime);
    bay(const Rect.fromLTWH(122, 97, 25, 13), inset: false);
    final reaching = math.sin(math.pi * opening);
    runner(c, const Offset(66, 146), false, true, 0, false, character,
        lockPosition: true,
        expression: face,
        frontHand: Offset(8 + 15 * reaching, -17 - 7 * reaching),
        headTilt: -.08 * opening);
    line(c, 151, 103, 174, 99, cream, 1.1);
    dot(c, 151, 103, 1.6, cream);
    box(c, 174, 67, 113, 66, 5, cream);
    box(c, 178, 71, 105, 58, 3, ink);
    bay(const Rect.fromLTWH(187, 79, 85, 42), inset: true);
  }

  void _drawAirDryShirt(Canvas c) {
    final moving = sceneAmbientPhase != null;
    final p = moving ? (timelineMilliseconds / 1700).clamp(0.0, 1.0) : 1.0;
    final loft = Curves.easeInOut.transform(p);
    final sway =
        moving ? 2 * math.sin((sceneAmbientPhase ?? 0) * math.pi * 2) : 0.0;
    final night = sceneLighting == CampusSceneLighting.midnight ||
        sceneLighting == CampusSceneLighting.evening;
    final glass = night ? const Color(0xff2d4255) : const Color(0xffa5c0be);
    final beam = night ? const Color(0xff75898d) : const Color(0xff547372);
    box(c, 0, 34, 300, 128, 0,
        night ? const Color(0xff566473) : const Color(0xffdce6e0));
    box(c, 16, 44, 269, 61, 2, glass);
    box(c, 0, 112, 300, 50, 0,
        night ? const Color(0xff55575f) : const Color(0xffb5aea0));
    for (final x in [20.0, 105.0, 196.0, 280.0]) {
      line(c, x, 44, x, 107, beam, 1);
      line(c, x, 112, x + 7, 147, const Color(0xffa0998c), .8);
    }
    line(c, 105, 78, 267, 78, beam, 1.3);
    line(c, 105, 78, 105, 148, beam, 1.7);
    line(c, 267, 78, 267, 148, beam, 1.7);
    box(c, 212, 78, 37, 28, 1.4, const Color(0xff91aca0));
    dot(c, 219, 79, 1.7, beam);
    dot(c, 242, 79, 1.7, beam);
    runner(c, const Offset(135, 147), false, true, 0, false, character,
        expression: p < .75
            ? CampusSpriteExpression.stern
            : CampusSpriteExpression.smile,
        frontHand: Offset(12 + 12 * loft, -18 - 39 * loft * (1 - loft)),
        rearHand: Offset(-4 + 15 * loft, -17 - 20 * loft * (1 - loft)));
    final x = 150 + 29 * loft, y = 116 - 38 * loft;
    c.save();
    c.translate(x, y);
    c.rotate(loft * sway * .015);
    line(c, 0, 0, 0, 5, beam, .9);
    outline(
        c,
        Path()
          ..moveTo(-14, 10)
          ..lineTo(0, 5)
          ..lineTo(14, 10),
        beam,
        1);
    fill(
        c,
        Path()
          ..moveTo(-10, 8)
          ..lineTo(-19, 15)
          ..lineTo(-14, 22)
          ..lineTo(-9, 19)
          ..lineTo(-9, 33)
          ..lineTo(9, 33)
          ..lineTo(9, 19)
          ..lineTo(14, 22)
          ..lineTo(19, 15)
          ..lineTo(10, 8)
          ..quadraticBezierTo(0, 15, -10, 8)
          ..close(),
        const Color(0xfff1e4cb));
    c.restore();
  }

  void _drawRoommateTurns(Canvas c) {
    const dark = CampusSceneLighting.midnight;
    _drawDormLoft(c, dark);
    final phase = sceneAmbientPhase ?? .6;
    final glance = phase > .43 && phase < .79;
    final typing = math.sin(phase * math.pi * 14) * 2;
    if (hasScenePartner) {
      _drawNappingActor(c, const Offset(106, 61),
          companionActor: true, scale: .55);
      box(c, 88, 62, 41, 5, 1.7, const Color(0xff879899));
      for (var i = 0; i < 2; i++) {
        final q = (phase + .42 * i) % 1;
        final shade = const Color(0xffffe1a7)
            .withValues(alpha: .7 * math.sin(q * math.pi));
        final x = 63 + i * 9.0, y = 55 - 14 * q;
        line(c, x, y, x + 5, y, shade, .9);
        line(c, x + 5, y, x, y + 4, shade, .9);
        line(c, x, y + 4, x + 5, y + 4, shade, .9);
      }
    }
    _drawEventChair(c, 110);
    runner(c, const Offset(111, 144), false, !glance, 0, false, character,
        seated: true,
        expression:
            glance ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
        headTilt: glance ? -.19 : .11,
        frontHand: glance ? const Offset(7, -19) : Offset(14, -20 + typing));
    box(c, 130, 112, 29, 15, 2, const Color(0xff3a4e60));
    box(c, 133, 114, 23, 10, 1, const Color(0xffb4cbc6));
    line(c, 135, 118, 154, 118, const Color(0xff739b93), 1);
    box(c, 129, 127, 32, 2, 1, const Color(0xffdbc9b2));
  }

  void _drawRegistrationSpinner(Canvas c) {
    final phase = sceneAmbientPhase ?? 0;
    const ink = Color(0xff354858);
    const mint = Color(0xff73a897);
    final p = math.sin((phase * 2 + .15) * math.pi);
    final think = phase > .38 && phase < .65;
    final face = switch (phase) {
      < .23 => CampusSpriteExpression.stern,
      < .40 => CampusSpriteExpression.squeeze,
      < .65 => CampusSpriteExpression.calm,
      < .86 => CampusSpriteExpression.stern,
      _ => CampusSpriteExpression.squeeze,
    };
    box(c, 106, 126, 104, 4, 1, const Color(0xffa87257));
    line(c, 111, 130, 111, 150, const Color(0xff795447), 2);
    line(c, 204, 130, 204, 150, const Color(0xff795447), 2);
    _drawEventChair(c, 98);
    box(c, 130, 90, 63, 34, 2, ink);
    box(c, 133, 93, 57, 28, 1, const Color(0xffe7f0ec));
    line(c, 139, 97, 183, 97, mint, 1.1);
    dot(c, 137, 95, 1, const Color(0xffcc927d));
    for (var i = 0; i < 10; i++) {
      final angle = (i / 10 + phase * 2) * 2 * math.pi;
      final alpha = .18 + i * .073;
      dot(c, 160 + 8 * math.cos(angle), 108 + 8 * math.sin(angle), 1.25,
          ink.withValues(alpha: alpha));
    }
    box(c, 128, 124, 68, 2, 1, ink);
    runner(c, const Offset(98, 148), false, true, 0, false, character,
        seated: true,
        expression: face,
        frontHand: think ? const Offset(6, -26) : Offset(10 + 8 * p.abs(), -17),
        headTilt: think ? .24 : .11,
        headShift: think ? 2 : .4);
    if (hasScenePartner) {
      final cheer = math.sin(phase * 4 * math.pi).abs();
      _drawEventChair(c, 224);
      runner(c, const Offset(224, 148), true, false, 0, true,
          companion ?? character,
          castFriend: true,
          seated: true,
          expression: CampusSpriteExpression.grin,
          frontHand: Offset(10, -24 - 2.5 * cheer));
      _drawTimedPropGlint(c, const Offset(204, 93), 3.2, mint);
    }
    if (phase > .20 && phase < .42) {
      line(c, 104, 100, 112, 92, const Color(0xffbe7d65), 1.25);
      line(c, 112, 102, 118, 98, const Color(0xffbe7d65), 1.25);
    }
  }
}
