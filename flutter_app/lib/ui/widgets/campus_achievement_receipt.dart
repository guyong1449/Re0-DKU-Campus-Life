import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_achievement_icon.dart';
import 'campus_achievement_notice_style.dart';
import 'campus_stat_value.dart';

/// Persistent companion to the transient notice. Both results reuse this row.
class CampusAchievementReceipt extends StatelessWidget {
  const CampusAchievementReceipt({
    super.key,
    required this.unlocks,
    this.run,
    this.baseDelayMs = 156,
  });

  final List<AchievementUnlockToast> unlocks;
  final CampusRun? run;
  final int baseDelayMs;

  @override
  Widget build(BuildContext context) {
    if (unlocks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredReceiptItem(
            delayMs: baseDelayMs,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 16,
                    color: achievementGoldInk,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      context.choose('Achievement unlocked', '解锁成就'),
                      style: campusHeading.copyWith(
                        color: softInk,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final (index, unlock) in unlocks.indexed)
            _StaggeredReceiptItem(
              delayMs: baseDelayMs + 84 + index * 144,
              highlight: true,
              child: _AchievementReceiptCard(unlock: unlock, run: run),
            ),
        ],
      ),
    );
  }
}

class _AchievementMedallion extends StatelessWidget {
  const _AchievementMedallion({required this.trackId});

  static const double _size = 26;
  final String trackId;

  @override
  Widget build(BuildContext context) {
    final accent = campusAchievementNoticeInk(trackId);
    final fill = campusAchievementNoticeFill(trackId);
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
            campusAchievementIcon(trackId, domainFallback: false),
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
    final accent = campusAchievementNoticeInk(unlock.trackId);
    final fill = campusAchievementNoticeFill(unlock.trackId);
    final kind = AchievementBonusKind.forTrack(unlock.trackId);
    final bonusPoints = kind == null
        ? null
        : run != null
            ? AchievementBonusSnapshot.fromRun(run!).points(kind)
            : kind.perTier;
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
                    style: TextStyle(
                      color: softInk.withValues(alpha: .9),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: unlock.isHiddenTier
                        ? ' Lv.${unlock.level} · ${context.choose('Hidden', '隐藏')}'
                        : ' Lv.${unlock.level}',
                    style: TextStyle(
                      color: accent.withValues(alpha: .88),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (kind != null && bonusPoints != null && bonusPoints > 0) ...[
                    TextSpan(
                      text: ' · ',
                      style: TextStyle(
                        color: accent.withValues(alpha: .88),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: CampusAchievementBonusView(
                        kind: kind,
                        points: bonusPoints,
                        color: accent.withValues(alpha: .9),
                        iconSize: 12,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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
    required this.child,
    this.highlight = false,
  });

  final int delayMs;
  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    const animMs = 312;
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
