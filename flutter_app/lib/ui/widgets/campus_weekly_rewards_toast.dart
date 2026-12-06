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
        _achievement(context, unlock, run: run),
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

  Future<void> achievements(
    BuildContext context,
    List<AchievementUnlockToast> unlocks, {
    String? met,
    CampusRun? run,
  }) async {
    final lines = [
      if (met != null) _meeting(context, met),
      for (final unlock in unlocks) _achievement(context, unlock, run: run),
    ];
    await _showBatches(context, 'achievement-unlock-strip', lines);
  }

  Future<void> _showBatches(
    BuildContext context,
    String label,
    List<_NoticeLine> lines,
  ) async {
    final size = MediaQuery.sizeOf(context);
    final fontSize = MediaQuery.textScalerOf(context).scale(14);
    // Keep overlay strips short even when several achievements unlock.
    final batch = size.height < 540 || fontSize > 19
        ? 1
        : size.width < 400 || fontSize > 16
            ? 2
            : 3;
    for (var i = 0; i < lines.length && !_disposed; i += batch) {
      await _show(label, lines.skip(i).take(batch).toList());
    }
  }

  _NoticeLine _achievement(
    BuildContext context,
    AchievementUnlockToast unlock, {
    CampusRun? run,
  }) {
    final kind = AchievementBonusKind.forTrack(unlock.trackId);
    final total = run == null || kind == null
        ? 0
        : AchievementBonusSnapshot.fromRun(run).points(kind);
    final bonus = kind?.label(total);
    return (
      icon: _achievementIcon(unlock.trackId),
      color: _achievementColor(unlock.trackId),
      detail: total == 0 || bonus == null
          ? _achievementTarget(context, unlock)
          : kind == AchievementBonusKind.startingMoney
              ? context.choose('${bonus.$1} · next new run', '${bonus.$2} · 新开局生效')
              : context.choose('${bonus.$1} · active now', '${bonus.$2} · 已生效'),
      text: context.choose(
        'Achievement unlocked · ${campusAchievementTitleEn(unlock.trackId)} Lv.${unlock.level}',
        '解锁成就 · ${unlock.titleZh} Lv.${unlock.level}',
      ),
    );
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
        tween: Tween(begin: const Offset(0, -.36), end: Offset.zero)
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
    final isAchievementBar = widget.label == 'achievement-unlock-strip' ||
        widget.label == 'weekly-rewards-strip';
    final barAccent = widget.lines.isEmpty ? energyAccent : widget.lines.first.color;
    final content = Semantics(
      key: ValueKey(widget.label),
      liveRegion: true,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: isAchievementBar ? achievementGoldFill : panelInk,
          border: Border.all(
            color: isAchievementBar
                ? barAccent.withValues(alpha: .55)
                : cardLine,
            width: isAchievementBar ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isAchievementBar
              ? const [
                  BoxShadow(
                    color: Color(0x2282601f),
                    offset: Offset(0, 3),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: isAchievementBar
              ? BoxDecoration(
                  border: Border(
                    left: BorderSide(color: barAccent, width: 5),
                  ),
                )
              : null,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
                                  style: TextStyle(
                                    color: isAchievementBar ? barAccent : softInk,
                                    fontSize: 12,
                                    fontWeight: isAchievementBar
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  )),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(Icons.auto_awesome_rounded,
                          color: line.color, size: 15),
                    ],
                  ),
                ),
            ],
          ),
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
              if (widget.label == 'weekly-rewards-strip' ||
                  widget.label == 'achievement-unlock-strip')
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
    'tech' => context.choose('Skill', '技能'),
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
      'dayuwan_regular' => sky,
      'campus_life_regular' => seafoam,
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
      'study_checkin' => Icons.menu_book_rounded,
      'research_progress' => Icons.science_rounded,
      'campus_life_regular' => Icons.park_rounded,
      'event_handler' => Icons.bolt_rounded,
      'first_equipment' => Icons.checkroom_rounded,
      'inspiration_combo' => Icons.auto_awesome_rounded,
      'hidden_spark' => Icons.visibility_rounded,
      'route_walker' => Icons.alt_route_rounded,
      _ => Icons.workspace_premium_rounded,
    };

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
    'code_sleepless' => context.choose('Skill · $n points', '技能 · $n 分'),
    'money_maker' => context.choose('Earned ¥$n', '累计赚到 ¥$n'),
    'deadline_master' ||
    'full_stack_generalist' ||
    'dayuwan_regular' ||
    'dorm_mushroom' ||
    'shop_regular' ||
    'treasure_bag' ||
    'parallel_self' =>
      context.choose('Milestone · $n', '达标 · $n'),
    'study_checkin' ||
    'research_progress' ||
    'campus_life_regular' ||
    'event_handler' ||
    'first_equipment' ||
    'inspiration_combo' ||
    'hidden_spark' ||
    'route_walker' =>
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
    const palette = [sand, alert, seafoam, sky, energyAccent];
    for (var i = 0; i < 18; i++) {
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

/// Persistent companion to the transient notice. Both results reuse this row.
class CampusAchievementReceipt extends StatelessWidget {
  const CampusAchievementReceipt({super.key, required this.unlocks, this.run});
  final List<AchievementUnlockToast> unlocks;
  final CampusRun? run;

  @override
  Widget build(BuildContext context) {
    if (unlocks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final unlock in unlocks)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Icon(_achievementIcon(unlock.trackId),
                  size: 18, color: _achievementColor(unlock.trackId)),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                      [
                        '${context.choose(campusAchievementTitleEn(unlock.trackId), unlock.titleZh)} Lv.${unlock.level}',
                        if (AchievementBonusKind.forTrack(unlock.trackId)
                            case final kind?)
                          if (run case final run?)
                            context.choose(
                              kind.label(AchievementBonusSnapshot.fromRun(run).points(kind)).$1,
                              kind.label(AchievementBonusSnapshot.fromRun(run).points(kind)).$2,
                            )
                          else
                            context.choose(kind.label(kind.perTier).$1,
                                kind.label(kind.perTier).$2),
                      ].join(' · '),
                      style: const TextStyle(color: gameInk, fontSize: 12))),
            ]),
          ),
      ],
    );
  }
}
