part of 'campus_pages.dart';

extension _CampusDashboardShopActions on _CampusRoguelikeDashboardState {
  Future<bool> _cashOutHit() async {
    final beforeMoney = run.money;
    final beforeEnergy = run.energy;
    final beforeEquipment = run.ownedItemIds.toSet();
    final beforeConsumables = Map<String, int>.of(run.consumables);
    final changed = await _shopAction('cashOutFlowCombo', '');
    if (!changed || !mounted) return changed;
    final settled = widget.readSettledRun?.call() ?? run;
    final dropId = [
      ...settled.ownedItemIds.where((id) => !beforeEquipment.contains(id)),
      ...settled.consumables.keys.where(
          (id) => settled.consumables[id]! > (beforeConsumables[id] ?? 0)),
    ].firstOrNull;
    final item = campusItemsById[dropId];
    final money = settled.money - beforeMoney;
    final energy = settled.energy - beforeEnergy;
    final receipt = [
      '+¥$money',
      if (energy > 0) context.choose('+$energy Energy', '+$energy 精力'),
      if (item != null) context.choose(item.nameEn, item.nameZh),
    ].join(' · ');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(receipt)));
    return true;
  }

  Future<bool> _shopAction(String action, String itemId,
      {bool itemFeedback = true}) async {
    final dispatch = widget.onShopAction;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final changed = dispatch != null
        ? await dispatch(action, itemId)
        : switch (action) {
            'roguelikePurchase' => CampusShopEngine.purchase(run, itemId),
            'roguelikeToggleLock' =>
              CampusShopEngine.toggleOfferLock(run, itemId),
            'roguelikeEquip' => CampusShopEngine.equip(run, itemId),
            'roguelikeUnequip' => CampusShopEngine.unequip(run, itemId),
            'roguelikeUseItem' => CampusShopEngine.useConsumable(run, itemId),
            'cashOutFlowCombo' =>
              CampusTaskBoardEngine.cashOutFlowCombo(run) != null,
            'roguelikeTaskBoardRefresh' =>
              CampusTaskBoardEngine.refreshBoard(run),
            'roguelikeTaskUnlock' =>
              CampusTaskBoardEngine.unlockLockedTask(run, itemId),
            'roguelikeShopRefresh' => CampusShopEngine.restockOffers(run),
            _ => false,
          };
    if (changed && mounted) {
      final settled = widget.readSettledRun?.call() ?? run;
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
