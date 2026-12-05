import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/engine/campus_weekly_rewards.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';

Future<void> showCampusWeeklyRewardsDialog(
  BuildContext context,
  CampusRun run,
) async {
  final achievements = pendingWeeklyAchievementUnlocks(run);
  final breakthroughs = pendingWeeklyBreakthroughs(run);
  if (achievements.isEmpty && breakthroughs.isEmpty) return;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('weekly-rewards-dialog'),
      icon: const Icon(Icons.auto_awesome_rounded, color: sand, size: 32),
      title: Text(
        achievements.isNotEmpty
            ? dialog.choose('Achievements unlocked this week', '本周解锁成就')
            : dialog.choose('This week\'s breakthroughs', '本周突破'),
        textAlign: TextAlign.center,
        style: campusHeading,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              dialog.choose(
                'Great run! This week\'s gains are now on your record.',
                '太棒了！本周收获已经记下。',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(color: softInk, height: 1.35),
            ),
            if (achievements.isNotEmpty) ...[
              const SizedBox(height: 14),
              for (final unlock in achievements) ...[
                _AchievementUnlockRow(unlock: unlock),
                if (unlock != achievements.last) const SizedBox(height: 8),
              ],
            ],
            if (breakthroughs.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final breakthrough in breakthroughs)
                Container(
                  key: ValueKey(
                    'weekly-breakthrough-${breakthrough.stat}-${breakthrough.threshold}',
                  ),
                  margin: const EdgeInsets.only(top: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: _breakthroughColor(breakthrough.stat),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Icon(
                      breakthrough.isHighEnergy
                          ? Icons.battery_charging_full_rounded
                          : Icons.trending_up_rounded,
                      size: 19,
                      color: gameInk,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _breakthroughLabel(dialog, breakthrough),
                        style: const TextStyle(
                          color: gameInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ]),
                ),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          key: const ValueKey('weekly-rewards-continue'),
          onPressed: () => Navigator.pop(dialog),
          child: Text(dialog.choose('Continue', '继续')),
        ),
      ],
    ),
  );
}

class _AchievementUnlockRow extends StatelessWidget {
  const _AchievementUnlockRow({required this.unlock});

  final AchievementUnlockToast unlock;

  @override
  Widget build(BuildContext context) => Container(
        key: ValueKey(
          'weekly-achievement-${unlock.trackId}-${unlock.level}',
        ),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xffffedc8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sand.withValues(alpha: .65)),
        ),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: sand,
              shape: BoxShape.circle,
            ),
            child: Icon(_achievementIcon(unlock.trackId), color: panelInk),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.isChinese
                      ? unlock.titleZh
                      : _englishAchievementTitle(unlock.trackId),
                  style: const TextStyle(
                    color: gameInk,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lv.${unlock.level}',
                  style: const TextStyle(
                    color: softInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ]),
      );
}

String _breakthroughLabel(
  BuildContext context,
  WeeklyBreakthrough breakthrough,
) {
  if (breakthrough.isHighEnergy) {
    return context.choose(
      'High-energy bonus active!',
      '高精力加成已触发！',
    );
  }
  final label = switch (breakthrough.stat) {
    'academic' => context.choose('Academic', '学业'),
    'tech' => context.choose('Tech', '专业'),
    'social' => context.choose('Social', '人际'),
    _ => breakthrough.stat,
  };
  return context.choose(
    '$label hit ${breakthrough.threshold}!',
    '$label突破 ${breakthrough.threshold} 分！',
  );
}

Color _breakthroughColor(String stat) => switch (stat) {
      'academic' => const Color(0xffd8f3e9),
      'tech' => const Color(0xffdbeefa),
      'social' => const Color(0xffffddd8),
      _ => const Color(0xffffedc8),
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
