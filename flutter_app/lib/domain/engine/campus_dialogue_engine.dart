import 'campus_approved_events.dart';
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
import 'campus_task_board.dart';
import 'campus_weekly_class.dart';
import 'campus_achievement_engine.dart';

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
  return run.socialNetwork[contact]?.familiarityPoints ??
      run.crushTargets[contact]?.familiarityPoints ??
      0;
}

List<({String stat, int current, int required, bool met})> choiceStatChecks(
  CampusRun run,
  DialogueChoice choice,
) => [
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
    required this.insightBoosted,
    required this.feedbackZh,
    required this.feedbackEn,
  });

  final DialogueRiskOutcome outcome;
  final double successChance;
  final bool insightBoosted;
  final String feedbackZh;
  final String feedbackEn;
}

double dialogueRiskSuccessChance(
  CampusRun run,
  DialogueChoice choice, {
  bool insightBoosted = false,
}) {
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
  var chance = choice.riskBaseChance + (coreValue - 50) * .005;
  if (run.energy >= 75) chance += .08;
  if (run.energy <= 25) chance -= .12;
  final supportNodeId = choice.riskSupportNodeId;
  if (supportNodeId != null &&
      (run.socialNetwork[supportNodeId]?.level ?? 0) >= 3) {
    chance += .08;
  }
  chance += ItemModifierPipeline.forRun(run).riskChanceBonus(stat);
  if (stat == 'social') {
    chance += AchievementBonusSnapshot.fromRun(run)
        .fraction(AchievementBonusKind.socialRisk);
  }
  if ((run.roguelikeCounters['tailwindRiskChecks'] ?? 0) > 0) chance += .15;
  if (stat == 'tech' && WeeklyClassBuff.practice.remaining(run) > 0) {
    chance += WeeklyClassBuff.labRiskBonus;
  }
  if ((stat == 'academic' || stat == 'tech') &&
      WeeklyClassBuff.ask.remaining(run) > 0) {
    chance += WeeklyClassBuff.facultyRiskBonus;
  }
  final baseline = chance.clamp(.15, .92);
  return (baseline + (insightBoosted ? CampusShopEngine.riskInsightBonus : 0))
      .clamp(.15, .92);
}

DialogueRiskResolution? resolveDialogueRisk(
  CampusRun run,
  DialogueChoice choice, {
  bool insightBoosted = false,
  Random? rng,
}) {
  if (!choice.isRisky) return null;
  final chance = dialogueRiskSuccessChance(
    run,
    choice,
    insightBoosted: insightBoosted,
  );
  final random = rng ?? Random(_stableChoiceSeed(run, choice.choiceId));
  final roll = random.nextDouble();
  var outcome = roll < chance
      ? DialogueRiskOutcome.success
      : roll < min(.98, chance + .18)
          ? DialogueRiskOutcome.nearMiss
          : DialogueRiskOutcome.miss;
  String? rescueText;
  final supportNodeId = choice.riskSupportNodeId;
  if (outcome == DialogueRiskOutcome.miss &&
      supportNodeId != null &&
      (run.socialNetwork[supportNodeId]?.level ?? 0) >= 3 &&
      (run.roguelikeCounters['networkRescueUsed:$supportNodeId'] ?? 0) == 0) {
    outcome = DialogueRiskOutcome.nearMiss;
    run.roguelikeCounters['networkRescueUsed:$supportNodeId'] = 1;
    rescueText = _networkRescueZh[supportNodeId];
  }
  return DialogueRiskResolution(
    outcome: outcome,
    successChance: chance,
    insightBoosted: insightBoosted,
    feedbackZh: rescueText ?? _riskFeedback(choice, outcome, chinese: true),
    feedbackEn: _riskFeedback(choice, outcome, chinese: false),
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

DialogueScene resolvePostAnimationDialogue(
  CampusRun run,
  String actionId, {
  String? sceneSource,
  bool forceIfOpportunity = false,
  bool suppressStoryMilestone = false,
  bool allowApproved = false,
  Random? rng,
  double sparkMultiplier = 1,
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
  if (allowApproved && !forceIfOpportunity) {
    final approved = selectApprovedCampusEvent(run, actionId, sceneSource: sceneSource);
    if (approved != null) {
      final authored = approved.dialogueFor(run);
      if (authored.choices.any((choice) => choiceMeetsStatRequirements(run, choice))) {
        return authored;
      }
    }
  }
  // A named weekly outing has its own scene and player choice; an unrelated
  // network milestone or IF route must not replace the activity just selected.
  if (actionId == 'life' && campusOutingChoice(source) != null) {
    recordCampusPlannerExtraApUse(run, actionId);
    return _regularScene(run, source);
  }
  final matchIds = campusIfActionMatchIds(actionId, sceneSource: source);
  final random =
      rng ?? Random(_stableChoiceSeed(run, 'dialogue:$actionId:$source'));
  recordCampusPlannerExtraApUse(run, actionId);

  final stage3Route = suppressStoryMilestone
      ? null
      : _eligibleStage3Route(run, actionId);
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
            ? 0.95
            : 0.85;
    if (forceIfOpportunity || random.nextDouble() < chance) {
      final progress = run.ifProgress[stage2Route.id] ?? IfRouteProgress();
      run.ifProgress[stage2Route.id] = IfRouteProgress(
        stage: 2,
        pityCount: progress.pityCount,
        declinedStage3: progress.declinedStage3,
      );
      _applyIfReward(run, stage2Route, 2, sparkMultiplier);
      return stage2Route.stage2SceneFor(run);
    }
  }

  final milestone = suppressStoryMilestone
      ? null
      : nextCampusNetworkMilestone(run);
  if (milestone != null) {
    final level =
        consumeCampusNetworkMilestone(run, milestone.nodeId, milestone.node);
    if (level != null) return _milestoneScene(milestone.nodeId, level);
  }

  final stage1Route = _eligibleStage1Route(run, actionId, matchIds, random);
  if (stage1Route != null) {
    final progress = run.ifProgress[stage1Route.id] ?? IfRouteProgress();
    final lowEnergyBoost = run.energy <= 25 &&
            const {'sloth', 'galaxy_railway', 'wrath'}.contains(stage1Route.id)
        ? 0.20
        : 0.0;
    final plannerBoost = campusPlannerIfBoost(run, stage1Route.id) ? 0.35 : 0.0;
    final affinity =
        ItemModifierPipeline.forRun(run).ifAffinityMultiplier(stage1Route.id);
    final chance = min(
      1.0,
      (0.50 + progress.pityCount * 0.18 + lowEnergyBoost + plannerBoost) *
          affinity,
    );
    if (forceIfOpportunity || random.nextDouble() < chance) {
      final ordinary = _regularScene(run, source);
      final hookScene = stage1Route.stage1SceneFor(run);
      return DialogueScene(
        sceneId: ordinary.sceneId,
        speakerNameZh: ordinary.speakerNameZh,
        speakerNameEn: ordinary.speakerNameEn,
        expressionTag: ordinary.expressionTag,
        linesZh: [...ordinary.linesZh, ...hookScene.linesZh],
        linesEn: [...ordinary.linesEn, ...hookScene.linesEn],
        choices: [
          ...ordinary.choices,
          ...hookScene.choices,
        ],
      );
    }
    run.ifProgress[stage1Route.id] = IfRouteProgress(
      stage: 0,
      pityCount: progress.pityCount + 1,
      declinedStage3: progress.declinedStage3,
    );
  }

  return _regularScene(run, source);
}

/// Fixed authored options still participate in the shared risk counters and
/// consume the same one-use risk buffs as ordinary dialogue.
void recordApprovedDialogueRisk(CampusRun run, DialogueChoice choice,
    DialogueRiskResolution risk, {required bool researchAction}) {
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
    counters.update('consecutiveNegativeEvents', (n) => n + 1, ifAbsent: () => 1);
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
  bool labMomentumConsumedByAction = false,
}) {
  if (scene.sceneId.startsWith('regular:')) {
    final actionId = scene.sceneId.substring('regular:'.length);
    recordCampusNetworkInteraction(
      run,
      actionId,
    );
    run.memories.add('roguelikeScene:$actionId');
  }
  final risk = choice.isRisky
      ? riskResolution ?? resolveDialogueRisk(run, choice)
      : null;
  if (risk != null && choice.riskStat == 'tech' && !labMomentumConsumedByAction) {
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
    if (riskMissed && entry.value > 0) continue;
    final currentValue = switch (entry.key) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'energy' => run.energy,
      _ => 0,
    };
    var baseDelta = riskSucceeded && entry.value > 0 && entry.key != 'energy'
        ? (entry.value * 1.5).round().clamp(6, 9).toInt()
        : entry.value;
    if (!choice.fixedEffects &&
        run.campaignWeeks == CampusRoguelikeEngine.sprintCampaignWeeks &&
        baseDelta > 0 &&
        entry.key != 'energy') {
      baseDelta = (baseDelta * 1.5).round();
    }
    final adjusted = baseDelta > 0 && !choice.fixedEffects
        ? pipeline.positiveStatGain(
            stat: entry.key,
            baseGain: baseDelta,
            currentValue: currentValue,
            energyBeforeAction: run.energy,
            traitId: run.traitId,
            currentSeasonPlan: run.currentSeasonPlan,
            isRegularSmallAction:
                !choice.isRisky && !choice.hasStatRequirements,
          )
        : baseDelta;
    final reward = CampusTaskBoardEngine.boostPositiveReward(
        run, entry.key, adjusted, sparkMultiplier,
        eligibleAtZero: baseDelta > 0);
    _addStat(run, entry.key, reward);
    if (entry.key == 'money' && reward > 0) run.totalMoneyEarned += reward;
  }

  if (!riskMissed && choice.energyRecovery > 0) {
    _addStat(run, 'energy', choice.energyRecovery);
  }

  if (choice.moneyDelta > 0 && !riskMissed) {
    final baseMoney =
        riskSucceeded ? (choice.moneyDelta * 1.5).round() : choice.moneyDelta;
    final baseGain = pipeline.moneyGain(
      baseGain: baseMoney,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    final gain = CampusTaskBoardEngine.boostPositiveReward(
        run, 'money', baseGain, sparkMultiplier);
    run
      ..money += gain
      ..totalMoneyEarned += gain;
  } else if (choice.moneyDelta < 0) {
    run.money -= dialogueChoiceMoneyCost(run, choice, pipeline: pipeline);
  }

  if (choice.contactDelta > 0 &&
      choice.requiredContactId != null &&
      !riskMissed) {
    _applyContactDelta(
      run,
      choice.requiredContactId!,
      scene.sceneId,
      CampusTaskBoardEngine.boostPositiveReward(run, 'affinity',
          choice.contactDelta + (riskSucceeded ? 2 : 0), sparkMultiplier),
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

  if (risk?.outcome == DialogueRiskOutcome.nearMiss) {
    run
      ..energy -= 5
      ..money -= min(20, max(0, run.money));
  } else if (riskMissed) {
    run.energy -= 3;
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
      _applyIfReward(run, route, 3, sparkMultiplier);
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
    if (progress.stage < 3) _applyIfReward(run, route, 3, sparkMultiplier);
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
    );
    run
      ..lockedIfRouteId = route.id
      ..enteredIfRouteId = route.id;
    return;
  }
  if (choice.choiceId.startsWith('if_stage2_hesitate:')) {
    return;
  }
  if (choice.choiceId.startsWith('if_stage2_follow:')) {
    run.roguelikeCounters.update(
      route.counterKey,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return;
  }
  if (choice.choiceId.startsWith('if_stage1_hook:') && progress.stage == 0) {
    run.ifProgress[route.id] = IfRouteProgress(stage: 1);
    _applyIfReward(run, route, 1, sparkMultiplier);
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
  if (run.totalWeekPlayed < _campaignWeek(run, 16)) return null;
  final lockedId = run.lockedIfRouteId;
  return _topEligibleIfRoute(run, (route) {
    final progress = run.ifProgress[route.id];
    return progress != null &&
        progress.stage == 2 &&
        !progress.declinedStage3 &&
        (lockedId == null || lockedId == route.id) &&
        route.stage3Condition(run, actionId);
  });
}

CampusIfRoute? _eligibleStage2Route(
  CampusRun run,
  String actionId,
  Set<String> matchIds,
) {
  if (run.totalWeekPlayed < _campaignWeek(run, 8)) return null;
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
  if (run.totalWeekPlayed < _campaignWeek(run, 3) ||
      run.totalWeekPlayed > _campaignWeek(run, 16)) {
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
    for (final route in pool)
      max(1, 1 + ifRouteProgressScore(run, route) * 2),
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
          labelEn: actionId.startsWith('fieldTrip') ? 'Head back to the meeting point' : 'Call it a day and head back early',
          statDeltas: const {'energy': 2},
          resultTextZh: actionId.startsWith('fieldTrip') ? '你先回集合点，在返程车上歇了一会儿。' : '你慢慢走回宿舍，给自己留了一点休息时间。',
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
    if (item?.unlockedChoiceTag == null) continue;
    itemChoices.add(DialogueChoice(
      choiceId: 'item:${item!.unlockedChoiceTag}:$actionId',
      labelZh: '【${item.nameZh}】试试专属联动',
      labelEn: '【${item.nameEn}】Use item link',
      requiredItemId: item.id,
      statDeltas: const {'tech': 1, 'social': 1},
      resultTextZh: '${item.nameZh} 让现场多出了一种新的解法。',
      resultTextEn: '${item.nameEn} opens another way through the moment.',
    ));
  }
  if (itemChoices.isEmpty) return template;
  return DialogueScene(
    sceneId: template.sceneId,
    speakerNameZh: template.speakerNameZh,
    speakerNameEn: template.speakerNameEn,
    expressionTag: template.expressionTag,
    linesZh: template.linesZh,
    linesEn: template.linesEn,
    choices: [...template.choices, ...itemChoices],
  );
}

DialogueScene _milestoneScene(String nodeId, int level) => DialogueScene(
      sceneId: 'network_milestone:$nodeId:$level',
      speakerNameZh: _networkName(nodeId),
      speakerNameEn: _networkNameEn(nodeId),
      expressionTag: 'bond_level_$level',
      linesZh: const ['不必多说，你们已经能接上对方的话了。'],
      linesEn: const ['You can pick up where the other person left off.'],
      choices: [
        DialogueChoice(
          choiceId: 'network_reply:$nodeId:$level',
          labelZh: '认真回应这份默契',
          labelEn: 'Answer that trust sincerely',
          requiredContactId: nodeId,
          contactDelta: 5,
          statDeltas: const {'social': 2},
          resultTextZh: '你们都记住了这次没有敷衍的回应。',
          resultTextEn: 'Neither of you forgets this honest response.',
        ),
        DialogueChoice(
          choiceId: 'network_keep:$nodeId:$level',
          labelZh: '把这件小事记在心里',
          labelEn: 'Keep this small moment in mind',
          resultTextZh: '不必说得太满，关系也已经向前走了。',
          resultTextEn:
              'Nothing needs overstating; the relationship has moved forward.',
        ),
      ],
    );

String _networkName(String id) => switch (id) {
      'roommate' => '室友 / 游戏搭子',
      'study_partner' => '同专业学习伙伴',
      'crush' => '心动对象',
      'senior' => '耀眼的学长 / 学姐',
      'rival' => '同届天花板 / 竞争者',
      'mentor_club' => '导师 / 助教与社团熟人',
      _ when id.startsWith('crush_') => '心动对象',
      _ => '校园熟人',
    };

String _networkNameEn(String id) => switch (id) {
      'roommate' => 'Roommate and gaming buddy',
      'study_partner' => 'Study partner',
      'crush' => 'Someone special',
      'senior' => 'Senior student',
      'rival' => 'Friendly rival',
      'mentor_club' => 'Mentor or club friend',
      _ when id.startsWith('crush_') => 'Someone special',
      _ => 'Campus friend',
    };

void _applyContactDelta(
  CampusRun run,
  String nodeId,
  String actionId,
  int points,
) {
  final node = run.socialNetwork[nodeId];
  if (node != null || campusNetworkTaskIds.containsKey(nodeId)) {
    final target = run.socialNetwork.putIfAbsent(nodeId, CampusNetworkNode.new);
    final previousLevel = target.level;
    target.addInteraction(actionId, points: points);
    scheduleCampusNetworkReferral(run, nodeId, previousLevel, target.level);
    return;
  }
  if (nodeId.startsWith('crush_')) {
    run.crushTargets
        .putIfAbsent(nodeId, CampusNetworkNode.new)
        .addInteraction(actionId, points: points);
  }
}

void _applyIfReward(CampusRun run, CampusIfRoute route, int stage,
    [double sparkMultiplier = 1]) {
  final reward = route.stageRewards[stage] ?? const <String, int>{};
  for (final entry in reward.entries) {
    final gain = CampusTaskBoardEngine.boostPositiveReward(
        run, entry.key, entry.value, sparkMultiplier);
    _addStat(run, entry.key, gain);
    if (entry.key == 'money' && gain > 0) {
      run.totalMoneyEarned += gain;
    }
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
      run.money += delta;
      break;
  }
}

String? _routeIdFromChoice(String choiceId) {
  final separator = choiceId.lastIndexOf(':');
  return separator < 0 ? null : choiceId.substring(separator + 1);
}

const _networkRescueZh = <String, String>{
  'roommate': '你话说到一半卡壳，他在桌子底下拿鞋尖轻碰了你一下，顺手把水杯推过来：“先喝口水，刚才那组数在我手机里。”',
  'study_partner': '他扫了眼你屏幕上的红字，没出声，凑过来眨了下眼，指尖敲在第四行漏掉的括号上，敲完就退回自己座位。',
  'crush': '手机轻轻震了一下，小窗里躺着整理好的备用讲稿和页码。对方压低声音：“顺手存了一份。”',
  'senior': '冷场刚冒头，他从后排举手接过话头，顺着你刚才卡住的半句把前提补齐，说完冲你抬了抬下巴。',
  'rival': '他盯着你那张歪掉的图皱了下眉，一句话没说，把白板笔抽过去改了两个坐标轴刻度，放回笔槽：“重跑一遍，能看了。”',
  'mentor_club': '台下开始交头接耳时，她走过来拍了拍你肩膀，自然接过话筒插了个昨晚排练的玩笑，趁大家笑那几秒帮你把下一页翻了出来。',
};
