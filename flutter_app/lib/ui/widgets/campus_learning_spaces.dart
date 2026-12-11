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
    _SpaceRoomPainter(this, c, room).draw();
  }
}

class _SpaceRoomPainter {
  _SpaceRoomPainter(this.painter, this.c, this.room);

  final _EventPainter painter;
  final Canvas c;
  final CampusSetting room;

  CampusSceneLighting get sceneLighting => painter.sceneLighting;
  double get progress => painter.progress;
  CampusSceneSpec get spec => painter.spec;
  String get id => painter.id;
  String? get source => painter.source;
  ({String id, double phase})? get storyChoice => painter.storyChoice;
  double get timelineMilliseconds => painter.timelineMilliseconds;
  double get spriteMotionSpeed => painter.spriteMotionSpeed;
  void _teachingRoom(Canvas c, CampusSetting room, double p) =>
      painter._teachingRoom(c, room, p);
  void _dkuPhotoStadium(Canvas c) => painter._dkuPhotoStadium(c);
  void _drawCatLaneAtAb(Canvas c) => painter._drawCatLaneAtAb(c);
  void _dkuResearchPoster(Canvas c, double x, double y, double w, double h, {int variant = 0}) =>
      painter._dkuResearchPoster(c, x, y, w, h, variant: variant);
  void _dkuPhotoCrossing(Canvas c, double t, {required bool southGate}) =>
      painter._dkuPhotoCrossing(c, t, southGate: southGate);
  void box(Canvas c, double x, double y, double w, double h, double r, Color col) =>
      painter.box(c, x, y, w, h, r, col);
  void oval(Canvas c, double x, double y, double w, double h, Color col) =>
      painter.oval(c, x, y, w, h, col);
  void line(Canvas c, double x1, double y1, double x2, double y2, Color col, double w) =>
      painter.line(c, x1, y1, x2, y2, col, w);
  void fill(Canvas c, Path path, Color col) => painter.fill(c, path, col);
  void outline(Canvas c, Path path, Color col, double w) => painter.outline(c, path, col, w);
  void dot(Canvas c, double x, double y, double r, Color col) => painter.dot(c, x, y, r, col);
  void _drawInteriorFloor(Canvas c, double horizon, Color tone, {bool tiles = false}) =>
      painter._drawInteriorFloor(c, horizon, tone, tiles: tiles);

static const plaster = Color(0xfff3efe7),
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


  void draw() {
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
        final isWalkingOrRiding =
            (spec.activity == CampusSceneActivity.tour ||
                spec.activity == CampusSceneActivity.ride) &&
            storyChoice?.id != 'photo_cat:baySunset';
        final scroll = isWalkingOrRiding
            ? (timelineMilliseconds / 1000.0) * spriteMotionSpeed * 22.0
            : 0.0;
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
          rect(((i * 21.0 - scroll * 0.45) % 315.0 + 315.0) % 315.0 - 11.0, 77 + (i % 4) * 4.0, 11, 1, rippleTone);
        }
        for (var i = 0; i < 13; i++) {
          oval(c, ((i * 26.0 - scroll * 0.7) % 338.0 + 338.0) % 338.0 - 20.0, 68 - (i % 3) * 2, 31, 10, hedgeTone);
        }
        if (room == CampusSetting.bayBalcony) {
          rect(isWalkingOrRiding ? ((13.0 - scroll) % 320.0 + 320.0) % 320.0 - 14.0 : 0, 35, 13, 77, timber);
          rect(isWalkingOrRiding ? ((173.0 - scroll) % 320.0 + 320.0) % 320.0 - 14.0 : 286, 35, 14, 77, timber);
          rect(0, 34, 300, 7, edge);
          rect(0, 101, 300, 61, const Color(0xffc3ab8f));
          for (var i = 0; i < 8; i++) {
            rect(((12 + i * 39.0 - scroll) % 312.0 + 312.0) % 312.0 - 6.0, 83, 2, 23, metal);
          }
          rect(0, 82, 300, 2.4, metal);
          for (var i = 0; i < 5; i++) {
            line(c, 0, 110 + i * 11, 300, 110 + i * 11, timber, .8);
          }
        } else {
          rect(0, 94, 300, 15, hedgeTone);
          rect(0, 109, 300, 53, pathTone);
          for (var i = 0; i < 6; i++) {
            rect(((5 + i * 53.0 - scroll) % 318.0 + 318.0) % 318.0 - 18.0, 148, 26, 1.5, linen);
          }
          tree(isWalkingOrRiding ? ((14.0 - scroll * 0.85) % 320.0 + 320.0) % 320.0 - 10.0 : 14, 105, .8);
          tree(isWalkingOrRiding ? ((174.0 - scroll * 0.85) % 320.0 + 320.0) % 320.0 - 10.0 : 282, 105, .9);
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
      default:
        drawExtended();
    }
  }
}
