import 'dart:math' as math;
import 'package:flutter/material.dart';


import 'language.dart';
import 'theme.dart';
import 'widgets/campus_character_fx_palette.dart'
    show drawCampusFxStar;

// One set of destinations for both saved-game shortcuts and in-game tabs.
enum CampusTab { campus, courses, shop, collection }

class CampusBottomNavigation extends StatelessWidget {
  const CampusBottomNavigation({
    super.key,
    this.current,
    required this.onSelect,
    this.unreadAchievements = 0,
  });

  final CampusTab? current;
  final ValueChanged<CampusTab>? onSelect;
  final int unreadAchievements;

  @override
  Widget build(BuildContext context) => NavigationBar(
        key: ValueKey(current == null
            ? 'campus-home-navigation'
            : 'campus-play-navigation'),
        selectedIndex: current?.index ?? 0,
        indicatorColor:
            current == null ? Colors.transparent : const Color(0xffdcf2e7),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: onSelect == null
            ? null
            : (index) => onSelect!(CampusTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.location_city_outlined),
            selectedIcon: current == null
                ? null
                : const Icon(Icons.location_city_rounded),
            label: 'Campus',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Courses',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: _collectionIcon(context, Icons.collections_bookmark_outlined),
            selectedIcon:
                _collectionIcon(context, Icons.collections_bookmark_rounded),
            label: 'Collection',
          ),
        ],
      );

  Widget _collectionIcon(BuildContext context, IconData icon) {
    if (unreadAchievements == 0) return Icon(icon);
    final label = unreadAchievements > 99 ? '99+' : '$unreadAchievements';
    return Semantics(
      label: context.choose(
          '$unreadAchievements new achievements', '$unreadAchievements 项新成就'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          Positioned(
            top: -6,
            right: -9,
            child: Container(
              key: const ValueKey('campus-collection-unread-badge'),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  center: Alignment.center,
                  radius: 0.48,
                  colors: [
                    Color(0xff1392b0),
                    Color(0xff23b5d3),
                    Color(0xff52cbe3),
                  ],
                  stops: [0.0, 0.65, 1.0],
                ),
                border: Border.all(
                  color: const Color(0xff1392b0),
                  width: 1.4,
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CampusSyncGlowPulse extends StatefulWidget {
  const CampusSyncGlowPulse({
    super.key,
    required this.active,
    required this.color,
    required this.borderRadius,
    this.fillColor,
    this.wiggle = false,
    required this.child,
  });

  final bool active;
  final Color color;
  final double borderRadius;
  final Color? fillColor;
  final bool wiggle;
  final Widget child;

  @override
  State<CampusSyncGlowPulse> createState() => _SyncGlowPulseState();
}

class _SyncGlowPulseState extends State<CampusSyncGlowPulse>
    with SingleTickerProviderStateMixin {
  static const _period = Duration(milliseconds: 3000);

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _period,
    animationBehavior: AnimationBehavior.preserve,
  );

  void _sync() {
    final animate = widget.active && TickerMode.of(context);
    if (animate) {
      if (!_pulse.isAnimating) {
        final periodMs = _period.inMilliseconds;
        final phase =
            (DateTime.now().millisecondsSinceEpoch % periodMs) / periodMs;
        _pulse.value = phase;
        _pulse.repeat();
      }
    } else if (_pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant CampusSyncGlowPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = _pulse.value;
        final wiggleAngle = widget.wiggle && t >= 0.06 && t <= 0.28
            ? math.sin(((t - 0.06) / 0.22) * math.pi * 4) *
                0.018 *
                (1.0 - (t - 0.06) / 0.22)
            : 0.0;
        final content = Stack(fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            if (widget.fillColor != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SyncSparkleCuePainter(
                      t: _pulse.value,
                      accent: widget.color,
                      borderRadius: widget.borderRadius,
                      fillColor: widget.fillColor,
                      drawBars: true,
                      drawStar: false,
                    ),
                  ),
                ),
              ),
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SyncSparkleCuePainter(
                    t: _pulse.value,
                    accent: widget.color,
                    borderRadius: widget.borderRadius,
                    drawBars: widget.fillColor == null,
                    drawStar: true,
                  ),
                ),
              ),
            ),
          ],
        );
        if (!widget.wiggle || wiggleAngle == 0.0) return content;
        return Transform.rotate(angle: wiggleAngle, child: content);
      },
      child: widget.child,
    );
  }
}

class _SyncSparkleCuePainter extends CustomPainter {
  const _SyncSparkleCuePainter({
    required this.t,
    required this.accent,
    required this.borderRadius,
    this.fillColor,
    this.drawBars = true,
    this.drawStar = true,
  });

  final double t;
  final Color accent;
  final double borderRadius;
  final Color? fillColor;
  final bool drawBars;
  final bool drawStar;

  void _star(Canvas canvas, Offset c, double r, Color color) {
    if (r <= 0.4) return;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _slantedBar(
    Canvas canvas,
    Size size,
    double centerX,
    double barWidth,
    double slant,
    Color color,
  ) {
    final path = Path()
      ..moveTo(centerX - barWidth / 2 - slant, size.height)
      ..lineTo(centerX + barWidth / 2 - slant, size.height)
      ..lineTo(centerX + barWidth / 2 + slant, 0)
      ..lineTo(centerX - barWidth / 2 + slant, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );
    if (fillColor != null) {
      canvas.drawRRect(rrect, Paint()..color = fillColor!);
    }
    // Crisp slanted semi-transparent highlight bars ("高光条") zipping across
    // behind the text & icon during the first part of the cycle, then rest.
    final sweep = (t / 0.38).clamp(0.0, 1.0);
    if (drawBars && sweep > 0.0 && sweep < 1.0) {
      final eased = Curves.easeInOutCubic.transform(sweep);
      canvas.save();
      canvas.clipRRect(rrect);
      final slant = size.height * 0.42;
      final travel = size.width + slant * 2 + 48.0;
      final leadX = -slant - 24.0 + eased * travel;
      final envelope = math.sin(sweep * math.pi);
      // Primary bright semi-transparent highlight bar
      _slantedBar(
        canvas,
        size,
        leadX,
        15.0,
        slant,
        Colors.white.withValues(alpha: 0.56 * envelope),
      );
      // Secondary crisp thin highlight bar trailing right behind
      _slantedBar(
        canvas,
        size,
        leadX - 18.0,
        5.5,
        slant,
        Color.lerp(Colors.white, accent, 0.25)!
            .withValues(alpha: 0.46 * envelope),
      );
      canvas.restore();
    }

    // Crisp white-gold star glint at the top-right corner as the bars exit.
    final starRaw = ((t - 0.26) / 0.24).clamp(0.0, 1.0);
    if (drawStar && starRaw > 0.0 && starRaw < 1.0) {
      final twinkle = math.sin(starRaw * math.pi);
      final starCenter = Offset(size.width - 3.5, 3.0);
      _star(
        canvas,
        starCenter,
        2.8 + 4.8 * twinkle,
        const Color(0xffffe699).withValues(alpha: 0.45 + 0.55 * twinkle),
      );
      _star(
        canvas,
        starCenter,
        1.6 + 2.8 * twinkle,
        const Color(0xfffffdf4).withValues(alpha: 0.60 + 0.40 * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SyncSparkleCuePainter old) =>
      old.t != t ||
      old.accent != accent ||
      old.borderRadius != borderRadius ||
      old.fillColor != fillColor ||
      old.drawBars != drawBars ||
      old.drawStar != drawStar;
}

class CampusSparklingBackpackHandle extends StatefulWidget {
  const CampusSparklingBackpackHandle({
    super.key,
    required this.totalCount,
    required this.sparkling,
    required this.accentColor,
    this.starColors = const [],
    required this.onTap,
  });

  final int totalCount;
  final bool sparkling;
  final Color accentColor;
  final List<Color> starColors;
  final VoidCallback? onTap;

  @override
  State<CampusSparklingBackpackHandle> createState() =>
      _SparklingBackpackHandleState();
}

class _SparklingBackpackHandleState extends State<CampusSparklingBackpackHandle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = TickerMode.of(context);
    if (animate && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!animate) {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor;
    final fill = Color.lerp(surfaceCard, accent, widget.sparkling ? .14 : .08)!;
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, child) {
        final wave =
            0.5 + 0.5 * math.sin(_clock.value * math.pi * 2);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: fill,
              elevation: widget.sparkling ? 2.5 : 1.5,
              shadowColor: accent.withValues(alpha: .22),
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(13)),
              child: InkWell(
                key: const ValueKey('campus-docked-backpack-handle'),
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(13)),
                onTap: widget.onTap,
                child: Container(
                  width: 38,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(13)),
                    border: Border(
                      top: BorderSide(
                          color: accent.withValues(
                              alpha:
                                  widget.sparkling ? (.42 + .36 * wave) : .36),
                          width: 1.2),
                      left: BorderSide(
                          color: accent.withValues(
                              alpha:
                                  widget.sparkling ? (.42 + .36 * wave) : .36),
                          width: 1.2),
                      bottom: BorderSide(
                          color: accent.withValues(
                              alpha:
                                  widget.sparkling ? (.42 + .36 * wave) : .36),
                          width: 1.2),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.sparkling
                            ? Icons.backpack_rounded
                            : Icons.backpack_outlined,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${widget.totalCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
              Positioned(
                left: -12,
                top: -10,
                right: 2,
                bottom: -10,
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _BackpackStarTwinklePainter(
                        clock: _clock,
                        active: widget.sparkling,
                        accent: accent,
                        starColors: widget.starColors,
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

class _BackpackStarTwinklePainter extends CustomPainter {
  _BackpackStarTwinklePainter({
    required this.clock,
    required this.active,
    required this.accent,
    required this.starColors,
  })
      : super(repaint: clock);

  final Animation<double> clock;
  final Color accent;
  final List<Color> starColors;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final primary = starColors.isNotEmpty ? starColors[0] : accent;
    final secondary = starColors.length > 1
        ? starColors[1]
        : Color.lerp(primary, Colors.white, 0.25)!;
    final tertiary = starColors.length > 2
        ? starColors[2]
        : Color.lerp(primary, accent, 0.5)!;
    final stars = active
        ? [
            (const Offset(.16, .16), 6.2, 0.0, primary),
            (const Offset(.08, .54), 4.6, 0.28, secondary),
            (const Offset(.24, .86), 5.6, 0.56, tertiary),
            (const Offset(.68, .10), 4.2, 0.78, primary),
          ]
        : [
            (const Offset(.18, .20), 4.8, 0.0, primary),
            (const Offset(.14, .82), 3.8, 0.5, secondary),
          ];
    for (final (anchor, baseRadius, offset, color) in stars) {
      final phase = ((clock.value + offset) % 1.0);
      final twinkle = math.pow(math.sin(phase * math.pi), 2).toDouble();
      if (twinkle < 0.06) continue;
      final alpha = active ? (0.18 + 0.78 * twinkle) : (0.08 + 0.42 * twinkle);
      drawCampusFxStar(
        canvas,
        Offset(anchor.dx * size.width, anchor.dy * size.height),
        baseRadius * (0.55 + 0.55 * twinkle),
        Paint()..color = color.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackpackStarTwinklePainter old) =>
      old.clock != clock || old.active != active || old.accent != accent || old.starColors != starColors;
}
