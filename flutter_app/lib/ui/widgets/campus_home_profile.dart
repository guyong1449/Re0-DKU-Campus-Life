import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';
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
  });

  final CampusRun run;
  final GameCatalog catalog;
  final String name;
  final CampusAppearance appearance;
  final VoidCallback? onEdit;
  final VoidCallback? onEditCourses;

  @override
  Widget build(BuildContext context) {
    final state = run;
    final session = state.sessionIndex;
    final year = state.campusActivityYear;
    final fall = state.campusActivityFall;
    final yearZh = const ['一', '二', '三'][year - 1];
    final courses = state.enrolledCourseIds.toSet();
    final week = state.totalWeekPlayed;
    final gpa = campusGpa(catalog, state);
    final credits = formatCourseCredits(selectedCourseCredits(courses));

    return Card(
      key: const ValueKey('campus-home-character-profile'),
      color: const Color(0xfff3eee2),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, constraints) {
        final portraitSize = (constraints.maxWidth * .39).clamp(108.0, 174.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 12, 6, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(
                          name.trim().isEmpty ? 'Alex' : name.trim(),
                          style: campusHeading.copyWith(fontSize: 19),
                        ),
                      ),
                      if (onEdit != null)
                        IconButton(
                          key: const ValueKey('campus-home-edit-profile'),
                          tooltip: context.choose('Edit profile', '编辑人物档案'),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 36),
                          visualDensity: VisualDensity.compact,
                          iconSize: 15,
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                    ]),
                    Text(context.choose(
                      'Year $year · ${fall ? 'Fall' : 'Spring'} · S$session',
                      '大$yearZh · ${fall ? '秋季' : '春季'} · S$session',
                    )),
                    const SizedBox(height: 6),
                    Text(context.choose(
                      'Week $week · GPA ${gpa?.toStringAsFixed(2) ?? '—'}',
                      '第 $week 周 · GPA ${gpa?.toStringAsFixed(2) ?? '—'}',
                    )),
                    const SizedBox(height: 6),
                    Row(children: [
                      Expanded(
                          child: Text(
                        context.choose('Current courses\n$credits credits',
                            '在读课程\n$credits 学分'),
                        key: const ValueKey('campus-home-course-heading'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      )),
                      if (onEditCourses != null)
                        IconButton(
                          key: const ValueKey('campus-home-edit-courses'),
                          tooltip: context.choose('Edit courses', '编辑在读课程'),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                              width: 28, height: 32),
                          iconSize: 15,
                          onPressed: onEditCourses,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                    ]),
                    if (courses.isEmpty)
                      Text(context.choose(
                        'No courses selected yet',
                        '还没有选课',
                      )),
                    if (courses.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 3,
                        children: [
                          for (final id in courses)
                            Text(courseCode(id),
                                key: ValueKey('home-course-$id'),
                                style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            Stack(
              alignment: AlignmentDirectional.bottomEnd,
              clipBehavior: Clip.none,
              children: [
                CampusHalfPortrait(size: portraitSize, appearance: appearance),
                PositionedDirectional(
                  start: -68,
                  bottom: 26,
                  child: IgnorePointer(
                    child: CampusMiniWalk(
                      key: const ValueKey('campus-home-profile-sprite'),
                      appearance: appearance,
                      cue: state.seed,
                      portraitMode: true,
                      roamWidth: (portraitSize * .95).clamp(112.0, 155.0),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class CampusHalfPortrait extends StatefulWidget {
  const CampusHalfPortrait(
      {super.key, required this.size, required this.appearance});

  final double size;
  final CampusAppearance appearance;

  @override
  State<CampusHalfPortrait> createState() => _CampusHalfPortraitState();
}

enum _PortraitTapEffect { stars, hearts, notes, sparkles, angry }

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
  ({CampusPortraitFrame frame, bool paintedLids})? _displayed;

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
        _PortraitTapEffect.stars,
        _PortraitTapEffect.hearts,
        _PortraitTapEffect.notes,
        _PortraitTapEffect.sparkles,
      ];
      nextEffect = happyEffects[rng.nextInt(happyEffects.length)];
      final happyPool = {
        look.welcomeSmileFrame,
        look.frameFor(CampusExpression.smile),
        look.frameFor(CampusExpression.surprised),
        ...look.idleExpressionFrames,
      }.where((f) => f != look.idleBlinkFrame).toList(growable: false);
      nextFrame = happyPool.isEmpty
          ? look.welcomeSmileFrame
          : happyPool[rng.nextInt(happyPool.length)];
    }
    _tapResetTimer?.cancel();
    setState(() {
      _tapFrame = nextFrame;
      _tapEffect = nextEffect;
      _displayed = (frame: nextFrame, paintedLids: false);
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

  ({CampusPortraitFrame frame, bool paintedLids}) _computeFrame() {
    final look = widget.appearance.look;
    final ms = _animated ? _clock.value * _idleDuration.inMilliseconds : 0.0;
    final cycle = ms ~/ _blinkCycleMs;
    final cycleTime = ms % _blinkCycleMs;
    final elapsed = _clock.lastElapsedDuration?.inMilliseconds ?? 0;
    final freshVisit = _animated && elapsed < _blinkCycleMs;
    final isGreeting = !_animated || freshVisit && elapsed < _greetingEndMs;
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
    final blinkFrame = look.idleBlinkFrame;
    if (!isBlinking) return (frame: current, paintedLids: false);
    if (blinkFrame != null) return (frame: blinkFrame, paintedLids: false);
    return (frame: current, paintedLids: true);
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
    final state = _tapFrame != null
        ? (frame: _tapFrame!, paintedLids: false)
        : (_displayed ?? _computeFrame());
    Widget sprite(CampusPortraitFrame frame) => CampusPortrait(
          size: size,
          resultHeight: size * 1.10,
          appearance: widget.appearance,
          frame: frame,
          resultFraming: true,
        );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _handlePortraitTap,
      child: SizedBox(
        key: const ValueKey('campus-half-portrait'),
        width: size,
        height: size * 1.10,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            sprite(state.frame),
            if (state.paintedLids)
              IgnorePointer(
                child: CustomPaint(
                  key: const ValueKey('campus-portrait-painted-blink'),
                  painter: _PortraitLids(look),
                ),
              ),
            if (_tapEffect case final effect?)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    key: const ValueKey('campus-portrait-tap-fx'),
                    painter: _PortraitTapFxPainter(
                      clock: _fxClock,
                      effect: effect,
                      seed: _tapSeed,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PortraitTapFxPainter extends CustomPainter {
  _PortraitTapFxPainter({
    required this.clock,
    required this.effect,
    required this.seed,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final _PortraitTapEffect effect;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final fade = t < 0.2 ? (t / 0.2) : (1.0 - ((t - 0.2) / 0.8)).clamp(0.0, 1.0);
    final rng = math.Random(seed * 7919 + 17);

    if (effect == _PortraitTapEffect.angry) {
      // Anime cross-vein anger mark at upper-right temple + dark steam puffs
      final markCenter = Offset(size.width * .78, size.height * .20 - t * 8);
      final pulse = 1.0 + math.sin(t * math.pi * 4) * 0.14;
      final markPaint = Paint()
        ..color = const Color(0xffc94040).withValues(alpha: fade)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.save();
      canvas.translate(markCenter.dx, markCenter.dy);
      canvas.scale(pulse);
      const r = 6.5;
      for (var q = 0; q < 4; q++) {
        canvas.save();
        canvas.rotate(q * math.pi / 2 + math.pi / 4);
        final path = Path()
          ..moveTo(2.2, -r)
          ..quadraticBezierTo(2.2, -2.2, r, -2.2);
        canvas.drawPath(path, markPaint);
        canvas.restore();
      }
      canvas.restore();

      // Steam puffs rising
      final puffPaint = Paint()
        ..color = const Color(0xff6b5b56).withValues(alpha: fade * 0.45);
      for (var i = 0; i < 4; i++) {
        final px = size.width * (0.24 + i * 0.18) + (rng.nextDouble() - 0.5) * 14;
        final py = size.height * 0.28 - t * (24 + i * 7);
        canvas.drawCircle(Offset(px, py), 4.5 + t * 5.0, puffPaint);
      }
      return;
    }

    const palette = [
      Color(0xffe6a932),
      Color(0xffd96b78),
      Color(0xff4da382),
      Color(0xff5b95c9),
      Color(0xff9b72c9),
    ];
    for (var i = 0; i < 7; i++) {
      final angle = -math.pi * (0.15 + 0.70 * (i / 6.0)) +
          (rng.nextDouble() - 0.5) * 0.25;
      final dist = (18 + rng.nextDouble() * 34) * Curves.easeOutCubic.transform(t);
      final cx = size.width * 0.5 + math.cos(angle) * dist * 1.15;
      final cy = size.height * 0.34 + math.sin(angle) * dist - t * 14;
      final color = palette[(seed + i) % palette.length].withValues(alpha: fade);
      final paint = Paint()..color = color;
      final s = (5.0 + (i % 3) * 1.8) * (0.75 + 0.35 * (1 - t));

      switch (effect) {
        case _PortraitTapEffect.stars:
          _drawStar(canvas, Offset(cx, cy), s, paint);
        case _PortraitTapEffect.hearts:
          _drawHeart(canvas, Offset(cx, cy), s * 1.15, paint);
        case _PortraitTapEffect.notes:
          _drawNote(canvas, Offset(cx, cy), s * 1.2, paint);
        case _PortraitTapEffect.sparkles:
          _drawSparkle(canvas, Offset(cx, cy), s * 1.25, paint);
        case _PortraitTapEffect.angry:
          break;
      }
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.7)
      ..cubicTo(c.dx - r * 1.2, c.dy - r * 0.1, c.dx - r * 0.6, c.dy - r * 1.0,
          c.dx, c.dy - r * 0.35)
      ..cubicTo(c.dx + r * 0.6, c.dy - r * 1.0, c.dx + r * 1.2, c.dy - r * 0.1,
          c.dx, c.dy + r * 0.7)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawNote(Canvas canvas, Offset c, double r, Paint paint) {
    canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 1.05, height: r * 0.8), paint);
    final stem = Paint()
      ..color = paint.color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        Offset(c.dx + r * 0.45, c.dy), Offset(c.dx + r * 0.45, c.dy - r * 1.7), stem);
    canvas.drawLine(Offset(c.dx + r * 0.45, c.dy - r * 1.7),
        Offset(c.dx + r * 1.15, c.dy - r * 1.3), stem);
  }

  @override
  bool shouldRepaint(covariant _PortraitTapFxPainter old) =>
      old.effect != effect || old.seed != seed || old.clock != clock;
}

/// In the two portrait sets without a closed-eyes drawing, a short eyelid
/// overlay sits on the original image without changing any source asset.
class _PortraitLids extends CustomPainter {
  const _PortraitLids(this.look);
  final CampusPortraitLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final factor = math.min(size.width * 1.60 / 520, size.height / 335);
    canvas.save();
    canvas.translate(
        (size.width - 520 * factor) / 2, size.height - 335 * factor);
    canvas.scale(factor);
    if (look == CampusPortraitLook.f04) {
      _lid(canvas, const Offset(245, 139), 11, 8, -.16, const Color(0xfffff1e8),
          const Color(0xffffdcd3), const Color(0xff714342));
      _lid(canvas, const Offset(300, 135), 10, 8, .14, const Color(0xfffff1e8),
          const Color(0xffffe4dc), const Color(0xff714342));
    } else {
      _lid(canvas, const Offset(184, 123), 10, 6, .26, const Color(0xfffcebe0),
          const Color(0xfffcefe5), const Color(0xff5b4740));
      _lid(canvas, const Offset(239, 140), 10, 7, .30, const Color(0xfffdecdf),
          const Color(0xffead4c8), const Color(0xff5b4740));
    }
    canvas.restore();
  }

  void _lid(Canvas canvas, Offset origin, double w, double h, double tilt,
      Color upper, Color lower, Color lash) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(tilt);
    final cover = Path()
      ..moveTo(-w, 0)
      ..quadraticBezierTo(0, -1.65 * h, w, -1)
      ..quadraticBezierTo(w * .7, h + 3, 0, h + 3)
      ..quadraticBezierTo(-w * .64, h + 3, -w, 0)
      ..close();
    canvas.drawPath(
        cover,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [upper, lower],
          ).createShader(Rect.fromLTRB(-w, -h, w, h + 3)));
    final line = Path()
      ..moveTo(-w + 1, 1)
      ..quadraticBezierTo(-1, h * .85, w - 1, 0);
    canvas.drawPath(
        line,
        Paint()
          ..color = lash
          ..strokeWidth = 1.65
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PortraitLids oldDelegate) => oldDelegate.look != look;
}
