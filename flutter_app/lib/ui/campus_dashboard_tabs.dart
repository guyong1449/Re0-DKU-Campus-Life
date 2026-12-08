part of 'campus_pages.dart';

extension _CampusDashboardTabViews on _CampusRoguelikeDashboardState {
  Widget _collectionPage() => CampusAchievementItemsPage(
        run: run,
        achievementState: _achievementState,
        peopleOpenRequest: _peopleOpenRequest,
        onInviteContact: (targetId, displayName, isProfessor) {
          if (_busy || _weekendPromptScheduled) return;
          CampusAudio.feedbackForTabSwitch();
          _selectTab(CampusTab.campus.index);
          final isCrush = !isProfessor &&
              (run.crushIds.contains(targetId) ||
                  CampusClassmateRoster.crushSlots.contains(targetId));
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
          final persist = widget.onShopAction;
          if (persist == null) {
            _updateDashboard(() => markCampusAchievementsSeen(run));
          } else {
            unawaited(persist('ackCampusAchievements', '').then((saved) {
              if (mounted && saved) _updateDashboard(() {});
            }));
          }
        },
        onChanged: () => _updateDashboard(() {}),
        onShopAction: _shopAction,
        showItems: false,
        showNetwork: true,
        showEndings: true,
        footprintsAppearance: widget.appearance,
        onRenameContact: (id, name) async {
          final persist = widget.onRenameContact;
          final changed = persist == null || await persist(id, name);
          if (mounted && changed) {
            _updateDashboard(() {
              if (persist == null) run.contactNames[id] = name;
            });
          }
          return changed;
        },
        onCustomizeContact: _customizeContact,
      );

  Widget _shopPage() => ListView(
        key: const ValueKey('shop-page'),
        children: [
          if (_showNextWeekInShop && !_busy && !_courseSelectionRequired)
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
                Text(context.choose('Equipment', '装备'), style: campusHeading),
                const SizedBox(height: 10),
                CampusEquippedSlots(
                  key: const ValueKey('campus-equipped-items'),
                  keyPrefix: 'campus-equipped-item-slot',
                  run: run,
                  onUnequip: (id) => _shopAction('roguelikeUnequip', id),
                ),
                CampusActiveSynergyBar(run: run),
                const SizedBox(height: 12),
                Text(context.choose('Owned equipment', '已拥有装备')),
                CampusOwnedItemGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-owned-equipment',
                  onEquip: (id) => _shopAction('roguelikeEquip', id),
                ),
                const Divider(height: 22, color: cardLine),
                Text(context.choose('Consumables', '消耗品'),
                    style: campusHeading),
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

  String _timeLabel() {
    if (run.campaignWeeks <= CampusRoguelikeEngine.sprintCampaignWeeks) {
      return 'Week ${run.totalWeekPlayed}/${run.campaignWeeks}';
    }
    return 'S${run.sessionIndex} · Week ${run.totalWeekPlayed}/${run.campaignWeeks}';
  }

  String _routeLabel() {
    final route = switch (run.goal) {
      'gpa' => 'perfect_gpa',
      'research' => 'tech_lover',
      'romance' => 'romance',
      'life' => 'have_fun',
      _ => run.traitId,
    };
    return switch (route) {
      'perfect_gpa' => 'Academic focus',
      'tech_lover' => 'Tech exploration',
      'have_fun' => 'Campus life',
      'popular_maybe' => 'Social life',
      'romance' => 'Romance',
      _ => 'Open exploration',
    };
  }
}
