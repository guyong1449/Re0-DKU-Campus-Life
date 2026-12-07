part of 'campus_event_scene.dart';

extension _CampusLakeSceneFix on _EventPainter {
  bool drawLakeSceneFix(Canvas c, double t) {
    if (id != 'dayuwan_water_sample') return false;

    final ambient = sceneAmbientPhase;
    final phase = ambient ?? (timelineMilliseconds > 0 ? t : .40);
    final ripple = math.sin(phase * math.pi * 2);
    final reach = (.5 - .5 * math.cos(phase * math.pi * 2));
    _drawDayuBayWaterfront(c, phase);

    const hero = Offset(119, 142);
    const other = Offset(183, 142);
    final heroHand = Offset(11.5 + reach * 5, -17 - reach * 7);
    final otherHand = Offset(10 + reach * 5, -19 - (1 - reach) * 5);
    final bob = ambient == null ? 0.0 : ripple * .65;
    runner(c, hero, false, true, 0, false, character,
        frontHand: heroHand,
        headTilt: reach * .11,
        expression: reach > .75
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm);
    if (hasScenePartner) {
      runner(c, other, true, false, 0, false, companion ?? character,
          frontHand: otherHand,
          headTilt: .07,
          expression: reach > .75
              ? CampusSpriteExpression.squeeze
              : CampusSpriteExpression.calm);
    }
    final partnerBob =
        ambient == null ? 0.0 : math.sin((phase + .28) * math.pi * 2) * .65;
    _drawSampleBottle(
        c, hero + heroHand + Offset(2, -9 + bob), const Color(0xffdd985f));
    if (hasScenePartner) {
      final otherBottle =
          other + Offset(-otherHand.dx - 5, otherHand.dy - 9 + partnerBob);
      _drawSampleBottle(c, otherBottle, const Color(0xff779dc0));
    }

    if (ambient != null && reach > .47) {
      // Wind tugs at the loose sticky label, not the player's placement.
      final gust = math.sin(((reach - .47) / .53) * math.pi) * 6;
      final flyerX = 148 + gust * 1.25;
      final flyerY = 118 - gust * .7;
      line(c, flyerX - 5, flyerY, flyerX - 1, flyerY - .3,
          const Color(0xbbe9ede1), .65);
      box(c, flyerX, flyerY - .8, 5.3, 2.4, .6, const Color(0xfff4d5a0));
    }
    // Narrow foreground clusters are painted last, but below feet and well
    // outside the cast and sample props, so no stems cover the action.
    _drawLakePlants(c, phase);
    return true;
  }

  void _drawDayuBayWaterfront(Canvas c, double p) {
    final dusk = sceneLighting == CampusSceneLighting.evening ||
        sceneLighting == CampusSceneLighting.midnight;
    box(c, 0, 34, 300, 128, 0,
        dusk ? const Color(0xff777392) : const Color(0xffdceadf));
    if (dusk) {
      box(c, 0, 67, 300, 11, 0, const Color(0xffb38b96));
      oval(c, 62, 65, 11, 11, const Color(0xffedbd96));
    }
    box(c, 0, 77, 300, 46, 0,
        dusk ? const Color(0xff596d87) : const Color(0xff93b9b6));

    // Low buildings across an open reach and a shallow pedestrian bridge:
    // this is the off-campus waterfront, not the university pavilion.
    for (final (i, x) in [24.0, 58.0, 189.0, 208.0, 225.0, 247.0].indexed) {
      final height = [8.0, 5.0, 10.0, 15.0, 12.0, 18.0][i];
      box(c, x, 74 - height, 11.0 + (i % 3) * 3.0, height + 2, 1,
          dusk ? const Color(0xff626475)
              : i.isEven ? const Color(0xffb8c5b3) : const Color(0xffb0c0b0));
      if (i >= 2) {
        for (var row = 0; row < 2; row++) {
          box(c, x + 2, 77 - height + row * 3, 5, .8, .3,
              dusk ? const Color(0xffd6b996) : const Color(0xffccd5c3));
        }
      }
    }
    final shore = Path()
      ..moveTo(0, 75)
      ..quadraticBezierTo(53, 65, 89, 74)
      ..quadraticBezierTo(111, 77, 141, 76)
      ..quadraticBezierTo(224, 72, 300, 77)
      ..lineTo(300, 82)
      ..lineTo(0, 82)
      ..close();
    fill(c, shore, dusk ? const Color(0xff515e69) : const Color(0xff91a992));
    const bridge = Color(0xff84938d);
    for (final x in [106.0, 126.0, 147.0, 169.0]) {
      line(c, x, 80, x, 86, bridge, 1.3);
    }
    outline(
        c,
        Path()
          ..moveTo(87, 83)
          ..quadraticBezierTo(133, 66, 184, 83),
        bridge,
        2.7);

    for (var i = 0; i < 12; i++) {
      final x =
          10 + ((i * 71) % 285).toDouble() + math.sin(p * math.pi * 2 + i) * 3;
      final y = 85 + (i * 19 % 25).toDouble();
      line(c, x, y, x + 8 + (i % 4) * 4, y, const Color(0x88d6ece0), .75);
    }
    final deck = Path()
      ..moveTo(0, 134)
      ..lineTo(300, 108)
      ..lineTo(300, 162)
      ..lineTo(0, 162)
      ..close();
    fill(c, deck, dusk ? const Color(0xff9b7f76) : const Color(0xffcbb596));
    for (var i = 0; i < 4; i++) {
      line(c, 0, 134.0 + i * 8.0, 300, 108.0 + i * 15.0,
          const Color(0x668b795f), .9);
    }
    for (final x in [11.0, 40.0, 240.0, 272.0, 298.0]) {
      final y = 132 - x * .08;
      line(c, x, y - 13, x, y + 1, const Color(0xff8b7b67), 2.6);
      dot(c, x, y - 13, 1.9, const Color(0xffae9980));
    }
    const rail = Color(0xff9d8872);
    line(c, 0, 122, 52, 118, rail, 1.45);
    line(c, 230, 105, 300, 99, rail, 1.45);
  }

  void _drawSampleBottle(Canvas c, Offset o, Color label) {
    box(c, o.dx, o.dy + 1.6, 4.8, 8.4, 1.3, const Color(0xffeef3e4));
    box(c, o.dx + .55, o.dy + 5, 3.7, 4, .6, const Color(0xffacc8c0));
    box(c, o.dx + .25, o.dy + 4.4, 4.3, 2.0, .4, label);
    box(c, o.dx + .75, o.dy, 3.3, 2.25, .55, const Color(0xff647573));
  }

  void _drawLakePlants(Canvas c, double p) {
    for (var i = 0; i < 14; i++) {
      final x = i < 7 ? 5 + i * 6.1 : 252 + (i - 7) * 6.8;
      final height = 6.0 + (i * 7 % 16);
      final sway = math.sin(p * math.pi * 2 + i * .57) * 1.8;
      final y = 162 - height;
      final stem = i.isEven ? const Color(0xff78967a) : const Color(0xff91a887);
      outline(
          c,
          Path()
            ..moveTo(x, 162)
            ..quadraticBezierTo(x + (i % 3) * 2, y + 5, x + sway, y),
          stem,
          1.6);
      if (i % 3 == 0) {
        final petal =
            i.isEven ? const Color(0xffe8cc87) : const Color(0xffdcab9f);
        oval(c, x + sway, y - .1, 4.1, 2.8, petal);
        dot(c, x + sway, y - .1, .65, const Color(0xfff5e9bd));
      }
    }
  }
}
