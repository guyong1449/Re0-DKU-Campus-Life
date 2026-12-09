part of 'campus_event_scene.dart';

enum _ActivityFamily { academic, social, daily, special }

enum _HeldFood { lollipop, sandwich, pizza, drumstick, chopsticks, fork }

enum CampusSceneActivity {
  doorRain(_ActivityFamily.daily),
  microwave(_ActivityFamily.daily),
  serveOden(_ActivityFamily.daily),
  wakeRush(_ActivityFamily.daily),
  write(_ActivityFamily.academic),
  peerReview(_ActivityFamily.academic),
  compute(_ActivityFamily.academic),
  compare(_ActivityFamily.academic),
  debug(_ActivityFamily.academic),
  present(_ActivityFamily.academic),
  listen(_ActivityFamily.academic),
  ask(_ActivityFamily.academic),
  poster(_ActivityFamily.academic),
  submit(_ActivityFamily.academic),
  revision(_ActivityFamily.academic),
  accept(_ActivityFamily.academic),
  mentor(_ActivityFamily.academic),
  contest(_ActivityFamily.academic),
  model(_ActivityFamily.academic),
  interview(_ActivityFamily.academic),
  meet(_ActivityFamily.academic),
  prototype(_ActivityFamily.academic),
  audience(_ActivityFamily.social),
  backstage(_ActivityFamily.social),
  soundcheck(_ActivityFamily.social),
  perform(_ActivityFamily.social),
  hangPhoto(_ActivityFamily.social),
  viewPhoto(_ActivityFamily.social),
  portrait(_ActivityFamily.social),
  booth(_ActivityFamily.social),
  packBooth(_ActivityFamily.social),
  career(_ActivityFamily.social),
  gameTable(_ActivityFamily.social),
  arcadePlay(_ActivityFamily.social),
  pizza(_ActivityFamily.social),
  chicken(_ActivityFamily.social),
  eat(_ActivityFamily.social),
  drink(_ActivityFamily.social),
  cart(_ActivityFamily.social),
  prep(_ActivityFamily.social),
  dumpling(_ActivityFamily.social),
  zongzi(_ActivityFamily.social),
  mooncake(_ActivityFamily.social),
  pumpkin(_ActivityFamily.social),
  couplet(_ActivityFamily.social),
  card(_ActivityFamily.social),
  sleep(_ActivityFamily.daily),
  remote(_ActivityFamily.daily),
  pickup(_ActivityFamily.daily),
  roommateParcels(_ActivityFamily.daily),
  roommatePacking(_ActivityFamily.daily),
  watchSunset(_ActivityFamily.daily),
  boardTrain(_ActivityFamily.daily),
  leaveCrossing(_ActivityFamily.daily),
  listenToRain(_ActivityFamily.daily),
  phone(_ActivityFamily.daily),
  wash(_ActivityFamily.daily),
  dry(_ActivityFamily.daily),
  payment(_ActivityFamily.daily),
  water(_ActivityFamily.daily),
  record(_ActivityFamily.daily),
  volunteerRun(_ActivityFamily.daily),
  picnic(_ActivityFamily.daily),
  tour(_ActivityFamily.daily),
  sportsWatch(_ActivityFamily.daily),
  travelPhoto(_ActivityFamily.daily),
  catMeet(_ActivityFamily.daily),
  find(_ActivityFamily.daily),
  countdown(_ActivityFamily.daily),
  ride(_ActivityFamily.daily),
  swim(_ActivityFamily.daily),
  part(_ActivityFamily.daily),
  piano(_ActivityFamily.special),
  jog(_ActivityFamily.special),
  riddle(_ActivityFamily.special),
  watchScare(_ActivityFamily.special);

  const CampusSceneActivity(this._family);
  final _ActivityFamily _family;
}

@visibleForTesting
bool campusSceneUsesAmbientLocomotion(
    {required bool partner,
    required bool hasAmbientActor,
    required bool moving,
    required bool seated}) {
  return !partner && hasAmbientActor && !moving && !seated;
}

// Task gestures use the live action clock, not the old entrance cutscene.
({Offset front, Offset? rear, double headTilt, double headShift})?
    campusSceneTaskGesture(CampusSceneActivity action, double phase,
        {bool partner = false}) {
  final p = (phase + (partner ? .42 : 0)) % 1;
  double pulse(double start, double end) {
    if (p <= start || p >= end) return 0;
    final t = (p - start) / (end - start);
    return math.sin(math.pi * t) * math.sin(math.pi * t);
  }

  final work = pulse(.08, .42) + .9 * pulse(.48, .80);
  final reach = pulse(.10, .71);
  switch (action) {
    case CampusSceneActivity.compute ||
          CampusSceneActivity.debug ||
          CampusSceneActivity.compare ||
          CampusSceneActivity.submit ||
          CampusSceneActivity.model ||
          CampusSceneActivity.prototype ||
          CampusSceneActivity.arcadePlay:
      final tap = work * math.sin(10 * math.pi * p);
      return (
        front: Offset(10 + work * 14, -17 - tap * 4),
        rear: Offset(-7 + work * 18, -16 + tap * 3),
        headTilt: .11 * work,
        headShift: 2.6 * work
      );
    case CampusSceneActivity.write ||
          CampusSceneActivity.peerReview ||
          CampusSceneActivity.listen ||
          CampusSceneActivity.revision ||
          CampusSceneActivity.record:
      final strokes = math.sin(8 * math.pi * p) * work;
      return (
        front: Offset(10 + work * 13 + strokes * 3, -17 - 4 * work),
        rear: const Offset(-6, -15),
        headTilt: .16 * work,
        headShift: 3 * work
      );
    case CampusSceneActivity.phone:
      return (
        front: Offset(8 + 14 * reach, -16 - 12 * reach),
        rear: Offset(-6 + 11 * reach, -15 - 5 * work),
        headTilt: .20 * reach,
        headShift: 3.8 * reach
      );
    case CampusSceneActivity.drink:
      return (
        front: Offset(21 - 13 * reach, -19 - 14 * reach),
        rear: null,
        headTilt: -.20 * reach,
        headShift: -2.0 * reach
      );
    case CampusSceneActivity.gameTable:
      return (
        front: Offset(9 + reach * 21, -17 - 8 * reach),
        rear: Offset(-6 + 6 * work, -15),
        headTilt: -.13 * reach,
        headShift: 2.4 * reach
      );
    default:
      return null;
  }
}

({double step, double stride, double tilt, Offset? hand})? _homeMoveForScene(
    String id, double elapsed, bool seated, bool partner) {
  final seconds = elapsed / 1000;
  if (seconds < 0) return null;
  final slot = (seconds / 2.6).floor();
  final t = seconds % 2.6;
  if (t < .32 || t > 2.22) return null;
  final gesture =
      _MiniBeat.pick(_castHash(id), slot + (partner ? 6 : 1)).gesture;
  final a = (t - .32) / 1.90;
  final lift = math.sin(a * math.pi);
  const step = 0.0;
  const stride = 0.0;
  final tilt = switch (gesture) {
    _MiniGesture.bow ||
    _MiniGesture.lookDown ||
    _MiniGesture.think ||
    _MiniGesture.sleepy ||
    _MiniGesture.nod =>
      .20 * lift,
    _MiniGesture.glanceUp ||
    _MiniGesture.stretch ||
    _MiniGesture.reachUp ||
    _MiniGesture.scan =>
      -.19 * lift,
    _MiniGesture.doubleTake => .21 * math.sin(a * 4 * math.pi) * lift,
    _ => .06 * lift,
  };
  final hand = switch (gesture) {
    _MiniGesture.stretch ||
    _MiniGesture.reachUp ||
    _MiniGesture.wave ||
    _MiniGesture.waveBoth =>
      Offset(10 + 4 * math.sin(a * math.pi * 3) * lift, -16 - 11 * lift),
    _MiniGesture.think ||
    _MiniGesture.yawn =>
      Offset(8 - 3 * lift, -16 - 9 * lift),
    _MiniGesture.clap ||
    _MiniGesture.fistPump ||
    _MiniGesture.shrug =>
      Offset(8 + 3 * lift, -16 - 7 * lift),
    _ => null,
  };
  return (step: step, stride: stride, tilt: tilt, hand: hand);
}

extension _EventChoreography on _EventPainter {
  void _drawFamilyMartOden(Canvas c, double t) {
    final phase = sceneAmbientPhase ?? t;
    // Serve forward; after settlement only the steam continues.
    final service = t >= 1 ? 1.0 : phase;
    final handoff =
        Curves.easeInOut.transform(((service - .15) / .42).clamp(0.0, 1.0));
    final second =
        Curves.easeInOut.transform(((service - .36) / .48).clamp(0.0, 1.0));
    const steel = Color(0xff7b8b84);
    const green = Color(0xff287a52);
    const trim = Color(0xff2c9d51);
    const counterBlue = Color(0xff1689bd);
    const ivory = Color(0xfffff8e6);
    const broth = Color(0xffbb724a);
    const daikon = Color(0xfff2cf87);
    final clerk = campusPersonStyle(null, 'npc:clerk');

    // Authored, identifiable shop worker behind a low counter. The two
    // customers stand in the open foreground rather than behind a locker.
    const clerkX = 91.0;
    final reachOne = math.sin(handoff * math.pi);
    final reachTwo = math.sin(second * math.pi);
    if (hasScenePartner) {
      runner(c, const Offset(clerkX, 127), false, true, 0, false, character,
          scale: .90,
          actorStyle: clerk,
          paintGroundShadow: false,
          frontHand: Offset(12 + 5 * reachOne + 12 * reachTwo,
              -12 - 4 * reachOne - 3 * reachTwo));
    }
    box(c, clerkX - 6, 109, 12, 8, 1.2, green);
    line(c, clerkX - 3, 109, clerkX + 3, 109, ivory, .85);
    box(c, clerkX, 111, 3, 2, .5, ivory);
    box(c, 44, 122, 106, 15, 2, const Color(0xfffafcfb));
    box(c, 42, 119, 110, 3, 1, trim);
    box(c, 44, 134, 106, 2, 1, counterBlue);
    // Uncovered stainless oden pan with separate broth wells and daikon.
    box(c, 105, 110, 28, 9, 1.5, steel);
    oval(c, 119, 110, 28, 6, steel);
    oval(c, 119, 110, 24, 4.5, broth);
    line(c, 116, 108.2, 116, 112, steel, .85);
    oval(c, 110, 109.5, 5, 2.5, daikon);
    oval(c, 124, 109.7, 6, 2.5, daikon);
    final ladle = 2 * math.sin(phase * math.pi * 2);
    line(c, 118, 110, 129, 101 + ladle, steel, 1.3);
    oval(c, 118, 110, 6, 2.5, const Color(0xffa8b7ab));

    const player = Offset(151, 148);
    const guest = Offset(183, 154);
    runner(c, player, false, false, 0, false, character,
        frontHand: Offset(9 + 4 * handoff, -20));
    if (hasScenePartner) {
      runner(c, guest, true, false, 0, false, companion ?? character,
          castFriend: true, frontHand: Offset(9 + 4 * second, -21));
    }

    void cup(
        double startX, double endX, double progress, double beat, double endY) {
      final x = startX + (endX - startX) * progress;
      final y =
          113 + (endY - 113) * progress - 5 * math.sin(progress * math.pi);
      // Straight sides, a paper band and an open rim. No takeout lid or clips.
      box(c, x - 4, y, 8, 10, .8, ivory);
      oval(c, x, y + 10, 8, 2.3, ivory);
      box(c, x - 4, y + 4.5, 8, 2.3, 0, trim);
      oval(c, x, y, 8.3, 2.9, ivory);
      oval(c, x, y, 6.7, 1.7, broth);
      dot(c, x - .8, y - .3, 1.05, daikon);
      final drift = (phase + beat) % 1;
      outline(
          c,
          Path()
            ..moveTo(x + 1, y - 3 - drift * 4)
            ..quadraticBezierTo(
                x - 2, y - 6 - drift * 4, x + 1, y - 9 - drift * 4),
          ivory.withValues(alpha: .70 * (1 - drift)),
          .9);
    }

    cup(110, player.dx - 13, handoff, 0, 124);
    if (hasScenePartner) cup(120, guest.dx - 13, second, .45, 129);
  }

  void _drawEventActivity(Canvas c, double timeline) {
    final action = spec.activity;
    if (action == CampusSceneActivity.doorRain ||
        action == CampusSceneActivity.microwave ||
        action == CampusSceneActivity.wakeRush) {
      _drawContextualSolo(c, action, timeline);
      return;
    }
    final t = (timeline / _resultStart).clamp(0.0, 1.0);
    if (action == CampusSceneActivity.serveOden) {
      _drawFamilyMartOden(c, t);
      return;
    }
    if (action == CampusSceneActivity.viewPhoto &&
        setting == CampusSetting.gallery) {
      _drawPhotoGalleryVisit(c, t);
      return;
    }
    final meal = switch (action) {
      CampusSceneActivity.eat when id.startsWith('dining:') => id.substring(7),
      CampusSceneActivity.eat when id == 'dumplingAlibi' => 'dumpling',
      CampusSceneActivity.eat when setting == CampusSetting.foodCart =>
        'skewer',
      CampusSceneActivity.eat when setting == CampusSetting.bayBistro =>
        'pasta',
      CampusSceneActivity.eat => 'canteen',
      CampusSceneActivity.pizza => 'pizza',
      CampusSceneActivity.chicken => 'chicken',
      CampusSceneActivity.picnic => 'picnic',
      CampusSceneActivity.mooncake => 'mooncake',
      _ => null,
    };
    if (meal != null) {
      _drawMeal(c, meal, t, solo: !hasScenePartner);
      return;
    }
    final beat = math.sin(t * math.pi * 4);
    final theatreAudience = action == CampusSceneActivity.audience &&
        setting == CampusSetting.theatre;
    final homeGame = action == CampusSceneActivity.arcadePlay &&
        (setting == CampusSetting.dormGaming ||
            setting == CampusSetting.groupGaming);
    final workstation = homeGame ||
        {
          CampusSceneActivity.compute,
          CampusSceneActivity.compare,
          CampusSceneActivity.debug,
          CampusSceneActivity.model,
          CampusSceneActivity.contest,
          CampusSceneActivity.submit,
          CampusSceneActivity.revision,
          CampusSceneActivity.accept,
          CampusSceneActivity.mentor
        }.contains(action);
    final stage = setting.stageAnchors;
    final hasSurface = stage.surfaceRect != null;
    final seated = homeGame ||
        switch (action) {
          CampusSceneActivity.audience || CampusSceneActivity.ride => true,
          CampusSceneActivity.write ||
          CampusSceneActivity.peerReview ||
          CampusSceneActivity.compute ||
          CampusSceneActivity.compare ||
          CampusSceneActivity.model ||
          CampusSceneActivity.contest ||
          CampusSceneActivity.debug ||
          CampusSceneActivity.submit ||
          CampusSceneActivity.revision ||
          CampusSceneActivity.accept ||
          CampusSceneActivity.mentor ||
          CampusSceneActivity.drink ||
          CampusSceneActivity.gameTable ||
          CampusSceneActivity.phone =>
            hasSurface,
          _ => false
        };
    double x = 119, fx = 181;
    final outdoor =
        action == CampusSceneActivity.ride || action == CampusSceneActivity.jog;
    final parting = action == CampusSceneActivity.part;
    if (outdoor) {
      // Both tracks stay entirely on pavement; neither rider crosses the other.
      final direction =
          action == CampusSceneActivity.ride ? 1 : entrance.walkDirection;
      x = 105 + direction * (campusOneWayTravelProgress(t) - .5) * 100;
      fx = 167 + direction * (campusOneWayTravelProgress(t) - .5) * 100;
    } else if (parting) {
      // 告别后两人向两侧走远：先在中央并肩，再各自向外移出，不面对面。
      final u = Curves.easeOut.transform(((t - .24) / .76).clamp(0.0, 1.0));
      final gap = u * 58;
      x = 119 - gap;
      fx = 181 + gap;
    } else if (action == CampusSceneActivity.piano) {
      x = 139;
      fx = 238;
    } else if (action == CampusSceneActivity.riddle) {
      x = 124;
      fx = 176;
    } else if (action == CampusSceneActivity.viewPhoto ||
        action == CampusSceneActivity.hangPhoto) {
      x = 122;
      fx = 180;
    } else if (theatreAudience) {
      // The two vacant middle seats line up with the central aisle.
      x = 129;
      fx = 181;
    }
    final solo = !hasScenePartner;
    final atTable = homeGame ||
        action._family == _ActivityFamily.academic ||
        {
          CampusSceneActivity.booth,
          CampusSceneActivity.packBooth,
          CampusSceneActivity.gameTable,
          CampusSceneActivity.drink,
          CampusSceneActivity.prep,
          CampusSceneActivity.dumpling,
          CampusSceneActivity.zongzi,
          CampusSceneActivity.pumpkin,
          CampusSceneActivity.couplet
        }.contains(action);
    if (atTable && hasSurface) {
      x = stage.leftAnchorX;
      fx = stage.rightAnchorX;
    }
    if (action == CampusSceneActivity.pickup) x = 118;
    if (action == CampusSceneActivity.cart) {
      x = 145;
      fx = 191;
    }
    if (action == CampusSceneActivity.water) {
      x = 108;
      fx = 210;
    }
    if (action == CampusSceneActivity.volunteerRun) {
      x = 168;
      fx = 246;
    }
    if (action == CampusSceneActivity.catMeet) {
      x = 180;
    }
    if (action == CampusSceneActivity.sleep) {
      _drawDailyAction(c, action.name, t, x, fx);
      return;
    }
    final mirror = entrance.walkDirection < 0;
    // A free-standing table has two independent side approaches. Walls,
    // counters and landmarks keep their real orientation.
    final swapRoles = mirror && atTable && !solo;
    final leftWaiting = entrance == CampusEntrance.waitForFriend ||
        entrance == CampusEntrance.fromBack ||
        entrance == CampusEntrance.turnIn;
    final rightWaiting = entrance == CampusEntrance.joinFriend ||
        entrance == CampusEntrance.turnIn ||
        entrance == CampusEntrance.rightTogether;
    const arrival = .24;
    final a = Curves.easeInOut.transform((t / arrival).clamp(0.0, 1.0));
    c.save();
    final needsTemporaryTable = const {
      CampusSceneActivity.booth,
      CampusSceneActivity.packBooth,
      CampusSceneActivity.gameTable,
      CampusSceneActivity.prep,
      CampusSceneActivity.dumpling,
      CampusSceneActivity.zongzi,
      CampusSceneActivity.pumpkin,
      CampusSceneActivity.couplet,
    }.contains(action);
    final drawTemporaryTable =
        !stage.hasBuiltInSurface && stage.allowTemporaryTable && needsTemporaryTable;
    if (atTable) {
      final offset = switch (entrance) {
        CampusEntrance.leftTogether || CampusEntrance.waitForFriend => -18.0,
        CampusEntrance.rightTogether || CampusEntrance.joinFriend => 19.0,
        _ => 0.0
      };
      c.translate(offset, 0);
      if (drawTemporaryTable) _drawEventTable(c);
    }
    if (seated &&
        drawTemporaryTable &&
        !outdoor &&
        !parting &&
        action != CampusSceneActivity.piano &&
        !theatreAudience) {
      for (final chair in [x, if (!solo) fx]) {
        _drawEventChair(c, chair);
      }
    }
    // Screens, poster stands and the volunteer counter sit behind the actors.
    if (action._family == _ActivityFamily.academic) {
      _drawAcademicAction(c, action.name, t);
    }
    if (action == CampusSceneActivity.volunteerRun) {
      _drawDailyAction(c, action.name, t, x, fx);
    }
    for (final atRight in [true, false]) {
      if (solo && atRight) continue;
      final other = swapRoles ? !atRight : atRight;
      final anchor = atRight ? fx : x;
      final waiting = atRight ? rightWaiting : leftWaiting;
      final fixed = outdoor ||
          parting ||
          action == CampusSceneActivity.pickup ||
          workstation ||
          action == CampusSceneActivity.catMeet ||
          action == CampusSceneActivity.piano ||
          action == CampusSceneActivity.riddle;
      // Use only the clear near-side floor, keeping every shoe outside table legs.
      final start = waiting || fixed
          ? 0.0
          : (atRight ? 1 : -1) *
              (entrance == CampusEntrance.fromBack ? 10 : 31);
      final theatreWalk = theatreAudience && t < .58;
      final intoRow =
          Curves.easeInOut.transform(((t - .18) / .40).clamp(0.0, 1.0));
      final downAisle = Curves.easeInOut.transform((t / .32).clamp(0.0, 1.0));
      final aisleX = atRight ? 159.0 : 149.0;
      final footX = theatreAudience
          ? aisleX + (anchor - aisleX) * intoRow
          : anchor + (1 - a) * start;
      final moving = theatreAudience
          ? theatreWalk
          : parting
              ? t > arrival && t < .985
              : start != 0 && t > 0 && t < arrival;
      final jog = action == CampusSceneActivity.jog;
      final stride = parting && moving
          ? campusActorTravelStride((anchor - (atRight ? 181 : 119)).abs(), 1)
          : jog
              ? campusActorTravelStride(100 * campusOneWayTravelProgress(t), 1)
              : moving
                  ? math.sin(t / arrival * 4 * math.pi) *
                      (atRight ? -1 : 1)
                  : 0.0;
      final y = theatreAudience
          ? 161 - 19 * downAisle + 7 * intoRow
          : action == CampusSceneActivity.ride
              ? 137.0
              : action == CampusSceneActivity.piano
                  ? 142.0
                  : 145.0;
      final forward = action == CampusSceneActivity.ride ||
          jog && entrance.walkDirection > 0;
      final face = outdoor
          ? forward
          : parting
              ? atRight
              : !atRight;
      final crouch = id == 'campusCatPlay';
      final candy = action == CampusSceneActivity.watchScare && t >= .65;
      final gesture = switch (action) {
        CampusSceneActivity.part when t > .7 => 4.0 + beat * 1.5,
        _ when moving => 0.0,
        CampusSceneActivity.piano when !atRight => 6.0 + beat * 1.5,
        CampusSceneActivity.present when !other => 3.0 + beat * 2.0,
        _ => 1.5 + beat * 1.5,
      };
      final livePhase = sceneAmbientPhase;
      final ambientLocomotion = campusSceneUsesAmbientLocomotion(
          partner: other,
          hasAmbientActor: ambientActor != null,
          moving: moving,
          seated: seated);
      final taskPose = livePhase != null && !moving && !ambientLocomotion
          ? campusSceneTaskGesture(action, livePhase, partner: other)
          : null;
      final sceneMicro = livePhase != null &&
              taskPose == null &&
              !moving &&
              !ambientLocomotion &&
              !outdoor &&
              !parting
          ? _homeMoveForScene(id, castSeconds(other ? 1 : 0) * 1000,
              seated, other)
          : null;
      c.save();
      if (crouch) {
        c.translate(footX, y);
        c.scale(1, .83 + .015 * beat);
        c.translate(-footX, -y);
      }
      runner(
          c,
          Offset(footX + (sceneMicro?.step ?? 0), y),
          other,
          face,
          stride + (sceneMicro?.stride ?? 0),
          action == CampusSceneActivity.accept && t > .70,
          other ? companion ?? character : character,
          bond: other ? bond : null,
          castFriend: other && companion != null,
          seated: theatreAudience
              ? t >= .58
              : crouch ||
                  (seated && (waiting || fixed || a >= 1)) ||
                  action == CampusSceneActivity.piano && !atRight,
          gesture: ambientLocomotion ? 0 : gesture,
          frontHand: taskPose?.front ?? sceneMicro?.hand,
          rearHand: taskPose?.rear,
          headTilt: taskPose?.headTilt ?? sceneMicro?.tilt ?? 0,
          headShift: taskPose?.headShift ?? 0,
          food: candy ? _HeldFood.lollipop : null,
          bite: candy ? _biteBetween(t, .67, .98) : 0);
      if (action == CampusSceneActivity.drink && taskPose != null) {
        final cx = footX + (face ? 1 : -1) * taskPose.front.dx;
        final cy = y + taskPose.front.dy - 2;
        box(c, cx - 3, cy - 5, 6, 9, 1.3, const Color(0xfff2deab));
        oval(c, cx, cy - 5, 6.3, 2, const Color(0xffa57355));
        line(c, cx - 2.4, cy, cx + 2.4, cy, const Color(0xff76a59a), 1.35);
      }
      c.restore();
    }
    // Items in use appear only once their owners can reach them.
    if (!outdoor &&
        !parting &&
        action != CampusSceneActivity.piano &&
        !homeGame &&
        action != CampusSceneActivity.pickup &&
        action != CampusSceneActivity.catMeet &&
        t < arrival) {
      if (action == CampusSceneActivity.drink && hasSurface) {
        box(c, 144, 108, 11, 14, 2, const Color(0xff8dc1ae));
      }
      c.restore();
      return;
    }
    switch (action._family) {
      case _ActivityFamily.academic:
        break;
      case _ActivityFamily.social:
        if (!theatreAudience) _drawSocialAction(c, action.name, t, x, fx);
      case _ActivityFamily.daily:
        if (action != CampusSceneActivity.volunteerRun &&
            action != CampusSceneActivity.pickup) {
          _drawDailyAction(c, action.name, t, x, fx);
        }
      case _ActivityFamily.special:
        if (action == CampusSceneActivity.piano) {
          if (t > .44 && t < .80) {
            final lift = math.sin((t - .44) / .36 * math.pi);
            fill(
                c,
                Path()
                  ..moveTo(195, 55)
                  ..lineTo(210 - 12 * lift, 53 - 4 * lift)
                  ..lineTo(213 - 13 * lift, 64 - 3 * lift)
                  ..lineTo(195, 67)
                  ..close(),
                const Color(0xfffff4dd));
          }
        } else if (action == CampusSceneActivity.riddle) {
          line(c, x + 6, 124, x + 13, 115 - beat, _ink, 2);
        } else if (action == CampusSceneActivity.watchScare && t < .65) {
          fill(
              c,
              Path()
                ..moveTo(x + 13, 122)
                ..lineTo(x + 40, 105 + beat * 3)
                ..lineTo(x + 43, 120 + beat * 3)
                ..close(),
              const Color(0x66fff1bd));
          line(c, x + 6, 125, x + 14, 121, _ink, 3);
        }
    }
    c.restore();
  }
}

extension _EventFurniture on _CampusBrushes {
  void _drawEventTable(Canvas c) {
    const top = Color(0xffbc906a), edge = Color(0xff885d47);
    for (final x in [127.0, 173.0]) {
      box(c, x, 128, 3, 18, 1, edge);
      oval(c, x + 2, 147, 8, 2, const Color(0x407c6b58));
    }
    fill(
        c,
        Path()
          ..moveTo(124, 116)
          ..lineTo(176, 116)
          ..lineTo(183, 126)
          ..lineTo(117, 126)
          ..close(),
        top);
    box(c, 117, 125, 66, 4, 1, edge);
  }

  void _drawEventChair(Canvas c, double x) {
    box(c, x - 8, 128, 16, 8, 1.5, const Color(0xff8a6957));
    for (final dx in [-6.0, 5.0]) {
      line(c, x + dx, 135, x + dx, 146, const Color(0xff735342), 2);
    }
  }
}

double _biteBetween(double t, double start, double end) {
  final phase = ((t - start) / (end - start)).clamp(0.0, 1.0);
  return (1 - math.cos(phase * 2 * math.pi)) / 2;
}
