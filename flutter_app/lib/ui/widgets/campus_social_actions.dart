part of 'campus_event_scene.dart';

// ── 动作层 · 社交类动作 ──
// 英文：Social actions.
// 绘制人物：围桌发牌掷骰、展台递资料/简历、聊天交换联系方式、两人靠近、分享食物饮品、递物合影等社交动作。
// 动作枚举入口：campus_choreography.dart 的 _Activity 映射；本文件负责对应分支的人物姿势与手部道具。
// QA 重点：多人间距不压团、递物前后手物闭合、人物与背景层级正确（见方案第 5 节 A1–A7）。

extension _SocialActions on _EventPainter {
  void _drawSceneCup(Canvas c, Offset base, {required bool rightSide}) {
    final (x, y) = (base.dx, base.dy);
    final color = rightSide ? const Color(0xffd4a472) : const Color(0xff8dc1ae);
    _propBox(c, x - 5, y - 14, 10, 14, 2, color);
    oval(c, x, y - 13.5, 10, 2.6, const Color(0xffa57355));
    line(c, x + 1, y - 14, x + 3.5, y - 20, const Color(0xfff5ecd5), 1.3);
  }

  /// The project fair's display board and the two students discussing it.
  // ignore: unused_element
  void _drawProjectRecruitmentBooth(Canvas c, double t) {
    const board = Color(0xff725d4d);
    const paper = Color(0xfff5efd9);
    const ink = Color(0xff465d65);
    // A standing research poster with a small chart and diagram panels.
    _propBox(c, 133, 76, 42, 43, 2, board);
    box(c, 136, 79, 36, 37, 1, paper);
    box(c, 140, 83, 28, 4, 1, const Color(0xff78968d));
    line(c, 141, 90, 162, 90, ink, 1);
    line(c, 141, 93, 157, 93, const Color(0xffb28c65), .8);
    // Research chart: axes, measured series, and a compact legend.
    line(c, 141, 109, 141, 97, ink, .8);
    line(c, 141, 109, 153, 109, ink, .8);
    line(c, 143, 106, 147, 103, const Color(0xff739c88), 1.2);
    line(c, 147, 103, 151, 105, const Color(0xffd49a59), 1.2);
    box(c, 156, 98, 12, 11, 1, const Color(0xffe3e7dc));
    line(c, 158, 107, 158, 102, const Color(0xff739c88), 1.5);
    line(c, 161, 107, 161, 100, const Color(0xffd49a59), 1.5);
    line(c, 164, 107, 164, 104, const Color(0xff8b91a2), 1.5);
    // Table carries a prototype, handouts, and a labelled project sketch.
    box(c, 119, 121, 69, 4, 2, const Color(0xff8b684c));
    line(c, 124, 125, 124, 140, board, 2);
    line(c, 183, 125, 183, 140, board, 2);
    box(c, 124, 113, 17, 7, 1, const Color(0xffd4e0d2));
    box(c, 126, 115, 5, 3, 1, const Color(0xff799c8c));
    line(c, 134, 116, 139, 116, ink, .8);
    box(c, 166, 114, 15, 6, 1, paper);
    line(c, 168, 116, 179, 116, const Color(0xffa38d6f), .7);
  }

  /// Visitor walks along the gallery wall and pauses at the framed photos.
  /// Frames remain mounted and are painted by the gallery setting.
  // ignore: unused_element
  void _drawPhotoGalleryVisit(Canvas c, double t) {
    const path = [
      (0.0, Offset(35, 145)),
      (.24, Offset(92, 145)),
      (.40, Offset(112, 145)),
      (.58, Offset(151, 145)),
      (.73, Offset(172, 145)),
      (1.0, Offset(245, 145)),
    ];
    final viewing = (t >= .24 && t < .40) || (t >= .58 && t < .73);
    _drawWalkingActor(c, t, path,
        right: true,
        hand: viewing ? CampusHandPose.raise : CampusHandPose.desk,
        satisfied: t >= .73);
  }

  void _drawWalkingInteraction(Canvas c, CampusWalkingInteraction action, double t) {
    switch (action) {
      case CampusWalkingInteraction.soundcheck:
        _drawStageSoundcheck(c, t);
      case CampusWalkingInteraction.trays:
        _drawTrayReturn(c, t);
      case CampusWalkingInteraction.rollingToken:
        _drawRollingToken(c, t);
    }
  }

  Offset _sceneMark(double time, List<(double, Offset)> marks) {
    if (time <= marks.first.$1) return marks.first.$2;
    for (var i = 1; i < marks.length; i++) {
      final (from, start) = marks[i - 1];
      final (to, end) = marks[i];
      if (time < to) {
        return Offset.lerp(start, end,
            Curves.easeInOut.transform((time - from) / (to - from)))!;
      }
    }
    return marks.last.$2;
  }

  Offset _drawWalkingActor(Canvas c, double t, List<(double, Offset)> path,
      {required bool right,
      required CampusHandPose hand,
      required bool satisfied,
      bool crouch = false}) {
    final foot = _sceneMark(t, path);
    final movement = (foot - _sceneMark(t - .018, path)).distance;
    var distance = 0.0;
    for (var i = 1; i < path.length; i++) {
      final (start, from) = path[i - 1];
      final (end, to) = path[i];
      if (t <= start) break;
      if (t >= end) {
        distance += (to - from).distance;
      } else {
        distance += (foot - from).distance;
        break;
      }
    }
    final stride = movement < .06
        ? 0.0
        : campusActorTravelStride(distance, 1) * (movement / 3).clamp(0.0, 1.0);
    final lift = crouch ? .85 : 1.0;
    c.save();
    c.translate(foot.dx, foot.dy);
    c.scale(1, lift);
    c.translate(-foot.dx, -foot.dy);
    var grip = foot;
    runner(c, foot, false, right, stride, false, character,
        frontHand: hand, blocking: CampusActorBlocking.fixedMark,
        onGrip: (canvas, local) {
          grip = _scenePoint(canvas, local);
        },
        expression: satisfied ? finishFace(false) : spriteExpression(false));
    c.restore();
    return grip;
  }

  void _drawTrayReturn(Canvas c, double t) {
    const pickUp = .24;
    const atBin = .48;
    const cleared = .57;
    const onBelt = .79;
    const path = [
      (0.0, Offset(46, 150)),
      (pickUp, Offset(84, 145)),
      (.29, Offset(84, 145)),
      (atBin, Offset(150, 145)),
      (.59, Offset(150, 145)),
      (onBelt, Offset(194, 147)),
    ];
    final pickingUp = t >= .18 && t < .29;
    final tipping = t >= atBin && t < .59;
    final carrying = t >= pickUp && t < onBelt;
    final hand = pickingUp || tipping || onBelt - t <= .065 && t < .84
        ? CampusHandPose.chest
        : carrying
            ? CampusHandPose.hold
            : CampusHandPose.desk;
    const deck = Offset(_DiningArt._returnBeltX, _DiningArt._returnBeltY);
    if (t < pickUp) {
      _drawReturnTray(c, const Offset(94, 121), hasScraps: true);
    }
    if (t >= onBelt) {
      final phase = ((t - onBelt) / (1 - onBelt)).clamp(0.0, 1.0);
      final tray = deck.translate(72 * phase, 0);
      _drawReturnTray(c, tray, hasScraps: false);
    }
    final grip = _drawWalkingActor(c, t, path,
        right: true, hand: hand, satisfied: t >= onBelt);
    if (carrying) {
      final tilt =
          tipping ? .63 * math.sin((t - atBin) / (.59 - atBin) * math.pi) : 0.0;
      _drawReturnTray(c, grip, hasScraps: t < cleared, tilt: tilt);
    }
    if (t >= .535 && t < cleared) {
      final drop = (t - .535) / (cleared - .535);
      dot(c, 163.5, 119 + 5 * drop, 1.35, const Color(0xffdfd0a4));
      dot(c, 160.5, 117 + 5 * drop, .85, const Color(0xffa5ae77));
    }
  }

  void _drawSeatedMockInterview(Canvas c, double t) {
    _drawEventTable(c);
    const white = Color(0xfff7f6ee);
    const blueMesh = Color(0xff6d8aa5);
    const blueSeat = Color(0xff809fb7);
    for (final teacher in [false, if (hasScenePartner) true]) {
      final x = teacher ? 202.0 : 98.0;
      final seat = x + (teacher ? 8 : -8);
      final phase = castPhase(sceneAmbientPhase ?? t, teacher ? 1 : 0);
      final wave = spriteMotionSeconds == null
          ? 0.0
          : math.sin(phase * 2 * math.pi);
      box(c, seat - 16, 103, 30, 26, 3.5, white);
      box(c, seat - 13, 106, 24, 19, 2, blueMesh);
      for (final dx in [-11.0, 10.0]) {
        line(c, seat + dx, 132, seat + dx + dx.sign * 2, 149, white, 2);
      }
      box(c, seat - 14, 130, 28, 6, 2, white);
      box(c, seat - 12, 130, 24, 3, 1.2, blueSeat);
      runner(c, Offset(x, 144), teacher, !teacher, 0, false,
          teacher ? _partner : character,
          seated: true, seatSupport: _SeatSupport.builtIn,
          blocking: CampusActorBlocking.fixedMark, scale: .85, castFriend: teacher,
          headTilt: wave * .035,
          frontHand: wave > 0 ? CampusHandPose.desk : null, handMotion: wave.clamp(0.0, 1.0),
          expression: wave > .55
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.calm);
    }
    box(c, 139, 117, 22, 10, 1.1, const Color(0xfff8edcf));
    line(c, 143, 120, 156, 120, blueMesh, .8);
    line(c, 143, 123, 153, 123, blueMesh, .8);
  }

  // Match the clubroom's existing plum/ink colors. Use canvas notes instead
  // of a font glyph; that also keeps exported previews free of missing boxes.
  void _drawLoopingRoomSoundcheck(Canvas c, double t) {
    final awake = sceneAmbientPhase != null || spriteMotionSeconds != null;
    final phase = sceneAmbientPhase ?? t;
    const plum = Color(0xff665b76);
    const music = [Color(0xff85688b), Color(0xff357fac)];
    for (final other in [false, if (hasScenePartner) true]) {
      final slot = other ? 1 : 0;
      final micX = other ? 188.0 : 112.0;
      final local = castPhase(phase, slot);
      final pulse = awake ? .5 - .5 * math.cos(local * 4 * math.pi) : 0.0;
      line(c, micX, 91, micX, 124, _ink, 2);
      line(c, micX - 8, 124, micX + 8, 124, _ink, 2);
      oval(c, micX, 90, 9, 12, plum);
      runner(c, Offset(other ? 226 : 74, 146), other, !other, 0, false,
          other ? _partner : character,
          blocking: CampusActorBlocking.fixedMark,
          castFriend: other,
          frontHand: pulse > .63 ? CampusHandPose.raise : null, handMotion: pulse,
          expression: pulse > .63
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.calm);
      final edge = other ? 242.0 : 30.0;
      // Stay below the cream prop (y=90–95), even at maximum amplitude.
      const waveY = 113.0;
      for (var i = 0; i < 5; i++) {
        final shape = math.sin((i + 1) * math.pi / 6);
        final h = 2 + shape * (3 + pulse * 11);
        box(c, edge + i * 4, waveY - h / 2, 2.3, h, 1.1, music[slot]);
      }
      if (awake) {
        _drawSoftNote(c, other ? 246 : 51, 77,
            music[slot], delay: .7 + slot * .82);
      }
    }
  }

  void _drawStageSoundcheck(Canvas c, double t) {
    const gold = Color(0xffefc564);
    const green = Color(0xff8bbaa0);
    const metal = Color(0xff9ca4b0);
    const cable = Color(0xff34313e);
    const pickUp = .27;
    const plugIn = .63;
    const tested = .82;
    const path = [
      (0.0, Offset(57, 119)),
      (pickUp, Offset(92, 117)),
      (.32, Offset(92, 117)),
      (plugIn, Offset(145, 118)),
      (.72, Offset(145, 118)),
      (tested, Offset(151, 117)),
      (.9, Offset(151, 117)),
      (1.0, Offset(165, 117)),
    ];
    box(c, 85, 94, 32, 8, 2, const Color(0xff454552));
    for (final x in [89.0, 112.0]) {
      line(c, x, 102, x, 117, cable, 1.6);
    }
    for (var lamp = 0; lamp < 4; lamp++) {
      dot(
          c,
          89 + lamp * 6.0,
          97.5,
          1.5,
          t >= tested
              ? green
              : t >= plugIn
                  ? gold
                  : metal);
    }
    const mic = Offset(157, 89);
    line(c, mic.dx, mic.dy, mic.dx, 118, cable, 1.8);
    line(c, 151, 117, 164, 117, cable, 1.4);
    line(c, 155, 91, 160, 88, metal, 2.5);
    if (t >= plugIn) {
      outline(
          c,
          Path()
            ..moveTo(111, 101)
            ..quadraticBezierTo(111, 118, 122, 119)
            ..quadraticBezierTo(143, 124, 157, 115)
            ..lineTo(mic.dx, mic.dy + 3),
          cable,
          1.3);
    } else if (t < pickUp) {
      oval(c, 102, 92, 10, 4, cable);
      oval(c, 102, 92, 6, 2.5, metal);
    }
    final holding = t >= pickUp && t < plugIn;
    final grip = _drawWalkingActor(c, t, path,
        right: true,
        hand:
            holding || t >= .58 ? CampusHandPose.chest : CampusHandPose.desk,
        satisfied: t >= tested);
    if (holding) {
      outline(
          c,
          Path()..addOval(Rect.fromCenter(center: grip, width: 9, height: 5)),
          cable,
          1.3);
      line(c, grip.dx + 3, grip.dy + 1, grip.dx + 6, grip.dy + 5, metal, 1.1);
    }
    if (t >= tested) {
      final pulse = sceneAmbientPhase ?? 0;
      glyph(c, Icons.music_note_rounded, 169,
          80 - 3 * math.sin(pulse * 2 * math.pi), 13,
          CampusScenePalette.accent(gold));
    }
    const audience = [51.0, 77.0, 103.0, 207.0, 233.0, 259.0];
    for (final (slot, x) in audience.indexed) {
      _drawCrowdMember(c, Offset(x, 160), slot + 3,
          right: x < 150, scale: .25, seated: true,
          seatSupport: _SeatSupport.builtIn, cheerful: t >= tested);
    }
  }

  void _drawRollingToken(Canvas c, double t) {
    const gold = Color(0xffefc564);
    const core = Color(0xffcb9244);
    const catchAt = .78;
    const tokenPath = [
      (0.0, Offset(98, 145)),
      (.24, Offset(174, 146)),
      (.54, Offset(229, 148)),
      (.67, Offset(224, 149)),
    ];
    const actorPath = [
      (0.0, Offset(65, 147)),
      (.10, Offset(65, 147)),
      (.38, Offset(133, 146)),
      (.66, Offset(214, 150)),
    ];
    final crouch = t >= .68 && t < .85;
    final grip = _drawWalkingActor(c, t, actorPath,
        right: true,
        hand: crouch ? CampusHandPose.desk : CampusHandPose.raise,
        satisfied: t >= catchAt,
        crouch: crouch);
    if (t < catchAt) {
      final token = _sceneMark(t, tokenPath);
      final liftToHand = ((t - .7) / (catchAt - .7)).clamp(0.0, 1.0);
      final bounce = t < .67 ? 3 * math.sin(t * math.pi * 15).abs() : 0.0;
      final center =
          Offset.lerp(token.translate(0, -3 - bounce), grip, liftToHand)!;
      oval(c, token.dx, token.dy, 8, 2, const Color(0x47776248));
      final width =
          t < .67 ? 3.7 + 3.1 * math.cos(t * math.pi * 17).abs() : 6.8;
      oval(c, center.dx, center.dy, width, 6.7, gold);
      oval(c, center.dx, center.dy, width * .44, 3.2, core);
    } else {
      dot(c, grip.dx, grip.dy, 2.8, gold);
      dot(c, grip.dx, grip.dy, 1.1, core);
    }
  }

  void _drawSocialAction(
      Canvas c, CampusSceneActivity action, double t, double x, double fx,
      {required _SceneTabletop? tabletop}) {
    final hasSurface = tabletop != null;
    const wood = Color(0xff9a684b);
    const paper = Color(0xfffff4d5);
    const accent = Color(0xffc66f50);
    final pulse = math.sin(t * math.pi * 4);
    final left = math.min(x, fx), right = math.max(x, fx);
    final mid = (left + right) / 2;
    switch (action) {
      case CampusSceneActivity.audience:
        if ({
          CampusSetting.tieredCinema,
          CampusSetting.screeningRoom,
          CampusSetting.avLounge,
          CampusSetting.mediaClass,
          CampusSetting.hybridForum
        }.contains(setting)) {
          // The film or sound display is already part of this room.
          break;
        }
        // Small stage and a compact audience row leave the scene open.
        final inTheatre = setting == CampusSetting.theatre;
        if (!inTheatre) {
          _propBox(c, 130, 102, 40, 12, 2, const Color(0xff825c70));
        }
        _drawCrowdMember(c, Offset(150, inTheatre ? 117 : 105), 0,
            right: true, scale: .34, cheerful: true);
        final seats = inTheatre
            ? const [51.0, 77.0, 103.0, 207.0, 233.0, 259.0]
            : const [78.0, 92.0, 106.0, 194.0, 208.0, 222.0];
        for (final (slot, xx) in seats.indexed) {
          _drawCrowdMember(c, Offset(xx, inTheatre ? 160 : 132), slot + 3,
              right: xx < mid,
              scale: inTheatre ? .31 : .25,
              seated: true,
              seatSupport: inTheatre ? _SeatSupport.builtIn : _SeatSupport.chair,
              handPose: CampusHandPose.raise, handMotion: pulse.abs().clamp(0.0, 1.0));
        }
      case CampusSceneActivity.backstage:
        // The rack's feet sit on the rear stage deck, behind both actors.
        c.save();
        c.translate(0, -10);
        line(c, 128, 76, 128, 115, wood, 3);
        line(c, 172, 76, 172, 115, wood, 3);
        line(c, 128, 77, 172, 77, wood, 2);
        fill(
            c,
            Path()
              ..moveTo(126, 80)
              ..lineTo(142, 80)
              ..lineTo(138, 113)
              ..lineTo(126, 113)
              ..close(),
            const Color(0xffb37984));
        final pull = 3 * pulse;
        line(c, 138, 83, 143 + pull, 107, const Color(0xffead6a5), 1.5);
        box(c, 151, 108, 11, 6, 1, const Color(0xffd59a54));
        c.restore();
      case CampusSceneActivity.soundcheck:
        line(c, mid, 93, mid, 118, _ink, 2);
        line(c, mid - 8, 118, mid + 8, 118, _ink, 2);
        oval(c, mid, 92, 10, 13, const Color(0xff6e657c));
        for (var i = 0; i < 5; i++) {
          final h = 3 + (i % 3) * 2.0 + pulse.abs() * 2;
          box(c, mid - 16 + i * 2.6, 119 - h, 2.0, h, 1,
              const Color(0xff71a58a));
          box(c, mid + 4 + i * 2.6, 119 - (h + (i % 2) * 2), 2.0,
              h + (i % 2) * 2, 1, accent);
        }
      case CampusSceneActivity.perform:
        line(c, mid + 12, 90, mid + 12, 120, _ink, 2);
        line(c, mid + 4, 120, mid + 20, 120, _ink, 2);
        oval(c, mid + 12, 90, 9, 12, const Color(0xff665b76));
        // Hold the acoustic guitar at chest/hand height so it never crosses the face.
        final strum = pulse * .8;
        oval(c, left + 10, 131, 14, 10, const Color(0xffb17b49));
        dot(c, left + 10, 131, 2.1, const Color(0xff5b3e28));
        line(c, left + 16, 129, left + 27, 124 - strum,
            const Color(0xff6b4b32), 2.4);
        line(c, left + 7, 131, left + 26, 124.2 - strum,
            const Color(0xfff4e6c8), .7);
        dot(c, left + 27.5, 123.8 - strum, 1.4, _ink);
        for (var i = 0; i < 3; i++) {
          glyph(c, Icons.music_note_rounded, mid - 21 + i * 12.0, 87 - i * 3,
              12, CampusScenePalette.accent(const Color(0xff85688b)));
        }
      case CampusSceneActivity.hangPhoto:
        box(c, mid - 17, 83, 34, 29, 2, wood);
        box(c, mid - 13, 87, 26, 21, 1, paper);
        line(c, mid - 9, 103, mid - 1, 94, const Color(0xff79a08b), 2);
        line(c, mid - 1, 94, mid + 8, 103, const Color(0xff79a08b), 2);
        dot(c, mid + 5, 92, 2, accent);
      case CampusSceneActivity.portrait:
        // Hold the camera at upper-chest height clear of the photographer's eyes.
        box(c, left + 12, 123, 15, 10, 2, const Color(0xff4c5963));
        dot(c, left + 20, 128, 3.6, const Color(0xffa9d2d0));
        if (t > .46 && t < .55) {
          dot(c, left + 20, 128, 6.2, const Color(0xffffefb1));
        }
      case CampusSceneActivity.booth:
        if (id == 'dateMeet:fair') {
          _drawProjectRecruitmentBooth(c, t);
          break;
        }
        if (setting == CampusSetting.parcelDesk) {
          if (!hasSurface) break;
          // The club carton sits solidly on the foreground packing table as the tape is drawn across its seam.
          box(c, mid - 14, 106, 28, 16, 1.4, wood);
          line(c, mid - 14, 109, mid + 13, 109, _ink, .8);
          box(c, mid - 14, 107, 3 + 24 * t, 3, .5, paper);
          box(c, mid - 9, 113, 7, 5, .5, paper);
          outline(
              c,
              Path()
                ..addOval(
                    Rect.fromCircle(center: Offset(mid + 18, 118), radius: 3)),
              accent,
              1.6);
          break;
        }
        if (!hasSurface) break;
        box(c, mid - 15, 108, 24, 13, 1, paper);
        line(c, mid - 10, 112, mid + 5, 112, const Color(0xff89a494), 1);
        line(c, mid - 10, 116, mid + 2, 116, const Color(0xff89a494), 1);
      case CampusSceneActivity.packBooth:
        if (!hasSurface) break;
        box(c, mid - 34, 111, 24, 5, 2, const Color(0xff79958b));
        line(c, mid - 10, 112, mid - 2, 120 + pulse.abs(), accent, 2);
        box(c, mid + 9, 108, 21, 14, 2, const Color(0xffd49b59));
        line(c, mid + 11, 108, mid + 28, 108, const Color(0xfff0d6a0), 1.5);
      case CampusSceneActivity.career:
        if (!hasSurface) break;
        box(c, mid - 17, 101, 32, 20, 1, paper);
        box(c, mid - 8, 97, 14, 5, 1, const Color(0xff73988a));
        for (var i = 0; i < 3; i++) {
          line(c, mid - 12, 106 + i * 4.0, mid + 9, 106 + i * 4.0,
              const Color(0xff87978a), 1);
        }
      case CampusSceneActivity.gameTable:
        if (!hasSurface) break;
        box(c, mid - 25, 115, 50, 4, 2, const Color(0xff6f967e));
        for (var i = 0; i < 3; i++) {
          box(c, mid - 15 + i * 12.0, 107, 8, 11, 1, paper);
        }
        final phase = sceneAmbientPhase;
        final roll = phase == null ? 0.0 : ((phase - .22) / .36).clamp(0.0, 1.0);
        final hop = math.sin(roll * math.pi).abs();
        final landing = tabletop.contact(
            across: .64 + .19 * Curves.easeOut.transform(roll), depth: .64);
        final dx = landing.dx;
        final dy = landing.dy - 3.5 - 10 * hop;
        c.save();
        c.translate(dx, dy);
        c.rotate(math.pi * 2 * roll);
        box(c, -3.5, -3.5, 7, 7, 1, const Color(0xfffaf3de));
        dot(c, -1.5, -1.5, 1, _ink);
        dot(c, 1.5, 1.5, 1, _ink);
        c.restore();
      case CampusSceneActivity.arcadePlay:
        if (setting == CampusSetting.dormGaming ||
            setting == CampusSetting.groupGaming) {
          if (!hasSurface) break;
          // Two seats share a screen mounted on the foreground table; both controllers rest on the tabletop.
          box(c, mid - 17, 96, 34, 19, 1.5, _ink);
          box(c, mid - 15, 98, 30, 15, .7, const Color(0xffa8cbbd));
          line(c, mid, 115, mid, 120, wood, 2);
          box(c, mid - 6, 119, 12, 2, 1, _ink);
          for (var i = 0; i < 4; i++) {
            box(c, mid - 13 + i * 7, 108 - (i % 2) * 3, 6, 1.6, .4, wood);
          }
          dot(c, mid - 9 + 12 * t, 105 - pulse * 1.8, 1.5, _campusBlue);
          dot(c, mid + 10 - 8 * t, 104 - pulse, 1.5, accent);
          for (final pos in [mid - 20.0, mid + 20.0]) {
            box(c, pos - 4, 119, 8, 4, 1.8, _ink);
            dot(c, pos - 1.5, 120.6, .6, paper);
            dot(c, pos + 1.7, 120.6, .6, accent);
          }
          break;
        }

        box(c, mid - 22, 78, 44, 34, 4, const Color(0xff544968));
        box(c, mid - 18, 81, 36, 24, 2, const Color(0xffb8dfc4));
        line(c, mid - 13, 99, mid - 6, 91, const Color(0xff6976a0), 2);
        line(c, mid - 6, 91, mid + 2, 98, accent, 2);
        dot(c, mid + 10, 88 + pulse, 2, const Color(0xffd66c5f));
        dot(c, left + 11, 119, 2.4, wood);
        line(c, left + 11, 119, left + 11 + pulse, 112, _ink, 2);
        dot(c, right - 11, 119, 2.4, wood);
        line(c, right - 11, 119, right - 11 - pulse, 112, _ink, 2);
      case CampusSceneActivity.cart:
        final pass =
            Curves.easeInOut.transform(((t - .35) / .45).clamp(0.0, 1.0));
        final bagX = right - 8 + (left + 8 - (right - 8)) * pass;
        final bagY = 122 - 3 * math.sin(pass * math.pi);
        box(c, bagX - 4, bagY, 9, 9, 1, const Color(0xffc49861));
        outline(
            c,
            Path()
              ..moveTo(bagX - 2, bagY)
              ..quadraticBezierTo(bagX, bagY - 5, bagX + 2, bagY),
            _ink,
            1);
      case CampusSceneActivity.prep:
      case CampusSceneActivity.dumpling:
      case CampusSceneActivity.zongzi:
        if (!hasSurface) break;
        c.save();
        c.translate(0, 6);
        box(c, mid - 23, 114, 46, 5, 2, const Color(0xffd5b783));
        if (action == CampusSceneActivity.prep) {
          oval(c, mid - 10, 110, 11, 7, const Color(0xff7f9e6c));
          box(c, mid + 2, 106, 15, 8, 2, const Color(0xffd49c55));
          line(c, mid - 3, 102, mid + 5, 110, _ink, 2);
        } else if (action == CampusSceneActivity.dumpling) {
          for (var i = 0; i < 3; i++) {
            fill(
                c,
                Path()
                  ..moveTo(mid - 13 + i * 12.0, 114)
                  ..quadraticBezierTo(
                      mid - 8 + i * 12.0, 102, mid - 3 + i * 12.0, 114)
                  ..close(),
                const Color(0xffffe7bb));
            line(c, mid - 13 + i * 12.0, 114, mid - 3 + i * 12.0, 114, accent,
                1);
          }
        } else {
          fill(
              c,
              Path()
                ..moveTo(mid - 9, 114)
                ..lineTo(mid, 101)
                ..lineTo(mid + 10, 114)
                ..close(),
              const Color(0xff7d9b59));
          line(c, mid, 102, mid, 114, const Color(0xffe2d69a), 1.2);
        }
        c.restore();
      case CampusSceneActivity.pumpkin:
        if (!hasSurface) break;
        // A contrasting cutting board separates the work surface from the rear counter.
        fill(
            c,
            Path()
              ..moveTo(mid - 18, 119)
              ..lineTo(mid + 18, 119)
              ..lineTo(mid + 22, 124)
              ..lineTo(mid - 22, 124)
              ..close(),
            const Color(0xff4c746a));
        box(c, mid - 22, 124, 44, 2, 1, const Color(0xff345748));
        oval(c, mid, 122, 18, 3, const Color(0xff355d53));
        c.save();
        c.translate(0, -3);
        oval(c, mid, 116, 26, 19, const Color(0xffdb8a3f));
        oval(c, mid, 116, 8, 20, const Color(0xffbf7139));
        line(c, mid, 105, mid + 2, 101, const Color(0xff66854f), 2);
        line(c, left + 9, 126, mid - 6, 117 + pulse * 2, wood, 2);
        final lantern =
            t > .55 ? const Color(0xffffdc7a) : const Color(0xff774f3e);
        for (final xx in [mid - 5, mid + 5]) {
          fill(
              c,
              Path()
                ..moveTo(xx - 2, 115)
                ..lineTo(xx, 111)
                ..lineTo(xx + 2, 115)
                ..close(),
              lantern);
        }
        outline(
            c,
            Path()
              ..moveTo(mid - 5, 119)
              ..quadraticBezierTo(mid, 123, mid + 5, 119),
            lantern,
            1.5);

        c.restore();
      case CampusSceneActivity.couplet:
        if (!hasSurface) break;
        box(c, mid - 29, 81, 14, 39, 1, const Color(0xffb95143));
        box(c, mid + 15, 81, 14, 39, 1, const Color(0xffb95143));
        box(c, mid - 16, 80, 32, 13, 1, const Color(0xffc95e48));
        for (var i = 0; i < 4; i++) {
          line(c, mid - 22, 88 + i * 8.0, mid - 19, 88 + i * 8.0,
              const Color(0xffffd98d), 1.5);
        }
        line(c, left + 9, 123, mid - 13, 104, const Color(0xff443e38), 2);
        line(c, mid - 13, 104, mid - 5, 104 + pulse, const Color(0xff443e38),
            1.4);
      case CampusSceneActivity.card:
        if (tabletop == null) break;
        tabletop.place(c, (canvas) {
          _propBox(canvas, -13, -12, 13, 12, 2, const Color(0xff9bb9ae));
          _propBox(canvas, 1, -13, 13, 13, 2, const Color(0xffdca27d));
          dot(canvas, -6, -6, 2, const Color(0xffffe6ad));
          dot(canvas, 7, -7, 2, const Color(0xffffe6ad));
        });
      default:
        break;
    }
  }
}
