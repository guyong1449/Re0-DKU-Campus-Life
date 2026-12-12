part of 'campus_event_scene.dart';

extension _DkuReferencePhotoEvents on _EventPainter {
  void _photoFireworks(Canvas c, double p, {bool campus = false}) {
    const sky = Rect.fromLTWH(0, 34, 300, 85);
    c.drawRect(
      sky,
      Paint()
        ..shader = ui.Gradient.linear(
          sky.topLeft,
          sky.bottomLeft,
          const [
            Color(0xff131e3a),
            Color(0xff2c365e),
            Color(0xff5b4e73),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
    // Subtle night stars behind the bursts.
    for (final (sx, sy) in const [
      (24.0, 43.0),
      (54.0, 50.0),
      (108.0, 41.0),
      (142.0, 45.0),
      (192.0, 42.0),
      (266.0, 46.0),
      (286.0, 54.0),
    ]) {
      dot(c, sx, sy, .8, const Color(0xa8fff6dc));
    }
    box(c, 0, 110, 300, 52, 0,
        campus ? const Color(0xff3c5242) : const Color(0xff29445a));
    for (var i = 0; i < 13; i++) {
      final x = 8.0 + i * 24;
      oval(c, x, 102 + (i % 3) * 2, 32, 22,
          i.isOdd ? const Color(0xff243832) : const Color(0xff334a3a));
    }
    for (var i = 0; !campus && i < 14; i++) {
      final x = i * 23.0 + 2;
      final y = 116 + (i * 5) % 14.0;
      line(c, x, y, x + 13, y, const Color(0x668ebbc4), .85);
    }
    final bursts = campus
        ? const <(double, double, double, Color, Color, double)>[
            (84.0, 66.0, .08, Color(0xffffe68a), Color(0xffffb357), 21.0),
            (218.0, 60.0, .54, Color(0xffffc8d8), Color(0xfffff2bd), 23.0),
          ]
        : const <(double, double, double, Color, Color, double)>[
      (76.0, 68.0, .05, Color(0xffffe68a), Color(0xffffb357), 27.0),
      (158.0, 55.0, .36, Color(0xffff8473), Color(0xffffe18c), 31.0),
      (236.0, 72.0, .68, Color(0xffffed99), Color(0xffffc46b), 26.0),
      (118.0, 76.0, .52, Color(0xffffc8d8), Color(0xfffff2bd), 20.0),
      (202.0, 62.0, .19, Color(0xffb5ebff), Color(0xfffff3c7), 19.0),
    ];
    final outerCount = campus ? 12 : 20;
    final innerCount = campus ? 6 : 10;
    for (final (x, y, shift, tone, coreTone, maxR) in bursts) {
      final q = (p + shift) % 1;
      if (q < .16) {
        final u = q / .16;
        final point = 105 - (105 - y) * u;
        line(c, x, point + 9, x, point, tone.withAlpha(185), 1.05);
        dot(c, x, point, 2.2, tone.withAlpha(90));
        dot(c, x, point, 1.15, const Color(0xfffffbe6));
        continue;
      }
      final bloom = (q - .16) / .84;
      final ease = Curves.easeOut.transform(bloom);
      final radius = 6 + maxR * ease;
      final fade = (1 - bloom).clamp(0.0, 1.0);
      final alpha = (fade * 255).round();
      // Luminous sky halo cast by the firework burst.
      final haloR = radius * (campus ? 1.4 : 1.85);
      c.drawCircle(
        Offset(x, y),
        haloR,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset(x, y),
            haloR,
            [
              coreTone.withValues(alpha: fade * .42),
              tone.withValues(alpha: fade * .18),
              tone.withValues(alpha: 0),
            ],
            const [0.0, 0.45, 1.0],
          ),
      );
      // Bright white-gold core flash near burst ignition.
      if (bloom < .55) {
        final flash = ((1 - bloom / .55)).clamp(0.0, 1.0);
        dot(c, x, y, 4.5 + 3.5 * flash,
            const Color(0xfffffae0).withValues(alpha: flash * .65));
        dot(c, x, y, 2.2,
            const Color(0xffffffff).withValues(alpha: flash * .95));
      }
      // Outer festive spark ring with luminous trails and hot white tips.
      for (var n = 0; n < outerCount; n++) {
        final a = n * (math.pi * 2 / outerCount);
        final length = radius * (n.isEven ? 1.0 : .78);
        final x1 = x + math.cos(a) * length;
        final y1 = y + math.sin(a) * length + 5.5 * bloom * bloom;
        final trail = n.isEven ? 5.6 : 4.2;
        line(c, x1, y1, x1 - math.cos(a) * trail, y1 - math.sin(a) * trail,
            tone.withAlpha((alpha * .78).round()), n.isEven ? 1.15 : .85);
        dot(c, x1, y1, n.isEven ? 1.45 : 1.0, tone.withAlpha(alpha));
        if (n.isEven) {
          dot(c, x1, y1, .75,
              const Color(0xfffffcf0).withAlpha((alpha * .9).round()));
        }
      }
      // Secondary inner peony ring for richer firework depth.
      for (var n = 0; n < innerCount; n++) {
        final a = n * (math.pi * 2 / innerCount) + .18;
        final length = radius * .48;
        final x1 = x + math.cos(a) * length;
        final y1 = y + math.sin(a) * length + 3.0 * bloom * bloom;
        line(c, x1, y1, x1 - math.cos(a) * 3.0, y1 - math.sin(a) * 3.0,
            coreTone.withAlpha((alpha * .72).round()), .85);
        dot(c, x1, y1, .95, coreTone.withAlpha(alpha));
      }
      // Bright layered reflections across Dayuwan lake water.
      if (!campus) {
        final ry = 117 + shift * 11;
        oval(c, x, ry, radius * 2.1, 4.2,
            tone.withValues(alpha: fade * .32));
        for (var band = 0; band < 3; band++) {
          final by = ry - 2.0 + band * 3.0;
          final bw = radius * (.72 - band * .16);
          line(c, x - bw, by, x + bw, by,
              coreTone.withValues(alpha: fade * (.65 - band * .15)), 1.15);
        }
      }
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
      const planks = Color(0xffb59270), seam = Color(0xff473d38);
      box(c, 0, 137, 300, 25, 0, const Color(0xff96785e));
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
        box(c, x - .7, 113, 4.4, 2.2, .6, const Color(0xffd2b18c));
      }
      for (final (x1, x2) in [(12.0, 72.0), (229.0, 288.0)]) {
        line(c, x1, 117, x2, 117, const Color(0xffd2b18c), 1.8);
        line(c, x1, 128, x2, 128, planks, 1.3);
      }
    }
  }

  bool _drawCourseFieldTrip(Canvas c, double t, String key) {
    final phase = sceneAmbientPhase;
    final seconds = timelineMilliseconds / 1000;
    const transition = campusFieldTripRendezvousMilliseconds / 1000;
    final departing = phase != null && progress < _resultStart && seconds < transition;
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
            friend ? _partner : character,
            actorStyle: player || friend
                ? null : campusPersonStyle(null, 'npc:trip-group-$i'),
            castFriend: friend, blocking: CampusActorBlocking.fixedMark, scale: .69);
      }
      // A short fade cuts from the rendezvous to the real venue.
      if (seconds > transition - .32) {
        box(c, 0, 34, 300, 128, 0, const Color(0xffece4d5)
            .withValues(alpha: ((seconds - (transition - .32)) / .32).clamp(0.0, 1.0)));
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
          peer ? _partner : character,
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
      _drawTourWalk(c, startSeconds: transition, playerProp: (canvas, grip) {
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

  bool _drawPhotoAcademicEvent(Canvas c, double t, String key) {
    final p = sceneAmbientPhase ?? t;
    const paper = Color(0xfff7eee0), sea = Color(0xff809e99);
    const ink = Color(0xff415260);
    void person(Offset feet, int index, {required double scale,
        bool seated = true, bool peer = false}) {
      runner(c, feet, peer, feet.dx < 150, 0, false,
          peer ? _partner : character,
          crowdStyle: index < 2 ? null :
              campusPersonStyle(null, 'npc:conference-$index'),
          scale: scale, seated: seated,
          seatSupport: key == 'cctTheaterTalk'
              ? _SeatSupport.builtIn : _SeatSupport.chair,
          blocking: CampusActorBlocking.fixedMark,
          castFriend: peer,
          frontHand: seated ? CampusHandPose.desk : null);
    }

    if (key == 'srsPoster') {
      drawSetting(c, CampusSetting.posterHall, t);
      _dkuResearchPoster(c, 114, 48, 69, 92, variant: 1, label: 'SRS  |  DKU');
      person(const Offset(96, 151), 0, scale: .77, seated: false);
      person(const Offset(205, 151), 1, scale: .77, seated: false, peer: true);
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
      person(const Offset(146, 99), 9, scale: .52, seated: false);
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
            person(
                Offset(x, y + 5),
                first
                    ? 0
                    : friend
                        ? 1
                        : 10 + row * 10 + col,
                peer: friend, scale: .51 + row * .037);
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
    for (final (x, feetY, first, foreground) in const [
      (65.0, 130.0, 2, false),
      (232.0, 132.0, 5, false),
      (149.0, 153.0, 0, true),
    ]) {
      final scale = foreground ? .77 : .60;
      final y = feetY - (foreground ? 14 : 11);
      final placements = <(int, double)>[
        if (foreground || hasScenePartner) (first, x - (foreground ? 38 : 17)),
        if (hasScenePartner)
          (first + 1, x + (foreground ? 38 : 17)),
        if (foreground && hasScenePartner) (9, x),
      ];
      for (final (index, chairX) in placements) {
        final seat = (feet: Offset(chairX, feetY), scale: scale);
        person(seat.feet, index, scale: seat.scale, peer: foreground && index == 1);
      }
      final half = foreground ? 39.0 : 25.0;
      oval(c, x, feetY + 1, half * 2, 5, const Color(0x50605748));
      for (final dx in [-half + 8, half - 8]) {
        line(c, x + dx, y, x + dx, feetY, ink, 1.5);
      }
      box(c, x - half, y - 1, half * 2, 5, 1, const Color(0xff29495c));
      oval(c, x, y, half * 2 + 4, 14, const Color(0xff365b6d));
      for (final dx in [-15.0, 11.0]) {
        box(c, x + dx, y - 3, 8, 4, .45, const Color(0xfff3f7f8));
        line(c, x + dx + 1, y - 2, x + dx + 6, y - 2, const Color(0xff7e9db8), .45);
      }
      for (final dx in [-7.0, 7.0]) {
        box(c, x + dx, y - 5, 2.7, 3.8, .5, const Color(0xffafc7d4));
        oval(c, x + dx + 1.3, y - 5, 2.7, 1, const Color(0xffeef2ed));
      }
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
    final isTour = spec.activity == CampusSceneActivity.tour;
    final scroll = isTour
        ? (timelineMilliseconds / 1000.0) * spriteMotionSpeed * 22.0
        : 0.0;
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
      if (late || sceneLighting == CampusSceneLighting.midnight) {
        box(c, x + 5, y + 5, w - 10, h - 9, .5,
            glass ? const Color(0xff789ba5) : const Color(0xff8fa0a9));
      } else {
        _drawDkuDaylightGlass(c, Rect.fromLTWH(x + 5, y + 5, w - 10, h - 9));
      }
      for (var i = 1; i < 7; i++) {
        line(c, x + i * w / 7, y + 5, x + i * w / 7, y + h - 4,
            const Color(0xffc7d6d7), 1.15);
      }
      for (var i = 1; i < 4; i++) {
        line(c, x + 4, y + i * h / 4, x + w - 4, y + i * h / 4,
            const Color(0xffc7d6d7), 1.2);
      }
    }

    void drawBuildings() {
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
    }
    if (isTour) {
      final bShift = -((scroll * 0.65) % 360.0);
      c.save();
      c.translate(bShift, 0);
      drawBuildings();
      c.restore();
      if (bShift < -60) {
        c.save();
        c.translate(bShift + 360.0, 0);
        drawBuildings();
        c.restore();
      }
      box(c, 0, 110, 300, 52, 0, const Color(0xffcecac1));
      for (var i = 0; i < 4; i++) {
        final y = 118 + i * 11.0;
        line(c, 0, y, 300, y, const Color(0xffaeaea5), .6);
      }
      for (var i = 0; i < 7; i++) {
        final px = ((i * 52.0 - scroll) % 364.0 + 364.0) % 364.0 - 32.0;
        line(c, px, 110, px - 18, 162, const Color(0xffaeaea5), .65);
      }
    } else {
      drawBuildings();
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
        line(c, 95 - i * 31.0, y, 204 + i * 32.0, y,
            const Color(0xffaeaea5), .6);
      }
    }
    for (final x in [30.0, 81.0, 237.0, 271.0]) {
      final tx = isTour
          ? ((x - scroll * 0.85) % 330.0 + 330.0) % 330.0 - 15.0
          : x;
      line(c, tx, 111, tx, 98, const Color(0xff756f63), 1.1);
      oval(c, tx, 95, 24, 15, const Color(0xff66856d));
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
