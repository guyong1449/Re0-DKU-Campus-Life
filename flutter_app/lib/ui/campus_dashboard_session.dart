import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;
import '../domain/engine/campus_catalog.dart' show CampusTask;
import '../domain/engine/campus_dialogue_engine.dart' show CampusStoryEffect;
import '../domain/engine/campus_weekly_class.dart' show CampusWeeklyClassSession;
import '../domain/models/campus_dialogue.dart' show DialogueScene;
import '../domain/models/campus_run.dart' show CampusRun, CampusPhase;
import 'campus_dashboard_nav_fx.dart' show CampusTab;
import 'widgets/campus_dialogue_overlay.dart' show CampusDialogueSettlement;

final class CampusDashboardSceneSession {
  CampusTask? activeTask;
  CampusWeeklyClassSession? activeWeeklyClass;
  bool showingRoutineIntro = false;
  bool inWeeklyPreEvent = false;
  int? routineIntroShownWeek;
  Timer? routineIntroTimer;
  DialogueScene? dialogue;
  int activityAmbientCue = 0;
  bool settlingChoice = false;
  CampusDialogueSettlement? eventSettlement;
  CampusRun? settledEventRun;
  VoidCallback? afterEvent;
  String? pendingActionId;
  String? pendingEventId;
  String? pendingTargetContactId;
  int? pendingTaskCardId;
  int? choosingMealForTask;
  CampusStoryEffect? pendingStoryEffect;
  int activeSceneOccurrence = 1;

  bool get isSettled => eventSettlement != null;

  void clearSettlement() {
    eventSettlement = null;
    settledEventRun = null;
  }

  void cancelRoutineIntro() {
    routineIntroTimer?.cancel();
    routineIntroTimer = null;
  }

  void clearAction() {
    cancelRoutineIntro();
    showingRoutineIntro = false;
    settlingChoice = false;
    activeTask = null;
    activeWeeklyClass = null;
    dialogue = null;
    inWeeklyPreEvent = false;
    pendingActionId = null;
    pendingEventId = null;
    pendingTargetContactId = null;
    pendingTaskCardId = null;
    pendingStoryEffect = null;
    afterEvent = null;
    clearSettlement();
  }
}

final class CampusDashboardChromeSession {
  String? armedOptionKey;
  String selectedActivityArea = 'meal';
  bool backpackOpen = false;
  double? backpackHandleTop;
  String? armedBackpackItemId;
  DateTime? armedAt;
  int scrollDisarmToken = 0;
  late CampusTab selectedTab;
  final Map<CampusTab, bool> hudStatsExpanded = {
    for (final tab in CampusTab.values) tab: tab == CampusTab.campus,
  };
  int previousTabIndex = 0;
  bool showNextWeekInShop = false;
  bool editingCourses = false;
}

final class CampusDashboardWeekSession {
  bool weeklyClassScheduled = false;
  bool weeklyFestivalScheduled = false;
  bool weekendPromptScheduled = false;
  bool showingWeekRecap = false;
  int? lastLowEnergyNoticeWeek;
  int? weekToWelcome;
  (int, CampusPhase)? failedWeekend;
}
