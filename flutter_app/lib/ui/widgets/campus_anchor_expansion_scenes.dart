part of 'campus_event_scene.dart';

extension _CampusAnchorScenePainter on _EventPainter {
  bool _drawAnchorExpansion(Canvas c, double t) {
    if (!const {
      'late_study_stream_first',
      'podcast_comment_dm',
      'campus_scrim_sub',
      'esports_replay_review',
      'top_student_notes_share',
      'copy_mentor_schedule',
      'library_opposite_seat',
      'extra_iced_coffee',
      'local_model_breakthrough',
      'semester_notes_rag',
      'friday_suzhou_impulse',
      'station_waiting_homework',
    }.contains(id)) {
      return false;
    }

    const ink = Color(0xff3e3a35);
    const paper = Color(0xfff3eee2);
    const sage = Color(0xff8aa899);
    const clay = Color(0xffc97b63);
    const gold = Color(0xffe3c578);
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .48 : t);
    final wave = math.sin(p * math.pi * 2);
    final pulse = (1 + wave) / 2;
    final night = sceneLighting == CampusSceneLighting.midnight ||
        sceneLighting == CampusSceneLighting.evening;
    final seat = night ? const Color(0xff767489) : const Color(0xff939f8b);

    // Paint the room in planes so light has somewhere to land.
    void wash(Rect rect, Color from, Color to, {bool horizontal = false}) {
      c.drawRect(
          rect,
          Paint()
            ..shader = ui.Gradient.linear(rect.topLeft,
                horizontal ? rect.topRight : rect.bottomLeft, [from, to]));
    }

    void window(double x, double y, double w, double h) {
      final frame = night ? const Color(0xff8b8dac) : const Color(0xfff7efe1);
      box(c, x - 2, y - 1, w + 4, h + 5, 2, const Color(0x3241405c));
      box(c, x, y, w, h, 1.5, frame);
      final pane = Rect.fromLTWH(x + 2, y + 2, w - 4, h - 4);
      c.save();
      c.clipRect(pane);
      wash(pane, night ? const Color(0xff202d56) : const Color(0xffc4dcd9),
          night ? const Color(0xff53648f) : const Color(0xffe6dfc6));
      if (night) {
        dot(c, x + w * .7, y + 10, 3.2, const Color(0xffffdfaa));
        dot(c, x + w * .7 + 1.5, y + 9, 2.5, const Color(0xff27355e));
        for (var i = 0; i < 8; i++) {
          dot(c, x + 5 + i * (w - 10) / 7, y + 4 + (i * 11) % 17,
              i.isEven ? .7 : .45, const Color(0xb8eadbb6));
        }
        for (var i = 0; i < 6; i++) {
          final tower = 7.0 + (i * 7) % 10;
          final xx = x + 3 + i * w / 6;
          box(c, xx, y + h - tower - 1, w / 7, tower, .3,
              const Color(0xff303958));
          box(c, xx + 2, y + h - tower + 2, 1.5, 1.5, .2,
              const Color(0xffcda779));
        }
      } else {
        for (var i = 0; i < 4; i++) {
          final xx = x + w * (.11 + i * .27);
          oval(c, xx, y + h * .76, w * .27, h * .18,
              i.isEven ? const Color(0xff92ada0) : const Color(0xffb2c2a6));
          line(c, xx, y + h * .76, xx, y + h, const Color(0xff87988a), .7);
        }
      }
      line(c, x + w / 2, y + 1, x + w / 2, y + h, frame, 1.15);
      line(c, x + 1, y + h * .65, x + w, y + h * .65, frame, .9);
      c.restore();
      box(c, x - 2, y + h, w + 4, 2.7, .65, frame);
    }

    void frame(double x, double y, double w, double h, Color color) {
      box(c, x + 1, y + 1, w, h, 1, const Color(0x33473c4a));
      box(c, x, y, w, h, 1, paper);
      box(c, x + 2, y + 2, w - 4, h - 4, .4, color);
    }

    void pinboard(double x, double y, double w, double h) {
      frame(x, y, w, h, const Color(0xffab8a68));
      for (var n = 0; n < 5; n++) {
        final xx = x + 5 + n * (w - 16) / 5;
        final yy = y + 6 + (n * 3) % 8;
        box(c, xx, yy, 8, 10, .4, [paper, gold, sage][n % 3]);
        dot(c, xx + 4, yy + 1, .66, clay);
        line(c, xx + 1, yy + 4, xx + 6, yy + 4, const Color(0x66715a4d), .55);
      }
    }

    void fabric(double x, double y, double w, double h, Color color) {
      box(c, x, y, w, h, 1.7, color);
      for (var i = 1; i < 5; i++) {
        final xx = x + i * w / 5;
        line(c, xx, y + 1, xx - 1.4, y + h - 1, const Color(0x22f4dcd1), 1.15);
      }
    }

    void plant(double x, double y) {
      line(c, x, y, x - 1, y - 20, const Color(0xff657a6c), 1);
      for (var i = 0; i < 5; i++) {
        final dx = i.isEven ? -4.7 : 4.1;
        oval(c, x + dx, y - 6 - i * 3.5, 8, 3.8,
            i.isEven ? const Color(0xff678879) : const Color(0xff91a68d));
      }
      box(c, x - 5, y - 1, 10, 8, 1, const Color(0xffb67e68));
      box(c, x - 5.5, y - 2, 11, 2.4, .55, const Color(0xffcc9b7d));
    }

    void cabinet(double x, double y, double w, double h) {
      final base = night ? const Color(0xff66617b) : const Color(0xffa38e75);
      oval(c, x + w / 2, y + h + 1, w, 3, const Color(0x3a42394a));
      box(c, x, y, w, h - 2, 1.4, base);
      box(c, x - 1, y, w + 2, 2, 1, Color.lerp(base, paper, .24)!);
      for (final xx in [x + 4, x + w - 7]) {
        box(c, xx, y + h - 3, 3, 4, .6, ink);
      }
      line(c, x + w / 2, y + 3, x + w / 2, y + h - 3, ink, .6);
      for (final dx in [-3.0, 3.0]) {
        dot(c, x + w / 2 + dx, y + h / 2, .7, paper);
      }
    }

    final evening = sceneLighting == CampusSceneLighting.evening;
    final wallTop = night
        ? (evening ? const Color(0xff403653) : const Color(0xff283552))
        : const Color(0xfff1e4cf);
    final wallBase = night
        ? (evening ? const Color(0xff7a6172) : const Color(0xff545778))
        : const Color(0xffe4d7c2);
    const sharedSets = {
      'library_opposite_seat',
      'top_student_notes_share',
      'campus_scrim_sub',
      'esports_replay_review',
      'semester_notes_rag'
    };
    final useSharedSet = sharedSets.contains(id);
    if (id == 'campus_scrim_sub' || id == 'esports_replay_review') {
      _dkuPhotoWhiteRoom(c, afterHours: night);
      _drawTimedEnvironment(c);
    } else if (useSharedSet) {
      // Use the same glazing, pendant lights and back tables as other
      // library events. Only the actors' foreground table belongs here.
      drawSetting(c, setting, t);
      _drawTimedEnvironment(c);
    } else {
      wash(const Rect.fromLTWH(0, 34, 300, 85), wallTop, wallBase);
      final floorBase = night
          ? (evening ? const Color(0xff594756) : const Color(0xff424665))
          : const Color(0xffc1aa8d);
      _drawInteriorFloor(
        c,
        119,
        floorBase,
        tiles: id == 'extra_iced_coffee' ||
            id == 'station_waiting_homework' ||
            id == 'semester_notes_rag',
      );
      box(c, 0, 34, 300, 4, 0, const Color(0x234e3d51));
      line(c, 0, 118, 300, 118,
          night ? const Color(0xff76718c) : const Color(0xfff5e7d0), 2);
    }

    if (!useSharedSet) {
      switch (id) {
        case 'late_study_stream_first':
          window(182, 46, 73, 54);
          fabric(175, 45, 16, 56, const Color(0xff666084));
          fabric(249, 45, 16, 56, const Color(0xff666084));
          pinboard(36, 49, 73, 35);
          box(c, 204, 110, 77, 20, 3, const Color(0xff555069));
          fabric(209, 112, 62, 13, const Color(0xffa08188));
          box(c, 261, 107, 17, 9, 3, const Color(0xffd7b9a7));
          break;
        case 'podcast_comment_dm':
          window(43, 46, 61, 47);
          fabric(47, 46, 12, 48, const Color(0xff796985));
          frame(133, 51, 23, 25, const Color(0xffa3868b));
          frame(161, 52, 19, 21, const Color(0xff807e9e));
          box(c, 204, 78, 72, 42, 3, const Color(0xff514561));
          fabric(205, 100, 72, 21, const Color(0xff7f688d));
          box(c, 208, 95, 25, 11, 3, const Color(0xffb496a5));
          break;
        case 'campus_scrim_sub':
          window(192, 47, 81, 50);
          frame(34, 51, 22, 30, const Color(0xffb3806d));
          frame(60, 53, 22, 28, const Color(0xff728d88));
          _anchorSign(c, 'CAMPUS CUP', 108, 63, color: ink, size: 7);
          cabinet(202, 108, 68, 14);
          plant(280, 120);
          break;
        case 'esports_replay_review':
          window(213, 47, 65, 46);
          for (var i = 0; i < 4; i++) {
            fabric(69 + i * 21.0, 48, 19, 31,
                i.isEven ? const Color(0xff51496c) : const Color(0xff48577a));
          }
          cabinet(200, 103, 55, 19);
          box(c, 234, 91, 12, 12, 1.25, const Color(0xff34354c));
          dot(c, 240, 95, 2.4, const Color(0xff82839e));
          dot(c, 240, 100, 1.4, const Color(0xff82839e));
          break;
        case 'top_student_notes_share':
          window(168, 46, 100, 48);
          pinboard(30, 52, 62, 39);
          cabinet(210, 102, 54, 22);
          plant(237, 94);
          break;
        case 'copy_mentor_schedule':
          window(193, 45, 69, 49);
          frame(45, 49, 47, 14, const Color(0xff758c87));
          _anchorSign(c, 'TALK', 68, 56, color: paper, size: 6);
          // Low stage and freestanding lectern. Seats on the other side
          // are floor-mounted, not just rectangles at tabletop height.
          box(c, 10, 113, 99, 11, 1, const Color(0xffa88b70));
          box(c, 10, 112, 99, 3, 1, const Color(0xffd4b89a));
          oval(c, 53, 113, 32, 3.5, const Color(0x44705c50));
          box(c, 40, 75, 26, 38, 1.2, const Color(0xffb39674));
          box(c, 36, 73, 34, 5, 1, const Color(0xff826951));
          line(c, 56, 73, 56, 66, ink, 1);
          line(c, 56, 66, 60, 64, ink, 1);
          for (var i = 0; i < 4; i++) {
            final x = 153 + 31.0 * i;
            oval(c, x + 13, 131, 25, 3, const Color(0x36705c50));
            box(c, x + 4, 100, 19, 18, 2, seat);
            box(c, x + 2, 117, 23, 4, 1, const Color(0xff778779));
            line(c, x + 5, 121, x + 5, 130, ink, 1.1);
            line(c, x + 22, 121, x + 22, 130, ink, 1.1);
          }
          break;
        case 'extra_iced_coffee':
          window(35, 44, 151, 61);
          box(c, 204, 60, 77, 59, 1.5, const Color(0xffc9ae8f));
          box(c, 198, 88, 85, 8, 1.3, const Color(0xffaa805e));
          frame(215, 64, 45, 15, const Color(0xff789189));
          _anchorSign(c, 'TEA', 238, 71, color: paper, size: 6);
          for (var i = 0; i < 3; i++) {
            box(c, 214 + i * 13.0, 82, 5, 6, 1, [gold, sage, clay][i]);
          }
          break;
        case 'local_model_breakthrough':
          window(191, 46, 74, 46);
          pinboard(25, 51, 68, 30);
          cabinet(207, 106, 62, 18);
          plant(252, 98);
          break;
        case 'semester_notes_rag':
          window(178, 46, 94, 52);
          frame(31, 52, 89, 35, const Color(0xfff2eadb));
          for (var i = 0; i < 5; i++) {
            box(c, 43 + 13.0 * i, 65 + (i % 2) * 5, 9, 7, .5,
                [sage, clay, gold][i % 3]);
          }
          break;
        case 'friday_suzhou_impulse':
          window(185, 48, 78, 53);
          fabric(178, 46, 15, 56, const Color(0xff826781));
          fabric(256, 46, 17, 56, const Color(0xff826781));
          frame(43, 50, 43, 35, const Color(0xff8f97a5));
          for (var i = 0; i < 3; i++) {
            oval(c, 55 + i * 10.0, 62 + (i % 2) * 8, 8, 4, sage);
          }
          box(c, 220, 104, 25, 28, 2.5, const Color(0xffa57a71));
          line(c, 225, 101, 239, 101, sage, 1.5);
          box(c, 225, 110, 13, 6, .6, paper);
          break;
        case 'station_waiting_homework':
          window(155, 47, 124, 58);
          final train = 156 + 22 * wave;
          c.save();
          c.clipRect(const Rect.fromLTWH(157, 50, 120, 52));
          box(c, train, 76, 103, 15, 4, paper);
          box(c, train + 5, 82, 95, 2, 1, sage);
          for (var i = 0; i < 7; i++) {
            box(c, train + 13 + i * 11.0, 79, 5, 2.9, .5,
                const Color(0xff788b90));
          }
          c.restore();
          box(c, 36, 57, 74, 16, 2, const Color(0xff42566d));
          frame(114, 62, 22, 24, const Color(0xffaebcba));
          line(c, 120, 77, 126, 68, const Color(0xff6b9a87), 1.3);
          line(c, 126, 68, 131, 73, const Color(0xff6b9a87), 1.3);
          _anchorSign(c, '15:38    +30 min', 72, 65, color: gold, size: 6);
          break;
      }
    }

    void chair(double x, double y) {
      box(c, x - 11, y - 26, 17, 17, 2, seat);
      box(c, x - 10, y - 9, 20, 3.5, 1.2, seat);
      line(c, x - 8, y - 7, x - 9, y, ink, .8);
      line(c, x + 8, y - 7, x + 9, y, ink, .8);
    }

    void table(double x, double width, {double y = 132}) {
      const ground = 151.0;
      final top = setting == CampusSetting.readingWindows || useSharedSet
          ? const Color(0xffeeeae0)
          : (night ? const Color(0xff927b79) : const Color(0xffb49373));
      oval(c, x + width / 2, ground, width + 4, 4, const Color(0x41705c50));
      for (final xx in [x + 3, x + width - 5]) {
        box(c, xx, y + 3, 2, ground - y - 3, .45, ink);
      }
      box(c, x, y, width, 4.5, 1.3, top);
      line(c, x + 1, y + 4.2, x + width - 1, y + 4.2, ink, .6);
    }

    void lamp(double x, double y) {
      if (night) {
        final center = Offset(x - 17, y - 13);
        c.drawOval(
            Rect.fromCenter(center: center, width: 121, height: 89),
            Paint()
              ..shader = ui.Gradient.radial(center, 59, const [
                Color(0x70f6bb75),
                Color(0x33ec9b70),
                Color(0x00ec9b70)
              ], [
                0,
                .49,
                1
              ]));
        oval(c, x - 13, y + 3, 55, 6, const Color(0x2de3c578));
      }
      line(c, x, y, x, y - 27, sage, 1.5);
      line(c, x, y - 27, x - 9, y - 30, sage, 1.3);
      box(c, x - 15, y - 31, 11, 4, 1.5, gold);
      box(c, x - 4, y, 8, 1.5, .7, ink);
    }

    Offset actor(double x,
        {bool partner = false,
        bool sitting = true,
        Offset hand = const Offset(11, -17),
        double y = 151}) {
      const scale = .86;
      final at = Offset(x, y);
      final right = !partner;
      final micro = campusSpriteAmbientOffset(
          phase: sceneAmbientPhase, companion: partner, actorPoint: null);
      if (!partner || hasScenePartner) {
        runner(c, at, partner, right, 0, false,
            partner ? companion ?? character : character,
            castFriend: partner && companion != null,
            seated: sitting,
            lockPosition: true,
            scale: scale,
            frontHand: hand,
            naturalPalette: true,
            expression: spriteExpression(partner));
      }
      final palm = _nearTorsoHand(hand);
      return at + micro + Offset(right ? palm.dx : -palm.dx, palm.dy) * scale;
    }

    void rule(double x, double y, double w, Color color) {
      box(c, x, y, w, 1.15, .5, color);
    }

    void notebook(double x, double y, {double width = 24}) {
      box(c, x, y, width, 7, 1, paper);
      line(c, x + width * .5, y, x + width * .5, y + 6, sage, .65);
      rule(x + 3, y + 2, width * .32, clay);
      rule(x + width * .58, y + 4, width * .29, sage);
    }

    void phone(Offset contact, {required String mode}) {
      final x = contact.dx - 1.1, y = contact.dy - 10;
      box(c, x, y, 7.8, 13.4, 1.65, ink);
      box(c, x + .8, y + 1, 6.2, 10.6, 1, paper);
      if (mode == 'stream') {
        dot(c, x + 2, y + 3, .7, clay);
      } else if (mode == 'trip') {
        line(c, x + 2, y + 6, x + 5, y + 3, clay, .65);
        dot(c, x + 5.1, y + 2.8, .7, sage);
      } else {
        rule(x + 2, y + 3, 3.5, sage);
      }
      rule(x + 2, y + 7.5, 2.6 + pulse, sage);
      rule(x + 2, y + 9.5, 3.6, clay);
    }

    void laptop(double x, double y, {String mode = 'notes', double drift = 0}) {
      final gaming = mode == 'game' || mode == 'replay';
      final width = gaming ? 30.0 : 26.0;
      box(c, x, y - 15, width, 14, 1.6, ink);
      box(c, x + 1.5, y - 13.5, width - 3, 11, .8, paper);
      box(c, x - 2, y - 1.6, width + 4, 2.6, .75, const Color(0xff554f49));
      if (gaming) {
        // Desk contacts, keyboard and mouse are intentionally visible.
        box(c, x + 1, y - .7, width - 2, 1.5, .35, const Color(0xff85969e));
        for (var i = 0; i < 6; i++) {
          box(c, x + 3 + i * 4.0, y - .5, 2.6, .65, .2, ink);
        }
        oval(c, x + width + 5, y, 3.2, 1.9, ink);
        line(c, x + 4, y - 5, x + 22, y - 11, sage, .6);
        dot(c, x + 5 + 11 * ((p + drift) % 1), y - 7, 1.4, clay);
        dot(c, x + 18, y - 9, 1, sage);
        if (mode == 'replay') rule(x + 3, y - 4, 4 + p * 16, gold);
      } else if (mode == 'graph') {
        line(c, x + 5, y - 9, x + 11, y - 7, sage, .7);
        line(c, x + 11, y - 7, x + 19, y - 10, sage, .7);
        dot(c, x + 5, y - 9, 1.3, clay);
        dot(c, x + 11, y - 7, 1.3, sage);
        dot(c, x + 19, y - 10, 1.4, gold);
      } else {
        for (var i = 0; i < 3; i++) {
          rule(x + 4, y - 11.5 + 3 * i, i == 1 ? 12 + 5 * pulse : 14,
              i == 1 ? clay : sage);
        }
      }
    }

    void cup(Offset hand, Color color) {
      final x = hand.dx - 1.5, y = hand.dy - 7.5;
      box(c, x, y, 6.7, 9, 1.25, color);
      box(c, x - .5, y, 7.5, 1.2, .5, paper);
      line(c, x + 4, y - 3, x + 3.5, y, ink, .65);
    }

    switch (id) {
      case 'late_study_stream_first':
        lamp(135, 130);
        chair(72, 151);
        actor(72, hand: Offset(14 + 3 * pulse, -20));
        table(77, 68);
        notebook(89, 126);
        line(c, 120, 111, 120, 131, ink, 1);
        line(c, 116, 131, 124, 131, ink, 1);
        phone(const Offset(118, 116), mode: 'stream');
        break;
      case 'podcast_comment_dm':
        lamp(99, 133);
        table(91, 23, y: 134);
        chair(69, 151);
        phone(actor(69, hand: Offset(12 + pulse, -24)), mode: 'message');
        break;
      case 'campus_scrim_sub':
      case 'esports_replay_review':
        final mode = id == 'campus_scrim_sub' ? 'game' : 'replay';
        chair(62, 152);
        chair(185, 152);
        actor(62, y: 152, hand: Offset(10 + pulse, -22));
        actor(185, y: 152, partner: true, hand: Offset(10 + (1 - pulse), -22));
        table(67, 45);
        table(134, 45);
        laptop(69, 132, mode: mode);
        laptop(139, 132, mode: mode, drift: .31);
        break;
      case 'top_student_notes_share':
        chair(62, 151);
        chair(142, 151);
        actor(62, hand: const Offset(18, -21));
        actor(142, partner: true, hand: const Offset(17, -21));
        table(69, 67);
        notebook(76 + 8 * pulse, 126);
        notebook(109, 126, width: 19);
        break;
      case 'copy_mentor_schedule':
        final hand = actor(84, sitting: false, hand: Offset(8 + pulse, -18));
        actor(132,
            partner: true, sitting: false, hand: Offset(7 + pulse * 4, -19));
        // An upright, pocket-size notebook held by its bottom corner.
        box(c, hand.dx - 2, hand.dy - 10, 7, 11, 1, const Color(0xff6f8a80));
        rule(hand.dx, hand.dy - 7, 3, paper);
        break;
      case 'library_opposite_seat':
        chair(74, 151);
        chair(164, 151);
        actor(74, hand: const Offset(11, -21));
        actor(164, partner: true, hand: const Offset(11, -21));
        table(80, 78);
        notebook(84, 126);
        notebook(131, 126, width: 19);
        // The note stays on the tabletop while the hand nudges it.
        box(c, 108 + 8 * Curves.easeInOut.transform(pulse), 129, 7, 3, .5,
            gold);
        break;
      case 'extra_iced_coffee':
        final x = 74 + pulse * 2;
        final first =
            actor(x, sitting: false, hand: Offset(12 + pulse * 6, -19));
        final second = actor(104,
            partner: true, sitting: false, hand: Offset(9 + pulse * 5, -19));
        // At the reach peak the two palms meet. Keep the cup on a palm
        // throughout the pass instead of tweening it in open space.
        cup(hasScenePartner && pulse >= .94 ? second : first, gold);
        final carry = Offset(x, 151) +
            campusSpriteAmbientOffset(
                phase: sceneAmbientPhase, companion: false, actorPoint: null);
        cup(carry + const Offset(-6.3, -13.8), sage);
        if (hasScenePartner) {
          final books = const Offset(104, 151) +
              campusSpriteAmbientOffset(
                  phase: sceneAmbientPhase, companion: true, actorPoint: null);
          for (var i = 0; i < 3; i++) {
            box(c, books.dx + 2, books.dy - 15 - i * 2.6, 9, 2.3, .5,
                i.isEven ? clay : sage);
          }
        }
        break;
      case 'local_model_breakthrough':
      case 'semester_notes_rag':
        lamp(127, 132);
        chair(73, 151);
        actor(73, hand: Offset(17 + 2 * pulse, -21));
        table(80, 56);
        laptop(88, 132, mode: id == 'semester_notes_rag' ? 'graph' : 'notes');
        notebook(112, 127, width: 18);
        break;
      case 'friday_suzhou_impulse':
        lamp(110, 130);
        table(103, 25);
        chair(75, 151);
        phone(actor(75, hand: Offset(11 + pulse * 2, -24)), mode: 'trip');
        break;
      case 'station_waiting_homework':
        for (final x in [
          50.0,
          78.0,
          106.0,
          134.0,
          162.0,
          190.0,
          218.0,
          246.0
        ]) {
          chair(x, 151);
        }
        final lap = actor(106, hand: Offset(9 + pulse, -13));
        laptop(lap.dx - 1, lap.dy + 2);
        break;
    }
    return true;
  }

  void _anchorSign(Canvas c, String s, double x, double y,
      {required Color color, required double size}) {
    final label = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(fontFamily: 'Roboto', color: color, fontSize: size)),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(c, Offset(x - label.width / 2, y - label.height / 2));
    label.dispose();
  }
}
