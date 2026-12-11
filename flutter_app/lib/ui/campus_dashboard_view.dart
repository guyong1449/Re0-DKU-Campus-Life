import 'package:flutter/material.dart';

import '../domain/engine/campus_weekly_rewards.dart'
    show unreadCampusAchievementCount;
import '../domain/models/campus_appearance.dart' show CampusCustomPortrait;
import '../domain/models/campus_run.dart' show CampusRun;


import 'campus_dashboard_hud.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_session.dart';
import 'theme.dart';
import 'widgets/campus_dashboard_courses_tab.dart';
import 'widgets/campus_dashboard_notices.dart'
    show CampusDashboardWeekNoticeSlot;
import 'widgets/campus_task_board.dart' show showCampusSparkHelp;
import 'widgets/campus_weekly_rewards_toast.dart' show CampusWeekNotices;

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

Widget buildCampusDashboardView(
  BuildContext context, {
  required ValueGetter<CampusRun> readRun,
  required CampusDashboardChromeSession chromeSession,
  required CampusDashboardSceneSession sceneSession,
  required CampusWeekNotices weekNotices,
  required ValueGetter<bool> busy,
  required ValueGetter<bool> courseSelectionRequired,
  required VoidCallback onHome,
  required String Function() timeLabel,
  required VoidCallback onToggleStats,
  required VoidCallback onEnergyGuide,
  required VoidCallback onToggleCourseEdit,
  required Future<void> Function(
    List<String> courseIds, {
    String? roommateId,
    bool randomNewRoommate,
  }) onSaveCourses,
  void Function(Set<String> eligibleIds, ValueChanged<String> onSelected)? onPickRoommateInCollection,
  Future<bool> Function(
    String courseId,
    String? professorName, {
    CampusCustomPortrait? packPortrait,
  })? onAssignCourseInstructor,
  required Widget Function() buildCampusPage,
  required Widget Function() buildShopPage,
  required Widget Function() buildCollectionPage,
  required Widget Function(BuildContext) buildBackpackRail,
  required Widget Function(BuildContext) buildBackpackHandle,
  required VoidCallback onCloseBackpack,
  required ValueChanged<int> onSelectTab,
}) {
  final backpackOpen = chromeSession.backpackOpen &&
      chromeSession.selectedTab == CampusTab.campus;
  final statsExpanded =
      chromeSession.hudStatsExpanded[chromeSession.selectedTab] ?? true;
  final railTop = ((chromeSession.backpackHandleTop ?? 86.0) +
          (statsExpanded ? 96.0 : 48.0))
      .clamp(
    64.0,
    (MediaQuery.sizeOf(context).height * 0.42).clamp(120.0, 280.0),
  );
  return Scaffold(
    backgroundColor: sceneSession.active == null ? pageInk : eventPaper,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                CampusDashboardHud(
                  run: sceneSession.active?.displayRun ?? readRun(),
                  timeLabel: timeLabel(),
                  onHome: onHome,
                  showWeekDetails:
                      chromeSession.selectedTab == CampusTab.campus,
                  statsExpanded: statsExpanded,
                  onToggleStats: onToggleStats,
                  onSparkTap: () => showCampusSparkHelp(
                      context, sceneSession.active?.displayRun ?? readRun()),
                  onEnergyGuide: onEnergyGuide,
                ),
                Expanded(
                  child: Stack(
                    children: [
                      _CampusTabTransition(
                        selectedTab: chromeSession.selectedTab,
                        child: IndexedStack(
                          index: chromeSession.selectedTab.index,
                          children: [
                            TickerMode(
                              enabled:
                                  chromeSession.selectedTab == CampusTab.campus,
                              child: buildCampusPage(),
                            ),
                            TickerMode(
                              enabled: chromeSession.selectedTab ==
                                  CampusTab.courses,
                              child: CampusDashboardCoursesTab(
                              run: readRun(),
                              canClose: !courseSelectionRequired(),
                              busy: busy(),
                              editing: chromeSession.editingCourses,
                              selectionRequired: courseSelectionRequired(),
                              onToggleEdit: onToggleCourseEdit,
                              onSave: (ids) => onSaveCourses(ids),
                              onSaveWithRoommate: onSaveCourses,
                              onPickRoommateInCollection: onPickRoommateInCollection,
                              onAssignInstructor: onAssignCourseInstructor,
                              prereqTreeOpened: chromeSession.prereqTreeOpened,
                              onPrereqTreeOpened: () =>
                                  chromeSession.prereqTreeOpened = true,
                            ),
                            ),
                            buildShopPage(),
                            buildCollectionPage(),
                          ],
                        ),
                      ),
                      buildBackpackHandle(context),
                      Positioned(
                        top: 12,
                        left: 14,
                        right: 14,
                        child:
                            CampusDashboardWeekNoticeSlot(notices: weekNotices),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (backpackOpen) ...[
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey('campus-backpack-outside-scrim'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onCloseBackpack,
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: railTop,
                child: buildBackpackRail(context),
              ),
            ],
          ],
        ),
      ),
    bottomNavigationBar: CampusBottomNavigation(
      current: chromeSession.selectedTab,
      unreadAchievements: unreadCampusAchievementCount(readRun()),
      onSelect: busy() ? null : (tab) => onSelectTab(tab.index),
    ),
  );
}

Widget buildCampusDashboardCampusPage(
  BuildContext context, {
  required CampusDashboardActiveScene? activeScene,
  required Widget Function(CampusDashboardActiveScene) buildActiveEvent,
  required bool Function() showWeeklyRoutine,
  required Widget Function() buildWeeklyRoutine,
  required bool Function() courseSelectionRequired,
  required Widget Function() buildActivities,
}) {
  final Widget? foreground;
  if (activeScene case final scene?) {
    foreground = buildActiveEvent(scene);
  } else if (showWeeklyRoutine()) {
    foreground = buildWeeklyRoutine();
  } else if (courseSelectionRequired()) {
    foreground = const SizedBox.shrink();
  } else {
    foreground = null;
  }
  return _CampusPageStage(foreground: foreground, buildActivities: buildActivities);
}

/// The activity page owns its scroll and character clocks. Hide it during
/// dialogue instead of disposing it; the next scene still mounts separately.
class _CampusPageStage extends StatefulWidget {
  const _CampusPageStage({required this.foreground, required this.buildActivities});

  final Widget? foreground;
  final Widget Function() buildActivities;

  @override
  State<_CampusPageStage> createState() => _CampusPageStageState();
}

class _CampusPageStageState extends State<_CampusPageStage> {
  Widget? _activities;

  @override
  Widget build(BuildContext context) {
    final foreground = widget.foreground;
    if (foreground == null) _activities = widget.buildActivities();

    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: foreground != null,
          child: TickerMode(
            enabled: foreground == null,
            child: ExcludeFocus(
              excluding: foreground != null,
              child: _activities ?? const SizedBox.shrink(),
            ),
          ),
        ),
        if (foreground != null) foreground,
      ],
    );
  }
}

/// Animates tab transitions without recreating [IndexedStack] or its children.
class _CampusTabTransition extends StatefulWidget {
  const _CampusTabTransition({
    required this.selectedTab,
    required this.child,
  });

  final CampusTab selectedTab;
  final Widget child;

  @override
  State<_CampusTabTransition> createState() => _CampusTabTransitionState();
}

class _CampusTabTransitionState extends State<_CampusTabTransition>
    with SingleTickerProviderStateMixin {
  late int _previousTabIndex;
  late final AnimationController _controller;
  late final CurvedAnimation _curved;

  @override
  void initState() {
    super.initState();
    _previousTabIndex = widget.selectedTab.index;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      value: 1.0,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant _CampusTabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTab != widget.selectedTab) {
      _previousTabIndex = oldWidget.selectedTab.index;
      final fromShopToCampus = _previousTabIndex == CampusTab.shop.index &&
          widget.selectedTab == CampusTab.campus;
      _controller.duration = fromShopToCampus
          ? const Duration(milliseconds: 620)
          : const Duration(milliseconds: 340);
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curved,
      child: widget.child,
      builder: (context, child) {
        final t = _curved.value;
        final sameTab = widget.selectedTab.index == _previousTabIndex;
        final fromShopToCampus = _previousTabIndex == CampusTab.shop.index &&
            widget.selectedTab == CampusTab.campus;
        final dx = fromShopToCampus
            ? -0.36 * (1 - t)
            : sameTab
                ? 0.0
                : (widget.selectedTab.index > _previousTabIndex ? 0.16 : -0.16) *
                    (1 - t);
        return FractionalTranslation(
          translation: Offset(dx, 0),
          child: Opacity(
            opacity: sameTab ? 1.0 : (0.45 + 0.55 * t).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
    );
  }
}
