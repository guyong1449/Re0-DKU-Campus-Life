import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_dialogue_engine.dart';
import '../domain/engine/campus_gameplay_models.dart';
import '../domain/engine/campus_task_board.dart';
import '../domain/engine/campus_weekly_class.dart';
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/engine/handlers/campus_meta_handler.dart';
import '../domain/engine/major_catalog.dart' show isValidCourseSelection;
import '../domain/events/event_registry.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_dialogue.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_audio.dart';
import 'campus_dashboard_action_option.dart';
import 'campus_dashboard_modules.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_session.dart';
import 'campus_dashboard_view.dart';
import 'campus_ending_page.dart';
import '../domain/engine/campus_gameplay_action_rules.dart';
import '../domain/engine/campus_gameplay_week_progression.dart';
import 'widgets/campus_weekly_rewards_toast.dart';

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
    this.onSocialAction,
    this.onRenameContact,
    this.onCustomizeContact,
    this.catalog,
    this.onNewRun,
    this.readSettledRun,
    this.readActiveCampusSlot,
    this.readAchievementState,
    this.onCourses,
    this.onSaveCoursesAndRoommate,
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
    CampusRun expectedRun,
    CampusRun draft,
    CampusActionSettlement? settlement,
  )? onSettleAction;
  final Future<bool> Function(String actionId, String source, String eventId,
      String sceneKey, int week)? onDiscoverScene;
  final Future<bool> Function(String, Map<String, dynamic>)? onSocialAction;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final Future<bool> Function(
    String id,
    CampusContactPatch patch,
  )? onCustomizeContact;
  final CampusRun? Function()? readSettledRun;
  final String? Function()? readActiveCampusSlot;
  final Map<String, dynamic>? Function()? readAchievementState;
  final Future<bool> Function(List<String> courseIds)? onCourses;
  final Future<bool> Function(
    List<String> courseIds, {
    String? roommateId,
    bool randomNewRoommate,
  })? onSaveCoursesAndRoommate;
  final Future<bool> Function(CampusWeekRecapIdentity)? onWeekendShopPromptSeen;
  final Future<bool> Function(String action, String itemId)? onShopAction;

  @override
  State<CampusRoguelikeDashboard> createState() =>
      _CampusRoguelikeDashboardState();
}

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  late AchievementState _achievementState;
  late final _sceneSession =
      CampusDashboardSceneSession((busy) => _busy = busy);
  final _chromeSession = CampusDashboardChromeSession();
  final _weekSession = CampusDashboardWeekSession();

  bool _busy = false;

  final _weekNotices = CampusWeekNotices();
  String? _justMet;

  @override
  void dispose() {
    CampusAudio.setScene(CampusBgmScene.daily);

    _modulesInstance?.dispose();
    _weekNotices.dispose();
    super.dispose();
  }

  bool get _courseSelectionRequired => run.courseSelectionOpen;

  CampusRun? _previewRun;
  CampusRun get run => _previewRun ?? widget.run;

  Future<CampusActionMetrics?> _commitActionDraft(
    String actionId,
    CampusRun expectedRun,
    CampusRun draft, [
    CampusActionSettlement? settlement,
  ]) async {
    final dispatch = widget.onSettleAction;
    if (dispatch != null) {
      return dispatch(actionId, expectedRun, draft, settlement);
    }
    if (!identical(run, expectedRun)) return null;

    // A standalone dashboard can be hosted without a save controller.
    final buff = CampusWeeklyClassEngine.choiceFor(actionId);
    final metrics = buff != null
        ? CampusWeeklyClassEngine.settle(draft, buff)
        : await widget.onAction(actionId)
            ? emptyCampusActionMetrics
            : null;
    if (metrics != null) _previewRun = draft;
    return metrics;
  }

  @override
  void initState() {
    super.initState();
    _achievementState = AchievementState.fromJson(widget.achievementStateJson);
    _chromeSession.selectedTab = widget.initialTab ??
        (_courseSelectionRequired ? CampusTab.courses : CampusTab.campus);
    _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
    _chromeSession.editingCourses =
        widget.editCoursesOnOpen && run.canEditCurrentCourses;
    CampusTaskBoardEngine.ensureBoard(run);
    if (_modules.weekly.canOpenWeeklyOpening) {
      _modules.weekly.applyWeeklyOpeningIntroOrNext();
    }
    _modules.notices.scheduleWeekendShopPrompt();
  }

  void _resetTransientChrome() {
    _chromeSession
      ..armedOptionKey = null
      ..armedAt = null
      ..backpackOpen = false
      ..armedBackpackItemId = null
      ..editingCourses = false
      ..showNextWeekInShop = false
      ..friendMeal = null
      ..roommatePick = null;
  }

  void _resetTransientWeekState() {
    _weekSession.weeklyOpeningScheduled = false;
  }

  void _handleSystemBack(bool didPop, Object? _) {
    if (didPop) return;
    if (_sceneSession.active != null) return;
    if (_chromeSession.backpackOpen) {
      _closeBackpack();
      return;
    }
    widget.onHome();
  }

  @override
  void didUpdateWidget(covariant CampusRoguelikeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run)) _previewRun = null;
    if (oldWidget.run.seed != widget.run.seed) {
      _weekSession
        ..shownFriendEventIds.clear()
        ..lastLowEnergyNoticeWeek = null;
    }
    if (oldWidget.achievementStateJson != widget.achievementStateJson) {
      _achievementState =
          AchievementState.fromJson(widget.achievementStateJson);
    }
    if (oldWidget.run.phase != CampusPhase.finale &&
        widget.run.phase == CampusPhase.finale) {
      _resetTransientChrome();
      _chromeSession
        ..selectedTab = CampusTab.campus
        ..previousTabIndex = CampusTab.campus.index;
    } else if (oldWidget.run.phase == CampusPhase.finale &&
        widget.run.phase != CampusPhase.finale) {
      _resetTransientChrome();
      _resetTransientWeekState();
      final nextTab =
          _courseSelectionRequired ? CampusTab.courses : CampusTab.campus;
      _chromeSession
        ..selectedTab = nextTab
        ..previousTabIndex = nextTab.index;
    } else if (oldWidget.initialTab != widget.initialTab &&
        widget.initialTab != null) {
      _chromeSession
        ..previousTabIndex = _chromeSession.selectedTab.index
        ..selectedTab = widget.initialTab!;
    }
    CampusTaskBoardEngine.ensureBoard(run);
    if (_modules.weekly.canOpenWeeklyOpening) {
      _modules.weekly.applyWeeklyOpeningIntroOrNext();
    }
    _modules.notices.scheduleWeekendShopPrompt();
  }

  int _mealPrice(String actionId, String? source) => actionId == 'meal'
      ? CampusActionRules.recoveryMealPrice(
          run, CampusRecoveryMeal.forSource(source))
      : 0;

  int get _mealRecoveryPreview =>
      (CampusActionRules.energyMaxForRun(run) - run.energy)
          .clamp(0, CampusActionRules.mealRecoveryEnergy);

  bool _canAffordMealChoice(DialogueChoice choice) {
    final active = _sceneSession.active;
    final displayRun = active?.displayRun ?? run;
    final price = active?.actionId == 'meal'
        ? CampusActionRules.recoveryMealPrice(
            displayRun, CampusRecoveryMeal.forSource(active?.task.sceneSource))
        : 0;
    return displayRun.money >=
            price + dialogueChoiceRequiredCash(displayRun, choice) &&
        dialogueChoiceCanReceivePaidItem(displayRun, choice);
  }

  void _selectTab(int index) {
    final requested = CampusTab.values[index];
    final tab = _courseSelectionRequired && requested == CampusTab.campus
        ? CampusTab.courses
        : requested;
    if (tab == _chromeSession.selectedTab) return;
    final welcome = tab == CampusTab.campus ? _weekSession.weekToWelcome : null;
    setState(() {
      _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
      _chromeSession.selectedTab = tab;
      _chromeSession.armedOptionKey = null;
      if (tab == CampusTab.campus) _chromeSession.showNextWeekInShop = false;
      if (tab != CampusTab.campus) {
        _chromeSession.backpackOpen = false;
        _chromeSession.armedBackpackItemId = null;
      }
      if (tab != CampusTab.collection) {
        _chromeSession.friendMeal = null;
        _chromeSession.roommatePick = null;
      }
      if (welcome != null) _weekSession.weekToWelcome = null;
    });
    if (welcome != null) {
      unawaited(_weekNotices.nextWeek(context, welcome,
          interSchoolUnlocked: welcome == interSchoolUnlockWeek(run)));
    } else if (!_weekSession.weekendPromptScheduled) {
      _weekNotices.dismiss();
    }
  }

  void _openCourses() => _selectTab(CampusTab.courses.index);

  @override
  Widget build(BuildContext context) {
    final showingFinale = _sceneSession.active == null &&
        run.phase == CampusPhase.finale &&
        widget.catalog != null &&
        _chromeSession.selectedTab == CampusTab.campus;
    CampusAudio.setScene(_modules.presentation.musicForPage(showingFinale));
    _modules.weekly.scheduleWeeklyOpening();
    final Widget content;
    if (showingFinale) {
      content = CampusEndingPage(
        run: run,
        appearance: widget.appearance,
        catalog: widget.catalog!,
        unlockedEndingIds: _achievementState.unlockedEndingIds,
        onHome: widget.onHome,
        onNewRun: widget.onNewRun ?? () async => widget.onHome(),
        onExtendToFull:
            run.campaignWeeks <= CampusWeekProgression.sprintCampaignWeeks &&
                    widget.onShopAction != null
                ? () async {
                    final saved =
                        await widget.onShopAction!('roguelikeExtendSprint', '');
                    if (!saved || !mounted) return;
                    final settled = widget.readSettledRun?.call() ?? run;
                    setState(() {
                      _resetTransientChrome();
                      _resetTransientWeekState();
                      final nextTab = settled.courseSelectionOpen
                          ? CampusTab.courses
                          : CampusTab.campus;
                      _chromeSession
                        ..selectedTab = nextTab
                        ..previousTabIndex = nextTab.index;
                      _weekSession.weekToWelcome = settled.totalWeekPlayed;
                    });
                  }
                : null,
        onSelectPrimaryEnding: widget.onShopAction == null
            ? null
            : (endingId) async {
                await widget.onShopAction!(
                    'roguelikeSelectPrimaryEnding', endingId);
              },
      );
    } else {
      // Read the HUD label before wiring the remaining tabs, as in the shell.
      final timeLabel = _modules.tabs.timeLabel();
      content = buildCampusDashboardView(
        context,
        readRun: () => run,
        chromeSession: _chromeSession,
        sceneSession: _sceneSession,
        weekNotices: _weekNotices,
        busy: () => _busy,
        courseSelectionRequired: () => _courseSelectionRequired,
        onHome: widget.onHome,
        timeLabel: () => timeLabel,
        onToggleStats: _toggleStats,
        onEnergyGuide: _modules.recovery.showEnergyRulesDialog,
        onToggleCourseEdit: _toggleCourseEdit,
        onSaveCourses: _saveCourses,
        onPickRoommateInCollection: _modules.openRoommatePicker,
        onAssignCourseInstructor: widget.onSocialAction == null
            ? null
            : (courseId, professorName, {packPortrait}) =>
                widget.onSocialAction!('assignCampusCourseInstructor', {
                  'courseId': courseId,
                  'professorName': professorName,
                  if (packPortrait != null)
                    'packPortrait': packPortrait.toJson(),
                }),
        buildCampusPage: _campusPage,
        buildShopPage: _modules.tabs.shopPage,
        buildCollectionPage: () =>
            _modules.tabs.collectionPage(widget.onSocialAction),
        buildBackpackRail: (context) =>
            _modules.backpack.inlineBackpackSideRail(context),
        buildBackpackHandle: (context) =>
            _modules.backpack.dockedBackpackHandle(context),
        onCloseBackpack: _closeBackpack,
        onSelectTab: _selectTab,
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _handleSystemBack,
      child: content,
    );
  }

  void _closeBackpack() {
    if (!_chromeSession.backpackOpen &&
        _chromeSession.armedBackpackItemId == null) {
      return;
    }
    setState(() {
      _chromeSession.backpackOpen = false;
      _chromeSession.armedBackpackItemId = null;
    });
  }

  void _toggleStats() {
    CampusAudio.playSoftTap();
    setState(() {
      final tab = _chromeSession.selectedTab;
      _chromeSession.hudStatsExpanded[tab] =
          !(_chromeSession.hudStatsExpanded[tab] ?? true);
    });
  }

  void _toggleCourseEdit() => setState(
        () => _chromeSession.editingCourses = !_chromeSession.editingCourses,
      );

  CampusDashboardModules? _modulesInstance;
  CampusDashboardModules get _modules =>
      _modulesInstance ??= CampusDashboardModules(
    context: context,
    sceneSession: _sceneSession,
    chromeSession: _chromeSession,
    weekSession: _weekSession,
    weekNotices: _weekNotices,
    readRun: () => run,
    readAppearance: () => widget.appearance,
    readCatalog: () => widget.catalog,
    readEditProfile: () => widget.onEditProfile,
    readBusy: () => _busy,
    setBusy: (busy) => _busy = busy,
    readAchievementState: () => _achievementState,
    readSettledRunCallback: () => widget.readSettledRun,
    readActiveCampusSlot: () => widget.readActiveCampusSlot?.call(),
    readShopDispatch: () => widget.onShopAction,
    readRenameDispatch: () => widget.onRenameContact,
    readCustomizeDispatch: () => widget.onCustomizeContact,
    readDiscoverDispatch: () => widget.onDiscoverScene,
    readWeekendAcknowledge: () => widget.onWeekendShopPromptSeen,
    commitActionDraft: _commitActionDraft,
    settledAchievementUnlocks: _settledAchievementUnlocks,
    takeJustMet: _takeJustMet,
    setJustMet: (met) => _justMet = met,
    updateDashboard: _updateDashboard,
    selectTab: _selectTab,
    selectActivityArea: _selectActivityArea,
    advanceAmbientCue: _advanceAmbientCue,
    disarmOnScroll: _disarmOnScroll,
    isArmed: _isArmed,
    armOrEnter: _armOrEnter,
    startCourseEditor: _startCourseEditor,
    mealPrice: _mealPrice,
    mealRecoveryPreview: () => _mealRecoveryPreview,
    canAffordMealChoice: _canAffordMealChoice,
    onDismissSparkIntro: _dismissSparkIntro,
  );

  void _dismissSparkIntro() {
    if (run.roguelikeCounters['sparkIntroSeen'] == 1) return;
    _updateDashboard(() {
      run.roguelikeCounters['sparkIntroSeen'] = 1;
    });
  }

  void _updateDashboard(VoidCallback update) => setState(update);

  String? _takeJustMet() {
    final met = _justMet;
    _justMet = null;
    return met;
  }

  void _selectActivityArea(String area) {
    _updateDashboard(() {
      _chromeSession.selectedActivityArea = area;
      _chromeSession.armedOptionKey = null;
    });
  }

  void _advanceAmbientCue() =>
      _updateDashboard(() => _sceneSession.activityAmbientCue++);

  void _disarmOnScroll() {
    _updateDashboard(() {
      _chromeSession.armedOptionKey = null;
      _chromeSession.armedAt = null;
      _chromeSession.scrollDisarmToken++;
    });
  }

  bool _isArmed(CampusDashboardActionOption option) =>
      _chromeSession.armedOptionKey == _optionKey(option);

  (int, CampusDashboardActionKey) _optionKey(
          CampusDashboardActionOption option) =>
      (run.totalWeekPlayed, option.selectionKey);

  void _armOrEnter(CampusDashboardActionOption option, VoidCallback onEnter) {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final key = _optionKey(option);
    if (_chromeSession.armedOptionKey != key) {
      _updateDashboard(() {
        _chromeSession.armedOptionKey = key;
        _chromeSession.armedAt = DateTime.now();
      });
      CampusAudio.playChoiceTap();
      return;
    }
    if (_chromeSession.armedAt != null &&
        DateTime.now().difference(_chromeSession.armedAt!) <
            const Duration(milliseconds: 150)) {
      return;
    }
    _updateDashboard(() {
      _chromeSession.armedOptionKey = null;
      _chromeSession.armedAt = null;
    });
    onEnter();
  }

  void _startCourseEditor() {
    if (_busy || !run.canEditCurrentCourses) return;
    _openCourses();
    _updateDashboard(() => _chromeSession.editingCourses = true);
  }

  Future<void> _saveCourses(
    List<String> courseIds, {
    String? roommateId,
    bool randomNewRoommate = false,
  }) async {
    final requiredSelection = _courseSelectionRequired;
    if (!requiredSelection &&
        (!_chromeSession.editingCourses || !run.canEditCurrentCourses)) {
      return;
    }
    final saveWithRoommate = widget.onSaveCoursesAndRoommate;
    final save = widget.onCourses;
    if (saveWithRoommate == null && save == null) {
      if (!isValidCourseSelection(
        run.majorId,
        courseIds,
        sessionIndex: run.sessionIndex,
        progress: run,
      )) {
        return;
      }
      _updateDashboard(() {
        if (requiredSelection) {
          run.bindRoommateForSession(
            session: run.sessionIndex,
            friendId: roommateId,
            randomNew: randomNewRoommate,
          );
        }
        run
          ..enrolledCourseIds = List.of(courseIds)
          ..counters.courseSelectionRequired = false;
        _chromeSession.editingCourses = false;
        if (requiredSelection) _chromeSession.selectedTab = CampusTab.campus;
      });
      return;
    }
    final saved = saveWithRoommate != null
        ? await saveWithRoommate(
            courseIds,
            roommateId: roommateId,
            randomNewRoommate: randomNewRoommate,
          )
        : await save!(courseIds);
    if (mounted && saved) {
      final settled = widget.readSettledRun?.call() ?? run;
      final shouldReturnToCampus =
          requiredSelection && !settled.courseSelectionOpen;
      _updateDashboard(() {
        _chromeSession.editingCourses = false;
        if (shouldReturnToCampus) {
          _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
          _chromeSession.selectedTab = CampusTab.campus;
          final welcome = _weekSession.weekToWelcome;
          if (welcome != null) {
            _weekSession.weekToWelcome = null;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              unawaited(_weekNotices.nextWeek(
                context,
                welcome,
                interSchoolUnlocked: welcome == interSchoolUnlockWeek(settled),
              ));
            });
          }
          _modules.weekly.applyWeeklyOpeningIntroOrNext();
        }
      });
    }
  }

  List<AchievementUnlockToast> _settledAchievementUnlocks(
    AchievementState before,
    CampusRun settled,
  ) {
    final json = widget.readAchievementState?.call();
    final List<AchievementUnlockToast> unlocks;
    if (json == null) {
      unlocks = updateAchievements(_achievementState, settled);
    } else {
      _achievementState = AchievementState.fromJson(json);
      unlocks = achievementUnlocksBetween(before, _achievementState);
    }
    recordUnreadCampusAchievements(settled, unlocks);
    return unlocks;
  }

  Widget _campusPage() => buildCampusDashboardCampusPage(
        context,
        activeScene: _sceneSession.active,
        buildActiveEvent: _modules.sceneStage.activeEventPage,
        showWeeklyRoutine: () =>
            _sceneSession.showingRoutineIntro ||
            _modules.weekly.canOpenWeeklyOpening,
        buildWeeklyRoutine: () => _modules.weekly.buildWeeklyRoutineIntro(),
        courseSelectionRequired: () => _courseSelectionRequired,
        buildActivities: () => _modules.actionsTab.campusActivities(),
      );
}
