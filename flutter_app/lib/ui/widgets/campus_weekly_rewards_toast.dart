import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_weekly_rewards.dart';
import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

class CampusWeekNotices extends ValueNotifier<Widget?> {
  CampusWeekNotices() : super(null);

  Completer<void>? _finished;
  bool _disposed = false;
  int? _lastStartedWeek;

  Future<void> rewards(BuildContext context, CampusRun run,
      {String? met, bool showAchievements = true}) async {
    final lines = [
      if (met != null) _meeting(context, met),
      if (showAchievements)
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
    bool playSound = true,
  }) async {
    if (!_disposed && playSound && unlocks.isNotEmpty) {
      CampusAudio.playAchievementUnlock();
    }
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
              ? context.choose('${bonus.$1} · next run', '${bonus.$2} · 下局生效')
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

  Future<void> lowEnergyReminder(
    BuildContext context, {
    required String speaker,
    required String line,
    String? detail,
  }) =>
      _show('campus-low-energy-chatter', [
        (
          icon: Icons.local_cafe_rounded,
          color: energyAccent,
          text: '$speaker：$line',
          detail: detail,
        ),
      ]);

  Future<void> nextWeek(BuildContext context, int week,
      {bool interSchoolUnlocked = false}) {
    if (!_disposed && _lastStartedWeek != week) {
      _lastStartedWeek = week;
      CampusAudio.playWeekStart();
    }
    if (!interSchoolUnlocked) return Future.value();
    return _show('campus-next-week-strip', [
      (
        icon: Icons.public_rounded,
        color: seafoam,
        detail: null,
        text: context.choose(
          'Inter-school exchange unlocked',
          '外校交流活动已开放',
        ),
      ),
    ]);
  }

  Future<void> dailyEventsPhase(BuildContext context, int week) =>
      _show('campus-daily-events-banner', [
        (
          icon: Icons.wb_sunny_rounded,
          color: seafoam,
          detail: null,
          text: context.choose(
            'Week $week · Free Time',
            'Week $week · 自由安排',
          ),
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
    final isAchievement = widget.label == 'achievement-unlock-strip' ||
        widget.label == 'weekly-rewards-strip';
    final isNextWeekSlide = widget.label == 'campus-next-week-strip';
    _clock = AnimationController(
      vsync: this,
      duration: Duration(
          milliseconds: isNextWeekSlide
              ? 3400
              : (isAchievement ? 3400 : 3400) +
                  (widget.lines.length - 1) * 850),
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
    final still = MediaQuery.disableAnimationsOf(context);
    final isCelebration = widget.label == 'weekly-rewards-strip' ||
        widget.label == 'achievement-unlock-strip';
    final isAchievementBar = isCelebration ||
        widget.label == 'campus-daily-events-banner';
    final barAccent = widget.lines.isEmpty ? energyAccent : widget.lines.first.color;
    final content = GestureDetector(
      onTap: widget.onFinished,
      child: Semantics(
        key: ValueKey(widget.label),
        liveRegion: true,
        container: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: isCelebration ? 12 : 4,
              sigmaY: isCelebration ? 12 : 4,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: isCelebration ? surfaceCard : panelInk,
                border: Border.all(
                  color: isCelebration
                      ? borderDefault
                      : isAchievementBar
                          ? barAccent.withValues(alpha: .48)
                          : cardLine,
                  width: isCelebration ? 1.2 : (isAchievementBar ? 1.1 : .85),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: barAccent,
                  width: isCelebration ? 5.0 : 3.5,
                ),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              isCelebration ? 16 : 12,
              isCelebration ? 14 : 9,
              isCelebration ? 16 : 12,
              isCelebration ? 14 : 9,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isCelebration)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 14,
                          color: gameInk,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.choose('ACHIEVEMENT UNLOCKED', '成就达成'),
                          style: campusHeading.copyWith(
                            color: gameInk,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: .4,
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final line in widget.lines)
                  Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: isCelebration ? 8 : 4),
                    child: Row(
                      children: [
                        if (still)
                          _NoticeIconBadge(
                            icon: line.icon,
                            color: line.color,
                            medallion: isAchievementBar,
                            celebration: isCelebration,
                          )
                        else
                          ScaleTransition(
                            scale: _pop,
                            child: _NoticeIconBadge(
                              icon: line.icon,
                              color: line.color,
                              medallion: isAchievementBar,
                              celebration: isCelebration,
                            ),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.text,
                                style: TextStyle(
                                  color: gameInk,
                                  fontSize: isCelebration ? 14.5 : 14,
                                  fontWeight: FontWeight.w900,
                                  height: 1.3,
                                ),
                              ),
                              if (line.detail case final detail?) ...[
                                SizedBox(height: isCelebration ? 5 : 3),
                                if (isCelebration)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 3.5),
                                    decoration: BoxDecoration(
                                      color: line.color.withValues(alpha: .12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      detail,
                                      style: TextStyle(
                                        color: line.color,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  )
                                else
                                  Text(detail,
                                      style: TextStyle(
                                        color: isAchievementBar
                                            ? barAccent
                                            : softInk,
                                        fontSize: 12,
                                        fontWeight: isAchievementBar
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      )),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.auto_awesome_rounded,
                            color: line.color, size: isCelebration ? 18 : 15),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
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
  final mark = CampusStatMark.forKey(breakthrough.stat);
  final label = mark == null
      ? breakthrough.stat
      : context.choose(mark.en, mark.zh);
  return context.choose(
    '$label breakthrough · ${breakthrough.threshold}',
    '$label突破 · ${breakthrough.threshold}',
  );
}

Color _statColor(String stat) =>
    CampusStatMark.forKey(stat)?.color ?? energyAccent;

Color _achievementColor(String id) {
  final domain = campusAchievementTracksById[id]?.domain;
  return switch (domain) {
    'academic' || 'tech' || 'social' => campusStatInk(domain!),
    'wealth' => moneyAccent,
    'life' => seafoam,
    'collection' => achievementGoldInk,
    'endings' => energyAccent,
    _ => achievementGoldInk,
  };
}

Color _achievementFill(String id) {
  final domain = campusAchievementTracksById[id]?.domain;
  return switch (domain) {
    'academic' || 'tech' || 'social' => campusStatFill(domain!),
    'wealth' => moneyMist,
    'life' => academicMist,
    'collection' => achievementGoldFill,
    'endings' => energyMist,
    _ => achievementGoldFill,
  };
}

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

/// Persistent companion to the transient notice. Both results reuse this row.
class CampusAchievementReceipt extends StatelessWidget {
  const CampusAchievementReceipt({
    super.key,
    required this.unlocks,
    this.run,
    this.baseDelayMs = 260,
  });

  final List<AchievementUnlockToast> unlocks;
  final CampusRun? run;
  final int baseDelayMs;

  @override
  Widget build(BuildContext context) {
    if (unlocks.isEmpty) return const SizedBox.shrink();
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredReceiptItem(
            delayMs: reduced ? 0 : baseDelayMs,
            reduced: reduced,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 18,
                    color: achievementGoldInk,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      context.choose('Achievement unlocked', '解锁成就'),
                      style: campusHeading.copyWith(
                        color: gameInk,
                        fontSize: 16.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final (index, unlock) in unlocks.indexed)
            _StaggeredReceiptItem(
              delayMs: reduced ? 0 : baseDelayMs + 140 + index * 240,
              reduced: reduced,
              highlight: true,
              child: _AchievementReceiptCard(unlock: unlock, run: run),
            ),
        ],
      ),
    );
  }
}

class _NoticeIconBadge extends StatelessWidget {
  const _NoticeIconBadge({
    required this.icon,
    required this.color,
    required this.medallion,
    this.celebration = false,
  });

  final IconData icon;
  final Color color;
  final bool medallion;
  final bool celebration;

  @override
  Widget build(BuildContext context) {
    if (!medallion) return Icon(icon, color: color, size: 20);
    final boxSize = celebration ? 38.0 : 28.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: boxSize,
          height: boxSize,
          decoration: BoxDecoration(
            color: celebration ? color : color.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(celebration ? 11 : 9),
            border: Border.all(
              color: celebration ? achievementGoldFill : color.withValues(alpha: .42),
              width: celebration ? 1.8 : 1.1,
            ),
          ),
          child: Icon(
            icon,
            color: celebration ? panelInk : color,
            size: celebration ? 21 : 16,
          ),
        ),
        if (celebration)
          Positioned(
            right: -3,
            top: -3,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: eventGold,
                shape: BoxShape.circle,
                border: Border.all(color: panelInk, width: 1.5),
              ),
              child: const Icon(
                Icons.star_rounded,
                size: 8.5,
                color: achievementGoldInk,
              ),
            ),
          ),
      ],
    );
  }
}

class _AchievementMedallion extends StatelessWidget {
  const _AchievementMedallion({required this.trackId});

  static const double _size = 26;
  final String trackId;

  @override
  Widget build(BuildContext context) {
    final accent = _achievementColor(trackId);
    final fill = _achievementFill(trackId);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: _size,
          height: _size,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: accent.withValues(alpha: .52),
              width: 1.2,
            ),
          ),
          child: Icon(
            _achievementIcon(trackId),
            size: _size * .56,
            color: accent,
          ),
        ),
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: eventGold,
              shape: BoxShape.circle,
              border: Border.all(color: panelInk, width: 1.1),
            ),
          ),
        ),
      ],
    );
  }
}

class _AchievementReceiptCard extends StatelessWidget {
  const _AchievementReceiptCard({required this.unlock, this.run});

  final AchievementUnlockToast unlock;
  final CampusRun? run;

  @override
  Widget build(BuildContext context) {
    final accent = _achievementColor(unlock.trackId);
    final fill = _achievementFill(unlock.trackId);
    final kind = AchievementBonusKind.forTrack(unlock.trackId);
    final bonusText = kind == null
        ? null
        : run != null
            ? context.choose(
                kind
                    .label(AchievementBonusSnapshot.fromRun(run!).points(kind))
                    .$1,
                kind
                    .label(AchievementBonusSnapshot.fromRun(run!).points(kind))
                    .$2,
              )
            : context.choose(
                kind.label(kind.perTier).$1,
                kind.label(kind.perTier).$2,
              );
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color.lerp(panelInk, fill, .42),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accent.withValues(alpha: .36),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          _AchievementMedallion(trackId: unlock.trackId),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: context.choose(
                      campusAchievementTitleEn(unlock.trackId),
                      unlock.titleZh,
                    ),
                    style: const TextStyle(
                      color: gameInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: ' Lv.${unlock.level}',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (bonusText != null)
                    TextSpan(
                      text: ' · $bonusText',
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              style: const TextStyle(height: 1.2),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.auto_awesome_rounded,
            size: 13,
            color: accent.withValues(alpha: .72),
          ),
        ],
      ),
    );
  }
}

class _StaggeredReceiptItem extends StatelessWidget {
  const _StaggeredReceiptItem({
    required this.delayMs,
    required this.reduced,
    required this.child,
    this.highlight = false,
  });

  final int delayMs;
  final bool reduced;
  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    if (reduced) return child;
    const animMs = 520;
    final totalMs = delayMs + animMs;
    final start = delayMs / totalMs;
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: totalMs),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        final t = ((value - start) / (1 - start)).clamp(0.0, 1.0);
        final pop = Curves.easeOutBack.transform(t);
        final fade = Curves.easeOutCubic.transform(t);
        final scale = highlight ? (.88 + .12 * pop) : (.94 + .06 * pop);
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, (highlight ? 12 : 8) * (1 - fade)),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
