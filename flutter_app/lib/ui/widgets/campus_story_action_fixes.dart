part of 'campus_event_scene.dart';

@visibleForTesting
double campusBadmintonPlayerX(double phase, {bool opponent = false}) {
  final wave =
      (1 + math.sin((phase + (opponent ? .41 : .11)) * 4 * math.pi)) / 2;
  // The painter's court is always 300 logical units wide.
  final start = opponent ? 186.0 : 48.0;
  final end = opponent ? 252.0 : 114.0;
  return (start + (end - start) * wave).clamp(start, end);
}

extension _StoryActionFixes on _EventPainter {
  bool drawStoryActionFix(Canvas c, double t) {
    final p = sceneAmbientPhase ??
        (t >= _resultStart || timelineMilliseconds <= 0
            ? 0.0
            : (t / _resultStart).clamp(0.0, 1.0));
    switch (id) {
      case 'campus_livehouse_encore':
        _fixedSoundCheck(c, p);
      case 'dorm_mahjong_after_midterm':
        _fixedMahjong(c, p);
      case 'library_closing_security':
        _fixedClosingTime(c, p);
      case 'sem_grid_drop':
        _fixedSpecimen(c, p);
      case 'offcampus_shoot_referral':
        _fixedCommercialShoot(c, p);
      case 'bio_culture_crash':
        _fixedLabBench(c, p, microscope: false);
      case 'materials_sem_queue':
        _fixedLabBench(c, p, microscope: true);
      case 'print_corner_reverse':
        _fixedFloorPrinter(
          c,
          sceneAmbientPhase == null &&
                  (timelineMilliseconds <= 0 || t >= _resultStart)
              ? .72
              : p,
        );
      case 'fieldwork_dialect':
        _fixedDialectInterview(c, p);
      default:
        return false;
    }
    return true;
  }

  void _actionLabel(
      Canvas c, String label, Offset center, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
            color: color, fontSize: size, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(c, center - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  void _drawCounterMicrowave(Canvas c, double phase) {
    const steel = Color(0xff657679);
    const ink = Color(0xff3d4d4d);
    const screen = Color(0xffe4d5a4);
    const base = Color(0xff6d8279);
    // A countertop appliance, with the turntable and timer in its own frame.
    oval(c, 155, 151, 82, 4, const Color(0x343f3b36));
    box(c, 118, 126, 74, 23, 1, base);
    box(c, 114, 121, 82, 6, 1, const Color(0xffd5c5af));
    line(c, 155, 127, 155, 148, const Color(0xff62655e), .7);
    for (final x in [122.0, 184.0]) {
      box(c, x, 147, 4, 3, .5, ink);
    }
    box(c, 132, 95, 48, 26, 2.5, steel);
    box(c, 135, 98, 32, 20, 1.5, ink);
    box(c, 137, 100, 27, 16, 1, const Color(0xff756b4f));
    final angle = phase * 6 * math.pi;
    oval(c, 151, 110, 19, 5, const Color(0xffc4af78));
    oval(c, 151 + 4 * math.cos(angle), 109 + 1.5 * math.sin(angle),
        8, 4, const Color(0xffeee3c6));
    box(c, 169, 99, 9, 6, .7, ink);
    _actionLabel(c, '0:0${3 - ((phase * 3 % 1) * 4).floor()}',
        const Offset(173.5, 102), 3.3, screen);
    dot(c, 173.5, 112, 1.65, const Color(0xffa9bd9a));
    final surprised = phase > .30 && phase < .43;
    final widen = sceneAmbientPhase != null && timelineMilliseconds < 1450 &&
        phase > .31 && phase < .365;
    runner(c, const Offset(86, 150), false, true, 0, false, character,
        scale: 1.16, blocking: CampusActorBlocking.fixedMark, gesture: surprised ? 2 : 0,
        wideSurprise: widen,
        expression: surprised ? CampusSpriteExpression.surprise : null);
  }

  Path _actionPolygon(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  void _actionNpc(Canvas c, Offset at,
      {bool right = false,
      double scale = .81,
      bool seated = false,
      double stride = 0,
      double gesture = 0,
      CampusHandPose? frontHand,
      CampusSpriteExpression? expression}) {
    if (!hasScenePartner) return;
    runner(c, at, true, right, stride, false, companion ?? character,
        castFriend: companion != null,
        scale: scale,
        seated: seated,
        gesture: gesture,
        frontHand: frontHand,
        expression: expression,
        blocking: CampusActorBlocking.fixedMark);
  }

  void _rallyRacket(Canvas c, Offset hand, double side, double swing) {
    c.save();
    c.translate(hand.dx, hand.dy);
    c.rotate(side * (.34 + swing * .48));
    line(c, 0, 0, 0, -11, const Color(0xff4d4455), 1.8);
    outline(
        c,
        Path()
          ..addOval(Rect.fromCenter(
              center: const Offset(0, -17), width: 9, height: 13)),
        const Color(0xff60566d),
        1.5);
    for (final x in [-2.0, 0.0, 2.0]) {
      line(c, x, -21, x, -13, const Color(0xffeae4ca), .6);
    }
    for (final y in [-19.0, -17.0, -15.0]) {
      line(c, -3, y, 3, y, const Color(0xffeae4ca), .6);
    }
    c.restore();
  }

  void _fixedSoundCheck(Canvas c, double p) {
    const plum = Color(0xff594964);
    const gold = Color(0xffefd194);
    final beat = math.sin(p * 8 * math.pi);
    runner(
        c, Offset(54 + 5 * beat, 148), false, true, beat * .2, false, character,
        scale: .91, gesture: 3 + beat * 2);
    _actionNpc(c, Offset(250 - beat * 4, 148),
        scale: .9, gesture: 4 - beat * 2);
    // Slip screw and unused stand remain visible below the meter.
    oval(c, 148, 145, 31, 5, const Color(0xff8e7988));
    line(c, 148, 143, 148, 101, plum, 3.3);
    line(c, 148, 104, 161, 94, plum, 2.1);
    c.save();
    c.translate(160, 95);
    c.rotate(-.5);
    box(c, -10, -3, 13, 6, 2, plum);
    box(c, 0, -4.5, 8, 9, 3, const Color(0xff9393ae));
    line(c, 3, -3, 3, 3, const Color(0xff6a657e), .8);
    c.restore();
    box(c, 123, 62, 55, 26, 4, const Color(0xff3f384d));
    for (var i = 0; i < 8; i++) {
      final levels = (2 +
              (3 + 2 * math.sin(p * 12 * math.pi + i * .92)) *
                  (1 - ((i - 3.5).abs() / 7)))
          .round();
      for (var y = 0; y < 6; y++) {
        box(
            c,
            129.0 + i * 5.4,
            82.0 - y * 2.7,
            3.7,
            1.7,
            .45,
            y >= levels
                ? const Color(0xff635a70)
                : y < 3
                    ? const Color(0xff8cbd9f)
                    : gold);
      }
    }
    for (var i = 0; i < 3; i++) {
      final f = (p + i * .26) * 2 * math.pi;
      _actionNote(
          c,
          Offset(96.0 + i * 49 + 4 * math.sin(f), 85.0 - 7 * math.sin(f)),
          i == 1 ? const Color(0xffe6b273) : const Color(0xffd8a5dc));
    }
  }

  void _actionNote(Canvas c, Offset at, Color color) {
    oval(c, at.dx, at.dy, 8, 5, color);
    line(c, at.dx + 3, at.dy, at.dx + 3, at.dy - 15, color, 1.7);
    line(c, at.dx + 3, at.dy - 15, at.dx + 9, at.dy - 10, color, 2.1);
  }

  void _fixedClosingTime(Canvas c, double p) {
    const navy = Color(0xff282d47);
    const wood = Color(0xff635668);
    box(c, 0, 34, 300, 128, 0, navy);
    box(c, 0, 123, 300, 39, 0, const Color(0xff474558));
    for (final x in [4.0, 203.0]) {
      box(c, x, 49, 92, 74, 2, wood);
      for (var row = 0; row < 3; row++) {
        final y = 65.0 + row * 23;
        box(c, x + 4, y - 12, 84, 17, 1, const Color(0xff3e405a));
        for (var i = 0; i < 11; i++) {
          final h = 6.0 + (i * 7 + row * 5) % 8;
          box(
              c,
              x + 6 + i * 7.4,
              y + 5 - h,
              5.8,
              h,
              .65,
              const [
                Color(0xff706175),
                Color(0xff566d7b),
                Color(0xff8b766e)
              ][(i + row) % 3]);
        }
      }
    }
    box(c, 122, 43, 56, 19, 2, const Color(0xff1e2233));
    box(c, 123.5, 44.5, 53, 16, 1.5, const Color(0xff141824));
    final wave = math.sin(p * 2 * math.pi);
    _drawSevenSegClock(c, '12:17', const Offset(150, 52.5),
        lit: const Color(0xfff4c15d),
        dim: const Color(0x22f4c15d),
        colonVisible: wave >= -0.2);
    const guard = Offset(212, 144);
    _actionNpc(c, guard,
        scale: .9,
        stride: 0,
        frontHand: CampusHandPose.hold);
    runner(c, const Offset(122, 146), false, true, 0, false, character,
        seated: true, scale: .83, gesture: 3 + wave * 3);
    box(c, 137, 126, 48, 6, 1, const Color(0xff9d8175));
    box(c, 140, 119, 25, 8, 1, const Color(0xfff5e8cf));
    line(c, 143, 122, 161, 122, const Color(0xffa38983), .65);
    line(c, 143, 124, 156, 124, const Color(0xffa38983), .65);
  }


  void _drawSevenSegClock(Canvas c, String text, Offset center,
      {required Color lit, required Color dim, bool colonVisible = true}) {
    const map = {
      '0': 0x3f, '1': 0x06, '2': 0x5b, '3': 0x4f, '4': 0x66,
      '5': 0x6d, '6': 0x7d, '7': 0x07, '8': 0x7f, '9': 0x6f,
    };
    const dw = 6.4, dh = 10.4, gap = 3.0, colonW = 3.2;
    final totalW = text.runes.fold<double>(0, (acc, r) => acc + (r == 58 ? colonW : dw) + gap) - gap;
    var x = center.dx - totalW / 2;
    final top = center.dy - dh / 2;
    for (final ch in text.split('')) {
      if (ch == ':') {
        final col = colonVisible ? lit : dim;
        dot(c, x + colonW / 2, top + dh * 0.30, 1.0, col);
        dot(c, x + colonW / 2, top + dh * 0.72, 1.0, col);
        x += colonW + gap;
        continue;
      }
      final mask = map[ch] ?? 0;
      final mid = top + dh / 2;
      final bot = top + dh;
      final segs = [
        (Offset(x + 1.0, top), Offset(x + dw - 1.0, top)),
        (Offset(x + dw, top + 0.9), Offset(x + dw, mid - 0.7)),
        (Offset(x + dw, mid + 0.7), Offset(x + dw, bot - 0.9)),
        (Offset(x + 1.0, bot), Offset(x + dw - 1.0, bot)),
        (Offset(x, mid + 0.7), Offset(x, bot - 0.9)),
        (Offset(x, top + 0.9), Offset(x, mid - 0.7)),
        (Offset(x + 1.0, mid), Offset(x + dw - 1.0, mid)),
      ];
      for (var i = 0; i < 7; i++) {
        final on = (mask & (1 << i)) != 0;
        line(c, segs[i].$1.dx, segs[i].$1.dy, segs[i].$2.dx, segs[i].$2.dy,
            on ? lit : dim, on ? 1.45 : 1.0);
      }
      x += dw + gap;
    }
  }

  void _fixedSpecimen(Canvas c, double p) {
    final wave = math.sin(p * 4 * math.pi);
    runner(c, const Offset(72, 146), false, true, 0, false, character,
        scale: .87, frontHand: CampusHandPose.raise);
    box(c, 93, 109, 75, 38, 3, const Color(0xff72888d));
    box(c, 97, 116, 67, 27, 2, const Color(0xff95a8a6));
    box(c, 108, 121, 29, 16, 2, const Color(0xff627e84));
    line(c, 140, 129, 154, 129, const Color(0xffd8e3de), 2);
    final lid = _actionPolygon(const [
      Offset(93, 110),
      Offset(107, 97),
      Offset(181, 97),
      Offset(168, 110),
    ]);
    fill(c, lid, const Color(0xffc0ccc8));
    c.save();
    c.translate(117, 100);
    c.skew(-.62, 0);
    c.scale(.62, .26);
    _specimenTray(c, wave);
    c.restore();
    box(c, 194, 60, 93, 83, 5, const Color(0xffeee8d7));
    outline(
        c,
        Path()
          ..addRRect(RRect.fromRectAndRadius(
              const Rect.fromLTWH(194, 60, 93, 83), const Radius.circular(5))),
        const Color(0xffa59479),
        1.4);
    // Thin callout and matching gold corner identify the same cabinet surface.
    line(c, 169, 104, 194, 109, const Color(0xffad845c), 1.2);
    dot(c, 169, 104, 2, const Color(0xffd2aa64));
    c.save();
    c.translate(205, 75);
    c.scale(1.22);
    _specimenTray(c, wave);
    c.restore();
  }

  void _fixedCommercialShoot(Canvas c, double p) {
    const rail = Color(0xff8ca6a9);
    const cream = Color(0xffeae0cf);
    const sage = Color(0xff637d70);
    box(c, 0, 34, 300, 128, 0, cream);
    // Open two-story arcade. A café storefront occupies a ground-floor unit.
    box(c, 0, 39, 300, 25, 0, const Color(0xffd1dfe0));
    for (var i = 0; i < 8; i++) {
      final x = i * 42.0 - 4;
      box(c, x, 40, 39, 21, 1, const Color(0xff829a9e));
      box(c, x + 2, 42, 35, 17, 0, const Color(0xffadaeaa));
      line(c, x + 7, 57, x + 24, 43, const Color(0xffc9d6d3), 1.1);
      line(c, x, 54, x + 1, 68, rail, 1.3);
    }
    line(c, 0, 55, 300, 55, rail, 1.2);
    box(c, 0, 61, 300, 8, 0, const Color(0xffc4b7aa));
    box(c, 0, 120, 300, 42, 0, const Color(0xffd5cbbe));
    for (var i = 0; i < 8; i++) {
      line(c, 148 + (i - 3.5) * 17, 120, 148 + (i - 3.5) * 56, 162,
          const Color(0xffc0b5a5), .8);
    }
    line(c, 0, 140, 300, 140, const Color(0xffc0b5a5), .8);
    box(c, 9, 69, 63, 51, 0, const Color(0xffafa993));
    box(c, 16, 75, 48, 42, 0, const Color(0xffcbd2ce));
    line(c, 39, 76, 39, 117, rail, 1.2);
    box(c, 80, 64, 139, 62, 0, sage);
    box(c, 87, 82, 125, 38, 0, const Color(0xffa8bab7));
    box(c, 92, 86, 80, 32, 0, const Color(0xffbcb497));
    line(c, 177, 84, 177, 125, sage, 2.5);
    line(c, 202, 85, 202, 124, sage, 1.5);
    line(c, 196, 99, 196, 109, const Color(0xffe2dac4), 1.5);
    box(c, 80, 65, 139, 14, 0, const Color(0xff4f695d));
    _actionLabel(c, 'CAFÉ', const Offset(151, 72), 10, cream);
    for (final x in [102.0, 127.0, 154.0]) {
      line(c, x, 82, x, 91, sage, 1);
      oval(c, x, 93, 10, 4, const Color(0xffead1a0));
    }
    box(c, 103, 107, 65, 8, 1, const Color(0xff8b7868));
    box(c, 109, 100, 12, 6, 1.3, const Color(0xffd5d4c7));
    box(c, 111, 104, 7, 3, 1, const Color(0xff738486));
    box(c, 153, 103, 7, 4, 1, const Color(0xffe0d3b9));
    _actionPlant(c, 211, 131);
    _actionPlant(c, 19, 127);

    if (hasScenePartner) {
      runner(c, const Offset(205, 145), true, false, 0, false,
          companion ?? character,
          castFriend: true, scale: .78,
          expression: CampusSpriteExpression.smile);
    }
    final raise =
        math.pow((1 + math.sin(p * 2 * math.pi - .9)) / 2, 1.7).toDouble();
    final shot = p > .39 && p < .50 ? math.sin((p - .39) / .11 * math.pi) : 0.0;
    final player = Offset(65 + 7 * raise, 151);
    late Offset camera;
    runner(c, player, false, true, 0, false, character,
        scale: .91,
        frontHand: CampusHandPose.raise,
        handMotion: raise,
        onWorldGrip: (grip) => camera = grip,
        gesture: raise * 2,
        expression: raise > .57
            ? CampusSpriteExpression.squeeze
            : CampusSpriteExpression.calm);
    box(c, camera.dx - 5, camera.dy - 4, 14, 8, 1.4, const Color(0xff35454c));
    box(c, camera.dx - 2, camera.dy - 6, 5, 3, 1, const Color(0xff35454c));
    oval(c, camera.dx + 9, camera.dy, 5.5, 6.5, const Color(0xff819297));
    dot(c, camera.dx + 10, camera.dy - 1, 1.2, const Color(0xffbccbc2));
    if (shot > 0) {
      final tint = const Color(0xfffef3cb).withAlpha((230 * shot).round());
      final burst = camera + const Offset(13, -2);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final dir = Offset(math.cos(a), math.sin(a));
        final from = burst + dir * 2;
        final to = burst + dir * (7 + shot * 4);
        line(c, from.dx, from.dy, to.dx, to.dy, tint, 1.5);
      }
    }
    // A short preview of exactly the storefront just photographed.
    if (p > .43 && p < .88) {
      final fadeIn = ((p - .43) / .07).clamp(0.0, 1.0);
      final fadeOut = ((.88 - p) / .12).clamp(0.0, 1.0);
      final alpha = (245 * fadeIn * fadeOut).round();
      c.save();
      c.translate(253, 83 - 4 * fadeIn);
      c.rotate(.09);
      box(c, -27, -16, 54, 42, 2, cream.withAlpha(alpha));
      box(c, -23, -12, 46, 29, 1, sage.withAlpha(alpha));
      box(c, -19, -4, 38, 18, 0, const Color(0xffbcb497).withAlpha(alpha));
      line(c, 6, -4, 6, 14, sage.withAlpha(alpha), 1.4);
      line(c, 14, -4, 14, 14, sage.withAlpha(alpha), 1.4);
      line(c, -18, 10, 3, 10, const Color(0xff765b48).withAlpha(alpha), 2);
      c.restore();
    }
  }

  void _actionPlant(Canvas c, double x, double y) {
    box(c, x - 5, y - 4, 10, 7, 1, const Color(0xffa98672));
    line(c, x, y - 4, x, y - 13, const Color(0xff637d70), 1.3);
    oval(c, x - 3, y - 10, 8, 4, const Color(0xff829678));
    oval(c, x + 4, y - 12, 8, 4, const Color(0xff738b71));
  }

  void _fixedLabBench(Canvas c, double p, {required bool microscope}) {
    final phase = math.sin(p * math.pi * 2);
    final pick = (phase + 1) * .5;
    if (microscope) {
      box(c, 0, 34, 300, 128, 0, const Color(0xff596478));
      box(c, 0, 120, 300, 42, 0, const Color(0xff777887));
      box(c, 7, 45, 91, 51, 1, const Color(0xff252f4a));
      line(c, 49, 45, 49, 96, const Color(0xffa3a7a8), 1.4);
      dot(c, 76, 57, 3.5, const Color(0xffedddad));
      for (var i = 0; i < 5; i++) {
        box(c, 12.0 + 16 * i, 84, 12, 10, 1, const Color(0xff354059));
        dot(c, 15.0 + 16 * i, 87, .8, const Color(0xffedd08a));
      }
      box(c, 101, 48, 79, 75, 4, const Color(0xffa8b0b1));
      box(c, 110, 56, 60, 40, 2, const Color(0xffc4cbc7));
      box(c, 121, 64, 38, 18, 3, const Color(0xff344653));
      line(c, 126, 72, 152, 72, const Color(0xff9ab99f), 1.1);
      line(c, 126, 75, 142 + pick * 8, 75, const Color(0xff8dacbb), 1.1);
      box(c, 114, 99, 31, 17, 2, const Color(0xff526371));
    } else {
      box(c, 0, 34, 300, 128, 0, const Color(0xffd8ded5));
      box(c, 0, 119, 300, 43, 0, const Color(0xffabb5ab));
      box(c, 9, 49, 163, 44, 2, const Color(0xffacb9ad));
      for (var i = 0; i < 4; i++) {
        final x = 14.0 + 39 * i;
        box(c, x, 53, 34, 35, 1, const Color(0xffc9d3c8));
        line(c, x + 27, 65, x + 27, 74, const Color(0xff869b90), 1.4);
      }
    }
    final actor = Offset(60 + pick * 7, 149);
    late Offset grip;
    runner(c, actor, false, true, 0, false, character,
        scale: .88,
        frontHand: CampusHandPose.raise,
        handMotion: pick,
        onWorldGrip: (value) => grip = value,
        expression: microscope
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.surprise);
    if (hasScenePartner) {
      _actionNpc(c, const Offset(35, 124),
          right: true, scale: .69, expression: CampusSpriteExpression.stern);
    }
    box(c, 92, 121, 88, 23, 2, const Color(0xff6d8688));
    box(c, 89, 118, 95, 5, 1, const Color(0xffc3c9bf));
    final prop = grip.translate(2, 1);
    if (microscope) {
      for (var i = 0; i < 3; i++) {
        _fixedSampleBox(c, Offset(116.0 + 21 * i, 113), i == 0, size: .52);
      }
      _fixedSampleBox(c, prop, true, size: .55);
    } else {
      _fixedSealedDish(c, prop, .36);
    }
    box(c, 192, 56, 94, 79, 4, const Color(0xffe9e3d5));
    box(c, 197, 61, 84, 69, 3,
        microscope ? const Color(0xffacb4b6) : const Color(0xffc1cdc0));
    line(c, microscope ? 170 : prop.dx + 10, microscope ? 112 : prop.dy, 192,
        101, const Color(0xffc49b63), 1.2);
    dot(c, microscope ? 170 : prop.dx + 10, microscope ? 112 : prop.dy, 2,
        const Color(0xffccab71));
    if (microscope) {
      box(c, 202, 72, 74, 33, 3, const Color(0xff6a7f8b));
      for (var i = 0; i < 3; i++) {
        _fixedSampleBox(c, Offset(215.0 + i * 23, 88), i == 0, size: .90);
      }
      for (var i = 0; i < 3; i++) {
        dot(c, 215.0 + i * 23, 114, 2.4,
            i == 0 ? const Color(0xffd6ac6d) : const Color(0xff83938a));
      }
    } else {
      _fixedSealedDish(c, const Offset(238, 95), 1.20);
    }
  }

  void _fixedSampleBox(Canvas c, Offset at, bool marked,
      {required double size}) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    box(c, -10, -7, 20, 14, 2,
        marked ? const Color(0xffe7d4a5) : const Color(0xffc9d2d0));
    box(c, -8, -5, 16, 6, 1, const Color(0xffa0a7a7));
    line(c, -9, 3, 9, 3, const Color(0xff718287), 1.1);
    if (marked) dot(c, 5, -3, 1.8, const Color(0xffc58e4d));
    c.restore();
  }

  void _fixedSealedDish(Canvas c, Offset at, double size) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    oval(c, 0, 3, 47, 34, const Color(0xff9aab9e));
    oval(c, 0, 0, 47, 32, const Color(0xffece9d2));
    oval(c, 0, 0, 40, 26, const Color(0xffc6c796));
    for (final spot in const [
      Offset(-8, -5),
      Offset(0, -7),
      Offset(11, 2),
      Offset(-12, 5),
      Offset(4, 7),
      Offset(8, -2)
    ]) {
      oval(c, spot.dx, spot.dy, 5 + (spot.dx % 3), 4, const Color(0xff7e6486));
    }
    line(c, -16, -6, -9, -10, const Color(0xfffcf9e4), 2);
    c.restore();
  }

  void _fixedFloorPrinter(Canvas c, double p) {
    const body = Color(0xffa4acad);
    const ink = Color(0xff4e646a);
    final feed = Curves.easeInOut.transform(((p - .10) / .33).clamp(0.0, 1.0));
    final take = Curves.easeInOut.transform(((p - .44) / .27).clamp(0.0, 1.0));
    final actor = Offset(119 - take * 9, 147);
    final sheet = Offset(171 - take * 30, 92 + feed * 9 - take * 6);
    box(c, 0, 34, 300, 128, 0, const Color(0xffe5dbca));
    box(c, 0, 125, 300, 37, 0, const Color(0xffbcaa96));
    box(c, 33, 52, 44, 38, 2, const Color(0xffc9b498));
    box(c, 37, 56, 36, 30, 1, const Color(0xffeee3cc));
    for (var i = 0; i < 4; i++) {
      line(c, 42, 62.0 + i * 5, 59.0 + (i % 2) * 8, 62.0 + i * 5,
          const Color(0xffbba887), .8);
    }
    box(c, 170, 65, 75, 84, 4, body);
    box(c, 169, 66, 77, 22, 3, const Color(0xffc0c6c2));
    box(c, 172, 88, 69, 20, 2, ink);
    box(c, 174, 103, 68, 7, 2, const Color(0xff829196));
    for (var i = 0; i < 2; i++) {
      box(c, 175, 112.0 + i * 15, 64, 12, 2, const Color(0xffbac4c2));
      box(c, 196, 115.0 + i * 15, 21, 2, 1, ink);
    }
    box(c, 174, 147, 9, 4, 1, ink);
    box(c, 232, 147, 9, 4, 1, ink);
    box(c, 218, 73, 17, 8, 2, ink);
    dot(c, 229, 77, 1.25, const Color(0xffb7d5a9));
    var sheetGrip = sheet;
    runner(c, actor, false, true, 0, false, character,
        scale: .88,
        frontHand: p > .19 ? CampusHandPose.hold : CampusHandPose.raise,
        handMotion: take,
        onWorldGrip: (value) {
          if (p > .19) sheetGrip = value;
        },
        expression: take > .66
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm);
    c.save();
    c.translate(sheetGrip.dx, sheetGrip.dy);
    c.rotate(-.30 * take);
    final height = 7 + feed * 15;
    box(c, -3, -height * .4, 14, height, 1, const Color(0xfffaf4e5));
    line(c, 0, -height * .28, 7, -height * .28, const Color(0xff9ba8a0), .7);
    if (feed > .5) {
      line(c, 0, 2, 7, 2, const Color(0xffa8aea1), .6);
      line(c, 0, 5, 6, 5, const Color(0xffa8aea1), .6);
    }
    c.restore();
  }

  void _fixedDialectInterview(Canvas c, double p) {
    const leaves = Color(0xff8da48b);
    box(c, 0, 34, 300, 128, 0, const Color(0xffdde1cb));
    box(c, 0, 102, 300, 60, 0, const Color(0xffb5c2a2));
    fill(
        c,
        _actionPolygon(const [
          Offset(112, 104),
          Offset(159, 104),
          Offset(264, 162),
          Offset(40, 162),
        ]),
        const Color(0xffd7c6a7));
    box(c, 17, 62, 73, 45, 1, const Color(0xffc4b49a));
    fill(
        c,
        _actionPolygon(const [
          Offset(11, 63),
          Offset(34, 48),
          Offset(75, 48),
          Offset(96, 63),
        ]),
        const Color(0xff877e78));
    box(c, 29, 72, 20, 35, 1, const Color(0xff9d8c79));
    box(c, 61, 74, 15, 14, 1, const Color(0xffaaa79b));
    for (var i = 0; i < 6; i++) {
      final x = 183.0 + i * 20;
      box(c, x, 82, 3, 36, 1, const Color(0xffa48e77));
      oval(c, x + 1.5, 75, 27, 28, leaves);
      oval(c, x - 3, 81, 18, 16, const Color(0xff9fb18d));
    }
    final speaking = math.sin(p * 2 * math.pi);
    final listening = speaking > .1;
    const student = Offset(105, 147);
    late Offset notesAt;
    runner(c, student, false, true, 0, false, character,
        scale: .91,
        frontHand: CampusHandPose.hold,
        handMotion: (speaking + 1) / 2,
        onWorldGrip: (grip) => notesAt = grip,
        headTilt: .07 + speaking * .05,
        expression: listening
            ? CampusSpriteExpression.calm
            : CampusSpriteExpression.smile);
    c.save();
    c.translate(notesAt.dx, notesAt.dy);
    c.rotate(-.32);
    box(c, -4, -4, 11, 8, 1, const Color(0xfff2ebd8));
    line(c, 1, -3, 1, 3, const Color(0xffbbad90), .55);
    line(c, 2, 0, 5, 0, const Color(0xffab9d81), .55);
    c.restore();
    // Ash gray hair and a plain brown top: this resident is neither a classmate
    // nor a generic crowd figure. Hand/facial motion replaces speech bubbles.
    if (hasScenePartner) {
      runner(c, const Offset(198, 145), true, false, 0, false,
          companion ?? character,
          castFriend: companion != null,
          scale: .88,
          frontHand: CampusHandPose.chest,
          headTilt: -.04 + speaking * .04,
          expression: listening
              ? CampusSpriteExpression.talk
              : CampusSpriteExpression.smile);
    }
  }

  void _specimenTray(Canvas c, double wave) {
    const steel = Color(0xff87a1a3);
    box(c, 0, 0, 59, 42, 4, steel);
    box(c, 5, 5, 49, 32, 3, const Color(0xff415b65));
    box(c, 13, 10, 32, 23, 2, const Color(0xff8a9da2));
    oval(c, 29, 21, 19, 15, const Color(0xffd5bb86));
    oval(c, 29, 21, 13, 10, const Color(0xff655b66));
    box(c, 12 + wave * .9, 18, 10, 6, 1, const Color(0xffcad4cd));
    box(c, 36 - wave * .9, 18, 10, 6, 1, const Color(0xffcad4cd));
    dot(c, 51, 33, 2.7, const Color(0xffd2aa64));
    line(c, 40, 20, 43, 23, const Color(0xff657982), 1.1);
    line(c, 40, 23, 43, 20, const Color(0xff657982), 1.1);
  }
}

extension _FinalReviewScenes on _EventPainter {
  bool _drawV3Scene(Canvas c, double t) {
    const ink = Color(0xff3e3a35);
    const paper = Color(0xfff3eee2);
    const green = Color(0xff8aa899);
    const red = Color(0xffc97b63);
    const gold = Color(0xffe3c578);
    final p = sceneAmbientPhase ?? (t >= _resultStart ? .54 : t);
    final wave = math.sin(p * math.pi * 4);
    final pulse = .5 + .5 * wave;

    void actor(double x,
        {bool other = false,
        bool seated = false,
        CampusSpriteExpression? face,
        double gesture = 0}) {
      if (other && !hasScenePartner) return;
      runner(c, Offset(x, 150), other, !other, 0, false,
          other ? companion ?? character : character,
          castFriend: other && companion != null,
          seated: seated,
          scale: .82,
          gesture: gesture,
          blocking: CampusActorBlocking.fixedMark,
          expression: face ?? spriteExpression(other));
    }

    void steam(double x, double y) {
      for (var i = 0; i < 3; i++) {
        final u = (p * 2 + i / 3) % 1;
        final dx = x + (i - 1) * 4;
        final dy = y - u * 13;
        outline(
            c,
            Path()
              ..moveTo(dx, dy)
              ..quadraticBezierTo(dx + wave * 3, dy - 3, dx + 1, dy - 6),
            paper.withAlpha((165 * (1 - u)).round()),
            1);
      }
    }

    switch (id) {
      case 'materials_sample_crack':
        actor(43, gesture: pulse * 4);
        actor(176, other: true, gesture: pulse * 3);
        box(c, 64, 126, 104, 12, 2, green);
        box(c, 84, 62, 68, 59, 4, ink);
        box(c, 90, 68, 56, 47, 2, paper);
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
        break;
      case 'roommate_late_night_takeout':
        oval(c, 102, 90, 123, 92, const Color(0x26e3c578));
        box(c, 92, 125, 64, 7, 1, const Color(0xff856452));
        box(c, 102, 89, 27, 37, 3, ink);
        box(c, 104, 91, 23, 31, 2, paper);
        _actionLabel(c, '¥15', const Offset(115, 99), 7, red);
        box(c, 107, 105, 16, 3, 1, green);
        box(c, 107, 112, 16 * pulse, 3, 1, gold);
        line(c, 51, 125, 51, 89, green, 2);
        box(c, 41, 84, 20, 7, 3, gold);
        // Keep props and furniture behind both faces through the whole loop.
        actor(70, seated: true);
        actor(170, other: true, gesture: 4 + pulse * 4);
        break;
      case 'bike_bell_repair_shift':
        actor(168,
            seated: true,
            gesture: pulse * 8,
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
        break;
      case 'cat_on_keyboard':
        // View the storefront from the pavement, not from behind its shelves.
        box(c, 0, 34, 300, 128, 0, const Color(0xffe4dfd2));
        box(c, 12, 39, 206, 80, 2, paper);
        box(c, 12, 44, 206, 4, 0, const Color(0xff278a51));
        box(c, 12, 49, 206, 2, 0, const Color(0xff1582ad));
        _actionLabel(c, 'FamilyMart', const Offset(99, 62), 8,
            const Color(0xff15608d));
        for (final x in [28.0, 75.0, 122.0]) {
          box(c, x, 71, 39, 41, 2, const Color(0xffa7c7c8));
          line(c, x + 3, 95, x + 22, 74, paper, 1);
        }
        box(c, 173, 71, 23, 42, 2, const Color(0xffb0cdd0));
        line(c, 185, 74, 185, 111, paper, 1);
        box(c, 0, 114, 300, 48, 0, const Color(0xffcfc3aa));
        line(c, 0, 152, 300, 152, const Color(0xffbfb398), 1);
        box(c, 31, 116, 160, 25, 1, const Color(0xffab8061));
        box(c, 28, 135, 165, 6, 2, const Color(0xff745849));
        actor(76, seated: true, face: CampusSpriteExpression.surprise);
        const silver = Color(0xffa4afaf);
        const screen = Color(0xffedf5f3);
        const fur = Color(0xffe0a062);
        const stripe = Color(0xffb57345);
        const cream = Color(0xffffe2bd);
        box(c, 101, 99, 35, 24, 1.5, silver);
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
        break;
      case 'canteen_last_dumplings':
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
        if (hasScenePartner) actor(223, other: true, gesture: 3);
        actor(92, gesture: 2 + pulse * 2);
        break;
      case 'library_tea_room':
        actor(65, seated: true, gesture: pulse * 4);
        actor(174, other: true, seated: true);
        box(c, 81, 124, 79, 6, 2, const Color(0xff8d6550));
        oval(c, 120.5, 150, 81, 3.5, const Color(0x3d483b39));
        for (final x in [89.0, 153.0]) {
          line(c, x, 129, x, 150, ink, 2);
        }
        oval(c, 122, 117, 19, 12, const Color(0xffa77357));
        line(c, 130, 117, 138, 110, red, 2.5);
        for (final x in [99.0, 147.0]) {
          oval(c, x, 122, 11, 5, paper);
          steam(x, 118);
        }
        break;
      case 'parametric_model_fail':
        actor(57,
            seated: true,
            face: CampusSpriteExpression.stern,
            gesture: 4 + pulse * 4);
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
        break;
      case 'familymart_professor':
        actor(75, gesture: 3 + pulse * 5);
        actor(170, other: true, gesture: pulse * 4);
        box(c, 91, 129, 66, 11, 1, paper);
        box(c, 91, 129, 66, 2, 1, const Color(0xff248854));
        box(c, 91, 137, 66, 2, 1, const Color(0xff178bac));
        box(c, 99, 121, 23, 8, 2, red);
        box(c, 99, 119, 23, 3, 1, gold);
        box(c, 134, 116, 9, 13, 2, paper);
        box(c, 133, 116, 11, 2, 1, green);
        steam(108, 119);
        steam(139, 115);
        break;
      default:
        return false;
    }
    return true;
  }
}
