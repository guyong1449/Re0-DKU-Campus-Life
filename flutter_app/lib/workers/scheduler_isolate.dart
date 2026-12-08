import 'dart:isolate';

import '../domain/engine/campus_engine.dart';
import '../domain/engine/game_engine.dart';
import '../domain/models/campus_spark_context.dart';
import '../domain/models/game.dart';

/// Scheduler output includes transient action data separately from the save.
class SchedulerResult {
  const SchedulerResult(
      {required this.save,
      this.sparkContext,
      this.actionEnergyCost = 0,
      this.actionGain = 0});

  final GameSave save;
  final int actionEnergyCost;
  final int actionGain;
  final CampusSparkContext? sparkContext;
}

class SchedulerWorker {
  static Future<SchedulerResult> execute(
    GameCatalog catalog,
    GameSave state,
    GameAction action,
    Json args,
    int now,
  ) =>
      Isolate.run(() {
        var metrics = emptyCampusActionMetrics;
        final save = GameEngine(catalog, now)
            .apply(state, action, args, (value) => metrics = value);
        final settlement = args['settlement'] as CampusActionSettlement?;
        return SchedulerResult(
          save: save,
          actionEnergyCost: metrics.actionEnergyCost,
          actionGain: metrics.actionGain,
          sparkContext: settlement?.performance?.sparkContext,
        );
      }, debugName: 'Scheduler');
}
