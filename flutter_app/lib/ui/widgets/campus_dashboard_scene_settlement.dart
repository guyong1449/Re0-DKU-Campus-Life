import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/engine/campus_action_coordinator.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_gameplay_models.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/engine/campus_requirements.dart' show CampusWeekEndReason;
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../campus_dashboard_nav_fx.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import 'campus_dashboard_scene_presentation.dart';
import 'campus_dialogue_drop_dialog.dart';
import 'campus_dialogue_settlement_view_data.dart';
import 'campus_event_contact.dart';
import 'campus_weekly_rewards_toast.dart';

bool campusHasEnvyRewind(CampusRun run) =>
    (run.ifProgress['envy']?.stage ?? 0) >= 2;

class CampusDashboardSceneSettlement {
  const CampusDashboardSceneSettlement({
    required ValueGetter<AchievementState> achievementState,
    required bool Function() chainNextWeeklyRoutine,
    required CampusDashboardChromeSession chromeSession,
    required Future<CampusActionMetrics?> Function(String, CampusRun, CampusRun,
            [CampusActionSettlement?])
        commitActionDraft,
    required this.context,
    required ValueGetter<bool> courseSelectionRequired,
    required CampusDashboardEventPresentation
            Function(CampusDashboardActiveScene, {String? choiceId})
        eventPresentation,
    required ValueChanged<CampusRun> maybeShowLowEnergyNotice,
    VoidCallback? maybeShowFriendExtraEvents,
    ValueGetter<String?>? readActiveCampusSlot,
    required ValueGetter<CampusRun? Function()?> readSettledRun,
    required ValueGetter<CampusRun> run,
    required CampusDashboardSceneSession sceneSession,
    required VoidCallback scheduleWeekendShopPrompt,
    required void Function(String?) setJustMet,
    required List<AchievementUnlockToast> Function(AchievementState, CampusRun)
        settledAchievementUnlocks,
    required void Function(VoidCallback) updateDashboard,
    required CampusWeekNotices weekNotices,
  })  : _getAchievementState = achievementState,
        _chainNextWeeklyRoutine = chainNextWeeklyRoutine,
        _chromeSession = chromeSession,
        _commitActionDraft = commitActionDraft,
        _getCourseSelectionRequired = courseSelectionRequired,
        _eventPresentation = eventPresentation,
        _maybeShowLowEnergyNotice = maybeShowLowEnergyNotice,
        _maybeShowFriendExtraEvents = maybeShowFriendExtraEvents,
        _readActiveCampusSlot = readActiveCampusSlot,
        _getReadSettledRun = readSettledRun,
        _getRun = run,
        _sceneSession = sceneSession,
        _scheduleWeekendShopPrompt = scheduleWeekendShopPrompt,
        _setJustMet = setJustMet,
        _settledAchievementUnlocks = settledAchievementUnlocks,
        _updateDashboard = updateDashboard,
        _weekNotices = weekNotices;

  final ValueGetter<AchievementState> _getAchievementState;
  final bool Function() _chainNextWeeklyRoutine;
  final CampusDashboardChromeSession _chromeSession;
  final Future<CampusActionMetrics?> Function(String, CampusRun, CampusRun,
      [CampusActionSettlement?]) _commitActionDraft;
  final BuildContext context;
  final ValueGetter<bool> _getCourseSelectionRequired;
  final CampusDashboardEventPresentation Function(CampusDashboardActiveScene,
      {String? choiceId}) _eventPresentation;
  final ValueChanged<CampusRun> _maybeShowLowEnergyNotice;
  final VoidCallback? _maybeShowFriendExtraEvents;
  final ValueGetter<String?>? _readActiveCampusSlot;
  final ValueGetter<CampusRun? Function()?> _getReadSettledRun;
  final ValueGetter<CampusRun> _getRun;
  final CampusDashboardSceneSession _sceneSession;
  final VoidCallback _scheduleWeekendShopPrompt;
  final void Function(String?) _setJustMet;
  final List<AchievementUnlockToast> Function(AchievementState, CampusRun)
      _settledAchievementUnlocks;
  final void Function(VoidCallback) _updateDashboard;
  final CampusWeekNotices _weekNotices;

  AchievementState get _achievementState => _getAchievementState();
  bool get _courseSelectionRequired => _getCourseSelectionRequired();
  CampusRun? Function()? get _readSettledRun => _getReadSettledRun();
  CampusRun get run => _getRun();

  CampusChoicePreview choicePreview(DialogueChoice choice) {
    final active = _sceneSession.active;
    if (active == null) return const CampusChoicePreview();
    final buff = active.weeklyClass != null
        ? CampusWeeklyClassEngine.choiceFor(choice.choiceId)
        : null;
    return CampusStatPreviewEngine.previewChoice(
      run,
      active.dialogue,
      choice,
      actionId: active.actionId,
      sceneSource: active.task.sceneSource,
      includeBaseAction: true,
      primaryTaskCardId: active.taskCardId,
      weeklyClassBuff: buff,
      actorContactId: _eventPresentation(active).contact?.id,
    );
  }

  bool get canRewindExitEvent {
    final active = _sceneSession.active;
    if (active == null) return false;
    return active.weeklyClass == null &&
        !active.isWeeklyFestival &&
        active.canSettle &&
        campusHasEnvyRewind(run);
  }

  void rewindExitEvent() {
    if (!canRewindExitEvent) return;
    _updateDashboard(_sceneSession.close);
  }

  bool canChoose(DialogueChoice choice) {
    final active = _sceneSession.active;
    if (active == null) return false;
    return CampusActionCoordinator.canChoose(
      active.displayRun ?? run,
      active.dialogue,
      choice,
      actionId: active.actionId,
      sceneSource: active.task.sceneSource,
      actorContactId: _eventPresentation(active).contact?.id,
    );
  }

  bool canContinueBlockedEvent(CampusDashboardActiveScene active) =>
      !active.isSettled &&
      active.weeklyClass == null &&
      !active.dialogue.choices.any(canChoose);

  Future<void> continueBlockedEvent() async {
    final active = _sceneSession.active;
    if (active == null || !active.canSettle || !canContinueBlockedEvent(active)) {
      return;
    }
    final previousRun = _readSettledRun?.call() ?? run;
    final currentScope = campusDashboardSceneScope(
        previousRun, slotId: _readActiveCampusSlot?.call());
    if (_sceneSession.closeIfStale(
        active, currentScope, context, _updateDashboard)) {
      return;
    }
    final actionId = active.actionId;
    final source = active.task.sceneSource;
    if (actionId == null || source == null) return;
    final draft = CampusActionCoordinator.prepareBlockedEvent(
      previousRun,
      active.dialogue,
      actionId: actionId,
      sceneSource: source,
      actorContactId: _eventPresentation(active).contact?.id,
      pendingEventId: active.eventId,
      pendingTargetContactId: active.targetContactId,
      storyEffect: active.storyEffect,
    );
    if (draft == null) return;
    await _withSettlement(active, (markCommitted) async {
      final saved = await _commitActionDraft(actionId, previousRun, draft,
          const CampusActionSettlement(storyProgressOnly: true));
      if (saved == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(context.choose(
                'Could not save this event. Try again.', '事件未保存，请重试。')),
          ));
        }
        return null;
      }
      markCommitted();
      if (!context.mounted || !identical(_sceneSession.active, active)) {
        return null;
      }
      await _finishCloseEvent(active);
      return null;
    }, displayRun: previousRun);
  }

  void closeEvent() {
    final active = _sceneSession.active;
    if (active == null) return;
    if (active.canLeavePurchase) {
      _updateDashboard(_sceneSession.close);
      return;
    }
    if (!active.canClose) return;
    _updateDashboard(active.beginContinuation);
    unawaited(_finishCloseEvent(active));
  }

  Future<void> _finishCloseEvent(CampusDashboardActiveScene active) async {
    try {
      await active.afterEvent?.call();
    } finally {
      if (context.mounted && identical(_sceneSession.active, active)) {
        _closeAndAdvance(active);
      }
    }
  }

  void _closeAndAdvance(CampusDashboardActiveScene active) {
    final wasWeeklyOpening = active.isWeeklyOpeningScene;
    _updateDashboard(() {
      _sceneSession.close();
      if (_courseSelectionRequired) {
        _chromeSession.selectedTab = CampusTab.courses;
      }
    });
    if (wasWeeklyOpening &&
        !_courseSelectionRequired &&
        _chainNextWeeklyRoutine()) {
      return;
    }
    if (wasWeeklyOpening) {
      unawaited(_weekNotices.dailyEventsPhase(context, run.totalWeekPlayed));
      _maybeShowFriendExtraEvents?.call();
    }
    _scheduleWeekendShopPrompt();
  }

  Future<CampusDialogueSettlement?> applyChoice(
    DialogueChoice choice,
  ) async {
    final active = _sceneSession.active;
    if (active == null || !active.canSettle) return null;
    final previousRun = _readSettledRun?.call() ?? run;
    final currentScope = campusDashboardSceneScope(
      previousRun,
      slotId: _readActiveCampusSlot?.call(),
    );
    if (_sceneSession.closeIfStale(
        active, currentScope, context, _updateDashboard)) {
      return null;
    }
    if (active.weeklyClass != null) {
      return _applyWeeklyClassChoice(active, choice, previousRun);
    }
    final scene = active.dialogue;
    final actionId = active.actionId;
    final source = active.task.sceneSource;
    if (actionId == null || source == null) {
      return null;
    }
    return _withSettlement(active, (markCommitted) async {
      final readSettledRun = _readSettledRun;
      final achievementsBefore =
          AchievementState.fromJson(_achievementState.toJson());
      final presentation = _eventPresentation(active);
      final contact = scene.isIfScene ? null : presentation.contact;
      final choicePresentation =
          _eventPresentation(active, choiceId: choice.choiceId);
      final choiceSpec = choicePresentation.spec;
      final recordedScene = CampusRecordedScene(
        sceneKey: choicePresentation.visualTask.visualKey,
        variant: scene.visualVariant,
        choiceId: choice.choiceId,
        styleKey: choiceSpec.isSolo ? null : choicePresentation.contact?.styleKey,
        guestStyleKey: choicePresentation.guest?.styleKey,
      );
      final prepared =
          CampusActionCoordinator.prepareChoice(CampusActionRequest(
        previousRun: previousRun,
        actionId: actionId,
        scene: scene,
        choice: choice,
        sceneSource: source,
        pendingEventId: active.eventId,
        pendingTaskCardId: active.taskCardId,
        pendingTargetContactId: active.targetContactId,
        recordedScene: recordedScene,
        contact: contact == null
            ? null
            : CampusEncounterContact(
                id: contact.id,
                rosterId: contact.person?.id,
                bond: contact.bond,
                name: contact.name,
              ),
        storyEffect: active.storyEffect,
      ));
      if (prepared == null) return null;
      final outcome = prepared.risk?.outcome;
      final beat = CampusDialogueSettlement.faceBeatFor(outcome,
          exhausted: prepared.exhaustedBeforeAction);
      final expression = campusReactionFace(
        scene.sceneId,
        scene.expressionTag,
        beat,
        previousRun.seed + prepared.previousWeek * 17 + active.occurrence,
      );
      if (scene.isIfScene || scene.isMilestoneScene ||
          active.targetContactId != null || choiceSpec != presentation.spec) {
        final replay = CampusSceneReplay(
          visual: recordedScene,
          title: (choice.labelEn, choice.labelZh),
          occurrence: active.occurrence,
          outcome: switch (outcome) {
            DialogueRiskOutcome.nearMiss => CampusReplayOutcome.nearMiss,
            DialogueRiskOutcome.miss => CampusReplayOutcome.miss,
            _ => CampusReplayOutcome.success,
          },
          expression: expression,
          feedback: (
            prepared.risk?.feedbackEn ?? choice.resultTextEn,
            prepared.risk?.feedbackZh ?? choice.resultTextZh,
          ),
        );
        prepared.draft.sceneReplays[replay.key] = replay;
      }
      final contactCopy = prepared.episode?.contact ?? contact?.name;
      final contactName = contactCopy == null
          ? null
          : campusContactDisplayName(contactCopy, context.isChinese);
      final saved = await _commitActionDraft(
          actionId, previousRun, prepared.draft, prepared.settlement);
      if (saved == null) return null;
      markCommitted();
      if (!context.mounted) return null;
      final settled = readSettledRun?.call() ?? prepared.draft;
      final receipt = CampusActionCoordinator.summarizeSettlement(
          prepared, settled,
          actionEnergyCost: saved.actionEnergyCost,
          actionGain: saved.actionGain,
          hitMilestones: saved.hitMilestones);
      final drops = receipt.drops;
      final risk = receipt.risk;
      final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
      final settlement = CampusDialogueSettlement(
        choiceId: choice.choiceId,
        exhaustedBeforeAction: prepared.exhaustedBeforeAction,
        endedWeekFromExhaustion: settled.counters.lastWeekSettledWeek ==
                prepared.previousWeek &&
            CampusWeekEndReason.fromCode(settled.counters.lastWeekEndReason) ==
                CampusWeekEndReason.exhausted,
        expression: expression,
        statChanges: receipt.statChanges,
        weekChanges: receipt.weekChanges,
        drops: drops,
        risk: risk,
        spark: receipt.sparkLabel,
        sparkBreakdown: receipt.sparkBreakdown,
        sparkGains: receipt.sparkGains,
        wellRestedBuff: receipt.wellRestedBuff,
        hitMilestones: receipt.hitMilestones,
        showSparkTip: receipt.showSparkTip,
        surprise: receipt.surprise,
        achievements: unlocks,
        affinityChange: receipt.affinityChange,
        contactAffinity: [
          for (final entry in receipt.affinityByContact.entries)
            (
              (contact != null && entry.key == contact.id
                      ? contact
                      : campusContactById(settled, entry.key))
                  .name,
              entry.value
            ),
        ],
        giftItemId: receipt.giftItemId,
        giftContactName: switch (receipt.giftContactId) {
          final String id => campusContactById(settled, id).name,
          null => receipt.giftItemId == null ? null : contact?.name,
        },
        rewardsRun: settled,
      );
      if (drops.isNotEmpty && context.mounted) {
        final hasEpic =
            drops.any((d) => campusItemsById[d.$1]?.rarity.name == 'epic');
        final hasRare = receipt.surprise ||
            drops.any((d) {
              final r = campusItemsById[d.$1]?.rarity;
              return r != null && r.name != 'common';
            });
        CampusAudio.playItemDrop(rare: hasRare, epic: hasEpic);
      }
      if (risk != null) {
        CampusAudio.playCheckResult(
          success: risk.outcome == DialogueRiskOutcome.success,
        );
      } else if (drops.isEmpty) {
        if (receipt.inspired) {
          CampusAudio.feedbackForSparkBurst();
        } else {
          CampusAudio.feedbackForChoiceSettlement(
            affinity: receipt.affinityChange,
            recovery: actionId == 'meal' || actionId == 'rest',
          );
        }
      }
      _updateDashboard(() {
        active.finishSettlement(settlement, settled, afterEvent: () async {
          if (drops.isNotEmpty && context.mounted) {
            await showCampusDroppedItemsDialog(
              context,
              drops,
              contact: contact,
            );
          }
          if (!context.mounted) return;
          final weekendPending =
              settled.roguelikeCounters['weekendShopPromptPending'] == 1;
          final met = prepared.addedEpisode && prepared.firstMeeting
              ? contactName
              : null;
          if (weekendPending) {
            _setJustMet(met);
          } else if (unlocks.isNotEmpty) {
            await _weekNotices.achievements(
              context,
              unlocks,
              met: met,
              run: settled,
            );
          } else if (met != null) {
            await _weekNotices.meet(context, met);
          }
        });
      });
      return settlement;
    }, displayRun: previousRun);
  }

  List<int> _actionStats(CampusRun run) =>
      [run.academic, run.tech, run.social, run.energy, run.money];

  Future<CampusDialogueSettlement?> _applyWeeklyClassChoice(
    CampusDashboardActiveScene active,
    DialogueChoice choice,
    CampusRun previousRun,
  ) async {
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (buff == null) return null;
    final before = _actionStats(previousRun);
    final beforeAffinity = <String, int>{
      for (final entry in previousRun.socialNetwork.entries)
        entry.key: entry.value.familiarityPoints,
    };
    final owned = previousRun.ownedItemIds.toSet();
    final stacks = Map<String, int>.of(previousRun.consumables);
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final draft = CampusRun.fromJson(previousRun.toJson());
    return _withSettlement(active, (markCommitted) async {
      final saved =
          await _commitActionDraft(choice.choiceId, previousRun, draft);
      if (saved == null) return null;
      markCommitted();
      if (!context.mounted) return null;
      final settled = _readSettledRun?.call() ?? draft;
      final contactAffinity = <((String, String), int)>[];
      var affinityChange = 0;
      for (final entry in settled.socialNetwork.entries) {
        final delta =
            entry.value.familiarityPoints - (beforeAffinity[entry.key] ?? 0);
        if (delta != 0) {
          contactAffinity.add(
            (campusContactById(settled, entry.key).name, delta),
          );
          affinityChange += delta;
        }
      }
      final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
      final drops = <(String, int)>[
        for (final id in settled.ownedItemIds)
          if (!owned.contains(id)) (id, 1),
        for (final item in settled.consumables.entries)
          if (item.value > (stacks[item.key] ?? 0))
            (item.key, item.value - (stacks[item.key] ?? 0)),
      ];
      final settlement = CampusDialogueSettlement(
        expression: campusReactionFace(
            active.dialogue.sceneId,
            active.dialogue.expressionTag,
            CampusFaceBeat.success,
            settled.seed),
        statChanges: _statChanges(before, _actionStats(settled)),
        drops: drops,
        choiceId: choice.choiceId,
        weeklyClassBuff:
            buff == WeeklyClassBuff.skip ? null : buff.label(settled),
        weeklyClassBuffKind: buff == WeeklyClassBuff.skip ? null : buff,
        dropSourceDomain: ('Core class drop', '主课掉落'),
        achievements: unlocks,
        affinityChange: affinityChange,
        contactAffinity: contactAffinity,
        rewardsRun: settled,
      );
      CampusAudio.feedbackForChoiceSettlement(affinity: affinityChange);
      _updateDashboard(() {
        active.finishSettlement(settlement, settled, afterEvent: () async {
          if (drops.isNotEmpty && context.mounted) {
            await showCampusDroppedItemsDialog(context, drops);
          }
          if (!context.mounted) return;
          if (unlocks.isNotEmpty) {
            await _weekNotices.achievements(
              context,
              unlocks,
              run: settled,
            );
          } else if (drops.isEmpty) {
            _maybeShowLowEnergyNotice(settled);
          }
        });
      });
      return settlement;
    }, displayRun: previousRun);
  }

  // UI work may fail on either side of the durable commit. Before a commit,
  // retry is safe; afterwards close the scene instead of enabling its choice.
  Future<CampusDialogueSettlement?> _withSettlement(
    CampusDashboardActiveScene active,
    Future<CampusDialogueSettlement?> Function(VoidCallback markCommitted)
        work, {
    CampusRun? displayRun,
  }) async {
    var committed = false;
    try {
      _updateDashboard(() => active.beginSettlement(displayRun: displayRun));
      return await work(() => committed = true);
    } finally {
      if (active.isSettling &&
          context.mounted &&
          identical(_sceneSession.active, active)) {
        if (committed) {
          _closeAndAdvance(active);
        } else {
          _updateDashboard(active.cancelSettlement);
        }
      }
    }
  }

  Map<String, int> _statChanges(List<int> before, List<int> after) {
    const stats = ['academic', 'tech', 'social', 'energy', 'money'];
    return {
      for (var i = 0; i < stats.length; i++)
        if (after[i] != before[i]) stats[i]: after[i] - before[i],
    };
  }
}
