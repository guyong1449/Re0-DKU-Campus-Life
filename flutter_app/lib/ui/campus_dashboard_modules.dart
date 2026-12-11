import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_gameplay_models.dart';
import '../domain/engine/handlers/campus_meta_handler.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_dialogue.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_dashboard_action_option.dart';
import 'campus_dashboard_backpack.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_people.dart';
import 'campus_dashboard_session.dart';
import 'campus_dashboard_shop_actions.dart';
import 'campus_dashboard_tabs.dart';
import 'widgets/campus_dashboard_actions_tab.dart';
import 'widgets/campus_dashboard_activity_areas.dart';
import 'widgets/campus_dashboard_notices.dart';
import 'widgets/campus_dashboard_option_card.dart';
import 'widgets/campus_dashboard_options.dart';
import 'widgets/campus_dashboard_recovery_panel.dart';
import 'widgets/campus_dashboard_scene_entry.dart';
import 'widgets/campus_dashboard_scene_presentation.dart';
import 'widgets/campus_dashboard_scene_settlement.dart';
import 'widgets/campus_dashboard_scene_stage.dart';
import 'widgets/campus_dashboard_weekly_routine.dart';
import 'widgets/campus_weekly_rewards_toast.dart';

/// Connects the modules for one dashboard instance and initializes them on demand.
final class CampusDashboardModules {
  CampusDashboardModules({
    required BuildContext context,
    required CampusDashboardSceneSession sceneSession,
    required CampusDashboardChromeSession chromeSession,
    required CampusDashboardWeekSession weekSession,
    required CampusWeekNotices weekNotices,
    required ValueGetter<CampusRun> readRun,
    required ValueGetter<CampusAppearance> readAppearance,
    required ValueGetter<GameCatalog?> readCatalog,
    required ValueGetter<VoidCallback?> readEditProfile,
    required ValueGetter<bool> readBusy,
    required ValueChanged<bool> setBusy,
    required ValueGetter<AchievementState> readAchievementState,
    required ValueGetter<CampusRun? Function()?> readSettledRunCallback,
    required ValueGetter<String?> readActiveCampusSlot,
    required ValueGetter<Future<bool> Function(String action, String itemId)?>
        readShopDispatch,
    required ValueGetter<Future<bool> Function(String id, String name)?>
        readRenameDispatch,
    required ValueGetter<CampusContactCustomizeCallback?> readCustomizeDispatch,
    required ValueGetter<
            Future<bool> Function(
              String actionId,
              String source,
              String eventId,
              String sceneKey,
              int week,
            )?>
        readDiscoverDispatch,
    required ValueGetter<Future<bool> Function(CampusWeekRecapIdentity)?>
        readWeekendAcknowledge,
    required Future<CampusActionMetrics?> Function(String, CampusRun, CampusRun,
            [CampusActionSettlement?])
        commitActionDraft,
    required List<AchievementUnlockToast> Function(AchievementState, CampusRun)
        settledAchievementUnlocks,
    required String? Function() takeJustMet,
    required ValueChanged<String?> setJustMet,
    required void Function(VoidCallback) updateDashboard,
    required ValueChanged<int> selectTab,
    required ValueChanged<String> selectActivityArea,
    required VoidCallback advanceAmbientCue,
    required VoidCallback disarmOnScroll,
    required bool Function(CampusDashboardActionOption) isArmed,
    required void Function(CampusDashboardActionOption, VoidCallback)
        armOrEnter,
    required VoidCallback startCourseEditor,
    required int Function(String, String?) mealPrice,
    required ValueGetter<int> mealRecoveryPreview,
    required bool Function(DialogueChoice) canAffordMealChoice,
    VoidCallback? onDismissSparkIntro,
  })  : _context = context,
        _sceneSession = sceneSession,
        _chromeSession = chromeSession,
        _weekSession = weekSession,
        _weekNotices = weekNotices,
        _readRun = readRun,
        _readAppearance = readAppearance,
        _readCatalog = readCatalog,
        _readEditProfile = readEditProfile,
        _readBusy = readBusy,
        _setBusy = setBusy,
        _readAchievementState = readAchievementState,
        _readSettledRunCallback = readSettledRunCallback,
        _readActiveCampusSlot = readActiveCampusSlot,
        _readShopDispatch = readShopDispatch,
        _readRenameDispatch = readRenameDispatch,
        _readCustomizeDispatch = readCustomizeDispatch,
        _readDiscoverDispatch = readDiscoverDispatch,
        _readWeekendAcknowledge = readWeekendAcknowledge,
        _commitActionDraft = commitActionDraft,
        _settledAchievementUnlocks = settledAchievementUnlocks,
        _takeJustMet = takeJustMet,
        _setJustMet = setJustMet,
        _updateDashboard = updateDashboard,
        _selectTab = selectTab,
        _selectActivityArea = selectActivityArea,
        _advanceAmbientCue = advanceAmbientCue,
        _disarmOnScroll = disarmOnScroll,
        _isArmed = isArmed,
        _armOrEnter = armOrEnter,
        _startCourseEditor = startCourseEditor,
        _mealPrice = mealPrice,
        _mealRecoveryPreview = mealRecoveryPreview,
        _canAffordMealChoice = canAffordMealChoice,
        _onDismissSparkIntro = onDismissSparkIntro;

  final BuildContext _context;
  final CampusDashboardSceneSession _sceneSession;
  final CampusDashboardChromeSession _chromeSession;
  final CampusDashboardWeekSession _weekSession;
  final CampusWeekNotices _weekNotices;
  final ValueGetter<CampusRun> _readRun;
  final ValueGetter<CampusAppearance> _readAppearance;
  final ValueGetter<GameCatalog?> _readCatalog;
  final ValueGetter<VoidCallback?> _readEditProfile;
  final ValueGetter<bool> _readBusy;
  final ValueChanged<bool> _setBusy;
  final ValueGetter<AchievementState> _readAchievementState;
  final ValueGetter<CampusRun? Function()?> _readSettledRunCallback;
  final ValueGetter<String?> _readActiveCampusSlot;
  final ValueGetter<Future<bool> Function(String action, String itemId)?>
      _readShopDispatch;
  final ValueGetter<Future<bool> Function(String id, String name)?>
      _readRenameDispatch;
  final ValueGetter<CampusContactCustomizeCallback?> _readCustomizeDispatch;
  final ValueGetter<
      Future<bool> Function(
        String actionId,
        String source,
        String eventId,
        String sceneKey,
        int week,
      )?> _readDiscoverDispatch;
  final ValueGetter<Future<bool> Function(CampusWeekRecapIdentity)?>
      _readWeekendAcknowledge;
  final Future<CampusActionMetrics?> Function(String, CampusRun, CampusRun,
      [CampusActionSettlement?]) _commitActionDraft;
  final List<AchievementUnlockToast> Function(AchievementState, CampusRun)
      _settledAchievementUnlocks;
  final String? Function() _takeJustMet;
  final ValueChanged<String?> _setJustMet;
  final void Function(VoidCallback) _updateDashboard;
  final ValueChanged<int> _selectTab;
  final ValueChanged<String> _selectActivityArea;
  final VoidCallback _advanceAmbientCue;
  final VoidCallback _disarmOnScroll;
  final bool Function(CampusDashboardActionOption) _isArmed;
  final void Function(CampusDashboardActionOption, VoidCallback) _armOrEnter;
  final VoidCallback _startCourseEditor;
  final int Function(String, String?) _mealPrice;
  final ValueGetter<int> _mealRecoveryPreview;
  final bool Function(DialogueChoice) _canAffordMealChoice;
  final VoidCallback? _onDismissSparkIntro;

  late final CampusDashboardShopActions _shopActions =
      CampusDashboardShopActions(
    achievementState: _readAchievementState,
    context: _context,
    readSettledRun: _readSettledRunCallback,
    run: _readRun,
    settledAchievementUnlocks: _settledAchievementUnlocks,
    shopDispatch: _readShopDispatch,
    updateDashboard: _updateDashboard,
    weekNotices: _weekNotices,
  );

  void openRoommatePicker(
    Set<String> eligibleIds,
    ValueChanged<String> onSelected,
  ) =>
      _people.openRoommatePicker(eligibleIds, onSelected);

  late final CampusDashboardPeople _people = CampusDashboardPeople(
    busy: _readBusy,
    context: _context,
    customizeDispatch: _readCustomizeDispatch,
    chromeSession: _chromeSession,
    selectTab: _selectTab,
    run: _readRun,
    startAction: _entry.startAction,
    updateDashboard: _updateDashboard,
    weekSession: _weekSession,
  );

  late final CampusDashboardBackpack backpack = CampusDashboardBackpack(
    appearance: _readAppearance,
    busy: _readBusy,
    chromeSession: _chromeSession,
    context: _context,
    run: _readRun,
    sceneSession: _sceneSession,
    shopAction: _shopActions.shopAction,
    updateDashboard: _updateDashboard,
  );

  late final CampusDashboardTabs tabs = CampusDashboardTabs(
    catalog: _readCatalog,
    achievementState: _readAchievementState,
    appearance: _readAppearance,
    busy: _readBusy,
    chromeSession: _chromeSession,
    context: _context,
    courseSelectionRequired: () => _readRun().courseSelectionOpen,
    customizeContact: _people.customizeContact,
    invitePersonDirectly: _people.invitePersonDirectly,
    friendMealContacts: _people.friendMealContacts,
    selectFriendForMeal: _people.selectFriendForMeal,
    roommatePickContacts: _people.roommatePickContacts,
    selectRoommateFromCollection: _people.selectRoommateFromCollection,
    renameDispatch: _readRenameDispatch,
    run: _readRun,
    selectTab: _selectTab,
    shopAction: _shopActions.shopAction,
    shopDispatch: _readShopDispatch,
    updateDashboard: _updateDashboard,
    weekSession: _weekSession,
  );

  late final CampusDashboardOptions _options = CampusDashboardOptions(
    context: _context,
    mealPrice: _mealPrice,
    mealRecoveryPreview: _mealRecoveryPreview,
    run: _readRun,
  );

  late final CampusDashboardOptionCard _card = CampusDashboardOptionCard(
    actionCardSummary: _options.actionCardSummary,
    activityTagForOption: _options.activityTagForOption,
    armOrEnter: _armOrEnter,
    busy: _readBusy,
    isArmed: _isArmed,
    context: _context,
    mealPrice: _mealPrice,
    invitePersonDirectly: _people.invitePersonDirectly,
    pickCrushInviteTarget: _people.pickCrushInviteTarget,
    pickFriendForActivity: _people.pickFriendForActivity,
    pickProfessorForResearch: _people.pickProfessorForResearch,
    hasUnlockedClassmates: () => _people.hasUnlockedClassmates,
    resolveOptionScene: _options.resolveOptionScene,
    run: _readRun,
    startAction: _entry.startAction,
    weekSession: _weekSession,
  );

  late final CampusDashboardActivityAreas _areas = CampusDashboardActivityAreas(
    actionCard: _card.actionCard,
    areaHasUsefulBackpackItem: backpack.areaHasUsefulBackpackItem,
    campusPeopleInvitePanel: _people.campusPeopleInvitePanel,
    context: _context,
    recoveryPanel: recovery.recoveryPanel,
    run: _readRun,
    selectActivityArea: _selectActivityArea,
    selectedActivityArea: () => _chromeSession.selectedActivityArea,
  );

  late final CampusDashboardActionsTab actionsTab = CampusDashboardActionsTab(
    actionCard: _card.actionCard,
    buildAreas: _areas.buildAreas,
    recoveryShortcut: _areas.recoveryShortcut,
    socialActions: _options.socialActions,
    activityAmbientCue: () => _sceneSession.activityAmbientCue,
    advanceAmbientCue: _advanceAmbientCue,
    appearance: _readAppearance,
    baseActions: _options.baseActions,
    busy: _readBusy,
    campusTabActive: () => _chromeSession.selectedTab == CampusTab.campus,
    catalog: _readCatalog,
    context: _context,
    disarmOnScroll: _disarmOnScroll,
    editProfile: _readEditProfile,
    eventOption: _options.eventOption,
    listEnergyLabel: _options.listEnergyLabel,
    readyStoryActions: _options.readyStoryActions,
    routeLabel: tabs.routeLabel,
    run: _readRun,
    scrollDisarmToken: () => _chromeSession.scrollDisarmToken,
    shopAction: _shopActions.shopAction,
    startCourseEditor: _startCourseEditor,
    startTaskCard: _entry.startTaskCard,
    onDismissSparkIntro: _onDismissSparkIntro,
    onPickProfessorForResearch: _people.pickProfessorForResearch,
  );

  late final CampusDashboardRecoveryPanel recovery =
      CampusDashboardRecoveryPanel(
    actionSlot: () => _readRun().counters.actionSlot,
    armOrEnter: _armOrEnter,
    busy: _readBusy,
    context: _context,
    isArmed: _isArmed,
    options: _options,
    run: _readRun,
    startAction: _entry.startAction,
    weekSession: _weekSession,
  );

  late final CampusDashboardNotices notices = CampusDashboardNotices(
    actionSlot: () => _readRun().counters.actionSlot,
    activeCampusSlot: _readActiveCampusSlot,
    busy: _readBusy,
    chromeSession: _chromeSession,
    context: _context,
    courseSelectionRequired: () => _readRun().courseSelectionOpen,
    run: _readRun,
    readSettledRun: _readSettledRunCallback,
    scheduleWeeklyOpening: () => weekly.scheduleWeeklyOpening(),
    selectActivityArea: _selectActivityArea,
    takeJustMet: _takeJustMet,
    updateDashboard: _updateDashboard,
    weekNotices: _weekNotices,
    weekSession: _weekSession,
    acknowledgeRecap: _readWeekendAcknowledge,
  );

  late final CampusDashboardWeeklyRoutine weekly = CampusDashboardWeeklyRoutine(
    busy: _readBusy,
    chromeSession: _chromeSession,
    commitActionDraft: _commitActionDraft,
    context: _context,
    courseSelectionRequired: () => _readRun().courseSelectionOpen,
    maybeShowFriendExtraEvents: notices.maybeShowFriendExtraEventsPopup,
    readActiveCampusSlot: _readActiveCampusSlot,
    readSettledRun: _readSettledRunCallback,
    run: _readRun,
    sceneSession: _sceneSession,
    updateDashboard: _updateDashboard,
    weekSession: _weekSession,
  );

  late final CampusDashboardSceneEntry _entry = CampusDashboardSceneEntry(
    busy: _readBusy,
    chromeSession: _chromeSession,
    context: _context,
    discoverDispatch: _readDiscoverDispatch,
    options: _options,
    openFriendMeal: (option, {taskCardId}) =>
        _people.openFriendMeal(option, taskCardId: taskCardId),
    readActiveCampusSlot: _readActiveCampusSlot,
    readSettledRun: _readSettledRunCallback,
    run: _readRun,
    sceneSession: _sceneSession,
    setBusy: _setBusy,
    updateDashboard: _updateDashboard,
    weekSession: _weekSession,
  );

  late final CampusDashboardSceneSettlement _settlement =
      CampusDashboardSceneSettlement(
    achievementState: _readAchievementState,
    canAffordMealChoice: _canAffordMealChoice,
    chainNextWeeklyRoutine: weekly.openNextWeeklyScene,
    chromeSession: _chromeSession,
    commitActionDraft: _commitActionDraft,
    context: _context,
    courseSelectionRequired: () => _readRun().courseSelectionOpen,
    eventPresentation: presentation.eventPresentation,
    maybeShowFriendExtraEvents: notices.maybeShowFriendExtraEventsPopup,
    maybeShowLowEnergyNotice: notices.maybeShowLowEnergyNotice,
    readActiveCampusSlot: _readActiveCampusSlot,
    readSettledRun: _readSettledRunCallback,
    run: _readRun,
    sceneSession: _sceneSession,
    scheduleWeekendShopPrompt: notices.scheduleWeekendShopPrompt,
    setJustMet: _setJustMet,
    settledAchievementUnlocks: _settledAchievementUnlocks,
    updateDashboard: _updateDashboard,
    weekNotices: _weekNotices,
  );

  late final CampusDashboardScenePresentation presentation =
      CampusDashboardScenePresentation(
    run: _readRun,
    sceneSession: _sceneSession,
    weekSession: _weekSession,
  );

  late final CampusDashboardSceneStage sceneStage = CampusDashboardSceneStage(
    appearance: _readAppearance,
    applyChoice: _settlement.applyChoice,
    campusTabActive: () => _chromeSession.selectedTab == CampusTab.campus,
    canAffordMealChoice: _canAffordMealChoice,
    choicePreview: _settlement.choicePreview,
    closeEvent: _settlement.closeEvent,
    context: _context,
    eventPresentation: presentation.eventPresentation,
    quickSkipWeeklyClasses: weekly.quickSkipWeeklyClasses,
    rewindExitEvent: _settlement.rewindExitEvent,
    run: _readRun,
    updateDashboard: _updateDashboard,
    shopAction: _shopActions.shopAction,
  );

  void dispose() {
    _areas.dispose();
  }
}
