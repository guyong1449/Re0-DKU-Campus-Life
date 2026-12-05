part of 'campus_event_scene.dart';

// ── 背景 · 教室与授课空间 ──
// 英文：Classroom & lecture spaces.
// 绘制 setting：阶梯大教室、研讨教室、计算机机房、媒体/创作教室、教学实验室等授课类背景。
// 对照参考图库：reference_images/DKU/ 的 02 教学楼与教室、03 实验室与机房。
// 分工：只画教室家具与环境；人物动作由动作层绘制。

const _campusBlue = Color(0xff044384);
const _campusGreen = Color(0xff047444);
const _roomWall = Color(0xffe4e5de);
const _roomCeiling = Color(0xfff3f4ee);
const _roomSteel = Color(0xff50616a);
const _roomDesk = Color(0xfff2f0e4);
const _roomLeg = Color(0xff889397);
const _roomWindow = Color(0xffbbd9e0);
const _roomNavy = Color(0xff364f68);
const _roomOak = Color(0xffbda080);

extension _SceneCanvasHelpers on _CampusBrushes {
  void _sceneText(
    Canvas c,
    String value,
    double x,
    double y,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w700,
  }) {
    final text = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(c, Offset(x, y));
    text.dispose();
  }

  void _meshChair(Canvas c, double x, double y) {
    box(c, x, y, 11, 6, 1.5, const Color(0xff68767e));
    box(c, x - .5, y + 3.8, 12, 2.6, 1, const Color(0xff3f6188));
  }
}

// Teaching spaces are drawn from the front of the room, so the lecturer and
// student can stay on the clear foreground floor through the whole lesson.
extension _TeachingRoom on _EventPainter {
  void _roomPane(Canvas c, double x, double width) {
    box(c, x, 44, width, 55, 0, _roomWindow);
    for (int i = 0; i < 5; i++) {
      final xx = x + width * (i + .5) / 5;
      oval(c, xx, 84, width / 4, 11, const Color(0xffa3bba8));
      box(c, x + width * i / 5, 44, 1.6, 55, 0, _roomCeiling);
    }
    box(c, x, 72, width, 1.3, 0, _roomCeiling);
    box(c, x, 99, width, 2, 0, _roomLeg);
  }

  void _deskMonitors(Canvas c, double x, double y, double w,
      {bool editing = false}) {
    final h = w * .58;
    box(c, x, y, w, h, 1, _roomSteel);
    box(
      c,
      x + 1.4,
      y + 1.4,
      w - 2.8,
      h - 3,
      0,
      editing ? const Color(0xff596884) : const Color(0xffb6d6dd),
    );
    for (var i = 0; i < 3; i++) {
      box(
        c,
        x + 3,
        y + h * .4 + i * 2,
        w * (.20 + i * .085),
        .9,
        0,
        editing ? const Color(0xffe6ba89) : _roomNavy,
      );
    }
    box(c, x + w * .45, y + h, w * .10, 2.5, 0, _roomLeg);
    box(c, x + w * .29, y + h + 2, w * .42, 1.5, 0, _roomSteel);
  }

  void _roomTable(Canvas c, double x, double y, double w) {
    box(c, x, y, w, 3.5, 1, _roomDesk);
    box(c, x, y + 3, w, 1.1, 0, _roomLeg);
    for (final xx in [x + 3, x + w - 5]) {
      box(c, xx, y + 4, 1.7, 8, 0, _roomLeg);
    }
  }

  void _roomChair(Canvas c, double x, double y, Color tone) {
    box(c, x, y, 11, 7, 2, tone);
    box(c, x + 1, y + 7, 11, 2.6, 1, _roomSteel);
    box(c, x + 2, y + 9, 1.2, 4, 0, _roomLeg);
    box(c, x + 9, y + 9, 1.2, 4, 0, _roomLeg);
  }

  void _lectureSlide(
    Canvas c,
    CampusSetting room,
    double time,
    double x,
    double y,
    double w,
    double h, {
    bool second = false,
  }) {
    final step = (time.clamp(0.0, .69) * 5.7).floor();
    final dark = room == CampusSetting.screeningRoom;
    box(c, x - 1, y - 2, w + 2, 2, 1, _roomSteel);
    box(c, x, y, w, h, 0, dark ? _roomSteel : _roomCeiling);
    box(c, x, y + h, w, 1.5, 0, _roomLeg);
    c.save();
    c.translate(x + 3, y + 1.7);
    c.scale((w - 6) / 100, (h - 3) / 45);
    final subject = id.split(':').last;
    box(c, 0, 0, 100, 6, 0, _campusBlue);
    box(c, 0, 6, 100, 1.8, 0, const Color(0xff80b78c));
    _sceneText(
      c,
      subject.length <= 9 && id.startsWith('classroom:') ? subject : 'DKU',
      3,
      .25,
      5,
      Colors.white,
    );
    if (subject == 'CS208') {
      // The spout rotates around the bowl; the specular highlight stays with the light.
      final rot = math.cos(time * math.pi * 2);
      box(c, 1, 9, 98, 34, 0, const Color(0xffdae4e6));
      oval(c, 50, 37, 41, 3.5, const Color(0xffb6c9c9));
      outline(
        c,
        Path()
          ..addOval(Rect.fromCenter(
              center: Offset(50 - 15 * rot, 25), width: 9, height: 10)),
        _roomNavy,
        2.3,
      );
      fill(
        c,
        Path()
          ..addPolygon([
            Offset(50 + 10 * rot, 24),
            Offset(50 + 22 * rot, 16),
            Offset(50 + 24 * rot, 16),
            Offset(50 + 15 * rot, 31)
          ], true),
        _campusGreen,
      );
      oval(c, 50, 27, 28, 16, _campusGreen);
      oval(c, 50, 20, 16, 3.5, _roomNavy);
      dot(c, 50, 18, 2, _roomNavy);
      oval(c, 44, 24, 4, 2.5, const Color(0xffb8d7bd));
    } else if (subject == 'CS201' || subject == 'CS306') {
      final cpu = subject == 'CS306';
      _sceneText(c, cpu ? 'ROUND ROBIN' : 'FIFO', 5, 10, 5.8, _roomNavy);
      for (var i = 0; i < 3; i++) {
        final n = (i + step) % 3;
        box(
          c,
          9 + i * 29,
          18,
          22,
          13,
          1,
          [_roomNavy, _campusGreen, const Color(0xff7298a5)][n],
        );
        _sceneText(c, cpu ? 'P${n + 1}' : ['A', 'B', 'C'][n], 16 + i * 29, 21,
            6.2, _roomCeiling);
      }
      for (var i = 0; i <= step; i++) {
        box(c, 9 + i * 15, 35, 13, 4, 0,
            [_roomNavy, _campusGreen, _roomLeg][i % 3]);
      }
    } else if (subject == 'MATH101' || subject == 'PHYS121') {
      line(c, 8, 38, 92, 38, _roomLeg, 1);
      line(c, 12, 41, 12, 10, _roomLeg, 1);
      final curve = Path()..moveTo(14, 36);
      if (subject == 'MATH101') {
        curve.cubicTo(32, 37, 50, 30, 84, 13);
      } else {
        curve.quadraticBezierTo(50, -6, 86, 36);
      }
      outline(c, curve, _campusBlue, 1.5);
      final dotX = 24 + step * 14.0;
      final u = (dotX - 14) / 72;
      final dotY =
          subject == 'MATH101' ? 36 - 23 * u * u : 36 - 84 * u * (1 - u);
      dot(c, dotX, dotY, 2, _campusGreen);
      line(c, dotX, dotY, dotX + 9, dotY - 3, _campusGreen, 1.2);
    } else if (subject == 'ARHU101' ||
        subject.startsWith('WOC') ||
        subject.startsWith('EAP') ||
        subject == 'IS205') {
      for (var side = 0; side < 2; side++) {
        box(c, 4 + side * 49, 10, 43, 33, 0, const Color(0xffe0e6dc));
        _sceneText(c, side == 0 ? 'A' : 'B', 7 + side * 49, 12, 5.5, _roomNavy);
        for (var i = 0; i < 4; i++) {
          box(c, 8 + side * 49, 20 + i * 5, 29 - (i + side) % 3 * 5, 1.3, 0,
              _roomSteel);
        }
        box(c, 7 + side * 49, 22 + step % 4 * 5, 14 + side * 5, 1.4, 0,
            _campusGreen);
      }
    } else if (dark || room == CampusSetting.mediaClass) {
      box(c, 0, 8, 100, 37, 0, const Color(0xff4a586a));
      box(c, 12, 10, 76, 28, 0, const Color(0xffadced2));
      fill(
        c,
        Path()
          ..addPolygon(const [
            Offset(12, 34),
            Offset(38, 18),
            Offset(58, 31),
            Offset(73, 22),
            Offset(88, 34),
            Offset(88, 38),
            Offset(12, 38)
          ], true),
        const Color(0xff70928e),
      );
      dot(c, 62 + step * 3, 17, 3.3, const Color(0xfff2d593));
      box(c, 13, 41, 74, 1.3, 0, _roomLeg);
      box(c, 13, 40, 15 + step * 14, 2, 0, _campusGreen);
    } else if (subject == 'CS101') {
      box(c, 1, 10, 61, 32, 0, const Color(0xffe6edf0));
      for (var i = 0; i < 4; i++) {
        box(c, 2, 12 + i * 7, 2, 5, 0, i == 2 ? _campusGreen : _roomLeg);
        _sceneText(
          c,
          [
            'total = 0',
            'for i in range(4):',
            '  total += i',
            'print(total)'
          ][i],
          7,
          11 + i * 7,
          5.4,
          _roomNavy,
        );
      }
      box(c, 67, 12, 32, 27, 0, const Color(0xffdce9db));
      _sceneText(c, 'TOTAL', 70, 14, 5.5, _campusGreen);
      _sceneText(c, ['0', '1', '3', '6'][step], 78, 21, 12, _roomNavy);
    } else if (room == CampusSetting.hybridForum && second) {
      for (var i = 0; i < 3; i++) {
        box(
          c,
          2 + i * 33,
          12,
          29,
          23,
          1,
          [_roomWindow, const Color(0xffdccfc5), const Color(0xffcfdbc9)][i],
        );
        dot(c, 16 + i * 33, 20, 3.1, _roomSteel);
        oval(c, 16 + i * 33, 27, 12, 7, _roomNavy);
        box(c, 5 + i * 33, 38, i == step % 3 ? 22 : 9, 1.5, 0,
            i == step % 3 ? _campusGreen : _roomLeg);
      }
    } else if (subject.startsWith('MATH') ||
        subject.startsWith('STAT') ||
        room == CampusSetting.tieredHall ||
        room == CampusSetting.computerClass) {
      line(c, 10, 38, 90, 38, _roomLeg, 1);
      line(c, 10, 38, 10, 11, _roomLeg, 1);
      for (var i = 0; i < 7; i++) {
        final barH = 5.0 + (i * (step + 2) % 6) * 3;
        box(c, 16 + i * 10, 38 - barH, 6, barH, 0,
            i == step + 1 ? _campusGreen : const Color(0xff7699b3));
      }
    } else {
      for (var i = 0; i < 3; i++) {
        box(c, 6, 13 + i * 9, 59 - i * 8, 1.8, 0, _roomNavy);
        box(c, 6, 16 + i * 9, 39 + i * 5, 1, 0, _roomLeg);
      }
      box(c, 71, 13, 22, 22, 0, const Color(0xffc3d9cf));
      line(c, 73, 32, 90, 18, _campusGreen, 1.4);
      box(c, 5, 16 + step % 3 * 9, 28, 1.5, 0, const Color(0xff86ad54));
    }
    c.restore();
  }

  void _teachingRoom(Canvas c, CampusSetting room, double time) {
    final dark = room == CampusSetting.screeningRoom;
    box(c, 0, 34, 300, 73, 0, dark ? const Color(0xff565d68) : _roomWall);
    box(c, 0, 34, 300, 8, 0, dark ? _roomSteel : _roomCeiling);
    for (final x in [8.0, 70.0, 200.0, 262.0]) {
      box(c, x, 36, 28, 1.9, 0, dark ? _roomLeg : Colors.white);
    }
    box(c, 0, 105, 300, 57, 0,
        dark ? const Color(0xff8f8782) : const Color(0xffbbbab0));
    box(c, 0, 104, 300, 1.7, 0, _roomLeg);
    if (room == CampusSetting.tieredHall) {
      // Reference 04: paneled off-white walls, gray carpet, oak tiered benches
      // rising toward the back, with a lecturer podium at the front-left.
      for (final px in [52.0, 120.0, 180.0, 248.0]) {
        box(c, px, 38, 1.4, 66, 0, const Color(0xffd3d1c6));
      }
      // 吊顶线性灯带（对照 02-04 阶梯大教室）。
      for (final lx in [36.0, 108.0, 180.0, 250.0]) {
        box(c, lx, 37, 34, 2.2, 0, Colors.white);
      }
      // Central projection screen keeps the lecture slide content.
      _lectureSlide(c, room, time, 98, 46, 104, 38);
      // Center aisle stays clear for the foreground players.
      box(c, 104, 88, 92, 54, 0, const Color(0xffaaa99f));
      line(c, 104, 88, 104, 140, const Color(0xffc9c7bc), 1);
      line(c, 196, 88, 196, 140, const Color(0xffc9c7bc), 1);
      // Three stepped rows; the back row sits higher on the canvas.
      for (var i = 0; i < 3; i++) {
        final dy = 77 + i * 10.0;
        for (final bx in [8.0, 202.0]) {
          box(c, bx, dy, 90, 4.5, 1, _roomOak);
          box(c, bx, dy + 4.5, 90, 2.2, 0, const Color(0xff9c7f61));
          for (final cx in [bx + 12.0, bx + 56.0]) {
            _meshChair(c, cx, dy - 2.6);
          }
        }
      }
      // Lecturer podium standing on the carpet, monitor and mic on top.
      oval(c, 33, 126, 36, 5, const Color(0x32776248));
      box(c, 16, 101, 34, 3, 1, _roomDesk);
      box(c, 18, 104, 30, 21, 1, _roomOak);
      box(c, 21, 108, 24, 17, 0, const Color(0xffa8875f));
      box(c, 26, 93, 14, 9, 1, _roomSteel);
      box(c, 27.5, 94.5, 11, 6, 0, const Color(0xffb6d6dd));
      box(c, 31, 102, 4, 2, 0, _roomLeg);
      line(c, 40, 101, 44, 93, _roomSteel, 1.3);
      dot(c, 44, 93, 1.5, _roomSteel);
    } else if (room == CampusSetting.seminarRoom ||
        room == CampusSetting.hybridForum) {
      final hybrid = room == CampusSetting.hybridForum;
      _roomPane(c, 246, 50);
      // Reference 02/08: large whiteboard on the left of the back wall.
      box(c, 10, 47, 62, 27, 1, _roomSteel);
      box(c, 12.5, 49.5, 57, 22, 0, const Color(0xfff7f8f4));
      box(c, 10, 75, 62, 1.6, 0, _roomLeg);
      line(c, 17, 56, 58, 56, const Color(0xff9fb3ad), .9);
      line(c, 17, 61, 49, 61, const Color(0xff9fb3ad), .9);
      line(c, 17, 66, 54, 66, _campusGreen, .9);
      dot(c, 62, 53, 1.6, const Color(0xffd5a75f));
      // Projection screen / TV at center; hybrid forum keeps a second screen.
      if (hybrid) {
        _lectureSlide(c, room, time, 79, 47, 60, 33);
        _lectureSlide(c, room, time, 148, 47, 60, 33, second: true);
      } else {
        _lectureSlide(c, room, time, 106, 47, 92, 33);
      }
      // Midground conference table with gray mesh chairs on both sides.
      box(c, 28, 90, 244, 4, 1, _roomDesk);
      box(c, 28, 94, 244, 1.4, 0, _roomLeg);
      box(c, 32, 95.5, 3, 8, 0, _roomLeg);
      box(c, 265, 95.5, 3, 8, 0, _roomLeg);
      for (final cx in [36.0, 64.0, 200.0, 224.0]) {
        _meshChair(c, cx, 84);
      }
      // 右侧磨砂玻璃砖分格与桌面水杯（对照 02-08 研讨会议室）。
      for (var bx = 252.0; bx < 296; bx += 10) {
        line(c, bx, 44, bx, 99, _roomCeiling, .8);
      }
      for (var by = 52.0; by < 99; by += 11) {
        line(c, 246, by, 296, by, _roomCeiling, .8);
      }
      dot(c, 120, 88, 2.4, const Color(0xff7fb6c9));
      dot(c, 180, 88, 2.4, const Color(0xff7fb6c9));
      if (hybrid) {
        box(c, 139, 44, 11, 3, 1, _roomSteel);
        dot(c, 144.5, 45.5, 1.2, _campusBlue);
      }
    } else if (room == CampusSetting.mediaClass ||
        room == CampusSetting.computerClass) {
      _roomPane(c, 234, 66);
      _lectureSlide(c, room, time, 67, 47, 108, 39);
      for (final x in [8.0, 52.0, 167.0, 213.0, 256.0]) {
        _roomTable(c, x, 100, 38);
        _deskMonitors(c, x + 7, 85, 22,
            editing: room == CampusSetting.mediaClass);
        _roomChair(c, x + 11, 101,
            room == CampusSetting.mediaClass ? _roomSteel : _roomNavy);
      }
      if (room == CampusSetting.mediaClass) {
        box(c, 4, 53, 45, 27, 1, _roomSteel);
        for (var i = 0; i < 9; i++) {
          box(c, 6 + i * 4.6, 55, 1.4, 23, 0, _roomLeg);
        }
      }
    } else if (dark) {
      _lectureSlide(c, room, time, 61, 45, 149, 48);
      for (final xx in [19.0, 255.0]) {
        box(c, xx, 56, 15, 28, 2, _roomSteel);
        dot(c, xx + 7, 73, 4.1, _roomNavy);
      }
      for (var i = 0; i < 9; i++) {
        _roomChair(c, 8 + i * 33.0, 99, const Color(0xffbcac94));
      }
    } else {
      _roomPane(c, 0, 65);
      _lectureSlide(c, room, time, 80, 46, 117, 44);
      for (final x in [12.0, 160.0]) {
        _roomTable(c, x, 98, 56);
        _roomChair(c, x + 8, 100, _roomNavy);
        _roomChair(c, x + 32, 100, _roomNavy);
      }
    }
    // The projector is suspended from the ceiling. Its lens points at the screen.
    final projectorX = room == CampusSetting.hybridForum ? 211.0 : 64.0;
    box(c, projectorX + 5, 34, 1.8, 7, 0, _roomLeg);
    box(c, projectorX, 40, 13, 5.5, 1.6, _roomSteel);
    dot(c, projectorX + 11, 42.8, 1.7, const Color(0xffd9e8c5));
    // AV console to the side of the presenter with keyboard and display on top.
    box(c, 235, 100, 34, 20, 1, _roomOak);
    box(c, 233, 98, 38, 3, 1, _roomDesk);
    box(c, 239, 104, 25, 12, 1, _campusBlue);
    box(c, 239, 116, 25, 2, 0, _campusGreen);
    _deskMonitors(c, 242, 84, 18);
    box(c, 254, 96.5, 10, 1.2, 0, _roomSteel);
  }
}
