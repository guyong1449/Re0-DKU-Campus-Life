part of 'campus_event_scene.dart';

extension _EventSetDining on _EventPainter {
  void _drawBayBistro(Canvas c) {
    const cream = Color(0xffeadcc4);
    const walnut = Color(0xff6d4b3e);
    const wine = Color(0xff874c47);
    const brass = Color(0xffbd9051);
    box(c, 0, 34, 300, 79, 0, cream);
    box(c, 0, 98, 300, 12, 0, wine);
    box(c, 0, 110, 300, 52, 0, const Color(0xffbc9b83));
    for (final x in [24.0, 79.0, 221.0, 276.0]) {
      line(c, x, 110, 150 + (x - 150) * 1.45, 162,
          const Color(0x858c6658), .7);
    }
    // The waterfront changes with the story, not with the restaurant skin.
    final (sky, water) = switch (sceneLighting) {
      CampusSceneLighting.midnight => (const Color(0xff283c55), const Color(0xff4b657a)),
      CampusSceneLighting.evening => (const Color(0xff435b72), const Color(0xff647a84)),
      _ => (const Color(0xffb8d7dd), const Color(0xff8aaeb4)),
    };
    box(c, 187, 46, 94, 46, 2, walnut);
    box(c, 190, 49, 88, 40, 1, sky);
    box(c, 190, 75, 88, 14, 0, water);
    line(c, 234, 49, 234, 89, walnut, 1.4);
    for (var i = 0; i < 7; i++) {
      final x = 195.0 + 12 * i;
      final dusk = sceneLighting == CampusSceneLighting.evening ||
          sceneLighting == CampusSceneLighting.midnight;
      if (dusk) dot(c, x, 70 + (i % 2) * 2, 1.3, const Color(0xffefd394));
      line(c, x, 79, x + 4, 79,
          dusk ? const Color(0x75efd394) : const Color(0x85deefee), .8);
    }
    box(c, 29, 55, 40, 29, 1, walnut);
    box(c, 32, 58, 34, 23, 0, const Color(0xfff4e5c6));
    oval(c, 49, 67, 11, 9, wine);
    line(c, 39, 75, 59, 75, brass, .6);
    // Smaller tables repeat the turned pedestal without crowding the foreground.
    for (final (x, y, scale) in const [
      (28.0, 105.0, .78),
      (77.0, 111.0, .89),
      (224.0, 107.0, .76),
      (271.0, 114.0, .94),
    ]) {
      c.save();
      c.translate(x, y);
      c.scale(scale);
      oval(c, 0, 18, 42, 5, const Color(0x387a5146));
      for (final side in [-1.0, 1.0]) {
        final chairX = side * 20;
        box(c, chairX - 4, -8, 8, 13, 2.5, wine);
        line(c, chairX - 2, 5, chairX - 3, 15, walnut, 1);
        line(c, chairX + 2, 5, chairX + 3, 15, walnut, 1);
      }
      fill(c, Path()
        ..moveTo(-4, 2)
        ..cubicTo(-1, 6, -6, 12, -4, 15)
        ..lineTo(4, 15)
        ..cubicTo(6, 12, 1, 6, 4, 2)
        ..close(), walnut);
      oval(c, 0, 16, 14, 3, walnut);
      oval(c, 0, 2, 31, 6.7, walnut);
      oval(c, 0, 0, 31, 7.2, const Color(0xfff3e4cb));
      oval(c, -7, 0, 5, 2, const Color(0xfffff5dd));
      oval(c, 7, 0, 5, 2, const Color(0xfffff5dd));
      box(c, -1.5, -5, 3, 5, .8, wine);
      line(c, 0, -5, 0, -9, const Color(0xff6b7755), .65);
      dot(c, 0, -9, .9, brass);
      c.restore();
    }
    // A single hanging lamp lights the main table.
    fill(c, Path()
      ..moveTo(140, 61)
      ..lineTo(160, 61)
      ..lineTo(193, 130)
      ..quadraticBezierTo(150, 142, 107, 130)
      ..close(), const Color(0x36ffdc94));
    line(c, 150, 34, 150, 51, walnut, 1.4);
    fill(c, Path()
      ..moveTo(142, 51)
      ..lineTo(158, 51)
      ..lineTo(165, 62)
      ..lineTo(135, 62)
      ..close(), walnut);
    oval(c, 150, 62, 30, 4, brass);
    oval(c, 150, 64, 20, 2, const Color(0xfff9dfa5));
  }

  void _drawFamilyMartExterior(Canvas c) {
    const paper = Color(0xfff8eee2);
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
    _propBox(c, 173, 71, 23, 42, 2, const Color(0xffb0cdd0));
    line(c, 185, 74, 185, 111, paper, 1);
    box(c, 0, 114, 300, 48, 0, const Color(0xffcfc3aa));
    line(c, 0, 152, 300, 152, const Color(0xffbfb398), 1);
  }

  void _drawPizzeriaSet(Canvas c, double beat) {
    _setRoom(c, const Color(0xffe6c7a8), const Color(0xffbc9984));
    for (var r = 0; r < 5; r++) {
      for (var j = 0; j < 8; j++) {
        line(
            c,
            j * 40 + (r % 2) * 20.0,
            38 + r * 12.0,
            j * 40 + (r % 2) * 20.0,
            50 + r * 12.0,
            const Color(0xffcf977b),
            1);
      }
      line(c, 0, 50 + r * 12.0, 300, 50 + r * 12.0, const Color(0xffcf977b),
          1);
    }
    box(c, 23, 54, 75, 48, 19, _setWood);
    box(c, 33, 61, 54, 40, 17, _setInk);
    for (var i = 0; i < 4; i++) {
      oval(c, 42 + i * 11, 89, 10, 15 + beat * (i.isEven ? 5 : -4),
          const Color(0xffefa353));
    }
    // The peel rests beside the brick oven; the middle is the prep station.
    line(c, 89, 92, 109, 50, _setWood, 3);
    oval(c, 108, 55, 10, 16, const Color(0xffe0b886));
    box(c, 117, 85, 55, 9, 2, const Color(0xfff4dfb1));
    for (var i = 0; i < 3; i++) {
      oval(c, 125 + i * 14, 85, 11, 5, _setPaper);
    }
    box(c, 118, 65, 51, 3, 1, _setWood);
    for (var i = 0; i < 4; i++) {
      box(c, 121 + i * 11, 56, 8, 9, 2,
          i.isEven ? const Color(0xff799483) : const Color(0xffbf795c));
      box(c, 121 + i * 11, 55, 8, 2, 1, _setPaper);
    }
    _setWindow(c, 189, 48, 88, 43);
    _setLight(c, 148, _setPaper);
    _setCounter(c, 99, const Color(0xffab795c));
  }

  void _drawChickenSet(Canvas c, double t) {
    const steel = Color(0xff92a8a0),
        darkSteel = Color(0xff526c65),
        honey = Color(0xffdca255);
    _setRoom(c, const Color(0xffefeadf), const Color(0xffb9a28a));
    for (var i = 0; i < 9; i++) {
      line(c, i * 37.0, 35, i * 37.0, 97, const Color(0xffc3cdbf), 1);
    }
    // Extractor hood, two fryer baskets and a slotted draining rack.
    box(c, 32, 34, 26, 12, 0, steel);
    fill(
        c,
        Path()
          ..moveTo(20, 44)
          ..lineTo(78, 44)
          ..lineTo(89, 55)
          ..lineTo(11, 55)
          ..close(),
        darkSteel);
    for (var i = 0; i < 2; i++) {
      final x = 10.0 + i * 42;
      box(c, x, 78, 42, 21, 2, steel);
      oval(c, x + 21, 80, 35, 9, darkSteel);
      box(c, x + 5, 74, 24, 9, 1, honey);
      for (var j = 0; j < 5; j++) {
        line(c, x + 7 + j * 4, 74, x + 7 + j * 4, 82, darkSteel, .8);
      }
      line(c, x + 27, 76, x + 37, 67, darkSteel, 2);
      box(c, x + 33, 65, 7, 3, 1, _setWood);
      for (var j = 0; j < 3; j++) {
        final phase = (t * .8 + j / 3) % 1;
        oval(c, x + 12 + j * 6, 75 - phase * 10, 2, 1.5,
            _setPaper.withAlpha(((1 - phase) * 150).round()));
      }
    }
    box(c, 103, 82, 60, 14, 2, steel);
    for (var i = 0; i < 9; i++) {
      line(c, 107 + i * 6, 83, 107 + i * 6, 91, darkSteel, 1);
    }
    for (var i = 0; i < 5; i++) {
      oval(c, 112 + i * 9, 82 - i % 2 * 2, 9, 6, honey);
    }
    box(c, 191, 48, 83, 31, 2, darkSteel);
    for (var i = 0; i < 3; i++) {
      oval(c, 207 + i * 23, 62, 11, 8, honey);
      box(c, 201 + i * 23, 71, 12, 1, 0, _setPaper);
    }
    for (var i = 0; i < 3; i++) {
      box(c, 221 + i * 10, 86, 6, 11, 2, i.isEven ? _setWood : honey);
      box(c, 222 + i * 10, 83, 4, 4, 1, _setPaper);
    }
    _setLight(c, 179, _setPaper);
    _setCounter(c, 100, const Color(0xff869b89));
  }

  void _drawFoodCartSet(Canvas c, double t) {
    _setRoom(c, const Color(0xffe6cdaf), const Color(0xffc5ad94), horizon: 91);
    for (var i = 0; i < 9; i++) {
      oval(
          c, i * 39.0, 72, 66, 18 + (i % 3) * 4.0, const Color(0xff90a397));
    }
    box(c, 0, 73, 300, 17, 0, const Color(0xff9bb9b7));
    for (var i = 0; i < 12; i++) {
      final x = (i * 29 + t * 9) % 300;
      line(c, x, 78 + i % 3 * 3, x + 9, 78 + i % 3 * 3,
          const Color(0xffc9d6c7), 1);
    }
    // Leave open pavement between carts so their frames and wheels read clearly.
    void cart(
        double x, double base, double scale, Color frame, Color canopy) {
      c.save();
      c.translate(x, base);
      c.scale(scale);
      oval(c, 41, 0, 100, 6, const Color(0x296d6755));
      for (final wheel in [14.0, 70.0]) {
        dot(c, wheel, -7, 8, _ink);
        dot(c, wheel, -7, 5.4, const Color(0xffcfcbc0));
        line(c, wheel - 4, -7, wheel + 4, -7, frame, 1);
        line(c, wheel, -11, wheel, -3, frame, 1);
        dot(c, wheel, -7, 1.8, _ink);
      }
      line(c, 77, -28, 86, -35, _ink, 2.5);
      line(c, 86, -35, 94, -35, _setWood, 3);
      box(c, 3, -34, 75, 22, 3, frame);
      box(c, 3, -33, 75, 3, 1, _setPaper);
      box(c, 12, -30, 48, 13, 2, canopy);
      line(c, 9, -14, 74, -14, _ink, 1.3);
      box(c, 0, -38, 81, 4, 1, _setWood);
      for (final pole in [5.0, 73.0]) {
        line(c, pole, -38, pole, -67, _setWood, 2);
      }
      fill(
          c,
          Path()
            ..moveTo(-3, -61)
            ..lineTo(4, -70)
            ..lineTo(72, -70)
            ..lineTo(82, -61)
            ..close(),
          canopy);
      for (var i = 0; i < 8; i++) {
        box(c, -2 + i * 10, -62, 10, 4, 1, i.isEven ? canopy : _setPaper);
      }
      box(c, 12, -43, 31, 5, 1, _ink);
      for (var i = 0; i < 4; i++) {
        final sx = 15 + i * 7.0;
        line(c, sx, -41, sx + 4, -48, _setWood, 1);
        oval(c, sx + 2, -45, 4, 3, const Color(0xffc9834d));
      }
      for (var i = 0; i < 2; i++) {
        box(c, 54 + i * 8, -47, 5, 9, 1, i == 0 ? _setPaper : canopy);
        box(c, 55 + i * 8, -49, 3, 2, 1, _setWood);
      }
      for (var i = 0; i < 2; i++) {
        final phase = (t * .9 + i * .5) % 1;
        final sx = 23 + i * 11.0;
        final sy = -47 - phase * 9;
        outline(
            c,
            Path()
              ..moveTo(sx, sy)
              ..quadraticBezierTo(sx + 3, sy - 2, sx + 1, sy - 5),
            _setPaper.withAlpha((165 * (1 - phase)).round()),
            1.2);
      }
      c.restore();
    }
    cart(11, 119, .94, const Color(0xff667f76), const Color(0xffc17f68));
    cart(219, 106, .77, const Color(0xff967453), const Color(0xff839784));
  }

  void _drawCafeSet(Canvas c) {
    _setRoom(c, const Color(0xffefe3d3), const Color(0xffbea389));
    _setWindow(c, 16, 45, 84, 47);
    box(c, 205, 68, 40, 30, 3, const Color(0xff58746b));
    box(c, 209, 72, 32, 6, 1, _setPaper);
    line(c, 222, 79, 222, 85, _setInk, 2);
    box(c, 215, 88, 13, 7, 2, _setPaper);
    box(c, 209, 95, 31, 2, 1, _setInk);
    box(c, 251, 83, 16, 15, 2, _setWood);
    oval(c, 259, 78, 14, 13, const Color(0xffa78568));
    _setLight(c, 134, _setPaper);
    _setCounter(c, 99, _setWood);
    for (var i = 0; i < 3; i++) {
      box(c, 123 + i * 15, 88, 9, 8, 2, _setPaper);
    }
  }

  void _drawDiningSet(Canvas c) {
    // 食堂大厅：暖米白墙 + 深青绿瓷砖取餐背景 + 挂式菜单屏；前景中央留给就餐者与餐盘。
    _setRoom(c, const Color(0xfff3efe4), const Color(0xffc7c4b5), horizon: 104);
    // 绿色瓷砖取餐背景（配色对齐 dining_art 道具）。
    box(c, 0, 56, 300, 44, 0, const Color(0xff487860));
    for (var gx = 12.0; gx < 300; gx += 12) {
      line(c, gx, 56, gx, 100, const Color(0xffc8ddd0), .7);
    }
    for (final gy in [66.0, 76.0, 86.0, 96.0]) {
      line(c, 0, gy, 300, gy, const Color(0xffc8ddd0), .7);
    }
    for (var gx = 18.0; gx < 300; gx += 24) {
      box(c, gx, 57, 11, 42, 0, const Color(0xff7ba88e).withAlpha(46));
    }
    line(c, 0, 100, 300, 100, const Color(0xff354840), 1.2);
    // 两块挂式菜单屏：吊杆从顶面落到边框。
    for (final mx in [36.0, 218.0]) {
      line(c, mx + 8, 34, mx + 8, 42, _setInk, 1.4);
      line(c, mx + 38, 34, mx + 38, 42, _setInk, 1.4);
      box(c, mx, 42, 46, 22, 2, _setInk);
      box(c, mx + 3, 45, 40, 16, 1, _setPaper);
      line(c, mx + 6, 49, mx + 38, 49, const Color(0xff79a88f), 1.2);
      line(c, mx + 6, 53, mx + 30, 53, const Color(0xffc1a06b), 1.2);
      line(c, mx + 6, 57, mx + 34, 57, const Color(0xff9c7a5f), 1.2);
    }
    _setLight(c, 145, _setPaper);
    _setCounter(c, 98, const Color(0xff9c7a5f));
    // 餐盘点落在柜台台面上，带投影。
    for (var i = 0; i < 6; i++) {
      final px = 34 + i * 47.0;
      oval(c, px, 100, 20, 4, const Color(0xff8a6a50));
      oval(c, px, 97, 18, 5, _setPaper);
      oval(c, px, 96, 11, 3, const Color(0xffcf9660));
    }
    // 两侧餐椅靠背，中央不挡人物；椅脚落地带接触阴影。
    for (final cx in [10.0, 276.0]) {
      oval(c, cx + 7, 140, 16, 2.4, const Color(0x2b756659));
      for (final dx in [1.0, 12.0]) {
        line(c, cx + dx, 123, cx + dx, 140, _setInk, .8);
      }
      box(c, cx, 120, 14, 5.4, 1, const Color(0xffbea177));
      box(c, cx - .5, 131, 15, 2.5, .5, const Color(0xffd9bb8a));
    }
    if (id == 'newYearTable' || source == 'newYearTable') {
      // Winter-only lobby decoration from the photo, not a year-round prop.
      const green = Color(0xff456454);
      const gold = Color(0xffe2bd74);
      box(c, 276, 113, 9, 9, 1, const Color(0xffa8836e));
      for (var i = 0; i < 5; i++) {
        final w = 9 + 5 * i.toDouble();
        fill(c, Path()..moveTo(280, 70 + 8.0*i)
          ..lineTo(280 - w/2, 86 + 7.0*i)
          ..lineTo(280 + w/2, 86 + 7.0*i)..close(),green);
        dot(c, 276.0 + i % 3 * 3, 84 + i*6.6, 1.35, gold);
      }
      dot(c, 280, 69, 2.4, gold);
    }
    if (id.startsWith('dining:')) {
      final (symbol, accent) = switch (id) {
        'dining:salad' => (Icons.eco_rounded, const Color(0xff4f805a)),
        'dining:noodles' => (
            Icons.ramen_dining_rounded,
            const Color(0xff9e6941)
          ),
        'dining:sandwich' => (
            Icons.bakery_dining_outlined,
            const Color(0xffad844b)
          ),
        'dining:steak' => (
            Icons.outdoor_grill_rounded,
            const Color(0xff875449)
          ),
        _ => (Icons.dinner_dining_rounded, const Color(0xffa55241))
      };
      box(c, 99, 46, 102, 26, 2, accent);
      box(c, 102, 49, 96, 20, 1, const Color(0xffffeed1));
      glyph(c, symbol, 150, 59, 17, accent);
      for (final xx in [113.0, 176.0]) {
        line(c, xx, 60, xx + 10, 60, accent, 1.5);
      }
    }
  }

  void _drawConvenienceStoreSet(Canvas c) {
    const fmGreen = Color(0xff3d8a64),
        fmBlue = Color(0xff3b7fa0),
        shopWhite = Color(0xfffaf7f1),
        fridgeInk = Color(0xff7a9da4),
        fridgeGlass = Color(0xffdbeef0);
    final night = sceneLighting == CampusSceneLighting.midnight ||
        sceneLighting == CampusSceneLighting.evening;
    _setRoom(c, shopWhite, night ? const Color(0xffb7c9c9) :
        const Color(0xffdce5e4), horizon: 106);
    // White fascia and clear parallel brand stripes.
    box(c, 0, 34, 300, 29, 0, shopWhite);
    box(c, 0, 36, 300, 4, 0, fmGreen);
    box(c, 0, 54, 300, 4, 0, fmBlue);
    // Vector wordmark keeps the sign legible on all platforms.
    const wordmark = [
      ['1111', '1000', '1110', '1000', '1000'], // F
      ['0110', '0001', '0111', '1001', '0111'], // a
      ['00000', '11010', '10101', '10101', '10101'], // m
      ['1', '0', '1', '1', '1'], // i
      ['10', '10', '10', '10', '01'], // l
      ['0000', '1001', '0111', '0001', '1110'], // y
      ['10001', '11011', '10101', '10001', '10001'], // M
      ['0110', '0001', '0111', '1001', '0111'], // a
      ['0000', '1011', '1100', '1000', '1000'], // r
      ['0100', '1110', '0100', '0100', '0011'], // t
    ];
    var wordX = 119.0;
    for (final letter in wordmark) {
      for (final (row, pixels) in letter.indexed) {
        for (var column = 0; column < pixels.length; column++) {
          if (pixels[column] == '1') {
            box(c, wordX + column * 1.35, 43 + row * 1.45,
                1.38, 1.48, .15, fmBlue);
          }
        }
      }
      wordX += (letter.first.length + 1) * 1.35;
    }
    // Low white gondolas on the left; glass-front drink coolers at right.
    for (var i = 0; i < 2; i++) {
      final x = 10.0 + 64 * i;
      box(c, x, 65, 59, 41, 1.5, const Color(0xffe4edeb));
      box(c, x, 65, 59, 3, 0, i == 0 ? fmGreen : fmBlue);
      for (var row = 0; row < 3; row++) {
        final y = 71.0 + 11 * row;
        box(c, x + 3, y, 53, 9, .5, shopWhite);
        for (var pkg = 0; pkg < 7; pkg++) {
          final h = 4.0 + ((pkg * 3 + row) % 4);
          final colors = [fmGreen, fmBlue, const Color(0xffe1b788),
            const Color(0xffb8dacf)];
          box(c, x + 6 + 7 * pkg, y + 8 - h, 4, h, .5,
              colors[(row + pkg + i) % colors.length]);
        }
      }
    }
    box(c, 159, 62, 98, 48, 2, shopWhite);
    box(c, 159, 62, 98, 4, 1, fmBlue);
    for (var door = 0; door < 3; door++) {
      final x = 163.0 + 31 * door;
      box(c, x, 68, 28, 36, 1, fridgeGlass);
      for (var row = 0; row < 3; row++) {
        final y = 73.0 + 10 * row;
        for (var b = 0; b < 5; b++) {
          final bx = x + 3 + b * 4.3;
          box(c, bx, y, 3, 5, .7, switch ((door+row+b)%3) {
            0 => fmGreen.withAlpha(160),
            1 => fmBlue.withAlpha(150),
            _ => shopWhite,
          });
          box(c, bx+.6, y - 1, 1.8, 1, .2, shopWhite);
        }
        line(c, x + 1, y + 5, x + 26, y + 5, fridgeInk, .45);
      }
      line(c, x + 24, 81, x + 24, 92, fridgeInk, .9);
    }
    box(c, 265, 66, 29, 44, 1.5, shopWhite);
    box(c, 268, 69, 23, 38, .5, night ? const Color(0xff293c57) :
        const Color(0xffc3d9e0));
    if (night) {
      for (var i = 0; i < 3; i++) {
        dot(c, 270 + 6.4 * i, 87.5 + i % 2 * 4, .8,
            const Color(0xffefc98a));
      }
      oval(c, 277, 111, 28, 3, const Color(0x55fcdfa5));
    }
    line(c, 279, 70, 279, 107, fridgeInk, .9);
    line(c, 276, 86, 276, 91, fmBlue, 1);
    if (spec.activity != CampusSceneActivity.serveOden) {
      box(c, 16, 117, 83, 14, 1.8, shopWhite);
      box(c, 16, 116, 83, 3, 1, fmGreen);
      box(c, 16, 128, 83, 2, 1, fmBlue);
      box(c, 73, 110, 17, 9, 1, fridgeInk);
    }
  }
}
