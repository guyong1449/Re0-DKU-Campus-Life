import 'package:flutter/material.dart';

import '../../domain/engine/campus_research_state.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_action_option.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';
import 'campus_role_badge.dart';

typedef _FriendActivityGroup = ({
  CampusDashboardActionOption summary,
  List<CampusDashboardActionOption> places,
});

/// Shows a two-step picker when inviting a known classmate or professor:
/// Step 1 picks the activity; Step 2 picks the specific location to go.
Future<CampusDashboardActionOption?> showCampusFriendActivityPicker(
  BuildContext context, {
  required CampusRun run,
  required String? Function(CampusDashboardActionOption) moneyLockLabel,
  required String displayName,
  required bool isProfessor,
  required bool isCrush,
}) {
  final researchUnlocked = run.totalWeekPlayed >= 3;
  final groups = isProfessor
      ? <_FriendActivityGroup>[
          (
            summary: (
              actionId: 'class',
              title: context.choose(
                'Office hours',
                '聊课（Office Hours）',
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
            places: [
              (
                actionId: 'class',
                title: context.choose('Faculty office', '教授办公室'),
                detail: context.choose(
                  'Drop by the office for course questions & feedback',
                  '去办公室问课业问题、聊作业或期中反馈',
                ),
                icon: Icons.meeting_room_outlined,
                sceneSource: 'officeMap',
                color: seafoam,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'class',
                title: context.choose('Lecture hall / Q&A', '讲座与学术交流区'),
                detail: context.choose(
                  'Follow up on extended topics after a talk',
                  '顺着讲座或课程延伸问题继续请教',
                ),
                icon: Icons.co_present_outlined,
                sceneSource: 'approved:acad:guestLecture',
                color: seafoam,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
            ],
          ),
          if (researchUnlocked)
            (
              summary: (
                actionId: 'research',
                title: CampusResearchState.of(run).hasProfessorResearch
                    ? context.choose('Talk about research', '聊科研进度')
                    : context.choose('Ask to join research lab', '联系进组做科研'),
                detail: CampusResearchState.of(run).hasProfessorResearch
                    ? context.choose(
                        'Discuss experiments, direction, or readings',
                        '聊实验进展、研究方向或文献思路',
                      )
                    : context.choose(
                        'Email to start professor-mentored research',
                        '发邮件申请进组，开启跟教授做的科研线',
                      ),
                icon: Icons.science_outlined,
                sceneSource: 'lab',
                color: sky,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              places: [
                (
                  actionId: 'research',
                  title: context.choose('IB Research Lab', 'IB 实验室'),
                  detail: context.choose(
                    'Review experiment progress, configs, or lab onboarding',
                    '去实验室聊实验进展、研究方向或进组安排',
                  ),
                  icon: Icons.science_outlined,
                  sceneSource: 'lab',
                  color: sky,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
              ],
            ),
          (
            summary: (
              actionId: 'social',
              title: context.choose(
                'Coffee chat',
                '喝咖啡聊近况',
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
            places: [
              (
                actionId: 'social',
                title: context.choose('Campus coffee corner', '校内咖啡区'),
                detail: context.choose(
                  'Grab a coffee and chat about plans & life',
                  '喝杯咖啡轻松聊聊规划和近况',
                ),
                icon: Icons.coffee_outlined,
                sceneSource: 'alumniCoffee',
                color: actionSocialAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'social',
                title: context.choose('CCTW lunch table', 'CCTW 食堂午餐'),
                detail: context.choose(
                  'Have lunch together and talk about future directions',
                  '约一顿午饭顺便请教后续方向',
                ),
                icon: Icons.restaurant_outlined,
                sceneSource: 'approved:acad:profLunch',
                color: actionSocialAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
            ],
          ),
        ]
      : <_FriendActivityGroup>[
          if (isCrush)
            (
              summary: (
                actionId: 'meal',
                title: context.choose('Walk and get a drink', '单独散步'),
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
              places: [
                (
                  actionId: 'meal',
                  title: context.choose('Water Pavilion', '湖心亭水边'),
                  detail: context.choose(
                    'Stroll side by side along the water pavilion',
                    '去湖心亭水边吹风、沿步道慢慢散步',
                  ),
                  icon: Icons.water_outlined,
                  sceneSource: 'dateMeet',
                  color: actionSocialInk,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
                (
                  actionId: 'life',
                  title: context.choose('Campus Garden', '校园花园'),
                  detail: context.choose(
                    'Take a quiet afternoon walk through the garden',
                    '午后在校园花园里慢慢走一圈',
                  ),
                  icon: Icons.local_florist_outlined,
                  sceneSource: 'approved:outing:gardenWalk',
                  color: actionSocialInk,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
                (
                  actionId: 'life',
                  title: context.choose('Lakeside Track', '环湖跑道'),
                  detail: context.choose(
                    'Walk along the lakeside track at night',
                    '晚上沿环湖跑道散步聊天',
                  ),
                  icon: Icons.nights_stay_outlined,
                  sceneSource: 'approved:outing:nightRun',
                  color: actionSocialInk,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
                (
                  actionId: 'life',
                  title: context.choose('Dayu Bay Boardwalk', '大渔湾木栈道'),
                  detail: context.choose(
                    'Watch the sunset reflection by Dayu Bay',
                    '傍晚去大渔湾木栈道吹风看晚霞',
                  ),
                  icon: Icons.wb_twilight_rounded,
                  sceneSource: 'baySunset',
                  color: actionSocialInk,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
              ],
            ),
          (
            summary: (
              actionId: 'social',
              title: context.choose('Eat together', '一起吃饭'),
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
            places: [
              (
                actionId: 'social',
                title: context.choose('Dayu Bay Bistro', '大渔湾小馆'),
                detail: context.choose(
                  'Sit-down dinner at Dayu Bay & convenience store stop',
                  '在大渔湾吃晚饭，顺路逛趟便利店',
                ),
                icon: Icons.storefront_outlined,
                sceneSource: 'peerMeal',
                color: energyAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'social',
                title: context.choose('Mammamia! Pizzeria', 'Mammamia! 披萨'),
                detail: context.choose(
                  'Wood-fired pizza night at Dayu Bay',
                  '去大渔湾吃窑烤披萨聚餐',
                ),
                icon: Icons.local_pizza_outlined,
                sceneSource: 'approved:outing:mammamiaPizza',
                color: energyAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'social',
                title: context.choose('Goobne Chicken', 'Goobne 烤鸡'),
                detail: context.choose(
                  'Crispy roast chicken and easy conversation',
                  '去大渔湾烤鸡店边吃边聊',
                ),
                icon: Icons.restaurant_outlined,
                sceneSource: 'approved:outing:goobneChicken',
                color: energyAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'meal',
                title: context.choose('CCTW Canteen', 'CCTW 食堂'),
                detail: context.choose(
                  'Grab a hot meal on campus before the next class',
                  '回校内食堂拼桌吃热菜',
                ),
                icon: Icons.ramen_dining_outlined,
                sceneSource: 'noodlePickup',
                color: energyAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
            ],
          ),
          (
            summary: (
              actionId: 'class',
              title: context.choose('Study together', '一起自习刷题'),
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
            places: [
              (
                actionId: 'class',
                title: context.choose('AB Classroom', 'AB 教室'),
                detail: context.choose(
                  'Stay after class to review notes and problem sets',
                  '下课留在 AB 教室整理笔记、刷选做题',
                ),
                icon: Icons.menu_book_outlined,
                sceneSource: 'gcc',
                color: seafoam,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'class',
                title: context.choose('Library', 'Library 图书馆'),
                detail: context.choose(
                  'Read papers and compare notes at a quiet desk',
                  '去图书馆看文献、核对难点',
                ),
                icon: Icons.local_library_outlined,
                sceneSource: 'approved:workshop:reading',
                color: seafoam,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'class',
                title: context.choose('IB Study Room', 'IB 研讨室'),
                detail: context.choose(
                  'Work through code and derivations on the whiteboard',
                  '在研讨室对着白板和代码一起推演',
                ),
                icon: Icons.code_rounded,
                sceneSource: 'approved:workshop:code',
                color: seafoam,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
            ],
          ),
          if (researchUnlocked)
            (
              summary: (
                actionId: 'research',
                title: context.choose('Work on experiments', '一起跑实验 / 聊项目'),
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
              places: [
                (
                  actionId: 'research',
                  title: context.choose('IB Research Lab', 'IB 实验室'),
                  detail: context.choose(
                    'SSH into the cluster, check queues & configs',
                    '连实验室集群看队列、核对实验配置',
                  ),
                  icon: Icons.science_outlined,
                  sceneSource: 'lab',
                  color: sky,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
                (
                  actionId: 'research',
                  title: context.choose('IB GPU Node', 'IB 服务器 GPU 节点'),
                  detail: context.choose(
                    'Grab an idle GPU node for a quick run',
                    '趁节点空闲跑一轮实验验证',
                  ),
                  icon: Icons.memory_rounded,
                  sceneSource: 'offlineDemo',
                  color: sky,
                  eventId: null,
                  entryKind: CampusDashboardEntryKind.ordinary,
                ),
              ],
            ),
          (
            summary: (
              actionId: 'life',
              title: context.choose('Play games and hang out', '开黑 / 打桌游'),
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
            places: [
              (
                actionId: 'life',
                title: context.choose('Dorm Room', '宿舍'),
                detail: context.choose(
                  'Jump into a co-op lobby back in the dorm',
                  '回宿舍联机开黑放松一局',
                ),
                icon: Icons.headset_mic_outlined,
                sceneSource: 'dormCoop',
                color: actionSocialAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Dayu Bay Board Game Cafe', '大渔湾桌游店'),
                detail: context.choose(
                  'Play a round of board games at Dayu Bay',
                  '去大渔湾桌游吧开一局',
                ),
                icon: Icons.casino_outlined,
                sceneSource: 'approved:outing:bayBoardGame',
                color: actionSocialAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Shopping Mall Arcade', '商场电玩城'),
                detail: context.choose(
                  'Play a few arcade rounds off campus',
                  '去商场电玩城打几局放松',
                ),
                icon: Icons.sports_esports_outlined,
                sceneSource: 'approved:outing:arcadePlay',
                color: actionSocialAccent,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
            ],
          ),
          (
            summary: (
              actionId: 'life',
              title: context.choose('Hang out / Go for a walk', '出去玩 / 走走'),
              detail: context.choose(
                'Dayu Bay, garden, gallery, pool, or into town',
                '大渔湾、花园、展厅、泳池或进城逛逛',
              ),
              icon: Icons.park_outlined,
              sceneSource: 'baySunset',
              color: actionLifeInk,
              eventId: null,
              entryKind: CampusDashboardEntryKind.ordinary,
            ),
            places: [
              (
                actionId: 'life',
                title: context.choose('Dayu Bay Boardwalk', '大渔湾木栈道'),
                detail: context.choose(
                  'Catch the evening breeze and sunset by the water',
                  '傍晚去大渔湾木栈道吹风看晚霞',
                ),
                icon: Icons.wb_twilight_rounded,
                sceneSource: 'baySunset',
                color: actionLifeInk,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Campus Garden', '校园花园'),
                detail: context.choose(
                  'Stroll through the campus garden in the afternoon',
                  '午后在校园花园里转一圈',
                ),
                icon: Icons.local_florist_outlined,
                sceneSource: 'approved:outing:gardenWalk',
                color: actionLifeInk,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Art Gallery', '艺术展厅'),
                detail: context.choose(
                  'Visit the campus exhibition gallery together',
                  '去展厅安静看个展',
                ),
                icon: Icons.palette_outlined,
                sceneSource: 'approved:outing:galleryTour',
                color: actionLifeInk,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Sports Center Pool', '体育馆泳池'),
                detail: context.choose(
                  'Swim a few laps to shake off the week',
                  '去体育馆游几圈放松一下',
                ),
                icon: Icons.pool_outlined,
                sceneSource: 'approved:outing:poolSwim',
                color: actionLifeInk,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Arts Building Piano Room', '艺术楼琴房'),
                detail: context.choose(
                  'Drop by a practice room for a bit of music',
                  '去艺术楼琴房听会儿琴',
                ),
                icon: Icons.piano_outlined,
                sceneSource: 'approved:outing:pianoRoom',
                color: actionLifeInk,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
              (
                actionId: 'life',
                title: context.choose('Bus into Suzhou', '坐公交进城逛逛'),
                detail: context.choose(
                  'Hop on the bus outside the gate and wander around town',
                  '从校门口坐公交进城随便逛逛',
                ),
                icon: Icons.directions_bus_outlined,
                sceneSource: 'travel',
                color: actionLifeInk,
                eventId: null,
                entryKind: CampusDashboardEntryKind.ordinary,
              ),
            ],
          ),
        ];

  _FriendActivityGroup? selectedGroup;

  return showModalBottomSheet<CampusDashboardActionOption>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final activeGroup = selectedGroup;
        final visibleOptions = activeGroup == null
            ? [for (final g in groups) g.summary]
            : activeGroup.places;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (activeGroup != null) ...[
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                                width: 32, height: 32),
                            icon: const Icon(Icons.arrow_back_rounded,
                                size: 20, color: gameInk),
                            onPressed: () =>
                                setSheetState(() => selectedGroup = null),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            activeGroup == null
                                ? sheetContext.choose(
                                    'Invite $displayName to...',
                                    '约 $displayName 一起做什么？',
                                  )
                                : sheetContext.choose(
                                    'Where to go · ${activeGroup.summary.title}',
                                    '选去哪里 · ${activeGroup.summary.title}',
                                  ),
                            style: campusHeading.copyWith(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < visibleOptions.length; i++)
                      Builder(builder: (_) {
                        final option = visibleOptions[i];
                        final lockLabel = activeGroup == null
                            ? null
                            : moneyLockLabel(option);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Material(
                            color: surfaceCard,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                              side: BorderSide(
                                  color: option.color.withValues(alpha: .32)),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: lockLabel != null
                                  ? null
                                  : () {
                                      if (activeGroup == null) {
                                        setSheetState(
                                            () => selectedGroup = groups[i]);
                                      } else {
                                        Navigator.of(sheetContext).pop(option);
                                      }
                                    },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 9),
                                child: Row(
                                  children: [
                                    Icon(option.icon,
                                        size: 20, color: option.color),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                          if (lockLabel != null)
                                            Text(lockLabel,
                                                style: const TextStyle(
                                                  color: moneyAccent,
                                                  fontSize: 11.5,
                                                )),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      lockLabel == null
                                          ? Icons.chevron_right_rounded
                                          : Icons.lock_outline_rounded,
                                      size: 18,
                                      color: option.color,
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
        );
      },
    ),
  );
}

/// Shows a compact friend picker when launching an activity card "with a friend"
/// (Direction 2 of bidirectional friend invitations).
Future<String?> showCampusBringFriendPicker(
  BuildContext context, {
  required CampusRun run,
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
                    final styleKey = run.person(friend.id).styleKey;
                    final style = campusPersonStyle(
                      run,
                      styleKey,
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
