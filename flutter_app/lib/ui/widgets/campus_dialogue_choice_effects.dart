import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class CampusDialogueUnlockedChoiceReveal extends StatelessWidget {
  const CampusDialogueUnlockedChoiceReveal({
    super.key,
    required this.token,
    required this.color,
    required this.child,
  });

  final int token;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(('unlock-choice', token)),
      duration: const Duration(milliseconds: 900),
      tween: Tween(begin: 0, end: 1),
      child: child,
      builder: (context, progress, button) {
        if (progress >= 1) return button!;
        // 0.00..0.36: locked gray wash + lock wiggle
        // 0.36..0.68: lock opens + 4-point stars pop + gray -> green wash
        // 0.68..1.00: green wash fades smoothly to normal paper-white card
        final opened = progress >= 0.36;
        final grayColor = Color.lerp(panelLift, softInk, .10)!;
        final greenColor = Color.lerp(academicMist, seafoam, .24)!;
        Color washColor;
        if (progress < 0.32) {
          washColor = grayColor.withValues(alpha: 0.42);
        } else if (progress < 0.52) {
          final t = Curves.easeOutCubic.transform((progress - 0.32) / 0.20);
          washColor = Color.lerp(
            grayColor.withValues(alpha: 0.42),
            greenColor.withValues(alpha: 0.50),
            t,
          )!;
        } else {
          final t = Curves.easeOutCubic.transform((progress - 0.52) / 0.48);
          washColor = greenColor.withValues(alpha: 0.50 * (1.0 - t));
        }

        final shakeAngle =
            !opened ? math.sin((progress / 0.36) * math.pi * 5) * 0.24 : 0.0;
        final lockScale = opened && progress < 0.52
            ? 1.0 + 0.22 * math.sin(((progress - 0.36) / 0.16) * math.pi)
            : 1.0;
        final lockOpacity = progress < 0.66
            ? 1.0
            : (1.0 - (progress - 0.66) / 0.34).clamp(0.0, 1.0);
        final starT = opened ? ((progress - 0.36) / 0.56).clamp(0.0, 1.0) : 0.0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            button!,
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: washColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: 10,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Center(
                    child: SizedBox(
                      key: const ValueKey('dialogue-unlock-burst'),
                      width: 28,
                      height: 28,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          if (starT > 0 && starT < 1)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _UnlockStarsPainter(
                                  progress: starT,
                                  accent: color,
                                ),
                              ),
                            ),
                          Opacity(
                            opacity: lockOpacity,
                            child: Transform.rotate(
                              angle: shakeAngle,
                              child: Transform.scale(
                                scale: lockScale,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: opened ? academicMist : panelInk,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: (opened ? seafoam : softInk)
                                          .withValues(alpha: .55),
                                    ),
                                  ),
                                  child: Icon(
                                    opened
                                        ? Icons.lock_open_rounded
                                        : Icons.lock_rounded,
                                    size: 13.5,
                                    color: opened ? seafoam : softInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}


class _UnlockStarsPainter extends CustomPainter {
  const _UnlockStarsPainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final burst = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - Curves.easeInQuad.transform(progress)).clamp(0.0, 1.0);
    if (fade <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [seafoam, eventGold, accent];
    const angles = [-2.55, -1.75, -0.75, 0.35, 1.45, 2.55];
    for (var i = 0; i < angles.length; i++) {
      final angle = angles[i];
      final dist = (10.0 + (i.isEven ? 11.0 : 7.5)) * burst;
      final pos =
          center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final r = (i.isEven ? 4.4 : 3.2) * (0.75 + 0.35 * (1.0 - progress));
      final star = Path()
        ..moveTo(pos.dx, pos.dy - r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - r)
        ..close();
      canvas.drawPath(
        star,
        Paint()
          ..color = colors[i % colors.length].withValues(alpha: fade * 0.92),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _UnlockStarsPainter old) =>
      old.progress != progress || old.accent != accent;
}
