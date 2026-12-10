part of 'campus_event_scene.dart';

extension _CampusStoryVariantArt on _EventPainter {
  static const ink = Color(0xff3e3a35);
  static const paper = Color(0xfff3eee2);
  static const green = Color(0xff8aa899);
  static const red = Color(0xffc97b63);
  static const gold = Color(0xffe3c578);

  void _variantActor(Canvas c, double x,
      {bool other = false,
      bool seated = false,
      CampusSpriteExpression? face,
      CampusHandPose? frontHand,
      double handMotion = 0}) {
    if (other && !hasScenePartner) return;
    runner(c, Offset(x, 150), other, !other, 0, false,
        other ? _partner : character,
        castFriend: other && companion != null,
        seated: seated,
        scale: .82,
        frontHand: frontHand,
        handMotion: handMotion,
        blocking: CampusActorBlocking.fixedMark,
        expression: face ?? spriteExpression(other));
  }

  void _variantSteam(Canvas c, double p, double wave, double x, double y) {
    for (var i = 0; i < 3; i++) {
      final u = (p * 2 + i / 3) % 1;
      final dx = x + (i - 1) * 4;
      final dy = y - u * 13;
      outline(
          c,
          Path()
            ..moveTo(dx, dy)
            ..quadraticBezierTo(dx + wave * 3, dy - 3, dx + 1, dy - 6),
          const Color(0xfff3eee2).withAlpha((165 * (1 - u)).round()),
          1);
    }
  }

  void _drawMaterialsSampleCrack(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    _variantActor(c, 43);
    _variantActor(c, 176, other: true);
    const bench = Rect.fromLTWH(64, 126, 104, 12);
    _drawSceneDesk(c, bench, 151, green);
    final base = const _SceneTabletop(bench).contact(across: .52, depth: 0);
    box(c, base.dx - 24, 119, 48, base.dy - 118, 1.2, ink);
    _propBox(c, 84, 62, 68, 59, 4, ink);
    _propBox(c, 90, 68, 56, 47, 2, paper);
    line(c, 97, 76, 140, 76, green, 2);
    final nozzle = 111 + wave * 8;
    box(c, nozzle, 73, 11, 13, 2, ink);
    line(c, nozzle + 6, 85, nozzle + 6, 93, gold, 2);
    box(c, 95, 110, 46, 4, 1, ink);
    outline(
        c,
        Path()
          ..moveTo(100, 107)
          ..lineTo(110, 104)
          ..lineTo(118, 107)
          ..lineTo(123, 104)
          ..lineTo(135, 99),
        red,
        4);
    dot(c, 145, 119, 1.5, gold.withAlpha((130 + pulse * 125).round()));
  }
  void _drawRoommateLateNightTakeoutDesk(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    oval(c, 102, 90, 123, 92, const Color(0x26e3c578));
    box(c, 92, 125, 64, 7, 1, const Color(0xff856452));
    _propBox(c, 102, 89, 27, 37, 3, ink);
    box(c, 104, 91, 23, 31, 2, paper);
    _actionLabel(c, '¥15', const Offset(115, 99), 7, red);
    box(c, 107, 105, 16, 3, 1, green);
    box(c, 107, 112, 16 * pulse, 3, 1, gold);
    line(c, 51, 125, 51, 89, green, 2);
    box(c, 41, 84, 20, 7, 3, gold);
    // Keep props and furniture behind both faces through the whole loop.
    _variantActor(c, 70, seated: true);
    _variantActor(c, 170,
        other: true, frontHand: CampusHandPose.raise, handMotion: pulse);
  }
  void _drawBikeBellRepairShift(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    _variantActor(c, 168,
        seated: true,
        frontHand: CampusHandPose.desk,
        handMotion: pulse,
        face: CampusSpriteExpression.stern);
    for (final x in [57.0, 130.0]) {
      outline(
          c,
          Path()
            ..addOval(Rect.fromCircle(center: Offset(x, 113), radius: 16)),
          ink,
          2);
      line(c, x, 97, x, 129, green, .8);
      line(c, x - 16, 113, x + 16, 113, green, .8);
    }
    outline(
        c,
        Path()
          ..moveTo(57, 113)
          ..lineTo(78, 132)
          ..lineTo(104, 111)
          ..lineTo(57, 113)
          ..moveTo(104, 111)
          ..lineTo(118, 135)
          ..lineTo(130, 113),
        green,
        2.7);
    line(c, 74, 134, 85, 134, ink, 3);
    line(c, 114, 135, 126, 135, ink, 3);
    dot(c, 105, 111, 5, ink);
    outline(
        c,
        Path()
          ..moveTo(105, 115)
          ..quadraticBezierTo(90, 141 + wave, 65, 127),
        red,
        1.5);
    box(c, 112, 147, 28, 10, 2, red);
    line(c, 121, 149, 127, 144, paper, 2);
    for (var i = 0; i < 3; i++) {
      oval(c, 34.0 + i * 21 + wave * 4, 66.0 + i * 6, 8, 3, green);
    }
  }
  void _drawCatOnKeyboard(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    box(c, 31, 116, 160, 25, 1, const Color(0xffab8061));
    box(c, 28, 135, 165, 6, 2, const Color(0xff745849));
    _variantActor(c, 76, seated: true, face: CampusSpriteExpression.surprise);
    const silver = Color(0xffa4afaf);
    const screen = Color(0xffedf5f3);
    const fur = Color(0xffe0a062);
    const stripe = Color(0xffb57345);
    const cream = Color(0xffffe2bd);
    _propBox(c, 101, 99, 35, 24, 1.5, silver);
    box(c, 102, 100, 33, 22, .8, screen);
    for (var row = 0; row < 4; row++) {
      final yy = 104 + row * 4.0;
      line(c, 106, yy, 125 - row * 1.5, yy,
          row == (pulse * 4).floor()
              ? const Color(0xffcf8e59)
              : const Color(0xff8ea9ab), .8);
    }
    box(c, 97, 123, 45, 6, 1, const Color(0xffc9cfcd));
    for (var key = 0; key < 9; key++) {
      line(c, 102 + key * 3.3, 125, 104 + key * 3.3, 125,
          const Color(0xff879a9b), .6);
    }
    final head = 130 + wave * 2.4;
    outline(c, Path()..moveTo(155, 122)
        ..quadraticBezierTo(172, 120, 169 + wave * 3, 109), fur, 3);
    oval(c, 146, 122, 25, 12, fur);
    for (var i = 0; i < 3; i++) {
      final x = 145 + i * 3.6;
      line(c, x, 117, x - 1.1, 121, stripe, .8);
    }
    for (final ear in [-4.0, 3.0]) {
      fill(c, Path()..moveTo(head + ear - 2.6, 117)
          ..lineTo(head + ear, 110)..lineTo(head + ear + 2.7, 117)
          ..close(), fur);
      line(c, head + ear, 113, head + ear + .5, 116, cream, .8);
    }
    oval(c, head, 118.5, 13, 10, fur);
    oval(c, head - 2.6, 121, 7, 4, cream);
    dot(c, head - 4, 117.6, .65, stripe);
    line(c, 139, 124, 132 - wave * 3, 127, fur, 2.4);
    dot(c, 132 - wave * 3, 127, 1.4, cream);
  }
  void _drawCanteenLastDumplings(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    // The last dish is still at the serving window, not on a dining table.
    if (hasScenePartner) {
      runner(c, const Offset(149, 122), false, false, 0, false, character,
          actorStyle: campusPersonStyle(null, 'npc:canteen-server'),
          scale: .8, blocking: CampusActorBlocking.fixedMark, frontHand: CampusHandPose.desk);
    }
    box(c, 107, 109, 85, 18, 1, const Color(0xffa88e72));
    box(c, 105, 107, 89, 5, 1, const Color(0xffd8d3c4));
    oval(c, 148, 108, 25, 5, const Color(0xfff4eddb));
    oval(c, 148, 107, 9, 3, const Color(0xffb2754d));
    if (hasScenePartner) _variantActor(c, 223, other: true);
    _variantActor(c, 92, frontHand: CampusHandPose.raise, handMotion: pulse);
  }
  void _drawLibraryTeaRoom(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    _variantActor(c, 65,
        seated: true, frontHand: CampusHandPose.desk, handMotion: pulse);
    _variantActor(c, 174, other: true, seated: true);
    box(c, 81, 124, 79, 6, 2, const Color(0xff8d6550));
    oval(c, 120.5, 150, 81, 3.5, const Color(0x3d483b39));
    for (final x in [89.0, 153.0]) {
      line(c, x, 129, x, 150, ink, 2);
    }
    oval(c, 122, 117, 19, 12, const Color(0xffa77357));
    line(c, 130, 117, 138, 110, red, 2.5);
    for (final x in [99.0, 147.0]) {
      oval(c, x, 122, 11, 5, paper);
      _variantSteam(c, p, wave, x, 118);
    }
  }
  void _drawParametricModelFail(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    _variantActor(c, 57,
        seated: true,
        face: CampusSpriteExpression.stern,
        frontHand: CampusHandPose.desk,
        handMotion: pulse);
    box(c, 81, 69, 105, 57, 3, ink);
    box(c, 85, 73, 97, 49, 1, const Color(0xffe3e6d5));
    final shatter = Curves.easeInOut.transform(pulse);
    for (var i = 0; i < 15; i++) {
      final x = 105.0 + (i % 5) * 13 + shatter * math.sin(i * 2.2) * 10;
      final y = 82.0 + (i ~/ 5) * 11 + shatter * math.cos(i * 2.4) * 8;
      outline(
          c,
          Path()
            ..moveTo(x, y)
            ..lineTo(x + 12, y + 4)
            ..lineTo(x + 4 - shatter * 5, y + 8)
            ..close(),
          shatter > .5 ? red : green,
          1);
    }
    line(c, 134, 125, 134, 137, ink, 2);
    box(c, 112, 138, 43, 3, 1, green);
  }
  void _drawFamilymartProfessor(Canvas c, double t) {
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;
    _variantActor(c, 75, frontHand: CampusHandPose.raise, handMotion: pulse);
    _variantActor(c, 170, other: true);
    box(c, 91, 129, 66, 11, 1, paper);
    box(c, 91, 129, 66, 2, 1, const Color(0xff248854));
    box(c, 91, 137, 66, 2, 1, const Color(0xff178bac));
    box(c, 99, 121, 23, 8, 2, red);
    box(c, 99, 119, 23, 3, 1, gold);
    box(c, 134, 116, 9, 13, 2, paper);
    box(c, 133, 116, 11, 2, 1, green);
    _variantSteam(c, p, wave, 108, 119);
    _variantSteam(c, p, wave, 139, 115);
  }
}
