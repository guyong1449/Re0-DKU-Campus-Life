import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_achievement_engine.dart';
import 'campus_approved_events.dart';
import 'campus_balance_config.dart';
import 'campus_catalog.dart';
import 'campus_dialogue_engine.dart';
import 'campus_engine.dart';
import 'campus_extra_events.dart' show isCampusAnchorExpansionScene;
import 'campus_shop_engine.dart';
import 'campus_weekly_class.dart';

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
    this.drainsEnergy = false,
    this.grantItemId,
    this.extraNotes = const [],
  });

  final Map<String, int> guaranteed;
  final Map<String, int> onSuccess;
  final bool drainsEnergy;
  final String? grantItemId;
  final List<(String, String)> extraNotes;

  bool get hasVisibleMeta =>
      guaranteed.isNotEmpty ||
      onSuccess.isNotEmpty ||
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
/// [CampusRoguelikeEngine.performAction], [applyDialogueChoice],
/// [settleApprovedCampusOption], and [CampusWeeklyClassEngine.settle].
class CampusStatPreviewEngine {
  const CampusStatPreviewEngine._();

  /// Computes the expected base action deltas from [CampusRoguelikeEngine.performAction]
  /// (before any spark roll or dialogue choice deltas).
  static Map<String, int> previewBaseActionDeltas(
    CampusRun run,
    String actionId, {
    String? sceneSource,
    bool isApproved = false,
  }) {
    final totals = <String, int>{};
    if (actionId == 'rest') {
      final cap = CampusRoguelikeEngine.energyMaxForRun(run);
      final target = CampusRoguelikeEngine.restEnergyPreview(run);
      final delta = (target - run.energy).clamp(0, cap);
      if (delta != 0) totals['energy'] = delta;
      return Map.unmodifiable(totals);
    }
    if (isApproved) return const {};

    final pipeline = ItemModifierPipeline.forRun(run);
    final meal = CampusRecoveryMeal.forSource(sceneSource);
    final mealPrice = actionId == 'meal'
        ? CampusRoguelikeEngine.recoveryMealPrice(run, meal)
        : 0;
    final actionCost = CampusRoguelikeEngine.actionEnergyCost(
      run,
      actionId,
      pipeline: pipeline,
      meal: meal,
    );
    if (actionCost > 0) {
      _add(totals, 'energy', -actionCost);
    }
    if (mealPrice > 0) {
      _add(totals, 'money', -mealPrice);
      final cap = CampusRoguelikeEngine.energyMaxForRun(run);
      final recovery =
          (cap - run.energy).clamp(0, CampusBalanceConfig.mealRecoveryEnergy);
      if (recovery > 0) _add(totals, 'energy', recovery);
    }

    final sprint =
        run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks;
    final studyGain = CampusBalanceConfig.baseStudyGain(sprint: sprint);
    final socialGain = CampusBalanceConfig.baseSocialGain(sprint: sprint);
    final baselinePerformance =
        CampusRoguelikeEngine.sprintTransitionGainMultiplier(run);
    final hotStreak = (run.roguelikeCounters['hotStreakActions'] ?? 0) > 0 &&
        (actionId == 'class' || actionId == 'research');
    final academicAction = actionId == 'class' || actionId == 'research';
    final notesBoosted =
        academicAction && WeeklyClassBuff.notes.remaining(run) > 0;
    final academicPerf = baselinePerformance *
        (hotStreak ? CampusBalanceConfig.hotStreakMultiplier : 1.0) *
        (notesBoosted ? CampusBalanceConfig.weeklyClassNotesMultiplier : 1.0);

    switch (actionId) {
      case 'class':
        final gain = pipeline.positiveStatGain(
          stat: 'academic',
          baseGain: studyGain,
          currentValue: run.academic,
          energyBeforeAction: run.energy,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
          performanceMultiplier: academicPerf,
        );
        _add(totals, 'academic', gain);
      case 'research':
        final gain = pipeline.positiveStatGain(
          stat: 'tech',
          baseGain: studyGain,
          currentValue: run.tech,
          energyBeforeAction: run.energy,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
          performanceMultiplier: academicPerf,
        );
        _add(totals, 'tech', gain);
      case 'club' || 'social' || 'life' || 'meal':
        final simpleCanteenMeal =
            mealPrice > 0 &&
            (meal == CampusRecoveryMeal.canteen ||
                meal == CampusRecoveryMeal.breakfast);
        if (!simpleCanteenMeal) {
          final gain = pipeline.positiveStatGain(
            stat: 'social',
            baseGain: socialGain,
            currentValue: run.social,
            energyBeforeAction: run.energy,
            traitId: run.traitId,
            currentSeasonPlan: run.currentSeasonPlan,
            performanceMultiplier: baselinePerformance,
          );
          _add(totals, 'social', gain);
        }
      case 'work':
        var gain = (pipeline.moneyGain(
                  baseGain: CampusBalanceConfig.baseWorkMoney(sprint: sprint),
                  traitId: run.traitId,
                  currentSeasonPlan: run.currentSeasonPlan,
                ) *
                baselinePerformance)
            .round();
        gain = AchievementBonusSnapshot.previewEnhancedPayout(run, gain,
            source: 'work:money');
        _add(totals, 'money', gain);
    }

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
    WeeklyClassBuff? weeklyClassBuff,
  }) {
    if (weeklyClassBuff != null) {
      final guaranteed = <String, int>{};
      final cost = CampusWeeklyClassEngine.energyCost(run, weeklyClassBuff);
      if (cost > 0) _add(guaranteed, 'energy', -cost);
      for (final entry in choice.statDeltas.entries) {
        _add(guaranteed, entry.key, entry.value);
      }
      if (choice.moneyDelta != 0) {
        _add(guaranteed, 'money', choice.moneyDelta);
      }
      if (choice.contactDelta != 0) {
        _add(guaranteed, 'affinity', choice.contactDelta);
      }
      final drop = CampusWeeklyClassEngine.dropPreview(run, weeklyClassBuff);
      return CampusChoicePreview(
        guaranteed: _orderedMap(guaranteed),
        extraNotes: weeklyClassBuff.isSkip ? const [] : [drop],
      );
    }

    final isApproved = approvedCampusEventsById.containsKey(scene.sceneId);
    final pipeline = ItemModifierPipeline.forRun(run);
    final guaranteed = <String, int>{};
    final onSuccess = <String, int>{};

    if (includeBaseAction && actionId != null && !isApproved) {
      final base = previewBaseActionDeltas(
        run,
        actionId,
        sceneSource: sceneSource,
        isApproved: false,
      );
      for (final entry in base.entries) {
        _add(guaranteed, entry.key, entry.value);
      }
    }

    final sprint =
        run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks;
    final transition =
        CampusRoguelikeEngine.sprintTransitionGainMultiplier(run);

    for (final entry in choice.statDeltas.entries) {
      if (entry.value == 0) continue;
      if (entry.value < 0) {
        // Negative deltas (costs) are always paid upfront / guaranteed.
        _add(guaranteed, entry.key, entry.value);
        continue;
      }
      final int effectiveGain;
      if (choice.fixedEffects) {
        effectiveGain = entry.value;
      } else {
        var baseDelta = choice.isRisky && entry.key != 'energy'
            ? (entry.value * CampusBalanceConfig.riskSuccessGainMultiplier)
                .round()
                .clamp(CampusBalanceConfig.riskSuccessClampMin,
                    CampusBalanceConfig.riskSuccessClampMax)
                .toInt()
            : entry.value;
        if (sprint && baseDelta > 0 && entry.key != 'energy') {
          baseDelta =
              (baseDelta * CampusBalanceConfig.sprintDialogueGainMultiplier)
                  .round();
        } else if (baseDelta > 0 &&
            entry.key != 'energy' &&
            CampusRoguelikeEngine.isSprintTransitionWeek(run)) {
          baseDelta = max(1, (baseDelta * transition).round());
        }
        effectiveGain = pipeline.positiveStatGain(
          stat: entry.key,
          baseGain: baseDelta,
          currentValue: choiceStatValue(run, entry.key),
          energyBeforeAction: run.energy,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
          isRegularSmallAction:
              !choice.isRisky && !choice.hasStatRequirements,
        );
      }
      final target = choice.isRisky ? onSuccess : guaranteed;
      _add(target, entry.key, effectiveGain);
    }

    if (choice.energyRecovery > 0) {
      final target = choice.isRisky ? onSuccess : guaranteed;
      _add(target, 'energy', choice.energyRecovery);
    }

    if (choice.moneyDelta < 0) {
      final cost = dialogueChoiceMoneyCost(run, choice, pipeline: pipeline);
      if (cost > 0) _add(guaranteed, 'money', -cost);
    } else if (choice.moneyDelta > 0) {
      final int effectiveMoney;
      if (choice.fixedEffects) {
        effectiveMoney = choice.moneyDelta;
      } else {
        var baseMoney = choice.isRisky
            ? (choice.moneyDelta * CampusBalanceConfig.riskSuccessGainMultiplier)
                .round()
            : choice.moneyDelta;
        if (sprint) {
          baseMoney =
              (baseMoney * CampusBalanceConfig.sprintDialogueGainMultiplier)
                  .round();
        } else if (CampusRoguelikeEngine.isSprintTransitionWeek(run)) {
          baseMoney = max(1, (baseMoney * transition).round());
        }
        effectiveMoney = pipeline.moneyGain(
          baseGain: baseMoney,
          traitId: run.traitId,
          currentSeasonPlan: run.currentSeasonPlan,
        );
      }
      final target = choice.isRisky ? onSuccess : guaranteed;
      _add(target, 'money', effectiveMoney);
    }

    if (scene.sceneId.startsWith('regular:')) {
      final regularActionId = scene.sceneId.substring('regular:'.length);
      final networkNodeId = campusNetworkNodeForAction(regularActionId);
      if (networkNodeId != null) {
        final regularPoints =
            const {'senior', 'rival', 'mentor_club'}.contains(networkNodeId)
                ? CampusNetworkBalance.boostedInteractionPoints
                : CampusNetworkBalance.defaultInteractionPoints;
        _add(guaranteed, 'affinity', regularPoints);
      }
    }

    if (choice.contactDelta > 0 &&
        (choice.requiredContactId ?? scene.contactId) != null) {
      final authoredAnchor = isCampusAnchorExpansionScene(scene.sceneId);
      final affinityGain = choice.fixedEffects || authoredAnchor
          ? choice.contactDelta
          : choice.contactDelta +
              (choice.isRisky ? CampusBalanceConfig.riskSuccessAffinityBonus : 0);
      final target = choice.isRisky ? onSuccess : guaranteed;
      _add(target, 'affinity', affinityGain);
    }

    final guaranteedOrdered = _orderedMap(guaranteed);
    final onSuccessOrdered =
        choice.isRisky ? _orderedMap(onSuccess) : const <String, int>{};

    final guaranteedEnergy = guaranteedOrdered['energy'] ?? 0;
    final drainsEnergy = actionId != 'rest' &&
        guaranteedEnergy < 0 &&
        run.energy < -guaranteedEnergy;

    return CampusChoicePreview(
      guaranteed: guaranteedOrdered,
      onSuccess: onSuccessOrdered,
      drainsEnergy: drainsEnergy,
      grantItemId: choice.grantItemId,
    );
  }

  /// Automatically aggregates stat ranges for a dashboard action/event card
  /// from its resolved [DialogueScene] (or base action for rest/meals).
  static CampusActionCardPreview previewActionCard(
    CampusRun run, {
    required String actionId,
    required String? sceneSource,
    DialogueScene? resolvedScene,
  }) {
    final meal = CampusRecoveryMeal.forSource(sceneSource);
    final mealPrice = actionId == 'meal'
        ? CampusRoguelikeEngine.recoveryMealPrice(run, meal)
        : 0;
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    final mealRecovery = mealPrice > 0
        ? (cap - run.energy).clamp(0, CampusBalanceConfig.mealRecoveryEnergy)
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
        .where((c) => choiceMeetsStatRequirements(run, c))
        .toList();
    final choices =
        unlockedChoices.isNotEmpty ? unlockedChoices : resolvedScene.choices;
    final hasRisk = choices.any((c) => c.isRisky);

    final perStatValues = <String, List<int>>{};
    for (final choice in choices) {
      final preview = previewChoice(
        run,
        resolvedScene,
        choice,
        actionId: actionId,
        sceneSource: sceneSource,
        includeBaseAction: true,
      );
      // Merge guaranteed + onSuccess to reflect the choice's expected outcome
      // on the card summary.
      final combined = <String, int>{...preview.guaranteed};
      for (final entry in preview.onSuccess.entries) {
        _add(combined, entry.key, entry.value);
      }
      for (final entry in combined.entries) {
        if (entry.value == 0) continue;
        perStatValues.putIfAbsent(entry.key, () => []).add(entry.value);
      }
    }

    final ranges = <String, CampusStatRange>{};
    for (final stat in campusStatDisplayOrder) {
      final values = perStatValues[stat];
      if (values == null || values.isEmpty) continue;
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
