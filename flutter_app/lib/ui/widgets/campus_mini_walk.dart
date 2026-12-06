part of 'campus_event_scene.dart';

/// Small, finite dashboard walk. Appearance changes only with the save.
class CampusMiniWalk extends StatelessWidget {
  const CampusMiniWalk(
      {super.key, required this.appearance, required this.cue});

  final CampusAppearance appearance;
  final int cue;

  @override
  Widget build(BuildContext context) => SizedBox(
        key: const ValueKey('campus-dashboard-stage-surface'),
        width: 66,
        height: 70,
        child: TweenAnimationBuilder<double>(
          key: ValueKey(cue),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 1500),
          tween: Tween(begin: 0, end: 1),
          builder: (context, t, _) => CustomPaint(
            painter: _CampusMiniWalkPainter(appearance, cue, t),
          ),
        ),
      );
}

class _CampusMiniWalkPainter extends CustomPainter
    with _CampusBrushes, _CampusPersonSprite {
  _CampusMiniWalkPainter(this.appearance, this.cue, this.t);

  final CampusAppearance appearance;
  final int cue;
  final double t;

  @override
  CampusPortraitLook get playerLook => appearance.look;

  @override
  bool get showSpriteBags => false;

  @override
  void paint(Canvas canvas, Size size) {
    final step = Curves.easeOutCubic.transform((t / .65).clamp(0.0, 1.0));
    final x = 23 + (step * 18);
    final face = switch ((cue + (t * 2).floor()) % 3) {
      0 => _SpriteExpression.smile,
      1 => _SpriteExpression.grin,
      _ => _SpriteExpression.surprise,
    };
    runner(
      canvas,
      Offset(x, size.height - 5),
      false,
      true,
      t < .65 ? math.sin(t * math.pi * 11) * .45 : 0,
      false,
      appearance.character,
      scale: .93,
      expression: face,
    );
    if (t > .25) {
      final star = Offset(x + 16, 20 - 3 * step);
      final ink = const Color(0xffa77936).withValues(alpha: .75);
      line(canvas, star.dx - 3, star.dy, star.dx + 3, star.dy, ink, 1.2);
      line(canvas, star.dx, star.dy - 3, star.dx, star.dy + 3, ink, 1.2);
      dot(canvas, star.dx + 5, star.dy - 5, 1.4, ink);
    }
  }

  @override
  bool shouldRepaint(_CampusMiniWalkPainter oldDelegate) =>
      oldDelegate.appearance != appearance ||
      oldDelegate.t != t ||
      oldDelegate.cue != cue;
}
