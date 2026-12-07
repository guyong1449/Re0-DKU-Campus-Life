part of 'campus_pages.dart';

typedef _RoguelikeActionOption = ({
  String actionId,
  String title,
  String detail,
  IconData icon,
  String sceneSource,
  Color color,
  String? eventId,
  bool forceDialogue,
});

class CampusRoguelikeDashboard extends StatefulWidget {
  const CampusRoguelikeDashboard({
    super.key,
    required this.run,
    required this.appearance,
    required this.onHome,
    required this.onAction,
    this.achievementStateJson = const {},
    this.initialTab,
    this.editCoursesOnOpen = false,
    this.onEditProfile,
    this.onSettleAction,
    this.onDiscoverScene,
    this.onRenameContact,
    this.onRiskInsight,
    this.catalog,
    this.onNewRun,
    this.readSettledRun,
    this.readAchievementState,
    this.onCourses,
    this.onWeekendShopPromptSeen,
    this.onShopAction,
  });

  final CampusRun run;
  final CampusTab? initialTab;
  final bool editCoursesOnOpen;
  final VoidCallback? onEditProfile;
  final CampusAppearance appearance;
  final Map<String, dynamic> achievementStateJson;
  final GameCatalog? catalog;
  final VoidCallback onHome;
  final Future<void> Function()? onNewRun;
  final Future<bool> Function(String taskId) onAction;
  final Future<bool> Function(String taskId, CampusRun draft)? onSettleAction;
  final Future<bool> Function(String actionId, String source, String eventId,
      String sceneKey, int week)? onDiscoverScene;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final Future<bool> Function(String itemId, String sceneId, String choiceId)?
      onRiskInsight;
  final CampusRun? Function()? readSettledRun;
  final Map<String, dynamic>? Function()? readAchievementState;
  final Future<bool> Function(List<String> courseIds)? onCourses;
  final Future<bool> Function()? onWeekendShopPromptSeen;
  final Future<bool> Function(String action, String itemId)? onShopAction;

  @override
  State<CampusRoguelikeDashboard> createState() =>
      _CampusRoguelikeDashboardState();
}

// One set of destinations for both saved-game shortcuts and in-game tabs.
enum CampusTab { campus, courses, shop, collection }

class CampusBottomNavigation extends StatelessWidget {
  const CampusBottomNavigation({
    super.key,
    this.current,
    required this.onSelect,
  });

  final CampusTab? current;
  final ValueChanged<CampusTab>? onSelect;

  @override
  Widget build(BuildContext context) => NavigationBar(
        key: ValueKey(current == null
            ? 'campus-home-navigation'
            : 'campus-play-navigation'),
        selectedIndex: current?.index ?? 0,
        indicatorColor: current == null ? Colors.transparent : null,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: onSelect == null
            ? null
            : (index) => onSelect!(CampusTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.location_city_outlined),
            selectedIcon: current == null
                ? null
                : const Icon(Icons.location_city_rounded),
            label: context.choose('Campus', '校园'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: context.choose('Courses', '课表'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront_rounded),
            label: context.choose('Shop', '小卖部'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.collections_bookmark_outlined),
            selectedIcon: const Icon(Icons.collections_bookmark_rounded),
            label: context.choose('Collection', '收藏'),
          ),
        ],
      );
}

class _WeekNoticeSlot extends StatelessWidget {
  const _WeekNoticeSlot({required this.notices});

  final CampusWeekNotices notices;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Widget?>(
        valueListenable: notices,
        builder: (_, notice, __) =>
            IgnorePointer(child: notice ?? const SizedBox.shrink()),
      );
}

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  late AchievementState _achievementState;
  CampusTask? _activeTask;
  CampusWeeklyClassSession? _activeWeeklyClass;
  bool _weeklyClassScheduled = false;
  bool _weeklyFestivalScheduled = false;
  bool _energyGuideScheduled = false;

  Widget _energyGuideBullets(BuildContext context, {bool showHint = false}) {
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    const floor = CampusRoguelikeEngine.exhaustedRecoveryFloor;
    final items = [
      (
        context.choose('Action cost', '行动消耗'),
        context.choose(
          'Study, research, and work cost 18–20 energy; light activities cost 12, and meals restore energy.',
          '学习、科研与打工消耗 18–20 精力；轻活动消耗 12，吃饭可恢复精力。',
        ),
      ),
      (
        context.choose('Return to dorm', '回宿舍休整'),
        context.choose(
          'Rest after ≤1 action to refill to $cap with +15% spark on your next 2 actions; after 2+ actions, you recover part of your energy.',
          '本周行动 ≤1 次早休可回满 $cap 并获前 2 次火花 +15%；行动 2 次以上则按剩余精力部分恢复。',
        ),
      ),
      (
        context.choose('Running out of energy', '精力耗尽'),
        context.choose(
          'You can still finish a key event when low, but hitting 0 ends the week right away and resets next week to 50% of cap (floor $floor).',
          '低精力时仍可强行完成关键事件，但归零会直接结束本周，下周只恢复上限的 50%（保底 $floor）。',
        ),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 5, right: 6),
                child: Icon(Icons.circle, size: 5, color: energyAccent),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items[i].$1,
                      style: const TextStyle(
                        color: gameInk,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[i].$2,
                      style: const TextStyle(
                        color: softInk,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (showHint) ...[
          const SizedBox(height: 10),
          Text(
            context.choose(
              'Tap "?" at the top right anytime to reopen these tips.',
              '随时可点右上角「？」重新查看。',
            ),
            style: const TextStyle(color: softInk, fontSize: 11.5),
          ),
        ],
      ],
    );
  }

  void _showEnergyRulesDialog() {
    run.roguelikeCounters['energyGuideSeen'] = 1;
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('campus-energy-rules-dialog'),
        backgroundColor: panelInk,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: cardLine),
        ),
        title: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 18, color: energyAccent),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                dialog.choose('Energy & rest tips', '精力与休整小贴士'),
                style: campusHeading.copyWith(fontSize: 15),
              ),
            ),
          ],
        ),
        content: _energyGuideBullets(dialog, showHint: true),
        actions: [
          TextButton(
            key: const ValueKey('campus-energy-guide-dismiss'),
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(dialog.choose('Got it', '知道了')),
          ),
        ],
      ),
    );
  }

  void _scheduleEnergyGuideDialog() {
    if (_energyGuideScheduled) return;
    final shouldShow = _selectedTab == CampusTab.campus &&
        !_busy &&
        !_weekendPromptScheduled &&
        _activeTask == null &&
        !_courseSelectionRequired &&
        !CampusWeeklyClassEngine.needsClass(run) &&
        _availableFestival == null &&
        run.totalWeekPlayed == 1 &&
        _actionSlot == 1 &&
        (run.roguelikeCounters['energyGuideSeen'] ?? 0) == 0;
    if (!shouldShow) return;
    _energyGuideScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _energyGuideScheduled = false;
      if (!mounted || (run.roguelikeCounters['energyGuideSeen'] ?? 0) != 0) {
        return;
      }
      _showEnergyRulesDialog();
    });
  }
  Future<void> _quickSkipWeeklyClasses() async {
    if (_activeWeeklyClass == null || _settlingChoice || _eventSettled) return;
    setState(() => _settlingChoice = true);
    final dispatch = widget.onSettleAction;
    var latest = run;
    while (CampusWeeklyClassEngine.needsClass(latest)) {
      final notesCost =
          CampusWeeklyClassEngine.energyCost(latest, WeeklyClassBuff.notes);
      final buff = latest.energy >= notesCost
          ? WeeklyClassBuff.notes
          : WeeklyClassBuff.skip;
      final draft =
          dispatch == null ? latest : CampusRun.fromJson(latest.toJson());
      final saved = dispatch == null
          ? CampusWeeklyClassEngine.settle(draft, buff)
          : await dispatch(buff.choiceId, draft);
      if (!mounted) return;
      if (!saved) {
        setState(() => _settlingChoice = false);
        return;
      }
      latest = widget.readSettledRun?.call() ?? draft;
    }
    setState(() {
      _settlingChoice = false;
      _activeWeeklyClass = null;
      _activeTask = null;
      _dialogue = null;
      _eventSettlement = null;
      _settledEventRun = null;
      _busy = false;
    });
  }

  bool get _canOpenWeeklyClass =>
      _selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendPromptScheduled &&
      _activeTask == null &&
      CampusWeeklyClassEngine.needsClass(run);

  ApprovedCampusEvent? get _availableFestival {
    final event = autoFestivalForWeek(run);
    if (event == null) return null;
    return event.dialogueFor(run).choices
            .any((choice) => choiceMeetsStatRequirements(run, choice))
        ? event
        : null;
  }

  bool get _canOpenWeeklyFestival =>
      _selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendPromptScheduled &&
      _activeTask == null &&
      !CampusWeeklyClassEngine.needsClass(run) &&
      !_courseSelectionRequired &&
      _availableFestival != null;

  void _scheduleWeeklyFestival() {
    if (_weeklyFestivalScheduled || !_canOpenWeeklyFestival) return;
    _weeklyFestivalScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weeklyFestivalScheduled = false;
      if (!mounted || !_canOpenWeeklyFestival) return;
      final festival = _availableFestival;
      if (festival == null) return;
      final sceneKey = festival.sceneKeyFor(run);
      final dialogue = festival.dialogueFor(run);
      run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
      recordApprovedCampusVisit(run, festival, 'life', sceneKey);
      setState(() {
        _busy = true;
        _pendingActionId = 'life';
        _pendingEventId = null;
        _pendingTaskCardId = null;
        _pendingForceDialogue = false;
        _activeSceneOccurrence = run.sceneSeenCount(festival.id).clamp(1, 1 << 30);
        _dialogue = dialogue;
        _activeTask = CampusTask(
          sceneKey,
          festival.title,
          festival.body,
          'life',
          1,
          1,
          sceneSource: sceneKey,
        );
      });
    });
  }

  void _scheduleWeeklyClass() {
    if (_weeklyClassScheduled || !_canOpenWeeklyClass) return;
    _weeklyClassScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weeklyClassScheduled = false;
      if (!mounted || !_canOpenWeeklyClass) return;
      final session = CampusWeeklyClassEngine.buildSession(run);
      setState(() {
        _busy = true;
        _activeWeeklyClass = session;
        _dialogue = session.dialogue;
        _activeSceneOccurrence =
            run.sceneSeenCount(CampusWeeklyClassEngine.sceneKey(session.courseId)) + 1;
        _activeTask = CampusTask(
          session.dialogue.sceneId,
          session.title,
          ('', ''),
          'academic',
          1,
          1,
          course: session.courseId,
        );
      });
    });
  }
  DialogueScene? _dialogue;
  int _activityAmbientCue = 0;
  bool _settlingChoice = false;
  CampusDialogueSettlement? _eventSettlement;
  bool get _eventSettled => _eventSettlement != null;
  CampusRun? _settledEventRun;
  VoidCallback? _afterEvent;
  String? _pendingActionId;
  String? _pendingEventId;
  int? _pendingTaskCardId;
  int? _choosingMealForTask;
  final _mealFold = ExpansibleController();
  final _mealHeading = GlobalKey();
  bool _pendingForceDialogue = false;
  int _activeSceneOccurrence = 1;
  bool _busy = false;
  String? _armedOptionKey;

  String _optionKey(_RoguelikeActionOption option) =>
      '${run.totalWeekPlayed}|${option.actionId}|${option.sceneSource}|'
      '${option.eventId}|${option.forceDialogue}';

  void _armOrEnter(_RoguelikeActionOption option, VoidCallback onEnter) {
    if (_busy || _weekendPromptScheduled) return;
    final key = _optionKey(option);
    if (_armedOptionKey != key) {
      setState(() => _armedOptionKey = key);
      return;
    }
    setState(() => _armedOptionKey = null);
    onEnter();
  }
  bool _weekendPromptScheduled = false;
  final _weekNotices = CampusWeekNotices();
  int? _weekToWelcome;
  List<AchievementUnlockToast> _weeklyAchievementRecap = const [];
  String? _justMet;
  (int, CampusPhase)? _failedWeekend;

  @override
  void dispose() {
    _mealFold.dispose();
    _weekNotices.dispose();
    super.dispose();
  }

  late CampusTab _selectedTab;
  bool _editingCourses = false;

  bool get _courseSelectionRequired => run.courseSelectionOpen;

  CampusRun get run => widget.run;
  int get _actionSlot => run.roguelikeCounters['actionSlot'] ?? 1;

  @override
  void initState() {
    super.initState();
    _achievementState = AchievementState.fromJson(widget.achievementStateJson);
    _selectedTab = widget.initialTab ??
        (_courseSelectionRequired ? CampusTab.courses : CampusTab.campus);
    _editingCourses = widget.editCoursesOnOpen && run.canEditCurrentCourses;
    CampusTaskBoardEngine.ensureBoard(run);
    _scheduleWeekendShopPrompt();
  }

  @override
  void didUpdateWidget(covariant CampusRoguelikeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.achievementStateJson != widget.achievementStateJson) {
      _achievementState =
          AchievementState.fromJson(widget.achievementStateJson);
    }
    CampusTaskBoardEngine.ensureBoard(run);
    _scheduleWeekendShopPrompt();
  }

  void _scheduleWeekendShopPrompt() {
    if (_busy ||
        _weekendPromptScheduled ||
        _failedWeekend == (run.totalWeekPlayed, run.phase) ||
        run.roguelikeCounters['weekendShopPromptPending'] != 1) {
      return;
    }
    _weekendPromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showWeekendShopPrompt();
    });
  }

  Future<void> _showWeekendShopPrompt() async {
    final recap = pendingWeeklyAchievementUnlocks(run);
    await _weekNotices.rewards(context, run, met: _justMet);
    _justMet = null;
    if (!mounted) return;
    final acknowledge = widget.onWeekendShopPromptSeen;
    var saved = true;
    if (acknowledge == null) {
      run.roguelikeCounters.remove('weekendShopPromptPending');
      acknowledgeWeeklyRewards(run);
    } else {
      saved = await acknowledge();
    }
    if (!mounted) return;
    setState(() {
      _weekendPromptScheduled = false;
      // Never start this flow again because of a failed save or a hot rebuild
      // of the same week. The saved pending flag is handled on re-entry.
      _failedWeekend = saved ? null : (run.totalWeekPlayed, run.phase);
      if (saved) {
        if (run.phase == CampusPhase.finale) {
          _weekToWelcome = null;
        } else {
          _weekToWelcome = run.totalWeekPlayed;
          _weeklyAchievementRecap = recap;
          _selectedTab = CampusTab.shop;
        }
      }
    });
  }

  List<_RoguelikeActionOption> _baseActions(BuildContext context) {
    final courseId = run.enrolledCourseIds.firstOrNull ??
        majorPack(run.majorId).coreCourseIds.first;
    return [
      (
        actionId: 'class',
        title: context.isChinese
            ? courseTitleZh(courseId)
            : courseTitleEn(courseId),
        detail: context.choose(
            'Practice problems for this week', '刷习题 / 巩固本周内容'),
        icon: Icons.menu_book_outlined,
        sceneSource: 'gcc',
        color: seafoam,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'research',
        title: context.choose('Research / Projects', '科研 / 项目'),
        detail: context.choose(
            'Check cluster queue / runs',
            '连服务器看队列 / 实验进度'),
        icon: Icons.science_outlined,
        sceneSource: 'lab',
        color: sky,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'social',
        title: context.choose('Social / Romance', '邀约 / 心动'),
        detail: context.choose(
            'Meals / chats / bonds', '约饭 / 聊天 / 关系进展'),
        icon: Icons.favorite_border_rounded,
        sceneSource: 'peerMeal',
        color: seafoam,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Clubs and societies', '社团活动'),
        detail: context.choose(
            'Drop by / help at a club',
            '逛社团现场 / 顺手帮忙'),
        icon: Icons.groups_2_outlined,
        sceneSource: 'expo',
        color: seafoam,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'life',
        title: context.choose('Campus life', '出去走走'),
        detail: context.choose(
            'Step out for fresh air',
            '放下课表 / 出门透气'),
        icon: Icons.park_outlined,
        sceneSource: 'baySunset',
        color: const Color(0xff2c7f7a),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'work',
        title: context.choose('Student Worker', 'Student Worker'),
        detail: context.choose(
            'DNAS / Library / Humanities Research Center / Career Services shifts',
            'DNAS / 图书馆 / 人文研究中心 / Career Services 行政 / 科研辅助岗'),
        icon: Icons.payments_outlined,
        sceneSource: 'fair',
        color: energyAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'rest',
        title: context.choose('Return to dorm', '回宿舍休整'),
        detail: CampusRoguelikeEngine.isDeepRestEligible(run)
            ? context.choose(
                'Ends this week · ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} action taken: full cap (${CampusRoguelikeEngine.energyMaxForRun(run)}) + next 2 spark +15%',
                '结束本周 · 本周仅行动 ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} 次，下周回满上限（${CampusRoguelikeEngine.energyMaxForRun(run)}）且前 2 次火花 +15%')
            : context.choose(
                'Ends this week · ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} actions taken: recover to ${CampusRoguelikeEngine.restEnergyPreview(run)} (≤ ${CampusRoguelikeEngine.deepRestMaxActions} action for full cap)',
                '结束本周 · 本周已行动 ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} 次，下周恢复至 ${CampusRoguelikeEngine.restEnergyPreview(run)}（本周 ≤ ${CampusRoguelikeEngine.deepRestMaxActions} 次行动可回满上限）'),
        icon: Icons.bedtime_outlined,
        sceneSource: 'rest',
        color: energyMint,
        eventId: null,
        forceDialogue: false,
      ),
    ];
  }

  List<_RoguelikeActionOption> _socialActions(BuildContext context) => [
        (
          actionId: 'meal',
          title: context.choose('Breakfast before class', '早八前的早餐'),
          detail: context.choose(
              'Breakfast / iced coffee',
              '吃早饭 / 带冰美式'),
          icon: Icons.coffee_outlined,
          sceneSource: 'campusBreakfast',
          color: seafoam,
          eventId: null,
          forceDialogue: false,
        ),
        (
          actionId: 'meal',
          title: context.choose('Canteen meal', '食堂简餐'),
          detail: context.choose(
              'Hot meal / milk tea',
              '吃热饭 / 顺路买奶茶'),
          icon: Icons.ramen_dining_outlined,
          sceneSource: 'noodlePickup',
          color: seafoam,
          eventId: null,
          forceDialogue: false,
        ),
        (
          actionId: 'meal',
          title: context.choose('Meal with friends', '约朋友吃饭'),
          detail: context.choose(
              'Share a table with a friend',
              '找同学拼桌聊天'),
          icon: Icons.people_outline_rounded,
          sceneSource: 'peerMeal',
          color: seafoam,
          eventId: null,
          forceDialogue: false,
        ),
        if (run.crushTargets.isNotEmpty)
          (
            actionId: 'meal',
            title: context.choose('Invite your crush', '邀约心动对象'),
            detail: context.choose(
                'Ask them for a walk / drink',
                '约对方散步 / 喝杯东西'),
            icon: Icons.favorite_outline_rounded,
            sceneSource: 'dateMeet',
            color: seafoam,
            eventId: null,
            forceDialogue: false,
          ),
      ];

  List<_RoguelikeActionOption> _readyStoryActions(BuildContext context) {
    final candidates = [
      ..._baseActions(context),
      ..._socialActions(context),
    ];
    final ready = <_RoguelikeActionOption>[];
    final seenScenes = <String>{};
    for (final candidate in candidates) {
      final previewRun = CampusRun.fromJson(run.toJson());
      final scene = resolvePostAnimationDialogue(
        previewRun,
        candidate.actionId,
        sceneSource: candidate.sceneSource,
        forceIfOpportunity: true,
      );
      final isKeyScene = scene.sceneId.startsWith('if_') ||
          scene.sceneId.startsWith('network_milestone:');
      if (!isKeyScene || !seenScenes.add(scene.sceneId)) continue;
      final lines = context.isChinese ? scene.linesZh : scene.linesEn;
      ready.add((
        actionId: candidate.actionId,
        title: context.choose(scene.speakerNameEn, scene.speakerNameZh),
        detail: lines.isEmpty ? candidate.detail : lines.last,
        icon: Icons.notification_important_outlined,
        sceneSource: candidate.sceneSource,
        color: energyAccent,
        eventId: null,
        forceDialogue: true,
      ));
      if (ready.length == 2) break;
    }
    return ready;
  }

  _RoguelikeActionOption _eventOption(
    CampusExtraEvent extra, {
    bool isMajor = false,
  }) =>
      (
        actionId: extra.actionId,
        title: _say(context, extra.titleFor(run)),
        detail: _say(context, extra.introFor(run)),
        icon: switch (extra.pool) {
          CampusEventPool.opportunity => Icons.auto_awesome_outlined,
          CampusEventPool.pressure => Icons.schedule_rounded,
          CampusEventPool.turnaround => Icons.wb_sunny_outlined,
        },
        sceneSource: extra.sceneSource,
        color: _actionColor(extra.actionId),
        eventId: extra.id,
        forceDialogue: false,
      );

  Color _actionColor(String actionId) => switch (actionId) {
        'class' => seafoam,
        'research' => const Color(0xff286a9e),
        'social' => const Color(0xffa13f4b),
        'meal' || 'rest' => energyAccent,
        'life' || 'club' || 'weekly-campus-outings' => const Color(0xff2c7f7a),
        'work' => moneyAccent,
        _ => seafoam,
      };

  CampusActivityTag _activityTagForOption(_RoguelikeActionOption option) {
    final isMajor = option.eventId != null &&
        campusMajorProjectsForDirection(run, option.actionId)
            .any((event) => event.id == option.eventId);
    final isScenery = campusOutingChoice(option.sceneSource) != null ||
        campusRotatingOuting(option.sceneSource) != null;
    return campusActivityTagFor(
      actionId: option.actionId,
      sceneSource: option.sceneSource,
      isMajor: isMajor,
      isUrgent: option.eventId != null && !isMajor,
      isScenery: isScenery,
      isStory: option.forceDialogue,
    );
  }

  _RoguelikeActionOption? _taskBoardAction(String actionId) {
    final candidates = [
      ..._baseActions(context),
      ..._socialActions(context),
    ];
    final matching = candidates
        .where((candidate) =>
            candidate.actionId == actionId ||
            campusActivityDomainFor(candidate.actionId,
                    sceneSource: candidate.sceneSource) ==
                campusActivityDomainFor(actionId))
        .toList();
    if (matching.isEmpty) return null;
    return matching.firstWhere(
      (candidate) =>
          actionId == 'meal' && candidate.sceneSource == 'peerMeal',
      orElse: () => matching.first,
    );
  }

  void _startTaskCard(CampusTaskCard card) {
    if (card.requiresUnlock && !card.unlocked) return;
    if (card.actionId == 'meal') {
      if (_busy || _weekendPromptScheduled) return;
      final meals = _socialActions(context)
          .where((o) => o.sceneSource != 'dateMeet')
          .toList();
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: panelInk,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: cardLine),
          ),
          title: Text(
            dialog.choose('Choose a meal', '选择一顿饭'),
            style: campusHeading.copyWith(fontSize: 16),
          ),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final meal in meals)
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(meal.icon, color: const Color(0xffc38627)),
                    title: Text(meal.title, style: campusAction),
                    subtitle: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '−¥${_mealPrice(meal.actionId, meal.sceneSource)} · ',
                          style: const TextStyle(color: softInk, fontSize: 12),
                        ),
                        const Icon(Icons.bolt_rounded, size: 13.5, color: energyAccent),
                        Text(
                          '+$_mealRecoveryPreview',
                          style: const TextStyle(color: energyAccent, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    enabled: run.money >= _mealPrice(meal.actionId, meal.sceneSource),
                    onTap: () {
                      Navigator.of(dialog).pop();
                      _startAction(meal, taskCardId: card.id);
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: Text(dialog.choose('Cancel', '取消')),
            ),
          ],
        ),
      );
      return;
    }
    final option = _taskBoardAction(card.actionId);
    if (option != null) _startAction(option, taskCardId: card.id);
  }

  Future<void> _startAction(
    _RoguelikeActionOption selected, {
    int? taskCardId,
  }) async {
    if (_busy || _weekendPromptScheduled) return;
    final extra = campusExtraEventsById[selected.eventId];
    // Resolving a scene can update route progress. Use a copy until confirmed.
    final previewRun = CampusRun.fromJson(run.toJson());
    final scene = extra?.dialogueFor(previewRun) ??
        resolvePostAnimationDialogue(
          previewRun,
          selected.actionId,
          sceneSource: selected.sceneSource,
          forceIfOpportunity: selected.forceDialogue,
          suppressStoryMilestone: !selected.forceDialogue,
          allowApproved: selected.eventId == null &&
              _mealPrice(selected.actionId, selected.sceneSource) == 0,
        );
    final approved = approvedCampusEventsById[scene.sceneId];
    final sceneKey = approved?.sceneKeyFor(run);
    if (approved != null && sceneKey != null) {
      if (run.roguelikeCounters['approvedOpenedWeek:${approved.id}'] != run.totalWeekPlayed) {
        final persist = widget.onDiscoverScene;
        if (persist == null) {
          recordApprovedCampusVisit(run, approved, selected.actionId, sceneKey);
        } else {
          setState(() => _busy = true);
          final saved = await persist(selected.actionId, selected.sceneSource,
              approved.id, sceneKey, run.totalWeekPlayed);
          if (!mounted) return;
          if (!saved) {
            setState(() => _busy = false);
            return;
          }
        }
      }
    }
    final seenRun = widget.readSettledRun?.call() ?? run;
    setState(() {
      _busy = true;
      _armedOptionKey = null;
      _pendingActionId = selected.actionId;
      _pendingEventId = selected.eventId;
      _pendingTaskCardId = taskCardId;
      _choosingMealForTask = null;
      _pendingForceDialogue = selected.forceDialogue;
      _activeSceneOccurrence = approved == null
          ? run.sceneSeenCount(selected.eventId ?? selected.sceneSource) + 1
          : seenRun.sceneSeenCount(approved.id).clamp(1, 1 << 30);
      _dialogue = approved == null ? campusEventDisplayDialogue(scene) : scene;
      _activeTask = CampusTask(
        sceneKey ?? selected.eventId ?? selected.sceneSource,
        approved?.title ?? (selected.title, selected.title),
        approved?.body ?? (selected.detail, selected.detail),
        switch (selected.actionId) {
          'class' => 'academic',
          'research' => 'research',
          _ => 'life',
        },
        1,
        1,
        sceneSource: sceneKey ?? selected.sceneSource,
      );
    });
  }

  int _mealPrice(String actionId, String? source) => actionId == 'meal'
      ? CampusRoguelikeEngine.recoveryMealPrice(run, CampusRecoveryMeal.forSource(source))
      : 0;

  int get _mealRecoveryPreview =>
      (CampusRoguelikeEngine.energyMaxForRun(run) - run.energy)
          .clamp(0, CampusRoguelikeEngine.mealRecoveryEnergy);

  int _activeMealPrice() =>
      _mealPrice(_pendingActionId ?? '', _activeTask?.sceneSource);

  bool _canAffordMealChoice(DialogueChoice choice) {
    final price = _activeMealPrice();
    return price == 0 || run.money >= price + dialogueChoiceMoneyCost(run, choice);
  }

  static const _recoveryChatter = [
    ('Meal buddy', '饭搭子', 'Class left me dizzy—want to get something hot to eat first?',
      '“刚下课头都昏了，走，先去吃口热饭缓一缓？”'),
    ('Roommate', '室友', 'You can barely keep your eyes open—grab a bite or head back to rest',
      '“我看你眼皮都快打架了，先去吃口饭，或者干脆回宿舍歇着吧”'),
    ('Seatmate', '同桌', 'Don’t push it—get a bite at the canteen so you have energy later',
      '“别硬撑了，先去食堂垫一口，待会儿才有力气”'),
    ('Lab partner', '实验室搭档', 'Let’s pause—get something to eat or head back to the dorm early',
      '“这轮先停一停，去吃顿饭或者早点回宿舍休整一下”'),
  ];

  Widget _recoveryPanel(_RoguelikeActionOption rest) {
    final quote = _recoveryChatter[
        (run.totalWeekPlayed + _actionSlot - 2) % _recoveryChatter.length];
    final low = run.energy <= CampusRoguelikeEngine.mealRecoveryHintThreshold;
    final meals = _socialActions(context)
        .where((o) => o.sceneSource != 'dateMeet')
        .toList();
    return Column(
      key: const ValueKey('campus-recovery-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (low)
          Padding(
            key: const ValueKey('campus-low-energy-chatter'),
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              context.choose(
                  run.energy < CampusRoguelikeEngine.heavyActionEnergyCost
                      ? '${quote.$1}: ${quote.$3} · Can still finish an event; draining energy ends the week'
                      : '${quote.$1}: ${quote.$3}',
                  run.energy < CampusRoguelikeEngine.heavyActionEnergyCost
                      ? '${quote.$2}：${quote.$4} · 仍可强行完成事件，精力耗尽自动结束本周'
                      : '${quote.$2}：${quote.$4}'),
              style: const TextStyle(color: softInk, fontSize: 11.5, height: 1.3),
            ),
          ),
        _actionFold(
          id: 'meal',
          title: context.choose('Food / Rest', '用餐 / 休整'),
          highlighted: true,
          initiallyExpanded: low,
          icon: Icons.ramen_dining_outlined,
          children: [
            for (final meal in meals)
              _recoveryChoice(meal, onChoose: () {
                final taskId = _choosingMealForTask;
                final canUseTask =
                    CampusRecoveryMeal.forSource(meal.sceneSource) !=
                        CampusRecoveryMeal.other &&
                    taskId != null &&
                    CampusTaskBoardEngine.cardForAction(run, taskId, 'meal') !=
                        null;
                _startAction(meal, taskCardId: canUseTask ? taskId : null);
              }),
            _recoveryChoice(rest, onChoose: () => _startAction(rest)),
          ],
        ),
      ],
    );
  }

  Widget _recoveryChoice(_RoguelikeActionOption option,
      {required VoidCallback onChoose}) {
    final isRest = option.actionId == 'rest';
    final meal = CampusRecoveryMeal.forSource(option.sceneSource);
    final mealsUsed = CampusRoguelikeEngine.recoveryMealsUsed(run);
    const mealLimit = CampusRoguelikeEngine.weeklyRecoveryMeals;
    final mealLimitReached = !isRest &&
        meal != CampusRecoveryMeal.other &&
        mealsUsed >= mealLimit;
    final price = _mealPrice(option.actionId, option.sceneSource);
    final energyCost = isRest || meal != CampusRecoveryMeal.other
        ? 0
        : CampusRoguelikeEngine.actionEnergyCost(run, option.actionId, meal: meal);
    final restEnergy = isRest ? CampusRoguelikeEngine.restEnergyPreview(run) : 0;
    final restFills = isRest &&
        restEnergy >= CampusRoguelikeEngine.energyMaxForRun(run);
    final gain = isRest
        ? (restEnergy - run.energy).clamp(0, restEnergy)
        : price > 0 ? _mealRecoveryPreview : 0;
    final energyLabel = restFills
        ? context.choose('Full', '回满')
        : gain > 0 ? '+$gain' : energyCost > 0 ? '−$energyCost' : null;
    final key = isRest ? 'rest' : 'meal-${option.sceneSource}';
    final armed = _armedOptionKey == _optionKey(option) &&
        !_busy && !_weekendPromptScheduled && !mealLimitReached && run.money >= price;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: panelInk,
        border: armed
            ? Border.all(color: energyAccent, width: 1.3)
            : const Border(top: BorderSide(color: cardLine, width: .65)),
      ),
      child: ListTile(
        key: ValueKey('weekly-action-card-$key'),
        selected: armed,
        title: Text(option.title, style: campusAction),
        leading: Icon(option.icon, size: 21, color: energyAccent),
        trailing: armed
            ? const _EnterActionHint(color: energyAccent)
            : const Icon(Icons.chevron_right_rounded, size: 18, color: softInk),
        contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 12, 0),
        minLeadingWidth: 22,
        minTileHeight: 54,
        enabled: !_busy &&
            !_weekendPromptScheduled &&
            !mealLimitReached &&
            run.money >= price,
        onTap: () => _armOrEnter(option, onChoose),
        subtitle: mealLimitReached
            ? Text(
                context.choose(
                    'Weekly recovery uses reached ($mealsUsed/$mealLimit)',
                    '本周恢复次数已用完（$mealsUsed/$mealLimit）'),
                style: const TextStyle(color: softInk, fontSize: 11.5),
              )
            : energyLabel == null && price == 0 && !isRest
                ? null
                : Wrap(
                    spacing: 12,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (isRest)
                        Text(
                          context.choose('Ends this week', '直接结束本周'),
                          style: const TextStyle(
                              color: softInk,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600),
                        ),
                      if (energyLabel != null)
                        Semantics(
                          label: context.choose(
                              'Energy $energyLabel', '精力 $energyLabel'),
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.bolt_rounded,
                                  size: 15, color: energyAccent),
                              Text(energyLabel,
                                  style: const TextStyle(
                                      color: energyAccent,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      if (price > 0)
                        Text('−¥$price',
                            style: const TextStyle(
                                color: moneyAccent,
                                fontWeight: FontWeight.w700)),
                    ],
                  ),
      ),
    );
  }

  String _listEnergyLabel(BuildContext context, String id) {
    if (id == 'meal') return context.choose('Choose a meal', '展开选用餐方式');
    final source = _taskBoardAction(id)?.sceneSource;
    final energy = CampusRoguelikeEngine.actionEnergyCost(run, id,
        meal: CampusRecoveryMeal.forSource(source));
    final price = _mealPrice(id, source);
    return [
      if (energy > 0) 'BOLT:−$energy',
      if (price > 0) ...[
        if (_mealRecoveryPreview > 0)
          'BOLT:+$_mealRecoveryPreview',
        '−¥$price',
      ],
    ].join(' · ');
  }

  List<({String label, Color color})> _actionPreviewStats(
      BuildContext context, String id,
      {String? sceneSource}) {
    final energy = CampusRoguelikeEngine.actionEnergyCost(run, id,
        meal: CampusRecoveryMeal.forSource(sceneSource));
    final sprint =
        run.campaignWeeks == CampusRoguelikeEngine.sprintCampaignWeeks;
    final domain = campusActivityDomainFor(id, sceneSource: sceneSource);
    final gain = switch (domain) {
      CampusActivityDomain.study ||
      CampusActivityDomain.research =>
        sprint ? 6 : 3,
      CampusActivityDomain.social => sprint ? 7 : 4,
      CampusActivityDomain.life when id == 'meal' || id == 'social' =>
        sprint ? 7 : 4,
      _ => 0,
    };
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    final target = CampusRoguelikeEngine.restEnergyPreview(run);
    return [
      if (id == 'rest')
        (
          label: 'BOLT:+${(target - run.energy).clamp(0, cap)}',
          color: energyAccent
        )
      else ...[
        if (gain > 0 || id == 'work') switch (id) {
          'class' => (
              label: context.choose('Academic +$gain', '学业 +$gain'),
              color: seafoam
            ),
          'research' => (
              label: context.choose('Skill +$gain', '技能 +$gain'),
              color: sky
            ),
          'work' => (
              label: context.choose(
                  'Money +${sprint ? 90 : 45}', '金钱 +${sprint ? 90 : 45}'),
              color: moneyAccent
            ),
          _ => (
              label: context.choose('Social +$gain', '人际 +$gain'),
              color: alert
            ),
        },
        if (energy > 0)
          (label: 'BOLT:−$energy', color: energyAccent),
      ],
    ];
  }

  List<String> _choiceCosts(BuildContext context, DialogueChoice choice) {
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (_activeWeeklyClass != null && buff != null) {
      final cost = CampusWeeklyClassEngine.energyCost(run, buff);
      final drop = CampusWeeklyClassEngine.dropPreview(run, buff);
      return [
        context.choose('−$cost Energy', '−$cost 精力'),
        context.choose(drop.$1, drop.$2),
      ];
    }
    final energy = (approvedCampusEventsById.containsKey(_dialogue?.sceneId)
            ? 0
            : CampusRoguelikeEngine.actionEnergyCost(run, _pendingActionId ?? 'rest',
                meal: CampusRecoveryMeal.forSource(_activeTask?.sceneSource))) +
        -(choice.statDeltas['energy'] ?? 0).clamp(-1000000, 0);
    final money = _activeMealPrice() + dialogueChoiceMoneyCost(run, choice);
    return [
      if (energy > 0) context.choose('−$energy Energy', '−$energy 精力'),
      if (energy > 0 && run.energy < energy)
        context.choose(
          'Drains energy · ends week',
          '精力耗尽自动结束本周',
        ),
      if (money > 0) '−¥$money',
      if ((choice.statDeltas['academic'] ?? 0) < 0)
        context.choose('${choice.statDeltas['academic']} Academic',
            '${choice.statDeltas['academic']} 学业'),
      if ((choice.statDeltas['tech'] ?? 0) < 0)
        context.choose('${choice.statDeltas['tech']} Skill',
            '${choice.statDeltas['tech']} 技能'),
      if ((choice.statDeltas['social'] ?? 0) < 0)
        context.choose('${choice.statDeltas['social']} Social',
            '${choice.statDeltas['social']} 人际'),
    ];
  }

  void _closeEvent() {
    if (_settlingChoice || !_eventSettled) return;
    final after = _afterEvent;
    final completed = _eventSettled;
    final wasWeeklyClass = _activeWeeklyClass != null;
    setState(() {
      _activeTask = null;
      _activeWeeklyClass = null;
      _dialogue = null;
      _pendingActionId = null;
      _pendingEventId = null;
      _pendingTaskCardId = null;
      _pendingForceDialogue = false;
      _busy = false;
      _eventSettlement = null;
      _settledEventRun = null;
      _afterEvent = null;
      if (completed && _courseSelectionRequired) {
        _selectedTab = CampusTab.courses;
      }
    });
    after?.call();
    if (wasWeeklyClass && completed && !CampusWeeklyClassEngine.needsClass(run)) {
      unawaited(_weekNotices.dailyEventsPhase(context, run.totalWeekPlayed));
    }
    _scheduleWeekendShopPrompt();
  }

  List<AchievementUnlockToast> _settledAchievementUnlocks(
    AchievementState before,
    CampusRun settled,
  ) {
    final json = widget.readAchievementState?.call();
    if (json == null) return updateAchievements(_achievementState, settled);
    _achievementState = AchievementState.fromJson(json);
    return achievementUnlocksBetween(before, _achievementState);
  }

  Future<CampusDialogueSettlement?> _applyChoice(
    DialogueChoice choice,
    bool insightBoosted,
  ) async {
    if (_activeWeeklyClass != null) return _applyWeeklyClassChoice(choice);
    final scene = _dialogue;
    final actionId = _pendingActionId;
    final source = _activeTask?.sceneSource;
    if (scene == null ||
        actionId == null ||
        source == null ||
        _settlingChoice ||
        _eventSettled || !_canAffordMealChoice(choice)) {
      return null;
    }
    setState(() => _settlingChoice = true);
    final previousRun = run;
    final before = _actionStats(previousRun);
    final previousWeek = previousRun.totalWeekPlayed;
    final previousPhase = previousRun.phase;
    final ownedBefore = previousRun.ownedItemIds.toSet();
    final stacksBefore = Map<String, int>.of(previousRun.consumables);
    final earningsBefore = previousRun.totalMoneyEarned;
    final sparksBefore =
        previousRun.roguelikeCounters['performanceexceptional'] ?? 0;
    final completedEventId = _pendingEventId;
    final eventWasCompleted = completedEventId != null &&
        previousRun.memories.contains('extraEvent:$completedEventId');
    final pendingEventBefore = completedEventId == null
        ? null
        : campusExtraEventsById[completedEventId]?.pendingFor(previousRun);
    final readSettledRun = widget.readSettledRun;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final dispatch = widget.onSettleAction;
    final draft = dispatch == null
        ? previousRun
        : CampusRun.fromJson(previousRun.toJson());
    final approved = approvedCampusEventsById[scene.sceneId];
    if (approved == null) draft.markSceneSeen(source);
    if (_pendingEventId case final eventId? when eventId != source) {
      draft.markSceneSeen(eventId);
    }
    final originalCounters =
        dispatch == null ? Map<String, int>.of(draft.roguelikeCounters) : null;
    final beforeChoice = _actionStats(draft);
    draft.roguelikeCounters['preDialogueEnergy'] = draft.energy;
    final sparkEligible = actionId != 'rest' && actionId != 'meal';
    final performance = sparkEligible
        ? CampusRoguelikeEngine.prepareActionPerformance(draft, actionId)
        : null;
    final sparkMultiplier =
        performance?.tier == RoguelikePerformanceTier.exceptional
            ? performance!.gainMultiplier
            : 1.0;
    if (_pendingEventId == null && approved == null) {
      resolvePostAnimationDialogue(
        draft,
        actionId,
        sceneSource: source,
        forceIfOpportunity: _pendingForceDialogue,
        suppressStoryMilestone: !_pendingForceDialogue,
        sparkMultiplier: sparkMultiplier,
      );
    }
    int linkedAffinity() {
      final id = choice.requiredContactId;
      return draft.socialNetwork[id]?.familiarityPoints ??
          draft.crushTargets[id]?.familiarityPoints ?? 0;
    }
    final affinityBefore = linkedAffinity();
    if (approved != null && !choiceMeetsStatRequirements(draft, choice)) {
      setState(() => _settlingChoice = false);
      return null;
    }
    final risk =
        resolveDialogueRisk(draft, choice, insightBoosted: insightBoosted);
    if (approved != null) {
      settleApprovedCampusOption(draft, approved, actionId, source, choice,
          earnedRewards: risk == null || risk.outcome == DialogueRiskOutcome.success,
          energyCap: CampusRoguelikeEngine.energyMaxForRun(draft),
          sparkMultiplier: sparkMultiplier);
      if (risk != null) {
        recordApprovedDialogueRisk(draft, choice, risk,
            researchAction: actionId == 'research');
      }
    } else {
      applyDialogueChoice(draft, scene, choice,
          riskResolution: risk, sparkMultiplier: sparkMultiplier,
          labMomentumConsumedByAction: actionId == 'research');
    }
    final earnedAffinity = linkedAffinity() - affinityBefore;
    final afterChoice = _actionStats(draft);
    final task = _activeTask;
    final contact = task == null
        ? null
        : _eventContact(draft, scene, campusSceneSpec(task));
    final extra = campusExtraEventsById[_pendingEventId];
    final episode = contact == null
        ? null
        : CampusRelationshipEpisode(
            id: 'encounter:${draft.totalWeekPlayed}:$_actionSlot:${scene.sceneId}',
            bond: contact.bond,
            contact: contact.name,
            title: approved?.title ?? (extra == null
                ? campusEncounterActionTitle(actionId) : extra.titleFor(draft)),
            message: (scene.linesEn.join(' '), scene.linesZh.join(' ')),
            action: (choice.labelEn, choice.labelZh),
            success: (
              risk?.feedbackEn ?? choice.resultTextEn,
              risk?.feedbackZh ?? choice.resultTextZh
            ),
            affinity: switch (choice.choiceId) {
              'date_ask:dateMeet' => switch (risk?.outcome) {
                  DialogueRiskOutcome.success => 2,
                  DialogueRiskOutcome.miss => -1,
                  _ => 0,
                },
              _ when risk?.outcome == DialogueRiskOutcome.miss => 0,
              _ when approved != null => earnedAffinity,
              _ when earnedAffinity != 0 => earnedAffinity,
               _ => choice.contactDelta != 0
                  ? choice.contactDelta
                  : (choice.statDeltas['social'] ?? 0),
            },
            romanticOutcome: choice.choiceId != 'date_ask:dateMeet'
                ? null
                : switch (risk?.outcome) {
                    DialogueRiskOutcome.success => 'date',
                    DialogueRiskOutcome.miss => 'rejection',
                    _ => null,
                  },
          );
    final history = contact == null
        ? null
        : draft.studentHistory.putIfAbsent(contact.id, () => []);
    final firstMeeting =
        contact?.bond != CampusBond.mentor && (history?.isEmpty ?? false);
    final contactName = contact == null
        ? null
        : campusContactDisplayName(contact.name, context.isChinese);
    final added = episode != null &&
        history != null &&
        !history.any((entry) => entry.id == episode.id);
    if (added) history.add(episode);

    if (_pendingEventId case final eventId?) {
      completeCampusExtraEvent(draft, eventId,
          successful: risk?.outcome != DialogueRiskOutcome.miss);
      draft.roguelikeCounters.update(
        'randomEventHandledCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (source == 'majorMixer' && approved == null) {
      draft.roguelikeCounters.update(
        'crossMajorCourseCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (actionId == 'meal') {
      draft.roguelikeCounters[CampusRecoveryMeal.pendingKey] =
          CampusRecoveryMeal.forSource(source).index;
    }
    if (_pendingTaskCardId case final taskCardId?) {
      draft.roguelikeCounters['pendingTaskCardId'] = taskCardId;
    }
    if (risk?.outcome == DialogueRiskOutcome.miss) {
      draft.roguelikeCounters['pendingActionFlipped'] = 1;
    }

    final saved = dispatch == null
        ? await widget.onAction(actionId)
        : await dispatch(actionId, draft);
    if (dispatch == null) {
      draft.roguelikeCounters
        ..remove('pendingTaskCardId')
        ..remove(CampusRecoveryMeal.pendingKey)
        ..remove(approvedCoreChoiceApplied)
        ..remove('pendingSparkRoll')
        ..remove('preDialogueEnergy');
    }
    if (!saved && dispatch == null) {
      previousRun.roguelikeCounters
        ..clear()
        ..addAll(originalCounters!);
      previousRun
        ..academic = before[0]
        ..tech = before[1]
        ..social = before[2]
        ..energy = before[3]
        ..money = before.last
        ..totalMoneyEarned = earningsBefore
        ..ownedItemIds = ownedBefore.toList()
        ..consumables = stacksBefore;
      if (completedEventId != null && !eventWasCompleted) {
        previousRun.memories.remove('extraEvent:$completedEventId');
      }
      if (pendingEventBefore != null &&
          !previousRun.pendingExtraEvents
              .any((pending) => pending.eventId == completedEventId)) {
        previousRun.pendingExtraEvents.add(pendingEventBefore);
      }
    }
    if (!saved && dispatch == null && added && contact != null) {
      history.remove(episode);
      if (history.isEmpty) previousRun.studentHistory.remove(contact.id);
    }
    if (!mounted) return null;
    if (!saved) {
      setState(() => _settlingChoice = false);
      return null;
    }
    final settled = readSettledRun?.call() ?? draft;
    final choiceChanges = _statChanges(beforeChoice, afterChoice);
    final choiceRecovery = risk?.outcome == DialogueRiskOutcome.miss
        ? 0
        : ((choiceChanges['energy'] ?? 0) - (choice.statDeltas['energy'] ?? 0))
            .clamp(0, choice.energyRecovery);
    if (choiceRecovery > 0) {
      final energy = (choiceChanges['energy'] ?? 0) - choiceRecovery;
      if (energy == 0) {
        choiceChanges.remove('energy');
      } else {
        choiceChanges['energy'] = energy;
      }
    }
    final after = _actionStats(settled);
    final actionChanges = _statChanges(afterChoice, after);
    final weekChanges = <String, int>{};
    if (previousWeek != settled.totalWeekPlayed ||
        previousPhase != settled.phase) {
      const energyIndex = 3;
      final energyCost = settled.roguelikeCounters['lastActionEnergyCost'] ?? 0;
      final recovery =
          after[energyIndex] - afterChoice[energyIndex] + energyCost;
      if (recovery != 0) weekChanges['energy'] = recovery;
      if (energyCost != 0) {
        actionChanges['energy'] = -energyCost;
      } else {
        actionChanges.remove('energy');
      }
      const moneyIndex = 4;
      final gain = actionId == 'work'
          ? settled.roguelikeCounters['lastActionGain'] ?? 0
          : 0;
      final funds = after[moneyIndex] - afterChoice[moneyIndex] - gain;
      if (funds != 0) weekChanges['money'] = funds;
      if (gain != 0) {
        actionChanges['money'] = gain;
      } else {
        actionChanges.remove('money');
      }
    }
    for (final entry in _statChanges(before, beforeChoice).entries) {
      actionChanges.update(entry.key, (value) => value + entry.value,
          ifAbsent: () => entry.value);
    }
    actionChanges.removeWhere((_, value) => value == 0);
    final drops = <(String, int)>[
      for (final id in settled.ownedItemIds)
        if (!ownedBefore.contains(id)) (id, 1),
      for (final entry in settled.consumables.entries)
        if (entry.value > (stacksBefore[entry.key] ?? 0))
          (entry.key, entry.value - (stacksBefore[entry.key] ?? 0)),
    ];
    final inspired =
        (settled.roguelikeCounters['performanceexceptional'] ?? 0) >
            sparksBefore;
    final sparkCounters = settled.roguelikeCounters;
    final spark = inspired
        ? CampusTaskBoardEngine.sparkMultiplierLabel(
            (sparkCounters['lastSparkMultiplier'] ?? 150) / 100)
        : null;
    final surprise =
        drops.any((drop) => drop.$1 == settled.lastSurpriseDropItemId);
    final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
    final giftId = contact != null && choice.moneyDelta >= 0 &&
            campusDailyItemSources[choice.choiceId] == null
        ? choice.grantItemId : null;
    final settlement = CampusDialogueSettlement(
      expression: campusReactionFace(
        scene.sceneId,
        scene.expressionTag,
        switch (risk?.outcome) {
          DialogueRiskOutcome.nearMiss => CampusFaceBeat.nearMiss,
          DialogueRiskOutcome.miss => CampusFaceBeat.miss,
          _ => CampusFaceBeat.success,
        },
        previousRun.seed + previousWeek * 17 + _activeSceneOccurrence,
      ),
      choiceChanges: choiceChanges,
      choiceRecovery: choiceRecovery,
      actionChanges: actionChanges,
      weekChanges: weekChanges,
      drops: drops,
      risk: risk,
      spark: spark,
      sparkSources: inspired
          ? [
              for (final key in [
                'Base',
                'Equipment',
                'Achievement',
                'Ignition'
              ])
                sparkCounters['lastSpark$key'] ?? 0,
            ]
          : const [],
      sparkGains: {
        if (inspired)
          for (final stat in CampusTaskBoardEngine.sparkStats)
            if (sparkCounters['sparkGain:$stat'] case final gain?)
              stat: (sparkCounters['sparkBase:$stat'] ?? 0, gain),
      },
      surprise: surprise,
      achievements: unlocks,
      affinityChange: added ? episode.affinity : 0,
      giftItemId: giftId,
      rewardsRun: settled,
    );
    setState(() {
      _settlingChoice = false;
      _eventSettlement = settlement;
      _settledEventRun = settled;
      _afterEvent = () {
        final weekendPending =
            settled.roguelikeCounters['weekendShopPromptPending'] == 1;
        final met = added && firstMeeting ? contactName : null;
        if (weekendPending) {
          _justMet = met;
        } else if (met != null && unlocks.isEmpty) {
          unawaited(_weekNotices.meet(context, met));
        }
      };
    });
    if (unlocks.isNotEmpty) {
      unawaited(_weekNotices.achievements(context, unlocks,
          met: added && firstMeeting ? contactName : null, run: settled));
    }
    return settlement;
  }

  static List<int> _actionStats(CampusRun run) =>
      [run.academic, run.tech, run.social, run.energy, run.money];

  Future<CampusDialogueSettlement?> _applyWeeklyClassChoice(
      DialogueChoice choice) async {
    final session = _activeWeeklyClass;
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (session == null || buff == null || _settlingChoice || _eventSettled) {
      return null;
    }
    final before = _actionStats(run);
    final owned = run.ownedItemIds.toSet();
    final stacks = Map<String, int>.of(run.consumables);
    final achievementsBefore = AchievementState.fromJson(_achievementState.toJson());
    final dispatch = widget.onSettleAction;
    final draft = dispatch == null ? run : CampusRun.fromJson(run.toJson());
    setState(() => _settlingChoice = true);
    final saved = dispatch == null
        ? CampusWeeklyClassEngine.settle(draft, buff)
        : await dispatch(choice.choiceId, draft);
    if (!mounted) return null;
    if (!saved) {
      setState(() => _settlingChoice = false);
      return null;
    }
    final settled = widget.readSettledRun?.call() ?? draft;
    final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
    final settlement = CampusDialogueSettlement(
      expression: campusReactionFace(session.dialogue.sceneId,
          session.dialogue.expressionTag, CampusFaceBeat.success, settled.seed),
      choiceChanges: _statChanges(before, _actionStats(settled)),
      drops: [
        for (final id in settled.ownedItemIds)
          if (!owned.contains(id)) (id, 1),
        for (final item in settled.consumables.entries)
          if (item.value > (stacks[item.key] ?? 0))
            (item.key, item.value - (stacks[item.key] ?? 0)),
      ],
      weeklyClassBuff: buff.label(settled),
      achievements: unlocks,
      affinityChange: choice.contactDelta,
      rewardsRun: settled,
    );
    setState(() {
      _settlingChoice = false;
      _settledEventRun = settled;
      _eventSettlement = settlement;
    });
    if (unlocks.isNotEmpty) {
      unawaited(_weekNotices.achievements(context, unlocks, run: settled));
    }
    return settlement;
  }

  static Map<String, int> _statChanges(List<int> before, List<int> after) {
    const stats = ['academic', 'tech', 'social', 'energy', 'money'];
    return {
      for (var i = 0; i < stats.length; i++)
        if (after[i] != before[i]) stats[i]: after[i] - before[i],
    };
  }

  void _startCourseEditor() {
    if (_busy || !run.canEditCurrentCourses) return;
    _openCourses();
    setState(() => _editingCourses = true);
  }

  Future<void> _saveCourses(List<String> courseIds) async {
    final requiredSelection = _courseSelectionRequired;
    if (!requiredSelection &&
        (!_editingCourses || !run.canEditCurrentCourses)) {
      return;
    }
    final save = widget.onCourses;
    if (save == null) {
      setState(() {
        run
          ..enrolledCourseIds = List.of(courseIds)
          ..roguelikeCounters.remove('courseSelectionRequired');
        _editingCourses = false;
        if (requiredSelection) _selectedTab = CampusTab.campus;
      });
      return;
    }
    final saved = await save(courseIds);
    if (mounted && saved) {
      setState(() {
        _editingCourses = false;
        if (requiredSelection && !_courseSelectionRequired) {
          _selectedTab = CampusTab.campus;
        }
      });
    }
  }

  void _selectTab(int index) {
    final tab = CampusTab.values[index];
    if (tab == _selectedTab) return;
    final welcome = tab == CampusTab.campus ? _weekToWelcome : null;
    setState(() {
      _selectedTab = tab;
      _armedOptionKey = null;
      if (welcome != null) _weekToWelcome = null;
    });
    if (welcome != null) {
      unawaited(_weekNotices.nextWeek(context, welcome));
    } else if (!_weekendPromptScheduled) {
      _weekNotices.dismiss();
    }
  }

  void _openCourses() => _selectTab(CampusTab.courses.index);

  @override
  Widget build(BuildContext context) {
    _scheduleWeeklyClass();
    _scheduleWeeklyFestival();
    _scheduleEnergyGuideDialog();
    if (_activeTask == null &&
        run.phase == CampusPhase.finale &&
        widget.catalog != null) {
      return _RoguelikeFinalePage(
        run: run,
        appearance: widget.appearance,
        catalog: widget.catalog!,
        onHome: widget.onHome,
        onNewRun: widget.onNewRun ?? () async => widget.onHome(),
      );
    }
    return PopScope(
      canPop: _activeTask == null,
      child: Scaffold(
      backgroundColor: _activeTask == null ? pageInk : eventPaper,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _RoguelikeHud(
                  run: _settledEventRun ?? run,
                  timeLabel: _timeLabel(),
                  onHome: _activeTask != null || _settlingChoice ? null : widget.onHome,
                  showWeekDetails: _selectedTab == CampusTab.campus,
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedTab.index,
                    children: [
                      TickerMode(
                        enabled: _selectedTab == CampusTab.campus,
                        child: _campusPage(),
                      ),
                      _coursePage(canClose: !_courseSelectionRequired),
                      _shopPage(),
                      _collectionPage(),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 6,
              left: 14,
              right: 14,
              child: _WeekNoticeSlot(notices: _weekNotices),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CampusBottomNavigation(
        current: _selectedTab,
        onSelect: _busy ? null : (tab) => _selectTab(tab.index),
      ),
      ),
    );
  }

  CampusEventContact? _eventContact(
      CampusRun run, DialogueScene scene, CampusSceneSpec spec) {
    final approved = approvedCampusEventsById[scene.sceneId];
    if (approved != null) {
      if (approved.faculty) {
        final name = (scene.speakerNameEn, scene.speakerNameZh);
        final id = 'professor:${name.$2}';
        return (id: id, styleKey: id, name: run.contactDisplayName(id, name),
            bond: CampusBond.mentor);
      }
      return campusEventContact(run, scene) ??
          campusAuthoredEventContact(run, scene, approved.role ?? spec.speaker);
    }
    if (spec.isSolo) return null;
    return campusEventContact(run, scene) ??
        campusAuthoredEventContact(run, scene, spec.speaker);
  }

  Widget _activeEventPage(CampusTask task) {
    final course = _pendingActionId == 'class' && task.id == 'gcc'
        ? run.enrolledCourseIds.firstOrNull ?? majorPack(run.majorId).coreCourseIds.first
        : null;
    final sceneTask = course == null
        ? task
        : CampusTask(
            'classroom:$course', task.title, task.detail, 'academic', 1, 1,
            course: course);
    final weekly = _activeWeeklyClass;
    final sceneSpec = weekly == null
        ? campusSceneSpec(sceneTask)
        : campusWeeklyClassSceneSpec(weekly);
    final scene = _dialogue!;
    final eventContact = weekly == null
        ? _eventContact(run, scene, sceneSpec)
        : (
            id: 'professor:${weekly.professor.$2}',
            styleKey: 'professor:${weekly.professor.$2}',
            name: run.contactDisplayName('professor:${weekly.professor.$2}', weekly.professor),
            bond: CampusBond.mentor,
          );
    final resolvedNpc = eventContact != null
        ? campusPersonStyle(run, eventContact.styleKey)
        : course != null
            ? campusConfiguredSceneNpc(run, sceneTask)
            : null;
    return ListView(
      key: const ValueKey('campus-active-event'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        Row(children: [
          if (weekly != null)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(Icons.school_rounded, color: seafoam, size: 22),
            ),
          Expanded(
              child: Text(context.choose(task.title.$1, task.title.$2),
                  style: campusHeading.copyWith(color: eventInk))),
          if (weekly != null &&
              run.totalWeekPlayed >= 10 &&
              !_eventSettled &&
              !_settlingChoice)
            IconButton(
              key: const ValueKey('weekly-class-quick-skip'),
              tooltip: context.choose(
                'Quick finish weekly routine',
                '快速跳过本周例行',
              ),
              onPressed: _quickSkipWeeklyClasses,
              icon: const Icon(
                Icons.keyboard_double_arrow_right_rounded,
                color: seafoam,
              ),
            ),
        ]),
        if (approvedCampusEventsById[scene.sceneId]?.location case final location?)
          Padding(
            padding: const EdgeInsets.only(left: 48, bottom: 8),
            child: Text(context.choose(location.$1, location.$2),
                style: Theme.of(context).textTheme.bodySmall),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: eventPaper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cardLine),
            ),
            child: CampusLiveEventViewport(
              key: ValueKey('roguelike-scene-${task.id}'),
              task: sceneTask,
              spec: sceneSpec,
              active: _selectedTab == CampusTab.campus,
              resultExpression: _eventSettlement?.expression,
              resultBeat: switch (_eventSettlement) {
                null => null,
                CampusDialogueSettlement(
                  risk: DialogueRiskResolution(
                    outcome: DialogueRiskOutcome.nearMiss
                  )
                ) =>
                  CampusFaceBeat.nearMiss,
                CampusDialogueSettlement(
                  risk: DialogueRiskResolution(
                    outcome: DialogueRiskOutcome.miss
                  )
                ) =>
                  CampusFaceBeat.miss,
                _ => CampusFaceBeat.success,
              },
              appearance: widget.appearance,
              npc: sceneSpec.isSolo ? null : resolvedNpc,
              requirePairedCast: !sceneSpec.isSolo && sceneSpec.speaker != null,
              occurrence: _activeSceneOccurrence,
              reduced: MediaQuery.disableAnimationsOf(context),
            ),
          ),
        ),
        CampusDialogueOverlay(
          key: ValueKey(scene.sceneId),
          scene: scene,
          contact: eventContact,
          contactStyle: resolvedNpc,
          castResolved: true,
          run: run,
          appearance: widget.appearance,
          title: context.choose(task.title.$1, task.title.$2),
          intro: context.choose(task.detail.$1, task.detail.$2),
          costForChoice: (choice) => _choiceCosts(context, choice),
          canChoose: _canAffordMealChoice,
          onRiskInsight: widget.onRiskInsight,
          onUseItem: (id) => _shopAction('roguelikeUseItem', id),
          onChoice: _applyChoice,
          settlement: _eventSettlement,
          onContinue: _closeEvent,
        ),
      ],
    );
  }

  Widget _campusPage() {
    if (_activeTask case final task?) return _activeEventPage(task);
    if (_courseSelectionRequired) {
      return Center(
        child: FilledButton(
          onPressed: _openCourses,
          child:
              Text(context.choose('Choose this session’s courses', '先选本期课程')),
        ),
      );
    }
    final base = _baseActions(context);
    final formalResearchOpen = campusHasResearchActionExperience(run);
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
            ? const <CampusExtraEvent>[]
            : campusMajorProjectsForDirection(run, direction),
    };
    List<_RoguelikeActionOption> projectOptions(String direction) => [
          for (final event in projectsByDirection[direction]!)
            _eventOption(event, isMajor: true),
        ];
    final projectIds = {
      for (final projects in projectsByDirection.values)
        for (final event in projects) event.id,
    };
    final events = peekCampusExtraEventsForWeek(run)
        .where((event) => !projectIds.contains(event.id))
        .map(_eventOption)
        .toList();
    final stories = _readyStoryActions(context);
    final specials = [...stories, ...events];
    final research = [
      base.firstWhere((option) => option.actionId == 'research'),
      ...projectOptions('research'),
      if (offlineDemoOpen)
        (
          actionId: 'research',
          title: context.choose('Run an idle GPU experiment', '用空闲显卡跑实验'),
          detail: context.choose(
              'Use the lab’s idle GPU window', '用实验室暂时空闲的 GPU 机时'),
          icon: Icons.computer_rounded,
          sceneSource: 'offlineDemo',
          color: sky,
          eventId: null,
          forceDialogue: false,
        ),
    ];
    return ListView(
      key: const ValueKey('campus-daily-page'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        if (_activeTask == null)
          Panel(
            key: const ValueKey('campus-avatar-status-summary'),
            color: panelLift,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Row(children: [
                              Flexible(
                                child: Text(
                                  run.studentName.trim().isEmpty
                                      ? 'Alex'
                                      : run.studentName,
                                  key: const ValueKey('campus-status-summary'),
                                  style: campusHeading.copyWith(fontSize: 15),
                                ),
                              ),
                              if (widget.onEditProfile != null)
                                IconButton(
                                  key: const ValueKey(
                                      'campus-status-edit-profile'),
                                  tooltip:
                                      context.choose('Edit profile', '编辑人物档案'),
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  constraints: const BoxConstraints(
                                      minWidth: 30, minHeight: 32),
                                  visualDensity: VisualDensity.compact,
                                  iconSize: 15,
                                  onPressed:
                                      _busy ? null : widget.onEditProfile,
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.isChinese
                              ? majorPack(run.majorId).nameZh
                              : majorPack(run.majorId).nameEn,
                          key: const ValueKey('campus-status-major'),
                          style: TextStyle(
                            color: gameInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.28,
                            fontFamily: context.isChinese ? 'sans-serif' : null,
                            fontFamilyFallback: context.isChinese
                                ? const [
                                    'Noto Sans CJK SC',
                                    'Noto Sans SC',
                                    'Microsoft YaHei',
                                    'SimHei'
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.choose(
                            'Route · ${_routeLabel(false)}',
                            '路线 · ${_routeLabel(true)}',
                          ),
                          key: const ValueKey('campus-status-route'),
                          style: const TextStyle(color: softInk, fontSize: 10.5),
                        ),
                        Row(children: [
                          Flexible(
                            child: Text(
                              run.enrolledCourseIds.map(courseCode).join(' · '),
                              key: const ValueKey('campus-status-courses'),
                              style: const TextStyle(
                                  color: softInk, fontSize: 10.5),
                            ),
                          ),
                          if (run.canEditCurrentCourses)
                            IconButton(
                              key: const ValueKey('campus-status-edit-courses'),
                              tooltip: context.choose('Edit courses', '编辑在读课程'),
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              constraints: const BoxConstraints(
                                  minWidth: 32, minHeight: 32),
                              visualDensity: VisualDensity.compact,
                              iconSize: 15,
                              onPressed: _busy ? null : _startCourseEditor,
                              icon: const Icon(Icons.edit_outlined),
                            ),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 132,
                  height: 132,
                  child: Align(
                    alignment: AlignmentDirectional.bottomEnd,
                    child: CampusHalfPortrait(
                      key: const ValueKey('campus-status-portrait'),
                      size: 130,
                      appearance: widget.appearance,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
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
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        button: true,
                        label: context.choose('Wave', '打招呼'),
                        child: InkWell(
                          key: const ValueKey('campus-dashboard-player-stage'),
                          onTap: () => setState(() => _activityAmbientCue++),
                          child: CampusMiniWalk(
                            key: const ValueKey('campus-activity-player'),
                            appearance: widget.appearance,
                            cue: _activityAmbientCue,
                            portraitMode: true,
                            roamWidth: 168,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('campus-energy-guide-toggle'),
                  tooltip: context.choose(
                    'Energy & rest rules',
                    '精力与休整规则',
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  visualDensity: VisualDensity.compact,
                  iconSize: 17,
                  color: softInk,
                  onPressed: _showEnergyRulesDialog,
                  icon: const Icon(Icons.help_outline_rounded),
                ),
              ],
            ),
          ),
          if (run.roguelikeCounters['lastWeekEndReason'] == 3 &&
              _actionSlot == 1)
            Padding(
              key: const ValueKey('campus-energy-depleted-notice'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                context.choose(
                  'Last week ended automatically when energy ran out. Restored to ${run.energy} (rest after ≤ 1 action this week for full cap + spark).',
                  '上周精力耗尽已自动结束本周，精力已恢复至 ${run.energy}（本周仅行动 ≤ 1 次后休整即可回满上限并拿火花）。',
                ),
                style: const TextStyle(
                  color: energyAccent,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          _recoveryPanel(base.firstWhere((o) => o.actionId == 'rest')),
          const SizedBox(height: 6),
          CampusTaskBoard(
            run: run,
            onTask: _startTaskCard,
            costLabelForAction: (id) => _listEnergyLabel(context, id),
            onRefresh: () => _shopAction('roguelikeTaskBoardRefresh', ''),
            onUnlock: (itemId) => _shopAction('roguelikeTaskUnlock', itemId),
            beforeCards: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Panel(
                  key: const ValueKey('campus-weekly-special-section'),
                  color: panelInk,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(context.choose("This week's special", '本周特殊'),
                          style: campusHeading.copyWith(fontSize: 16)),
                      const SizedBox(height: 6),
                      if (specials.isEmpty)
                        Text(context.choose('No special events this week',
                            '本周暂无特殊事件'),
                            style: const TextStyle(color: softInk)),
                      for (final option in specials) _actionCard(option),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.choose('Daily activities', '日常活动'),
                  key: const ValueKey('campus-daily-activities-heading'),
                  style: campusHeading.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          const SizedBox(height: 9),
          _actionGroup(
            id: 'class',
            title: context.choose('Study', '学习'),
            icon: Icons.school_outlined,
            options: [
              ...projectOptions('class'),
              base.firstWhere((option) => option.actionId == 'class'),
            ],
          ),
          _actionGroup(
            id: 'research',
            title: context.choose('Research', '科研'),
            icon: Icons.science_outlined,
            options: [
              ...research,
            ],
          ),
          _actionGroup(
            id: 'social',
            title: context.choose('Social', '社交'),
            icon: Icons.people_outline_rounded,
            options: [
              ...projectOptions('social'),
              base.firstWhere((option) => option.actionId == 'social'),
              ..._socialActions(context)
                  .where((o) => o.sceneSource == 'dateMeet'),
            ],
          ),
          _actionGroup(
            id: 'life',
            title: context.choose('Campus life', '校园生活'),
            icon: Icons.park_outlined,
            options: [
              ...projectOptions('life'),
              ...projectOptions('club'),
              base.firstWhere((option) => option.actionId == 'club'),
              base.firstWhere((option) => option.actionId == 'life'),
              (
                actionId: 'life',
                title: context.choose('Play with your roommate', '和室友打两局'),
                detail: context.choose('Join the dorm game', '和室友组队玩一会儿'),
                icon: Icons.sports_esports_outlined,
                sceneSource: 'dormCoop',
                color: const Color(0xff9c5a18),
                eventId: null,
                forceDialogue: false,
              ),
              (
                actionId: 'life',
                title: context.choose('Weekend trip', '周边走走'),
                detail: context.choose('Take the bus out of campus', '坐车去校外走走'),
                icon: Icons.directions_bus_outlined,
                sceneSource: 'travel',
                color: energyMint,
                eventId: null,
                forceDialogue: false,
              ),
            ],
          ),
          _actionGroup(
            id: 'weekly-campus-outings',
            title: context.choose('This week around campus', '本周校园风物'),
            icon: Icons.event_available_outlined,
            options: [
              for (final outing in campusWeeklyOutings(run))
                (
                  actionId: 'life',
                  title: _say(context, outing.title),
                  detail: _say(context, outing.detail),
                  icon: Icons.event_available_outlined,
                  sceneSource: outing.id,
                  color: const Color(0xff9c5a18),
                  eventId: null,
                  forceDialogue: false,
                ),
            ],
          ),
          _actionGroup(
            id: 'work',
            title: context.choose('Work', '打工'),
            icon: Icons.payments_outlined,
            options: [
              ...projectOptions('work'),
              base.firstWhere((option) => option.actionId == 'work'),
            ],
          ),
        ],
      ],
    );
  }

  Widget _actionCard(_RoguelikeActionOption option) {
    final event = campusExtraEventsById[option.eventId];
    final outing = campusOutingChoice(option.sceneSource);
    final mealPrice = _mealPrice(option.actionId, option.sceneSource);
    final recoveryHint = mealPrice > 0 && run.money >= mealPrice &&
        run.energy <= CampusRoguelikeEngine.mealRecoveryHintThreshold;
    final approved = mealPrice == 0 && option.eventId == null && !option.forceDialogue
        ? selectApprovedCampusEvent(run, option.actionId, sceneSource: option.sceneSource)
        : null;
    final hasApprovedChoices = approved?.dialogueFor(run).choices.any(
        (choice) => choiceMeetsStatRequirements(run, choice)) ?? false;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: _WeeklyActionCard(
        option: option,
        tag: _activityTagForOption(option),
        mealRecoveryHint: recoveryHint,
        stats: [
          if (mealPrice > 0) ...[
            (label: '−¥$mealPrice', color: moneyAccent),
            if (!recoveryHint)
              (
                label: 'BOLT:+$_mealRecoveryPreview',
                color: energyAccent,
              ),
          ] else if (hasApprovedChoices || event != null || outing != null)
            (label: context.choose('Depends on choice', '随选项变化'), color: softInk)
          else ..._actionPreviewStats(context, option.actionId, sceneSource: option.sceneSource),
          if (outing != null && outing.cost > 0)
            (
              label:
                  context.choose('Up to ¥${outing.cost}', '最多 ¥${outing.cost}'),
              color: moneyAccent,
            ),
        ],
        deadlineLabel: event == null
            ? null
            : context.choose(
                event.deadlineLabelEn(run),
                event.deadlineLabelZh(run),
              ),
        enabled: !_busy && !_weekendPromptScheduled && run.money >= mealPrice,
        armed: _armedOptionKey == _optionKey(option),
        onTap: () => _armOrEnter(option, () => _startAction(option)),
      ),
    );
  }

  Widget _actionGroup({
    required String id,
    required String title,
    String? subtitle,
    required IconData icon,
    required List<_RoguelikeActionOption> options,
  }) =>
      _actionFold(
        id: id,
        title: title,
        subtitle: subtitle,
        icon: icon,
        children: [for (final option in options) _actionCard(option)],
      );

  Widget _actionFold({
    required String id,
    required String title,
    String? subtitle,
    bool highlighted = false,
    bool initiallyExpanded = false,
    required IconData icon,
    required List<Widget> children,
  }) {
    final accent = _brightStripeColor(id, highlight: highlighted);
    final textInk = _deepActionInk(id, highlight: highlighted);
    final isMeals = id == 'meal';
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: DecoratedBox(
        key: ValueKey('campus-action-surface-$id'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color.lerp(panelInk, accent, highlighted ? .16 : .115)!,
              Color.lerp(panelInk, accent, highlighted ? .05 : .035)!,
              panelInk.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.58, 1.0],
          ),
        ),
        child: _ActionStripe(
          action: id,
          short: true,
          width: 3.5,
          headerHeight: 26,
          child: ExpansionTile(
            key: PageStorageKey('campus-action-group-$id'),
            controller: isMeals ? _mealFold : null,
            initiallyExpanded: initiallyExpanded,
            onExpansionChanged: (expanded) {
              if (!expanded) {
                if (isMeals) _choosingMealForTask = null;
                return;
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _activeTask == null) {
                  setState(() => _activityAmbientCue++);
                }
              });
            },
            dense: false,
            backgroundColor: Colors.transparent,
            collapsedBackgroundColor: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            tilePadding: const EdgeInsetsDirectional.fromSTEB(14, 2, 10, 2),
            childrenPadding: isMeals
                ? EdgeInsets.zero
                : const EdgeInsetsDirectional.fromSTEB(10, 4, 8, 6),
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Icon(icon, color: textInk, size: 20),
            title: Text(
              title,
              key: isMeals ? _mealHeading : null,
              style: campusHeading.copyWith(fontSize: 15, color: textInk),
            ),
            subtitle: subtitle == null
                ? null
                : Text(
                    subtitle,
                    style: TextStyle(
                      color: textInk,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
            iconColor: textInk,
            collapsedIconColor: textInk,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _collectionPage() => CampusAchievementItemsPage(
        run: run,
        achievementState: _achievementState,
        onChanged: () => setState(() {}),
        onShopAction: _shopAction,
        showItems: false,
        showNetwork: true,
        showEndings: true,
        footprintsAppearance: widget.appearance,
        onRenameContact: (id, name) async {
          final persist = widget.onRenameContact;
          final changed = persist == null || await persist(id, name);
          if (mounted && changed) {
            setState(() {
              if (persist == null) run.contactNames[id] = name;
            });
          }
          return changed;
        },
      );

  Widget _coursePage({required bool canClose}) => Column(
        children: [
          if (canClose)
            Material(
              color: panelInk,
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Text(
                      context.choose('Course schedule', '本期课表'),
                      style: campusHeading.copyWith(fontSize: 17),
                    ),
                  ),
                ),
                if (run.canEditCurrentCourses)
                  TextButton.icon(
                    key: const ValueKey('campus-course-edit-toggle'),
                    onPressed: _busy
                        ? null
                        : () =>
                            setState(() => _editingCourses = !_editingCourses),
                    icon: Icon(
                        _editingCourses ? Icons.close : Icons.edit_outlined,
                        size: 16),
                    label: Text(_editingCourses
                        ? context.choose('Cancel edits', '取消编辑')
                        : context.choose('Edit courses', '编辑课程')),
                  ),
              ]),
            ),
          Expanded(child: _courseSelection()),
        ],
      );

  Widget _courseSelection() => CampusCourseSelectionPanel(
        key: ValueKey((
          run.sessionIndex,
          run.majorId,
          run.enrolledCourseIds.join(','),
          _courseSelectionRequired,
          _editingCourses,
        )),
        run: run,
        allowEdits: _editingCourses && run.canEditCurrentCourses,
        majorId: run.majorId,
        sessionIndex: run.sessionIndex,
        initialCourseIds: run.enrolledCourseIds,
        onComplete: _saveCourses,
      );

  Future<bool> _shopAction(String action, String itemId) async {
    final dispatch = widget.onShopAction;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final changed = dispatch != null
        ? await dispatch(action, itemId)
        : switch (action) {
            'roguelikePurchase' => CampusShopEngine.purchase(run, itemId),
            'roguelikeEquip' => CampusShopEngine.equip(run, itemId),
            'roguelikeUnequip' => CampusShopEngine.unequip(run, itemId),
            'roguelikeUseItem' => CampusShopEngine.useConsumable(run, itemId),
            'roguelikeTaskBoardRefresh' =>
              CampusTaskBoardEngine.refreshBoard(run),
            'roguelikeTaskUnlock' =>
              CampusTaskBoardEngine.unlockLockedTask(run, itemId),
            _ => false,
          };
    if (changed && mounted) {
      final settled = widget.readSettledRun?.call() ?? run;
      final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
      setState(() {});
      if (unlocks.isNotEmpty) {
        final immediate = switch (action) {
          'roguelikePurchase' => const {'shop_regular', 'first_equipment'},
          'roguelikeEquip' => const {'first_equipment'},
          _ => const <String>{},
        };
        final ordered = [
          ...unlocks.where((unlock) => immediate.contains(unlock.trackId)),
          ...unlocks.where((unlock) => !immediate.contains(unlock.trackId)),
        ];
        unawaited(_weekNotices.achievements(context, ordered, run: settled));
      }
    }
    return changed;
  }

  Widget _shopPage() => ListView(
        key: const ValueKey('shop-page'),
        children: [
          if (_weekToWelcome case final week?)
            Container(
              key: const ValueKey('weekend-shop-transition-banner'),
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: panelInk,
                border: Border.all(color: cardLine),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.choose(
                      'Weekend settlement complete. Restock before heading back.',
                      '周末结算完成 · 补给休息后重回校园',
                    ),
                    style: campusHeading.copyWith(fontSize: 14),
                  ),
                  if (_weeklyAchievementRecap.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    CampusAchievementReceipt(
                      key: const ValueKey('weekly-achievement-recap'),
                      unlocks: _weeklyAchievementRecap,
                      run: run,
                    ),
                  ],
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const ValueKey('weekend-enter-next-week'),
                    onPressed: () => _selectTab(CampusTab.campus.index),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(context.choose(
                      'Enter Week $week · Back to campus',
                      '进入第 $week 周（回校园）',
                    )),
                  ),
                ],
              ),
            ),
          CampusMiniShopSheet(
            run: run,
            embedded: true,
            onBuy: (id) => _shopAction('roguelikePurchase', id),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              key: const ValueKey('shop-loadout-section'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 22, color: cardLine),
                Text(context.choose('Equipment', '装备'), style: campusHeading),
                const SizedBox(height: 10),
                CampusEquippedSlots(
                  key: const ValueKey('campus-equipped-items'),
                  keyPrefix: 'campus-equipped-item-slot',
                  run: run,
                  onUnequip: (id) => _shopAction('roguelikeUnequip', id),
                ),
                const SizedBox(height: 12),
                Text(context.choose('Owned equipment', '已拥有装备')),
                CampusOwnedItemGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-owned-equipment',
                  onEquip: (id) => _shopAction('roguelikeEquip', id),
                ),
                const Divider(height: 22, color: cardLine),
                Text(context.choose('Consumables', '消耗品'),
                    style: campusHeading),
                CampusConsumableGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-consumable',
                  onUse: (id) => _shopAction('roguelikeUseItem', id),
                ),
              ],
            ),
          ),
        ],
      );

  String _timeLabel() => context.choose(
        'Week ${run.totalWeekPlayed} / ${run.campaignWeeks}',
        '第 ${run.totalWeekPlayed} / ${run.campaignWeeks} 周',
      );

  String _routeLabel(bool chinese) {
    final route = switch (run.goal) {
      'gpa' => 'perfect_gpa',
      'research' => 'tech_lover',
      'romance' => 'romance',
      'life' => 'have_fun',
      _ => run.traitId,
    };
    return switch (route) {
      'perfect_gpa' => chinese ? '学业优先' : 'Academic focus',
      'tech_lover' => chinese ? '技术探索' : 'Tech exploration',
      'have_fun' => chinese ? '校园生活' : 'Campus life',
      'popular_maybe' => chinese ? '社交交流' : 'Social life',
      'romance' => chinese ? '感情路线' : 'Romance',
      _ => chinese ? '自由探索' : 'Open exploration',
    };
  }
}

