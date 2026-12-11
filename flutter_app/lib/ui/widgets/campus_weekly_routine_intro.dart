import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart'
    show CampusBalanceConfig, CampusNetworkBalance, CampusSparkAndTaskBalance;
import '../../domain/engine/campus_copy_config.dart'
    show CampusSparkCopy, CampusTerms;
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart' show CampusStatMark;

/// Transition card shown at the start of each week before entering the fixed
/// weekly routine chain (core classes + weekly highlight/seasonal event),
/// previewing 2-3 auto-surfaced highlights for the week.
class CampusWeeklyRoutineIntroCard extends StatelessWidget {
  const CampusWeeklyRoutineIntroCard({
    super.key,
    required this.week,
    required this.courseCodes,
    this.preEventTitle,
    this.weeklyHighlights = const [],
    this.friendHighlights = const [],
    required this.onEnter,
  });

  final int week;
  final String courseCodes;
  final String? preEventTitle;
  final List<String> weeklyHighlights;
  final List<({String friendName, String eventTitle})> friendHighlights;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('campus-weekly-routine-intro'),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 14 * (1 - t)),
              child: child,
            ),
          ),
          child: Panel(
            color: panelInk,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: academicMist,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.event_note_rounded,
                        color: seafoam,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.choose('Week $week', '第 $week 周'),
                        style: campusHeading.copyWith(
                          fontSize: 17,
                          color: eventInk,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (courseCodes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.school_outlined,
                          size: 16,
                          color: seafoam,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.choose(
                              'Core class · $courseCodes',
                              '本周主课 · $courseCodes',
                            ),
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (preEventTitle != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: energyAccent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.choose(
                              'Weekly event · $preEventTitle',
                              '本周触发 · $preEventTitle',
                            ),
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (weeklyHighlights.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    key: const ValueKey('weekly-routine-highlights'),
                    padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                    decoration: BoxDecoration(
                      color: surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.choose('Limited-time events', '限时事件'),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final item in weeklyHighlights)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 5),
                                  child: Icon(
                                    Icons.circle,
                                    size: 5,
                                    color: seafoam,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    item,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: gameInk,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (friendHighlights.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    key: const ValueKey('weekly-routine-friend-highlights'),
                    padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                    decoration: BoxDecoration(
                      color: socialClayMist.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: CampusStatMark.social.color.withValues(alpha: .32),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.people_outline_rounded,
                              size: 14,
                              color: CampusStatMark.social.color,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              context.choose('From friends', '朋友带来的新事件'),
                              style: TextStyle(
                                color: CampusStatMark.social.color,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        for (final item in friendHighlights)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '${item.friendName} · ${item.eventTitle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: gameInk,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (week == 1) ...[
                  const SizedBox(height: 8),
                  const _SparkIntroQuickCard(),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('weekly-routine-enter'),
                  onPressed: onEnter,
                  child: Text(context.choose('Start', '开始')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SparkIntroQuickCard extends StatelessWidget {
  const _SparkIntroQuickCard();

  @override
  Widget build(BuildContext context) {
    Widget point(IconData icon, Color color, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: gameInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        );

    return Container(
      key: const ValueKey('weekly-routine-spark-intro'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(
        color: sparkMist.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sparkAccent.withValues(alpha: .28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CampusStatMark.spark.icon,
                size: 15,
                color: CampusStatMark.spark.color,
              ),
              const SizedBox(width: 5),
              Text(
                context.choose(
                  '${CampusTerms.spark} & ${CampusTerms.hit}',
                  '火花（${CampusTerms.spark}）与 ${CampusTerms.hit}',
                ),
                style: const TextStyle(
                  color: sparkAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.choose('Quick Guide', '玩法速览'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          point(
            CampusStatMark.spark.icon,
            CampusStatMark.spark.color,
            CampusSparkCopy.introSummary(isZh: context.isChinese),
          ),
          point(
            Icons.local_fire_department_rounded,
            flameComboAccent,
            context.choose(
              'Finish task board tasks to build ${CampusTerms.hit}. Reach ${CampusSparkAndTaskBalance.flowComboMilestoneFirst} and ${CampusSparkAndTaskBalance.flowComboMilestoneSecond} stacks for milestone rewards.',
              '完成任务板上的任务会叠 ${CampusTerms.hit} 并提高火花触发率。达到 ${CampusSparkAndTaskBalance.flowComboMilestoneFirst} 层与 ${CampusSparkAndTaskBalance.flowComboMilestoneSecond} 层自动触发里程碑奖励。',
            ),
          ),
          point(
            Icons.shield_outlined,
            seafoam,
            context.choose(
              'After ${CampusSparkAndTaskBalance.sparkHardPityStreak} missed rolls, the next eligible action is guaranteed to trigger Spark.',
              '连续 ${CampusSparkAndTaskBalance.sparkHardPityStreak} 次可触发的行动都没亮火花，下次同类行动必触发。',
            ),
          ),
          point(
            Icons.people_outline_rounded,
            CampusStatMark.social.color,
            context.choose(
              'Raising friend familiarity (Lv.2-4) unlocks referral side jobs & extra events; at Lv.${CampusNetworkBalance.passiveBuffMinLevel}+ friends grant passive direction buffs and +${(CampusBalanceConfig.riskSupportLevelBonus * 100).round()}% check odds.',
              '和朋友刷高熟络度（Lv.2-4）可解锁牵线外快与专属事件，Lv.${CampusNetworkBalance.passiveBuffMinLevel}+ 还会生效对应方向的常驻加成，并在高风险检定中额外给 +${(CampusBalanceConfig.riskSupportLevelBonus * 100).round()}% 胜率。',
            ),
          ),
        ],
      ),
    );
  }
}
