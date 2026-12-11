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

void _paintCampusAmbientCat(
  CampusCanvasBrushes brushes,
  Canvas c,
  CampusAmbientCatCoat kind, {
  double tailBeat = 0,
  double headTilt = 0,
  bool isBlinking = false,
  bool paintShadow = true,
}) {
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
  if (paintShadow) {
    brushes.oval(c, 0, 3, 29, 4, const Color(0x364a443b));
  }
  final shape = Path()
    ..moveTo(6, -1)
    ..quadraticBezierTo(18, 1, 19, -8 - 3 * tailBeat);
  brushes.outline(c, shape, stripe, 2.2);
  brushes.oval(c, 0, -4.8, 20, 10, fur);
  c.save();
  c.translate(-8, -7);
  c.rotate(headTilt);
  c.translate(8, 7);
  brushes.oval(c, -9, -8, 12, 10, fur);
  for (final x in [-13.0, -6.0]) {
    brushes.fill(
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
  if (isBlinking) {
    brushes.line(c, -12, -8, -9, -8, eye, .7);
    brushes.line(c, -7, -8, -4, -8, eye, .7);
  } else {
    brushes.dot(c, -11, -8, .67, eye);
    brushes.dot(c, -6, -8, .67, eye);
  }
  c.restore();
  if (kind == CampusAmbientCatCoat.tabby ||
      kind == CampusAmbientCatCoat.orange) {
    for (var i = 0; i < 3; i++) {
      brushes.line(c, i * 2.8, -9, 1 + i * 2.8, -6.6, stripe, 1);
    }
  }
}

/// Standalone campus cat sprite reusing the exact ambient cat painter.
class CampusAmbientCatSprite extends StatelessWidget {
  const CampusAmbientCatSprite({
    super.key,
    required this.coat,
    this.size = 38,
    this.facingLeft = true,
    this.tailBeat = 0,
    this.headTilt = 0,
    this.isBlinking = false,
    this.paintGroundShadow = true,
  });

  final CampusAmbientCatCoat coat;
  final double size;
  final bool facingLeft;
  final double tailBeat;
  final double headTilt;
  final bool isBlinking;
  final bool paintGroundShadow;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size * 0.68,
        child: CustomPaint(
          painter: _CampusAmbientCatSpritePainter(
            coat: coat,
            facingLeft: facingLeft,
            tailBeat: tailBeat,
            headTilt: headTilt,
            isBlinking: isBlinking,
            paintGroundShadow: paintGroundShadow,
          ),
        ),
      );
}

class _CampusAmbientCatSpritePainter extends CustomPainter
    with CampusCanvasBrushes {
  _CampusAmbientCatSpritePainter({
    required this.coat,
    required this.facingLeft,
    required this.tailBeat,
    required this.headTilt,
    required this.isBlinking,
    required this.paintGroundShadow,
  });

  final CampusAmbientCatCoat coat;
  final bool facingLeft;
  final double tailBeat;
  final double headTilt;
  final bool isBlinking;
  final bool paintGroundShadow;

  @override
  void paint(Canvas c, Size size) {
    final scale = size.width / 40.0;
    c.save();
    c.translate(size.width / 2, size.height * 0.78);
    c.scale(facingLeft ? scale : -scale, scale);
    _paintCampusAmbientCat(
      this,
      c,
      coat,
      tailBeat: tailBeat,
      headTilt: headTilt,
      isBlinking: isBlinking,
      paintShadow: paintGroundShadow,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_CampusAmbientCatSpritePainter old) =>
      old.coat != coat ||
      old.facingLeft != facingLeft ||
      old.tailBeat != tailBeat ||
      old.headTilt != headTilt ||
      old.isBlinking != isBlinking ||
      old.paintGroundShadow != paintGroundShadow;
}

extension _AmbientCatPainter on _EventPainter {
  void _drawAmbientCat(Canvas c, {double headTilt = 0}) {
    final kind = catCoat;
    if (kind == null) return;
    final p = sceneAmbientPhase;
    final beat = p == null ? 0.0 : math.sin(p * math.pi * 2);
    final left = _castHash(id).isEven;
    c.save();
    c.translate(left ? 34.0 : 266.0, 151);
    c.scale(left ? 1 : -1, 1);
    _paintCampusAmbientCat(
      this,
      c,
      kind,
      tailBeat: beat,
      headTilt: headTilt,
      isBlinking: beat < -.92,
    );
    c.restore();
  }
}
