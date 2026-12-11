import 'package:flutter/foundation.dart' show ValueChanged, VoidCallback;

import '../domain/engine/campus_catalog_content.dart' show CampusTask;
import '../domain/engine/campus_dialogue_engine.dart' show CampusStoryEffect;
import '../domain/engine/campus_weekly_class.dart'
    show CampusWeeklyClassSession;
import '../domain/models/campus_dialogue.dart' show DialogueScene;
import '../domain/models/campus_run.dart' show CampusRun;
import 'campus_dashboard_action_option.dart'
    show CampusDashboardActionKey, CampusDashboardActionOption;
import 'campus_dashboard_nav_fx.dart' show CampusTab;
import 'widgets/campus_dialogue_settlement_view_data.dart'
    show CampusDialogueSettlement;

final class CampusDashboardActiveScene {
  CampusDashboardActiveScene.action({
    required this.task,
    required this.dialogue,
    required String this.actionId,
    required this.occurrence,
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
  final int occurrence;

  bool _settling = false;
  bool resultMotionFinished = false;
  CampusDialogueSettlement? _settlement;
  CampusRun? _displayRun;
  VoidCallback? _afterEvent;

  bool get isSettled => _settlement != null;
  bool get canSettle => !_settling && !isSettled;
  bool get canClose => !_settling && isSettled;
  bool get isSettling => _settling;
  CampusDialogueSettlement? get settlement => _settlement;
  CampusRun? get displayRun => _displayRun;
  VoidCallback? get afterEvent => _afterEvent;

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
    required VoidCallback afterEvent,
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
    String? contactId,
  })? friendMeal;
  final Map<CampusTab, bool> hudStatsExpanded = {
    for (final tab in CampusTab.values) tab: tab == CampusTab.campus,
  };
  int previousTabIndex = 0;
  bool showNextWeekInShop = false;
  bool editingCourses = false;
  bool prereqTreeOpened = false;
}

final class CampusDashboardWeekSession {
  bool weeklyClassScheduled = false;
  bool weeklyFestivalScheduled = false;
  bool weekendPromptScheduled = false;
  bool showingWeekRecap = false;
  int? lastLowEnergyNoticeWeek;
  int? weekToWelcome;
  final Set<String> shownFriendEventIds = {};
}
