part of 'campus_event_scene.dart';

extension _CampusSharedActivity on _EventPainter {
  void _paintSharedActivity(Canvas c, double t) {
    if (id == 'peerInvite:baySunset' &&
        storyChoice?.id == 'photo_cat:baySunset') {
      _photographBayCat(c, t);
      return;
    }
    if (setting == CampusSetting.theatre &&
        spec.activity == CampusSceneActivity.audience) {
      _drawSeatingEntrance(c, sceneAmbientPhase ?? 0);
      return;
    }
    if (setting == CampusSetting.dining &&
        spec.activity == CampusSceneActivity.microwave) {
      final oneShot = spec.playback == CampusScenePlayback.forward;
      final phase = oneShot
          ? storyChoice?.phase ?? (t / _resultStart)
          : sceneAmbientPhase ?? (t / _resultStart);
      _drawCounterMicrowave(c, phase, oneShot: oneShot);
      return;
    }
    // Pickups are physical-location actions, never shared scenery props.
    if (spec.activity == CampusSceneActivity.pickup) {
      switch (setting) {
        case CampusSetting.trayReturn:
          _drawTrayReturn(c, (t / _resultStart).clamp(0.0, 1.0));
        case CampusSetting.deliveryLocker:
          _drawPickupCabinetWithInset(c, t);
        default:
          throw StateError(
              'Pickup scene "$id" has incompatible setting $setting');
      }
      _drawAmbientCat(c);
      return;
    }
    if (spec.activity == CampusSceneActivity.viewPhoto &&
        (setting == CampusSetting.gallery ||
            spec.photographyWorkshop)) {
      _drawFoldingGalleryVisit(c);
      _drawAmbientCat(c);
      return;
    }
    if (setting == CampusSetting.clubroom &&
        (spec.activity == CampusSceneActivity.perform ||
            spec.activity == CampusSceneActivity.soundcheck)) {
      _drawLoopingRoomSoundcheck(c, t);
      _drawAmbientCat(c);
      return;
    }
    if (spec.activity == CampusSceneActivity.jog ||
        setting == CampusSetting.track) {
      _drawOneWayTrackRun(c);
      _drawAmbientCat(c);
      return;
    }
    if (spec.activity == CampusSceneActivity.ride) {
      _drawOneWayBayRide(c);
      _drawAmbientCat(c);
      return;
    }
    _drawAmbientDetail(c);
    void finishScene() {
      _drawActivityAccent(c);
      _drawAmbientCat(c);
    }

    final phase = (t / _resultStart).clamp(0.0, 1.0);
    if (setting == CampusSetting.biologyLab ||
        setting == CampusSetting.physicsLab ||
        setting == CampusSetting.materialsLab) {
      runner(c, const Offset(88, 148), false, true, 0, false, character);
      runner(c, const Offset(220, 127), true, false, 0, false,
          _partner,
          frontHand: CampusHandPose.desk,
          handMotion: phase,
          heldProp: setting == CampusSetting.biologyLab
              ? (canvas, grip) {
                  final x = grip.dx;
                  final y = grip.dy - 5;
                  box(canvas, x - 2, y - 5, 4, 11, 1, const Color(0xffb8d9d8));
                  dot(canvas, x, y + 3, 1.1, const Color(0xffbd7b7f));
                }
              : null);
      if (setting == CampusSetting.biologyLab) {
        _biologyLabAction(c, phase);
      } else if (setting == CampusSetting.physicsLab) {
        _physicsLabAction(c, phase);
      } else {
        _materialsSemAction(c, phase);
      }
      finishScene();
      return;
    }
    if (spec.activity == CampusSceneActivity.catMeet &&
        setting == CampusSetting.computerClass) {
      _drawKeyboardCat(c, phase);
      finishScene();
      return;
    }
    if (setting == CampusSetting.pool && act == EventAct.walk) {
      _drawSwimmers(c, t);
      finishScene();
      return;
    }
    if (setting == CampusSetting.badmintonHall &&
        (id.startsWith('classroom:') || id.startsWith('weekly_class:'))) {
      final choice = _weeklyClassVisualChoice(storyChoice?.id);
      final phase = sceneAmbientPhase ?? t;
      final plays = choice == null || choice == WeeklyClassBuff.practice;
      final skipping = choice?.isSkip == true;
      final beat = (math.sin(phase * math.pi * 4) + 1) / 2;
      final exit = skipping ? 131 * _sceneTravel(storyChoice!.phase, .16, 1) : 0.0;
      for (final other in [false, if (hasScenePartner) true]) {
        final x = other ? 205.0 : 95.0 - exit;
        final wave = (math.sin(phase * math.pi * 4 + (other ? math.pi : 0)) + 1) / 2;
        final note = !other && choice == WeeklyClassBuff.notes;
        final ask = !other && choice == WeeklyClassBuff.ask;
        runner(c, Offset(x, 141), other, other ? false : !skipping,
            other ? 0 : _sceneStride(exit, 131, .88), false, character,
            scale: .88, blocking: CampusActorBlocking.fixedMark,
            authoredExpression: true,
            expression: ask ? CampusSpriteExpression.talk
                : plays ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
            frontHand: plays || ask ? CampusHandPose.raise
                : note ? CampusHandPose.desk : null,
            handMotion: plays ? wave : .46,
            heldProp: plays
                ? (canvas, grip) => _rallyRacket(canvas, grip, wave)
                : note
                    ? (canvas, grip) => _milestonePaper(canvas, grip, width: 10)
                    : null);
      }
      if (plays) {
        dot(c, 111 + beat * 78, 108 - 19 * math.sin(beat * math.pi), 1.6,
            const Color(0xfffff4db));
      }
      finishScene();
      return;
    }
    if (id.startsWith('classroom:') || id.startsWith('weekly_class:')) {
      final phase = sceneAmbientPhase ?? (t / _resultStart).clamp(0.0, 1.0);
      final pointMotion = .5 + .5 * math.sin(phase * math.pi * 4);
      final lecturer = _partner;
      final leftPodium = setting == CampusSetting.tieredHall;
      final choice = _weeklyClassVisualChoice(storyChoice?.id);
      final answer = choice == WeeklyClassBuff.ask;
      final choicePhase = storyChoice?.phase ?? 0;
      final note = choice == WeeklyClassBuff.notes;
      final practice = choice == WeeklyClassBuff.practice;
      final studentTop = _SceneTabletop(
        Rect.fromLTWH(leftPodium ? 150 : 98, 124, 38, 4),
      );
      void drawStudentDesk() {
        _drawSceneDesk(c, studentTop.bounds, 149, const Color(0xffb58a66));
        studentTop.place(c, (canvas) {
          _propBox(canvas, -8, -4, 16, 4, .65, const Color(0xffeee5d3));
          if (!note && !practice) return;
          final beat = .5 + .5 * math.sin(phase * 2 * math.pi);
          for (var i = 0; i < (beat * 4).floor().clamp(0, 3); i++) {
            line(canvas, -6, -3.2 + i * .8, 2.0 + i,
                -3.2 + i * .8, const Color(0xff738d9d), .55);
          }
        }, across: leftPodium ? .58 : .38);
      }

      void pupil(double x, bool right) {
        if (choice?.isSkip == true) {
          final motion = _sceneTravel(choicePhase, .17, 1);
          final distance = (333 - x) * motion;
          runner(c, Offset(x + distance, 145 + 8 * motion), false, true,
              _sceneStride(distance, 333 - x, .89), false, character,
              scale: .89, seated: choicePhase < .13,
              blocking: CampusActorBlocking.fixedMark,
              authoredExpression: true,
              expression: CampusSpriteExpression.calm);
          return;
        }
        final beat = .5 + .5 * math.sin(phase * 2 * math.pi);
        runner(c, Offset(x, 145), false, right, 0, false, character,
            seated: true,
            authoredExpression: true,
            expression: answer && choicePhase > .3 && beat > .35
                ? CampusSpriteExpression.talk
                : practice || note
                    ? CampusSpriteExpression.stern
                    : CampusSpriteExpression.calm,
            frontHand: answer
                ? CampusHandPose.raise
                : note || practice
                    ? CampusHandPose.desk
                    : null,
            handMotion: note || practice ? beat : .50,
            headYaw: answer ? .65 : null,
            headTilt: note || practice ? .14 : .08 * beat);
      }

      void clicker(Canvas canvas, Offset grip) =>
          box(canvas, grip.dx - 1, grip.dy - 2, 5, 2.4, .75,
              const Color(0xff3f515e));
      if (leftPodium) {
        // Tiered hall has the podium at front-left (x=33) and student desk on the right.
        runner(c, const Offset(36, 126), true, true, 0, false, lecturer,
            frontHand: CampusHandPose.raise,
            handMotion: pointMotion,
            heldProp: clicker);
        box(c, 186, 135, 23, 5, 2, const Color(0xff9a745e));
        for (final x in [188.0, 205.0]) {
          line(c, x, 140, x, 149, _ink, 2);
        }

      } else {
        box(c, 76, 135, 23, 5, 2, const Color(0xff9a745e));
        for (final x in [78.0, 95.0]) {
          line(c, x, 140, x, 149, _ink, 2);
        }

        runner(c, const Offset(220, 127), true, false, 0, false, lecturer,
            frontHand: CampusHandPose.raise,
            handMotion: pointMotion,
            heldProp: setting == CampusSetting.teachingLab ? null : clicker);
        if (setting == CampusSetting.teachingLab) {
          // The demonstration equipment sits on the instructor's bench.
          box(c, 167, 114, 41, 3, 1, const Color(0xff5d756f));
          for (final x in [170.0, 202.0]) {
            line(c, x, 117, x, 132, _ink, 1.8);
          }
          if (id.endsWith('BIOL110')) {
            line(c, 181, 112, 187, 98, _ink, 2.7);
            line(c, 184, 97, 192, 101, _ink, 3.2);
            box(c, 178, 112, 15, 2, 1, _ink);
            box(c, 180, 106, 10, 2, .5, _ink);
          } else {
            fill(
                c,
                Path()
                  ..moveTo(182, 101)
                  ..lineTo(187, 101)
                  ..lineTo(187, 105)
                  ..lineTo(192, 113)
                  ..lineTo(177, 113)
                  ..lineTo(182, 105)
                  ..close(),
                const Color(0xffc1d9db));
            box(
                c,
                180,
                110,
                9,
                2,
                1,
                Color.lerp(
                    const Color(0xffc3d9da), const Color(0xffdf99ab), t)!);
          }
        }
      }
      pupil(leftPodium ? 197 : 87, !leftPodium);
      drawStudentDesk();
      finishScene();
      return;
    }
    final chase = spec.interaction;
    if (chase != null) {
      _drawWalkingInteraction(c, chase, _highlightProgress(.62));
      finishScene();
      return;
    }
    if (spec.activity == CampusSceneActivity.tour) {
      _drawTourWalk(c);
      finishScene();
      return;
    }
    // The registered activity is the deliberate shared choreography.
    _drawEventActivity(c, t);
    finishScene();
  }
}
