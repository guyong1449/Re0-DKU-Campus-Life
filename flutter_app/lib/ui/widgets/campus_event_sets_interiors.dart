part of 'campus_event_scene.dart';

extension _EventSetInteriors on _EventPainter {
  void _drawKitchenOrWorkshopSet(Canvas c, CampusSetting location) {
    final kitchen = location == CampusSetting.kitchen;
    _setRoom(c, kitchen ? const Color(0xfff4eee2) : const Color(0xfff0ddc3),
        const Color(0xffd1b89c));
    _setWindow(c, 25, 45, 54, 37);
    _setShelves(c, 205);
    _setCounter(c, 101,
        kitchen ? const Color(0xff88ac9d) : const Color(0xffba9069));
    for (final xx in [35.0, 85.0, 135.0, 185.0, 235.0]) {
      box(c, xx, 106, 32, 12, 1, _setPaper);
      line(c, xx + 14, 109, xx + 19, 109, _setWood, 1.3);
    }
    if (kitchen) {
      oval(c, 104, 99, 30, 5, _setInk);
      outline(
          c,
          Path()
            ..moveTo(99, 96)
            ..quadraticBezierTo(99, 79, 109, 86)
            ..lineTo(109, 91),
          _setInk,
          2);
    } else {
      for (var i = 0; i < 4; i++) {
        line(c, 132 + i * 4, 97, 130 + i * 5.0, 79 + i * 2.0, _setWood, 2);
      }
      box(c, 128, 92, 20, 9, 1, _setInk);
    }
  }

  void _drawTheatreSet(Canvas c, double beat) {
    _setRoom(c, const Color(0xff343e50), const Color(0xff896d64), horizon: 112);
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
      box(c, x, 84, 16, 26, 2, _setInk);
      dot(c, x + 8, 101, 5, const Color(0xff675969));
      dot(c, x + 8, 90, 2, _setPaper);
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
  }

  void _drawGallerySet(Canvas c) {
    _setRoom(c, const Color(0xfffff4df), const Color(0xffdfb58b));
    const side = Color(0xffe1ebed);
    const front = Color(0xfffffaf0);
    const edge = Color(0xff8d9c9a);
    line(c, 0, 106, 300, 106, const Color(0xffbc8c67), 1.1);
    for (final y in [126.0, 147.0]) {
      line(c, 0, y, 300, y, const Color(0x269b6648), .7);
    }
    void printAt(double x, double y, double w, double h, int variant) {
      const palettes = [
        (Color(0xffb1d5ec), Color(0xff346f84), Color(0xfff2bc7b)),
        (Color(0xffc99a8b), Color(0xff725778), Color(0xffe2c88e)),
        (Color(0xffbbd5a5), Color(0xff45877f), Color(0xfff5e7c9)),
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
    if (spec.galleryArtwork) {
      for (final (x, w, j) in [(19.0, 32.0, 0), (64.0, 20.0, 3), (119.0, 30.0, 2), (164.0, 29.0, 5), (225.0, 23.0, 4), (263.0, 22.0, 1)]) {
        printAt(x, 44, w, 18, j);
      }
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
      if (spec.galleryArtwork) {
        printAt(x + 7, y + 10, w * .45, 20, j);
        printAt(fold + 3, y + 13, w * .21, 13, j + 3);
        line(c, x + 7, y + 35, x + 18, y + 35, edge, .8);
      }
    }
  }

  void _drawBadmintonHallSet(Canvas c) {
    _setRoom(c, const Color(0xfff2eee5), const Color(0xff8aa69c), horizon: 90);
    _setWindow(c, 10, 42, 280, 37);
    for (final y in [102.0, 149.0]) {
      line(c, 24, y, 275, y, _setPaper, 1.4);
    }
    for (final x in [24.0, 65.0, 234.0, 275.0]) {
      line(c, x, 102, x, 149, _setPaper, 1);
    }
    // The 20:20 rally owns its net and draws it behind both players.
    if (id != 'gym_badminton_deuce' &&
        id != 'badminton_court_opening' &&
        id != 'gym') {
      line(c, 148, 88, 148, 145, _setInk, 2);
      for (var i = 0; i < 7; i++) {
        line(c, 148 + i * 3, 89 - i * .8, 148 + i * 3, 100 - i * .8, _setInk, .6);
      }
      for (var i = 0; i < 3; i++) {
        line(c, 148, 89 + i * 4, 166, 84 + i * 4, _setInk, .7);
      }
    }
  }

  void _drawTeachingLabSet(Canvas c) {
    _setRoom(c, const Color(0xfff3efe7), const Color(0xffcbc4b8));
    _setWindow(c, 12, 42, 115, 43);
    _setWindow(c, 138, 42, 139, 43);
    _setCounter(c, 97, const Color(0xff83a49d));
    for (final x in [22.0, 62.0, 241.0, 267.0]) {
      box(c, x, 65, 8, 30, 1, _setPaper);
      box(c, x - 1, 81, 10, 11, 1, const Color(0xffafcbce));
    }
  }

  void _drawLaundrySet(Canvas c) {
    _setRoom(c, const Color(0xffc2dce0), const Color(0xff92a199));
    // Ambient drums use elapsed time, not the reversible narrative pose.
    for (var i = 0; i < 3; i++) {
      final x = 11.0 + i * 72;
      box(c, x, 56, 57, 50, 4, _setPaper);
      box(c, x + 5, 60, 44, 5, 1, _setInk);
      dot(c, x + 29, 84, 15, _setInk);
      dot(c, x + 29, 84, 11, const Color(0xff83aab8));
      // Every drum turns while its cycle runs and stops on its own.
      c.save();
      c.translate(x + 29, 84);
      c.rotate(_laundryDrumAngle(i));
      oval(c, 0, 4, 16, 6, const Color(0xffd8e8d1));
      oval(c, 0, -2, 9, 4, const Color(0xffc6dfd2));
      c.restore();
    }
    // A folding ledge and a laundry basket sit on the right of the floor.
    box(c, 236, 96, 56, 3, 1, _setWood);
    for (final x in [239.0, 289.0]) {
      line(c, x, 99, x, 118, _setWood, 2);
    }
    for (var i = 0; i < 3; i++) {
      oval(c, 246 + i * 12, 93, 22, 6, _setPaper);
      oval(c, 246 + i * 12, 92, 18, 4, const Color(0xffdceae0));
    }
  }

  void _drawArcadeSet(Canvas c, double t) {
    _setRoom(c, const Color(0xff44536a), const Color(0xff837065));
    for (var i = 0; i < 5; i++) {
      final x = 12 + i * 59.0;
      box(c, x, 51, 43, 57, 4, _setInk);
      box(c, x + 3, 55, 37, 7, 1, const Color(0xffbc859c));
      box(c, x + 6, 65, 31, 22, 2, const Color(0xff7eabb2));
      dot(c, x + 11 + (i * 4 + t * 25) % 19, 77, 2, _setPaper);
      box(c, x + 3, 91, 37, 5, 1, const Color(0xff9c96b3));
    }
  }

  void _drawHauntedSet(Canvas c, double beat) {
    _setRoom(c, const Color(0xff394557), const Color(0xff7b6456));
    for (var i = 0; i < 3; i++) {
      final x = 20 + i * 104.0;
      box(c, x, 47, 52, 64, 21, _setInk);
      box(c, x + 5, 54, 42, 58, 18, const Color(0xff2e293a));
      dot(c, x + 23, 79 + beat, 2.2, _setPaper);
      dot(c, x + 30, 79 + beat, 2.2, _setPaper);
    }
    for (final x in [13.0, 277.0]) {
      oval(c, x, 103, 21, 16, const Color(0xffdb8751));
      glyph(c, Icons.sentiment_satisfied, x, 103, 15, _setInk);
    }
  }

  void _drawClubroomSet(Canvas c) {
    _setRoom(c, const Color(0xffefe6dc), const Color(0xff8e867c),
        horizon: isDiceThesisScene ? 93 : 106);
    // The showcase runs against the board wall of the club's own room, so
    // the space keeps its notice board instead of turning into a lecture hall.
    box(c, 17, 45, 90, 43, 2, _setWood);
    box(c, 20, 48, 84, 37, 1, const Color(0xffceab83));
    for (var i = 0; i < 4; i++) {
      box(c, 24 + i * 18, 52 + i % 2 * 6, 15, 20, 1,
          i.isEven ? _setPaper : const Color(0xffa4cbc2));
    }
    if (source == 'clubShowcase') {
      // The club's own room sets out the run-of-show card on the board.
      box(c, 96, 50, 34, 21, 1, _setPaper);
      line(c, 100, 55, 126, 55, const Color(0xff7c998f), 1.1);
      line(c, 100, 59, 122, 59, const Color(0xffc1a06b), 1.1);
      line(c, 100, 63, 124, 63, const Color(0xffa4cbc2), 1.1);
      box(c, 138, 44, 38, 3, 1, const Color(0xffb7b0a2));
    }
    _setWindow(c, 182, 46, 43, 47);
    // The dice scene supplies its own play table. Keep only the side
    // furniture, with its feet visibly inside the floor plane.
    final sideDrop = isDiceThesisScene ? 14.0 : 0.0;
    for (final x in [234.0, 264.0]) {
      box(c, x - 3, 66 + sideDrop, 5, 40, 1, const Color(0xff8f8a80));
      box(c, x - 9, 62 + sideDrop, 24, 5, 1, const Color(0xffb7b0a2));
    }
    if (!isDiceThesisScene) {
      box(c, 240, 90, 22, 5, 1, _setPaper);
      oval(c, 151, 96, 100, 13, const Color(0xff7c998f));
      for (var i = 0; i < 4; i++) {
        box(c, 120 + i * 14, 91 + i % 2 * 3, 9, 6, 1, _setPaper);
      }
    }
    if (source == 'clubShowcase') {
      // The club's sheet stand faces the seats, with the run-of-show card on it.
      box(c, 124, 78, 46, 14, 2, _setInk);
      box(c, 127, 81, 40, 9, 1, _setPaper);
      line(c, 131, 84, 162, 84, const Color(0xff7c998f), 1.2);
      line(c, 131, 87, 155, 87, const Color(0xffc1a06b), 1.2);
      line(c, 147, 92, 147, 104, _setInk, 1.6);
      line(c, 140, 104, 154, 104, _setInk, 1.6);
    }
  }

  void _drawPoolSet(Canvas c, CampusSetting location) {
    _setRoom(c, const Color(0xffc6e4e2), const Color(0xff4e8da1), horizon: 79);
    _drawPoolLanes(c, location);
  }

  void _drawPoolLanes(Canvas c, CampusSetting location) {
    final edge = campusFloorFor(location).edge;
    box(c, 0, 79, 300, edge - 79, 0, const Color(0xff4e8da1));
    for (final y in [84.0, 108.0, 131.0]) {
      line(c, 0, y, 300, y, const Color(0xffc4e1db), 1.3);
      for (var i = 0; i < 18; i++) {
        box(c, i * 17.0, y - 1, 6, 2, .8,
            i.isEven ? const Color(0xff578b9c) : _setPaper);
      }
    }
    box(c, 0, edge, 300, 162 - edge, 0, const Color(0xffc7c3b4));
    line(c, 0, edge, 300, edge, _setPaper, 2);
    for (var i = 0; i < 13; i++) {
      line(c, i * 25.0, edge + 1, i * 25.0, 162, const Color(0xffaba99e),
          .7);
    }
  }
}
