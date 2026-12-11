import 'package:flutter/material.dart';

import '../../domain/engine/campus_activity_tab_map.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusTerms;
import '../../domain/engine/campus_gameplay_action_rules.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../campus_dashboard_action_option.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

String normalizeCampusActivityAreaId(String areaId) => switch (areaId) {
      'meal' => CampusActivityTab.food,
      'research-academic' => CampusActivityTab.study,
      'social-friends' || 'friends' => CampusActivityTab.social,
      'around-campus' => CampusActivityTab.outings,
      final other => other,
    };

class CampusDashboardActivityAreas {
  CampusDashboardActivityAreas({
    required Widget Function(CampusDashboardActionOption option,
            {bool flat, bool locked, String? lockedLabel})
        actionCard,
    required bool Function(String) areaHasUsefulBackpackItem,
    required Widget Function(BuildContext, {String? areaId})
        campusPeopleInvitePanel,
    required this.context,
    required Widget Function(
      CampusDashboardActionOption, {
      List<CampusDashboardActionOption> extraOptions,
      Widget Function(CampusDashboardActionOption, {bool flat})? actionCard,
      bool includeMeals,
      bool includeRest,
      String groupKey,
    }) recoveryPanel,
    required ValueGetter<CampusRun> run,
    required ValueChanged<String> selectActivityArea,
    required ValueGetter<String> selectedActivityArea,
  })  : _actionCard = actionCard,
        _campusPeopleInvitePanel = campusPeopleInvitePanel,
        _recoveryPanel = recoveryPanel,
        _getRun = run,
        _selectActivityArea = selectActivityArea,
        _getSelectedActivityArea = selectedActivityArea;

  final Widget Function(CampusDashboardActionOption option,
      {bool flat, bool locked, String? lockedLabel}) _actionCard;
  final Widget Function(BuildContext, {String? areaId})
      _campusPeopleInvitePanel;
  final BuildContext context;
  final Widget Function(
    CampusDashboardActionOption, {
    List<CampusDashboardActionOption> extraOptions,
    Widget Function(CampusDashboardActionOption, {bool flat})? actionCard,
    bool includeMeals,
    bool includeRest,
    String groupKey,
  }) _recoveryPanel;
  final ValueGetter<CampusRun> _getRun;
  final ValueChanged<String> _selectActivityArea;
  final ValueGetter<String> _getSelectedActivityArea;
  final _recoveryPanelKey = GlobalKey();
  final _recoveryShortcutDismissed = ValueNotifier<(int, int)?>(null);

  CampusRun get run => _getRun();
  String get _selectedActivityArea => _getSelectedActivityArea();

  void dispose() {
    _recoveryShortcutDismissed.dispose();
  }

  bool get _mealsExhausted =>
      CampusActionRules.recoveryMealsUsed(run) >=
      CampusActionRules.weeklyRecoveryMeals;

  Widget? recoveryShortcut() {
    if (run.energy > CampusBalanceConfig.mealRecoveryHintThreshold) {
      return null;
    }
    final mealsExhausted = _mealsExhausted;
    final turnKey = (run.totalWeekPlayed, run.counters.actionSlot);

    return ValueListenableBuilder<(int, int)?>(
      valueListenable: _recoveryShortcutDismissed,
      builder: (context, dismissedKey, _) {
        if (dismissedKey == turnKey) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Color.lerp(panelInk, recoveryOrangeAccent, .18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: recoveryOrangeAccent.withValues(alpha: .78),
                width: 1.35,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: const ValueKey('activity-low-energy-jump'),
                    onTap: _openRecoveryArea,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(36, 10, 8, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            mealsExhausted
                                ? Icons.bedtime_outlined
                                : Icons.bolt_rounded,
                            size: 16,
                            color: recoveryOrangeInk,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            mealsExhausted
                                ? context.choose('Rest & Recovery', '去睡觉休整补精力')
                                : context.choose('Food & Recovery', '去吃饭补精力'),
                            style: const TextStyle(
                              color: recoveryOrangeInk,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('activity-low-energy-dismiss'),
                  onPressed: () {
                    CampusAudio.feedbackForTabSwitch();
                    _recoveryShortcutDismissed.value = turnKey;
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: recoveryOrangeInk.withValues(alpha: .82),
                  ),
                  tooltip: context.choose('Dismiss', '关闭提示'),
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openRecoveryArea() {
    CampusAudio.feedbackForTabSwitch();
    _selectActivityArea(
      _mealsExhausted ? CampusActivityTab.rest : CampusActivityTab.food,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_recoveryPanelKey.currentContext case final panel?) {
        Scrollable.ensureVisible(
          panel,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  List<Widget> buildAreas({
    required CampusDashboardActionOption restOption,
    required Map<String, List<CampusDashboardActionOption>> tabOptions,
  }) {
    List<CampusDashboardActionOption> itemsFor(String id) =>
        tabOptions[id] ?? const <CampusDashboardActionOption>[];

    final areas = <({
      String id,
      String label,
      IconData icon,
      Color color,
      List<CampusDashboardActionOption> options,
    })>[
      (
        id: CampusActivityTab.food,
        label: context.choose('Food', '吃饭'),
        icon: Icons.ramen_dining_outlined,
        color: campusActionAccent(CampusActivityTab.food),
        options: itemsFor(CampusActivityTab.food),
      ),
      (
        id: CampusActivityTab.rest,
        label: context.choose('Rest', '休整'),
        icon: Icons.bedtime_outlined,
        color: campusActionAccent(CampusActivityTab.rest),
        options: itemsFor(CampusActivityTab.rest),
      ),
      (
        id: CampusActivityTab.study,
        label: context.choose(CampusTerms.study, '学习'),
        icon: CampusStatMark.academic.icon,
        color: campusActionAccent(CampusActivityTab.study),
        options: itemsFor(CampusActivityTab.study),
      ),
      (
        id: CampusActivityTab.research,
        label: context.choose(CampusTerms.research, '科研'),
        icon: CampusActionMark.research.icon,
        color: campusActionAccent(CampusActivityTab.research),
        options: itemsFor(CampusActivityTab.research),
      ),
      (
        id: CampusActivityTab.social,
        label: context.choose('Social & Friends', '社交与朋友'),
        icon: CampusStatMark.social.icon,
        color: campusActionAccent(CampusActivityTab.social),
        options: itemsFor(CampusActivityTab.social),
      ),
      (
        id: CampusActivityTab.clubs,
        label: context.choose(CampusTerms.club, '社团'),
        icon: Icons.groups_2_outlined,
        color: actionClubAccent,
        options: itemsFor(CampusActivityTab.clubs),
      ),
      (
        id: CampusActivityTab.outings,
        label: context.choose('Outings', '出游'),
        icon: Icons.park_outlined,
        color: campusActionAccent(CampusActivityTab.outings),
        options: itemsFor(CampusActivityTab.outings),
      ),
      (
        id: CampusActivityTab.work,
        label: context.choose(CampusTerms.work, '兼职'),
        icon: CampusStatMark.money.icon,
        color: campusActionAccent(CampusActivityTab.work),
        options: itemsFor(CampusActivityTab.work),
      ),
      (
        id: CampusActivityTab.special,
        label: context.choose('Special', '特殊'),
        icon: Icons.auto_stories_outlined,
        color: campusActionAccent(CampusActivityTab.special),
        options: itemsFor(CampusActivityTab.special),
      ),
    ];

    final normalizedSelected =
        normalizeCampusActivityAreaId(_selectedActivityArea);
    final activeArea = areas.firstWhere(
      (a) => a.id == normalizedSelected,
      orElse: () => areas.first,
    );

    return <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 6, 8),
        child: Wrap(
          key: const ValueKey('campus-activity-area-bar'),
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final area in areas)
              Builder(builder: (context) {
                final selected = area.id == activeArea.id;
                final specialCount = area.options
                    .where(
                        (o) => o.entryKind != CampusDashboardEntryKind.ordinary)
                    .length;
                final pillFill = selected
                    ? Color.lerp(panelInk, area.color, .18)!
                    : panelInk;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: pillFill,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: selected ? area.color : cardLine,
                          width: selected ? 1.4 : 1.0,
                        ),
                      ),
                      child: InkWell(
                        key: ValueKey('activity-area-tab-${area.id}'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          CampusAudio.playSoftTap();
                          _selectActivityArea(area.id);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 6.5),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                area.icon,
                                size: 14.5,
                                color: selected ? area.color : softInk,
                              ),
                              const SizedBox(width: 4.5),
                              Flexible(
                                child: Text(
                                  area.label,
                                  style: TextStyle(
                                    color: selected ? area.color : gameInk,
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (specialCount > 0)
                      PositionedDirectional(
                        top: -5,
                        end: -5,
                        child: IgnorePointer(
                          child: Container(
                            key: ValueKey('activity-area-badge-${area.id}'),
                            constraints: const BoxConstraints(
                                minWidth: 17, minHeight: 17),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4.5, vertical: 1),
                            decoration: BoxDecoration(
                              color: area.color,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: pageInk, width: 1.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$specialCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
          ],
        ),
      ),
      if (activeArea.id == CampusActivityTab.social ||
          activeArea.id == CampusActivityTab.study ||
          activeArea.id == CampusActivityTab.research) ...[
        _campusPeopleInvitePanel(context, areaId: activeArea.id),
        const SizedBox(height: 8),
      ],
      if (activeArea.id == CampusActivityTab.food)
        KeyedSubtree(
          key: _recoveryPanelKey,
          child: _recoveryPanel(
            restOption,
            extraOptions: activeArea.options,
            actionCard: _actionCard,
            includeMeals: true,
            includeRest: false,
            groupKey: 'campus-action-group-food',
          ),
        )
      else if (activeArea.id == CampusActivityTab.rest)
        KeyedSubtree(
          key: _recoveryPanelKey,
          child: _recoveryPanel(
            restOption,
            extraOptions: activeArea.options,
            actionCard: _actionCard,
            includeMeals: false,
            includeRest: true,
            groupKey: 'campus-action-group-rest',
          ),
        )
      else if (activeArea.options.isNotEmpty)
        Container(
          key: ValueKey('campus-action-group-${activeArea.id}'),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          decoration: BoxDecoration(
            color: panelInk,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardLine),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in activeArea.options)
                Builder(builder: (_) {
                  final lockInfo = _weeklyLockState(activeArea.id, option);
                  return _actionCard(
                    option,
                    flat: true,
                    locked: lockInfo.locked,
                    lockedLabel: lockInfo.label,
                  );
                }),
            ],
          ),
        )
      else
        Container(
          key: ValueKey('campus-action-group-${activeArea.id}'),
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          decoration: BoxDecoration(
            color: panelInk,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cardLine),
          ),
          child: Text(
            context.choose('No activities available here this week', '本周暂无可用活动'),
            style: const TextStyle(color: softInk, fontSize: 12.5),
          ),
        ),
      if (activeArea.id != CampusActivityTab.social &&
          activeArea.id != CampusActivityTab.study &&
          activeArea.id != CampusActivityTab.research) ...[
        const SizedBox(height: 10),
        _campusPeopleInvitePanel(context),
      ],
    ];
  }

  ({bool locked, String? label}) _weeklyLockState(
    String areaId,
    CampusDashboardActionOption option,
  ) {
    if (option.entryKind != CampusDashboardEntryKind.ordinary) {
      return (locked: false, label: null);
    }
    final isWeeklyCapped = switch ((areaId, option.actionId, option.sceneSource)) {
      (CampusActivityTab.study, 'class', 'gcc') => true,
      (CampusActivityTab.research, 'research', 'offlineDemo') => true,
      (CampusActivityTab.clubs, _, _) => true,
      (CampusActivityTab.outings, _, _) => true,
      (CampusActivityTab.social, _, _) => true,
      _ => false,
    };
    if (!isWeeklyCapped) {
      return (locked: false, label: null);
    }
    final doneThisWeek = run.roguelikeCounters[
            'weeklyEventDone:${option.actionId}:${option.sceneSource}'] ==
        run.totalWeekPlayed;
    if (!doneThisWeek) {
      return (locked: false, label: null);
    }
    final label = switch (areaId) {
      CampusActivityTab.study =>
        context.choose('Done this week', '本周已学'),
      CampusActivityTab.research =>
        context.choose('Done this week', '本周已用'),
      CampusActivityTab.clubs || CampusActivityTab.outings =>
        context.choose('Done this week', '本周已参加'),
      CampusActivityTab.social =>
        context.choose('Done this week', '本周已约'),
      _ => context.choose('Done this week', '本周已发生'),
    };
    return (locked: true, label: label);
  }
}
