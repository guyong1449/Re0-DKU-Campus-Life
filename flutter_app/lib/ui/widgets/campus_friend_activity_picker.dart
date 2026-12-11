import 'package:flutter/material.dart';

import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_action_option.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_contact.dart';
import 'campus_event_scene.dart';
import 'campus_role_badge.dart';

/// Shows a compact activity picker when inviting a known classmate or professor
/// so the player can invite friends to eat, study, research, game, walk, or date.
Future<CampusDashboardActionOption?> showCampusFriendActivityPicker(
  BuildContext context, {
  required CampusRun run,
  required String displayName,
  required bool isProfessor,
  required bool isCrush,
}) {
  final researchUnlocked = run.totalWeekPlayed >= 3;
  final options = isProfessor
      ? <CampusDashboardActionOption>[
          (
            actionId: 'class',
            title: context.choose(
              'Office hours with $displayName',
              '找 $displayName 聊课（Office Hours）',
            ),
            detail: context.choose(
              'Ask course questions or review feedback',
              '问课业问题、聊作业或期中反馈',
            ),
            icon: Icons.mail_outline_rounded,
            sceneSource: 'officeMap',
            color: seafoam,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
          if (researchUnlocked)
            (
              actionId: 'research',
              title: context.choose(
                'Research chat with $displayName',
                '和 $displayName 聊科研进度',
              ),
              detail: context.choose(
                'Discuss experiments, direction, or readings',
                '聊实验进展、研究方向或文献思路',
              ),
              icon: Icons.science_outlined,
              sceneSource: 'lab',
              color: sky,
              eventId: null,
              entryKind: CampusDashboardEntryKind.ordinary,
            ),
          (
            actionId: 'social',
            title: context.choose(
              'Coffee chat with $displayName',
              '约 $displayName 喝咖啡聊近况',
            ),
            detail: context.choose(
              'Casual campus catch-up over coffee',
              '轻松聊聊规划、方向和校园生活',
            ),
            icon: Icons.coffee_outlined,
            sceneSource: 'alumniCoffee',
            color: actionSocialAccent,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
        ]
      : <CampusDashboardActionOption>[
          if (isCrush)
            (
              actionId: 'meal',
              title: context.choose('Walk & drink with $displayName',
                  '约 $displayName 单独散步'),
              detail: context.choose(
                '1-on-1 campus walk or drink',
                '湖边散步或买杯东西慢慢聊',
              ),
              icon: Icons.favorite_outline_rounded,
              sceneSource: 'dateMeet',
              color: actionSocialInk,
              eventId: null,
              entryKind: CampusDashboardEntryKind.ordinary,
            ),
          (
            actionId: 'social',
            title: context.choose('Eat together with $displayName',
                '约 $displayName 一起吃饭'),
            detail: context.choose(
              'Grab dinner at Dayu Bay or canteen',
              '去大渔湾或食堂拼桌吃顿饭',
            ),
            icon: Icons.ramen_dining_outlined,
            sceneSource: 'peerMeal',
            color: energyAccent,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
          (
            actionId: 'class',
            title: context.choose('Study together with $displayName',
                '约 $displayName 一起自习刷题'),
            detail: context.choose(
              'Library desk session & problem sets',
              '去图书馆或 AB 一起看书、过习题',
            ),
            icon: Icons.menu_book_outlined,
            sceneSource: 'gcc',
            color: seafoam,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
          if (researchUnlocked)
            (
              actionId: 'research',
              title: context.choose('Work on experiments with $displayName',
                  '约 $displayName 一起跑实验 / 聊项目'),
              detail: context.choose(
                'Debug code, check runs, or brainstorm',
                '一起看日志、调代码或碰项目想法',
              ),
              icon: Icons.science_outlined,
              sceneSource: 'lab',
              color: sky,
              eventId: null,
              entryKind: CampusDashboardEntryKind.ordinary,
            ),
          (
            actionId: 'life',
            title: context.choose('Play games & hang out with $displayName',
                '约 $displayName 开黑 / 打桌游'),
            detail: context.choose(
              'Co-op games, board games, or dorm hangout',
              '宿舍开黑、活动室桌游或放松聊天',
            ),
            icon: Icons.sports_esports_outlined,
            sceneSource: 'dormCoop',
            color: actionSocialAccent,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
          (
            actionId: 'life',
            title: context.choose('Stroll around campus with $displayName',
                '约 $displayName 出去走走'),
            detail: context.choose(
              'Take a break around Dayu Bay or campus',
              '大渔湾吹吹风或在校园里转一圈',
            ),
            icon: Icons.park_outlined,
            sceneSource: 'baySunset',
            color: actionLifeInk,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
        ];

  return showModalBottomSheet<CampusDashboardActionOption>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sheetContext.choose(
                'Invite $displayName to...',
                '约 $displayName 一起做什么？',
              ),
              style: campusHeading.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 10),
            for (final option in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Material(
                  color: surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                    side: BorderSide(color: option.color.withValues(alpha: .32)),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: () => Navigator.of(sheetContext).pop(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 9),
                      child: Row(
                        children: [
                          Icon(option.icon, size: 20, color: option.color),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: gameInk,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  option.detail,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: softInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              size: 18, color: option.color),
                        ],
                      ),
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

/// Shows a compact friend picker when launching an activity card "with a friend"
/// (Direction 2 of bidirectional friend invitations).
Future<String?> showCampusBringFriendPicker(
  BuildContext context, {
  required CampusRun run,
  required CampusAppearance appearance,
  required String activityTitle,
  required List<({String id, String name, bool isCrush})> friends,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.62,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sheetContext.choose(
                    'Who to go with',
                    '和谁一起',
                  ),
                  style: campusHeading.copyWith(fontSize: 15.5),
                ),
                const SizedBox(height: 10),
                for (final friend in friends)
                  Builder(builder: (_) {
                    final contact = campusContactById(run, friend.id);
                    final style = campusPersonStyle(
                      run,
                      contact.styleKey,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Material(
                        color: surfaceCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                          side: BorderSide(
                            color: friend.isCrush
                                ? actionSocialInk.withValues(alpha: .38)
                                : cardLine,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(11),
                          onTap: () => Navigator.of(sheetContext).pop(friend.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            child: Row(
                              children: [
                                CampusContactAvatar(
                                  friend.isCrush
                                      ? CampusBond.romance
                                      : CampusBond.friendship,
                                  size: 34,
                                  npc: style,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    friend.name,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: gameInk,
                                    ),
                                  ),
                                ),
                                Icon(
                                  friend.isCrush
                                      ? Icons.favorite_rounded
                                      : Icons.person_add_alt_1_rounded,
                                  size: 18,
                                  color: friend.isCrush
                                      ? actionSocialInk
                                      : seafoam,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Shows a light-flat professor picker for multi-professor research sessions.
/// Returns `'professor:<key>'` when the player picks a professor, or null.
Future<String?> showCampusPickProfessorSheet(
  BuildContext context, {
  required CampusRun run,
}) {
  final activeMentorKey = run.researchMentorKey;
  final entries = run.knownProfessors().entries.toList()
    ..sort((a, b) {
      final aActive = activeMentorKey != null && a.key == activeMentorKey;
      final bActive = activeMentorKey != null && b.key == activeMentorKey;
      if (aActive != bActive) return aActive ? -1 : 1;
      final aMentor = run.isResearchMentor(a.key);
      final bMentor = run.isResearchMentor(b.key);
      if (aMentor != bMentor) return aMentor ? -1 : 1;
      final aPts =
          run.socialNetwork['professor:${a.key}']?.familiarityPoints ?? 0;
      final bPts =
          run.socialNetwork['professor:${b.key}']?.familiarityPoints ?? 0;
      if (aPts != bPts) return bPts.compareTo(aPts);
      return a.key.compareTo(b.key);
    });

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.62,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sheetContext.choose(
                    'Choose professor for research',
                    '选择一起做科研的教授',
                  ),
                  style: campusHeading.copyWith(fontSize: 15.5),
                ),
                const SizedBox(height: 10),
                for (final entry in entries)
                  Builder(builder: (_) {
                    final contactId = 'professor:${entry.key}';
                    final displayName = run.displayNameFor(
                      contactId,
                      chinese: sheetContext.isChinese,
                    );
                    final isMentor = run.isResearchMentor(entry.key);
                    final isActive =
                        activeMentorKey != null && entry.key == activeMentorKey;
                    final firstCourse = entry.value.courses.firstOrNull;
                    final code = firstCourse == null
                        ? null
                        : courseCode(firstCourse);
                    final sessions =
                        run.roguelikeCounters['researchWithProf:${entry.key}'] ??
                            0;
                    final pts =
                        run.socialNetwork[contactId]?.familiarityPoints ?? 0;
                    final style = campusPersonStyle(run, contactId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Material(
                        color: surfaceCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                          side: BorderSide(
                            color: isActive
                                ? sky.withValues(alpha: .55)
                                : isMentor
                                    ? sky.withValues(alpha: .32)
                                    : cardLine,
                          ),
                        ),
                        child: InkWell(
                          key: ValueKey('pick-prof-row-${entry.key}'),
                          borderRadius: BorderRadius.circular(11),
                          onTap: () => Navigator.of(sheetContext).pop(contactId),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            child: Row(
                              children: [
                                CampusContactAvatar(
                                  CampusBond.mentor,
                                  size: 36,
                                  npc: style,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: gameInk,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Wrap(
                                        spacing: 5,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          if (code != null && code.isNotEmpty)
                                            Text(
                                              code,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: softInk,
                                              ),
                                            ),
                                          if (isMentor)
                                            CampusRoleBadge(
                                              kind: CampusRoleKind.mentor,
                                              label: sheetContext.choose(
                                                  'Mentor', '导师'),
                                            ),
                                          if (isActive)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: sky.withValues(alpha: .14),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                sheetContext.choose(
                                                    'Active', '当前'),
                                                style: const TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: sky,
                                                ),
                                              ),
                                            ),
                                          if (sessions > 0)
                                            Text(
                                              sheetContext.choose(
                                                '$sessions ${sessions == 1 ? 'session' : 'sessions'}',
                                                '共 $sessions 次科研',
                                              ),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: softInk,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CampusAffinityBadge(points: pts),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
