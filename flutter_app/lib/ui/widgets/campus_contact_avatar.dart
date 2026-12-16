part of 'campus_event_scene.dart';

/// Renders a contact's custom cropped portrait (avatar or bust) when available
/// and present on disk; otherwise falls back to [CampusContactAvatar].
class CampusContactPortraitView extends StatelessWidget {
  const CampusContactPortraitView(
    this.bond, {
    super.key,
    this.size = 66,
    this.character,
    this.npc,
    this.preferBust = false,
    this.borderRadius = 10,
    this.facingLeft = false,
    this.expressionTag = 'quiet',
    this.expression,
    this.showBag = true,
    this.paintGroundShadow = true,
  });

  final CampusBond bond;
  final double size;
  final CampusCharacter? character;
  final CampusNpcStyle? npc;
  final bool preferBust;
  final double borderRadius;
  final bool facingLeft;
  final String expressionTag;
  final CampusSpriteExpression? expression;
  final bool showBag;
  final bool paintGroundShadow;

  @override
  Widget build(BuildContext context) {
    final custom = npc?.customPortrait;
    if (custom != null && custom.isValid) {
      final path = preferBust ? custom.bustPath : custom.avatarPath;
      final file = File(path);
      if (file.existsSync()) {
        return SizedBox(
          width: size,
          height: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image(
              image: CampusPortraitImage(file),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => CampusContactAvatar(
                bond,
                size: size,
                character: character,
                npc: npc,
                facingLeft: facingLeft,
                expressionTag: expressionTag,
                expression: expression,
                showBag: showBag,
                paintGroundShadow: paintGroundShadow,
              ),
            ),
          ),
        );
      }
    }
    return CampusContactAvatar(
      bond,
      size: size,
      character: character,
      npc: npc,
      facingLeft: facingLeft,
      expressionTag: expressionTag,
      expression: expression,
      showBag: showBag,
      paintGroundShadow: paintGroundShadow,
    );
  }
}

class CampusContactAvatar extends StatelessWidget {
  const CampusContactAvatar(this.bond,
      {super.key,
      this.size = 66,
      this.character,
      this.npc,
      this.facingLeft = false,
      this.expressionTag = 'quiet',
      this.expression,
      this.stride = 0,
      this.jump = 0,
      this.headTilt = 0,
      this.isBlinking = false,
      this.frontHand,
      this.handMotion = 0,
      this.showBag = true,
      this.paintGroundShadow = true});
  final CampusNpcStyle? npc;
  final bool facingLeft;
  final String expressionTag;
  final CampusBond bond;
  final double size;
  final CampusCharacter? character;
  final CampusSpriteExpression? expression;
  final double stride;
  final double jump;
  final double headTilt;
  final bool isBlinking;
  final CampusHandPose? frontHand;
  final double handMotion;
  final bool showBag;
  final bool paintGroundShadow;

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
              expression: expression ?? _conversationFace(expressionTag),
              stride: stride,
              jump: jump,
              headTilt: headTilt,
              isBlinking: isBlinking,
              frontHand: frontHand,
              handMotion: handMotion,
              showBag: showBag,
              paintGroundShadow: paintGroundShadow,
              character: character ?? CampusCharacter.blond)));
}

class _ContactSpritePainter extends CustomPainter
    with CampusCanvasBrushes, _CampusBrushes, _CampusPersonSprite {
  _ContactSpritePainter(
      {required this.bond,
      required this.style,
      required this.facingLeft,
      required this.character,
      CampusSpriteExpression? expression,
      this.stride = 0,
      this.jump = 0,
      this.headTilt = 0,
      this.isBlinking = false,
      this.frontHand,
      this.handMotion = 0,
      this.showBag = true,
      this.paintGroundShadow = true})
      : expression = expression ?? CampusSpriteExpression.smile;

  final CampusBond bond;
  final CampusNpcStyle? style;
  final bool facingLeft;
  final CampusCharacter character;
  final double stride;
  final double jump;
  final double headTilt;
  final bool isBlinking;
  final CampusHandPose? frontHand;
  final double handMotion;
  final bool showBag;
  final bool paintGroundShadow;
  final CampusSpriteExpression expression;

  // Static preview: fixed overrides for the scene painter's state getters.
  @override
  CampusNpcStyle? get npcStyle => style;
  @override
  CampusPortraitLook? get playerLook => null;
  @override
  bool get showSpriteBags => showBag;
  @override
  bool spriteBlink(bool companion) => isBlinking;
  @override
  CampusSpriteExpression spriteExpression(bool companion) => expression;

  // Conservative local rig bounds: feet anchor at the origin, y grows upward.
  static const _localHalfWidth = 20.0;
  static const _localTop = -56.0;
  static const _localBottom = 6.0;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    const localHeight = _localBottom - _localTop;
    final fit =
        math.min(size.width / (_localHalfWidth * 2), size.height / localHeight);
    c.save();
    try {
      c.translate(size.width / 2, size.height / 2);
      c.scale(fit);
      // Center the sprite bounding box in the card instead of anchoring feet.
      c.translate(0, -(_localTop + _localBottom) / 2);
      runner(c, Offset(0, -jump), true, !facingLeft, stride, false, character,
          bond: bond,
          expression: expression,
          authoredExpression: true,
          isBlinking: isBlinking,
          headTilt: headTilt,
          frontHand: frontHand,
          handMotion: handMotion,
          paintGroundShadow: paintGroundShadow);
    } finally {
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_ContactSpritePainter old) =>
      old.bond != bond ||
      old.style != style ||
      old.facingLeft != facingLeft ||
      old.character != character ||
      old.expression != expression ||
      old.stride != stride ||
      old.jump != jump ||
      old.headTilt != headTilt ||
      old.isBlinking != isBlinking ||
      old.frontHand != frontHand ||
      old.handMotion != handMotion ||
      old.showBag != showBag ||
      old.paintGroundShadow != paintGroundShadow;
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
    this.walkPhase = 0.0,
    this.stride = 0,
    this.jump = 0,
    this.headTilt = 0,
    this.isBlinking = false,
    this.frontHand,
    this.handMotion = 0,
    this.showBag = true,
    this.paintGroundShadow = true,
    this.showBackdropFx = false,
    this.backdropColors,
  });

  final CampusAppearance appearance;
  final CampusSpriteCustomization? spriteOverride;
  final double size;
  final bool facingLeft;
  final CampusSpriteExpression expression;
  final double walkPhase;
  final double stride;
  final double jump;
  final double headTilt;
  final bool isBlinking;
  final CampusHandPose? frontHand;
  final double handMotion;
  final bool showBag;
  final bool paintGroundShadow;
  final bool showBackdropFx;
  final List<Color>? backdropColors;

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
            walkPhase: walkPhase,
            stride: stride,
            jump: jump,
            headTilt: headTilt,
            isBlinking: isBlinking,
            frontHand: frontHand,
            handMotion: handMotion,
            showBag: showBag,
            paintGroundShadow: paintGroundShadow,
            showBackdropFx: showBackdropFx,
            backdropColors: backdropColors,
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
    this.walkPhase = 0.0,
    this.stride = 0,
    this.jump = 0,
    this.headTilt = 0,
    this.isBlinking = false,
    this.frontHand,
    this.handMotion = 0,
    this.showBag = true,
    this.paintGroundShadow = true,
    this.showBackdropFx = false,
    this.backdropColors,
  });

  final CampusAppearance appearance;
  final CampusSpriteCustomization? sprite;
  final bool facingLeft;
  final CampusSpriteExpression expression;
  final double walkPhase;
  final double stride;
  final double jump;
  final double headTilt;
  final bool isBlinking;
  final CampusHandPose? frontHand;
  final double handMotion;
  final bool showBag;
  final bool paintGroundShadow;
  final bool showBackdropFx;
  final List<Color>? backdropColors;

  @override
  CampusPortraitLook get playerLook => appearance.look;
  @override
  CampusSpriteCustomization? get playerSprite => sprite;
  @override
  bool get showSpriteBags => showBag;
  @override
  bool spriteBlink(bool companion) =>
      isBlinking || expression == CampusSpriteExpression.blink;
  @override
  CampusSpriteExpression spriteExpression(bool companion) => expression;

  static const _localHalfWidth = 20.0;
  static const _localTop = -56.0;
  static const _localBottom = 6.0;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    const localHeight = _localBottom - _localTop;
    final fit =
        math.min(size.width / (_localHalfWidth * 2), size.height / localHeight);
    c.save();
    try {
      c.translate(size.width / 2, size.height / 2);
      c.scale(fit);
      c.translate(0, -(_localTop + _localBottom) / 2);
      if (showBackdropFx) {
        _drawChibiBackdropFx(
          c,
          const Offset(0, -28),
          backdropColors ?? campusAppearanceFxTriad(appearance),
          radius: 17.5,
          phase: walkPhase * math.pi * 2,
          boost: 0.25,
        );
      }
      runner(
        c,
        Offset(0, -jump),
        false,
        !facingLeft,
        stride != 0 ? stride : walkPhase,
        false,
        appearance.character,
        expression: expression,
        authoredExpression: true,
        isBlinking: isBlinking || expression == CampusSpriteExpression.blink,
        headTilt: headTilt,
        frontHand: frontHand,
        handMotion: handMotion,
        paintGroundShadow: paintGroundShadow,
      );
    } finally {
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_PlayerSpritePreviewPainter old) =>
      old.appearance != appearance ||
      old.sprite != sprite ||
      old.facingLeft != facingLeft ||
      old.expression != expression ||
      old.walkPhase != walkPhase ||
      old.stride != stride ||
      old.jump != jump ||
      old.headTilt != headTilt ||
      old.isBlinking != isBlinking ||
      old.frontHand != frontHand ||
      old.handMotion != handMotion ||
      old.showBag != showBag ||
      old.paintGroundShadow != paintGroundShadow ||
      old.showBackdropFx != showBackdropFx ||
      old.backdropColors != backdropColors;
}

