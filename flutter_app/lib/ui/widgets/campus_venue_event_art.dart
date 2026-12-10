part of 'campus_event_scene.dart';

extension _CampusLocationRevamps on _EventPainter {
  void _drawArcadeDate(Canvas c) {
    final p = sceneAmbientPhase ?? .28;
    final wave = math.sin(2 * math.pi * p);

    box(c, 121, 75, 57, 77, 4, const Color(0xff606784));
    box(c, 127, 80, 45, 7, 1, const Color(0xffd8a16b));
    _propBox(c, 127, 91, 45, 27, 2, const Color(0xff333e55));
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
        frontHand: CampusHandPose.raise);
    runner(c, const Offset(205, 150), true, false, 0, false,
        _partner,
        expression: spriteExpression(true),
        frontHand: CampusHandPose.chest);
  }

  void _drawInternDesk(Canvas c) {
    final p = sceneAmbientPhase ?? .28;
    final wave = math.sin(2 * math.pi * p);

    _drawDeskSeatPair(
      c,
      deskX: 127,
      deskY: 124,
      deskWidth: 117,
      feetY: 147,
      leftSeatX: 110,
      topColor: const Color(0xffc2ad92),
      drawActors: (canvas) {
        runner(canvas, const Offset(110, 147), false, true, 0, false, character,
            seated: true,
            expression: spriteExpression(false),
            frontHand: CampusHandPose.desk,
            handMotion: .5 + .5 * wave);
      },
      drawDeskProps: (canvas, top) {
        top.place(canvas, (canvas) {
        _propBox(canvas, 153, 97, 43, 22, 2, const Color(0xff616e72));
        box(canvas, 156, 100, 37, 16, 1, const Color(0xffdde6dd));
        box(canvas, 172, 119, 5, 6, 0, const Color(0xff616e72));
        for (var i = 0; i < 3; i++) {
          line(canvas, 160, 103 + i * 4.0, 182.0 - i * 2, 103 + i * 4.0,
              const Color(0xff9caf9e), .8);
        }
        box(canvas, 207, 119, 18, 6, 1, const Color(0xfff3e5c3));
        }, artContact: const Offset(185.5, 124), depth: 0);
      },
    );
  }

  void _drawPersonalNap(Canvas c) {
    final p = sceneAmbientPhase ?? .28;
    final wave = math.sin(2 * math.pi * p);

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
  }

  void _drawDormReplay(Canvas c) {
    final p = sceneAmbientPhase ?? .28;

    _drawDeskSeatPair(
      c,
      deskX: 118,
      deskY: 126,
      deskWidth: 115,
      feetY: 151,
      leftSeatX: 98,
      topColor: const Color(0xffc1aa90),
      drawActors: (canvas) {
        runner(canvas, const Offset(98, 151), false, true, 0, false, character,
            seated: true, expression: spriteExpression(false));
      },
      drawDeskProps: (canvas, top) {
        top.place(canvas, (canvas) {
        _propBox(canvas, 139, 79, 72, 45, 2, const Color(0xff677381));
        box(canvas, 142, 82, 66, 39, 1, const Color(0xffd8e1dc));
        if (hasScenePartner) {
          for (var i = 0; i < 3; i++) {
            final x = 144 + i * 21.0;
            box(canvas, x, 86, 19, 21, 1, const Color(0xffb6c3c6));
            runner(canvas, Offset(x + 9.5, 107), false, true, 0, false,
                character,
                scale: .28,
                actorStyle: campusPersonStyle(null, 'npc:replay-$i'));
          }
        }
        box(canvas, 172, 123, 6, 3, .6, const Color(0xff677381));
        box(canvas, 165, 125, 20, 2, .6, const Color(0xff677381));
        line(canvas, 146, 115, 204, 115, const Color(0xff819597), .75);
        dot(canvas, 146 + p * 58, 115, 1.5, const Color(0xffbb7d70));
        }, artContact: const Offset(175.5, 126), depth: 0);
      },
    );
  }

  void _drawLateNightCampusRadio(Canvas c) {
    final p = sceneAmbientPhase ?? .28;

    // The classmate is on the campus radio, not physically at the lake.
    runner(c, const Offset(127, 145), false, true, 0, false, character,
        expression: spriteExpression(false),
        frontHand: CampusHandPose.raise);
    box(c, 139, 113, 6, 10, 1, const Color(0xff465461));
    box(c, 140, 114, 4, 6, 1, const Color(0xffbfd6df));
    for (var i = 0; i < 4; i++) {
      final h = 1.2 + 2.8 * math.sin(p * 6.28 + i).abs();
      line(c, 152 + i * 2.0, 115 - h, 152 + i * 2.0, 115 + h,
          const Color(0xffc1d9d9), .8);
    }
  }

  void _drawTeammateMissing(Canvas c) {
    _drawDeskSeatPair(
      c,
      deskX: 116,
      deskY: 125,
      deskWidth: 109,
      feetY: 147,
      leftSeatX: 97,
      topColor: const Color(0xffd4b99c),
      drawActors: (canvas) {
        runner(canvas, const Offset(97, 147), false, true, 0, false, character,
            seated: true,
            expression: spriteExpression(false),
            frontHand: CampusHandPose.raise);
      },
      drawDeskProps: (canvas, top) {
        top.place(canvas, (canvas) {
        _propBox(canvas, 154, 100, 46, 25, 2, const Color(0xff585d66));
        box(canvas, 157, 103, 40, 19, 1, const Color(0xffdbe1e0));
        for (var i = 0; i < 3; i++) {
          dot(canvas, 161 + i * 13, 109, 2.2, const Color(0xff9a9da4));
          line(canvas, 159 + i * 13, 116, 165 + i * 13, 116,
              const Color(0xffab8390), .8);
        }
        }, artContact: const Offset(170.5, 125), depth: 0);
        _storyStudyChair(canvas, 239, 134);
      },
    );
  }

  void _drawEnvironmentSensorDrift(Canvas c) {
    final p = sceneAmbientPhase ?? .28;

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
        frontHand: CampusHandPose.raise);
    for (var i = 0; i < 3; i++) {
      oval(c, 92.0 + i * 69, 153.0 - i * 4, 23, 2.5,
          const Color(0x5596bdb7));
    }
    _drawLakePlants(c, p);
  }

  void _drawDataAuditScreen(Canvas c, {required String mode}) {
    final p = sceneAmbientPhase ?? .28;
    final wave = math.sin(2 * math.pi * p);

    const x = 153.0;
    const y = 103.0;
    _drawDeskSeatPair(
      c,
      deskX: 124,
      deskY: 124,
      deskWidth: 130,
      feetY: 147,
      leftSeatX: 113,
      topColor: const Color(0xffd0b390),
      drawActors: (canvas) {
        runner(canvas, const Offset(113, 147), false, true, 0, false, character,
            seated: true,
            frontHand: CampusHandPose.desk,
            handMotion: .5 + .5 * wave,
            expression: spriteExpression(false));
      },
      drawDeskProps: (canvas, top) {
        top.place(canvas, (canvas) {
        box(canvas, x - 5, y - 5, 55, 27, 2, const Color(0xff4f565a));
        box(canvas, x - 2, y - 2, 49, 20, 1.3, const Color(0xffe3ebe5));
        box(canvas, x - 9, y + 21, 63, 3, 1, const Color(0xff8c9795));
        if (mode != 'divergence') {
          for (var col = 0; col < 6; col++) {
            for (var row = 0; row < 3; row++) {
              final bad = mode == 'leakage'
                  ? col == 4
                  : (row + col * 7) % 5 == 0;
              box(canvas, x + col * 7.55, y + 1 + row * 5.4, 5.6, 3.7, .6,
                  bad ? const Color(0xffba7764) : const Color(0xff7ca69c));
            }
          }
        } else {
          for (var i = 0; i < 5; i++) {
            final a = i * i * .62;
            final b = (i + 1) * (i + 1) * .62;
            line(
                canvas,
                x + 3 + 8.0 * i,
                y + 15 - a,
                x + 11 + 8.0 * i,
                y + 15 - b,
                const Color(0xffb87660),
                1.35);
          }
        }
        box(canvas, 210, 118, 27, 8, 1, const Color(0xfffaf2db));
        for (var i = 0; i < 3; i++) {
          line(canvas, 213, 119.5 + i * 1.75, 231.0 - i * 2,
              119.5 + i * 1.75, const Color(0xff83958c), .5);
        }
        }, artContact: const Offset(189, 125), depth: 0);
      },
    );
    _drawReactionMark(c, const Offset(100, 90), p, puzzled: true);
  }

  void _drawInterviewGroup(Canvas c, double p, {required bool interview}) {
    final leftTalking = p < .52;
    _drawRecordingDeskRig(
      c,
      leftSeatX: 96,
      rightSeatX: hasScenePartner ? 204 : null,
      deskX: 114,
      deskWidth: 72,
      deskY: 128,
      feetY: 148,
      scale: .86,
      phase: p,
      leftTalking: leftTalking,
      rightTalking: !leftTalking,
      showMonitor: false,
      showScript: interview,
      topColor: const Color(0xffb79677),
      drawActors: (canvas) {
        runner(canvas, const Offset(96, 148), false, true, 0, false, character,
            expression: spriteExpression(false),
            frontHand: CampusHandPose.desk,
            handMotion: p % 1,
            seated: true,
            scale: .86);
        if (hasScenePartner) {
          runner(canvas, const Offset(204, 148), true, false, 0, false,
              _partner,
              expression: spriteExpression(true),
              frontHand: CampusHandPose.desk,
              handMotion: (p + .35) % 1,
              seated: true,
              scale: .86);
          runner(canvas, const Offset(250, 149), false, false, 0, false,
              character,
              actorStyle: campusPersonStyle(null, 'npc:recording-crew'),
              expression: spriteExpression(true),
              handMotion: (p + .52) % 1,
              seated: false,
              scale: .82);
        }
      },
    );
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
            partner ? _partner : character,
            scale: row == 0 ? .44 : .56,
            seated: seated,
            seatSupport: _SeatSupport.builtIn,
            blocking: CampusActorBlocking.fixedMark,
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
        if (seated && (player || partner)) {
          _drawSoftNote(c, x + (side ? 14 : -14), y - 25,
              const Color(0xfff8e1ad), delay: .78 + slot * .73);
        }
      }
      for (var i = 0; i < 8; i++) {
        final x = 43 + i * 28.0;
        box(c, x - 10, y + 5, 21, 3.5, 1.8, rim);
      }
    }
    if (hasScenePartner) {
      runner(c, const Offset(150, 114), false, true, 0,
          false, character,
          actorStyle: campusPersonStyle(null, 'npc:stage-performer'),
          scale: .63,
          frontHand: CampusHandPose.raise,
          handMotion: .5 + .5 * math.sin(phase * 6.28));
    }
  }

  void _drawAbWaterCourtCast(Canvas c) {
    final u = sceneAmbientPhase == null || progress >= _resultStart
        ? 1.0
        : Curves.easeOutCubic.transform((timelineMilliseconds / 1650).clamp(0.0, 1.0));
    final stride = u < .99 ? .46 * math.sin(u * 5 * math.pi) : 0.0;
    runner(c, Offset(74 + 45 * u, 151), false, true, stride, false, character,
        blocking: CampusActorBlocking.fixedMark);
    if (hasScenePartner) {
      final join = sceneAmbientPhase == null || progress >= _resultStart
          ? 1.0
          : Curves.easeOutCubic.transform(
              (castSeconds(1) / 1.65).clamp(0.0, 1.0));
      final step = join > 0 && join < 1
          ? campusActorTravelStride(42 * join, 1)
          : 0.0;
      runner(c, Offset(225 - 42 * join, 149), true, false, step, false,
          _partner, blocking: CampusActorBlocking.fixedMark);
    }
  }

  void _drawAbFacade(Canvas c) {
    const cloud = Color(0xfff6f8f5);
    const trim = Color(0xffe4e6e1);
    const shade = Color(0xffbccacb);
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
      _drawDkuDaylightGlass(c, Rect.fromLTWH(x + 2, 64, 43, 13));
      _drawDkuDaylightGlass(c, Rect.fromLTWH(x + 2, 80, 43, 7));
      for (var i = 1; i < 4; i++) {
        line(c, x + i * 11.5, 63, x + i * 11.5, 88, trim, .9);
      }
    }
    box(c, 113, 52, 67, 53, 0, cloud);
    _drawDkuDaylightGlass(c, const Rect.fromLTWH(120, 57, 53, 25));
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
    _propBox(c, 118, 104, 64, 25, 1, const Color(0xffa9a497));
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
