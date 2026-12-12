import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_research_state.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_gameplay_action_rules.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_activity.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_action_card.dart';
import '../campus_dashboard_action_option.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_options.dart'
    show
        CampusDashboardCardSummary,
        campusActivityMoneyRequirement,
        campusActivityRequiredMoney;

class CampusDashboardOptionCard {
  const CampusDashboardOptionCard({
    required CampusDashboardCardSummary Function(String id,
            {String? sceneSource,
            DialogueScene? resolvedScene,
            bool hideMealRecoveryEnergy})
        actionCardSummary,
    required CampusActivityTag Function(CampusDashboardActionOption)
        activityTagForOption,
    required void Function(CampusDashboardActionOption, VoidCallback)
        armOrEnter,
    required ValueGetter<bool> busy,
    required bool Function(CampusDashboardActionOption) isArmed,
    required this.context,
    required int Function(String, String?) mealPrice,
    required Future<void> Function(CampusDashboardActionOption)
        pickCrushInviteTarget,
    Future<void> Function(CampusDashboardActionOption)? pickFriendForActivity,
    Future<void> Function(CampusDashboardActionOption)?
        pickProfessorForResearch,
    bool Function()? hasUnlockedClassmates,
    required DialogueScene Function(CampusDashboardActionOption option,
            {void Function(CampusStoryEffect effect)? onStoryEffect})
        resolveOptionScene,
    required ValueGetter<CampusRun> run,
    required Future<void> Function(CampusDashboardActionOption selected,
            {int? taskCardId, String? targetContactId})
        startAction,
    required CampusDashboardWeekSession weekSession,
  })  : _actionCardSummary = actionCardSummary,
        _activityTagForOption = activityTagForOption,
        _armOrEnter = armOrEnter,
        _getBusy = busy,
        _isArmed = isArmed,
        _mealPrice = mealPrice,
        _pickCrushInviteTarget = pickCrushInviteTarget,
        _pickFriendForActivity = pickFriendForActivity,
        _pickProfessorForResearch = pickProfessorForResearch,
        _hasUnlockedClassmates = hasUnlockedClassmates,
        _resolveOptionScene = resolveOptionScene,
        _getRun = run,
        _startAction = startAction,
        _weekSession = weekSession;

  final CampusDashboardCardSummary Function(String id,
      {String? sceneSource,
      DialogueScene? resolvedScene,
      bool hideMealRecoveryEnergy}) _actionCardSummary;
  final CampusActivityTag Function(CampusDashboardActionOption)
      _activityTagForOption;
  final void Function(CampusDashboardActionOption, VoidCallback) _armOrEnter;
  final ValueGetter<bool> _getBusy;
  final bool Function(CampusDashboardActionOption) _isArmed;
  final BuildContext context;
  final int Function(String, String?) _mealPrice;
  final Future<void> Function(CampusDashboardActionOption)
      _pickCrushInviteTarget;
  final Future<void> Function(CampusDashboardActionOption)?
      _pickFriendForActivity;
  final Future<void> Function(CampusDashboardActionOption)?
      _pickProfessorForResearch;
  final bool Function()? _hasUnlockedClassmates;
  final DialogueScene Function(CampusDashboardActionOption option,
          {void Function(CampusStoryEffect effect)? onStoryEffect})
      _resolveOptionScene;
  final ValueGetter<CampusRun> _getRun;
  final Future<void> Function(CampusDashboardActionOption selected,
      {int? taskCardId, String? targetContactId}) _startAction;
  final CampusDashboardWeekSession _weekSession;

  bool get _busy => _getBusy();
  CampusRun get run => _getRun();

  Widget actionCard(
    CampusDashboardActionOption option, {
    bool flat = false,
    bool locked = false,
    String? lockedLabel,
    VoidCallback? onPickProfessor,
  }) {
    final event = campusExtraEventsById[option.eventId];
    final mealPrice = event?.choiceOnlyRewards == true
        ? 0
        : _mealPrice(option.actionId, option.sceneSource);
    final recoveryHint = mealPrice > 0 &&
        run.money >= mealPrice &&
        run.energy <= CampusActionRules.mealRecoveryHintThreshold;
    final isIfOpportunity =
        option.entryKind == CampusDashboardEntryKind.ifOpportunity;
    final completedIf = isIfOpportunity &&
        CampusActionRules.weeklyEventDone(run, option.actionId, option.sceneSource);
    final isLocked = locked || completedIf;
    final queued = option.entryKind == CampusDashboardEntryKind.queued;
    final resolvedScene = !isLocked &&
            (queued ||
                isIfOpportunity ||
                (mealPrice == 0 && option.actionId != 'rest'))
        ? _resolveOptionScene(option)
        : null;
    final requiredMoney = resolvedScene == null
        ? mealPrice
        : campusActivityRequiredMoney(run, option, resolvedScene);
    final approved = resolvedScene == null
        ? null
        : approvedCampusEventsById[resolvedScene.sceneId];
    final hasApprovedChoices = approved != null &&
        resolvedScene!.choices
            .any((choice) => choiceMeetsStatRequirements(run, choice));
    final approvedBody = approved?.bodyFor(run);
    final interceptedBySpecialScene = resolvedScene != null &&
        approved == null &&
        event == null &&
        !resolvedScene.sceneId.startsWith('regular:');
    final fallbackSceneLine = resolvedScene == null
        ? null
        : context.choose(
            resolvedScene.linesEn.firstOrNull ?? '',
            resolvedScene.linesZh.firstOrNull ?? '',
          );
    final summary = isLocked
        ? null
        : _actionCardSummary(
            option.actionId,
            sceneSource: option.sceneSource,
            resolvedScene: resolvedScene,
            hideMealRecoveryEnergy: recoveryHint,
          );
    final insufficientFunds = run.money < requiredMoney;
    final requiresFriend = option.entryKind == CampusDashboardEntryKind.ordinary &&
        (option.sceneSource == 'dormCoop' ||
            (option.actionId == 'social' && option.sceneSource == 'peerMeal'));
    final missingRequiredFriend =
        requiresFriend && !(_hasUnlockedClassmates?.call() ?? true);
    final enabled = !isLocked &&
        !_busy &&
        !_weekSession.weekendPromptScheduled &&
        !insufficientFunds &&
        !missingRequiredFriend;
    final isProfessorMentoredResearch =
        CampusResearchState.of(run).isProfessorMentoredResearchCard(
      actionId: option.actionId,
      isOrdinary: option.entryKind == CampusDashboardEntryKind.ordinary,
      eventId: option.eventId,
      sceneSource: option.sceneSource,
    );
    final pickProfessorCallback = enabled && isProfessorMentoredResearch
        ? (onPickProfessor ??
            (_pickProfessorForResearch != null &&
                    run.knownProfessors().length > 1
                ? () => unawaited(_pickProfessorForResearch(option))
                : null))
        : null;
    final card = CampusWeeklyActionCard(
      option: option,
      flat: flat,
      lockedLabel: completedIf
          ? context.choose('Done this week', '本周已发生')
          : locked
              ? lockedLabel
              : insufficientFunds
                  ? campusActivityMoneyRequirement(context, requiredMoney)
                  : null,
      tag: _activityTagForOption(option),
      eventPreviewTitle: isLocked || option.entryKind.isStoryOpportunity
          ? null
          : hasApprovedChoices
              ? context.choose(approved.title.$1, approved.title.$2)
              : interceptedBySpecialScene
                  ? context.choose('Special story event', '特殊剧情事件')
                  : null,
      eventPreviewDetail: isLocked || option.entryKind.isStoryOpportunity
          ? null
          : hasApprovedChoices && approvedBody != null
              ? context.choose(approvedBody.$1, approvedBody.$2)
              : (interceptedBySpecialScene &&
                      fallbackSceneLine != null &&
                      fallbackSceneLine.isNotEmpty)
                  ? fallbackSceneLine
                  : null,
      mealRecoveryHint: recoveryHint,
      lowEnergy: summary?.lowEnergy ?? false,
      stats: summary?.stats ?? const [],
      comboMilestones: summary?.comboMilestones ?? const [],
      deadlineLabel: isLocked || event == null
          ? null
          : context.choose(
              event.deadlineLabelEn(run),
              event.deadlineLabelZh(run),
            ),
      enabled: enabled,
      armed: enabled && _isArmed(option),
      onInviteFriend: !isLocked &&
              _pickFriendForActivity != null &&
              option.entryKind == CampusDashboardEntryKind.ordinary &&
              option.actionId != 'rest' &&
              option.sceneSource != 'dateMeet' &&
              option.sceneSource != 'peerInvite' &&
              !option.sceneSource.startsWith('peerInvite:') &&
              !requiresFriend
          ? () => unawaited(_pickFriendForActivity(option))
          : null,
      onTap: () => _armOrEnter(
        option,
        () {
          if (requiresFriend && _pickFriendForActivity != null) {
            unawaited(_pickFriendForActivity(option));
            return;
          }
          if (option.sceneSource == 'dateMeet' &&
              option.entryKind != CampusDashboardEntryKind.queued) {
            unawaited(_pickCrushInviteTarget(option));
            return;
          }
          unawaited(_startAction(option));
        },
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: flat ? 0 : 7),
      child: Opacity(
        opacity:
            isLocked || insufficientFunds || missingRequiredFriend ? 0.48 : 1.0,
        child: pickProfessorCallback == null
            ? card
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: card),
                  const SizedBox(width: 6),
                  Tooltip(
                    message: context.choose('Choose professor', '选择教授'),
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: OutlinedButton(
                        key: ValueKey(
                          'pick-prof-${option.eventId ?? option.sceneSource}',
                        ),
                        onPressed: pickProfessorCallback,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: surfaceCard,
                          foregroundColor: sky,
                          side: BorderSide(color: sky.withValues(alpha: .42)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Icon(Icons.school_outlined, size: 17),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
