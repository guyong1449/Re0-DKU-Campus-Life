part of 'campus_event_scene.dart';

extension _RelationshipStoryProps on _EventPainter {
  void _leadWhiteboardReview(Canvas c, double p) {
    const ink = Color(0xff596c72);
    _propBox(c, 88, 54, 124, 63, 1.7, const Color(0xff968f85));
    box(c, 91, 57, 118, 56, 1.1, const Color(0xffe8e7de));
    line(c, 148, 66, 148, 106, const Color(0xffc4bfab), .8);
    for (var row = 0; row < 4; row++) {
      final y = 67.0 + row * 8;
      line(c, 99, y, 127 + row * 2.0, y, ink, .9);
      line(c, 179, y + 3, 201, y + 3, ink, .75);
    }
    final rise = _cue(p, .18, .73);
    final graph = Path()
      ..moveTo(158, 100)
      ..lineTo(163, 96)
      ..lineTo(165, 99)
      ..lineTo(174, 99 - 15 * rise);
    outline(c, graph, const Color(0xffb58579), 1.25);
    const player = Offset(120, 146);
    runner(c, player, false, true, 0, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
    runner(c, const Offset(227, 151), true, false, 0, false,
        _partner,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.calm,
        headTilt: -.13 * rise);
  }

  void _comparePrinterPlots(Canvas c, double p) {
    const ink = Color(0xff5e6878);
    _storyWorktop(c, 114, 134, 80, const Color(0xffaa9581));
    _propBox(c, 119, 90, 69, 36, 2.8, const Color(0xffa1aba9));
    box(c, 123, 108, 60, 11, 1, ink);
    box(c, 122, 119, 64, 8, 1.1, const Color(0xff818b94));
    dot(c, 178, 101, 1.3, const Color(0xffd4d9b6));
    final printOut = _cue(p, .16, .70);
    c.save();
    c.clipRect(const Rect.fromLTRB(123, 114, 184, 137));
    for (final (i, x) in [127.0, 154.0].indexed) {
      final y = 97 + 20 * printOut + 3 * i;
      _propBox(c, x, y, 25, 16, 1, const Color(0xffece4cc));
      outline(
          c,
          Path()
            ..moveTo(x + 4, y + 4)
            ..lineTo(x + 4, y + 12)
            ..lineTo(x + 20, y + 12),
          ink,
          .6);
      outline(
          c,
          Path()
            ..moveTo(x + 5, y + 11)
            ..lineTo(x + 11, y + 8)
            ..lineTo(x + 19, y + (i == 0 ? 5 : 10)),
          const Color(0xffa8797e),
          .9);
    }
    c.restore();
    runner(c, const Offset(92, 150), false, true, 0, false, character,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        headTilt: .12,
        frontHand: CampusHandPose.hold);
    runner(c, const Offset(213, 149), true, false, 0, false,
        _partner,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
  }

  // ignore: unused_element
  void _graduationPhotoGap(Canvas c, double p) {
    for (var level = 0; level < 3; level++) {
      box(
          c,
          58 - 7.0 * level,
          112 + 11.0 * level,
          185 + 14.0 * level,
          11,
          .6,
          [
            const Color(0xffa5a39a),
            const Color(0xffb7b2a5),
            const Color(0xffc5baab)
          ][level]);
    }
    for (final (slot, x) in [89.0, 117.0, 217.0].indexed) {
      _drawCrowdMember(c, Offset(x, 128), slot,
          right: x < 160, scale: .65, cheerful: true);
    }
    final wave = math.sin(2 * math.pi * p);
    runner(c, const Offset(180, 132), true, false, 0, false,
        _partner,
        scale: .79,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.smile,
        frontHand: CampusHandPose.raise, handMotion: (wave + 1) / 2);
    final advance = _cue(_highlightProgress(.52), .43, .94);
    runner(
        c,
        Offset(44 + 103 * advance, 153 - 21 * advance),
        false,
        true,
        advance > 0 && advance < 1
            ? campusActorTravelStride(103 * advance, .79)
            : 0,
        false,
        character,
        scale: .79,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.smile);
  }

  void _clubFolder(Canvas c, double p, {required bool planning}) {
    const paper = Color(0xffede0c7);
    const cover = Color(0xffba9476);
    final move = _cue(p, .18, .77);
    _storyWorktop(c, 105, 133, 91, const Color(0xffac907a));
    if (planning) {
      _computerWindow(c, const Rect.fromLTWH(120, 87, 58, 36),
          const Color(0xff788893), chinese ? '下学期策划' : 'Next term planning');
      _propBox(c, 135, 101, 24, 14, 1, cover);
      box(c, 135, 98, 11, 5, .6, cover);
      dot(c, 162, 102, 1.8 + move, const Color(0xffa7b79a));
    } else {
      _propBox(c, 122, 123, 57, 7, 1, cover);
      box(c, 122, 120, 21, 6, .7, cover);
    }
    final floor = campusFloorFor(setting);
    runner(c, floor.frontRow(88), false, true, 0, false, character,
        scale: CampusActorDepth.mid.scale,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.chest);
    runner(c, floor.frontRow(207), true, false, 0, false,
        _partner,
        scale: CampusActorDepth.mid.scale,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.talk,
        frontHand: planning ? CampusHandPose.raise : CampusHandPose.hold,
        handMotion: move,
        heldProp: planning ? null : (canvas, grip) {
          final x = grip.dx - 2, y = grip.dy - 4;
          _propBox(canvas, x, y, 14, 10, .7, paper);
          for (var i = 0; i < 3; i++) {
            line(canvas, x + 2 + i % 2, y + 2.5 + i * 2.1,
                x + 11, y + 2.5 + i * 2.1, const Color(0xff9d8277), .55);
          }
        });
  }

  void _walkBeside(Canvas c, double p,
      {bool holdingHands = false,
      bool pushBike = false,
      bool lightPath = false}) {
    final live = sceneAmbientPhase != null && progress < _resultStart;
    final route = lightPath ? CampusTravelLoop.lampWalk : CampusTravelLoop.beside;
    const start = -83.0;
    final end = start + route.distance;
    final period = route.period(spriteLoopSeconds);
    final seconds = timelineMilliseconds / 1000;
    final local = seconds % route.cycleSeconds(spriteLoopSeconds,
        paired: hasScenePartner, speed: spriteMotionSpeed);
    final visibleCast = !live || local < period;
    final hero = campusWalkingRoutePose(local,
        period: period, route: CampusWalkingRoute.offscreenWrap,
        from: start, to: end, spriteScale: .87, paceVariation: route.pace);
    final mate = campusWalkingRoutePose(local,
        period: period, route: CampusWalkingRoute.offscreenWrap,
        from: start, to: end, spriteScale: .87, paceVariation: route.pace,
        gaitSlot: 1);
    final x = live ? hero.x : 85.0;
    final distance = live ? hero.x - start : 0.0;
    final player = Offset(x, 150);
    final friend = Offset(x + (holdingHands ? 20 : 40), holdingHands ? 147 : 148);
    if (lightPath) {
      for (final (i, x) in [70.0, 113.0, 168.0, 233.0, 279.0].indexed) {
        final height = 15.0 + i * 2.5;
        final lampP = sceneAmbientPhase == null && timelineMilliseconds == 0 ? .82 : (timelineMilliseconds / route.introMs).clamp(0.0, 1.0);
        final on = _cue(lampP, .12 + i * .12, .24 + i * .12);
        line(c, x, 115, x, 115 - height, const Color(0xff506174), 1.1);
        line(c, x, 115 - height, x + 4, 115 - height, const Color(0xff506174),
            1.1);
        oval(c, x + 4, 115 - height, 14 * on, 9 * on,
            const Color(0xffffcc89).withValues(alpha: .4 * on));
        dot(c, x + 4, 115 - height, 1.2,
            Color.lerp(const Color(0xff7c7f88), const Color(0xffffe0a1), on)!);
      }
    }
    if (!visibleCast) return;
    void bicycle(Canvas canvas, Offset grip) {
      const frame = Color(0xff72988f);
      const tyre = Color(0xff556776);
      final wheelY = grip.dy + 20;
      final back = Offset(grip.dx + 5, wheelY);
      final front = Offset(grip.dx + 31, wheelY);
      for (final x in [back.dx, front.dx]) {
        outline(canvas, Path()..addOval(Rect.fromCircle(
            center: Offset(x, wheelY), radius: 8.4)), tyre, 1.4);
        final angle = distance / 8.4 + x * .1;
        line(canvas, x - 6 * math.cos(angle), wheelY - 6 * math.sin(angle),
            x + 6 * math.cos(angle), wheelY + 6 * math.sin(angle), tyre, .7);
      }
      final seat = grip + const Offset(7, 8);
      final gear = grip + const Offset(17, 20);
      final fork = grip + const Offset(26, 8);
      line(canvas, back.dx, back.dy, seat.dx, seat.dy, frame, 1.4);
      line(canvas, seat.dx, seat.dy, gear.dx, gear.dy, frame, 1.4);
      line(canvas, gear.dx, gear.dy, back.dx, back.dy, frame, 1.4);
      line(canvas, seat.dx, seat.dy, fork.dx, fork.dy, frame, 1.4);
      line(canvas, fork.dx, fork.dy, front.dx, front.dy, frame, 1.4);
      line(canvas, fork.dx, fork.dy, grip.dx, grip.dy, frame, 1.4);
    }
    runner(c, friend, true, true, live ? mate.stride : 0, false, _partner,
        scale: .87, blocking: CampusActorBlocking.fixedMark, expression: CampusSpriteExpression.smile,
        rearHand: holdingHands ? CampusHandPose.desk : null,
        frontHand: pushBike ? CampusHandPose.hold : null,
        heldProp: pushBike ? bicycle : null);
    runner(c, player, false, true, live ? hero.stride : 0, false, character,
        scale: .87, blocking: CampusActorBlocking.fixedMark, expression: CampusSpriteExpression.smile,
        frontHand: holdingHands ? CampusHandPose.hold : null);
  }

  void _handOverCroissant(Canvas c, double p) {
    final step = _cue(_highlightProgress(.67), .05, .55);
    final take = _highlightProgress(.67) >= .58;
    final moving = 0 < step && step < 1;
    void bag(Canvas canvas, Offset grip) {
      box(canvas, grip.dx - 6, grip.dy + 1, 12, 12, .8,
          const Color(0xffd7ab82));
      outline(canvas, Path()..moveTo(grip.dx - 4, grip.dy + 1)
          ..quadraticBezierTo(grip.dx, grip.dy - 7, grip.dx + 4, grip.dy + 1),
          const Color(0xff9e765e), .9);
    }
    runner(c, Offset(105 + 24 * step, 151), false, true,
        moving ? campusActorTravelStride(24 * step, .89) : 0, false, character,
        scale: .89, blocking: CampusActorBlocking.fixedMark, expression: CampusSpriteExpression.smile,
        frontHand: CampusHandPose.hold, heldProp: take ? bag : null);
    runner(c, Offset(181 - 28 * step, 151), true, false,
        moving ? campusActorTravelStride(28 * step, .89) : 0, false,
        _partner, scale: .89, blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.smile,
        frontHand: CampusHandPose.hold, heldProp: take ? null : bag);
  }

  void _drawMilkTeaArrival(Canvas c, double p) {
    final wave = math.sin(p * math.pi * 2);
    runner(c, const Offset(106, 151), false, true, 0, false, character,
        scale: .88, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.raise, handMotion: .5 + .5 * wave,
        expression: CampusSpriteExpression.smile);
    if (hasScenePartner) {
      runner(c, const Offset(174, 150), true, false, 0, false,
          _partner, scale: .88, blocking: CampusActorBlocking.fixedMark,
          frontHand: CampusHandPose.chest, heldProp: (canvas, grip) {
        box(canvas, grip.dx - 3.2, grip.dy - 4.7, 6.6, 9.0, .9,
            const Color(0xffd4ae88));
        oval(canvas, grip.dx, grip.dy - 4.5, 6.6, 2.2, const Color(0xfff4e8cf));
        line(canvas, grip.dx + 1, grip.dy - 5, grip.dx + 2, grip.dy - 8,
            const Color(0xff89a09c), .8);
      });
    }
  }

  void _shareEarbuds(Canvas c, double p) {
    const player = Offset(126, 151), friend = Offset(169, 151);
    final sway = math.sin(p * 2 * math.pi);
    box(c, 100, 133, 94, 5, 1.2, const Color(0xff8f786c));
    line(c, 108, 138, 107, 152, const Color(0xff716b72), 1.6);
    line(c, 186, 138, 187, 152, const Color(0xff716b72), 1.6);
    runner(c, player, false, true, 0, false, character,
        scale: .90,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        seatSupport: _SeatSupport.builtIn,
        headTilt: .08 + .03 * sway);
    runner(c, friend, true, false, 0, false, _partner,
        scale: .90,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        seatSupport: _SeatSupport.builtIn,
        headTilt: .08 - .03 * sway,
        frontHand: CampusHandPose.desk);
    if (hasScenePartner) {
      final wire = Path()
        ..moveTo(137, 121)
        ..quadraticBezierTo(137, 130, 147, 139)
        ..quadraticBezierTo(157, 130, 158, 121);
      outline(c, wire, const Color(0xffebdcca), .9);
      dot(c, 137, 121, 1.3, const Color(0xfff1e8d8));
      dot(c, 158, 121, 1.3, const Color(0xfff1e8d8));
      _heldStoryPhone(c, const Offset(148, 141), angle: 1.15);
    }
  }
}
