part of 'campus_event_scene.dart';

const campusWakeSpriteScale = .72;

/// The arrival is not a loop: after reaching the desk the actor stays there.
({double x, double stride, double reach, double lamp, bool facingRight})
    campusDormArrival(double seconds) {
  final walk = ((seconds - .18) / 2.05).clamp(0.0, 1.0);
  final progress = Curves.easeInOutCubic.transform(walk);
  final step = math.sin(progress * math.pi * 15) *
      math.sin(walk * math.pi).clamp(0.0, 1.0);
  final reach = math.sin(((seconds - 2.26) / .66).clamp(0.0, 1.0) * math.pi);
  return (
    x: 262 - 154 * progress,
    stride: step * .64,
    reach: reach,
    lamp: Curves.easeOutCubic.transform(((seconds - 2.56) / .25).clamp(0.0, 1.0)),
    facingRight: seconds >= 2.23,
  );
}


typedef CampusWakePose = ({
  Offset feet,
  double rotation,
  bool jumping,
  CampusSpriteExpression face
});

CampusWakePose campusWakePose(double progress) {
  final t = progress.clamp(0.0, 1.0);
  double slice(double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);
  if (t < .17) {
    return (
      feet: const Offset(119, 67),
      rotation: -math.pi / 2,
      jumping: false,
      face: CampusSpriteExpression.blink
    );
  }
  if (t < .40) {
    final p = Curves.easeOutCubic.transform(slice(.17, .40));
    return (
      feet: Offset(119 + 18 * p, 67),
      rotation: (-math.pi / 2) * (1 - p),
      jumping: false,
      face: CampusSpriteExpression.surprise
    );
  }
  if (t < .79) {
    final p = slice(.40, .79);
    return (
      feet: Offset(137 + 65 * p, 67 + 79 * p * p - 18 * math.sin(math.pi * p)),
      rotation: 0,
      jumping: true,
      face: CampusSpriteExpression.squeeze
    );
  }
  return (
    feet: Offset(202 + 10 * Curves.easeOut.transform(slice(.79, 1)), 146),
    rotation: 0,
    jumping: false,
    face:
        t < .94 ? CampusSpriteExpression.squeeze : CampusSpriteExpression.stern
  );
}

CampusSpriteExpression campusLiveSceneFace(
    CampusSceneActivity action, double phase,
    {int variant = 0, bool companion = false, double? timelineMilliseconds,
    bool preStaggered = false}) {
  // Let faces react once per phrase while keeping neutral as the baseline.
  final bias = (variant % 3) * .19 + (companion && !preStaggered ? .63 : 0);
  final classPace = action == CampusSceneActivity.listen;
  final phrase = classPace ? 8.0 : 5.4;
  final beat = timelineMilliseconds == null
      ? ((phase + bias / phrase) % 1) * phrase
      : timelineMilliseconds / 1000 + bias;
  final cycle = (beat / phrase).floor();
  final elapsed = beat % phrase;
  if (action == CampusSceneActivity.sleep) return CampusSpriteExpression.tired;
  if (elapsed < 1.55 || elapsed >= (classPace ? 2.79 : 2.85)) {
    return CampusSpriteExpression.calm;
  }
  return switch (action) {
    CampusSceneActivity.phone || CampusSceneActivity.remote => cycle.isEven
        ? CampusSpriteExpression.smile
        : CampusSpriteExpression.surprise,
    CampusSceneActivity.listen ||
    CampusSceneActivity.ask ||
    CampusSceneActivity.present ||
    CampusSceneActivity.peerReview ||
    CampusSceneActivity.interview ||
    CampusSceneActivity.mentor =>
      (cycle + (companion ? 1 : 0)).isEven
          ? CampusSpriteExpression.talk
          : CampusSpriteExpression.smile,
    CampusSceneActivity.compute ||
    CampusSceneActivity.debug ||
    CampusSceneActivity.revision ||
    CampusSceneActivity.write ||
    CampusSceneActivity.model ||
    CampusSceneActivity.submit =>
      cycle.isEven
          ? CampusSpriteExpression.smirk
          : CampusSpriteExpression.smile,
    CampusSceneActivity.audience || CampusSceneActivity.perform ||
    CampusSceneActivity.riddle || CampusSceneActivity.catMeet ||
    CampusSceneActivity.jog || CampusSceneActivity.drink =>
      cycle.isEven ? CampusSpriteExpression.smile : CampusSpriteExpression.grin,
    _ => CampusSpriteExpression.smile,
  };
}

extension _CampusTimeStaging on _EventPainter {
  void _drawDormLoft(Canvas c, CampusSceneLighting time, {bool lightsOut = false}) {
    final deep = time == CampusSceneLighting.midnight;
    final eve = time == CampusSceneLighting.evening;
    final morning = time == CampusSceneLighting.morning;
    final wall = deep
        ? (id == 'ev_midnight_dm'
            ? const Color(0xffbdb6ab)
            : const Color(0xff2c424b))
        : eve
            ? const Color(0xffd6c7b4)
            : const Color(0xffece5d7);
    final floor = deep
        ? const Color(0xff424f58)
        : eve
            ? const Color(0xff948a7f)
            : const Color(0xffb2a99a);
    final wood = deep ? const Color(0xff634e44) : const Color(0xffa47256);
    final oak = deep ? const Color(0xff7e6657) : const Color(0xffb88764);
    final cabinet = deep
        ? const Color(0xffa4b4af)
        : eve
            ? const Color(0xfff2e9da)
            : const Color(0xfff6f3ea);
    final trim = deep ? const Color(0xff52686c) : const Color(0xffbcc4c4);
    final sky = deep
        ? const Color(0xff1b2e40)
        : eve
            ? const Color(0xff647f9a)
            : morning
                ? const Color(0xffb7dbe1)
                : const Color(0xffa9cfd0);
    const amber = Color(0xffffd78b);
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 115, 300, 47, 0, floor);
    line(c, 0, 115, 300, 115, trim, 1);
    // Window and ceiling-height white wardrobe share the same floor line.
    box(c, 189, 44, 46, 53, 2, wood);
    box(c, 192, 47, 40, 47, 1, sky);
    line(c, 212, 47, 212, 94, cabinet, 1);
    line(c, 192, 72, 232, 72, cabinet, 1);
    if (deep || eve) {
      for (var i = 0; i < 7; i++) {
        final x = 194 + i * 5.0;
        box(c, x, 81 + (i % 3) * 3, 3.8, 12 - (i % 3) * 3, .3,
            const Color(0xff44536a));
        if (i.isEven) dot(c, x + 1.7, 87, .63, amber);
      }
      dot(c, deep ? 225 : 201, deep ? 55 : 64, deep ? 3.5 : 5,
          deep ? const Color(0xffe3e4e8) : const Color(0xfff8bf95));
    }
    box(c, 245, 34, 48, 90, 1, trim);
    box(c, 246, 34, 46, 87, 1, cabinet);
    box(c, 248, 36, 20.5, 82, 1, cabinet);
    line(c, 269, 36, 269, 119, trim, .9);
    line(c, 248, 52, 291, 52, trim, .85);
    line(c, 265, 79, 265, 85, const Color(0xff788895), .9);
    line(c, 273, 79, 273, 85, const Color(0xff788895), .9);
    box(c, 245, 120, 48, 4, 1, trim);

    // Upper mattress, the desk beneath, and solid brown drawer stairs.
    line(c, 18, 65, 18, 126, wood, 3.2);
    line(c, 151, 65, 151, 126, wood, 3.2);
    box(c, 15, 63, 140, 8, 2, wood);
    box(c, 15, 57, 140, 7, 2, const Color(0xfff0dec2));
    oval(c, 44, 57, 25, 6, const Color(0xfff6eddb));
    box(c, 53, 60, 70, 4, 1,
        deep ? const Color(0xff8ba298) : const Color(0xff9aaa98));
    line(c, 15, 47, 154, 47, wood, 1.7);
    for (final x in [22.0, 45.0, 68.0, 91.0, 114.0, 140.0]) {
      line(c, x, 47, x, 56, wood, 1.2);
    }
    box(c, 29, 107, 111, 4, 1, oak);
    line(c, 36, 111, 36, 130, wood, 1.7);
    line(c, 135, 111, 135, 130, wood, 1.7);
    for (var i = 0; i < 4; i++) {
      final x = 151.0 + i * 9.1, y = 72.0 + i * 14.0;
      box(c, x, y, 10.5, 129 - y, 1.1, wood);
      box(c, x + .7, y + 2, 9.0, 10, 1, oak);
      line(c, x + 3, y + 6.7, x + 7, y + 6.7, trim, .65);
    }
    box(c, 37, 80, 76, 3, 1, wood);
    for (var i = 0; i < 6; i++) {
      final h = 5.0 + (i * 3) % 6;
      box(
          c,
          42.0 + 11 * i,
          80 - h,
          6,
          h,
          1,
          [
            const Color(0xff9dab98),
            const Color(0xffc38d74),
            const Color(0xff8b9ab1)
          ][i % 3]);
    }
    box(c, 43, 104, 22, 3, 1, const Color(0xff7b9b99));
    box(c, 45, 101, 20, 3, 1, const Color(0xffc98578));
    if (id != 'rest') {
      oval(c, 157, 143, 100, 11,
          deep ? const Color(0xff788d86) : const Color(0xffd6c7ad));
    }
    final lampOn = !lightsOut && (eve || deep);
    if (eve && lampOn) {
      line(c, 178, 34, 178, 42, trim, 1.2);
      oval(c, 178, 45, 29, 7, const Color(0xffffe4a7));
      oval(c, 151, 137, 161, 18, const Color(0x41ffe1ac));
    }
    if (lampOn) {
      fill(
          c,
          Path()
            ..moveTo(116, 92)
            ..lineTo(128, 92)
            ..lineTo(153, 112)
            ..lineTo(87, 112)
            ..close(),
          deep ? const Color(0x69ffdb91) : const Color(0x43ffdb91));
      oval(c, 119, 109, 64, 8, const Color(0x52ffe4ad));
    }
    line(c, 128, 107, 128, 93, trim, 1.5);
    box(c, 118, 89, 13, 5, 1, trim);
    if (lampOn) dot(c, 123, 95, 1.5, amber);
    if (morning) {
      fill(
          c,
          Path()
            ..moveTo(190, 50)
            ..lineTo(216, 50)
            ..lineTo(186, 145)
            ..lineTo(133, 145)
            ..close(),
          const Color(0x3dfff1bb));
    }
  }

  void _drawReturnToDorm(Canvas c) {
    final elapsed = eyeTime ?? 3.2;
    final pose = campusDormArrival(elapsed);
    _drawDormLoft(c, sceneLighting, lightsOut: true);
    const light = Color(0xfff3d08c);
    if (pose.lamp > 0) {
      // This light belongs to the desk surface, not to the backdrop.
      c.save();
      c.clipRect(const Rect.fromLTRB(89, 93, 149, 112));
      fill(
          c,
          Path()
            ..moveTo(118, 94)
            ..lineTo(128, 94)
            ..lineTo(145, 110)
            ..lineTo(91, 110)
            ..close(),
          light.withValues(alpha: pose.lamp * .36));
      oval(c, 119, 108, 48, 6, light.withValues(alpha: pose.lamp * .38));
      dot(c, 123, 94, 1.7, light.withValues(alpha: pose.lamp));
      c.restore();
    }
    box(c, 101, 105, 18, 3, 1, const Color(0xffa39680));
    line(c, 104, 106, 115, 106, const Color(0xff756e67), .65);
    runner(c, Offset(pose.x, 149), false, pose.facingRight, pose.stride,
        false, character,
        scale: .83,
        lockPosition: true,
        expression: CampusSpriteExpression.calm,
        frontHand: pose.reach > 0
            ? Offset(8 + 5 * pose.reach, -19 - 8 * pose.reach)
            : null);
  }

  void _drawTimedEnvironment(Canvas c, {CampusSetting? location}) {
    final room = location ?? setting;
    if (sceneLighting == CampusSceneLighting.daylight ||
        room == CampusSetting.dorm ||
        room == CampusSetting.convenienceStore ||
        room == CampusSetting.bayBistro ||
        spec.activity == CampusSceneActivity.doorRain ||
        spec.activity == CampusSceneActivity.wakeRush) {
      return;
    }
    final indoor = campusFloorFor(room) == CampusFloor.aisle ||
        room == CampusSetting.library || room == CampusSetting.readingWindows ||
        room == CampusSetting.theatre;
    final midnight = sceneLighting == CampusSceneLighting.midnight;
    final morning = sceneLighting == CampusSceneLighting.morning;
    if (morning) {
      fill(
          c,
          Path()
            ..moveTo(197, 36)
            ..lineTo(229, 36)
            ..lineTo(285, 142)
            ..lineTo(183, 142)
            ..close(),
          const Color(0x2bfff0bd));
      return;
    }
    if (!indoor) {
      for (var i = 0; i < 6; i++) {
        final x = 192.0 + i * 14;
        dot(c, x, 42 + ((i * 17) % 16), .8, const Color(0xffe5d8b9));
      }
    } else if (room == CampusSetting.dining ||
        room == CampusSetting.cafe ||
        room == CampusSetting.computerClass ||
        room == CampusSetting.digitalHub ||
        room == CampusSetting.library) {
      for (final x in [79.0, 221.0]) {
        if (midnight && x < 100) continue;
        line(c, x, 34, x, 43, const Color(0xff7d7782), 1);
        oval(c, x, 46, 24, 5, const Color(0xfff4dfa6));
        oval(c, x, 113, 74, 11, const Color(0x29ffdfa3));
      }
    }
  }

  void _drawWakeupOnLoft(Canvas c, double t) {
    final anim = sceneAmbientPhase != null;
    final phase = t >= _resultStart
        ? 1.0
        : (sceneAmbientPhase != null
            ? campusLiveForwardProgress(spec.ambientLoop, timelineMilliseconds / 1000)
            : t / _resultStart).clamp(0.0, 1.0);
    final pose = campusWakePose(phase);
    final shift = anim ? 1.7 * math.sin(timelineMilliseconds * .050) : 0.0;
    final ax = 229 + shift;
    const alarm = Color(0xff344657);
    const gold = Color(0xfffee2a2);
    oval(c, 250, 151, 47, 4, const Color(0x506e5549));
    box(c, ax, 134, 43, 16, 3, alarm);
    box(c, ax + 3, 136, 37, 11, 1, const Color(0xff223243));
    _drawFourDigitScore(c, ax + 9, 137, '8:25', gold, .85);
    if (anim) {
      final waves = math.sin(timelineMilliseconds * .008).abs();
      for (final side in [-1.0, 1.0]) {
        final edge = ax + (side < 0 ? 0 : 43);
        for (var i = 0; i < 3; i++) {
          final y = 133.0 + i * 6;
          line(
              c,
              edge + side * (4 + i),
              y,
              edge + side * (10 + i + waves * 4),
              y - 4 + i * 2,
              const Color(0xffc57254).withValues(alpha: .45 + waves * .45),
              1.25);
        }
      }
    }
    if (pose.jumping) {
      final x = pose.feet.dx, y = pose.feet.dy;
      for (var i = 0; i < 3; i++) {
        line(c, x - 15 - i * 5, y - 13 + i * 4, x - 5 - i * 4, y - 19 + i * 4,
            const Color(0x9ae1a575), 1.35);
      }
    }
    c.save();
    c.translate(pose.feet.dx, pose.feet.dy);
    c.rotate(pose.rotation);
    runner(
        c, Offset.zero, false, true, pose.jumping ? .64 : 0, false, character,
        scale: campusWakeSpriteScale,
        expression: pose.face,
        paintGroundShadow: phase >= .79,
        frontHand: pose.jumping ? const Offset(13, -27) : null,
        rearHand: pose.jumping ? const Offset(-11, -25) : null);
    c.restore();
    if (anim && phase > .79 && phase < .94) {
      final fade = 1 - (phase - .79) / .15;
      for (final side in [-1.0, 1.0]) {
        oval(c, pose.feet.dx + side * (13 + 8 * (1 - fade)), 145, 8, 3,
            const Color(0xfff5d59b).withValues(alpha: fade * .7));
      }
    }
  }

  void _drawFourDigitScore(
      Canvas c, double x, double y, String text, Color ink, double scale) {
    const digits = {
      '0': 'abcdef',
      '1': 'bc',
      '2': 'abged',
      '3': 'abgcd',
      '4': 'fgbc',
      '5': 'afgcd',
      '6': 'afgecd',
      '7': 'abc',
      '8': 'abcdefg',
      '9': 'abcdfg'
    };
    c.save();
    c.translate(x, y);
    c.scale(scale);
    var dx = 0.0;
    for (final ch in text.split('')) {
      if (ch == ':') {
        dot(c, dx + 1, 3, .85, ink);
        dot(c, dx + 1, 8, .85, ink);
        dx += 4;
        continue;
      }
      final active = digits[ch] ?? '';
      for (final (key, xx, yy, w, h) in const [
        ('a', .9, 0.0, 4.2, 1.1),
        ('g', .9, 5.0, 4.2, 1.1),
        ('d', .9, 10.0, 4.2, 1.1),
        ('f', 0.0, .8, 1.1, 4.2),
        ('b', 5.0, .8, 1.1, 4.2),
        ('e', 0.0, 5.8, 1.1, 4.2),
        ('c', 5.0, 5.8, 1.1, 4.2),
      ]) {
        if (active.contains(key)) box(c, dx + xx, yy, w, h, .4, ink);
      }
      dx += 8;
    }
    c.restore();
  }
}
