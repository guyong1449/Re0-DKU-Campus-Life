import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_balance_config.dart' show campusTraitConfigs;
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_achievement_items_page.dart';
import 'campus_audio.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_session.dart';
import '../domain/engine/campus_gameplay_week_progression.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_inventory_sheet.dart';
import 'widgets/campus_mini_shop_sheet.dart';

class CampusDashboardTabs {
  const CampusDashboardTabs({
    required ValueGetter<AchievementState> achievementState,
    required ValueGetter<CampusAppearance> appearance,
    required ValueGetter<GameCatalog?> catalog,
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required this.context,
    required ValueGetter<bool> courseSelectionRequired,
    required CampusContactCustomizeCallback customizeContact,






    required void Function(
            {required String targetId,
            required String displayName,
            required bool isProfessor,
            required bool isCrush})
        invitePersonDirectly,
    required Set<String>? Function() friendMealContacts,
    required ValueChanged<String> selectFriendForMeal,
    required Set<String>? Function() roommatePickContacts,
    required ValueChanged<String> selectRoommateFromCollection,
    required ValueGetter<Future<bool> Function(String, String)?> renameDispatch,
    required ValueGetter<CampusRun> run,
    required ValueChanged<int> selectTab,
    required Future<bool> Function(String action, String itemId,
            {bool itemFeedback})
        shopAction,
    required ValueGetter<Future<bool> Function(String, String)?> shopDispatch,
    required void Function(VoidCallback) updateDashboard,
    required CampusDashboardWeekSession weekSession,
  })  : _getAchievementState = achievementState,
        _getAppearance = appearance,
        _getCatalog = catalog,
        _getBusy = busy,
        _chromeSession = chromeSession,
        _getCourseSelectionRequired = courseSelectionRequired,
        _customizeContact = customizeContact,
        _invitePersonDirectly = invitePersonDirectly,
        _friendMealContacts = friendMealContacts,
        _selectFriendForMeal = selectFriendForMeal,
        _roommatePickContacts = roommatePickContacts,
        _selectRoommateFromCollection = selectRoommateFromCollection,
        _getRenameDispatch = renameDispatch,
        _getRun = run,
        _selectTab = selectTab,
        _shopAction = shopAction,
        _getShopDispatch = shopDispatch,
        _updateDashboard = updateDashboard,
        _weekSession = weekSession;

  final ValueGetter<AchievementState> _getAchievementState;
  final ValueGetter<CampusAppearance> _getAppearance;
  final ValueGetter<GameCatalog?> _getCatalog;
  final ValueGetter<bool> _getBusy;
  final CampusDashboardChromeSession _chromeSession;
  final BuildContext context;
  final ValueGetter<bool> _getCourseSelectionRequired;
  final CampusContactCustomizeCallback _customizeContact;





  final void Function(
      {required String targetId,
      required String displayName,
      required bool isProfessor,
      required bool isCrush}) _invitePersonDirectly;
  final Set<String>? Function() _friendMealContacts;
  final ValueChanged<String> _selectFriendForMeal;
  final Set<String>? Function() _roommatePickContacts;
  final ValueChanged<String> _selectRoommateFromCollection;
  final ValueGetter<Future<bool> Function(String, String)?> _getRenameDispatch;
  final ValueGetter<CampusRun> _getRun;
  final ValueChanged<int> _selectTab;
  final Future<bool> Function(String action, String itemId, {bool itemFeedback})
      _shopAction;
  final ValueGetter<Future<bool> Function(String, String)?> _getShopDispatch;
  final void Function(VoidCallback) _updateDashboard;
  final CampusDashboardWeekSession _weekSession;

  AchievementState get _achievementState => _getAchievementState();
  CampusAppearance get _appearance => _getAppearance();
  GameCatalog? get _catalog => _getCatalog();
  bool get _busy => _getBusy();
  bool get _courseSelectionRequired => _getCourseSelectionRequired();
  Future<bool> Function(String, String)? get _renameDispatch =>
      _getRenameDispatch();
  CampusRun get run => _getRun();
  Future<bool> Function(String, String)? get _shopDispatch =>
      _getShopDispatch();

  Widget collectionPage(Future<bool> Function(String, Map<String, dynamic>)? socialAction) => CampusAchievementItemsPage(
        onSocialAction: socialAction,
        run: run,
        achievementState: _achievementState,
        peopleOpenRequest: _chromeSession.peopleOpenRequest,
        selectableContactIds: _friendMealContacts() ?? _roommatePickContacts(),
        onSelectContact: _friendMealContacts() != null
            ? _selectFriendForMeal
            : _selectRoommateFromCollection,

        onInviteContact: (targetId, displayName, isProfessor) {
          if (_busy ||
              _weekSession.weekendPromptScheduled ||
              _courseSelectionRequired ||
              run.phase == CampusPhase.finale ||
              (isProfessor &&
                  !run.canEmailProfessor(targetId.startsWith('professor:')
                      ? targetId.substring(10)
                      : targetId))) {
            return;
          }
          CampusAudio.feedbackForTabSwitch();
          final isCrush = !isProfessor && run.person(targetId).isCrush;
          _invitePersonDirectly(
            targetId: targetId,
            displayName: displayName,
            isProfessor: isProfessor,
            isCrush: isCrush,
          );
        },
        unreadAchievements: unreadCampusAchievementCount(run),
        onAchievementsSeen: () {
          if (unreadCampusAchievementCount(run) == 0) return;
          final persist = _shopDispatch;
          if (persist == null) {
            _updateDashboard(() => markCampusAchievementsSeen(run));
          } else {
            unawaited(persist('ackCampusAchievements', '').then((saved) {
              if (context.mounted && saved) _updateDashboard(() {});
            }));
          }
        },
        onChanged: () => _updateDashboard(() {}),
        onShopAction: _shopAction,
        showItems: false,
        showNetwork: true,
        showEndings: true,
        footprintsAppearance: _appearance,
        catalog: _catalog,
        onRenameContact: (id, name) async {
          final persist = _renameDispatch;
          final changed = persist == null || await persist(id, name);
          if (context.mounted && changed) {
            _updateDashboard(() {
              if (persist == null) {
                run.people.patch(id, CampusContactPatch(name: name));
              }
            });
          }
          return changed;
        },
        onCustomizeContact: _customizeContact,
      );

  Widget shopPage() => ListView(
        key: const ValueKey('shop-page'),
        children: [
          if (_chromeSession.showNextWeekInShop &&
              !_busy &&
              !_courseSelectionRequired)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: FilledButton.icon(
                key: const ValueKey('shop-next-week-button'),
                onPressed: () {
                  CampusAudio.feedbackForTabSwitch();
                  _selectTab(CampusTab.campus.index);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: seafoam,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(
                  context.choose(
                    'Enter Week ${run.totalWeekPlayed}',
                    '进入 Week ${run.totalWeekPlayed}',
                  ),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
          CampusMiniShopSheet(
            run: run,
            embedded: true,
            onBuy: (id) => _shopAction('roguelikePurchase', id),
            onToggleLock: (id) => _shopAction('roguelikeToggleLock', id),
            onRefresh: () => _shopAction('roguelikeShopRefresh', ''),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              key: const ValueKey('shop-loadout-section'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 22, color: cardLine),
                Text(
                  context.choose('Equipment', '装备'),
                  style: campusHeading.copyWith(
                    fontSize: 16,
                    color: eventInk,
                  ),
                ),
                const SizedBox(height: 10),
                CampusEquippedSlots(
                  key: const ValueKey('campus-equipped-items'),
                  keyPrefix: 'campus-equipped-item-slot',
                  run: run,
                  onUnequip: (id) => _shopAction('roguelikeUnequip', id),
                ),
                CampusActiveSynergyBar(run: run),
                const SizedBox(height: 12),
                Text(
                  context.choose('Owned equipment', '已拥有装备'),
                  style: campusHeading.copyWith(
                    fontSize: 16,
                    color: eventInk,
                  ),
                ),
                CampusOwnedItemGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-owned-equipment',
                  onEquip: (id) => _shopAction('roguelikeEquip', id),
                ),
                const Divider(height: 22, color: cardLine),
                Text(
                  context.choose('Consumables', '消耗品'),
                  style: campusHeading.copyWith(
                    fontSize: 16,
                    color: eventInk,
                  ),
                ),
                CampusConsumableGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-consumable',
                  onUse: (id) => _shopAction('roguelikeUseItem', id),
                ),
              ],
            ),
          ),
        ],
      );

  String timeLabel() {
    if (run.campaignWeeks <= CampusWeekProgression.sprintCampaignWeeks) {
      return 'Week ${run.totalWeekPlayed}/${run.campaignWeeks}';
    }
    return 'S${run.sessionIndex} · Week ${run.totalWeekPlayed}/${run.campaignWeeks}';
  }

  String routeLabel() {
    final route = switch (run.goal) {
      'gpa' => 'perfect_gpa',
      'research' => 'tech_lover',
      'romance' => 'romance',
      'life' => 'have_fun',
      _ => run.traitId,
    };
    final trait = campusTraitConfigs[route];
    if (trait != null) {
      return context.choose(trait.nameEn, trait.nameZh);
    }
    return switch (route) {
      'romance' => context.choose('Romance', '恋爱线'),
      _ => context.choose('Open exploration', '自由探索'),
    };
  }
}
