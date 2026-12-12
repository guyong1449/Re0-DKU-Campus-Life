part of 'campus_event_scene.dart';

extension _ContextualSolo on _EventPainter {
  // Draw at most a few unobtrusive marks, and only where the artwork supports
  // them. Neither the shimmer nor its position is reused across all activities.
  void _drawAmbientDetail(Canvas c) {
    final seconds = spriteMotionSeconds;
    if (sceneAmbientPhase == null || seconds == null) return;
    final offset = (_castHash(id) % 97) / 97;
    switch (setting) {
      case CampusSetting.garden ||
            CampusSetting.treeAvenue ||
            CampusSetting.lake ||
            CampusSetting.wuhanCherryLane ||
            CampusSetting.roofGarden ||
            CampusSetting.bayBikePath:
        final p = CampusAmbientEffect.foliage.phase(seconds, offset: offset);
        final wave = math.sin(p * math.pi);
        final x = 49 + p * 70, y = 52 + p * 45;
        final drift = math.sin(p * 4 * math.pi) * 5;
        fill(
            c,
            Path()
              ..moveTo(x - 3, y + drift)
              ..quadraticBezierTo(x, y - 5 + drift, x + 4, y + drift)
              ..quadraticBezierTo(x, y + 3 + drift, x - 3, y + drift),
            const Color(0xffb49762).withValues(alpha: .50 * wave));
      case CampusSetting.library ||
            CampusSetting.readingWindows ||
            CampusSetting.quietCarrels ||
            CampusSetting.readingSteps:
        for (var i = 0; i < 3; i++) {
          final q = CampusAmbientEffect.dust.phase(seconds, offset: offset + i * .24);
          dot(
              c,
              205 + i * 7 - q * 10,
              63 + i * 5 + q * 23,
              .8,
              const Color(0xfff5dea1)
                  .withValues(alpha: .34 * math.sin(q * math.pi)));
        }
      case CampusSetting.digitalHub ||
            CampusSetting.computerClass ||
            CampusSetting.dormGaming ||
            CampusSetting.groupGaming:
        if (spec.activity == CampusSceneActivity.catMeet) break;
        final p = CampusAmbientEffect.indicator.phase(seconds, offset: offset);
        final wave = math.sin(p * math.pi);
        final pulse = math.sin(p * 2 * math.pi);
        for (var i = 0; i < 3; i++) {
          final width = 4.0 + 3 * i + pulse * 1.4;
          line(c, 140, 103 + i * 3, 140 + width, 103 + i * 3,
              const Color(0xff9edcc9).withValues(alpha: .28 * wave), .65);
        }
      case CampusSetting.cafe || CampusSetting.teaRoom:
        if (spec.activity != CampusSceneActivity.drink) break;
        final stage = setting.stageAnchors;
        if (!stage.hasBuiltInForegroundSurface && !stage.allowForegroundTable) {
          break;
        }
        for (var i = 0; i < (hasScenePartner ? 2 : 1); i++) {
          final p = CampusAmbientEffect.steam.phase(seconds, offset: offset + i * .34);
          final wave = math.sin(p * math.pi);
          final x = i == 0 ? 139.0 : 162.0, y = 108 - 8 * p;
          final curve = math.sin(p * math.pi * 2 + i) * 3;
          final trail = Path()
            ..moveTo(x, y + 4)
            ..quadraticBezierTo(x + curve, y + 1, x - curve, y - 4);
          outline(c, trail,
              const Color(0xfff9efd7).withValues(alpha: .60 * wave), .95);
        }
      case CampusSetting.dorm:
        if (spec.activity == CampusSceneActivity.phone) {
          final p = CampusAmbientEffect.indicator.phase(seconds, offset: offset);
          final wave = math.sin(p * math.pi);
          dot(c, 139, 122, 1.3,
              const Color(0xffcce5f0).withValues(alpha: .42 * wave));
        }
      case CampusSetting.nyuQiantan ||
            CampusSetting.xjtluCentral ||
            CampusSetting.track ||
            CampusSetting.shanghai ||
            CampusSetting.hangzhou ||
            CampusSetting.courtyard ||
            CampusSetting.theatre ||
            CampusSetting.gallery ||
            CampusSetting.pizzeria ||
            CampusSetting.chicken ||
            CampusSetting.market ||
            CampusSetting.foodCart ||
            CampusSetting.lab ||
            CampusSetting.hackathon ||
            CampusSetting.lecture ||
            CampusSetting.laundry ||
            CampusSetting.arcade ||
            CampusSetting.lanterns ||
            CampusSetting.haunted ||
            CampusSetting.dining ||
            CampusSetting.trayReturn ||
            CampusSetting.pool ||
            CampusSetting.clubroom ||
            CampusSetting.pianoRoom ||
            CampusSetting.kitchen ||
            CampusSetting.workshop ||
            CampusSetting.tieredHall ||
            CampusSetting.seminarRoom ||
            CampusSetting.facultyOffice ||
            CampusSetting.cubicles ||
            CampusSetting.atrium ||
            CampusSetting.teamStudy ||
            CampusSetting.printCorner ||
            CampusSetting.mediaBooth ||
            CampusSetting.coveredWalk ||
            CampusSetting.catLane ||
            CampusSetting.posterHall ||
            CampusSetting.innovationStudio ||
            CampusSetting.backstage ||
            CampusSetting.sportsLawn ||
            CampusSetting.campusGate ||
            CampusSetting.hybridForum ||
            CampusSetting.mediaClass ||
            CampusSetting.screeningRoom ||
            CampusSetting.teachingLab ||
            CampusSetting.biologyLab ||
            CampusSetting.physicsLab ||
            CampusSetting.materialsLab ||
            CampusSetting.fieldwork ||
            CampusSetting.badmintonHall ||
            CampusSetting.dormLounge ||
            CampusSetting.stadiumStand ||
            CampusSetting.deliveryLocker ||
            CampusSetting.parcelDesk ||
            CampusSetting.tieredCinema ||
            CampusSetting.avLounge ||
            CampusSetting.facultyMapOffice ||
            CampusSetting.bayBistro ||
            CampusSetting.bayBalcony ||
            CampusSetting.bayRoundRoom ||
            CampusSetting.projectionStudio ||
            CampusSetting.convenienceStore ||
            CampusSetting.academicFront ||
            CampusSetting.academicWaterCourt ||
            CampusSetting.corporateOffice ||
            CampusSetting.overpassSunset ||
            CampusSetting.railStation ||
            CampusSetting.airportTerminal ||
            CampusSetting.redLightCrossing ||
            CampusSetting.rainyDorm:
        break;
    }
  }

  // Same clock for background and activity drums; still views supply no
  // ambient clock. Each indexed drum turns an integer number of times per loop.
  double _laundryDrumAngle(int drum) =>
      drum * .85 + campusOneWayTravelProgress(sceneAmbientPhase ?? 0) *
          2 * math.pi * (5 + drum);

  void _drawOneWayTrackRun(Canvas c) {
    final moving = sceneAmbientPhase != null && progress < _resultStart;
    final right = entrance.walkDirection > 0;
    for (final other in [if (hasScenePartner) true, false]) {
      const route = CampusTravelLoop.track;
      final margin = (route.distance - 300) / 2;
      final phase = route.phase(timelineMilliseconds / 1000,
          other ? 1 : 0, spriteLoopSeconds,
          speed: spriteMotionSpeed, paired: hasScenePartner);
      if (moving && (phase < 0 || phase >= 1)) continue;
      final x = moving
          ? campusSportLaneX(phase, right: right, margin: margin)
          : (other ? 174.0 : 112.0);
      final y = source == 'fridayRun'
          ? (other ? 140.0 : 149.0)
          : campusTrackLaneY(x, other ? 1.5 : 2.5);
      if (x < -22 || x > 322) continue;
      final travelled = route.distance * campusOneWayTravelProgress(phase % 1);
      const depth = CampusActorDepth.mid;
      final stride = moving ? campusActorTravelStride(travelled, depth.scale) * .82 : 0.0;
      runner(c, Offset(x, y), other, right, stride, false,
        other ? _partner : character,
        castFriend: other, scale: depth.scale,
        blocking: CampusActorBlocking.fixedMark);
      if (moving && stride.abs() > .6) {
        final tip = x + (right ? -18 : 18);
        _drawScenePuff(c, tip, y - 2, 1.9,
          const Color(0xffd6b983).withValues(alpha: stride.abs() * .65));
      }
    }
  }

  void _drawFoldingGalleryVisit(Canvas c) {
    final active = sceneAmbientPhase != null && progress < _resultStart;
    final photography = spec.photographyWorkshop;
    final guestStyle = id == 'galleryTalk' &&
            hasScenePartner &&
            campusSpecMatchesAuthoredScene(id, spec)
        ? guest
        : null;
    const route = CampusTravelLoop.gallery;
    final margin = (route.distance - 300) / 2;
    final period = route.period(spriteLoopSeconds);
    final castCount = hasScenePartner
        ? route.pairedCount + (guestStyle == null ? 0 : 1)
        : route.soloCount;
    for (var slot = 0; slot < castCount; slot++) {
      final guide = hasScenePartner && slot == 0;
      if (photography) {
        final walk = campusPhotographyWorkshopWalk(timelineMilliseconds / 1000,
            guide: guide, paired: hasScenePartner, speed: spriteMotionSpeed);
        final x = active ? walk.x : (guide ? 187.0 : 111.0);
        if (x < -23 || x > 323) continue;
        final paused = active && walk.paused;
        runner(c, Offset(x, guide ? 136 : 148), guide, true,
            active ? walk.stride : 0, false,
            guide ? _partner : character,
            scale: .85, castFriend: guide, blocking: CampusActorBlocking.fixedMark,
            expression: paused
                ? (guide ? CampusSpriteExpression.talk : CampusSpriteExpression.smile)
                : null,
            cameraLift: active && !guide ? walk.cameraLift : null,
            cameraShutter: active && !guide && walk.shutter,
            frontHand: guide && paused ? CampusHandPose.raise : null);
        continue;
      }
      final routePhase = campusOneWayFormationPhase(
        timelineMilliseconds / 1000,
        slot,
        distance: route.distance,
        period: period,
        minPixelSpacing: route.spacing,
        paceVariation: route.pace,
        speed: spriteMotionSpeed,
        castCount: castCount,
      );
      if (active && (routePhase < 0 || routePhase >= 1)) continue;
      final walk = campusWalkingRoutePose(routePhase * period,
          period: period, route: CampusWalkingRoute.offscreenWrap,
          from: -margin, to: 300 + margin, spriteScale: .85, paceVariation: route.pace);
      final phase = routePhase % 1;
      final slow = phase > .39 && phase < .61;
      final stride = active ? walk.stride : 0.0;
      if (guestStyle != null && slot == route.pairedCount) {
        _drawCrowdMember(c, Offset(active ? walk.x : 63, 154), slot,
            right: true, scale: .85, stride: stride, cheerful: true,
            crowdStyle: guestStyle);
        continue;
      }
      final x = active ? walk.x : (guide ? 187.0 : 111.0);
      final face = active && slow
          ? (guide ? CampusSpriteExpression.talk : CampusSpriteExpression.smile)
          : null;
      runner(c, Offset(x, guide ? 132 : 148), guide, true, stride, false,
          guide ? _partner : character, scale: .85,
          castFriend: guide, blocking: CampusActorBlocking.fixedMark, expression: face);
    }
  }

  void _drawSoftNote(Canvas c, double x, double y, Color color,
      {double delay = .7}) {
    final seconds = spriteMotionSeconds;
    if (seconds == null || sceneAmbientPhase == null ||
        progress >= _resultStart) {
      return;
    }
    final cue = CampusSceneCueTiming.sample(seconds, delay: delay);
    final opacity = cue.opacity;
    if (opacity <= 0) return;
    final yy = y - 10 * cue.progress;
    final shade = CampusScenePalette.accent(color)
        .withValues(alpha: opacity * color.a);
    _queuePropEffect(c, Rect.fromLTRB(x - 5, yy - 5, x + 6, yy + 6), (canvas) {
      oval(canvas, x - 1.6, yy + 3.8, 4.7, 3.4, shade);
      line(canvas, x + .3, yy + 3.6, x + .3, yy - 4, shade, 1.25);
      outline(canvas, Path()..moveTo(x + .3, yy - 4)
        ..quadraticBezierTo(x + 4.8, yy - 3.1, x + 4.5, yy + .4), shade, 1.2);
    }, canFloat: true);
  }

  void _drawMissingSkateboard(Canvas c) {
    final phase = _highlightProgress(.50);
    final distance = 72 * _sceneTravel(phase, .02, .30);
    final lift = _cue(phase, .34, .50) * (1 - _cue(phase, .62, .82));
    final playerX = 53 + distance;
    final stride = _sceneStride(distance, 72, .85);
    final reaching = phase >= .30 && phase < .82;

    const metal = Color(0xff637a81);
    for (final x in [135.0, 173.0]) {
      line(c, x, 131, x, 158, metal, 1.7);
      line(c, x - 3, 158, x + 3, 158, metal, 1.1);
    }
    for (final y in [132.0, 143.0, 154.0]) {
      line(c, 132, y, 176, y, metal, 1.8);
    }

    void drawBoard(double x, double y, Color deck, {double angle = 0}) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      line(c, -14, 0, 14, 0, deck, 3.2);
      line(c, -17, -2, -13, 0, deck, 2);
      line(c, 13, 0, 17, -2, deck, 2);
      dot(c, -10, 3, 2.3, const Color(0xff3c484c));
      dot(c, 10, 3, 2.3, const Color(0xff3c484c));
      dot(c, 0, -.5, 1.6, const Color(0xffdcaa62));
      c.restore();
    }

    drawBoard(155, 139, const Color(0xffb27c62));
    drawBoard(153, 150, const Color(0xff6585a2));
    runner(c, Offset(playerX, 150), false, true, stride, false,
        character, blocking: CampusActorBlocking.fixedMark,
        frontHand: reaching ? CampusHandPose.hold : null,
        expression: lift > .5 ? CampusSpriteExpression.smile : null);

    // Only the top board follows the hand; the lower tiers stay occupied.
    drawBoard(154, 128 - 13 * lift, const Color(0xff4b8581), angle: -.22 * lift);
  }

  void _drawDampHoodie(Canvas c) {
    final phase = sceneAmbientPhase ?? .35;
    final lift = math.sin(phase * 2 * math.pi) * 2;
    runner(c, const Offset(120, 145), false, true, 0, false, character,
      blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.hold, handMotion: lift.clamp(0.0, 1.0),
      heldCloth: true,
      expression: phase > .32 && phase < .61
          ? CampusSpriteExpression.squeeze : CampusSpriteExpression.calm);
  }

  void _drawCompactRecordingStation(Canvas c) {
    final t = sceneAmbientPhase ?? 0;
    final talking = t > .20 && t < .62;
    void drawHosts(Canvas canvas) {


    runner(canvas, const Offset(104, 147), false, true, 0, false, character,
      seated: true, blocking: CampusActorBlocking.fixedMark,
      expression: talking ? CampusSpriteExpression.talk : CampusSpriteExpression.calm);
    if (hasScenePartner) {
      runner(canvas, const Offset(196, 147), true, false, 0, false,
        _partner, seated: true, blocking: CampusActorBlocking.fixedMark,
        castFriend: true, expression: !talking && t > .50
            ? CampusSpriteExpression.talk : CampusSpriteExpression.calm);
    }
    }


    {
      _drawRecordingDeskRig(
        c,
        leftSeatX: 104,
        rightSeatX: hasScenePartner ? 196 : null,
        deskX: 120,
        deskWidth: 60,
        deskY: 127,
        feetY: 147,
        scale: 1,
        phase: t,
        leftTalking: talking,
        rightTalking: !talking && t > .50,
        showMonitor: false,
        showScript: false,
        topColor: const Color(0xffbaa487),
        drawActors: drawHosts,
      );



    }
  }

  void _drawLateNightDm(Canvas c) {
    final p = sceneAmbientPhase ?? 0;
    final sway = math.sin(p * 2 * math.pi);
    runner(c, const Offset(100, 146), false, true, 0, false, character,
        seated: true, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.hold,
        handMotion: (sway + 1) / 2,
        heldProp: (canvas, grip) => _heldStoryPhone(canvas, grip, angle: .12));
  }

  ({double rise, double tilt, bool expressionBeat})? _castIdle(int slot) {
    if (sceneAmbientPhase == null || progress >= _resultStart) return null;
    return campusCastIdleBeat(
      timelineMilliseconds / 1000 / spriteMotionSpeed,
      slot,
      castSize: spriteTravel.length,
    );
  }

  CampusSpriteExpression _expressionBeat(CampusSpriteExpression face, int slot, bool? castBeat) {
    if (progress >= _resultStart) return face;
    if (castBeat != null) {
      return castBeat
          ? campusSceneExpressionBeat(face, seconds: .7,
              variant: reactionVariant + slot)
          : face;
    }
    final ambient = sceneAmbientPhase;
    if (ambient != null) {
      // The whole crowd must emote within the first loop. Repeat the stagger
      // bands for large crowds without resetting their entrance or movement.
      final faceSlot = slot < 2 ? slot : 2 + (slot - 2) % 10;
      final seconds = timelineMilliseconds / 1000 / spriteMotionSpeed -
          faceSlot * campusActorBeatGapSeconds;
      return campusSceneExpressionBeat(face,
          seconds: seconds, variant: reactionVariant + slot);
    }
    if (eyeSeconds == null || timelineMilliseconds <= 0) return face;
    final offset = slot * campusActorBeatGapSeconds * 1000 / timelineMilliseconds;
    return campusSceneExpressionBeat(face,
        seconds: eyeSeconds!,
        variant: reactionVariant + slot,
        cutProgress: progress - offset);
  }

  void _drawTourWalk(Canvas c, {
    double startSeconds = 0,
    void Function(Canvas, Offset)? playerProp,
  }) {
    final time = spriteMotionSeconds;
    final seconds = time == null ? null : (time - startSeconds).clamp(0.0, double.infinity);
    final walksAfterChoice = storyChoice != null && spec.loopsOnChoice;
    final walking = sceneAmbientPhase != null && seconds != null &&
        (progress < _resultStart || walksAfterChoice);
    final route = spec.travelLoop;
    if (route == null) throw StateError('Missing tour route for "$id"');
    final period = route.period(spriteLoopSeconds);
    final staysInFrame = spec.playback == CampusScenePlayback.pingPong;
    const scale = .82;
    for (final friend in [if (hasScenePartner) true, false]) {
      final slot = friend ? 1 : 0;
      final margin = (route.distance - 300) / 2;
      final laneOffset = friend ? 43.0 : -25.0;
      final elapsed = !walking
          ? 0.0
          : staysInFrame
              ? seconds * spriteMotionSpeed
              : route.phase(seconds + 1.05, slot, spriteLoopSeconds,
                  speed: spriteMotionSpeed, paired: hasScenePartner) * period;
      if (walking && !staysInFrame && (elapsed < 0 || elapsed >= period)) {
        continue;
      }
      final pose = campusWalkingRoutePose(elapsed, period: period,
          route: staysInFrame
              ? CampusWalkingRoute.turnBack
              : CampusWalkingRoute.offscreenWrap,
          spriteScale: scale,
          from: staysInFrame ? 92 + laneOffset : -margin,
          to: staysInFrame ? 208 + laneOffset : 300 + margin,
          paceVariation: route.pace, gaitSlot: slot);
      // The companion occasionally looks across the lake while the player
      // keeps their eyes on the path. Neither gesture drives the feet.
      final glanceAge = (seconds ?? 0) - 1.15;
      final glancePhase = glanceAge < 0 ? 1.0 : (glanceAge % 3.7) / .82;
      final glance = walking && friend && glancePhase < 1
          ? math.sin(glancePhase * math.pi)
          : 0.0;
      runner(c, Offset(walking ? pose.x : 148 + laneOffset, friend ? 142 : 150),
          friend, !walking || pose.right, walking ? pose.stride : 0, false,
          friend ? _partner : character,
          scale: scale, blocking: CampusActorBlocking.fixedMark, castFriend: friend,
          headTilt: -.105 * glance,
          headShift: -.65 * glance,
          expression: glance > .55 ? CampusSpriteExpression.smile : null,
          frontHand: !friend && playerProp != null ? CampusHandPose.hold : null,
          heldProp: !friend ? playerProp : null);
    }
  }

  void _drawRainDoorDeparture(Canvas c, double t) {
    final ambient = sceneAmbientPhase;
    final progress = t >= _resultStart
        ? 1.0
        : (ambient != null
            ? campusLiveForwardProgress(spec, timelineMilliseconds / 1000)
            : t / _resultStart).clamp(0.0, 1.0);
    final walk = campusRainDoorBlocking(progress);
    final rain = ambient ?? progress;
    const night = Color(0xff2a4050);
    const wet = Color(0xff4d6778);
    const trim = Color(0xff8a9291);
    const rainInk = Color(0xaecbdee0);
    const door = CampusSceneDoor(
      opening: Rect.fromLTRB(157, 57, 193, 141),
      hingeRight: true, swing: 30, skew: 8,
      panel: Color(0xff62757c), edge: Color(0xff394b56),
      handle: Color(0xffd6b880),
    );
    // The left side is indoors; the open door leads into the rain on the right.
    box(c, 195, 43, 105, 70, 0, night);
    box(c, 195, 111, 105, 51, 0, wet);
    line(c, 195, 148, 300, 148, const Color(0xff778f9b), 1.5);
    for (var i = 0; i < 15; i++) {
      final x = 204.0 + i * 6.2;
      final y = 43 + (i * 17 + rain * 93) % 91;
      line(c, x, y, x - 4, y + 10, rainInk, .8);
    }
    box(c, 153, 53, 44, 89, 2, trim);
    box(c, 157, 57, 36, 84, 1, night);
    line(c, 153, 142, 197, 142, const Color(0xffbabfbd), 2.4);
    final slam = ((progress - .75) / .075).clamp(0.0, 1.0);
    if (slam > 0 && slam < 1) {
      final ink = Color.lerp(const Color(0xffe8d7ae), trim, slam)!;
      line(c, 150 - slam * 4, 83, 143 - slam * 7, 78, ink, 1.5);
      line(c, 149 - slam * 4, 100, 140 - slam * 6, 100, ink, 1.5);
    }
    // The player starts after their partner, then hesitates at the threshold.
    // Leaving the shelter is decided by the dialogue choice, not this intro.
    runner(
        c,
        Offset(walk.playerX, 149),
        false,
        true,
        walk.chasing ? math.sin(walk.playerX * math.pi / 8) * .7 : 0,
        false,
        character,
        frontHand: walk.chasing ? CampusHandPose.raise : null);
    if (hasScenePartner && walk.x < 315) {
      runner(
          c,
          Offset(walk.x, 147.5),
          true,
          true,
          walk.walking ? math.sin(walk.x * math.pi / 9) * .74 : 0,
          false,
          _partner,
          castFriend: true);
    }
    door.paintLeaf(c, walk.doorOpen);
  }

  void _drawContextualSolo(Canvas c, CampusSceneActivity action, double t) {
    final phase = sceneAmbientPhase ?? t;
    final wave = math.sin(phase * 2 * math.pi);
    switch (action) {
      case CampusSceneActivity.doorRain:
        if (_isRainDoorDeparture(id) || source == 'rainyHallwayDoor') {
          _drawRainDoorDeparture(c, t);
          return;
        }
        box(c, 0, 34, 300, 128, 0, const Color(0x5960748a));
        box(c, 156, 55, 42, 85, 3, const Color(0xff46535d));
        box(c, 161, 59, 32, 77, 2, const Color(0xff64727a));
        dot(c, 166, 102, 2, const Color(0xffd6b880));
        for (var i = 0; i < 12; i++) {
          final x = 12.0 + i * 10;
          final y = 41.0 + ((i * 23 + phase * 90) % 90);
          line(c, x, y, x - 4, y + 10, const Color(0xaecbdee0), 1);
        }
        if (hasScenePartner) {
          runner(c, const Offset(218, 148), true, false, 0, false,
              _partner,
              castFriend: true, frontHand: CampusHandPose.raise, handMotion: (.5 - .5 * wave).clamp(0.0, 1.0));
        }
        runner(c, const Offset(147, 147), false, true, 0, false, character,
            frontHand: CampusHandPose.raise, handMotion: (.5 + .5 * wave).clamp(0.0, 1.0));
      case CampusSceneActivity.wakeRush:
        _drawWakeupOnLoft(c, t);
      case CampusSceneActivity.microwave ||
            CampusSceneActivity.serveOden ||
            CampusSceneActivity.write ||
            CampusSceneActivity.peerReview ||
            CampusSceneActivity.compute ||
            CampusSceneActivity.compare ||
            CampusSceneActivity.debug ||
            CampusSceneActivity.present ||
            CampusSceneActivity.listen ||
            CampusSceneActivity.ask ||
            CampusSceneActivity.poster ||
            CampusSceneActivity.submit ||
            CampusSceneActivity.revision ||
            CampusSceneActivity.accept ||
            CampusSceneActivity.mentor ||
            CampusSceneActivity.contest ||
            CampusSceneActivity.model ||
            CampusSceneActivity.interview ||
            CampusSceneActivity.meet ||
            CampusSceneActivity.prototype ||
            CampusSceneActivity.audience ||
            CampusSceneActivity.backstage ||
            CampusSceneActivity.soundcheck ||
            CampusSceneActivity.perform ||
            CampusSceneActivity.hangPhoto ||
            CampusSceneActivity.viewPhoto ||
            CampusSceneActivity.portrait ||
            CampusSceneActivity.booth ||
            CampusSceneActivity.packBooth ||
            CampusSceneActivity.career ||
            CampusSceneActivity.gameTable ||
            CampusSceneActivity.arcadePlay ||
            CampusSceneActivity.pizza ||
            CampusSceneActivity.chicken ||
            CampusSceneActivity.eat ||
            CampusSceneActivity.drink ||
            CampusSceneActivity.cart ||
            CampusSceneActivity.prep ||
            CampusSceneActivity.dumpling ||
            CampusSceneActivity.zongzi ||
            CampusSceneActivity.mooncake ||
            CampusSceneActivity.pumpkin ||
            CampusSceneActivity.couplet ||
            CampusSceneActivity.card ||
            CampusSceneActivity.sleep ||
            CampusSceneActivity.remote ||
            CampusSceneActivity.pickup ||
            CampusSceneActivity.roommateParcels ||
            CampusSceneActivity.roommatePacking ||
            CampusSceneActivity.watchSunset ||
            CampusSceneActivity.boardTrain ||
            CampusSceneActivity.leaveCrossing ||
            CampusSceneActivity.listenToRain ||
            CampusSceneActivity.phone ||
            CampusSceneActivity.wash ||
            CampusSceneActivity.dry ||
            CampusSceneActivity.payment ||
            CampusSceneActivity.water ||
            CampusSceneActivity.record ||
            CampusSceneActivity.volunteerRun ||
            CampusSceneActivity.picnic ||
            CampusSceneActivity.tour ||
            CampusSceneActivity.sportsWatch ||
            CampusSceneActivity.travelPhoto ||
            CampusSceneActivity.catMeet ||
            CampusSceneActivity.find ||
            CampusSceneActivity.countdown ||
            CampusSceneActivity.ride ||
            CampusSceneActivity.swim ||
            CampusSceneActivity.part ||
            CampusSceneActivity.piano ||
            CampusSceneActivity.jog ||
            CampusSceneActivity.riddle ||
            CampusSceneActivity.watchScare:
        break;
    }
  }
}
