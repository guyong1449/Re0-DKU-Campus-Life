import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_achievement_engine.dart';
import '../events/event_registry.dart';
import 'campus_balance_config.dart';
import 'campus_dialogue_engine.dart';
import 'campus_fallback_policy.dart';
import 'campus_shop_engine.dart';
import 'campus_social.dart'
    show campusNetworkInteractionPoints;
import 'campus_week_settlement.dart';
import 'campus_weekly_class.dart';
import 'campus_task_board.dart';
import 'campus_gameplay_action_payout.dart';
import 'campus_gameplay_action_rules.dart';
import 'campus_gameplay_action_settlement.dart';
import 'campus_gameplay_models.dart';

/// Canonical display order for all stat badges across dashboard cards,
/// dialogue choices, and settlement rows.
const campusStatDisplayOrder = <String>[
  'academic',
  'tech',
  'social',
  'money',
  'energy',
  'affinity',
];

/// Exact or aggregated min..max stat delta for a single stat key.
class CampusStatRange {
  const CampusStatRange(this.min, this.max);
  const CampusStatRange.exact(int value)
      : min = value,
        max = value;

  final int min;
  final int max;

  bool get isZero => min == 0 && max == 0;
  bool get isSingle => min == max;

  String format(String stat) {
    final isMoney = stat == 'money';
    String signed(int v) {
      if (isMoney) {
        if (v > 0) return '+¥$v';
        if (v < 0) return '−¥${v.abs()}';
        return '¥0';
      }
      if (v > 0) return '+$v';
      if (v < 0) return '−${v.abs()}';
      return '0';
    }

    if (isSingle) return signed(min);
    if (min > 0 && max > 0) {
      return isMoney ? '+¥$min~$max' : '+$min~$max';
    }
    if (min < 0 && max < 0) {
      return isMoney
          ? '−¥${max.abs()}~${min.abs()}'
          : '−${max.abs()}~${min.abs()}';
    }
    return '${signed(min)}~${signed(max)}';
  }

  @override
  bool operator ==(Object other) =>
      other is CampusStatRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => 'CampusStatRange($min..$max)';
}

/// Structured stat preview for a single [DialogueChoice], computed directly
/// from engine data and modifier pipelines.
class CampusChoicePreview {
  const CampusChoicePreview({
    this.guaranteed = const {},
    this.onSuccess = const {},
    this.onMiss = const {},
    this.guaranteedAffinity = const {},
    this.onSuccessAffinity = const {},
    this.drainsEnergy = false,
    this.grantItemId,
    this.affinityContactId,
    this.extraNotes = const [],
  });

  final Map<String, int> guaranteed;
  final Map<String, int> onSuccess;
  final Map<String, int> onMiss;
  final Map<String, int> guaranteedAffinity;
  final Map<String, int> onSuccessAffinity;
  final bool drainsEnergy;
  final String? grantItemId;
  final String? affinityContactId;
  final List<(String, String)> extraNotes;

  bool get hasVisibleMeta =>
      guaranteed.isNotEmpty ||
      onSuccess.isNotEmpty ||
      onMiss.isNotEmpty ||
      guaranteedAffinity.isNotEmpty ||
      onSuccessAffinity.isNotEmpty ||
      drainsEnergy ||
      extraNotes.isNotEmpty;
}

/// Structured stat preview for a dashboard action/event card, automatically
/// aggregated across all available choices in its resolved scene.
class CampusActionCardPreview {
  const CampusActionCardPreview({
    this.deltas = const {},
    this.hasRisk = false,
    this.mealPrice = 0,
    this.mealRecoveryAmount = 0,
  });

  final Map<String, CampusStatRange> deltas;
  final bool hasRisk;
  final int mealPrice;
  final int mealRecoveryAmount;

  bool get isEmpty => deltas.isEmpty && !hasRisk;
}

/// Single-source-of-truth stat preview & aggregation engine.
///
/// Reuses the exact same balance constants and modifier pipelines as
/// [performCampusAction], [applyDialogueChoice],
/// [settleApprovedCampusOption], and [CampusWeeklyClassEngine.settle].
class CampusStatPreviewEngine {
  const CampusStatPreviewEngine._();

  /// Computes the expected base action deltas from [performCampusAction]
  /// (before any spark roll or dialogue choice deltas).
  static Map<String, int> previewBaseActionDeltas(
    CampusRun run,
    String actionId, {
    String? sceneSource,
    bool isApproved = false,
    bool choiceOnlyRewards = false,
    Map<String, int>? previewCarry,
  }) {
    final totals = <String, int>{};
    if (actionId == 'rest') {
      final cap = CampusActionRules.energyMaxForRun(run);
      final target = CampusWeekSettlement.restEnergyPreview(run);
      final delta = (target - run.energy).clamp(0, cap);
      if (delta != 0) totals['energy'] = delta;
      final loss = CampusWeekSettlement.missedStudyLoss(run);
      if (loss > 0) totals['academic'] = -loss;
      return Map.unmodifiable(totals);
    }
    if (isApproved) {
      final fatigue = CampusActionRules.weeklyFatigueSurcharge(run);
      if (fatigue > 0) _add(totals, 'energy', -min(run.energy, fatigue));
      return _orderedMap(totals);
    }

    final pipeline = ItemModifierPipeline.forRun(run);
    final meal = CampusRecoveryMeal.forSource(sceneSource);
    final mealPrice = actionId == 'meal'
        ? CampusActionRules.recoveryMealPrice(run, meal)
        : 0;
    final actionCost = CampusActionRules.actionEnergyCost(
      run,
      actionId,
      pipeline: pipeline,
      meal: meal,
    );
    if (actionCost > 0) {
      _add(totals, 'energy', -min(run.energy, actionCost));
    }
    if (mealPrice > 0) {
      _add(totals, 'money', -mealPrice);
      final cap = CampusActionRules.energyMaxForRun(run);
      final energyAfterCost = (run.energy - actionCost).clamp(0, cap);
      final recovery = (cap - energyAfterCost)
          .clamp(0, CampusBalanceConfig.mealRecoveryEnergy);
      if (recovery > 0 && run.energy >= actionCost) {
        _add(totals, 'energy', recovery);
      }
    }

    if (choiceOnlyRewards) return _orderedMap(totals);

    final base = baseCampusActionPayout(
      run, actionId,
      energyBeforeAction: run.energy,
      mealPrice: mealPrice,
      meal: meal,
      approved: false,
      pipeline: pipeline,
    );
    final stat = switch (actionId) {
      'class' => 'academic',
      'research' => 'tech',
      'work' => 'money',
      _ => 'social',
    };
    _add(
      totals,
      stat,
      actionId == 'work'
          ? AchievementBonusSnapshot.enhancedPayout(
              run,
              base,
              source: 'work:money',
              previewCarry: previewCarry ?? <String, int>{},
            )
          : base,
    );

    return _orderedMap(totals);
  }

  /// Computes the exact structured stat preview for a single [DialogueChoice].
  ///
  /// When [includeBaseAction] is true and [actionId] is provided (for non-approved
  /// scenes), merges the base action's expected deltas with the choice's own
  /// deltas so the preview matches the final settlement.
  static CampusChoicePreview previewChoice(
    CampusRun run,
    DialogueScene scene,
    DialogueChoice choice, {
    String? actionId,
    String? sceneSource,
    bool includeBaseAction = false,
    int? primaryTaskCardId,
    WeeklyClassBuff? weeklyClassBuff,
    String? actorContactId,
  }) {
    if (weeklyClassBuff != null) {
      final guaranteed = <String, int>{};
      final cost = CampusWeeklyClassEngine.energyCost(run, weeklyClassBuff);
      if (cost > 0) _add(guaranteed, 'energy', -cost);
      for (final entry in choice.statDeltas.entries) {
        final delta = entry.key == 'academic' && entry.value < 0
            ? max(-run.academic, entry.value)
            : entry.value;
        _add(guaranteed, entry.key, delta);
      }
      if (choice.moneyDelta != 0) {
        _add(guaranteed, 'money', choice.moneyDelta);
      }
      if (choice.contactDelta != 0) {
        guaranteed['affinity'] = choice.contactDelta;
      }
      final drop = CampusWeeklyClassEngine.dropPreview(run, weeklyClassBuff);
      final weeklyAffinityTarget = choice.contactDelta != 0
          ? campusResolveChoiceAffinityTarget(
              run,
              scene,
              choice,
              actorId: actorContactId,
            ).choiceContactId
          : null;
      return CampusChoicePreview(
        guaranteed: _orderedMap(guaranteed),
        guaranteedAffinity: weeklyAffinityTarget != null && choice.contactDelta != 0
            ? Map.unmodifiable({weeklyAffinityTarget: choice.contactDelta})
            : const {},
        affinityContactId: weeklyAffinityTarget,
        extraNotes: [if (drop != null) drop],
      );
    }

    final isApproved = approvedCampusEventsById.containsKey(scene.sceneId);
    final choiceOnlyRewards = campusChoiceUsesChoiceOnlyRewards(
      actionId: actionId,
      scene: scene,
      choice: choice,
    );
    final pipeline = ItemModifierPipeline.forRun(run);
    final meal = CampusRecoveryMeal.forSource(sceneSource);
    final actionCost = actionId == null || actionId == 'rest'
        ? 0
        : (isApproved
            ? CampusActionRules.weeklyFatigueSurcharge(run)
            : CampusActionRules.actionEnergyCost(
                run,
                actionId,
                pipeline: pipeline,
                meal: meal,
              ));
    final forcedExhaustion = includeBaseAction &&
        actionId != null &&
        actionId != 'rest' &&
        run.energy < actionCost;
    final guaranteed = <String, int>{};
    final onSuccess = <String, int>{};
    final onMiss = <String, int>{};
    final guaranteedAffinity = <String, int>{};
    final onSuccessAffinity = <String, int>{};
    final energyCap = CampusActionRules.energyMaxForRun(run);
    final mealPrice = !isApproved && actionId == 'meal'
        ? CampusActionRules.recoveryMealPrice(run, meal)
        : 0;

    int applyPositiveEnergy(int current, int delta) =>
        delta <= 0 ? current : max(current, min(energyCap, current + delta));

    // Simulate energy in exact settlement order:
    // 1. choice.statDeltas['energy'] (positive clamped to energyCap while
    //    preserving already-overcap energy)
    // 2. choice.energyRecovery (clamped against intermediate energy)
    // 3. IF route stage rewards (if any)
    // 4. base actionCost (and recovery meal energy if applicable)
    var simGuaranteedEnergy = run.energy;
    var riskyPositiveEnergyGain = 0;
    if (choice.statDeltas.containsKey('money')) {
      CampusFallbackPolicy.failMissingConfig(
        'dialogue.statDeltas',
        'Use moneyDelta instead of statDeltas["money"] on choice "${choice.choiceId}".',
      );
    }

    for (final entry in choice.statDeltas.entries) {
      if (entry.value == 0) continue;
      if (entry.value < 0) {
        // Negative deltas (costs) are always paid upfront / guaranteed.
        if (entry.key == 'energy') {
          simGuaranteedEnergy = max(0, simGuaranteedEnergy + entry.value);
        } else {
          _add(
            guaranteed,
            entry.key,
            max(-choiceStatValue(run, entry.key), entry.value),
          );
        }
        continue;
      }
      final effectiveGain = isApproved
          ? approvedCampusOptionBaseReward(entry.value)
          : dialogueChoiceStatGain(
              run,
              choice,
              entry.key,
              entry.value,
              riskSucceeded: choice.isRisky,
              pipeline: pipeline,
            ).adjusted;
      if (entry.key == 'energy') {
        if (choice.isRisky) {
          riskyPositiveEnergyGain += effectiveGain;
        } else {
          simGuaranteedEnergy =
              applyPositiveEnergy(simGuaranteedEnergy, effectiveGain);
        }
      } else {
        final target = choice.isRisky ? onSuccess : guaranteed;
        _add(target, entry.key, effectiveGain);
      }
    }

    if (choice.energyRecovery > 0 && !choice.isRisky) {
      simGuaranteedEnergy =
          applyPositiveEnergy(simGuaranteedEnergy, choice.energyRecovery);
    }

    // Resolve IF route stage rewards matching exact stage guards in
    // applyDialogueChoice.
    var riskyIfEnergyGain = 0;
    final ifStageReward = dialogueChoiceIfStageReward(run, choice);
    if (ifStageReward != null) {
      for (final entry in ifStageReward.entries) {
        if (entry.value == 0) continue;
        if (entry.key == 'energy') {
          if (!choice.isRisky && entry.value < 0) {
            simGuaranteedEnergy = max(0, simGuaranteedEnergy + entry.value);
          } else if (choice.isRisky) {
            riskyIfEnergyGain += entry.value;
          } else {
            simGuaranteedEnergy =
                applyPositiveEnergy(simGuaranteedEnergy, entry.value);
          }
        } else {
          final target = choice.isRisky ? onSuccess : guaranteed;
          _add(target, entry.key, entry.value);
        }
      }
    }

    int? simSuccessEnergy;
    if (choice.isRisky) {
      var candidateSuccessEnergy = simGuaranteedEnergy;
      if (riskyPositiveEnergyGain > 0) {
        candidateSuccessEnergy =
            applyPositiveEnergy(candidateSuccessEnergy, riskyPositiveEnergyGain);
      }
      if (choice.energyRecovery > 0) {
        candidateSuccessEnergy =
            applyPositiveEnergy(candidateSuccessEnergy, choice.energyRecovery);
      }
      if (riskyIfEnergyGain < 0) {
        candidateSuccessEnergy =
            max(0, candidateSuccessEnergy + riskyIfEnergyGain);
      } else if (riskyIfEnergyGain > 0) {
        candidateSuccessEnergy =
            applyPositiveEnergy(candidateSuccessEnergy, riskyIfEnergyGain);
      }
      simSuccessEnergy = candidateSuccessEnergy;
    }

    final guaranteedCarry = <String, int>{};
    final successCarry = <String, int>{};
    if (choice.moneyDelta < 0) {
      final cost = dialogueChoiceMoneyCost(run, choice, pipeline: pipeline);
      if (cost > 0) _add(guaranteed, 'money', -cost);
    } else if (choice.moneyDelta > 0) {
      final effectiveMoney = AchievementBonusSnapshot.enhancedPayout(
        run,
        isApproved
            ? approvedCampusOptionBaseReward(choice.moneyDelta)
            : dialogueChoiceMoneyGain(run, choice,
            riskSucceeded: choice.isRisky, pipeline: pipeline),
        source: 'work:money',
        previewCarry: choice.isRisky ? successCarry : guaranteedCarry,
      );
      final target = choice.isRisky ? onSuccess : guaranteed;
      _add(target, 'money', effectiveMoney);
    }

    if (includeBaseAction && actionId != null && actionId != 'rest') {
      final base = previewBaseActionDeltas(
        run,
        actionId,
        sceneSource: sceneSource,
        isApproved: isApproved,
        choiceOnlyRewards: choiceOnlyRewards,
        previewCarry: guaranteedCarry,
      );
      for (final entry in base.entries) {
        if (entry.key == 'energy') continue;
        _add(guaranteed, entry.key, entry.value);
      }
      if (choice.isRisky &&
          choice.moneyDelta > 0 &&
          actionId == 'work' &&
          !isApproved &&
          !choiceOnlyRewards) {
        final successBase = previewBaseActionDeltas(
          run,
          actionId,
          sceneSource: sceneSource,
          isApproved: isApproved,
          choiceOnlyRewards: choiceOnlyRewards,
          previewCarry: successCarry,
        );
        final carryDelta = (successBase['money'] ?? 0) - (base['money'] ?? 0);
        if (carryDelta != 0) _add(onSuccess, 'money', carryDelta);
      }
    }

    final affinityTarget = campusResolveChoiceAffinityTarget(
      run,
      scene,
      choice,
      actorId: actorContactId,
    );
    if (affinityTarget.regularNetworkContactId != null) {
      final networkNodeId = affinityTarget.regularNetworkContactId;
      // Regular network interaction node resolved via affinityTarget.
      // contactId normalized by campusResolveChoiceAffinityTarget.
      if (networkNodeId != null) {
        final netPoints =
            campusNetworkInteractionPoints(networkNodeId);
        _add(choice.isRisky ? onSuccess : guaranteed, 'affinity', netPoints);
        _add(choice.isRisky ? onSuccessAffinity : guaranteedAffinity, networkNodeId, netPoints);
      }
    }

    if (choice.contactDelta > 0 &&
        affinityTarget.choiceContactId !=
            null) {
      final affinityGain = campusDialogueAffinityBase(scene, choice,
          riskSucceeded: choice.isRisky);
      final target = choice.isRisky ? onSuccess : guaranteed;
      _add(target, 'affinity', affinityGain);
      _add(
        choice.isRisky ? onSuccessAffinity : guaranteedAffinity,
        affinityTarget.choiceContactId!,
        affinityGain,
      );
    }

    final notes = <(String, String)>[];
    if (includeBaseAction && actionId == 'rest') {
      final afterChoice = simGuaranteedEnergy.clamp(0, energyCap);
      final finalGuaranteedEnergy = CampusWeekSettlement.restEnergyPreview(
        run,
        energyBeforeRest: afterChoice,
      );
      _add(guaranteed, 'energy', finalGuaranteedEnergy - run.energy);
      if (simSuccessEnergy != null) {
        final finalSuccessEnergy = CampusWeekSettlement.restEnergyPreview(
          run,
          energyBeforeRest: simSuccessEnergy.clamp(0, energyCap),
        );
        if (finalSuccessEnergy != finalGuaranteedEnergy) {
          _add(onSuccess, 'energy', finalSuccessEnergy - finalGuaranteedEnergy);
        }
      }
      final loss = CampusWeekSettlement.missedStudyLoss(run,
          currentAcademic: max(0, run.academic + (guaranteed['academic'] ?? 0)));
      if (loss > 0) {
        _add(guaranteed, 'academic', -loss);
        notes.add(('Missed class', '本周缺课'));
      }
    } else {
      final task = includeBaseAction &&
              actionId != null &&
              !choiceOnlyRewards &&
              !forcedExhaustion
          ? CampusTaskBoardEngine.previewMatchingTaskRewards(
              run,
              actionId,
              primaryCardId: primaryTaskCardId,
              energyBeforeTasks: choice.isRisky && simSuccessEnergy != null
                  ? simSuccessEnergy
                  : simGuaranteedEnergy,
            )
          : const <String, int>{};
      final taskEnergy = task['energy'] ?? 0;

      // Apply task milestone energy before actionCost to match
      // performCampusAction (_completeActionTasks runs before deducting
      // actionCost). Task rewards are forfeited on risky miss, so only the
      // non-risky guaranteed path and risky onSuccess path receive taskEnergy.
      var finalGuaranteedEnergy = simGuaranteedEnergy;
      if (includeBaseAction && actionId != null) {
        if (!choice.isRisky && taskEnergy > 0) {
          finalGuaranteedEnergy =
              applyPositiveEnergy(finalGuaranteedEnergy, taskEnergy);
        }
        finalGuaranteedEnergy = max(0, finalGuaranteedEnergy - actionCost);
        if (mealPrice > 0) {
          finalGuaranteedEnergy = applyPositiveEnergy(
            max(0, finalGuaranteedEnergy),
            CampusBalanceConfig.mealRecoveryEnergy,
          );
        }
        if (forcedExhaustion) {
          finalGuaranteedEnergy = 0;
        }
      }
      final netEnergy = finalGuaranteedEnergy - run.energy;
      if (netEnergy != 0) _add(guaranteed, 'energy', netEnergy);
      var finalSuccessEnergy = simSuccessEnergy;
      if (finalSuccessEnergy != null) {
        if (includeBaseAction && actionId != null) {
          if (taskEnergy > 0) {
            finalSuccessEnergy =
                applyPositiveEnergy(finalSuccessEnergy, taskEnergy);
          }
          finalSuccessEnergy = max(0, finalSuccessEnergy - actionCost);
          if (mealPrice > 0) {
            finalSuccessEnergy = applyPositiveEnergy(
              max(0, finalSuccessEnergy),
              CampusBalanceConfig.mealRecoveryEnergy,
            );
          }
          if (forcedExhaustion) {
            finalSuccessEnergy = 0;
          }
        }
        if (finalSuccessEnergy != finalGuaranteedEnergy) {
          _add(onSuccess, 'energy', finalSuccessEnergy - finalGuaranteedEnergy);
        }
      }

      for (final entry in task.entries) {
        if (entry.key == 'energy') continue;
        _add(choice.isRisky ? onSuccess : guaranteed, entry.key, entry.value);
      }
    }

    if (choice.isRisky) {
      final authoredAnchor =
          campusEventRegistry.byId[scene.sceneId]?.usesFixedStorySettlement ??
              false;
      var simMissEnergy = simGuaranteedEnergy;
      for (final entry in choice.riskMissDeltas.entries) {
        if (entry.value == 0) continue;
        if (entry.key == 'energy') {
          simMissEnergy = entry.value < 0
              ? max(0, simMissEnergy + entry.value)
              : applyPositiveEnergy(simMissEnergy, entry.value);
        } else if (entry.key == 'money') {
          final available = max(0, run.money + (guaranteed['money'] ?? 0));
          final delta =
              entry.value < 0 ? max(-available, entry.value) : entry.value;
          _add(onMiss, 'money', delta);
        } else {
          final cur = max(
              0, choiceStatValue(run, entry.key) + (guaranteed[entry.key] ?? 0));
          final delta = entry.value < 0 ? max(-cur, entry.value) : entry.value;
          _add(onMiss, entry.key, delta);
        }
      }
      if (!isApproved &&
          !authoredAnchor &&
          CampusBalanceConfig.riskMissEnergyPenalty != 0) {
        simMissEnergy =
            max(0, simMissEnergy + CampusBalanceConfig.riskMissEnergyPenalty);
      }
      var finalMissEnergy = simMissEnergy;
      if (includeBaseAction && actionId != null && actionId != 'rest') {
        finalMissEnergy = max(0, finalMissEnergy - actionCost);
        if (mealPrice > 0) {
          finalMissEnergy = applyPositiveEnergy(
            finalMissEnergy,
            CampusBalanceConfig.mealRecoveryEnergy,
          );
        }
        if (forcedExhaustion) {
          finalMissEnergy = 0;
        }
      }
      final baseFinalEnergy = run.energy + (guaranteed['energy'] ?? 0);
      final missEnergyDelta = finalMissEnergy - baseFinalEnergy;
      if (missEnergyDelta != 0) _add(onMiss, 'energy', missEnergyDelta);
    }

    final allAffinityContacts = {
      ...guaranteedAffinity.keys,
      ...onSuccessAffinity.keys,
    };
    final guaranteedOrdered = _orderedMap(guaranteed);
    final onSuccessOrdered =
        choice.isRisky ? _orderedMap(onSuccess) : const <String, int>{};

    final guaranteedEnergy = guaranteedOrdered['energy'] ?? 0;
    final drainsEnergy = forcedExhaustion ||
        (actionId != 'rest' &&
            guaranteedEnergy < 0 &&
            run.energy <= -guaranteedEnergy);

    return CampusChoicePreview(
      guaranteed: guaranteedOrdered,
      onSuccess: onSuccessOrdered,
      onMiss: choice.isRisky ? _orderedMap(onMiss) : const <String, int>{},
      guaranteedAffinity: Map.unmodifiable(guaranteedAffinity),
      onSuccessAffinity: choice.isRisky
          ? Map.unmodifiable(onSuccessAffinity)
          : const <String, int>{},
      drainsEnergy: drainsEnergy,
      grantItemId: choice.grantItemId,
      affinityContactId:
          allAffinityContacts.length == 1 ? allAffinityContacts.single : null,

      extraNotes: notes,
    );
  }

  /// Automatically aggregates stat ranges for a dashboard action/event card
  /// from its resolved [DialogueScene] (or base action for rest/meals).
  static CampusActionCardPreview previewActionCard(
    CampusRun run, {
    required String actionId,
    required String? sceneSource,
    DialogueScene? resolvedScene,
    String? actorContactId,
  }) {
    final isApproved = resolvedScene != null &&
        approvedCampusEventsById.containsKey(resolvedScene.sceneId);
    final pipeline = ItemModifierPipeline.forRun(run);
    final meal = CampusRecoveryMeal.forSource(sceneSource);
    final mealPrice = !isApproved && actionId == 'meal'
        ? CampusActionRules.recoveryMealPrice(run, meal)
        : 0;
    final cap = CampusActionRules.energyMaxForRun(run);
    final actionCost = !isApproved && actionId != 'rest'
        ? CampusActionRules.actionEnergyCost(
            run,
            actionId,
            pipeline: pipeline,
            meal: meal,
          )
        : 0;
    final exhaustedBeforeAction =
        actionId != 'rest' &&
        run.energy <
            (isApproved
                ? CampusActionRules.weeklyFatigueSurcharge(run)
                : actionCost);
    final energyAfterCost = (run.energy - actionCost).clamp(0, cap);
    final mealRecovery = mealPrice > 0 && !exhaustedBeforeAction
        ? (cap - energyAfterCost)
            .clamp(0, CampusBalanceConfig.mealRecoveryEnergy)
        : 0;

    if (actionId == 'rest' || resolvedScene == null) {
      final base = previewBaseActionDeltas(
        run,
        actionId,
        sceneSource: sceneSource,
      );
      return CampusActionCardPreview(
        deltas: {
          for (final entry in base.entries)
            entry.key: CampusStatRange.exact(entry.value),
        },
        mealPrice: mealPrice,
        mealRecoveryAmount: mealRecovery,
      );
    }

    final unlockedChoices = resolvedScene.choices
        .where((c) =>
            choiceMeetsStatRequirements(run, c, sceneActorContactId: actorContactId) &&
            dialogueChoiceRequiredCash(run, c) + mealPrice <= run.money)
        .toList();
    final choices =
        unlockedChoices.isNotEmpty ? unlockedChoices : resolvedScene.choices;
    final hasRisk = choices.any((c) => c.isRisky);

    final outcomes = <Map<String, int>>[];
    for (final choice in choices) {
      final preview = previewChoice(
        run,
        resolvedScene,
        choice,
        actionId: actionId,
        sceneSource: sceneSource,
        includeBaseAction: true,
        actorContactId: actorContactId,
      );
      // Merge guaranteed + onSuccess to reflect the choice's expected outcome
      // on the card summary.
      final combined = <String, int>{...preview.guaranteed};
      for (final entry in preview.onSuccess.entries) {
        _add(combined, entry.key, entry.value);
      }
      outcomes.add(combined);
      if (choice.isRisky) {
        final missed = <String, int>{...preview.guaranteed};
        for (final entry in preview.onMiss.entries) {
          _add(missed, entry.key, entry.value);
        }
        outcomes.add(missed);
      }
    }

    final ranges = <String, CampusStatRange>{};
    for (final stat in campusStatDisplayOrder) {
      if (outcomes.isEmpty) break;
      final values = outcomes.map((outcome) => outcome[stat] ?? 0);
      final low = values.reduce(min);
      final high = values.reduce(max);
      if (low == 0 && high == 0) continue;
      ranges[stat] = CampusStatRange(low, high);
    }

    return CampusActionCardPreview(
      deltas: Map.unmodifiable(ranges),
      hasRisk: hasRisk,
      mealPrice: mealPrice,
      mealRecoveryAmount: mealRecovery,
    );
  }

  static void _add(Map<String, int> map, String key, int delta) {
    if (delta == 0) return;
    final next = (map[key] ?? 0) + delta;
    if (next == 0) {
      map.remove(key);
    } else {
      map[key] = next;
    }
  }

  static Map<String, int> _orderedMap(Map<String, int> source) {
    final result = <String, int>{};
    for (final stat in campusStatDisplayOrder) {
      final v = source[stat];
      if (v != null && v != 0) result[stat] = v;
    }
    for (final entry in source.entries) {
      if (!result.containsKey(entry.key) && entry.value != 0) {
        result[entry.key] = entry.value;
      }
    }
    return Map.unmodifiable(result);
  }
}
