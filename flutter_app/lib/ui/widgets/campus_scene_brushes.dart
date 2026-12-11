part of 'campus_event_scene.dart';

mixin _CampusBrushes on CampusCanvasBrushes {
  CampusNpcStyle? get npcStyle => null;
  CampusPortraitLook? get playerLook => null;
  CampusSpriteCustomization? get playerSprite => null;
  int get _crowdSeed => 306;
  bool get showSpriteBags => true;
  bool spriteBlink(bool companion) => false;
  CampusSpriteExpression spriteExpression(bool companion) =>
      CampusSpriteExpression.calm;
  final _ink = const Color(0xff354840);
  @override
  void auditOpaquePaint(Canvas c, Rect local) {
    final painter = this;
    if (painter is! _EventPainter ||
        !painter._drawingSceneProps ||
        local.width < 100 ||
        local.height < 90) {
      return;
    }
    final clipped = local.intersect(c.getLocalClipBounds());
    if (clipped.isEmpty) return;
    final bounds = painter._sceneBounds(c, clipped);
    final overlap = bounds.intersect(const Rect.fromLTWH(0, 34, 300, 128));
    if (overlap.width >= 290 && overlap.height >= 100) {
      throw StateError(
          'Opaque scene props cover the shared backdrop: ${painter.id}');
    }
  }

  void _occupyProp(Canvas c, Rect bounds) {
    final painter = this;
    if (painter is! _EventPainter) return;
    final area = painter._sceneBounds(c, bounds)
        .intersect(const Rect.fromLTRB(0, 40, 300, 136));
    if (!area.isEmpty) painter._sceneOccupied.add(area);
  }

  void _propBox(
      Canvas c, double x, double y, double w, double h, double r, Color color) {
    _occupyProp(c, Rect.fromLTWH(x, y, w, h));
    box(c, x, y, w, h, r, color);
  }

  void _propFill(Canvas c, Path path, Color color) {
    _occupyProp(c, path.getBounds());
    fill(c, path, color);
  }

  void _propOval(
      Canvas c, double x, double y, double w, double h, Color color) {
    _occupyProp(c, Rect.fromCenter(center: Offset(x, y), width: w, height: h));
    oval(c, x, y, w, h, color);
  }
}
