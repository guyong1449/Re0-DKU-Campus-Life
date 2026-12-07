part of 'campus_event_scene.dart';

// ── 背景 · 教室与授课空间 ──
// 英文：Classroom & lecture spaces.
// 绘制 setting：阶梯大教室、研讨教室、计算机机房、媒体/创作教室、教学实验室等授课类背景。
// 对照参考图库：reference_images/DKU/ 的 02 教学楼与教室、03 实验室与机房。
// 分工：只画教室家具与环境；人物动作由动作层绘制。

const _campusBlue = Color(0xff355c7d);
const _campusGreen = Color(0xff3e735c);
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
  // Dedicated laboratory backdrops. Keep the diagnostic screens and the
  // foreground lesson table out of these methods so each lab reads at a glance.
  void _biologyLab(Canvas c, double time) {
    box(c, 0, 34, 300, 71, 0, const Color(0xffdce8e2));
    box(c, 0, 105, 300, 57, 0, const Color(0xff949d94));
    box(c, 12, 43, 78, 41, 1, const Color(0xff829a91));
    box(c, 14, 45, 74, 37, 0, const Color(0xffc8e0dc));
    line(c, 51, 45, 51, 82, Colors.white, 1.2);
    line(c, 14, 64, 88, 64, Colors.white, 1.2);
    for (final x in [20.0, 62.0]) {
      box(c, x, 90, 38, 12, 1, const Color(0xff66847b));
      box(c, x + 2, 87, 34, 3, 1, const Color(0xfff0eee0));
    }
    // Wall-side base cabinets reach the floor and support the lab equipment.
    const counterY = 88.0;
    const cabinetBottom = 111.0;
    oval(c, 196, cabinetBottom, 199, 3, const Color(0x2963625a));
    box(c, 99, counterY + 3, 196, cabinetBottom - counterY - 3,
        1, const Color(0xffd7d7cc));
    box(c, 96, counterY, 202, 4, 1, const Color(0xff777e78));
    for (final x in [103.0, 150.0, 197.0, 244.0]) {
      box(c, x, 93, 43, 15, .8, const Color(0xffe6e6dc));
      line(c, x + 16, 98, x + 27, 98, const Color(0xff88908a), 1);
    }
    // Compound microscope with eyepiece, objective turret and stage.
    box(c, 105, 89, 46, 3, 1, const Color(0xffeee9d8));
    line(c, 124, 88, 125, 71, _roomSteel, 3.2);
    line(c, 125, 71, 113, 59, _roomSteel, 3.2);
    line(c, 113, 59, 109, 53, const Color(0xff344a50), 4.2);
    line(c, 109, 53, 105, 48, const Color(0xff344a50), 2.4);
    line(c, 116, 64, 124, 66, _roomNavy, 2);
    box(c, 119, 66, 12, 2, 1, const Color(0xffd7b969));
    oval(c, 125, 71, 17, 7, _roomSteel);
    box(c, 117, 76, 16, 2, 1, _roomNavy);
    box(c, 121, 80, 8, 2, 1, const Color(0xfff6f1dc));
    oval(c, 124, 85, 5, 2, const Color(0xff8bd1d2));
    // Tube rack and culture dish make this a wet lab, not a generic classroom.
    box(c, 163, 90, 39, 4, 1, const Color(0xffeee9d8));
    for (var i = 0; i < 4; i++) {
      final x = 168 + i * 8.0;
      box(c, x, 75, 4, 14, 1, const Color(0xffb8d9d8));
      oval(c, x + 2, 75, 4, 3, const Color(0xfff5f3e9));
      box(c, x + 1, 83, 2, 5, 1, i == 2 ? const Color(0xffbc8080) : const Color(0xffd7b969));
    }
    oval(c, 224, 91, 27, 8, const Color(0xff617b74));
    oval(c, 224, 89, 23, 6, const Color(0xffd9ece0));
    oval(c, 224 + math.sin(time * math.pi * 2) * 1.2, 89, 11, 3,
        const Color(0xff83b77e));
    // The incubator feet sit on the same worktop as the racks.
    c.save();
    c.translate(0, -11);
    box(c, 258, 56, 34, 43, 2, const Color(0xff60766f));
    box(c, 261, 59, 24, 36, 1, const Color(0xffc8e0d8));
    box(c, 263, 67, 20, 23, 1, const Color(0xffe6cba4));
    box(c, 287, 61, 3, 8, 1, const Color(0xffd4e1d7));
    dot(c, 288.5, 74, 1.2, const Color(0xff90c68d));
    line(c, 264, 76, 282, 76, const Color(0xfff2e9d0), 1);
    c.restore();
  }

  void _physicsLab(Canvas c, double time) {
    box(c, 0, 34, 300, 71, 0, const Color(0xffe1e6e7));
    box(c, 0, 105, 300, 57, 0, const Color(0xffb8b8ae));
    // Black lab worktop over white drawers, with one upright sensor rig.
    box(c, 18, 87, 263, 4, .6, const Color(0xff363e43));
    box(c, 23, 91, 253, 17, .6, _roomDesk);
    for (var i = 0; i < 8; i++) {
      final x = 29 + i * 33.0;
      line(c, x, 91, x, 107, _roomLeg, .65);
      line(c, x + 4, 96, x + 14, 96, _roomLeg, .75);
    }
    line(c, 220, 86, 220, 46, _roomSteel, 1.8);
    line(c, 233, 86, 233, 46, _roomSteel, 1.8);
    line(c, 220, 46, 233, 46, _roomSteel, 1.8);
    for (var i = 0; i < 3; i++) {
      final y = 54 + i * 9.0;
      line(c, 221, y, 233, y, _roomLeg, .8);
      dot(c, 224, y, 2.6, _roomSteel);
      dot(c, 230, y, 2.2, _roomLeg);
      outline(c, Path()..moveTo(229, y+1)..quadraticBezierTo(239, y+4, 236, 85), _roomNavy, .65);
    }
    // One long optical rail with a source, movable lens carriage and sensor.
    box(c, 28, 88, 240, 4, 1, const Color(0xff54636a));
    line(c, 34, 94, 263, 94, const Color(0xff77858a), 1);
    box(c, 36, 67, 20, 19, 2, const Color(0xff455a62));
    box(c, 40, 71, 12, 11, 1, const Color(0xff9bc9ce));
    dot(c, 56, 76.5, 2.4, const Color(0xfff4d988));
    line(c, 58, 76, 245, 76, const Color(0xffe3c477), .8);
    final carriage = 108 + 8 * math.sin(time * math.pi * 2);
    box(c, carriage, 64, 17, 23, 2, const Color(0xff687b80));
    outline(c, Path()..addOval(Rect.fromCenter(center: Offset(carriage + 8.5, 74), width: 11, height: 17)), const Color(0xffe9f3ee), 1.4);
    box(c, carriage + 6.5, 86, 4, 3, 0, const Color(0xffc3a467));
    box(c, 239, 63, 23, 25, 2, const Color(0xff495b63));
    box(c, 243, 67, 15, 14, 1, const Color(0xffb4d4d5));
    box(c, 246, 70, 9, 8, 0, const Color(0xff385a6d));
    dot(c, 250.5, 74, 2, const Color(0xffd8c47f));
    // Bench oscilloscope: recognizable controls and a stable sine trace.
    box(c, 34, 47, 58, 31, 2, const Color(0xff55666d));
    box(c, 38, 51, 37, 21, 1, const Color(0xff293f49));
    line(c, 40, 61, 45, 61, const Color(0xff8bd1ad), 1);
    final wave = Path()..moveTo(45, 61);
    for (var i = 0; i <= 5; i++) {
      wave.lineTo(45 + i * 5.0, 61 + math.sin(i * math.pi / 2 + time * 3) * 5);
    }
    outline(c, wave, const Color(0xff8bd1ad), 1.1);
    for (var i = 0; i < 3; i++) {
      dot(c, 81, 54 + i * 7.0, 2.1, const Color(0xffc9d5d0));
    }
    box(c, 105, 49, 31, 3, 1, const Color(0xffeee9d8));
    box(c, 106, 52, 2, 25, 0, _roomSteel);
    box(c, 133, 52, 2, 25, 0, _roomSteel);
    line(c, 120, 52, 120, 72, const Color(0xff53626a), 1.2);
    oval(c, 120, 70, 9, 5, const Color(0xffc7d4d2));
    box(c, 166, 56, 43, 29, 2, const Color(0xff5a6b6d));
    box(c, 170, 60, 35, 19, 1, const Color(0xffd9e7df));
    line(c, 173, 75, 179, 66, _campusBlue, 1);
    line(c, 179, 66, 186, 71, _campusBlue, 1);
    line(c, 186, 71, 193, 63, _campusBlue, 1);
    line(c, 193, 63, 202, 69, _campusBlue, 1);
  }

  void _materialsSemLab(Canvas c, double time) {
    box(c, 0, 34, 300, 71, 0, const Color(0xffdfe5e3));
    box(c, 0, 105, 300, 57, 0, const Color(0xffb8b8ae));
    // A single floor-standing SEM column and chamber dominate the room.
    box(c, 183, 44, 98, 57, 3, const Color(0xff61747a));
    box(c, 190, 48, 84, 49, 2, const Color(0xffd2d8d3));
    box(c, 201, 47, 32, 34, 5, const Color(0xff829398));
    box(c, 207, 41, 20, 8, 3, const Color(0xff56686f));
    box(c, 213, 35, 8, 8, 2, const Color(0xff4b5d65));
    line(c, 217, 42, 217, 60, const Color(0xffdce6df), 2.2);
    box(c, 208, 57, 18, 11, 2, const Color(0xff65777d));
    box(c, 207, 67, 20, 3, 1, const Color(0xff3d5158));
    // Open sample chamber, stage and a small labeled specimen stub.
    outline(c, Path()..addOval(Rect.fromCenter(center: const Offset(250, 70), width: 33, height: 25)), const Color(0xff586a70), 2.2);
    oval(c, 250, 70, 25, 18, const Color(0xff8da1a2));
    oval(c, 250, 70, 16, 11, const Color(0xffd3ddd4));
    box(c, 245, 72, 10, 3, 1, const Color(0xff596b70));
    box(c, 248, 68, 5, 4, 1, const Color(0xffc89162));
    line(c, 250, 61, 250, 68, const Color(0xffe4ca85), 1);
    // Vacuum gauge and one compact monitor with a micrograph, no repeated charts.
    box(c, 239, 49, 26, 10, 2, const Color(0xff52636a));
    outline(c, Path()..addOval(Rect.fromCenter(center: const Offset(247, 54), width: 10, height: 8)), const Color(0xffd8e0d9), 1);
    line(c, 247, 54, 249, 52, const Color(0xffd5ad69), 1);
    box(c, 270, 52, 9, 8, 1, const Color(0xff586d75));
    box(c, 271, 53, 7, 5, 0, const Color(0xffbfd0cc));
    // Sample carousel tray and labeled metal stubs on the operator's bench.
    box(c, 20, 91, 129, 4, 1, const Color(0xffeee9dc));
    box(c, 25, 72, 52, 18, 2, const Color(0xff62767b));
    box(c, 28, 75, 46, 12, 1, const Color(0xffcad9d3));
    for (var i = 0; i < 4; i++) {
      final x = 34 + i * 10.0;
      oval(c, x, 82, 7, 4, const Color(0xff74878a));
      oval(c, x, 81, 3.5, 2, i == 1 ? const Color(0xffd4a66b) : const Color(0xffc6d4cf));
    }
    // Two labeled specimen pucks and a caliper identify sample preparation.
    for (var i = 0; i < 2; i++) {
      final x = 93 + i * 19.0;
      box(c, x, 83, 14, 6, 2, const Color(0xff76878a));
      oval(c, x + 7, 82, 9, 5, i == 0 ? const Color(0xffc7a56e) : const Color(0xff8ea9ad));
      line(c, x + 2, 87, x + 12, 87, const Color(0xffeff0df), .7);
    }
    line(c, 126, 77, 142, 85, const Color(0xff596970), 1.8);
    line(c, 126, 77, 137, 90, const Color(0xff596970), 1.1);
    box(c, 136, 85, 8, 2, 0, const Color(0xffc7a56e));
    // A small status light pulses while the vacuum column is pumping down.
    dot(c, 276, 94, 1.5, Color.lerp(const Color(0xff7da486), const Color(0xffddc27d), (math.sin(time * math.pi * 2) + 1) / 2)!);
  }

  // Action props are called alongside the existing runner at (220, 127).
  // They animate the specific operation while preserving the shared sprite.
  void _biologyLabAction(Canvas c, double progress) {
    final q = progress.clamp(0.0, 1.0).toDouble();
    final hand = 206 + q * 8;
    line(c, 207, 114, hand, 99, const Color(0xff344e54), 1.5);
    box(c, hand - 2, 94 + q * 3, 4, 13, 1, const Color(0xffb8d9d8));
    dot(c, hand, 105 + q * 3, 1.1, const Color(0xffbd7b7f));
    // The demonstration sample is set down on a grounded bench.
    oval(c, 182, 139, 53, 3, const Color(0x2963625a));
    box(c, 156, 114, 52, 4, 1, const Color(0xff777e78));
    for (final x in [160.0, 202.0]) {
      box(c, x, 118, 2.5, 21, .5, const Color(0xff7c837e));
    }
    oval(c, 176, 114, 14, 5, const Color(0xff66837a));
    oval(c, 176, 112, 11, 3, const Color(0xffd6e9da));
  }

  void _physicsLabAction(Canvas c, double progress) {
    final q = progress.clamp(0.0, 1.0).toDouble();
    final x = 116 + q * 21;
    line(c, 209, 114, x, 87, const Color(0xff344e54), 1.5);
    box(c, x - 2, 83, 5, 5, 1, const Color(0xffd6be81));
    line(c, 56, 77, 241, 77, const Color(0x99e7d084), .65);
    dot(c, 57 + q * 182, 77, 1.6, const Color(0xffffedac));
  }

  void _materialsSemAction(Canvas c, double progress) {
    final q = progress.clamp(0.0, 1.0).toDouble();
    // The researcher slides a labeled puck into the SEM stage and starts scan.
    final x = 155 + q * 39;
    line(c, 208, 114, x, 91, const Color(0xff344e54), 1.5);
    box(c, x - 4, 88, 8, 4, 1, const Color(0xff89999a));
    oval(c, x, 88, 4, 2, const Color(0xffd4a66b));
    if (q > .45) {
      final pulse = (math.sin((q - .45) * math.pi * 8) + 1) / 2;
      dot(c, 217, 63, 1 + pulse * 1.5, const Color(0xffeee2af));
    }
  }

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
    box(c, 0, 34, 300, 73, 0, dark ? const Color(0xff334352) : _roomWall);
    box(c, 0, 34, 300, 8, 0, dark ? _roomSteel : _roomCeiling);
    for (final x in [8.0, 70.0, 200.0, 262.0]) {
      box(c, x, 36, 28, 1.9, 0, dark ? _roomLeg : Colors.white);
    }
    box(c, 0, 105, 300, 57, 0,
        dark ? const Color(0xff566068) : const Color(0xff979c92));
    box(c, 0, 104, 300, 2.2, 0, _roomSteel);
    if (room == CampusSetting.tieredHall) {
      // Reference 04/12: paneled off-white walls, gray carpet, oak tiered
      // benches rising toward the back, with a lecturer podium at the
      // front-left and a central projection screen.
      for (final px in [52.0, 120.0, 180.0, 248.0]) {
        box(c, px, 38, 1.4, 66, 0, const Color(0xffd3d1c6));
      }
      // 吊顶线性灯带与嵌入式筒灯（对照 02-04 / 12 阶梯宣讲教室）。
      for (final lx in [36.0, 108.0, 180.0, 250.0]) {
        box(c, lx, 37, 34, 2.2, 0, Colors.white);
      }
      for (final dx in [20.0, 86.0, 150.0, 216.0, 282.0]) {
        dot(c, dx, 38.6, 1.3, const Color(0xffece9db));
      }
      // Central projection screen keeps the lecture slide content.
      _lectureSlide(c, room, time, 98, 46, 104, 38);
      // Center aisle receding toward the screen; it stays clear for the
      // foreground players.
      fill(
        c,
        Path()
          ..moveTo(112, 88)
          ..lineTo(188, 88)
          ..lineTo(196, 140)
          ..lineTo(104, 140)
          ..close(),
        const Color(0xffaaa99f),
      );
      line(c, 112, 88, 104, 140, const Color(0xffc9c7bc), 1);
      line(c, 188, 88, 196, 140, const Color(0xffc9c7bc), 1);
      // Three stepped oak rows; the back row sits lower and closer on the
      // canvas. Each tier is carried by a solid riser block so the raised
      // seating does not float above the carpet.
      for (var i = 0; i < 3; i++) {
        final dy = 78 + i * 11.0;
        final riserH = 6.0 + i * 2.0;
        for (final bx in [8.0, 202.0]) {
          box(c, bx, dy + 6.7, 90, riserH, 0, const Color(0xff9c7f61));
          box(c, bx, dy, 90, 4.5, 1, _roomOak);
          box(c, bx, dy + 4.5, 90, 2.2, 0, const Color(0xff9c7f61));
          oval(c, bx + 45, dy + 6.7 + riserH, 84, 2.6,
              const Color(0x2e6f6250));
          for (final cx in [bx + 12.0, bx + 56.0]) {
            _meshChair(c, cx, dy - 2.6);
          }
        }
      }
      // Lecturer podium standing on the carpet, monitor and mic on top.
      oval(c, 33, 126, 36, 5, const Color(0x32776248));
      box(c, 16, 101, 34, 3, 1, _roomDesk);
      box(c, 18, 104, 30, 21, 1, _roomOak);
      box(c, 18, 123, 30, 3, 0, const Color(0xff8a6c4d));
      box(c, 21, 108, 24, 15, 0, const Color(0xffa8875f));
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
      // Linear pendant strips over the table, hung from the ceiling (02/08).
      for (final px in [88.0, 222.0]) {
        line(c, px, 42, px, 48, _roomLeg, .8);
        box(c, px - 14, 48, 28, 1.8, 1, Colors.white);
      }
      // Midground conference table: light top, gray apron and metal legs
      // standing on the carpet, with gray mesh chairs on both sides.
      box(c, 28, 90, 244, 4, 1, _roomDesk);
      box(c, 28, 94, 244, 1.4, 0, _roomLeg);
      box(c, 30, 95.4, 240, 8, 0, const Color(0xffc9cfcc));
      for (final lx in [32.0, 265.0]) {
        box(c, lx, 95.4, 3, 13, 0, _roomLeg);
      }
      oval(c, 150, 110, 236, 3.4, const Color(0x2e6f6250));
      // Far-side chairs sit behind the tabletop; near-side chairs overlap
      // the front edge because they are closer to the viewer.
      for (final cx in [36.0, 64.0, 200.0, 224.0]) {
        _meshChair(c, cx, 84);
      }
      for (final cx in [52.0, 96.0, 176.0, 214.0]) {
        _meshChair(c, cx, 108);
        line(c, cx + 2, 114.4, cx + 2, 119, _roomLeg, 1);
        line(c, cx + 9, 114.4, cx + 9, 119, _roomLeg, 1);
      }
      // 右侧磨砂玻璃砖分格与桌面水杯（对照 02-08 研讨会议室）。
      box(c, 246, 44, 50, 55, 0, const Color(0x22bbd9e0));
      for (var bx = 252.0; bx < 296; bx += 10) {
        line(c, bx, 44, bx, 99, _roomCeiling, .8);
      }
      for (var by = 52.0; by < 99; by += 11) {
        line(c, 246, by, 296, by, _roomCeiling, .8);
      }
      dot(c, 120, 89.5, 2.4, const Color(0xff7fb6c9));
      dot(c, 180, 89.5, 2.4, const Color(0xff7fb6c9));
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
    } else if (room == CampusSetting.lecture) {
      _dkuPhotoWhiteRoom(c);
      return;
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
