import '../../models/campus_action_error.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_weekly_rewards.dart';

/// Decodes only the save-slot domain. The scheduler wire format is unchanged.
sealed class CampusSlotCommand {
  const CampusSlotCommand();

  static CampusSlotCommand? decode(Object? action, Json args) {
    switch (action) {
      case 'selectSlot':
        final slot = args['slotId'];
        if (slot is! String || !GameSave.isValidCampusSlotId(slot)) {
          throw const CampusActionError(
            'Select a valid save slot', '请选择有效的存档槽位',
          );
        }
        return SelectCampusSlot(slot);
      case 'saveAsNewSlot':
        final requested = args['slotId'];
        return CopyCampusSlot(
          args['sourceSlotId'] as String?,
          GameSave.isValidCampusSlotId(requested) ? requested as String : null,
          args['switchToNew'] == true,
        );
      case 'deleteSlot':
        return DeleteCampusSlot(args['slotId'] as String?);
      default:
        return null;
    }
  }
}

final class SelectCampusSlot extends CampusSlotCommand {
  const SelectCampusSlot(this.slotId);
  final String slotId;
}

final class CopyCampusSlot extends CampusSlotCommand {
  const CopyCampusSlot(this.source, this.target, this.switchToNew);
  final String? source;
  final String? target;
  final bool switchToNew;
}

final class DeleteCampusSlot extends CampusSlotCommand {
  const DeleteCampusSlot(this.slotId);
  final String? slotId;
}

class CampusSlotHandler {
  const CampusSlotHandler(this.catalog);
  final GameCatalog catalog;

  GameSave apply(GameSave save, CampusSlotCommand command) {
    switch (command) {
      case SelectCampusSlot(:final slotId):
        save.syncActiveCampusSlot();
        save.activeCampusSlot = slotId;
        save.campus = save.campusSlots[slotId];
        if (save.campus case final selected?) {
          syncAchievementState(save, selected, catalog);
        }
      case CopyCampusSlot(:final source, :final target, :final switchToNew):
        save.syncActiveCampusSlot();
        final sourceRun = source == null ? save.campus : save.campusSlots[source];
        if (sourceRun == null) {
          throw const CampusActionError(
            'There is no active save to copy.', '当前没有可另存的存档',
          );
        }
        final targetSlot = target ?? save.nextAvailableCampusSlotId();
        final cloned = CampusRun.fromJson(
          Map<String, dynamic>.from(sourceRun.toJson()),
        );
        save.campusSlots[targetSlot] = cloned;
        if (switchToNew) {
          save.activeCampusSlot = targetSlot;
          save.campus = cloned;
        }
      case DeleteCampusSlot(:final slotId):
        final slot = slotId ?? save.activeCampusSlot;
        if (!GameSave.isValidCampusSlotId(slot)) {
          throw const CampusActionError(
            'Select a valid save slot', '请选择有效的存档槽位',
          );
        }
        save.syncActiveCampusSlot();
        save.campusSlots.remove(slot);
        if (save.activeCampusSlot == slot) {
          save.campus = null;
        }
    }
    return save;
  }
}
