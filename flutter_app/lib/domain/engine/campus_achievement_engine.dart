import 'dart:math';

import '../models/campus_achievement.dart';
import '../models/campus_item.dart';
import '../models/game.dart';
import 'campus_item_catalog.dart';
import '../models/campus_run.dart';
import 'campus_if_catalog.dart';
import 'campus_requirements.dart';
import 'major_catalog.dart';

class AchievementState {
  AchievementState({
    Map<String, int> progressValues = const {},
    Map<String, int> unlockedLevels = const {},
    Iterable<String> triggeredIfRouteIds = const [],
    Iterable<String> unlockedEndingIds = const [],
    Iterable<String> collectedItemIds = const [],
    Map<String, Map<String, int>> runSnapshots = const {},
  })  : progressValues = Map.of(progressValues),
        unlockedLevels = Map.of(unlockedLevels),
        triggeredIfRouteIds = Set.of(triggeredIfRouteIds),
        unlockedEndingIds = Set.of(unlockedEndingIds),
        collectedItemIds = Set.of(collectedItemIds),
        runSnapshots = {
          for (final entry in runSnapshots.entries)
            entry.key: Map.of(entry.value),
        };

  factory AchievementState.fromJson(Object? value) {
    final json = value is Map ? value : const <String, dynamic>{};
    return AchievementState(
      progressValues: _stringIntMap(json['progressValues']),
      unlockedLevels: _stringIntMap(json['unlockedLevels']),
      triggeredIfRouteIds: _stringSet(json['triggeredIfRouteIds']),
      unlockedEndingIds: _stringSet(json['unlockedEndingIds']),
      collectedItemIds: _stringSet(json['collectedItemIds']),
      runSnapshots: {
        if (json['runSnapshots'] is Map)
          for (final entry in (json['runSnapshots'] as Map).entries)
            if (entry.key is String)
              entry.key as String: _stringIntMap(entry.value),
      },
    );
  }

  final Map<String, int> progressValues;
  final Map<String, int> unlockedLevels;
  final Set<String> triggeredIfRouteIds;
  final Set<String> unlockedEndingIds;
  final Set<String> collectedItemIds;
  final Map<String, Map<String, int>> runSnapshots;

  Map<String, dynamic> toJson() => {
        'progressValues': progressValues,
        'unlockedLevels': unlockedLevels,
        'triggeredIfRouteIds': triggeredIfRouteIds.toList(),
        'unlockedEndingIds': unlockedEndingIds.toList(),
        'collectedItemIds': collectedItemIds.toList(),
        'runSnapshots': runSnapshots,
      };
}

enum AchievementBonusKind {
  academicSpark(
      2, 10, {'academic_evergreen', 'attendance_streak', 'study_checkin'}),
  researchSpark(8, 40, {
    'code_sleepless',
    'lab_marathon',
    'inspiration_combo',
    'research_progress'
  }),
  socialRisk(2, 8, {'campus_popularity', 'dayuwan_regular', 'heartbeats'}),
  shopDiscount(3, 12, {'money_maker', 'shop_regular', 'savvy_shopper'}),
  energyMax(4, 16, {'energy_manager', 'campus_life_regular'}),
  rareDrop(2, 10, {'treasure_bag', 'rare_collector', 'parallel_self'}),
  startingMoney(25, 150, {
    'deadline_master',
    'event_handler',
    'hidden_spark',
  }),
  restRecovery(3, 15, {'dorm_mushroom', 'seven_week_explorer'}),
  workAndTaskBonus(3, 15, {
    'full_stack_generalist',
    'first_equipment',
    'route_walker',
    'credit_collector',
    'gpu_hunter',
    'social_circle',
    'gear_catalog',
  });

  const AchievementBonusKind(this.perTier, this.cap, this.trackIds);
  final int perTier;
  final int cap;
  final Set<String> trackIds;
  String get counterKey => 'achievementBonus:$name';

  static AchievementBonusKind? forTrack(String id) =>
      values.where((kind) => kind.trackIds.contains(id)).firstOrNull;

  (String, String) label(int points) => switch (this) {
        academicSpark => ('Study spark +$points%', '学业火花率 +$points%'),
        researchSpark => (
            'Spark multiplier +$points%',
            '火花倍率 +$points%'
          ),
        socialRisk => ('Risk success +$points%', '风险胜率 +$points%'),
        shopDiscount => (
            'Permanent shop discount +$points%',
            '小卖部永久折扣 +$points%'
          ),
        energyMax => ('Max energy +$points', '精力上限 +$points'),
        rareDrop => ('Rare drop rate +$points%', '稀有掉落率 +$points%'),
        startingMoney => ('New-run allowance +¥$points', '新局初始生活费 +¥$points'),
        restRecovery => ('Rest recovery +$points energy', '休整恢复 +$points 精力'),
        workAndTaskBonus => (
            'Work and task rewards +$points%',
            '副业与任务收益 +$points%'
          ),
      };
}

/// AchievementState owns unlocks. The derived run snapshot travels through
/// the same save/draft boundary as shop, event and action resolution.
class AchievementBonusSnapshot {
  AchievementBonusSnapshot.fromState(AchievementState state)
      : _points = {
          for (final kind in AchievementBonusKind.values)
            kind: (kind.trackIds.fold<int>(
                      0,
                      (sum, id) => sum + max(0, state.unlockedLevels[id] ?? 0),
                    ) *
                    kind.perTier)
                .clamp(0, kind.cap),
        };

  AchievementBonusSnapshot.fromRun(CampusRun run)
      : _points = {
          for (final kind in AchievementBonusKind.values)
            kind: (run.roguelikeCounters[kind.counterKey] ?? 0)
                .clamp(0, kind.cap),
        };

  final Map<AchievementBonusKind, int> _points;
  int points(AchievementBonusKind kind) => _points[kind] ?? 0;
  double fraction(AchievementBonusKind kind) => points(kind) / 100;

  /// Keep hundredths separately by payout type so small integer rewards
  /// earn the full percentage without converting a stat's fraction to cash.
  static int enhancedPayout(CampusRun run, int payout,
      {required String source}) {
    final percent = AchievementBonusSnapshot.fromRun(run)
        .points(AchievementBonusKind.workAndTaskBonus);
    if (percent == 0 || payout <= 0) return payout;
    final key = 'achievementPayoutRemainder:$source';
    final hundredths =
        payout * percent + (run.roguelikeCounters[key] ?? 0).clamp(0, 99);
    final remainder = hundredths % 100;
    if (remainder == 0) {
      run.roguelikeCounters.remove(key);
    } else {
      run.roguelikeCounters[key] = remainder;
    }
    return payout + hundredths ~/ 100;
  }

  void applyTo(CampusRun run) {
    for (final kind in AchievementBonusKind.values) {
      final value = points(kind);
      if (value == 0) {
        run.roguelikeCounters.remove(kind.counterKey);
      } else {
        run.roguelikeCounters[kind.counterKey] = value;
      }
    }
  }
}

class AchievementUnlockToast {
  const AchievementUnlockToast({
    required this.trackId,
    required this.titleZh,
    required this.level,
    required this.rewardDescZh,
  });

  final String trackId;
  final String titleZh;
  final int level;
  final String rewardDescZh;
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

final _achievementTracksWithTargets = <AchievementTrack>[
  AchievementTrack(
    id: 'academic_evergreen',
    domain: 'academic',
    titleZh: '学海常青',
    tiers: const [
      AchievementTier(level: 1, targetValue: 75),
      AchievementTier(level: 2, targetValue: 88),
      AchievementTier(level: 3, targetValue: 96),
      AchievementTier(level: 4, targetValue: 100),
    ],
  ),
  AchievementTrack(
    id: 'deadline_master',
    domain: 'academic',
    titleZh: '压线交卷',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 3),
      AchievementTier(level: 3, targetValue: 8),
    ],
  ),
  AchievementTrack(
    id: 'code_sleepless',
    domain: 'tech',
    titleZh: '代码不眠夜',
    tiers: const [
      AchievementTier(level: 1, targetValue: 50),
      AchievementTier(level: 2, targetValue: 75),
      AchievementTier(level: 3, targetValue: 90),
      AchievementTier(level: 4, targetValue: 100),
    ],
  ),
  AchievementTrack(
    id: 'full_stack_generalist',
    domain: 'tech',
    titleZh: '全栈多面手',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 3),
      AchievementTier(level: 3, targetValue: 6),
    ],
  ),
  AchievementTrack(
    id: 'campus_popularity',
    domain: 'social',
    titleZh: '呼朋引伴',
    tiers: const [
      AchievementTier(level: 1, targetValue: 60),
      AchievementTier(level: 2, targetValue: 80),
      AchievementTier(level: 3, targetValue: 95),
    ],
  ),
  AchievementTrack(
    id: 'dayuwan_regular',
    domain: 'social',
    titleZh: '大渔湾常客',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 5),
      AchievementTier(level: 3, targetValue: 12),
    ],
  ),
  AchievementTrack(
    id: 'money_maker',
    domain: 'wealth',
    titleZh: '勤工俭学',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 300),
      AchievementTier(level: 3, targetValue: 1200),
      AchievementTier(level: 4, targetValue: 3500),
    ],
  ),
  AchievementTrack(
    id: 'shop_regular',
    domain: 'wealth',
    titleZh: '小卖部常客',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 5),
      AchievementTier(level: 3, targetValue: 15),
    ],
  ),
  AchievementTrack(
    id: 'dorm_mushroom',
    domain: 'life',
    titleZh: '宿舍长蘑菇',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 4),
      AchievementTier(level: 3, targetValue: 10),
    ],
  ),
  AchievementTrack(
    id: 'treasure_bag',
    domain: 'collection',
    titleZh: '百宝袋',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 6),
      AchievementTier(level: 3, targetValue: 14),
    ],
  ),
  AchievementTrack(
    id: 'parallel_self',
    domain: 'endings',
    titleZh: '平行世界的我',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 3),
      AchievementTier(level: 3, targetValue: 7),
      AchievementTier(level: 4, targetValue: 12),
    ],
  ),
  AchievementTrack(
    id: 'study_checkin',
    domain: 'academic',
    titleZh: '课堂打卡',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 5),
      AchievementTier(level: 3, targetValue: 15),
    ],
  ),
  AchievementTrack(
    id: 'research_progress',
    domain: 'tech',
    titleZh: '科研推进',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 5),
      AchievementTier(level: 3, targetValue: 15),
    ],
  ),
  AchievementTrack(
    id: 'campus_life_regular',
    domain: 'life',
    titleZh: '校园生活家',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 5),
      AchievementTier(level: 3, targetValue: 15),
    ],
  ),
  AchievementTrack(
    id: 'event_handler',
    domain: 'life',
    titleZh: '临场应对',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 5),
      AchievementTier(level: 3, targetValue: 15),
    ],
  ),
  AchievementTrack(
    id: 'first_equipment',
    domain: 'collection',
    titleZh: '装备上阵',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
    ],
  ),
  AchievementTrack(
    id: 'inspiration_combo',
    domain: 'tech',
    titleZh: '火花迸发',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
      AchievementTier(level: 2, targetValue: 3),
      AchievementTier(level: 3, targetValue: 8),
    ],
  ),
  AchievementTrack(
    id: 'hidden_spark',
    domain: 'endings',
    titleZh: '初窥异象',
    isHiddenUntilTriggered: true,
    tiers: const [
      AchievementTier(level: 1, targetValue: 1),
    ],
  ),
  AchievementTrack(
    id: 'route_walker',
    domain: 'endings',
    titleZh: '多线行者',
    isHiddenUntilTriggered: true,
    tiers: const [
      AchievementTier(level: 1, targetValue: 3),
      AchievementTier(level: 2, targetValue: 6),
      AchievementTier(level: 3, targetValue: 10),
    ],
  ),
  _fiveTierTrack('attendance_streak', 'academic', '准点出勤', [1, 2, 3, 5, 7]),
  _fiveTierTrack('credit_collector', 'academic', '广博选课', [2, 4, 8, 12, 20]),
  _fiveTierTrack('lab_marathon', 'tech', '实验室常客', [1, 3, 6, 10, 16]),
  _fiveTierTrack('gpu_hunter', 'tech', '夜间算力', [1, 2, 4, 7, 10]),
  _fiveTierTrack('social_circle', 'social', '校园熟面孔', [1, 3, 5, 8, 12]),
  _fiveTierTrack('heartbeats', 'social', '心动时刻', [5, 12, 24, 40, 65]),
  _fiveTierTrack('savvy_shopper', 'wealth', '会过日子', [1, 3, 6, 12, 20]),
  _fiveTierTrack('energy_manager', 'life', '作息有度', [1, 3, 6, 10, 16]),
  _fiveTierTrack('rare_collector', 'collection', '稀有图鉴', [1, 3, 5, 8, 12]),
  _fiveTierTrack('gear_catalog', 'collection', '装备图鉴', [1, 3, 5, 8, 12]),
  _fiveTierTrack('seven_week_explorer', 'endings', '短学期旅人', [1, 2, 3, 5, 7]),
];

AchievementTrack _fiveTierTrack(
  String id,
  String domain,
  String title,
  List<int> targets,
) =>
    AchievementTrack(
      id: id,
      domain: domain,
      titleZh: title,
      tiers: [
        for (final (index, target) in targets.indexed)
          AchievementTier(
            level: index + 1,
            targetValue: target,
          ),
      ],
    );

final campusAchievementTracks = List<AchievementTrack>.unmodifiable([
  for (final track in _achievementTracksWithTargets) _withRealRewards(track),
]);

AchievementTrack _withRealRewards(AchievementTrack track) {
  final kind = AchievementBonusKind.forTrack(track.id)!;
  final (en, zh) = kind.label(kind.perTier);
  return AchievementTrack(
    id: track.id,
    domain: track.domain,
    titleZh: track.titleZh,
    isHiddenUntilTriggered: track.isHiddenUntilTriggered,
    tiers: [
      for (final tier in track.tiers)
        AchievementTier(
          level: tier.level,
          targetValue: tier.targetValue,
          rewardDescZh: zh,
          rewardDescEn: en,
          unlockShopItemId: tier.unlockShopItemId,
        ),
    ],
  );
}

String campusAchievementTitleEn(String id) => switch (id) {
      'academic_evergreen' => 'Academic Evergreen',
      'code_sleepless' => 'Sleepless Code',
      'full_stack_generalist' => 'Full-Stack Generalist',
      'dayuwan_regular' => 'Dayu Bay Regular',
      'shop_regular' => 'Campus Store Regular',
      'dorm_mushroom' => 'Dorm Hermit',
      'treasure_bag' => 'Treasure Bag',
      'parallel_self' => 'Parallel Selves',
      'rare_collector' => 'Rare Collector',
      'gear_catalog' => 'Gear Catalog',
      'heartbeats' => 'Heartbeats',
      'attendance_streak' => 'On Time',
      'credit_collector' => 'Wide-Ranging Coursework',
      'lab_marathon' => 'Lab Regular',
      'gpu_hunter' => 'After-Hours Compute',
      'social_circle' => 'Familiar Face',
      'energy_manager' => 'A Steady Routine',
      'money_maker' => 'Work-Study',
      'deadline_master' => 'Just in Time',
      'campus_popularity' => 'Bring Friends Along',
      'savvy_shopper' => 'Smart Spending',
      'seven_week_explorer' => 'Short-Session Traveler',
      'study_checkin' => 'Study Check-in',
      'research_progress' => 'Research Progress',
      'campus_life_regular' => 'Campus Life Regular',
      'event_handler' => 'Thinking on Your Feet',
      'first_equipment' => 'First Loadout',
      'inspiration_combo' => 'Spark Burst',
      'hidden_spark' => 'Hidden Spark',
      'route_walker' => 'Route Walker',
      _ => id
          .split('_')
          .map((word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}')
          .join(' '),
    };

final campusAchievementTracksById = Map<String, AchievementTrack>.unmodifiable({
  for (final track in campusAchievementTracks) track.id: track,
});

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
  _setMax(
      state,
      'social_circle',
      run.socialNetwork.values.where((node) => node.level >= 1).length);
  final highestCrushPoints = run.crushTargets.values.fold<int>(
      0, (best, node) => max(best, node.familiarityPoints));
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
          .where((id) => campusItemsById[id]?.rarity == CampusItemRarity.rare)
          .length);
  _setMax(
      state,
      'gear_catalog',
      state.collectedItemIds
          .where((id) => campusItemsById[id]?.isConsumable == false)
          .length);
  _setMax(state, 'seven_week_explorer',
      state.unlockedEndingIds.where((id) => id.startsWith('sprint:')).length);
  _setMax(state, 'treasure_bag', state.collectedItemIds.length);
  if (unlockedEndingId != null) {
    state.unlockedEndingIds.add(unlockedEndingId);
  }
  _setMax(state, 'parallel_self',
      state.unlockedEndingIds.where((id) => !id.startsWith('sprint:')).length);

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
  if (run.enrolledCourseIds.isEmpty) {
    return catalog == null ? null : 'legacy:${campusEnding(catalog, run).name}';
  }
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
      final fundedFirstTier =
          walletFunded && track.id == 'money_maker' && nextTier.level == 1;
      if (progress < nextTier.targetValue && !fundedFirstTier) break;
      unlockedLevel = nextTier.level;
      state.unlockedLevels[track.id] = unlockedLevel;
      toasts.add(AchievementUnlockToast(
        trackId: track.id,
        titleZh: track.titleZh,
        level: nextTier.level,
        rewardDescZh: nextTier.rewardDescZh,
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

Map<String, int> _stringIntMap(Object? value) => {
      if (value is Map)
        for (final entry in value.entries)
          if (entry.key is String && entry.value is int)
            entry.key as String: entry.value as int,
    };

Set<String> _stringSet(Object? value) => {
      if (value is Iterable)
        for (final item in value)
          if (item is String) item,
    };
