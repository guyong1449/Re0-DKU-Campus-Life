import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_item_catalog.dart';
import '../domain/engine/handlers/campus_inventory_handler.dart';
import '../domain/engine/campus_task_board.dart';
import '../domain/models/campus_run.dart';
import 'campus_audio.dart';
import 'widgets/campus_weekly_rewards_toast.dart';

class CampusDashboardShopActions {
  const CampusDashboardShopActions({
    required ValueGetter<AchievementState> achievementState,
    required this.context,
    required ValueGetter<CampusRun? Function()?> readSettledRun,
    required ValueGetter<CampusRun> run,
    required List<AchievementUnlockToast> Function(AchievementState, CampusRun)
        settledAchievementUnlocks,
    required ValueGetter<Future<bool> Function(String, String)?> shopDispatch,
    required void Function(VoidCallback) updateDashboard,
    required CampusWeekNotices weekNotices,
  })  : _getAchievementState = achievementState,
        _getReadSettledRun = readSettledRun,
        _getRun = run,
        _settledAchievementUnlocks = settledAchievementUnlocks,
        _getShopDispatch = shopDispatch,
        _updateDashboard = updateDashboard,
        _weekNotices = weekNotices;

  final ValueGetter<AchievementState> _getAchievementState;
  final BuildContext context;
  final ValueGetter<CampusRun? Function()?> _getReadSettledRun;
  final ValueGetter<CampusRun> _getRun;
  final List<AchievementUnlockToast> Function(AchievementState, CampusRun)
      _settledAchievementUnlocks;
  final ValueGetter<Future<bool> Function(String, String)?> _getShopDispatch;
  final void Function(VoidCallback) _updateDashboard;
  final CampusWeekNotices _weekNotices;

  AchievementState get _achievementState => _getAchievementState();
  CampusRun? Function()? get _readSettledRun => _getReadSettledRun();
  CampusRun get run => _getRun();
  Future<bool> Function(String, String)? get _shopDispatch =>
      _getShopDispatch();

  bool _applyLocalShopAction(String action, String itemId) {
    final command = CampusInventoryCommand.forAction(action, itemId);
    if (command != null) return CampusInventoryHandler.tryApply(run, command);
    return switch (action) {
      'roguelikeTaskBoardRefresh' => CampusTaskBoardEngine.refreshBoard(run),
      'roguelikeTaskUnlock' => CampusTaskBoardEngine.unlockLockedTask(run, itemId),
      _ => false,
    };
  }

  Future<bool> shopAction(String action, String itemId,
      {bool itemFeedback = true}) async {
    if (run.phase == CampusPhase.finale) return false;
    final dispatch = _shopDispatch;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final changed = dispatch != null
        ? await dispatch(action, itemId)
        : _applyLocalShopAction(action, itemId);
    if (changed && context.mounted) {
      final settled = _readSettledRun?.call() ?? run;
      final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
      final purchase = action == 'roguelikePurchase';
      if (purchase) {
        CampusAudio.feedbackForShopPurchase();
      } else if (unlocks.isEmpty && itemFeedback) {
        if (action == 'roguelikeEquip') {
          final r = campusItemsById[itemId]?.rarity;
          CampusAudio.feedbackForItemRarity(
              rare: r != null && r.name != 'common', epic: r?.name == 'epic');
        } else {
          CampusAudio.playSoftTap();
        }
      }
      _updateDashboard(() {});
      if (unlocks.isNotEmpty) {
        final immediate = switch (action) {
          'roguelikePurchase' => const {'shop_regular', 'first_equipment'},
          'roguelikeEquip' => const {'first_equipment'},
          _ => const <String>{},
        };
        final ordered = [
          ...unlocks.where((unlock) => immediate.contains(unlock.trackId)),
          ...unlocks.where((unlock) => !immediate.contains(unlock.trackId)),
        ];
        unawaited(_weekNotices.achievements(context, ordered,
            run: settled, playSound: !purchase && itemFeedback));
      }
    }
    return changed;
  }
}
