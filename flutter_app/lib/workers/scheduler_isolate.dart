import 'dart:isolate';

import '../domain/engine/game_engine.dart';
import '../domain/engine/campus_fallback_policy.dart';
import '../domain/engine/campus_gameplay_models.dart';
import '../domain/engine/campus_task_board.dart';
import '../domain/models/campus_spark_context.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';

/// Scheduler output includes transient action data separately from the save.
class SchedulerResult {
  const SchedulerResult(
      {required this.save,
      this.sparkContext,
      this.actionEnergyCost = 0,
      this.actionGain = 0,
      this.hitMilestones = const []});

  final GameSave save;
  final int actionEnergyCost;
  final int actionGain;
  final CampusSparkContext? sparkContext;
  final List<CampusFlowComboMilestoneResult> hitMilestones;
}

class SchedulerWorker {
  static Future<SchedulerResult> execute(
    GameCatalog catalog,
    GameSave state,
    GameAction action,
    Json args,
    int now, {
    CampusRun? campusDraft,
  }) =>
      Isolate.run(() {
        // Isolate.run transfers a snapshot. Never overwrite the play clock
        // on the dashboard's draft or the main isolate's committed save.
        if (campusDraft != null) {
          if (campusDraft.demo) {
            state.campusDemo = campusDraft;
          } else {
            const secondsKey = 'playSeconds';
            final committed = state.campus == null
                ? 0
                : CampusFallbackPolicy.counterOrZero(
                    state.campus!.roguelikeCounters,
                    secondsKey,
                  );
            final drafted = CampusFallbackPolicy.counterOrZero(
              campusDraft.roguelikeCounters,
              secondsKey,
            );
            if (committed > drafted) {
              campusDraft.roguelikeCounters[secondsKey] = committed;
            }
            state.campus = campusDraft;
          }
        }
        var metrics = emptyCampusActionMetrics;
        final save = GameEngine(catalog, now)
            .apply(state, action, args, (value) => metrics = value);
        final settlement = args['settlement'] as CampusActionSettlement?;
        return SchedulerResult(
          save: save,
          actionEnergyCost: metrics.actionEnergyCost,
          actionGain: metrics.actionGain,
          sparkContext: settlement?.performance?.sparkContext,
          hitMilestones: metrics.hitMilestones,
        );
      }, debugName: 'Scheduler');
}
