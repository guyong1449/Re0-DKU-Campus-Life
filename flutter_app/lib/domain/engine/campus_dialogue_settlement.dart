part of 'campus_dialogue_engine.dart';

/// Fixed authored options still participate in the shared risk counters and
/// consume the same one-use risk buffs as ordinary dialogue.
void recordApprovedDialogueRisk(
    CampusRun run, DialogueChoice choice, DialogueRiskResolution risk,
    {required bool researchAction}) {
  if (!researchAction && choice.riskStat == 'tech') {
    WeeklyClassBuff.practice.consume(run);
  }
  final counters = run.roguelikeCounters;
  final counter = switch (risk.outcome) {
    DialogueRiskOutcome.success => 'riskSuccessCount',
    DialogueRiskOutcome.nearMiss => 'riskNearMissCount',
    DialogueRiskOutcome.miss => 'riskMissCount',
  };
  counters.update(counter, (n) => n + 1, ifAbsent: () => 1);
  if (risk.outcome == DialogueRiskOutcome.miss) {
    counters.update('consecutiveNegativeEvents', (n) => n + 1,
        ifAbsent: () => 1);
    counters['lastRiskMissWeek'] = run.totalWeekPlayed;
  } else if (risk.outcome == DialogueRiskOutcome.success) {
    counters['consecutiveNegativeEvents'] = 0;
  }
}

/// A named choice recipient is authored data (e.g. ask an offscreen friend).
/// Without one, the actor bound when the dialogue opened receives the reward.
typedef CampusChoiceAffinityTarget = ({
  String? sceneActorContactId,
  String? regularNetworkContactId,
  String? choiceContactId,
  bool isExplicitThirdParty,
});

String? _normalizeContactId(String? raw) {
  final trimmed = raw?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

String? _trackedRelationshipContactId(CampusRun run, String? raw) {
  final normalized = _normalizeContactId(raw);
  if (normalized == null) return null;
  final canonical = campusRelationshipContactId(run, normalized);
  return canonical != null && campusTracksContactAffinity(run, canonical)
      ? canonical
      : null;
}

bool campusChoiceSuppressesRegularNetworkInteraction(DialogueChoice choice) =>
    choice.choiceId.startsWith('outing_leave:');

/// Single-source-of-truth resolver unifying the event's primary cast member,
/// `regular:` network interaction target, and `choice.contactDelta` recipient.
CampusChoiceAffinityTarget campusResolveChoiceAffinityTarget(
  CampusRun run,
  DialogueScene scene,
  DialogueChoice choice, {
  String? actorId,
}) {
  final rawActorId =
      _normalizeContactId(actorId) ?? _normalizeContactId(scene.contactId);
  final sceneActorContactId = _trackedRelationshipContactId(run, rawActorId);

  String? regularNetworkContactId;
  final isRegularScene = scene.sceneId.startsWith('regular:');
  if (isRegularScene && !campusChoiceSuppressesRegularNetworkInteraction(choice)) {
    final regularActionId = scene.sceneId.substring('regular:'.length);
    final hasUntrackedActor =
        rawActorId != null && sceneActorContactId == null;
    if (!hasUntrackedActor) {
      final candidate = campusNetworkContactForAction(
        run,
        regularActionId,
        contactId: sceneActorContactId,
      );
      regularNetworkContactId =
          candidate != null && campusTracksContactAffinity(run, candidate)
              ? candidate
              : null;
    }
  }

  final rawRequiredId = _normalizeContactId(choice.requiredContactId);
  final explicitChoiceContactId = rawRequiredId == 'crush' &&
          sceneActorContactId != null &&
          (run.crushIds.contains(sceneActorContactId) ||
              CampusClassmateRoster.crushSlots.contains(sceneActorContactId))
      ? sceneActorContactId
      : _trackedRelationshipContactId(run, rawRequiredId);
  final effectiveSceneContactId =
      sceneActorContactId ?? regularNetworkContactId;
  final choiceContactId = rawRequiredId != null
      ? explicitChoiceContactId
      : effectiveSceneContactId;
  final isExplicitThirdParty = rawRequiredId != null &&
      explicitChoiceContactId != null &&
      effectiveSceneContactId != null &&
      explicitChoiceContactId != effectiveSceneContactId;

  return (
    sceneActorContactId: sceneActorContactId,
    regularNetworkContactId: regularNetworkContactId,
    choiceContactId: choiceContactId,
    isExplicitThirdParty: isExplicitThirdParty,
  );
}

/// Applies a tracked contact affinity delta through the canonical dialogue
/// contact ledger (handling crush tracking and referral scheduling).
void applyCampusDialogueChoiceAffinity(
  CampusRun run,
  String nodeId,
  String actionId,
  int points,
) {
  _applyContactDelta(run, nodeId, actionId, points);
}

String? campusDialogueAffinityTarget(CampusRun run, DialogueScene scene,
    DialogueChoice choice, {String? actorId}) {
  final id = campusResolveChoiceAffinityTarget(
      run, scene, choice, actorId: actorId).choiceContactId;
  return id;
}

int campusDialogueAffinityBase(DialogueScene scene, DialogueChoice choice,
    {required bool riskSucceeded}) {
  if (campusEventRegistry.byId[scene.sceneId]?.usesFixedStorySettlement ?? false) {
    return choice.contactDelta;
  }
  return choice.contactDelta +
      (riskSucceeded ? CampusBalanceConfig.riskSuccessAffinityBonus : 0);
}

/// Single domain resolver for whether a dialogue choice settles only its own
/// authored effects rather than stacking base action payouts, Spark rolls,
/// task-card completions, and action drops.
bool campusChoiceUsesChoiceOnlyRewards({
  required String? actionId,
  required DialogueScene scene,
  required DialogueChoice choice,
}) =>
    CampusActionRules.usesChoiceOnlyRewards(
      actionId: actionId,
      storyChoiceOnlyRewards:
          campusExtraEventsById[scene.sceneId]?.choiceOnlyRewards ?? false,
      choice: choice,
    );

/// Returns cash reserved for pending meal and IF stage charges when clamping
/// negative risk penalties.
int campusDialogueReservedPenaltyMoney({
  required int reservedMealMoney,
  required int stageCost,
  required bool riskMissed,
}) =>
    reservedMealMoney + (riskMissed ? 0 : stageCost);

/// Clamps a negative cash penalty so it never eats into cash already reserved
/// for a pending meal or IF stage cost.
int campusDialoguePenaltyMoneyDelta({
  required int currentMoney,
  required int reservedMoney,
  required int penaltyDelta,
}) =>
    penaltyDelta >= 0
        ? penaltyDelta
        : max(penaltyDelta, min(0, reservedMoney - currentMoney));

/// Shared risk-outcome penalty deltas for non-approved dialogue choices.
/// Used by both [applyDialogueChoice] and [CampusStatPreviewEngine.previewChoice]
/// so settlement and preview stay in lockstep.
({int energyDelta, int moneyDelta}) campusDialogueRiskOutcomePenalties({
  required DialogueRiskOutcome outcome,
  required bool authoredAnchor,
  required int currentMoney,
  required int reservedMoney,
}) {
  if (authoredAnchor) return (energyDelta: 0, moneyDelta: 0);
  return switch (outcome) {
    DialogueRiskOutcome.nearMiss => (
        energyDelta: CampusBalanceConfig.riskNearMissEnergyPenalty,
        moneyDelta: campusDialoguePenaltyMoneyDelta(
          currentMoney: currentMoney,
          reservedMoney: reservedMoney,
          penaltyDelta: CampusBalanceConfig.riskNearMissMoneyPenalty,
        ),
      ),
    DialogueRiskOutcome.miss => (
        energyDelta: CampusBalanceConfig.riskMissEnergyPenalty,
        moneyDelta: 0,
      ),
    DialogueRiskOutcome.success => (energyDelta: 0, moneyDelta: 0),
  };
}

int applyDialogueChoice(
  CampusRun run,
  DialogueScene scene,
  DialogueChoice choice, {
  DialogueRiskResolution? riskResolution,
  double sparkMultiplier = 1,
  CampusSparkContext? sparkContext,
  bool labMomentumConsumedByAction = false,
  String? targetContactId,
  int reservedMealMoney = 0,
}) {
  if (!dialogueChoiceCanReceivePaidItem(run, choice)) {
    throw StateError(
      'Inventory cannot receive the item for choice "${choice.choiceId}"',
    );
  }
  final pipeline = ItemModifierPipeline.forRun(run);
  final moneyCost = dialogueChoiceMoneyCost(run, choice, pipeline: pipeline);
  final stageCost = dialogueChoiceIfStageMoneyCost(run, choice);
  final requiredCash = moneyCost + stageCost;
  if (requiredCash + reservedMealMoney > run.money) {
    throw StateError(
      'Unaffordable choice "${choice.choiceId}": cost=${requiredCash + reservedMealMoney} > money=${run.money}',
    );
  }
  final affinityTarget = campusResolveChoiceAffinityTarget(
    run,
    scene,
    choice,
    actorId: targetContactId,
  );
  final risk = choice.isRisky
      ? riskResolution ??
          resolveDialogueRisk(
            run,
            choice,
            sceneActorContactId: affinityTarget.sceneActorContactId,
          )
      : null;
  final riskMissed = risk?.outcome == DialogueRiskOutcome.miss;
  final riskSucceeded = risk?.outcome == DialogueRiskOutcome.success;
  if (scene.sceneId.startsWith('regular:')) {
    final actionId = scene.sceneId.substring('regular:'.length);
    if (!riskMissed &&
        !campusChoiceSuppressesRegularNetworkInteraction(choice) &&
        affinityTarget.regularNetworkContactId != null) {
      recordCampusNetworkInteraction(
        run,
        actionId,
        contactId: affinityTarget.regularNetworkContactId,
      );
    }
    run.addMemory('roguelikeScene:$actionId');
  }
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
    if (tag == 'mem:started_stream') {
      if (campusIsGalaxyListenerLocked(run)) continue;
      run.addMemory(tag);
      campusLockIfVariant(run, 'galaxy_railway', 'galaxy_stream');
      continue;
    }
    if (tag == 'mem:listened_stream') {
      if (campusIsGalaxyStreamerLocked(run)) continue;
      run.addMemory(tag);
      campusLockIfVariant(run, 'galaxy_railway', 'galaxy_listener');
      continue;
    }
    run.addMemory(tag);
  }
  final romanticTargetId =
      affinityTarget.choiceContactId ?? affinityTarget.sceneActorContactId;
  if (romanticTargetId != null && tags.contains('mem:romantic_choice')) {
    final targetedTag = 'mem:romantic_choice:$romanticTargetId';
    run.addMemory(targetedTag);
  }
  _applyR101RewindState(run, choice);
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

  for (final entry in choice.statDeltas.entries) {
    if (entry.key == 'money') {
      CampusFallbackPolicy.failMissingConfig(
        'dialogue.statDeltas',
        'Use moneyDelta instead of statDeltas["money"] on choice "${choice.choiceId}".',
      );
    }
    if (riskMissed && entry.value > 0) continue;
    final gain = dialogueChoiceStatGain(run, choice, entry.key, entry.value,
        riskSucceeded: riskSucceeded, pipeline: pipeline);
    final reward = CampusSparkEngine.boostPositiveReward(
        run, entry.key, gain.adjusted, sparkMultiplier,
        eligibleAtZero: gain.base > 0, sparkContext: sparkContext);
    _addStat(run, entry.key, reward);
  }

  var appliedChoiceRecovery = 0;
  if (!riskMissed && choice.energyRecovery > 0) {
    final energyBeforeRecovery = run.energy;
    _addStat(run, 'energy', choice.energyRecovery);
    appliedChoiceRecovery = max(0, run.energy - energyBeforeRecovery);
  }

  if (choice.moneyDelta > 0 && !riskMissed) {
    final baseGain = dialogueChoiceMoneyGain(run, choice,
        riskSucceeded: riskSucceeded, pipeline: pipeline);
    final boostedGain = CampusSparkEngine.boostPositiveReward(
        run, 'money', baseGain, sparkMultiplier, sparkContext: sparkContext);
    final gain = AchievementBonusSnapshot.enhancedPayout(
      run,
      boostedGain,
      source: 'work:money',
    );
    CampusActionRules.applyMoneyDelta(run, gain);
  } else if (moneyCost > 0) {
    CampusActionRules.applyMoneyDelta(
      run,
      -moneyCost,
      countAsEarned: false,
    );
  }

  // The confirmed meal charge is applied after the story outcome.
  final reservedMoney = campusDialogueReservedPenaltyMoney(
    reservedMealMoney: reservedMealMoney,
    stageCost: stageCost,
    riskMissed: riskMissed,
  );

  if (riskMissed) {
    for (final entry in choice.riskMissDeltas.entries) {
      final value = entry.key == 'money' && entry.value < 0
          ? campusDialoguePenaltyMoneyDelta(
              currentMoney: run.money,
              reservedMoney: reservedMoney,
              penaltyDelta: entry.value,
            )
          : entry.value;
      _addStat(run, entry.key, value);
    }
  }

  final authoredAnchor = (campusEventRegistry.byId[scene.sceneId]?.usesFixedStorySettlement ?? false);
  final resolvedContactId = affinityTarget.choiceContactId;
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
               campusDialogueAffinityBase(scene, choice,
                   riskSucceeded: riskSucceeded),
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

  if (risk != null) {
    final riskPenalties = campusDialogueRiskOutcomePenalties(
      outcome: risk.outcome,
      authoredAnchor: authoredAnchor,
      currentMoney: run.money,
      reservedMoney: reservedMoney,
    );
    if (riskPenalties.energyDelta != 0) {
      _addStat(run, 'energy', riskPenalties.energyDelta);
    }
    if (riskPenalties.moneyDelta != 0) {
      CampusActionRules.applyMoneyDelta(
        run,
        riskPenalties.moneyDelta,
        countAsEarned: false,
      );
    }
    if (riskMissed) {
      run.roguelikeCounters['lastRiskMissWeek'] = run.totalWeekPlayed;
    }
  }

  for (final offered in scene.choices) {
    if (offered.choiceId.startsWith('if_stage1_hook:') &&
        offered.choiceId != choice.choiceId) {
      final skippedId = offered.riskIfRouteId ??
          offered.advanceIfRouteId ??
          _routeIdFromChoice(offered.choiceId);
      if (skippedId != null) {
        final marker = 'ifSkipped:$skippedId:${run.totalWeekPlayed}';
        run.addMemory(marker);
      }
    }
  }

  final explicitRouteId = choice.riskIfRouteId ?? choice.advanceIfRouteId;
  final routeId = explicitRouteId ?? _routeIdFromChoice(choice.choiceId);
  final route = routeId == null ? null : campusIfRoutesById[routeId];
  if (route == null) {
    if (explicitRouteId != null) {
      CampusFallbackPolicy.failMissingConfig(
        'dialogue.ifRoute',
        'Unknown IF routeId "$explicitRouteId" on choice "${choice.choiceId}"',
      );
    }
    return appliedChoiceRecovery;
  }
  if (riskMissed) {
    final activeCounterKey = campusIfActiveCounterKey(run, route);
    run.roguelikeCounters.update(
      activeCounterKey,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return appliedChoiceRecovery;
  }
  final progress = run.ifProgress[route.id] ?? IfRouteProgress();

  if (choice.choiceId.startsWith('if_stage3_decline:')) {
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
      declinedStage3: true,
    );
    run.lockedIfRouteId = null;
    return appliedChoiceRecovery;
  }
  if (choice.choiceId.startsWith('if_stage3_enter:')) {
    if (progress.stage < 3) _applyIfReward(run, route, 3, sparkMultiplier, sparkContext);
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
    );
    final variant = campusResolveIfVariant(run, route.id);
    if (variant != null) {
      campusLockIfVariant(run, route.id, variant);
    }
    if (!run.enteredIfRouteIds.contains(route.id)) {
      run.enteredIfRouteIds.add(route.id);
    }
    run
      ..lockedIfRouteId = null
      ..enteredIfRouteId = route.id;
    return appliedChoiceRecovery;
  }
  if (choice.choiceId.startsWith('if_stage2_hesitate:')) {
    run.addMemory('ifSkippedStage2:${route.id}:${run.totalWeekPlayed}');
    return appliedChoiceRecovery;
  }
  if (choice.choiceId.startsWith('if_stage2_follow:')) {
    if (progress.stage < 2) {
      run.ifProgress[route.id] = IfRouteProgress(
        stage: 2,
        pityCount: progress.pityCount,
        declinedStage3: progress.declinedStage3,
      );
      _applyIfReward(run, route, 2, sparkMultiplier, sparkContext);
    }
    final activeCounterKey = campusIfActiveCounterKey(run, route);
    run.roguelikeCounters.update(
      activeCounterKey,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return appliedChoiceRecovery;
  }
  if (choice.choiceId.startsWith('if_stage1_hook:') &&
      progress.stage == 0 &&
      !campusHasConflictingIfRoute(run, route.id)) {
    run.ifProgress[route.id] = IfRouteProgress(stage: 1);
    final variant = campusResolveIfVariant(run, route.id);
    if (variant != null) {
      campusLockIfVariant(run, route.id, variant);
    }
    _applyIfReward(run, route, 1, sparkMultiplier, sparkContext);
  }
  return appliedChoiceRecovery;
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

