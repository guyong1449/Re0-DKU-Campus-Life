part of 'campus_event_scene.dart';

extension _EventSetOutdoors on _EventPainter {
  // The four dormitory wings share three stone archways on Lion Hill.
  void _wuhanCherryLane(Canvas c, double t) {
    const granite = Color(0xffc4beb0),
        shadow = Color(0xff88887f),
        roof = Color(0xff396f6c),
        frame = Color(0xff966053),
        bark = Color(0xff755756),
        blush = Color(0xffe5a8b7),
        petal = Color(0xffffe4e5);
    box(c, 0, 34, 300, 128, 0, const Color(0xffd3e7e8));
    for (final x in [5.0, 84.0, 168.0, 249.0]) {
      oval(c, x, 81, 145, 41, const Color(0xff99b2a1));
    }
    box(c, 0, 111, 300, 51, 0, const Color(0xffd9cbb8));
    box(c, 25, 71, 250, 43, 1, granite);
    for (final y in [79.0, 96.0, 109.0]) {
      line(c, 25, y, 275, y, shadow, .8);
    }
    for (final x in [29.0, 88.0, 153.0, 215.0]) {
      box(c, x, 64, 56, 16, 0, granite);
      for (var i = 0; i < 5; i++) {
        final xx = x + 4 + i * 10;
        for (final y in [68.0, 84.0]) {
          box(c, xx, y, 5, 7, .3, frame);
          line(c, xx + 2.5, y, xx + 2.5, y + 7, granite, .65);
        }
      }
      box(c, x - 2, 62, 60, 3, .5, roof);
    }
    for (final x in [103.0, 194.0]) {
      box(c, x - 12, 52, 24, 10, 0, granite);
      for (final dx in [-8.0, -1.0, 6.0]) {
        box(c, x + dx, 54, 3, 6, .5, frame);
      }
      fill(
          c,
          Path()
            ..moveTo(x - 21, 53)
            ..quadraticBezierTo(x - 11, 52, x - 5, 43)
            ..lineTo(x + 5, 43)
            ..quadraticBezierTo(x + 11, 52, x + 21, 53)
            ..quadraticBezierTo(x, 58, x - 21, 53)
            ..close(),
          roof);
      line(c, x - 7, 43, x + 7, 43, const Color(0xff618b81), 1.8);
    }
    for (final x in [84.0, 148.0, 212.0]) {
      final arch = Path()
        ..moveTo(x - 10, 114)
        ..lineTo(x - 10, 94)
        ..arcToPoint(Offset(x + 10, 94), radius: const Radius.circular(10))
        ..lineTo(x + 10, 114)
        ..close();
      fill(c, arch, const Color(0xff5b6462));
      outline(c, arch, const Color(0xffe6ddc9), 2.5);
      for (var step = 0; step < 5; step++) {
        final half = 7.0 + step * 1.6, y = 104.0 + step * 2.6;
        line(c, x - half, y, x + half, y, const Color(0xffadaaa0), 1.3);
      }
    }
    // Side branches frame the architecture and leave the actors' faces clear.
    for (final side in [1.0, -1.0]) {
      c.save();
      if (side < 0) {
        c.translate(300, 0);
        c.scale(-1, 1);
      }
      outline(
          c,
          Path()
            ..moveTo(13, 121)
            ..quadraticBezierTo(20, 96, 14, 79)
            ..quadraticBezierTo(26, 66, 39, 58),
          bark,
          5);
      line(c, 16, 88, 4, 69, bark, 3);
      line(c, 23, 72, 66, 52, bark, 2.5);
      for (final (x, y) in [
        (5.0, 66.0),
        (15.0, 56.0),
        (30.0, 62.0),
        (40.0, 51.0),
        (58.0, 54.0),
        (67.0, 47.0),
        (22.0, 71.0)
      ]) {
        oval(c, x, y, 24, 13, blush);
        for (var i = 0; i < 8; i++) {
          final xx = x + math.cos(i * 2.4) * 9, yy = y + math.sin(i * 2.4) * 4;
          dot(c, xx, yy, 2.4, i.isEven ? petal : const Color(0xfff5cbd4));
          dot(c, xx + .4, yy + .6, .65, const Color(0xffc78986));
        }
      }
      c.restore();
    }
    for (var i = 0; i < 10; i++) {
      final seconds = spriteMotionSeconds ?? t * 6;
      final age = (seconds / (5.7 + i * .22) + i * .159) % 1;
      final x = 20.0 + i * 28 + math.sin(age * 7 + i) * 7;
      final fade = math.min(1.0, math.min(age, 1 - age) * 9);
      oval(c, x, 55 + age * 79, 3.7, 1.9, petal.withValues(alpha: fade));
    }
  }

  void _drawCultureFairSetting(Canvas c) {
    _ifGradient(c, const Rect.fromLTWH(0, 34, 300, 101), const [
      Color(0xff9ebfd4),
      Color(0xffdbe7e9),
    ]);
    box(c, 48, 44, 204, 65, 0, const Color(0xffe0e0da));
    _drawDkuDaylightGlass(c, const Rect.fromLTWH(54, 51, 192, 53));
    for (var i = 1; i < 12; i++) {
      final x = 54 + 16.0 * i;
      line(c, x, 51, x, 104, const Color(0xffdce5e5), 1);
    }
    for (final y in [69.0, 86.0]) {
      line(c, 54, y, 246, y, const Color(0xffe4ebea), .9);
    }
    _ifGradient(c, const Rect.fromLTWH(0, 109, 300, 53), const [
      Color(0xffb6c9a2),
      Color(0xff99b583),
    ]);
  }

  void _drawMarketSet(Canvas c) {
    // DKU 社团招新 / 百团大战：明亮校园中庭与广场 + 多块等身竖版易拉宝长海报 + 宣传物料长桌 + 围观人群。
    final eve = sceneLighting == CampusSceneLighting.evening;
    _setRoom(
      c,
      eve ? const Color(0xffdfd3c6) : const Color(0xffebe6dc),
      eve ? const Color(0xffb5a99c) : const Color(0xffcfc8bc),
      horizon: 108,
    );
    // 远景落地玻璃幕墙与校园绿意（CC 社区中心 / 学术楼中庭质感）。
    for (var i = 0; i < 6; i++) {
      final wx = 8.0 + i * 48;
      box(c, wx, 38, 42, 50, 1,
          eve ? const Color(0xffc9b8a8) : const Color(0xffcddfe2));
      line(c, wx + 21, 38, wx + 21, 88, const Color(0xffe5e1d8), 1);
      oval(c, wx + 21, 82, 34, 14, const Color(0xff89a491));
    }
    // 等身竖版易拉宝长海报（4 块不同社团主题配色，立在地面，带金属底座与扫码区）。
    const banners = <(double, Color, Color)>[
      (14.0, Color(0xff243b55), Color(0xffd7b97a)), // 杜克蓝 + 暖金
      (78.0, Color(0xff2f5d4a), Color(0xffe8e2d0)), // 森林绿 + 米白
      (184.0, Color(0xff7a2e3a), Color(0xffefe7db)), // 酒红 + 暖白
      (250.0, Color(0xff3e6385), Color(0xffe8ecef)), // 牛仔蓝 + 冷白
    ];
    for (final (bx, bg, accent) in banners) {
      // 金属底座与顶部横杆
      box(c, bx - 2, 104, 30, 3.2, 1, const Color(0xff6b7278));
      box(c, bx - 1, 46, 28, 2.5, .8, const Color(0xff6b7278));
      // 长海报主体
      box(c, bx, 48, 26, 56, 1, bg);
      // 顶部社团色块与大标题条
      box(c, bx + 2.5, 51, 21, 12, 1, accent);
      line(c, bx + 5, 56, bx + 21, 56, bg, 1.4);
      line(c, bx + 5, 60, bx + 17, 60, bg, 1.0);
      // 中段社团插画/几何视觉块
      oval(c, bx + 13, 74, 15, 11, accent.withAlpha(190));
      line(c, bx + 4, 84, bx + 22, 84, accent.withAlpha(180), 1.0);
      line(c, bx + 4, 88, bx + 18, 88, accent.withAlpha(140), .9);
      // 底部招新二维码小方块
      box(c, bx + 8.5, 92, 9, 9, .6, _setPaper);
      box(c, bx + 10.5, 94, 2.2, 2.2, .2, _ink);
      box(c, bx + 13.8, 94, 2.2, 2.2, .2, _ink);
      box(c, bx + 10.5, 97.2, 2.2, 2.2, .2, _ink);
      box(c, bx + 14.0, 97.4, 1.8, 1.8, .2, bg);
    }
    // 中间与两侧的社团招新宣传物料长桌（铺纯色桌布 + 传单/立牌/贴纸盒）
    for (final tx in [112.0, 216.0]) {
      final w = tx < 150 ? 64.0 : 30.0;
      box(c, tx, 95, w, 14, 1.2, const Color(0xff39526b));
      box(c, tx, 93, w, 3, .8, _setPaper);
      // 桌上传单叠、亚克力扫码牌与徽章盒
      box(c, tx + 5, 89, 10, 4, .6, const Color(0xfff1e7d2));
      box(c, tx + 18, 86, 7, 7, .8, _setPaper);
      box(c, tx + 20, 88, 3, 3, .3, _ink);
      if (w > 40) {
        box(c, tx + 31, 88, 13, 5, .8, const Color(0xffc97a63));
        box(c, tx + 48, 87, 10, 6, .8, const Color(0xff7d9b87));
      }
    }
    // 中景/背景热闹的招新与围观人群（使用新版学院风 NPC）
    final crowdSpots = <(double, double, bool, int)>[
      (54, 113, true, 1),
      (126, 111, false, 2),
      (158, 113, true, 3),
      (224, 112, false, 4),
      (280, 114, false, 5),
    ];
    for (final (cx, cy, right, slot) in crowdSpots) {
      _drawCrowdMember(
        c,
        Offset(cx, cy),
        slot,
        right: right,
        scale: .72,
        cheerful: slot.isOdd,
      );
    }
  }

  void _drawLakeSet(Canvas c, double t) {
    // DKU 湖心亭（白色拱肋玻璃水榭）+ 木栈道 + 岸边芦苇；水面、岸线、栈道分层清晰。
    final isTour = spec.activity == CampusSceneActivity.tour;
    final scroll = isTour
        ? (timelineMilliseconds / 1000.0) * spriteMotionSpeed * 22.0
        : 0.0;
    _setRoom(c, const Color(0xffecd7c2), const Color(0xffc3ac90), horizon: 117);
    dot(c, 234, 58, 12, const Color(0xffffdf9f));
    // 远岸树带。
    for (var i = 0; i < 12; i++) {
      final tx = isTour
          ? ((i * 28.0 - scroll * 0.45) % 336.0 + 336.0) % 336.0 - 24.0
          : i * 28.0;
      oval(
          c, tx, 80, 54, 15 + (i % 3) * 4.0, const Color(0xff788f8c));
    }
    // 水面层与波光。
    box(c, 0, 86, 300, 32, 0, const Color(0xff83b2b6));
    for (var i = 0; i < 20; i++) {
      final x = isTour
          ? ((i * 29.0 + t * 17 - scroll * 0.55) % 320.0 + 320.0) % 320.0 - 10.0
          : (i * 29.0 + t * 17) % 300;
      line(c, x, 91 + i % 5 * 5, x + 8, 91 + i % 5 * 5,
          _setPaper.withAlpha(130), 1.2);
    }
    if (id == 'firstMeet:dayuBayLawn') {
      fill(
        c,
        Path()
          ..moveTo(0, 115)
          ..quadraticBezierTo(63, 103, 133, 116)
          ..quadraticBezierTo(213, 129, 300, 108)
          ..lineTo(300, 162)
          ..lineTo(0, 162)
          ..close(),
        const Color(0xff82966b),
      );
      for (var i = 0; i < 18; i++) {
        final x = 7.0 + i * 17.0;
        final y = 128.0 + (i * 7 % 21);
        line(c, x, y, x + 2, y - 3, const Color(0xff6c8459), .8);
      }
      return;
    }
    if (isTour) {
      c.save();
      c.translate(140.0 - ((140.0 + scroll * 0.7) % 440.0), 0);
    }
    // 右侧 DKU 湖心亭：白色抛物线拱肋 + 锯齿波浪屋顶 + 通高玻璃幕墙，
    // 亭身架在贴水线的低石台上；背景带少量现代灰白校园建筑。
    // 远景现代楼体（压低、留白，不抢主体）。
    box(c, 190, 46, 44, 22, 1, const Color(0xffcfd4d2));
    box(c, 252, 44, 40, 24, 1, const Color(0xffc6cdcb));
    for (final wx in [196.0, 208.0, 220.0, 258.0, 270.0]) {
      line(c, wx, 50, wx, 64, const Color(0xffa9b6b3), .8);
    }
    // 临水低石台：台面贴水线，底边落地带阴影。
    box(c, 182, 104, 114, 5, 1, const Color(0xffd8d2c4));
    line(c, 182, 109, 296, 109, const Color(0xff9a948a), 1);
    // 通高冷青灰玻璃幕墙 + 细竖梃，内隐约桌椅。
    box(c, 186, 68, 106, 36, 1, const Color(0xffa9c6cb));
    for (final mx in [204.0, 222.0, 240.0, 258.0, 276.0]) {
      line(c, mx, 68, mx, 104, const Color(0xffeef1ec), 1);
    }
    box(c, 196, 92, 22, 5, 1, const Color(0xff8fa69f));
    box(c, 246, 92, 24, 5, 1, const Color(0xff8fa69f));
    // 白色拱肋：肋脚落在石台，向上在顶部分叉张开，形成拱形门洞。
    final ribX = [186.0, 221.0, 256.0, 292.0];
    for (final rx in ribX) {
      outline(
          c,
          Path()
            ..moveTo(rx, 104)
            ..quadraticBezierTo(rx, 74, rx < 290 ? rx + 9 : rx - 9, 62)
            ..moveTo(rx, 104)
            ..quadraticBezierTo(rx, 74, rx > 190 ? rx - 9 : rx + 9, 62),
          const Color(0xfff4f1e8),
          3);
    }
    // 锯齿波浪屋顶：两拱之间起峰、拱顶处下凹。
    fill(
        c,
        Path()
          ..moveTo(186, 66)
          ..lineTo(203.5, 56)
          ..lineTo(221, 64)
          ..lineTo(238.5, 56)
          ..lineTo(256, 64)
          ..lineTo(274, 56)
          ..lineTo(292, 66)
          ..lineTo(292, 70)
          ..lineTo(186, 70)
          ..close(),
        const Color(0xffb9c2c6));
    line(c, 186, 70, 292, 70, const Color(0xff8a999c), 1.2);
    // 平静湖面里的拱肋与建筑倒影（低透明度）。
    for (final rx in ribX) {
      outline(
          c,
          Path()
            ..moveTo(rx, 110)
            ..quadraticBezierTo(rx, 119, rx < 290 ? rx + 6 : rx - 6, 126)
            ..moveTo(rx, 110)
            ..quadraticBezierTo(rx, 119, rx > 190 ? rx - 6 : rx + 6, 126),
          const Color(0x55f4f1e8),
          1.6);
    }
    if (isTour) {
      c.restore();
      // 散步模式：连续临湖步道 + 滚动栏杆立柱与地面接缝 + 滚动芦苇。
      box(c, 0, 100, 300, 34, 0, const Color(0xffd6d7d5));
      for (var i = 0; i < 5; i++) {
        line(c, 0, 106 + i * 6.0, 300, 106 + i * 6.0,
            const Color(0xffb4b7b5), .8);
      }
      for (var i = 0; i < 8; i++) {
        final rx = ((i * 40.0 - scroll) % 320.0 + 320.0) % 320.0 - 10.0;
        line(c, rx, 100, rx, 108, const Color(0xff9da2a4), 1.3);
        line(c, rx, 108, rx, 134, const Color(0xffc3c5c3), .7);
      }
      line(c, 0, 101, 300, 101, const Color(0xff9da2a4), 1.6);
      for (var i = 0; i < 6; i++) {
        final rx = ((16.0 + i * 54.0 - scroll * 0.9) % 324.0 + 324.0) % 324.0 - 12.0;
        line(c, rx, 106, rx + 2, 94, const Color(0xff547b59), 1.2);
        oval(c, rx + 2, 93, 5, 3, const Color(0xff72915d));
      }
    } else {
      // 左侧临湖灰白水泥步道：平整石材/水泥道面 + 浅灰伸缩缝 + 简约栏杆。
      box(c, 14, 100, 70, 34, 0, const Color(0xffd6d7d5));
      for (var i = 0; i < 5; i++) {
        line(c, 14, 106 + i * 6.0, 84, 106 + i * 6.0, const Color(0xffb4b7b5),
            .8);
      }
      for (final rx in [18.0, 40.0, 62.0, 82.0]) {
        line(c, rx, 100, rx, 108, const Color(0xff9da2a4), 1.3);
      }
      line(c, 14, 101, 84, 101, const Color(0xff9da2a4), 1.6);
      // 芦苇成簇，根部落在水线。
      for (final rx in [6.0, 16.0, 26.0, 278.0, 288.0]) {
        line(c, rx, 106, rx + 2, 94, const Color(0xff547b59), 1.2);
        oval(c, rx + 2, 93, 5, 3, const Color(0xff72915d));
      }
    }
  }

  void _drawLanternSet(Canvas c, double t) {
    _setRoom(c, const Color(0xffdfc7a3), const Color(0xffb59179), horizon: 104);
    box(c, 0, 34, 300, 7, 0, const Color(0xff73524e));
    box(c, 0, 41, 300, 3, 0, const Color(0xffa77759));
    for (final x in [12.0, 105.0, 198.0, 288.0]) {
      box(c, x, 43, 4, 60, 0, const Color(0xffb38e70));
    }
    for (final x in [52.0, 243.0]) {
      dot(c, x, 73, 19, _setWood);
      dot(c, x, 73, 16, const Color(0xff62717c));
      c.save();
      c.clipPath(Path()
        ..addOval(Rect.fromCircle(center: Offset(x, 73), radius: 15.5)));
      if (x > 200) {
        dot(c, x + 5, 69, 6, const Color(0xffffdea0));
      }
      oval(c, x, 91, 40, 13, const Color(0xff434f55));
      line(c, x, 57, x, 89, _setWood, 1.7);
      c.restore();
    }
    box(c, 0, 98, 300, 5, 0, _setWood);
    for (final y in [117.0, 140.0]) {
      line(c, 0, y, 300, y, const Color(0xffb08c75), 1);
    }
    for (final x in [6.0, 232.0]) {
      box(c, x, 96, 59, 3, 1, _setWood);
      line(c, x + 4, 99, x + 3, 109, _setWood, 2);
      line(c, x + 55, 99, x + 56, 109, _setWood, 2);
      oval(c, x + 24, 94, 21, 4, _setPaper);
      for (var i = 0; i < 3; i++) {
        oval(c, x + 18 + i * 5, 92, 6, 4, const Color(0xffbd884d));
      }
    }
    // Thin riddle strips move with each lantern, suspended from the bottom cap.
    for (final (x, drop, r, tone) in [
      (24.0, 11.0, 8.0, const Color(0xffbd6150)),
      (86.0, 17.0, 11.0, const Color(0xffd49354)),
      (150.0, 22.0, 15.0, const Color(0xffb95346)),
      (212.0, 12.0, 9.0, const Color(0xffc87f53)),
      (275.0, 18.0, 11.0, const Color(0xffbd6150))
    ]) {
      c.save();
      c.translate(x, 41);
      c.rotate(.023 * math.sin(t * 6 + x * .1));
      line(c, 0, 0, 0, drop, _ink, 1);
      oval(c, 0, drop + r, r * 2.3, r * 2, tone);
      oval(c, 0, drop + r, r * 1.4, r * 1.88, const Color(0x44ffbb6b));
      oval(c, 0, drop + r, r * .56, r * 1.85, const Color(0x55ffd38a));
      for (final y in [drop, drop + 2 * r]) {
        box(c, -r * .52, y - 1, r * 1.04, 2, 1, _setWood);
      }
      final y = drop + r * 2 + 4;
      line(c, 0, y - 3, 0, y + 1, _setWood, .9);
      fill(
          c,
          Path()
            ..moveTo(-3.5, y)
            ..lineTo(3.5, y)
            ..lineTo(3.5, y + 12)
            ..lineTo(-3.5, y + 14)
            ..close(),
          _setPaper);
      final writing = TextPainter(
          text: const TextSpan(
              text: '谜',
              style: TextStyle(
                  fontFamily: 'CampusTitle',
                  height: 1,
                  fontSize: 6,
                  color: Color(0xff864e41))),
          textDirection: TextDirection.ltr)
        ..layout();
      writing.paint(c, Offset(-writing.width / 2, y + 2));
      writing.dispose();
      c.restore();
    }
  }

  void _drawGardenSet(Canvas c, double beat) {
    // 校园花园：草坪 + 左侧临水木栈道与芦苇 + 沿径花坛；中央 120–190 留出浇水站位。
    _setRoom(c, const Color(0xffcfe3e6), const Color(0xffa9c492), horizon: 104);
    // 左侧水面：岸线、波光分层。
    box(c, 0, 108, 64, 32, 0, const Color(0xff9fc9cf));
    for (var i = 0; i < 5; i++) {
      line(c, 6, 114 + i * 5.0, 58, 112 + i * 5.0, const Color(0xffcfe6e6),
          .8);
    }
    // 临水木栈道：板条 + 板缝 + 栏杆。
    box(c, 0, 104, 68, 6, 0, _setWood);
    for (var i = 0; i < 5; i++) {
      line(c, 6 + i * 13.0, 104, 6 + i * 13.0, 110, _setWood, 1);
    }
    for (final rx in [6.0, 26.0, 46.0, 64.0]) {
      line(c, rx, 100, rx, 106, _setWood, 1.3);
    }
    line(c, 0, 101, 68, 101, _setWood, 1.6);
    // 水边芦苇成簇，根部落在岸线。
    for (final rx in [6.0, 16.0, 28.0, 44.0, 54.0]) {
      line(c, rx, 110, rx + 2, 96, const Color(0xff547b59), 1.2);
      oval(c, rx + 2, 95, 5, 3, const Color(0xff72915d));
    }
    // 背景成排行道树：树干落在绿篱线上，带接触阴影与支撑杆。
    for (final x in [104.0, 176.0, 252.0]) {
      oval(c, x, 104, 26, 5, const Color(0xff7d9a72));
      box(c, x - 2, 66, 5, 38, 1, _setWood);
      line(c, x - 7, 74, x, 66, _setWood, 1.4);
      line(c, x + 7, 74, x, 66, _setWood, 1.4);
      oval(c, x, 56, 34, 26, const Color(0xff668977));
      oval(c, x - 8, 50, 26, 18, const Color(0xff82a389));
      oval(c, x + 7, 52, 24, 17, const Color(0xff9cb597));
    }
    // 低矮绿篱横贯背景。
    oval(c, 150, 102, 300, 12, const Color(0xff8bae7f));
    // 沿径花坛（中央留出浇水站位）。
    for (final (left, n) in [(74.0, 5), (196.0, 8)]) {
      final soilW = left < 100 ? 44.0 : 80.0;
      oval(c, left + soilW / 2, 129, soilW, 11, const Color(0xff9b9878));
      oval(c, left + soilW / 2, 127, soilW - 4, 8, const Color(0xff796f51));
      for (var j = 0; j < n; j++) {
        final x = left + 4 + j * 10;
        final y = 126.0 + (j % 3);
        line(c, x, y, x + beat * .6, y - 8, const Color(0xff547b59), 1.2);
        oval(c, x - 2, y - 4, 6, 3, const Color(0xff72915d));
        oval(c, x + 2, y - 7, 7, 4, const Color(0xff547b59));
        if (j % 3 != 0) {
          dot(c, x + beat * .6, y - 9, 2.3,
              j.isEven ? const Color(0xffdfb36d) : const Color(0xffc69083));
        }
      }
    }
  }
}
