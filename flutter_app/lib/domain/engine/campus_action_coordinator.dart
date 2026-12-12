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
import 'campus_spark_engine.dart';
import 'campus_fallback_policy.dart';
import 'campus_if_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_social.dart'
    show campusRelationshipContactId;
import 'campus_gameplay_action_rules.dart';
import 'campus_gameplay_models.dart';
import 'campus_task_board.dart';

class CampusEncounterContact {
  const CampusEncounterContact({
    required this.id,
    required this.rosterId,
    required this.bond,
    required this.name,
  });

  final String id;
  final String? rosterId;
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
    this.recordedScene,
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
  final CampusRecordedScene? recordedScene;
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
    this.affinityByContact = const {},
    int choiceRecovery = 0,
    String? giftContactId,
  })  : _previousPhase = previousPhase,
        _before = List.unmodifiable(before),
        _beforeChoice = List.unmodifiable(beforeChoice),
        _afterChoice = List.unmodifiable(afterChoice),
        _ownedBefore = Set.unmodifiable(ownedBefore),
        _stacksBefore = Map.unmodifiable(stacksBefore),
        _sparksBefore = sparksBefore,
        _actionId = actionId,
        _choice = choice,
        _hasContact = hasContact,
        _choiceRecovery = choiceRecovery,
        _giftContactId = giftContactId;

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
  final int _choiceRecovery;
  final String? _giftContactId;
  final Map<String, int> affinityByContact;
}

class CampusActionReceipt {
  CampusActionReceipt._({
    required Map<String, int> statChanges,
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
    required this.affinityByContact,
    required this.giftItemId,
    required this.giftContactId,
    List<CampusFlowComboMilestoneResult> hitMilestones = const [],
  })  : statChanges = Map.unmodifiable(statChanges),
        choiceChanges = Map.unmodifiable(choiceChanges),
        actionChanges = Map.unmodifiable(actionChanges),
        weekChanges = Map.unmodifiable(weekChanges),
        drops = List.unmodifiable(drops),
        sparkGains = Map.unmodifiable(sparkGains),
        hitMilestones = List.unmodifiable(hitMilestones);

  final Map<String, int> statChanges, choiceChanges, actionChanges, weekChanges;
  final int choiceRecovery;
  final Map<String, int> affinityByContact;
  int get affinityChange => affinityByContact.values.fold(0, (sum, n) => sum + n);
  final List<(String, int)> drops;
  final DialogueRiskResolution? risk;
  final bool inspired, wellRestedBuff, showSparkTip, surprise;
  final String? sparkLabel, giftItemId, giftContactId;
  final CampusSparkBreakdown? sparkBreakdown;
  final Map<String, (int, int)> sparkGains;
  final List<CampusFlowComboMilestoneResult> hitMilestones;
}

/// Prepares a draft, then summarizes the result after the caller has saved it.
class CampusActionCoordinator {
  const CampusActionCoordinator._();

  static int _mealCharge(CampusRun run, String? actionId, String? sceneSource,
      ScheduledCampusStory? approved, {bool choiceOnlyRewards = false}) =>
      actionId == 'meal' && approved == null && !choiceOnlyRewards
          ? CampusActionRules.recoveryMealPrice(
              run, CampusRecoveryMeal.forSource(sceneSource))
          : 0;

  static int _actionCharge(CampusRun run, String actionId,
          CampusRecoveryMeal meal, ScheduledCampusStory? approved) =>
      actionId == 'rest'
          ? 0
          : approved != null
              ? CampusActionRules.weeklyFatigueSurcharge(run)
              : CampusActionRules.actionEnergyCost(run, actionId, meal: meal);

  static int requiredMoneyForChoice(
    CampusRun run,
    DialogueScene scene,
    DialogueChoice choice, {
    String? actionId,
    String? sceneSource,
  }) {
    final mealPrice = _mealCharge(
      run,
      actionId,
      sceneSource,
      approvedCampusEventsById[scene.sceneId],
      choiceOnlyRewards: campusChoiceUsesChoiceOnlyRewards(
        actionId: actionId,
        scene: scene,
        choice: choice,
      ),
    );
    return max(choice.requiredStats['money'] ?? 0,
        mealPrice + dialogueChoiceRequiredCash(run, choice));
  }

  static int minimumMoneyForScene(
    CampusRun run,
    DialogueScene scene, {
    required String actionId,
    required String sceneSource,
    String? actorContactId,
  }) {
    if (scene.choices.isEmpty) {
      return _mealCharge(
          run, actionId, sceneSource, approvedCampusEventsById[scene.sceneId]);
    }
    final availableWithoutCashCheck = scene.choices.where((choice) =>
        dialogueChoiceCanReceivePaidItem(run, choice) &&
        choiceStatChecks(run, choice,
                sceneActorContactId: actorContactId ?? scene.contactId)
            .every((check) => check.stat == 'money' || check.met));
    final pricedChoices = availableWithoutCashCheck.isEmpty
        ? scene.choices
        : availableWithoutCashCheck;
    return pricedChoices
        .map((choice) => requiredMoneyForChoice(run, scene, choice,
            actionId: actionId, sceneSource: sceneSource))
        .reduce(min);
  }

  static bool canChoose(CampusRun run, DialogueScene scene, DialogueChoice choice,
      {String? actionId, String? sceneSource, String? actorContactId}) {
    final ifStage =
        sceneSource == null ? null : campusIfStageFromSceneId(sceneSource);
    if (ifStage != null &&
        (scene.sceneId != sceneSource ||
            campusNextIfStage(run, ifStage.routeId) != ifStage.stage)) {
      return false;
    }
    final approved = approvedCampusEventsById[scene.sceneId];
    final isZeroEnergyStory = scene.isMilestoneScene ||
        (sceneSource != null && sceneSource.startsWith('network_milestone:'));
    final isStory = !isZeroEnergyStory &&
        (scene.isSpecialStoryScene ||
            campusEventRegistry.byId.containsKey(scene.sceneId));
    return run.money >=
            requiredMoneyForChoice(run, scene, choice,
                actionId: actionId, sceneSource: sceneSource) &&
        (!isStory || actionId == null ||
            run.energy >= _actionCharge(run, actionId,
                CampusRecoveryMeal.forSource(sceneSource), approved)) &&
        dialogueChoiceCanReceivePaidItem(run, choice) &&
        choiceMeetsStatRequirements(run, choice,
            sceneActorContactId: actorContactId ?? scene.contactId);
  }

  static void _recordWeeklyEventDone(
    CampusRun run,
    String actionId,
    String source, {
    required bool approved,
    String? targetContactId,
  }) {
    final week = run.totalWeekPlayed;
    run.roguelikeCounters[CampusActionRules.weeklyEventDoneKey(actionId, source)] =
        week;
    if (source == 'peerInvite' && targetContactId != null) {
      run.roguelikeCounters[CampusActionRules.weeklyEventDoneKey(
          'social', 'peerInvite:$targetContactId')] = week;
    }
    if (!approved) return;
    final coreSource = switch (actionId) {
      'class' => 'gcc',
      'life' => 'baySunset',
      'club' => 'expo',
      'social' || 'meal' => 'peerMeal',
      _ => null,
    };
    if (coreSource != null) {
      run.roguelikeCounters[CampusActionRules.weeklyEventDoneKey(
          actionId, coreSource)] = week;
    }
  }

  static CampusRun? prepareBlockedEvent(
    CampusRun run,
    DialogueScene scene, {
    required String actionId,
    required String sceneSource,
    String? actorContactId,
    String? pendingEventId,
    String? pendingTargetContactId,
    CampusStoryEffect? storyEffect,
  }) {
    final ifStage = campusIfStageFromSceneId(sceneSource);
    if (ifStage != null &&
        campusNextIfStage(run, ifStage.routeId) != ifStage.stage) {
      return null;
    }
    if (scene.choices.any((choice) => canChoose(run, scene, choice,
        actionId: actionId,
        sceneSource: sceneSource,
        actorContactId: actorContactId))) {
      return null;
    }
    final draft = CampusRun.fromJson(run.toJson());
    final resolvedActorContactId = actorContactId ?? scene.contactId;
    final blockedOnlyByResources = scene.choices.any((choice) =>
        dialogueChoiceCanReceivePaidItem(run, choice) &&
        choiceMeetsStatRequirements(run, choice,
            sceneActorContactId: resolvedActorContactId));
    if (run.money < minimumMoneyForScene(run, scene,
            actionId: actionId,
            sceneSource: sceneSource,
            actorContactId: resolvedActorContactId) ||
        (blockedOnlyByResources &&
            (scene.isMilestoneScene ||
                sceneSource.startsWith('network_milestone:')))) {
      return draft;
    }
    final approved = approvedCampusEventsById[scene.sceneId];
    if (approved != null) {
      completeApprovedCampusEvent(draft, approved, actionId, sceneSource);
    } else {
      draft.markSceneSeen(sceneSource);
    }
    final week = draft.totalWeekPlayed;
    if (pendingEventId != null) {
      skipCampusExtraEvent(draft, pendingEventId);
    } else {
      _recordWeeklyEventDone(draft, actionId, sceneSource,
          approved: approved != null, targetContactId: pendingTargetContactId);
    }
    if (ifStage case (routeId: final route, :final stage)) {
      final prefix = switch (stage) {
        1 => 'ifSkipped',
        2 => 'ifSkippedStage2',
        _ => 'ifSkippedStage3',
      };
      draft.addMemory('$prefix:$route:$week');
    }
    return draft;
  }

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
      :recordedScene,
      :storyEffect,
      :rng,
    ) = request;
    final sceneActorContactId =
        contact?.id ?? pendingTargetContactId ?? scene.contactId;
    if (!canChoose(
      previousRun,
      scene,
      choice,
      actionId: actionId,
      sceneSource: source,
      actorContactId: sceneActorContactId,
    )) {
      return null;
    }
    final before = _stats(previousRun);
    final previousWeek = previousRun.totalWeekPlayed;
    final previousPhase = previousRun.phase;
    final ownedBefore = previousRun.ownedItemIds.toSet();
    final stacksBefore = Map<String, int>.of(previousRun.consumables);
    final sparksBefore =
        previousRun.roguelikeCounters['performanceexceptional'] ?? 0;
    final draft = CampusRun.fromJson(previousRun.toJson());
    final approved = approvedCampusEventsById[scene.sceneId];
    final choiceOnlyRewards = campusChoiceUsesChoiceOnlyRewards(
      actionId: actionId,
      scene: scene,
      choice: choice,
    );
    final meal = CampusRecoveryMeal.forSource(source);
    final mealCost = _mealCharge(previousRun, actionId, source, approved,
        choiceOnlyRewards: choiceOnlyRewards);
    final actionCost = _actionCharge(draft, actionId, meal, approved);
    final exhaustedBeforeAction = actionId != 'rest' && draft.energy < actionCost;
    if (approved == null) draft.markSceneSeen(source);
    if (pendingEventId case final eventId? when eventId != source) {
      draft.markSceneSeen(eventId);
    }
    if (pendingEventId == null) {
      _recordWeeklyEventDone(draft, actionId, source,
          approved: approved != null, targetContactId: pendingTargetContactId);
    }
    if ((pendingTargetContactId != null &&
            pendingTargetContactId.startsWith('professor:')) ||
        source == 'officeMap') {
      draft.counters.lastProfessorVisitWeek = draft.totalWeekPlayed;
    }
    final beforeChoice = _stats(draft);
    final energyBeforeChoice = draft.energy;
    final statsBeforeChoice = RoguelikeStats(
      academic: draft.academic,
      energy: draft.energy,
      tech: draft.tech,
      social: draft.social,
      money: draft.money,
    );
    final performance = !choiceOnlyRewards && CampusSparkEngine.canRollSpark(actionId)
        ? CampusSparkEngine.prepareActionPerformance(draft, actionId, rng: rng)
        : null;
    final sparkContext = performance?.sparkContext;
    final sparkMultiplier = performance?.gainMultiplier ?? 1.0;
    // Use the same pre-reward stats shown in the choice preview.
    final risk = resolveDialogueRisk(
      previousRun,
      choice,
      rng: rng,
      sceneActorContactId: sceneActorContactId,
    );
    recordCampusPlannerExtraApUse(draft, actionId);
    storyEffect?.call(draft, sparkMultiplier, sparkContext);
    final actionContactId = contact?.id ?? pendingTargetContactId;
    if (actionId == 'research') {
      final mentorId = contact == null
          ? campusRelationshipContactId(draft, pendingTargetContactId)
          : contact.rosterId;
      if (mentorId != null &&
          mentorId.startsWith('professor:') &&
          mentorId != 'professor:@active') {
        final resolvedMentorName = mentorId.substring('professor:'.length);
        draft.addResearchMentor(resolvedMentorName, setActive: true);
        draft.roguelikeCounters.update(
          'researchWithProf:$resolvedMentorName',
          (v) => v + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final affinityTarget = campusResolveChoiceAffinityTarget(
      draft,
      scene,
      choice,
      actorId: actionContactId,
    );
    final beforeAffinity = {
      for (final entry in previousRun.socialNetwork.entries)
        entry.key: entry.value.familiarityPoints,
    };
    var choiceRecovery = 0;
    if (approved != null) {
      final earnedRewards =
          risk == null || risk.outcome != DialogueRiskOutcome.miss;
      final rewardScale = risk?.outcome == DialogueRiskOutcome.nearMiss
          ? CampusBalanceConfig.approvedNearMissRewardMultiplier
          : 1.0;
      settleApprovedCampusOption(draft, approved, actionId, source, choice,
          earnedRewards: earnedRewards,
          rewardScale: rewardScale,
          energyCap: CampusActionRules.energyMaxForRun(draft),
          sparkMultiplier: sparkMultiplier,
          sparkContext: sparkContext);
      if (earnedRewards &&
          choice.contactDelta > 0 &&
          affinityTarget.choiceContactId != null) {
        applyCampusDialogueChoiceAffinity(
          draft,
          affinityTarget.choiceContactId!,
          approved.id,
          choice.contactDelta,
        );
      }
      if (risk != null) {
        recordApprovedDialogueRisk(draft, choice, risk,
            researchAction: actionId == 'research');
      }
    } else {
      choiceRecovery = applyDialogueChoice(draft, scene, choice,
          riskResolution: risk,
          sparkMultiplier: sparkMultiplier,
          sparkContext: sparkContext,
          labMomentumConsumedByAction: actionId == 'research',
          targetContactId: actionContactId,
          reservedMealMoney: mealCost);
    }
    final affinityByContact = <String, int>{};
    for (final entry in draft.socialNetwork.entries) {
      final change = entry.value.familiarityPoints - (beforeAffinity[entry.key] ?? 0);
      if (change != 0) affinityByContact[entry.key] = change;
    }
    final afterChoice = _stats(draft);
    final extra = campusExtraEventsById[pendingEventId];
    final romanticDate = choice.tags.contains(CampusContentTag.romanticDate);
    final contactLedgerId = contact?.rosterId;
    final episodeAffinity = contactLedgerId == null
        ? 0
        : affinityByContact[contactLedgerId] ?? 0;
    final resolvedGiftContactId = affinityTarget.choiceContactId ??
        affinityTarget.regularNetworkContactId ??
        contactLedgerId;
    final episode = contact == null || contactLedgerId == null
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
            affinity: episodeAffinity,
            // Affinity resolved via unified affinityTarget above.
            romanticOutcome: !romanticDate
                ? null
                : switch (risk?.outcome) {
                    DialogueRiskOutcome.success => 'date',
                    DialogueRiskOutcome.miss => 'rejection',
                    _ => null,
                  },
          );
    final history = contactLedgerId == null
        ? null
        : draft.studentHistory.putIfAbsent(contactLedgerId, () => []);
    final firstMeeting = contact?.bond != CampusBond.mentor &&
        contactLedgerId != null &&
        !previousRun.hasMetClassmate(contactLedgerId);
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
      ifScene: scene.isIfScene,
      recordedScene: recordedScene,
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
        choiceOnlyRewards: choiceOnlyRewards,
        ifScene: scene.isIfScene,
        energyBeforeChoice: energyBeforeChoice,
        actionEnergyCost: actionCost,
        statsBeforeChoice: statsBeforeChoice,
        performance: performance,
      ),
      risk: risk,
      episode: episode,
      addedEpisode: added,
      firstMeeting: firstMeeting,
      exhaustedBeforeAction: exhaustedBeforeAction,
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
      affinityByContact: Map.unmodifiable(affinityByContact),
      choiceRecovery: choiceRecovery,
      giftContactId: resolvedGiftContactId,
    );
  }

  static CampusActionReceipt summarizeSettlement(
    CampusPreparedAction prepared,
    CampusRun settled, {
    CampusSparkContext? settledSpark,
    int actionEnergyCost = 0,
    int actionGain = 0,
    List<CampusFlowComboMilestoneResult> hitMilestones = const [],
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
    void setOrRemove(Map<String, int> map, String key, int value) {
      if (value == 0) {
        map.remove(key);
      } else {
        map[key] = value;
      }
    }

    final choiceChanges = _statChanges(beforeChoice, afterChoice);
    final choiceRecovery = prepared._choiceRecovery;
    if (choiceRecovery > 0) {
      setOrRemove(
        choiceChanges,
        'energy',
        (choiceChanges['energy'] ?? 0) - choiceRecovery,
      );
    }
    final after = _stats(settled);
    final actionChanges = _statChanges(afterChoice, after);
    final weekChanges = <String, int>{};
    if (previousWeek != settled.totalWeekPlayed ||
        previousPhase != settled.phase) {
      const energyIndex = 3;
      final totalEnergyDelta = after[energyIndex] - afterChoice[energyIndex];
      final weekEnergyRecovery =
          settled.roguelikeCounters['lastWeekEnergyRecoveryDelta'] ?? 0;
      if (weekEnergyRecovery != 0) weekChanges['energy'] = weekEnergyRecovery;
      final missedStudy = settled.roguelikeCounters['lastWeekMissedStudyDelta'] ?? 0;
      if (missedStudy != 0) {
        weekChanges['academic'] = missedStudy;
        setOrRemove(
          actionChanges,
          'academic',
          (actionChanges['academic'] ?? 0) - missedStudy,
        );
      }
      setOrRemove(actionChanges, 'energy', totalEnergyDelta - weekEnergyRecovery);
      const moneyIndex = 4;
      final allowance = settled.roguelikeCounters['lastWeekAllowanceDelta'] ?? 0;
      final totalMoneyDelta = after[moneyIndex] - afterChoice[moneyIndex];
      if (allowance != 0) weekChanges['money'] = allowance;
      setOrRemove(actionChanges, 'money', totalMoneyDelta - allowance);
    }
    for (final entry in _statChanges(before, beforeChoice).entries) {
      actionChanges.update(entry.key, (value) => value + entry.value,
          ifAbsent: () => entry.value);
    }
    actionChanges.removeWhere((_, value) => value == 0);
    final totalChanges = _statChanges(before, after);
    final milestoneMoney =
        hitMilestones.fold<int>(0, (sum, m) => sum + m.moneyGained);
    final milestoneEnergy =
        hitMilestones.fold<int>(0, (sum, m) => sum + m.energyGained);
    final energyAfterAction = after[3] - (weekChanges['energy'] ?? 0);
    final effectiveMilestoneEnergy =
        energyAfterAction > 0 ? milestoneEnergy : 0;
    final statChanges = <String, int>{};
    for (final stat in const ['academic', 'tech', 'social', 'money', 'energy']) {
      final milestoneDelta = switch (stat) {
        'money' => milestoneMoney,
        'energy' => effectiveMilestoneEnergy,
        _ => 0,
      };
      final delta =
          (totalChanges[stat] ?? 0) - (weekChanges[stat] ?? 0) - milestoneDelta;
      if (delta != 0) statChanges[stat] = delta;
    }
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
            prepared.settlement.performance?.gainMultiplier ??
                sparkContext?.breakdown.totalMultiplier ??
                CampusSparkAndTaskBalance.baseSparkMultiplier)
        : null;
    final surprise =
        drops.any((drop) => drop.$1 == settled.lastSurpriseDropItemId);
    final giftId = (prepared._hasContact || prepared._giftContactId != null) &&
            choice.moneyDelta >= 0 &&
            risk?.outcome != DialogueRiskOutcome.miss &&
            campusDailyItemSources[choice.choiceId] == null
        ? choice.grantItemId
        : null;
    final giftContactId = giftId == null ? null : prepared._giftContactId;
    return CampusActionReceipt._(
      statChanges: statChanges,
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
          actionId == 'rest' &&
          !prepared.settlement.ifScene &&
          settled.counters.wellRestedActions > 0,
      showSparkTip:
          inspired && (sparkCounters['performanceexceptional'] ?? 0) <= 2,
      surprise: surprise,
      affinityByContact: prepared.affinityByContact,
      giftItemId: giftId,
      giftContactId: giftContactId,
      hitMilestones: hitMilestones,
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
      'social' || 'club' || 'life' =>
        ('Campus encounter', '校园偶遇'),
      _ => CampusFallbackPolicy.failMissingConfig(
          'coordinator.encounterAction',
          'Unknown actionId "$action"',
        ),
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
  required bool ifScene,
  required CampusRecordedScene? recordedScene,
}) {
  final round = draft.totalWeekPlayed;
  if (round <= 0) return;
  final existing = draft.careerWeeks[round];
  final actions = List<CampusWeekAction>.of(existing?.actions ?? const []);
  final isRest = actionId == 'rest' && !ifScene;
  final metric = romanticDate
      ? 'romance'
      : switch (actionId) {
          'class' => 'academic',
          'research' => 'research',
          'rest' => ifScene ? 'life' : 'rest',
          'social' || 'club' || 'meal' || 'work' || 'life' =>
            'life',
          _ => CampusFallbackPolicy.failMissingConfig(
              'coordinator.careerWeekMetric',
              'Unknown actionId "$actionId"',
            ),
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
  final recordedId = pendingEventId ?? approved?.id ?? source;
  if (!isRest) {
    actions.add((
      id: recordedId,
      en: actionEn,
      zh: actionZh,
      metric: metric,
      slots: 1,
      visual: recordedScene,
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
