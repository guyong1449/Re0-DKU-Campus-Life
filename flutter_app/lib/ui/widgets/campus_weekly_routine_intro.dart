import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart';

/// Transition card shown at the start of each week before entering the fixed
/// weekly routine chain (core classes + weekly highlight/seasonal event),
/// preventing the UI from flashing the free-choice dashboard or jumping abruptly
/// into a course screen.
class CampusWeeklyRoutineIntroCard extends StatelessWidget {
  const CampusWeeklyRoutineIntroCard({
    super.key,
    required this.week,
    required this.courseCodes,
    this.preEventTitle,
    required this.onEnter,
  });

  final int week;
  final String courseCodes;
  final String? preEventTitle;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Center(
      key: const ValueKey('campus-weekly-routine-intro'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduced ? 1 : 0, end: 1),
          duration: reduced ? Duration.zero : const Duration(milliseconds: 380),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.choose(
                              'Week $week · Weekly Routine',
                              'Week $week · 本周例行事务',
                            ),
                            style: campusHeading.copyWith(
                              fontSize: 17,
                              color: eventInk,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.choose(
                              'Wrap up this week’s routine before free-choice activities',
                              '先完成本周固定安排，再进入自由活动时间',
                            ),
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 12,
                            ),
                          ),
                        ],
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
                              '本周例行主课 · $courseCodes',
                            ),
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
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
                              '本周固定触发 · $preEventTitle',
                            ),
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const ValueKey('weekly-routine-enter'),
                  onPressed: onEnter,
                  child: Text(
                    context.choose('Start weekly routine', '进入本周例行'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
