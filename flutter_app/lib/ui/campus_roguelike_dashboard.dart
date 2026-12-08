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
    this.onCustomizeContact,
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
  final Future<CampusActionMetrics?> Function(
    String taskId,
    CampusRun draft,
    CampusActionSettlement? settlement,
  )? onSettleAction;
  final Future<bool> Function(String actionId, String source, String eventId,
      String sceneKey, int week)? onDiscoverScene;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final Future<bool> Function(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
  })? onCustomizeContact;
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

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  void _updateDashboard(VoidCallback update) => setState(update);

  late AchievementState _achievementState;
  CampusTask? _activeTask;
  CampusWeeklyClassSession? _activeWeeklyClass;
  bool _weeklyClassScheduled = false;
  bool _weeklyFestivalScheduled = false;
  bool _showingRoutineIntro = false;
  bool _inWeeklyPreEvent = false;
  int? _routineIntroShownWeek;
  Timer? _routineIntroTimer;

  DialogueScene? _dialogue;
  int _activityAmbientCue = 0;
  bool _settlingChoice = false;
  CampusDialogueSettlement? _eventSettlement;
  bool get _eventSettled => _eventSettlement != null;
  CampusRun? _settledEventRun;
  VoidCallback? _afterEvent;
  String? _pendingActionId;
  String? _pendingEventId;
  String? _pendingTargetContactId;
  int? _pendingTaskCardId;
  int? _choosingMealForTask;

  CampusStoryEffect? _pendingStoryEffect;
  int _activeSceneOccurrence = 1;
  bool _busy = false;
  String? _armedOptionKey;
  String _selectedActivityArea = 'meal';
  bool _backpackOpen = false;
  double? _backpackHandleTop;
  String? _armedBackpackItemId;
  DateTime? _armedAt;
  int _scrollDisarmToken = 0;

  bool _weekendPromptScheduled = false;
  bool _showingWeekRecap = false;
  final _weekNotices = CampusWeekNotices();
  int? _lastLowEnergyNoticeWeek;
  int? _weekToWelcome;
  String? _justMet;
  (int, CampusPhase)? _failedWeekend;

  @override
  void dispose() {
    _routineIntroTimer?.cancel();
    CampusAudio.setScene(CampusBgmScene.daily);

    _weekNotices.dispose();
    super.dispose();
  }

  late CampusTab _selectedTab;
  final int _peopleOpenRequest = 0;
  final Map<CampusTab, bool> _hudStatsExpanded = {
    for (final tab in CampusTab.values) tab: tab == CampusTab.campus,
  };
  int _previousTabIndex = 0;
  bool _showNextWeekInShop = false;
  bool _editingCourses = false;

  bool get _courseSelectionRequired => run.courseSelectionOpen;

  CampusRun? _previewRun;
  CampusRun get run => _previewRun ?? widget.run;

  Future<CampusActionMetrics?> _commitActionDraft(
    String actionId,
    CampusRun draft, [
    CampusActionSettlement? settlement,
  ]) async {
    final dispatch = widget.onSettleAction;
    if (dispatch != null) return dispatch(actionId, draft, settlement);

    // A standalone dashboard can be hosted without a save controller.
    final buff = CampusWeeklyClassEngine.choiceFor(actionId);
    final metrics = buff != null
        ? CampusWeeklyClassEngine.settle(draft, buff)
        : await widget.onAction(actionId) ? emptyCampusActionMetrics : null;
    if (metrics != null) _previewRun = draft;
    return metrics;
  }

  int get _actionSlot => run.counters.actionSlot;

  @override
  void initState() {
    super.initState();
    _achievementState = AchievementState.fromJson(widget.achievementStateJson);
    _selectedTab = widget.initialTab ??
        (_courseSelectionRequired ? CampusTab.courses : CampusTab.campus);
    _previousTabIndex = _selectedTab.index;
    _editingCourses = widget.editCoursesOnOpen && run.canEditCurrentCourses;
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      if (_routineIntroShownWeek != run.totalWeekPlayed) {
        _routineIntroShownWeek = run.totalWeekPlayed;
        _showingRoutineIntro = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_showingRoutineIntro) return;
          if (MediaQuery.disableAnimationsOf(context)) {
            _enterWeeklyRoutineFromIntro();
          }
        });
      } else {
        _applyWeeklyClassState();
      }
    }
    _scheduleWeekendShopPrompt();
  }

  @override
  void didUpdateWidget(covariant CampusRoguelikeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run)) _previewRun = null;
    if (oldWidget.achievementStateJson != widget.achievementStateJson) {
      _achievementState =
          AchievementState.fromJson(widget.achievementStateJson);
    }
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      if (_routineIntroShownWeek != run.totalWeekPlayed) {
        _routineIntroShownWeek = run.totalWeekPlayed;
        _showingRoutineIntro = true;
      } else {
        _applyWeeklyClassState();
      }
    }
    _scheduleWeekendShopPrompt();
  }

  int _mealPrice(String actionId, String? source) => actionId == 'meal'
      ? CampusRoguelikeEngine.recoveryMealPrice(
          run, CampusRecoveryMeal.forSource(source))
      : 0;

  int get _mealRecoveryPreview =>
      (CampusRoguelikeEngine.energyMaxForRun(run) - run.energy)
          .clamp(0, CampusRoguelikeEngine.mealRecoveryEnergy);

  int _activeMealPrice() =>
      _mealPrice(_pendingActionId ?? '', _activeTask?.sceneSource);

  bool _canAffordMealChoice(DialogueChoice choice) {
    final price = _activeMealPrice();
    return run.money >= price + dialogueChoiceMoneyCost(run, choice);
  }

  void _selectTab(int index) {
    final tab = CampusTab.values[index];
    if (tab == _selectedTab) return;
    final welcome = tab == CampusTab.campus ? _weekToWelcome : null;
    setState(() {
      _previousTabIndex = _selectedTab.index;
      _selectedTab = tab;
      _armedOptionKey = null;
      if (tab == CampusTab.campus) _showNextWeekInShop = false;
      if (welcome != null) _weekToWelcome = null;
    });
    if (welcome != null) {
      unawaited(_weekNotices.nextWeek(context, welcome,
          interSchoolUnlocked: welcome == interSchoolUnlockWeek(run)));
    } else if (!_weekendPromptScheduled) {
      _weekNotices.dismiss();
    }
  }

  void _openCourses() => _selectTab(CampusTab.courses.index);

  @override
  Widget build(BuildContext context) {
    final showingFinale = _activeTask == null &&
        run.phase == CampusPhase.finale &&
        widget.catalog != null;
    CampusAudio.setScene(_musicForPage(showingFinale));
    _scheduleWeeklyClass();
    _scheduleWeeklyFestival();
    if (showingFinale) {
      return _RoguelikeFinalePage(
        run: run,
        appearance: widget.appearance,
        catalog: widget.catalog!,
        onHome: widget.onHome,
        onNewRun: widget.onNewRun ?? () async => widget.onHome(),
        onExtendToFull: run.campaignWeeks <=
                CampusRoguelikeEngine.sprintCampaignWeeks
            ? () async {
                setState(() {
                  CampusRoguelikeEngine.extendSprintToFullCampaign(run);
                  _selectedTab = CampusTab.campus;
                  _weekToWelcome = run.totalWeekPlayed;
                });
                await widget.onShopAction?.call('roguelikeExtendSprint', '');
              }
            : null,
        onSelectPrimaryEnding: (endingId) async {
          await widget.onShopAction
              ?.call('roguelikeSelectPrimaryEnding', endingId);
        },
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
                    onHome: widget.onHome,
                    showWeekDetails: _selectedTab == CampusTab.campus,
                    statsExpanded: _hudStatsExpanded[_selectedTab] ?? true,
                    onToggleStats: () {
                      CampusAudio.playSoftTap();
                      setState(() {
                        _hudStatsExpanded[_selectedTab] =
                            !(_hudStatsExpanded[_selectedTab] ?? true);
                      });
                    },
                    onSparkTap: () =>
                        showCampusSparkHelp(context, _settledEventRun ?? run),
                    onEnergyGuide: _showEnergyRulesDialog,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        TweenAnimationBuilder<double>(
                          key: ValueKey('tab-slide-${_selectedTab.index}'),
                          duration: MediaQuery.disableAnimationsOf(context) ||
                                  _selectedTab.index == _previousTabIndex
                              ? Duration.zero
                              : (_previousTabIndex == CampusTab.shop.index &&
                                      _selectedTab == CampusTab.campus)
                                  ? const Duration(milliseconds: 620)
                                  : const Duration(milliseconds: 340),
                          curve: Curves.easeInOutCubic,
                          tween: Tween(begin: 0.0, end: 1.0),
                          builder: (context, t, child) {
                            final sameTab =
                                _selectedTab.index == _previousTabIndex;
                            final fromShopToCampus =
                                _previousTabIndex == CampusTab.shop.index &&
                                    _selectedTab == CampusTab.campus;
                            final dx = fromShopToCampus
                                ? -0.36 * (1 - t)
                                : sameTab
                                    ? 0.0
                                    : (_selectedTab.index > _previousTabIndex
                                            ? 0.16
                                            : -0.16) *
                                        (1 - t);
                            return FractionalTranslation(
                              key: ValueKey(
                                  'tab-translation-${_selectedTab.index}'),
                              translation: Offset(dx, 0),
                              child: Opacity(
                                key: ValueKey(
                                    'tab-opacity-${_selectedTab.index}'),
                                opacity: sameTab
                                    ? 1.0
                                    : (0.45 + 0.55 * t).clamp(0.0, 1.0),
                                child: child,
                              ),
                            );
                          },
                          child: IndexedStack(
                            index: _selectedTab.index,
                            children: [
                              TickerMode(
                                enabled: _selectedTab == CampusTab.campus,
                                child: _campusPage(),
                              ),
                              _DashboardCoursesTab(
                                run: run,
                                canClose: !_courseSelectionRequired,
                                busy: _busy,
                                editing: _editingCourses,
                                selectionRequired: _courseSelectionRequired,
                                onToggleEdit: () => setState(() => _editingCourses = !_editingCourses),
                                onSave: _saveCourses,
                              ),
                              _shopPage(),
                              _collectionPage(),
                            ],
                          ),
                        ),
                        PositionedDirectional(
                          end: 0,
                          top: (_backpackHandleTop ?? 86.0).clamp(16.0, 260.0),
                          child: _inlineBackpackSideRail(context),
                        ),
                        _dockedBackpackHandle(context),
                        Positioned(
                          top: 12,
                          left: 14,
                          right: 14,
                          child: _WeekNoticeSlot(notices: _weekNotices),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: CampusBottomNavigation(
          current: _selectedTab,
          unreadAchievements: unreadCampusAchievementCount(run),
          onSelect: _busy ? null : (tab) => _selectTab(tab.index),
        ),
      ),
    );
  }

  ({
    CampusTask entry,
    DialogueScene dialogue,
    CampusTask visualTask,
    CampusSceneSpec spec,
    CampusEventContact? contact,
  })? _presentation;

  List<({String id, String name, String role, bool isCrush, bool hasInvite})>
      _unlockedClassmates(BuildContext context) {
    final peerIds = <String>{
      ...campusPeers.keys,
      ...campusRecurringContacts.keys,
      ...run.crushIds,
    };
    final result =
        <({String id, String name, String role, bool isCrush, bool hasInvite})>[];
    for (final id in peerIds) {
      if (!run.hasMetClassmate(id)) continue;
      final pair = run.classmateName(id);
      final customRole = run.contactRoles[id];
      final isCrush = run.crushIds.contains(id) ||
          CampusClassmateRoster.crushSlots.contains(id);
      final node = run.socialNetwork[id];
      final hasInvite = (node?.pendingMilestoneLevels.isNotEmpty ?? false);
      result.add((
        id: id,
        name: campusContactDisplayName(pair, context.isChinese),
        role: (customRole != null && customRole.trim().isNotEmpty)
            ? customRole.trim()
            : isCrush
                ? context.choose('Crush', '心动对象')
                : id == 'roommate'
                    ? context.choose('Roommate', '室友')
                    : context.choose('Classmate', '同学'),
        isCrush: isCrush,
        hasInvite: hasInvite,
      ));
    }
    return result;
  }

  List<({String id, String name, String role})> _unlockedProfessors(
      BuildContext context) {
    final professors = <({String id, String name, String role})>[];
    final seenProf = <String>{};
    for (final course in run.enrolledCourseIds) {
      final pair = run.instructor(course);
      if (!run.hasMetProfessor(pair.$2) || !seenProf.add(pair.$2)) continue;
      professors.add((
        id: pair.$2,
        name: campusContactDisplayName(pair, context.isChinese),
        role: courseCode(course),
      ));
    }
    if (run.hasResearchMentor) {
      final pair = run.contact(CampusBond.mentor);
      if (seenProf.add(pair.$2)) {
        professors.add((
          id: pair.$2,
          name: campusContactDisplayName(pair, context.isChinese),
          role: context.choose('Mentor', '导师'),
        ));
      }
    }
    return professors;
  }


}
