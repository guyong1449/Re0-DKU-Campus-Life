part of 'campus_event_scene.dart';

extension _CampusSceneLiveCues on _EventPainter {
  void _queueActorSceneCue(Offset feet, CampusSpriteExpression face,
      bool companion, bool facingRight, Rect actor, _ActorCueTrack track,
      {required int motionSlot}) {
    final seconds = spriteMotionSeconds;
    if (spec.activity == CampusSceneActivity.watchSunset ||
        seconds == null || sceneAmbientPhase == null ||
        progress >= _resultStart || feet.dx < 18 || feet.dx > 282) {
      return;
    }
    final classroom = spec.cueMode == CampusSceneCueMode.classroom;
    final phoneChat = spec.cueMode == CampusSceneCueMode.phoneMessage;
    String? message;
    var opacity = 0.0;
    if (classroom) {
      final cue = campusClassroomCue(seconds, _castHash(id) + reactionVariant * 13);
      if (cue?.professor == companion && cue != null) {
        message = cue.mark;
        opacity = cue.opacity;
      }
    } else if (phoneChat && !companion) {
      message = '…';
      opacity = CampusSceneCueTiming.opacity(
          seconds % CampusSceneCueTiming.period - .9);
    }

    var age = 0.0;
    var effect = message != null && opacity > 0 ? message : null;
    if (!classroom && !phoneChat) {
      final candidate = switch (face) {
        CampusSpriteExpression.surprise || CampusSpriteExpression.squeeze => '!',
        CampusSpriteExpression.stern || CampusSpriteExpression.smirk
          when spec.activity == CampusSceneActivity.debug ||
               spec.activity == CampusSceneActivity.revision => '?',
        CampusSpriteExpression.talk => '…',
        CampusSpriteExpression.smile || CampusSpriteExpression.grin ||
        CampusSpriteExpression.bright => 'star',
        CampusSpriteExpression.calm ||
        CampusSpriteExpression.smirk ||
        CampusSpriteExpression.stern ||
        CampusSpriteExpression.tired ||
        CampusSpriteExpression.sad ||
        CampusSpriteExpression.blink =>
          spec.activity == CampusSceneActivity.jog ? 'motion' : null,
      };
      final sharedStart = .85 + (_castHash(id) % 17) * .047;
      final canStart = !spriteTravel.values.any((other) {
        if (identical(other.sceneCue, track)) return false;
        final age = seconds - other.sceneCue.startedAt;
        return age >= 0 && age < CampusSceneCueTiming.actorStartGap;
      });
      final active = track.sample(seconds, candidate,
          sharedStart + motionSlot * CampusSceneCueTiming.actorStartGap,
          canStart);
      if (active == null) return;
      (effect, age) = active;
      opacity = CampusSceneCueTiming.opacity(age);
    }
    if (effect == null || opacity <= 0) return;
    final smiling = effect == 'star';
    final speaking = !smiling && effect != 'motion';

    final fromRight = !facingRight;
    final sideGap = smiling ? 13.0 : 16.0;
    final rise = speaking ? 0.0 : (age / CampusSceneCueTiming.duration) * 6;
    final candidates = <Rect>[
      for (final right in [fromRight, !fromRight])
        for (final lift in [0.0, 9.0])
          Rect.fromCenter(
              center: Offset(right ? actor.right + sideGap : actor.left - sideGap,
                  actor.top + 5 - rise - lift),
              width: speaking ? 23 : 15, height: speaking ? 25 : 13),
    ];
    final mark = effect;
    final alpha = opacity;
    final queue = speaking ? _sceneSpeech : _sceneActorEffects;
    queue.add((candidates: candidates, actor: actor, draw: (canvas, slot) {
      final at = slot.center;
      if (speaking) {
        _drawActorBubble(canvas, at, actor.center.dx, mark, alpha);
      } else if (smiling) {
        final shade = CampusScenePalette.warmStar.withValues(alpha: alpha * .90);
        final towardActor = at.dx < actor.center.dx ? 1.0 : -1.0;
        _paintSceneGlint(canvas, at.dx + towardActor, at.dy, 4.4, shade);
        dot(canvas, at.dx - 5.3 * towardActor, at.dy - 3, 1.15, shade);
      } else {
        final shade = CampusScenePalette.accent(const Color(0xffe9e0d0))
            .withValues(alpha: alpha * .78);
        line(canvas, at.dx - 4, at.dy, at.dx + 2, at.dy - 1.4, shade, 1);
        line(canvas, at.dx - 5, at.dy + 3, at.dx, at.dy + 2, shade, 1);
      }
    }));
  }

  void _drawActorBubble(Canvas c, Offset center, double feetX, String mark,
      double opacity) {
    if (opacity <= 0) return;
    final tail = feetX < center.dx ? -1.0 : 1.0;
    final border = CampusScenePalette.bubbleOutline.withValues(alpha: opacity * .92);
    final ink = const Color(0xff485863).withValues(alpha: opacity);
    c.save();
    c.translate(center.dx, center.dy);
    c.save();
    c.scale(tail, 1);
    const round = Rect.fromLTWH(-10, -10, 20, 20);
    final shape = Path()
      ..arcTo(round, 1.25, 2 * math.pi - .55, true)
      ..quadraticBezierTo(8, 9.5, 8.5, 12)
      ..quadraticBezierTo(5.7, 11.5, 10 * math.cos(1.25), 10 * math.sin(1.25))
      ..close();
    fill(c, shape, Colors.white.withValues(alpha: opacity));
    outline(c, shape, border, .42);
    c.restore();
    switch (mark) {
      case '…':
        for (final x in [-3.8, 0.0, 3.8]) {
          dot(c, x, .65, 1, ink);
        }
      case '?':
        outline(c, Path()
          ..moveTo(-2.7, -2.1)
          ..cubicTo(-2.8, -6, 3.7, -6, 2.5, -2)
          ..quadraticBezierTo(1.8, -.5, 0, .3)
          ..lineTo(0, 1.65), ink, 1.3);
        dot(c, 0, 4, .85, ink);
      case '!':
        line(c, 0, -4.9, 0, 1.5, ink, 1.45);
        dot(c, 0, 4, .85, ink);
    }
    c.restore();
  }

  void _drawTimedPropGlint(Canvas c, Offset at, double radius, Color shade,
      {double delay = .65, double rise = 7}) {
    final seconds = spriteMotionSeconds;
    if (seconds == null || sceneAmbientPhase == null ||
        progress >= _resultStart) {
      return;
    }
    final cue = CampusSceneCueTiming.sample(seconds, delay: delay);
    final alpha = cue.opacity;
    if (alpha == 0) return;
    final drift = cue.progress;
    _drawSceneGlint(c, at.dx + drift * 2, at.dy - rise * drift, radius,
        shade.withValues(alpha: alpha * shade.a));
  }

  bool _isIndoorAtmosphere(CampusSetting room) =>
      campusFloorFor(room) == CampusFloor.aisle ||
      room == CampusSetting.library ||
      room == CampusSetting.readingWindows ||
      room == CampusSetting.theatre ||
      room == CampusSetting.gallery ||
      room == CampusSetting.lecture ||
      room == CampusSetting.dorm ||
      room == CampusSetting.clubroom ||
      room == CampusSetting.pianoRoom ||
      room == CampusSetting.kitchen ||
      room == CampusSetting.workshop ||
      room == CampusSetting.pool ||
      room == CampusSetting.pizzeria ||
      room == CampusSetting.chicken ||
      room == CampusSetting.cafe ||
      room == CampusSetting.laundry ||
      room == CampusSetting.arcade ||
      room == CampusSetting.dining ||
      room == CampusSetting.trayReturn ||
      room == CampusSetting.lab ||
      room == CampusSetting.hackathon ||
      room == CampusSetting.convenienceStore ||
      room == CampusSetting.corporateOffice ||
      room == CampusSetting.railStation ||
      room == CampusSetting.airportTerminal;

  bool _isWatersideAtmosphere(CampusSetting room) =>
      room == CampusSetting.lake ||
      room == CampusSetting.bayBalcony ||
      room == CampusSetting.bayBikePath ||
      room == CampusSetting.academicWaterCourt ||
      room == CampusSetting.hangzhou;

  void _drawSceneRain(Canvas c, Rect area, {required int drops}) {
    c.save();
    c.clipRect(area);
    box(c, area.left, area.top, area.width, area.height, 0,
        const Color(0x28435d76));
    final elapsed = timelineMilliseconds / 1000;
    for (var i = 0; i < drops; i++) {
      final x = area.left + ((i * 43.0) % area.width);
      final y = area.top + (i * 23 + elapsed * (42 + i % 3 * 14)) % area.height;
      line(c, x, y, x - 2.5 - i % 3, y + 7 + i % 5,
          CampusScenePalette.accent(const Color(0xffe2f2f8), lightnessOffset: .06)
              .withValues(alpha: .60 + .09 * (i % 4)), 1.05);
    }
    for (var i = 0; i < 6; i++) {
      final rx = area.left + 26 + ((i * 47.0 + elapsed * 12) % (area.width - 52));
      final ry = area.bottom - 5 - (i % 3) * 2.5;
      final ripple = (elapsed * 1.4 + i * .23) % 1;
      oval(c, rx, ry, 3 + 7 * ripple, 1 + 1.6 * ripple,
          const Color(0xffd7ebf4).withValues(alpha: (1 - ripple) * .35));
    }
    c.restore();
  }

  void _drawScenePostEffects(Canvas c) {
    _drawAtmosphereOverlay(c);
    _drawActivityAccent(c);
  }

  void _drawAtmosphereOverlay(Canvas c) {
    final living = sceneAmbientPhase;
    if (living == null &&
        (timelineMilliseconds <= 0 ||
            progress < campusEntranceEnd ||
            progress >= _resultStart)) {
      return;
    }
    final seconds = spriteMotionSeconds ?? timelineMilliseconds / 1000;
    final seed = _castHash(id);
    final indoor = _isIndoorAtmosphere(setting);
    final waterside = _isWatersideAtmosphere(setting);
    final night = sceneLighting == CampusSceneLighting.midnight;
    final eve = sceneLighting == CampusSceneLighting.evening;
    final morning = sceneLighting == CampusSceneLighting.morning;

    if (night && !indoor) {
      // Soft twinkling night stars in the upper sky margin, never over faces.
      for (var i = 0; i < 4; i++) {
        final twinkle = .35 +
            .65 * math.sin(seconds * (1.8 + i * .45) + seed * .13 + i * 1.7).abs();
        final x = 28.0 + ((seed * 19 + i * 71) % 244);
        final y = 39.0 + ((seed + i * 11) % 19);
        final star = CampusScenePalette.accent(const Color(0xfff8ecc8)).withValues(alpha: twinkle * .72);
        _queuePropEffect(c, Rect.fromCircle(center: Offset(x, y), radius: 3.2),
            (canvas) {
          if (i.isEven) {
            _paintSceneGlint(canvas, x, y, 2.3, star);
          } else {
            dot(canvas, x, y, 1.0, star);
          }
        });
      }
    } else if (indoor) {
      // Airy window sun-motes (morning/daylight) or warm lamp motes (eve/night).
      final tint = night || eve
          ? const Color(0xffffe2a6)
          : morning
              ? const Color(0xfffff5cf)
              : const Color(0xfffaf1d6);
      for (var i = 0; i < 3; i++) {
        final drift = (seconds * (.14 + i * .03) + (seed % 11) * .09 + i * .33) % 1;
        final fade = math.sin(drift * math.pi);
        if (fade <= .08) continue;
        final x = 44.0 + i * 88 + math.sin(drift * math.pi * 2 + i) * 7 + drift * 12;
        final y = 44.0 + (i % 2) * 14 + drift * 22;
        final color = CampusScenePalette.accent(tint).withValues(alpha: fade * (night ? .52 : .42));
        _queuePropEffect(c, Rect.fromCircle(center: Offset(x, y), radius: 2.5),
            (canvas) => dot(canvas, x, y, 1.05 + (i % 2) * .35, color));
      }
    } else {
      // Outdoor breeze leaves/petals or gentle waterside reflections.
      final cherry = setting == CampusSetting.wuhanCherryLane;
      final leafColor = cherry
          ? const Color(0xfff3c3c6)
          : eve
              ? const Color(0xffe6bc7a)
              : const Color(0xff9dc18c);
      for (var i = 0; i < 3; i++) {
        final drift = (seconds * (.18 + i * .04) + (seed % 13) * .07 + i * .31) % 1;
        final fade = math.sin(drift * math.pi);
        if (fade <= .08) continue;
        final x = 24.0 + i * 92 + drift * 34;
        final y = 42.0 + drift * 36 + math.sin(drift * math.pi * 3 + i) * 5;
        final shade = CampusScenePalette.accent(leafColor).withValues(alpha: fade * .76);
        _queuePropEffect(c, Rect.fromCircle(center: Offset(x, y), radius: 3.5),
            (canvas) {
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(math.sin(drift * math.pi * 4 + i) * .6);
          oval(canvas, 0, 0, 3.8, 1.9, shade);
          canvas.restore();
        });
      }
    }

    if (waterside) {
      final shimmerColor = (eve || night
          ? const Color(0xfff8d898)
          : const Color(0xffeef8f5));
      for (var i = 0; i < 3; i++) {
        final pulse = (math.sin(seconds * 2.4 + i * 2.1 + seed) + 1) / 2;
        final x = 42.0 + i * 95 + pulse * 6;
        final y = 104.0 + (i % 2) * 5;
        final shade = CampusScenePalette.accent(shimmerColor).withValues(alpha: (.25 + pulse * .45));
        _queuePropEffect(c, Rect.fromLTWH(x - 6, y - 2, 12, 4),
            (canvas) => line(canvas, x - 5, y, x + 5, y, shade, 1.05));
      }
    }
  }

  // Foreground accents follow the activity. The ambient phase loops; the
  // story intro and the result transition do not restart with it.
  void _drawActivityAccent(Canvas c) {
    if (_activityAccentPainted) return;
    _activityAccentPainted = true;
    final living = sceneAmbientPhase;
    if (living == null &&
        (timelineMilliseconds <= 0 ||
            progress < campusEntranceEnd ||
            progress >= _resultStart)) {
      return;
    }
    final seconds = spriteMotionSeconds ?? timelineMilliseconds / 1000;
    final offset = (_castHash(id) % 13) * .08;
    final cue = CampusSceneCueTiming.sample(seconds, delay: .55, offset: offset);
    final p = cue.progress;
    final strength = cue.opacity;
    final amber = CampusScenePalette.accent(const Color(0xffc18b39)).withValues(alpha: strength * .88);
    final light = CampusScenePalette.accent(const Color(0xfffcf1cc)).withValues(alpha: strength * .92);
    final teal = CampusScenePalette.accent(const Color(0xff679ba3)).withValues(alpha: strength * .82);
    final action = spec.activity;
    switch (action) {
      case CampusSceneActivity.piano ||
            CampusSceneActivity.perform ||
            CampusSceneActivity.soundcheck ||
            CampusSceneActivity.audience ||
            CampusSceneActivity.backstage ||
            CampusSceneActivity.record:
        for (var i = 0; i < 2; i++) {
          final note = CampusSceneCueTiming.sample(seconds,
              delay: .55 + i * .72, offset: offset);
          final q = note.progress;
          final alpha = note.opacity;
          if (alpha == 0) continue;
          final piano = action == CampusSceneActivity.piano;
          final x = (piano ? _pianoKeyboardCenter - 35 : 158) + i * 15 + 8 * q;
          final y = (piano ? 75 : 101) - 27 * q;
          final ink = CampusScenePalette.accent(
              i.isEven ? const Color(0xffc9811c) : const Color(0xff357fac))
              .withValues(alpha: alpha * .94);
          _queuePropEffect(c, Rect.fromLTRB(x - 3, y - 10, x + 8, y + 2),
              (canvas) {
            oval(canvas, x, y, 5.1, 3.7, ink);
            line(canvas, x + 2, y, x + 2, y - 9, ink, 1.2);
            outline(canvas, Path()
              ..moveTo(x + 2, y - 9)
              ..quadraticBezierTo(x + 6, y - 9, x + 7, y - 5), ink, 1.2);
          }, canFloat: true);
        }
      case CampusSceneActivity.eat ||
            CampusSceneActivity.pizza ||
            CampusSceneActivity.chicken ||
            CampusSceneActivity.dumpling ||
            CampusSceneActivity.zongzi ||
            CampusSceneActivity.mooncake ||
            CampusSceneActivity.microwave ||
            CampusSceneActivity.serveOden ||
            CampusSceneActivity.cart ||
            CampusSceneActivity.prep ||
            CampusSceneActivity.picnic ||
            CampusSceneActivity.drink:
        final cup = action == CampusSceneActivity.drink;
        if (cup &&
            (setting == CampusSetting.cafe ||
                setting == CampusSetting.teaRoom)) {
          break;
        }
        final oven = action == CampusSceneActivity.microwave;
        for (var i = 0; i < 2; i++) {
          final puff = CampusSceneCueTiming.sample(seconds,
              delay: .55 + i * .50, offset: offset);
          if (puff.opacity == 0) continue;
          final q = puff.progress;
          final x = (oven ? 184.0 : 141.0) + i * 10;
          final y = (oven ? 83.0 : 115.0) - q * 13;
          final bend = 3 * math.sin(q * math.pi * 2 + i);
          _queuePropEffect(c, Rect.fromLTRB(x - 5, y - 7, x + 5, y + 7),
              (canvas) {
            outline(
                canvas,
                Path()
                  ..moveTo(x, y + 6)
                  ..cubicTo(x + bend, y + 1, x - bend, y - 2, x - 1, y - 6),
                CampusScenePalette.accent(const Color(0xffefd9a8))
                    .withValues(alpha: .90 * puff.opacity),
                1.55);
          });
        }
      case CampusSceneActivity.write ||
            CampusSceneActivity.submit ||
            CampusSceneActivity.revision ||
            CampusSceneActivity.peerReview ||
            CampusSceneActivity.couplet ||
            CampusSceneActivity.card:
        if (strength > 0) {
          final printer = setting == CampusSetting.printCorner;
          final x = (printer ? 167.0 : 145.0) + 7 * p, y = 123 - 13 * p;
          _queuePropEffect(c, Rect.fromLTRB(x - 6, y - 6, x + 8, y + 6),
              (canvas) {
            fill(
                canvas,
                Path()
                  ..moveTo(x - 4, y - 3)
                  ..lineTo(x + 5, y - 4)
                  ..lineTo(x + 6, y + 3)
                  ..lineTo(x - 3, y + 5)
                  ..close(),
                light);
            line(canvas, x - 1, y, x + 3, y - .5, amber, .85);
          });
        }
      case CampusSceneActivity.debug ||
            CampusSceneActivity.compute ||
            CampusSceneActivity.compare ||
            CampusSceneActivity.prototype ||
            CampusSceneActivity.model ||
            CampusSceneActivity.contest ||
            CampusSceneActivity.poster ||
            CampusSceneActivity.accept:
        if (strength > 0) {
          _drawSceneGlint(c, 152 + 10 * p, 92 - 12 * p, 3.9, amber);
          _drawSceneGlint(c, 138 - 6 * p, 84 - 9 * p, 2.5,
              action == CampusSceneActivity.accept ? light : teal);
        }
      case CampusSceneActivity.listen ||
            CampusSceneActivity.ask ||
            CampusSceneActivity.present ||
            CampusSceneActivity.mentor ||
            CampusSceneActivity.interview ||
            CampusSceneActivity.meet ||
            CampusSceneActivity.career ||
            CampusSceneActivity.booth ||
            CampusSceneActivity.packBooth ||
            CampusSceneActivity.riddle ||
            CampusSceneActivity.phone ||
            CampusSceneActivity.remote:
        if (strength > 0) {
          final cx = 150.0 + (p - .5) * 8;
          final cy = 78.0 - p * 10;
          _drawSceneGlint(c, cx, cy, 3.3, light);
          _queuePropEffect(c, Rect.fromCircle(center: Offset(cx + 8, cy + 4), radius: 5),
              (canvas) {
            outline(
                canvas,
                Path()
                  ..addArc(
                      Rect.fromCircle(center: Offset(cx + 7, cy + 4), radius: 2.5 + p * 3),
                      -.9,
                      1.8),
                amber.withValues(alpha: strength * .65),
                1.0);
          });
        }
      case CampusSceneActivity.travelPhoto ||
            CampusSceneActivity.hangPhoto ||
            CampusSceneActivity.viewPhoto ||
            CampusSceneActivity.portrait:
        if (strength > 0) {
          _drawSceneGlint(c, 170, 85 - p * 6, 3.4, light);
          _drawSceneGlint(c, 160, 77 - p * 5, 2.0, amber);
        }
      case CampusSceneActivity.ride ||
            CampusSceneActivity.jog ||
            CampusSceneActivity.volunteerRun ||
            CampusSceneActivity.wakeRush:
        if (strength > 0) {
          for (var i = 0; i < 3; i++) {
            final x = 105 - (p * 22 + i * 11), y = 142 + i * 1.7;
            line(c, x, y, x - 9 - i * 2, y, amber, 1.20);
          }
          _drawScenePuff(c, 100 - p * 24, 145 - p * 6, 2.5, amber);
        }
      case CampusSceneActivity.sportsWatch:
        if (strength > 0) {
          _drawSceneGlint(c, 142 + 8 * p, 74 - 10 * p, 3.6, amber);
          _drawSceneGlint(c, 166 - 6 * p, 70 - 8 * p, 2.8, light);
        }
      case CampusSceneActivity.swim || CampusSceneActivity.water:
        if (strength > 0) {
          for (var i = 0; i < 3; i++) {
            final dx = i * 6.0 + p * 4;
            dot(c, 148 + dx, 115 - p * (6 + i * 2), 1.25, light);
          }
        }
      case CampusSceneActivity.wash || CampusSceneActivity.dry:
        for (var i = 0; i < 2; i++) {
          final bubble = CampusSceneCueTiming.sample(seconds,
              delay: .55 + i * .55, offset: offset);
          if (bubble.opacity == 0) continue;
          final q = bubble.progress;
          final bx = 148.0 + i * 14 + math.sin(q * math.pi * 2) * 3;
          final by = 108.0 - q * 18;
          final shade = CampusScenePalette.accent(const Color(0xffd7edf0)).withValues(alpha: bubble.opacity * .85);
          _queuePropEffect(c, Rect.fromCircle(center: Offset(bx, by), radius: 3.5),
              (canvas) {
            outline(canvas, Path()..addOval(Rect.fromCircle(center: Offset(bx, by), radius: 2.3 + i * .5)),
                shade, .95);
            dot(canvas, bx - .7, by - .7, .55, light);
          });
        }
      case CampusSceneActivity.doorRain || CampusSceneActivity.listenToRain:
        for (var i = 0; i < 2; i++) {
          final dx = i * 32.0;
          final ripple = CampusSceneCueTiming.sample(seconds,
              delay: .55 + i * .50, offset: offset);
          if (ripple.opacity == 0) continue;
          final q = ripple.progress;
          outline(
              c,
              Path()
                ..addOval(Rect.fromCenter(
                  center: Offset(63 + dx, 142 - i * 3),
                  width: 7 + q * 12,
                  height: 2 + q * 3,
                )),
              CampusScenePalette.accent(const Color(0xffc7dce0))
                  .withValues(alpha: .65 * ripple.opacity),
              .9);
        }
      case CampusSceneActivity.gameTable ||
            CampusSceneActivity.arcadePlay ||
            CampusSceneActivity.pumpkin ||
            CampusSceneActivity.countdown ||
            CampusSceneActivity.catMeet:
        if (strength > 0) {
          _drawSceneGlint(c, 152 + 6 * p, 86 - 12 * p, 3.8, amber);
          _drawSceneGlint(c, 134 - 5 * p, 92 - 9 * p, 2.6, light);
        }
      case CampusSceneActivity.watchScare:
        if (strength > 0) {
          final wx = 152.0 + math.sin(p * math.pi * 4) * 3;
          final wy = 84.0 - p * 12;
          _drawSceneGlint(c, wx, wy, 3.1, teal);
        }
      case CampusSceneActivity.sleep:
        if (strength > 0) {
          final zx = 138.0 + p * 10;
          final zy = 80.0 - p * 14;
          final ink = CampusScenePalette.accent(const Color(0xff7d95a6)).withValues(alpha: strength * .75);
          _queuePropEffect(c, Rect.fromCircle(center: Offset(zx, zy), radius: 5),
              (canvas) {
            outline(
                canvas,
                Path()
                  ..moveTo(zx - 2.4, zy - 2.2)
                  ..lineTo(zx + 2.4, zy - 2.2)
                  ..lineTo(zx - 2.4, zy + 2.2)
                  ..lineTo(zx + 2.4, zy + 2.2),
                ink,
                1.0);
          });
        }
      case CampusSceneActivity.pickup ||
            CampusSceneActivity.roommateParcels ||
            CampusSceneActivity.roommatePacking ||
            CampusSceneActivity.payment ||
            CampusSceneActivity.find:
        if (strength > 0) {
          _drawSceneGlint(c, 154 + 6 * p, 96 - 10 * p, 3.2, amber);
        }
      case CampusSceneActivity.tour ||
            CampusSceneActivity.watchSunset ||
            CampusSceneActivity.boardTrain ||
            CampusSceneActivity.leaveCrossing ||
            CampusSceneActivity.part:
        if (strength > 0) {
          final bx = 132.0 + p * 28;
          final by = 68.0 + math.sin(p * math.pi * 2) * 3;
          _queuePropEffect(c, Rect.fromLTWH(bx - 10, by - 4, 20, 8),
              (canvas) {
            outline(
                canvas,
                Path()
                  ..moveTo(bx - 9, by)
                  ..quadraticBezierTo(bx, by - 3.5, bx + 9, by),
                light.withValues(alpha: strength * .68),
                1.05);
          });
          _drawSceneGlint(c, bx + 11, by - 2, 2.2, amber);
        }
    }
  }
}
