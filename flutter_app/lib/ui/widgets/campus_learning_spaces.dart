part of 'campus_event_scene.dart';

// ── 背景 · 室内公共与自习空间 ──
// 英文：Indoor common & study spaces.
// 绘制 setting：图书馆、自习区、研讨长桌、教授办公室、宿舍休闲客厅、公告栏、露台、连廊、科研工位等室内背景。
// 入口方法：_drawCampusSpace(Canvas c, CampusSetting room)。
// 对照参考图库：reference_images/DKU/ 的 02 教学楼与教室、03 实验室与机房、04 图书馆与自习、06 宿舍与生活空间、08 公共大厅与连廊、09 社团活动与展览。
// 分工：本文件只画背景家具与环境；前景的椅子、人物、道具由动作层（campus_*_actions.dart）绘制。

// Keep furniture behind the action plane. The foreground is reserved for the
// choreography's chairs, actors and props, including the computer being used.
extension _CampusLearningSpaces on _EventPainter {
  /// Room floors are stationary, with perspective joints receding into
  /// the baseboard. Keep grain and seams below the action layer.
  void _drawInteriorFloor(Canvas c, double horizon, Color tone,
      {bool tiles = false}) {
    final area = Rect.fromLTRB(0, horizon, 300, 162);
    final far = Color.lerp(tone, const Color(0xff354840), .24)!;
    final near = Color.lerp(tone, const Color(0xffefe4cf), .12)!;
    c.drawRect(area, Paint()
      ..shader = ui.Gradient.linear(area.topLeft, area.bottomLeft, [far, near]));
    final grout = Color.lerp(tone, const Color(0xff354840), .34)!;
    double previous = horizon;
    for (var row = 1; row <= 5; row++) {
      final depth = row / 5;
      final y = horizon + area.height * depth * depth;
      line(c, 0, y, 300, y, grout.withAlpha(94), .45);
      for (var col = -4; col <= 4; col++) {
        final index = col + (tiles || row.isEven ? 0.0 : .5);
        final pitch = tiles ? 49.0 : 78.0;
        final x0 = 150 + index * pitch * (.46 + (previous - horizon) / area.height * .54);
        final x1 = 150 + index * pitch * (.46 + depth * depth * .54);
        line(c, x0, previous, x1, y, grout.withAlpha(78), .48);
      }
      previous = y;
    }
  }

  void _drawCampusSpace(Canvas c, CampusSetting room) {
    const plaster = Color(0xfff3efe7),
        timber = Color(0xffbb926e),
        edge = Color(0xff756659),
        glass = Color(0xffc1dadd),
        metal = Color(0xff667b7b),
        mint = Color(0xff83a299),
        linen = Color(0xffeee6d2),
        slate = Color(0xff43565a),
        carpet = Color(0xffd2c9bb),
        forest = Color(0xff729582),
        ochre = Color(0xffd3aa69),
        rose = Color(0xffbd8d84);
    void rect(double x, double y, double w, double h, Color col,
            [double rad = 0]) =>
        box(c, x, y, w, h, rad, col);
    void panel(
        double x, double y, double w, double h, Color frame, Color inside) {
      rect(x, y, w, h, frame, 1.2);
      rect(x + 2, y + 2, w - 4, h - 4, inside, .6);
    }

    void glazing(double x, double y, double w, double h, int bays) {
      final night = sceneLighting == CampusSceneLighting.midnight;
      final dusk = sceneLighting == CampusSceneLighting.evening;
      final pane = night ? const Color(0xff263553) :
          dusk ? const Color(0xff758ca3) : glass;
      rect(x, y, w, h, pane);
      for (var i = 0; i < bays; i++) {
        final gx = x + w * i / bays;
        oval(c, gx + w / bays * .52, y + h * .79, w / bays * .92,
            h * .30, night ? const Color(0xff34485a) : mint);
        if (night || dusk) {
          rect(gx + w / bays * .4, y + h * .71, 1.2, 1.3, ochre, .25);
        }
        rect(gx, y, 2, h, plaster);
      }
      rect(x, y + h * .43, w, 1.4, plaster);
      rect(x, y + h - 3, w, 3, metal);
    }

    // Soft contact shadow under grounded furniture where the feet meet the floor.
    void contact(double x, double y, double w) =>
        oval(c, x + w / 2, y, w, 2.6, const Color(0x2b756659));


    void desk(double x, double y, double w, [Color color = timber]) {
      contact(x, y + 13, w);
      rect(x, y, w, 3, color, 1);
      for (final foot in [x + 3, x + w - 5]) {
        rect(foot, y + 3, 2, 10, metal);
      }
    }

    void chair(double x, double y, [Color color = mint]) {
      contact(x - 1, y + 14, 12);
      rect(x, y, 10, 8, color, 2);
      rect(x - 1, y + 8, 12, 2, edge, 1);
      rect(x + 1, y + 10, 1.5, 4, metal);
      rect(x + 8, y + 10, 1.5, 4, metal);
    }

    void bookcase(double x, double y, double w, double h) {
      rect(x, y, w, h, timber);
      for (var j = 0; j < 3; j++) {
        final yy = y + 2 + j * (h - 3) / 3;
        rect(x + 2, yy, w - 4, (h - 6) / 3, edge);
        for (var i = 0; i < (w - 6) ~/ 4; i++) {
          final ht = (h - 6) / 3 - 2 - (i + j) % 3;
          rect(x + 3 + i * 4, yy + (h - 6) / 3 - ht, 2.7, ht,
              [linen, mint, rose, ochre][(i + j) % 4]);
        }
      }
    }

    void pendant(double x, double y, Color tone) {
      line(c, x, 34, x, y, metal, .9);
      fill(
          c,
          Path()
            ..moveTo(x - 7, y + 5)
            ..lineTo(x - 3, y)
            ..lineTo(x + 3, y)
            ..lineTo(x + 7, y + 5)
            ..close(),
          tone);
      rect(x - 4, y + 5, 8, 1.4, linen, 1);
    }

    void tree(double x, double y, double scale) {
      c.save();
      c.translate(x, y);
      c.scale(scale);
      line(c, 0, 0, 0, -27, edge, 3);
      line(c, 0, -17, -7, -25, edge, 1.6);
      oval(c, -3, -34, 26, 28, forest);
      oval(c, 4, -37, 18, 22, mint);
      c.restore();
    }

    void board(double x, double y, double w, double h) {
      panel(x, y, w, h, metal, linen);
      for (var i = 0; i < 3; i++) {
        rect(x + 6, y + 6 + i * 4, w * (.45 - i * .07), 1.2, metal);
      }
      for (var i = 0; i < 4; i++) {
        rect(x + w * .59 + i * w * .076, y + h - 6 - i * 2.0, 3, 3.0 + i * 2,
            mint);
      }
    }

    void plant(double x, double y) {
      rect(x - 4, y, 8, 6, rose, 1);
      line(c, x, y, x, y - 10, forest, 1);
      oval(c, x - 3, y - 7, 6, 4, forest);
      oval(c, x + 2, y - 10, 6, 4, mint);
    }

    // Modular lounge sofa: body back, seat cushion, armrests and short feet.
    void sofa(double x, double topY, double w, Color body, Color cushion) {
      rect(x, topY, w, 17, body, 3);
      rect(x + 3, topY + 9, w - 6, 8, cushion, 3);
      rect(x - 2, topY + 7, 7, 10, body, 2);
      rect(x + w - 5, topY + 7, 7, 10, body, 2);
      rect(x + 5, topY + 17, 3, 3, edge);
      rect(x + w - 8, topY + 17, 3, 3, edge);
    }

    // Round side table with pedestal and floor foot (white lounge tables).
    void roundTable(double x, double y, double w, Color top) {
      oval(c, x + w / 2, y, w, 5, top);
      rect(x + w / 2 - 1, y, 2, 9, metal);
      oval(c, x + w / 2, y + 9, w * .5, 3, metal);
    }

    void indoor([Color floor = carpet]) {
      rect(0, 34, 300, 78, plaster);
      _drawInteriorFloor(c, 108, floor,
          tiles: room != CampusSetting.dormGaming &&
              room != CampusSetting.dormLounge &&
              room != CampusSetting.readingWindows);
      rect(0, 106, 300, 3, edge);
    }

    void outdoors() {
      final isNight = sceneLighting == CampusSceneLighting.midnight;
      final isEvening = sceneLighting == CampusSceneLighting.evening;
      if (isEvening) {
        c.drawRect(
          const Rect.fromLTWH(0, 34, 300, 77),
          Paint()
            ..shader = ui.Gradient.linear(
              const Offset(0, 34),
              const Offset(0, 96),
              const [Color(0xfff0b795), Color(0xfffbe0b8)],
            ),
        );
        oval(c, 225, 62, 22, 14, const Color(0xfffff0cc));
      } else if (isNight) {
        c.drawRect(
          const Rect.fromLTWH(0, 34, 300, 77),
          Paint()
            ..shader = ui.Gradient.linear(
              const Offset(0, 34),
              const Offset(0, 96),
              const [Color(0xff243652), Color(0xff3c5472)],
            ),
        );
      } else {
        rect(0, 34, 300, 77, glass);
      }
      rect(
          0,
          89,
          300,
          73,
          isNight
              ? const Color(0xff425954)
              : isEvening
                  ? const Color(0xff8fa382)
                  : const Color(0xffb2c49d));
      rect(
          0,
          109,
          300,
          53,
          isNight
              ? const Color(0xff77716c)
              : isEvening
                  ? const Color(0xffcfb8a1)
                  : const Color(0xffd8ceba));
      rect(0, 107, 300, 2, isNight ? const Color(0xff9aa4ad) : linen);
      for (final x in [32.0, 160.0, 276.0]) {
        line(
            c,
            x,
            110,
            x - 16,
            162,
            isNight
                ? const Color(0xff625e5b)
                : isEvening
                    ? const Color(0xffb8a08a)
                    : const Color(0xffc8bda9),
            .7);
      }
    }

    switch (room) {
      case CampusSetting.tieredHall:
      case CampusSetting.seminarRoom:
        _teachingRoom(c, room, progress);
      case CampusSetting.dormGaming:
        indoor(const Color(0xffcbbbaa));
        // Raised bed and ladder on one side, a second desk under the window.
        rect(6, 52, 86, 5, timber);
        rect(10, 47, 78, 5, linen, 2);
        rect(12, 45, 15, 4, mint, 2);
        for (final x in [7.0, 85.0]) {
          rect(x, 47, 3, 58, edge);
        }
        for (final x in [28.0, 40.0]) {
          rect(x, 53, 2, 49, timber);
        }
        for (var i = 0; i < 6; i++) {
          rect(28, 58 + i * 7, 14, 1.7, edge);
        }
        glazing(188, 42, 96, 45, 4);
        desk(203, 94, 69);
        plant(253, 87);
        panel(105, 53, 39, 24, timber, linen);
        for (var i = 0; i < 4; i++) {
          rect(
              109 + i * 8, 57 + i % 2 * 4, 6, 9, [rose, ochre, mint, slate][i]);
        }
        rect(156, 59, 15, 42, timber);
        rect(158, 62, 11, 36, linen);
      case CampusSetting.groupGaming:
        indoor();
        glazing(12, 41, 153, 52, 5);
        panel(178, 45, 85, 34, metal, linen);
        for (var i = 0; i < 4; i++) {
          rect(184 + i * 15, 51, 10, 7, [mint, rose, ochre, glass][i]);
        }
        desk(22, 94, 87);
        chair(30, 91);
        chair(77, 91);
        board(213, 83, 33, 18);
        contact(272, 111, 22);
        rect(272, 42, 22, 69, slate, 1);
        rect(275, 46, 16, 45, glass);
        rect(275, 94, 5, 1, linen);
      case CampusSetting.dormLounge:
        indoor();
        glazing(110, 44, 78, 46, 3);
        for (final x in [15.0, 213.0]) {
          rect(x, 82, 66, 19, mint, 4);
          rect(x + 3, 94, 60, 11, forest, 3);
          rect(x - 2, 92, 8, 13, forest, 2);
          rect(x + 61, 92, 8, 13, forest, 2);
          rect(x + 6, 104, 3, 4, edge);
          rect(x + 56, 104, 3, 4, edge);
        }
        desk(130, 98, 37);
        pendant(151, 62, ochre);
        contact(183, 111, 26);
        rect(185, 101, 22, 10, timber, 1.4);
        rect(184, 100, 24, 2, linen, .7);
        plant(193, 94);
      case CampusSetting.stadiumStand:
        _dkuPhotoStadium(c);
      case CampusSetting.parcelDesk:
        indoor();
        for (var bay = 0; bay < 3; bay++) {
          final x = 9 + bay * 94.0;
          for (final rail in [x, x + 86]) {
            rect(rail, 45, 2, 60, metal);
          }
          for (var j = 0; j < 3; j++) {
            final yy = 62 + j * 17.0;
            rect(x, yy, 88, 2.4, slate);
            for (var i = 0; i < 3; i++) {
              final xx = x + 4 + i * 26.0, h = 7.0 + (i + j + bay) % 4;
              rect(xx, yy - h, 22, h, timber);
              rect(xx + 9, yy - h, 3, h, ochre);
              rect(xx + 2, yy - 5, 5, 3, linen);
            }
          }
        }
      case CampusSetting.deliveryLocker:
        outdoors();
        rect(18, 49, 266, 8, slate);
        rect(23, 57, 5, 49, metal);
        rect(275, 57, 5, 49, metal);
        // Banks to either side of the touch terminal. The foreground handles the active door.
        rect(39, 60, 222, 46, metal, 2);
        for (var row = 0; row < 3; row++) {
          for (var col = 0; col < 9; col++) {
            if (col == 4) continue;
            final xx = 42 + col * 24.0, yy = 63 + row * 13.0;
            rect(xx, yy, 22, 12, linen, 1);
            rect(xx + 16, yy + 4, 3, 1.6, metal);
            rect(xx + 2, yy + 2, 4, 1.3, mint);
          }
        }
        rect(140, 64, 22, 38, slate, 1);
        panel(142, 68, 18, 14, edge, glass);
        for (var i = 0; i < 6; i++) {
          dot(c, 145 + (i % 3) * 4, 88 + (i ~/ 3) * 4, 1, linen);
        }
      case CampusSetting.tieredCinema:
        rect(0, 34, 300, 128, const Color(0xff3b4253));
        rect(0, 112, 300, 50, const Color(0xff676674));
        rect(75, 43, 146, 45, slate, 1);
        rect(79, 46, 138, 38, glass);
        fill(
            c,
            Path()
              ..moveTo(79, 78)
              ..lineTo(112, 53)
              ..lineTo(149, 75)
              ..lineTo(182, 58)
              ..lineTo(217, 78)
              ..lineTo(217, 84)
              ..lineTo(79, 84)
              ..close(),
            forest);
        dot(c, 173 + progress * 12, 56, 4, linen);
        rect(130, 90, 35, 1.2, ochre);
        for (var i = 0; i < 3; i++) {
          final y = 91 + i * 7.0;
          for (final x in [
            10.0,
            30.0,
            50.0,
            70.0,
            90.0,
            196.0,
            216.0,
            236.0,
            256.0,
            276.0
          ]) {
            rect(x, y, 13, 6, const Color(0xff7d7580), 2);
          }
          rect(109 - i * 3, y + 4, 4, 1.6, ochre);
          rect(184 + i * 3, y + 4, 4, 1.6, ochre);
        }
        line(c, 52, 34, 52, 47, metal, 1.5);
        rect(45, 46, 15, 5, slate, 1);
        dot(c, 59, 48.5, 1.5, linen);
      case CampusSetting.quietCarrels:
        indoor(const Color(0xffc3c6c7));
        // 两侧书架夹出自习过道（对照 04-01 书架间自习桌），柜脚贴地并补接触阴影。
        contact(4, 107, 34);
        bookcase(4, 46, 34, 61);
        contact(262, 107, 34);
        bookcase(262, 46, 34, 61);
        // 后侧墙面告示板。
        panel(120, 48, 60, 26, timber, linen);
        rect(126, 54, 30, 2, metal);
        rect(126, 60, 38, 2, metal);
        rect(126, 66, 24, 2, metal);
        // 一排单人隔间：高隔板、桌面台灯/笔记本/水杯，座椅落地。
        for (var i = 0; i < 4; i++) {
          final x = 52 + i * 47.0;
          contact(x, 107, 43);
          desk(x, 95, 43);
          // 隔间侧隔板，从桌面升至椅背高度。
          rect(x - 1.5, 74, 2.5, 24, timber);
          rect(x + 41, 74, 2.5, 24, timber);
          // 桌面台灯、笔记本与水杯。
          line(c, x + 8, 95, x + 8, 85, metal, 1);
          rect(x + 4, 82, 8, 3, slate, 1);
          rect(x + 20, 89, 12, 5, slate);
          rect(x + 22, 85, 8, 4, glass);
          dot(c, x + 36, 92, 2.2, ochre);
          chair(x + 14, 96);
        }
      case CampusSetting.avLounge:
        indoor(slate);
        for (var i = 0; i < 12; i++) {
          rect(i * 25.0, 39, 22, 57, i.isEven ? slate : metal, 1);
        }
        panel(87, 45, 124, 40, edge, glass);
        rect(93, 76, 112, 3, slate);
        for (var i = 0; i < 22; i++) {
          final h = 3 + 10 * math.sin(i + progress * 9).abs();
          rect(96 + i * 4.9, 62 - h / 2, 2, h, mint);
        }
        for (final x in [48.0, 235.0]) {
          rect(x, 58, 16, 39, edge, 1);
          dot(c, x + 8, 69, 4, slate);
          dot(c, x + 8, 85, 6, slate);
        }
        for (final x in [18.0, 81.0, 193.0, 255.0]) {
          chair(x, 98, rose);
        }
      case CampusSetting.facultyMapOffice:
        indoor();
        bookcase(7, 46, 44, 57);
        panel(66, 43, 105, 42, timber, linen);
        for (var i = 0; i < 6; i++) {
          line(c, 70 + i * 15, 47, 83 + i * 12, 81, metal, .8);
        }
        outline(
            c,
            Path()
              ..moveTo(69, 62)
              ..cubicTo(90, 43, 104, 82, 137, 60)
              ..lineTo(167, 65),
            mint,
            2.6);
        for (final p in [
          const Offset(88, 56),
          const Offset(123, 67),
          const Offset(150, 63)
        ]) {
          dot(c, p.dx, p.dy, 1.6, rose);
        }
        glazing(193, 43, 88, 37, 3);
        desk(188, 95, 84);
        chair(232, 84);
        plant(268, 89);
        for (var i = 0; i < 3; i++) {
          rect(193, 89 - i * 2.0, 20, 2, [linen, glass, ochre][i]);
        }
      case CampusSetting.bayBalcony:
      case CampusSetting.bayBikePath:
        final isNight = sceneLighting == CampusSceneLighting.midnight;
        final isEvening = sceneLighting == CampusSceneLighting.evening;
        final waterTone = isNight
            ? const Color(0xff314864)
            : isEvening
                ? const Color(0xff7fa2b8)
                : const Color(0xff93b7b7);
        final rippleTone = isNight
            ? const Color(0xff6b86a4)
            : isEvening
                ? const Color(0xfff5d4a6)
                : glass;
        final hedgeTone = isNight
            ? const Color(0xff3b5251)
            : isEvening
                ? const Color(0xff5a7a6a)
                : forest;
        final pathTone = isNight
            ? const Color(0xff84726c)
            : isEvening
                ? const Color(0xffc28e72)
                : const Color(0xffc6977b);
        outdoors();
        rect(0, 68, 300, 30, waterTone);
        for (var i = 0; i < 15; i++) {
          rect(i * 21.0, 77 + (i % 4) * 4.0, 11, 1, rippleTone);
        }
        for (var i = 0; i < 13; i++) {
          oval(c, i * 26.0, 68 - (i % 3) * 2, 31, 10, hedgeTone);
        }
        if (room == CampusSetting.bayBalcony) {
          rect(0, 35, 13, 77, timber);
          rect(286, 35, 14, 77, timber);
          rect(0, 34, 300, 7, edge);
          rect(0, 101, 300, 61, const Color(0xffc3ab8f));
          for (var i = 0; i < 8; i++) {
            rect(12 + i * 39.0, 83, 2, 23, metal);
          }
          rect(0, 82, 300, 2.4, metal);
          for (var i = 0; i < 5; i++) {
            line(c, 0, 110 + i * 11, 300, 110 + i * 11, timber, .8);
          }
        } else {
          rect(0, 94, 300, 15, hedgeTone);
          rect(0, 109, 300, 53, pathTone);
          for (var i = 0; i < 6; i++) {
            rect(5 + i * 53.0, 148, 26, 1.5, linen);
          }
          tree(14, 105, .8);
          tree(282, 105, .9);
          for (final x in [38.0, 78.0, 218.0, 258.0]) {
            rect(x, 91, 2, 15, edge);
          }
          line(c, 0, 94, 300, 94, timber, 1);
        }
      case CampusSetting.bayRoundRoom:
        indoor(timber);
        for (var i = 0; i < 7; i++) {
          final x = 6 + i * 41.0, dy = (i - 3).abs() * 2.0;
          glazing(x, 41 + dy, 41, 43 - dy, 1);
          rect(x, 69, 40, 11, glass);
          rect(x, 75, 40, 1, mint);
        }
        for (final x in [26.0, 209.0]) {
          desk(x, 97, 57);
          chair(x + 8, 91, slate);
          chair(x + 38, 91, slate);
        }
        pendant(149, 61, linen);
      case CampusSetting.projectionStudio:
        indoor();
        glazing(3, 43, 57, 55, 3);
        panel(76, 44, 130, 48, metal, linen);
        rect(80, 48, 122, 5, _campusBlue);
        rect(82, 57, 23, 30, glass);
        rect(110, 57, 86, 20, plaster);
        for (var i = 0; i < 4; i++) {
          rect(114 + i * 18.0, 80, 14, 5,
              i == (progress * 8).floor() % 4 ? _campusGreen : mint, 1);
        }
        rect(228, 83, 38, 21, timber, 1);
        panel(236, 65, 18, 13, metal, glass);
        rect(244, 78, 2, 5, metal);
        line(c, 67, 34, 67, 45, metal, 1.6);
        rect(59, 44, 16, 6, slate, 1);
        dot(c, 74, 47, 1.7, linen);
      case CampusSetting.facultyOffice:
        indoor();
        contact(10, 107, 38);
        bookcase(10, 45, 38, 62);
        glazing(106, 42, 71, 46, 3);
        panel(202, 47, 21, 15, timber, linen);
        panel(230, 47, 18, 15, timber, linen);
        // 窗边等候区小沙发与边几（对照 08-09，办公桌仍为视觉主角）。
        contact(56, 107, 44);
        sofa(56, 88, 44, mint, linen);
        roundTable(96, 100, 18, linen);
        contact(186, 107, 83);
        desk(186, 94, 83);
        chair(223, 82);
        plant(263, 88);
        for (var i = 0; i < 3; i++) {
          rect(190, 93 - i * 2.0, 21 - i * 2, 2, [mint, linen, rose][i]);
        }
      case CampusSetting.cubicles:
        indoor(const Color(0xffc3c6c7));
        glazing(24, 40, 252, 31, 7);
        // Upper supply shelf and two articulated exhaust arms over the benches
        // (02 科研实验室排风臂工位).
        rect(20, 50, 260, 2, metal);
        for (var i = 0; i < 5; i++) {
          final sx = 26 + i * 52.0;
          rect(sx, 43, 12, 7, [linen, mint, rose, ochre, linen][i]);
        }
        for (final hx in [60.0, 240.0]) {
          line(c, hx, 34, hx - 6, 46, plaster, 2);
          line(c, hx - 6, 46, hx, 56, plaster, 2);
          oval(c, hx, 59, 12, 5, const Color(0xffdfe6e4));
        }
        for (var i = 0; i < 4; i++) {
          final x = 8.0 + i * 72;
          rect(x, 74, 69, 21, const Color(0xffc3cfce), 1);
          rect(x, 73, 69, 2, metal);
          rect(x + 5, 78, 7, 6, linen);
          rect(x + 16, 78, 6, 5, ochre);
          desk(x + 2, 94, 61);
          rect(x + 61, 83, 5, 22, metal);
          chair(x + 17, 95, slate);
        }
        // 工位下抽屉柜（对照 03-02 科研实验室排风臂工位）。
        box(c, 12, 100, 18, 16, 1, linen);
        line(c, 12, 106, 30, 106, metal, .8);
        line(c, 12, 112, 30, 112, metal, .8);
      case CampusSetting.atrium:
        indoor(linen);
        glazing(30, 34, 238, 67, 9);
        for (final x in [16.0, 87.0, 206.0, 276.0]) {
          rect(x, 34, 5, 68, plaster);
        }
        for (final y in [52.0, 76.0]) {
          rect(0, y, 84, 5, timber);
          rect(210, y, 90, 5, timber);
          for (final x in [4.0, 26.0, 48.0, 70.0, 215.0, 240.0, 266.0, 292.0]) {
            rect(x, y - 9, 1.2, 9, metal);
          }
          line(c, 0, y - 9, 83, y - 9, metal, 1);
          line(c, 210, y - 9, 300, y - 9, metal, 1);
        }
        for (var i = 0; i < 6; i++) {
          rect(114 + i * 4, 95 - i * 4, 90 - i * 8, 4, timber);
        }
        // 一层沙发组团：左侧深蓝双人沙发 + 绿椅 + 白圆桌；右侧蓝绿黄模块化
        // 座席（对照 08-07 蓝绿沙发、08-09 蓝黄绿模块化沙发+白色小圆桌）。
        // 组团贴背景两侧布置，留出中央前景站位。
        contact(10, 107, 66);
        sofa(10, 86, 66, const Color(0xff2f4f86), forest);
        chair(86, 96, forest);
        roundTable(60, 100, 22, linen);
        contact(216, 107, 44);
        sofa(216, 87, 44, mint, forest);
        rect(262, 92, 22, 14, ochre, 3);
        rect(264, 104, 3, 3, edge);
        roundTable(196, 100, 20, linen);
      case CampusSetting.readingWindows:
        indoor();
        // Floor-to-ceiling glazing along the back, split by white square
        // columns (04-02 落地窗阅览区彩色吊灯 / 04-03 阅览区黄椅长桌).
        glazing(0, 34, 300, 62, 10);
        for (final col in [28.0, 86.0, 144.0, 202.0, 260.0]) {
          rect(col, 34, 4, 74, plaster);
        }
        // White guardrail along the window at table height (04-03).
        line(c, 0, 88, 300, 88, plaster, 1.6);
        for (final rx in [20.0, 70.0, 120.0, 170.0, 220.0, 270.0]) {
          rect(rx, 80, 1.4, 8, plaster);
        }
        // Triangular pendants alternate navy, mint, yellow and blue, staggered
        // in depth like the reference row.
        final pendantTones = [
          const Color(0xff3d5a8c),
          mint,
          ochre,
          const Color(0xff5b8fb8),
          forest
        ];
        final drops = [46.0, 53.0, 46.0, 53.0, 48.0];
        for (var i = 0; i < 5; i++) {
          pendant(34 + i * 58.0, drops[i], pendantTones[i]);
        }
        // Two long light-wood tables with yellow chairs by the window.
        for (final dx in [18.0, 156.0]) {
          contact(dx, 107, 126);
          desk(dx, 94, 126, linen);
          chair(dx + 12, 96, ochre);
          chair(dx + 62, 96, ochre);
          chair(dx + 96, 96, ochre);
          // Stacked books and a small desk lamp rest on each table.
          rect(dx + 100, 91, 16, 3, mint);
          rect(dx + 104, 88, 12, 3, rose);
          line(c, dx + 40, 94, dx + 40, 84, metal, 1);
          rect(dx + 36, 81, 8, 3, slate, 1);
        }
        // White side cabinet and plant, leaving the central aisle clear.
        contact(267, 110, 23);
        rect(269, 83, 19, 26, plaster, 1);
        rect(267, 82, 23, 2, linen, .7);
        rect(271, 99, 15, 1, metal, .3);
        plant(279, 76);
        // Library B: a low tea table and a deep blue bench flank the aisle.
        contact(245, 127, 43);
        sofa(250, 105, 36, const Color(0xff66869e), const Color(0xff889dac));
        roundTable(221, 116, 23, linen);
        rect(228, 111, 6, 3, ochre, .5);
        // 绿灰几何地毯拼色方块（对照 04-03）。
        rect(20, 116, 40, 10, mint);
        rect(80, 116, 40, 10, carpet);
        rect(160, 116, 40, 10, ochre);
        rect(220, 116, 40, 10, carpet);
      case CampusSetting.teamStudy:
        indoor();
        // Linear ceiling lights over the shared long table.
        rect(70, 36, 52, 2.4, linen, 1);
        rect(178, 36, 52, 2.4, linen, 1);
        // Whiteboard wall on the left, fritted glass wall on the right
        // (08 研讨会议室白板长桌).
        board(10, 46, 116, 38);
        final night = sceneLighting == CampusSceneLighting.midnight;
        panel(176, 46, 114, 38, metal,
            night ? const Color(0xff414c61) : glass);
        for (var i = 0; i < 5; i++) {
          rect(180 + i * 21.0, 48, 1.6, 34, plaster);
        }
        // Shared rectangular long table with chairs on both approaches.
        contact(48, 107, 204);
        desk(48, 94, 204, timber);
        for (final cx in [72.0, 122.0, 172.0, 222.0]) {
          chair(cx, 96, mint);
        }
        // 桌面笔记本与水杯（对照 02-08 研讨长桌），道具落在桌面。
        rect(132, 88, 26, 6, slate);
        rect(135, 83, 20, 5, const Color(0xffb6d6dd));
        dot(c, 96, 91, 2.4, const Color(0xff7fb6c9));
        dot(c, 204, 91, 2.4, const Color(0xff7fb6c9));
      case CampusSetting.digitalHub:
        indoor(const Color(0xffc3c6c7));
        glazing(15, 35, 270, 40, 8);
        // Upper supply shelf running along the back wall (01 创新楼实验台长廊).
        rect(20, 52, 260, 2, metal);
        for (var i = 0; i < 6; i++) {
          final sx = 26 + i * 42.0;
          rect(sx, 45, 12, 7, [mint, rose, ochre, linen][i % 4]);
        }
        // Back-row bench stations: monitor on a stand above the worktop.
        for (final x in [21.0, 88.0, 166.0, 231.0]) {
          desk(x - 6, 89, 61, linen);
          panel(x, 67, 35, 20, slate, glass);
          rect(x + 15, 86, 4, 3, metal);
          chair(x + 9, 96, slate);
        }
        // 深色实验台台面、抽屉柜与左侧通风柜（对照 03-01 创新楼实验台长廊）。
        for (final x in [21.0, 88.0, 166.0, 231.0]) {
          rect(x - 6, 89, 61, 2, slate);
        }
        box(c, 26, 95, 16, 18, 1, linen);
        line(c, 26, 101, 42, 101, metal, .8);
        line(c, 26, 107, 42, 107, metal, .8);
        contact(2, 111, 24);
        box(c, 2, 58, 24, 51, 1, linen);
        box(c, 5, 62, 18, 18, 1, const Color(0xff9fb6b4));
        rect(6, 88, 16, 2, metal, .4);
        for (final x in [5.0, 20.0]) {
          rect(x, 108, 3, 3, metal, .5);
        }
      case CampusSetting.printCorner:
        indoor();
        panel(179, 42, 99, 49, timber, linen);
        for (var i = 0; i < 3; i++) {
          rect(184 + i * 30, 46, 24, 38, [mint, rose, ochre][i]);
          rect(188 + i * 30, 52, 14, 2, linen);
        }
        rect(22, 72, 107, 28, metal, 4);
        rect(25, 68, 103, 8, slate, 2);
        rect(33, 77, 76, 4, edge);
        rect(41, 81, 62, 18, linen);
        rect(48, 84, 28, 4, mint);
        for (final x in [29.0, 116.0]) {
          rect(x, 99, 4, 7, slate);
        }
      case CampusSetting.mediaBooth:
        indoor();
        rect(30, 38, 245, 66, slate);
        for (var i = 0; i < 24; i++) {
          rect(34 + i * 10, 41, 4, 59, metal);
        }
        panel(133, 45, 89, 40, edge, const Color(0xffacc6cb));
        desk(46, 93, 205);
        rect(67, 78, 6, 13, slate, 3);
        line(c, 70, 90, 70, 93, linen, 1);
        rect(66, 92, 8, 1.4, slate, .4);
        chair(171, 92, ochre);
        contact(232, 112, 31);
        rect(234, 98, 26, 14, timber, 1.2);
        rect(237, 100, 20, 6, slate, .7);
        dot(c, 253, 103, .7, mint);
        dot(c, 250, 103, .7, ochre);
      case CampusSetting.coveredWalk:
        outdoors();
        glazing(0, 57, 92, 40, 4);
        for (var i = 0; i < 7; i++) {
          final x = i * 48.0;
          rect(x, 44, 3, 62, metal);
          line(c, x, 44, x + 24, 34, metal, 2);
        }
        rect(0, 41, 300, 4, slate);
        rect(0, 55, 300, 2, plaster);
        tree(264, 101, .65);
      case CampusSetting.catLane:
        _drawCatLaneAtAb(c);
      case CampusSetting.treeAvenue:
        outdoors();
        // The clock is seen between the trees, beyond the running path.
        rect(137, 62, 24, 27, const Color(0xffb4ab92));
        rect(139, 48, 20, 18, const Color(0xffe1d8bd));
        rect(136, 47, 26, 2.5, slate);
        fill(
            c,
            Path()
              ..moveTo(136, 47)
              ..lineTo(149, 38)
              ..lineTo(162, 47)
              ..close(),
            slate);
        dot(c, 149, 56, 6.4, slate);
        dot(c, 149, 56, 5.4, linen);
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          dot(c, 149 + 4.5 * math.cos(a), 56 + 4.5 * math.sin(a), .43, edge);
        }
        line(c, 149, 56, 147.4, 53.3, slate, 1.1);
        line(c, 149, 56, 152, 55, slate, 1);
        for (final x in [141.0, 147.0, 153.0]) {
          rect(x, 70, 2.6, 10, slate, 1);
        }

        for (var i = 0; i < 5; i++) {
          final d = i * 18.0;
          tree(7 + d, 104 - i * 4.0, 1.25 - i * .17);
          tree(293 - d, 104 - i * 4.0, 1.25 - i * .17);
        }
        // 左侧水面倒影与芦苇（对照 10-03 临水建筑倒影步道）。
        rect(0, 96, 34, 16, const Color(0xff9fc4c2));
        for (var rx = 4.0; rx < 32; rx += 7) {
          line(c, rx, 100, rx, 108, const Color(0xff7fa88a), 1);
        }
        fill(
            c,
            Path()
              ..moveTo(129, 87)
              ..lineTo(168, 87)
              ..lineTo(241, 111)
              ..lineTo(49, 111)
              ..close(),
            const Color(0xffd8ceba));
        // Foreground paved jogging strip; runners anchor on the paving
        // (anchor y≈145). Light stone tone matching the waterside walkway,
        // with thin curb edges; the clock sightline above stays clear.
        fill(
            c,
            Path()
              ..moveTo(118, 111)
              ..lineTo(182, 111)
              ..lineTo(262, 145)
              ..lineTo(38, 145)
              ..close(),
            const Color(0xffcfc3ab));
        line(c, 118, 111, 38, 145, const Color(0xffb7ab92), 1.2);
        line(c, 182, 111, 262, 145, const Color(0xffb7ab92), 1.2);
        for (var i = 0; i < 3; i++) {
          final jy = 118 + i * 9.0;
          line(c, 78 + i * 8, jy, 222 - i * 8, jy, const Color(0xffbdb199), .7);
        }
      case CampusSetting.roofGarden:
        outdoors();
        glazing(0, 73, 300, 18, 9);
        for (final x in [9.0, 84.0, 218.0]) {
          rect(x, 93, 58, 9, timber);
          for (var i = 0; i < 5; i++) {
            oval(c, x + 6 + i * 11, 91, 15, 9, forest);
          }
        }
        oval(c, 174, 87, 34, 5, mint);
        line(c, 174, 89, 174, 103, metal, 1.8);
        chair(149, 91);
        chair(188, 91);
      case CampusSetting.posterHall:
        indoor(linen);
        final science = spec.posterStyle == CampusPosterStyle.scientific;
        for (var i = 0; i < 5; i++) {
          if (science) {
            _dkuResearchPoster(c, 9.0 + i * 58, 46, 43, 57, variant: i);
            continue;
          }
          final x = 9.0 + i * 58;
          panel(x, 45, 47, 47, timber, linen);
          rect(x + 5, 50, 37, 5, [mint, ochre, rose][i % 3]);
          for (var col = 0; col < 3; col++) {
            final xx = x + 5 + col * 12.4;
            if (col == i % 3) {
              rect(xx, 60, 10, 10, [rose, mint, ochre][i % 3]);
            }
            for (var k = 0; k < 5; k++) {
              rect(xx, 73 + k * 2.6, 9 - ((col + k) % 3), .6, metal);
            }
          }
          rect(x + 21, 92, 3, 14, edge);
        }
      case CampusSetting.innovationStudio:
        // 大创协作研讨室（对照 08-10/11/12 创新协作空间）：灰蓝地毯、白转椅、
        // 蓝色沙发/扶手椅，黄与绿座椅点缀；保留长桌、白板与投影幕，不画成阶梯教室。
        const studioBlue = Color(0xff3f6e9e);
        indoor(const Color(0xffb7c3cf));
        // 木格栅吊顶 + 垂吊线性灯（对照 10 木格栅吊顶线性灯）。
        rect(0, 34, 300, 12, timber);
        for (var i = 0; i < 20; i++) {
          rect(i * 15.0, 34, 1.6, 12, edge);
        }
        for (final lx in [48.0, 150.0, 252.0]) {
          line(c, lx, 34, lx, 52, metal, 1);
          rect(lx - 2, 52, 4, 14, linen);
        }
        // 后墙通高落地玻璃幕墙 + 竖梃（对照 10 落地玻璃墙）。
        glazing(24, 48, 252, 46, 8);
        // 左侧研讨白板。
        board(16, 52, 54, 30);
        // 中央协作长桌：桌面 + 两侧白色脚轮转椅，桌下接触阴影。
        contact(96, 107, 108);
        desk(96, 94, 108, slate);
        for (var i = 0; i < 3; i++) {
          chair(110 + i * 30.0, 95, linen);
          chair(110 + i * 30.0, 111, linen);
        }
        // 桌边文件与笔记本。
        rect(118, 91, 16, 3, mint);
        rect(146, 90, 14, 3, rose);
        // 右侧蓝色沙发组团 + 绿色六角软墩 + 黄色座椅点缀（对照 11/12）。
        contact(214, 107, 74);
        sofa(214, 88, 44, studioBlue, linen);
        chair(262, 95, ochre);
        oval(c, 226, 100, 18, 10, forest);
        // 后墙投影幕布。
        panel(188, 50, 60, 26, slate, glass);
        line(c, 195, 58, 241, 58, metal, 1);
        rect(198, 59, 4, 10, mint);
        rect(214, 61, 4, 8, ochre);
        rect(230, 57, 4, 12, rose);
      case CampusSetting.corporateOffice:
        // 通用公司开放办公室（对照 08-13 玻璃隔断工位）：玻璃隔断黑框、白色工位、
        // 白色人体工学转椅、绿色工位隔板、黄色点缀休闲方墩与墙面数据看板。
        indoor(const Color(0xffd9dcd6));
        // 后墙通高玻璃隔断 + 深色金属竖梃，远处办公轮廓。
        glazing(18, 40, 264, 50, 6);
        for (final px in [18.0, 62.0, 106.0, 150.0, 194.0, 238.0, 282.0]) {
          rect(px - 1, 40, 2, 50, edge);
        }
        // 左侧白色工位组：长桌 + 三台显示器 + 白色转椅。
        contact(12, 107, 110);
        desk(12, 94, 110, linen);
        rect(12, 88, 110, 3, mint);
        for (var i = 0; i < 3; i++) {
          final wx = 20 + i * 34.0;
          rect(wx, 80, 26, 13, slate);
          rect(wx + 3, 83, 20, 8, glass);
          rect(wx + 10, 93, 3, 3, metal);
          chair(wx + 7, 95, linen);
        }
        // 右侧墙面数据看板屏。
        panel(206, 47, 70, 30, slate, glass);
        line(c, 214, 55, 268, 55, metal, 1);
        rect(220, 56, 4, 10, mint);
        rect(236, 58, 4, 8, ochre);
        rect(252, 54, 4, 12, rose);
        // 黄色点缀休闲方墩 + 小边几 + 角落绿植。
        contact(214, 107, 64);
        rect(214, 94, 26, 13, ochre);
        rect(216, 96, 22, 3, linen);
        roundTable(250, 100, 22, linen);
        plant(278, 88);
      case CampusSetting.backstage:
        indoor(edge);
        rect(0, 34, 300, 70, const Color(0xff615263));
        for (var i = 0; i < 7; i++) {
          rect(i * 8.0, 34, 7, 67 - i % 3 * 2, const Color(0xff99646f), 2);
        }
        panel(152, 48, 84, 39, timber, glass);
        for (final x in [156.0, 177.0, 199.0, 227.0]) {
          dot(c, x, 49, 2, linen);
        }
        desk(143, 92, 104);
        line(c, 66, 63, 121, 63, metal, 2);
        for (final x in [72.0, 88.0, 105.0]) {
          rect(x, 66, 12, 24, rose, 3);
        }
      case CampusSetting.sportsLawn:
        outdoors();
        // A ribbon and arrows identify the five-kilometre finish and water station.
        for (final x in [158.0, 245.0]) {
          rect(x, 68, 2, 36, metal);
        }
        rect(157, 68, 91, 7, _campusBlue);
        for (var i = 0; i < 14; i++) {
          rect(160 + i * 6.0, 69 + (i % 2) * 2, 3, 3, linen);
        }
        for (final x in [128.0, 260.0]) {
          rect(x, 88, 2, 17, edge);
          rect(x - 3, 83, 14, 7, linen, 1);
          line(c, x, 86, x + 7, 86, forest, 1.4);
          line(c, x + 6, 84, x + 8, 86, forest, 1);
          line(c, x + 8, 86, x + 6, 88, forest, 1);
        }
        rect(0, 75, 300, 29, const Color(0xff9bb692));
        for (var i = 0; i < 4; i++) {
          line(c, 0, 96 - i * 4.0, 300, 96 - i * 4.0, linen, .7);
        }
        fill(
            c,
            Path()
              ..moveTo(15, 73)
              ..lineTo(51, 54)
              ..lineTo(90, 73)
              ..close(),
            mint);
        line(c, 20, 73, 20, 106, metal, 1.6);
        line(c, 84, 73, 84, 106, metal, 1.6);
        desk(24, 90, 55);
        for (var i = 0; i < 6; i++) {
          rect(29 + i * 7, 84, 3, 6, glass, 1);
        }
      case CampusSetting.campusGate:
        if (!id.startsWith('fieldTrip') &&
            id != 'shuttle' &&
            !(source?.startsWith('fieldTrip') ?? false)) {
          _dkuPhotoCrossing(c, progress, southGate: true);
          break;
        }
        // 南门帆塔外景：中央收分白色帆塔 + 三旗杆蓝旗 + 前景校名砖墙，

        const gateBlue = Color(0xff3f7fb0);
        outdoors();
        // 背景压低留白的现代玻璃/石材教学楼体（左右两侧）。
        rect(8, 60, 66, 32, plaster);
        rect(12, 64, 58, 24, glass);
        for (final wx in [20.0, 32.0, 44.0, 56.0, 66.0]) {
          line(c, wx, 64, wx, 88, metal, .8);
        }
        rect(226, 60, 66, 32, plaster);
        rect(230, 64, 58, 24, glass);
        for (final wx in [238.0, 250.0, 262.0, 274.0]) {
          line(c, wx, 64, wx, 88, metal, .8);
        }
        tree(20, 104, .7);
        tree(284, 104, .7);
        // 塔脚低石台 + 接触阴影。
        rect(126, 106, 48, 5, timber);
        contact(126, 112, 48);
        // 中央白色锥形帆塔：向上收分，竖向肋条自塔脚扇形展开。
        fill(
            c,
            Path()
              ..moveTo(132, 106)
              ..lineTo(143, 40)
              ..lineTo(157, 40)
              ..lineTo(168, 106)
              ..close(),
            plaster);
        line(c, 150, 40, 150, 106, metal, 1.2);
        for (var i = 0; i < 5; i++) {
          final bx = 134.0 + i * 8.0;
          line(c, bx, 106, 150, 46, metal.withAlpha(90), 1);
        }
        // 塔底小玻璃拱门入口。
        fill(
            c,
            Path()
              ..moveTo(142, 106)
              ..quadraticBezierTo(150, 94, 158, 106)
              ..close(),
            glass);
        // 塔前三根旗杆：蓝色 DKU 旗面 + 简化三角标，杆脚落地。
        for (final fx in [116.0, 137.0, 158.0]) {
          line(c, fx, 62, fx, 108, metal, 1.4);
          rect(fx + 1, 64, 18, 11, gateBlue, 1);
          fill(
              c,
              Path()
                ..moveTo(fx + 3, 66)
                ..lineTo(fx + 10, 69.5)
                ..lineTo(fx + 3, 73)
                ..close(),
              linen);
        }
        if (id.startsWith('fieldTrip') ||
            (source?.startsWith('fieldTrip') ?? false) ||
            id == 'shuttle') {
          // 右侧停靠候车大巴：车身抬高落在绿地上，侧窗排座 + 腰线 + 两只
          // 加大加深车轮接地；车身与背景楼体/草坪拉开明度差，中央站位留空。
          oval(c, 241, 121, 92, 3, edge);
          box(c, 196, 93, 90, 23, 3, linen);
          line(c, 196, 93, 286, 93, metal, 1.4);
          rect(201, 97, 80, 10, glass);
          rect(201, 97, 80, 2, plaster);
          for (final bx in [213.0, 225.0, 237.0, 249.0, 261.0, 273.0]) {
            line(c, bx, 97, bx, 107, metal, .8);
          }
          rect(196, 112, 90, 5, mint);
          line(c, 286, 95, 286, 116, metal, 1.4);
          oval(c, 216, 119, 17, 8, slate);
          dot(c, 216, 119, 3, linen);
          oval(c, 268, 119, 17, 8, slate);
          dot(c, 268, 119, 3, linen);
        }
      case CampusSetting.readingSteps:
        indoor(linen);
        glazing(7, 34, 286, 47, 8);
        // 上层墙面 DKU LIBRARY 标识牌（对照 04-04）。
        panel(118, 38, 64, 10, plaster, linen);
        rect(126, 41.5, 48, 2, metal);
        // 宽幅木色大台阶，由后向前逐级加宽降低（对照 04-04 大台阶）。
        final treads = [
          [50.0, 76.0, 200.0],
          [38.0, 83.0, 224.0],
          [26.0, 90.0, 248.0],
          [14.0, 97.0, 272.0],
          [7.0, 104.0, 286.0],
        ];
        for (final t in treads) {
          rect(t[0], t[1], t[2], 7, timber);
          rect(t[0], t[1], t[2], 1.4, linen);
        }
        // 两侧玻璃扶手栏杆，沿台阶坡度上升。
        line(c, 12, 106, 42, 78, metal, 1.4);
        line(c, 288, 106, 258, 78, metal, 1.4);
        fill(
            c,
            Path()
              ..moveTo(12, 106)
              ..lineTo(42, 78)
              ..lineTo(42, 86)
              ..lineTo(12, 112)
              ..close(),
            glass);
        fill(
            c,
            Path()
              ..moveTo(288, 106)
              ..lineTo(258, 78)
              ..lineTo(258, 86)
              ..lineTo(288, 112)
              ..close(),
            glass);
        // 座席靠垫落在台阶面上。
        rect(40, 78, 15, 5, rose, 2);
        rect(102, 85, 15, 5, mint, 2);
        rect(150, 92, 15, 5, ochre, 2);
        // 侧边低书架。
        bookcase(6, 56, 20, 34);
        bookcase(274, 56, 20, 34);
      case CampusSetting.teaRoom:
        indoor(const Color(0xffece2ce));
        glazing(69, 40, 162, 54, 5);
        for (final x in [76.0, 109.0, 142.0, 175.0, 208.0]) {
          rect(x, 40, 2, 54, const Color(0xff9a7961));
        }
        for (final dx in [8.0, 233.0]) {
          rect(dx, 43, 58, 75, const Color(0xff89634b), 2);
          rect(dx + 4, 47, 50, 66, const Color(0xffbb9878));
          for (var row = 0; row < 4; row++) {
            final y = 61.0 + row * 15;
            rect(dx + 2, y, 54, 2, const Color(0xff805c48));
            oval(c, dx + 17, y - 4, 10, 7, row.isEven ? mint : linen);
            rect(dx + 33, y - 7, 11, 6, edge, 1.2);
          }
        }
        for (final x in [91.0, 211.0]) {
          pendant(x, 44, const Color(0xfff1d498));
        }
        desk(90, 92, 114, const Color(0xff886249));
        chair(125, 98, timber);
        chair(170, 98, timber);
      default:
        throw StateError('Unsupported campus room: $room');
    }
  }
}
