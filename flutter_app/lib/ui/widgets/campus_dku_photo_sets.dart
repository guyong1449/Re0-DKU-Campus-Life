part of 'campus_event_scene.dart';

/// Reference-driven sets. These draw only scenery; the live event owns cast,
/// movement and animation phase.
extension _DkuReferenceSets on _EventPainter {
  void _drawDkuDaylightGlass(Canvas c, Rect pane) {
    c.drawRect(
      pane,
      Paint()
        ..shader = ui.Gradient.linear(
          pane.topLeft,
          pane.bottomLeft,
          const [Color(0xffabc8da), Color(0xff8daebf)],
        ),
    );
    c.save();
    c.clipRect(pane);
    fill(
      c,
      Path()
        ..moveTo(pane.left + pane.width * .28, pane.top)
        ..lineTo(pane.left + pane.width * .59, pane.top)
        ..lineTo(pane.left + pane.width * .26, pane.bottom)
        ..lineTo(pane.left + pane.width * .06, pane.bottom)
        ..close(),
      const Color(0x34ecf3f3),
    );
    c.restore();
  }

  void _dkuPhotoTrack(Canvas c) {
    final night = sceneLighting == CampusSceneLighting.midnight;
    final dusk = sceneLighting == CampusSceneLighting.evening;
    final isNightRun = night || dusk;
    final plaster = night
        ? const Color(0xff525f70)
        : dusk
            ? const Color(0xff647182)
            : const Color(0xffe5e6df);
    final track = night
        ? const Color(0xff6d484a)
        : dusk
            ? const Color(0xff7d5354)
            : const Color(0xffad7670);
    final stripes = isNightRun
        ? const Color(0xffe4d8cb)
        : const Color(0xfffbefde);
    const skyRect = Rect.fromLTWH(0, 34, 300, 82);
    c.drawRect(
      skyRect,
      Paint()
        ..shader = ui.Gradient.linear(
          skyRect.topLeft,
          skyRect.bottomLeft,
          night
              ? const [
                  Color(0xff121e34),
                  Color(0xff213452),
                  Color(0xff30486a),
                ]
              : dusk
                  ? const [
                      Color(0xff192742),
                      Color(0xff2b4062),
                      Color(0xff465978),
                    ]
                  : const [
                      Color(0xffa9c8dc),
                      Color(0xffcde0e8),
                    ],
          isNightRun ? const [0.0, 0.5, 1.0] : null,
        ),
    );
    if (isNightRun) {
      // Crescent moon and quiet stars in the upper night sky.
      c.drawCircle(
        const Offset(214, 51),
        18,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(214, 51),
            18,
            const [Color(0x48fff0c4), Color(0x00fff0c4)],
          ),
      );
      dot(c, 214, 51, 6.2, const Color(0xfffff2cc));
      dot(c, 217.2, 49.4, 5.4,
          night ? const Color(0xff182740) : const Color(0xff203250));
      for (final (sx, sy, sr) in const [
        (108.0, 41.0, .9),
        (132.0, 48.0, .75),
        (158.0, 40.0, 1.0),
        (178.0, 53.0, .7),
        (194.0, 43.0, .85),
        (238.0, 42.0, .95),
        (264.0, 47.0, .8),
        (284.0, 41.0, .9),
        (146.0, 62.0, .7),
        (274.0, 61.0, .75),
      ]) {
        dot(c, sx, sy, sr, const Color(0xd8fff5d8));
      }
      // Distant lakeside night water band on the right behind the track.
      const lakeRect = Rect.fromLTWH(138, 92, 162, 22);
      c.drawRect(
        lakeRect,
        Paint()
          ..shader = ui.Gradient.linear(
            lakeRect.topLeft,
            lakeRect.bottomLeft,
            night
                ? const [Color(0xff192c44), Color(0xff253e59)]
                : const [Color(0xff203650), Color(0xff2f4a67)],
          ),
      );
      // Soft moon and lamp reflections on the dark lake surface.
      for (var i = 0; i < 4; i++) {
        final ry = 95.5 + i * 3.8;
        final rw = 10.0 - i * 1.6;
        line(c, 214 - rw, ry, 214 + rw, ry, const Color(0x66ffeab6), .9);
      }
      for (final lx in const [178.0, 252.0]) {
        for (var i = 0; i < 3; i++) {
          final ry = 97.0 + i * 4.2;
          final rw = 8.0 - i * 1.5;
          line(c, lx - rw, ry, lx + rw, ry, const Color(0x55ffd88c), .95);
        }
      }
    }
    fill(c, Path()
      ..moveTo(0, 45)..lineTo(58, 50)..lineTo(146, 99)
      ..lineTo(146, 112)..lineTo(0, 122)..close(), plaster);
    for (var row = 0; row < 4; row++) {
      for (var i = 0; i < 7; i++) {
        final x = 5.0 + i * (15 - i * .55);
        final y = 56.0 + row * 11 + i * 3.6;
        final lit = (i == 1 && row == 1) ||
            (i == 2 && row.isEven) ||
            (i == 4 && row == 1) ||
            (i == 5 && row == 2);
        box(c, x, y, 8 - i * .55, 6 - i * .3, .5, isNightRun
            ? (lit ? const Color(0xffecc986) : const Color(0xff2d3b4e))
            : const Color(0xff728b96));
      }
    }
    box(c, 64, 68, 4, 43, 0,
        isNightRun ? const Color(0xff6b403e) : const Color(0xffa55c53));
    box(c, 0, 112, 300, 50, 0,
        night
            ? const Color(0xff2d3f38)
            : dusk
                ? const Color(0xff374d43)
                : const Color(0xff78916d));
    for (var i = 0; i < 11; i++) {
      final x = 96 + i * 19.0;
      oval(c, x, 105 + i % 2 * 2, 20, 13, isNightRun
          ? (i.isOdd ? const Color(0xff243732) : const Color(0xff30483f))
          : i.isOdd ? const Color(0xff587a62) : const Color(0xff779476));
    }
    Path laneEdge(double lane) {
      final path = Path()..moveTo(0, campusTrackLaneY(0, lane));
      for (var x = 6.0; x <= 300; x += 6) {
        path.lineTo(x, campusTrackLaneY(x, lane));
      }
      return path;
    }
    fill(c, laneEdge(0)..lineTo(300, 162)..lineTo(0, 162)..close(), track);
    for (var i = 0; i <= 4; i++) {
      outline(c, laneEdge(i.toDouble()), stripes, 1.05);
    }
    final posts = isNightRun ? const Color(0xff475966) : const Color(0xff72888d);
    for (final px in isNightRun ? const [178.0, 252.0] : const [252.0]) {
      final topY = px < 200 ? 66.0 : 59.0;
      line(c, px, 115, px, topY, posts, 1.3);
      box(c, px - 5, topY - 1, 10, 3.2, .5,
          isNightRun ? const Color(0xfffff0c4) : plaster);
      if (isNightRun) {
        // Warm streetlamp halo and gentle cone lighting the night track.
        c.drawCircle(
          Offset(px, topY + 1),
          24,
          Paint()
            ..shader = ui.Gradient.radial(
              Offset(px, topY + 1),
              24,
              const [Color(0x66ffe19a), Color(0x1effd37a), Color(0x00ffd37a)],
              const [0.0, 0.45, 1.0],
            ),
        );
        fill(
          c,
          Path()
            ..moveTo(px - 4, topY + 2)
            ..lineTo(px + 4, topY + 2)
            ..lineTo(px + 28, 146)
            ..lineTo(px - 28, 146)
            ..close(),
          const Color(0x1affe09c),
        );
        oval(c, px, 138, 54, 14, const Color(0x28ffe2a4));
      }
    }
  }

  void _dkuPhotoStadium(Canvas c) {
    const shadow = Color(0xff436558), paper = Color(0xffecede2);
    box(c, 0, 34, 300, 128, 0, const Color(0xffc4dbe5));
    for (var i = 0; i < 13; i++) {
      oval(c, i * 25.0, 73 - (i % 3) * 2.3, 20, 14,
          i.isOdd ? const Color(0xff7e9d7e) : const Color(0xff5e846b));
    }
    box(c, 0, 79, 300, 35, 0, shadow);
    for (var row = 0; row < 8; row++) {
      for (var col = 0; col < 51; col++) {
        final x = col * 6.0;
        box(
            c,
            x,
            79 + row * 3.4,
            4.8,
            2.05,
            .35,
            col >= 36
                ? const Color(0xff456f91)
                : col.isEven
                    ? const Color(0xff61926b)
                    : const Color(0xff558664));
      }
    }
    const letters = [
      ['1110', '1001', '1001', '1001', '1001', '1110'],
      ['1001', '1010', '1100', '1100', '1010', '1001'],
      ['1001', '1001', '1001', '1001', '1001', '0110'],
    ];
    for (var n = 0; n < letters.length; n++) {
      for (var y = 0; y < letters[n].length; y++) {
        final row = letters[n][y];
        for (var x = 0; x < row.length; x++) {
          if (row[x] == '1') {
            box(c, 57 + n * 67.0 + x * 6, 81 + y * 3.4, 4.8, 2.05, .35, paper);
          }
        }
      }
    }
    box(c, 0, 108, 300, 12, 0, const Color(0xffac6d63));
    box(c, 0, 120, 300, 42, 0, const Color(0xff7da269));
    for (var i = 0; i < 5; i++) {
      box(c, i * 65.0, 120, 32.5, 42, 0, const Color(0xff779b63));
    }
    line(c, 0, 134, 300, 134, paper, 1.0);
    line(c, 150, 120, 150, 161, paper, .8);
  }

  bool _drawDkuPhotoEvent(Canvas c, double t, String key) {
    final p = sceneAmbientPhase ?? t;
    const ink = Color(0xff354953);
    const paper = Color(0xfff8eee0);
    void actor(double x, double y, {bool peer = false, CampusHandPose? hand}) {
      runner(c, Offset(x, y), peer, !peer, 0, false,
          peer ? _partner : character,
          frontHand: hand,
          castFriend: peer,
          scale: .83,
          blocking: CampusActorBlocking.fixedMark,
          expression: spriteExpression(peer));
    }

    if (key == 'boothShift' || key == 'volunteer') {
      drawSetting(c, CampusSetting.atrium, t);
      _drawTimedEnvironment(c);
      for (final (x, y, tone) in [
        (35.0, 95.0, const Color(0xff688a83)),
        (215.0, 97.0, const Color(0xff9b756f)),
      ]) {
        oval(c, x + 21, y + 19, 49, 3, const Color(0x34715b4a));
        for (final dx in [2.0, 39.0]) {
          box(c, x + dx, y + 3, 1.7, 16, .3, ink);
        }
        box(c, x, y, 43, 4, .6, paper);
        box(c, x + 3, y + 4, 37, 7, .7, tone);
        box(c, x + 4, y - 3, 14, 3, .4, tone);
      }
      actor(159, 134, peer: true, hand: CampusHandPose.hold);
      oval(c, 155, 148, 85, 5, const Color(0x48715d49));
      box(c, 113, 117, 86, 5, .8, const Color(0xffb88863));
      for (final x in [117.0, 193.0]) {
        box(c, x, 121, 2.4, 27, .5, ink);
      }
      box(c, 118, 122, 76, 15, .5, const Color(0xff628678));
      _photoSign(c, 'JOIN US', 143, 125, 6, paper);
      for (final (x, tone) in [
        (122.0, const Color(0xffdfb67a)),
        (140.0, paper),
        (173.0, const Color(0xffb77768))
      ]) {
        box(c, x, 113, 13, 4, .5, tone);
      }
      line(c, 169, 117, 169, 107, ink, 1.05);
      box(c, 162, 104, 14, 8, .5, paper);
      oval(c, 221, 148, 33, 4, const Color(0x42715d49));
      box(c, 210, 94, 24, 51, 1, const Color(0xff5b6a69));
      box(c, 212, 96, 20, 45, .5, const Color(0xffecca8d));
      _photoSign(c, 'CLUB\nFAIR', 214, 102, 5, ink);
      for (var i = 0; i < 3; i++) {
        box(c, 215, 120.0 + i * 5, 13 - i * 2.0, 1, 0, ink);
      }
      line(c, 232, 129, 239, 147, ink, 1.7);
      actor(93, 152, hand: CampusHandPose.hold);
      _photoSparkles(c, const Offset(102, 113), p, power: .46);
      return true;
    }
    if (key == 'gradPhoto') {
      box(c, 0, 34, 300, 128, 0, const Color(0xffc8dce0));
      box(c, 0, 93, 300, 69, 0, const Color(0xff8fa875));
      fill(
          c,
          Path()
            ..moveTo(92, 99)
            ..lineTo(98, 41)
            ..lineTo(102, 41)
            ..lineTo(113, 99)
            ..close(),
          const Color(0xffb5af9d));
      for (var i = 0; i < 5; i++) {
        box(c, 8 + i * 17.0, 75 + (i % 2) * 5, 12, 21, .5,
            const Color(0xffa8bbc0));
      }
      box(c, 19, 86, 141, 24, 1.8, const Color(0xff2c629c));
      box(c, 17, 110, 145, 6, .5, const Color(0xff314f6d));
      _photoSign(c, 'COMMENCEMENT', 46, 92, 7, paper);
      for (var row = 0; row < 3; row++) {
        for (var n = 0; n < 9; n++) {
          final x = 13 + n * 13.5 - row * 2;
          final y = 119 + row * 8.0;
          box(c, x, y, 7, 3.2, .6, paper);
          box(c, x + 1, y + 3, 1, 3.2, .1, paper);
          box(c, x + 5, y + 3, 1, 3.2, .1, paper);
        }
      }
      for (var i = 3; i >= 0; i--) {
        final x = 176.0 + i * 24;
        final y = 62.0 - i * 4;
        box(c, x, y, 39, 78 - i * 5, .6, const Color(0xff23538c));
        box(c, x + 5, y + 4, 28, 66 - i * 4, .6,
            i == 0 ? paper : const Color(0xff477fbb));
        if (i == 0) {
          _photoSign(
              c, 'DUKE\nKUNSHAN', x + 8, y + 16, 5.5, const Color(0xff28558b));
          oval(c, x + 15, y + 49, 12, 15, const Color(0xff87b9d3));
        }
      }
      actor(159, 151, hand: CampusHandPose.chest);
      actor(199, 150, peer: true, hand: CampusHandPose.hold);
      final micro = campusSpriteAmbientOffset(
          phase: sceneAmbientPhase, companion: false, actorPoint: null);
      line(c, 169 + micro.dx, 132 + micro.dy, 174 + micro.dx, 123 + micro.dy,
          const Color(0xff527b61), 1.2);
      for (var i = 0; i < 3; i++) {
        dot(c, 171 + i * 3 + micro.dx, 124.0 - i % 2 + micro.dy, 2,
            i.isOdd ? const Color(0xffce947e) : const Color(0xffe5c17e));
      }
      _photoSparkles(c, const Offset(188, 105), p, power: .59);
      if (p > .62 && p < .70) {
        box(c, 0, 34, 300, 128, 0, const Color(0x36fff7e0));
      }
      return true;
    }

    if (key == 'visitorDay') {
      _dkuPhotoLotus(c);
      _drawTimedEnvironment(c);
      _drawTourWalk(c);
      return true;
    }
    if (key == 'paperSubmit' || key == 'paperDecision') {
      _drawPhotoPaperCelebration(c, t, p,
          waitingForDecision: key == 'paperDecision' && storyChoice == null,
          accepted: key == 'paperDecision' && storyChoice != null);
      return true;
    }
    _photoFireworks(c, p);
    actor(127, 150, hand: CampusHandPose.hold);
    actor(171, 150, peer: true, hand: CampusHandPose.chest);
    return true;
  }

  void _dkuPhotoWhiteRoom(Canvas c,
      {bool lockers = false, bool afterHours = false}) {
    final wall = afterHours ? const Color(0xff565d72) : const Color(0xfff0eee6);
    final desk = afterHours ? const Color(0xffa4acb5) : const Color(0xfff7f6ed);
    final frame = afterHours ? const Color(0xff778799) : const Color(0xffabb6b4);
    const blue = Color(0xff657e9a);
    box(c, 0, 34, 300, 128, 0, wall);
    _drawInteriorFloor(c, 105,
        afterHours ? const Color(0xff4a5064) : const Color(0xffb7b7ae),
        tiles: true);
    box(c, 0, 104, 300, 1.3, 0, frame);
    for (final x in [14.0, 112.0, 213.0]) {
      box(c, x, 36, 66, 2.5, .45,
          afterHours ? const Color(0xffeddbab) : const Color(0xfffffcf3));
    }
    if (lockers) {
      for (var i = 0; i < 11; i++) {
        final x = 8 + i * 17.0;
        box(c, x, 48, 16, 56, .55, const Color(0xff737f83));
        box(c, x + 1, 49, 14, 25, .6, const Color(0xff8b9597));
        box(c, x + 1, 76, 14, 26, .6, const Color(0xff8b9597));
        for (final y in [62.0, 88.0]) {
          line(c, x + 11, y, x + 11, y + 3, desk, .7);
        }
      }
    } else {
      box(c, 46, 47, 150, 44, .9, frame);
      box(c, 47, 48, 148, 42, .6, desk);
      box(c, 52, 88, 136, 2, .5, frame);
      for (var i = 0; i < 3; i++) {
        line(c, 62, 59.0 + i * 7, 93 + i * 7, 59.0 + i * 7,
            const Color(0xff869994), .85);
      }
    }
    box(c, 233, 49, 36, 56, .5, frame);
    box(c, 236, 52, 30, 53, .5,
        afterHours ? const Color(0xff404d64) : const Color(0xffd2d7d1));
    for (final (x, y) in [(38.0, 96.0), (114.0, 99.0), (205.0, 97.0)]) {
      oval(c, x + 29, y + 18, 61, 3, const Color(0x35685e54));
      for (final dx in [4.0, 54.0]) {
        box(c, x + dx, y + 2, 1.8, 16, .3, frame);
      }
      box(c, x, y, 59, 3.8, .7, desk);
      if (lockers) continue;
      for (final dx in [14.0, 39.0]) {
        final cx = x + dx;
        for (final foot in [1.0, 10.0]) {
          line(c, cx + foot, y + 14, cx + foot, y + 19, frame, 1.0);
        }
        box(c, cx, y + 5, 12, 10, 2, desk);
        box(c, cx + 2, y + 6, 8, 5, 1, blue);
        line(c, cx + 1, y + 13, cx + 11, y + 13, blue, 1.1);
      }
    }
  }

  bool _drawDkuOrientation(Canvas c, double t) {
    final p = sceneAmbientPhase ?? t;
    final wave = math.sin(p * 2 * math.pi);
    final travel = orientationTravel ?? 0.0;
    final playerWalking = travel.abs() > 0.001;
    const paper = CampusScenePalette.cuePaper, ink = CampusScenePalette.cueInk;
    void actor(double x, double y,
        {bool peer = false, int? member, CampusHandPose? hand, double stride = 0,
        void Function(Canvas, Offset)? heldProp, double handMotion = 0,
        ({double x, bool right, double stride})? walk}) {
      assert(hand != CampusHandPose.hold || heldProp != null,
          'Orientation handouts and maps must use the actor grip.');
      var drawX = walk?.x ?? x;
      var drawStride = walk?.stride ?? stride;
      var drawFacingRight = walk?.right ?? !peer;
      var drawHand = hand;
      if (walk == null && !peer && member == null && playerWalking) {
        if (travel < 0) {
          final u = (1.0 + travel).clamp(0.0, 1.0);
          drawX = ui.lerpDouble(-22.0, x, Curves.easeOutCubic.transform(u))!;
          drawStride = math.sin(u * math.pi * 6) * 0.95;
        } else {
          final u = travel.clamp(0.0, 1.0);
          drawX = ui.lerpDouble(x, 324.0, Curves.easeInCubic.transform(u))!;
          drawStride = math.sin(u * math.pi * 6) * 0.95;
        }
        drawFacingRight = true;
        drawHand = null;
      }
      runner(c, Offset(drawX, y), peer, drawFacingRight, drawStride, false,
          peer ? _partner : character,
          actorStyle: member == null
              ? null
              : campusPersonStyle(null, 'peer:orientation-member-$member'),
          frontHand: drawHand,
          handMotion: handMotion,
          heldProp: drawHand == null ? null : heldProp,
          castFriend: peer,
          scale: .8,
          routeWalking: walk != null,
          blocking: CampusActorBlocking.fixedMark,
          expression: spriteExpression(peer));
    }

    void board(double x, double y) {
      oval(c, x + 17, y + 45, 43, 4, const Color(0x46715d49));
      line(c, x + 2, y + 34, x - 1, y + 45, ink, 1.2);
      line(c, x + 32, y + 34, x + 35, y + 45, ink, 1.2);
      _propBox(c, x, y, 34, 36, 1, const Color(0xff98725e));
      box(c, x + 1.5, y + 1.5, 31, 33, .6, paper);
      line(c, x + 5, y + 10, x + 24, y + 10, const Color(0xff6b8f84), 1.4);
      for (var i = 0; i < 4; i++) {
        final xx = x + 7 + i * 6.0;
        final yy = y + 20 + (i % 2) * 5.0;
        dot(c, xx, yy, 2.4,
            i.isEven ? const Color(0xffcf926e) : const Color(0xff668d9d));
      }
    }

    switch (id) {
      case 'orientation:key':
        drawSetting(c, CampusSetting.garden, t);
        actor(92, 150, hand: CampusHandPose.hold, handMotion: (wave + 1) / 2,
            heldProp: (canvas, grip) {
          final x = grip.dx - 1, y = grip.dy - 8;
          _propBox(canvas, x, y, 16, 12, .65, paper);
          line(canvas, x + 7, y + 1, x + 7, y + 11, const Color(0xffbaab93), .7);
          line(canvas, x + 3, y + 8, x + 12, y + 4, const Color(0xff6a8c77), .8);
          dot(canvas, x + 4, y + 7, 1, const Color(0xffbc866d));
          dot(canvas, x + 12, y + 4, 1, const Color(0xffbc866d));
        });
        actor(125, 150, peer: true, hand: CampusHandPose.chest);
        actor(188, 150, member: 2, hand: CampusHandPose.raise);
        _propBox(c, 146, 110, 18, 18, 1, const Color(0xff657e72));
        box(c, 148, 112, 14, 11, .6, paper);
        dot(c, 155, 117, 2.5, const Color(0xffc18e66));
        line(c, 154, 128, 154, 142, ink, 1.1);
        _photoSparkles(c, const Offset(156, 107), p, power: .5);
      case 'orientation:class':
        _dkuPhotoWhiteRoom(c);
        actor(131, 150, peer: true, hand: CampusHandPose.hold,
            handMotion: (wave + 1) / 2, heldProp: (canvas, grip) {
          final x = grip.dx - 2, y = grip.dy - 3;
          _propBox(canvas, x, y, 14, 10, .8, paper);
          for (var n = 0; n < 3; n++) {
            line(canvas, x + 2, y + 2.5 + n * 2.2,
                x + 11 - (n.isOdd ? 2 : 0), y + 2.5 + n * 2.2, ink, .6);
          }
        });
        actor(92, 152, hand: CampusHandPose.chest);
        actor(188, 150, member: 2);
      case 'orientation:walk':
        _dkuPhotoLotus(c);
        void walkActor(double restX, double y, int slot,
            {bool peer = false, int? member}) {
          if (sceneAmbientPhase == null) {
            actor(restX, y,
                peer: peer, member: member,
                walk: (x: restX, right: true, stride: 0.0));
            return;
          }
          final walk = campusPavilionWalkPose(timelineMilliseconds / 1000, slot,
              speed: spriteMotionSpeed, castCount: hasScenePartner ? 3 : 1);
          if (walk == null) return;
          actor(restX, y, peer: peer, member: member, walk: walk);
        }

        if (hasScenePartner) walkActor(132, 145, 1, peer: true);
        walkActor(86, 151, 0);
        if (hasScenePartner) walkActor(178, 156, 2, member: 2);
      case 'orientation:poster':
        drawSetting(c, CampusSetting.atrium, t);
        board(143, 104);
        actor(126, 149, hand: CampusHandPose.chest);
        actor(192, 149, peer: true, hand: CampusHandPose.raise);
        actor(95, 150, member: 2);
      case 'orientation:show':
        _dkuPhotoCafeStage(c);
        _photoSparkles(c, const Offset(98, 93), p, power: .55);
        _photoSparkles(c, const Offset(201, 95), (p + .24) % 1, power: .55);
        _propBox(c, 73, 56, 154, 29, 1.5, const Color(0xff6f9cc4));
        _photoSign(c, 'TALENT SHOW', 108, 63, 12, paper);
        board(133, 85);
        for (var i = 0; i < 5; i++) {
          final y = 130 - 1.5 * math.sin(p * math.pi * 2 + i);
          if (i == 0) {
            actor(84, y);
          } else if (i == 1) {
            actor(111, y, peer: true);
          } else {
            actor(119 + i * 25.0, y, member: i);
          }
        }
        for (var i = 0; i < 10; i++) {
          oval(c, 16 + i * 31.0, 154 + (i % 2) * 3, 23, 15,
              const Color(0xff483f56));
        }
      case 'orientation:finale':
        _photoFireworks(c, p, campus: true);
        actor(98, 150);
        actor(122, 150, peer: true);
        for (var n = 0; n < 4; n++) {
          actor(149 + n * 26.0, 151 + (n % 2) * 2,
              member: n + 2);
        }
      default:
        return false;
    }
    return true;
  }

  void _dkuPhotoLotus(Canvas c) {
    final daylight = sceneLighting == CampusSceneLighting.daylight ||
        sceneLighting == CampusSceneLighting.morning;
    const sky = Rect.fromLTRB(0, 34, 300, 109);
    c.drawRect(
      sky,
      Paint()
        ..shader = ui.Gradient.linear(
          sky.topLeft,
          sky.bottomLeft,
          daylight
              ? const [Color(0xff9fb9c6), Color(0xffe3e8e2)]
              : const [Color(0xff7c92a4), Color(0xffd8cebe)],
        ),
    );
    final stone = daylight ? const Color(0xffe3e4dc) : const Color(0xffd4cec0);
    // The rectangular academic block sits behind the low pavilion, to its right.
    box(c, 148, 56, 152, 50, 0, stone);
    box(c, 224, 50, 76, 6, 0, stone);
    if (daylight) {
      _drawDkuDaylightGlass(c, const Rect.fromLTWH(156, 68, 131, 34));
    } else {
      box(c, 156, 68, 131, 34, .3, const Color(0xff657f8a));
    }
    box(c, 169, 60, 81, 6, .3,
        daylight ? const Color(0xffa9c0ca) : const Color(0xff849aa3));
    final mullion = daylight ? const Color(0xffdce6e6) : const Color(0xffbcc3ba);
    for (var col = 0; col < 10; col++) {
      final x = 158 + 12.9 * col;
      line(c, x, 68, x, 103, mullion, .6);
    }
    for (final y in [78.0, 90.0, 101.0]) {
      line(c, 155, y, 287, y, mullion, .6);
    }
    box(c, 156, 65, 132, 4, .15, stone);
    box(c, 256, 56, 9, 49, .3, const Color(0xffddd8c8));
    // The blue-grey roof is a level series of scoops aligned with the pavilion.
    const start = 2.0, spacing = 27.0;
    final hull = Path()..moveTo(start, 71);
    for (var i = 0; i < 5; i++) {
      final x = start + i * spacing;
      hull.quadraticBezierTo(x + spacing * .5, 88, x + spacing, 71);
    }
    final farRoof = Path()..moveTo(start, 66);
    for (var i = 0; i < 5; i++) {
      final x = start + i * spacing;
      farRoof.quadraticBezierTo(x + spacing * .5, 81, x + spacing, 66);
    }
    final body = Path()..addRect(const Rect.fromLTRB(5, 74, 136, 109));
    fill(c, body, const Color(0xff6a8280));
    c.save();
    c.clipPath(body);
    for (var i = 0; i < 13; i++) {
      final x = 6.0 + i * 10.5;
      line(c, x, 74, x, 109, const Color(0x88b4c4be), .55);
    }
    line(c, 5, 92, 136, 92, const Color(0x88c2cfca), .55);
    c.restore();
    outline(c, farRoof, const Color(0xff8c9c98), 2.4);
    for (var i = 0; i < 5; i++) {
      final x = start + spacing * (i + .5);
      final pillar = Path()
        ..moveTo(x - 1.8, 109)
        ..cubicTo(x - 1.8, 99, x - 6.0, 89, x - 11.8, 78)
        ..lineTo(x - 9.6, 77)
        ..quadraticBezierTo(x - 1.6, 87, x, 94)
        ..quadraticBezierTo(x + 1.6, 87, x + 9.6, 77)
        ..lineTo(x + 11.8, 78)
        ..cubicTo(x + 6.0, 89, x + 1.8, 99, x + 1.8, 109)
        ..close();
      fill(c, pillar, const Color(0xffe5e4d6));
    }
    outline(c, hull, const Color(0xff6b7d7c), 2.4);
    const pond = Rect.fromLTWH(0, 109, 300, 32);
    c.drawRect(
      pond,
      Paint()
        ..shader = ui.Gradient.linear(
          pond.topLeft,
          pond.bottomLeft,
          const [Color(0xff9bb5ae), Color(0xffb6cac2)],
        ),
    );
    for (var i = 0; i < 14; i++) {
      final x = (i * 61) % 285.0;
      final y = 112 + (i * 17) % 24.0;
      line(c, x, y, x + 9 + i % 6, y, const Color(0x66e6eee9), .6);
    }
    for (var i = 0; i < 26; i++) {
      final x = (i * 101 + 14) % 292.0;
      final y = 116 + (i * 13) % 22.0;
      final width = 3.6 + (y - 112) * .16;
      oval(
        c,
        x,
        y,
        width,
        width * .42,
        const [
          Color(0xff76947e),
          Color(0xff8ea890),
          Color(0xff9db39b),
        ][i % 3],
      );
      if (i % 6 == 0) {
        line(c, x, y, x + 0.8, y - 2.6, const Color(0xff748e78), .45);
        oval(c, x + 0.8, y - 3.1, 2.2, 1.9, const Color(0xffe7c5bc));
      }
    }
    box(c, 0, 141, 300, 21, 0, const Color(0xffd3c9b8));
    line(c, 0, 141, 300, 141, const Color(0xfff0eadc), 1.4);
  }

}
