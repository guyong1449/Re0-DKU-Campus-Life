part of 'campus_event_scene.dart';

class CampusContactAvatar extends StatelessWidget {
  const CampusContactAvatar(this.bond,
      {super.key,
      this.size = 66,
      this.character,
      this.npc,
      this.facingLeft = false,
      this.expressionTag = 'quiet'});
  final CampusNpcStyle? npc;
  final bool facingLeft;
  final String expressionTag;
  final CampusBond bond;
  final double size;
  final CampusCharacter? character;

  /// Static full-body sprite preview for a relationship-card contact.
  ///
  /// The scene rig, wardrobe, palette and hairstyle are reused through
  /// [_ContactSpritePainter]; no event playback state (progress, entrance
  /// animation, blink, mood beat, crowd seed) leaks into the panel.
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
          painter: _ContactSpritePainter(
              bond: bond,
              style: npc,
              facingLeft: facingLeft,
              expression: _conversationFace(expressionTag),
              character: character ?? CampusCharacter.blond)));
}

class _ContactSpritePainter extends CustomPainter
    with CampusCanvasBrushes, _CampusBrushes, _CampusPersonSprite {
  _ContactSpritePainter(
      {required this.bond,
      required this.style,
      required this.facingLeft,
      required this.character,
      CampusSpriteExpression? expression})
      : expression = expression ?? CampusSpriteExpression.smile;

  final CampusBond bond;
  final CampusNpcStyle? style;
  final bool facingLeft;
  final CampusCharacter character;
  final CampusSpriteExpression expression;

  // Static preview: fixed overrides for the scene painter's state getters.
  @override
  CampusNpcStyle? get npcStyle => style;
  @override
  CampusPortraitLook? get playerLook => null;
  @override
  bool get showSpriteBags => true;
  @override
  bool spriteBlink(bool companion) => false;
  @override
  CampusSpriteExpression spriteExpression(bool companion) => expression;

  // Conservative local rig bounds: feet anchor at the origin, y grows upward.
  static const _localHalfWidth = 20.0;
  static const _localTop = -56.0;
  static const _localBottom = 6.0;

  @override
  void paint(Canvas c, Size size) {
    const localHeight = _localBottom - _localTop;
    final fit =
        math.min(size.width / (_localHalfWidth * 2), size.height / localHeight);
    c.translate(size.width / 2, size.height / 2);
    c.scale(fit);
    // Center the sprite bounding box in the card instead of anchoring feet.
    c.translate(0, -(_localTop + _localBottom) / 2);
    runner(c, Offset.zero, true, !facingLeft, 0, false, character,
        bond: bond, expression: expression);
  }

  @override
  bool shouldRepaint(_ContactSpritePainter old) =>
      old.bond != bond ||
      old.style != style ||
      old.facingLeft != facingLeft ||
      old.character != character ||
      old.expression != expression;
}

/// Static full-body sprite preview for the player using the exact scene rig,
/// supporting built-in looks, portrait-derived sprites, and manual overrides.
class CampusPlayerSpritePreview extends StatelessWidget {
  const CampusPlayerSpritePreview({
    super.key,
    required this.appearance,
    this.spriteOverride,
    this.size = 76,
    this.facingLeft = false,
    this.expression = CampusSpriteExpression.smile,
  });

  final CampusAppearance appearance;
  final CampusSpriteCustomization? spriteOverride;
  final double size;
  final bool facingLeft;
  final CampusSpriteExpression expression;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _PlayerSpritePreviewPainter(
            appearance: appearance,
            sprite: spriteOverride ?? appearance.effectiveSprite,
            facingLeft: facingLeft,
            expression: expression,
          ),
        ),
      );
}

class _PlayerSpritePreviewPainter extends CustomPainter
    with CampusCanvasBrushes, _CampusBrushes, _CampusPersonSprite {
  _PlayerSpritePreviewPainter({
    required this.appearance,
    required this.sprite,
    required this.facingLeft,
    required this.expression,
  });

  final CampusAppearance appearance;
  final CampusSpriteCustomization? sprite;
  final bool facingLeft;
  final CampusSpriteExpression expression;

  @override
  CampusPortraitLook get playerLook => appearance.look;
  @override
  CampusSpriteCustomization? get playerSprite => sprite;
  @override
  bool get showSpriteBags => true;
  @override
  bool spriteBlink(bool companion) => false;
  @override
  CampusSpriteExpression spriteExpression(bool companion) => expression;

  static const _localHalfWidth = 20.0;
  static const _localTop = -56.0;
  static const _localBottom = 6.0;

  @override
  void paint(Canvas c, Size size) {
    const localHeight = _localBottom - _localTop;
    final fit =
        math.min(size.width / (_localHalfWidth * 2), size.height / localHeight);
    c.translate(size.width / 2, size.height / 2);
    c.scale(fit);
    c.translate(0, -(_localTop + _localBottom) / 2);
    runner(
      c,
      Offset.zero,
      false,
      !facingLeft,
      0,
      false,
      appearance.character,
      expression: expression,
    );
  }

  @override
  bool shouldRepaint(_PlayerSpritePreviewPainter old) =>
      old.appearance != appearance ||
      old.sprite != sprite ||
      old.facingLeft != facingLeft ||
      old.expression != expression;
}

