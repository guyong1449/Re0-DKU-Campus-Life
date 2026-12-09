part of 'campus_event_scene.dart';

enum CampusAmbientCatCoat { black, white, orange, tabby }

/// One stable roll per event occurrence, not one roll per frame.
CampusAmbientCatCoat? campusAmbientCatCoat(
    String id, CampusSetting setting, int occurrence) {
  final key = id.toLowerCase();
  if (key == 'baysunset') return CampusAmbientCatCoat.black;
  if (key.contains('cat') ||
      key.contains('rainy_door') ||
      key.contains('curtain') ||
      key.contains('825') ||
      key.contains('roommate_game') ||
      key.contains('fieldwork_interview')) {
    return null;
  }
  const habitats = {
    CampusSetting.dorm,
    CampusSetting.library,
    CampusSetting.readingWindows,
    CampusSetting.readingSteps,
    CampusSetting.quietCarrels,
    CampusSetting.teamStudy,
    CampusSetting.courtyard,
    CampusSetting.lake,
    CampusSetting.garden,
    CampusSetting.treeAvenue,
    CampusSetting.bayBalcony,
    CampusSetting.roofGarden,
    CampusSetting.catLane,
    CampusSetting.campusGate,
    CampusSetting.deliveryLocker,
    CampusSetting.convenienceStore,
    CampusSetting.market,
    CampusSetting.bayBikePath,
    CampusSetting.coveredWalk
  };
  if (!habitats.contains(setting)) return null;
  final roll = math.Random(_castHash('$id:$occurrence:ambient-cat'));
  if (roll.nextDouble() >= .30) return null;
  return CampusAmbientCatCoat
      .values[roll.nextInt(CampusAmbientCatCoat.values.length)];
}

extension _AmbientCatPainter on _EventPainter {
  void _drawAmbientCat(Canvas c, {double headTilt = 0}) {
    final kind = catCoat;
    if (kind == null) return;
    final (fur, stripe) = switch (kind) {
      CampusAmbientCatCoat.black => (
          const Color(0xff4d5158),
          const Color(0xff777d83)
        ),
      CampusAmbientCatCoat.white => (
          const Color(0xfff4efe1),
          const Color(0xffbbb3aa)
        ),
      CampusAmbientCatCoat.orange => (
          const Color(0xffd99557),
          const Color(0xffa86743)
        ),
      CampusAmbientCatCoat.tabby => (
          const Color(0xffa99983),
          const Color(0xff685d54)
        ),
    };
    final p = sceneAmbientPhase;
    final beat = p == null ? 0.0 : math.sin(p * math.pi * 2);
    final left = _castHash(id).isEven;
    c.save();
    c.translate(left ? 34.0 : 266.0, 151);
    c.scale(left ? 1 : -1, 1);
    oval(c, 0, 3, 29, 4, const Color(0x364a443b));
    final shape = Path()
      ..moveTo(6, -1)
      ..quadraticBezierTo(18, 1, 19, -8 - 3 * beat);
    outline(c, shape, stripe, 2.2);
    oval(c, 0, -4.8, 20, 10, fur);
    c.save();
    c.translate(-8, -7);
    c.rotate(headTilt);
    c.translate(8, 7);
    oval(c, -9, -8, 12, 10, fur);
    for (final x in [-13.0, -6.0]) {
      fill(
          c,
          Path()
            ..moveTo(x - 2, -10)
            ..lineTo(x, -17)
            ..lineTo(x + 3, -11)
            ..close(),
          fur);
    }
    final eye = kind == CampusAmbientCatCoat.black
        ? const Color(0xffe6cc91)
        : const Color(0xff515453);
    if (beat < -.92) {
      line(c, -12, -8, -9, -8, eye, .7);
      line(c, -7, -8, -4, -8, eye, .7);
    } else {
      dot(c, -11, -8, .67, eye);
      dot(c, -6, -8, .67, eye);
    }
    c.restore();
    if (kind == CampusAmbientCatCoat.tabby ||
        kind == CampusAmbientCatCoat.orange) {
      for (var i = 0; i < 3; i++) {
        line(c, i * 2.8, -9, 1 + i * 2.8, -6.6, stripe, 1);
      }
    }
    c.restore();
  }
}
