import 'dart:math';

import '../models/campus_achievement.dart';
import '../models/campus_run.dart';
import 'campus_if_catalog.dart';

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

final campusAchievementTracks = List<AchievementTrack>.unmodifiable([
  AchievementTrack(
    id: 'academic_evergreen',
    domain: 'academic',
    titleZh: '学海常青',
    tiers: const [
      AchievementTier(level: 1, targetValue: 75, rewardDescZh: '获得进阶课表边框'),
      AchievementTier(level: 2, targetValue: 88, rewardDescZh: '解锁荣誉笔记主题'),
      AchievementTier(level: 3, targetValue: 96, rewardDescZh: '获得学术名片底纹'),
      AchievementTier(level: 4, targetValue: 100, rewardDescZh: '解锁满绩纪念徽记'),
    ],
  ),
  AchievementTrack(
    id: 'deadline_master',
    domain: 'academic',
    titleZh: '极限卡点大师',
    tiers: const [
      AchievementTier(level: 1, targetValue: 2, rewardDescZh: '获得截止线贴纸'),
      AchievementTier(level: 2, targetValue: 5, rewardDescZh: '解锁补交回执主题'),
      AchievementTier(level: 3, targetValue: 12, rewardDescZh: '获得压线传说徽记'),
    ],
  ),
  AchievementTrack(
    id: 'code_sleepless',
    domain: 'tech',
    titleZh: '代码不眠夜',
    tiers: const [
      AchievementTier(level: 1, targetValue: 50, rewardDescZh: '获得终端配色'),
      AchievementTier(level: 2, targetValue: 75, rewardDescZh: '解锁代码雨名片'),
      AchievementTier(level: 3, targetValue: 90, rewardDescZh: '获得深夜构建徽记'),
      AchievementTier(level: 4, targetValue: 100, rewardDescZh: '解锁技术极点主题'),
    ],
  ),
  AchievementTrack(
    id: 'full_stack_generalist',
    domain: 'tech',
    titleZh: '全栈多面手',
    tiers: const [
      AchievementTier(level: 1, targetValue: 2, rewardDescZh: '获得跨专业标签'),
      AchievementTier(level: 2, targetValue: 4, rewardDescZh: '解锁混合课表主题'),
      AchievementTier(level: 3, targetValue: 6, rewardDescZh: '获得全栈徽记'),
    ],
  ),
  AchievementTrack(
    id: 'campus_popularity',
    domain: 'social',
    titleZh: '校园人气王',
    tiers: const [
      AchievementTier(level: 1, targetValue: 60, rewardDescZh: '获得熟人名片'),
      AchievementTier(level: 2, targetValue: 80, rewardDescZh: '解锁人脉网主题'),
      AchievementTier(level: 3, targetValue: 95, rewardDescZh: '获得校园人气徽记'),
    ],
  ),
  AchievementTrack(
    id: 'dayuwan_regular',
    domain: 'social',
    titleZh: '大渔湾常客',
    tiers: const [
      AchievementTier(level: 1, targetValue: 3, rewardDescZh: '获得约饭贴纸'),
      AchievementTier(level: 2, targetValue: 8, rewardDescZh: '解锁夜游相册框'),
      AchievementTier(level: 3, targetValue: 18, rewardDescZh: '获得湾区常客徽记'),
    ],
  ),
  AchievementTrack(
    id: 'money_maker',
    domain: 'wealth',
    titleZh: '搞钱小能手',
    tiers: const [
      AchievementTier(level: 1, targetValue: 500, rewardDescZh: '获得零钱包主题'),
      AchievementTier(level: 2, targetValue: 1500, rewardDescZh: '解锁副业名片'),
      AchievementTier(level: 3, targetValue: 3500, rewardDescZh: '获得校园创客徽记'),
      AchievementTier(level: 4, targetValue: 8000, rewardDescZh: '解锁财富终阶主题'),
    ],
  ),
  AchievementTrack(
    id: 'shop_regular',
    domain: 'wealth',
    titleZh: '小卖部常客',
    tiers: const [
      AchievementTier(level: 1, targetValue: 5, rewardDescZh: '获得购物袋贴纸'),
      AchievementTier(level: 2, targetValue: 15, rewardDescZh: '解锁商店货架主题'),
      AchievementTier(level: 3, targetValue: 35, rewardDescZh: '获得扫货徽记'),
    ],
  ),
  AchievementTrack(
    id: 'dorm_mushroom',
    domain: 'life',
    titleZh: '宿舍长蘑菇',
    tiers: const [
      AchievementTier(level: 1, targetValue: 1, rewardDescZh: '获得蘑菇贴纸'),
      AchievementTier(level: 2, targetValue: 4, rewardDescZh: '解锁宿舍夜灯主题'),
      AchievementTier(level: 3, targetValue: 10, rewardDescZh: '获得宅宿传说徽记'),
    ],
  ),
  AchievementTrack(
    id: 'treasure_bag',
    domain: 'collection',
    titleZh: '百宝袋',
    tiers: const [
      AchievementTier(level: 1, targetValue: 6, rewardDescZh: '获得物品册封面'),
      AchievementTier(level: 2, targetValue: 14, rewardDescZh: '解锁收藏柜主题'),
      AchievementTier(level: 3, targetValue: 22, rewardDescZh: '获得百宝袋徽记'),
    ],
  ),
  AchievementTrack(
    id: 'parallel_self',
    domain: 'endings',
    titleZh: '平行世界的我',
    tiers: const [
      AchievementTier(level: 1, targetValue: 3, rewardDescZh: '获得结局相册封面'),
      AchievementTier(level: 2, targetValue: 7, rewardDescZh: '解锁平行线主题'),
      AchievementTier(level: 3, targetValue: 12, rewardDescZh: '获得世界线徽记'),
      AchievementTier(level: 4, targetValue: 19, rewardDescZh: '解锁全结局纪念章'),
    ],
  ),
  for (final route in campusIfRoutes)
    AchievementTrack(
      id: 'if_badge_${route.id}',
      domain: 'endings',
      titleZh: route.displayNameZh,
      isHiddenUntilTriggered: true,
      tiers: const [
        AchievementTier(level: 1, targetValue: 1, rewardDescZh: '获得隐藏 IF 徽章'),
      ],
    ),
]);

final campusAchievementTracksById = Map<String, AchievementTrack>.unmodifiable({
  for (final track in campusAchievementTracks) track.id: track,
});

List<AchievementUnlockToast> updateAchievements(
  AchievementState state,
  CampusRun run, {
  String? runId,
  String? unlockedEndingId,
}) {
  final snapshotId = runId ?? 'seed:${run.seed}';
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
  _accumulateSnapshot(
    state,
    snapshot,
    'full_stack_generalist',
    run.roguelikeCounters['crossMajorCourseCount'] ?? 0,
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
    run.roguelikeCounters['dormMushroomCount'] ?? 0,
  );

  state.collectedItemIds
    ..addAll(run.ownedItemIds)
    ..addAll(run.consumables.keys);
  state.progressValues['treasure_bag'] = state.collectedItemIds.length;
  if (unlockedEndingId != null) {
    state.unlockedEndingIds.add(unlockedEndingId);
  }
  state.progressValues['parallel_self'] = state.unlockedEndingIds.length;

  for (final entry in run.ifProgress.entries) {
    if (entry.value.stage >= 1 && campusIfRoutesById.containsKey(entry.key)) {
      state.triggeredIfRouteIds.add(entry.key);
    }
  }
  for (final routeId in state.triggeredIfRouteIds) {
    state.progressValues['if_badge_$routeId'] = 1;
  }

  final toasts = <AchievementUnlockToast>[];
  for (final track in campusAchievementTracks) {
    if (track.isHiddenUntilTriggered &&
        !state.triggeredIfRouteIds.contains(_routeIdForBadge(track.id))) {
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
      ));
    }
  }
  return List.unmodifiable(toasts);
}

List<AchievementViewModel> buildVisibleAchievements(AchievementState state) =>
    List.unmodifiable([
      for (final track in campusAchievementTracks)
        _visibleAchievement(track, state),
    ]);

AchievementViewModel _visibleAchievement(
  AchievementTrack track,
  AchievementState state,
) {
  final routeId = _routeIdForBadge(track.id);
  final hidden = track.isHiddenUntilTriggered &&
      !state.triggeredIfRouteIds.contains(routeId);
  final unlockedLevel = state.unlockedLevels[track.id] ?? 0;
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

String _routeIdForBadge(String trackId) =>
    trackId.startsWith('if_badge_') ? trackId.substring(9) : '';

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
