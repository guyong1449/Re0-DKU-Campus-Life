part of 'campus_event_scene.dart';

class _EventPainter extends CustomPainter
    with CampusCanvasBrushes, _CampusBrushes, _CampusPersonSprite {
  _EventPainter(
    this.spec,
    this.id,
    this.source,
    this.entrance,
    this.character,
    this.companion,
    this.progress,
    this.npcStyle,
    this.bond,
    this.playerLook,
    this.scoreChange,
    this.reactionVariant,
    this.timelineMilliseconds,
    this.sceneAmbientPhase,
    this.resultExpression,
    this.ambientActor,
    this.actorReaction,
    this.spriteTravel,
    this.sceneWardrobe,
    this.spriteMotionSpeed, [
    this.sceneLighting = CampusSceneLighting.daylight,
    this.catCoat,
    this.resultBeat,
    this.eyeTracks,
    this.eyeSeconds,
    this.orientationTravel,
    this.storyChoice,
    this.chinese = false,
    this.playerSprite,
    this.previewInteraction,
    this.friendlyOpening = false,
    this.settingOnly = false,
    this.previewLayers,
    this.guest,
  ]) : super(repaint: previewInteraction?.changes);
  @override
  final _SpriteEyeTracks? eyeTracks;

  final double? eyeSeconds;
  final double? orientationTravel;
  final ({String id, double phase})? storyChoice;
  final bool chinese;
  @override
  final CampusSpriteCustomization? playerSprite;
  final CampusScenePreviewInteraction? previewInteraction;
  final bool friendlyOpening;
  final bool settingOnly;
  final CampusScenePreviewLayers? previewLayers;
  bool get _foregroundOnly => previewLayers?.foregroundOnly ?? false;

  @override
  double? get eyeTime =>
      eyeSeconds ??
      (sceneAmbientPhase == null ? null : timelineMilliseconds / 1000);

  final CampusFaceBeat? resultBeat;
  bool get isDiceThesisScene => _resolveSceneDrawer(id, spec) == _tabletopScene;

  int paintedActorCount = 0;
  int paintedNonPlayerCount = 0;
  int paintedResolvedPartnerCount = 0;

  @override
  void recordSpriteActor(
      {required bool friend,
      CampusNpcStyle? actorStyle,
      CampusNpcStyle? crowdStyle}) {
    paintedActorCount++;
    if (friend || actorStyle != null || crowdStyle != null) {
      paintedNonPlayerCount++;
    }
    if (friend && actorStyle == null && crowdStyle == null) {
      paintedResolvedPartnerCount++;
    }
  }

  final CampusSceneLighting sceneLighting;
  final CampusAmbientCatCoat? catCoat;
  final CampusExpression? resultExpression;
  @override
  final CampusActorPose? ambientActor;
  @override
  final _ActorReaction? actorReaction;
  @override
  CampusSpriteExpression? get settledPlayerFace =>
      progress >= _resultStart && resultExpression != null
          ? spriteExpressionFor(resultExpression!)
          : null;
  @override
  CampusSpriteExpression? get settledCompanionFace => progress < _resultStart
      ? null
      : resultBeat != null
          ? campusCompanionResultFace(resultBeat!, reactionVariant)
          : resultExpression != null
              ? spriteExpressionFor(resultExpression!)
              : null;
  @override
  final CampusPortraitLook playerLook;
  final int? scoreChange;
  final int reactionVariant;
  final double timelineMilliseconds;

  double openingMotionProgress({int? milliseconds}) {
    // Modal playback already gives the complete opening a normalized span.
    if (eyeSeconds != null) return (progress / _resultStart).clamp(0.0, 1.0);
    if (sceneAmbientPhase == null) return 1.0;
    if (milliseconds == null) {
      return campusLiveForwardProgress(spec, timelineMilliseconds / 1000);
    }
    if (milliseconds <= 0) return 1.0;
    return (timelineMilliseconds / milliseconds).clamp(0.0, 1.0);
  }

  @override
  final CampusNpcStyle? npcStyle;
  final CampusNpcStyle? guest;
  @override
  final double? sceneAmbientPhase;
  @override
  bool get hasScenePartner =>
      !spec.isSolo && (npcStyle != null || companion != null);
  final CampusBond? bond;
  final CampusCharacter? companion;
  CampusCharacter get _partner {
    if (companion case final resolved?) return resolved;
    final style = npcStyle;
    if (style == null) {
      // Shared choreography passes this through runner even for a solo spec.
      // A vacant partner slot is rejected by runner before painting.
      if (spec.isSolo) return character;
      CampusFallbackPolicy.failMissingConfig(
        'scene.cast',
        'Scene "$id" attempted to paint a partner without resolved npcStyle or companion.',
      );
    }
    return CampusCharacter
        .values[style.code.abs() % CampusCharacter.values.length];
  }
  @override
  final Map<_SpriteMotionIdentity, _SpriteTravel> spriteTravel;
  final CampusSceneWardrobe sceneWardrobe;

  Color _shirtForActor(_SpriteMotionIdentity key, Color preferred) {
    final (partner, style, _, occurrence) = key;
    if (style == null && occurrence == 0) {
      if (!partner) return sceneWardrobe.playerShirt;
      return sceneWardrobe.partnerShirt ??
          sceneWardrobe.shirtForExtra(key, preferred);
    }
    return sceneWardrobe.shirtForExtra(key, preferred);
  }
  @override
  final double spriteMotionSpeed;
  @override
  double get spriteLoopSeconds => spec.ambientLoop.milliseconds / 1000;
  @override
  double? get spriteMotionSeconds =>
      sceneAmbientPhase != null ? timelineMilliseconds / 1000 : eyeSeconds;

  double castSeconds(int slot) =>
      campusActorBeatSeconds(timelineMilliseconds / 1000, slot,
          speed: spriteMotionSpeed);

  double castPhase(double phase, int slot) =>
      (phase -
          slot *
              campusActorBeatGapSeconds *
              spriteMotionSpeed /
              spriteLoopSeconds) %
      1;

  final CampusSceneSpec spec;
  EventAct get act => spec.act;
  final CampusEntrance entrance;
  CampusSetting get setting => spec.setting;
  final String id;
  final String? source;
  final CampusCharacter character;
  final double progress;
  @override
  double? get eventMicroTime =>
      progress < _resultStart ? progress / _resultStart : null;
  @override
  int get eventMicroVariant =>
      id.codeUnits.fold<int>(0, (sum, code) => sum + code) % 3;
  @override
  int get _crowdSeed => _castHash(id);
  @override
  bool get showSpriteBags => switch (setting) {
        CampusSetting.pool ||
        CampusSetting.track ||
        CampusSetting.badmintonHall ||
        CampusSetting.sportsLawn ||
        CampusSetting.bayBikePath =>
          false,
        CampusSetting.nyuQiantan ||
        CampusSetting.xjtluCentral ||
        CampusSetting.wuhanCherryLane ||
        CampusSetting.shanghai ||
        CampusSetting.hangzhou ||
        CampusSetting.courtyard ||
        CampusSetting.library ||
        CampusSetting.theatre ||
        CampusSetting.gallery ||
        CampusSetting.pizzeria ||
        CampusSetting.chicken ||
        CampusSetting.market ||
        CampusSetting.foodCart ||
        CampusSetting.lake ||
        CampusSetting.garden ||
        CampusSetting.lab ||
        CampusSetting.hackathon ||
        CampusSetting.lecture ||
        CampusSetting.cafe ||
        CampusSetting.laundry ||
        CampusSetting.arcade ||
        CampusSetting.lanterns ||
        CampusSetting.haunted ||
        CampusSetting.dining ||
        CampusSetting.trayReturn ||
        CampusSetting.dorm ||
        CampusSetting.clubroom ||
        CampusSetting.pianoRoom ||
        CampusSetting.kitchen ||
        CampusSetting.workshop ||
        CampusSetting.tieredHall ||
        CampusSetting.seminarRoom ||
        CampusSetting.facultyOffice ||
        CampusSetting.cubicles ||
        CampusSetting.atrium ||
        CampusSetting.readingWindows ||
        CampusSetting.teamStudy ||
        CampusSetting.digitalHub ||
        CampusSetting.printCorner ||
        CampusSetting.mediaBooth ||
        CampusSetting.coveredWalk ||
        CampusSetting.catLane ||
        CampusSetting.treeAvenue ||
        CampusSetting.roofGarden ||
        CampusSetting.posterHall ||
        CampusSetting.innovationStudio ||
        CampusSetting.backstage ||
        CampusSetting.campusGate ||
        CampusSetting.readingSteps ||
        CampusSetting.teaRoom ||
        CampusSetting.computerClass ||
        CampusSetting.hybridForum ||
        CampusSetting.mediaClass ||
        CampusSetting.screeningRoom ||
        CampusSetting.teachingLab ||
        CampusSetting.biologyLab ||
        CampusSetting.physicsLab ||
        CampusSetting.materialsLab ||
        CampusSetting.fieldwork ||
        CampusSetting.dormGaming ||
        CampusSetting.groupGaming ||
        CampusSetting.dormLounge ||
        CampusSetting.stadiumStand ||
        CampusSetting.deliveryLocker ||
        CampusSetting.parcelDesk ||
        CampusSetting.tieredCinema ||
        CampusSetting.quietCarrels ||
        CampusSetting.avLounge ||
        CampusSetting.facultyMapOffice ||
        CampusSetting.bayBistro ||
        CampusSetting.bayBalcony ||
        CampusSetting.bayRoundRoom ||
        CampusSetting.projectionStudio ||
        CampusSetting.convenienceStore ||
        CampusSetting.academicFront ||
        CampusSetting.academicWaterCourt ||
        CampusSetting.corporateOffice ||
        CampusSetting.overpassSunset ||
        CampusSetting.railStation ||
        CampusSetting.airportTerminal ||
        CampusSetting.redLightCrossing ||
        CampusSetting.rainyDorm =>
          switch (act) {
            EventAct.meal ||
            EventAct.music ||
            EventAct.laundry ||
            EventAct.repair =>
              progress < campusEntranceEnd,
            EventAct.homework ||
            EventAct.chat ||
            EventAct.lab ||
            EventAct.date ||
            EventAct.game ||
            EventAct.walk ||
            EventAct.talk ||
            EventAct.cat ||
            EventAct.hunt ||
            EventAct.readRiddle =>
              true,
          },
      };

  CampusSpriteExpression finishFace(bool companion) {
    if (companion && settledCompanionFace != null) return settledCompanionFace!;
    final mood = _sceneMood(id, source, act);
    if (!companion) {
      return spriteExpressionFor(
          _sceneResultFace(mood, reactionVariant, scoreChange));
    }
    final variant = (reactionVariant + 1) % 3;
    return switch (mood) {
      _SceneMood.playful || _SceneMood.cheerful => switch (variant) {
          0 => CampusSpriteExpression.squeeze,
          1 => CampusSpriteExpression.grin,
          _ => CampusSpriteExpression.smile,
        },
      _SceneMood.gentle => CampusSpriteExpression.smile,
    };
  }

  @override
  double mouthArticulation(bool companion, CampusSpriteExpression face) {
    if (timelineMilliseconds <= 0 || progress >= _resultStart) return 0;
    // Quiet smiles and reactions hold their mouth shape. Only a speaker
    // articulates; bite animation still runs in the sprite itself.
    if (face != CampusSpriteExpression.talk) return 0;
    final elapsed = sceneAmbientPhase != null
        ? timelineMilliseconds
        : timelineMilliseconds * (progress / _resultStart).clamp(0.0, 1.0);
    final phase = campusActorBeatSeconds(elapsed / 1000, companion ? 1 : 0,
        speed: spriteMotionSpeed);
    if (phase < 0) return 0;
    final syllable = (phase * 3.0) % 1;
    return math.sin(math.pi * syllable) * .78;
  }

  @override
  bool spriteBlink(bool companion) {
    if (sceneAmbientPhase != null) {
      final cycle = (timelineMilliseconds +
              (companion ? 1340 : 720) +
              reactionVariant * 251) %
          3380;
      return cycle >= 2350 && cycle < 2460;
    }
    if (timelineMilliseconds == 0 || progress >= _resultStart) return false;
    final offset = reactionVariant * .026 + (companion ? .065 : 0);
    final sinceBlink = (progress - .27 - offset) * timelineMilliseconds;
    if (sinceBlink >= 0 && sinceBlink < 105) return true;
    final sinceSecond = (progress - .54 - offset / 2) * timelineMilliseconds;
    return timelineMilliseconds >= 3000 && sinceSecond >= 0 && sinceSecond < 90;
  }

  @override
  CampusSpriteExpression spriteExpression(bool companion) {
    if (!companion) {
      if (settledPlayerFace case final face?) return face;
    }
    if (sceneAmbientPhase case final ambient?) {
      if (progress >= _resultStart) return finishFace(companion);
      final age = castSeconds(companion ? 1 : 0);
      if (age < 0) {
        return friendlyOpening ? CampusSpriteExpression.smile : CampusSpriteExpression.calm;
      }
      final face = campusLiveSceneFace(
          spec.activity, castPhase(ambient, companion ? 1 : 0),
          variant: reactionVariant,
          companion: companion,
          timelineMilliseconds: age * 1000,
          preStaggered: true);
      return friendlyOpening && (face == CampusSpriteExpression.calm ||
              face == CampusSpriteExpression.stern ||
              face == CampusSpriteExpression.tired)
          ? CampusSpriteExpression.smile
          : face;
    }
    if (friendlyOpening) return CampusSpriteExpression.smile;
    if (progress < campusEntranceEnd) return CampusSpriteExpression.smile;
    final beat =
        (progress - campusEntranceEnd) / (_resultStart - campusEntranceEnd);
    if (beat >= .78) return finishFace(companion);
    final accentAt = companion ? .56 : .29;
    if (beat >= accentAt && beat < accentAt + .13) {
      final mood = _sceneMood(id, source, act);
      return switch ((reactionVariant + (companion ? 1 : 0)) % 3) {
        0 => CampusSpriteExpression.surprise,
        1 => mood == _SceneMood.gentle
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.grin,
        _ => mood == _SceneMood.playful
            ? CampusSpriteExpression.grin
            : CampusSpriteExpression.bright,
      };
    }
    return switch (act) {
      EventAct.chat || EventAct.talk => companion == (beat >= .45)
          ? CampusSpriteExpression.talk
          : CampusSpriteExpression.smile,
      EventAct.date ||
      EventAct.music ||
      EventAct.meal =>
        CampusSpriteExpression.smile,
      EventAct.cat || EventAct.hunt => beat < .30
          ? CampusSpriteExpression.surprise
          : CampusSpriteExpression.smile,
      EventAct.game => companion || beat < .40
          ? CampusSpriteExpression.smile
          : CampusSpriteExpression.grin,
      EventAct.lab ||
      EventAct.repair ||
      EventAct.homework ||
      EventAct.readRiddle ||
      EventAct.laundry =>
        beat < .28
            ? CampusSpriteExpression.calm
            : beat < .48 && (reactionVariant + (companion ? 1 : 0)).isEven
                ? CampusSpriteExpression.bright
                : beat < .65
                    ? CampusSpriteExpression.bright
                    : CampusSpriteExpression.smile,
      EventAct.walk => CampusSpriteExpression.smile,
    };
  }

  void courtyard(Canvas c) {
    box(c, 0, 0, 300, 210, 0, const Color(0xffc9e9e7));
    dot(c, 249, 28, 15, const Color(0xffffefb6));
    for (final x in [16.0, 129.0, 268.0]) {
      oval(c, x, 24, 39, 6, const Color(0xffe8f5e7));
      oval(c, x + 8, 21, 18, 8, const Color(0xffe8f5e7));
    }
    for (var i = 0; i < 14; i++) {
      oval(c, i * 24.0, 80, 51, 31 + (i % 3) * 9.0, const Color(0xffa9ccab));
    }
    box(c, 63, 39, 167, 46, 0, const Color(0xffdbc9a2));
    box(c, 67, 42, 159, 37, 0, const Color(0xfff7ebce));
    for (var i = 0; i < 13; i++) {
      final x = 72.0 + i * 12;
      box(c, x, 48, 7, 11, 1, const Color(0xff78a7af));
      box(c, x, 49, 2, 9, 0, const Color(0xffb6d8d6));
      box(c, x, 65, 7, 11, 1, const Color(0xff83a3a0));
    }
    fill(
        c,
        Path()
          ..moveTo(57, 40)
          ..lineTo(71, 34)
          ..lineTo(225, 34)
          ..lineTo(237, 40)
          ..lineTo(234, 42)
          ..lineTo(59, 42)
          ..close(),
        const Color(0xff658181));
    box(c, 122, 47, 28, 34, 0, const Color(0xff819c94));
    for (final x in [119.0, 133.0, 147.0]) {
      box(c, x, 46, 4, 36, 0, const Color(0xfff8f1d8));
    }
    box(c, 115, 43, 40, 4, 1, const Color(0xffa49579));
    for (final x in [25.0, 279.0]) {
      box(c, x - 2, 51, 4, 39, 1, const Color(0xff937f62));
      for (final a in [(-10.0, 0.0), (7.0, 0.0), (0.0, -11.0)]) {
        oval(c, x + a.$1, 56 + a.$2, 30, 31, const Color(0xff6ea895));
      }
      oval(c, x - 8, 46, 20, 15, const Color(0xff90baa3));
    }
    box(c, 0, 83, 300, 127, 0, const Color(0xffa0c79a));
    fill(
        c,
        Path()
          ..moveTo(88, 84)
          ..lineTo(196, 84)
          ..lineTo(365, 210)
          ..lineTo(-68, 210)
          ..close(),
        const Color(0xfff2dfb5));
    for (final y in [99.0, 123.0, 155.0, 193.0]) {
      final d = (y - 84);
      line(c, 88 - d * 1.23, y, 196 + d * 1.34, y, const Color(0xffdeccaa), 1);
    }
    for (final x in [-40.0, 57.0, 188.0, 310.0]) {
      line(c, 138 + (x - 138) * .28, 86, x, 210, const Color(0xffe5d0aa), .8);
    }
    for (final x in [39.0, 237.0]) {
      box(c, x, 82, 22, 3, 1, const Color(0xffa57d57));
      box(c, x, 88, 22, 2, 1, const Color(0xff8c7152));
      line(c, x + 3, 85, x + 3, 92, _ink, 1.5);
      line(c, x + 18, 85, x + 18, 92, _ink, 1.5);
    }
    for (var i = 0; i < 8; i++) {
      final x = i * 41.0 + 4;
      dot(c, x, 86 + (i % 3) * 2, 1.3, const Color(0xfff9e5a1));
    }
  }

  void glyph(
      Canvas c, IconData icon, double x, double y, double size, Color color) {
    final text = TextPainter(
        text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontSize: size,
                color: color,
                height: 1)),
        textDirection: TextDirection.ltr);
    try {
      text.layout();
      text.paint(c, Offset(x - text.width / 2, y - text.height / 2));
    } finally {
      text.dispose();
    }
  }

  void _drawSwimmers(Canvas c, double t) {
    // One continuous lane. The only clip is the horizontal waterline plus
    // the scene's actual edges; the locomotion rig must not replace our x.
    for (final friend in [if (hasScenePartner) true, false]) {
      final principalRight = switch (id) {
        'swim' => false,
        'poolSwim' || 'pool_lane_checkin' => true,
        _ => entrance.walkDirection > 0,
      };
      // Opposite directions necessarily meet at the same x. A training pair
      // follows the same direction on separate lanes.
      final right = principalRight;
      final moving = sceneAmbientPhase != null && t < _resultStart;
      final x = moving
          ? campusSwimLaneX(timelineMilliseconds / 1000,
              period: spriteLoopSeconds,
              right: right,
              companion: friend,
              speed: spriteMotionSpeed, castCount: hasScenePartner ? 2 : 1)
          : (right ? (friend ? 120.0 : 174.0) : (friend ? 176.0 : 122.0));
      final y = friend ? 99.0 : 119.0;
      final seconds = castSeconds(friend ? 1 : 0);
      final stroke = moving ? math.sin(seconds * 8) : 0.0;
      c.save();
      try {
        c.clipRect(Rect.fromLTRB(0, y - 43, 300, y + .25));
        runner(c, Offset(x, y + 25 + stroke), friend, right, 0, false,
            friend ? _partner : character,
            bond: bond,
            castFriend: friend && companion != null,
            blocking: CampusActorBlocking.fixedMark,
            paintGroundShadow: false,
            frontHand: CampusHandPose.raise);
      } finally {
        c.restore();
      }
      final sign = right ? 1.0 : -1.0;
      c.save();
      c.clipRect(const Rect.fromLTRB(0, 79, 300, 141));
      line(c, x - sign * 13, y + 1, x - sign * 23, y + 2,
          const Color(0xffdcf2ec), 1.4);
      c.restore();
    }
  }

  final _sceneOccupied = <Rect>[];
  final _sceneActors = <Rect>[];
  final _sceneSpeech = <_SceneEffect>[];
  final _sceneSeatPoints = <Offset>[];

  void _registerSeat(Canvas c, Offset at) {
    _sceneSeatPoints.add(_scenePoint(c, at));
  }

  void _ensureChair(Canvas c, _SceneSeat seat) {
    final point = _scenePoint(c, seat.feet);
    if (_sceneSeatPoints.any((placed) =>
        (placed.dx - point.dx).abs() <= 5.5 &&
        (placed.dy - point.dy).abs() <= 5.5)) {
      return;
    }
    _drawSceneChair(c, seat);
  }

  final _scenePropEffects = <_SceneEffect>[];
  final _sceneActorEffects = <_SceneEffect>[];
  late Matrix4 _inverseSceneTransform;

  Matrix4 _localToScene(Canvas c) => _inverseSceneTransform.clone()
      ..multiply(Matrix4.fromFloat64List(c.getTransform()));

  Offset _scenePoint(Canvas c, Offset local) =>
      MatrixUtils.transformPoint(_localToScene(c), local);

  Rect _sceneBounds(Canvas c, Rect local) =>
      MatrixUtils.transformRect(_localToScene(c), local);

  void _queuePropEffect(Canvas c, Rect local, void Function(Canvas) draw,
      {bool canFloat = false}) {
    final transform = _localToScene(c);
    final bounds = MatrixUtils.transformRect(transform, local);
    _scenePropEffects.add((
      candidates: [
        bounds,
        if (canFloat)
          for (final offset in const [Offset(0, -14), Offset(-18, -8),
            Offset(18, -8), Offset(-25, -18), Offset(25, -18)])
            bounds.shift(offset),
      ],
      actor: null,
      draw: (canvas, slot) {
        canvas.save();
        try {
          final delta = slot.center - bounds.center;
          canvas.translate(delta.dx, delta.dy);
          canvas.transform(transform.storage);
          draw(canvas);
        } finally {
          canvas.restore();
        }
      },
    ));
  }

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    _sceneOccupied.clear();
    _sceneSeatPoints.clear();
    _sceneActors.clear();
    _sceneSpeech.clear();
    _scenePropEffects.clear();
    _sceneActorEffects.clear();
    previewInteraction?._startFrame(size, timelineMilliseconds);
    _paintScene(c, size);
    previewInteraction?._paintProps(this, c);
    previewInteraction?._paintExtras(this, c);
    previewInteraction?._paintReaction(c);
    if (_sceneSpeech.isEmpty && _scenePropEffects.isEmpty &&
        _sceneActorEffects.isEmpty) {
      return;
    }
    final scale = math.min(size.width / 300, size.height / 128);
    c.save();
    try {
      c.clipRect(Offset.zero & size);
      c.translate(
          (size.width - 300 * scale) / 2, (size.height - 128 * scale) / 2);
      c.scale(scale);
      c.translate(0, -34);
      c.clipRect(const Rect.fromLTWH(0, 34, 300, 128));
      for (final effect in [..._sceneSpeech, ..._scenePropEffects, ..._sceneActorEffects]) {
        final free = campusFreeSceneCue(
          campusOutsideFirst(effect.candidates, effect.actor, _sceneActors),
          _sceneOccupied,
        );
        if (free == null) continue;
        effect.draw(c, free);
        _sceneOccupied.add(free);
      }
    } finally {
      c.restore();
    }
  }

  bool _drawingSceneProps = false;
  bool _acceptsSharedActorMotion = false;
  bool _activityAccentPainted = false;

  void _paintSceneProps(VoidCallback paint, {bool sharedActivity = false}) {
    final previousProps = _drawingSceneProps;
    final previousMotion = _acceptsSharedActorMotion;
    _drawingSceneProps = true;
    _acceptsSharedActorMotion = sharedActivity;
    try {
      paint();
    } finally {
      _drawingSceneProps = previousProps;
      _acceptsSharedActorMotion = previousMotion;
    }
  }

  void _paintScene(Canvas c, Size size) {
    beginSpriteEyeFrame();
    beginSpriteMotionFrame();
    _activityAccentPainted = false;
    paintedActorCount = 0;
    paintedNonPlayerCount = 0;
    paintedResolvedPartnerCount = 0;
    final t = progress;
    // Keep heads, props and the catch in view on narrow and wide layouts.
    c.save();
    c.clipRect(Offset.zero & size);
    final scale = math.min(size.width / 300, size.height / 128);
    final margin = switch (sceneLighting) {
      CampusSceneLighting.midnight => const Color(0xff263854),
      CampusSceneLighting.evening => const Color(0xfff2c9a0),
      CampusSceneLighting.daylight || CampusSceneLighting.morning =>
        setting == CampusSetting.gallery
            ? const Color(0xfff3dfbd)
            : const Color(0xffeee3d0),
    };
    if (!_foregroundOnly) {
      box(c, 0, 0, size.width, size.height, 0, margin);
    }
    c.translate(
        (size.width - 300 * scale) / 2, (size.height - 128 * scale) / 2);
    c.scale(scale);
    c.translate(0, -34);
    _inverseSceneTransform =
        Matrix4.inverted(Matrix4.fromFloat64List(c.getTransform()));
    // Scenery may bleed past its horizon, but never into the letterbox.
    c.clipRect(const Rect.fromLTWH(0, 34, 300, 128));
    if (settingOnly) {
      try {
        drawSetting(c, setting, t);
      } finally {
        c.restore();
      }
      return;
    }
    if (_foregroundOnly && previewLayers?.backdropSetting != setting) {
      switch (spec.activity) {
        case CampusSceneActivity.piano:
          _drawPianoInstrument(c);
        case CampusSceneActivity.swim:
          _drawPoolLanes(c, setting);
        default:
          break;
      }
    }
    final sceneDrawer = _resolveSceneDrawer(id, spec);
    if (sceneDrawer != null) {
      final (backdrop, draw) = sceneDrawer;
      try {
        if (backdrop == _AuthoredBackdrop.venueSequence) {
          draw(this, c, t, t);
          return;
        }
        if (!_foregroundOnly) drawSetting(c, setting, t);
        if (backdrop != _AuthoredBackdrop.setting) _drawTimedEnvironment(c);
        final phase = switch (backdrop) {
          _AuthoredBackdrop.afterStage => t,
          _AuthoredBackdrop.staged => sceneAmbientPhase ?? .55,
          _AuthoredBackdrop.setting ||
          _AuthoredBackdrop.venueSequence =>
            sceneAmbientPhase ?? (t / _resultStart).clamp(0.0, 1.0),
        };
        _paintSceneProps(() => draw(this, c, t, phase));
        _drawScenePostEffects(c);
      } finally {
        c.restore();
      }
      return;
    }
    try {
      if (!_foregroundOnly) drawSetting(c, setting, t);
      _drawTimedEnvironment(c);
      _paintSceneProps(() => _paintSharedActivity(c, t), sharedActivity: true);
      _drawScenePostEffects(c);
    } finally {
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_EventPainter old) =>
      previewInteraction != old.previewInteraction ||
      friendlyOpening != old.friendlyOpening ||
      settingOnly != old.settingOnly ||
      previewLayers != old.previewLayers ||
      progress != old.progress ||
      spec != old.spec ||
      sceneAmbientPhase != old.sceneAmbientPhase ||
      sceneLighting != old.sceneLighting ||
      catCoat != old.catCoat ||
      ambientActor != old.ambientActor ||
      actorReaction != old.actorReaction ||
      entrance != old.entrance ||
      npcStyle != old.npcStyle ||
      guest != old.guest ||
      source != old.source ||
      act != old.act ||
      setting != old.setting ||
      bond != old.bond ||
      character != old.character ||
      companion != old.companion ||
      playerLook != old.playerLook ||
      playerSprite != old.playerSprite ||
      reactionVariant != old.reactionVariant ||
      timelineMilliseconds != old.timelineMilliseconds ||
      scoreChange != old.scoreChange ||
      resultExpression != old.resultExpression ||
      resultBeat != old.resultBeat ||
      storyChoice != old.storyChoice ||
      chinese != old.chinese ||
      orientationTravel != old.orientationTravel ||
      spriteMotionSpeed != old.spriteMotionSpeed ||
      eyeSeconds != old.eyeSeconds ||
      id != old.id;
}
