part of 'campus_event_scene.dart';

/// Use elapsed time for the one-shot walk, and only wrap the seated motion.
@visibleForTesting
({double entry, double sway}) campusTheatreSeatMotion(double? seconds,
    int slot, {required double speed, required double period}) {
  if (seconds == null) return (entry: 1.0, sway: 0.0);
  final age = campusActorBeatSeconds(seconds, slot, speed: speed);
  const entrance = 1.75;
  final entry = age + 1e-9 >= entrance
      ? 1.0
      : Curves.easeInOut.transform((age / entrance).clamp(0.0, 1.0));
  final seatedAge = math.max(0.0, age - entrance);
  final sway = math.sin(seatedAge / period * 2 * math.pi) *
      (seatedAge / .35).clamp(0.0, 1.0);
  return (entry: entry, sway: sway);
}

extension _CampusLocationRevamps on _EventPainter {
  bool _drawLocationRevamp(Canvas c, double t) {
    final p = sceneAmbientPhase ?? .28;
    final wave = math.sin(2 * math.pi * p);
    switch (id) {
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
        _drawNappingActor(c, const Offset(163, 122), scale: 1.06);
        final breath = sceneAmbientPhase == null ? 0.0 : wave * 1.05;
        box(c, 148, 112 - breath, 82, 22 + breath, 5,
            const Color(0xff9db4a5));
        box(c, 147, 113 - breath, 4, 20 + breath, 2,
            const Color(0xffb7c9b8));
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
        // The classmate is on the campus radio, not physically at the lake.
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
        const wall = Color(0xffeee4d1), wood = Color(0xffa58062);
        const frame = Color(0xff5c696b);
        box(c, 0, 34, 300, 128, 0, wall);
        _drawInteriorFloor(c, 113, const Color(0xffb0967c));
        line(c, 0, 112, 300, 112, const Color(0xffc4ad91), 1.0);
        box(c, 71, 44, 77, 53, 1.2, const Color(0xffb5c5bd));
        for (final x in [74.0, 107.0, 145.0]) {
          line(c, x, 45, x, 97, const Color(0xffe2d4bb), 1.7);
        }
        box(c, 169, 53, 35, 55, 1.2, wood);
        box(c, 173, 58, 27, 49, .5, const Color(0xffc4a584));
        dot(c, 195, 84, 1.2, frame);
        box(c, 218, 87, 61, 28, 3, const Color(0xff8c9b87));
        box(c, 220, 102, 56, 11, 2.1, const Color(0xffa8af9a));
        for (final x in [222.0, 273.0]) {
          box(c, x, 113, 2.5, 4, .4, wood);
        }
        _drawTimedEnvironment(c, location: CampusSetting.dormLounge);
        runner(c, const Offset(91, 151), false, true, 0, false, character,
            gesture: 4 + wave * 2, expression: spriteExpression(false));
        runner(c, const Offset(202, 151), true, false, 0, false,
            companion ?? character,
            expression: spriteExpression(true),
            frontHand: Offset(12, -21 + wave * 1.2));
        oval(c, 149, 151, 77, 4, const Color(0x3b624c42));
        for (final x in [121.0, 174.0]) {
          line(c, x, 132, x, 151, wood, 2.7);
        }
        box(c, 115, 128, 65, 6, .8, wood);
        box(c, 128, 103, 42, 21, 1.5, frame);
        box(c, 130, 105, 38, 17, .8, const Color(0xff9ebfc0));
        line(c, 149, 123, 149, 128, frame, 2);
        box(c, 143, 126, 12, 2, .5, frame);
        line(c, 165, 124, 163, 129, frame, .55);
        box(c, 241, 132, 25, 16, .8, const Color(0xffbc9b72));
        line(c, 241, 133, 252, 128, wood, 1.5);
        line(c, 266, 133, 256, 127, wood, 1.5);
        return true;

      case 'track_night_run':
        dot(c, 258, 50, 5.5, const Color(0xfff2e5b4));
        _drawOneWayTrackRun(c);
        return true;

      case 'pool_lane_checkin':
        _drawSwimmers(c, t);
        return true;

      case 'familymart_professor':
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
      final speaker = i == 1;
      runner(c, Offset(75 + i * 74.0, 148), speaker, i != 2, 0, false,
          speaker ? companion ?? character : character,
          actorStyle: i == 2 ? campusPersonStyle(null, 'npc:recording-crew') : null,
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
    final seconds = sceneAmbientPhase == null ? null : timelineMilliseconds / 1000;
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
        final motion = campusTheatreSeatMotion(seconds, slot,
            speed: spriteMotionSpeed, period: spriteLoopSeconds);
        final u = progress >= _resultStart ? 1.0 : motion.entry;
        final seated = u >= 1;
        final sway = motion.sway;
        final humming = seated && sway > .56 && (player || partner);
        if (!player && !hasScenePartner) continue;
        final side = i.isEven;
        final destination = 43.0 + (i * 2 + row) * 28;
        final start = side ? -14.0 - row * 8 : 317.0 + row * 8;
        final x = start + (destination - start) * u;
        runner(c, Offset(x, y + 9), partner, side,
            seated ? 0 : campusActorTravelStride((x - start).abs(), row == 0 ? .44 : .56), false,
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

  void _drawAbWaterCourtCast(Canvas c) {
    final u = sceneAmbientPhase == null || progress >= _resultStart
        ? 1.0
        : Curves.easeOutCubic.transform((timelineMilliseconds / 1650).clamp(0.0, 1.0));
    final stride = u < .99 ? .46 * math.sin(u * 5 * math.pi) : 0.0;
    runner(c, Offset(74 + 45 * u, 151), false, true, stride, false, character,
        lockPosition: true);
    if (hasScenePartner) {
      final join = sceneAmbientPhase == null || progress >= _resultStart
          ? 1.0
          : Curves.easeOutCubic.transform(
              (castSeconds(1) / 1.65).clamp(0.0, 1.0));
      final step = join > 0 && join < 1
          ? campusActorTravelStride(42 * join, 1)
          : 0.0;
      runner(c, Offset(225 - 42 * join, 149), true, false, step, false,
          companion ?? character, lockPosition: true);
    }
  }

  void _drawAbFacade(Canvas c) {
    const cloud = Color(0xfff6f8f5);
    const trim = Color(0xffe4e6e1);
    const shade = Color(0xffbccacb);
    const glass = Color(0xff74949f);
    box(c, 0, 34, 300, 78, 0, const Color(0xffa9cedf));
    for (final (x, y) in [(42.0, 44.0), (242.0, 41.0)]) {
      oval(c, x, y + 4, 49, 6, cloud);
      oval(c, x - 8, y + 1, 22, 8, cloud);
      oval(c, x + 6, y + 1, 21, 7, cloud);
    }
    // Connected wings, the taller glazed centre and recessed entrance
    // follow the two waterfront reference photographs.
    box(c, 9, 57, 282, 48, 0, cloud);
    box(c, 6, 56, 288, 3, 0, trim);
    for (final x in [16.0, 65.0, 180.0, 230.0]) {
      box(c, x, 62, 47, 27, 0, shade);
      box(c, x + 2, 64, 43, 13, 0, glass);
      box(c, x + 2, 80, 43, 7, 0, glass);
      for (var i = 1; i < 4; i++) {
        line(c, x + i * 11.5, 63, x + i * 11.5, 88, trim, .9);
      }
    }
    box(c, 113, 52, 67, 53, 0, cloud);
    box(c, 120, 57, 53, 25, 0, glass);
    for (final x in [131.0, 143.0, 156.0, 168.0]) {
      line(c, x, 57, x, 82, trim, 1);
    }
    box(c, 130, 83, 33, 21, 0, const Color(0xff496875));
    box(c, 133, 86, 27, 18, 0, const Color(0xff9eb9c1));
    line(c, 146.5, 86, 146.5, 104, cloud, 1);
    line(c, 143, 94, 143, 98, trim, .85);
    line(c, 150, 94, 150, 98, trim, .85);
    box(c, 125, 81, 43, 3, 0, trim);
    box(c, 0, 104, 300, 58, 0, const Color(0xffc9c6bb));
  }

  void _drawCatLaneAtAb(Canvas c) {
    _drawAbFacade(c);
    box(c, 0, 105, 300, 7, 0, const Color(0xff9aad88));
    for (final x in [33.0, 84.0, 198.0, 263.0]) {
      oval(c, x, 106, 35, 8, const Color(0xff839a7e));
    }
    for (final y in [119.0, 148.0]) {
      line(c, 0, y, 300, y, const Color(0xffdedbd0), 1);
    }
    oval(c, 157, 145, 232, 6, const Color(0x35725f4b));
    box(c, 47, 133, 220, 12, 1, const Color(0xffaaa9a1));
    box(c, 44, 131, 226, 3, .7, const Color(0xffd5d0c2));
    box(c, 51, 128, 212, 4, 1, const Color(0xffad8969));
    line(c, 52, 129, 262, 129, const Color(0xffd2ae87), .65);
  }

  void _drawAbWaterCourt(Canvas c) {
    _drawAbFacade(c);
    box(c, 118, 104, 64, 25, 1, const Color(0xffa9a497));
    for (var i = 0; i < 6; i++) {
      final inset = 10 - i * 2.0;
      box(c, 118 + inset, 104 + i * 4, 64 - inset * 2, 3.6, .4,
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
    box(c, 198, 94, 35, 9, 1, const Color(0xffe4d9c0));
    final sign = TextPainter(
      text: const TextSpan(
          text: 'YiDKU',
          style: TextStyle(
              fontSize: 6.8,
              color: Color(0xff516e72),
              fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    sign.paint(c, Offset(215.5 - sign.width / 2, 94));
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
