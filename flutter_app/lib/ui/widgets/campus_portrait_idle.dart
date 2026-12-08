part of 'campus_portrait.dart';

class CampusHalfPortrait extends StatefulWidget {
  const CampusHalfPortrait({
    super.key,
    required this.size,
    required this.appearance,
    this.headshot = false,
    this.interactive = true,
    this.fullBody = false,
    this.resultHeight,
    this.baseFrame,
    this.variationFrames,
    this.cheerful = true,
    this.hitKey = const ValueKey('campus-half-portrait-head-hit'),
  });

  final double size;
  final CampusAppearance appearance;
  final bool headshot;
  final bool interactive;
  final bool fullBody;
  final double? resultHeight;
  final CampusPortraitFrame? baseFrame;
  final List<CampusPortraitFrame>? variationFrames;
  final bool cheerful;
  final Key hitKey;

  @override
  State<CampusHalfPortrait> createState() => _CampusHalfPortraitState();
}

enum _PortraitTapEffect { bloom, hearts, notes, sparkles, orbit, petals, angry }

class _CampusHalfPortraitState extends State<CampusHalfPortrait>
    with TickerProviderStateMixin {
  static const _greetingEndMs = 3000;
  static const _idleDuration =
      Duration(milliseconds: 4 * campusPortraitIdleCycleMs);
  late final _clock = AnimationController(vsync: this, duration: _idleDuration)
    ..addListener(_handleTick);
  late final _fxClock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  bool _animated = false;
  CampusPortraitFrame? _displayed;
  final _idleCycle = CampusPortraitIdleCycle();
  var _assetPose = CampusPortraitAssetPose.original;

  int get _idleElapsedMs => _clock.lastElapsedDuration?.inMilliseconds ?? 0;

  static const _happyTapHold = Duration(milliseconds: 1500);
  static const _angryTapHold = Duration(milliseconds: 2200);

  final List<DateTime> _recentTaps = [];
  CampusPortraitFrame? _tapFrame;
  _PortraitTapEffect? _tapEffect;
  int _tapSeed = 0;
  Timer? _tapResetTimer;

  void _handlePortraitTap() {
    final now = DateTime.now();
    _recentTaps.removeWhere((t) => now.difference(t).inMilliseconds > 4200);
    _recentTaps.add(now);
    final look = widget.appearance.look;
    final rng = math.Random(++_tapSeed ^ now.microsecondsSinceEpoch);
    final angry = _recentTaps.length >= 5;
    final CampusPortraitFrame nextFrame;
    final _PortraitTapEffect nextEffect;
    if (angry) {
      nextEffect = _PortraitTapEffect.angry;
      final annoyedPool = [
        look.frameFor(CampusExpression.angry),
        look.frameFor(CampusExpression.angryTalk),
        look.frameFor(CampusExpression.sad),
      ];
      nextFrame = annoyedPool[rng.nextInt(annoyedPool.length)];
    } else {
      const happyEffects = [
        _PortraitTapEffect.bloom,
        _PortraitTapEffect.hearts,
        _PortraitTapEffect.notes,
        _PortraitTapEffect.sparkles,
        _PortraitTapEffect.orbit,
        _PortraitTapEffect.petals,
      ];
      nextEffect = happyEffects[rng.nextInt(happyEffects.length)];
      final happyPool =
          look.happyPortraitFrames.where((f) => f != _displayed).toList();
      nextFrame = happyPool.isEmpty
          ? look.welcomeSmileFrame
          : happyPool[rng.nextInt(happyPool.length)];
    }
    CampusAudio.feedbackForHeadPat(angry: angry);
    _tapResetTimer?.cancel();
    setState(() {
      _tapFrame = nextFrame;
      _tapEffect = nextEffect;
      _displayed = nextFrame;
    });
    final hold = angry ? _angryTapHold : _happyTapHold;
    if (_animated) {
      _fxClock
        ..duration = hold
        ..forward(from: 0);
    }
    _tapResetTimer = Timer(hold, () {
      if (!mounted) return;
      setState(() {
        _tapFrame = null;
        _tapEffect = null;
        _displayed = _computeFrame();
      });
    });
  }

  CampusPortraitFrame _computeFrame() {
    final look = widget.appearance.look;
    final elapsed = _idleElapsedMs;
    final isGreeting = !widget.headshot &&
        widget.appearance.idleFaceFrame == null &&
        (!_animated || elapsed < _greetingEndMs);
    final normal = widget.baseFrame ??
        (isGreeting
            ? look.welcomeSmileFrame
            : widget.appearance.preferredIdleFace);
    if (!_animated) {
      _assetPose = CampusPortraitAssetPose.original;
      return normal;
    }
    final (frame, pose) = _idleCycle.pose(look, normal, elapsed,
        variants: widget.variationFrames, cheerful: widget.cheerful);
    _assetPose = pose;
    return frame;
  }

  double? _autoExpressionProgress() {
    if (!_animated) return null;
    final elapsed = _idleElapsedMs;
    final window = _portraitExpressionWindow(widget.appearance.look, elapsed);
    if (window == null) return null;
    return (elapsed - window.start) / (window.end - window.start);
  }

  void _handleTick() {
    if (_tapFrame != null) return;
    final previousPose = _assetPose;
    final next = _computeFrame();
    if (next != _displayed || previousPose != _assetPose) {
      setState(() => _displayed = next);
    }
  }

  void _precacheIdleFrames() {
    final appearance = widget.appearance;
    final look = appearance.look;
    final bases = <CampusPortraitFrame>{
      widget.baseFrame ?? appearance.preferredIdleFace
    };
    if (widget.baseFrame == null &&
        !widget.headshot &&
        appearance.idleFaceFrame == null) {
      bases.add(look.welcomeSmileFrame);
    }
    final paths = <String>{
      for (final base in bases)
        if (look.hasPreparedBlink(base))
          _portraitAssetPath(look, base, CampusPortraitAssetPose.blink,
              fullBody: widget.fullBody, resultFraming: !widget.headshot),
    };
    for (final path in paths) {
      unawaited(precacheImage(AssetImage(path), context));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animated =
        TickerMode.of(context) && !MediaQuery.disableAnimationsOf(context);
    if (_animated && !_clock.isAnimating) {
      _precacheIdleFrames();
      _clock.repeat();
    } else if (!_animated && _clock.isAnimating) {
      _clock.reset();
      _fxClock.reset();
      _idleCycle.reset();
    }
    _displayed = _computeFrame();
  }

  @override
  void didUpdateWidget(CampusHalfPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appearance != widget.appearance ||
        oldWidget.baseFrame != widget.baseFrame ||
        oldWidget.headshot != widget.headshot ||
        oldWidget.fullBody != widget.fullBody ||
        oldWidget.interactive != widget.interactive ||
        oldWidget.cheerful != widget.cheerful ||
        !listEquals(oldWidget.variationFrames, widget.variationFrames)) {
      _tapResetTimer?.cancel();
      _tapFrame = null;
      _tapEffect = null;
      _recentTaps.clear();
      _fxClock.reset();
      _idleCycle.reset();
      if (_animated) {
        _precacheIdleFrames();
        _clock
          ..reset()
          ..repeat();
      }
      _displayed = _computeFrame();
    }
  }

  @override
  void dispose() {
    _tapResetTimer?.cancel();
    _fxClock.dispose();
    _clock
      ..removeListener(_handleTick)
      ..dispose();
    super.dispose();
  }

  Matrix4 _idleTransform() {
    if (!_animated) return Matrix4.identity();
    final tap = _fxClock.value / .72;
    final tapWave = _tapEffect == null || tap <= 0 || tap >= 1
        ? 0.0
        : math.sin(tap * math.pi * 3) *
            math.exp(-3.4 * tap) *
            (_tapSeed.isEven ? 1 : -1);
    final progress = _autoExpressionProgress();
    final expression = progress == null
        ? 0.0
        : math.sin(progress * 2 * math.pi) * math.sin(progress * math.pi);
    final wave = math.sin(_clock.value * 16 * math.pi);
    // Restore the old silhouette-wide sway, but let a tiny rigid lean do
    // most of the work. The shear/stretch that changes the face stays small.
    final shear = Matrix4.identity()
      ..setEntry(0, 1, .0025 * wave + .0015 * expression + .004 * tapWave)
      ..scale(1.0, 1.0 + .002 * wave.abs() + .001 * expression.abs(), 1.0);
    return Matrix4.rotationZ(.007 * wave + .005 * expression + .018 * tapWave)
      ..multiply(shear);
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.appearance.look;
    final size = widget.size;
    final totalHeight = widget.resultHeight ??
        (widget.headshot || widget.fullBody ? size : size * 1.10);
    final activeFrame = _tapFrame ?? _displayed ?? _computeFrame();
    Widget sprite(CampusPortraitFrame frame) => CampusPortrait(
          size: size,
          resultHeight: totalHeight,
          appearance: widget.appearance,
          frame: frame,
          assetPose: _tapFrame == null
              ? _assetPose
              : _tapEffect != _PortraitTapEffect.angry &&
                      look.hasPreparedOpenEyes(frame)
                  ? CampusPortraitAssetPose.openHappy
                  : CampusPortraitAssetPose.original,
          fullBody: widget.fullBody,
          resultFraming: !widget.headshot,
        );
    return SizedBox(
      key: const ValueKey('campus-half-portrait'),
      width: size,
      height: totalHeight,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          if (_animated)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  key: const ValueKey('campus-portrait-idle-fx'),
                  painter: _PortraitIdleBackdropPainter(
                    clock: _clock,
                    tapClock: _fxClock,
                    tapActive: _tapEffect != null &&
                        _tapEffect != _PortraitTapEffect.angry,
                    tapSeed: _tapSeed,
                    look: look,
                  ),
                ),
              ),
            ),
          AnimatedBuilder(
            animation: Listenable.merge([_clock, _fxClock]),
            child: sprite(activeFrame),
            builder: (context, child) => Transform(
              key: const ValueKey('campus-portrait-idle-transform'),
              alignment: Alignment.bottomCenter,
              transform: _idleTransform(),
              child: child,
            ),
          ),
          if (_animated && _tapEffect == _PortraitTapEffect.angry)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  key: const ValueKey('campus-portrait-tap-fx'),
                  painter: _PortraitTapFxPainter(
                    clock: _fxClock,
                    effect: _PortraitTapEffect.angry,
                    seed: _tapSeed,
                    foreground: true,
                    look: look,
                  ),
                ),
              ),
            ),
          if (widget.interactive)
            Positioned(
              left: size * 0.24,
              top: totalHeight * (widget.headshot ? 0.26 : 0.14),
              width: size * 0.52,
              height: totalHeight * 0.44,
              child: GestureDetector(
                key: widget.hitKey,
                behavior: HitTestBehavior.opaque,
                onTap: _handlePortraitTap,
              ),
            ),
        ],
      ),
    );
  }
}

class _PortraitIdleBackdropPainter extends CustomPainter {
  _PortraitIdleBackdropPainter({
    required this.clock,
    required this.tapClock,
    required this.tapActive,
    required this.tapSeed,
    required this.look,
  }) : super(repaint: Listenable.merge([clock, tapClock]));

  final AnimationController clock;
  final Animation<double> tapClock;
  final bool tapActive;
  final int tapSeed;
  final CampusPortraitLook look;

  ({double progress, double fade, int variant, int seed})? _activeWindow(
      int ms) {
    final effectTime = ms % (4 * campusPortraitIdleCycleMs);
    final cycle = effectTime ~/ campusPortraitIdleCycleMs;

    ({double progress, double fade, int variant, int seed})? eval(
      double t,
      double startMs,
      double endMs,
      int slot,
      double scale,
    ) {
      if (t < startMs || t > endMs) return null;
      final u = ((t - startMs) / (endMs - startMs)).clamp(0.0, 1.0);
      final easeIn = Curves.easeOutCubic.transform((u / 0.22).clamp(0.0, 1.0));
      final easeOut = 1.0 -
          Curves.easeInCubic.transform(((u - 0.56) / 0.44).clamp(0.0, 1.0));
      final fade = (easeIn * easeOut * scale).clamp(0.0, 1.0);
      if (fade <= 0.01) return null;
      final seed = (cycle + 1) * 131 + slot * 37 + look.index * 17;
      final variant = (seed ^ (seed >> 2)) % 4;
      return (progress: u, fade: fade, variant: variant, seed: seed);
    }

    if (effectTime < campusPortraitIdleCycleMs) {
      final greeting = eval(effectTime.toDouble(), 0, 2800, 0, 0.92);
      if (greeting != null) return greeting;
    }
    final window = _portraitExpressionWindow(look, ms);
    if (window == null) return null;
    final start = window.start.toDouble();
    final slot = _idleLooksWithoutBlink.containsKey(look) ? window.beat % 2 : 1;
    return eval(ms.toDouble(), start, window.end.toDouble(), slot + 1,
        slot == 0 ? .75 : 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    ({double progress, double fade, int variant, int seed})? win;
    if (tapActive) {
      final u = tapClock.value.clamp(0.0, 1.0);
      if (u > 0.0 && u < 1.0) {
        final easeIn =
            Curves.easeOutCubic.transform((u / 0.22).clamp(0.0, 1.0));
        final easeOut = 1.0 -
            Curves.easeInCubic.transform(((u - 0.56) / 0.44).clamp(0.0, 1.0));
        final fade = (easeIn * easeOut).clamp(0.0, 1.0);
        if (fade > 0.01) {
          final seed = tapSeed * 131 + look.index * 17 + 7;
          win = (
            progress: u,
            fade: fade,
            variant: (seed ^ (seed >> 2)) % 4,
            seed: seed,
          );
        }
      }
    }
    win ??= _activeWindow(clock.lastElapsedDuration?.inMilliseconds ?? 0);
    if (win == null) return;

    final u = win.progress;
    final fade = win.fade;
    final scatter = Curves.easeOutCubic.transform(u);
    final colors = campusCharacterFxTriad(look);
    final center = Offset(size.width * 0.50, size.height * 0.36);
    final rng = math.Random(win.seed);

    // Keep idle backdrop strictly in the upper half (never spilling below chest).
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
          -size.width, -size.height, size.width * 2, size.height * 0.80),
    );
    try {
      // Crisp-edged light pastel disc: center more opaque -> outer edge gently
      // translucent with a subtle analogous tint shift, stopping at a clear edge.
      final discR = size.width * (0.34 + 0.06 * scatter);
      final innerTint = Color.lerp(Colors.white, colors[0], 0.36)!;
      final edgeTint = Color.lerp(Colors.white, colors[1], 0.30)!;
      canvas.drawCircle(
        center,
        discR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              innerTint.withValues(alpha: 0.26 * fade),
              Color.lerp(innerTint, edgeTint, 0.55)!
                  .withValues(alpha: 0.16 * fade),
              edgeTint.withValues(alpha: 0.08 * fade),
            ],
            stops: const [0.0, 0.62, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: discR)),
      );
      canvas.drawCircle(
        center,
        discR,
        Paint()
          ..color = colors[0].withValues(alpha: 0.22 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

      ({double u, double fade})? stagger(int i, int total) {
        final start = total <= 1 ? 0.06 : 0.04 + (i / (total - 1)) * 0.28;
        const span = 0.64;
        final raw = (u - start) / span;
        if (raw <= 0.0 || raw >= 1.0) return null;
        final iu = raw.clamp(0.0, 1.0);
        final iIn = Curves.easeOutSine.transform((iu / 0.26).clamp(0.0, 1.0));
        final iOut = 1.0 -
            Curves.easeInCubic.transform(((iu - 0.52) / 0.48).clamp(0.0, 1.0));
        final iFade = (iIn * iOut * fade).clamp(0.0, 1.0);
        if (iFade <= 0.01) return null;
        return (u: iu, fade: iFade);
      }

      switch (win.variant) {
        case 0:
          // Larger, staggered stars mixed with soft music notes & sparkle dots
          const count = 8;
          for (var i = 0; i < count; i++) {
            final angle = -math.pi * 1.04 +
                i * (math.pi * 1.14 / (count - 1)) +
                (rng.nextDouble() - 0.5) * 0.20;
            final distExtra = 0.22 + rng.nextDouble() * 0.20;
            final starBase = 7.0 + rng.nextDouble() * 4.2;
            final c = colors[(i + rng.nextInt(3)) % colors.length];
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final dist = size.width * (0.29 + distExtra * drift);
            final pos = center +
                Offset(
                  math.cos(angle) * dist,
                  math.sin(angle) * dist * 0.88 - drift * 10,
                );
            if (i == 2 || i == 6) {
              drawCampusFxNote(
                canvas,
                pos,
                8.2 + (i % 2) * 1.6,
                c.withValues(alpha: 0.60 * item.fade),
              );
            } else if (i == 4) {
              canvas.drawCircle(
                pos,
                4.2 + drift * 1.4,
                Paint()
                  ..color = c.withValues(alpha: 0.50 * item.fade)
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.6,
              );
            } else {
              drawCampusFxStar(
                canvas,
                pos,
                starBase * (0.86 + 0.22 * item.fade),
                Paint()..color = c.withValues(alpha: 0.64 * item.fade),
              );
            }
          }
        case 1:
          // Drifting varied petals interleaved with twinkling stars & bubbles
          const count = 8;
          for (var i = 0; i < count; i++) {
            final side = i.isEven ? -1.0 : 1.0;
            final spreadBase = 0.24 + rng.nextDouble() * 0.30;
            final yStart = -0.34 + rng.nextDouble() * 0.28;
            final yFall = 15 + rng.nextDouble() * 12;
            final rotSpeed = 1.4 + rng.nextDouble() * 1.0;
            final petalScale = 0.88 + rng.nextDouble() * 0.36;
            final c = colors[(i + 1) % colors.length];
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final pos = center +
                Offset(
                  side * size.width * spreadBase * drift +
                      math.sin(item.u * math.pi * 2 + i) * 4.5,
                  size.height * yStart + drift * yFall,
                );
            if (i == 1 || i == 5) {
              drawCampusFxStar(
                canvas,
                pos,
                6.8 + (i % 2) * 2.2,
                Paint()..color = c.withValues(alpha: 0.62 * item.fade),
              );
            } else if (i == 6) {
              drawCampusFxNote(
                canvas,
                pos,
                8.4,
                c.withValues(alpha: 0.56 * item.fade),
              );
            } else {
              canvas.save();
              canvas.translate(pos.dx, pos.dy);
              canvas.rotate(item.u * rotSpeed * side + i);
              canvas.drawOval(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: 13.0 * petalScale,
                  height: 6.6 * petalScale,
                ),
                Paint()..color = c.withValues(alpha: 0.60 * item.fade),
              );
              canvas.restore();
            }
          }
        case 2:
          // Layered bubbles mixed with bright stars & floating hearts
          const count = 8;
          for (var i = 0; i < count; i++) {
            final angle = -math.pi * 1.02 +
                i * (math.pi * 1.10 / (count - 1)) +
                (rng.nextDouble() - 0.5) * 0.22;
            final distExtra = 0.24 + rng.nextDouble() * 0.18;
            final rBase = 4.2 + rng.nextDouble() * 3.8;
            final c = colors[i % colors.length];
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final dist = size.width * (0.28 + distExtra * drift);
            final pos = center +
                Offset(
                  math.cos(angle) * dist,
                  math.sin(angle) * dist * 0.86 - drift * (11 + i * 1.4),
                );
            final r = rBase * (0.82 + 0.26 * drift);
            if (i == 1 || i == 6) {
              drawCampusFxStar(
                canvas,
                pos,
                7.2 + (i % 2) * 2.0,
                Paint()..color = c.withValues(alpha: 0.62 * item.fade),
              );
            } else if (i == 4) {
              drawCampusFxHeart(
                canvas,
                pos,
                6.2,
                Paint()..color = c.withValues(alpha: 0.58 * item.fade),
              );
            } else if (i == 2 || i == 5) {
              canvas.drawCircle(
                pos,
                r,
                Paint()
                  ..color = c.withValues(alpha: 0.52 * item.fade)
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.6,
              );
            } else {
              canvas.drawCircle(
                pos,
                r,
                Paint()..color = c.withValues(alpha: 0.48 * item.fade),
              );
            }
          }
        default:
          // Expanding ring + staggered larger music notes interleaved with stars & petals
          final ringT = Curves.easeOutCubic.transform(u);
          canvas.drawCircle(
            center,
            size.width * (0.34 + 0.25 * ringT),
            Paint()
              ..color =
                  colors[1].withValues(alpha: 0.26 * fade * (1 - ringT * 0.45))
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
          const count = 7;
          for (var i = 0; i < count; i++) {
            final item = stagger(i, count);
            if (item == null) continue;
            final drift = Curves.easeOutCubic.transform(item.u);
            final side = i.isEven ? -1.0 : 1.0;
            final spread = 0.28 + (i % 3) * 0.08 + 0.16 * drift;
            final yBase = -0.28 + (i % 4) * 0.11;
            final pos = center +
                Offset(
                  side * size.width * spread +
                      math.sin(item.u * math.pi * 1.6 + i) * 3.5,
                  size.height * yBase - drift * (13 + (i % 3) * 4),
                );
            final c = colors[(i + 1) % colors.length];
            if (i == 1 || i == 4) {
              drawCampusFxStar(
                canvas,
                pos,
                7.6 + (i % 2) * 2.2,
                Paint()..color = c.withValues(alpha: 0.64 * item.fade),
              );
            } else if (i == 5) {
              canvas.save();
              canvas.translate(pos.dx, pos.dy);
              canvas.rotate(item.u * 1.8 * side + i);
              canvas.drawOval(
                const Rect.fromLTWH(-6.4, -3.2, 12.8, 6.4),
                Paint()..color = c.withValues(alpha: 0.56 * item.fade),
              );
              canvas.restore();
            } else {
              drawCampusFxNote(
                canvas,
                pos,
                8.4 + (i % 3) * 1.4,
                c.withValues(alpha: 0.64 * item.fade),
              );
            }
          }
      }
    } finally {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PortraitIdleBackdropPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.tapActive != tapActive ||
      oldDelegate.tapSeed != tapSeed;
}

class _PortraitTapFxPainter extends CustomPainter {
  _PortraitTapFxPainter({
    required this.clock,
    required this.effect,
    required this.seed,
    required this.foreground,
    required this.look,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final _PortraitTapEffect effect;
  final int seed;
  final bool foreground;
  final CampusPortraitLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final easeIn = Curves.easeOutCubic.transform((t / 0.22).clamp(0.0, 1.0));
    final easeOut = 1.0 -
        Curves.easeInOutCubic.transform(((t - 0.28) / 0.72).clamp(0.0, 1.0));
    final fade = (easeIn * easeOut).clamp(0.0, 1.0);
    final bloom = Curves.easeOutCubic.transform(t);
    final rng = math.Random(seed * 7919 + 17);
    final center = Offset(size.width * 0.50, size.height * 0.36);

    if (effect == _PortraitTapEffect.angry) {
      if (!foreground) {
        final r = size.width * (0.34 + 0.12 * bloom);
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = const Color(0xfff4dfd9).withValues(alpha: fade * 0.94),
        );
        canvas.drawCircle(
          center,
          r * 1.16,
          Paint()
            ..color = const Color(0xffd5a398).withValues(alpha: fade * 0.90)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        return;
      }
      final markCenter = Offset(size.width * .78, size.height * .20 - t * 6);
      final pulse = 1.0 + math.sin(t * math.pi * 3) * 0.12;
      final markPaint = Paint()
        ..color = const Color(0xffd09388).withValues(alpha: fade * 0.96)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.save();
      canvas.translate(markCenter.dx, markCenter.dy);
      canvas.scale(pulse);
      const r = 6.2;
      for (var q = 0; q < 4; q++) {
        canvas.save();
        canvas.rotate(q * math.pi / 2 + math.pi / 4);
        final path = Path()
          ..moveTo(2.0, -r)
          ..quadraticBezierTo(2.0, -2.0, r, -2.0);
        canvas.drawPath(path, markPaint);
        canvas.restore();
      }
      canvas.restore();
      for (var i = 0; i < 2; i++) {
        final puffPos = Offset(
          size.width * (0.20 + i * 0.08) - t * (6 + i * 4),
          size.height * (0.24 - i * 0.06) - t * (14 + i * 5),
        );
        canvas.drawCircle(
          puffPos,
          (4.4 + i * 1.4) * (0.72 + 0.40 * bloom),
          Paint()
            ..color = const Color(0xfffff5f3).withValues(alpha: fade * 0.95),
        );
        canvas.drawCircle(
          puffPos,
          (4.4 + i * 1.4) * (0.72 + 0.40 * bloom),
          Paint()
            ..color = const Color(0xffdeafa4).withValues(alpha: fade * 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
      return;
    }

    final colors = campusCharacterFxTriad(look);
    final primary = colors[0];
    final accent = colors[1];

    if (!foreground) {
      final discR = size.width * (0.54 + 0.16 * bloom);
      final innerTint = Color.lerp(Colors.white, primary, 0.56)!;
      final edgeTint = Color.lerp(Colors.white, accent, 0.48)!;

      // Crisp-edged light pastel base disc (no Gaussian blur wash)
      canvas.drawCircle(
        center,
        discR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              innerTint.withValues(alpha: fade * 0.62),
              Color.lerp(innerTint, edgeTint, 0.55)!
                  .withValues(alpha: fade * 0.42),
              edgeTint.withValues(alpha: fade * 0.24),
            ],
            stops: const [0.0, 0.62, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: discR)),
      );
      canvas.drawCircle(
        center,
        discR,
        Paint()
          ..color = primary.withValues(alpha: fade * 0.58)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );

      // Distinct crisp-edged backdrop effect per tap interaction
      switch (effect) {
        case _PortraitTapEffect.bloom:
          final offsetC =
              center + Offset(size.width * 0.12, -size.height * 0.08);
          final secR = discR * (0.72 + 0.16 * bloom);
          canvas.drawCircle(
            offsetC,
            secR,
            Paint()
              ..color = Color.lerp(Colors.white, colors[2], 0.42)!
                  .withValues(alpha: fade * 0.28),
          );
          canvas.drawCircle(
            offsetC,
            secR,
            Paint()
              ..color = colors[2].withValues(alpha: fade * 0.44)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3,
          );
        case _PortraitTapEffect.orbit:
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(-0.28 + t * 0.35);
          final orbitRect = Rect.fromCenter(
            center: Offset.zero,
            width: discR * 2.38,
            height: discR * 1.18,
          );
          canvas.drawOval(
            orbitRect,
            Paint()
              ..color = accent.withValues(alpha: fade * 0.54)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
          for (var i = 0; i < 2; i++) {
            final a = t * math.pi * 2.2 + i * math.pi;
            final sat = Offset(
              math.cos(a) * discR * 1.19,
              math.sin(a) * discR * 0.59,
            );
            drawCampusFxStar(
              canvas,
              sat,
              5.4,
              Paint()
                ..color = colors[(i + 2) % colors.length]
                    .withValues(alpha: fade * 0.90),
            );
          }
          canvas.restore();
        case _PortraitTapEffect.sparkles:
          for (var i = 0; i < 8; i++) {
            final a = (i / 8) * math.pi * 2 + t * 0.22;
            final r1 = discR * 1.04;
            final r2 = discR * (1.18 + (i.isEven ? 0.14 : 0.06) * bloom);
            canvas.drawLine(
              center + Offset(math.cos(a) * r1, math.sin(a) * r1),
              center + Offset(math.cos(a) * r2, math.sin(a) * r2),
              Paint()
                ..color =
                    colors[i % colors.length].withValues(alpha: fade * 0.68)
                ..strokeWidth = i.isEven ? 2.0 : 1.4
                ..strokeCap = StrokeCap.round,
            );
          }
        case _PortraitTapEffect.hearts:
          canvas.drawCircle(
            center + const Offset(-3, -2),
            discR * (1.08 + 0.05 * bloom),
            Paint()
              ..color = colors[1].withValues(alpha: fade * 0.26)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2,
          );
        case _PortraitTapEffect.notes:
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: discR * 1.10),
            -math.pi * 0.85 + t * 0.35,
            math.pi * 0.65,
            false,
            Paint()
              ..color = colors[1].withValues(alpha: fade * 0.30)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3
              ..strokeCap = StrokeCap.round,
          );
        case _PortraitTapEffect.petals:
          for (var i = 0; i < 4; i++) {
            final a = (i / 4) * math.pi * 2 + 0.4 + t * 0.45;
            final p = center +
                Offset(math.cos(a) * discR * 0.96, math.sin(a) * discR * 0.96);
            canvas.save();
            canvas.translate(p.dx, p.dy);
            canvas.rotate(a + math.pi / 4);
            final petalTint = Color.lerp(
                Colors.white, colors[(i + 1) % colors.length], 0.48)!;
            canvas.drawOval(
              const Rect.fromLTWH(-9, -4.5, 18, 9),
              Paint()..color = petalTint.withValues(alpha: fade * 0.56),
            );
            canvas.drawOval(
              const Rect.fromLTWH(-9, -4.5, 18, 9),
              Paint()
                ..color = colors[(i + 1) % colors.length]
                    .withValues(alpha: fade * 0.46)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.1,
            );
            canvas.restore();
          }
        case _PortraitTapEffect.angry:
          break;
      }

      final orbCount =
          (effect == _PortraitTapEffect.orbit ? 6 : 4) + rng.nextInt(3);
      for (var i = 0; i < orbCount; i++) {
        final angle = -math.pi * 1.02 +
            (math.pi * 1.32) * (i / math.max(1, orbCount - 1)) +
            (rng.nextDouble() - 0.5) * 0.34;
        final dist = size.width * (0.34 + rng.nextDouble() * 0.24) * bloom;
        final pos = center +
            Offset(
              math.cos(angle) * dist * (0.98 + rng.nextDouble() * 0.14),
              math.sin(angle) * dist * 0.88 - t * (8 + rng.nextDouble() * 6),
            );
        final radius = (4.2 + rng.nextDouble() * 3.2) * (0.78 + 0.28 * bloom);
        final c = colors[(i + rng.nextInt(3)) % colors.length];
        if (rng.nextBool() || effect == _PortraitTapEffect.bloom) {
          canvas.drawCircle(
            pos,
            radius,
            Paint()..color = c.withValues(alpha: fade * 0.64),
          );
        } else {
          canvas.drawCircle(
            pos,
            radius * 0.90,
            Paint()
              ..color = c.withValues(alpha: fade * 0.62)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      }
      return;
    }

    final count = 3 + rng.nextInt(3);
    switch (effect) {
      case _PortraitTapEffect.hearts:
        final heart =
            campusCharacterFxShade(look).withSaturation(.56).withLightness(.66);
        for (var i = 0; i < count; i++) {
          final sway = math.sin(t * math.pi * 2 + i * 1.5 + rng.nextDouble()) *
              (3.5 + rng.nextDouble() * 2.5);
          final pos = Offset(
            size.width * (0.18 + rng.nextDouble() * 0.64) + sway,
            size.height * (0.16 + rng.nextDouble() * 0.14) -
                t * (14 + rng.nextDouble() * 10),
          );
          drawCampusFxHeart(
            canvas,
            pos,
            (4.4 + rng.nextDouble() * 2.2) * (0.78 + 0.30 * easeIn),
            Paint()..color = campusFxTone(heart, i, opacity: fade * .88),
          );
        }
      case _PortraitTapEffect.notes:
        final noteCount = math.min(2, count);
        for (var i = 0; i < noteCount; i++) {
          final sway = math.sin(t * math.pi * 1.8 + i * 1.8) * 2.8;
          final pos = Offset(
            size.width * (0.24 + i * 0.48 + (rng.nextDouble() - 0.5) * 0.08) +
                sway,
            size.height * (0.16 + rng.nextDouble() * 0.14) -
                t * (13 + rng.nextDouble() * 7),
          );
          final c = colors[(i + rng.nextInt(2)) % colors.length];
          drawCampusFxNote(
            canvas,
            pos,
            5.4 + rng.nextDouble() * 1.4,
            c.withValues(alpha: fade * 0.56),
          );
        }
      case _PortraitTapEffect.sparkles:
        for (var i = 0; i < count + 1; i++) {
          final angle = -math.pi * 0.92 +
              i * (math.pi * 0.84 / math.max(1, count)) +
              (rng.nextDouble() - 0.5) * 0.28;
          final dist = size.width * (0.28 + rng.nextDouble() * 0.14) * bloom;
          final pos = center +
              Offset(math.cos(angle) * dist,
                  math.sin(angle) * dist * 0.85 - t * 9);
          final twinkle = 0.76 + 0.28 * math.sin(t * math.pi * 4 + i);
          final c = colors[(i + rng.nextInt(2)) % colors.length];
          drawCampusFxStar(
            canvas,
            pos,
            (4.0 + rng.nextDouble() * 2.4) * twinkle,
            Paint()..color = c.withValues(alpha: fade * 0.86),
          );
        }
      case _PortraitTapEffect.petals:
        for (var i = 0; i < count + 1; i++) {
          final drift = math.sin(t * math.pi * 2 + i * 1.2) *
              (5.5 + rng.nextDouble() * 3.5);
          final pos = Offset(
            size.width * (0.14 + rng.nextDouble() * 0.72) + drift,
            size.height * (0.10 + rng.nextDouble() * 0.12) +
                t * (14 + rng.nextDouble() * 10),
          );
          final c = colors[(i + rng.nextInt(2)) % colors.length];
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(t * (1.8 + rng.nextDouble() * 1.4) + i);
          canvas.drawOval(
            const Rect.fromLTWH(-4.2, -2.4, 8.4, 4.8),
            Paint()..color = c.withValues(alpha: fade * 0.84),
          );
          canvas.restore();
        }
      case _PortraitTapEffect.bloom:
      case _PortraitTapEffect.orbit:
      case _PortraitTapEffect.angry:
        for (var i = 0; i < count + 1; i++) {
          final side = (i + rng.nextInt(2)).isEven ? -1.0 : 1.0;
          final pos = Offset(
            size.width *
                (0.50 + side * (0.22 + rng.nextDouble() * 0.14 + 0.06 * bloom)),
            size.height * (0.12 + rng.nextDouble() * 0.18) -
                t * (10 + rng.nextDouble() * 7),
          );
          final r = (2.8 + rng.nextDouble() * 1.8) * (0.85 + 0.18 * (1 - t));
          final c = colors[(i + rng.nextInt(2)) % colors.length];
          if (rng.nextBool()) {
            drawCampusFxStar(
              canvas,
              pos,
              r * 1.45,
              Paint()..color = c.withValues(alpha: fade * 0.86),
            );
          } else {
            canvas.drawCircle(
              pos,
              r,
              Paint()..color = c.withValues(alpha: fade * 0.82),
            );
          }
        }
    }
  }

  @override
  bool shouldRepaint(covariant _PortraitTapFxPainter old) =>
      old.effect != effect ||
      old.seed != seed ||
      old.clock != clock ||
      old.foreground != foreground ||
      old.look != look;
}

/// Tasteful stationery / campus-ID editorial backdrop for `CampusHomeProfile`:
/// subtle ruled notebook lines, upper dot-matrix accent, luminous multi-tone
/// geometric arcs framing the portrait, and bright + deep-saturated star/diamond
/// ornaments in the character's palette.
