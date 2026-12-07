part of 'campus_event_scene.dart';

enum CampusSetting {
  nyuQiantan,
  xjtluCentral,
  wuhanCherryLane,
  track,
  shanghai,
  hangzhou,
  courtyard,
  library,
  theatre,
  gallery,
  pizzeria,
  chicken,
  market,
  foodCart,
  lake,
  garden,
  lab,
  hackathon,
  lecture,
  cafe,
  laundry,
  arcade,
  lanterns,
  haunted,
  dining,
  trayReturn,
  dorm,
  pool,
  clubroom,
  pianoRoom,
  kitchen,
  workshop,
  tieredHall,
  seminarRoom,
  facultyOffice,
  cubicles,
  atrium,
  readingWindows,
  teamStudy,
  digitalHub,
  printCorner,
  mediaBooth,
  coveredWalk,
  catLane,
  treeAvenue,
  roofGarden,
  posterHall,
  innovationStudio,
  backstage,
  sportsLawn,
  campusGate,
  readingSteps,
  teaRoom,
  computerClass,
  hybridForum,
  mediaClass,
  screeningRoom,
  teachingLab,
  biologyLab,
  physicsLab,
  materialsLab,
  fieldwork,
  badmintonHall,
  dormGaming,
  groupGaming,
  dormLounge,
  stadiumStand,
  deliveryLocker,
  parcelDesk,
  tieredCinema,
  quietCarrels,
  avLounge,
  facultyMapOffice,
  bayBistro,
  bayBalcony,
  bayRoundRoom,
  bayBikePath,
  projectionStudio,
  convenienceStore,
  academicFront,
  corporateOffice,
}

extension _EventSets on _EventPainter {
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
    // Evening waterfront through a tall window beside the table.
    box(c, 187, 46, 94, 46, 2, walnut);
    box(c, 190, 49, 88, 40, 1, const Color(0xff365664));
    box(c, 190, 75, 88, 14, 0, const Color(0xff58727a));
    line(c, 234, 49, 234, 89, walnut, 1.4);
    for (var i = 0; i < 7; i++) {
      final x = 195.0 + 12 * i;
      dot(c, x, 70 + (i % 2) * 2, 1.3, const Color(0xffefd394));
      line(c, x, 79, x + 4, 79, const Color(0x75efd394), .8);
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

  // The four dormitory wings share three stone archways on Lion Hill.
  void _wuhanCherryLane(Canvas c, double t, {required bool postcard}) {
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
        if (postcard) continue;
        oval(c, x, y, 24, 13, blush);
        for (var i = 0; i < 8; i++) {
          final xx = x + math.cos(i * 2.4) * 9, yy = y + math.sin(i * 2.4) * 4;
          dot(c, xx, yy, 2.4, i.isEven ? petal : const Color(0xfff5cbd4));
          dot(c, xx + .4, yy + .6, .65, const Color(0xffc78986));
        }
      }
      c.restore();
    }
    for (var i = 0; !postcard && i < 10; i++) {
      final a = (t * .69 + i * .159) % 1;
      final x = 20.0 + i * 28 + math.sin(a * 7 + i) * 7;
      oval(c, x, 56 + a * 75, 3.7, 1.9, petal);
    }
  }

  void drawSetting(Canvas c, CampusSetting location, double t) {
    // All sets share the actors' ground line at y=140; the visible top is y=34.
    const wood = Color(0xff96654e),
        paper = Color(0xffffefd4),
        ink = Color(0xff364958);
    void room(Color wall, Color floor, {double horizon = 106}) {
      box(c, 0, 0, 300, 170, 0, wall);
      box(c, 0, horizon, 300, 170 - horizon, 0, floor);
      line(c, 0, horizon, 300, horizon, ink.withAlpha(90), 2);
    }

    void window(double x, double y, double w, double h) {
      box(c, x, y, w, h, 3, wood);
      box(c, x + 3, y + 3, w - 6, h - 6, 1, const Color(0xffa6d9db));
      line(c, x + w / 2, y + 2, x + w / 2, y + h - 2, paper, 2);
      line(c, x + 2, y + h * .55, x + w - 2, y + h * .55, paper, 2);
    }

    void light(double x, Color color) {
      line(c, x, 32, x, 48, ink, 1.4);
      oval(c, x, 50, 19, 7, color);
      dot(c, x, 53, 3, const Color(0xffffe7a3));
    }

    void counter(double y, Color color) {
      box(c, 8, y, 284, 21, 2, color);
      box(c, 5, y - 3, 290, 6, 2, wood);
    }

    void shelves(double x) {
      box(c, x, 47, 78, 54, 1, wood);
      for (var row = 0; row < 2; row++) {
        final yy = 51.0 + row * 24;
        box(c, x + 3, yy, 72, 20, 1, const Color(0xff5b544a));
        for (var i = 0; i < 11; i++) {
          final h = 11.0 + (i * 3 + row) % 8;
          box(
              c,
              x + 5 + i * 6,
              yy + 19 - h,
              4,
              h,
              .6,
              [
                const Color(0xffb56c5e),
                const Color(0xff81a69c),
                paper,
                const Color(0xffd5aa62)
              ][(row + i) % 4]);
        }
      }
    }

    final beat = math.sin(t * 12);
    if (_r7Background(c, t)) return;
    switch (location) {
      case CampusSetting.tieredHall:
      case CampusSetting.seminarRoom:
      case CampusSetting.facultyOffice:
      case CampusSetting.cubicles:
      case CampusSetting.atrium:
      case CampusSetting.readingWindows:
      case CampusSetting.teamStudy:
      case CampusSetting.digitalHub:
      case CampusSetting.printCorner:
      case CampusSetting.mediaBooth:
      case CampusSetting.coveredWalk:
      case CampusSetting.catLane:
      case CampusSetting.dormGaming:
      case CampusSetting.groupGaming:
      case CampusSetting.dormLounge:
      case CampusSetting.stadiumStand:
      case CampusSetting.parcelDesk:
      case CampusSetting.deliveryLocker:
      case CampusSetting.tieredCinema:
      case CampusSetting.quietCarrels:
      case CampusSetting.avLounge:
      case CampusSetting.facultyMapOffice:
      case CampusSetting.bayBalcony:
      case CampusSetting.bayRoundRoom:
      case CampusSetting.bayBikePath:
      case CampusSetting.projectionStudio:
      case CampusSetting.treeAvenue:
      case CampusSetting.roofGarden:
      case CampusSetting.posterHall:
      case CampusSetting.innovationStudio:
      case CampusSetting.corporateOffice:
      case CampusSetting.backstage:
      case CampusSetting.sportsLawn:
      case CampusSetting.campusGate:
      case CampusSetting.readingSteps:
      case CampusSetting.teaRoom:
        _drawCampusSpace(c, location);
      case CampusSetting.wuhanCherryLane:
        _wuhanCherryLane(c, t, postcard: false);
      case CampusSetting.pianoRoom:
        _pianoRoom(c, t);
      case CampusSetting.kitchen:
      case CampusSetting.workshop:
        final kitchen = location == CampusSetting.kitchen;
        room(kitchen ? const Color(0xffe4ede3) : const Color(0xfff0ddc3),
            const Color(0xffd1b89c));
        window(25, 45, 54, 37);
        shelves(205);
        counter(
            101, kitchen ? const Color(0xff88ac9d) : const Color(0xffba9069));
        for (final xx in [35.0, 85.0, 135.0, 185.0, 235.0]) {
          box(c, xx, 106, 32, 12, 1, paper);
          line(c, xx + 14, 109, xx + 19, 109, wood, 1.3);
        }
        if (kitchen) {
          oval(c, 104, 99, 30, 5, ink);
          outline(
              c,
              Path()
                ..moveTo(99, 96)
                ..quadraticBezierTo(99, 79, 109, 86)
                ..lineTo(109, 91),
              ink,
              2);
        } else {
          for (var i = 0; i < 4; i++) {
            line(c, 132 + i * 4, 97, 130 + i * 5.0, 79 + i * 2.0, wood, 2);
          }
          box(c, 128, 92, 20, 9, 1, ink);
        }
      case CampusSetting.track:
        // The jogging club runs the campus path inside the clock tower's
        // courtyard, so the run keeps its landmark instead of a bare lane.
        if (source == 'fridayRun') {
          _joggingPath(c, t);
          break;
        }
        room(const Color(0xffcee3dd), const Color(0xffbd7767), horizon: 102);
        box(c, 0, 85, 300, 17, 0, const Color(0xff82aa83));
        for (final y in [111.0, 128.0, 148.0]) {
          line(c, 2, y, 298, y - 3, paper, 1.6);
        }
        for (final x in [22.0, 253.0]) {
          line(c, x, 102, x, 65, ink, 2);
          fill(
              c,
              Path()
                ..moveTo(x, 65)
                ..lineTo(x + 15, 68 + beat)
                ..lineTo(x, 75)
                ..close(),
              const Color(0xffd88c49));
        }
      case CampusSetting.nyuQiantan:
        _qiantanCourtyard(c);
      case CampusSetting.xjtluCentral:
        _centralBuilding(c);
      case CampusSetting.shanghai:
        _lujiazui(c, t);
      case CampusSetting.hangzhou:
        _westLake(c, t);
      case CampusSetting.courtyard:
        courtyard(c);
      case CampusSetting.library:
        // 书架间自习区：两侧书架夹过道，中央长桌与座椅落地，桌面台灯/书本接地。
        room(const Color(0xffe1cdab), const Color(0xffc1ac8e));
        _drawInteriorFloor(c, 106, const Color(0xffc1ac8e));
        shelves(6);
        // White printer and parcel-size returns cabinet vary the stacks.
        oval(c, 254, 115, 62, 3, const Color(0x3b756659));
        box(c, 232, 84, 47, 30, 2, const Color(0xffe6e4d8));
        box(c, 231, 81, 49, 6, 1, const Color(0xffb9c4bf));
        box(c, 238, 89, 35, 4, 1, ink);
        box(c, 242, 91, 21, 3, .4, paper);
        box(c, 238, 102, 35, 1, .3, const Color(0xffa4ada5));
        dot(c, 273, 85, .8, const Color(0xff6d9e80));
        box(c, 6, 101, 78, 5, 1, const Color(0xff7d5a41));
        window(103, 46, 90, 44);
        // 中央自习长桌：桌面 + 双腿落地，桌下接触阴影。
        box(c, 92, 103, 116, 5, 2, wood);
        line(c, 98, 108, 98, 119, wood, 2);
        line(c, 202, 108, 202, 119, wood, 2);
        oval(c, 150, 120, 112, 3, const Color(0x2b756659));
        // 桌后两把座椅：靠背、座面与椅腿落地。
        for (final cx in [112.0, 176.0]) {
          box(c, cx, 95, 16, 10, 2, const Color(0xff8f9aa0));
          box(c, cx + 2, 105, 12, 4, 1, const Color(0xffd98a3d));
          line(c, cx + 3, 109, cx + 3, 119, const Color(0xff8f9aa0), 1.4);
          line(c, cx + 13, 109, cx + 13, 119, const Color(0xff8f9aa0), 1.4);
        }
        // 桌面台灯（底座贴桌面）与一摞书。
        line(c, 150, 103, 150, 90, ink, 1.6);
        box(c, 144, 86, 12, 5, 2, ink);
        dot(c, 150, 93, 2, const Color(0xffffe7a3));
        box(c, 100, 100, 18, 3, 1, const Color(0xff83a299));
        box(c, 102, 97, 15, 3, 1, const Color(0xffbd8d84));
      case CampusSetting.theatre:
        room(const Color(0xff302646), const Color(0xff865c68), horizon: 112);
        for (final x in [12.0, 274.0]) {
          box(c, x - 16, 32, 30, 83, 7, const Color(0xff934055));
          for (var i = 0; i < 4; i++) {
            line(c, x - 13 + i * 7, 35, x - 9 + i * 6, 110,
                const Color(0xff642c46), 3);
          }
        }
        final deck = Path()
          ..moveTo(38, 104)
          ..lineTo(262, 104)
          ..lineTo(284, 122)
          ..lineTo(16, 122)
          ..close();
        fill(c, deck, const Color(0xff998087));
        box(c, 16, 122, 268, 10, 2, const Color(0xff684459));
        line(c, 20, 123, 280, 123, const Color(0xffc69793), 1.45);
        for (final x in [52.0, 248.0]) {
          final target = 150 + (x - 150) * .45 + beat * 12;
          fill(
              c,
              Path()
                ..moveTo(x, 35)
                ..lineTo(target + 33, 112)
                ..lineTo(target - 32, 112)
                ..close(),
              const Color(0x50ffd894));
          oval(c, target, 111, 66, 7, const Color(0x47ffd894));
        }
        for (final x in [30.0, 255.0]) {
          box(c, x, 84, 16, 26, 2, ink);
          dot(c, x + 8, 101, 5, const Color(0xff675969));
          dot(c, x + 8, 90, 2, paper);
        }
        for (var i = 0; i < 13; i++) {
          final seatX = i * 26.0 - 12;
          if (i != 6) {
            box(c, seatX + 6, 139, 19, 16, 3.6, const Color(0xff733b51));
            box(c, seatX + 9, 141, 13, 5, 2, const Color(0xff875264));
          }
          if (i != 6) {
            box(c, seatX, 153, 22, 17, 4.5, const Color(0xff593148));
            box(c, seatX + 3, 155, 16, 5, 2, const Color(0xff754158));
          }
        }
      case CampusSetting.gallery:
        room(const Color(0xfff1eee6), const Color(0xffc8beb0));
        const side = Color(0xffc9cccb);
        const front = Color(0xfff7f6ef);
        const edge = Color(0xff9da6a2);
        void printAt(double x, double y, double w, double h, int variant) {
          const palettes = [
            (Color(0xffa9c1cb), Color(0xff547b78), Color(0xffdcb58f)),
            (Color(0xffd4a39b), Color(0xff735a79), Color(0xffe8d5a3)),
            (Color(0xffc9ceaa), Color(0xff799489), Color(0xffe6ded2)),
          ];
          final (bg, a, b) = palettes[variant % palettes.length];
          box(c, x, y, w, h, 1, const Color(0xff556268));
          box(c, x + 1.5, y + 1.5, w - 3, h - 3, 0, front);
          c.save();
          c.clipRect(Rect.fromLTWH(x + 3, y + 3, w - 6, h - 6));
          box(c, x + 3, y + 3, w - 6, h - 6, 0, bg);
          switch (variant % 6) {
            case 0: // A photo of a stepped campus building under a pale sky.
              box(c, x + w * .16, y + h * .46, w * .32, h * .55, 0, a);
              box(c, x + w * .47, y + h * .28, w * .43, h * .73, 0, a);
              for (var col = 0; col < 3; col++) {
                box(c, x + w * (.53 + col * .10), y + h * .41,
                    w * .054, h * .22, 0, front);
              }
            case 1: // A two-color risograph illustration.
              dot(c, x + w * .36, y + h * .42, h * .22, b);
              oval(c, x + w * .63, y + h * .65, w * .54, h * .33, a);
              line(c, x + w * .26, y + h * .8, x + w * .73, y + h * .22, front, .85);
            case 2: // A shoreline photograph with a distant treeline.
              box(c, x + 3, y + h * .56, w - 6, h * .44, 0, a);
              for (var row = 0; row < 3; row++) {
                final water = y + h * (.63 + row * .094);
                line(c, x + w * .27, water, x + w * (.72 + row * .035),
                    water, front, .65);
              }
              dot(c, x + w * .71, y + h * .39, h * .10, b);
            case 3: // A portrait print, with shoulders and face in a warm frame.
              oval(c, x + w * .51, y + h * .84, w * .61, h * .40, a);
              oval(c, x + w * .51, y + h * .43, w * .27, h * .38, a);
              oval(c, x + w * .53, y + h * .47, w * .17, h * .25, b);
            case 4: // An ink study of a stem and leaves.
              final stem = x + w * .52;
              line(c, stem - 2, y + h * .84, stem + 2, y + h * .27, a, .8);
              for (final (sign, rise) in [(-1.0, .45), (1.0, .62), (-1.0, .74)]) {
                oval(c, stem + sign * w * .14, y + h * rise,
                    w * .21, h * .11, sign > 0 ? b : a);
              }
            case 5: // An abstract print built from offset blocks.
              box(c, x + w * .24, y + h * .27, w * .15, h * .52, 0, a);
              box(c, x + w * .43, y + h * .21, w * .30, h * .25, 0, b);
              box(c, x + w * .48, y + h * .52, w * .22, h * .24, 0, front);
          }
          c.restore();
        }
        for (final (x, w, j) in [(19.0, 32.0, 0), (64.0, 20.0, 3), (119.0, 30.0, 2), (164.0, 29.0, 5), (225.0, 23.0, 4), (263.0, 22.0, 1)]) {
          printAt(x, 44, w, 18, j);
        }
        // Rear zigzag dividers: pale mounting faces, gray returns and hinged feet.
        for (final (x, y, w, j) in [
          (6.0, 69.0, 67.0, 0), (106.0, 64.0, 68.0, 1), (211.0, 69.0, 70.0, 2),
        ]) {
          const h = 48.0;
          final fold = x + w * .68;
          oval(c, x + w / 2, y + h + 8, w + 12, 5, const Color(0x29948476));
          final left = Path()
            ..moveTo(x, y + 5)..lineTo(fold, y)..lineTo(fold, y + h)
            ..lineTo(x, y + h + 5)..close();
          final right = Path()
            ..moveTo(fold, y)..lineTo(x + w, y + 8)..lineTo(x + w, y + h + 8)
            ..lineTo(fold, y + h)..close();
          fill(c, left, front);
          fill(c, right, side);
          outline(c, left, edge, .75);
          outline(c, right, edge, .75);
          line(c, fold, y + 4, fold, y + h - 2, edge, .65);
          for (final foot in [x + 5, fold - 4, x + w - 4]) {
            line(c, foot, y + h + 4, foot + 5, y + h + 8, edge, 1.5);
          }
          printAt(x + 7, y + 10, w * .45, 20, j);
          printAt(fold + 3, y + 13, w * .21, 13, j + 3);
          line(c, x + 7, y + 35, x + 18, y + 35, edge, .8);
        }
      case CampusSetting.bayBistro:
      case CampusSetting.pizzeria when spec.activity == CampusSceneActivity.pizza:
        _drawBayBistro(c);
      case CampusSetting.pizzeria:
        room(const Color(0xffe6c7a8), const Color(0xffbc9984));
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
        box(c, 23, 54, 75, 48, 19, wood);
        box(c, 33, 61, 54, 40, 17, ink);
        for (var i = 0; i < 4; i++) {
          oval(c, 42 + i * 11, 89, 10, 15 + beat * (i.isEven ? 5 : -4),
              const Color(0xffefa353));
        }
        // The peel rests beside the brick oven; the middle is the prep station.
        line(c, 89, 92, 109, 50, wood, 3);
        oval(c, 108, 55, 10, 16, const Color(0xffe0b886));
        box(c, 117, 85, 55, 9, 2, const Color(0xfff4dfb1));
        for (var i = 0; i < 3; i++) {
          oval(c, 125 + i * 14, 85, 11, 5, paper);
        }
        box(c, 118, 65, 51, 3, 1, wood);
        for (var i = 0; i < 4; i++) {
          box(c, 121 + i * 11, 56, 8, 9, 2,
              i.isEven ? const Color(0xff799483) : const Color(0xffbf795c));
          box(c, 121 + i * 11, 55, 8, 2, 1, paper);
        }
        window(189, 48, 88, 43);
        light(148, paper);
        counter(99, const Color(0xffab795c));
      case CampusSetting.chicken:
        const steel = Color(0xff92a8a0),
            darkSteel = Color(0xff526c65),
            honey = Color(0xffdca255);
        room(const Color(0xffd4dbcb), const Color(0xffb9a28a));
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
          box(c, x + 33, 65, 7, 3, 1, wood);
          for (var j = 0; j < 3; j++) {
            final phase = (t * .8 + j / 3) % 1;
            oval(c, x + 12 + j * 6, 75 - phase * 10, 2, 1.5,
                paper.withAlpha(((1 - phase) * 150).round()));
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
          box(c, 201 + i * 23, 71, 12, 1, 0, paper);
        }
        for (var i = 0; i < 3; i++) {
          box(c, 221 + i * 10, 86, 6, 11, 2, i.isEven ? wood : honey);
          box(c, 222 + i * 10, 83, 4, 4, 1, paper);
        }
        light(179, paper);
        counter(100, const Color(0xff869b89));
      case CampusSetting.market:
        room(const Color(0xff61718a), const Color(0xffba9e86));
        for (var i = 0; i < 3; i++) {
          final x = 4.0 + i * 102;
          box(c, x + 3, 65, 85, 37, 1, wood);
          box(c, x + 6, 69, 79, 28, 0, const Color(0xff556061));
          for (var j = 0; j < 8; j++) {
            box(
                c,
                x + j * 11,
                56,
                11,
                16,
                2,
                j.isEven
                    ? [
                        const Color(0xffc96e60),
                        const Color(0xff66998e),
                        const Color(0xffe3b958)
                      ][i]
                    : paper);
          }
          for (var j = 0; j < 6; j++) {
            oval(c, x + 12 + j * 12, 95, 9, 7, const Color(0xffd68c50));
          }
          box(c, x, 98, 90, 8, 1, wood);
        }
        for (var i = 0; i < 13; i++) {
          dot(c, 8 + i * 24.0, 42 + math.sin(i * .45) * 3, 2.5, paper);
        }
      case CampusSetting.lake:
        // DKU 湖心亭（白色拱肋玻璃水榭）+ 木栈道 + 岸边芦苇；水面、岸线、栈道分层清晰。
        room(const Color(0xffecd7c2), const Color(0xffc3ac90), horizon: 117);
        dot(c, 234, 58, 12, const Color(0xffffdf9f));
        // 远岸树带。
        for (var i = 0; i < 12; i++) {
          oval(
              c, i * 28.0, 80, 54, 15 + (i % 3) * 4.0, const Color(0xff788f8c));
        }
        // 水面层与波光。
        box(c, 0, 86, 300, 32, 0, const Color(0xff83b2b6));
        for (var i = 0; i < 20; i++) {
          final x = (i * 29.0 + t * 17) % 300;
          line(c, x, 91 + i % 5 * 5, x + 8, 91 + i % 5 * 5,
              paper.withAlpha(130), 1.2);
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
                ..quadraticBezierTo(rx, 74, rx + 9, 62),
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
                ..quadraticBezierTo(rx, 119, rx + 6, 126),
              const Color(0x55f4f1e8),
              1.6);
        }
        // 左侧临湖木栈道：板条 + 板缝 + 栏杆。
        box(c, 14, 100, 70, 34, 0, const Color(0xffb98d67));
        for (var i = 0; i < 5; i++) {
          line(c, 14, 106 + i * 6.0, 84, 106 + i * 6.0, const Color(0xff8a6246),
              .9);
        }
        for (final rx in [18.0, 40.0, 62.0, 82.0]) {
          line(c, rx, 100, rx, 108, wood, 1.4);
        }
        line(c, 14, 101, 84, 101, wood, 1.8);
        // 芦苇成簇，根部落在水线。
        for (final rx in [6.0, 16.0, 26.0, 278.0, 288.0]) {
          line(c, rx, 106, rx + 2, 94, const Color(0xff547b59), 1.2);
          oval(c, rx + 2, 93, 5, 3, const Color(0xff72915d));
        }
      case CampusSetting.foodCart:
        room(const Color(0xffe6cdaf), const Color(0xffc5ad94), horizon: 91);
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
          line(c, 86, -35, 94, -35, wood, 3);
          box(c, 3, -34, 75, 22, 3, frame);
          box(c, 3, -33, 75, 3, 1, paper);
          box(c, 12, -30, 48, 13, 2, canopy);
          line(c, 9, -14, 74, -14, _ink, 1.3);
          box(c, 0, -38, 81, 4, 1, wood);
          for (final pole in [5.0, 73.0]) {
            line(c, pole, -38, pole, -67, wood, 2);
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
            box(c, -2 + i * 10, -62, 10, 4, 1, i.isEven ? canopy : paper);
          }
          box(c, 12, -43, 31, 5, 1, _ink);
          for (var i = 0; i < 4; i++) {
            final sx = 15 + i * 7.0;
            line(c, sx, -41, sx + 4, -48, wood, 1);
            oval(c, sx + 2, -45, 4, 3, const Color(0xffc9834d));
          }
          for (var i = 0; i < 2; i++) {
            box(c, 54 + i * 8, -47, 5, 9, 1, i == 0 ? paper : canopy);
            box(c, 55 + i * 8, -49, 3, 2, 1, wood);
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
                paper.withAlpha((165 * (1 - phase)).round()),
                1.2);
          }
          c.restore();
        }
        cart(11, 119, .94, const Color(0xff667f76), const Color(0xffc17f68));
        cart(219, 106, .77, const Color(0xff967453), const Color(0xff839784));
      case CampusSetting.lanterns:
        room(const Color(0xffdfc7a3), const Color(0xffb59179), horizon: 104);
        box(c, 0, 34, 300, 7, 0, const Color(0xff73524e));
        box(c, 0, 41, 300, 3, 0, const Color(0xffa77759));
        for (final x in [12.0, 105.0, 198.0, 288.0]) {
          box(c, x, 43, 4, 60, 0, const Color(0xffb38e70));
        }
        for (final x in [52.0, 243.0]) {
          dot(c, x, 73, 19, wood);
          dot(c, x, 73, 16, const Color(0xff62717c));
          c.save();
          c.clipPath(Path()
            ..addOval(Rect.fromCircle(center: Offset(x, 73), radius: 15.5)));
          if (x > 200) {
            dot(c, x + 5, 69, 6, const Color(0xffffdea0));
          }
          oval(c, x, 91, 40, 13, const Color(0xff434f55));
          line(c, x, 57, x, 89, wood, 1.7);
          c.restore();
        }
        box(c, 0, 98, 300, 5, 0, wood);
        for (final y in [117.0, 140.0]) {
          line(c, 0, y, 300, y, const Color(0xffb08c75), 1);
        }
        for (final x in [6.0, 232.0]) {
          box(c, x, 96, 59, 3, 1, wood);
          line(c, x + 4, 99, x + 3, 109, wood, 2);
          line(c, x + 55, 99, x + 56, 109, wood, 2);
          oval(c, x + 24, 94, 21, 4, paper);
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
            box(c, -r * .52, y - 1, r * 1.04, 2, 1, wood);
          }
          final y = drop + r * 2 + 4;
          line(c, 0, y - 3, 0, y + 1, wood, .9);
          fill(
              c,
              Path()
                ..moveTo(-3.5, y)
                ..lineTo(3.5, y)
                ..lineTo(3.5, y + 12)
                ..lineTo(-3.5, y + 14)
                ..close(),
              paper);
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
      case CampusSetting.garden:
        // 校园花园：草坪 + 左侧临水木栈道与芦苇 + 沿径花坛；中央 120–190 留出浇水站位。
        room(const Color(0xffcfe3e6), const Color(0xffa9c492), horizon: 104);
        // 左侧水面：岸线、波光分层。
        box(c, 0, 108, 64, 32, 0, const Color(0xff9fc9cf));
        for (var i = 0; i < 5; i++) {
          line(c, 6, 114 + i * 5.0, 58, 112 + i * 5.0, const Color(0xffcfe6e6),
              .8);
        }
        // 临水木栈道：板条 + 板缝 + 栏杆。
        box(c, 0, 104, 68, 6, 0, wood);
        for (var i = 0; i < 5; i++) {
          line(c, 6 + i * 13.0, 104, 6 + i * 13.0, 110, wood, 1);
        }
        for (final rx in [6.0, 26.0, 46.0, 64.0]) {
          line(c, rx, 100, rx, 106, wood, 1.3);
        }
        line(c, 0, 101, 68, 101, wood, 1.6);
        // 水边芦苇成簇，根部落在岸线。
        for (final rx in [6.0, 16.0, 28.0, 44.0, 54.0]) {
          line(c, rx, 110, rx + 2, 96, const Color(0xff547b59), 1.2);
          oval(c, rx + 2, 95, 5, 3, const Color(0xff72915d));
        }
        // 背景成排行道树：树干落在绿篱线上，带接触阴影与支撑杆。
        for (final x in [104.0, 176.0, 252.0]) {
          oval(c, x, 104, 26, 5, const Color(0xff7d9a72));
          box(c, x - 2, 66, 5, 38, 1, wood);
          line(c, x - 7, 74, x, 66, wood, 1.4);
          line(c, x + 7, 74, x, 66, wood, 1.4);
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
      case CampusSetting.academicFront:
        // 学术楼前外景：浅色石材长立面 + 右侧通高玻璃幕墙，前景跨塘睡莲水面，
        // 左岸 I ❤ DKU 立体标识；中央站位留空，道具接地。
        const navy = Color(0xff2b3f77),
            signWhite = Color(0xfff4f1ea),
            heartRed = Color(0xffc94f4f);
        box(c, 0, 0, 300, 170, 0, const Color(0xffcfe3ea));
        for (final cx in [40.0, 150.0, 250.0]) {
          oval(c, cx, 46, 34, 7, paper.withAlpha(150));
        }
        // 石材长立面（左）+ 通高玻璃幕墙（右），细竖梃分格。
        box(c, 14, 52, 118, 42, 1, const Color(0xffd9d6cb));
        for (final sx in [38.0, 62.0, 86.0, 110.0]) {
          line(c, sx, 54, sx, 92, const Color(0xffb9b4a6), .8);
        }
        box(c, 134, 48, 152, 46, 1, const Color(0xffa9c6cb));
        for (final mx in [
          150.0,
          166.0,
          182.0,
          198.0,
          214.0,
          230.0,
          246.0,
          262.0,
          278.0
        ]) {
          line(c, mx, 50, mx, 92, const Color(0xffeef1ec), 1);
        }
        line(c, 136, 70, 284, 70, const Color(0xffeef1ec), 1);
        // 入口白色挑檐 + 两根斜撑。
        fill(
            c,
            Path()
              ..moveTo(150, 80)
              ..lineTo(180, 73)
              ..lineTo(210, 80)
              ..lineTo(206, 84)
              ..lineTo(154, 84)
              ..close(),
            signWhite);
        line(c, 158, 84, 158, 94, signWhite, 1.6);
        line(c, 202, 84, 202, 94, signWhite, 1.6);
        // 楼前草坪与绿篱。
        box(c, 0, 94, 300, 12, 0, const Color(0xff9cbf8d));
        oval(c, 150, 96, 300, 8, const Color(0xff7fa677));
        // 前景跨塘水面：睡莲、芦苇、建筑倒影。
        box(c, 0, 106, 300, 22, 0, const Color(0xff8fbcc4));
        for (final rx in [40.0, 90.0, 150.0, 200.0, 250.0]) {
          line(c, rx, 108, rx, 124, const Color(0x33ffffff), 1.2);
        }
        for (final lx in [26.0, 70.0, 188.0, 232.0, 272.0]) {
          oval(c, lx, 118 + (lx % 3), 9, 3.5, const Color(0xff6f9c74));
        }
        for (final rx in [6.0, 16.0, 286.0, 296.0]) {
          line(c, rx, 122, rx + 2, 108, const Color(0xff547b59), 1.2);
          oval(c, rx + 2, 107, 5, 3, const Color(0xff72915d));
        }
        // 石铺岸道：演员站位落在这条带上。
        box(c, 0, 128, 300, 12, 0, const Color(0xffcdc6b4));
        line(c, 0, 128, 300, 128, const Color(0xff9a948a), 1);
        // I ❤ DKU 立体标识（左岸，不挡中央站位）：整幅白色招牌托底，藏蓝字母
        // 与红色爱心在白底上保持对比，不被水面/同行角色压住；U 下小亭剪影。
        oval(c, 65, 126, 86, 3, const Color(0x2b756659));
        box(c, 20, 108, 90, 17, 1, signWhite);
        box(c, 28, 111, 5, 11, 1, navy);
        fill(
            c,
            Path()
              ..moveTo(40, 114)
              ..cubicTo(36, 109, 44, 107, 46, 113)
              ..cubicTo(48, 107, 56, 109, 52, 114)
              ..lineTo(46, 119)
              ..close(),
            heartRed);
        box(c, 58, 111, 8, 11, 1, navy);
        box(c, 60, 114, 4, 5, 1, signWhite);
        line(c, 72, 111, 72, 122, navy, 2.4);
        line(c, 72, 116, 79, 111, navy, 2.2);
        line(c, 72, 116, 79, 122, navy, 2.2);
        line(c, 85, 111, 85, 120, navy, 2.4);
        line(c, 93, 111, 93, 120, navy, 2.4);
        line(c, 85, 120, 93, 120, navy, 2.4);
        outline(
            c,
            Path()
              ..moveTo(86, 119)
              ..quadraticBezierTo(89, 114, 92, 119),
            signWhite,
            1.2);
      case CampusSetting.hackathon:
      case CampusSetting.lab:
        final hack = location == CampusSetting.hackathon;
        room(hack ? const Color(0xff394459) : const Color(0xffd7e1dc),
            hack ? const Color(0xff7c8590) : const Color(0xffa4b7ad));
        for (final x in [9.0, 105.0, 203.0]) {
          box(c, x, 51, 82, 40, 3, ink);
          box(c, x + 3, 54, 76, 33, 1,
              hack ? const Color(0xff24334c) : const Color(0xffbad6cb));
          if (hack) {
            for (var row = 0; row < 5; row++) {
              box(
                  c,
                  x + 8 + row % 2 * 5,
                  59 + row * 5.0,
                  13.0 + (row * 11 + t * 30) % 47,
                  2,
                  1,
                  row.isEven
                      ? const Color(0xff92d9c7)
                      : const Color(0xffffc77e));
            }
          } else {
            for (var j = 0; j < 8; j++) {
              line(
                  c,
                  x + 6 + j * 8,
                  72 + math.sin(j + t * 8) * 7,
                  x + 14 + j * 8,
                  72 + math.sin(j + 1 + t * 8) * 7,
                  const Color(0xff46796c),
                  1.6);
            }
          }
          box(c, x + 37, 91, 7, 6, 1, ink);
          box(c, x + 26, 96, 30, 2, 1, ink);
        }
        // A benchtop controller and patch leads sit in front of the monitors.
        box(c, 14, 91, 23, 8, 1, ink);
        box(c, 16, 93, 11, 4, 1, paper);
        for (var i = 0; i < 3; i++) {
          dot(c, 30 + i * 2, 95, 1, const Color(0xffbca070));
        }
        outline(
            c,
            Path()
              ..moveTo(38, 96)
              ..quadraticBezierTo(46, 101, 54, 96)
              ..lineTo(61, 94),
            wood,
            1.1);
        counter(101, hack ? const Color(0xff6a626c) : const Color(0xff94ab9e));
      case CampusSetting.badmintonHall:
        room(const Color(0xffdce3d9), const Color(0xff8aa69c), horizon: 90);
        window(10, 42, 280, 37);
        for (final y in [102.0, 149.0]) {
          line(c, 24, y, 275, y, paper, 1.4);
        }
        for (final x in [24.0, 65.0, 234.0, 275.0]) {
          line(c, x, 102, x, 149, paper, 1);
        }
        // The 20:20 rally owns its net and draws it behind both players.
        if (id != 'gym_badminton_deuce') {
          line(c, 148, 88, 148, 145, ink, 2);
          for (var i = 0; i < 7; i++) {
            line(c, 148 + i * 3, 89 - i * .8, 148 + i * 3, 100 - i * .8, ink, .6);
          }
          for (var i = 0; i < 3; i++) {
            line(c, 148, 89 + i * 4, 166, 84 + i * 4, ink, .7);
          }
        }
      case CampusSetting.biologyLab:
        _biologyLab(c, t);
      case CampusSetting.physicsLab:
        _physicsLab(c, t);
      case CampusSetting.materialsLab:
        _materialsSemLab(c, t);
      case CampusSetting.fieldwork:
        _fieldworkDialect(c, (t / _resultStart).clamp(0.0, 1.0));
      case CampusSetting.teachingLab:
        room(const Color(0xffe0e7e4), const Color(0xffc0c8bd));
        window(12, 42, 115, 43);
        window(138, 42, 139, 43);
        counter(97, const Color(0xff83a49d));
        for (final x in [22.0, 62.0, 241.0, 267.0]) {
          box(c, x, 65, 8, 30, 1, paper);
          box(c, x - 1, 81, 10, 11, 1, const Color(0xffafcbce));
        }
      case CampusSetting.lecture:
      case CampusSetting.computerClass:
      case CampusSetting.hybridForum:
      case CampusSetting.mediaClass:
      case CampusSetting.screeningRoom:
        _teachingRoom(c, location, t);
      case CampusSetting.cafe:
        room(const Color(0xffccd6c3), const Color(0xffbea389));
        window(16, 45, 84, 47);
        box(c, 205, 68, 40, 30, 3, const Color(0xff58746b));
        box(c, 209, 72, 32, 6, 1, paper);
        line(c, 222, 79, 222, 85, ink, 2);
        box(c, 215, 88, 13, 7, 2, paper);
        box(c, 209, 95, 31, 2, 1, ink);
        box(c, 251, 83, 16, 15, 2, wood);
        oval(c, 259, 78, 14, 13, const Color(0xffa78568));
        light(134, paper);
        counter(99, wood);
        for (var i = 0; i < 3; i++) {
          box(c, 123 + i * 15, 88, 9, 8, 2, paper);
        }
      case CampusSetting.laundry:
        room(const Color(0xffbad4d8), const Color(0xffd7d9c7));
        // Three machines stand on the back wall. The one serving the action is
        // drawn further down by the choreography, so an empty bay is kept here.
        for (var i = 0; i < 3; i++) {
          final x = 11.0 + i * 72;
          box(c, x, 56, 57, 50, 4, paper);
          box(c, x + 5, 60, 44, 5, 1, ink);
          dot(c, x + 29, 84, 15, ink);
          dot(c, x + 29, 84, 11, const Color(0xff83aab8));
          // Every drum turns while its cycle runs and stops on its own.
          final stopped = t > .30 + i * .06;
          c.save();
          c.translate(x + 29, 84);
          c.rotate(stopped ? i * .8 : t * 9 + i);
          oval(c, 0, 4, 16, 6, const Color(0xffd8e8d1));
          oval(c, 0, -2, 9, 4, const Color(0xffc6dfd2));
          c.restore();
          if (stopped) dot(c, x + 29, 84, 3, const Color(0xffd8e8d1));
        }
        // A folding ledge and a laundry basket sit on the right of the floor.
        box(c, 236, 96, 56, 3, 1, wood);
        for (final x in [239.0, 289.0]) {
          line(c, x, 99, x, 118, wood, 2);
        }
        for (var i = 0; i < 3; i++) {
          oval(c, 246 + i * 12, 89 - i * 2, 22, 7, paper);
          oval(c, 246 + i * 12, 88 - i * 2, 18, 5, const Color(0xffdceae0));
        }
      case CampusSetting.arcade:
        room(const Color(0xff42405d), const Color(0xff847692));
        for (var i = 0; i < 5; i++) {
          final x = 12 + i * 59.0;
          box(c, x, 51, 43, 57, 4, ink);
          box(c, x + 3, 55, 37, 7, 1, const Color(0xffbc859c));
          box(c, x + 6, 65, 31, 22, 2, const Color(0xff7eabb2));
          dot(c, x + 11 + (i * 4 + t * 25) % 19, 77, 2, paper);
          box(c, x + 3, 91, 37, 5, 1, const Color(0xff9c96b3));
        }
      case CampusSetting.haunted:
        room(const Color(0xff3e384e), const Color(0xff766376));
        for (var i = 0; i < 3; i++) {
          final x = 20 + i * 104.0;
          box(c, x, 47, 52, 64, 21, ink);
          box(c, x + 5, 54, 42, 58, 18, const Color(0xff2e293a));
          dot(c, x + 23, 79 + beat, 2.2, paper);
          dot(c, x + 30, 79 + beat, 2.2, paper);
        }
        for (final x in [13.0, 277.0]) {
          oval(c, x, 103, 21, 16, const Color(0xffdb8751));
          glyph(c, Icons.sentiment_satisfied, x, 103, 15, ink);
        }
      case CampusSetting.trayReturn:
        _drawTrayReturnRoom(c, t);
      case CampusSetting.dining:
        // 食堂大厅：白墙 + 绿色瓷砖取餐背景 + 挂式菜单屏；前景中央留给就餐者与餐盘。
        room(const Color(0xfff1ece2), const Color(0xffd8d2c4), horizon: 104);
        // 绿色瓷砖取餐背景（配色对齐 dining_art 道具）。
        box(c, 0, 56, 300, 44, 0, const Color(0xff5e8f74));
        for (var gx = 12.0; gx < 300; gx += 12) {
          line(c, gx, 56, gx, 100, const Color(0xffcfe0d2), .7);
        }
        for (final gy in [66.0, 76.0, 86.0, 96.0]) {
          line(c, 0, gy, 300, gy, const Color(0xffcfe0d2), .7);
        }
        for (var gx = 18.0; gx < 300; gx += 24) {
          box(c, gx, 57, 11, 42, 0, const Color(0xff8fb99d).withAlpha(46));
        }
        // 两块挂式菜单屏：吊杆从顶面落到边框。
        for (final mx in [36.0, 218.0]) {
          line(c, mx + 8, 34, mx + 8, 42, ink, 1.4);
          line(c, mx + 38, 34, mx + 38, 42, ink, 1.4);
          box(c, mx, 42, 46, 22, 2, ink);
          box(c, mx + 3, 45, 40, 16, 1, paper);
          line(c, mx + 6, 49, mx + 38, 49, const Color(0xff79a88f), 1.2);
          line(c, mx + 6, 53, mx + 30, 53, const Color(0xffc1a06b), 1.2);
          line(c, mx + 6, 57, mx + 34, 57, const Color(0xff9c7a5f), 1.2);
        }
        light(145, paper);
        counter(98, const Color(0xff9c7a5f));
        // 餐盘点落在柜台台面上，带投影。
        for (var i = 0; i < 6; i++) {
          final px = 34 + i * 47.0;
          oval(c, px, 100, 20, 4, const Color(0xff8a6a50));
          oval(c, px, 97, 18, 5, paper);
          oval(c, px, 96, 11, 3, const Color(0xffcf9660));
        }
        // 两侧餐椅靠背，中央不挡人物；椅脚落地带接触阴影。
        for (final cx in [10.0, 276.0]) {
          box(c, cx, 112, 14, 22, 2, const Color(0xffb9d3d6));
          box(c, cx + 2, 115, 10, 5, 1, paper);
          line(c, cx + 3, 134, cx + 3, 140, wood, 1.6);
          line(c, cx + 11, 134, cx + 11, 140, wood, 1.6);
          oval(c, cx + 7, 140, 16, 2.4, const Color(0x2b756659));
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
      case CampusSetting.convenienceStore:
        const fmGreen = Color(0xff2c9d51),
            fmBlue = Color(0xff1689bd),
            shopWhite = Color(0xfffcfdfb),
            fridgeInk = Color(0xff7a9da4),
            fridgeGlass = Color(0xffdbeef0);
        room(shopWhite, const Color(0xffdce5e4), horizon: 106);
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
        box(c, 268, 69, 23, 38, .5, const Color(0xffc3d9e0));
        line(c, 279, 70, 279, 107, fridgeInk, .9);
        line(c, 276, 86, 276, 91, fmBlue, 1);
        if (spec.activity != CampusSceneActivity.serveOden) {
          box(c, 16, 117, 83, 14, 1.8, shopWhite);
          box(c, 16, 116, 83, 3, 1, fmGreen);
          box(c, 16, 128, 83, 2, 1, fmBlue);
          box(c, 73, 110, 17, 9, 1, fridgeInk);
        }
      case CampusSetting.dorm:
        _drawDormLoft(c, sceneLighting);
      case CampusSetting.clubroom:
        room(const Color(0xffd8cddf), const Color(0xffae9e93));
        // The showcase runs against the board wall of the club's own room, so
        // the space keeps its notice board instead of turning into a lecture hall.
        box(c, 17, 45, 90, 43, 2, wood);
        box(c, 20, 48, 84, 37, 1, const Color(0xffceab83));
        for (var i = 0; i < 4; i++) {
          box(c, 24 + i * 18, 52 + i % 2 * 6, 15, 20, 1,
              i.isEven ? paper : const Color(0xffa4cbc2));
        }
        if (source == 'clubShowcase') {
          // The club's own room sets out the run-of-show card on the board.
          box(c, 96, 50, 34, 21, 1, paper);
          line(c, 100, 55, 126, 55, const Color(0xff7c998f), 1.1);
          line(c, 100, 59, 122, 59, const Color(0xffc1a06b), 1.1);
          line(c, 100, 63, 124, 63, const Color(0xffa4cbc2), 1.1);
          box(c, 138, 44, 38, 3, 1, const Color(0xffb7b0a2));
        }
        window(182, 46, 43, 47);
        // Folding tables and clipboards wait by the door for the shape-up.
        for (final x in [234.0, 264.0]) {
          box(c, x - 3, 66, 5, 40, 1, const Color(0xff8f8a80));
          box(c, x - 9, 62, 24, 5, 1, const Color(0xffb7b0a2));
        }
        box(c, 240, 90, 22, 5, 1, paper);
        oval(c, 151, 96, 100, 13, const Color(0xff7c998f));
        for (var i = 0; i < 4; i++) {
          box(c, 120 + i * 14, 91 + i % 2 * 3, 9, 6, 1, paper);
        }
        if (source == 'clubShowcase') {
          // The club's sheet stand faces the seats, with the run-of-show card on it.
          box(c, 124, 78, 46, 14, 2, ink);
          box(c, 127, 81, 40, 9, 1, paper);
          line(c, 131, 84, 162, 84, const Color(0xff7c998f), 1.2);
          line(c, 131, 87, 155, 87, const Color(0xffc1a06b), 1.2);
          line(c, 147, 92, 147, 104, ink, 1.6);
          line(c, 140, 104, 154, 104, ink, 1.6);
        }
      case CampusSetting.pool:
        room(const Color(0xffb7dfdf), const Color(0xff78b8c5), horizon: 79);
        for (final y in [84.0, 108.0, 131.0]) {
          line(c, 0, y, 300, y, const Color(0xffc4e1db), 1.3);
          for (var i = 0; i < 18; i++) {
            box(c, i * 17.0, y - 1, 6, 2, .8,
                i.isEven ? const Color(0xff578b9c) : paper);
          }
        }
        final edge = campusFloorFor(location).edge;
        box(c, 0, edge, 300, 162 - edge, 0, const Color(0xffc7c3b4));
        line(c, 0, edge, 300, edge, paper, 2);
        for (var i = 0; i < 13; i++) {
          line(c, i * 25.0, edge + 1, i * 25.0, 162, const Color(0xffaba99e),
              .7);
        }
    }
  }

  // ── 第七轮：R101 危机/转折事件专属背景 ──
  // 真实链路里 task.id 是 snake 事件 id（同时是注册表 key），painter 侧 source 为 null，
  // 因此分派同时匹配 id 与 sceneSource 别名；只画环境与背景道具，人物站位区留空，
  // 与 campus_scene_live 的 doorRain / microwave / wakeRush 前景 overlay 对齐，
  // 不重复绘制微波炉、门板、床铺与 runner。
  bool _r7Background(Canvas c, double t) {
    final token = source ?? id;
    switch (token) {
      case 'canteenMicrowaveRewind':
      case 'canteen_microwave_rewind':
        _r7CanteenMicrowave(c, t);
        return true;
      case 'rainyHallwayDoor':
      case 'crisis_rainy_door':
        _r7RainyHallway(c, t);
        return true;
      case 'midnightCallScreen':
      case 'crisis_midnight_call':
        _r7MidnightCall(c, t);
        return true;
      case 'autumnCrossroad':
      case 'crisis_autumn_crossroad':
        _r7AutumnCrossroad(c, t);
        return true;
      case 'adventGlowingScreen':
      case 'ev_ai_neuro_quip':
        _r7AdventGlow(c, t);
        return true;
      case 'dormCurtainMorning':
      case 'ev_825_morning':
        _r7CurtainMorning(c, t);
        return true;
      case 'phoneStorageAlbum':
      case 'ev_album_full':
        _r7AlbumStorage(c, t);
        return true;
      case 'lateNightMicStream':
      case 'ev_sleepless_friday':
        _r7MicStream(c, t);
        return true;
      default:
        return false;
    }
  }

  // 深夜十点半空食堂角落；微波炉/转盘/餐盒由 microwave overlay 绘制，
  // 背景只给暗绿瓷砖、空桌椅与偏暗吊灯，留克制的轮回异样暖光。
  void _r7CanteenMicrowave(Canvas c, double t) {
    const wall = Color(0xffd2c7b2),
        floor = Color(0xffb0a48f),
        tile = Color(0xff77948a),
        tileLine = Color(0x4dcfe0d2),
        chair = Color(0xffaec9cc),
        table = Color(0xffece4d2),
        wood = Color(0xff96654e),
        ink = Color(0xff364958),
        warm = Color(0xffefd9a8),
        cool = Color(0xff9fb8ad);
    // 食堂墙面与地面。
    box(c, 0, 34, 300, 128, 0, wall);
    _drawInteriorFloor(c, 106, floor, tiles: true);
    line(c, 0, 106, 300, 106, ink.withAlpha(80), 2);
    // 绿瓷砖 backsplash 墙裙。
    box(c, 0, 56, 300, 42, 0, tile);
    for (var gx = 12.0; gx < 300; gx += 12) {
      line(c, gx, 56, gx, 98, tileLine, .7);
    }
    for (final gy in [66.0, 76.0, 86.0, 96.0]) {
      line(c, 0, gy, 300, gy, tileLine, .7);
    }
    // 两块偏暗挂式菜单屏，吊杆落边框。
    for (final mx in [30.0, 214.0]) {
      line(c, mx + 9, 34, mx + 9, 42, ink, 1.4);
      box(c, mx, 42, 46, 20, 2, ink);
      box(c, mx + 3, 45, 40, 14, 1, const Color(0xffd8cfbc));
      line(c, mx + 6, 49, mx + 38, 49, cool, 1.1);
      line(c, mx + 6, 53, mx + 32, 53, warm, 1.1);
    }
    // 暖光落在微波炉角落，冷光在左侧；顶灯压低亮度。
    line(c, 188, 34, 188, 50, ink, 1.4);
    oval(c, 188, 52, 18, 6, warm.withAlpha(90));
    dot(c, 188, 53, 2.5, const Color(0xffffe7a3));
    line(c, 52, 34, 52, 50, ink, 1.4);
    oval(c, 52, 52, 16, 5, cool.withAlpha(80));
    // 两侧空餐桌椅接地，中央/右侧留给 overlay 微波炉。
    for (final cx in [14.0, 262.0]) {
      box(c, cx, 116, 24, 4, 1, table);
      line(c, cx + 4, 120, cx + 4, 138, wood, 1.5);
      line(c, cx + 20, 120, cx + 20, 138, wood, 1.5);
      box(c, cx - 2, 122, 8, 12, 2, chair);
      oval(c, cx + 12, 140, 26, 2.4, const Color(0x2b756659));
    }
    oval(c, 188, 100, 52, 10, warm.withAlpha(38));
  }

  // 雨夜走廊：门板/把手/雨丝/runner 由 doorRain overlay 绘制；背景给墙面门套开口、
  // 透视走廊、远端大玻璃窗、夜色光晕与地面倒影，不重复画门板与内框。
  void _r7RainyHallway(Canvas c, double t) {
    const wall = Color(0xff4a5966),
        floor = Color(0xff46525c),
        frame = Color(0xff6b7672),
        recess = Color(0xff2c3741),
        glass = Color(0xff33424e),
        sky = Color(0xff2e3b47),
        halo = Color(0xffd6c69c),
        sheen = Color(0x559fb6ad),
        lineC = Color(0x9964717a);
    // 走廊墙面与湿地面。
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 108, 300, 54, 0, floor);
    // 左侧墙面门套开口：外框压在墙面上，内凹门洞留给 overlay 门板。
    box(c, 148, 50, 56, 80, 2, frame);
    box(c, 156, 55, 42, 75, 1, recess);
    line(c, 148, 50, 148, 130, frame, 2);
    line(c, 204, 50, 204, 130, frame, 2);
    // 透视：侧墙脚线与顶线向远端窗口收拢。
    line(c, 0, 108, 196, 102, lineC, 1.2);
    line(c, 300, 108, 260, 102, lineC, 1.2);
    line(c, 0, 42, 196, 46, lineC, 1.2);
    line(c, 300, 42, 260, 46, lineC, 1.2);
    // 远端大玻璃窗（靠右）：框料 + 夜色 + 柔和路灯光晕。
    box(c, 196, 44, 64, 58, 2, frame);
    box(c, 199, 47, 58, 52, 1, sky);
    line(c, 228, 47, 228, 99, frame, 1.4);
    line(c, 199, 73, 257, 73, frame, 1.2);
    oval(c, 232, 60, 22, 12, halo.withAlpha(60));
    dot(c, 232, 60, 3, halo);
    box(c, 206, 80, 12, 19, 0, glass);
    box(c, 220, 84, 10, 15, 0, glass);
    // 湿地面倒影 + 门缝冷白光梯形向左侧地面漫开。
    oval(c, 228, 116, 62, 8, sheen);
    line(c, 210, 112, 210, 134, sheen, 1);
    line(c, 246, 112, 246, 134, sheen, 1);
    fill(
        c,
        Path()
          ..moveTo(150, 108)
          ..lineTo(118, 128)
          ..lineTo(150, 128)
          ..close(),
        const Color(0x66dbe7ea));
  }

  // 深夜书桌俯斜视角：打开的笔记本（提交界面色块）、平放桌面的来电手机、
  // 桌角水杯与集中台灯光圈。
  void _r7MidnightCall(Canvas c, double t) {
    const wall = Color(0xff49525a),
        floor = Color(0xff6e6052),
        wood = Color(0xff7d5a41),
        ink = Color(0xff364958),
        screen = Color(0xffcfe3dd),
        cool = Color(0xff9fb8ad),
        lamp = Color(0xffefd9a8);
    // 深夜宿舍墙面与木地板。
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 112, 300, 50, 0, floor);
    // 书桌台面与桌腿。
    box(c, 24, 100, 210, 5, 2, wood);
    line(c, 30, 105, 30, 138, wood, 1.8);
    line(c, 228, 105, 228, 138, wood, 1.8);
    oval(c, 129, 139, 200, 3, const Color(0x2b756659));
    // 中左打开的笔记本：底座 + 屏幕，文档/提交界面色块，无乱码。
    box(c, 56, 86, 56, 13, 2, ink);
    box(c, 58, 60, 52, 27, 2, ink);
    box(c, 61, 63, 46, 21, 1, screen);
    line(c, 65, 68, 101, 68, cool, 1.4);
    line(c, 65, 73, 95, 73, const Color(0xffb56c5e), 1.2);
    line(c, 65, 78, 99, 78, cool, 1.2);
    box(c, 65, 82, 16, 3, 1, const Color(0xff88ac9d));
    // 平放桌面的手机：来电圆环波纹 + 绿接听 / 红挂断。
    box(c, 132, 92, 30, 18, 3, ink);
    box(c, 135, 94, 24, 14, 1, const Color(0xff3a4650));
    oval(c, 147, 101, 16, 10, const Color(0x339fb8ad));
    oval(c, 147, 101, 10, 6, const Color(0x559fb8ad));
    dot(c, 147, 101, 3, screen);
    dot(c, 139, 107, 3, const Color(0xff6fae7a));
    dot(c, 155, 107, 3, const Color(0xffc16d59));
    // 桌角一杯水。
    box(c, 196, 90, 12, 10, 2, const Color(0x66cfe3dd));
    line(c, 198, 93, 206, 93, const Color(0x88ffffff), 1);
    // 台灯臂 + 集中光圈落在桌面。
    line(c, 210, 100, 210, 72, ink, 1.6);
    box(c, 204, 68, 13, 6, 2, ink);
    oval(c, 150, 103, 90, 14, lamp.withAlpha(30));
  }

  // 深秋黄昏岔路口：冷灰蓝天空、接地的远处学术楼、两条分岔石板路、左侧金黄银杏；
  // 不画深色远景柱状人影，路侧以一盏简洁路灯点缀。
  void _r7AutumnCrossroad(Canvas c, double t) {
    // 天空（低饱和冷灰蓝）。
    box(c, 0, 34, 300, 128, 0, const Color(0xff74869c));
    // 远处草地与地面。
    box(c, 0, 80, 300, 72, 0, const Color(0xffa8b28a));
    // 远处 DKU 学术楼：白墙 + 玻璃条带，底部落到草地线。
    box(c, 100, 78, 100, 26, 1, const Color(0xffece3d0));
    for (var i = 0; i < 6; i++) {
      box(c, 106 + i * 15, 82, 10, 16, 0, const Color(0xffa9bfbc));
    }
    line(c, 100, 104, 200, 104, const Color(0xff8fa078), 1.2);
    // 前方分岔的两条石板路。
    fill(
        c,
        Path()
          ..moveTo(120, 104)
          ..lineTo(150, 104)
          ..lineTo(96, 146)
          ..lineTo(40, 146)
          ..close(),
        const Color(0xffcfc3aa));
    fill(
        c,
        Path()
          ..moveTo(150, 104)
          ..lineTo(180, 104)
          ..lineTo(260, 146)
          ..lineTo(204, 146)
          ..close(),
        const Color(0xffc8bc9d));
    line(c, 120, 104, 40, 146, const Color(0xffb7ab92), 1.2);
    line(c, 180, 104, 260, 146, const Color(0xffb7ab92), 1.2);
    // 左侧利落金黄银杏：树干 + 两层叶冠。
    for (final (tx, s) in [(18.0, 1.0), (48.0, .82)]) {
      line(c, tx, 104, tx, 70, const Color(0xff7d5a41), 3 * s);
      oval(c, tx, 62, 30 * s, 24 * s, const Color(0xffd8a94e));
      oval(c, tx + 5, 58, 20 * s, 16 * s, const Color(0xffe3bc66));
    }
    // 飘落矢量秋叶。
    for (var i = 0; i < 9; i++) {
      final a = (t * .5 + i * .17) % 1;
      final x = 30 + i * 24 + math.sin(a * 6 + i) * 6;
      oval(c, x, 50 + a * 70, 3.4, 1.8, const Color(0xffc9943f));
    }
    // 路侧一盏简洁路灯（细杆 + 灯头）。
    line(c, 252, 104, 252, 74, const Color(0xff5b6462), 2);
    box(c, 247, 70, 10, 6, 2, const Color(0xff5b6462));
    dot(c, 252, 78, 1.8, const Color(0xffe8d7a4));
  }

  // 深夜工位；中左主光源 IDE+Terminal 屏幕由背景层自绘，共享 compute 显示器已抑制；
  // 背景给暗室、窗外薄雾、桌面与冷白微光溢出，克制冷峻。
  void _r7AdventGlow(Canvas c, double t) {
    const wall = Color(0xff434e57),
        floor = Color(0xff4b555c),
        wood = Color(0xff6b5d52),
        ink = Color(0xff364958),
        inkDark = Color(0xff364048),
        screenDeep = Color(0xff2a333a),
        treeBg = Color(0xff333d43),
        termBg = Color(0xff262e33),
        teal = Color(0xff618b81),
        tealLight = Color(0xff81a69c),
        terra = Color(0xffb56c5e),
        paper = Color(0xffd9cbb8),
        paperLight = Color(0xffe6ddc9),
        cursor = Color(0xfff0ddc3),
        cool = Color(0xffcfe3dd),
        mist = Color(0x559fb6b4);
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 112, 300, 50, 0, floor);
    // 远处窗户 + 深夜薄雾 + 零星远灯。
    box(c, 196, 44, 80, 52, 2, ink);
    box(c, 199, 47, 74, 46, 1, const Color(0xff2b3742));
    line(c, 236, 47, 236, 93, ink, 1.4);
    box(c, 199, 72, 74, 10, 0, mist);
    for (final dx in [206.0, 224.0, 248.0, 262.0]) {
      dot(c, dx, 66, 1.2, const Color(0xffc9b98f));
    }
    // 桌面 + 双腿落地；桌底接触阴影。
    box(c, 24, 100, 210, 5, 2, wood);
    line(c, 30, 105, 30, 138, wood, 1.8);
    line(c, 228, 105, 228, 138, wood, 1.8);
    oval(c, 129, 139, 210, 4, const Color(0x2b756659));
    oval(c, 95, 78, 112, 42, cool.withAlpha(24));
    // 中左主光源：深灰低饱和 IDE + Terminal 屏幕（背景层自绘，不依赖共享 compute 显示器）。
    box(c, 40, 54, 110, 46, 3, inkDark);
    box(c, 43, 57, 104, 40, 1, screenDeep);
    // 左侧文件树色条。
    box(c, 43, 57, 20, 40, 0, treeBg);
    const treeRows = [teal, terra, paper];
    for (var i = 0; i < 3; i++) {
      final ry = 61.0 + i * 6.0;
      dot(c, 47, ry + 1, 1.2, treeRows[i]);
      box(c, 51, ry, 9, 2, .5, treeRows[i].withAlpha(170));
    }
    line(c, 63, 57, 63, 97, inkDark, 1);
    // 主区代码语法高亮色块（雾绿 / 陶土 / 暖纸石）。
    box(c, 67, 61, 22, 2, .5, teal);
    box(c, 95, 61, 12, 2, .5, paper);
    box(c, 67, 66, 16, 2, .5, terra);
    box(c, 89, 66, 8, 2, .5, tealLight);
    box(c, 67, 71, 26, 2, .5, paperLight);
    box(c, 99, 71, 10, 2, .5, terra);
    box(c, 67, 76, 14, 2, .5, teal);
    box(c, 85, 76, 9, 2, .5, paper);
    // 底部终端命令行 + 一行高亮闪烁矩形光标。
    box(c, 67, 83, 77, 11, 0, termBg);
    box(c, 70, 86, 30, 2, 1, paper.withAlpha(180));
    final cursorOn = (t * 2).floor() % 2 == 0;
    if (cursorOn) box(c, 102, 85, 3, 5, 1, cursor);
    // 支架 + 键盘边缘。
    line(c, 85, 100, 85, 103, inkDark, 2);
    line(c, 105, 100, 105, 103, inkDark, 2);
    box(c, 66, 102, 50, 2, 1, const Color(0xff4a555c));
    for (var i = 0; i < 6; i++) {
      line(c, 70 + i * 7.5, 103, 73 + i * 7.5, 103, const Color(0xff5b6462), .8);
    }
    // 左侧空书架剪影。
    box(c, 12, 62, 18, 3, 1, const Color(0xff454f55));
    box(c, 14, 66, 8, 10, 0, const Color(0xff4f5a60));
    box(c, 24, 68, 6, 8, 0, const Color(0xff5b6462));
  }

  // 两人寝床铺视角；床体/枕头由 wakeRush overlay 绘制，背景给拉严的米白
  // 遮光床帘、帘缝清晨暖白斜光束、床头亮屏时间 08:25 与微皱被角。
  void _r7CurtainMorning(Canvas c, double t) {
    _drawDormLoft(c, CampusSceneLighting.morning);
  }

  void _r7AlbumStorage(Canvas c, double t) {
    _drawDormLoft(c, sceneLighting);
    const wood = Color(0xff896c65);
    for (var i = 0; i < 3; i++) {
      final x = 31.0 + 14 * i;
      box(c, x, 89, 10, 13, 1, const Color(0xfff8ecdb));
      box(c, x + 1, 90, 8, 8, .7,
          [const Color(0xff9db7af), const Color(0xffd19a82), const Color(0xff978ba9)][i]);
      line(c, x + 2, 98, x + 8, 98, wood, .45);
    }
  }

  // 周五深夜靠窗书桌：暖黄小台灯、桌面电容麦克风（一枚指示灯）、暗色调
  // 推流/聊天笔记本边缘；落地窗外灰蓝薄雾夜景，远处高架桥路灯连成暖光排。
  void _r7MicStream(Canvas c, double t) {
    const wall = Color(0xff454e56),
        floor = Color(0xff4b535a),
        wood = Color(0xff6b5d52),
        ink = Color(0xff364958),
        mic = Color(0xff59656c),
        lamp = Color(0xffefd9a8);
    // 深夜墙面与木地板。
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 112, 300, 50, 0, floor);
    // 前方大落地窗：灰蓝薄雾夜色。
    box(c, 150, 38, 138, 74, 2, ink);
    box(c, 153, 41, 132, 68, 1, const Color(0xff36434e));
    line(c, 219, 41, 219, 109, ink, 1.6);
    line(c, 153, 75, 285, 75, ink, 1.2);
    box(c, 153, 78, 132, 12, 0, const Color(0x559fb6b4));
    // 远处高架桥 + 一排暖光路灯。
    line(c, 160, 96, 280, 96, const Color(0xff59656c), 2);
    for (var i = 0; i < 7; i++) {
      dot(c, 164 + i * 17, 92, 1.6, const Color(0xffd3aa69));
    }
    // 桌面 + 双腿落地；桌底接触阴影。
    box(c, 20, 100, 220, 5, 2, wood);
    line(c, 26, 105, 26, 138, wood, 1.8);
    line(c, 234, 105, 234, 138, wood, 1.8);
    oval(c, 130, 139, 220, 4, const Color(0x2b756659));
    // 中左暖黄小台灯。
    line(c, 40, 100, 40, 74, ink, 1.6);
    box(c, 34, 70, 13, 6, 2, ink);
    oval(c, 40, 78, 20, 10, lamp.withAlpha(34));
    // 桌面电容麦克风：网头 + 机身 + 一枚微小指示灯。
    box(c, 70, 80, 12, 20, 3, mic);
    oval(c, 76, 78, 12, 8, const Color(0xff5b6462));
    dot(c, 76, 96, 1.4, const Color(0xff6fae7a));
    line(c, 76, 100, 76, 102, ink, 1.4);
    // 打开的暗色调推流/聊天窗口边缘笔记本。
    box(c, 96, 72, 64, 28, 2, ink);
    box(c, 99, 75, 58, 22, 1, const Color(0xff3a4650));
    for (var i = 0; i < 3; i++) {
      line(c, 103, 80 + i * 5, 151 - i * 8, 80 + i * 5,
          const Color(0xff5b6462), 1.2);
    }
  }
}
