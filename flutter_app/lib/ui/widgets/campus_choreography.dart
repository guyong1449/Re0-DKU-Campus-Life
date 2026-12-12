part of 'campus_event_scene.dart';

enum _HeldFood { lollipop, sandwich, pizza, drumstick, chopsticks, fork }

extension _EventChoreography on _EventPainter {
  void _drawVolunteerFinish(Canvas c, double phase) {
    const route = CampusTravelLoop.volunteers;
    final margin = (route.distance - 300) / 2;
    final period = route.period(spriteLoopSeconds);
    _drawDailyAction(c, CampusSceneActivity.volunteerRun.name, phase, 168, 246);
    final live = sceneAmbientPhase != null;
    final seconds = timelineMilliseconds / 1000;
    for (var slot = 0; slot < 2; slot++) {
      final travel = live
          ? route.phase(seconds, slot, spriteLoopSeconds,
              paired: false, speed: spriteMotionSpeed)
          : (slot == 0 ? .56 : .39);
      if (travel < 0 || travel >= 1) continue;
      final pose = campusWalkingRoutePose(travel * period,
          period: period, route: CampusWalkingRoute.offscreenWrap,
          from: -margin, to: 300 + margin, paceVariation: route.pace, gaitSlot: slot);
      if (slot == 0) {
        _drawCrowdMember(c, Offset(pose.x, 149), 0, right: pose.right,
            scale: .82, stride: live ? pose.stride : 0,
            cheerful: true, authoredBackground: true);
      } else {
        runner(c, Offset(pose.x, 152), false, pose.right,
            live ? pose.stride : 0, false, character,
            scale: .86, blocking: CampusActorBlocking.fixedMark,
            expression: CampusSpriteExpression.smile, authoredExpression: true,
            frontHand: CampusHandPose.chest,
            handMotion: live ? .5 + .5 * math.sin(seconds * math.pi * 3) : 0);
      }
    }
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
    if (action == CampusSceneActivity.volunteerRun) {
      _drawVolunteerFinish(c, t);
      return;
    }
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
    final piano = action == CampusSceneActivity.piano;
    final theatreAudience = action == CampusSceneActivity.audience &&
        setting == CampusSetting.theatre;
    final backstage = action == CampusSceneActivity.backstage &&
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
    final surfaceReq = action.surfaceRequirement;
    final needsTable = switch (surfaceReq) {
      CampusSurfaceRequirement.requiredForegroundTable => true,
      CampusSurfaceRequirement.optionalTableOrHandheld =>
        stage.hasBuiltInForegroundSurface || stage.allowForegroundTable,
      CampusSurfaceRequirement.none => false,
    };
    final drawForegroundTable = needsTable &&
        !stage.hasBuiltInForegroundSurface &&
        stage.allowForegroundTable;
    final tabletop = !needsTable
        ? null
        : drawForegroundTable
            ? _SceneTabletop.foreground
            : switch (stage.builtInForegroundSurface) {
                final bounds? => _SceneTabletop(bounds),
                null => null,
              };
    final hasSurface = tabletop != null;
    final seated = homeGame ||
        switch (action) {
          CampusSceneActivity.audience ||
          CampusSceneActivity.ride ||
          CampusSceneActivity.piano => true,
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
    } else if (piano) {
      x = _pianoKeyboardCenter;
      fx = 252;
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
    } else if (backstage) {
      x = 104;
      fx = 196;
    }
    final solo = !hasScenePartner;
    final atTable = needsTable;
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
    if (action == CampusSceneActivity.catMeet) {
      x = 180;
      fx = 238;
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
    if (drawForegroundTable) {
      final offset = stage.hasBackdropFurniture
          ? 0.0
          : switch (entrance) {
              CampusEntrance.leftTogether || CampusEntrance.waitForFriend =>
                -18.0,
              CampusEntrance.rightTogether || CampusEntrance.joinFriend => 19.0,
              _ => 0.0
            };
      if (offset != 0) c.translate(offset, 0);
      _drawEventTable(c, style: stage.foregroundTableStyle);
    } else if (needsTable && _foregroundOnly &&
        previewLayers?.backdropSetting != setting) {
      final top = stage.builtInForegroundSurface;
      if (top != null) {
        _drawSceneDesk(c, top, campusFloorFor(setting).edge, const Color(0xff9a745e));
      }
    }
    if (backstage) _drawSocialAction(c, action, t, x, fx, tabletop: null);
    if (seated &&
        drawForegroundTable &&
        !outdoor &&
        !parting &&
        action != CampusSceneActivity.piano &&
        !theatreAudience &&
        action != CampusSceneActivity.audience) {
      for (final chair in [x, if (!solo) fx]) {
        _drawEventChair(c, chair);
      }
    }
    // Screens and poster stands sit behind the actors.
    if (action.family == CampusActivityFamily.academic) {
      _drawAcademicAction(c, action, t, tabletop: tabletop);
    }
    final cupsInHands = <bool>{};
    for (final atRight in [true, false]) {
      if (solo && atRight) continue;
      final other = swapRoles ? !atRight : atRight;
      final usesSeat = seated && !(piano && other);
      final anchor = atRight ? fx : x;
      final waiting = atRight ? rightWaiting : leftWaiting;
      final fixed = outdoor ||
          parting ||
          action == CampusSceneActivity.pickup ||
          workstation ||
          action == CampusSceneActivity.catMeet ||
          action == CampusSceneActivity.piano ||
          action == CampusSceneActivity.riddle ||
          action == CampusSceneActivity.audience;
      // Use only the clear near-side floor, keeping every shoe outside table legs.
      final start = waiting || fixed || backstage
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
      final y = backstage
          ? 111.0
          : theatreAudience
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
      final crouch = action == CampusSceneActivity.catMeet && !moving &&
          id != 'cat' && !other;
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
          seated: usesSeat);
      final taskPose = livePhase != null && !moving && !ambientLocomotion
          ? campusSceneTaskGesture(action, livePhase,
              partner: other, hasSurface: hasSurface)
          : null;
      final sceneMicro = livePhase != null &&
              action != CampusSceneActivity.piano &&
              taskPose == null &&
              !moving &&
              !ambientLocomotion &&
              !outdoor &&
              !parting
          ? _homeMoveForScene(id, castSeconds(other ? 1 : 0) * 1000, other)
          : null;
      final sits = theatreAudience
          ? t >= .58
          : crouch || (usesSeat && (waiting || fixed || a >= 1));
      final carriesCup = action == CampusSceneActivity.drink &&
          (tabletop == null || taskPose != null);
      if (carriesCup) cupsInHands.add(atRight);
      final feet = Offset(footX, y);
      c.save();
      if (crouch) {
        c.translate(footX, y);
        c.scale(1, .83 + .015 * beat);
        c.translate(-footX, -y);
      }
      runner(
          c,
          feet,
          other,
          face,
          stride,
          action == CampusSceneActivity.accept && t > .70,
          other ? _partner : character,
          bond: other ? bond : null,
          castFriend: other && companion != null,
          seated: sits,
          seatSupport: crouch
              ? _SeatSupport.ground
              : theatreAudience || action == CampusSceneActivity.piano ||
                  action == CampusSceneActivity.ride
                  ? _SeatSupport.builtIn
                  : _SeatSupport.chair,
          blocking: ambientLocomotion
              ? CampusActorBlocking.adaptive
              : CampusActorBlocking.fixedMark,
          gesture: ambientLocomotion ? 0 : gesture,
          frontHand: (carriesCup && taskPose == null) ||
                  (action == CampusSceneActivity.card && tabletop == null)
              ? CampusHandPose.hold
              : taskPose?.front ?? sceneMicro?.hand,
          rearHand: taskPose?.rear,
          handMotion: taskPose?.motion ?? 0,
          rearHandMotion: taskPose?.motion ?? 0,
          heldProp: carriesCup
              ? (canvas, grip) => _drawSceneCup(
                    canvas, grip.translate(0, 4), rightSide: atRight)
              : action == CampusSceneActivity.card && tabletop == null
                  ? (canvas, grip) => _milestonePaper(canvas, grip)
              : taskPose == null || other
                  ? null
                  : switch (action) {
                      CampusSceneActivity.record => (canvas, grip) =>
                        _milestonePaper(canvas, grip),
                      CampusSceneActivity.travelPhoto => (canvas, grip) =>
                        _heldCampusCamera(canvas, grip, taskPose.motion),
                      CampusSceneActivity.water => (canvas, grip) =>
                        _heldWateringCan(canvas, grip, taskPose.motion),
                      CampusSceneActivity.wash || CampusSceneActivity.dry =>
                        (canvas, grip) => _heldLaundry(canvas, grip, taskPose.motion),
                      _ => null,
                    },
          headTilt: taskPose?.headTilt ?? sceneMicro?.tilt ?? 0,
          headShift: taskPose?.headShift ?? 0,
          food: candy ? _HeldFood.lollipop : null,
          bite: candy ? _biteBetween(t, .67, .98) : 0);
      c.restore();
    }
    if (action == CampusSceneActivity.drink && tabletop != null) {
      for (final atRight in [false, if (!solo) true]) {
        if (!cupsInHands.contains(atRight)) {
          final base = tabletop.contact(across: atRight ? .69 : .32);
          _drawSceneCup(c, base, rightSide: atRight);
        }
      }
    }
    // Items in use appear only once their owners can reach them.
    if (!outdoor &&
        !parting &&
        action != CampusSceneActivity.piano &&
        !homeGame &&
        action != CampusSceneActivity.pickup &&
        action != CampusSceneActivity.catMeet &&
        t < arrival) {
      c.restore();
      return;
    }
    switch (action.family) {
      case CampusActivityFamily.academic:
        break;
      case CampusActivityFamily.social:
        if (!theatreAudience && !backstage) {
          _drawSocialAction(c, action, t, x, fx, tabletop: tabletop);
        }
      case CampusActivityFamily.daily:
        if (action != CampusSceneActivity.pickup) {
          _drawDailyAction(c, action.name, t, x, fx);
        }
      case CampusActivityFamily.special:
        if (action == CampusSceneActivity.riddle) {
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

double _biteBetween(double t, double start, double end) {
  final phase = ((t - start) / (end - start)).clamp(0.0, 1.0);
  return (1 - math.cos(phase * 2 * math.pi)) / 2;
}
