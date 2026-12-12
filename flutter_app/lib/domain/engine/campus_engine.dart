import '../models/campus_action_error.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_gameplay_models.dart';
import 'handlers/campus_action_handler.dart';
import 'handlers/campus_inventory_handler.dart';
import 'handlers/campus_lifecycle_handler.dart';
import 'handlers/campus_meta_handler.dart';
import 'handlers/campus_slot_handler.dart';
import 'handlers/campus_social_handler.dart';
import 'handlers/campus_task_board_handler.dart';

export 'campus_spark_engine.dart';
export 'campus_week_settlement.dart';

class CampusEngine {
  static const _weeklyRewardActions = {
    'roguelikeAction',
    'roguelikeWeeklyClass',
    'roguelikePurchase',
    'roguelikeUseItem',
    'roguelikeEquip',
  };

  static CampusRun _requireRun(GameSave save, bool demo) =>
      (demo ? save.campusDemo : save.campus) ??
      (throw const CampusActionError('No campus save is available', '没有可用的校园存档'));

  CampusEngine(this.catalog, this.now);
  final GameCatalog catalog;
  final int now;

  GameSave apply(
    GameSave save,
    Json args, {
    void Function(CampusActionMetrics)? onActionSettled,
  }) {
    final demo = args['demo'] == true;
    final action = args['action'];

    if (CampusSlotCommand.decode(action, args) case final slotCommand?) {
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
          save,
          run,
          CampusActionCommand.decode(action, args),
          onActionSettled: onActionSettled,
        )) {
          return save;
        }
      case 'editCampusProfile':
      case 'roguelikeCourses':
      case 'roguelikeEditCourses':
      case 'assignCampusCourseInstructor':
      case 'roguelikeExtendSprint':
      case 'roguelikeSelectPrimaryEnding':
        CampusLifecycleHandler.apply(
          save,
          run,
          CampusLifecycleCommand.decode(action, args),
          demo: demo,
        );
      case 'renameCampusContact':
      case 'customizeCampusContact':
      case 'resetCampusContact':
      case 'clearAllCampusContactCustomizations':
      case 'clearSelectedCampusContactCustomizations':
      case 'batchMapProfessors':
      case 'peerRelationship':
      case 'setRomancePartnerLimit':
      case 'relationships':
        CampusSocialHandler.apply(
          run,
          CampusSocialCommand.decode(action, args, demo: demo),
        );
      case 'ackCampusAchievements':
        CampusMetaHandler.acknowledge(run, CampusAcknowledgement.achievements);
      case 'ackWeekendShopPrompt':
        CampusMetaHandler.acknowledgeWeekendRecap(save, run, args['recap']);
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
      case 'roguelikeTaskBoardRefresh':
      case 'roguelikeTaskUnlock':
      case 'roguelikeSeasonPlan':
        ensureCampusRunPlayable(run);
        CampusTaskBoardHandler.apply(
          run,
          CampusTaskBoardCommand.decode(action, args)!,
        );
      default:
        throw const CampusActionError('Unknown campus action', '未知的校园操作');
    }

    if (!demo) {
      CampusMetaHandler(catalog).finishAction(
        save,
        run,
        awardInWeeklyRecap: _weeklyRewardActions.contains(action),
      );
    }
    return save;
  }
}
