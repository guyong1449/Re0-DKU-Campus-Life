part of 'campus_dialogue_engine.dart';

enum DialogueRiskOutcome { success, nearMiss, miss }

int choiceStatValue(CampusRun run, String stat) => switch (stat) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'energy' => run.energy,
      'money' => run.money,
      _ => CampusFallbackPolicy.failMissingConfig(
          'dialogue.choiceStat',
          'Unknown choice stat "$stat"',
        ),
    };

String? _resolveChoiceContactId(
  CampusRun run,
  String? rawContact, {
  String? sceneActorContactId,
}) {
  final trimmed = rawContact?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  final actor = sceneActorContactId?.trim();
  if (trimmed == 'crush' &&
      actor != null &&
      actor.isNotEmpty &&
      (run.crushIds.contains(actor) ||
          CampusClassmateRoster.crushSlots.contains(actor))) {
    return actor;
  }
  return campusRelationshipContactId(run, trimmed);
}

int _choiceRequirementValue(
  CampusRun run,
  DialogueChoice choice,
  String stat, {
  String? sceneActorContactId,
}) {
  if (stat != 'affinity') return choiceStatValue(run, stat);
  final rawContact =
      (choice.requiredContactId ?? choice.riskSupportNodeId)?.trim();
  final canonical = rawContact == null || rawContact.isEmpty
      ? null
      : _resolveChoiceContactId(run, rawContact, sceneActorContactId: sceneActorContactId);
  if (canonical == null || !campusTracksContactAffinity(run, canonical)) {
    CampusFallbackPolicy.failMissingConfig(
      'dialogue.choiceContact',
      'Invalid affinity contact "$rawContact" on choice "${choice.choiceId}"',
    );
  }
  return run.socialNetwork[canonical]?.familiarityPoints ??
      0;
}

Map<String, int> _effectiveRequiredStats(
  CampusRun run,
  DialogueChoice choice, {
  int? requiredMoney,
}) {
  final moneyCost = requiredMoney ?? dialogueChoiceRequiredCash(run, choice);
  if (moneyCost <= 0) return choice.requiredStats;
  final existing = choice.requiredStats['money'] ?? 0;
  if (existing >= moneyCost) return choice.requiredStats;
  return {
    ...choice.requiredStats,
    'money': moneyCost,
  };
}

List<({String stat, int current, int required, bool met})> choiceStatChecks(
  CampusRun run,
  DialogueChoice choice, {
  String? sceneActorContactId,
  int? requiredMoney,
}) =>
    [
      for (final entry
          in _effectiveRequiredStats(run, choice, requiredMoney: requiredMoney).entries)
        (
          stat: entry.key,
          current: _choiceRequirementValue(run, choice, entry.key, sceneActorContactId: sceneActorContactId),
          required: entry.value,
          met: _choiceRequirementValue(run, choice, entry.key, sceneActorContactId: sceneActorContactId) >= entry.value,
        ),
    ];

bool choiceMeetsStatRequirements(
  CampusRun run,
  DialogueChoice choice, {
  String? sceneActorContactId,
}) =>
    _effectiveRequiredStats(run, choice).entries.every((entry) =>
        _choiceRequirementValue(run, choice, entry.key, sceneActorContactId: sceneActorContactId) >= entry.value);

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
  DialogueChoice choice, {
  String? sceneActorContactId,
}) {
  if (!choice.isRisky) return 1;
  final stat = choice.riskStat!;
  final coreValue = switch (stat) {
    'academic' => run.academic,
    'tech' => run.tech,
    'social' => run.social,
    'energy' => run.energy,
    // ¥10 per risk point, with ¥500 as the midpoint.
    'money' => (run.money ~/ CampusBalanceConfig.riskMoneyStatDivisor)
        .clamp(0, CampusBalanceConfig.riskMoneyStatMax),
    _ => CampusFallbackPolicy.failMissingConfig(
        'dialogue.riskStat',
        'Unknown riskStat "$stat" on choice "${choice.choiceId}"',
      ),
  };
  final effectiveCore = coreValue <= CampusBalanceConfig.riskStatSoftCapStart
      ? coreValue.toDouble()
      : min(
          CampusBalanceConfig.riskStatEffectiveMax,
          CampusBalanceConfig.riskStatSoftCapStart +
              (coreValue - CampusBalanceConfig.riskStatSoftCapStart) *
                  CampusBalanceConfig.riskStatPostSoftCapSlope,
        );
  var chance = choice.riskBaseChance +
      (effectiveCore - CampusBalanceConfig.riskStatMidpoint) *
          CampusBalanceConfig.riskStatSlope;
  if (run.energy >= CampusBalanceConfig.riskHighEnergyThreshold) {
    chance += CampusBalanceConfig.riskHighEnergyBonus;
  }
  if (run.energy <= CampusBalanceConfig.riskLowEnergyThreshold) {
    chance += CampusBalanceConfig.riskLowEnergyPenalty;
  }
  final support = choice.riskSupportNodeId;
  final supportNodeId = _resolveChoiceContactId(
    run,
    support,
    sceneActorContactId: sceneActorContactId,
  );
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
  String? sceneActorContactId,
}) {
  if (!choice.isRisky) return null;
  final chance = dialogueRiskSuccessChance(
    run,
    choice,
    sceneActorContactId: sceneActorContactId,
  );
  final random = rng ?? Random(_stableChoiceSeed(run, choice.choiceId));
  final roll = random.nextDouble();
  final outcome = roll < chance
      ? DialogueRiskOutcome.success
      : roll <
              min(
                CampusBalanceConfig.riskNearMissMaxCeiling,
                chance + CampusBalanceConfig.riskNearMissBand,
              )
          ? DialogueRiskOutcome.nearMiss
          : DialogueRiskOutcome.miss;
  return DialogueRiskResolution(
    outcome: outcome,
    successChance: chance,
    feedbackZh: _riskFeedback(choice, outcome, chinese: true),
    feedbackEn: _riskFeedback(choice, outcome, chinese: false),
  );
}

bool _isSocialMoneyChoice(DialogueChoice choice) =>
    (choice.statDeltas['social'] ?? 0) > 0 ||
    choice.contactDelta > 0 ||
    choice.riskStat == 'social';

int dialogueChoiceRequiredCash(CampusRun run, DialogueChoice choice) =>
    dialogueChoiceMoneyCost(run, choice) +
    dialogueChoiceIfStageMoneyCost(run, choice);

bool dialogueChoiceCanReceivePaidItem(CampusRun run, DialogueChoice choice) {
  final itemId = choice.grantItemId;
  return itemId == null ||
      choice.isRisky ||
      campusDailyItemSources.containsKey(choice.choiceId) ||
      dialogueChoiceMoneyCost(run, choice) <= 0 ||
      CampusShopEngine.hasRoomForItemGrant(run, itemId);
}

int dialogueChoiceIfStageMoneyCost(CampusRun run, DialogueChoice choice) =>
    max(0, -(dialogueChoiceIfStageReward(run, choice)?['money'] ?? 0));

Map<String, int>? dialogueChoiceIfStageReward(CampusRun run, DialogueChoice choice) {
  final stage = switch (choice.choiceId.split(':').first) {
    'if_stage1_hook' => 1,
    'if_stage2_follow' => 2,
    'if_stage3_enter' => CampusIfRouteBalance.maxStage,
    _ => 0,
  };
  if (stage == 0) return null;
  final id = choice.riskIfRouteId ??
      choice.advanceIfRouteId ??
      _routeIdFromChoice(choice.choiceId);
  if (id == null || (run.ifProgress[id]?.stage ?? 0) >= stage || campusHasConflictingIfRoute(run, id)) return null;
  final reward = campusIfRoutesById[id]?.stageRewards[stage];
  if (reward == null) {
    CampusFallbackPolicy.failMissingConfig(
      'dialogue.ifReward',
      'Missing IF stage reward for route "$id", stage $stage',
    );
  }
  return reward;
}

int dialogueChoiceMoneyCost(
  CampusRun run,
  DialogueChoice choice, {
  ItemModifierPipeline? pipeline,
}) {
  if (choice.moneyDelta >= 0) return 0;
  if (choice.fixedEffects || !_isSocialMoneyChoice(choice)) return -choice.moneyDelta;
  return (pipeline ?? ItemModifierPipeline.forRun(run)).socialCost(
    baseCost: -choice.moneyDelta,
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
  );
}

int _scaleDialogueMoneyGain(CampusRun run, int baseGain) {
  if (run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks) {
    return max(
      1,
      (baseGain * CampusBalanceConfig.sprintDialogueGainMultiplier).round(),
    );
  }
  if (CampusActionRules.isSprintTransitionWeek(run)) {
    return max(
      1,
      (baseGain * CampusActionRules.sprintTransitionGainMultiplier(run))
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
  if (stat == 'money') {
    CampusFallbackPolicy.failMissingConfig(
      'dialogue.statDeltas',
      'Use moneyDelta instead of statDeltas["money"] on choice "${choice.choiceId}".',
    );
  }
  if (delta <= 0) {
    return (base: delta, adjusted: delta);
  }
  if (choice.fixedEffects) {
    if (stat == 'energy') {
      return (base: delta, adjusted: delta);
    }
    final adjusted = pipeline.positiveStatGain(
      stat: stat,
      baseGain: delta,
      currentValue: choiceStatValue(run, stat),
      energyBeforeAction: run.energy,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
      isRegularSmallAction: !choice.isRisky && !choice.hasStatRequirements,
      performanceMultiplier: 1.0,
    );
    return (base: delta, adjusted: adjusted);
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

  }
  final adjusted = pipeline.positiveStatGain(
    stat: stat,
    baseGain: base,
    currentValue: stat == 'money' ? 0 : choiceStatValue(run, stat),
    energyBeforeAction: run.energy,
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
    isRegularSmallAction: !choice.isRisky && !choice.hasStatRequirements,
    performanceMultiplier: stat == 'energy'
        ? 1.0
        : (run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks
            ? CampusBalanceConfig.sprintDialogueStatGainMultiplier
            : CampusBalanceConfig.standardDialogueStatGainMultiplier *
                CampusActionRules.sprintTransitionGainMultiplier(run)),
  );
  return (base: base, adjusted: adjusted);
}

int dialogueChoiceMoneyGain(
  CampusRun run,
  DialogueChoice choice, {
  required bool riskSucceeded,
  required ItemModifierPipeline pipeline,
}) {
  if (choice.fixedEffects) {
    return choice.moneyDelta;
  }
  final base = riskSucceeded
      ? (choice.moneyDelta * CampusBalanceConfig.riskSuccessGainMultiplier)
          .round()
      : choice.moneyDelta;
  return pipeline.moneyGain(
    baseGain: _scaleDialogueMoneyGain(run, base),
    traitId: run.traitId,
    currentSeasonPlan: run.currentSeasonPlan,
  );
}
