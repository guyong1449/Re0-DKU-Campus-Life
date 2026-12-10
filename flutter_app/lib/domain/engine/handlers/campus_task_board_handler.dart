import '../../models/campus_action_error.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_balance_config.dart';
import '../campus_task_board.dart';

sealed class CampusTaskBoardCommand {
  const CampusTaskBoardCommand();

  static CampusTaskBoardCommand? decode(Object? action, Json args) {
    switch (action) {
      case 'roguelikeTaskBoardRefresh':
        return const RefreshTaskBoardCommand();
      case 'roguelikeTaskUnlock':
        return UnlockTaskBoardItemCommand(args['itemId']);
      case 'roguelikeSeasonPlan':
        return SelectSeasonPlanCommand(args['planId']);
      default:
        return null;
    }
  }
}

final class RefreshTaskBoardCommand extends CampusTaskBoardCommand {
  const RefreshTaskBoardCommand();
}

final class UnlockTaskBoardItemCommand extends CampusTaskBoardCommand {
  const UnlockTaskBoardItemCommand(this.itemId);
  final Object? itemId;
}

final class SelectSeasonPlanCommand extends CampusTaskBoardCommand {
  const SelectSeasonPlanCommand(this.planId);
  final Object? planId;
}

class CampusTaskBoardHandler {
  static void apply(CampusRun run, CampusTaskBoardCommand command) {
    switch (command) {
      case RefreshTaskBoardCommand():
        if (!CampusTaskBoardEngine.refreshBoard(run)) {
          throw const CampusActionError(
            'Not enough funds to refresh right now',
            '余额不足，暂时不能换一批',
          );
        }
      case UnlockTaskBoardItemCommand(:final itemId):
        if (itemId is! String ||
            !CampusTaskBoardEngine.unlockLockedTask(run, itemId)) {
          throw const CampusActionError(
            'No matching item in your bag to unlock this task',
            '背包里没有符合品质的解锁道具',
          );
        }
      case SelectSeasonPlanCommand(:final planId):
        if (planId is! String || !campusSeasonPlanConfigs.containsKey(planId)) {
          throw const CampusActionError(
            'Select a valid focus for the new session',
            '请选择有效的换季重心',
          );
        }
        run
          ..currentSeasonPlan = planId
          ..chosenSeasonPlans.add(planId);
    }
  }
}
