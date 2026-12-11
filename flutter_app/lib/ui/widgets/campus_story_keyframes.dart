part of 'campus_event_scene.dart';

extension _StoryKeyframes on _EventPainter {
  double _cue(double p, double from, double to) =>
      Curves.easeInOut.transform(((p - from) / (to - from)).clamp(0.0, 1.0));

  double _resultCue(String choice, {double from = 0, double to = 1}) =>
      storyChoice?.id == choice ? _cue(storyChoice!.phase, from, to) : 0;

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
          right: i == 0, scale: .64, seated: true);
      _heldStoryPhone(c, Offset(x + (i == 0 ? 7 : -7), 113),
          angle: i == 0 ? .29 : -.29);
    }
    _storyWorktop(c, 73, 133, 157, const Color(0xffae957f));
    const player = Offset(105, 152), teammate = Offset(199, 151);
    runner(c, teammate, true, false, 0, false, _partner,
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
        _partner,
        blocking: CampusActorBlocking.fixedMark,
        scale: .90,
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
    box(c, 15, 90, 39, 23, 2, const Color(0xff849098));
    box(c, 18, 93, 24, 15, 1, const Color(0xff556170));
    line(c, 46, 97, 50, 97, const Color(0xffb7ad96), 1.3);
    for (final (i, x) in [126.0, 156.0, 188.0].indexed) {
      _drawCrowdMember(c, Offset(x, 135 - (i % 2) * 8), 4 + i,
          right: i.isEven, scale: .64, cheerful: true);
    }
    runner(c, const Offset(239, 139), true, false, 0, false,
        _partner,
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

  void _photographBayCat(Canvas c, double p) {
    final shot = storyChoice?.id == 'photo_cat:baySunset';
    final shutter =
        shot && storyChoice!.phase >= .52 && storyChoice!.phase < .84;
    final tilt = _resultCue('photo_cat:baySunset', from: .30, to: .56);
    final catAt = Offset(_castHash(id).isEven ? 34 : 266, 151);
    final facesRight = catAt.dx > 150;
    final actor = Offset(catAt.dx + (facesRight ? -78 : 78), 151);
    _drawAmbientCat(c, headTilt: .30 * tilt);
    if (hasScenePartner) {
      runner(c, actor + Offset(facesRight ? -33 : 33, -2), true, facesRight,
          0, false, _partner,
          scale: .87, blocking: CampusActorBlocking.fixedMark);
    }
    runner(c, actor, false, facesRight, 0, false, character,
        scale: .9,
        blocking: CampusActorBlocking.fixedMark,
        cameraLift: shot
            ? .4 + .6 * _resultCue('photo_cat:baySunset', to: .52)
            : .18 + .1 * math.sin(p * 2 * math.pi),
        cameraShutter: shutter);
  }
}
