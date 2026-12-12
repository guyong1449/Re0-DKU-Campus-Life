import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart';

typedef CampusWeekNoticeLine = ({
  IconData icon,
  Color color,
  String text,
  String? detail,
  Widget? detailWidget,
});

Widget buildCampusWeekNoticeContent(
  BuildContext context, {
  required String label,
  required List<CampusWeekNoticeLine> lines,
  required VoidCallback onFinished,
  required bool isCelebration,
  required bool isAchievementBar,
  required Color barAccent,
  required Animation<double> pop,
}) {
  return GestureDetector(
    onTap: onFinished,
    child: Semantics(
      key: ValueKey(label),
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
                          Icon(
                            label == 'item-drop-strip'
                                ? Icons.card_giftcard_rounded
                                : Icons.emoji_events_rounded,
                            size: 14,
                            color: gameInk,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label == 'item-drop-strip'
                                  ? context.choose('ITEM OBTAINED', '获得新物品')
                                  : context.choose(
                                      'ACHIEVEMENT UNLOCKED', '成就达成'),
                              style: campusHeading.copyWith(
                                color: gameInk,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final line in lines)
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: isCelebration ? 8 : 4),
                      child: Row(
                        children: [
                          ScaleTransition(
                            scale: pop,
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
                                    fontWeight:
                                        label == 'campus-low-energy-chatter'
                                            ? FontWeight.w400
                                            : FontWeight.w900,
                                    height: 1.3,
                                  ),
                                ),
                                if (line.detailWidget case final detailWidget?) ...[
                                  SizedBox(height: isCelebration ? 5 : 3),
                                  if (isCelebration)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 9, vertical: 3.5),
                                      decoration: BoxDecoration(
                                        color: line.color.withValues(alpha: .12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: detailWidget,
                                    )
                                  else
                                    detailWidget,
                                ] else if (line.detail case final detail?) ...[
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
