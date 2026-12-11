import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_activity_tab_map.dart';
import '../../domain/engine/campus_catalog_content.dart' show CampusTask;
import '../../domain/engine/campus_copy_config.dart'
    show
        CampusClassmateRoster,
        CampusMilestoneCopyCatalog,
        CampusSparkCopy,
        CampusTerms;
import '../../domain/engine/campus_local_outings.dart'
    show campusWeeklyInvitations, campusWeeklyOutings;
import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/campus_social.dart'
    show campusPeers, campusRecurringContacts, resolveCampusStoryNames;
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_task_card.dart';
import '../../domain/models/game.dart';
import '../campus_dashboard_action_option.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_options.dart' show campusActionCopy;
import 'campus_event_scene.dart';
import 'campus_home_profile.dart';
import 'campus_stat_value.dart' show CampusStatMark;
import 'campus_task_board.dart';

class CampusDashboardActionsTab {
  const CampusDashboardActionsTab({
    required Widget Function(CampusDashboardActionOption option,
            {bool flat, bool locked, String? lockedLabel})
        actionCard,
    required List<Widget> Function({
      required CampusDashboardActionOption restOption,
      required Map<String, List<CampusDashboardActionOption>> tabOptions,
    }) buildAreas,
    required List<CampusDashboardActionOption> Function(BuildContext)
        socialActions,
    required ValueGetter<int> activityAmbientCue,
    required VoidCallback advanceAmbientCue,
    required ValueGetter<CampusAppearance> appearance,
    required List<CampusDashboardActionOption> Function(BuildContext)
        baseActions,
    required ValueGetter<bool> busy,
    required ValueGetter<bool> campusTabActive,
    required ValueGetter<GameCatalog?> catalog,
    required this.context,
    required VoidCallback disarmOnScroll,
    required ValueGetter<VoidCallback?> editProfile,
    required CampusDashboardActionOption Function(QueuedCampusStory,
            {bool isMajor})
        eventOption,
    required String Function(BuildContext, String) listEnergyLabel,
    required List<CampusDashboardActionOption> Function(BuildContext)
        readyStoryActions,
    required Widget? Function() recoveryShortcut,
    required String Function() routeLabel,
    required ValueGetter<CampusRun> run,
    required ValueGetter<int> scrollDisarmToken,
    required Future<bool> Function(String action, String itemId,
            {bool itemFeedback})
        shopAction,
    required VoidCallback startCourseEditor,
    required ValueChanged<CampusTaskCard> startTaskCard,
    VoidCallback? onDismissSparkIntro,
    this.onPickProfessorForResearch,
  })  : _buildAreas = buildAreas,
        _socialActions = socialActions,
        _getActivityAmbientCue = activityAmbientCue,
        _advanceAmbientCue = advanceAmbientCue,
        _getAppearance = appearance,
        _baseActions = baseActions,
        _getBusy = busy,
        _getCampusTabActive = campusTabActive,
        _getCatalog = catalog,
        _disarmOnScroll = disarmOnScroll,
        _getEditProfile = editProfile,
        _eventOption = eventOption,
        _listEnergyLabel = listEnergyLabel,
        _readyStoryActions = readyStoryActions,
        _recoveryShortcut = recoveryShortcut,
        _routeLabel = routeLabel,
        _getRun = run,
        _getScrollDisarmToken = scrollDisarmToken,
        _shopAction = shopAction,
        _startCourseEditor = startCourseEditor,
        _startTaskCard = startTaskCard,
        _onDismissSparkIntro = onDismissSparkIntro;

  final List<Widget> Function({
    required CampusDashboardActionOption restOption,
    required Map<String, List<CampusDashboardActionOption>> tabOptions,
  }) _buildAreas;
  final List<CampusDashboardActionOption> Function(BuildContext) _socialActions;
  final ValueGetter<int> _getActivityAmbientCue;
  final VoidCallback _advanceAmbientCue;
  final ValueGetter<CampusAppearance> _getAppearance;
  final List<CampusDashboardActionOption> Function(BuildContext) _baseActions;
  final ValueGetter<bool> _getBusy;
  final ValueGetter<bool> _getCampusTabActive;
  final ValueGetter<GameCatalog?> _getCatalog;
  final BuildContext context;
  final VoidCallback _disarmOnScroll;
  final ValueGetter<VoidCallback?> _getEditProfile;
  final CampusDashboardActionOption Function(QueuedCampusStory, {bool isMajor})
      _eventOption;
  final String Function(BuildContext, String) _listEnergyLabel;
  final List<CampusDashboardActionOption> Function(BuildContext)
      _readyStoryActions;
  final Widget? Function() _recoveryShortcut;
  final String Function() _routeLabel;
  final ValueGetter<CampusRun> _getRun;
  final ValueGetter<int> _getScrollDisarmToken;
  final Future<bool> Function(String action, String itemId, {bool itemFeedback})
      _shopAction;
  final VoidCallback _startCourseEditor;
  final ValueChanged<CampusTaskCard> _startTaskCard;
  final VoidCallback? _onDismissSparkIntro;
  final Future<void> Function(CampusDashboardActionOption option)?
      onPickProfessorForResearch;

  int get _activityAmbientCue => _getActivityAmbientCue();
  CampusAppearance get _appearance => _getAppearance();
  bool get _busy => _getBusy();
  bool get _campusTabActive => _getCampusTabActive();
  GameCatalog? get _catalog => _getCatalog();
  VoidCallback? get _editProfile => _getEditProfile();
  CampusRun get run => _getRun();
  int get _scrollDisarmToken => _getScrollDisarmToken();

  Widget campusActivities() {
    final base = _baseActions(context);
    final researchUnlocked = run.totalWeekPlayed >= 3;
    final formalResearchOpen =
        researchUnlocked && campusHasResearchActionExperience(run);
    final offlineDemoOpen = campusCanRunOfflineDemo(run);
    const projectDirections = [
      'class',
      'research',
      'social',
      'club',
      'life',
      'work',
    ];
    final projectsByDirection = {
      for (final direction in projectDirections)
        direction: direction == 'research' && !formalResearchOpen
            ? const <QueuedCampusStory>[]
            : campusMajorProjectsForDirection(run, direction),
    };
    final projectIds = {
      for (final projects in projectsByDirection.values)
        for (final event in projects) event.id,
    };

    // Bucket maps for all 10 tabs: special/weekly events go on top of each tab.
    final specialsByTab = <String, List<CampusDashboardActionOption>>{
      for (final tab in CampusActivityTab.all) tab: [],
    };
    final regularsByTab = <String, List<CampusDashboardActionOption>>{
      for (final tab in CampusActivityTab.all) tab: [],
    };

    void addToTab(
      Map<String, List<CampusDashboardActionOption>> bucket,
      String tab,
      CampusDashboardActionOption option,
    ) {
      final resolvedTab =
          tab == CampusActivityTab.research && !researchUnlocked
              ? CampusActivityTab.study
              : tab;
      bucket[resolvedTab]!.add(option);
    }

    // 1. Place all IF opportunities exclusively in the Special tab.
    final stories = _readyStoryActions(context);
    for (final story in stories) {
      if (story.entryKind == CampusDashboardEntryKind.ifOpportunity) {
        final tab = tabForIfOpportunity(story.sceneSource);
        specialsByTab[tab]!.add(story);
      }
    }
    final currentWeek = run.totalWeekPlayed;
    final pendingById = {
      for (final pending in run.pendingExtraEvents) pending.eventId: pending,
    };
    final weeklyExtraEvents = peekCampusExtraEventsForWeek(run)
        .where((event) => !projectIds.contains(event.id))
        .toList()
      ..sort((a, b) {
        final pa = pendingById[a.id];
        final pb = pendingById[b.id];
        final dueA = pa?.dueWeek ??
            (currentWeek + a.deadlineWeeks - 1)
                .clamp(currentWeek, run.campaignWeeks);
        final dueB = pb?.dueWeek ??
            (currentWeek + b.deadlineWeeks - 1)
                .clamp(currentWeek, run.campaignWeeks);
        final byLimit = (dueA - currentWeek).compareTo(dueB - currentWeek);
        if (byLimit != 0) return byLimit;
        final freshA = (pa?.offeredWeek ?? currentWeek) >= currentWeek;
        final freshB = (pb?.offeredWeek ?? currentWeek) >= currentWeek;
        if (freshA != freshB) return freshA ? -1 : 1;
        return 0;
      });
    for (final event in weeklyExtraEvents) {
      final tab = tabForQueuedEvent(event);
      addToTab(specialsByTab, tab, _eventOption(event));
    }

    // 2. Major projects routed via audited tab map.
    for (final projects in projectsByDirection.values) {
      for (final event in projects) {
        final tab = tabForQueuedEvent(event);
        addToTab(specialsByTab, tab, _eventOption(event, isMajor: true));
      }
    }

    // 3. Friend milestone invitations -> Friends tab.
    final socialInviteIds = <String>{
      ...campusRecurringContacts.keys,
      for (final id in campusPeers.keys)
        if (!CampusClassmateRoster.legacyPeerToCore.containsKey(id)) id,
      ...run.crushIds,
    };
    for (final id in socialInviteIds) {
      if (!run.hasMetClassmate(id)) continue;
      final role = CampusMilestoneCopyCatalog.roleForNode(id);
      if (role == null) continue;
      final node = run.socialNetwork[id];
      if (node == null || node.pendingMilestoneLevels.isEmpty) continue;
      final level = node.pendingMilestoneLevels.first;
      final name = run.classmateName(id);
      final displayName = context.choose(name.$1, name.$2);
      final isCrush = run.crushIds.contains(id) || role == 'crush';
      final copy = CampusMilestoneCopyCatalog.forNode(id, level);
      final detail = context
          .choose(copy.setup.$1, copy.setup.$2)
          .replaceAll('{name}', displayName);
      addToTab(
        specialsByTab,
        CampusActivityTab.friends,
        (
          actionId: 'social',
          title: context.choose('Invite · $displayName', '邀约 · $displayName'),
          detail: detail,
          icon: isCrush
              ? Icons.favorite_rounded
              : Icons.mark_email_unread_outlined,
          sceneSource: CampusMilestoneCopyCatalog.sceneId(id, level),
          color: isCrush ? actionSocialInk : campusActionAccent('friends'),
          eventId: null,
          entryKind: CampusDashboardEntryKind.milestone,
        ),
      );
    }

    // 4. Core / regular options per tab.
    // Study
    addToTab(
      regularsByTab,
      CampusActivityTab.study,
      base.firstWhere((option) => option.actionId == 'class'),
    );

    // Research
    if (researchUnlocked) {
      final nextPaper = nextApprovedPaperEvent(run);
      if (nextPaper != null) {
        specialsByTab[CampusActivityTab.research]!.insert(
          0,
          (
            actionId: 'research',
            title: campusActionCopy(context, nextPaper.title),
            detail: campusActionCopy(context, nextPaper.bodyFor(run)),
            icon: Icons.edit_note_rounded,
            sceneSource: 'approved:${nextPaper.id}',
            color: sky,
            eventId: null,
            entryKind: CampusDashboardEntryKind.milestone,
          ),
        );
      }
      addToTab(
        regularsByTab,
        CampusActivityTab.research,
        base.firstWhere((option) => option.actionId == 'research'),
      );
      if (offlineDemoOpen) {
        addToTab(
          regularsByTab,
          CampusActivityTab.research,
          (
            actionId: 'research',
            title: context.choose('Run an idle GPU experiment', '用空闲显卡跑实验'),
            detail: context.choose(
                'Use the lab’s idle GPU window', '用实验室暂时空闲的 GPU 机时'),
            icon: Icons.computer_rounded,
            sceneSource: 'offlineDemo',
            color: sky,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
        );
      }
    }

    // Social (meet new friends — each encounter can only happen once)
    const newFriendEncounters = <({
      String slotId,
      String spotEn,
      String spotZh,
      String detailEn,
      String detailZh,
    })>[
      (
        slotId: 'che',
        spotEn: 'CCTE Cafe',
        spotZh: 'CCTE 咖啡吧',
        detailEn: 'Share a table at the CCTE coffee counter and make a new friend',
        detailZh: '在 CCTE 咖啡吧拼桌聊几句，认识一位新朋友',
      ),
      (
        slotId: 'maya',
        spotEn: 'Gen-Ed Class',
        spotZh: '通识课邻座',
        detailEn: 'Chat after class with someone in your general-ed course',
        detailZh: '下课顺路和邻座聊几句，认识一位新朋友',
      ),
      (
        slotId: 'he',
        spotEn: 'Library Lounge',
        spotZh: '图书馆中庭',
        detailEn: 'Strike up a conversation in the Library rest area',
        detailZh: '在图书馆休息区搭句话，认识一位新朋友',
      ),
      (
        slotId: 'yan',
        spotEn: 'Dayu Bay Lawn',
        spotZh: '湖畔草坪',
        detailEn: 'Chat with a fellow DKU student by the lake at dusk',
        detailZh: '傍晚在湖畔草坪聊上几句，认识一位新朋友',
      ),
    ];
    for (final enc in newFriendEncounters) {
      final met = run.hasMetClassmate(enc.slotId);
      final name = run.classmateName(enc.slotId);
      final displayName = context.choose(name.$1, name.$2);
      addToTab(
        regularsByTab,
        CampusActivityTab.social,
        (
          actionId: 'social',
          title: met
              ? context.choose('Met · $displayName', '已认识 · $displayName')
              : context.choose(
                  'Meet someone new · ${enc.spotEn}',
                  '认识新朋友 · ${enc.spotZh}',
                ),
          detail: met
              ? context.choose(
                  'Added to your contacts — invite $displayName anytime under Friends',
                  '已认识 $displayName，可在「朋友」里多次约出来',
                )
              : context.choose(enc.detailEn, enc.detailZh),
          icon: met
              ? Icons.how_to_reg_outlined
              : Icons.person_add_alt_1_outlined,
          sceneSource: 'peerInvite:${enc.slotId}',
          color: alert,
          eventId: null,
          entryKind: CampusDashboardEntryKind.ordinary,
        ),
      );
    }
    addToTab(
      regularsByTab,
      CampusActivityTab.social,
      base.firstWhere((option) => option.actionId == 'social'),
    );

    // Friends (known friends, crush walks, gaming together)
    for (final dateOpt
        in _socialActions(context).where((o) => o.sceneSource == 'dateMeet')) {
      addToTab(regularsByTab, CampusActivityTab.friends, dateOpt);
    }
    addToTab(
      regularsByTab,
      CampusActivityTab.friends,
      (
        actionId: 'life',
        title: context.choose('Hang out with friends', '和熟人一起玩'),
        detail: context.choose(
          'Play games or relax with friends',
          '约朋友开黑或放松',
        ),
        icon: Icons.sports_esports_outlined,
        sceneSource: 'dormCoop',
        color: alert,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
    );

    // Clubs
    for (final clubOpt in <CampusDashboardActionOption>[
      (
        actionId: 'club',
        title: context.choose('Robotics & Coding Club', '极客与算法社'),
        detail: context.choose(
            'Build demos, prep hackathons, and trade code tips',
            '打磨项目 Demo、组队黑客松、交流技术栈'),
        icon: Icons.memory_rounded,
        sceneSource: 'hackTeam',
        color: actionClubAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'club',
        title: context.choose('Music & Drama Society', '音乐与戏剧社'),
        detail: context.choose('Rehearse at the Theater for campus Open Mic',
            '在 Theater 排练，准备校园 Open Mic'),
        icon: Icons.music_note_rounded,
        sceneSource: 'clubMusical',
        color: actionClubAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'club',
        title: context.choose('Photography & Visual Arts', '摄影与视觉社'),
        detail: context.choose(
            'Campus photo walk and lighting critique by the lake',
            '湖畔扫街拍片、交流构图与后期调色'),
        icon: Icons.camera_alt_outlined,
        sceneSource: 'photoCrit',
        color: actionClubAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'club',
        title: context.choose('Running & Sports Club', '夜跑与运动社'),
        detail: context.choose(
            'Evening jog around Dayu Bay or badminton drills',
            '大渔湾夜跑打卡或体育馆羽毛球热身'),
        icon: Icons.directions_run_rounded,
        sceneSource: 'fridayRun',
        color: actionClubAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'club',
        title: context.choose('Board Game & Debate Club', '桌游与辩论社'),
        detail: context.choose(
            'Strategy tabletop rounds and mock policy debates',
            '策略桌游开局或模拟辩论热场'),
        icon: Icons.extension_outlined,
        sceneSource: 'bayBoardGame',
        color: actionClubAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      base.firstWhere((option) => option.actionId == 'club'),
    ]) {
      addToTab(regularsByTab, CampusActivityTab.clubs, clubOpt);
    }

    // Outings
    addToTab(
      regularsByTab,
      CampusActivityTab.outings,
      base.firstWhere((option) => option.actionId == 'life'),
    );
    if (run.totalWeekPlayed >= 2) {
      addToTab(
        regularsByTab,
        CampusActivityTab.outings,
        (
          actionId: 'life',
          title: context.choose('Weekend trip', '周边走走'),
          detail: context.choose('Take the bus out of campus', '坐车去校外走走'),
          icon: Icons.directions_bus_outlined,
          sceneSource: 'travel',
          color: const Color(0xff9c5a18),
          eventId: null,
          entryKind: CampusDashboardEntryKind.ordinary,
        ),
      );
    }

    // Work
    addToTab(
      regularsByTab,
      CampusActivityTab.work,
      base.firstWhere((option) => option.actionId == 'work'),
    );

    // 5. Weekly rotating outings & invitations routed to the top of each tab.
    final weeklyOutings = <CampusTask>{
      ...campusWeeklyOutings(run),
      ...campusWeeklyInvitations(run),
    };
    for (final outing in weeklyOutings) {
      final route = routeForOutingOrInvitation(
        outing.id,
        fallbackMetric: outing.metric,
      );
      final option = (
        actionId: route.actionId,
        title: resolveCampusStoryNames(
          run,
          campusActionCopy(context, outing.title),
          chinese: context.isChinese,
        ),
        detail: resolveCampusStoryNames(
          run,
          campusActionCopy(context, outing.detail),
          chinese: context.isChinese,
        ),
        icon: Icons.event_available_outlined,
        sceneSource: outing.id,
        color: campusActionAccent(route.tab),
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      );
      addToTab(specialsByTab, route.tab, option);
    }

    List<CampusDashboardActionOption> dedupeOptions(
        Iterable<CampusDashboardActionOption> items) {
      final out = <CampusDashboardActionOption>[];
      final seen = <String>{};
      for (final opt in items) {
        final k = '${opt.entryKind.name}|${opt.eventId ?? ''}|${opt.sceneSource}';
        if (seen.add(k)) out.add(opt);
      }
      return out;
    }

    final tabOptions = <String, List<CampusDashboardActionOption>>{
      for (final tab in CampusActivityTab.all)
        tab: dedupeOptions([
          ...specialsByTab[tab]!,
          ...regularsByTab[tab]!,
        ]),
    };

    return NotificationListener<ScrollStartNotification>(
      onNotification: (notification) {
        if (notification.dragDetails != null) {
          _disarmOnScroll();
        }
        return false;
      },
      child: SingleChildScrollView(
        key: const ValueKey('campus-daily-page'),
        primary: false,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CampusHomeProfile(
              run: run,
              catalog: _catalog,
              name: run.studentName,
              appearance: _appearance,
              activityRoute: 'Route · ${_routeLabel()}',
              onEdit: _busy ? null : _editProfile,
              onEditCourses: _busy || !run.canEditCurrentCourses
                  ? null
                  : _startCourseEditor,
            ),
            const SizedBox(height: 8),
            if (run.totalWeekPlayed == 1 &&
                run.counters.actionSlot == 0 &&
                run.roguelikeCounters['sparkIntroSeen'] != 1)
              _sparkIntroBanner(),
            ...[
              Padding(
                key: const ValueKey('campus-activity-heading'),
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(context.choose('Activities', '活动'),
                        style: campusHeading.copyWith(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: LayoutBuilder(
                          builder: (context, constraints) => Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Semantics(
                              button: true,
                              label: context.choose('Wave', '打招呼'),
                              child: InkWell(
                                key: const ValueKey(
                                    'campus-dashboard-player-stage'),
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                onTap: () => _advanceAmbientCue(),
                                child: CampusMiniWalk(
                                  key: const ValueKey('campus-activity-player'),
                                  appearance: _appearance,
                                  cue: run.seed + _activityAmbientCue,
                                  portraitMode: true,
                                  roamWidth:
                                      constraints.maxWidth.clamp(0.0, 168.0),
                                  active: _campusTabActive,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_recoveryShortcut() case final shortcut?) shortcut,
              CampusTaskBoard(
                run: run,
                showDailyCards: false,
                disarmToken: _scrollDisarmToken,
                onTask: _startTaskCard,
                costLabelForAction: (id) => _listEnergyLabel(context, id),
                onRefresh: () => _shopAction('roguelikeTaskBoardRefresh', ''),
                onUnlock: (itemId) =>
                    _shopAction('roguelikeTaskUnlock', itemId),
                beforeCards: const SizedBox.shrink(),
              ),
              const SizedBox(height: 9),
              ..._buildAreas(
                restOption: base.firstWhere((o) => o.actionId == 'rest'),
                tabOptions: tabOptions,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sparkIntroBanner() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        key: const ValueKey('campus-spark-intro-banner'),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: sparkMist.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sparkAccent.withValues(alpha: .32)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  CampusStatMark.spark.icon,
                  size: 16,
                  color: CampusStatMark.spark.color,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.choose(
                      '${CampusTerms.spark} & ${CampusTerms.hit}',
                      '火花与 ${CampusTerms.hit}',
                    ),
                    style: const TextStyle(
                      color: sparkAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 15,
                  color: flameComboAccent,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              CampusSparkCopy.introSummary(isZh: context.isChinese),
              style: const TextStyle(
                color: gameInk,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.32,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton(
                  key: const ValueKey('campus-spark-intro-details'),
                  onPressed: () => showCampusSparkHelp(context, run),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: sparkAccent,
                    side: BorderSide(color: sparkAccent.withValues(alpha: .42)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(context.choose('Details', '查看详情')),
                ),
                FilledButton(
                  key: const ValueKey('campus-spark-intro-dismiss'),
                  onPressed: _onDismissSparkIntro,
                  style: FilledButton.styleFrom(
                    backgroundColor: sparkAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(context.choose(CampusTerms.gotIt, '知道了')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
