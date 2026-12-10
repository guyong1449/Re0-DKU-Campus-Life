part of 'campus_event_scene.dart';

enum _MilestoneBeat {
  roommateSoda,
  compareDrafts,
  sharedOutline,
  quizEachOther,
  findClassroom,
  applicationDraft,
  noisyBenchmark,
  correctLegend,
  meetingNotebooks,
  lakeWalk,
  outdoorMovie,
  cafeTiramisu,
  cafePlaylist,
  warmFood,
  shareUmbrella,
}

extension _MilestoneMotion on _EventPainter {
  void _drawMilestoneMotion(Canvas c, _MilestoneBeat beat) {
    final p = sceneAmbientPhase ?? _highlightProgress(.56);
    switch (beat) {
      case _MilestoneBeat.roommateSoda:
        _milestoneDormSoda(c, p);
      case _MilestoneBeat.compareDrafts:
      case _MilestoneBeat.sharedOutline:
      case _MilestoneBeat.quizEachOther:
      case _MilestoneBeat.meetingNotebooks:
        _milestoneStudyWork(c, p, beat);
      case _MilestoneBeat.findClassroom:
        _milestoneFindClassroom(c, p);
      case _MilestoneBeat.applicationDraft:
        _milestoneDraftExchange(c, p);
      case _MilestoneBeat.noisyBenchmark:
        _milestoneBenchmark(c, p);
      case _MilestoneBeat.correctLegend:
        _milestonePosterLegend(c, p);
      case _MilestoneBeat.lakeWalk:
        _walkBeside(c, p);
      case _MilestoneBeat.shareUmbrella:
        _milestoneRainWalk(c);
      case _MilestoneBeat.cafePlaylist:
        _milestonePlaylistMeal(c, p, food: false);
      case _MilestoneBeat.warmFood:
        _milestonePlaylistMeal(c, p, food: true);
      case _MilestoneBeat.outdoorMovie:
        _milestoneOutdoorMovie(c, p);
      case _MilestoneBeat.cafeTiramisu:
        _milestoneCafeTiramisu(c, p);
    }
  }

  void _milestonePairActor(Canvas c, Offset feet, double p, bool mate,
      {bool seated = true,
      CampusHandPose? hand,
      bool smile = false,
      CampusSpriteExpression? face,
      bool? right,
      double stride = 0,
      void Function(Canvas, Offset)? prop}) {
    final talking = (p + (mate ? .5 : 0)) % 1;
    runner(c, feet, mate, right ?? !mate, stride, false, character,
        seated: seated,
        scale: mate ? .81 : .84,
        blocking: CampusActorBlocking.fixedMark,
        authoredExpression: progress < _resultStart,
        expression: face ?? (talking > .25 && talking < .42
            ? CampusSpriteExpression.talk
            : smile
                ? CampusSpriteExpression.smile
                : CampusSpriteExpression.calm),
        frontHand: hand,
        handMotion: .5 + .5 * math.sin(talking * math.pi * 2),
        heldProp: prop,
        headTilt: .07 * math.sin(talking * math.pi * 2));
  }

  void _milestonePaper(Canvas c, Offset at, {double width = 14}) {
    _propBox(
        c, at.dx - width / 2, at.dy - 4, width, 5, .5, const Color(0xfff1e7d3));
    for (var i = 0; i < 3; i++) {
      line(
          c,
          at.dx - width * .36,
          at.dy - 3 + i,
          at.dx + width * (.35 - .07 * i),
          at.dy - 3 + i,
          const Color(0xff7f9aa4),
          .5);
    }
  }

  void _milestoneDormSoda(Canvas c, double p) {
    final setDown = p >= .46;
    void can(Canvas c, Offset a) {
      box(c, a.dx - 2.7, a.dy - 7, 5.4, 8, 1, const Color(0xffba7167));
      oval(c, a.dx, a.dy - 6.8, 5, 1.6, const Color(0xffe6d7cf));
      line(c, a.dx - 1.8, a.dy - 2.5, a.dx + 1.8, a.dy - 2.5,
          const Color(0xfff1d8ba), .95);
    }

    _milestonePairActor(c, const Offset(72, 130), p, false, smile: setDown);
    _milestonePairActor(c, Offset(146 - 16 * _cue(p, .06, .45), 132), p, true,
        seated: false,
        hand: setDown ? null : CampusHandPose.hold,
        prop: setDown ? null : can,
        smile: true);
    if (setDown) can(c, const Offset(103, 106));
  }

  void _milestoneStudyWork(Canvas c, double p, _MilestoneBeat beat) {
    final classroom = beat == _MilestoneBeat.quizEachOther ||
        beat == _MilestoneBeat.meetingNotebooks;
    final y = classroom ? 91.0 : 94.0;
    final a = classroom ? 105.0 : 61.0;
    final b = classroom ? 182.0 : 126.0;
    final active = p > .30;
    final quiz = beat == _MilestoneBeat.quizEachOther;
    _milestonePairActor(c, Offset(a, 122), p, false,
        hand: quiz && active ? CampusHandPose.raise : CampusHandPose.desk);
    _milestonePairActor(c, Offset(b, 121), p, true,
        hand: quiz && !active ? CampusHandPose.raise : CampusHandPose.desk,
        smile: active);
    if (beat == _MilestoneBeat.sharedOutline) {
      _ifDeskDisplay(c, Offset(91, y), rows: active ? 5 : 4);
    } else if (quiz && active) {
      _propBox(c, 133, y - 4, 19, 5, .8, const Color(0xff91a9bc));
    } else {
      _milestonePaper(c, Offset((a + b) / 2 - 11, y));
      _milestonePaper(c, Offset((a + b) / 2 + 11, y));
    }
  }

  void _milestoneFindClassroom(Canvas c, double p) {
    _milestonePairActor(c, const Offset(118, 150), p, false,
        seated: false, right: true);
    _milestonePairActor(c, const Offset(178, 148), p, true,
        seated: false,
        right: true,
        stride: 0,
        hand: CampusHandPose.raise,
        smile: true);
  }

  void _milestoneDraftExchange(Canvas c, double p) {
    final compare = p > .43;
    void sheet(Canvas c, Offset at) => _milestonePaper(c, at, width: 10);
    _milestonePairActor(c, const Offset(119, 151), p, false,
        seated: false,
        smile: compare,
        hand: compare ? CampusHandPose.hold : null,
        prop: compare ? sheet : null);
    _milestonePairActor(c, const Offset(180, 150), p, true,
        seated: false, hand: CampusHandPose.hold, prop: sheet, smile: compare);
  }

  void _milestoneBenchmark(Canvas c, double p) {
    final compare = p >= .39;
    final graph = (p * 7).floor();
    _ifDeskDisplay(c, const Offset(183, 94), rows: 0);
    for (var i = 1; i <= graph; i++) {
      final x = 173.0 + i * 2.8;
      final previous = 78.0 - i * .85;
      final current = previous - (i.isEven ? 2 : .1);
      line(c, x - 2.8, previous, x, current, const Color(0xff5c92a8), .7);
    }
    _milestonePairActor(c, const Offset(143, 136), p, false,
        hand: CampusHandPose.desk);
    _milestonePairActor(c, const Offset(204, 135), p, true,
        hand: compare ? CampusHandPose.raise : CampusHandPose.desk,
        smile: compare);
  }

  void _milestonePosterLegend(Canvas c, double p) {
    final corrected = p > .51;
    final (ab, ba) = corrected
        ? (const Color(0xff608fad), const Color(0xffb88272))
        : (const Color(0xffb88272), const Color(0xff608fad));
    line(c, 145, 85, 153, 85, ab, 1.4);
    line(c, 145, 91, 153, 91, ba, 1.4);
    _milestonePairActor(c, const Offset(112, 143), p, false,
        seated: false,
        hand: corrected ? null : CampusHandPose.raise,
        smile: corrected);
    _milestonePairActor(c, const Offset(187, 140), p, true,
        seated: false,
        hand: corrected ? CampusHandPose.desk : CampusHandPose.raise);
  }

  void _milestoneRainWalk(Canvas c) {
    _drawSceneRain(c, const Rect.fromLTRB(0, 38, 300, 156), drops: 40);
    final live = sceneAmbientPhase != null && progress < _resultStart;
    const period = 8.8;
    final t = (timelineMilliseconds / 1000) %
        (period + campusOffscreenReentrySeconds);
    if (live && t >= period) return;
    final p = live ? t / period : .43;
    final arrive = _sceneTravel(p, 0, .18);
    final depart = _sceneTravel(p, .28, 1);
    final hero = Offset(28 + 77 * arrive + 224 * depart, 153);
    final mate = Offset(129 + 219 * depart, 151);
    void umbrella(Canvas c, Offset at) {
      const rim = Color(0xff506a87);
      final top = Offset(at.dx - 8, at.dy - 25);
      line(c, at.dx, at.dy, top.dx + 5, top.dy, rim, 1);
      fill(
          c,
          Path()
            ..moveTo(top.dx - 29, top.dy + 3)
            ..quadraticBezierTo(
                top.dx - 13, top.dy - 15, top.dx + 3, top.dy - 12)
            ..quadraticBezierTo(
                top.dx + 23, top.dy - 11, top.dx + 27, top.dy + 3)
            ..close(),
          const Color(0xff829eb2));
      line(c, top.dx - 29, top.dy + 3, top.dx + 27, top.dy + 3, rim, .9);
    }

    _milestonePairActor(c, hero, p, false,
        seated: false,
        right: true,
        stride: depart > 0
            ? _sceneStride(224 * depart, 224, .84)
            : _sceneStride(77 * arrive, 77, .84),
        smile: arrive >= .8);
    _milestonePairActor(c, mate, p, true,
        seated: false,
        right: depart > 0,
        stride: _sceneStride(219 * depart, 219, .81),
        hand: CampusHandPose.hold,
        prop: umbrella,
        smile: arrive >= .8);
  }

  void _milestoneOutdoorMovie(Canvas c, double p) {
    final flicker = .5 + .5 * math.sin(p * math.pi * 6);
    final scoot = _cue(p, .22, .52);
    final draped = p >= .44;
    // Portable outdoor movie screen on the evening lawn.
    for (final px in [174.0, 270.0]) {
      line(c, px, 100, px, 118, const Color(0xff4c5b69), 1.8);
      line(c, px - 5, 119, px + 5, 119, const Color(0xff4c5b69), 1.4);
    }
    _propBox(c, 166, 44, 112, 56, 2, const Color(0xff3b4958));
    box(c, 170, 48, 104, 48, 1.2, const Color(0xffeef2e6));
    box(c, 172, 50, 100, 28, .6,
        Color.lerp(const Color(0xff89a4ba), const Color(0xffa4bcd0), flicker)!);
    fill(
        c,
        Path()
          ..moveTo(172, 94)
          ..lineTo(172, 79)
          ..quadraticBezierTo(202, 68, 228, 78)
          ..quadraticBezierTo(250, 84, 272, 74)
          ..lineTo(272, 94)
          ..close(),
        const Color(0xff5b7082));
    dot(c, 246, 61, 4.2, const Color(0xffffefc8));
    // Low projector stool and translucent projection beam.
    fill(
        c,
        Path()
          ..moveTo(132, 108)
          ..lineTo(170, 48)
          ..lineTo(170, 96)
          ..close(),
        const Color(0xfffff2cf).withValues(alpha: .15 + .05 * flicker));
    line(c, 123, 113, 121, 122, const Color(0xff4c5b69), 1.2);
    line(c, 129, 113, 131, 122, const Color(0xff4c5b69), 1.2);
    _propBox(c, 120, 106, 12, 7, 1, const Color(0xff546574));
    dot(c, 131, 109.5, 1.6, const Color(0xfffff0c4));
    // Evening breeze lines before the hoodie is draped.
    if (!draped) {
      final drift = (p * 24) % 24;
      for (final by in [68.0, 80.0]) {
        outline(
            c,
            Path()
              ..moveTo(34 + drift, by)
              ..quadraticBezierTo(52 + drift, by - 4, 70 + drift, by),
            const Color(0x66e6edf2),
            1.1);
      }
    }
    // Picnic blanket on the lawn and companion's backpack.
    fill(
        c,
        Path()
          ..moveTo(42, 136)
          ..lineTo(146, 136)
          ..lineTo(160, 158)
          ..lineTo(30, 158)
          ..close(),
        const Color(0xffd9ceb6));
    for (final lx in [64.0, 94.0, 124.0]) {
      line(c, lx, 136, lx - 4, 158, const Color(0x55b48e76), 1.2);
    }
    line(c, 36, 147, 153, 147, const Color(0x55b48e76), 1.2);
    _propBox(c, 44, 134, 11, 13, 2.2, const Color(0xff5c7385));
    box(c, 46, 139, 7, 5, 1, const Color(0xff7790a3));
    void hoodieFold(Canvas canvas, Offset grip) {
      box(canvas, grip.dx - 7, grip.dy - 4, 14, 9, 2.2,
          const Color(0xff7f99ad));
      line(canvas, grip.dx - 5, grip.dy - 1, grip.dx + 5, grip.dy - 1,
          const Color(0xffa4bccd), 1.2);
    }

    _milestonePairActor(c, Offset(68 + 10 * scoot, 148), p, true,
        seated: true,
        right: true,
        smile: true,
        hand: !draped && p >= .16 ? CampusHandPose.hold : CampusHandPose.desk,
        prop: !draped && p >= .16 ? hoodieFold : null);
    _milestonePairActor(c, const Offset(108, 149), p, false,
        seated: true, right: true, smile: draped, hand: CampusHandPose.desk);
    if (draped) {
      // Draped spare hoodie resting warmly across the player's shoulders.
      fill(
          c,
          Path()
            ..moveTo(97, 124)
            ..quadraticBezierTo(108, 120, 119, 125)
            ..lineTo(118, 135)
            ..quadraticBezierTo(108, 133, 98, 135)
            ..close(),
          const Color(0xff7f99ad));
      line(c, 101, 124, 115, 124, const Color(0xffa4bccd), 1.4);
      line(c, 103, 128, 102, 134, const Color(0xff678094), 1);
      line(c, 113, 128, 114, 134, const Color(0xff678094), 1);
    }
  }

  void _milestoneCafeTiramisu(Canvas c, double p) {
    final showsPhone = p >= .36 && p < .84;
    // Café patio umbrella canopy and center pole.
    line(c, 150, 62, 150, 124, const Color(0xff74685f), 2);
    const canopyTop = Offset(150, 54);
    final segments = [
      (86.0, 108.0, const Color(0xffc97d63)),
      (108.0, 130.0, const Color(0xfff5ead6)),
      (130.0, 150.0, const Color(0xffc97d63)),
      (150.0, 170.0, const Color(0xfff5ead6)),
      (170.0, 192.0, const Color(0xffc97d63)),
      (192.0, 214.0, const Color(0xfff5ead6)),
    ];
    for (final (x0, x1, color) in segments) {
      fill(
          c,
          Path()
            ..moveTo(canopyTop.dx, canopyTop.dy)
            ..lineTo(x0, 75)
            ..lineTo(x1, 75)
            ..close(),
          color);
    }
    line(c, 86, 75, 214, 75, const Color(0xff74685f), 1.1);
    dot(c, 150, 53.5, 2, const Color(0xff74685f));
    // Round patio table, cups, and shared tiramisu slice.
    oval(c, 150, 148, 56, 7, const Color(0x28634d3e));
    line(c, 150, 126, 150, 147, const Color(0xff6b5b52), 2.4);
    oval(c, 150, 147, 26, 4.5, const Color(0xff6b5b52));
    oval(c, 150, 125, 68, 12, const Color(0xffd7b892));
    oval(c, 150, 124, 62, 9, const Color(0xffe8d2b2));
    for (final cx in [126.0, 174.0]) {
      box(c, cx - 3, 118, 6, 6, 1, const Color(0xfff7efe2));
      oval(c, cx, 118.5, 5.4, 1.8, const Color(0xff8a6148));
    }
    oval(c, 150, 123, 22, 6.5, const Color(0xfff6efe2));
    box(c, 143, 119.5, 14, 2.5, .4, const Color(0xff8b5a3c));
    box(c, 143, 117.3, 14, 2.2, .4, const Color(0xfff6ead5));
    box(c, 143, 115.3, 14, 2, .4, const Color(0xff7a4d33));
    box(c, 143, 113.8, 14, 1.7, .4, const Color(0xff613b27));
    dot(c, 150, 113, 1.3, const Color(0xff6f966e));
    void dessertFork(Canvas canvas, Offset grip) {
      line(canvas, grip.dx - 1, grip.dy, grip.dx + 6, grip.dy - 4,
          const Color(0xff7c8a92), 1.1);
      line(canvas, grip.dx + 5, grip.dy - 5, grip.dx + 7, grip.dy - 4,
          const Color(0xff7c8a92), .8);
    }

    _milestonePairActor(c, const Offset(101, 148), p, false,
        seated: true,
        right: true,
        smile: true,
        hand: showsPhone ? CampusHandPose.desk : CampusHandPose.hold,
        prop: showsPhone ? null : dessertFork);
    _milestonePairActor(c, const Offset(199, 148), p, true,
        seated: true,
        right: false,
        smile: true,
        hand: showsPhone ? CampusHandPose.hold : CampusHandPose.desk,
        prop: showsPhone
            ? (canvas, grip) => _heldStoryPhone(canvas, grip, angle: -.22)
            : null);
  }

  void _milestonePlaylistMeal(Canvas c, double p, {required bool food}) {
    if (food) {
      for (final x in [62.0, 85.0]) {
        oval(c, x, 116, 17, 5, const Color(0xffece2ca));
        box(c, x - 5, 111, 10, 4, 1.4, const Color(0xffba915f));
      }
    } else {
      _milestonePaper(c, const Offset(116, 122));
      _milestonePaper(c, const Offset(183, 122));
    }
    for (final mate in [false, true]) {
      final local = (p + (mate ? .5 : 0)) % 1;
      final shows = local > .42 && local < .78;
      _milestonePairActor(
          c, Offset(food ? (mate ? 101 : 45) : (mate ? 202 : 97), 147), p, mate,
          smile: true,
          hand: shows ? CampusHandPose.hold : CampusHandPose.desk,
          prop: !shows
              ? null
              : food
                  ? (canvas, grip) => oval(canvas, grip.dx, grip.dy - 2, 6, 3.6,
                      const Color(0xffcc9c69))
                  : (canvas, grip) => _heldStoryPhone(canvas, grip));
    }
  }
}

extension _CampusExchangeMotion on _EventPainter {
  void _visitCherryAvenue(Canvas c) {
    final p = _highlightProgress(.50);
    final arrive = _sceneTravel(p, 0, .27);
    final leave = _sceneTravel(p, .58, 1);
    final x = 9 + 92 * arrive + 232 * leave;
    final photo = p >= .27 && p < .58;
    final distance = leave > 0 ? 232 * leave : 92 * arrive;
    _milestonePairActor(c, Offset(x, 152), p, false,
        seated: false,
        right: true,
        stride: _sceneStride(distance, leave > 0 ? 232 : 92, .84),
        hand: photo ? CampusHandPose.raise : null,
        prop: photo
            ? (canvas, at) => _heldCampusCamera(
                canvas, at, _cue(p, .45, .50) * (1 - _cue(p, .50, .56)))
            : null,
        smile: photo);
    if (hasScenePartner) {
      _milestonePairActor(c, Offset(x + 48, 147), p, true,
          seated: false,
          right: !photo,
          stride: _sceneStride(distance, leave > 0 ? 232 : 92, .81),
          smile: photo);
    }
  }

  void _rehearseExchangePrototype(Canvas c) {
    final p = sceneAmbientPhase ?? .56;
    final review = p > .46;
    void tablet(Canvas c, Offset grip) {
      _propBox(c, grip.dx - 2, grip.dy - 6, 12, 8, 1, const Color(0xff576c77));
      box(c, grip.dx - .7, grip.dy - 5, 9, 5.8, .55, const Color(0xffb3d0ce));
      final end = grip.dx + 1.1 + 5.1 * _cue(p, .16, .65);
      line(c, grip.dx + .3, grip.dy - 2, end, grip.dy - 2,
          const Color(0xff5e979a), .8);
    }

    _milestonePairActor(c, const Offset(118, 151), p, false,
        seated: false, hand: CampusHandPose.hold, prop: tablet, smile: review);
    if (hasScenePartner) {
      _milestonePairActor(c, const Offset(174, 148), p, true,
          seated: false,
          hand: review ? CampusHandPose.raise : CampusHandPose.chest,
          smile: review);
    }
  }

  void _xjtluMeetThenWatch(Canvas c) {
    final p = openingMotionProgress();
    // Stay continuously in the stadium stand throughout the loop.
    drawSetting(c, CampusSetting.stadiumStand, p);
    _xjtluWatch(c, p,
        takingBoard: p >= .38 && p < .82, cheering: p >= .74 && p < .94);
  }

  void _xjtluSubstitution(Canvas c) {
    final p = (storyChoice?.phase ?? 1.0).clamp(0.0, 1.0);
    final run = _sceneTravel(p, .08, .80);
    final x = 100 + 132 * run;
    _milestonePairActor(c, Offset(x, 151), p, false,
        seated: false, right: true,
        stride: p > .08 && p < .80 ? campusActorTravelStride(132 * run, .84) : 0);
    if (hasScenePartner) {
      _milestonePairActor(c, const Offset(177, 129), p, true,
          seated: false, right: true);
    }
    final kick = _sceneTravel(p, .58, .98);
    final launch = 115 + 132 * _sceneTravel(.58, .08, .80);
    final ballX = kick > 0 ? launch + (296 - launch) * kick : x + 15;
    final ballY = resultBeat == CampusFaceBeat.miss ? 148 - 15 * kick : 148.0;
    dot(c, ballX, ballY, 4.0, const Color(0xfff8efdc));
    dot(c, ballX + .9, ballY - .9, 1.4, const Color(0xff435d56));
  }

  void _xjtluMatchSideline(Canvas c, double phase) {
    // The scheduled story starts ten minutes from full time, already pitch-side.
    _milestonePairActor(c, const Offset(112, 151), phase, false,
        seated: false, right: true);
    if (hasScenePartner) {
      _milestonePairActor(c, const Offset(164, 148), phase, true,
          seated: false, right: false,
          hand: phase > .43 && phase < .76 ? CampusHandPose.raise : null);
    }
  }

  void _xjtluWatch(Canvas c, double p,
      {required bool takingBoard, bool cheering = false}) {
    final take = takingBoard;
    void board(Canvas c, Offset at) {
      _propBox(c, at.dx - 6, at.dy - 8, 12, 9, 1.25, const Color(0xff506775));
      box(c, at.dx - 4, at.dy - 6, 3, 4, .5, const Color(0xffe6ca91));
      box(c, at.dx + 1, at.dy - 6, 3, 4, .5, const Color(0xff90b7bb));
    }

    _milestonePairActor(c, const Offset(137, 145), p, false,
        hand: cheering
            ? CampusHandPose.raise
            : take
                ? CampusHandPose.hold
                : null,
        prop: !cheering && take ? board : null,
        smile: take || cheering);
    if (hasScenePartner) {
      _milestonePairActor(c, const Offset(170, 145), p, true,
          hand: cheering
              ? CampusHandPose.raise
              : take
                  ? null
                  : CampusHandPose.hold,
          prop: !cheering && !take ? board : null,
          smile: true);
    }
  }
}
