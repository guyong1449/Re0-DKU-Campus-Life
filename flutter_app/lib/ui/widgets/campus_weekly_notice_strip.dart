import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'campus_weekly_notice_content.dart';

Widget buildCampusWeekNoticeStrip({
  required Key key,
  required String label,
  required List<CampusWeekNoticeLine> lines,
  required VoidCallback onFinished,
  VoidCallback? onDismiss,
}) =>
    _NoticeStrip(
      key: key,
      label: label,
      lines: lines,
      onFinished: onFinished,
      onDismiss: onDismiss,
    );

class _NoticeStrip extends StatefulWidget {
  const _NoticeStrip({
    super.key,
    required this.label,
    required this.lines,
    required this.onFinished,
    this.onDismiss,
  });

  final String label;
  final List<CampusWeekNoticeLine> lines;
  final VoidCallback onFinished;
  final VoidCallback? onDismiss;

  @override
  State<_NoticeStrip> createState() => _NoticeStripState();
}

class _NoticeStripState extends State<_NoticeStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  late final Animation<double> _visibility;
  late final Animation<double> _pop;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final isNextWeekSlide = widget.label == 'campus-next-week-strip';
    final extraLines = widget.lines.length - 1;
    _clock = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: switch (widget.label) {
          'campus-next-week-strip' => 3400,
          'achievement-unlock-strip' || 'item-drop-strip' => 2040 + extraLines * 510,
          _ => 3400 + extraLines * 850,
        },
      ),
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onFinished();
      });
    _visibility = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 78),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 12),
    ]).animate(_clock);
    _pop = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: .72, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 10,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 8),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 82),
    ]).animate(_clock);
    _slide = isNextWeekSlide
        ? TweenSequence<Offset>([
            TweenSequenceItem(
              tween: Tween(begin: const Offset(1.08, 0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
              weight: 18,
            ),
            TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 64),
            TweenSequenceItem(
              tween: Tween(begin: Offset.zero, end: const Offset(-1.08, 0))
                  .chain(CurveTween(curve: Curves.easeInCubic)),
              weight: 18,
            ),
          ]).animate(_clock)
        : TweenSequence<Offset>([
            TweenSequenceItem(
              tween: Tween(begin: const Offset(0, -.32), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeOutBack)),
              weight: 14,
            ),
            TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 75),
            TweenSequenceItem(
              tween: Tween(begin: Offset.zero, end: const Offset(0, -.18)),
              weight: 11,
            ),
          ]).animate(_clock);
    _clock.forward();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCelebration = widget.label == 'weekly-rewards-strip' ||
        widget.label == 'achievement-unlock-strip' || widget.label == 'item-drop-strip';
    final isAchievementBar = isCelebration ||
        widget.label == 'campus-daily-events-banner';
    final barAccent =
        widget.lines.isEmpty ? energyAccent : widget.lines.first.color;
    final content = buildCampusWeekNoticeContent(
      context,
      label: widget.label,
      lines: widget.lines,
      onFinished: widget.onDismiss ?? widget.onFinished,
      isCelebration: isCelebration,
      isAchievementBar: isAchievementBar,
      barAccent: barAccent,
      pop: _pop,
    );
    return SizeTransition(
      sizeFactor: _visibility,
      axisAlignment: -1,
      child: FadeTransition(
        key: const ValueKey('campus-notice-fade'),
        opacity: _visibility,
        child: SlideTransition(
          position: _slide,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              content,
              if (isCelebration)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _AchievementSheenPainter(_clock, barAccent),
                        ),
                      ),
                    ),
                  ),
                ),
              if (isCelebration)
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        key: const ValueKey('weekly-celebration-confetti'),
                        painter: _WeeklyConfetti(_clock),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementSheenPainter extends CustomPainter {
  _AchievementSheenPainter(this.clock, this.accent) : super(repaint: clock);

  final Animation<double> clock;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final t = (clock.value / 0.34).clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final sweepX = -size.width * 0.35 +
        (size.width * 1.70) * Curves.easeOutCubic.transform(t);
    final fade = math.sin(t * math.pi);
    final bandWidth = size.width * 0.16;
    final rect = Rect.fromLTWH(
        sweepX - bandWidth / 2, -10, bandWidth, size.height + 20);
    final paint = Paint()
      ..color = Color.lerp(Colors.white, accent, 0.20)!
          .withValues(alpha: fade * 0.36);
    canvas.save();
    canvas.skew(-0.28, 0);
    canvas.drawRect(rect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AchievementSheenPainter oldDelegate) =>
      oldDelegate.clock != clock || oldDelegate.accent != accent;
}

class _WeeklyConfetti extends CustomPainter {
  _WeeklyConfetti(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = (clock.value / .62).clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final rng = math.Random(187);
    final paint = Paint();
    const palette = [
      Color(0xffffd166),
      Color(0xffff6b8b),
      Color(0xff4cd3a5),
      Color(0xff56b4fc),
      Color(0xffb692ff),
      Color(0xffff9f43),
    ];
    final fade = (1.0 - Curves.easeInCubic.transform(t)).clamp(0.0, 1.0);
    for (var i = 0; i < 34; i++) {
      final originX = i % 3 == 0
          ? 14.0
          : i % 3 == 1
              ? size.width - 14.0
              : size.width * (0.25 + rng.nextDouble() * 0.50);
      final vx = i % 3 == 0
          ? (rng.nextDouble() * 0.36 + 0.04) * size.width
          : i % 3 == 1
              ? -(rng.nextDouble() * 0.36 + 0.04) * size.width
              : (rng.nextDouble() - 0.5) * size.width * 0.44;
      final rise = rng.nextDouble() * 34 + 18;
      final x = originX + vx * Curves.easeOutCubic.transform(t);
      final y = size.height * .36 - math.sin(math.pi * t) * rise + 48 * t * t;
      paint.color = palette[i % palette.length].withValues(alpha: fade * 0.96);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * .77 + t * math.pi * 2.6);
      final shape = i % 3;
      if (shape == 0) {
        // Crisp 4-point star
        final r = 4.2 + (i % 2) * 1.6;
        final star = Path()
          ..moveTo(0, -r)
          ..quadraticBezierTo(0, 0, r, 0)
          ..quadraticBezierTo(0, 0, 0, r)
          ..quadraticBezierTo(0, 0, -r, 0)
          ..quadraticBezierTo(0, 0, 0, -r)
          ..close();
        canvas.drawPath(star, paint);
      } else if (shape == 1) {
        // Solid confetti ribbon
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 4.0, height: 8.5),
            const Radius.circular(1.5),
          ),
          paint,
        );
      } else {
        // Bright celebratory dot
        canvas.drawCircle(Offset.zero, 2.8 + (i % 2) * 1.0, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyConfetti oldDelegate) =>
      oldDelegate.clock != clock;
}
