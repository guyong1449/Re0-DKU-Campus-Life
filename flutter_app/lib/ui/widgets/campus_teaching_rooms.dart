part of 'campus_event_scene.dart';

// ── 背景 · 教室与授课空间 ──
// 英文：Classroom & lecture spaces.
// 绘制 setting：阶梯大教室、研讨教室、计算机机房、媒体/创作教室、教学实验室等授课类背景。
// 对照参考图库：reference_images/DKU/ 的 02 教学楼与教室、03 实验室与机房。
// 分工：只画教室家具与环境；人物动作由动作层绘制。

const _campusBlue = Color(0xff044384);
const _campusGreen = Color(0xff047444);

// Teaching spaces are drawn from the front of the room, so the lecturer and
// student can stay on the clear foreground floor through the whole lesson.
extension _TeachingRoom on _EventPainter {
  void _teachingRoom(Canvas c, CampusSetting room, double time) {
    const wall = Color(0xffe4e5de),
        ceiling = Color(0xfff3f4ee),
        steel = Color(0xff50616a),
        desk = Color(0xfff2f0e4),
        leg = Color(0xff889397),
        window = Color(0xffbbd9e0),
        navy = Color(0xff364f68),
        oak = Color(0xffbda080);
    final step = (time.clamp(0.0, .69) * 5.7).floor();
    final dark = room == CampusSetting.screeningRoom;
    void rect(double x, double y, double w, double h, Color color,
            [double r = 0]) =>
        box(c, x, y, w, h, r, color);
    void poly(List<Offset> points, Color color) =>
        fill(c, Path()..addPolygon(points, true), color);
    void label(String value, double x, double y, double size, Color color) {
      final text = TextPainter(
          text: TextSpan(
              text: value,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: size,
                fontWeight: FontWeight.w700,
                color: color,
              )),
          textDirection: TextDirection.ltr)
        ..layout();
      text.paint(c, Offset(x, y));
    }

    void pane(double x, double width) {
      rect(x, 44, width, 55, window);
      for (int i = 0; i < 5; i++) {
        final xx = x + width * (i + .5) / 5;
        oval(c, xx, 84, width / 4, 11, const Color(0xffa3bba8));
        rect(x + width * i / 5, 44, 1.6, 55, ceiling);
      }
      rect(x, 72, width, 1.3, ceiling);
      rect(x, 99, width, 2, leg);
    }

    void monitors(double x, double y, double w, {bool editing = false}) {
      final h = w * .58;
      rect(x, y, w, h, steel, 1);
      rect(x + 1.4, y + 1.4, w - 2.8, h - 3,
          editing ? const Color(0xff596884) : const Color(0xffb6d6dd));
      for (var i = 0; i < 3; i++) {
        rect(x + 3, y + h * .4 + i * 2, w * (.20 + i * .085), .9,
            editing ? const Color(0xffe6ba89) : navy);
      }
      rect(x + w * .45, y + h, w * .10, 2.5, leg);
      rect(x + w * .29, y + h + 2, w * .42, 1.5, steel);
    }

    void table(double x, double y, double w, {Color color = desk}) {
      rect(x, y, w, 3.5, color, 1);
      rect(x, y + 3, w, 1.1, leg);
      for (final xx in [x + 3, x + w - 5]) {
        rect(xx, y + 4, 1.7, 8, leg);
      }
    }

    void chair(double x, double y, Color tone) {
      rect(x, y, 11, 7, tone, 2);
      rect(x + 1, y + 7, 11, 2.6, steel, 1);
      rect(x + 2, y + 9, 1.2, 4, leg);
      rect(x + 9, y + 9, 1.2, 4, leg);
    }

    void slide(double x, double y, double w, double h, {bool second = false}) {
      rect(x - 1, y - 2, w + 2, 2, steel, 1);
      rect(x, y, w, h, dark ? steel : ceiling);
      rect(x, y + h, w, 1.5, leg);
      c.save();
      c.translate(x + 3, y + 1.7);
      c.scale((w - 6) / 100, (h - 3) / 45);
      final subject = id.split(':').last;
      rect(0, 0, 100, 6, _campusBlue);
      rect(0, 6, 100, 1.8, const Color(0xff80b78c));
      label(
          subject.length <= 9 && id.startsWith('classroom:') ? subject : 'DKU',
          3,
          .25,
          5,
          Colors.white);
      if (subject == 'CS208') {
        // The spout rotates around the bowl; the specular highlight stays with the light.
        final rot = math.cos(time * math.pi * 2);
        rect(1, 9, 98, 34, const Color(0xffdae4e6));
        oval(c, 50, 37, 41, 3.5, const Color(0xffb6c9c9));
        outline(
            c,
            Path()
              ..addOval(Rect.fromCenter(
                  center: Offset(50 - 15 * rot, 25), width: 9, height: 10)),
            navy,
            2.3);
        poly([
          Offset(50 + 10 * rot, 24),
          Offset(50 + 22 * rot, 16),
          Offset(50 + 24 * rot, 16),
          Offset(50 + 15 * rot, 31)
        ], _campusGreen);
        oval(c, 50, 27, 28, 16, _campusGreen);
        oval(c, 50, 20, 16, 3.5, navy);
        dot(c, 50, 18, 2, navy);
        oval(c, 44, 24, 4, 2.5, const Color(0xffb8d7bd));
      } else if (subject == 'CS201' || subject == 'CS306') {
        final cpu = subject == 'CS306';
        label(cpu ? 'ROUND ROBIN' : 'FIFO', 5, 10, 5.8, navy);
        for (var i = 0; i < 3; i++) {
          final n = (i + step) % 3;
          rect(9 + i * 29, 18, 22, 13,
              [navy, _campusGreen, const Color(0xff7298a5)][n], 1);
          label(cpu ? 'P${n + 1}' : ['A', 'B', 'C'][n], 16 + i * 29, 21, 6.2,
              ceiling);
        }
        for (var i = 0; i <= step; i++) {
          rect(9 + i * 15, 35, 13, 4, [navy, _campusGreen, leg][i % 3]);
        }
      } else if (subject == 'MATH101' || subject == 'PHYS121') {
        line(c, 8, 38, 92, 38, leg, 1);
        line(c, 12, 41, 12, 10, leg, 1);
        final curve = Path()..moveTo(14, 36);
        if (subject == 'MATH101') {
          curve.cubicTo(32, 37, 50, 30, 84, 13);
        } else {
          curve.quadraticBezierTo(50, -6, 86, 36);
        }
        outline(c, curve, _campusBlue, 1.5);
        final x = 24 + step * 14.0;
        final u = (x - 14) / 72;
        final y =
            subject == 'MATH101' ? 36 - 23 * u * u : 36 - 84 * u * (1 - u);
        dot(c, x, y, 2, _campusGreen);
        line(c, x, y, x + 9, y - 3, _campusGreen, 1.2);
      } else if (subject == 'ARHU101' ||
          subject.startsWith('WOC') ||
          subject.startsWith('EAP') ||
          subject == 'IS205') {
        for (var side = 0; side < 2; side++) {
          rect(4 + side * 49, 10, 43, 33, const Color(0xffe0e6dc));
          label(side == 0 ? 'A' : 'B', 7 + side * 49, 12, 5.5, navy);
          for (var i = 0; i < 4; i++) {
            rect(
                8 + side * 49, 20 + i * 5, 29 - (i + side) % 3 * 5, 1.3, steel);
          }
          rect(7 + side * 49, 22 + step % 4 * 5, 14 + side * 5, 1.4,
              _campusGreen);
        }
      } else if (dark || room == CampusSetting.mediaClass) {
        rect(0, 8, 100, 37, const Color(0xff4a586a));
        rect(12, 10, 76, 28, const Color(0xffadced2));
        poly([
          const Offset(12, 34),
          const Offset(38, 18),
          const Offset(58, 31),
          const Offset(73, 22),
          const Offset(88, 34),
          const Offset(88, 38),
          const Offset(12, 38)
        ], const Color(0xff70928e));
        dot(c, 62 + step * 3, 17, 3.3, const Color(0xfff2d593));
        rect(13, 41, 74, 1.3, leg);
        rect(13, 40, 15 + step * 14, 2, _campusGreen);
      } else if (subject == 'CS101') {
        rect(1, 10, 61, 32, const Color(0xffe6edf0));
        for (var i = 0; i < 4; i++) {
          rect(2, 12 + i * 7, 2, 5, i == 2 ? _campusGreen : leg);
          label(
              [
                'total = 0',
                'for i in range(4):',
                '  total += i',
                'print(total)'
              ][i],
              7,
              11 + i * 7,
              5.4,
              navy);
        }
        rect(67, 12, 32, 27, const Color(0xffdce9db));
        label('TOTAL', 70, 14, 5.5, _campusGreen);
        label(['0', '1', '3', '6'][step], 78, 21, 12, navy);
      } else if (room == CampusSetting.hybridForum && second) {
        for (var i = 0; i < 3; i++) {
          rect(2 + i * 33, 12, 29, 23,
              [window, const Color(0xffdccfc5), const Color(0xffcfdbc9)][i], 1);
          dot(c, 16 + i * 33, 20, 3.1, steel);
          oval(c, 16 + i * 33, 27, 12, 7, navy);
          rect(5 + i * 33, 38, i == step % 3 ? 22 : 9, 1.5,
              i == step % 3 ? _campusGreen : leg);
        }
      } else if (subject.startsWith('MATH') ||
          subject.startsWith('STAT') ||
          room == CampusSetting.tieredHall ||
          room == CampusSetting.computerClass) {
        line(c, 10, 38, 90, 38, leg, 1);
        line(c, 10, 38, 10, 11, leg, 1);
        for (var i = 0; i < 7; i++) {
          final h = 5.0 + (i * (step + 2) % 6) * 3;
          rect(16 + i * 10, 38 - h, 6, h,
              i == step + 1 ? _campusGreen : const Color(0xff7699b3));
        }
      } else {
        for (var i = 0; i < 3; i++) {
          rect(6, 13 + i * 9, 59 - i * 8, 1.8, navy);
          rect(6, 16 + i * 9, 39 + i * 5, 1, leg);
        }
        rect(71, 13, 22, 22, const Color(0xffc3d9cf));
        line(c, 73, 32, 90, 18, _campusGreen, 1.4);
        rect(5, 16 + step % 3 * 9, 28, 1.5, const Color(0xff86ad54));
      }
      c.restore();
    }

    rect(0, 34, 300, 73, dark ? const Color(0xff565d68) : wall);
    rect(0, 34, 300, 8, dark ? steel : ceiling);
    for (final x in [8.0, 70.0, 200.0, 262.0]) {
      rect(x, 36, 28, 1.9, dark ? leg : Colors.white);
    }
    rect(0, 105, 300, 57,
        dark ? const Color(0xff8f8782) : const Color(0xffbbbab0));
    rect(0, 104, 300, 1.7, leg);
    if (room == CampusSetting.tieredHall) {
      // Reference 04: paneled off-white walls, gray carpet, oak tiered benches
      // rising toward the back, with a lecturer podium at the front-left.
      for (final px in [52.0, 120.0, 180.0, 248.0]) {
        rect(px, 38, 1.4, 66, const Color(0xffd3d1c6));
      }
      // 吊顶线性灯带（对照 02-04 阶梯大教室）。
      for (final lx in [36.0, 108.0, 180.0, 250.0]) {
        rect(lx, 37, 34, 2.2, Colors.white);
      }
      // Central projection screen keeps the lecture slide content.
      slide(98, 46, 104, 38);
      // Center aisle stays clear for the foreground players.
      rect(104, 88, 92, 54, const Color(0xffaaa99f));
      line(c, 104, 88, 104, 140, const Color(0xffc9c7bc), 1);
      line(c, 196, 88, 196, 140, const Color(0xffc9c7bc), 1);
      // Three stepped rows; the back row sits higher on the canvas.
      const mesh = Color(0xff68767e), seat = Color(0xff3f6188);
      for (var i = 0; i < 3; i++) {
        final dy = 77 + i * 10.0;
        for (final bx in [8.0, 202.0]) {
          rect(bx, dy, 90, 4.5, oak, 1);
          rect(bx, dy + 4.5, 90, 2.2, const Color(0xff9c7f61));
          for (final cx in [bx + 12.0, bx + 56.0]) {
            rect(cx, dy - 2.6, 11, 6, mesh, 1.5);
            rect(cx - .5, dy + 1.2, 12, 2.6, seat, 1);
          }
        }
      }
      // Lecturer podium standing on the carpet, monitor and mic on top.
      oval(c, 33, 126, 36, 5, const Color(0x32776248));
      rect(16, 101, 34, 3, desk, 1);
      rect(18, 104, 30, 21, oak, 1);
      rect(21, 108, 24, 17, const Color(0xffa8875f));
      rect(26, 93, 14, 9, steel, 1);
      rect(27.5, 94.5, 11, 6, const Color(0xffb6d6dd));
      rect(31, 102, 4, 2, leg);
      line(c, 40, 101, 44, 93, steel, 1.3);
      dot(c, 44, 93, 1.5, steel);
    } else if (room == CampusSetting.seminarRoom ||
        room == CampusSetting.hybridForum) {
      final hybrid = room == CampusSetting.hybridForum;
      pane(246, 50);
      // Reference 02/08: large whiteboard on the left of the back wall.
      rect(10, 47, 62, 27, steel, 1);
      rect(12.5, 49.5, 57, 22, const Color(0xfff7f8f4));
      rect(10, 75, 62, 1.6, leg);
      line(c, 17, 56, 58, 56, const Color(0xff9fb3ad), .9);
      line(c, 17, 61, 49, 61, const Color(0xff9fb3ad), .9);
      line(c, 17, 66, 54, 66, _campusGreen, .9);
      dot(c, 62, 53, 1.6, const Color(0xffd5a75f));
      // Projection screen / TV at center; hybrid forum keeps a second screen.
      if (hybrid) {
        slide(79, 47, 60, 33);
        slide(148, 47, 60, 33, second: true);
      } else {
        slide(106, 47, 92, 33);
      }
      // Midground conference table with gray mesh chairs on both sides.
      rect(28, 90, 244, 4, desk, 1);
      rect(28, 94, 244, 1.4, leg);
      rect(32, 95.5, 3, 8, leg);
      rect(265, 95.5, 3, 8, leg);
      const mesh = Color(0xff68767e), seat = Color(0xff3f6188);
      for (final cx in [36.0, 64.0, 200.0, 224.0]) {
        rect(cx, 84, 11, 6, mesh, 1.5);
        rect(cx - .5, 87.8, 12, 2.6, seat, 1);
      }
      // 右侧磨砂玻璃砖分格与桌面水杯（对照 02-08 研讨会议室）。
      for (var bx = 252.0; bx < 296; bx += 10) {
        line(c, bx, 44, bx, 99, ceiling, .8);
      }
      for (var by = 52.0; by < 99; by += 11) {
        line(c, 246, by, 296, by, ceiling, .8);
      }
      dot(c, 120, 88, 2.4, const Color(0xff7fb6c9));
      dot(c, 180, 88, 2.4, const Color(0xff7fb6c9));
      if (hybrid) {
        rect(139, 44, 11, 3, steel, 1);
        dot(c, 144.5, 45.5, 1.2, _campusBlue);
      }
    } else if (room == CampusSetting.mediaClass ||
        room == CampusSetting.computerClass) {
      pane(234, 66);
      slide(67, 47, 108, 39);
      for (final x in [8.0, 52.0, 167.0, 213.0, 256.0]) {
        table(x, 100, 38);
        monitors(x + 7, 85, 22, editing: room == CampusSetting.mediaClass);
        chair(x + 11, 101, room == CampusSetting.mediaClass ? steel : navy);
      }
      if (room == CampusSetting.mediaClass) {
        rect(4, 53, 45, 27, steel, 1);
        for (var i = 0; i < 9; i++) {
          rect(6 + i * 4.6, 55, 1.4, 23, leg);
        }
      }
    } else if (dark) {
      slide(61, 45, 149, 48);
      for (final xx in [19.0, 255.0]) {
        rect(xx, 56, 15, 28, steel, 2);
        dot(c, xx + 7, 73, 4.1, navy);
      }
      for (var i = 0; i < 9; i++) {
        chair(8 + i * 33.0, 99, const Color(0xffbcac94));
      }
    } else {
      pane(0, 65);
      slide(80, 46, 117, 44);
      for (final x in [12.0, 160.0]) {
        table(x, 98, 56);
        chair(x + 8, 100, navy);
        chair(x + 32, 100, navy);
      }
    }
    // The projector is suspended from the ceiling. Its lens points at the screen.
    final projectorX = room == CampusSetting.hybridForum ? 211.0 : 64.0;
    rect(projectorX + 5, 34, 1.8, 7, leg);
    rect(projectorX, 40, 13, 5.5, steel, 1.6);
    dot(c, projectorX + 11, 42.8, 1.7, const Color(0xffd9e8c5));
    // AV console to the side of the presenter with keyboard and display on top.
    rect(235, 100, 34, 20, oak, 1);
    rect(233, 98, 38, 3, desk, 1);
    rect(239, 104, 25, 12, _campusBlue, 1);
    rect(239, 116, 25, 2, _campusGreen);
    monitors(242, 84, 18);
    rect(254, 96.5, 10, 1.2, steel);
  }
}
