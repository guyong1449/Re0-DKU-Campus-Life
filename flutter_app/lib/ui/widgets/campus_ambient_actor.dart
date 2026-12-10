part of 'campus_event_scene.dart';

typedef _ActorReaction = ({double jump, double shift, double gesture});

_ActorReaction _actorReactionFor(CampusFaceBeat beat, double phase) {
  final strength = phase == 1 ? 0.0 : math.sin(phase * math.pi);
  return switch (beat) {
    CampusFaceBeat.success => (
        jump: math.sin(phase * math.pi * 4).abs() * strength * 6,
        shift: 0,
        gesture: 6 * strength,
      ),
    CampusFaceBeat.nearMiss => (
        jump: 0,
        shift: math.sin(phase * math.pi * 6) * strength * 4,
        gesture: 3 * strength,
      ),
    CampusFaceBeat.miss => (jump: 0, shift: 0, gesture: -2 * strength),
    CampusFaceBeat.arrival => (jump: 0, shift: 0, gesture: 0),
  };
}

mixin _AmbientActorDrawing on _CampusBrushes, _CampusPersonSprite {
  void drawAmbientActor(
    Canvas canvas,
    Offset feet,
    CampusAppearance appearance, {
    required bool facesRight,
    required double stride,
    required CampusSpriteExpression face,
    required double scale,
    double jump = 0,
    bool isBlinking = false,
    double gesture = 0,
    double headTilt = 0,
    double headShift = 0,
    CampusHandPose? frontHand,
    CampusHandPose? rearHand,
  }) {
    oval(canvas, feet.dx, feet.dy + scale, 37 * scale, 7 * scale,
        const Color(0x32776248));
    runner(canvas, feet - Offset(0, jump), false, facesRight, stride, false,
        appearance.character,
        paintGroundShadow: false,
        scale: scale,
        expression: face,
        isBlinking: isBlinking,
        gesture: gesture,
        headTilt: headTilt,
        headShift: headShift,
        frontHand: frontHand,
        rearHand: rearHand);
  }

  void drawActorSparks(Canvas canvas, double x, double floor, double progress) {
    final teal = const Color(0xff187f76).withValues(alpha: .69);
    final warm = const Color(0xffdc833b).withValues(alpha: .73);
    _drawSceneGlint(canvas, x + 19, floor - 40 - progress * 6, 3, warm);
    _drawSceneGlint(canvas, x - 19, floor - 30 - progress * 5, 2.2, teal);
  }
}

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
