import '../../events/event_registry.dart';
import '../../models/campus_action_error.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_gameplay.dart';
import '../campus_weekly_class.dart';
import '../campus_weekly_rewards.dart';

enum CampusPlayableTask { lessons, research, club, social, life, meal, work, rest;

  String get wireId => this == lessons ? 'class' : name;
}

String? _string(Object? value) => value is String ? value : null;

sealed class CampusActionCommand {
  const CampusActionCommand();

  static CampusActionCommand decode(Object? action, Json args) {
    final id = _string(args['taskId']);
    final week = args['week'];
    return switch (action) {
      'roguelikeDiscoverScene' => DiscoverCampusScene(
          _string(args['actionId']), _string(args['source']), _string(args['eventId']),
          _string(args['sceneKey']), week is int ? week : null,
        ),
      'roguelikeWeeklyClass' => SettleCampusClass(id, week is int ? week : null),
      'roguelikeAction' => SettleCampusAction(
          CampusPlayableTask.values.where((task) => task.wireId == id).firstOrNull,
          () => args['settlement'] as CampusActionSettlement? ??
              const CampusActionSettlement(),
        ),
      _ => throw const CampusActionError('Unknown campus action', '未知的校园操作'),
    };
  }
}

final class DiscoverCampusScene extends CampusActionCommand {
  const DiscoverCampusScene(this.actionId, this.source, this.eventId, this.key, this.week);
  final String? actionId, source, eventId, key;
  final int? week;
}

final class SettleCampusClass extends CampusActionCommand {
  const SettleCampusClass(this.taskId, this.week);
  final String? taskId;
  final int? week;
}

final class SettleCampusAction extends CampusActionCommand {
  const SettleCampusAction(this.task, this.settlement);
  final CampusPlayableTask? task;
  final CampusActionSettlement Function() settlement;
}

class CampusActionHandler {
  const CampusActionHandler(this.catalog);
  final GameCatalog catalog;

  /// True when the weekly boundary already synchronized the slot and rewards.
  bool apply(GameSave save, CampusRun run, CampusActionCommand command, {
    void Function(CampusActionMetrics)? onActionSettled,
  }) {
    switch (command) {
      case DiscoverCampusScene(:final actionId, :final source, :final eventId, :final key, :final week):
        final event = actionId != null && source != null
            ? selectApprovedCampusEvent(run, actionId, sceneSource: source) : null;
        if (event == null || event.id != eventId || key != event.sceneKeyFor(run) ||
            week != run.totalWeekPlayed || run.courseSelectionOpen) {
          throw const CampusActionError("The scene refreshed—please choose again", "场景已刷新，请重新选择");
        }
        recordApprovedCampusVisit(run, event, actionId!, key!);
      case SettleCampusClass(:final taskId, :final week):
        final buff = taskId != null ? CampusWeeklyClassEngine.choiceFor(taskId) : null;
        if (buff == null || week != run.totalWeekPlayed ||
            !CampusWeeklyClassEngine.needsClass(run)) {
          throw const CampusActionError("This week’s class is already done or unavailable", "该周课程已完成或不可用");
        }
        prepareWeeklyRewardTracking(run);
        final metrics = CampusWeeklyClassEngine.settle(run, buff)!;
        onActionSettled?.call(metrics);
        recordWeeklyBreakthroughs(run);
      case SettleCampusAction(:final task, :final settlement):
        if (run.enrolledCourseIds.isEmpty) {
          throw const CampusActionError("This save is not in the 24-week campus mode", "当前存档不是 24 周校园模式");
        }
        if (run.courseSelectionOpen) {
          throw const CampusActionError("Choose your courses for this session first", "请先选好本期课程");
        }
        if (task == null) {
          throw const CampusActionError("Select a valid action", "请选择有效行动");
        }
        ensureWeeklyExtraEventsScheduled(run);
        prepareWeeklyRewardTracking(run);
        final advance = CampusRoguelikeEngine.performAction(
          run,
          task.wireId,
          settlement: settlement(),
        );
        recordWeeklyBreakthroughs(run);
        onActionSettled?.call(advance.metrics);
        if (advance.weekSettled) {
          settleWeeklyRewards(save, run, catalog);
          save.syncActiveCampusSlot();
          return true;
        }
    }
    return false;
  }
}
