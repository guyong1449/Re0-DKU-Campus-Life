import '../models/campus_spark_context.dart';
import 'campus_approved_events.dart';
import 'campus_balance_config.dart';
import 'campus_copy_config.dart';
import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_catalog.dart';
import 'campus_dialogue_catalog.dart';
import 'campus_engine.dart';
import 'campus_if_catalog.dart';
import 'campus_item_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_shop_engine.dart';
import 'campus_weekly_class.dart';
import 'campus_achievement_engine.dart';
import 'campus_extra_events.dart' show isCampusAnchorExpansionScene;

enum DialogueRiskOutcome { success, nearMiss, miss }

int choiceStatValue(CampusRun run, String stat) => switch (stat) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'energy' => run.energy,
      'money' => run.money,
      _ => 0,
    };

int _choiceRequirementValue(CampusRun run, DialogueChoice choice, String stat) {
  if (stat != 'affinity') return choiceStatValue(run, stat);
  final contact = choice.requiredContactId ?? choice.riskSupportNodeId;
  return run.socialNetwork[contact == 'crush' ? run.activeCrushId : contact]?.familiarityPoints ??
      0;
}

List<({String stat, int current, int required, bool met})> choiceStatChecks(
  CampusRun run,
  DialogueChoice choice,
) =>
    [
      for (final entry in choice.requiredStats.entries)
        (
          stat: entry.key,
          current: _choiceRequirementValue(run, choice, entry.key),
          required: entry.value,
          met: _choiceRequirementValue(run, choice, entry.key) >= entry.value,
        ),
    ];

bool choiceMeetsStatRequirements(CampusRun run, DialogueChoice choice) =>
    choice.requiredStats.entries.every((entry) =>
        _choiceRequirementValue(run, choice, entry.key) >= entry.value);

class DialogueRiskResolution {
  const DialogueRiskResolution({
    required this.outcome,
    required this.successChance,
    required this.feedbackZh,
    required this.feedbackEn,
  });

  final DialogueRiskOutcome outcome;
  final double successChance;
  final String feedbackZh;
  final String feedbackEn;
}

double dialogueRiskSuccessChance(
  CampusRun run,
  DialogueChoice choice,
) {
  if (!choice.isRisky) return 1;
  final stat = choice.riskStat!;
  final coreValue = switch (stat) {
    'academic' => run.academic,
    'tech' => run.tech,
    'social' => run.social,
    'energy' => run.energy,
    // ¥10 per risk point, with ¥500 as the midpoint.
    'money' => (run.money ~/ 10).clamp(0, 100),
    _ => 50,
  };
  var chance = choice.riskBaseChance +
      (coreValue - CampusBalanceConfig.riskStatMidpoint) *
          CampusBalanceConfig.riskStatSlope;
  if (run.energy >= CampusBalanceConfig.riskHighEnergyThreshold) {
    chance += CampusBalanceConfig.riskHighEnergyBonus;
  }
  if (run.energy <= CampusBalanceConfig.riskLowEnergyThreshold) {
    chance += CampusBalanceConfig.riskLowEnergyPenalty;
  }
  final support = choice.riskSupportNodeId;
  final supportNodeId = support == 'crush' ? run.activeCrushId : support;
  if (supportNodeId != null &&
      (run.socialNetwork[supportNodeId]?.level ?? 0) >=
          CampusBalanceConfig.riskSupportMinLevel) {
    chance += CampusBalanceConfig.riskSupportLevelBonus;
  }
  chance += ItemModifierPipeline.forRun(run).riskChanceBonus(stat);
  if (stat == 'social') {
    chance += AchievementBonusSnapshot.fromRun(run)
        .fraction(AchievementBonusKind.socialRisk);
  }
  if ((run.roguelikeCounters['tailwindRiskChecks'] ?? 0) > 0) {
    chance += CampusBalanceConfig.tailwindRiskBonusPercent / 100;
  }
  if (stat == 'tech' && WeeklyClassBuff.practice.remaining(run) > 0) {
    chance += WeeklyClassBuff.labRiskBonus;
  }
  if ((stat == 'academic' || stat == 'tech') &&
      WeeklyClassBuff.ask.remaining(run) > 0) {
    chance += WeeklyClassBuff.facultyRiskBonus;
  }
  return chance.clamp(
    CampusBalanceConfig.riskChanceMin,
    CampusBalanceConfig.riskChanceMax,
  );
}

DialogueRiskResolution? resolveDialogueRisk(
  CampusRun run,
  DialogueChoice choice, {
  Random? rng,
}) {
  if (!choice.isRisky) return null;
  final chance = dialogueRiskSuccessChance(run, choice);
  final random = rng ?? Random(_stableChoiceSeed(run, choice.choiceId));
  final roll = random.nextDouble();
  var outcome = roll < chance
      ? DialogueRiskOutcome.success
      : roll < min(.98, chance + CampusBalanceConfig.riskNearMissBand)
          ? DialogueRiskOutcome.nearMiss
          : DialogueRiskOutcome.miss;
  String? rescueTextZh;
  String? rescueTextEn;
  final support = choice.riskSupportNodeId;
  final supportNodeId = support == 'crush' ? run.activeCrushId : support;
  if (outcome == DialogueRiskOutcome.miss &&
      supportNodeId != null &&
      (run.socialNetwork[supportNodeId]?.level ?? 0) >=
          CampusBalanceConfig.riskSupportMinLevel &&
      (run.roguelikeCounters['networkRescueUsed:$supportNodeId'] ?? 0) == 0) {
    outcome = DialogueRiskOutcome.nearMiss;
    run.roguelikeCounters['networkRescueUsed:$supportNodeId'] = 1;
    rescueTextZh = _networkRescueText(run, supportNodeId, chinese: true);
    rescueTextEn = _networkRescueText(run, supportNodeId, chinese: false);
  }
  return DialogueRiskResolution(
    outcome: outcome,
    successChance: chance,
    feedbackZh: rescueTextZh ?? _riskFeedback(choice, outcome, chinese: true),
    feedbackEn: rescueTextEn ?? _riskFeedback(choice, outcome, chinese: false),
  );
}

int dialogueChoiceMoneyCost(
  CampusRun run,
  DialogueChoice choice, {
  ItemModifierPipeline? pipeline,
}) {
  if (choice.moneyDelta >= 0) return 0;
  if (choice.fixedEffects) return -choice.moneyDelta;
  return (pipeline ?? ItemModifierPipeline.forRun(run)).socialCost(
    baseCost: -choice.moneyDelta,
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
  );
}

int _scaleDialogueGain(CampusRun run, int baseGain) {
  if (run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks) {
    return (baseGain * CampusBalanceConfig.sprintDialogueGainMultiplier).round();
  }
  if (CampusRoguelikeEngine.isSprintTransitionWeek(run)) {
    return max(
      1,
      (baseGain * CampusRoguelikeEngine.sprintTransitionGainMultiplier(run))
          .round(),
    );
  }
  return baseGain;
}

({int base, int adjusted}) dialogueChoiceStatGain(
  CampusRun run,
  DialogueChoice choice,
  String stat,
  int delta, {
  required bool riskSucceeded,
  required ItemModifierPipeline pipeline,
}) {
  if (choice.fixedEffects || delta <= 0) {
    return (base: delta, adjusted: delta);
  }
  var base = delta;
  if (stat != 'energy') {
    if (riskSucceeded) {
      base = (base * CampusBalanceConfig.riskSuccessGainMultiplier)
          .round()
          .clamp(CampusBalanceConfig.riskSuccessClampMin,
              CampusBalanceConfig.riskSuccessClampMax)
          .toInt();
    }
    base = _scaleDialogueGain(run, base);
  }
  final adjusted = pipeline.positiveStatGain(
    stat: stat,
    baseGain: base,
    currentValue: stat == 'money' ? 0 : choiceStatValue(run, stat),
    energyBeforeAction: run.energy,
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
    isRegularSmallAction: !choice.isRisky && !choice.hasStatRequirements,
  );
  return (base: base, adjusted: adjusted);
}

int dialogueChoiceMoneyGain(
  CampusRun run,
  DialogueChoice choice, {
  required bool riskSucceeded,
  required ItemModifierPipeline pipeline,
}) {
  if (choice.fixedEffects) return choice.moneyDelta;
  final base = riskSucceeded
      ? (choice.moneyDelta * CampusBalanceConfig.riskSuccessGainMultiplier)
          .round()
      : choice.moneyDelta;
  return pipeline.moneyGain(
    baseGain: _scaleDialogueGain(run, base),
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
  );
}

typedef CampusStoryEffect = void Function(
    CampusRun run, double spark, CampusSparkContext? sparkContext);

DialogueScene resolvePostAnimationDialogue(
  CampusRun run,
  String actionId, {
  String? sceneSource,
  bool forceIfOpportunity = false,
  bool suppressStoryMilestone = false,
  bool allowApproved = false,
  bool inlineStageOne = false,
  bool includeStageOne = true,
  void Function(CampusStoryEffect effect)? onStoryEffect,
  Random? rng,
  double sparkMultiplier = 1,
  CampusSparkContext? sparkContext,
}) {
  // Canonical action IDs select their own authored scene when no scene was
  // specified. An explicit unknown scene must still fail, not be substituted.
  final source = sceneSource ??
      switch (actionId) {
        'class' => 'gcc',
        'research' => 'lab',
        'social' => 'peerMeal',
        'meal' => 'noodlePickup',
        'club' => 'expo',
        'work' => 'fair',
        'life' => 'baySunset',
        _ => actionId,
      };
  // A named weekly outing has its own scene and player choice; an unrelated
  // network milestone or IF route must not replace the activity just selected.
  if (actionId == 'life' && campusOutingChoice(source) != null &&
      !inlineStageOne) {
    recordCampusPlannerExtraApUse(run, actionId);
    return _regularScene(run, source);
  }
  final matchIds = campusIfActionMatchIds(actionId, sceneSource: source);
  final random =
      rng ?? Random(_stableChoiceSeed(run, 'dialogue:$actionId:$source'));
  recordCampusPlannerExtraApUse(run, actionId);

  final stage3Route =
      suppressStoryMilestone ? null : _eligibleStage3Route(run, actionId);
  if (stage3Route != null) {
    return stage3Route.stage3SceneFor(
      run,
      showHintTag: run.endingHintsEnabled,
    );
  }

  final stage2Route = suppressStoryMilestone
      ? null
      : _eligibleStage2Route(run, actionId, matchIds);
  if (stage2Route != null) {
    final chance = campusPlannerIfBoost(run, stage2Route.id)
        ? 0.97
        : run.currentSeasonPlan == 'bored_of_routine'
            ? (campusSeasonPlanConfigs['bored_of_routine']
                    ?.activeIfStage2Chance ??
                0.95)
            : 0.85;
    if (forceIfOpportunity || random.nextDouble() < chance) {
      void advance(CampusRun draft, double spark, CampusSparkContext? context) {
        final progress = draft.ifProgress[stage2Route.id] ?? IfRouteProgress();
        if (progress.stage >= 2) return;
        draft.ifProgress[stage2Route.id] = IfRouteProgress(
          stage: 2,
          pityCount: progress.pityCount,
          declinedStage3: progress.declinedStage3,
        );
        _applyIfReward(draft, stage2Route, 2, spark, context);
      }
      if (onStoryEffect == null) {
        advance(run, sparkMultiplier, sparkContext);
      } else {
        onStoryEffect(advance);
      }
      return stage2Route.stage2SceneFor(run);
    }
  }

  final milestone = suppressStoryMilestone
      ? null
      : takeCampusNetworkMilestone(run,
          actionId: actionId, consume: onStoryEffect == null);
  if (milestone != null) {
    onStoryEffect?.call((draft, _, __) {
      draft.socialNetwork[milestone.nodeId]
          ?.pendingMilestoneLevels.remove(milestone.level);
    });
    return _milestoneScene(run, milestone.nodeId, milestone.level);
  }

  DialogueScene? approvedScene() {
    if (!allowApproved || forceIfOpportunity) return null;
    final event =
        selectApprovedCampusEvent(run, actionId, sceneSource: sceneSource);
    final scene = event?.dialogueFor(run);
    return scene != null &&
            scene.choices.any((choice) => choiceMeetsStatRequirements(run, choice))
        ? scene
        : null;
  }

  // Fixed authored events keep their authored option and settlement contract.
  if (inlineStageOne) {
    final approved = approvedScene();
    if (approved != null) return approved;
  }

  final stage1Route = !includeStageOne ||
          (suppressStoryMilestone && !inlineStageOne)
      ? null
      : _eligibleStage1Route(run, actionId, matchIds, random);
  if (stage1Route != null) {
    final progress = run.ifProgress[stage1Route.id] ?? IfRouteProgress();
    final lowEnergyBoost = run.energy <= 30 &&
            const {'sloth', 'galaxy_railway', 'wrath'}.contains(stage1Route.id)
        ? 0.20
        : 0.0;
    final plannerBoost = campusPlannerIfBoost(run, stage1Route.id) ? 0.35 : 0.0;
    final affinity =
        ItemModifierPipeline.forRun(run).ifAffinityMultiplier(stage1Route.id);
    final chance = min(
      1.0,
      (0.42 + progress.pityCount * 0.15 + lowEnergyBoost + plannerBoost) *
          affinity,
    );
    if (forceIfOpportunity || random.nextDouble() < chance) {
      final hook = stage1Route.stage1SceneFor(run);
      if (!inlineStageOne) return hook;
      final scene = _regularScene(run, source);
      return DialogueScene(
        sceneId: scene.sceneId,
        contactId: scene.contactId,
        speakerNameZh: scene.speakerNameZh,
        speakerNameEn: scene.speakerNameEn,
        expressionTag: scene.expressionTag,
        linesZh: scene.linesZh,
        linesEn: scene.linesEn,
        choices: [...scene.choices,
          ...hook.choices.where((choice) =>
              choice.choiceId.startsWith('if_stage1_hook:'))],
      );
    }
    void miss(CampusRun draft, double _, CampusSparkContext? __) {
      final current = draft.ifProgress[stage1Route.id] ?? IfRouteProgress();
      if (current.stage != 0) return;
      draft.ifProgress[stage1Route.id] = IfRouteProgress(
        stage: 0,
        pityCount: current.pityCount + 1,
        declinedStage3: current.declinedStage3,
      );
    }
    if (onStoryEffect == null) {
      miss(run, sparkMultiplier, sparkContext);
    } else {
      onStoryEffect(miss);
    }
  }

  return (inlineStageOne ? null : approvedScene()) ?? _regularScene(run, source);
}

/// Fixed authored options still participate in the shared risk counters and
/// consume the same one-use risk buffs as ordinary dialogue.
void recordApprovedDialogueRisk(
    CampusRun run, DialogueChoice choice, DialogueRiskResolution risk,
    {required bool researchAction}) {
  if (!researchAction && choice.riskStat == 'tech') {
    WeeklyClassBuff.practice.consume(run);
  }
  final counters = run.roguelikeCounters;
  if ((counters['tailwindRiskChecks'] ?? 0) > 0) {
    final remaining = counters['tailwindRiskChecks']! - 1;
    if (remaining == 0) {
      counters.remove('tailwindRiskChecks');
    } else {
      counters['tailwindRiskChecks'] = remaining;
    }
  }
  final counter = switch (risk.outcome) {
    DialogueRiskOutcome.success => 'riskSuccessCount',
    DialogueRiskOutcome.nearMiss => 'riskNearMissCount',
    DialogueRiskOutcome.miss => 'riskMissCount',
  };
  counters.update(counter, (n) => n + 1, ifAbsent: () => 1);
  if (risk.outcome == DialogueRiskOutcome.miss) {
    counters.update('consecutiveNegativeEvents', (n) => n + 1,
        ifAbsent: () => 1);
  } else if (risk.outcome == DialogueRiskOutcome.success) {
    counters['consecutiveNegativeEvents'] = 0;
  }
}

void applyDialogueChoice(
  CampusRun run,
  DialogueScene scene,
  DialogueChoice choice, {
  DialogueRiskResolution? riskResolution,
  double sparkMultiplier = 1,
  CampusSparkContext? sparkContext,
  bool labMomentumConsumedByAction = false,
  String? targetContactId,
}) {
  if (scene.sceneId.startsWith('regular:')) {
    final actionId = scene.sceneId.substring('regular:'.length);
    recordCampusNetworkInteraction(
      run,
      actionId,
      contactId: targetContactId,
    );
    run.memories.add('roguelikeScene:$actionId');
  }
  final risk = choice.isRisky
      ? riskResolution ?? resolveDialogueRisk(run, choice)
      : null;
  if (risk != null &&
      choice.riskStat == 'tech' &&
      !labMomentumConsumedByAction) {
    WeeklyClassBuff.practice.consume(run);
  }
  final tags = <String>{
    ...choice.storyTags,
    if (risk?.outcome == DialogueRiskOutcome.success)
      ...choice.riskSuccessStoryTags,
    if (risk?.outcome == DialogueRiskOutcome.nearMiss)
      ...choice.riskNearStoryTags,
    if (risk?.outcome == DialogueRiskOutcome.miss) ...choice.riskMissStoryTags,
  };
  for (final tag in tags) {
    if (!run.memories.contains(tag)) run.memories.add(tag);
  }
  if (targetContactId != null && tags.contains('mem:romantic_choice')) {
    final targetedTag = 'mem:romantic_choice:$targetContactId';
    if (!run.memories.contains(targetedTag)) run.memories.add(targetedTag);
  }
  _applyR101RewindState(run, choice);
  final consumeTailwind =
      choice.isRisky && (run.roguelikeCounters['tailwindRiskChecks'] ?? 0) > 0;
  final counterDeltas = <String, int>{...choice.counterDeltas};
  final outcomeCounterDeltas = switch (risk?.outcome) {
    DialogueRiskOutcome.success => choice.riskSuccessCounterDeltas,
    DialogueRiskOutcome.nearMiss => choice.riskNearCounterDeltas,
    DialogueRiskOutcome.miss => choice.riskMissCounterDeltas,
    null => const <String, int>{},
  };
  for (final entry in outcomeCounterDeltas.entries) {
    counterDeltas.update(
      entry.key,
      (value) => value + entry.value,
      ifAbsent: () => entry.value,
    );
  }
  for (final entry in counterDeltas.entries) {
    run.roguelikeCounters.update(
      entry.key,
      (value) => value + entry.value,
      ifAbsent: () => entry.value,
    );
  }
  if (consumeTailwind) {
    final remaining =
        max(0, (run.roguelikeCounters['tailwindRiskChecks'] ?? 0) - 1);
    if (remaining == 0) {
      run.roguelikeCounters.remove('tailwindRiskChecks');
    } else {
      run.roguelikeCounters['tailwindRiskChecks'] = remaining;
    }
  }
  final riskMissed = risk?.outcome == DialogueRiskOutcome.miss;
  final riskSucceeded = risk?.outcome == DialogueRiskOutcome.success;
  if (riskMissed || tags.any((tag) => tag.startsWith('regret:'))) {
    run.roguelikeCounters.update(
      'consecutiveNegativeEvents',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  } else if (riskSucceeded) {
    run.roguelikeCounters['consecutiveNegativeEvents'] = 0;
  }
  if (risk != null) {
    final counter = switch (risk.outcome) {
      DialogueRiskOutcome.success => 'riskSuccessCount',
      DialogueRiskOutcome.nearMiss => 'riskNearMissCount',
      DialogueRiskOutcome.miss => 'riskMissCount',
    };
    run.roguelikeCounters.update(
      counter,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }
  final pipeline = ItemModifierPipeline.forRun(run);
  for (final entry in choice.statDeltas.entries) {
    if (riskMissed && choice.riskMissDeltas.isNotEmpty) continue;
    if (riskMissed && entry.value > 0) continue;
    final gain = dialogueChoiceStatGain(run, choice, entry.key, entry.value,
        riskSucceeded: riskSucceeded, pipeline: pipeline);
    final reward = CampusSparkEngine.boostPositiveReward(
        run, entry.key, gain.adjusted, sparkMultiplier,
        eligibleAtZero: gain.base > 0, sparkContext: sparkContext);
    _addStat(run, entry.key, reward);
  }

  if (!riskMissed && choice.energyRecovery > 0) {
    _addStat(run, 'energy', choice.energyRecovery);
  }

  if (choice.moneyDelta > 0 && !riskMissed) {
    final baseGain = dialogueChoiceMoneyGain(run, choice,
        riskSucceeded: riskSucceeded, pipeline: pipeline);
    final gain = CampusSparkEngine.boostPositiveReward(
        run, 'money', baseGain, sparkMultiplier, sparkContext: sparkContext);
    CampusRoguelikeEngine.applyMoneyDelta(run, gain);
  } else if (choice.moneyDelta < 0) {
    CampusRoguelikeEngine.applyMoneyDelta(
      run,
      -dialogueChoiceMoneyCost(run, choice, pipeline: pipeline),
      countAsEarned: false,
    );
  }

  if (riskMissed) {
    for (final entry in choice.riskMissDeltas.entries) {
      _addStat(run, entry.key, entry.value);
    }
  }

  final authoredAnchor = isCampusAnchorExpansionScene(scene.sceneId);
  final resolvedContactId = choice.requiredContactId ?? scene.contactId;
  if (choice.contactDelta > 0 && resolvedContactId != null && !riskMissed) {
    _applyContactDelta(
      run,
      resolvedContactId,
      scene.sceneId,
      authoredAnchor
          ? choice.contactDelta
          : CampusSparkEngine.boostPositiveReward(
              run,
              'affinity',
              choice.contactDelta +
                  (riskSucceeded
                      ? CampusBalanceConfig.riskSuccessAffinityBonus
                      : 0),
              sparkMultiplier, sparkContext: sparkContext),
    );
  }
  if (choice.grantItemId case final itemId? when !riskMissed) {
    final daily = campusDailyItemSources[choice.choiceId];
    if (daily == null) {
      CampusShopEngine.grantItem(run, itemId);
    } else if (daily.itemId == itemId &&
        campusCanClaimDailyDrop(run, itemId) &&
        CampusShopEngine.grantItem(run, itemId)) {
      run.roguelikeCounters[campusDailyDropKey(run, itemId)] =
          run.totalWeekPlayed;
    }
  }

  if (!authoredAnchor && risk?.outcome == DialogueRiskOutcome.nearMiss) {
    run.energy += CampusBalanceConfig.riskNearMissEnergyPenalty;
    CampusRoguelikeEngine.applyMoneyDelta(
      run,
      CampusBalanceConfig.riskNearMissMoneyPenalty,
      countAsEarned: false,
    );
  } else if (riskMissed) {
    if (!authoredAnchor) {
      run.energy += CampusBalanceConfig.riskMissEnergyPenalty;
    }
    run.roguelikeCounters['lastRiskMissWeek'] = run.totalWeekPlayed;
  }

  for (final offered in scene.choices) {
    if (offered.choiceId.startsWith('if_stage1_hook:') &&
        offered.choiceId != choice.choiceId) {
      final skippedId = _routeIdFromChoice(offered.choiceId);
      if (skippedId != null) {
        final marker = 'ifSkipped:$skippedId:${run.totalWeekPlayed}';
        if (!run.memories.contains(marker)) run.memories.add(marker);
      }
    }
  }

  final routeId = choice.riskIfRouteId ??
      choice.advanceIfRouteId ??
      _routeIdFromChoice(choice.choiceId);
  final route = routeId == null ? null : campusIfRoutesById[routeId];
  if (route == null) return;
  if (riskMissed) {
    run.roguelikeCounters.update(
      route.counterKey,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return;
  }
  final progress = run.ifProgress[route.id] ?? IfRouteProgress();

  if (choice.choiceId.startsWith('if_stage3_decline:')) {
    if (progress.stage < 3 || !progress.declinedStage3) {
      _applyIfReward(run, route, 3, sparkMultiplier, sparkContext);
    }
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
      declinedStage3: true,
    );
    run.lockedIfRouteId = null;
    return;
  }
  if (choice.choiceId.startsWith('if_stage3_enter:')) {
    if (progress.stage < 3) _applyIfReward(run, route, 3, sparkMultiplier, sparkContext);
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
    );
    if (!run.enteredIfRouteIds.contains(route.id)) {
      run.enteredIfRouteIds.add(route.id);
    }
    run
      ..lockedIfRouteId = null
      ..enteredIfRouteId = route.id;
    return;
  }
  if (choice.choiceId.startsWith('if_stage2_hesitate:') ||
      choice.choiceId.startsWith('if_stage2_follow:')) {
    if (progress.stage < 2) {
      run.ifProgress[route.id] = IfRouteProgress(
        stage: 2,
        pityCount: progress.pityCount,
        declinedStage3: progress.declinedStage3,
      );
      _applyIfReward(run, route, 2, sparkMultiplier, sparkContext);
    }
    if (choice.choiceId.startsWith('if_stage2_follow:')) {
      run.roguelikeCounters.update(
        route.counterKey,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return;
  }
  if (choice.choiceId.startsWith('if_stage1_hook:') && progress.stage == 0) {
    run.ifProgress[route.id] = IfRouteProgress(stage: 1);
    _applyIfReward(run, route, 1, sparkMultiplier, sparkContext);
  }
}

String _riskFeedback(
  DialogueChoice choice,
  DialogueRiskOutcome outcome, {
  required bool chinese,
}) {
  final preferred = switch ((outcome, chinese)) {
    (DialogueRiskOutcome.success, true) => choice.resultTextZh,
    (DialogueRiskOutcome.success, false) => choice.resultTextEn,
    (DialogueRiskOutcome.nearMiss, true) => choice.riskNearTextZh,
    (DialogueRiskOutcome.nearMiss, false) => choice.riskNearTextEn,
    (DialogueRiskOutcome.miss, true) => choice.riskMissTextZh,
    (DialogueRiskOutcome.miss, false) => choice.riskMissTextEn,
  };
  if (preferred?.trim().isNotEmpty == true) return preferred!.trim();
  throw StateError(
    'Missing risk feedback text for choice="${choice.choiceId}" '
    'outcome=$outcome chinese=$chinese',
  );
}

void _applyR101RewindState(CampusRun run, DialogueChoice choice) {
  if (choice.choiceId == 'canteen_microwave_rewind:a') {
    const regretEvents = {
      'regret:broken_partner': 'crisis_rainy_door',
      'regret:missed_call': 'crisis_midnight_call',
      'regret:drifted_apart': 'crisis_autumn_crossroad',
    };
    var pending = 0;
    for (final entry in regretEvents.entries) {
      if (!run.memories.contains(entry.key)) continue;
      run.memories.remove('extraEvent:${entry.value}');
      pending++;
    }
    run.roguelikeCounters
      ..['microwaveRewindWeek'] = run.totalWeekPlayed
      ..['rewindRevisitsPending'] = pending;
    run
      ..scheduledRandomEventWeek = -1
      ..scheduledRandomEventIds = [];
    return;
  }

  const repairedRegrets = {
    'crisis_rainy_door:c': 'regret:broken_partner',
    'crisis_midnight_call:c': 'regret:missed_call',
    'crisis_autumn_crossroad:c': 'regret:drifted_apart',
  };
  final regret = repairedRegrets[choice.choiceId];
  if (regret == null) return;
  run.memories.remove(regret);
  final pending = run.roguelikeCounters['rewindRevisitsPending'] ?? 0;
  run.roguelikeCounters['rewindRevisitsPending'] = max(0, pending - 1);
}

int _stableChoiceSeed(CampusRun run, String choiceId) {
  var choiceCode = 23;
  for (final unit in choiceId.codeUnits) {
    choiceCode = (choiceCode * 41 + unit) & 0x7fffffff;
  }
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  return (run.seed * 100003 +
          run.totalWeekPlayed * 1009 +
          slot * 97 +
          choiceCode) &
      0x7fffffff;
}

CampusIfRoute? _topEligibleIfRoute(
  CampusRun run,
  bool Function(CampusIfRoute route) isEligible,
) {
  final modifiers = ItemModifierPipeline.forRun(run);
  final candidates = [
    for (final (index, route) in campusIfRoutes.indexed)
      if (isEligible(route))
        (
          route: route,
          index: index,
          planner: campusPlannerIfBoost(run, route.id) ? 1 : 0,
          score: ifRouteProgressScore(run, route),
          affinity: modifiers.ifAffinityMultiplier(route.id),
        ),
  ];
  candidates.sort((a, b) {
    final planner = b.planner.compareTo(a.planner);
    if (planner != 0) return planner;
    final score = b.score.compareTo(a.score);
    if (score != 0) return score;
    final affinity = b.affinity.compareTo(a.affinity);
    return affinity != 0 ? affinity : a.index.compareTo(b.index);
  });
  return candidates.firstOrNull?.route;
}

CampusIfRoute? _eligibleStage3Route(CampusRun run, String actionId) {
  if (run.totalWeekPlayed < _campaignWeek(run, 14)) return null;
  return _topEligibleIfRoute(run, (route) {
    final progress = run.ifProgress[route.id];
    return progress != null &&
        progress.stage == 2 &&
        !progress.declinedStage3 &&
        !run.enteredIfRouteIds.contains(route.id) &&
        route.stage3Condition(run, actionId);
  });
}

CampusIfRoute? _eligibleStage2Route(
  CampusRun run,
  String actionId,
  Set<String> matchIds,
) {
  if (run.totalWeekPlayed < _campaignWeek(run, 6)) return null;
  return _topEligibleIfRoute(
    run,
    (route) =>
        run.ifProgress[route.id]?.stage == 1 &&
        route.taskIds.any(matchIds.contains) &&
        route.stage2Condition(run, actionId),
  );
}

CampusIfRoute? _eligibleStage1Route(
  CampusRun run,
  String actionId,
  Set<String> matchIds,
  Random random,
) {
  if (run.totalWeekPlayed < _campaignWeek(run, 2) ||
      run.totalWeekPlayed > _campaignWeek(run, 20)) {
    return null;
  }
  final candidates = <CampusIfRoute>[];
  for (final route in _plannerWeightedRoutes(run)) {
    final progress = run.ifProgress[route.id];
    if ((progress?.stage ?? 0) != 0 || !route.taskIds.any(matchIds.contains)) {
      continue;
    }
    if (run.memories.contains('ifSkipped:${route.id}:${run.totalWeekPlayed}')) {
      continue;
    }
    if (route.stage1Condition(run, actionId)) candidates.add(route);
  }
  if (candidates.isEmpty) return null;
  final boosted =
      candidates.where((route) => campusPlannerIfBoost(run, route.id)).toList();
  final pool = boosted.isNotEmpty ? boosted : candidates;
  if (pool.length == 1) return pool.first;
  final weights = [
    for (final route in pool) max(1, 1 + ifRouteProgressScore(run, route) * 2),
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var i = 0; i < pool.length; i++) {
    roll -= weights[i];
    if (roll < 0) return pool[i];
  }
  return pool.last;
}

Iterable<CampusIfRoute> _plannerWeightedRoutes(CampusRun run) sync* {
  for (final route in campusIfRoutes) {
    if (campusPlannerIfBoost(run, route.id)) yield route;
  }
  for (final route in campusIfRoutes) {
    if (!campusPlannerIfBoost(run, route.id)) yield route;
  }
}

int _campaignWeek(CampusRun run, int standardWeek) => run.campaignWeeks == 7
    ? max(1, (standardWeek * 7 / 24).ceil())
    : standardWeek;

bool _itemChoiceMatchesScene(String tag, String actionId, String category) =>
    switch (tag) {
      'ask_ai_to_review' || 'trace_the_citation' => category == 'academic',
      'run_large_model' ||
      'offline_ai_demo' =>
        actionId == 'lab' || actionId == 'offlineDemo' || actionId == 'hackTeam',
      'inspect_old_project' => category == 'academic' || actionId == 'hackTeam',
      'audit_cross_major_class' =>
        category == 'social' ||
            category == 'club' ||
            actionId == 'officeMap' ||
            actionId == 'dormCoop',
      'take_retro_photo' ||
      'shoot_campus_reel' =>
        category == 'social' || category == 'club' || category == 'life',
      'invite_to_show' ||
      'join_stream_chat' =>
        category == 'social' || category == 'club',
      'listen_before_answering' =>
        category == 'social' || category == 'club' || actionId == 'officeMap',
      'take_saturday_trip' =>
        category == 'social' || actionId == 'travel' || actionId == 'baySunset',
      _ => true,
    };

DialogueScene _regularScene(CampusRun run, String actionId) {
  final outingChoice = campusOutingChoice(actionId);
  if (outingChoice != null && campusRotatingOuting(actionId) != null) {
    final outing = campusRotatingOuting(actionId)!;
    return DialogueScene(
      sceneId: 'regular:$actionId',
      speakerNameZh: outing.title.$2,
      speakerNameEn: outing.title.$1,
      expressionTag: 'social',
      linesZh: [outing.detail.$2],
      linesEn: [outing.detail.$1],
      choices: [
        DialogueChoice(
          choiceId: 'outing_stay:$actionId',
          labelZh: outingChoice.label.$2,
          labelEn: outingChoice.label.$1,
          statDeltas: outingChoice.stats,
          moneyDelta: -outingChoice.cost,
          fixedEffects: true,
          resultTextZh: outingChoice.result.$2,
          resultTextEn: outingChoice.result.$1,
        ),
        DialogueChoice(
          choiceId: 'outing_leave:$actionId',
          fixedEffects: true,
          labelZh: actionId.startsWith('fieldTrip') ? '先回集合点' : '逛到这里，早点回去休息',
          labelEn: actionId.startsWith('fieldTrip')
              ? 'Head back to the meeting point'
              : 'Call it a day and head back early',
          statDeltas: const {'energy': 2},
          resultTextZh: actionId.startsWith('fieldTrip')
              ? '你先回集合点，在返程车上歇了一会儿。'
              : '你慢慢走回宿舍，给自己留了一点休息时间。',
          resultTextEn: actionId.startsWith('fieldTrip')
              ? 'You head back to the meeting point and get some rest on the bus.'
              : 'You take your time heading back to the dorm and get a little rest.',
        ),
      ],
    );
  }
  final template = campusRegularDialogueScene(actionId);
  if (template == null) {
    throw StateError(
      'Missing authored dialogue scene for "$actionId". '
      'Silent fallback dialogue is disabled.',
    );
  }
  final itemChoices = <DialogueChoice>[];
  for (final itemId in run.equippedItemIds) {
    final item = campusItemsById[itemId];
    final tag = item?.unlockedChoiceTag;
    if (tag == null) continue;
    if (!_itemChoiceMatchesScene(tag, actionId, template.expressionTag)) {
      continue;
    }
    final labelZh = item!.choiceLabelZh;
    final labelEn = item.choiceLabelEn;
    final resultZh = item.choiceResultZh;
    final resultEn = item.choiceResultEn;
    if (labelZh == null ||
        labelZh.isEmpty ||
        labelEn == null ||
        labelEn.isEmpty ||
        resultZh == null ||
        resultZh.isEmpty ||
        resultEn == null ||
        resultEn.isEmpty) {
      throw StateError(
        'Missing authored choice copy for item "${item.id}" '
        '(tag="${item.unlockedChoiceTag}"). Silent fallback copy is disabled.',
      );
    }
    itemChoices.add(DialogueChoice(
      choiceId: 'item:${item.unlockedChoiceTag}:$actionId',
      labelZh: labelZh,
      labelEn: labelEn,
      requiredItemId: item.id,
      statDeltas: const {'tech': 1, 'social': 1},
      resultTextZh: resultZh,
      resultTextEn: resultEn,
    ));
  }
  final resolvedContactId = switch (template.contactId) {
    'professor:@active' => () {
        final course = run.enrolledCourseIds.firstOrNull;
        final prof =
            course == null ? run.visitingProfessor : run.instructor(course);
        return 'professor:${prof.$2}';
      }(),
    final cid => cid,
  };
  final (speakerZh, speakerEn) = switch (resolvedContactId) {
    final cid? when CampusMilestoneCopyCatalog.roleForNode(cid) != null =>
      (_networkName(run, cid), _networkNameEn(run, cid)),
    final cid? when cid.startsWith('professor:') => () {
        final course = run.enrolledCourseIds.firstOrNull;
        final prof =
            course == null ? run.visitingProfessor : run.instructor(course);
        final display = run.contactDisplayName('professor:${prof.$2}', prof);
        return (display.$2, display.$1);
      }(),
    _ => (template.speakerNameZh, template.speakerNameEn),
  };
  return DialogueScene(
    sceneId: template.sceneId,
    contactId: resolvedContactId,
    speakerNameZh: speakerZh,
    speakerNameEn: speakerEn,
    expressionTag: template.expressionTag,
    linesZh: template.linesZh,
    linesEn: template.linesEn,
    choices: [...template.choices, ...itemChoices],
  );
}

DialogueScene _milestoneScene(CampusRun run, String nodeId, int level) {
  final copy = CampusMilestoneCopyCatalog.forNode(nodeId, level);
  return DialogueScene(
    sceneId: CampusMilestoneCopyCatalog.sceneId(nodeId, level),
    contactId: nodeId,
    speakerNameZh: _networkName(run, nodeId),
    speakerNameEn: _networkNameEn(run, nodeId),
    expressionTag: 'bond_level_$level',
    linesZh: [copy.setup.$2, copy.line.$2],
    linesEn: [copy.setup.$1, copy.line.$1],
    choices: [
      DialogueChoice(
        choiceId: 'network_reply:$nodeId:$level',
        labelZh: copy.reply.$2,
        labelEn: copy.reply.$1,
        requiredContactId: nodeId,
        contactDelta: 5,
        statDeltas: const {'social': 2},
        resultTextZh: copy.replyResult.$2,
        resultTextEn: copy.replyResult.$1,
      ),
      DialogueChoice(
        choiceId: 'network_keep:$nodeId:$level',
        labelZh: copy.keep.$2,
        labelEn: copy.keep.$1,
        resultTextZh: copy.keepResult.$2,
        resultTextEn: copy.keepResult.$1,
      ),
    ],
  );
}

String _networkDisplayName(CampusRun run, String id, {required bool chinese}) {
  final role = CampusMilestoneCopyCatalog.roleForNode(id) ?? id;
  final name = run.classmateName(id);
  final person = chinese ? name.$2 : name.$1;
  final label = switch (role) {
    'roommate' => chinese ? '室友' : 'Roommate',
    'study_partner' => chinese ? '学习搭子' : 'Study buddy',
    'crush' => chinese ? '心动对象' : 'Someone special',
    'senior' => chinese
        ? (run.classmateIsWoman('senior') == true ? '学姐' : '学长')
        : 'Senior',
    'rival' => chinese ? '科研搭子' : 'Research buddy',
    'mentor_club' => chinese ? '社团朋友' : 'Club friend',
    _ => null,
  };
  return label == null ? (chinese ? '校园朋友' : 'Campus friend') : '$label · $person';
}

String _networkName(CampusRun run, String id) =>
    _networkDisplayName(run, id, chinese: true);

String _networkNameEn(CampusRun run, String id) =>
    _networkDisplayName(run, id, chinese: false);

void _applyContactDelta(
  CampusRun run,
  String nodeId,
  String actionId,
  int points,
) {
  if (nodeId == 'crush' || CampusClassmateRoster.crushSlots.contains(nodeId)) {
    recordCampusCrushInteraction(run, nodeId, actionId, points);
    return;
  }
  final node = run.socialNetwork[nodeId];
  if (node != null ||
      campusNetworkTaskIds.containsKey(nodeId) ||
      campusPeers.containsKey(nodeId) ||
      nodeId.startsWith('professor:')) {
    final previousLevel = node?.level ?? 0;
    final target = recordCampusContactInteraction(
      run.socialNetwork,
      nodeId,
      actionId,
      points,
    );
    scheduleCampusNetworkReferral(run, nodeId, previousLevel, target.level);
    return;
  }
}

void _applyIfReward(CampusRun run, CampusIfRoute route, int stage,
    [double sparkMultiplier = 1, CampusSparkContext? sparkContext]) {
  final reward = route.stageRewards[stage] ?? const <String, int>{};
  for (final entry in reward.entries) {
    final gain = CampusSparkEngine.boostPositiveReward(
        run, entry.key, entry.value, sparkMultiplier, sparkContext: sparkContext);
    _addStat(run, entry.key, gain);
  }
}

void _addStat(CampusRun run, String stat, int delta) {
  switch (stat) {
    case 'academic':
      run.academic += delta;
      break;
    case 'tech':
      run.tech += delta;
      break;
    case 'social':
      run.social += delta;
      break;
    case 'energy':
      if (delta > 0) {
        final energyCap = CampusRoguelikeEngine.energyMaxForRun(run);
        run.energy = max(run.energy, min(energyCap, run.energy + delta));
      } else {
        run.energy += delta;
      }
      break;
    case 'money':
      CampusRoguelikeEngine.applyMoneyDelta(
        run,
        delta,
        countAsEarned: delta > 0,
      );
      break;
  }
}

String? _routeIdFromChoice(String choiceId) {
  final separator = choiceId.lastIndexOf(':');
  return separator < 0 ? null : choiceId.substring(separator + 1);
}

String? _networkRescueText(
  CampusRun run,
  String id, {
  required bool chinese,
}) {
  final normalized = CampusMilestoneCopyCatalog.roleForNode(id) ?? id;
  final name = run.classmateName(id);
  final zh = name.$2;
  final en = name.$1;
  if (chinese) {
    return switch (normalized) {
      'roommate' => '眼看要卡壳，$zh在旁边帮你补了一句，气氛一下缓了过来',
      'study_partner' => '$zh很快看出哪里出了岔子，低声提醒了你一句，及时改了过来',
      'crush' => '$zh正好在旁边搭了把手，局面很快定下来了',
      'senior' => '场面刚有点尴尬，$zh顺着你的话自然接了下去，帮你圆了回来',
      'rival' => '$zh扫了一眼直接点出了关键漏洞，省得你接着往下错',
      'mentor_club' => '现场有点乱时，$zh主动过来打了个圆场，流程顺利接上了',
      _ => null,
    };
  }
  return switch (normalized) {
    'roommate' =>
      'Just as things stall, $en jumps in with a quick assist and eases the tension',
    'study_partner' =>
      '$en spots the slip right away and quietly points it out in time',
    'crush' => '$en steps in with a timely hand and helps steady the moment',
    'senior' =>
      'As it gets awkward, $en picks up your thread smoothly and saves the moment',
    'rival' =>
      '$en glances over and points straight to the flaw before it gets worse',
    'mentor_club' =>
      'When things get messy, $en steps in to smooth it over and keep things moving',
    _ => null,
  };
}
