import '../models/campus_action_error.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_gameplay.dart';
import 'campus_task_board.dart';
import 'handlers/campus_meta_handler.dart';
import 'handlers/campus_action_handler.dart';
import 'handlers/campus_inventory_handler.dart';
import 'handlers/campus_lifecycle_handler.dart';
import 'handlers/campus_slot_handler.dart';
import 'handlers/campus_social_handler.dart';

export 'campus_gameplay.dart';
export 'campus_spark_engine.dart';
export 'campus_week_settlement.dart';

class CampusEngine {
  static const _weeklyRewardActions = {
    'roguelikeAction', 'roguelikeWeeklyClass', 'roguelikePurchase',
    'roguelikeUseItem', 'roguelikeEquip', 'cashOutFlowCombo',
  };

  static CampusRun _requireRun(GameSave save, bool demo) =>
      (demo ? save.campusDemo : save.campus) ??
      (throw const CampusActionError("No campus save is available", "没有可用的校园存档"));

  CampusEngine(this.catalog, this.now);
  final GameCatalog catalog;
  final int now;

  GameSave apply(GameSave save, Json args, {void Function(CampusActionMetrics)? onActionSettled}) {
    final demo = args['demo'] == true;
    final action = args['action'];
    final slotCommand = CampusSlotCommand.decode(action, args);
    if (slotCommand != null) {
      return CampusSlotHandler(catalog).apply(save, slotCommand);
    }
    if (action == 'start') {
      return CampusLifecycleHandler(catalog, now)
          .start(save, StartCampusRun.decode(args, demo: demo));
    }
    final run = _requireRun(save, demo);
    switch (action) {
      case 'roguelikeDiscoverScene':
      case 'roguelikeWeeklyClass':
      case 'roguelikeAction':
        ensureCampusRunPlayable(run);
        if (CampusActionHandler(catalog).apply(
          save, run, CampusActionCommand.decode(action, args),
          onActionSettled: onActionSettled,
        )) {
          return save;
        }
      case 'editCampusProfile':
      case 'roguelikeCourses':
      case 'roguelikeEditCourses':
      case 'roguelikeExtendSprint':
      case 'roguelikeSelectPrimaryEnding':
        CampusLifecycleHandler.apply(
          save, run, CampusLifecycleCommand.decode(action, args), demo: demo,
        );
      case 'renameCampusContact':
      case 'customizeCampusContact':
      case 'peerRelationship':
      case 'relationships':
        CampusSocialHandler.apply(
          run, CampusSocialCommand.decode(action, args, demo: demo),
        );
      case 'ackCampusAchievements':
        CampusMetaHandler.acknowledge(run, CampusAcknowledgement.achievements);
      case 'ackWeekendShopPrompt':
        CampusMetaHandler.acknowledge(run, CampusAcknowledgement.weekendShop);
      case 'roguelikePurchase':
      case 'roguelikeToggleLock':
      case 'roguelikeShopRefresh':
      case 'roguelikeEquip':
      case 'roguelikeUnequip':
      case 'roguelikeUseItem':
        ensureCampusRunPlayable(run);
        CampusInventoryHandler.apply(
          run,
          CampusInventoryCommand.decode(action, args),
        );
      case 'cashOutFlowCombo':
        ensureCampusRunPlayable(run);
        if (CampusTaskBoardEngine.cashOutFlowCombo(run) == null) {
          throw const CampusActionError("Reach 3 Hit stacks before cashing out.", "Hit 满 3 层才能结算");
        }
      case 'roguelikeTaskBoardRefresh':
        ensureCampusRunPlayable(run);
        if (!CampusTaskBoardEngine.refreshBoard(run)) {
          throw const CampusActionError("Not enough funds to refresh right now", "余额不足，暂时不能换一批");
        }
      case 'roguelikeTaskUnlock':
        ensureCampusRunPlayable(run);
        final itemId = args['itemId'];
        if (itemId is! String ||
            !CampusTaskBoardEngine.unlockLockedTask(run, itemId)) {
          throw const CampusActionError("No matching item in your bag to unlock this task", "背包里没有符合品质的解锁道具");
        }
      case 'roguelikeSeasonPlan':
        ensureCampusRunPlayable(run);
        final plan = args['planId'];
        if (plan is! String ||
            !const {
              'want_gpa',
              'grind_hard',
              'play_hard',
              'make_money',
              'take_rest',
              'bored_of_routine',
            }.contains(plan)) {
          throw const CampusActionError("Select a valid focus for the new session", "请选择有效的换季重心");
        }
        run
          ..currentSeasonPlan = plan
          ..chosenSeasonPlans.add(plan);
      default:
        throw const CampusActionError("Unknown campus action", "未知的校园操作");
    }
    if (!demo) {
      CampusMetaHandler(catalog).finishAction(
        save, run, awardInWeeklyRecap: _weeklyRewardActions.contains(action),
      );
    }
    return save;
  }

}
