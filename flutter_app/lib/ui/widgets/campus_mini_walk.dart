part of 'campus_event_scene.dart';

/// Small ambient loop tucked beside the portrait, not a separate stage.
class CampusMiniWalk extends StatefulWidget {
  const CampusMiniWalk({
    super.key,
    required this.appearance,
    required this.cue,
    this.active = true,
    this.portraitMode = false,
    this.roamWidth,
    this.triangularRoam = false,
  });

  final CampusAppearance appearance;
  final int cue;
  final bool active;
  final bool portraitMode;
  final double? roamWidth;
  final bool triangularRoam;

  @visibleForTesting
  static Offset homeWaypoint(int seed, int index, double width) =>
      CampusAmbientActorController.homeWaypoint(seed, index, width);

  @visibleForTesting
  static List<String> motionNames(int seed, int count) =>
      List.generate(count, (i) => _MiniBeat.pick(seed, i).gesture.name);

  @override
  State<CampusMiniWalk> createState() => _CampusMiniWalkState();
}

class _CampusMiniWalkState extends State<CampusMiniWalk>
    with SingleTickerProviderStateMixin {
  late final _clock = CampusAmbientActorClock(this);
  final _SpriteEyeTracks _eyeTracks = {};
  late CampusAmbientActorController _actor = _createActor();
  int? _lastCycle;
  _MiniGesture _gesture = _MiniGesture.glanceUp;

  _MiniGesture _gestureFor(int cycle) {
    if (_lastCycle != cycle) {
      _lastCycle = cycle;
      _gesture = _MiniBeat.pick(widget.cue, cycle).gesture;
    }
    return _gesture;
  }

  CampusAmbientActorController _createActor() => CampusAmbientActorController(
        walkSpeed: (widget.portraitMode ? 49 : 61) * campusWalkPace,
        dwellMin: widget.roamWidth == null
            ? 1.38
            : widget.portraitMode
                ? 1.5
                : 1.2,
        dwellMax: widget.portraitMode ? 2.8 : 1.85,
        gestureDuration: widget.roamWidth == null ? 2.68 : 2.05,
      );

  bool get _moving => widget.active && TickerMode.of(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.sync(_moving);
  }

  @override
  void didUpdateWidget(CampusMiniWalk oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.appearance.look != oldWidget.appearance.look) _eyeTracks.clear();
    if (widget.portraitMode != oldWidget.portraitMode ||
        (widget.roamWidth == null) != (oldWidget.roamWidth == null)) {
      _actor = _createActor();
      _lastCycle = null;
    } else if (widget.cue != oldWidget.cue) {
      _lastCycle = null;
      if (_moving) _actor.triggerGesture(_clock.seconds);
    }
    _clock.sync(_moving);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.roamWidth ?? (widget.portraitMode ? 72.0 : 142.0);
    final height = widget.triangularRoam
        ? 104.0
        : widget.portraitMode
            ? (widget.roamWidth == null ? 66.0 : 62.0)
            : 62.0;
    final bounds = widget.triangularRoam
        ? campusHomeRoamBounds(width)
        : campusLinearActorBounds(
            width,
            height - 6,
            widget.roamWidth == null ? (widget.portraitMode ? 14 : 43) : width,
          );
    return SizedBox(
      key: const ValueKey('campus-dashboard-stage-surface'),
      width: width,
      height: height,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _clock,
          builder: (context, _) {
            final pose = (_moving || _clock.seconds > 0)
                ? _actor.sample(_clock.seconds, bounds, widget.cue)
                : null;
            if (pose == null) _eyeTracks.clear();
            return CustomPaint(
              painter: _CampusMiniWalkPainter(
                widget.appearance,
                _gestureFor(pose?.cycle ?? 0),
                pose,
                CampusAmbientActorController.initialPoint(bounds),
                _eyeTracks,
                pose == null ? null : _clock.seconds,
              ),
            );
          },
        ),
      ),
    );
  }
}

enum _MiniGesture {
  glanceUp,
  nod,
  wave,
  think,
  stretch,
  tap,
  walk,
  lookDown,
  shrug,
  bow,
  hop,
  waveBoth,
  sleepy,
  scan,
  fistPump,
  heelRock,
  sideLean,
  yawn,
  clap,
  hiccup,
  reachUp,
  stepBack,
  doubleTake,
}

class _MiniBeat {
  const _MiniBeat(this.gesture);
  final _MiniGesture gesture;

  factory _MiniBeat.pick(int seed, int cycle) {
    final count = _MiniGesture.values.length;
    final batch = (cycle - 1) ~/ count;
    List<_MiniGesture> shuffled(int group) => _MiniGesture.values.toList()
      ..shuffle(math.Random(seed ^ ((group + 1) * 10391)));
    final order = shuffled(batch);
    final previous =
        batch > 0 ? shuffled(batch - 1).last : _MiniGesture.glanceUp;
    if (order.first == previous) {
      order[0] = order[1];
      order[1] = previous;
    }
    return _MiniBeat(
        cycle == 0 ? _MiniGesture.glanceUp : order[(cycle - 1) % count]);
  }
}

({double tilt, CampusHandPose? hand})? _homeMoveForScene(
    String id, double elapsed, bool partner) {
  final seconds = elapsed / 1000;
  if (seconds < 0) return null;
  final slot = (seconds / 2.6).floor();
  final t = seconds % 2.6;
  if (t < .32 || t > 2.22) return null;
  final gesture =
      _MiniBeat.pick(_castHash(id), slot + (partner ? 6 : 1)).gesture;
  final a = (t - .32) / 1.90;
  final lift = math.sin(a * math.pi);
  final tilt = switch (gesture) {
    _MiniGesture.bow ||
    _MiniGesture.lookDown ||
    _MiniGesture.think ||
    _MiniGesture.sleepy ||
    _MiniGesture.nod =>
      .20 * lift,
    _MiniGesture.glanceUp ||
    _MiniGesture.stretch ||
    _MiniGesture.reachUp ||
    _MiniGesture.scan =>
      -.19 * lift,
    _MiniGesture.doubleTake => .21 * math.sin(a * 4 * math.pi) * lift,
    _MiniGesture.wave ||
    _MiniGesture.tap ||
    _MiniGesture.walk ||
    _MiniGesture.shrug ||
    _MiniGesture.hop ||
    _MiniGesture.waveBoth ||
    _MiniGesture.fistPump ||
    _MiniGesture.heelRock ||
    _MiniGesture.sideLean ||
    _MiniGesture.yawn ||
    _MiniGesture.clap ||
    _MiniGesture.hiccup ||
    _MiniGesture.stepBack =>
      .06 * lift,
  };
  final hand = switch (gesture) {
    _MiniGesture.stretch ||
    _MiniGesture.reachUp ||
    _MiniGesture.wave ||
    _MiniGesture.waveBoth =>
      CampusHandPose.desk,
    _MiniGesture.think ||
    _MiniGesture.yawn =>
      CampusHandPose.desk,
    _MiniGesture.clap ||
    _MiniGesture.fistPump ||
    _MiniGesture.shrug =>
      CampusHandPose.desk,
    _MiniGesture.glanceUp ||
    _MiniGesture.nod ||
    _MiniGesture.tap ||
    _MiniGesture.walk ||
    _MiniGesture.lookDown ||
    _MiniGesture.bow ||
    _MiniGesture.hop ||
    _MiniGesture.sleepy ||
    _MiniGesture.scan ||
    _MiniGesture.heelRock ||
    _MiniGesture.sideLean ||
    _MiniGesture.hiccup ||
    _MiniGesture.stepBack ||
    _MiniGesture.doubleTake =>
      null,
  };
  return (tilt: tilt, hand: hand);
}

/// Draws a unified character-themed backdrop halo and subtle floating stars
/// behind a chibi sprite so activity headers and character previews share the
/// same visual polish as portrait cards.
void _drawChibiBackdropFx(
  Canvas c,
  Offset center,
  List<Color> triad, {
  double radius = 16.5,
  double phase = 0.0,
  double boost = 0.0,
}) {
  final primary = triad.isNotEmpty ? triad[0] : const Color(0xff5b8a72);
  final secondary = triad.length > 1 ? triad[1] : primary;
  final tertiary = triad.length > 2 ? triad[2] : secondary;
  final highlight = triad.length > 3 ? triad[3] : secondary;

  final pulse = math.sin(phase) * 0.5 + 0.5;
  final r = radius + pulse * 1.4 + boost * 3.2;
  final innerTint = Color.lerp(Colors.white, primary, 0.34)!;
  final edgeTint = Color.lerp(Colors.white, secondary, 0.28)!;
  final discAlpha = (0.30 + boost * 0.14).clamp(0.0, 0.55);

  c.drawCircle(
    center,
    r,
    Paint()
      ..shader = RadialGradient(
        colors: [
          innerTint.withValues(alpha: discAlpha),
          Color.lerp(innerTint, edgeTint, 0.55)!
              .withValues(alpha: discAlpha * 0.62),
          edgeTint.withValues(alpha: discAlpha * 0.18),
        ],
        stops: const [0.0, 0.64, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r)),
  );
  c.drawCircle(
    center,
    r,
    Paint()
      ..color = primary.withValues(alpha: (0.26 + boost * 0.16).clamp(0.0, 0.60))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0,
  );
  c.drawArc(
    Rect.fromCircle(center: center + const Offset(-1, -1), radius: r + 2.4),
    math.pi * 0.92 + math.sin(phase * 0.6) * 0.12,
    math.pi * 0.62,
    false,
    Paint()
      ..color = tertiary.withValues(alpha: (0.24 + boost * 0.16).clamp(0.0, 0.56))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round,
  );

  final starA = 0.54 + 0.26 * (math.sin(phase * 1.3) * 0.5 + 0.5) + boost * 0.18;
  final starB = 0.48 + 0.26 * (math.cos(phase * 1.1 + 0.8) * 0.5 + 0.5) + boost * 0.16;
  drawCampusFxStar(
    c,
    center + Offset(-r * 0.86, -r * 0.56 - math.sin(phase) * 1.4),
    3.1 + boost * 0.8,
    Paint()..color = primary.withValues(alpha: starA.clamp(0.0, 0.92)),
  );
  drawCampusFxStar(
    c,
    center + Offset(r * 0.88, -r * 0.34 + math.cos(phase * 1.1) * 1.3),
    2.4 + boost * 0.6,
    Paint()..color = highlight.withValues(alpha: starB.clamp(0.0, 0.90)),
  );
  c.drawCircle(
    center + Offset(r * 0.68, -r * 0.82 - math.sin(phase * 0.9) * 1.0),
    1.35 + boost * 0.35,
    Paint()..color = secondary.withValues(alpha: (0.58 + boost * 0.20).clamp(0.0, 0.90)),
  );
  c.drawCircle(
    center + Offset(-r * 0.72, r * 0.22 + math.cos(phase * 0.8) * 1.0),
    1.15,
    Paint()..color = tertiary.withValues(alpha: (0.48 + boost * 0.18).clamp(0.0, 0.85)),
  );
}

class _CampusMiniWalkPainter extends CustomPainter
    with CampusCanvasBrushes, _CampusBrushes, _CampusPersonSprite, _AmbientActorDrawing {
  _CampusMiniWalkPainter(
    this.appearance,
    this.action,
    this.pose,
    this.initialPoint,
    this.eyeTracks,
    this.eyeTime,
  );

  @override
  final _SpriteEyeTracks eyeTracks;

  @override
  final double? eyeTime;

  final CampusAppearance appearance;
  final _MiniGesture action;
  final CampusActorPose? pose;
  final Offset initialPoint;

  @override
  CampusPortraitLook get playerLook => appearance.look;
  @override
  CampusSpriteCustomization? get playerSprite => appearance.effectiveSprite;

  @override
  bool get showSpriteBags => false;

  @override
  void paint(Canvas canvas, Size size) {
    beginSpriteEyeFrame();
    final u = pose?.phase == CampusActorPhase.gesture ? pose!.progress : 0.0;
    final gestureTime = u * 1.26;
    final lift = Curves.easeInOutSine
        .transform((math.min(u, 1 - u) / .29).clamp(0.0, 1.0));
    final peak = lift > .28;
    final walking = lift > 0 &&
        (action == _MiniGesture.walk || action == _MiniGesture.stepBack);
    final outward = u < .5;
    final travel = (math.min(u, 1 - u) / .42).clamp(0.0, 1.0);
    final start = pose?.point ?? initialPoint;
    final delta = pose == null ? Offset.zero : pose!.gestureEnd - start;
    final range = action == _MiniGesture.stepBack ? 7.0 : 13.0;
    final offset = walking && delta.distance > 0
        ? delta * (math.min(range, delta.distance) / delta.distance) * travel
        : Offset.zero;
    final point = start + offset;
    final x = point.dx, floor = point.dy;
    final blink = pose?.blink ?? false;
    final face = !peak
            ? CampusSpriteExpression.calm
            : switch (action) {
                _MiniGesture.glanceUp => CampusSpriteExpression.surprise,
                _MiniGesture.nod => CampusSpriteExpression.smile,
                _MiniGesture.wave => CampusSpriteExpression.grin,
                _MiniGesture.think => CampusSpriteExpression.calm,
                _MiniGesture.stretch => CampusSpriteExpression.bright,
                _MiniGesture.tap => CampusSpriteExpression.squeeze,
                _MiniGesture.walk ||
                _MiniGesture.bow ||
                _MiniGesture.reachUp =>
                  CampusSpriteExpression.smile,
                _MiniGesture.sleepy ||
                _MiniGesture.yawn =>
                  CampusSpriteExpression.tired,
                _MiniGesture.hop ||
                _MiniGesture.fistPump ||
                _MiniGesture.clap ||
                _MiniGesture.waveBoth =>
                  CampusSpriteExpression.grin,
                _MiniGesture.doubleTake ||
                _MiniGesture.hiccup ||
                _MiniGesture.stepBack =>
                  CampusSpriteExpression.surprise,
                _MiniGesture.shrug ||
                _MiniGesture.heelRock ||
                _MiniGesture.sideLean =>
                  CampusSpriteExpression.smile,
                _MiniGesture.lookDown => CampusSpriteExpression.tired,
                _MiniGesture.scan => CampusSpriteExpression.calm,
              };
    final triad = campusAppearanceFxTriad(appearance);
    _drawChibiBackdropFx(
      canvas,
      Offset(x, floor - 24),
      triad,
      radius: 16.5,
      phase: (eyeTime ?? 0.0) * 1.45,
      boost: peak && !walking ? lift : 0.0,
    );
    if (peak && !walking) _drawAccent(canvas, action, x, floor, u, lift);
    final nod = math.sin(gestureTime * math.pi * 3).abs() * lift;
    final headTilt = switch (action) {
      _MiniGesture.glanceUp => -.30 * lift,
      _MiniGesture.nod => .32 * nod,
      _MiniGesture.think => .21 * lift,
      _MiniGesture.stretch || _MiniGesture.reachUp => -.15 * lift,
      _MiniGesture.lookDown ||
      _MiniGesture.sleepy ||
      _MiniGesture.bow =>
        .32 * lift,
      _MiniGesture.scan => .24 * math.sin(gestureTime * math.pi * 2) * lift,
      _MiniGesture.doubleTake =>
        .31 * math.sin(gestureTime * math.pi * 4) * lift,
      _MiniGesture.shrug || _MiniGesture.sideLean => -.19 * lift,
      _MiniGesture.wave ||
      _MiniGesture.tap ||
      _MiniGesture.walk ||
      _MiniGesture.hop ||
      _MiniGesture.waveBoth ||
      _MiniGesture.fistPump ||
      _MiniGesture.heelRock ||
      _MiniGesture.yawn ||
      _MiniGesture.clap ||
      _MiniGesture.hiccup ||
      _MiniGesture.stepBack =>
        0.0,
    };
    final headShift = switch (action) {
      _MiniGesture.glanceUp => -2.1 * lift,
      _MiniGesture.nod => 2.6 * nod,
      _MiniGesture.think => 1.4 * lift,
      _MiniGesture.lookDown || _MiniGesture.bow => 3.2 * lift,
      _MiniGesture.yawn => -.9 * lift,
      _MiniGesture.sleepy => 2.7 * lift,
      _MiniGesture.wave ||
      _MiniGesture.stretch ||
      _MiniGesture.tap ||
      _MiniGesture.walk ||
      _MiniGesture.shrug ||
      _MiniGesture.hop ||
      _MiniGesture.waveBoth ||
      _MiniGesture.scan ||
      _MiniGesture.fistPump ||
      _MiniGesture.heelRock ||
      _MiniGesture.sideLean ||
      _MiniGesture.clap ||
      _MiniGesture.hiccup ||
      _MiniGesture.reachUp ||
      _MiniGesture.stepBack ||
      _MiniGesture.doubleTake =>
        0.0,
    };
    final stride = walking && (u < .42 || u > .58)
        ? math.sin(travel * math.pi * 2) * .56 * lift
        : action == _MiniGesture.tap || action == _MiniGesture.heelRock
            ? math.sin(gestureTime *
                    math.pi *
                    (action == _MiniGesture.tap ? 6 : 2)) *
                .48 *
                lift
            : 0.0;
    final jump = switch (action) {
      _MiniGesture.hop =>
        6.5 * math.sin((u * 2.8 % 1).clamp(0.0, 1.0) * math.pi) * lift,
      _MiniGesture.hiccup =>
        4 * math.pow(math.sin(gestureTime * math.pi * 3).abs(), 5) * lift,
      _MiniGesture.fistPump => 2.1 * lift,
      _MiniGesture.glanceUp ||
      _MiniGesture.nod ||
      _MiniGesture.wave ||
      _MiniGesture.think ||
      _MiniGesture.stretch ||
      _MiniGesture.tap ||
      _MiniGesture.walk ||
      _MiniGesture.lookDown ||
      _MiniGesture.shrug ||
      _MiniGesture.bow ||
      _MiniGesture.waveBoth ||
      _MiniGesture.sleepy ||
      _MiniGesture.scan ||
      _MiniGesture.heelRock ||
      _MiniGesture.sideLean ||
      _MiniGesture.yawn ||
      _MiniGesture.clap ||
      _MiniGesture.reachUp ||
      _MiniGesture.stepBack ||
      _MiniGesture.doubleTake =>
        0.0,
    };
    final facing = walking && delta.dx != 0
        ? outward == (delta.dx > 0)
        : pose?.right ?? true;
    drawAmbientActor(
      canvas,
      point,
      appearance,
      facesRight: facing,
      stride: stride + (pose?.stride ?? 0),
      face: face,
      isBlinking: blink,
      scale: .93,
      jump: jump,
      headTilt: headTilt,
      headShift: headShift,
      gesture: action == _MiniGesture.stretch ? lift * 8 : 0,
      frontHand: lift <= .01
          ? null
          : switch (action) {
              _MiniGesture.wave => CampusHandPose.desk,
              _MiniGesture.think => CampusHandPose.desk,
              _MiniGesture.stretch ||
              _MiniGesture.reachUp =>
                CampusHandPose.desk,
              _MiniGesture.waveBoth => CampusHandPose.desk,
              _MiniGesture.shrug => CampusHandPose.desk,
              _MiniGesture.yawn => CampusHandPose.desk,
              _MiniGesture.fistPump => CampusHandPose.desk,
              _MiniGesture.clap => CampusHandPose.desk,
              _MiniGesture.glanceUp ||
              _MiniGesture.nod ||
              _MiniGesture.tap ||
              _MiniGesture.walk ||
              _MiniGesture.lookDown ||
              _MiniGesture.bow ||
              _MiniGesture.hop ||
              _MiniGesture.sleepy ||
              _MiniGesture.scan ||
              _MiniGesture.heelRock ||
              _MiniGesture.sideLean ||
              _MiniGesture.hiccup ||
              _MiniGesture.stepBack ||
              _MiniGesture.doubleTake =>
                null,
            },
      rearHand: lift <= .01
          ? null
          : switch (action) {
              _MiniGesture.waveBoth => CampusHandPose.desk,
              _MiniGesture.shrug => CampusHandPose.desk,
              _MiniGesture.clap => CampusHandPose.desk,
              _MiniGesture.glanceUp ||
              _MiniGesture.nod ||
              _MiniGesture.wave ||
              _MiniGesture.think ||
              _MiniGesture.stretch ||
              _MiniGesture.tap ||
              _MiniGesture.walk ||
              _MiniGesture.lookDown ||
              _MiniGesture.bow ||
              _MiniGesture.hop ||
              _MiniGesture.sleepy ||
              _MiniGesture.scan ||
              _MiniGesture.fistPump ||
              _MiniGesture.heelRock ||
              _MiniGesture.sideLean ||
              _MiniGesture.yawn ||
              _MiniGesture.hiccup ||
              _MiniGesture.reachUp ||
              _MiniGesture.stepBack ||
              _MiniGesture.doubleTake =>
                null,
            },
    );
  }

  void _drawAccent(Canvas c, _MiniGesture gesture, double x, double floor,
      double t, double strength) {
    // Effects are paired with the action, rather than a second random roll.
    final triad = campusAppearanceFxTriad(appearance);
    final warm = Color.lerp(triad[0], const Color(0xffae7526), 0.22)!
        .withValues(alpha: .94 * strength);
    final teal = triad[1].withValues(alpha: .92 * strength);
    final mauve = (triad.length > 2 ? triad[2] : triad[1])
        .withValues(alpha: .88 * strength);
    final halo = switch (gesture) {
      _MiniGesture.wave || _MiniGesture.nod => const Color(0xff9fcbb5),
      _MiniGesture.think || _MiniGesture.stretch => const Color(0xffcfb4dc),
      _MiniGesture.glanceUp ||
      _MiniGesture.tap ||
      _MiniGesture.walk ||
      _MiniGesture.lookDown ||
      _MiniGesture.shrug ||
      _MiniGesture.bow ||
      _MiniGesture.hop ||
      _MiniGesture.waveBoth ||
      _MiniGesture.sleepy ||
      _MiniGesture.scan ||
      _MiniGesture.fistPump ||
      _MiniGesture.heelRock ||
      _MiniGesture.sideLean ||
      _MiniGesture.yawn ||
      _MiniGesture.clap ||
      _MiniGesture.hiccup ||
      _MiniGesture.reachUp ||
      _MiniGesture.stepBack ||
      _MiniGesture.doubleTake =>
        const Color(0xffefc876),
    };
    oval(c, x, floor - 24, 33 + strength * 9, 32 + strength * 9,
        Color.lerp(triad[0], halo, 0.25)!.withValues(alpha: strength * .18));
    switch (gesture) {
      case _MiniGesture.glanceUp:
        _drawSceneGlint(c, x + 16, floor - 42 - 4 * t, 3.6, warm);
        _drawSceneGlint(c, x - 17, floor - 34 - 5 * t, 2.6, warm);
      case _MiniGesture.nod:
        final y = floor - 39 + math.sin(t * math.pi * 3) * 2;
        outline(
            c,
            Path()
              ..moveTo(x + 15, y)
              ..lineTo(x + 18, y + 4)
              ..lineTo(x + 24, y - 3),
            teal,
            1.8);
      case _MiniGesture.wave:
        for (var i = 0; i < 2; i++) {
          final dx = 16.5 + 4 * i;
          outline(
              c,
              Path()
                ..moveTo(x + dx, floor - 36 - i)
                ..quadraticBezierTo(
                    x + dx + 3, floor - 31, x + dx, floor - 26 + i),
              teal,
              1.4);
        }
      case _MiniGesture.think:
        dot(c, x + 15, floor - 33, 1.2, mauve);
        dot(c, x + 20, floor - 38 - t * 2, 1.8, mauve);
        dot(c, x + 24, floor - 43 - t * 2, 2.3, mauve);
      case _MiniGesture.stretch:
        line(c, x - 18, floor - 29, x - 23, floor - 35, mauve, 1.5);
        line(c, x + 18, floor - 29, x + 23, floor - 35, mauve, 1.5);
        _drawSceneGlint(c, x + 11, floor - 46, 2.3, warm);
      case _MiniGesture.tap:
        oval(c, x - 12 - t * 6, floor - 2 - t * 4, 5, 2.6, warm);
        oval(c, x + 13 + t * 7, floor - 1 - t * 4, 4, 2.2, warm);
        dot(c, x + 20, floor - 5 - t * 6, 1.3, teal);
      case _MiniGesture.waveBoth ||
            _MiniGesture.fistPump ||
            _MiniGesture.clap ||
            _MiniGesture.hop ||
            _MiniGesture.reachUp:
        drawActorSparks(c, x, floor, t);
      case _MiniGesture.sleepy || _MiniGesture.yawn:
        for (var i = 0; i < 3; i++) {
          final sx = x + 15 + i * 3.8, sy = floor - 36 - i * 4.2 - t * 6;
          line(c, sx, sy, sx + 3, sy, mauve, .9);
          line(c, sx + 3, sy, sx, sy + 3, mauve, .9);
          line(c, sx, sy + 3, sx + 3, sy + 3, mauve, .9);
        }
      case _MiniGesture.lookDown ||
            _MiniGesture.bow ||
            _MiniGesture.heelRock ||
            _MiniGesture.sideLean:
        oval(c, x + 14, floor - 7 - t * 4, 3.6, 2, teal);
        dot(c, x - 15, floor - 3 - t * 5, 1.3, warm);
      case _MiniGesture.shrug ||
            _MiniGesture.scan ||
            _MiniGesture.doubleTake ||
            _MiniGesture.hiccup:
        line(c, x + 17, floor - 44, x + 19, floor - 38, mauve, 1.5);
        dot(c, x + 20, floor - 35, 1.05, mauve);
        _drawSceneGlint(c, x - 16, floor - 39, 2, warm);
      case _MiniGesture.walk || _MiniGesture.stepBack:
        break;
    }
  }

  static bool _sameVisualPose(CampusActorPose? a, CampusActorPose? b) {
    if (a == b) return true;
    if (a == null || b == null) return false;
    if (a.phase != b.phase || a.right != b.right || a.blink != b.blink) {
      return false;
    }
    if (a.phase == CampusActorPhase.dwell || a.phase == CampusActorPhase.rest) {
      return a.point == b.point;
    }
    return a == b;
  }

  @override
  bool shouldRepaint(_CampusMiniWalkPainter oldDelegate) =>
      oldDelegate.appearance != appearance ||
      oldDelegate.action != action ||
      eyeTime != oldDelegate.eyeTime ||

      !_sameVisualPose(oldDelegate.pose, pose) ||
      oldDelegate.initialPoint != initialPoint;
}

/// The settlement decoration stays anchored rather than joining the card tween.
class CampusSettlementSprite extends StatefulWidget {
  const CampusSettlementSprite({
    super.key,
    required this.appearance,
    required this.expression,
    this.spriteFace,
    this.size = const Size(42, 46),
  });

  final CampusAppearance appearance;
  final CampusExpression expression;
  final CampusSpriteExpression? spriteFace;
  final Size size;

  @override
  State<CampusSettlementSprite> createState() => _CampusSettlementSpriteState();
}

class _CampusSettlementSpriteState extends State<CampusSettlementSprite>
    with SingleTickerProviderStateMixin {
  static const _cycleSlots = 8;
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400 * _cycleSlots),
    animationBehavior: AnimationBehavior.preserve,
  );
  final _SpriteEyeTracks _eyeTracks = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final moving = TickerMode.of(context);
    if (moving && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!moving) {
      _clock.stop();
    }
  }

  @override
  void didUpdateWidget(covariant CampusSettlementSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.appearance.look != oldWidget.appearance.look) {
      _eyeTracks.clear();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  List<_MiniGesture> _gesturePool() {
    final face = widget.spriteFace ?? spriteExpressionFor(widget.expression);
    return switch (face) {
      CampusSpriteExpression.grin ||
      CampusSpriteExpression.bright ||
      CampusSpriteExpression.smile =>
        const [
          _MiniGesture.fistPump,
          _MiniGesture.clap,
          _MiniGesture.hop,
          _MiniGesture.waveBoth,
          _MiniGesture.reachUp,
          _MiniGesture.wave,
          _MiniGesture.nod,
          _MiniGesture.stretch,
        ],
      CampusSpriteExpression.tired ||
      CampusSpriteExpression.sad ||
      CampusSpriteExpression.stern =>
        const [
          _MiniGesture.shrug,
          _MiniGesture.lookDown,
          _MiniGesture.sleepy,
          _MiniGesture.yawn,
          _MiniGesture.sideLean,
          _MiniGesture.stepBack,
          _MiniGesture.heelRock,
        ],
      CampusSpriteExpression.calm ||
      CampusSpriteExpression.smirk ||
      CampusSpriteExpression.squeeze ||
      CampusSpriteExpression.surprise ||
      CampusSpriteExpression.blink ||
      CampusSpriteExpression.talk =>
        _MiniGesture.values,
    };
  }

  @override
  Widget build(BuildContext context) {
    final pool = _gesturePool();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _clock,
          builder: (context, _) {
            final total = _clock.value * _cycleSlots;
            final slot = total.floor();
            final u = (total - slot).clamp(0.0, 1.0);
            final action = pool[
                (slot + widget.appearance.look.index + widget.expression.index) %
                    pool.length];
            final anchor = Offset(widget.size.width * 0.5, widget.size.height - 4);
            final CampusActorPose pose = (
                    point: anchor,
                    right: slot.isEven,
                    phase: CampusActorPhase.gesture,
                    stride: 0.0,
                    progress: u,
                    blink: u > 0.44 && u < 0.50,
                    cycle: slot,
                    gestureEnd: anchor + Offset(slot.isEven ? 7.0 : -7.0, 0),
                  );
            return CustomPaint(
              size: widget.size,
              painter: _CampusMiniWalkPainter(
                widget.appearance,
                action,
                pose,
                anchor,
                _eyeTracks,
                total * 2.4,
              ),
            );
          },
        ),
      ),
    );
  }
}
