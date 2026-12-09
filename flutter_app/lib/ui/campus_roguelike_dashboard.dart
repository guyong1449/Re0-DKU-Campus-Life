import '../domain/engine/campus_action_coordinator.dart';
import '../domain/events/event_registry.dart';
import '../domain/engine/campus_balance_config.dart';
import '../domain/engine/campus_copy_config.dart'
    show CampusClassmateRoster, CampusTerms;
import '../domain/engine/campus_stat_preview.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_engine.dart';
import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_portrait_reactions.dart';
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/engine/campus_dialogue_engine.dart';
import '../domain/engine/campus_shop_engine.dart';
import '../domain/engine/campus_weekly_class.dart';
import '../domain/engine/campus_task_board.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_activity.dart';
import '../domain/models/campus_dialogue.dart';

import '../domain/models/campus_relationship.dart';
import '../domain/models/campus_item.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/campus_task_card.dart';
import '../domain/models/game.dart';
import 'campus_achievement_items_page.dart';
import 'campus_onboarding_flow.dart';
import 'campus_audio.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_item_bonuses.dart';
import 'widgets/campus_stat_value.dart';
import 'widgets/campus_home_profile.dart';
import 'widgets/campus_event_scene.dart';
import '../domain/engine/campus_item_catalog.dart';
import 'widgets/campus_dialogue_overlay.dart';
import 'widgets/campus_character_fx_palette.dart'
    show campusCharacterFxTriad;
import 'widgets/campus_event_contact.dart';
import 'widgets/campus_item_icon.dart';
import 'widgets/campus_inventory_sheet.dart';
import 'widgets/campus_mini_shop_sheet.dart';
import 'widgets/campus_task_board.dart';
import 'widgets/campus_weekly_rewards_toast.dart';
import 'widgets/campus_weekly_routine_intro.dart';
import 'widgets/campus_network_sheet.dart' show showCampusContactEditor;

import 'campus_dashboard_nav_fx.dart';

import 'campus_ending_page.dart';

import 'campus_dashboard_session.dart';
import 'campus_dashboard_hud.dart';
import 'campus_dashboard_action_card.dart';

part 'campus_dashboard_shop_actions.dart';
part 'campus_dashboard_people.dart';
part 'campus_dashboard_backpack.dart';
part 'campus_dashboard_tabs.dart';
part 'widgets/campus_dashboard_actions_tab.dart';
part 'widgets/campus_dashboard_courses_tab.dart';
part 'widgets/campus_dashboard_notices.dart';
part 'widgets/campus_dashboard_scene_stage.dart';



String _say(BuildContext context, CampusCopy copy) =>
    context.choose(copy.$1, copy.$2);

const _paperLine = Color(0xffc7caba);

class ChipSticker extends StatelessWidget {
  const ChipSticker(
      {super.key, required this.icon, required this.color, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * .29),
            border: Border.all(color: _paperLine)),
        child: Icon(icon, size: size * .59, color: gameInk),
      );
}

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

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  void _updateDashboard(VoidCallback update) => setState(update);

  late AchievementState _achievementState;
  final _sceneSession = CampusDashboardSceneSession();
  final _chromeSession = CampusDashboardChromeSession();
  final _weekSession = CampusDashboardWeekSession();

  bool get _eventSettled => _sceneSession.isSettled;

  bool _busy = false;

  final _weekNotices = CampusWeekNotices();
  String? _justMet;

  @override
  void dispose() {
    _sceneSession.routineIntroTimer?.cancel();
    CampusAudio.setScene(CampusBgmScene.daily);

    _weekNotices.dispose();
    super.dispose();
  }

  final int _peopleOpenRequest = 0;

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
    _chromeSession.selectedTab = widget.initialTab ??
        (_courseSelectionRequired ? CampusTab.courses : CampusTab.campus);
    _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
    _chromeSession.editingCourses = widget.editCoursesOnOpen && run.canEditCurrentCourses;
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      if (_sceneSession.routineIntroShownWeek != run.totalWeekPlayed) {
        _sceneSession.routineIntroShownWeek = run.totalWeekPlayed;
        _sceneSession.showingRoutineIntro = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_sceneSession.showingRoutineIntro) return;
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
      if (_sceneSession.routineIntroShownWeek != run.totalWeekPlayed) {
        _sceneSession.routineIntroShownWeek = run.totalWeekPlayed;
        _sceneSession.showingRoutineIntro = true;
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
      _mealPrice(_sceneSession.pendingActionId ?? '', _sceneSession.activeTask?.sceneSource);

  bool _canAffordMealChoice(DialogueChoice choice) {
    final price = _activeMealPrice();
    return run.money >= price + dialogueChoiceMoneyCost(run, choice);
  }

  void _selectTab(int index) {
    final tab = CampusTab.values[index];
    if (tab == _chromeSession.selectedTab) return;
    final welcome = tab == CampusTab.campus ? _weekSession.weekToWelcome : null;
    setState(() {
      _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
      _chromeSession.selectedTab = tab;
      _chromeSession.armedOptionKey = null;
      if (tab == CampusTab.campus) _chromeSession.showNextWeekInShop = false;
      if (tab != CampusTab.campus) _chromeSession.backpackOpen = false;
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
    final showingFinale = _sceneSession.activeTask == null &&
        run.phase == CampusPhase.finale &&
        widget.catalog != null;
    CampusAudio.setScene(_musicForPage(showingFinale));
    _scheduleWeeklyClass();
    _scheduleWeeklyFestival();
    if (showingFinale) {
      return CampusEndingPage(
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
                  _chromeSession.selectedTab = CampusTab.campus;
                  _weekSession.weekToWelcome = run.totalWeekPlayed;
                });
                await widget.onShopAction?.call('roguelikeExtendSprint', '');
              }
            : null,
        onSelectPrimaryEnding: (endingId) async {
          setState(() {
            run.primaryEndingOverrideId = endingId;
          });
          await widget.onShopAction
              ?.call('roguelikeSelectPrimaryEnding', endingId);
        },
      );
    }
    return PopScope(
      canPop: _sceneSession.activeTask == null,
      child: Scaffold(
        backgroundColor: _sceneSession.activeTask == null ? pageInk : eventPaper,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  CampusDashboardHud(
                    run: _sceneSession.settledEventRun ?? run,
                    timeLabel: _timeLabel(),
                    onHome: widget.onHome,
                    showWeekDetails: _chromeSession.selectedTab == CampusTab.campus,
                    statsExpanded: _chromeSession.hudStatsExpanded[_chromeSession.selectedTab] ?? true,
                    onToggleStats: () {
                      CampusAudio.playSoftTap();
                      setState(() {
                        _chromeSession.hudStatsExpanded[_chromeSession.selectedTab] =
                            !(_chromeSession.hudStatsExpanded[_chromeSession.selectedTab] ?? true);
                      });
                    },
                    onSparkTap: () =>
                        showCampusSparkHelp(context, _sceneSession.settledEventRun ?? run),
                    onEnergyGuide: _showEnergyRulesDialog,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        TweenAnimationBuilder<double>(
                          key: ValueKey('tab-slide-${_chromeSession.selectedTab.index}'),
                          duration: MediaQuery.disableAnimationsOf(context) ||
                                  _chromeSession.selectedTab.index == _chromeSession.previousTabIndex
                              ? Duration.zero
                              : (_chromeSession.previousTabIndex == CampusTab.shop.index &&
                                      _chromeSession.selectedTab == CampusTab.campus)
                                  ? const Duration(milliseconds: 620)
                                  : const Duration(milliseconds: 340),
                          curve: Curves.easeInOutCubic,
                          tween: Tween(begin: 0.0, end: 1.0),
                          builder: (context, t, child) {
                            final sameTab =
                                _chromeSession.selectedTab.index == _chromeSession.previousTabIndex;
                            final fromShopToCampus =
                                _chromeSession.previousTabIndex == CampusTab.shop.index &&
                                    _chromeSession.selectedTab == CampusTab.campus;
                            final dx = fromShopToCampus
                                ? -0.36 * (1 - t)
                                : sameTab
                                    ? 0.0
                                    : (_chromeSession.selectedTab.index > _chromeSession.previousTabIndex
                                            ? 0.16
                                            : -0.16) *
                                        (1 - t);
                            return FractionalTranslation(
                              key: ValueKey(
                                  'tab-translation-${_chromeSession.selectedTab.index}'),
                              translation: Offset(dx, 0),
                              child: Opacity(
                                key: ValueKey(
                                    'tab-opacity-${_chromeSession.selectedTab.index}'),
                                opacity: sameTab
                                    ? 1.0
                                    : (0.45 + 0.55 * t).clamp(0.0, 1.0),
                                child: child,
                              ),
                            );
                          },
                          child: IndexedStack(
                            index: _chromeSession.selectedTab.index,
                            children: [
                              TickerMode(
                                enabled: _chromeSession.selectedTab == CampusTab.campus,
                                child: _campusPage(),
                              ),
                              _DashboardCoursesTab(
                                run: run,
                                canClose: !_courseSelectionRequired,
                                busy: _busy,
                                editing: _chromeSession.editingCourses,
                                selectionRequired: _courseSelectionRequired,
                                onToggleEdit: () => setState(() => _chromeSession.editingCourses = !_chromeSession.editingCourses),
                                onSave: _saveCourses,
                              ),
                              _shopPage(),
                              _collectionPage(),
                            ],
                          ),
                        ),
                        PositionedDirectional(
                          end: 0,
                          top: (_chromeSession.backpackHandleTop ?? 86.0).clamp(16.0, 260.0),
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
          current: _chromeSession.selectedTab,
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
