part of 'campus_event_scene.dart';

extension _FeaturedFoodAndFairArt on _EventPainter {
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
    final p = sceneAmbientPhase == null ? .60 : phase % 1;
    void glint(Offset anchor, double age, double radius, Color color) {
      final alpha = CampusSceneCueTiming.opacity(age);
      if (alpha == 0) return;
      final drift = age / CampusSceneCueTiming.duration;
      _drawSceneGlint(c, anchor.dx + drift * 2, anchor.dy - drift * 7,
          radius, color.withValues(alpha: color.a * alpha));
    }
    final enter = Curves.easeInOutSine.transform(((p - .02) / .34).clamp(0.0, 1.0));
    final leave = Curves.easeInSine.transform(((p - .68) / .30).clamp(0.0, 1.0));
    final lift = _cue(p, .37, .50);
    final transfer = _cue(p, .50, .58);
    final hostReach = lift * (1 - _cue(p, .58, .71));
    final crouch = _cue(p, .31, .37) * (1 - lift);
    final volunteer = Offset(178, 138 + 8 * crouch - 3 * hostReach);
    final player = Offset(-27 + 165 * enter + 195 * leave, 153 - 7 * enter + 7 * leave);
    Offset? hostGrip;
    runner(c, volunteer, true, false, 0, false,
        _partner,
        blocking: CampusActorBlocking.fixedMark,
        scale: .88,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.smile,
        frontHand: CampusHandPose.hold, handMotion: hostReach,
        onWorldGrip: (grip) => hostGrip = grip);
    // The booth face occludes the tray while the host lifts it. At the
    // handoff the entire tray is above the lip, so the layer can change.
    void trayAt(Offset center) =>
        _bistroPlate(c, center, .75, const Color(0xffdfa877), pieces: 4);
    final hostPlate = hostGrip?.translate(-10, -1.4);
    if (p > .37 && p < .50 && hostPlate != null) trayAt(hostPlate);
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
    final reach = _cue(p, .43, .53) * (1 - _cue(p, .59, .67));
    late Offset playerGrip;
    runner(c, player, false, true,
        walk ? campusActorTravelStride((player.dx + 27) * .62, .89) * .7 : 0,
        false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .89,
        expression: CampusSpriteExpression.smile,
        frontHand: hasScenePartner && p > .43
            ? CampusHandPose.hold
            : null,
        handMotion: reach,
        onWorldGrip: (grip) => playerGrip = grip);
    if (hostPlate != null && p >= .50) {
      final plate = Offset.lerp(hostPlate, playerGrip.translate(10, -1.4), transfer)!;
      trayAt(plate);
      if (sceneAmbientPhase != null) {
        final age = (p - .53) * spriteLoopSeconds;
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
      glint(const Offset(74, 56), p * spriteLoopSeconds - .85, 2.2,
          const Color(0xbaf9e8c9));
      glint(const Offset(225, 62), p * spriteLoopSeconds - 1.72, 2.2,
          const Color(0xbaf9e8c9));
    }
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
          authoredBackground: true);
    }
    runner(c, const Offset(77, 150), false, true, 0, false, character,
        scale: .85, seated: true, blocking: CampusActorBlocking.fixedMark, food: _HeldFood.chopsticks,
        bite: _biteBetween(p, .17, .68));
  }

  void _delegatePlacards(Canvas c, double phase) {
    // Suppress the generic floating present-activity glint/arc in the center.
    _activityAccentPainted = true;
    const paper = Color(0xffecd9b5);
    const stem = Color(0xff7d6d5d);
    double liftFor(int slot) {
      final wave = math.sin((phase - slot * .07) * 2 * math.pi);
      return Curves.easeOut.transform(wave.clamp(0.0, 1.0)) * .65;
    }

    void placardAtGrip(
        Canvas canvas, Offset hand, String label, bool right, Color stock) {
      canvas.save();
      // Connect the placard directly to the hand with a short stem so it
      // never appears detached or floating, and unmirror text when facing left.
      line(canvas, hand.dx, hand.dy, hand.dx + 2, hand.dy - 7, stem, 1.4);
      canvas.translate(hand.dx + 3, hand.dy - 10);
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
        _partner,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        scale: CampusActorDepth.mid.scale,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.raise, handMotion: liftFor(1),
        heldProp: (canvas, hand) => placardAtGrip(canvas, hand, 'MEX', false, paper));
  }
}
