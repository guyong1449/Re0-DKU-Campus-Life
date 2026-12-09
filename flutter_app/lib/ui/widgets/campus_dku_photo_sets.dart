part of 'campus_event_scene.dart';

/// Reference-driven sets. These draw only scenery; the live event owns cast,
/// movement, animation phase and reduced-motion behavior.
extension _DkuReferenceSets on _EventPainter {
  void _dkuPhotoTrack(Canvas c) {
    final night = sceneLighting == CampusSceneLighting.midnight;
    final dusk = sceneLighting == CampusSceneLighting.evening;
    final sky = night ? const Color(0xff263854)
        : dusk ? const Color(0xffdba88e) : const Color(0xffb7d0df);
    final plaster = night ? const Color(0xff929697) : const Color(0xffe5e6df);
    final track = night ? const Color(0xff996763) : const Color(0xffad7670);
    final stripes = night ? const Color(0xffe8d9cd) : const Color(0xfffbefde);
    box(c, 0, 34, 300, 128, 0, sky);
    fill(c, Path()
      ..moveTo(0, 45)..lineTo(58, 50)..lineTo(146, 99)
      ..lineTo(146, 112)..lineTo(0, 122)..close(), plaster);
    for (var row = 0; row < 4; row++) {
      for (var i = 0; i < 7; i++) {
        final x = 5.0 + i * (15 - i * .55);
        final y = 56.0 + row * 11 + i * 3.6;
        box(c, x, y, 8 - i * .55, 6 - i * .3, .5, night
            ? (i == 2 && row.isEven ? const Color(0xffd5b781) : const Color(0xff586779))
            : const Color(0xff728b96));
      }
    }
    box(c, 64, 68, 4, 43, 0, const Color(0xffa55c53));
    box(c, 0, 112, 300, 50, 0,
        night ? const Color(0xff4c5b4b) : const Color(0xff78916d));
    for (var i = 0; i < 11; i++) {
      final x = 96 + i * 19.0;
      oval(c, x, 105 + i % 2 * 2, 20, 13, night
          ? const Color(0xff45584e)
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
    const posts = Color(0xff72888d);
    line(c, 252, 115, 252, 59, posts, 1.2);
    box(c, 247, 58, 10, 3.2, .5,
        night ? const Color(0xffddd6b9) : plaster);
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

  bool _drawDkuPhotoEvent(Canvas c, double t) {
    const photoEvents = {
      'boothShift',
      'volunteer',
      'gradPhoto',
      'baySpringFireworks',
      'paperSubmit',
      'paperDecision',
      'visitorDay'
    };
    final key = photoEvents.contains(id) ? id : source;
    if (!photoEvents.contains(key)) return false;
    final p = sceneAmbientPhase ?? t;
    const ink = Color(0xff354953);
    const paper = Color(0xfff8eee0);
    void actor(double x, double y, {bool peer = false, CampusHandPose? hand}) {
      runner(c, Offset(x, y), peer, !peer, 0, false,
          peer ? companion ?? character : character,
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
    if (!id.startsWith('orientation:')) return false;
    final p = sceneAmbientPhase ?? t;
    final wave = math.sin(p * 2 * math.pi);
    final travel = orientationTravel ?? 0.0;
    final playerWalking = travel.abs() > 0.001;
    const paper = CampusScenePalette.cuePaper, ink = CampusScenePalette.cueInk;
    void actor(double x, double y,
        {bool peer = false, int? member, CampusHandPose? hand, double stride = 0,
        void Function(Canvas, Offset)? heldProp, double handMotion = 0,
        bool? facingRight, bool applyPageTravel = true}) {
      assert(hand != CampusHandPose.hold || heldProp != null,
          'Orientation handouts and maps must use the actor grip.');
      var drawX = x;
      var drawStride = stride;
      var drawFacingRight = facingRight ?? !peer;
      var drawHand = hand;
      if (applyPageTravel && !peer && member == null && playerWalking) {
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
          peer ? companion ?? character : character,
          actorStyle: member == null
              ? null
              : campusPersonStyle(null, 'peer:orientation-member-$member'),
          frontHand: drawHand,
          handMotion: handMotion,
          heldProp: drawHand == null ? null : heldProp,
          castFriend: peer,
          scale: .8,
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
                peer: peer, member: member, facingRight: true,
                applyPageTravel: false);
            return;
          }
          final walk = campusPavilionWalkPose(timelineMilliseconds / 1000, slot,
              speed: spriteMotionSpeed, castCount: hasScenePartner ? 3 : 1);
          if (walk == null) return;
          actor(walk.x, y,
              peer: peer, member: member, stride: walk.stride,
              facingRight: walk.right, applyPageTravel: false);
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
    const sky = Rect.fromLTRB(0, 34, 300, 108);
    c.drawRect(
        sky,
        Paint()
          ..shader = ui.Gradient.linear(sky.topLeft, sky.bottomLeft,
              const [Color(0xff8cabb9), Color(0xffdbe0d7)]));
    const glass = Color(0xff415d62), stone = Color(0xffc9c5af);
    // The rectangular academic block sits behind the low pavilion, to its right.
    fill(
        c,
        Path()
          ..moveTo(147, 74)
          ..lineTo(147, 62)
          ..lineTo(239, 49)
          ..lineTo(298, 54)
          ..lineTo(300, 106)
          ..lineTo(148, 106)
          ..close(),
        stone);
    box(c, 156, 68, 131, 34, .3, glass);
    box(c, 169, 61, 81, 6, .3, const Color(0xff69838a));
    for (var col = 0; col < 10; col++) {
      final x = 158 + 12.9 * col;
      line(c, x, 68, x, 103, const Color(0xffa7b0a5), .65);
    }
    for (final y in [78.0, 90.0, 101.0]) {
      line(c, 155, y, 287, y, const Color(0xff949e94), .65);
    }
    box(c, 156, 65, 132, 4, .15, stone);
    box(c, 256, 55, 9, 50, .3, const Color(0xffd5d0bc));
    // The blue-grey roof is a series of scoops, not disconnected triangles.
    final hull = Path()..moveTo(7, 70);
    const start = 7.0, spacing = 34.0;
    for (var i = 0; i < 5; i++) {
      final x = start + i * spacing;
      hull.quadraticBezierTo(
          x + spacing * .48, 88, x + spacing, 71.5 + i * .42);
    }
    final farRoof = Path()..moveTo(9, 65);
    for (var i = 0; i < 5; i++) {
      final x = start + i * spacing;
      farRoof.quadraticBezierTo(
          x + spacing * .52, 81, x + spacing, 66.5 + i * .42);
    }
    final body = Path()
      ..moveTo(13, 73)
      ..lineTo(176, 78)
      ..lineTo(177, 109)
      ..lineTo(12, 109)
      ..close();
    fill(c, body, const Color(0xff3f5a56));
    c.save();
    c.clipPath(body);
    for (var i = 0; i < 16; i++) {
      final x = 13.0 + i * 11;
      line(c, x, 74, x, 110, const Color(0xff76918b), .62);
    }
    line(c, 12, 93, 178, 93, const Color(0xff8ba19a), .62);
    c.restore();
    outline(c, farRoof, const Color(0xff71817d), 3.1);
    for (var i = 0; i < 5; i++) {
      final x = start + spacing * (i + .5);
      final pillar = Path()
        ..moveTo(x - 2, 109)
        ..cubicTo(x - 1, 95, x - 7, 88, x - 14, 79)
        ..lineTo(x - 11, 78)
        ..quadraticBezierTo(x, 87, x + .4, 94)
        ..quadraticBezierTo(x + 3, 88, x + 14, 78)
        ..lineTo(x + 17, 79)
        ..cubicTo(x + 8, 90, x + 3, 101, x + 3, 109)
        ..close();
      fill(c, pillar, const Color(0xffdcdcc7));
    }
    outline(c, hull, const Color(0xff4d5d5c), 3);
    box(c, 0, 109, 300, 32, 0, const Color(0xff789b90));
    for (var i = 0; i < 20; i++) {
      final x = (i * 61) % 293.0;
      final y = 111 + (i * 17) % 26.0;
      line(c, x, y, x + 7 + i % 6, y, const Color(0x779ac4b9), .6);
    }
    for (var i = 0; i < 82; i++) {
      final x = (i * 101) % 299.0;
      final y = 115 + (i * 13) % 25.0;
      final width = 2.9 + (y - 110) * .18;
      oval(
          c,
          x,
          y,
          width,
          width * .43,
          const [
            Color(0xff487957),
            Color(0xff799667),
            Color(0xff688458)
          ][i % 3]);
      if (i % 11 == 0) {
        line(c, x, y, x + 1, y - 3, const Color(0xff658054), .45);
        oval(c, x + 1, y - 3.5, 2.3, 2.1, const Color(0xffdba99f));
      }
    }
    box(c, 0, 141, 300, 21, 0, const Color(0xffb7ac96));
    line(c, 0, 141, 300, 141, const Color(0xffe6decd), 1.7);
  }

  void _photoFireworks(Canvas c, double p, {bool campus = false}) {
    const sky = Rect.fromLTWH(0, 34, 300, 85);
    c.drawRect(
        sky,
        Paint()
          ..shader = ui.Gradient.linear(sky.topLeft, sky.bottomLeft,
              const [Color(0xff151e36), Color(0xff52526c)]));
    box(c, 0, 110, 300, 52, 0,
        campus ? const Color(0xff3c5242) : const Color(0xff2f4a59));
    for (var i = 0; i < 13; i++) {
      final x = 8.0 + i * 24;
      oval(c, x, 102 + (i % 3) * 2, 32, 22,
          i.isOdd ? const Color(0xff24382f) : const Color(0xff344a36));
    }
    for (var i = 0; !campus && i < 14; i++) {
      final x = i * 23.0 + 2;
      final y = 116 + (i * 5) % 14.0;
      line(c, x, y, x + 12, y, const Color(0x466f9b9c), .7);
    }
    for (final (x, y, shift, tone) in [
      (82.0, 72.0, .05, const Color(0xffffdf9c)),
      (165.0, 60.0, .39, const Color(0xffefbbad)),
      (233.0, 79.0, .71, const Color(0xffebd69f)),
    ]) {
      final q = (p + shift) % 1;
      if (q < .18) {
        final point = 105 - (105 - y) * q / .18;
        line(c, x, point + 6, x, point, tone.withAlpha(115), .65);
        dot(c, x, point, .85, tone);
        continue;
      }
      final bloom = (q - .18) / .82;
      final radius = 5 + 24 * Curves.easeOut.transform(bloom);
      final alpha = ((1 - bloom) * 235).round();
      for (var n = 0; n < 18; n++) {
        final a = n * math.pi / 9;
        final length = radius * (n.isEven ? 1 : .76);
        final x1 = x + math.cos(a) * length;
        final y1 = y + math.sin(a) * length + 6 * bloom * bloom;
        dot(c, x1, y1, n.isEven ? 1 : .65, tone.withAlpha(alpha));
        line(c, x1, y1, x1 - math.cos(a) * 3, y1 - math.sin(a) * 3,
            tone.withAlpha(alpha ~/ 2), .65);
      }
      oval(c, x, 120 + shift * 12, radius * 1.7, 1.9,
          tone.withAlpha(alpha ~/ 5));
    }
    fill(
        c,
        Path()
          ..moveTo(0, 142)
          ..quadraticBezierTo(148, 125, 300, 151)
          ..lineTo(300, 162)
          ..lineTo(0, 162)
          ..close(),
        campus ? const Color(0xff8b8673) : const Color(0xff7b6453));
    if (!campus) {
      const planks = Color(0xffa38264), seam = Color(0xff473d38);
      box(c, 0, 137, 300, 25, 0, const Color(0xff8e7157));
      for (var row = 0; row < 5; row++) {
        final y = 138 + row * 4.9;
        line(c, 0, y, 300, y, row.isOdd ? planks : seam, .8);
        for (var col = 0; col < 8; col++) {
          final x = col * 44.0 + (row.isOdd ? 23 : 0);
          line(c, x, y, x + 1.8, y + 4.9, seam, .55);
        }
      }
      for (final x in [12.0, 70.0, 229.0, 285.0]) {
        box(c, x, 113, 3, 27, .6, seam);
        box(c, x - .7, 113, 4.4, 2.2, .6, planks);
      }
      for (final (x1, x2) in [(12.0, 72.0), (229.0, 288.0)]) {
        line(c, x1, 117, x2, 117, planks, 1.8);
        line(c, x1, 128, x2, 128, planks, 1.3);
      }
    }
  }

  bool _drawCourseFieldTrip(Canvas c, double t) {
    const trips = {'fieldTripWanxiang', 'fieldTripFilmArchive',
      'fieldTripYipuGarden', 'fieldTripMuseumOfWu'};
    final key = trips.contains(id) ? id : source;
    if (!trips.contains(key)) return false;
    final phase = sceneAmbientPhase;
    final seconds = timelineMilliseconds / 1000;
    final departing = phase != null && progress < _resultStart && seconds < 3.75;
    if (departing) {
      drawSetting(c, CampusSetting.campusGate, t);
      final count = hasScenePartner ? 5 : 1;
      for (var i = 0; i < count; i++) {
        final player = i == 2 || count == 1;
        final friend = i == 1;
        final slot = count == 1 ? 0 : switch (i) {
          2 => 0, 1 => 1, 0 => 2, 3 => 3, _ => 4,
        };
        final step = ((castSeconds(slot) - .10) / 1.18).clamp(0.0, 1.0);
        final dx = 37 * Curves.easeInOut.transform(step);
        final stride = .76 * math.sin(dx * .39) * math.sin(step * math.pi);
        runner(c, Offset(34 + i * 33.0 + dx, 151.0 - i % 2 * 7),
            friend, true, stride, false,
            friend ? companion ?? character : character,
            actorStyle: player || friend
                ? null : campusPersonStyle(null, 'npc:trip-group-$i'),
            castFriend: friend, blocking: CampusActorBlocking.fixedMark, scale: .69);
      }
      // A short fade cuts from the rendezvous to the real venue.
      if (seconds > 3.43) {
        box(c, 0, 34, 300, 128, 0, const Color(0xffece4d5)
            .withValues(alpha: ((seconds - 3.43) / .32).clamp(0.0, 1.0)));
      }
      return true;
    }
    drawSetting(c, setting, t);
    _drawTimedEnvironment(c);
    void student(double x, double y, int index, {bool sit = false, bool? right,
        CampusHandPose? hand}) {
      if (index > 0 && !hasScenePartner) return;
      final peer = index == 1;
      runner(c, Offset(x, y), peer, right ?? x < 150, 0, false,
          peer ? companion ?? character : character,
          actorStyle: index < 2 ? null : campusPersonStyle(null, 'npc:trip-group-$index'),
          seated: sit, scale: index < 2 ? .78 : .60, blocking: CampusActorBlocking.fixedMark,
          castFriend: peer, frontHand: hand);
    }
    if (key == 'fieldTripWanxiang') {
      // Two students compare the actual receipts on a demo desk.
      student(92, 146, 0, sit: true, right: true,
          hand: CampusHandPose.desk);
      student(204, 146, 1, sit: true, right: false,
          hand: CampusHandPose.desk);
      box(c, 103, 120, 92, 6, 1.2, const Color(0xffe9e4d6));
      for (final x in [107.0, 190.0]) {
        line(c, x, 126, x, 144, const Color(0xff8c9a99), 1.8);
      }
      for (final (x, mark) in [
        (128.0, const Color(0xff518e7b)),
        (159.0, const Color(0xffba8d66)),
      ]) {
        box(c, x, 111, 13, 12, 1, const Color(0xfffbfaf6));
        line(c, x + 2, 114, x + 10, 114, mark, .9);
        line(c, x + 2, 117, x + 9, 117, const Color(0xff7d8c89), .65);
        line(c, x + 2, 120, x + 8, 120, const Color(0xff7d8c89), .65);
      }
    } else if (key == 'fieldTripFilmArchive') {
      for (final (x, y) in [
        (52.0, 126.0), (236.0, 126.0), (91.0, 151.0),
        (150.0, 151.0), (210.0, 152.0),
      ]) {
        box(c, x - 11, y - 19, 21, 15, 2, const Color(0xff686c7c));
        box(c, x - 12, y - 5, 23, 4, 1, const Color(0xff8b8a93));
        line(c, x - 8, y - 1, x - 8, y + 2, const Color(0xff3b464e), 1.5);
      }
      student(52, 126, 2, sit: true, right: true);
      student(236, 126, 3, sit: true, right: false);
      student(91, 151, 0, sit: true, right: true);
      student(150, 151, 1, sit: true, right: false,
          hand: CampusHandPose.desk);
      student(210, 152, 4, sit: true, right: false);
    } else if (key == 'fieldTripYipuGarden') {
      // Rendezvous stays one-shot. At the garden, the group walks the path.
      _drawTourWalk(c, startSeconds: 3.75, playerProp: (canvas, grip) {
        box(canvas, grip.dx - 2, grip.dy - 2, 8, 4, 1, const Color(0xff5e777e));
        dot(canvas, grip.dx + 4, grip.dy, 1.1, const Color(0xffc5dfe2));
      });
    } else {
      student(67, 142, 2, right: true);
      student(239, 143, 3, right: false);
      student(103, 150, 0, right: true);
      student(194, 150, 1, right: false, hand: CampusHandPose.chest);
      box(c, 128, 122, 43, 23, 2, const Color(0xffb8a893));
      box(c, 130, 96, 39, 26, 1, const Color(0x8eb4cfd0));
      oval(c, 149, 117, 23, 4, const Color(0xfff0e5d2));
      oval(c, 149, 110, 13, 11, const Color(0xffa88463));
      oval(c, 149, 105, 8, 3, const Color(0xff805f4e));
      box(c, 155, 128, 12, 5, 1, const Color(0xfff3efe7));
    }
    return true;
  }

  bool _drawPhotoAcademicEvent(Canvas c, double t) {
    const photoAcademic = {'ballroomConference', 'cctTheaterTalk', 'srsPoster'};
    final key = photoAcademic.contains(id) ? id : source;
    if (!photoAcademic.contains(key)) return false;
    final p = sceneAmbientPhase ?? t;
    const paper = Color(0xfff7eee0), sea = Color(0xff809e99);
    const ink = Color(0xff415260);
    void people(double x, double y, int index,
        {bool seated = true, bool peer = false}) {
      runner(c, Offset(x, y), peer, x < 150, 0, false,
          peer ? companion ?? character : character,
          actorStyle: index < 2
              ? null
              : campusPersonStyle(null, 'npc:conference-$index'),
          scale: (index < 2
              ? .77
              : y < 124
                  ? .45
                  : .60),
          seated: seated,
          blocking: CampusActorBlocking.fixedMark,
          castFriend: peer,
          frontHand: CampusHandPose.desk);
    }

    if (key == 'srsPoster') {
      drawSetting(c, CampusSetting.posterHall, t);
      _dkuResearchPoster(c, 114, 48, 69, 92, variant: 1, label: 'SRS  |  DKU');
      people(96, 151, 0, seated: false);
      people(205, 151, 1, seated: false, peer: true);
      final q = .5 + .5 * math.sin(p * math.pi * 2);
      final pointer = Offset(141 + q * 15, 110 - q * 10);
      dot(c, pointer.dx, pointer.dy, 1.6, const Color(0xff577ea6));
      return true;
    }
    if (key == 'cctTheaterTalk') {
      box(c, 0, 34, 300, 128, 0, const Color(0xff53515a));
      box(c, 16, 43, 268, 51, 1, const Color(0xff91755f));
      box(c, 78, 47, 143, 36, 1, paper);
      for (var i = 0; i < 5; i++) {
        box(c, 156 + i * 8.0, 77 - (i + 2) * 3.0, 5, (i + 2) * 3.0, .5, sea);
      }
      for (var i = 0; i < 3; i++) {
        line(c, 93, 59.0 + i * 6.0, 140 - i * 3.0, 59.0 + i * 6.0, ink, .85);
      }
      box(c, 17, 86, 266, 15, 0, const Color(0xff49434a));
      for (final px in [91.0, 118.0, 181.0, 206.0]) {
        line(c, px, 94, px, 98, ink, 1);
        oval(c, px, 93, 11, 3, const Color(0xffdfb878));
      }
      people(146, 99, 9, seated: false);
      for (var row = 0; row < 4; row++) {
        final y = 111 + row * 13.0;
        box(c, 0, y - 4, 300, 7, 0, const Color(0xff77717a));
        line(c, 0, y + 3, 300, y + 3, const Color(0xff403c4c), .8);
        for (var col = 0; col < 10; col++) {
          if (col == 4 || col == 5) continue;
          final x = 17 + col * 29.0;
          box(c, x - 6, y - 6, 14, 10, 1.7, const Color(0xff444e65));
          if ((col + row) % 4 != 0) {
            final first = row == 2 && col == 6;
            final friend = row == 2 && col == 7;
            people(
                x,
                y + 5,
                first
                    ? 0
                    : friend
                        ? 1
                        : 10 + row * 10 + col,
                peer: friend);
          }
        }
      }
      return true;
    }
    box(c, 0, 34, 300, 128, 0, const Color(0xffc6a273));
    _drawInteriorFloor(c, 106, const Color(0xff8e9389), tiles: true);
    for (var i = 0; i < 8; i++) {
      final x = i * 39.0;
      box(c, x, 40, 32, 49, .5,
          i.isOdd ? const Color(0xffc29f70) : const Color(0xffaf926e));
      line(c, x, 40, x + 32, 40, paper, 2);
      line(c, x + 16, 41, x + 16, 89, paper, 1);
    }
    // Original AB layout: central blue screen, narrow poster banks,
    // two side tables behind the player table. Keep the centre readable.
    box(c, 74, 46, 152, 33, 1.4, const Color(0xff315f7f));
    _photoSign(c, 'ACADEMIC CONFERENCE', 101, 57, 8, paper);
    for (var i = 0; i < 6; i++) {
      final x = i < 3 ? 5 + i * 22.0 : 227 + (i - 3) * 23.0;
      final accent = [sea, const Color(0xffc19476), const Color(0xff7d99ad)][i % 3];
      box(c, x, 78, 19, 26, .5, paper);
      box(c, x + 2, 80, 15, 4, .5, accent);
      for (var col = 0; col < 3; col++) {
        for (var row = 0; row < 4; row++) {
          box(c, x + 2 + col * 5, 88 + row * 3.0, 3.8, .55, .2, ink.withAlpha(145));
        }
      }
      line(c, x + 2, 103, x + 1, 110, ink, 1);
      line(c, x + 16, 103, x + 18, 110, ink, 1);
    }
    for (final (x, y, n) in [
      (65.0, 125.0, 2),
      (232.0, 128.0, 5),
      (149.0, 146.0, 0),
    ]) {
      if (n == 0 || hasScenePartner) people(x - 12, y - 5, n);
      if (hasScenePartner) people(x + 16, y - 7, n + 1, peer: n == 0);
      oval(c, x, y + 8, 52, 5, const Color(0x50605748));
      for (final dx in [-15.0, 15.0]) {
        line(c, x + dx, y, x + dx, y + 8, ink, 1.5);
      }
      box(c, x - 24, y - 1, 48, 5, 1, const Color(0xff29495c));
      oval(c, x, y, 54, 14, const Color(0xff365b6d));
      for (final dx in [-15.0, 11.0]) {
        box(c, x + dx, y - 3, 8, 4, .45, const Color(0xfff3f7f8));
        line(c, x + dx + 1, y - 2, x + dx + 6, y - 2, const Color(0xff7e9db8), .45);
      }
      for (final dx in [-7.0, 7.0]) {
        box(c, x + dx, y - 5, 2.7, 3.8, .5, const Color(0xffafc7d4));
        oval(c, x + dx + 1.3, y - 5, 2.7, 1, const Color(0xffeef2ed));
      }
      if (hasScenePartner && n == 0) people(x - 34, y + 4, 9);
    }
    return true;
  }

  void _dkuPhotoCafeStage(Canvas c) {
    box(c, 0, 34, 300, 128, 0, const Color(0xff313b43));
    for (var i = 0; i < 9; i++) {
      final x = 8.0 + i * 34;
      box(c, x, 48, 29, 52, 0, const Color(0xff4c656a));
      line(c, x + 1, 49, x + 1, 100, const Color(0xff78878a), 1.1);
      line(c, x, 36, x + 5, 46, const Color(0xff938273), 1.3);
      oval(c, x + 6, 48, 5, 2, const Color(0xffedcb8e));
    }
    box(c, 49, 106, 203, 27, 2, const Color(0xff35333b));
    box(c, 48, 129, 206, 6, .5, const Color(0xff1d2530));
    for (final x in [65.0, 239.0]) {
      line(c, x, 92, x, 124, const Color(0xffc1b79e), 1.15);
      line(c, x - 5, 124, x + 5, 124, const Color(0xffc1b79e), 1);
      oval(c, x + 1, 92, 7, 2.5, const Color(0xffded0b0));
    }
  }

  void _dkuPhotoCrossing(Canvas c, double t, {required bool southGate}) {
    const sky = Rect.fromLTWH(0, 34, 300, 104);
    final late = sceneLighting == CampusSceneLighting.evening;
    c.drawRect(
        sky,
        Paint()
          ..shader = ui.Gradient.linear(
              sky.topLeft,
              sky.bottomLeft,
              late
                  ? const [Color(0xff7b94b3), Color(0xffefd0a7)]
                  : const [Color(0xffa8c9d9), Color(0xffe4e9dd)]));
    box(c, 0, 105, 300, 57, 0, const Color(0xffa0a88a));
    final (lx, rx) = southGate ? (83.0, 220.0) : (113.0, 190.0);
    void facade(double x, double y, double w, double h, bool glass) {
      box(c, x, y, w, h, .7, const Color(0xffd4d7cf));
      box(c, x + 5, y + 5, w - 10, h - 9, .5,
          glass ? const Color(0xff789ba5) : const Color(0xff8fa0a9));
      for (var i = 1; i < 7; i++) {
        line(c, x + i * w / 7, y + 5, x + i * w / 7, y + h - 4,
            const Color(0xffc7d6d7), 1.15);
      }
      for (var i = 1; i < 4; i++) {
        line(c, x + 4, y + i * h / 4, x + w - 4, y + i * h / 4,
            const Color(0xffc7d6d7), 1.2);
      }
    }

    facade(0, southGate ? 64 : 56, lx, southGate ? 40 : 55, true);
    facade(rx, southGate ? 58 : 49, 300 - rx, southGate ? 47 : 61, false);
    if (southGate) {
      fill(
          c,
          Path()
            ..moveTo(126, 108)
            ..quadraticBezierTo(137, 102, 147, 50)
            ..quadraticBezierTo(152, 43, 155, 55)
            ..quadraticBezierTo(163, 102, 177, 108)
            ..close(),
          const Color(0xffe7e4d9));
      line(c, 150, 53, 149, 105, const Color(0xff9ca9a1), 1.1);
      line(c, 151, 60, 159, 105, const Color(0xffb9bdb3), 1.05);
    }
    fill(
        c,
        Path()
          ..moveTo(119, 110)
          ..lineTo(184, 110)
          ..lineTo(300, 162)
          ..lineTo(0, 162)
          ..close(),
        const Color(0xffcecac1));
    for (var i = 0; i < 4; i++) {
      final y = 118 + i * 11.0;
      line(c, 95 - i * 31.0, y, 204 + i * 32.0, y, const Color(0xffaeaea5), .6);
    }
    for (final x in [30.0, 81.0, 237.0, 271.0]) {
      line(c, x, 111, x, 98, const Color(0xff756f63), 1.1);
      oval(c, x, 95, 24, 15, const Color(0xff66856d));
    }
  }

  void _photoSparkles(Canvas c, Offset at, double p, {double power = 1}) {
    const colors = [Color(0xffc9944f), Color(0xffe4b575), Color(0xff8eaa9f)];
    for (var i = 0; i < 8; i++) {
      final q = (p * 2 + i * .137) % 1;
      final fade = math.sin(q * math.pi) * power;
      final x = at.dx + math.cos(i * 2.4) * (7 + q * 12);
      final y = at.dy - q * 17 + math.sin(i * 2.4) * 6;
      final col =
          colors[i % colors.length].withValues(alpha: fade.clamp(0.0, 1.0));
      final r = 1.0 + (i % 3) * .35;
      if (i.isEven) {
        line(c, x - r, y, x + r, y, col, 1);
        line(c, x, y - r, x, y + r, col, 1);
      } else {
        dot(c, x, y, r * .55, col);
      }
    }
  }

  void _drawPhotoPaperCelebration(Canvas c, double t, double p,
      {required bool waitingForDecision, required bool accepted}) {
    drawSetting(c, CampusSetting.readingWindows, t);
    _drawTimedEnvironment(c, location: CampusSetting.readingWindows);
    final night = sceneLighting == CampusSceneLighting.midnight ||
        sceneLighting == CampusSceneLighting.evening;
    if (night) {
      const lightAt = Offset(133, 129);
      c.drawOval(
          const Rect.fromLTWH(80, 101, 106, 53),
          Paint()
            ..shader = ui.Gradient.radial(lightAt, 52, const [
              Color(0x77f3c28c),
              Color(0x26eba56c),
              Color(0x00eba56c),
            ], const [
              0,
              .46,
              1
            ]));
    }
    final phases = <(double, Offset)>[
      (0, const Offset(80, 153)),
      (.16, const Offset(80, 153)),
      (.32, const Offset(66, 137)),
      (.54, const Offset(149, 127)),
      (.73, const Offset(160, 149)),
      (.87, const Offset(125, 154)),
      (1, const Offset(80, 153)),
    ];
    final pos = accepted ? _sceneMark(p, phases) : const Offset(91, 153);
    final sitting = !accepted || p < .11;
    final right = p < .18 || (p >= .32 && p < .72);
    final bounce = sitting ? 0.0 : (math.sin(p * math.pi * 18).abs() * 1.45);
    final stride = sitting ? 0.0 : math.sin(p * math.pi * 20) * .65;
    final mood = !accepted || p < .07
        ? CampusSpriteExpression.calm
        : CampusSpriteExpression.grin;
    void student() {
      oval(c, pos.dx, pos.dy, 22, 4, const Color(0x337a6758));
      runner(c, pos - Offset(0, bounce), false, right, stride, false, character,
          seated: sitting,
          frontHand: CampusHandPose.hold,
          expression: mood,
          heldLetter: accepted && p >= .09,
          scale: .83,
          paintGroundShadow: false,
          blocking: CampusActorBlocking.fixedMark);
    }

    if (pos.dy < 137) student();
    const wood = Color(0xffa38264), ink = Color(0xff47535b);
    oval(c, 113, 152, 72, 4, const Color(0x396f5f4a));
    for (final dx in [87.0, 142.0]) {
      line(c, dx, 138, dx, 152, ink, 1.6);
    }
    box(c, 82, 134, 66, 5, 1, wood);
    if (night) {
      line(c, 140, 115, 140, 134, ink, 1.1);
      line(c, 132, 114, 140, 115, ink, 1.1);
      box(c, 128, 113, 8, 2.6, .7, const Color(0xffebc991));
    }
    box(c, 108, 118, 24, 14, 1, ink);
    box(c, 110, 120, 20, 10, .5, const Color(0xffdce8d6));
    box(c, 106, 132, 28, 2, .6, ink);
    if (accepted && p >= .09) {
      line(c, 115, 125, 119, 127, const Color(0xff729772), 1.1);
      line(c, 119, 127, 126, 122, const Color(0xff729772), 1.1);
    } else if (waitingForDecision) {
      box(c, 112, 123, 12, 4, .5, const Color(0xff8199a5));
      line(c, 114, 125, 121, 125, const Color(0xffebeee3), .55);
      fill(c, Path()
        ..moveTo(123, 125)
        ..lineTo(123.6, 129.3)
        ..lineTo(124.7, 127.7)
        ..lineTo(126.2, 127.5)
        ..close(), ink);
    } else {
      for (var row = 0; row < 3; row++) {
        line(c, 113, 122 + row * 2.1, 125.0 - row, 122 + row * 2.1,
            const Color(0xff6c8a80), .6);
      }
    }
    if (pos.dy >= 137) student();
    if (accepted && p >= .09) _photoSparkles(c, pos - const Offset(0, 35), p);
  }

  void _photoSign(
      Canvas c, String label, double x, double y, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w700,
            color: color,
            fontSize: size,
          )),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(c, Offset(x, y));
    painter.dispose();
  }

  /// White student-research graphics with the same blue frame across venues.
  void _dkuResearchPoster(Canvas c, double x, double y, double w, double h,
      {int variant = 0, String? label}) {
    const blue = Color(0xff044384);
    const white = Color(0xfffdfefe);
    const soft = Color(0xffdceaf6);
    const textInk = Color(0xff58738a);
    final foot = y + h + 6;
    oval(c, x + w * .5, foot, w + 3, 2.7, const Color(0x36504749));
    for (final dx in [w * .16, w * .84]) {
      line(c, x + dx, y + h - 2, x + dx, foot, blue, .95);
      line(c, x + dx - 2.4, foot, x + dx + 2.4, foot, blue, .9);
    }
    _propBox(c, x, y, w, h, .8, blue);
    box(c, x + .9, y + .9, w - 1.8, h - 1.8, .5, white);
    final inset = w * .08;
    box(c, x + inset, y + h * .075, w - inset * 2, h * .14, .35, blue);
    if (label != null) {
      _photoSign(c, label, x + inset + 2, y + h * .082, h * .097, white);
    } else {
      line(c, x + inset + 1, y + h * .14, x + w * .71, y + h * .14, white, .8);
    }
    line(c, x + inset, y + h * .27, x + w * .68, y + h * .27, textInk, .75);
    final columnWidth = (w - inset * 2) / 3;
    for (var col = 0; col < 3; col++) {
      final xx = x + inset + col * columnWidth;
      box(c, xx, y + h * .33, columnWidth * .82, h * .048, .18, blue);
      if (col == 1) {
        box(c, xx, y + h * .43, columnWidth * .83, h * .32, .25, soft);
        final gx = xx + columnWidth * .13;
        for (var k = 0; k < 3; k++) {
          final gh = h * (.07 + ((k + variant) % 3) * .043);
          box(c, gx + k * columnWidth * .2, y + h * .70 - gh,
              columnWidth * .115, gh, .2, blue.withAlpha(130 + k * 40));
        }
      } else {
        for (var row = 0; row < 6; row++) {
          final yy = y + h * (.45 + row * .065);
          final length = columnWidth * (.80 - ((row + variant + col) % 3) * .1);
          line(c, xx, yy, xx + length, yy, textInk.withAlpha(155), .55);
        }
      }
    }
    line(c, x + inset, y + h * .91, x + w - inset, y + h * .91, blue, .6);
  }
}
