part of 'campus_event_scene.dart';

/// Artist-authored beats are spaced in wall-clock time, even on fast replays.
const campusActorBeatGapSeconds = .35;

@visibleForTesting
double campusActorBeatSeconds(double seconds, int slot, {double speed = 1}) =>
    seconds - slot * campusActorBeatGapSeconds * speed;

/// A wall-clock pulse for each casting slot. The body moves above fixed feet.
@visibleForTesting
({double rise, double tilt, bool expressionBeat}) campusCastIdleBeat(
    double seconds, int slot, {required int castSize}) {
  final delay = slot * campusActorBeatGapSeconds;
  final period = castSize >= 6 ? 2.93 : 3.71;
  // Bound the first cue for large crowds; no shared/global blinking phase.
  final age = seconds - .28 - delay % period;
  if (age < 0) return (rise: 0, tilt: 0, expressionBeat: false);
  final beat = age % period;
  final pulse = beat < 1.04 ? math.sin(math.pi * beat / 1.04) : 0.0;
  return (
    rise: pulse * (slot.isEven ? 1.65 : 1.27),
    tilt: pulse * (slot.isEven ? -.075 : .087),
    expressionBeat: beat >= .18 && beat < .86,
  );
}

/// Resolve one skin swatch for the face, neck and hands. Costume and scene
/// tint are intentionally not inputs.
@visibleForTesting
Color campusSpriteSkin(CampusPortraitLook portrait,
        {CampusNpcStyle? crowd, CampusNpcStyle? style}) =>
    crowd?.skin ?? style?.skin ?? portrait.spritePalette.skin;

typedef _SpriteMotionIdentity = (bool, CampusNpcStyle?, CampusCharacter, int);

class _SpriteTravel {
  final sceneCue = _ActorCueTrack();
  _SpriteTravel(this.slot);

  final int slot;
  Offset? _feet;
  double _time = -1;
  double _distance = 0;
  double? _gait;

  double? sample(Offset feet, double time, double scale, bool planted) {
    if (time == _time && feet == _feet) return planted ? null : _gait;
    final last = _feet;
    final dt = time - _time;
    _feet = feet;
    _time = time;
    final dx = last == null ? 0.0 : (feet.dx - last.dx).abs();
    final dy = last == null ? 0.0 : (feet.dy - last.dy).abs();
    final travelled = math.sqrt(dx * dx + dy * dy);
    // Small vertical breathing offsets are not steps; cuts/wraps are not
    // paths. Ignore transitions into fixed seated poses or onto a bicycle.
    if (planted || dt <= 0 || dt > .32 || travelled > 64) {
      _distance = 0;
      return _gait = null;
    }
    if (travelled / dt < 2) return _gait = null;
    _distance += travelled;
    return _gait = campusActorTravelStride(_distance, scale);
  }
}

typedef _SpriteEyeIdentity = (bool, CampusNpcStyle?, CampusCharacter);
typedef _SpriteEyeTracks = Map<(_SpriteEyeIdentity, int), CampusSpriteEyeMotion>;

Color _sceneActorShirt(CampusPortraitLook look, CampusNpcStyle? style,
    {CampusNpcStyle? crowd}) {
  final actor = crowd ?? style;
  final shirtOverride = actor?.spriteOverride?.shirtColorHex;
  if (shirtOverride != null) return Color(shirtOverride);

  final base = crowd?.shirt ??
      style?.shirt ??
      look.spritePalette.shirt;
  if (crowd == null && (style == null || style.usePortraitWardrobe)) {
    return base;
  }
  final tone = HSLColor.fromColor(base);
  return tone
      .withSaturation(tone.saturation.clamp(0.0, .44))
      .withLightness(tone.lightness.clamp(.24, .82))
      .toColor();
}

final _sceneShirtAlternatives = List<Color>.unmodifiable({
  ...CampusNpcStyle.outfitShirts,
  for (final shirt in CampusClassmateShirt.values) shirt.color,
  for (final look in CampusPortraitLook.values) look.spritePalette.shirt,
});

mixin _CampusPersonSprite on _CampusBrushes {
  _SpriteEyeTracks? get eyeTracks => null;
  double? get eyeTime => null;
  final _eyeDrawCounts = <_SpriteEyeIdentity, int>{};

  void beginSpriteEyeFrame() => _eyeDrawCounts.clear();

  ({double width, double height, double y})? _spriteEyeFrame(
      _SpriteEyeIdentity identity, CampusSpriteExpression face,
      {required bool allowWide}) {
    final tracks = eyeTracks;
    final time = eyeTime;
    if (tracks == null || time == null) return null;
    final slot = _eyeDrawCounts.update(identity, (count) => count + 1,
        ifAbsent: () => 0);
    return tracks
        .putIfAbsent((identity, slot), CampusSpriteEyeMotion.new)
        .sample(time, face, allowWide: allowWide);
  }

  Map<_SpriteMotionIdentity, _SpriteTravel>? get spriteTravel => null;
  double? get spriteMotionSeconds => null;
  double get spriteMotionSpeed => 1;
  double get spriteLoopSeconds => 5.4;
  final _motionDrawCounts = <(bool, CampusNpcStyle?, CampusCharacter), int>{};

  void beginSpriteMotionFrame() => _motionDrawCounts.clear();

  bool _actorBlinkWindow(double seconds) {
    final phase = seconds % 3.7;
    return phase >= 1.20 && phase < 1.32;
  }

  bool get hasScenePartner => true;
  void recordSpriteActor(
      {required bool friend,
      CampusNpcStyle? actorStyle,
      CampusNpcStyle? crowdStyle}) {}
  double mouthArticulation(bool companion, CampusSpriteExpression face) => 0;
  double? get sceneAmbientPhase => null;
  CampusActorPose? get ambientActor => null;
  _ActorReaction? get actorReaction => null;
  double? get eventMicroTime => null;
  int get eventMicroVariant => 0;
  CampusSpriteExpression? get settledPlayerFace => null;
  CampusSpriteExpression? get settledCompanionFace => null;
  // Local coordinates follow the torso through mirroring and scaling.
  Offset _nearTorsoHand(Offset position) => Offset(
        position.dx.clamp(-12.0, 12.0),
        position.dy.clamp(-27.0, -12.0),
      );

  void _roundHand(Canvas c, Offset position, Color skin, double radius) {
    final hand = _nearTorsoHand(position);
    dot(c, hand.dx, hand.dy, radius, skin);
  }

  void _drawCrowdMember(Canvas c, Offset at, int slot,
      {required bool right,
      required double scale,
      double stride = 0,
      double gesture = 0,
      bool seated = false,
      _SeatSupport seatSupport = _SeatSupport.chair,
      bool cheerful = false,
      bool authoredBackground = false,
      CampusHandPose? handPose,
      double handMotion = 0,
      void Function(Canvas, Offset)? heldProp,
      CampusNpcStyle? crowdStyle,
      CampusNpcStyle? previewStyle,
      CampusSpriteExpression? previewExpression}) {
    if (!hasScenePartner && !authoredBackground) return;
    final style = previewStyle ??
        crowdStyle ??
        campusPersonStyle(null, 'crowd:$_crowdSeed:$slot');
    runner(c, at, false, right, stride, false, CampusCharacter.brunet,
        scale: scale,
        gesture: gesture,
        seated: seated,
        seatSupport: seatSupport,
        frontHand: handPose,
        handMotion: handMotion,
        heldProp: heldProp,
        expression: previewExpression ?? (cheerful
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm),
        authoredExpression: previewStyle != null,
        showSceneCue: previewStyle == null,
        actorStyle: previewStyle,
        crowdStyle: previewStyle == null ? style : null);
  }

  void runner(Canvas c, Offset at, bool friend, bool right, double stride,
      bool joyful, CampusCharacter character,
      {CampusBond? bond,
      bool castFriend = false,
      bool seated = false,
      bool routeWalking = false,
      double floorReach = 0,
      _SeatSupport seatSupport = _SeatSupport.chair,
      bool lyingDown = false,
      double scale = 1,
      double gesture = 0,
      CampusSpriteExpression? expression,
      bool authoredExpression = false,
      CampusNpcStyle? crowdStyle,
      CampusNpcStyle? actorStyle,
      CampusHandPose? frontHand,
      CampusHandPose? rearHand,
      double handMotion = 0,
      double rearHandMotion = 0,
      double headTilt = 0,
      double headShift = 0,
      double? headYaw,
      bool isBlinking = false,
      bool paintGroundShadow = true,
      bool showSceneCue = true,
      bool naturalPalette = false,
      bool wideSurprise = false,
      CampusActorBlocking blocking = CampusActorBlocking.fixedMark,
      (Offset, Offset)? pedalFeet,
      bool heldLetter = false,
      bool heldCloth = false,
      void Function(Canvas, Offset)? heldProp,
      void Function(Canvas, Offset)? onGrip,
      void Function(Offset)? onWorldGrip,
      void Function(Offset)? onRearWorldGrip,
      _SpriteBag? bagOverride,
      double? cameraLift,
      bool cameraShutter = false,
      bool carryingPlate = false,
      _HeldFood? food,
      double bite = 0}) {
    if (friend && !hasScenePartner) return;
    final painter = this;
    // Only shared choreography can opt into ambient actor input.
    // Authored coordinates and stride remain untouched, even with adaptive.
    final sharedMotion = painter is! _EventPainter ||
        painter._acceptsSharedActorMotion;
    final fixedMark = !sharedMotion || blocking == CampusActorBlocking.fixedMark;
    final canRoam = !routeWalking && !fixedMark &&
        !seated && !lyingDown && pedalFeet == null && stride.abs() < .15;
    final pedaling = pedalFeet != null;
    final reach = floorReach.clamp(0.0, 1.0);
    assert(reach == 0 || (!seated && !lyingDown && !pedaling && stride == 0));
    recordSpriteActor(
        friend: friend, actorStyle: actorStyle, crowdStyle: crowdStyle);
    final identity = (friend, crowdStyle ?? actorStyle, character);
    final drawSlot = _motionDrawCounts.update(identity, (n) => n + 1,
        ifAbsent: () => 0);
    final motionKey = (identity.$1, identity.$2, identity.$3, drawSlot);
    final history = spriteTravel;
    final extra = crowdStyle != null || actorStyle != null || drawSlot > 0;
    final track = history?.putIfAbsent(
      motionKey,
      () => _SpriteTravel(extra
          ? 2 + history.values.where((entry) => entry.slot >= 2).length
          : friend ? 1 : 0),
    );
    final motionSlot = track?.slot ?? (friend ? 1 : 0);
    final time = spriteMotionSeconds;
    final actorTime = time == null
        ? null
        : campusActorBeatSeconds(time, motionSlot, speed: spriteMotionSpeed);
    final actorPhase = sceneAmbientPhase == null
        ? null
        : (sceneAmbientPhase! -
                motionSlot * campusActorBeatGapSeconds * spriteMotionSpeed /
                    spriteLoopSeconds) %
            1;
    final actor = canRoam &&
            !friend &&
            crowdStyle == null &&
            actorStyle == null &&
            !carryingPlate &&
            food == null
        ? ambientActor
        : null;
    if (!fixedMark && !lyingDown && !seated) {
      at += campusSpriteAmbientOffset(
          phase: actorPhase, companion: false, actorPoint: actor?.point);
    }
    if (actorPhase case final phase? when actor == null) {
      final wave = math.sin(phase * 2 * math.pi);
      gesture += .65 + wave * .52;
    }
    if (actor != null) {
      stride = actor.stride;
      if (actor.phase == CampusActorPhase.walk ||
          actor.phase == CampusActorPhase.turn) {
        right = actor.right;
      }
      if (actor.phase == CampusActorPhase.gesture) {
        gesture += math.sin(actor.progress * math.pi) * 2;
      }
    }
    if (time != null && track != null) {
      final gait = track.sample(at, time / spriteMotionSpeed, scale, seated || lyingDown);
      // A route's zero crossing is part of its gait, not missing input.
      if (!routeWalking && gait != null && stride.abs() < .12) stride = gait;
    }
    final reaction = sharedMotion && !friend &&
            !seated && !lyingDown &&
            crowdStyle == null &&
            actorStyle == null
        ? actorReaction
        : null;
    if (reaction != null) {
      if (canRoam) at += Offset(reaction.shift, 0);
      gesture += reaction.gesture;
    }
    final style = (actorStyle ?? (friend ? npcStyle : null))
        ?.avoidingPlayerLook(playerLook);
    final renderStyle = crowdStyle ?? style;
    final look = renderStyle?.portrait ??
        (friend ? null : playerLook) ??
        CampusAppearance(character: character).look;
    final usePortraitAppearance =
        crowdStyle == null && (style == null || style.usePortraitWardrobe);
    final palette = look.spritePalette;
    final pSprite =
        (!friend && actorStyle == null && crowdStyle == null) ? playerSprite : null;
    final baseWardrobe = crowdStyle != null
        ? _SpriteWardrobe(crowdStyle.crowdHair, _SpriteClothes.casualShirt)
        : usePortraitAppearance
            ? look.wardrobe
            : style!.npcWardrobe;
    final npcSprite = renderStyle?.spriteOverride;
    final customBagHex = pSprite?.bagColorHex ?? npcSprite?.bagColorHex;
    final wardrobe = _SpriteWardrobe(
      _SpriteHair.values.asNameMap()[pSprite?.hairStyle ?? npcSprite?.hairStyle] ??
          baseWardrobe.hair,
      _SpriteClothes.values.asNameMap()[pSprite?.clothes ?? npcSprite?.clothes] ??
          baseWardrobe.clothes,
      _SpriteBag.values.asNameMap()[pSprite?.bag ?? npcSprite?.bag] ??
          baseWardrobe.bag,
      customBagHex != null ? Color(customBagHex) : baseWardrobe.bagColor,
    );
    final bag = seated ||
            lyingDown ||
            actorStyle != null ||
            carryingPlate ||
            food != null ||
            !showSpriteBags
        ? _SpriteBag.none
        : bagOverride ?? wardrobe.bag;
    final settledFace = crowdStyle == null
        ? (friend || actorStyle != null
            ? settledCompanionFace
            : settledPlayerFace)
        : null;
    final authoredFace = (authoredExpression ? expression : settledFace) ??
        expression ??
        (joyful ? CampusSpriteExpression.grin : spriteExpression(friend));
    final castIdle = painter is _EventPainter && !lyingDown
        ? painter._castIdle(motionSlot)
        : null;
    // Shift weight above planted shoes; walking, seated poses and prop contact
    // keep their own blocking. Each standing actor follows its own beat.
    final standingMotion = castIdle != null &&
        !routeWalking && !seated && !pedaling && !fixedMark &&
        stride.abs() < .23 &&
        frontHand == null && rearHand == null && !carryingPlate && food == null;
    final stance = standingMotion
        ? castIdle.rise * (motionSlot.isEven ? .95 : -.95)
        : 0.0;
    if (standingMotion) gesture += castIdle.rise * 1.45;
    final sceneFace = painter is _EventPainter && settledFace == null && !authoredExpression && !wideSurprise && !lyingDown
        ? painter._expressionBeat(authoredFace, motionSlot,
            painter.hasScenePartner ? castIdle?.expressionBeat : null)
        : authoredFace;
    final previewFace = painter is _EventPainter && actorStyle == null &&
            crowdStyle == null
        ? painter.previewInteraction?._expressionFor(friend) ??
            (friend
                ? painter.previewLayers?.partnerFace
                : painter.previewLayers?.playerFace)
        : null;
    final face = previewFace ?? sceneFace;
    final baseHair = (pSprite?.hairColorHex != null
            ? Color(pSprite!.hairColorHex!)
            : null) ??
        renderStyle?.hair ??
        palette.hair;
    // Named actors and their portraits share the same skin swatch. International
    // classmates & faculty use their curated warm paper-ink heritage skin tone;
    // room/material styling never grades skin.
    final skin = (pSprite?.skinColorHex != null
            ? Color(pSprite!.skinColorHex!)
            : null) ??
        campusSpriteSkin(look, crowd: crowdStyle, style: style);
    final baseCollar = (pSprite?.collarColorHex != null
            ? Color(pSprite!.collarColorHex!)
            : null) ??
        renderStyle?.collar ??
        palette.collar;
    final isNpc = style != null || crowdStyle != null;
    final hairTone = HSLColor.fromColor(baseHair);
    final preserveHeritageHair =
        renderStyle?.usesHeritagePalette ?? false;
    final hair = renderStyle?.npcAppearance != null ||
            (renderStyle?.spriteOverride?.hairColorHex != null) ||
            usePortraitAppearance ||
            !(naturalPalette || isNpc)
        ? baseHair
        : preserveHeritageHair
            ? hairTone
                .withSaturation(hairTone.saturation.clamp(0.0, .52))
                .toColor()
            : switch (hairTone.lightness) {
                < .26 => const Color(0xff343a40),
                < .43 => const Color(0xff4d4240),
                < .58 => const Color(0xff6b564e),
                _ => renderStyle?.faculty == true ? const Color(0xff7f7872) : const Color(0xff84654d),
              };
    final preferredShirt = (pSprite?.shirtColorHex != null
            ? Color(pSprite!.shirtColorHex!)
            : null) ??
        _sceneActorShirt(look, style, crowd: crowdStyle);
    final shirt = painter is _EventPainter &&
            pSprite?.shirtColorHex == null &&
            renderStyle?.spriteOverride?.shirtColorHex == null
        ? painter._shirtForActor(motionKey, preferredShirt)
        : preferredShirt;
    final collar = !usePortraitAppearance && isNpc && style?.faculty != true
        ? Color.lerp(shirt, baseCollar, .46)!
        : baseCollar;
    if (paintGroundShadow && !lyingDown) {
      oval(c, at.dx, at.dy + scale, 37 * scale, 7 * scale,
          const Color(0x32776248));
    }
    if (painter is _EventPainter && seated && !lyingDown && !pedaling &&
        seatSupport == _SeatSupport.chair) {
      painter._ensureChair(c, (feet: at, scale: scale));
    }
    Rect? actorBounds;
    final lift = (routeWalking ? stride * stride : stride.abs()) * 1.7 * scale;
    c.save();
    try {
      c.translate(at.dx, at.dy - (canRoam ? (reaction?.jump ?? 0) : 0) - lift);
    if (lyingDown) c.rotate(-math.pi / 2);
    c.scale(right ? scale : -scale, scale);
    final micro = actorTime == null || actorTime < 0 || eventMicroTime == null
        ? null
        : sceneAmbientPhase == null
            ? eventMicroTime! - motionSlot * campusActorBeatGapSeconds /
                math.max(.5, time! / math.max(.001, eventMicroTime!))
            : (actorTime % spriteLoopSeconds) / spriteLoopSeconds;
    final canGesture = reach == 0 && !routeWalking && !seated &&
        !lyingDown &&
        crowdStyle == null &&
        !carryingPlate &&
        food == null &&
        stride.abs() < .20;
    final pause = !canGesture || micro == null
        ? -1.0
        : (micro - .13 - eventMicroVariant * .025);
    final tap = pause >= .18 && pause < .31
        ? math.sin((pause - .18) / .13 * math.pi * 2).abs() * 1.8
        : 0.0;
    final checking = frontHand == null && pause >= .35 && pause < .57;
    final checkingMotion =
        checking ? math.sin((pause - .35) / .22 * math.pi) : 0.0;
    final s = stride * 6;
    final (baseLegs, shoes) = wardrobe.clothes.lowerWear;
    final legs = crowdStyle?.trousers ??
        (usePortraitAppearance ? baseLegs : style!.trousers);
    if (pedalFeet case (final near, final far)) {
      for (final (side, shoe) in [(-1.0, far), (1.0, near)]) {
        final knee = Offset(shoe.dx * .54 + 4, -6 + shoe.dy * .26);
        line(c, side * 3, -12, knee.dx, knee.dy, legs, 3.6);
        line(c, knee.dx, knee.dy, shoe.dx, shoe.dy - 2, legs, 3);
        box(c, shoe.dx - 2.7, shoe.dy - 3.4, 6.8, 3.35, 1.35, shoes);
      }
    } else if (seated) {
      for (final side in [-1.0, 1.0]) {
        final knee = 6 + side * 4;
        line(c, side * 3, -12, knee, -10, legs, 4);
        line(c, knee, -10, knee + 1, -2, legs, 3.5);
        box(c, knee - 1, -3, 7, 3.5, 1.5, shoes);
      }
    } else {
      final hips = -10 + 7 * reach;
      line(c, -4, hips, -6 - s, -3, legs, 4);
      line(c, 3, hips, 4 + s, -2 - tap, legs, 4);
      box(c, -9 - s, -4, 8, 4, 1.7, shoes);
      box(c, 2 + s, -3 - tap, 8, 4, 1.7, shoes);
    }
    if (reach > 0) {
      // Bend above the hips, keeping the shoes on the floor. The hand and
      // any held item inherit this same pose rather than stretching an arm.
      c.translate(0, -10 + 7 * reach);
      c.rotate(.87 * reach);
      c.translate(0, 10);
    }
    if (!routeWalking && castIdle != null && stride.abs() < .23 && !pedaling) {
      c.translate(stance, -castIdle.rise * (1 - reach));
    }
    // Same sprite rig for every person; the feet stay anchored in every pose.
    final senior = style?.faculty ?? false;
    c.scale(senior ? 1.08 : 1.0, senior ? 1.09 : 1.0);
    // Front and back hair share the head transform; neither stays at the
    // neutral pose while the other moves during a nod or a glance.
    final safeHeadShift = headShift.clamp(-2.4, 3.8);
    final yaw = headYaw?.clamp(-1.0, 1.0) ?? 1.0;
    final masculineHair = !(pSprite?.isWoman ?? renderStyle?.isWoman ?? look.isWoman);
    final shave = wardrobe.hair == _SpriteHair.shaved;
    final hairOffset = masculineHair && !shave
        ? const Offset(.48, .88)
        : Offset.zero;
    void applyHeadPose() {
      c.translate(0, -24 + safeHeadShift);
      if (yaw < 0) {
        c.translate(2.4, 0);
        c.scale(-1, 1);
      }
      final tilt = headTilt + (castIdle?.tilt ?? 0) +
          (checking ? .17 * checkingMotion : 0);
      if (tilt != 0) c.rotate(tilt);
      c.scale(senior ? .90 : (style?.isWoman == true ? .97 : 1.0),
          senior ? .96 : 1.0);
      c.translate(0, 24);
    }

    c.save();
    applyHeadPose();
    c.translate(hairOffset.dx, hairOffset.dy);
    _drawBackHair(c, wardrobe.hair, hair, trimShort: masculineHair);
    c.restore();
    _drawSpriteBag(c, bag, wardrobe.bagColor, stride);
    _drawSpriteClothes(c, wardrobe.clothes, shirt, collar,
        seated: seated, neckline: crowdStyle?.neckline ?? 0,
        fineStripes: (crowdStyle ?? style)?.classmateShirt != null);
    // Bridge the collar and skull with a short neck so upward glances/stretches
    // never leave a floating gap between head and torso.
    final neckTop = -28.8 + math.min(0.0, safeHeadShift);
    final neckHeight = -22.2 - neckTop;
    box(c, -2.5, neckTop, 6.2, neckHeight, 2.2, _ink);
    box(c, -1.7, neckTop + .6, 4.6, neckHeight - 1.0, 1.6,
        Color.lerp(skin, _ink, .08)!);
    if (bag == _SpriteBag.sling) {
      line(c, 5.5, -22, -7, -12, wardrobe.bagColor, 1.65);
    }
    // Hands follow the torso, including when the sprite turns or takes a seat.
    final effectiveFrontHand = frontHand ?? CampusHandPose.rest;
    final restingHand = _nearTorsoHand(carryingPlate
        ? const Offset(11, -23)
        : cameraLift != null
            ? Offset(7 + cameraLift * 2, -15 - cameraLift * 12)
            : campusHandPoseOffset(effectiveFrontHand, handMotion));
    onGrip?.call(c, restingHand);
    if (onWorldGrip != null && painter is _EventPainter) {
      onWorldGrip(painter._scenePoint(c, restingHand));
    }
    final frontRenderedWithProp = food != null || carryingPlate ||
        cameraLift != null || heldProp != null || heldLetter || heldCloth;
    if (!frontRenderedWithProp) {
      _roundHand(c, restingHand, skin, 2.15);
    }
    final backHand = rearHand != null
        ? campusHandPoseOffset(rearHand, rearHandMotion, rear: true)
        : switch (bag) {
          _SpriteBag.satchel => Offset(-12 + stride * .75, -13.2),
          _SpriteBag.drawstring => const Offset(-11.2, -15.5),
          _ => Offset(-7.3, -16 + stride * .9),
        };
    if (onRearWorldGrip != null && painter is _EventPainter) {
      onRearWorldGrip(painter._scenePoint(c, _nearTorsoHand(backHand)));
      _roundHand(c, backHand, skin, 2);
    } else if (rearHand != null) {
      _roundHand(c, backHand, skin, 2);
    }
    final bodyBounds = painter is _EventPainter
        ? painter._sceneBounds(c, const Rect.fromLTRB(-15, -25, 16, 1))
        : null;
    if (painter is _EventPainter &&
        (heldProp != null || cameraLift != null || carryingPlate ||
            heldCloth || heldLetter || food != null)) {
      painter._sceneOccupied.add(painter._sceneBounds(c,
          Rect.fromCenter(center: restingHand, width: 46, height: 46)));
    }
    c.save();
    applyHeadPose();
    actorBounds = bodyBounds?.expandToInclude(
      (painter as _EventPainter)._sceneBounds(
        c, const Rect.fromLTRB(-16, -48, 16, -21),
      ),
    );
    if (actorBounds != null) {
      final scene = painter as _EventPainter;
      scene._sceneActors.add(actorBounds);
      if ((actorStyle == null && crowdStyle == null) ||
          scene.previewInteraction?._drawingExtra != null) {
        scene.previewInteraction?._register(friend, actorBounds);
      }
      scene._sceneOccupied.add(actorBounds);
    }
    oval(c, 1.2, -33, 25, 23, _ink);
    oval(c, 1.4, -33, 23.4, 21.4, skin);
    c.save();
    c.translate(hairOffset.dx, hairOffset.dy);
    _drawFringe(c, wardrobe.hair, shave ? Color.lerp(skin, hair, .20)! : hair,
        detailed: crowdStyle == null);
    c.restore();
    // Bring the eyes and mouth to the center as the head passes through front.
    if (headYaw != null) c.translate(-3.4 * (1 - yaw.abs()), 0);
    final eyes = crowdStyle == null &&
            face != CampusSpriteExpression.squeeze &&
            campusSpriteBlinkState(
                isBlinking: isBlinking,
                actorBlink: actor?.blink,
                fallbackBlink: actorTime == null
                    ? spriteBlink(friend)
                    : actorTime >= 0 &&
                        _actorBlinkWindow(actorTime + eventMicroVariant * .21))
        ? CampusSpriteExpression.blink
        : face;
    final eyeFrame = _spriteEyeFrame(
        (friend, crowdStyle ?? style, character), face, allowWide: wideSurprise);
    _drawSpriteEyes(
        c, eyes, (pSprite?.irisColorHex != null ? Color(pSprite!.irisColorHex!) : null) ?? crowdStyle?.hair ?? style?.iris ?? palette.iris,
        eyes == CampusSpriteExpression.blink ? null : eyeFrame);
    if (pSprite?.glasses ?? crowdStyle?.glasses ?? style?.glasses ?? (bond == CampusBond.mentor)) {
      final frame = pSprite?.glassesShape ??
          renderStyle?.spriteOverride?.glassesShape ??
          CampusGlassesShape.defaultShape;
      final (width, height) = switch (frame) {
        CampusGlassesShape.round => (7.0, 6.1),
        CampusGlassesShape.square || CampusGlassesShape.lowerRim => (6.75, 6.0),
        CampusGlassesShape.oval => (7.5, 5.4),
        CampusGlassesShape.rectangular => (7.7, 5.45),
        CampusGlassesShape.tintedRectangle => (7.4, 5.45),
        CampusGlassesShape.dShape => (7.15, 5.9),
        CampusGlassesShape.softSquare => (6.85, 6.0),
      };
      final lensY = switch (frame) {
        CampusGlassesShape.square || CampusGlassesShape.lowerRim => -33.19,
        CampusGlassesShape.round || CampusGlassesShape.rectangular => -33.02,
        _ => -33.78,
      };
      final leftLens = Rect.fromCenter(
        center: Offset(0, lensY),
        width: width,
        height: height,
      );
      final rightLens = leftLens.shift(const Offset(8.5, 0));
      outline(
        c,
        campusUpperRimGlassesOutline(leftLens, rightLens, frame),
        frame == CampusGlassesShape.tintedRectangle
            ? Color.lerp(_ink, const Color(0xff728e8b), .42)!
            : _ink,
        .54,
      );
    }
    if (crowdStyle == null && (pSprite?.isWoman ?? style?.isWoman ?? look.isWoman)) {
      final blush = Color.lerp(skin, const Color(0xffcf7b78), .48)!;
      oval(c, -3, -30.2, 3.7, 1.7, blush);
      oval(c, 10, -30.5, 3.0, 1.5, blush);
    }
    final facialHair = pSprite?.facialHair ?? npcSprite?.facialHair;
    if (facialHair != null && facialHair != CampusFacialHair.none) {
      _drawSpriteFacialHair(c, facialHair, skin, hair);
    }
    _drawSpriteMouth(c, face, bite,
        crowdStyle == null ? mouthArticulation(friend, face) : 0);
    c.restore();
    if (carryingPlate) _roundHand(c, restingHand, skin, 2.45);
    if (cameraLift != null) {
      final x = restingHand.dx + 2.6;
      final y = restingHand.dy - 1.5;
      box(c, x - 3.6, y - 2.8, 9.6, 5.6, 1.2, const Color(0xff405263));
      box(c, x - 1.8, y - 3.8, 3.8, 1.4, .5, const Color(0xff637d87));
      dot(c, x + 3.8, y, 2.45, const Color(0xff222f42));
      dot(c, x + 4.2, y - .4, .9, const Color(0xff94c9d2));
      _roundHand(c, restingHand, skin, 2.1);
      if (cameraShutter) {
        const flash = Color(0xffeec783);
        line(c, x + 8, y - 3, x + 11, y - 5, flash, .8);
        line(c, x + 9, y, x + 13, y, flash, .8);
      }
    }
    if (heldCloth) {
      final x = restingHand.dx;
      final y = restingHand.dy - 2;
      final hoodie = Path()
        ..moveTo(x - 2, y - 2)..lineTo(x + 6, y - 4)
        ..lineTo(x + 13, y + 1)..lineTo(x + 16, y + 11)
        ..lineTo(x + 10, y + 13)..lineTo(x + 8, y + 9)
        ..lineTo(x + 7, y + 16)..lineTo(x - 1, y + 13)
        ..lineTo(x - 4, y + 6)..close();
      fill(c, hoodie, const Color(0xff688a9b));
      line(c, x + 2, y + 3, x + 7, y + 7, const Color(0xffa3bcc8), 1);
      final drip = ((spriteMotionSeconds ?? 0) * 2.3) % 1.0;
      if (drip < .68) {
        dot(c, x + 8, y + 16 + drip * 12, 1.05,
            const Color(0xff65aec9).withValues(alpha: 1 - drip));
      }
      _roundHand(c, restingHand, skin, 2.45);
    }
    if (heldLetter) {
      final x = restingHand.dx + .5;
      final y = restingHand.dy - 4;
      const seam = Color(0xff7897ad);
      box(c, x - 1, y - 4, 12, 8, 1.1, const Color(0xfffaf7ec));
      line(c, x, y - 3, x + 5, y + .4, seam, .65);
      line(c, x + 5, y + .4, x + 10, y - 3, seam, .65);
      _roundHand(c, restingHand, skin, 2.45);
    }
    if (heldProp != null) {
      heldProp(c, restingHand);
      _roundHand(c, restingHand, skin, 2.15);
    }
      if (food != null) _drawEatingHand(c, food, bite, restingHand, skin);
    } finally {
      c.restore();
    }
    if (showSceneCue && painter is _EventPainter &&
        crowdStyle == null && !lyingDown && track != null) {
      painter._queueActorSceneCue(at, face, friend || actorStyle != null,
          right, actorBounds!, track.sceneCue, motionSlot: motionSlot);
    }
  }

}
