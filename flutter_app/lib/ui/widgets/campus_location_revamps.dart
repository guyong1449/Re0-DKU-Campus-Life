part of 'campus_event_scene.dart';

extension _CampusLocationRevamps on _EventPainter {
  bool _drawLocationRevamp(Canvas c, double t) {
    final p = sceneAmbientPhase ?? .28;
    final wave = math.sin(2 * math.pi * p);
    switch (id) {
      case 'dateTogether':
        final step = sceneAmbientPhase == null
            ? 1.0
            : Curves.easeInOut
                .transform((timelineMilliseconds / 1200).clamp(0.0, 1.0));
        runner(c, Offset(107 + step * 16, 148), false, true,
            step < .99 ? math.sin(step * 16) : 0, false, character,
            expression: spriteExpression(false));
        runner(
            c,
            Offset(196 - step * 18, 148),
            true,
            false,
            step < .99 ? -math.sin(step * 16) : 0,
            false,
            companion ?? character,
            expression: spriteExpression(true),
            gesture: 2 + wave * 1.5);
        return true;
      case 'arcadeDate':
        box(c, 121, 75, 57, 77, 4, const Color(0xff606784));
        box(c, 127, 80, 45, 7, 1, const Color(0xffd8a16b));
        box(c, 127, 91, 45, 27, 2, const Color(0xff333e55));
        for (var i = 0; i < 4; i++) {
          box(c, 133 + i * 8.0, 108 - i % 2 * 5, 4, 3, .4,
              const Color(0xffb7cb96));
        }
        dot(c, 134 + 27 * p, 112 - 6 * wave.abs(), 1.5,
            const Color(0xfff0c580));
        box(c, 122, 120, 55, 8, 1, const Color(0xff9193a9));
        dot(c, 139, 119, 2.7, const Color(0xffd8907d));
        dot(c, 159, 119, 2.7, const Color(0xffe7bd7b));
        runner(c, const Offset(94, 152), false, true, 0, false, character,
            expression: spriteExpression(false),
            frontHand: Offset(14, -25 + wave * 1.6));
        runner(c, const Offset(205, 150), true, false, 0, false,
            companion ?? character,
            expression: spriteExpression(true),
            frontHand: Offset(14, -24 - wave * 1.6));
        return true;
      case 'intern':
        runner(c, const Offset(110, 147), false, true, 0, false, character,
            seated: true,
            expression: spriteExpression(false),
            gesture: 3 + wave * 2);
        _storyWorktop(c, 127, 124, 117, const Color(0xffc2ad92));
        box(c, 153, 97, 43, 22, 2, const Color(0xff616e72));
        box(c, 156, 100, 37, 16, 1, const Color(0xffdde6dd));
        box(c, 172, 119, 5, 6, 0, const Color(0xff616e72));
        for (var i = 0; i < 3; i++) {
          line(c, 160, 103 + i * 4.0, 182.0 - i * 2, 103 + i * 4.0,
              const Color(0xff9caf9e), .8);
        }
        box(c, 207, 119, 18, 6, 1, const Color(0xfff3e5c3));
        return true;
      case 'personal':
        box(c, 92, 130, 144, 14, 3, const Color(0xff9a795e));
        box(c, 92, 118, 144, 14, 4, const Color(0xffe7dcc1));
        box(c, 99, 118, 31, 11, 4, const Color(0xffe8ede4));
        oval(c, 122, 122, 17, 10, const Color(0xffddb797));
        oval(c, 119, 118, 19, 8, const Color(0xff766656));
        line(c, 124, 122, 128, 122, const Color(0xff66564a), .75);
        box(c, 132, 119, 98, 15.5, 4, const Color(0xff9db4a5));
        for (var i = 0; i < 3; i++) {
          final q = sceneAmbientPhase == null ? .5 : (p + i * .27) % 1;
          final x = 137 + i * 7.0;
          final y = 110 - i * 7.0 - q * 2;
          final size = 3.7 + i * .8;
          final ink = const Color(0xff627b80).withValues(alpha: .45 + q * .45);
          line(c, x, y, x + size, y, ink, .85);
          line(c, x + size, y, x, y + size, ink, .85);
          line(c, x, y + size, x + size, y + size, ink, .85);
        }
        return true;
      case 'dormReplay':
        runner(c, const Offset(98, 151), false, true, 0, false, character,
            seated: true, expression: spriteExpression(false));
        _storyWorktop(c, 118, 126, 115, const Color(0xffc1aa90));
        box(c, 139, 79, 72, 45, 2, const Color(0xff677381));
        box(c, 142, 82, 66, 39, 1, const Color(0xffd8e1dc));
        if (hasScenePartner) {
          for (var i = 0; i < 3; i++) {
            final x = 144 + i * 21.0;
            box(c, x, 86, 19, 21, 1, const Color(0xffb6c3c6));
            runner(c, Offset(x + 9.5, 107), false, true, 0, false, character,
                scale: .28,
                actorStyle: campusPersonStyle(null, 'npc:replay-$i'));
          }
        }
        line(c, 146, 115, 204, 115, const Color(0xff819597), .75);
        dot(c, 146 + p * 58, 115, 1.5, const Color(0xffbb7d70));
        return true;
      case 'dayuwan_radio':
        _drawDayuBayWaterfront(c, p);
        box(c, 0, 34, 300, 128, 0, const Color(0x99213257));
        dot(c, 239, 51, 5, const Color(0xffe8e8ca));
        for (final x in [53.0, 192.0, 223.0, 254.0]) {
          dot(c, x, 76, 1.4, const Color(0xffdab977));
          line(c, x - 2, 85, x + 2, 85, const Color(0x8ae9c475), 1);
        }
        runner(c, const Offset(127, 145), false, true, 0, false, character,
            expression: spriteExpression(false),
            frontHand: const Offset(10, -26));
        box(c, 139, 113, 6, 10, 1, const Color(0xff465461));
        box(c, 140, 114, 4, 6, 1, const Color(0xffbfd6df));
        for (var i = 0; i < 4; i++) {
          final h = 1.2 + 2.8 * math.sin(p * 6.28 + i).abs();
          line(c, 152 + i * 2.0, 115 - h, 152 + i * 2.0, 115 + h,
              const Color(0xffc1d9d9), .8);
        }
        return true;
      case 'teammate_missing':
        runner(c, const Offset(97, 147), false, true, 0, false, character,
            seated: true,
            expression: spriteExpression(false),
            frontHand: const Offset(11, -25));
        _storyWorktop(c, 116, 125, 109, const Color(0xffd4b99c));
        box(c, 154, 100, 46, 25, 2, const Color(0xff585d66));
        box(c, 157, 103, 40, 19, 1, const Color(0xffdbe1e0));
        for (var i = 0; i < 3; i++) {
          dot(c, 161 + i * 13, 109, 2.2, const Color(0xff9a9da4));
          line(c, 159 + i * 13, 116, 165 + i * 13, 116, const Color(0xffab8390),
              .8);
        }
        _storyStudyChair(c, 239, 134);
        return true;
      case 'source':
      case 'audioEdit':
        _drawInterviewGroup(c, p, interview: id == 'source');
        return true;
      case 'band':
      case 'clubMusical':
      case 'clubRehearsal':
      case 'theatre':
      case 'theatreNight':
        _drawSeatingEntrance(c, p);
        return true;
      case 'environment_sensor_drift':
        _drawDayuBayWaterfront(c, p);
        const x = 171.0;
        const y = 131.0;
        box(c, x - 8, y + 9, 40, 5, 1.5, const Color(0xff8a8c70));
        line(c, x, y - 19, x, y + 10, const Color(0xff6d7472), 2.5);
        line(c, x, y, x + 22, y + 10, const Color(0xff6d7472), 1.4);
        box(c, x - 8, y - 28, 17, 13, 2, const Color(0xff657472));
        box(c, x - 5, y - 25, 11, 5, 1, const Color(0xffc5e4be));
        line(c, x + 8, y - 18, x + 20, y - 5, const Color(0xff6d7472), 1);
        box(c, x + 17, y - 9, 7, 8, 2, const Color(0xffcf9857));
        runner(c, const Offset(137, 151), false, true, 0, false, character,
            expression: spriteExpression(false),
            frontHand: Offset(13 + wave * 2, -25 - wave * 2));
        for (var i = 0; i < 3; i++) {
          oval(c, 92.0 + i * 69, 153.0 - i * 4, 23, 2.5,
              const Color(0x5596bdb7));
        }
        _drawLakePlants(c, p);
        return true;

      case 'amcs_solver_divergence':
      case 'ds_label_leakage':
      case 'ds_missing_data_audit':
      case 'econometrics_sign_flip':
        const x = 153.0;
        const y = 103.0;
        runner(c, const Offset(113, 147), false, true, 0, false, character,
            seated: true,
            gesture: 3 + wave * 1.6,
            expression: spriteExpression(false));
        _storyWorktop(c, 124, 124, 130, const Color(0xffd0b390));
        box(c, x - 5, y - 5, 55, 27, 2, const Color(0xff4f565a));
        box(c, x - 2, y - 2, 49, 20, 1.3, const Color(0xffe3ebe5));
        box(c, x - 9, y + 21, 63, 3, 1, const Color(0xff8c9795));
        if (id == 'ds_label_leakage' || id == 'ds_missing_data_audit') {
          for (var col = 0; col < 6; col++) {
            for (var row = 0; row < 3; row++) {
              final bad = id == 'ds_label_leakage'
                  ? col == 4
                  : (row + col * 7) % 5 == 0;
              box(c, x + col * 7.55, y + 1 + row * 5.4, 5.6, 3.7, .6,
                  bad ? const Color(0xffba7764) : const Color(0xff7ca69c));
            }
          }
        } else {
          final up = id == 'amcs_solver_divergence';
          for (var i = 0; i < 5; i++) {
            final a = up ? (i * i * .62) : i * 2.5;
            final b = up ? ((i + 1) * (i + 1) * .62) : (i + 1) * 2.5;
            line(
                c,
                x + 3 + 8.0 * i,
                y + (up ? 15 - a : 3 + a),
                x + 11 + 8.0 * i,
                y + (up ? 15 - b : 3 + b),
                const Color(0xffb87660),
                1.35);
          }
        }
        box(c, 210, 118, 27, 8, 1, const Color(0xfffaf2db));
        for (var i = 0; i < 3; i++) {
          line(c, 213, 119.5 + i * 1.75, 231.0 - i * 2, 119.5 + i * 1.75,
              const Color(0xff83958c), .5);
        }
        _drawReactionMark(c, const Offset(100, 90), p, puzzled: true);
        return true;

      case 'used_monitor_meetup':
        runner(c, const Offset(83, 151), false, true, 0, false, character,
            gesture: 4 + wave * 2, expression: spriteExpression(false));
        runner(c, const Offset(222, 151), true, false, 0, false,
            companion ?? character,
            expression: spriteExpression(true),
            frontHand: Offset(14, -21 + wave * 1.2));
        box(c, 147, 129, 39, 22, 2, const Color(0xffb88f66));
        line(c, 164, 130, 164, 149, const Color(0xffe3c198), 4);
        box(c, 139, 105, 49, 22, 2, const Color(0xff485254));
        box(c, 142, 108, 43, 16, 1, const Color(0xff91bdbd));
        line(c, 163, 128, 163, 132, const Color(0xff485254), 2.4);
        return true;

      case 'track_night_run':
        box(c, 0, 34, 300, 52, 0, const Color(0x9b283350));
        dot(c, 258, 50, 5.5, const Color(0xfff2e5b4));
        _drawOneWayTrackRun(c);
        return true;

      case 'pool_lane_checkin':
        _drawSwimmers(c, t);
        return true;

      case 'lawson_professor':
        final clerk = campusPersonStyle(null, 'npc:clerk');
        if (hasScenePartner) {
          runner(c, const Offset(81, 119), false, true, 0, false, character,
              actorStyle: clerk, scale: .78, paintGroundShadow: false);
        }
        box(c, 46, 112, 86, 18, 2, const Color(0xfffcf9ea));
        box(c, 46, 112, 86, 3, 1, const Color(0xff2c9d51));
        box(c, 46, 126, 86, 2.5, 1, const Color(0xff1689bd));
        runner(c, const Offset(144, 153), false, true, 0, false, character,
            expression: spriteExpression(false),
            frontHand: const Offset(11, -22));
        if (hasScenePartner) {
          runner(c, const Offset(217, 150), true, false, 0, false,
              companion ?? character,
              castFriend: companion != null,
              gesture: 4 + wave * 2,
              expression: spriteExpression(true));
        }
        box(c, 155, 124, 6, 10, 1.6, const Color(0xfff2e5c6));
        return true;

      case 'library_tea_room':
        runner(c, const Offset(89, 149), false, true, 0, false, character,
            seated: true, expression: spriteExpression(false));
        if (hasScenePartner) {
          runner(c, const Offset(200, 149), true, false, 0, false,
              companion ?? character,
              seated: true, expression: spriteExpression(true));
        }
        _storyWorktop(c, 104, 125, 81, const Color(0xff8d6550));
        box(c, 108, 131, 73, 4, 2, const Color(0xff8a6551));
        line(c, 115, 135, 122, 145, const Color(0xff815940), 1.3);
        line(c, 174, 135, 167, 145, const Color(0xff815940), 1.3);
        oval(c, 147, 123, 14, 8, const Color(0xff9c7555));
        line(c, 153, 122, 157, 119, const Color(0xff9c7555), 2);
        for (final x in [126.0, 169.0]) {
          oval(c, x, 125, 7, 3.2, const Color(0xffcad1b6));
          if (sceneAmbientPhase != null) {
            line(c, x, 122, x + wave * 2, 115, const Color(0x99eae3c7), 1);
          }
        }
        return true;
    }
    return false;
  }

  void _drawInterviewGroup(Canvas c, double p, {required bool interview}) {
    for (var i = 0; i < (hasScenePartner ? 3 : 1); i++) {
      runner(c, Offset(75 + i * 74.0, 148), false, i != 2, 0, false, character,
          actorStyle: i == 0
              ? null
              : campusPersonStyle(null,
                  i == 1 ? 'npc:interview-speaker' : 'npc:recording-crew'),
          expression: spriteExpression(i > 0),
          gesture: 2 + ((p + i * .26) % 1) * 2,
          seated: i != 2,
          scale: .84);
    }
    _storyWorktop(c, 88, 129, 108, const Color(0xffb79677));
    box(c, 131, 120, 14, 8, 1.7, const Color(0xff596a70));
    dot(c, 141, 123, 1.1, const Color(0xffd37f68));
    if (interview) {
      box(c, 154, 124, 20, 5, 1, const Color(0xffeee5ce));
      line(c, 156, 125.6, 169, 125.6, const Color(0xff9baba0), .7);
    } else {
      box(c, 154, 101, 25, 22, 1.4, const Color(0xff69818d));
      box(c, 156, 104, 21, 16, 1, const Color(0xffe2eadf));
      line(c, 158, 114, 175, 114, const Color(0xff8cac96), 1);
      dot(c, 158 + 16 * p, 114, 1.3, const Color(0xffd37f68));
    }
  }

  void _drawSeatingEntrance(Canvas c, double phase) {
    final animated = sceneAmbientPhase != null && progress < _resultStart;
    const padding = Color(0xff5e465e);
    const rim = Color(0xffae7982);
    // Redraw the audience area in layers: aisle, chair backs, figures, near seat lips.
    box(c, 0, 132, 300, 30, 0, const Color(0xff3f344b));
    line(c, 17, 138, 32, 157, const Color(0xffaa8176), 1);
    line(c, 282, 138, 267, 157, const Color(0xffaa8176), 1);
    for (var row = 0; row < 2; row++) {
      final y = 137 + row * 13.0;
      for (var i = 0; i < 8; i++) {
        final x = 43 + i * 28.0;
        box(c, x - 9, y - 9, 19, 12, 2.4, padding);
        line(c, x - 7, y - 8, x + 7, y - 8, rim, .9);
      }
      for (var i = 0; i < 4; i++) {
        final player = i == 0 && row == 1;
        final partner = i == 2 && row == 1;
        final slot = player ? 0 : partner ? 1 : row == 0 ? 2 + i : i == 1 ? 6 : 7;
        final u = !animated
            ? 1.0
            : Curves.easeInOut.transform(
                (castSeconds(slot) / 1.75).clamp(0.0, 1.0));
        final seated = u >= 1;
        final sway = seated && sceneAmbientPhase != null
            ? math.sin(castPhase(phase, slot) * 2 * math.pi)
            : 0.0;
        final humming = seated && sway > .56 && (player || partner);
        if (!player && !hasScenePartner) continue;
        final side = i.isEven;
        final destination = 43.0 + (i * 2 + row) * 28;
        final start = side ? -14.0 - row * 8 : 317.0 + row * 8;
        final x = start + (destination - start) * u;
        runner(c, Offset(x, y + 9), partner, side,
            seated ? 0 : math.sin(u * 22), false,
            partner ? companion ?? character : character,
            scale: row == 0 ? .44 : .56,
            seated: seated,
            lockPosition: true,
            headTilt: sway * .085,
            headShift: sway * .6,
            actorStyle: player || partner
                ? null
                : campusPersonStyle(null, 'npc:audience-$row-$i'),
            expression: humming
                ? CampusSpriteExpression.talk
                : sway > 0
                    ? CampusSpriteExpression.smile
                    : CampusSpriteExpression.calm);
        if (humming) {
          _drawSoftNote(c, x + (side ? 8 : -8), y - 24 - sway * 6,
              const Color(0xfff8e1ad).withValues(alpha: (sway - .56) * 1.9));
        }
      }
      for (var i = 0; i < 8; i++) {
        final x = 43 + i * 28.0;
        box(c, x - 10, y + 5, 21, 3.5, 1.8, rim);
      }
    }
    if (hasScenePartner) {
      runner(c, Offset(150 + math.sin(phase * 6.28) * 2, 114), false, true, 0,
          false, character,
          actorStyle: campusPersonStyle(null, 'npc:stage-performer'),
          scale: .63,
          gesture: 4 + math.sin(phase * 6.28) * 2);
    }
  }

  void _drawAbWaterCourt(Canvas c) {
    box(c, 0, 34, 300, 128, 0, const Color(0xffdce9da));
    box(c, 23, 44, 255, 37, 0, const Color(0xffc2cdc7));
    box(c, 30, 50, 240, 24, 0, const Color(0xff9eafb0));
    for (var i = 0; i < 13; i++) {
      line(c, 36 + i * 18.8, 51, 36 + i * 18.8, 74, const Color(0xffd8d9ca),
          1.2);
    }
    box(c, 0, 100, 300, 62, 0, const Color(0xffc3bead));
    box(c, 118, 86, 64, 43, 1, const Color(0xffa99c89));
    for (var i = 0; i < 6; i++) {
      final inset = 10 - i * 2.0;
      box(c, 118 + inset, 88 + i * 6.4, 64 - inset * 2, 5, .4,
          i.isEven ? const Color(0xffd3c7af) : const Color(0xffc2b59f));
    }
    for (final (a, b, d, e) in [
      (25.0, 103.0, 114.0, 16.0),
      (197.0, 275.0, 285.0, 188.0),
    ]) {
      final basin = _storyPolygon(
          [Offset(a, 93), Offset(b, 93), Offset(d, 126), Offset(e, 126)]);
      fill(c, basin, const Color(0xff80aead));
      outline(c, basin, const Color(0xffe3d6ba), 4);
      for (var i = 0; i < 4; i++) {
        final p = sceneAmbientPhase ?? 0;
        final x = a + 11 + (i * 17 + p * 16) % 56;
        line(c, x, 101 + i * 4, x + 8 + i * .6, 101 + i * 4,
            const Color(0xffbedbd0), .85);
      }
    }
    box(c, 198, 80, 35, 9, 1, const Color(0xffe4d9c0));
    final sign = TextPainter(
      text: const TextSpan(
          text: 'YiDKU',
          style: TextStyle(
              fontSize: 6.8,
              color: Color(0xff516e72),
              fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    sign.paint(c, Offset(215.5 - sign.width / 2, 80));
    sign.dispose();
  }

  void _drawReactionMark(Canvas c, Offset anchor, double phase,
      {required bool puzzled}) {
    if (sceneAmbientPhase == null) return;
    final q = ((phase - .38) / .23);
    if (q <= 0 || q >= 1) return;
    final a = math.sin(q * math.pi);
    c.save();
    c.translate(anchor.dx, anchor.dy - 4 * q);
    final ink = (puzzled ? const Color(0xff647382) : const Color(0xffa66748))
        .withValues(alpha: a);
    oval(c, 0, 0, 15, 15, const Color(0xfffff3dc).withValues(alpha: a));
    dot(c, 0, 4.2, .84, ink);
    if (puzzled) {
      outline(
          c,
          Path()
            ..moveTo(-2.5, -2.2)
            ..cubicTo(-2.5, -7, 4.3, -6, 2.4, -1.5)
            ..quadraticBezierTo(0, -.2, 0, 1.5),
          ink,
          1.3);
    } else {
      line(c, 0, -4.2, 0, 1.5, ink, 1.5);
    }
    c.restore();
  }
}
