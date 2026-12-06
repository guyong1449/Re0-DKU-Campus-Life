import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_weekly_rewards.dart';
import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';

class CampusWeekNotices extends ValueNotifier<Widget?> {
  CampusWeekNotices() : super(null);

  Completer<void>? _finished;
  bool _disposed = false;

  Future<void> rewards(BuildContext context, CampusRun run,
      {String? met}) async {
    final lines = [
      if (met != null) _meeting(context, met),
      for (final unlock in pendingWeeklyAchievementUnlocks(run))
        (
          icon: _achievementIcon(unlock.trackId),
          color: _achievementColor(unlock.trackId),
          detail: _achievementTarget(context, unlock),
          text: context.choose(
            'Unlocked: ${_englishAchievementTitle(unlock.trackId)} · Lv.${unlock.level}',
            '成就解锁：${unlock.titleZh} · Lv.${unlock.level}',
          ),
        ),
      for (final reward in pendingWeeklyBreakthroughs(run))
        (
          icon: reward.isHighEnergy
              ? Icons.bolt_rounded
              : Icons.trending_up_rounded,
          color: _statColor(reward.stat),
          detail: null,
          text: _breakthroughLabel(context, reward),
        ),
    ];
    // Keep a big batch from taking over a small phone screen.
    for (var i = 0; i < lines.length && !_disposed; i += 3) {
      await _show('weekly-rewards-strip', lines.skip(i).take(3).toList());
    }
  }

  _NoticeLine _meeting(BuildContext context, String name) => (
        icon: Icons.person_add_alt_1_rounded,
        color: sky,
        text: context.choose('Met $name', '认识了 $name'),
        detail: null,
      );

  Future<void> meet(BuildContext context, String name) =>
      _show('campus-met-classmate', [_meeting(context, name)]);

  Future<void> nextWeek(BuildContext context, int week) =>
      _show('campus-next-week-strip', [
        (
          icon: Icons.calendar_month_rounded,
          color: seafoam,
          detail: null,
          text: context.choose('Week $week begins', '第 $week 周开始'),
        ),
      ]);

  Future<void> _show(String label, List<_NoticeLine> lines) {
    if (_disposed) return Future.value();
    dismiss();
    final done = Completer<void>();
    _finished = done;
    value = _NoticeStrip(
      key: UniqueKey(),
      label: label,
      lines: lines,
      onFinished: () {
        if (identical(_finished, done)) dismiss();
      },
    );
    return done.future;
  }

  void dismiss() {
    final finished = _finished;
    if (finished == null) return;
    _finished = null;
    value = null;
    finished.complete();
  }

  @override
  void dispose() {
    _disposed = true;
    final finished = _finished;
    _finished = null;
    finished?.complete();
    super.dispose();
  }
}

typedef _NoticeLine = ({
  IconData icon,
  Color color,
  String text,
  String? detail
});

class _NoticeStrip extends StatefulWidget {
  const _NoticeStrip({
    super.key,
    required this.label,
    required this.lines,
    required this.onFinished,
  });

  final String label;
  final List<_NoticeLine> lines;
  final VoidCallback onFinished;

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
    _clock = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1650 + (widget.lines.length - 1) * 420),
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onFinished();
      });
    _visibility = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 13),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 74),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 13),
    ]).animate(_clock);
    _pop = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: .75, end: 1.14)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 9,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.14, end: 1.0), weight: 8),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 83),
    ]).animate(_clock);
    _slide = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: const Offset(0, .36), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 72),
      TweenSequenceItem(
        tween: Tween(begin: Offset.zero, end: const Offset(0, -.2)),
        weight: 13,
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
    final still = MediaQuery.disableAnimationsOf(context);
    final content = Semantics(
      key: ValueKey(widget.label),
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in widget.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    if (still)
                      Icon(line.icon, color: line.color, size: 20)
                    else
                      ScaleTransition(
                        scale: _pop,
                        child: Icon(line.icon, color: line.color, size: 20),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.text,
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                          if (line.detail case final detail?)
                            Text(detail,
                                style: const TextStyle(
                                  color: softInk,
                                  fontSize: 12,
                                )),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.auto_awesome_rounded,
                        color: line.color, size: 15),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    if (still) return content;
    return SizeTransition(
      sizeFactor: _visibility,
      axisAlignment: -1,
      child: FadeTransition(
        key: const ValueKey('campus-notice-fade'),
        opacity: _visibility,
        child: SlideTransition(
          position: _slide,
          child: Stack(
            children: [
              if (widget.label == 'weekly-rewards-strip')
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey('weekly-celebration-confetti'),
                      painter: _WeeklyConfetti(_clock),
                    ),
                  ),
                ),
              content,
            ],
          ),
        ),
      ),
    );
  }
}

String _breakthroughLabel(
  BuildContext context,
  WeeklyBreakthrough breakthrough,
) {
  if (breakthrough.isHighEnergy) {
    return context.choose(
      'High energy · ${breakthrough.threshold}',
      '精力充沛 · ${breakthrough.threshold}',
    );
  }
  final label = switch (breakthrough.stat) {
    'academic' => context.choose('Academic', '学业'),
    'tech' => context.choose('Tech', '专业'),
    'social' => context.choose('Social', '人际'),
    _ => breakthrough.stat,
  };
  return context.choose(
    '$label breakthrough · ${breakthrough.threshold}',
    '$label突破 · ${breakthrough.threshold}',
  );
}

Color _statColor(String stat) => switch (stat) {
      'academic' => seafoam,
      'social' => alert,
      'tech' => sky,
      _ => energyAccent,
    };

Color _achievementColor(String id) => switch (id) {
      'academic_evergreen' => seafoam,
      'campus_popularity' => alert,
      'full_stack_generalist' || 'code_sleepless' => sky,
      'money_maker' || 'shop_regular' => moneyAccent,
      _ => sand,
    };

IconData _achievementIcon(String id) => switch (id) {
      'academic_evergreen' => Icons.school_rounded,
      'deadline_master' => Icons.timer_rounded,
      'code_sleepless' => Icons.terminal_rounded,
      'full_stack_generalist' => Icons.hub_rounded,
      'campus_popularity' => Icons.groups_rounded,
      'dayuwan_regular' => Icons.ramen_dining_rounded,
      'money_maker' => Icons.savings_rounded,
      'shop_regular' => Icons.shopping_bag_rounded,
      'dorm_mushroom' => Icons.night_shelter_rounded,
      'treasure_bag' => Icons.backpack_rounded,
      'parallel_self' => Icons.alt_route_rounded,
      _ => Icons.workspace_premium_rounded,
    };

String _englishAchievementTitle(String id) => id
    .split('_')
    .map((word) =>
        word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');

String? _achievementTarget(
    BuildContext context, AchievementUnlockToast unlock) {
  final tier = campusAchievementTracksById[unlock.trackId]
      ?.tiers
      .where((tier) => tier.level == unlock.level)
      .firstOrNull;
  if (tier == null) return null;
  final n = tier.targetValue;
  return switch (unlock.trackId) {
    'academic_evergreen' => context.choose('Academic · $n points', '学业 · $n 分'),
    'campus_popularity' => context.choose('Social · $n points', '人际 · $n 分'),
    'code_sleepless' => context.choose('Tech · $n points', '专业 · $n 分'),
    'money_maker' => context.choose('Earned ¥$n', '累计赚到 ¥$n'),
    'deadline_master' ||
    'full_stack_generalist' ||
    'dayuwan_regular' ||
    'dorm_mushroom' ||
    'shop_regular' ||
    'treasure_bag' ||
    'parallel_self' =>
      context.choose('Milestone · $n', '达标 · $n'),
    _ => null,
  };
}

class _WeeklyConfetti extends CustomPainter {
  _WeeklyConfetti(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = (clock.value / .56).clamp(0.0, 1.0);
    if (t == 1 || size.isEmpty) return;
    final rng = math.Random(187);
    final paint = Paint();
    const palette = [
      Color(0xffe5a83a),
      Color(0xffed7e8d),
      Color(0xff73ae82),
      Color(0xff6ea9df),
      Color(0xffa884ca),
    ];
    for (var i = 0; i < 28; i++) {
      final left = i.isEven;
      final dx = rng.nextDouble() * size.width * .29;
      final rise = rng.nextDouble() * 22 + 15;
      final x = left ? 8 + t * dx : size.width - 8 - t * dx;
      final y = size.height * .40 - math.sin(math.pi * t) * rise + 42 * t * t;
      final alpha = (1 - t) * .85;
      paint.color = palette[i % palette.length].withValues(alpha: alpha);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * .77 + t * math.pi * 2);
      canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 3, height: 6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyConfetti oldDelegate) =>
      oldDelegate.clock != clock;
}
