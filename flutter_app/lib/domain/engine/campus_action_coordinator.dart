import '../models/campus_career.dart';
import '../models/campus_content_tag.dart';
import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_relationship.dart';
import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import '../events/event_registry.dart';
import 'campus_balance_config.dart';
import 'campus_dialogue_engine.dart';
import 'campus_engine.dart';
import 'campus_if_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_catalog.dart' show campusNetworkContactForAction;

class CampusEncounterContact {
  const CampusEncounterContact({
    required this.id,
    required this.bond,
    required this.name,
  });

  final String id;
  final CampusBond bond;
  final RelationshipCopy name;
}

class CampusActionRequest {
  const CampusActionRequest({
    required this.previousRun,
    required this.actionId,
    required this.scene,
    required this.choice,
    required this.sceneSource,
    this.pendingEventId,
    this.pendingTaskCardId,
    this.pendingTargetContactId,
    this.contact,
    this.storyEffect,
    this.rng,
  });

  final CampusRun previousRun;
  final String actionId, sceneSource;
  final DialogueScene scene;
  final DialogueChoice choice;
  final String? pendingEventId, pendingTargetContactId;
  final int? pendingTaskCardId;
  final CampusEncounterContact? contact;
  final CampusStoryEffect? storyEffect;
  final Random? rng;
}

class CampusPreparedAction {
  CampusPreparedAction._({
    required this.draft,
    required this.settlement,
    required this.risk,
    required this.episode,
    required this.addedEpisode,
    required this.firstMeeting,
    required this.exhaustedBeforeAction,
    required this.previousWeek,
    required CampusPhase previousPhase,
    required List<int> before,
    required List<int> beforeChoice,
    required List<int> afterChoice,
    required Set<String> ownedBefore,
    required Map<String, int> stacksBefore,
    required int sparksBefore,
    required String actionId,
    required DialogueChoice choice,
    required bool hasContact,
  })  : _previousPhase = previousPhase,
        _before = List.unmodifiable(before),
        _beforeChoice = List.unmodifiable(beforeChoice),
        _afterChoice = List.unmodifiable(afterChoice),
        _ownedBefore = Set.unmodifiable(ownedBefore),
        _stacksBefore = Map.unmodifiable(stacksBefore),
        _sparksBefore = sparksBefore,
        _actionId = actionId,
        _choice = choice,
        _hasContact = hasContact;

  final CampusRun draft;
  final CampusActionSettlement settlement;
  final DialogueRiskResolution? risk;
  final CampusRelationshipEpisode? episode;
  final bool addedEpisode, firstMeeting, exhaustedBeforeAction;
  final int previousWeek;
  final CampusPhase _previousPhase;
  final List<int> _before, _beforeChoice, _afterChoice;
  final Set<String> _ownedBefore;
  final Map<String, int> _stacksBefore;
  final int _sparksBefore;
  final String _actionId;
  final DialogueChoice _choice;
  final bool _hasContact;
}

class CampusActionReceipt {
  CampusActionReceipt._({
    required Map<String, int> choiceChanges,
    required this.choiceRecovery,
    required Map<String, int> actionChanges,
    required Map<String, int> weekChanges,
    required List<(String, int)> drops,
    required this.risk,
    required this.inspired,
    required this.sparkLabel,
    required this.sparkBreakdown,
    required Map<String, (int, int)> sparkGains,
    required this.wellRestedBuff,
    required this.showSparkTip,
    required this.surprise,
    required this.affinityChange,
    required this.giftItemId,
  })  : choiceChanges = Map.unmodifiable(choiceChanges),
        actionChanges = Map.unmodifiable(actionChanges),
        weekChanges = Map.unmodifiable(weekChanges),
        drops = List.unmodifiable(drops),
        sparkGains = Map.unmodifiable(sparkGains);

  final Map<String, int> choiceChanges, actionChanges, weekChanges;
  final int choiceRecovery, affinityChange;
  final List<(String, int)> drops;
  final DialogueRiskResolution? risk;
  final bool inspired, wellRestedBuff, showSparkTip, surprise;
  final String? sparkLabel, giftItemId;
  final CampusSparkBreakdown? sparkBreakdown;
  final Map<String, (int, int)> sparkGains;
}

/// Prepares a draft, then summarizes the result after the caller has saved it.
class CampusActionCoordinator {
  const CampusActionCoordinator._();

  static CampusPreparedAction? prepareChoice(CampusActionRequest request) {
    final CampusActionRequest(
      :previousRun,
      :actionId,
      :scene,
      :choice,
      sceneSource: source,
      :pendingEventId,
      :pendingTaskCardId,
      :pendingTargetContactId,
      :contact,
      :storyEffect,
      :rng,
    ) = request;
    if (!choiceMeetsStatRequirements(previousRun, choice)) return null;
    final before = _stats(previousRun);
    final previousWeek = previousRun.totalWeekPlayed;
    final previousPhase = previousRun.phase;
    final ownedBefore = previousRun.ownedItemIds.toSet();
    final stacksBefore = Map<String, int>.of(previousRun.consumables);
    final sparksBefore =
        previousRun.roguelikeCounters['performanceexceptional'] ?? 0;
    final draft = CampusRun.fromJson(previousRun.toJson());
    final approved = approvedCampusEventsById[scene.sceneId];
    final meal = CampusRecoveryMeal.forSource(source);
    final exhaustedBeforeAction = approved == null &&
        actionId != 'rest' &&
        draft.energy <
            CampusRoguelikeEngine.actionEnergyCost(draft, actionId, meal: meal);
    if (exhaustedBeforeAction) {
      return CampusPreparedAction._(
        draft: draft,
        settlement: CampusActionSettlement(
          taskCardId: pendingTaskCardId,
          meal: meal,
          energyBeforeChoice: draft.energy,
        ),
        risk: null,
        episode: null,
        addedEpisode: false,
        firstMeeting: false,
        exhaustedBeforeAction: true,
        previousWeek: previousWeek,
        previousPhase: previousPhase,
        before: before,
        beforeChoice: before,
        afterChoice: before,
        ownedBefore: ownedBefore,
        stacksBefore: stacksBefore,
        sparksBefore: sparksBefore,
        actionId: actionId,
        choice: choice,
        hasContact: false,
      );
    }
    if (approved == null) draft.markSceneSeen(source);
    if (pendingEventId case final eventId? when eventId != source) {
      draft.markSceneSeen(eventId);
    }
    final beforeChoice = _stats(draft);
    final energyBeforeChoice = draft.energy;
    final performance = CampusSparkEngine.canRollSpark(actionId)
        ? CampusSparkEngine.prepareActionPerformance(draft, actionId, rng: rng)
        : null;
    final sparkContext = performance?.sparkContext;
    final sparkMultiplier =
        performance?.tier == RoguelikePerformanceTier.exceptional
            ? performance!.gainMultiplier
            : 1.0;
    // Use the same pre-reward stats shown in the choice preview.
    final risk = resolveDialogueRisk(previousRun, choice, rng: rng);
    recordCampusPlannerExtraApUse(draft, actionId);
    storyEffect?.call(draft, sparkMultiplier, sparkContext);
    int linkedAffinity() {
      final id = choice.requiredContactId ??
          (scene.sceneId.startsWith('regular:')
              ? campusNetworkContactForAction(
                  draft, scene.sceneId.substring('regular:'.length),
                  contactId: pendingTargetContactId ?? contact?.id)
              : scene.contactId);
      if (id == null) return 0;
      final contactId = id == 'crush' ? draft.activeCrushId : id;
      return draft.socialNetwork[contactId]?.familiarityPoints ?? 0;
    }

    final affinityBefore = linkedAffinity();
    if (approved != null) {
      settleApprovedCampusOption(draft, approved, actionId, source, choice,
          earnedRewards:
              risk == null || risk.outcome == DialogueRiskOutcome.success,
          energyCap: CampusRoguelikeEngine.energyMaxForRun(draft),
          sparkMultiplier: sparkMultiplier,
          sparkContext: sparkContext);
      if (risk != null) {
        recordApprovedDialogueRisk(draft, choice, risk,
            researchAction: actionId == 'research');
      }
    } else {
      applyDialogueChoice(draft, scene, choice,
          riskResolution: risk,
          sparkMultiplier: sparkMultiplier,
          sparkContext: sparkContext,
          labMomentumConsumedByAction: actionId == 'research',
          targetContactId: pendingTargetContactId ?? contact?.id);
    }
    final earnedAffinity = linkedAffinity() - affinityBefore;
    final afterChoice = _stats(draft);
    final extra = campusExtraEventsById[pendingEventId];
    final romanticDate = choice.tags.contains(CampusContentTag.romanticDate);
    final episode = contact == null
        ? null
        : CampusRelationshipEpisode(
            id: 'encounter:${draft.totalWeekPlayed}:${previousRun.counters.actionSlot}:${scene.sceneId}',
            bond: contact.bond,
            contact: contact.name,
            title: approved?.title ??
                (extra == null
                    ? _encounterActionTitle(actionId)
                    : extra.titleFor(draft)),
            message: (scene.linesEn.join(' '), scene.linesZh.join(' ')),
            action: (choice.labelEn, choice.labelZh),
            success: (
              risk?.feedbackEn ?? choice.resultTextEn,
              risk?.feedbackZh ?? choice.resultTextZh
            ),
            affinity: switch (risk?.outcome) {
              _ when romanticDate => switch (risk?.outcome) {
                  DialogueRiskOutcome.success => 2,
                  DialogueRiskOutcome.miss => -1,
                  _ => 0,
                },
              _ when risk?.outcome == DialogueRiskOutcome.miss => 0,
              _ when approved != null => earnedAffinity,
              _ when earnedAffinity != 0 => earnedAffinity,
              _ => choice.contactDelta != 0
                  ? choice.contactDelta
                  : (choice.statDeltas['social'] ?? 0),
            },
            romanticOutcome: !romanticDate
                ? null
                : switch (risk?.outcome) {
                    DialogueRiskOutcome.success => 'date',
                    DialogueRiskOutcome.miss => 'rejection',
                    _ => null,
                  },
          );
    final history = contact == null
        ? null
        : draft.studentHistory.putIfAbsent(contact.id, () => []);
    final firstMeeting =
        contact?.bond != CampusBond.mentor && (history?.isEmpty ?? false);
    final added = episode != null &&
        history != null &&
        !history.any((entry) => entry.id == episode.id);
    if (added) history.add(episode);

    if (pendingEventId case final eventId?) {
      completeCampusExtraEvent(draft, eventId,
          successful: risk?.outcome != DialogueRiskOutcome.miss);
      draft.counters.randomEventHandledCount++;
    }
    final tags = {
      ...choice.tags,
      ...?campusExtraEventsById[pendingEventId ?? source]?.tags,
      ...?approved?.tags,
    };
    if (actionId != 'meal' && tags.contains(CampusContentTag.mealOuting)) {
      draft.counters.mealOutingCount++;
    }
    _recordRoguelikeCareerWeek(
      draft,
      actionId: actionId,
      source: source,
      choice: choice,
      approved: approved,
      extra: extra,
      pendingEventId: pendingEventId,
      romanticDate: romanticDate,
    );
    if (approved == null && tags.contains(CampusContentTag.crossMajor)) {
      draft.roguelikeCounters.update(
        'crossMajorCourseCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return CampusPreparedAction._(
      draft: draft,
      settlement: CampusActionSettlement(
        taskCardId: pendingTaskCardId,
        actionFlipped: risk?.outcome == DialogueRiskOutcome.miss,
        meal: meal,
        approvedChoiceApplied: approved != null,
        energyBeforeChoice: energyBeforeChoice,
        performance: performance,
      ),
      risk: risk,
      episode: episode,
      addedEpisode: added,
      firstMeeting: firstMeeting,
      exhaustedBeforeAction: false,
      previousWeek: previousWeek,
      previousPhase: previousPhase,
      before: before,
      beforeChoice: beforeChoice,
      afterChoice: afterChoice,
      ownedBefore: ownedBefore,
      stacksBefore: stacksBefore,
      sparksBefore: sparksBefore,
      actionId: actionId,
      choice: choice,
      hasContact: contact != null,
    );
  }

  static CampusActionReceipt summarizeSettlement(
    CampusPreparedAction prepared,
    CampusRun settled, {
    CampusSparkContext? settledSpark,
    int actionEnergyCost = 0,
    int actionGain = 0,
  }) {
    final before = prepared._before;
    final beforeChoice = prepared._beforeChoice;
    final afterChoice = prepared._afterChoice;
    final previousWeek = prepared.previousWeek;
    final previousPhase = prepared._previousPhase;
    final choice = prepared._choice;
    final actionId = prepared._actionId;
    final ownedBefore = prepared._ownedBefore;
    final stacksBefore = prepared._stacksBefore;
    final sparksBefore = prepared._sparksBefore;
    final risk = prepared.risk;
    final sparkContext =
        settledSpark ?? prepared.settlement.performance?.sparkContext;
    final choiceChanges = _statChanges(beforeChoice, afterChoice);
    final choiceRecovery = risk?.outcome == DialogueRiskOutcome.miss
        ? 0
        : ((choiceChanges['energy'] ?? 0) - (choice.statDeltas['energy'] ?? 0))
            .clamp(0, choice.energyRecovery);
    if (choiceRecovery > 0) {
      final energy = (choiceChanges['energy'] ?? 0) - choiceRecovery;
      if (energy == 0) {
        choiceChanges.remove('energy');
      } else {
        choiceChanges['energy'] = energy;
      }
    }
    final after = _stats(settled);
    final actionChanges = _statChanges(afterChoice, after);
    final weekChanges = <String, int>{};
    if (previousWeek != settled.totalWeekPlayed ||
        previousPhase != settled.phase) {
      const energyIndex = 3;
      final energyCost = actionEnergyCost;
      final recovery =
          after[energyIndex] - afterChoice[energyIndex] + energyCost;
      if (recovery != 0) weekChanges['energy'] = recovery;
      if (actionId == 'rest') {
        final academic = actionChanges.remove('academic');
        if (academic != null && academic != 0) weekChanges['academic'] = academic;
      }
      if (energyCost != 0) {
        actionChanges['energy'] = -energyCost;
      } else {
        actionChanges.remove('energy');
      }
      const moneyIndex = 4;
      final gain = actionId == 'work' ? actionGain : 0;
      final funds = after[moneyIndex] - afterChoice[moneyIndex] - gain;
      if (funds != 0) weekChanges['money'] = funds;
      if (gain != 0) {
        actionChanges['money'] = gain;
      } else {
        actionChanges.remove('money');
      }
    }
    for (final entry in _statChanges(before, beforeChoice).entries) {
      actionChanges.update(entry.key, (value) => value + entry.value,
          ifAbsent: () => entry.value);
    }
    actionChanges.removeWhere((_, value) => value == 0);
    final drops = <(String, int)>[
      for (final id in settled.ownedItemIds)
        if (!ownedBefore.contains(id)) (id, 1),
      for (final entry in settled.consumables.entries)
        if (entry.value > (stacksBefore[entry.key] ?? 0))
          (entry.key, entry.value - (stacksBefore[entry.key] ?? 0)),
    ];
    final inspired =
        (settled.roguelikeCounters['performanceexceptional'] ?? 0) >
            sparksBefore;
    final sparkCounters = settled.roguelikeCounters;
    final spark = inspired
        ? CampusSparkEngine.sparkMultiplierLabel(
            ((sparkContext?.breakdown.totalMultiplier ??
                            CampusSparkAndTaskBalance.baseSparkMultiplier) *
                        100)
                    .round() /
                100)
        : null;
    final surprise =
        drops.any((drop) => drop.$1 == settled.lastSurpriseDropItemId);
    final giftId = prepared._hasContact &&
            choice.moneyDelta >= 0 &&
            campusDailyItemSources[choice.choiceId] == null
        ? choice.grantItemId
        : null;
    return CampusActionReceipt._(
      choiceChanges: choiceChanges,
      choiceRecovery: choiceRecovery,
      actionChanges: actionChanges,
      weekChanges: weekChanges,
      drops: drops,
      risk: risk,
      inspired: inspired,
      sparkLabel: spark,
      sparkBreakdown: inspired ? sparkContext?.breakdown : null,
      sparkGains: {
        if (inspired && sparkContext != null)
          for (final entry in sparkContext.boosted.entries)
            entry.key: (sparkContext.base[entry.key] ?? 0, entry.value),
      },
      wellRestedBuff:
          actionId == 'rest' && settled.counters.wellRestedActions > 0,
      showSparkTip:
          inspired && (sparkCounters['performanceexceptional'] ?? 0) <= 2,
      surprise: surprise,
      affinityChange: prepared.addedEpisode ? prepared.episode!.affinity : 0,
      giftItemId: giftId,
    );
  }

  static List<int> _stats(CampusRun run) =>
      [run.academic, run.tech, run.social, run.energy, run.money];

  static Map<String, int> _statChanges(List<int> before, List<int> after) {
    const stats = ['academic', 'tech', 'social', 'energy', 'money'];
    return {
      for (var i = 0; i < stats.length; i++)
        if (after[i] != before[i]) stats[i]: after[i] - before[i],
    };
  }
}

RelationshipCopy _encounterActionTitle(String action) => switch (action) {
      'class' => ('Coursework', '课业'),
      'research' => ('Research project', '科研项目'),
      'work' => ('Campus shift', '校园兼职'),
      'meal' => ('Meal together', '一起吃饭'),
      'rest' => ('Back at the dorm', '回宿舍休息'),
      _ => ('Campus encounter', '校园偶遇'),
    };

void _recordRoguelikeCareerWeek(
  CampusRun draft, {
  required String actionId,
  required String source,
  required DialogueChoice choice,
  required ScheduledCampusStory? approved,
  required QueuedCampusStory? extra,
  required String? pendingEventId,
  required bool romanticDate,
}) {
  final round = draft.totalWeekPlayed;
  if (round <= 0) return;
  final existing = draft.careerWeeks[round];
  final actions = List<CampusWeekAction>.of(existing?.actions ?? const []);
  final isRest = actionId == 'rest';
  final metric = romanticDate
      ? 'romance'
      : switch (actionId) {
          'class' => 'academic',
          'research' => 'research',
          'rest' => 'rest',
          _ => 'life',
        };
  final eventTitle = approved?.title ?? extra?.titleFor(draft);
  final baseTitle = eventTitle ?? _encounterActionTitle(actionId);
  final choiceEn = choice.labelEn.trim();
  final choiceZh = choice.labelZh.trim();
  final actionEn = eventTitle != null
      ? (choiceEn.isEmpty ? baseTitle.$1 : '${baseTitle.$1} · $choiceEn')
      : (choiceEn.isEmpty ? baseTitle.$1 : choiceEn);
  final actionZh = eventTitle != null
      ? (choiceZh.isEmpty ? baseTitle.$2 : '${baseTitle.$2} · $choiceZh')
      : (choiceZh.isEmpty ? baseTitle.$2 : choiceZh);
  final recordedId = pendingEventId ?? (approved?.id ?? source);
  if (!isRest) {
    actions.add((
      id: recordedId,
      en: actionEn,
      zh: actionZh,
      metric: metric,
      slots: 1,
    ));
  }
  final isSpecialEvent = pendingEventId != null || approved != null;
  final updated = CampusCareerWeek(
    round: round,
    actions: actions,
    rest: (existing?.rest ?? 0) + (isRest ? 1 : 0),
    switches: existing?.switches ?? 0,
    eventId: existing?.eventId ?? (isSpecialEvent ? recordedId : null),
    eventEn: existing?.eventEn ?? (isSpecialEvent ? baseTitle.$1 : null),
    eventZh: existing?.eventZh ?? (isSpecialEvent ? baseTitle.$2 : null),
    reply: existing?.reply ?? (isSpecialEvent ? 'take' : null),
  )
    ..grades = Map<String, int>.of(existing?.grades ?? const {})
    ..stats = {
      'academic': draft.academic,
      'tech': draft.tech,
      'social': draft.social,
      'money': draft.money,
    }
    ..interactionId = existing?.interactionId
    ..interactionScore = existing?.interactionScore ?? 0;
  draft.careerWeeks[round] = updated;
}
