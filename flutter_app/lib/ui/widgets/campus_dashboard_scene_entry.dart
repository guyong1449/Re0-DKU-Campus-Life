import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog_content.dart' show CampusTask;
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_local_outings.dart' show campusRouteTasks;
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_task_card.dart';
import '../campus_dashboard_action_option.dart';
import '../campus_dashboard_nav_fx.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_options.dart';
import 'campus_event_contact.dart';
import 'campus_stat_value.dart';
import 'scene_registry/dining_and_locations.dart' show campusFirstMeetingSceneKeys;

class CampusDashboardSceneEntry {
  const CampusDashboardSceneEntry({
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required this.context,
    required Future<bool> Function(String, String, String, String, int)
        discoverScene,
    required CampusDashboardOptions options,
    required void Function(CampusDashboardActionOption, {int? taskCardId})
        openFriendMeal,
    ValueGetter<String?>? readActiveCampusSlot,
    required ValueGetter<CampusRun? Function()?> readSettledRun,
    required ValueGetter<CampusRun> run,
    required CampusDashboardSceneSession sceneSession,
    required ValueChanged<bool> setBusy,
    required void Function(VoidCallback) updateDashboard,
    required CampusDashboardWeekSession weekSession,
  })  : _getBusy = busy,
        _chromeSession = chromeSession,
        _discoverScene = discoverScene,
        _options = options,
        _openFriendMeal = openFriendMeal,
        _readActiveCampusSlot = readActiveCampusSlot,
        _getReadSettledRun = readSettledRun,
        _getRun = run,
        _sceneSession = sceneSession,
        _setBusy = setBusy,
        _updateDashboard = updateDashboard,
        _weekSession = weekSession;

  final ValueGetter<bool> _getBusy;
  final CampusDashboardChromeSession _chromeSession;
  final BuildContext context;
  final Future<bool> Function(String, String, String, String, int)
      _discoverScene;
  final CampusDashboardOptions _options;
  final void Function(CampusDashboardActionOption, {int? taskCardId})
      _openFriendMeal;
  final ValueGetter<String?>? _readActiveCampusSlot;
  final ValueGetter<CampusRun? Function()?> _getReadSettledRun;
  final ValueGetter<CampusRun> _getRun;
  final CampusDashboardSceneSession _sceneSession;
  final ValueChanged<bool> _setBusy;
  final void Function(VoidCallback) _updateDashboard;
  final CampusDashboardWeekSession _weekSession;

  bool get _busy => _getBusy();
  CampusRun? Function()? get _readSettledRun => _getReadSettledRun();
  CampusRun get run => _getRun();

  void startTaskCard(CampusTaskCard card) {
    if (card.requiresUnlock && !card.unlocked) return;
    if (card.actionId == 'meal') {
      if (_busy || _weekSession.weekendPromptScheduled) return;
      final meals = _options.recoveryMeals(context).map(
            (option) => (option, _options.mealPreview(option)),
          );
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
          content: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (meal, preview) in meals)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: Icon(meal.icon, color: const Color(0xffc38627)),
                      title: Text(meal.title, style: campusAction),
                      subtitle: preview.price == 0 &&
                              preview.energy == 0 &&
                              run.money >= preview.requiredMoney
                          ? null
                          : Wrap(
                              spacing: 8,
                              runSpacing: 2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (run.money < preview.requiredMoney)
                                  Text(campusActivityMoneyRequirement(
                                      dialog, preview.requiredMoney)),
                                if (preview.price > 0)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(CampusStatMark.money.icon,
                                          size: 13.5, color: moneyAccent),
                                      const SizedBox(width: 2),
                                      Text(
                                        '−¥${preview.price}',
                                        style: const TextStyle(
                                          color: moneyAccent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (preview.energy != 0)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(CampusStatMark.energy.icon,
                                          size: 13.5, color: energyAccent),
                                      Text(
                                        preview.energy > 0
                                            ? '+${preview.energy}'
                                            : '−${-preview.energy}',
                                        style: const TextStyle(
                                          color: energyAccent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                      enabled: run.money >= preview.requiredMoney,
                      onTap: () {
                        Navigator.of(dialog).pop();
                        startAction(meal, taskCardId: card.id);
                      },
                    ),
                ],
              ),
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
    final option = _options.taskBoardAction(card.actionId);
    if (option != null) startAction(option, taskCardId: card.id);
  }

  Future<void> startAction(
    CampusDashboardActionOption selected, {
    int? taskCardId,
    String? targetContactId,
  }) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    if (run.courseSelectionOpen) return;
    if (selected.entryKind == CampusDashboardEntryKind.ifOpportunity &&
        !campusIsAvailableIfScene(run, selected.sceneSource)) {
      return;
    }
    final sceneScope =
        campusDashboardSceneScope(run, slotId: _readActiveCampusSlot?.call());
    final isPeerInviteSlot = selected.sceneSource.startsWith('peerInvite:');
    final effectiveTargetContactId = targetContactId ??
        (isPeerInviteSlot
            ? selected.sceneSource.substring('peerInvite:'.length)
            : null);
    // Resolving a scene can update route progress. Use a copy until confirmed.
    CampusStoryEffect? storyEffect;
    final rawScene = _options.resolveOptionScene(
      selected,
      allowApproved: effectiveTargetContactId == null,
      onStoryEffect: (effect) => storyEffect = effect,
    );
    final target = effectiveTargetContactId == null
        ? null
        : campusContactById(run, effectiveTargetContactId);
    final targetEn = target == null
        ? null
        : campusContactDisplayName(target.name, false);
    final targetZh = target == null
        ? null
        : campusContactDisplayName(target.name, true);
    final usesRoommateDefault =
        selected.sceneSource == 'peerMeal' || selected.sceneSource == 'dormCoop';
    final roommateDefault =
        usesRoommateDefault && target != null && !run.isCurrentRoommate(target.id)
            ? run.classmateName(run.activeRoommateId)
            : null;
    final scene = target == null
        ? rawScene
        : rawScene.withContact(
            target.id,
            targetEn!,
            targetZh!,
            replaceDefaultEn: roommateDefault?.$1,
            replaceDefaultZh: roommateDefault?.$2,
            isWoman: run.contactIsWoman(target.id),
          );
    final currentRun = _readSettledRun?.call() ?? run;
    final requiredMoney =
        campusActivityRequiredMoney(currentRun, selected, scene);
    if (currentRun.money < requiredMoney) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(campusActivityMoneyRequirement(context, requiredMoney)),
      ));
      return;
    }
    if (targetContactId == null && selected.isFriendMeal) {
      _openFriendMeal(selected, taskCardId: taskCardId);
      return;
    }
    final isPeerMealSocial = target == null &&
        selected.actionId == 'social' &&
        selected.sceneSource == 'peerMeal' &&
        !scene.isSpecialStoryScene &&
        !campusEventRegistry.byId.containsKey(scene.sceneId) &&
        !(scene.contactId?.startsWith('professor:') ?? false);
    final approved = approvedCampusEventsById[scene.sceneId];
    final sceneKey = approved?.sceneKeyFor(run);
    if (approved != null &&
        sceneKey != null &&
        run.roguelikeCounters['approvedOpenedWeek:${approved.id}'] !=
            run.totalWeekPlayed) {
      _updateDashboard(() => _setBusy(true));
      final bool saved;
      try {
        saved = await _discoverScene(selected.actionId, selected.sceneSource,
            approved.id, sceneKey, sceneScope.week);
      } catch (_) {
        if (context.mounted) _updateDashboard(() => _setBusy(false));
        rethrow;
      }
      if (!context.mounted) return;
      if (!saved) {
        _updateDashboard(() => _setBusy(false));
        return;
      }
    }
    final visualSource = isPeerInviteSlot ? 'peerInvite' : selected.sceneSource;
    final firstMeetingSceneKey = campusFirstMeetingSceneKeys[selected.sceneSource];
    final rawTitle = approved?.title ?? (selected.title, selected.title);
    final resolvedTitle = target == null
        ? rawTitle
        : (
            isPeerInviteSlot
                ? 'Meet $targetEn'
                : (rawTitle.$1.contains(targetEn!)
                    ? rawTitle.$1
                    : '${rawTitle.$1} · $targetEn'),
            isPeerInviteSlot
                ? '认识 $targetZh'
                : (rawTitle.$2.contains(targetZh!)
                    ? rawTitle.$2
                    : '${rawTitle.$2} · $targetZh'),
          );
    final seenRun = _readSettledRun?.call() ?? run;
    if (sceneScope !=
        campusDashboardSceneScope(seenRun,
            slotId: _readActiveCampusSlot?.call())) {
      _updateDashboard(() => _setBusy(false));
      return;
    }
    _updateDashboard(() {
      if (_chromeSession.selectedTab != CampusTab.campus) {
        _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
        _chromeSession.selectedTab = CampusTab.campus;
      }
      _chromeSession.armedOptionKey = null;
      _sceneSession.open(CampusDashboardActiveScene.action(
        scope: sceneScope,
        task: CampusTask(
          sceneKey ?? selected.eventId ?? visualSource,
          resolvedTitle,
          approved?.bodyFor(run) ??
              (
                scene.linesEn.firstOrNull ?? selected.detail,
                scene.linesZh.firstOrNull ?? selected.detail,
              ),
          switch (selected.actionId) {
            'class' => 'academic',
            'research' => 'research',
            'social' ||
            'meal' ||
            'rest' ||
            'life' ||
            'club' ||
            'work' =>
              'life',
            _ => CampusFallbackPolicy.failMissingConfig(
              'dashboard_scene_entry',
              'Unknown actionId "${selected.actionId}".',
            ),
          },
          1,
          1,
          sceneSource: sceneKey ?? visualSource,
          sceneKey: sceneKey ??
              firstMeetingSceneKey ??
              (selected.entryKind == CampusDashboardEntryKind.queued
                  ? null
                  : campusRouteTasks[visualSource]?.sceneKey),
        ),
        dialogue: scene,
        actionId: selected.actionId,
        eventId: selected.eventId,
        taskCardId: taskCardId,
        targetContactId: target?.id ??
            (scene.isMilestoneScene || isPeerMealSocial
                ? scene.contactId
                : null),
        storyEffect: storyEffect,
        occurrence: approved == null
            ? run.sceneSeenCount(selected.eventId ?? selected.sceneSource) + 1
            : seenRun.sceneSeenCount(approved.id).clamp(1, 1 << 30),
      ));
    });
  }
}
