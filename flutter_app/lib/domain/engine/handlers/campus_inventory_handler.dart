import '../../models/campus_action_error.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_shop_engine.dart';

enum CampusInventoryOperation { buy, reserve, equip, unequip, consume }

sealed class CampusInventoryCommand {
  const CampusInventoryCommand();

  static CampusInventoryCommand decode(Object? action, Json args) {
    final itemId = args['itemId'];
    final command = forAction(action, itemId is String ? itemId : '');
    if (command == null) {
      throw const CampusActionError('Unknown campus action', '未知的校园操作');
    }
    if (command is UseCampusShopItem &&
        (itemId is! String || itemId.trim().isEmpty)) {
      throw const CampusActionError(
        'Invalid argument: itemId', '无效的参数：itemId',
      );
    }
    return command;
  }

  /// Shared wire routing. Local callers retain their bool-based feedback;
  /// the scheduler validates the wire arguments and translates failures.
  static CampusInventoryCommand? forAction(Object? action, String itemId) =>
      switch (action) {
        'roguelikeShopRefresh' => const RefreshCampusShop(),
        'roguelikePurchase' =>
          UseCampusShopItem(CampusInventoryOperation.buy, itemId),
        'roguelikeToggleLock' =>
          UseCampusShopItem(CampusInventoryOperation.reserve, itemId),
        'roguelikeEquip' =>
          UseCampusShopItem(CampusInventoryOperation.equip, itemId),
        'roguelikeUnequip' =>
          UseCampusShopItem(CampusInventoryOperation.unequip, itemId),
        'roguelikeUseItem' =>
          UseCampusShopItem(CampusInventoryOperation.consume, itemId),
        _ => null,
      };
}

final class RefreshCampusShop extends CampusInventoryCommand {
  const RefreshCampusShop();
}

final class UseCampusShopItem extends CampusInventoryCommand {
  const UseCampusShopItem(this.operation, this.itemId);
  final CampusInventoryOperation operation;
  final String itemId;
}

class CampusInventoryHandler {
  const CampusInventoryHandler._();

  static bool tryApply(CampusRun run, CampusInventoryCommand command) =>
      switch (command) {
        RefreshCampusShop() => CampusShopEngine.restockOffers(run),
        UseCampusShopItem(:final operation, :final itemId) =>
          switch (operation) {
            CampusInventoryOperation.buy => CampusShopEngine.purchase(run, itemId),
            CampusInventoryOperation.reserve =>
              CampusShopEngine.toggleOfferLock(run, itemId),
            CampusInventoryOperation.equip => CampusShopEngine.equip(run, itemId),
            CampusInventoryOperation.unequip =>
              CampusShopEngine.unequip(run, itemId),
            CampusInventoryOperation.consume =>
              CampusShopEngine.useConsumable(run, itemId),
          },
      };

  static void apply(CampusRun run, CampusInventoryCommand command) {
    if (tryApply(run, command)) return;
    switch (command) {
      case RefreshCampusShop():
        if (!CampusShopEngine.canRestockThisWeek(run)) {
          throw const CampusActionError(
            'No restocks left this week.', '本周补货次数已用完',
          );
        }
        throw const CampusActionError(
          'Not enough funds to refresh stock.', '余额不足，无法刷新补货',
        );
      case UseCampusShopItem(:final operation):
        throw switch (operation) {
          CampusInventoryOperation.buy => const CampusActionError(
              'Not enough funds or this item is unavailable', '余额不足或商品不可购买',
            ),
          CampusInventoryOperation.reserve => const CampusActionError(
              'Not enough funds, or this item cannot be reserved.', '余额不足或商品不可锁定',
            ),
          CampusInventoryOperation.equip => const CampusActionError(
              'This item cannot be equipped right now', '当前无法佩戴这件物品',
            ),
          CampusInventoryOperation.unequip => const CampusActionError(
              'This item cannot be unequipped right now', '当前无法卸下这件物品',
            ),
          CampusInventoryOperation.consume => const CampusActionError(
              'This item cannot be used right now', '当前无法使用这件物品',
            ),
        };
    }
  }
}
