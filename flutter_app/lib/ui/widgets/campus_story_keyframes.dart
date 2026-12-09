part of 'campus_event_scene.dart';

extension _StoryKeyframes on _EventPainter {
  double _cue(double p, double from, double to) =>
      Curves.easeInOut.transform(((p - from) / (to - from)).clamp(0.0, 1.0));

  double _resultCue(String choice, {double from = 0, double to = 1}) =>
      storyChoice?.id == choice ? _cue(storyChoice!.phase, from, to) : 0;

  void _handoffCoffee(Canvas c, double p) {
    final step = _cue(p, .05, .48);
    final takesCan = p >= .53;
    final us = Offset(108 + 24 * step, 150);
    final them = Offset(185 - 27 * step, 150);
    void can(Canvas canvas, Offset grip) {
      box(canvas, grip.dx - 3.2, grip.dy - 7, 6.4, 11.4, 1.3,
          const Color(0xffb48261));
      oval(canvas, grip.dx, grip.dy - 6.7, 6.1, 1.7, const Color(0xffe2ded3));
      box(canvas, grip.dx - 2.1, grip.dy - 2, 4.2, 3.8, .6,
          const Color(0xff775b53));
    }
    final walking = step > 0 && step < 1;
    runner(c, them, true, false, walking
        ? campusActorTravelStride(27 * step, .90) : 0, false,
        companion ?? character, scale: .90, blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none, expression: CampusSpriteExpression.smirk,
        frontHand: CampusHandPose.hold,
        heldProp: takesCan ? null : can);
    runner(c, us, false, true, walking
        ? campusActorTravelStride(24 * step, .92) : 0, false, character,
        scale: .92, blocking: CampusActorBlocking.fixedMark, bagOverride: _SpriteBag.none,
        expression: takesCan ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold,
        heldProp: takesCan ? can : null);
  }

  void _heldStoryPhone(Canvas c, Offset at, {double angle = 0}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    box(c, -3.3, -5.9, 6.6, 11, 1.2, const Color(0xff464653));
    box(c, -2.5, -4.5, 5, 7.5, .65, const Color(0xffb5c4c9));
    line(c, -1.5, -1.2, 1.4, -1.2, const Color(0xff798b91), .55);
    c.restore();
  }

  void _quietMeeting(Canvas c, double p) {
    final speak = _resultCue('if_stage3_enter:wrath', to: .64);
    final nod =
        math.sin(math.pi * _resultCue('if_stage3_enter:wrath', from: .33));
    for (final (i, x) in [58.0, 241.0].indexed) {
      _drawCrowdMember(c, Offset(x, 130), i,
          right: i == 0, scale: .64, seated: true, gesture: 2.1 * speak);
      _heldStoryPhone(c, Offset(x + (i == 0 ? 7 : -7), 113),
          angle: i == 0 ? .29 : -.29);
    }
    _storyWorktop(c, 73, 133, 157, const Color(0xffae957f));
    const player = Offset(105, 152), teammate = Offset(199, 151);
    runner(c, teammate, true, false, 0, false, companion ?? character,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        scale: .89,
        expression: CampusSpriteExpression.calm,
        headTilt: .20 * (1 - speak) + .17 * nod,
        frontHand: CampusHandPose.chest);
    runner(c, player, false, true, 0, false, character,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        scale: .91,
        expression: speak > .40
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm,
        headTilt: .22 * (1 - speak),
        frontHand: CampusHandPose.hold,
        handMotion: speak,
        heldProp: speak < .92
            ? (canvas, grip) => _heldStoryPhone(
                canvas, grip, angle: .17 + speak * 1.15,
              )
            : null);
    if (speak >= .92) {
      box(c, 128, 130, 12, 4, 1, const Color(0xff4e4b56));
    }
    _heldStoryPhone(c, const Offset(185, 129), angle: -.25);
  }

  void _arriveBesideClassmate(Canvas c, double p) {
    final walk = _cue(p, .08, .72);
    final distance = 81 * walk;
    final stride =
        walk > 0 && walk < 1 ? campusActorTravelStride(distance, .90) : 0.0;
    runner(c, const Offset(170, 148), true, false, 0, false,
        companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .91,
        expression: CampusSpriteExpression.sad,
        headTilt: .15,
        frontHand: CampusHandPose.desk);
    runner(c, Offset(59 + distance, 151), false, true, stride, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .90,
        expression: CampusSpriteExpression.calm,
        frontHand: walk >= .94 ? CampusHandPose.desk : null);
  }

  void _edgeOfCanteen(Canvas c, double p) {
    final join = _resultCue('if_stage3_enter:envy');
    final leave = _resultCue('if_stage3_decline:envy');
    final wave = math.sin(2 * math.pi * p) * 3;
    // A lit window frames the classmate at the far end of the crowd.
    box(c, 214, 49, 69, 53, 1.5, const Color(0xff7e777a));
    _ifGradient(c, const Rect.fromLTWH(218, 53, 61, 45), const [
      Color(0xff9f91a4),
      Color(0xffddad85),
    ]);
    line(c, 251, 53, 251, 99, const Color(0xff777278), 1.3);
    line(c, 218, 75, 279, 75, const Color(0xff777278), .8);
    box(c, 15, 90, 39, 23, 2, const Color(0xff849098));
    box(c, 18, 93, 24, 15, 1, const Color(0xff556170));
    line(c, 46, 97, 50, 97, const Color(0xffb7ad96), 1.3);
    for (final (i, x) in [126.0, 156.0, 188.0].indexed) {
      _drawCrowdMember(c, Offset(x, 135 - (i % 2) * 8), 4 + i,
          right: i.isEven, scale: .64, cheerful: true, gesture: 3 + wave);
    }
    runner(c, const Offset(239, 139), true, false, 0, false,
        companion ?? character,
        scale: .86,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.smile,
        frontHand: CampusHandPose.raise);
    final distance = 126 * join - 100 * leave;
    final moving = join > 0 && join < 1 || leave > 0 && leave < 1;
    final player = Offset(80 + distance, 153 - 5 * join);
    final right = leave <= 0;
    runner(
        c,
        player,
        false,
        right,
        moving ? campusActorTravelStride(distance.abs(), .88) : 0,
        false,
        character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        expression: join > 0
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold,
        heldProp: (canvas, grip) {
          oval(canvas, grip.dx, grip.dy + 2.5, 25, 6, const Color(0xff635b65));
          box(canvas, grip.dx - 9, grip.dy - 4, 18, 6.6, 1.2, const Color(0xffcfb692));
          line(canvas, grip.dx - 8, grip.dy - 3.2, grip.dx + 7, grip.dy - 3.2,
              const Color(0xffeed9af), .8);
        });
  }

  void _computerWindow(Canvas c, Rect at, Color title, String label) {
    box(c, at.left, at.top, at.width, at.height, 1.1, const Color(0xffdee0d4));
    box(c, at.left, at.top, at.width, 7.6, 1.1, title);
    _featuredLabel(c, label, Offset(at.center.dx, at.top + 3.9), 5.5,
        const Color(0xfff4efdf));
  }

  void _archiveScreen(Canvas c, double p, {required bool withNotes}) {
    _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
        const Color(0xff729591), chinese ? '学长的旧档案' : 'Senior’s archive');
    box(c, 129, 87, 20, 28, 0, const Color(0xffb8c5bf));
    final selected = withNotes ? (p * 3).floor().clamp(0, 2) : 0;
    for (var i = 0; i < 3; i++) {
      final y = 90.0 + i * 8;
      if (i == selected) {
        box(c, 130, y - 1, 17, 7, .6, const Color(0xffe2d0a5));
      }
      box(c, 132, y + .8, 4, 3, .4, const Color(0xffc1926f));
      _featuredLabel(
          c, '0${i + 1}', Offset(142, y + 2.3), 4.4, const Color(0xff606c6a));
      line(c, 152, y + 2, 174 + (i % 2) * 18, y + 2, const Color(0xff829497),
          .85);
      if (withNotes) {
        line(c, 177 - i * 3.0, y + 4, 194, y + 4, const Color(0xffbd8072), .65);
      }
    }
    if (withNotes) {
      box(c, 190, 90.0 + 8 * selected, 10, 6, .6, const Color(0xffeddaac));
    }
  }

  void _enrollmentScreen(Canvas c, double selection) {
    _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
        const Color(0xff7c8eb0), chinese ? '下个 Session 选课' : 'Next session');
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 5; col++) {
        box(c, 132 + 13.2 * col, 89 + 7.8 * row, 12.1, 6.7, .5,
            const Color(0xffc7ced0));
        box(c, 132.6 + 13.2 * col, 89.6 + 7.8 * row, 10.9, 5.5, .3,
            const Color(0xffefefe4));
      }
    }
    if (selection != 0) {
      final personal = selection < 0;
      box(
          c,
          personal ? 159 : 146,
          personal ? 104.6 : 96.8,
          11.7,
          6.5,
          .5,
          (personal ? const Color(0xff9ba8c1) : const Color(0xff90ad99))
              .withValues(alpha: selection.abs().clamp(0.0, 1.0)));
    }
  }

  void _tryoutAlerts(Canvas c, double p) {
    const alerts = [
      (81.0, Color(0xff8f779b), ('Trial invite', '战队试训')),
      (97.0, Color(0xff698d91), ('Enrollment', '下学期选课')),
    ];
    for (final (y, color, text) in alerts) {
      box(c, 130, y, 70, 13.8, 1.3, const Color(0xffdbe1dc));
      box(c, 132, y + 2.2, 13, 9.4, 1, color);
      _featuredLabel(c, chinese ? text.$2 : text.$1, Offset(169, y + 4.3), 5.8,
          const Color(0xff454b58));
      line(c, 149, y + 10, 185, y + 10, const Color(0xff8d9a9a), .75);
      dot(c, 195, y + 4, 1.15, color.withValues(alpha: .68 + .31 * p));
    }
  }

  void _oldUsb(Canvas c, Offset at) {
    box(c, at.dx - 4, at.dy - 2.6, 10.2, 5.2, .7, const Color(0xff56737b));
    box(c, at.dx + 5, at.dy - 1.8, 4.4, 3.5, .45, const Color(0xffb8c3b8));
    dot(c, at.dx - 2.2, at.dy - .1, .65, const Color(0xffd2c49e));
  }

  void _storyComputer(Canvas c, double p) {
    final trial = id == 'if_esports_stage3';
    final advent = id == 'if_advent_stage3';
    final inserting = id == 'if_gluttony_stage1';
    final notes = id == 'if_gluttony_stage2';
    final archive = id.startsWith('if_gluttony_');
    final connected = inserting ? _cue(_highlightProgress(.81), .17, .66) : 1.0;
    final pull = _resultCue('if_stage3_decline:gluttony', from: .06, to: .77);
    final takeSeat = _resultCue('if_stage3_enter:advent');
    final close = _resultCue('if_stage3_decline:advent', from: .12);
    final tryout = _resultCue('if_stage3_enter:esports');
    final player = Offset(104 + 7 * takeSeat + 14 * tryout, 151);
    final driveAt = Offset(
        117 + 21 * connected - 26 * pull, 130 - 2 * connected + 18 * pull);
    final cardAt = Offset(119 + 36 * tryout, 113 + 17 * tryout);
    final rub = notes ? math.sin(p * 2 * math.pi).clamp(0.0, 1.0) : 0.0;

    _storyWorktop(c, 105, 131, 127, const Color(0xff9a8278));
    if (pull > 0) {
      box(c, 109, 139, 38, 14, 1, const Color(0xff6b5960));
      box(c, 111, 145, 34, 7.3, .8, const Color(0xffa68675));
    }
    const frame = Color(0xff4b5369);
    if (advent) {
      oval(c, 140, 108, 153, 89,
          const Color(0xff93a8d6).withValues(alpha: .15 * (1 - close)));
    }
    final top = 72.0 + 52 * close;
    box(c, 122, top, 87, 54 * (1 - close) + 3, 2.2, frame);
    if (close < .97) {
      c.save();
      c.clipRect(Rect.fromLTRB(126, top + 3, 205, 123));
      box(c, 125, 76, 81, 44, 1, const Color(0xffaabfc3));
      if (trial) {
        _tryoutAlerts(c, p);
      } else if (advent) {
        box(c, 128, 80, 74, 30, 1.2, const Color(0xffe8edeb));
        if (takeSeat > .32) {
          line(c, 133, 91, 138 + 39 * takeSeat, 91, const Color(0xff607986),
              .85);
        }
        if (sceneAmbientPhase == null ||
            (timelineMilliseconds / 420).floor().isEven) {
          final x = takeSeat > .32 ? 139 + 39 * takeSeat : 133.0;
          line(c, x, 87, x, 94, const Color(0xff526a82), 1.2);
        }
      } else if (id == 'if_gluttony_stage3') {
        _enrollmentScreen(c, _resultCue('if_stage3_enter:gluttony') - pull);
      } else if (archive && connected >= .72) {
        _archiveScreen(c, p, withNotes: notes);
      } else if (!archive) {
        _ordinaryStoryScreen(c, p);
      }
      c.restore();
    }
    if (archive) _oldUsb(c, driveAt);
    if (trial) {
      final lean = _cue(_highlightProgress(.73), .05, .63);
      final mate = Offset(239 - 19 * lean, 149);
      runner(c, mate, true, false, 0, false, companion ?? character,
          blocking: CampusActorBlocking.fixedMark,
          scale: .90,
          bagOverride: _SpriteBag.none,
          expression: CampusSpriteExpression.surprise,
          headTilt: .18 + .12 * lean,
          frontHand: CampusHandPose.desk);
    }
    runner(c, player, false, true, 0, false, character,
        scale: .92,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        expression:
            notes ? CampusSpriteExpression.tired : CampusSpriteExpression.calm,
        headTilt: .12 + .13 * rub,
        frontHand: CampusHandPose.hold);
    if (trial && storyChoice?.id == 'if_stage3_enter:esports') {
      box(c, cardAt.dx - 7, cardAt.dy - 4, 14.8, 8.2, 1,
          const Color(0xffead8b8));
      box(c, cardAt.dx - 5.8, cardAt.dy - 2.8, 3, 5.3, .5,
          const Color(0xffa58686));
      line(c, cardAt.dx, cardAt.dy + 1.6, cardAt.dx + 5.5, cardAt.dy + 1.6,
          const Color(0xff9d9d89), .55);
    }
    box(c, 138, 126, 66, 5.1, 1, frame);
    for (var i = 0; i < 12; i++) {
      line(c, 141.0 + 5 * i, 128, 142.6 + 5 * i, 128, const Color(0xff9298a6),
          .6);
    }
  }

  void _ordinaryStoryScreen(Canvas c, double p) {
    switch (id) {
      case 'wifi_ddl':
        _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
            const Color(0xff847b8c), chinese ? '上传中断' : 'Upload interrupted');
        box(c, 132, 92, 56, 4.6, .6, const Color(0xffaaa5a9));
        box(c, 132, 92, 55.4, 4.6, .6, const Color(0xffb0827f));
        _featuredLabel(
            c, '99%', const Offset(193, 94), 5.9, const Color(0xff685566));
        final dino = Path()
          ..moveTo(161, 104)
          ..lineTo(164, 108)
          ..lineTo(166, 108)
          ..lineTo(166, 102)
          ..lineTo(173, 102)
          ..lineTo(173, 106)
          ..lineTo(171, 106)
          ..lineTo(171, 110)
          ..lineTo(168, 110)
          ..lineTo(168, 113)
          ..lineTo(166, 113)
          ..lineTo(166, 111)
          ..lineTo(163, 111)
          ..close();
        fill(c, dino, const Color(0xff717788));
        dot(c, 171, 103.4, .45, const Color(0xffeee9d8));
      case 'lab_gpu_queue':
        _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
            const Color(0xff627488), chinese ? '实验室共享队列' : 'Lab GPU queue');
        for (var i = 0; i < 5; i++) {
          final y = 89.0 + i * 4.8;
          line(c, 132, y, 144 + 2.6 * (i % 3), y, const Color(0xff748b91), .95);
          box(c, 157, y - 1.35, 38, 2.8, .5,
              i == 4 ? const Color(0xffb48a7b) : const Color(0xffa5b0ae));
        }
        _featuredLabel(c, chinese ? '等待中' : 'Pending', const Offset(177, 111),
            4.7, const Color(0xff664c55));
      case 'local_model_todo':
        _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
            const Color(0xff788889), chinese ? '待办列表' : 'To-do list');
        box(c, 131, 89, 69, 9, 1, const Color(0xffe4cd9b));
        _featuredLabel(c, chinese ? '自动同步 · 草稿' : 'Auto-synced draft',
            const Offset(157, 93), 4.8, const Color(0xff6a5964));
        dot(c, 194, 93, 2, const Color(0xffa97c7a));
        for (var i = 0; i < 2; i++) {
          final y = 102.0 + i * 6;
          box(c, 133, y - 1.1, 2.6, 2.6, .35, const Color(0xff8b9b94));
          line(c, 140, y, 178, y, const Color(0xff92a29a), .75);
        }
    }
    if (p > .57) dot(c, 199, 81, .85, const Color(0xffe6cc9e));
  }

  void _foldClothesAfterDark(Canvas c, double p) {
    final lit = _cue(p, .11, .27);
    final fold = _cue(p, .38, .88);
    box(c, 0, 34, 300, 128, 0,
        const Color(0xff293544).withValues(alpha: .34 - .17 * lit));
    const glow = Offset(108, 119);
    c.drawCircle(
        glow,
        49,
        Paint()
          ..shader = ui.Gradient.radial(glow, 49, [
            const Color(0xffffd393).withValues(alpha: lit * .48),
            const Color(0x00ffd393),
          ]));
    _storyWorktop(c, 100, 132, 94, const Color(0xff8e726a));
    line(c, 109, 132, 109, 105, const Color(0xff5e655f), 1.8);
    box(c, 102, 100, 16, 6.7, 2,
        Color.lerp(const Color(0xff798384), const Color(0xffe4bf88), lit)!);
    const player = Offset(83, 149);
    const roommate = Offset(220, 147);
    Offset? clothGrip;
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .9,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.tired,
        frontHand: CampusHandPose.desk);
    runner(c, roommate, true, false, 0, false, companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .87,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold,
        handMotion: fold,
        rearHand: CampusHandPose.hold,
        rearHandMotion: fold,
        onWorldGrip: (grip) => clothGrip = grip);
    if (clothGrip case final grip?) {
      final w = 15 - 7 * fold;
      final cloth = grip.translate(-w * .56, -3);
      fill(
          c,
          _storyPolygon([
            cloth + Offset(-w - 2, -5),
            cloth + const Offset(-5, -9),
            cloth + const Offset(6, -9),
            cloth + Offset(w + 2, -5),
            cloth + Offset(w, 1),
            cloth + Offset(w - 3, fold * -1 + 7),
            cloth + Offset(-w + 3, fold * -1 + 7),
            cloth + Offset(-w, 1),
          ]),
          const Color(0xff9db4a9));
      line(c, cloth.dx - w + 5, cloth.dy + 2, cloth.dx + w - 4, cloth.dy + 2,
          const Color(0xffc8d3c1), .7);
    }
  }

  void _carryClubBox(Canvas c, double p) {
    final move = _cue(p, .11, .94);
    final dx = 80 * move;
    final gait = move > 0 && move < 1 ? campusActorTravelStride(dx, .86) : 0.0;
    final lift = math.sin(p * 12.5) * .9;
    final boxCenter = Offset(106 + dx, 127 + lift);
    final lead = boxCenter + const Offset(28, 22);
    final follow = boxCenter + const Offset(-28, 23);
    Offset? rearGrip;
    late Offset frontGrip;
    runner(c, lead, true, true, gait, false, companion ?? character,
        scale: .86,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        rearHand: CampusHandPose.hold,
        onRearWorldGrip: (grip) => rearGrip = grip);
    runner(c, follow, false, true, gait, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        bagOverride: _SpriteBag.none,
        frontHand: CampusHandPose.hold,
        onWorldGrip: (grip) => frontGrip = grip);
    final rightGrip = rearGrip ?? frontGrip.translate(22, 0);
    final center = Offset.lerp(frontGrip, rightGrip, .5)!;
    final width = (rightGrip.dx - frontGrip.dx).abs() + 3;
    _cardboardParcel(c, center.dx - width / 2, center.dy - 8, width, 17);
  }

  void _swapShowOrder(Canvas c, double p) {
    final swap = _cue(p, .26, .76);
    const player = Offset(100, 150), stageMate = Offset(203, 150);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .9,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
    runner(c, stageMate, true, false, 0, false, companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        scale: .91,
        bagOverride: _SpriteBag.none,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
    box(c, 133, 92, 45, 43, 2, const Color(0xff7d6869));
    box(c, 136, 96, 39, 36, 1, const Color(0xffe9d8bc));
    _featuredLabel(c, chinese ? '节目单' : 'Run of show', const Offset(155, 100),
        5.6, const Color(0xff775d5b));
    for (final (i, color)
        in const [Color(0xffb48583), Color(0xff859a99)].indexed) {
      final y = 105.0 + (i == 0 ? 9 * swap : 9 * (1 - swap));
      final x = 140.0 + (i == 0 ? -4 : 4) * math.sin(math.pi * swap);
      box(c, x, y, 28, 6, .7, color);
      _featuredLabel(c, i == 0 ? '01' : '02', Offset(x + 6, y + 3.2), 4.7,
          const Color(0xfff6ecce));
      line(c, x + 12, y + 3, x + 24, y + 3, const Color(0xffede2c8), .72);
    }
    line(c, 140, 126, 170, 126, const Color(0xffa59487), .75);
  }

  void _returnThroughCampusGate(Canvas c, double p) {
    final before = _cue(p, .04, .32);
    final after = _cue(p, .62, .98);
    final tap = _cue(p, .30, .43) * (1 - _cue(p, .52, .64));
    final distance = 58 * before + 104 * after;
    final walking = before > 0 && before < 1 || after > 0 && after < 1;
    final player = Offset(68 + distance, 151);
    box(c, 148, 121, 7, 26, 1, const Color(0xff566274));
    box(c, 145, 118, 13, 10, 1.3, const Color(0xff465466));
    dot(c, 151, 122, 1.4,
        tap > .86 ? const Color(0xffb1d891) : const Color(0xffa8846d));
    runner(c, player, false, true,
        walking ? campusActorTravelStride(distance, .88) : 0, false, character,
        scale: .88,
        blocking: CampusActorBlocking.fixedMark,
        headTilt: .17 * tap,
        frontHand: CampusHandPose.hold,
        handMotion: tap,
        heldProp: tap > .12
            ? (canvas, grip) => box(canvas, grip.dx - 1, grip.dy - 1.7,
                5, 3.3, .6, const Color(0xffd7cead))
            : null);
  }

  void _compareCourseSheets(Canvas c, double p) {
    const player = Offset(95, 148), senior = Offset(201, 147);
    final point = math.sin(p * math.pi);
    _storyWorktop(c, 102, 129, 96, const Color(0xffaa8268));
    for (final (i, x) in [126.0, 158.0].indexed) {
      box(c, x - 7, 114 + i * 3, 23, 15, .65, const Color(0xffede0c6));
      for (var row = 0; row < 3; row++) {
        line(c, x - 3, 119 + i * 3 + 2.7 * row, x + 11, 119 + i * 3 + 2.7 * row,
            row == i ? const Color(0xffc1847a) : const Color(0xff999c88), .67);
      }
    }
    runner(c, player, false, true, 0, false, character,
        scale: .87,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        frontHand: CampusHandPose.hold, handMotion: point.clamp(0.0, 1.0));
    runner(c, senior, true, false, 0, false, companion ?? character,
        scale: .90,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
  }

  void _majorRoundtableBoard(Canvas c, double p) {
    const ink = Color(0xff5b646d);
    _propBox(c, 109, 52, 83, 55, 1.7, ink);
    box(c, 112, 55, 77, 49, 1.1, const Color(0xffe5dcc4));
    line(c, 115, 104, 112, 129, ink, 1.5);
    line(c, 185, 104, 189, 129, ink, 1.5);
    _featuredLabel(c, chinese ? '跨专业沙龙' : 'Major roundtable',
        const Offset(150, 62), 6, ink);
    for (final (i, color) in const [
      Color(0xff8fa6ab),
      Color(0xffbc857d),
      Color(0xffbba46f),
    ].indexed) {
      final x = 119.0 + i * 21;
      box(c, x, 72, 18, 14, .9, color);
      line(c, x + 3, 77, x + 14, 77, const Color(0xffefe3d1), .8);
      line(c, x + 9, 87, 150, 95, ink, .65);
    }
    box(c, 144, 93, 12, 6, .7, const Color(0xff8fa796));
    _drawCrowdMember(c, const Offset(116, 140), 9,
        right: true, scale: .65, seated: true);
    _drawCrowdMember(c, const Offset(181, 140), 10,
        right: false, scale: .65, seated: true);
    oval(c, 150, 134, 122, 20, const Color(0xff9a796c));
    _occupyProp(c, const Rect.fromLTWH(89, 122.5, 122, 15));
    oval(c, 150, 130, 122, 15, const Color(0xffc2a58c));
    for (final x in [127.0, 149.0, 171.0]) {
      box(c, x - 7, 127, 14, 5.7, .6, const Color(0xffe8dac3));
    }
    final point = math.sin(p * math.pi);
    runner(c, const Offset(90, 151), false, true, 0, false, character,
        scale: .92,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        frontHand: CampusHandPose.hold, handMotion: point.clamp(0.0, 1.0));
    runner(c, const Offset(211, 150), true, false, 0, false,
        companion ?? character,
        scale: .9,
        blocking: CampusActorBlocking.fixedMark,
        seated: true,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.chest);
  }

  void _monitorAtCampusGate(Canvas c, double p) {
    const wood = Color(0xffa98d70);
    const ink = Color(0xff53646a);
    const surfaceY = 130.0;
    final check = .5 - .5 * math.cos(p * math.pi * 2);
    // The monitor rests on its shipping carton outside the gate.
    box(c, 129, surfaceY, 41, 20, 1.8, wood);
    line(c, 148, surfaceY + 1, 148, surfaceY + 19, const Color(0xffddc7a4), 1.4);
    box(c, 126, 102, 48, 22, 1.5, ink);
    box(c, 129, 104, 42, 17, 1,
        Color.lerp(const Color(0xff758386), const Color(0xffd9ebdf), check)!);
    line(c, 150, 124, 150, 128, ink, 2);
    box(c, 141, 127, 18, 3, .6, ink);
    dot(c, 171, 122, .8, const Color(0xffa2c880));
    const player = Offset(109, 151), seller = Offset(198, 151);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        expression: check < .5 ? CampusSpriteExpression.calm : CampusSpriteExpression.smile,
        frontHand: CampusHandPose.desk);
    runner(c, seller, true, false, 0, false, companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
  }

  void _policyWhiteboard(Canvas c, double p, {bool deliberation = false}) {
    final beat = .5 - .5 * math.cos(p * math.pi * 2);
    const ink = Color(0xff4b7f77);
    const alert = Color(0xffb47667);
    _drawRollingWhiteboardScene(c, p);
    box(c, 98, 74, 105, 58, 0, const Color(0xfffbfdf7));
    for (final (x, y, w) in [(104.0, 81.0, 23.0), (146.0, 81.0, 39.0),
        (113.0, 111.0, 22.0), (158.0, 111.0, 31.0)]) {
      box(c, x, y, w, 8, 1.6, const Color(0xffd7e8df));
      line(c, x + 3, y + 4, x + w - 4, y + 4, ink, .75);
    }
    if (deliberation) {
      for (final x in [119.0, 151.0, 183.0]) {
        line(c, x, 95, x, 108, ink, .75);
        line(c, x - 8, 102, x + 8, 102 - 5 * beat, alert, 1.2);
      }
    } else {
      line(c, 127, 85, 145, 85, ink, 1);
      line(c, 165, 90, 175, 110, alert, 1.35 + beat * .8);
      line(c, 135, 115, 158, 115, ink, 1);
      dot(c, 170, 99, 2 + beat, alert);
    }
    const player = Offset(80, 151), peer = Offset(222, 151);
    runner(c, player, false, true, 0, false, character,
        blocking: CampusActorBlocking.fixedMark,
        expression: CampusSpriteExpression.talk,
        frontHand: CampusHandPose.hold);
    runner(c, peer, true, false, 0, false, companion ?? character,
        blocking: CampusActorBlocking.fixedMark,
        expression: beat > .6 ? CampusSpriteExpression.smile : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold);
  }

  void _communityInterview(Canvas c, double p, {required bool historicalPhoto}) {
    final glance = .5 - .5 * math.cos(p * math.pi * 2);
    final student = historicalPhoto ? const Offset(104, 147) : const Offset(83, 144);
    final companionAt = historicalPhoto ? const Offset(200, 146) : const Offset(210, 144);
    if (!historicalPhoto) {
      // All three feet are on the paving. The middle actor is the resident;
      // the plot's senior stays the resolved companion at the right.
      final reply = .5 - .5 * math.cos((p + .2) * math.pi * 2);
      runner(c, const Offset(150, 142), false, false, 0, false, character,
          actorStyle: campusPersonStyle(null, 'npc:community-host'),
          scale: .83, blocking: CampusActorBlocking.fixedMark,
          headTilt: -.04 + .09 * reply,
          expression: reply > .41
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.smile,
          frontHand: CampusHandPose.desk);
    }
    runner(c, student, false, true, 0, false, character,
        scale: .90, blocking: CampusActorBlocking.fixedMark,
        headTilt: .07 + .07 * glance,
        expression: glance > .58
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.hold,
        heldProp: (canvas, grip) =>
            _drawInterviewPaper(canvas, grip, glance, photo: historicalPhoto));
    final nod = .5 - .5 * math.cos((p + .38) * math.pi * 2);
    runner(c, companionAt, true, false, 0, false, companion ?? character,
        scale: .88, blocking: CampusActorBlocking.fixedMark,
        headTilt: -.05 + .09 * nod,
        expression: nod > .54
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm,
        frontHand: CampusHandPose.desk);
  }

  void _drawInterviewPaper(Canvas c, Offset grip, double phase,
      {required bool photo}) {
    c.save();
    c.translate(grip.dx - .8, grip.dy - 3.8);
    c.rotate(-.08 + .14 * phase);
    const paper = Color(0xfffaf0d7);
    box(c, -1, -6, 17, 11, 1, const Color(0xff8c7d64));
    box(c, -.6, -5.6, 16.2, 10.2, .8, paper);
    if (photo) {
      box(c, 1, -4, 13, 6.8, .4, const Color(0xffb9a994));
      outline(c, Path()
          ..moveTo(2, 1.6)..lineTo(7, -2.3)..lineTo(12, 1.2),
          const Color(0xff7d796a), .75);
    } else {
      const fold = Color(0xffd3c4a6);
      line(c, 5, -5, 5, 3.7, fold, .6);
      line(c, 10.5, -5, 10.5, 3.7, fold, .6);
      box(c, .8, -3.8, 3.2, 2.5, .55, const Color(0xffbdc99b));
      outline(c, Path()
          ..moveTo(2, 1.8)..lineTo(5, -.1)..lineTo(8, 1.1)
          ..lineTo(11.1, -2.3)..lineTo(13.6, -.7),
          const Color(0xff758e7d), .8);
      dot(c, 13.6, -.7, .87 + .2 * phase, const Color(0xffb86e60));
    }
    c.restore();
  }

  void _photographBayCat(Canvas c, double p) {
    final shot = storyChoice?.id == 'photo_cat:baySunset';
    final shutter =
        shot && storyChoice!.phase >= .52 && storyChoice!.phase < .84;
    final tilt = _resultCue('photo_cat:baySunset', from: .30, to: .56);
    final catAt = Offset(_castHash(id).isEven ? 34 : 266, 151);
    final facesRight = catAt.dx > 150;
    final actor = Offset(catAt.dx + (facesRight ? -78 : 78), 151);
    _drawAmbientCat(c, headTilt: .30 * tilt);
    runner(c, actor, false, facesRight, 0, false, character,
        scale: .9,
        blocking: CampusActorBlocking.fixedMark,
        cameraLift: shot
            ? .4 + .6 * _resultCue('photo_cat:baySunset', to: .52)
            : .18 + .1 * math.sin(p * 2 * math.pi),
        cameraShutter: shutter);
  }
}
