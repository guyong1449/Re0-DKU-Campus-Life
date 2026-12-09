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
  final base = crowd?.shirt ??
      (style?.featuredPeer == false ? style?.shirt : null) ??
      look.spritePalette.shirt;
  if (style == null && crowd == null) return base;
  final tone = HSLColor.fromColor(base);
  return tone
      .withSaturation(tone.saturation.clamp(0.0, .44))
      .withLightness(tone.lightness.clamp(.24, .82))
      .toColor();
}

final _sceneShirtAlternatives = List<Color>.unmodifiable({
  for (final outfit in CampusNpcStyle._outfits) Color(outfit.$1),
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
      bool cheerful = false,
      bool authoredBackground = false,
      CampusHandPose? handPose,
      double handMotion = 0,
      void Function(Canvas, Offset)? heldProp}) {
    if (!hasScenePartner && !authoredBackground) return;
    final style = campusPersonStyle(null, 'crowd:$_crowdSeed:$slot');
    runner(c, at, false, right, stride, false, CampusCharacter.brunet,
        scale: scale,
        gesture: gesture,
        seated: seated,
        frontHand: handPose,
        handMotion: handMotion,
        heldProp: heldProp,
        expression: cheerful
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.calm,
        crowdStyle: style);
  }

  void runner(Canvas c, Offset at, bool friend, bool right, double stride,
      bool joyful, CampusCharacter character,
      {CampusBond? bond,
      bool castFriend = false,
      bool seated = false,
      bool lyingDown = false,
      double scale = 1,
      double gesture = 0,
      CampusSpriteExpression? expression,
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
      bool naturalPalette = false,
      bool wideSurprise = false,
      CampusActorBlocking blocking = CampusActorBlocking.adaptive,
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
      _MealPlate? plate,
      _HeldFood? food,
      double bite = 0}) {
    if (friend && !hasScenePartner) return;
    final fixedMark = blocking == CampusActorBlocking.fixedMark;
    final pedaling = pedalFeet != null;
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
    final actor = !fixedMark &&
            !friend &&
            !seated &&
            crowdStyle == null &&
            actorStyle == null &&
            plate == null &&
            food == null &&
            stride.abs() < .15
        ? ambientActor
        : null;
    if (!lyingDown && !(seated && fixedMark)) {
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
      // Keep authored strides when supplied. An otherwise planted sprite
      // follows the distance of its blocking, not an unrelated time wave.
      if (gait != null && stride.abs() < .12) stride = gait;
    }
    final reaction = !fixedMark &&
            !friend &&
            !seated &&
            crowdStyle == null &&
            actorStyle == null
        ? actorReaction
        : null;
    if (reaction != null) {
      at += Offset(reaction.shift, 0);
      gesture += reaction.gesture;
    }
    if (playerLook != null) setCampusActivePlayerLook(playerLook);
    final style = actorStyle ?? (friend ? npcStyle : null);
    final look = style?.portrait ??
        (friend ? null : playerLook) ??
        CampusAppearance(character: character).look;
    final plainStyle = style?.featuredPeer == true ? null : style;
    final palette = look.spritePalette;
    final wardrobe = crowdStyle != null
        ? _SpriteWardrobe(crowdStyle.crowdHair, _SpriteClothes.casualShirt)
        : plainStyle != null
            ? plainStyle.npcWardrobe
            : look.wardrobe;
    final bag = seated ||
            lyingDown ||
            actorStyle != null ||
            plate != null ||
            food != null ||
            !showSpriteBags
        ? _SpriteBag.none
        : bagOverride ?? wardrobe.bag;
    final settledFace = crowdStyle == null
        ? (friend || actorStyle != null
            ? settledCompanionFace
            : settledPlayerFace)
        : null;
    final authoredFace = settledFace ??
        expression ??
        (joyful ? CampusSpriteExpression.grin : spriteExpression(friend));
    final painter = this;
    final castIdle = painter is _EventPainter && !lyingDown
        ? painter._castIdle(motionSlot)
        : null;
    // Shift weight above planted shoes; walking, seated poses and prop contact
    // keep their own blocking. Each standing actor follows its own beat.
    final standingMotion = castIdle != null &&
        !seated && !pedaling && !fixedMark &&
        stride.abs() < .23 &&
        frontHand == null && rearHand == null && plate == null && food == null;
    final stance = standingMotion
        ? castIdle.rise * (motionSlot.isEven ? .95 : -.95)
        : 0.0;
    if (standingMotion) gesture += castIdle.rise * 1.45;
    final face = painter is _EventPainter && settledFace == null && !wideSurprise && !lyingDown
        ? painter._expressionBeat(authoredFace, motionSlot,
            painter.hasScenePartner ? castIdle?.expressionBeat : null)
        : authoredFace;
    final baseHair = crowdStyle?.hair ?? plainStyle?.hair ?? palette.hair;
    // Named actors and their portraits share the same skin swatch. International
    // classmates & faculty use their curated warm paper-ink heritage skin tone;
    // room/material styling never grades skin.
    final skin = campusSpriteSkin(look, crowd: crowdStyle, style: plainStyle ?? style);
    final baseCollar = crowdStyle?.collar ?? plainStyle?.collar ?? palette.collar;
    final isNpc = style != null || crowdStyle != null;
    final hairTone = HSLColor.fromColor(baseHair);
    final preserveHeritageHair =
        (crowdStyle?.isInternational ?? false) || (style?.isInternational ?? false);
    final hair = !(naturalPalette || isNpc)
        ? baseHair
        : preserveHeritageHair
            ? hairTone
                .withSaturation(hairTone.saturation.clamp(0.0, .52))
                .toColor()
            : switch (hairTone.lightness) {
                < .26 => const Color(0xff343a40),
                < .43 => const Color(0xff4d4240),
                < .58 => const Color(0xff6b564e),
                _ => const Color(0xff7f7872),
              };
    final preferredShirt = _sceneActorShirt(look, style, crowd: crowdStyle);
    final shirt = painter is _EventPainter
        ? painter._shirtForActor(motionKey, preferredShirt)
        : preferredShirt;
    final collar = isNpc && style?.faculty != true
        ? Color.lerp(shirt, baseCollar, .46)!
        : baseCollar;
    if (paintGroundShadow && !lyingDown) {
      oval(c, at.dx, at.dy + scale, 37 * scale, 7 * scale,
          const Color(0x32776248));
    }
    c.save();
    c.translate(
        at.dx, at.dy - (reaction?.jump ?? 0) - stride.abs() * 1.7 * scale);
    if (lyingDown) c.rotate(-math.pi / 2);
    c.scale(right ? scale : -scale, scale);
    final micro = actorTime == null || actorTime < 0 || eventMicroTime == null
        ? null
        : sceneAmbientPhase == null
            ? eventMicroTime! - motionSlot * campusActorBeatGapSeconds /
                math.max(.5, time! / math.max(.001, eventMicroTime!))
            : (actorTime % spriteLoopSeconds) / spriteLoopSeconds;
    final canGesture = !seated &&
        !lyingDown &&
        crowdStyle == null &&
        plate == null &&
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
    final legs = crowdStyle?.trousers ?? plainStyle?.trousers ?? baseLegs;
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
      line(c, -4, -10, -6 - s, -3, legs, 4);
      line(c, 3, -10, 4 + s, -2 - tap, legs, 4);
      box(c, -9 - s, -4, 8, 4, 1.7, shoes);
      box(c, 2 + s, -3 - tap, 8, 4, 1.7, shoes);
    }
    if (castIdle != null && stride.abs() < .23 && !pedaling) {
      c.translate(stance, -castIdle.rise);
    }
    // Same sprite rig for every person; the feet stay anchored in every pose.
    final senior = style?.faculty ?? false;
    c.scale(senior ? 1.08 : 1.0, senior ? 1.09 : 1.0);
    // Front and back hair share the head transform; neither stays at the
    // neutral pose while the other moves during a nod or a glance.
    final safeHeadShift = headShift.clamp(-2.4, 3.8);
    final yaw = headYaw?.clamp(-1.0, 1.0) ?? 1.0;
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
    _drawBackHair(c, wardrobe.hair, hair);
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
    final handLift = (-16 - stride * 1.6 - gesture).clamp(-23.0, -13.0);
    final carryingPlate = plate != null && plate.placement < 1;
    final restingHand = _nearTorsoHand(carryingPlate
        ? Offset(11, -24 + 3 * plate.placement)
        : frontHand != null
            ? campusHandPoseOffset(frontHand, handMotion)
            : Offset(joyful ? 9 : 7.8 + stride * .7 + checkingMotion * 3,
                joyful ? -24 : handLift - checkingMotion * 7));
    onGrip?.call(c, restingHand);
    if (onWorldGrip != null && painter is _EventPainter) {
      onWorldGrip(painter._scenePoint(c, restingHand));
    }
    if (food == null && !carryingPlate && cameraLift == null && heldProp == null) {
      _roundHand(c, restingHand, skin, 2.45);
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
    }
    _roundHand(c, backHand, skin, 2);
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
    final actorBounds = bodyBounds?.expandToInclude(
      (painter as _EventPainter)._sceneBounds(
        c, const Rect.fromLTRB(-16, -48, 16, -21),
      ),
    );
    if (actorBounds != null) {
      final scene = painter as _EventPainter;
      scene._sceneActors.add(actorBounds);
      scene._sceneOccupied.add(actorBounds);
    }
    oval(c, 1.2, -33, 25, 23, _ink);
    oval(c, 1.4, -33, 23.4, 21.4, skin);
    _drawFringe(c, wardrobe.hair, hair, detailed: crowdStyle == null);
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
        c, eyes, crowdStyle?.hair ?? style?.iris ?? palette.iris,
        eyes == CampusSpriteExpression.blink ? null : eyeFrame);
    if (crowdStyle?.glasses ?? style?.glasses ?? (bond == CampusBond.mentor)) {
      final glasses = Path()
        ..addOval(
            Rect.fromCenter(center: const Offset(0, -33), width: 7, height: 6))
        ..addOval(Rect.fromCenter(
            center: const Offset(8.5, -33), width: 7, height: 6))
        ..moveTo(3.5, -33)
        ..lineTo(5, -33);
      outline(c, glasses, _ink, 1);
    }
    if (crowdStyle == null && look.isWoman) {
      final blush = Color.lerp(skin, const Color(0xffcf7b78), .48)!;
      oval(c, -3, -30.2, 3.7, 1.7, blush);
      oval(c, 10, -30.5, 3.0, 1.5, blush);
    }
    _drawSpriteMouth(c, face, bite,
        crowdStyle == null ? mouthArticulation(friend, face) : 0);
    c.restore();
    if (plate != null) {
      final center = Offset.lerp(
          const Offset(18, -27), const Offset(26, -24), plate.placement)!;
      _drawCampusDish(c, plate.dish, plate.time, center,
          onTable: !carryingPlate);
    }
    if (carryingPlate) _roundHand(c, restingHand, skin, 2.45);
    if (cameraLift != null) {
      final x = 9 + 2 * cameraLift;
      final y = -16 - cameraLift * 16;
      box(c, x - 3.6, y - 2.8, 9.6, 5.6, 1.2, const Color(0xff405263));
      box(c, x - 1.8, y - 3.8, 3.8, 1.4, .5, const Color(0xff637d87));
      dot(c, x + 3.8, y, 2.45, const Color(0xff222f42));
      dot(c, x + 4.2, y - .4, .9, const Color(0xff94c9d2));
      _roundHand(c, Offset(x - 2.6, y + 1.5), skin, 2.1);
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
    c.restore();
    if (painter is _EventPainter && crowdStyle == null && !lyingDown && track != null) {
      painter._queueActorSceneCue(at, face, friend || actorStyle != null,
          right, actorBounds!, track.sceneCue, motionSlot: motionSlot);
    }
  }

  void _drawSpriteEyes(Canvas c, CampusSpriteExpression face, Color iris,
      ({double width, double height, double y})? frame) {
    final eye = Color.lerp(iris, const Color(0xff211923), .54)!;
    if (frame != null) {
      oval(c, 0, frame.y, frame.width, frame.height, eye);
      oval(c, 8.5, frame.y, frame.width, frame.height, eye);
      return;
    }
    switch (face) {
      case CampusSpriteExpression.squeeze:
        outline(
            c,
            Path()
              ..moveTo(-2.2, -34.7)
              ..lineTo(2.1, -33)
              ..lineTo(-2.2, -31.3)
              ..moveTo(10.7, -34.7)
              ..lineTo(6.4, -33)
              ..lineTo(10.7, -31.3),
            eye,
            1.15);
      case CampusSpriteExpression.blink:
        line(c, -1.8, -32.4, 1.8, -32.4, eye, 1.2);
        line(c, 6.7, -32.4, 10.3, -32.4, eye, 1.2);
      case CampusSpriteExpression.bright:
        outline(
            c,
            Path()
              ..moveTo(-2.0, -32.5)
              ..quadraticBezierTo(0, -30.6, 2.0, -32.5)
              ..moveTo(6.5, -32.5)
              ..quadraticBezierTo(8.5, -30.6, 10.5, -32.5),
            eye,
            1.18);
      case CampusSpriteExpression.tired:
        outline(
            c,
            Path()
              ..moveTo(-1.9, -32.8)
              ..quadraticBezierTo(0, -31.9, 1.9, -32.7)
              ..moveTo(6.6, -32.7)
              ..quadraticBezierTo(8.5, -31.8, 10.4, -32.8),
            eye,
            1.05);
      case CampusSpriteExpression.sad:
        oval(c, 0, -32.6, 2.1, 2.7, eye);
        oval(c, 8.5, -32.6, 2.1, 2.7, eye);
      case CampusSpriteExpression.stern:
        line(c, -1.8, -33.7, 1.7, -32.1, eye, 1.22);
        line(c, 6.8, -32.1, 10.3, -33.7, eye, 1.22);
      case CampusSpriteExpression.smirk:
        oval(c, .95, -32.8, 2.5, 1.8, eye);
        oval(c, 9.45, -32.8, 2.5, 1.8, eye);
      default:
        dot(c, 0, -33, 1.50, eye);
        dot(c, 8.5, -33, 1.50, eye);
    }
  }

  void _drawSpriteMouth(
      Canvas c, CampusSpriteExpression face, double bite, double motion) {
    if (bite > .8) {
      oval(c, 4.8, -28.8, 2.55, 1.85, _ink);
      return;
    }
    if (motion > .12 &&
        (face == CampusSpriteExpression.talk ||
            face == CampusSpriteExpression.grin ||
            face == CampusSpriteExpression.surprise ||
            face == CampusSpriteExpression.smile ||
            face == CampusSpriteExpression.tired ||
            face == CampusSpriteExpression.squeeze)) {
      final round = face == CampusSpriteExpression.surprise ||
          face == CampusSpriteExpression.squeeze;
      oval(
          c,
          4.9,
          -28.6 + motion * .35,
          round ? 1.8 + motion * 1.65 : 2.6 + motion * 2.0,
          .85 + motion * 2.35,
          _ink);
      return;
    }
    switch (face) {
      case CampusSpriteExpression.grin:
        fill(
            c,
            Path()
              ..moveTo(3.05, -29.1)
              ..quadraticBezierTo(4.8, -28.85, 6.55, -29.1)
              ..quadraticBezierTo(6.05, -27, 4.8, -27)
              ..quadraticBezierTo(3.55, -27, 3.05, -29.1)
              ..close(),
            _ink);
      case CampusSpriteExpression.talk:
        oval(c, 4.9, -28.5, 2.5, 1.25, _ink);
      case CampusSpriteExpression.surprise:
        dot(c, 4.8, -28.45, .97, _ink);
      case CampusSpriteExpression.smirk:
        outline(
            c,
            Path()
              ..moveTo(3.6, -28.65)
              ..quadraticBezierTo(5.45, -29, 6.6, -29.75),
            _ink,
            .92);
      case CampusSpriteExpression.stern:
        line(c, 3.4, -28.55, 6.1, -28.55, _ink, .92);
      case CampusSpriteExpression.sad:
        outline(
            c,
            Path()
              ..moveTo(3.0, -27.8)
              ..quadraticBezierTo(4.7, -30.6, 6.65, -27.9),
            _ink,
            1.0);
      case CampusSpriteExpression.tired:
        outline(
            c,
            Path()
              ..moveTo(3.55, -28)
              ..quadraticBezierTo(4.7, -29.8, 6.15, -28.15),
            _ink,
            .92);
      case CampusSpriteExpression.squeeze:
        outline(
            c,
            Path()
              ..moveTo(3.05, -28.7)
              ..quadraticBezierTo(3.85, -27.65, 4.75, -28.65)
              ..quadraticBezierTo(5.5, -29.35, 6.45, -28.55),
            _ink,
            .92);
      case CampusSpriteExpression.smile ||
            CampusSpriteExpression.bright:
        outline(
            c,
            Path()
              ..moveTo(3.05, -29.05)
              ..quadraticBezierTo(4.8, -27.25, 6.55, -29.15),
            _ink,
            .95);
      case CampusSpriteExpression.calm || CampusSpriteExpression.blink:
        line(c, 4.1, -28.55, 5.6, -28.55, _ink, .85);
    }
  }

  void _drawEatingHand(
      Canvas c, _HeldFood food, double bite, Offset restingHand, Color skin) {
    final hand = _nearTorsoHand(
        Offset.lerp(restingHand, const Offset(11, -26.5), bite)!);
    final item = hand + Offset(7 - 12 * bite, -3.5);
    switch (food) {
      case _HeldFood.lollipop:
        line(c, hand.dx, hand.dy, item.dx, item.dy, const Color(0xfff3e7d0),
            1.8);
        dot(c, item.dx, item.dy, 4.4, const Color(0xff955466));
        dot(c, item.dx, item.dy, 3.8, const Color(0xffd58494));
        c.save();
        c.translate(item.dx, item.dy);
        outline(
            c,
            Path()
              ..moveTo(-3.1, -.2)
              ..cubicTo(-2.4, -3.8, 2.9, -2.9, 2.4, .2)
              ..quadraticBezierTo(1.6, 2.6, -.2, 1.5)
              ..quadraticBezierTo(-1.9, .6, -.5, -.7),
            const Color(0xfff8d5af),
            1.1);
        c.restore();
      case _HeldFood.sandwich:
      case _HeldFood.pizza:
        c.save();
        c.translate(item.dx, item.dy);
        final bread = Path()
          ..moveTo(-4, 2.5)
          ..lineTo(0, -3.3)
          ..lineTo(5, 2.5)
          ..close();
        fill(c, bread, const Color(0xffe6ba7c));
        outline(c, bread, const Color(0xffa77550), .9);
        if (food == _HeldFood.pizza) {
          dot(c, 0, -.2, 1, const Color(0xffb9634c));
          dot(c, 1.5, 1.4, .9, const Color(0xffb9634c));
        } else {
          line(c, -2, 1.4, 3, 1.4, const Color(0xff769359), 1.1);
        }
        c.restore();
      case _HeldFood.drumstick:
        line(c, hand.dx, hand.dy, item.dx, item.dy, const Color(0xfff5e3bc), 2);
        oval(c, item.dx, item.dy, 8, 5, const Color(0xffb77b40));
        oval(c, item.dx, item.dy - 1, 6, 3, const Color(0xffd59855));
      case _HeldFood.chopsticks:
        line(c, hand.dx, hand.dy - 1, item.dx, item.dy, const Color(0xff9b6e49),
            1);
        line(c, hand.dx, hand.dy + 1, item.dx, item.dy + 1,
            const Color(0xffb28155), 1);
        dot(c, item.dx, item.dy + 2, 1.6, const Color(0xffe2bf7d));
      case _HeldFood.fork:
        line(c, hand.dx, hand.dy, item.dx, item.dy, const Color(0xffe2ddcf),
            1.6);
        dot(c, item.dx, item.dy, 1.8, const Color(0xffce9c5c));
    }
    _roundHand(c, hand, skin, 2.45);
  }
}

@visibleForTesting
bool campusSpriteBlinkState(
    {required bool isBlinking,
    required bool? actorBlink,
    required bool fallbackBlink}) {
  return actorBlink ?? (isBlinking || fallbackBlink);
}

@visibleForTesting
Offset campusSpriteAmbientOffset(
    {required double? phase,
    required bool companion,
    required Offset? actorPoint}) {
  if (actorPoint != null) return actorPoint;
  if (phase == null) return Offset.zero;
  final wave = math.sin((phase + (companion ? .28 : 0)) * 2 * math.pi);
  return Offset(0, wave * .65);
}

// Hair, skin, shirt and collar colors matched to each portrait.
extension _CampusSpritePalette on CampusPortraitLook {
  ({Color hair, Color skin, Color shirt, Color collar, Color iris})
      get spritePalette {
    final (hair, skin, shirt, collar, iris) = switch (this) {
      CampusPortraitLook.f03 => (
          0xff47465b,
          0xfff2d8c7,
          0xffe4e8eb,
          0xfff5eee6,
          0xff985273
        ),
      CampusPortraitLook.f04 => (
          0xff8d6c77,
          0xfff0cdbf,
          0xff222d40,
          0xffb94864,
          0xffac6968
        ),
      CampusPortraitLook.f20 => (
          0xff352d38,
          0xfff2d0c7,
          0xffdcd7dc,
          0xffad3858,
          0xffb53e50
        ),
      CampusPortraitLook.m03 => (
          0xff695959,
          0xffefd4c3,
          0xff28272d,
          0xff3b363b,
          0xff926a54
        ),
      CampusPortraitLook.m09 => (
          0xff817578,
          0xffead1c3,
          0xff55564d,
          0xffe0c9b3,
          0xff74636f
        ),
      CampusPortraitLook.m14 => (
          0xff92745e,
          0xffedcdb8,
          0xff635a58,
          0xff29282b,
          0xff44866e
        ),
      CampusPortraitLook.m16 => (
          0xff969087,
          0xffecd0c1,
          0xffaaa09d,
          0xffeee3dc,
          0xff507f9a
        ),
      CampusPortraitLook.f01 => (
          0xff775f5c,
          0xfff2d8c9,
          0xffa59a87,
          0xff995b5a,
          0xff995c55
        ),
      CampusPortraitLook.f06 => (
          0xff293448,
          0xfff3d8d2,
          0xff2e3645,
          0xffe4e2e2,
          0xff876a85
        ),
      CampusPortraitLook.f07 => (
          0xffa39883,
          0xfff0d6c3,
          0xff343741,
          0xffeeebe7,
          0xff598d91
        ),
      CampusPortraitLook.m01 => (
          0xff976e58,
          0xffedcbb5,
          0xff57534f,
          0xffe1dad9,
          0xff99684c
        ),
      CampusPortraitLook.m05 => (
          0xff64495b,
          0xffeccfc8,
          0xff282b34,
          0xffa38d58,
          0xff537d8b
        ),
      CampusPortraitLook.m06 => (
          0xff313a51,
          0xffeacbc3,
          0xff252830,
          0xffb09f72,
          0xff72607a
        ),
      CampusPortraitLook.f11 => (
          0xffb78f9e,
          0xfff0cfc8,
          0xffaa8493,
          0xffe6d6ca,
          0xffb56f77
        ),
      CampusPortraitLook.m15 => (
          0xffae987d,
          0xffedd2c6,
          0xffbfbac0,
          0xff5c9dad,
          0xff956f9e
        ),
      CampusPortraitLook.f05 => (
          0xff7d8d74,
          0xfff1d9cc,
          0xff303237,
          0xff76616b,
          0xff6a8c77
        ),
      CampusPortraitLook.m04 => (
          0xff8eacc1,
          0xffead4cb,
          0xff395977,
          0xff33323d,
          0xff6885a7
        ),
      CampusPortraitLook.m07Black => (
          0xff33353e,
          0xffeed5ce,
          0xff334568,
          0xff6b748b,
          0xff62748d
        ),
      CampusPortraitLook.m07White => (
          0xffcfbeb9,
          0xffeed5cf,
          0xff46464e,
          0xff6e6a72,
          0xffa55c50
        ),
      CampusPortraitLook.f09Black => (
          0xff433846,
          0xfff4d6ce,
          0xffd6c8df,
          0xffa784b2,
          0xff9b535e
        ),
      CampusPortraitLook.f09White => (
          0xffc9bfd6,
          0xfff4d6d2,
          0xff343346,
          0xff687895,
          0xff6885b0
        ),
    };
    return (
      hair: Color(hair),
      skin: Color(skin),
      shirt: Color(shirt),
      collar: Color(collar),
      iris: Color(iris),
    );
  }
}
