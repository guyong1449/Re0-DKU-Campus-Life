import 'dart:math' show max;

import '../models/campus_achievement.dart';
import '../models/campus_item.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_achievement_bonuses.dart';
import 'campus_achievement_state.dart';
import 'campus_achievement_tracks.dart';
import 'campus_if_catalog.dart';
import 'campus_item_catalog.dart';
import 'campus_requirements.dart';
import 'major_catalog.dart';

export 'campus_achievement_bonuses.dart'
    show AchievementBonusKind, AchievementBonusSnapshot;
export 'campus_achievement_state.dart' show AchievementState;
export 'campus_achievement_tracks.dart'
    show campusAchievementTitleEn, campusAchievementTracks, campusAchievementTracksById;

class AchievementUnlockToast {
  const AchievementUnlockToast({
    required this.trackId,
    required this.titleZh,
    required this.level,
    required this.rewardDescZh,
    this.isHiddenTier = false,
  });

  final String trackId;
  final String titleZh;
  final int level;
  final String rewardDescZh;
  final bool isHiddenTier;
}

class AchievementViewModel {
  const AchievementViewModel({
    required this.id,
    required this.domain,
    required this.titleZh,
    required this.unlockedLevel,
    required this.nextTier,
    required this.isHidden,
  });

  final String id;
  final String domain;
  final String titleZh;
  final int unlockedLevel;
  final AchievementTier? nextTier;
  final bool isHidden;
}

List<AchievementUnlockToast> updateAchievements(
  AchievementState state,
  CampusRun run, {
  String? runId,
  String? unlockedEndingId,
}) {
  final snapshotId = runId ?? run.achievementRunId ?? 'seed:${run.seed}';
  final snapshot = state.runSnapshots.putIfAbsent(snapshotId, () => {});

  _setMax(state, 'academic_evergreen', run.academic);
  _setMax(state, 'code_sleepless', run.tech);
  _setMax(state, 'campus_popularity', run.social);
  _accumulateSnapshot(
    state,
    snapshot,
    'deadline_master',
    run.roguelikeCounters['extremeDeadlineCount'] ?? 0,
  );
  final takenCrossMajor = crossMajorCourseCount(
    run.majorId,
    {...run.enrolledCourseIds, ...run.completedCourseIds},
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'full_stack_generalist',
    (run.roguelikeCounters['crossMajorCourseCount'] ?? 0) + takenCrossMajor,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'dayuwan_regular',
    run.roguelikeCounters['mealOutingCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'money_maker',
    run.totalMoneyEarned,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'shop_regular',
    run.roguelikeCounters['shopPurchaseCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'dorm_mushroom',
    run.roguelikeCounters['dormMushroomProgress'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'study_checkin',
    run.roguelikeCounters['studyActionCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'research_progress',
    run.roguelikeCounters['researchActionCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'campus_life_regular',
    run.roguelikeCounters['campusLifeActionCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'event_handler',
    run.roguelikeCounters['randomEventHandledCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'first_equipment',
    run.roguelikeCounters['equipmentEquipCount'] ?? 0,
  );
  _accumulateSnapshot(
    state,
    snapshot,
    'inspiration_combo',
    run.roguelikeCounters['inspirationOrComboCount'] ?? 0,
  );

  final counters = run.roguelikeCounters;
  for (final (id, key) in const [
    ('lab_marathon', 'intensiveResearchWeeks'),
    ('gpu_hunter', 'completedGpuExperiments'),
    ('savvy_shopper', 'discountedPurchases'),
    ('energy_manager', 'wellRestedWeeks'),
  ]) {
    _accumulateSnapshot(state, snapshot, id, counters[key] ?? 0);
  }
  _setMax(state, 'attendance_streak', counters['attendanceStreak'] ?? 0);
  _setMax(state, 'credit_collector', run.completedCourseIds.length);
  _setMax(state, 'social_circle',
      run.socialNetwork.values.where((node) => node.level >= 1).length);
  final highestCrushPoints = run.crushNodes
      .fold<int>(0, (best, node) => max(best, node.familiarityPoints));
  _setMax(state, 'heartbeats', max(run.romanceScore, highestCrushPoints));
  state.collectedItemIds
    ..addAll(run.ownedItemIds)
    ..addAll(run.consumables.entries
        .where((entry) => entry.value > 0)
        .map((entry) => entry.key));
  if (run.campaignWeeks == 7 &&
      run.phase == CampusPhase.finale &&
      unlockedEndingId != null) {
    state.unlockedEndingIds.add('sprint:$unlockedEndingId');
  }
  _setMax(
      state,
      'rare_collector',
      state.collectedItemIds
          .where((id) =>
              campusItemsById[id]?.rarity != null &&
              campusItemsById[id]?.rarity != CampusItemRarity.common)
          .length);
  _setMax(
      state,
      'gear_catalog',
      state.collectedItemIds
          .where((id) => campusItemsById[id]?.isConsumable == false)
          .length);
  _setMax(state, 'treasure_bag', state.collectedItemIds.length);
  if (unlockedEndingId != null) {
    state.unlockedEndingIds.add(unlockedEndingId);
  }
  if (run.phase == CampusPhase.finale && run.enrolledCourseIds.isNotEmpty) {
    final composite = evaluateCompositeRoguelikeEnding(run);
    for (final endingId in composite.allUnlockedIds) {
      state.unlockedEndingIds.add(endingId);
      if (run.campaignWeeks == 7) {
        state.unlockedEndingIds.add('sprint:$endingId');
      }
    }
  }
  _setMax(state, 'parallel_self',
      state.unlockedEndingIds.where((id) => !id.startsWith('sprint:')).length);
  _setMax(state, 'seven_week_explorer',
      state.unlockedEndingIds.where((id) => id.startsWith('sprint:')).length);

  for (final entry in run.ifProgress.entries) {
    if (entry.value.stage >= 1 && campusIfRoutesById.containsKey(entry.key)) {
      state.triggeredIfRouteIds.add(entry.key);
    }
  }
  state.progressValues['hidden_spark'] = state.triggeredIfRouteIds.length;
  state.progressValues['route_walker'] = state.triggeredIfRouteIds.length;

  final unlocks =
      reconcileAchievementLevels(state, walletFunded: run.money > 0);
  AchievementBonusSnapshot.fromState(state).applyTo(run);
  return unlocks;
}

String? campusAchievementEnding(CampusRun run, [GameCatalog? catalog]) {
  if (run.phase != CampusPhase.finale) return null;
  final id = evaluateRoguelikeEnding(run).id;
  return id == 'sprint_unfinished' ? null : id;
}

List<AchievementUnlockToast> reconcileAchievementLevels(
  AchievementState state, {
  bool walletFunded = false,
}) {
  final toasts = <AchievementUnlockToast>[];
  for (final track in campusAchievementTracks) {
    if (track.isHiddenUntilTriggered && !_hiddenTrackTriggered(state)) {
      continue;
    }
    var unlockedLevel = state.unlockedLevels[track.id] ?? 0;
    final progress = state.progressValues[track.id] ?? 0;
    while (true) {
      final nextTier = track.getVisibleNextTier(unlockedLevel);
      if (nextTier == null) break;
      if (progress < nextTier.targetValue) break;
      unlockedLevel = nextTier.level;
      state.unlockedLevels[track.id] = unlockedLevel;
      toasts.add(AchievementUnlockToast(
        trackId: track.id,
        titleZh: track.titleZh,
        level: nextTier.level,
        rewardDescZh: nextTier.rewardDescZh,
        isHiddenTier: nextTier.isHidden,
      ));
    }
  }
  return List.unmodifiable(toasts);
}

List<AchievementUnlockToast> achievementUnlocksBetween(
  AchievementState previous,
  AchievementState current,
) =>
    [
      for (final track in campusAchievementTracks)
        for (final tier in track.tiers)
          if (tier.level > (previous.unlockedLevels[track.id] ?? 0) &&
              tier.level <= (current.unlockedLevels[track.id] ?? 0))
            AchievementUnlockToast(
              trackId: track.id,
              titleZh: track.titleZh,
              level: tier.level,
              rewardDescZh: tier.rewardDescZh,
              isHiddenTier: tier.isHidden,
            ),
    ];

List<AchievementViewModel> buildVisibleAchievements(AchievementState state) =>
    List.unmodifiable([
      for (final track in campusAchievementTracks)
        _visibleAchievement(track, state),
    ]);

AchievementViewModel _visibleAchievement(
  AchievementTrack track,
  AchievementState state,
) {
  final hidden = track.isHiddenUntilTriggered && !_hiddenTrackTriggered(state);
  final recorded = state.unlockedLevels[track.id] ?? 0;
  final progress = state.progressValues[track.id] ?? 0;
  final unlockedLevel = hidden
      ? 0
      : track.tiers.fold(
          recorded,
          (level, tier) =>
              progress >= tier.targetValue ? max(level, tier.level) : level);
  return AchievementViewModel(
    id: track.id,
    domain: track.domain,
    titleZh: hidden ? '???' : track.titleZh,
    unlockedLevel: unlockedLevel,
    nextTier: hidden ? null : track.getVisibleNextTier(unlockedLevel),
    isHidden: hidden,
  );
}

void _setMax(AchievementState state, String trackId, int value) {
  state.progressValues[trackId] = max(
    state.progressValues[trackId] ?? 0,
    value,
  );
}

void _accumulateSnapshot(
  AchievementState state,
  Map<String, int> snapshot,
  String trackId,
  int currentValue,
) {
  final previousValue = snapshot[trackId] ?? 0;
  final delta = max(0, currentValue - previousValue);
  state.progressValues.update(
    trackId,
    (value) => value + delta,
    ifAbsent: () => delta,
  );
  snapshot[trackId] = max(previousValue, currentValue);
}

bool _hiddenTrackTriggered(AchievementState state) =>
    state.triggeredIfRouteIds.isNotEmpty;
