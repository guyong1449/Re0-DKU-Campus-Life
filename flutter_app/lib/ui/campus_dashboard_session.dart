import 'package:flutter/material.dart'
    show
        BuildContext,
        ScaffoldMessenger,
        SnackBar,
        Text,
        ValueChanged,
        ValueKey,
        VoidCallback;

import '../domain/engine/campus_catalog_content.dart' show CampusTask;
import '../domain/engine/campus_dialogue_engine.dart'
    show CampusStoryEffect, campusChoiceUsesChoiceOnlyRewards;
import '../domain/engine/campus_weekly_class.dart'
    show CampusWeeklyClassSession;
import '../domain/models/campus_dialogue.dart' show DialogueScene;
import '../domain/models/campus_run.dart' show CampusPhase, CampusRun;
import 'campus_dashboard_action_option.dart'
    show CampusDashboardActionKey, CampusDashboardActionOption;
import 'campus_dashboard_nav_fx.dart' show CampusTab;
import 'language.dart';
import 'widgets/campus_dialogue_settlement_view_data.dart'
    show CampusDialogueSettlement;

typedef CampusDashboardSceneScope = ({
  Object runId,
  String? slotId,
  int week,
  CampusPhase phase,
});

CampusDashboardSceneScope campusDashboardSceneScope(
  CampusRun run, {
  String? slotId,
}) =>
    (
      runId: run.achievementRunId ?? (run.seed, run.demo),
      slotId: run.demo ? null : slotId,
      week: run.totalWeekPlayed,
      phase: run.phase,
    );

final class CampusDashboardActiveScene {
  CampusDashboardActiveScene.action({
    required this.task,
    required this.dialogue,
    required String this.actionId,
    required this.occurrence,
    this.scope,
    this.eventId,
    this.targetContactId,
    this.taskCardId,
    this.storyEffect,
  })  : weeklyClass = null,
        isWeeklyFestival = false;

  CampusDashboardActiveScene.weeklyFestival({
    required this.task,
    required this.dialogue,
    required this.occurrence,
    required this.scope,
    required CampusStoryEffect this.storyEffect,
  })  : actionId = 'life',
        eventId = null,
        targetContactId = null,
        taskCardId = null,
        weeklyClass = null,
        isWeeklyFestival = true;

  CampusDashboardActiveScene.weeklyClass({
    required this.task,
    required CampusWeeklyClassSession session,
    required this.occurrence,
    this.scope,
  })  : dialogue = session.dialogue,
        actionId = null,
        eventId = null,
        targetContactId = null,
        taskCardId = null,
        storyEffect = null,
        weeklyClass = session,
        isWeeklyFestival = false;

  final CampusTask task;
  final DialogueScene dialogue;
  final String? actionId;
  final String? eventId;
  final String? targetContactId;
  final int? taskCardId;
  final CampusStoryEffect? storyEffect;
  final CampusWeeklyClassSession? weeklyClass;
  final bool isWeeklyFestival;
  bool get isWeeklyOpeningScene => weeklyClass != null || isWeeklyFestival;
  final int occurrence;
  // Display-only scenes can omit the scope and cannot submit a choice.
  final CampusDashboardSceneScope? scope;

  bool _settling = false;
  bool _continuing = false;
  CampusDialogueSettlement? _settlement;
  CampusRun? _displayRun;
  Future<void> Function()? _afterEvent;

  bool get isSettled => _settlement != null;
  bool get canSettle => !_settling && !isSettled;
  bool get canLeavePurchase =>
      canSettle &&
      !isWeeklyOpeningScene &&
      dialogue.choices.isNotEmpty &&
      dialogue.choices.every((choice) =>
          choice.moneyDelta < 0 &&
          campusChoiceUsesChoiceOnlyRewards(
            actionId: actionId,
            scene: dialogue,
            choice: choice,
          ));
  bool get canClose => !_settling && !_continuing && isSettled;
  bool get isSettling => _settling;
  CampusDialogueSettlement? get settlement => _settlement;
  CampusRun? get displayRun => _displayRun;
  Future<void> Function()? get afterEvent => _afterEvent;

  void beginContinuation() => _continuing = true;

  void beginSettlement({CampusRun? displayRun}) {
    _settling = true;
    _displayRun = displayRun;
  }

  void cancelSettlement() {
    _settling = false;
    _displayRun = null;
  }

  void finishSettlement(
    CampusDialogueSettlement settlement,
    CampusRun settledRun, {
    required Future<void> Function() afterEvent,
  }) {
    _settling = false;
    _settlement = settlement;
    _displayRun = settledRun;
    _afterEvent = afterEvent;
  }
}

final class CampusDashboardSceneSession {
  CampusDashboardSceneSession(this._setBusy);

  final ValueChanged<bool> _setBusy;
  CampusDashboardActiveScene? _active;
  bool showingRoutineIntro = false;
  int? routineIntroShownWeek;
  int activityAmbientCue = 0;

  CampusDashboardActiveScene? get active => _active;

  void open(CampusDashboardActiveScene scene) {
    _active = scene;
    showingRoutineIntro = false;
    _setBusy(true);
  }

  void close() {
    _active = null;
    showingRoutineIntro = false;
    _setBusy(false);
  }

  bool closeIfStale(
    CampusDashboardActiveScene scene,
    CampusDashboardSceneScope currentScope,
    BuildContext context,
    void Function(VoidCallback) updateDashboard,
  ) {
    if (scene.scope == currentScope) return false;
    updateDashboard(close);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      content: Text(
        context.choose('This scene has expired. Choose an activity again.',
            '这个场景已过期。请重新选择活动。'),
        key: const ValueKey('campus-stale-scene-notice'),
      ),
    ));
    return true;
  }
}

final class CampusDashboardChromeSession {
  (int, CampusDashboardActionKey)? armedOptionKey;
  String selectedActivityArea = 'food';
  bool backpackOpen = false;
  double? backpackHandleTop;
  String? armedBackpackItemId;
  DateTime? armedAt;
  int scrollDisarmToken = 0;
  late CampusTab selectedTab;
  int peopleOpenRequest = 0;
  ({
    CampusDashboardActionOption option,
    int? taskCardId,
    int week,
  })? friendMeal;
  ({Set<String> eligibleIds, ValueChanged<String> onSelected})? roommatePick;
  final Map<CampusTab, bool> hudStatsExpanded = {
    for (final tab in CampusTab.values) tab: tab == CampusTab.campus,
  };
  int previousTabIndex = 0;
  bool showNextWeekInShop = false;
  bool editingCourses = false;
  bool prereqTreeOpened = false;
}

final class CampusDashboardWeekSession {
  bool weeklyOpeningScheduled = false;

  bool weekendPromptScheduled = false;
  bool showingWeekRecap = false;
  int? lastLowEnergyNoticeWeek;
  int? weekToWelcome;
  final Set<String> shownFriendEventIds = {};
}
