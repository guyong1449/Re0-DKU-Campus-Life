import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_character_fx_palette.dart';
import 'campus_portrait.dart';
import 'campus_event_scene.dart' show CampusMiniWalk;

class CampusHomeProfile extends StatelessWidget {
  const CampusHomeProfile({
    super.key,
    required this.run,
    required this.catalog,
    required this.name,
    required this.appearance,
    this.onEdit,
    this.onEditCourses,
    this.activityRoute,
  });

  final CampusRun run;
  final GameCatalog? catalog;
  final String? activityRoute;
  final String name;
  final CampusAppearance appearance;
  final VoidCallback? onEdit;
  final VoidCallback? onEditCourses;

  @override
  Widget build(BuildContext context) {
    final state = run;
    final inGame = activityRoute != null;
    final chineseLabels = context.isChinese;
    final session = state.sessionIndex;
    final year = state.campusActivityYear;
    final fall = state.campusActivityFall;
    final yearZh = const ['一', '二', '三'][year - 1];
    final courses = state.enrolledCourseIds.toSet();
    final week = state.totalWeekPlayed;
    final gpa = catalog == null ? null : campusGpa(catalog!, state);
    final credits = formatCourseCredits(selectedCourseCredits(courses));

    final triad = campusCharacterFxTriad(appearance.look);
    final charColor = triad.first;
    final charSecondary = triad[1];
    final charTertiary = triad.length > 2 ? triad[2] : charSecondary;
    final charHighlight = triad.length > 3 ? triad[3] : charSecondary;
    final charAccent = Color.lerp(charColor, gameInk, 0.22)!;
    const progressStyle = TextStyle(
      fontSize: 12.5,
      color: gameInk,
      fontWeight: FontWeight.w500,
    );
    return Card(
      key: ValueKey(inGame
          ? 'campus-avatar-status-summary'
          : 'campus-home-character-profile'),
      color: surfacePanel,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Color.lerp(cardLine, charColor, 0.32)!),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: charColor, width: 3.5),
          ),
        ),
        child: LayoutBuilder(builder: (context, constraints) {
        final portraitSize = inGame
            ? (constraints.maxWidth * .36).clamp(0.0, 150.0)
            : (constraints.maxWidth * .38).clamp(108.0, 170.0);
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _HomeProfileEditorialBackdrop(
                    primary: charColor,
                    secondary: charSecondary,
                    tertiary: charTertiary,
                    highlight: charHighlight,
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(
                              name.trim().isEmpty ? 'Alex' : name.trim(),
                              key: inGame
                                  ? const ValueKey('campus-status-summary')
                                  : null,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: campusHeading.copyWith(fontSize: 19),
                            ),
                          ),
                          if (onEdit != null)
                            IconButton(
                              key: ValueKey(inGame
                                  ? 'campus-status-edit-profile'
                                  : 'campus-home-edit-profile'),
                              tooltip:
                                  chineseLabels ? '编辑人物档案' : 'Edit profile',
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              constraints: const BoxConstraints(
                                  minWidth: 30, minHeight: 30),
                              visualDensity: VisualDensity.compact,
                              iconSize: 15,
                              onPressed: onEdit,
                              icon: Icon(Icons.edit_outlined,
                                  color: charAccent),
                            ),
                        ]),
                        Container(
                          width: 72,
                          height: 1.5,
                          margin: const EdgeInsets.only(top: 2, bottom: 7),
                          decoration: BoxDecoration(
                            color: charColor.withValues(alpha: 0.36),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        if (inGame) ...[
                          Text(
                            chineseLabels
                                ? majorPack(state.majorId).nameZh
                                : majorPack(state.majorId).nameEn,
                            key: const ValueKey('campus-status-major'),
                            style: const TextStyle(
                                color: gameInk, fontSize: 12.5,
                                fontWeight: FontWeight.w800, height: 1.25),
                          ),
                          const SizedBox(height: 4),
                          Text(activityRoute!,
                            key: const ValueKey('campus-status-route'),
                            style: const TextStyle(
                                color: softInk, fontSize: 11.5),
                          ),
                        ] else ...[
                          Text(
                            context.choose(
                              'Year $year · ${fall ? 'Fall' : 'Spring'} · S$session',
                              '大$yearZh · ${fall ? '秋季' : '春季'} · S$session',
                            ),
                            style: progressStyle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Week $week · GPA ${gpa?.toStringAsFixed(2) ?? '—'}',
                            style: progressStyle,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsetsDirectional.only(end: 6),
                            decoration: BoxDecoration(
                              color: charColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              chineseLabels
                                  ? '在读课程 · $credits 学分'
                                  : 'Current courses · $credits cr',
                              key: ValueKey(inGame
                                  ? 'campus-status-courses'
                                  : 'campus-home-course-heading'),
                              style: TextStyle(
                                color: charAccent,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          if (onEditCourses != null)
                            IconButton(
                              key: ValueKey(inGame
                                  ? 'campus-status-edit-courses'
                                  : 'campus-home-edit-courses'),
                              enableFeedback: false,
                              tooltip:
                                  chineseLabels ? '编辑在读课程' : 'Edit courses',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                  width: 26, height: 26),
                              visualDensity: VisualDensity.compact,
                              iconSize: 14,
                              onPressed: onEditCourses,
                              icon: Icon(Icons.edit_outlined,
                                  color: charAccent),
                            ),
                        ]),
                        const SizedBox(height: 4),
                        if (courses.isEmpty)
                          Text(chineseLabels
                              ? '还没有选课'
                              : 'No courses selected yet'),
                        if (courses.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 3,
                            children: [
                              for (final id in courses)
                                Text(
                                  courseCode(id),
                                  key: ValueKey('home-course-$id'),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color.lerp(charColor, gameInk, 0.50)!,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    clipBehavior: Clip.none,
                    children: [
                      CampusHalfPortrait(
                        key: inGame ? const ValueKey('campus-status-portrait') : null,
                        size: portraitSize,
                        appearance: appearance,
                      ),
                      if (!inGame) PositionedDirectional(
                        start: -56,
                        top: 24,
                        child: IgnorePointer(
                          child: CampusMiniWalk(
                            key: const ValueKey('campus-home-profile-sprite'),
                            appearance: appearance,
                            cue: state.seed,
                            portraitMode: true,
                            triangularRoam: true,
                            roamWidth: 68,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      }),
      ),
    );
  }
}

class CampusHalfPortrait extends StatefulWidget {
  const CampusHalfPortrait({
    super.key,
    required this.size,
    required this.appearance,
    this.headshot = false,
  });

  final double size;
  final CampusAppearance appearance;
  final bool headshot;

  @override
  State<CampusHalfPortrait> createState() => _CampusHalfPortraitState();
}

enum _PortraitTapEffect { bloom, hearts, notes, sparkles, orbit, petals, angry }

class _CampusHalfPortraitState extends State<CampusHalfPortrait>
    with TickerProviderStateMixin {
  static const _blinkCycleMs = 17200;
  static const _blinkStarts = [2500, 5000, 10200, 14900];
  static const _expressionBlinkIndex = 1;
  static const _greetingEndMs = 3000;
  static const _idleDuration = Duration(milliseconds: 4 * _blinkCycleMs);
  late final _clock = AnimationController(vsync: this, duration: _idleDuration)
    ..addListener(_handleTick);
  late final _fxClock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  bool _animated = false;
  CampusPortraitFrame? _displayed;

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
      final happyPool = {
        look.welcomeSmileFrame,
        look.frameFor(CampusExpression.smile),
        look.frameFor(CampusExpression.surprised),
        ...look.idleExpressionFrames,
      }.where((f) => f != look.idleBlinkFrame && f != _displayed).toList(growable: false);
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
    _fxClock.forward(from: 0);
    _tapResetTimer = Timer(Duration(milliseconds: angry ? 2200 : 1500), () {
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
    final ms = _animated ? _clock.value * _idleDuration.inMilliseconds : 0.0;
    final cycle = ms ~/ _blinkCycleMs;
    final cycleTime = ms % _blinkCycleMs;
    final elapsed = _clock.lastElapsedDuration?.inMilliseconds ?? 0;
    final freshVisit = _animated && elapsed < _blinkCycleMs;
    final isGreeting = !widget.headshot &&
        widget.appearance.idleFaceFrame == null &&
        (!_animated || freshVisit && elapsed < _greetingEndMs);
    final isBlinking = _animated &&
        _blinkStarts.any((start) {
          if (freshVisit && start == _blinkStarts.first) {
            return elapsed >= _greetingEndMs - 120 && elapsed < _greetingEndMs;
          }
          return cycleTime >= start + 18 && cycleTime < start + 122;
        });

    final normal = widget.appearance.preferredIdleFace;
    final expressionStart = _blinkStarts[_expressionBlinkIndex] + 48;
    final isVariation = _animated &&
        !isBlinking &&
        !look.isClosedEyeFrame(normal) &&
        cycleTime >= expressionStart &&
        cycleTime < expressionStart + 1710;
    final frames = isVariation
        ? {
            ...look.idleExpressionFrames,
            look.welcomeSmileFrame,
          }
            .where((frame) => frame != normal && frame != look.idleBlinkFrame)
            .toList(growable: false)
        : const <CampusPortraitFrame>[];
    final current = isGreeting
        ? look.welcomeSmileFrame
        : frames.isEmpty
            ? normal
            : frames[cycle % frames.length];
    if (!isBlinking) return current;
    final blinkPartner = look.idleBlinkPartner(current);
    if (blinkPartner != null) return blinkPartner;
    final fallbackPool = <CampusPortraitFrame>{
      look.openSmileFrame,
      look.openLaughFrame,
      look.welcomeSmileFrame,
      ...look.idleExpressionFrames,
    }.where((frame) => frame != current).toList(growable: false);
    if (fallbackPool.isEmpty) return look.welcomeSmileFrame;
    return fallbackPool[cycle % fallbackPool.length];
  }

  double? _autoExpressionProgress() {
    if (!_animated) return null;
    final ms = _clock.value * _idleDuration.inMilliseconds;
    final cycleTime = ms % _blinkCycleMs;
    final elapsed = _clock.lastElapsedDuration?.inMilliseconds ?? 0;
    final freshVisit = elapsed < _blinkCycleMs;
    if (freshVisit && elapsed < _greetingEndMs) {
      return (elapsed / _greetingEndMs).clamp(0.0, 1.0);
    }
    final expressionStart = _blinkStarts[_expressionBlinkIndex] + 48;
    const expressionLen = 1710.0;
    if (cycleTime >= expressionStart &&
        cycleTime < expressionStart + expressionLen) {
      return ((cycleTime - expressionStart) / expressionLen).clamp(0.0, 1.0);
    }
    return null;
  }

  void _handleTick() {
    if (_tapFrame != null) return;
    final next = _computeFrame();
    if (next != _displayed) {
      setState(() => _displayed = next);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animated =
        TickerMode.of(context) && !MediaQuery.disableAnimationsOf(context);
    if (_animated && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!_animated && _clock.isAnimating) {
      _clock.stop();
      _clock.value = 0;
    }
    _displayed = _computeFrame();
  }

  @override
  void didUpdateWidget(CampusHalfPortrait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appearance != widget.appearance) {
      if (true) {
        _tapResetTimer?.cancel();
        _tapFrame = null;
        _tapEffect = null;
        if (_animated) {
          _clock
            ..reset()
            ..repeat();
        }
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

  @override
  Widget build(BuildContext context) {
    final look = widget.appearance.look;
    final size = widget.size;
    final totalHeight = widget.headshot ? size : size * 1.10;
    final activeFrame = _tapFrame ?? _displayed ?? _computeFrame();
    Widget sprite(CampusPortraitFrame frame) => CampusPortrait(
          size: size,
          resultHeight: totalHeight,
          appearance: widget.appearance,
          frame: frame,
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
          if (_animated || _tapEffect != null)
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
            builder: (context, child) {
              double skewX = 0.0;
              double breathScaleY = 1.0;

              if (_tapEffect != null) {
                final t = _fxClock.value;
                final active = t > 0 && t < 0.72;
                final u = active ? (t / 0.72).clamp(0.0, 1.0) : 0.0;
                final decay = active ? math.exp(-3.4 * u) : 0.0;
                final isAngry = _tapEffect == _PortraitTapEffect.angry;
                final dir = _tapSeed.isEven ? 1.0 : -1.0;
                skewX = active
                    ? math.sin(u * math.pi * (isAngry ? 4.0 : 2.5)) *
                        (isAngry ? 0.036 : 0.026) *
                        decay *
                        dir
                    : 0.0;
                breathScaleY = active
                    ? 1.0 +
                        math.sin(u * math.pi) *
                            (isAngry ? 0.012 : 0.020) *
                            decay
                    : 1.0;
              } else if (_animated) {
                final exprProgress = _autoExpressionProgress();
                if (exprProgress != null) {
                  final ms = _clock.value * _idleDuration.inMilliseconds;
                  final cycle = ms ~/ _blinkCycleMs;
                  final dir = cycle.isEven ? 1.0 : -1.0;
                  final envelope = math.sin(exprProgress * math.pi);
                  skewX = math.sin(exprProgress * math.pi * 1.5) *
                      0.018 *
                      envelope *
                      dir;
                  breathScaleY = 1.0 + 0.014 * envelope;
                }
              }

              final matrix = Matrix4.identity()
                ..setEntry(0, 1, skewX)
                ..scale(1.0, breathScaleY, 1.0);
              return Transform(
                alignment: Alignment.bottomCenter,
                transform: matrix,
                child: child,
              );
            },
            child: sprite(activeFrame),
          ),
          if (_tapEffect == _PortraitTapEffect.angry)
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
          Positioned(
            left: size * 0.24,
            top: totalHeight * (widget.headshot ? 0.26 : 0.14),
            width: size * 0.52,
            height: totalHeight * 0.44,
            child: GestureDetector(
              key: const ValueKey('campus-half-portrait-head-hit'),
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

  final Animation<double> clock;
  final Animation<double> tapClock;
  final bool tapActive;
  final int tapSeed;
  final CampusPortraitLook look;

  static const _cycleMs = 17200.0;
  static const _totalMs = 4 * _cycleMs;

  ({double progress, double fade, int variant, int seed})? _activeWindow(
      double ms) {
    final cycle = ms ~/ _cycleMs;
    final cycleTime = ms % _cycleMs;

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

    if (ms < _cycleMs) {
      final greeting = eval(ms, 0, 2800, 0, 0.92);
      if (greeting != null) return greeting;
    }
    return eval(cycleTime, 4800, 7400, 1, 1.0) ??
        eval(cycleTime, 11400, 14000, 2, 0.80);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    ({double progress, double fade, int variant, int seed})? win;
    if (tapActive) {
      final u = tapClock.value.clamp(0.0, 1.0);
      if (u > 0.0 && u < 1.0) {
        final easeIn = Curves.easeOutCubic.transform((u / 0.22).clamp(0.0, 1.0));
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
    win ??= _activeWindow(clock.value * _totalMs);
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
      Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height * 0.80),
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
      final start = total <= 1 ? 0.08 : 0.06 + (i / (total - 1)) * 0.24;
      const span = 0.64;
      final raw = (u - start) / span;
      if (raw <= 0.0 || raw >= 1.0) return null;
      final iu = raw.clamp(0.0, 1.0);
      final iIn = Curves.easeOutSine.transform((iu / 0.26).clamp(0.0, 1.0));
      final iOut =
          1.0 - Curves.easeInCubic.transform(((iu - 0.52) / 0.48).clamp(0.0, 1.0));
      final iFade = (iIn * iOut * fade).clamp(0.0, 1.0);
      if (iFade <= 0.01) return null;
      return (u: iu, fade: iFade);
    }

    switch (win.variant) {
      case 0:
        const count = 5;
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.02 +
              i * (math.pi * 1.10 / (count - 1)) +
              (rng.nextDouble() - 0.5) * 0.22;
          final distExtra = 0.24 + rng.nextDouble() * 0.16;
          final starBase = 5.4 + rng.nextDouble() * 3.0;
          final c = colors[(i + rng.nextInt(3)) % colors.length];
          final item = stagger(i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = size.width * (0.30 + distExtra * drift);
          final pos = center +
              Offset(
                math.cos(angle) * dist,
                math.sin(angle) * dist * 0.88 - drift * 8,
              );
          drawCampusFxStar(
            canvas,
            pos,
            starBase * (0.84 + 0.20 * item.fade),
            Paint()..color = c.withValues(alpha: 0.56 * item.fade),
          );
        }
      case 1:
        const count = 5;
        for (var i = 0; i < count; i++) {
          final side = i.isEven ? -1.0 : 1.0;
          final spreadBase = 0.24 + rng.nextDouble() * 0.28;
          final yStart = -0.32 + rng.nextDouble() * 0.24;
          final yFall = 14 + rng.nextDouble() * 10;
          final rotSpeed = 1.4 + rng.nextDouble() * 1.0;
          final c = colors[(i + 1) % colors.length];
          final item = stagger(i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final pos = center +
              Offset(
                side * size.width * spreadBase * drift +
                    math.sin(item.u * math.pi * 2 + i) * 4.0,
                size.height * yStart + drift * yFall,
              );
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(item.u * rotSpeed * side + i);
          canvas.drawOval(
            const Rect.fromLTWH(-5.2, -2.7, 10.4, 5.4),
            Paint()..color = c.withValues(alpha: 0.54 * item.fade),
          );
          canvas.restore();
        }
      case 2:
        const count = 5;
        for (var i = 0; i < count; i++) {
          final angle = -math.pi * 1.00 +
              i * (math.pi * 1.06 / (count - 1)) +
              (rng.nextDouble() - 0.5) * 0.24;
          final distExtra = 0.26 + rng.nextDouble() * 0.16;
          final rBase = 3.2 + rng.nextDouble() * 3.0;
          final c = colors[i % colors.length];
          final item = stagger(i, count);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final dist = size.width * (0.28 + distExtra * drift);
          final pos = center +
              Offset(
                math.cos(angle) * dist,
                math.sin(angle) * dist * 0.86 - drift * (10 + i * 1.4),
              );
          final r = rBase * (0.80 + 0.26 * drift);
          if (i == 2) {
            canvas.drawCircle(
              pos,
              r,
              Paint()
                ..color = c.withValues(alpha: 0.44 * item.fade)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.4,
            );
          } else {
            canvas.drawCircle(
              pos,
              r,
              Paint()..color = c.withValues(alpha: 0.42 * item.fade),
            );
          }
        }
      default:
        // Single subtle expanding ring (not multiple stacked thin rings)
        final ringT = Curves.easeOutCubic.transform(u);
        canvas.drawCircle(
          center,
          size.width * (0.34 + 0.24 * ringT),
          Paint()
            ..color = colors[1].withValues(alpha: 0.24 * fade * (1 - ringT * 0.45))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
        // Only 2 softly staggered music notes so it stays calm and uncluttered
        const noteCount = 2;
        for (var i = 0; i < noteCount; i++) {
          final item = stagger(i, noteCount);
          if (item == null) continue;
          final drift = Curves.easeOutCubic.transform(item.u);
          final side = i.isEven ? -1.0 : 1.0;
          final pos = center +
              Offset(
                side * size.width * (0.30 + 0.16 * drift) +
                    math.sin(item.u * math.pi * 1.5 + i) * 2.5,
                size.height * (-0.22 + i * 0.12) - drift * (12 + i * 3),
              );
          drawCampusFxNote(
            canvas,
            pos,
            6.4 + (i % 2) * 1.2,
            colors[(i + 1) % colors.length].withValues(alpha: 0.52 * item.fade),
          );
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
    final easeOut =
        1.0 - Curves.easeInOutCubic.transform(((t - 0.28) / 0.72).clamp(0.0, 1.0));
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
            ..color = const Color(0xfff4dfd9)
                .withValues(alpha: fade * 0.94),
        );
        canvas.drawCircle(
          center,
          r * 1.16,
          Paint()
            ..color = const Color(0xffd5a398)
                .withValues(alpha: fade * 0.90)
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
          Paint()..color = const Color(0xfffff5f3).withValues(alpha: fade * 0.95),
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
          final offsetC = center + Offset(size.width * 0.12, -size.height * 0.08);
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
              Paint()..color = colors[(i + 2) % colors.length].withValues(alpha: fade * 0.90),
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
                ..color = colors[i % colors.length].withValues(alpha: fade * 0.68)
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
            final p = center + Offset(math.cos(a) * discR * 0.96, math.sin(a) * discR * 0.96);
            canvas.save();
            canvas.translate(p.dx, p.dy);
            canvas.rotate(a + math.pi / 4);
            final petalTint = Color.lerp(Colors.white, colors[(i + 1) % colors.length], 0.48)!;
            canvas.drawOval(
              const Rect.fromLTWH(-9, -4.5, 18, 9),
              Paint()..color = petalTint.withValues(alpha: fade * 0.56),
            );
            canvas.drawOval(
              const Rect.fromLTWH(-9, -4.5, 18, 9),
              Paint()
                ..color = colors[(i + 1) % colors.length].withValues(alpha: fade * 0.46)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.1,
            );
            canvas.restore();
          }
        case _PortraitTapEffect.angry:
          break;
      }

      final orbCount = (effect == _PortraitTapEffect.orbit ? 6 : 4) + rng.nextInt(3);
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
        final heart = campusCharacterFxShade(look).withSaturation(.56).withLightness(.66);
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
            size.width * (0.24 + i * 0.48 + (rng.nextDouble() - 0.5) * 0.08) + sway,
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
              Offset(math.cos(angle) * dist, math.sin(angle) * dist * 0.85 - t * 9);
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
          final drift = math.sin(t * math.pi * 2 + i * 1.2) * (5.5 + rng.nextDouble() * 3.5);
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
            size.width * (0.50 + side * (0.22 + rng.nextDouble() * 0.14 + 0.06 * bloom)),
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
class _HomeProfileEditorialBackdrop extends CustomPainter {
  const _HomeProfileEditorialBackdrop({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.highlight,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final primaryHsl = HSLColor.fromColor(primary);
    final brightAccent = primaryHsl
        .withSaturation((primaryHsl.saturation + 0.14).clamp(0.58, 0.94))
        .withLightness((primaryHsl.lightness + 0.08).clamp(0.52, 0.72))
        .toColor();
    final deepAccent = primaryHsl
        .withSaturation((primaryHsl.saturation + 0.18).clamp(0.62, 0.94))
        .withLightness((primaryHsl.lightness - 0.18).clamp(0.28, 0.44))
        .toColor();

    // 1. Subtle ruled stationery lines across the left text column
    final rulePaint = Paint()
      ..color = brightAccent.withValues(alpha: 0.11)
      ..strokeWidth = 0.85;
    for (double y = 34; y < size.height - 14; y += 22) {
      canvas.drawLine(Offset(14, y), Offset(size.width * 0.56, y), rulePaint);
    }

    // 2. Multi-tone dot-matrix accent block in the upper-center with deep punctuations
    final dotOriginX = size.width * 0.42;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 5; col++) {
        final isDeepAccentDot =
            (row == 0 && col == 4) || (row == 2 && col == 2);
        final dotColor = isDeepAccentDot
            ? deepAccent.withValues(alpha: 0.56)
            : (row + col).isEven
                ? brightAccent.withValues(alpha: 0.28)
                : secondary.withValues(alpha: 0.26);
        canvas.drawCircle(
          Offset(dotOriginX + col * 8.5, 15.0 + row * 8.5),
          isDeepAccentDot ? 1.55 : 1.2,
          Paint()..color = dotColor,
        );
      }
    }

    // 3. Luminous multi-tone geometric arcs behind the right portrait area
    final arcCenter = Offset(size.width * 0.80, size.height * 0.56);
    final baseR = math.min(size.width * 0.30, size.height * 0.64);
    canvas.drawCircle(
      arcCenter,
      baseR * 0.88,
      Paint()..color = brightAccent.withValues(alpha: 0.11),
    );
    canvas.drawCircle(
      arcCenter,
      baseR * 1.02,
      Paint()
        ..color = brightAccent.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
    canvas.drawCircle(
      arcCenter + const Offset(-4, -3),
      baseR * 1.18,
      Paint()
        ..color = secondary.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawArc(
      Rect.fromCircle(center: arcCenter + const Offset(-2, -1), radius: baseR * 1.30),
      math.pi * 0.88,
      math.pi * 0.68,
      false,
      Paint()
        ..color = tertiary.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
    // Deep jewel node perched on the outer arc
    final arcNode = arcCenter +
        Offset(math.cos(math.pi * 1.14) * baseR * 1.18 - 4,
            math.sin(math.pi * 1.14) * baseR * 1.18 - 3);
    canvas.drawCircle(
      arcNode,
      2.3,
      Paint()..color = deepAccent.withValues(alpha: 0.72),
    );

    // 4. Bright + deep-saturated editorial 4-point stars, diamonds & micro-dots
    drawCampusFxStar(
      canvas,
      Offset(size.width * 0.56, 20),
      4.8,
      Paint()..color = brightAccent.withValues(alpha: 0.72),
    );
    drawCampusFxStar(
      canvas,
      Offset(size.width * 0.64, 14),
      3.0,
      Paint()..color = deepAccent.withValues(alpha: 0.78),
    );
    drawCampusFxStar(
      canvas,
      Offset(size.width * 0.50, 44),
      3.3,
      Paint()..color = highlight.withValues(alpha: 0.76),
    );
    void drawDiamond(Offset center, double d, Color color) {
      final path = Path()
        ..moveTo(center.dx, center.dy - d)
        ..lineTo(center.dx + d * 0.72, center.dy)
        ..lineTo(center.dx, center.dy + d)
        ..lineTo(center.dx - d * 0.72, center.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    drawDiamond(
      Offset(size.width * 0.61, 33),
      3.1,
      secondary.withValues(alpha: 0.66),
    );
    drawDiamond(
      Offset(size.width * 0.54, 34),
      2.2,
      tertiary.withValues(alpha: 0.64),
    );
    canvas.drawCircle(
      Offset(size.width * 0.66, 26),
      1.8,
      Paint()..color = deepAccent.withValues(alpha: 0.70),
    );

    // 5. Crisp editorial corner bracket at top-right in deep saturated accent
    final bracketPaint = Paint()
      ..color = deepAccent.withValues(alpha: 0.56)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final bx = size.width - 11;
    canvas.drawLine(Offset(bx - 13, 10), Offset(bx, 10), bracketPaint);
    canvas.drawLine(Offset(bx, 10), Offset(bx, 23), bracketPaint);
    canvas.drawCircle(
      Offset(bx - 5, 15),
      1.7,
      Paint()..color = tertiary.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _HomeProfileEditorialBackdrop old) =>
      old.primary != primary ||
      old.secondary != secondary ||
      old.tertiary != tertiary ||
      old.highlight != highlight;
}
