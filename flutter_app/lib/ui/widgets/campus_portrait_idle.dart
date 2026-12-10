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

enum _PortraitTapEffect { happy, angry }

class _CampusHalfPortraitState extends State<CampusHalfPortrait>
    with TickerProviderStateMixin {
  static const _greetingEndMs = 3000;
  static const _idleDuration =
      Duration(milliseconds: 4 * campusPortraitIdleCycleMs);
  late final _clock = AnimationController(
    vsync: this,
    duration: _idleDuration,
    animationBehavior: AnimationBehavior.preserve,
  )
    ..addListener(_handleTick);
  late final _fxClock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _animated = false;
  bool _exporting = false;
  int? _exportFxSeed;
  CampusPortraitFrame? _displayed;
  final _idleCycle = CampusPortraitIdleCycle();
  var _assetPose = CampusPortraitAssetPose.original;
  int _accumulatedIdleMs = 0;

  int get _idleElapsedMs =>
      _accumulatedIdleMs +
      (_clock.isAnimating
          ? (_clock.lastElapsedDuration?.inMilliseconds ?? 0)
          : 0);

  static const _happyTapHold = Duration(milliseconds: 1500);
  static const _angryTapHold = Duration(milliseconds: 2200);

  final List<DateTime> _recentTaps = [];
  CampusPortraitFrame? _tapFrame;
  _PortraitTapEffect? _tapEffect;
  int _tapSeed = 0;
  Timer? _tapResetTimer;

  bool get _isStaticCustomPortrait => widget.appearance.hasCustomPortrait;

  void _handlePortraitTap() {
    final now = DateTime.now();
    _recentTaps.removeWhere((t) => now.difference(t).inMilliseconds > 4200);
    _recentTaps.add(now);
    final look = widget.appearance.look;
    final rng = math.Random(++_tapSeed ^ now.microsecondsSinceEpoch);
    final angry = _recentTaps.length >= 5;
    final nextEffect =
        angry ? _PortraitTapEffect.angry : _PortraitTapEffect.happy;
    CampusAudio.feedbackForHeadPat(angry: angry);
    _tapResetTimer?.cancel();
    final hold = angry ? _angryTapHold : _happyTapHold;
    if (_isStaticCustomPortrait) {
      setState(() {
        _tapFrame = null;
        _tapEffect = nextEffect;
      });
      if (_animated) {
        _fxClock
          ..duration = hold
          ..forward(from: 0);
      }
      _tapResetTimer = Timer(hold, () {
        if (!mounted) return;
        setState(() {
          _tapEffect = null;
        });
      });
      return;
    }
    final CampusPortraitFrame nextFrame;
    if (angry) {
      final annoyedPool = [
        look.frameFor(CampusExpression.angry),
        look.frameFor(CampusExpression.angryTalk),
        look.frameFor(CampusExpression.sad),
      ];
      nextFrame = annoyedPool[rng.nextInt(annoyedPool.length)];
    } else {
      final happyPool =
          look.happyPortraitFrames.where((f) => f != _displayed).toList();
      nextFrame = happyPool.isEmpty
          ? look.welcomeSmileFrame
          : happyPool[rng.nextInt(happyPool.length)];
    }
    setState(() {
      _tapFrame = nextFrame;
      _tapEffect = nextEffect;
      _displayed = nextFrame;
    });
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
    if (!_animated || _exporting) {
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
    if (_isStaticCustomPortrait || _tapFrame != null) return;
    final previousPose = _assetPose;
    final next = _computeFrame();
    if (next != _displayed || previousPose != _assetPose) {
      setState(() => _displayed = next);
    }
  }

  void _precacheIdleFrames() {
    if (widget.appearance.hasCustomPortrait) return;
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
    final exporting = CampusExportScope.isExporting(context);
    if (exporting && !_exporting) {
      _exportFxSeed = math.Random().nextInt(1 << 20) + 1;
    } else if (!exporting) {
      _exportFxSeed = null;
    }
    _exporting = exporting;
    _animated = TickerMode.of(context);
    if (_animated && !exporting && !_clock.isAnimating) {
      _precacheIdleFrames();
      _clock.repeat();
    } else if (!_animated || exporting) {
      if (_clock.isAnimating) {
        _accumulatedIdleMs += _clock.lastElapsedDuration?.inMilliseconds ?? 0;
        _clock.stop();
        _fxClock.reset();
      }
      _tapResetTimer?.cancel();
      _tapResetTimer = null;
      _tapFrame = null;
      _tapEffect = null;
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
      _tapResetTimer = null;
      _tapFrame = null;
      _tapEffect = null;
      _recentTaps.clear();
      _accumulatedIdleMs = 0;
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
    if (!_animated || _exporting || _isStaticCustomPortrait) {
      return Matrix4.identity();
    }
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
              : _tapEffect == _PortraitTapEffect.happy &&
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
          if (_animated || _exporting)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  key: const ValueKey('campus-portrait-idle-fx'),
                  painter: _PortraitIdleBackdropPainter(
                    clock: _clock,
                    tapClock: _fxClock,
                    tapActive: _tapEffect == _PortraitTapEffect.happy,
                    tapSeed: _tapSeed,
                    look: look,
                    appearance: widget.appearance,
                    exportFxSeed: _exporting ? _exportFxSeed : null,
                  ),
                ),
              ),
            ),
          if (_isStaticCustomPortrait)
            KeyedSubtree(
              key: const ValueKey('campus-portrait-static-custom'),
              child: sprite(activeFrame),
            )
          else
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
                  ),
                ),
              ),
            ),
          if (widget.interactive)
            _isStaticCustomPortrait
                ? Positioned.fill(
                    child: GestureDetector(
                      key: widget.hitKey,
                      behavior: HitTestBehavior.opaque,
                      onTap: _handlePortraitTap,
                    ),
                  )
                : Positioned(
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

