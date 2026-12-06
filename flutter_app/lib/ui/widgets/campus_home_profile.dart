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
                  start: -48,
                  bottom: 0,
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

class _CampusHalfPortraitState extends State<CampusHalfPortrait>
    with SingleTickerProviderStateMixin {
  static const _blinkCycleMs = 17200;
  static const _blinkStarts = [2500, 5000, 10200, 14900];
  static const _expressionBlinkIndex = 1;
  static const _greetingEndMs = 3000;
  static const _idleDuration = Duration(milliseconds: 4 * _blinkCycleMs);
  late final _clock = AnimationController(vsync: this, duration: _idleDuration)
    ..addListener(_handleTick);
  bool _animated = false;
  ({CampusPortraitFrame frame, bool paintedLids})? _displayed;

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
    _clock
      ..removeListener(_handleTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.appearance.look;
    final size = widget.size;
    final state = _displayed ?? _computeFrame();
    Widget sprite(CampusPortraitFrame frame) => CampusPortrait(
          size: size,
          resultHeight: size * 1.10,
          appearance: widget.appearance,
          frame: frame,
          resultFraming: true,
        );
    return SizedBox(
      key: const ValueKey('campus-half-portrait'),
      width: size,
      height: size * 1.10,
      child: ClipRect(
        child: !state.paintedLids
            ? sprite(state.frame)
            : Stack(
                fit: StackFit.expand,
                children: [
                  sprite(state.frame),
                  IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey('campus-portrait-painted-blink'),
                      painter: _PortraitLids(look),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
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
