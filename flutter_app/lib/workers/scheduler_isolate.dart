import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../domain/engine/game_engine.dart';
import '../domain/engine/campus_fallback_policy.dart';
import '../domain/engine/campus_gameplay_models.dart';
import '../domain/engine/campus_spark_engine.dart';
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
  }) {
    if (!kIsWeb) {
      return Isolate.run(
        () => _apply(catalog, state, action, args, now, campusDraft),
        debugName: 'Scheduler',
      );
    }
    // Browsers run the engine on the UI thread. Make the same isolated
    // snapshot here so a rejected write cannot advance the visible run.
    return Future.sync(() => _apply(
          catalog,
          GameSave.fromJson(jsonDecode(jsonEncode(state.toJson())) as Json),
          action,
          _snapshotArgs(args),
          now,
          campusDraft == null
              ? null
              : CampusRun.fromJson(
                  jsonDecode(jsonEncode(campusDraft.toJson())) as Json),
        ));
  }

  static Json _snapshotArgs(Json args) {
    final settlement = args['settlement'] as CampusActionSettlement?;
    final performance = settlement?.performance;
    final spark = performance?.sparkContext;
    if (settlement == null || performance == null || spark == null) return args;
    // Rewards accumulate in a mutable ledger, published only after persistence.
    final ledger = CampusSparkContext(
      triggered: spark.triggered,
      chance: spark.chance,
      rawChance: spark.rawChance,
      breakdown: spark.breakdown,
    )..acceptSettlement(spark);
    return {
      ...args,
      'settlement': CampusActionSettlement(
        taskCardId: settlement.taskCardId,
        actionFlipped: settlement.actionFlipped,
        meal: settlement.meal,
        approvedChoiceApplied: settlement.approvedChoiceApplied,
        choiceOnlyRewards: settlement.choiceOnlyRewards,
        ifScene: settlement.ifScene,
        storyProgressOnly: settlement.storyProgressOnly,
        energyBeforeChoice: settlement.energyBeforeChoice,
        actionEnergyCost: settlement.actionEnergyCost,
        statsBeforeChoice: settlement.statsBeforeChoice,
        performance: RoguelikePerformanceResult(
          tier: performance.tier,
          exceptionalChance: performance.exceptionalChance,
          sparkMultiplier: performance.sparkMultiplier,
          sparkContext: ledger,
        ),
      )
    };
  }

  static SchedulerResult _apply(GameCatalog catalog, GameSave state,
      GameAction action, Json args, int now, CampusRun? campusDraft) {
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
  }
}
