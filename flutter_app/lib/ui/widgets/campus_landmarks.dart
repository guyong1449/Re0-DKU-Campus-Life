part of 'campus_event_scene.dart';

// ── 背景 · 校外与校际地标 ──
// 英文：Off-campus & cross-institution landmarks.
// 绘制 setting：上海外滩、杭州西湖、上纽前滩、西浦中心楼、春季武大樱花道等外出场景背景。
// 对照参考图库：reference_images/DKU/ 的 01 校园外景与地标；外出城市地标参考图待补（见方案第 8 节）。
// 分工：只画地标与环境；人物动作由动作层绘制。

extension _CampusLandmarks on _EventPainter {
  /// Rural roadside interview used by the dialect fieldwork event.
  /// Call from the event painter after [drawSetting] and before the generic
  /// event choreography, then return so the indoor interview props are skipped.
  void _fieldworkDialect(Canvas c, double t) {
    const sky = Color(0xffc9e2e4), farField = Color(0xffa9bd79);
    box(c, 0, 34, 300, 128, 0, sky);
    dot(c, 258, 48, 9, const Color(0xffffe6ad));

    // Distant low hills, village rooftops and tree lines establish an open
    // rural horizon rather than another room or campus courtyard.
    fill(
        c,
        Path()
          ..moveTo(0, 83)
          ..quadraticBezierTo(42, 57, 91, 78)
          ..quadraticBezierTo(145, 51, 199, 76)
          ..quadraticBezierTo(251, 56, 300, 75)
          ..lineTo(300, 104)
          ..lineTo(0, 104)
          ..close(),
        const Color(0xff91ad83));
    for (final (x, y, w) in [
      (27.0, 76.0, 23.0),
      (75.0, 72.0, 29.0),
      (229.0, 75.0, 24.0),
      (274.0, 72.0, 19.0)
    ]) {
      fill(
          c,
          Path()
            ..moveTo(x - 3, y)
            ..lineTo(x + w / 2, y - 10)
            ..lineTo(x + w + 3, y)
            ..close(),
          const Color(0xffa77b5b));
      box(c, x, y, w, 13, 0, const Color(0xffe5d6b5));
      for (var i = 0; i < 3; i++) {
        box(c, x + 4 + i * 7, y + 4, 3, 4, 0, const Color(0xff8eaaa1));
      }
    }
    box(c, 0, 88, 300, 74, 0, farField);
    // Field plots recede toward the village; raised crop ridges remain visible
    // on both sides of the narrow dirt path.
    for (var i = 0; i < 9; i++) {
      final x = i * 39.0 - 8;
      line(c, x, 91, x - 18, 137, const Color(0xff8fa867), 2.2);
      line(c, x + 10, 91, x - 5, 137, const Color(0xffbed08a), 1.1);
    }
    fill(
        c,
        Path()
          ..moveTo(117, 87)
          ..lineTo(183, 87)
          ..lineTo(242, 162)
          ..lineTo(58, 162)
          ..close(),
        const Color(0xffc4a477));
    fill(
        c,
        Path()
          ..moveTo(121, 88)
          ..lineTo(179, 88)
          ..lineTo(219, 162)
          ..lineTo(81, 162)
          ..close(),
        const Color(0xffd4b88d));
    line(c, 118, 92, 63, 162, const Color(0xff8f805e), 2.4);
    line(c, 182, 92, 237, 162, const Color(0xff8f805e), 2.4);
    for (var i = 0; i < 7; i++) {
      final y = 99 + i * 9.0;
      final d = (y - 88) * .72;
      line(c, 150 - d, y, 150 + d, y, const Color(0x667c7057), .8);
    }

    final phase = (t / _resultStart).clamp(0.0, 1.0);
    // Walk the path together, then pause at the field edge for the interview.
    final walk =
        (1 - Curves.easeInOut.transform(((phase - .04) / .43).clamp(0.0, 1.0)));
    final strideWave = phase < .46 ? math.sin(t * 22) : 0.0;
    final interviewerX = 112 + 20 * walk;
    final residentX = 190 + 16 * walk;
    final interviewing = phase >= .46;
    runner(c, Offset(interviewerX, 145), false, interviewing ? true : false,
        interviewing ? 0 : strideWave * .55, false, character,
        gesture: interviewing ? 5 + math.sin(t * 10) * 1.2 : 0);
    runner(c, Offset(residentX, 145), true, interviewing ? false : true,
        interviewing ? 0 : -strideWave * .45, false, companion ?? character,
        bond: bond,
        castFriend: companion != null,
        gesture: interviewing ? 2 + math.sin(t * 8) : 0);

    if (interviewing) {
      // A small pocket notebook and pen stay with the student throughout.
      box(c, interviewerX - 8, 119, 9, 12, 1.2, const Color(0xff765a43));
      box(c, interviewerX - 7, 120, 7, 10, .5, const Color(0xfffff1d3));
      for (var i = 0; i < 3; i++) {
        line(c, interviewerX - 6, 123 + i * 2.5, interviewerX - 2,
            123 + i * 2.5, const Color(0xff8a8a77), .55);
      }
      line(c, interviewerX + 1, 121, interviewerX + 5, 114,
          const Color(0xff45515a), 1.3);
      if (phase < .82) {
        balloon(c, residentX, 105, Icons.record_voice_over_rounded,
            const Color(0xff8a7355));
      }
    }
  }

  void _qiantanCourtyard(Canvas c) {
    const sky = Color(0xffcddfe5),
        stone = Color(0xffe5e1d8),
        glass = Color(0xff7f9ca5),
        bronze = Color(0xffae8666),
        purple = Color(0xff633785);
    box(c, 0, 34, 300, 128, 0, sky);
    // Four interlocking wings open onto a wood-lined courtyard. The elevated
    // corner bridge leaves the gateway visible from the pedestrian forecourt.
    void wing(Path face, Color tint, double spacing) {
      fill(c, face, tint);
      c.save();
      c.clipPath(face);
      for (double x = 0; x < 300; x += spacing) {
        line(c, x, 39, x, 110, stone, 2);
      }
      for (double y = 56; y < 105; y += 10) {
        line(c, 0, y, 300, y, stone, 1.3);
      }
      c.restore();
    }

    wing(
        Path()
          ..moveTo(94, 64)
          ..lineTo(169, 59)
          ..lineTo(169, 95)
          ..lineTo(94, 99)
          ..close(),
        glass,
        6);
    wing(
        Path()
          ..moveTo(169, 59)
          ..lineTo(222, 65)
          ..lineTo(222, 99)
          ..lineTo(169, 95)
          ..close(),
        const Color(0xff99aeb1),
        7);
    wing(
        Path()
          ..moveTo(6, 56)
          ..lineTo(82, 42)
          ..lineTo(82, 96)
          ..lineTo(6, 110)
          ..close(),
        glass,
        6);
    wing(
        Path()
          ..moveTo(82, 42)
          ..lineTo(126, 53)
          ..lineTo(126, 70)
          ..lineTo(108, 75)
          ..lineTo(108, 90)
          ..lineTo(82, 96)
          ..close(),
        bronze,
        6);
    wing(
        Path()
          ..moveTo(210, 48)
          ..lineTo(290, 40)
          ..lineTo(290, 105)
          ..lineTo(210, 95)
          ..close(),
        glass,
        6);
    wing(
        Path()
          ..moveTo(177, 57)
          ..lineTo(210, 48)
          ..lineTo(210, 95)
          ..lineTo(195, 91)
          ..lineTo(195, 74)
          ..lineTo(177, 72)
          ..close(),
        bronze,
        6);
    box(c, 0, 111, 300, 51, 0, const Color(0xffccbba1));
    fill(
        c,
        Path()
          ..moveTo(6, 111)
          ..lineTo(133, 91)
          ..lineTo(174, 91)
          ..lineTo(295, 111)
          ..close(),
        const Color(0xff9db38b));
    for (final x in [40.0, 116.0, 190.0, 263.0]) {
      line(c, x, 105, x, 88, const Color(0xff86775d), 2);
      oval(c, x, 86, 20, 12, const Color(0xff789780));
    }
    box(c, 8, 98, 68, 13, 1.5, purple);
    _sceneText(c, 'NYU SHANGHAI', 12, 99, 7.4, Colors.white,
        weight: FontWeight.w800);
  }

  void _centralBuilding(Canvas c) {
    const glass = Color(0xff657c85),
        terra = Color(0xffa66048),
        sand = Color(0xffe2d4be);
    box(c, 0, 34, 300, 128, 0, const Color(0xffcbdedc));
    box(c, 0, 108, 300, 54, 0, const Color(0xffbcbca6));
    for (final x in [13.0, 32.0, 260.0, 285.0]) {
      oval(c, x, 88, 32, 24, const Color(0xff89a594));
    }
    // Stacked, cantilevered floor plates wrap around the Taihu-stone voids.
    final shell = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(39, 56)
      ..lineTo(120, 41)
      ..lineTo(180, 45)
      ..lineTo(252, 40)
      ..lineTo(268, 53)
      ..lineTo(263, 100)
      ..lineTo(220, 109)
      ..lineTo(180, 102)
      ..lineTo(128, 110)
      ..lineTo(95, 103)
      ..lineTo(43, 107)
      ..close()
      ..moveTo(66, 73)
      ..quadraticBezierTo(77, 58, 108, 58)
      ..quadraticBezierTo(123, 60, 111, 70)
      ..quadraticBezierTo(92, 77, 75, 80)
      ..quadraticBezierTo(62, 81, 66, 73)
      ..close()
      ..moveTo(123, 90)
      ..quadraticBezierTo(139, 68, 160, 64)
      ..quadraticBezierTo(181, 61, 174, 75)
      ..quadraticBezierTo(162, 93, 136, 98)
      ..quadraticBezierTo(116, 100, 123, 90)
      ..close()
      ..moveTo(207, 72)
      ..quadraticBezierTo(224, 54, 247, 58)
      ..quadraticBezierTo(252, 64, 236, 71)
      ..quadraticBezierTo(212, 83, 207, 78)
      ..close();
    fill(c, shell, glass);
    c.save();
    c.clipPath(shell);
    for (var i = 0; i < 11; i++) {
      final y = 43 + i * 6.6;
      final band = Path()
        ..moveTo(36, y + 7)
        ..quadraticBezierTo(90, y - 5, 118, y - 1)
        ..quadraticBezierTo(156, y + 6, 195, y)
        ..lineTo(267, y - 5);
      outline(c, band, terra, 4);
      outline(c, band, sand, 1.25);
    }
    c.restore();
    outline(c, shell, const Color(0xff8e776a), 1);
    box(c, 0, 110, 300, 8, 0, const Color(0xff83a6a4));
    box(c, 8, 100, 42, 12, 1, const Color(0xff384766));
    _sceneText(c, 'XJTLU', 13, 100, 8, Colors.white, weight: FontWeight.w800);
  }

  void _lujiazui(Canvas c, double t) {
    const sky = Color(0xffeac8b7),
        tower = Color(0xff667e91),
        glint = Color(0xffc8d6d9);
    box(c, 0, 34, 300, 128, 0, sky);
    dot(c, 29, 52, 7, const Color(0xffffe2ac));
    for (var i = 0; i < 17; i++) {
      final h = 9.0 + (i * 17) % 23;
      box(c, 4 + i * 17.5, 105 - h, 13, h, 1, const Color(0xff9ba6aa));
    }
    // Oriental Pearl, Jin Mao, the SWFC aperture and Shanghai Tower.
    for (final dx in [-9.0, 0.0, 9.0]) {
      line(c, 70 + dx, 104, 70 + dx * .25, 74, tower, 2.2);
    }
    line(c, 70, 104, 70, 42, tower, 2.2);
    for (final (y, r) in [(83.0, 8.2), (58.0, 5.5)]) {
      dot(c, 70, y, r, const Color(0xffad687d));
      oval(c, 69, y - 1, r * 1.65, r * .6, const Color(0xffdf9aaa));
    }
    for (var i = 0; i < 7; i++) {
      final width = 22.0 - i * 2.6;
      box(c, 153 - width / 2, 97 - i * 5.6, width, 8, 0, tower);
      line(c, 153 - width / 2, 97 - i * 5.6, 153 + width / 2, 97 - i * 5.6,
          glint, .85);
    }
    line(c, 153, 64, 153, 57, tower, 1.3);
    final opener = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(173, 105)
      ..lineTo(177, 50)
      ..lineTo(195, 50)
      ..lineTo(196, 105)
      ..close()
      ..moveTo(179, 53)
      ..lineTo(192, 53)
      ..lineTo(190, 61)
      ..lineTo(181, 61)
      ..close();
    fill(c, opener, const Color(0xff68869a));
    line(c, 176, 101, 191, 64, glint, .85);
    final twist = Path()
      ..moveTo(208, 105)
      ..quadraticBezierTo(206, 72, 216, 40)
      ..quadraticBezierTo(222, 37, 229, 40)
      ..quadraticBezierTo(226, 64, 233, 105)
      ..close();
    fill(c, twist, const Color(0xff7998a4));
    outline(
        c,
        Path()
          ..moveTo(211, 101)
          ..quadraticBezierTo(232, 72, 222, 41),
        glint,
        2.3);
    box(c, 0, 105, 300, 33, 0, const Color(0xff88aaaf));
    for (var i = 0; i < 13; i++) {
      final x = (i * 25.0 + t * 9) % 285;
      line(c, x, 112.0 + i % 4 * 4, x + 10, 112.0 + i % 4 * 4,
          const Color(0xffb7ced0), 1);
    }
    _waterfrontPath(c, CampusSetting.shanghai);
  }

  void _waterfrontPath(Canvas c, CampusSetting place) {
    final edge = campusFloorFor(place).edge;
    final bund = place == CampusSetting.shanghai;
    final paving = bund ? const Color(0xffd5c3ae) : const Color(0xffcdbda0);
    final joints = bund ? const Color(0xffb4a38f) : const Color(0xffad9f86);
    box(c, 0, edge, 300, 162 - edge, 0, paving);
    for (final y in [edge + 7, edge + 17, edge + 31]) {
      line(c, 0, y, 300, y, joints, .65);
    }
    for (var i = 0; i < 9; i++) {
      final x = 36.0 * i;
      line(c, x, edge + 7, x + 5, edge + 17, joints, .65);
      line(c, x + 17, edge + 17, x + 22, edge + 31, joints, .65);
    }
    // The railing stands on the waterside curb, behind the full walking lane.
    box(c, 0, edge, 300, 3, 0, const Color(0xffaba38d));
    final railing = bund ? const Color(0xff526367) : const Color(0xff81775f);
    for (var i = 0; i < 9; i++) {
      final x = i * 37.0 + 3;
      line(c, x, edge - 11, x, edge + 1, railing, bund ? 1.8 : 2.8);
      if (!bund) dot(c, x, edge - 11, 1.8, railing);
    }
    line(c, 0, edge - 9, 300, edge - 9, railing, bund ? 1.3 : 2);
    if (bund) line(c, 0, edge - 4, 300, edge - 4, railing, .9);
  }

  void _westLake(Canvas c, double t) {
    box(c, 0, 34, 300, 128, 0, const Color(0xffe4dbca));
    dot(c, 45, 56, 8, const Color(0xfff6d6a2));
    for (var i = 0; i < 6; i++) {
      oval(c, i * 61.0, 96, 120, 46.0 + (i % 3) * 9, const Color(0xffa1b8a5));
    }
    oval(c, 211, 91, 110, 29, const Color(0xff829e8a));
    // Leifeng Pagoda stands on the far shore; three pierced stone lanterns are in the water.
    for (var i = 0; i < 5; i++) {
      final y = 77 - i * 6.9, w = 26.0 - i * 2.9;
      box(c, 212 - w * .32, y - 2, w * .64, 6, 0, const Color(0xff9c7059));
      for (final side in [-1.0, 1.0]) {
        line(c, 212 + side * w * .19, y, 212 + side * w * .19, y + 3,
            const Color(0xffc9a282), 1);
      }
      fill(
          c,
          Path()
            ..moveTo(212 - w * .65, y)
            ..quadraticBezierTo(212 - w * .3, y - 1, 212, y - 7)
            ..quadraticBezierTo(212 + w * .3, y - 1, 212 + w * .65, y)
            ..quadraticBezierTo(212, y + 3, 212 - w * .65, y)
            ..close(),
          const Color(0xff696b60));
    }
    line(c, 212, 43, 212, 38, const Color(0xff68665c), 1);
    box(c, 0, 93, 300, 48, 0, const Color(0xff92b9ad));
    for (var i = 0; i < 16; i++) {
      final x = (i * 21.0 + t * 7) % 288;
      line(c, x, 98.0 + (i % 6) * 6, x + 8, 98.0 + (i % 6) * 6,
          const Color(0xffbdd4c3), 1);
    }
    for (final (x, y, k) in [
      (48.0, 108.0, .92),
      (122.0, 101.0, .65),
      (246.0, 107.0, .82)
    ]) {
      c.save();
      c.translate(x, y);
      c.scale(k);
      oval(c, 0, 1, 20, 3, const Color(0xff70998c));
      box(c, -6, -2, 12, 2, 1, const Color(0xffb9beac));
      oval(c, 0, -6, 13, 10, const Color(0xffe1dfc9));
      dot(c, -2.2, -6, 1.4, const Color(0xff687d72));
      dot(c, 3, -6, 1.15, const Color(0xff687d72));
      oval(c, 0, -11, 12, 3, const Color(0xffa9b3a3));
      box(c, -1.9, -15, 3.8, 4, 1, const Color(0xffd9d9c2));
      dot(c, 0, -16, 1.5, const Color(0xffe4dfc5));
      c.restore();
    }
    _waterfrontPath(c, CampusSetting.hangzhou);
    for (var i = 0; i < 9; i++) {
      final x = i * 4.5;
      outline(
          c,
          Path()
            ..moveTo(x, 34)
            ..quadraticBezierTo(
                x + 8, 52, x + 4 + math.sin(t * 6 + i) * 2, 62 + i % 4 * 4),
          const Color(0xff7e9c79),
          1.5);
    }
  }
}
