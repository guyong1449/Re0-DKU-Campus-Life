part of 'campus_event_scene.dart';

// ── 背景 · 跑步路径 ──
// 英文：Jogging path around the clock tower.
// 绘制 setting：400 米跑道、运动草坪、环湖步道等户外跑步行进背景。
// 对照参考图库：reference_images/DKU/ 的 07 体育与户外、10 绿化步道与校园猫。
// 分工：只画路径与场地；跑者动作由动作层绘制。

// The running club starts and finishes on the path around the clock tower.
// Both runners keep to the same pavement, so neither crosses the other.
extension _JoggingPath on _EventPainter {
  void _joggingPath(Canvas c, double t) {
    final night = sceneLighting == CampusSceneLighting.midnight ||
        sceneLighting == CampusSceneLighting.evening;
    if (night) {
      const skyRect = Rect.fromLTWH(0, 0, 300, 116);
      c.drawRect(
        skyRect,
        Paint()
          ..shader = ui.Gradient.linear(
            skyRect.topLeft,
            skyRect.bottomLeft,
            const [Color(0xff142038), Color(0xff243858), Color(0xff385070)],
          ),
      );
      c.drawCircle(
        const Offset(46, 52),
        18,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(46, 52),
            18,
            const [Color(0x44fff0c2), Color(0x00fff0c2)],
          ),
      );
      dot(c, 46, 52, 7.5, const Color(0xfffff2cc));
      dot(c, 49.5, 50.2, 6.4, const Color(0xff1c2d4b));
      for (final (sx, sy, sr) in const [
        (88.0, 42.0, .9),
        (198.0, 44.0, 1.0),
        (224.0, 52.0, .8),
        (252.0, 41.0, .95),
        (278.0, 54.0, .75),
        (18.0, 44.0, .8),
      ]) {
        dot(c, sx, sy, sr, const Color(0xd8fff5d8));
      }
    } else {
      box(c, 0, 0, 300, 210, 0, const Color(0xffcbe4e1));
      dot(c, 42, 54, 11, const Color(0xffffefb6));
      for (final x in [148.0, 236.0]) {
        oval(c, x, 52, 52, 9, const Color(0xfff2f7ee));
        oval(c, x + 10, 48, 26, 10, const Color(0xfff2f7ee));
      }
    }
    for (var i = 0; i < 11; i++) {
      oval(
        c,
        i * 29.0,
        84,
        47,
        26 + (i % 3) * 7.0,
        night ? const Color(0xff304843) : const Color(0xff9dc1a4),
      );
    }
    // Clock tower: body, brick courses, glass face and the dial.
    box(c, 118, 40, 64, 60, 2,
        night ? const Color(0xff6b6f76) : const Color(0xffe3d3b4));
    for (var y = 46.0; y < 96; y += 7) {
      line(c, 121, y, 179, y,
          night ? const Color(0xff595e66) : const Color(0xffd5c1a0), .9);
    }
    fill(
        c,
        Path()
          ..moveTo(112, 40)
          ..lineTo(150, 22)
          ..lineTo(188, 40)
          ..close(),
        night ? const Color(0xff374a50) : const Color(0xff6f8a80));
    box(c, 138, 46, 24, 24, 3,
        night ? const Color(0xff31454d) : const Color(0xff5c7a74));
    if (night) {
      oval(c, 150, 58, 30, 30, const Color(0x36ffe29c));
    }
    dot(c, 150, 58, 9,
        night ? const Color(0xffffe9b0) : const Color(0xfffff4d6));
    line(c, 150, 58, 150, 52, _ink, 1.4);
    line(c, 150, 58, 154, 60, _ink, 1.2);
    box(c, 146, 74, 8, 16, 2,
        night ? const Color(0xffd8b272) : const Color(0xff8b6f52));
    // Grass bank, kerb, then the track the runners use.
    box(c, 0, 100, 300, 16, 0,
        night ? const Color(0xff344b43) : const Color(0xffaecaa8));
    box(c, 0, 116, 300, 4, 0,
        night ? const Color(0xff7e8384) : const Color(0xffdcd8c6));
    box(c, 0, 120, 300, 42, 0,
        night ? const Color(0xff745250) : const Color(0xffc49a86));
    for (final y in [130.0, 146.0]) {
      line(c, 0, y, 300, y,
          night ? const Color(0xffd6cabf) : const Color(0xffe6dccf), 1.4);
    }
    for (var i = 0; i < 4; i++) {
      final x = 26.0 + i * 74;
      if (night) {
        line(c, x, 82, x, 114, const Color(0xff4c5c66), 1.6);
        c.drawCircle(
          Offset(x, 82),
          18,
          Paint()
            ..shader = ui.Gradient.radial(
              Offset(x, 82),
              18,
              const [Color(0x55ffe099), Color(0x00ffe099)],
            ),
        );
        dot(c, x, 82, 2.3, const Color(0xfffff2c6));
        oval(c, x, 134, 42, 12, const Color(0x22ffe099));
      } else {
        line(c, x, 106, x, 114, const Color(0xff8f8a78), 2);
        fill(
            c,
            Path()
              ..moveTo(x, 104)
              ..lineTo(x + 12, 107)
              ..lineTo(x, 110)
              ..close(),
            const Color(0xffd68b50));
      }
    }
  }
}
