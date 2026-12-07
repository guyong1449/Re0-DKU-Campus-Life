import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_achievement_engine.dart';

const _weekStartPrefix = 'weeklyRewardStart:';
const _breakthroughSeenPrefix = 'statBreakthroughSeen:';
const _breakthroughPendingPrefix = 'weeklyBreakthroughPending:';
const _achievementPendingPrefix = 'weeklyAchievementPending:';
const _achievementCurrentPrefix = 'weeklyAchievementEarned:';
const _highEnergyTriggeredKey = 'weeklyHighEnergyTriggered';

const _breakthroughThresholds = [60, 75, 90];

class WeeklyBreakthrough {
  const WeeklyBreakthrough({required this.stat, required this.threshold});

  final String stat;
  final int threshold;

  bool get isHighEnergy => stat == 'energy';
}

void initializeWeeklyRewardTracking(CampusRun run) {
  final counters = run.roguelikeCounters;
  for (final entry in _trackedStats(run).entries) {
    counters['$_weekStartPrefix${entry.key}'] = entry.value;
  }
  counters.remove(_highEnergyTriggeredKey);
}

void prepareWeeklyRewardTracking(CampusRun run) {
  final counters = run.roguelikeCounters;
  for (final entry in _trackedStats(run).entries) {
    counters.putIfAbsent('$_weekStartPrefix${entry.key}', () => entry.value);
  }
  if (run.energy >= 75) counters[_highEnergyTriggeredKey] = 1;
}

void recordWeeklyBreakthroughs(CampusRun run) {
  final counters = run.roguelikeCounters;
  for (final entry in _trackedStats(run).entries) {
    final start = counters['$_weekStartPrefix${entry.key}'] ?? entry.value;
    for (final threshold in _breakthroughThresholds) {
      final suffix = '${entry.key}:$threshold';
      if (start < threshold &&
          entry.value >= threshold &&
          counters['$_breakthroughSeenPrefix$suffix'] != 1) {
        counters['$_breakthroughSeenPrefix$suffix'] = 1;
        counters['$_breakthroughPendingPrefix$suffix'] = 1;
      }
    }
  }
}

void settleWeeklyRewards(GameSave save, CampusRun run, [GameCatalog? catalog]) {
  recordWeeklyBreakthroughs(run);
  final counters = run.roguelikeCounters;
  if (counters.remove(_highEnergyTriggeredKey) == 1) {
    counters['${_breakthroughPendingPrefix}energy:75'] = 1;
  }

  recordWeeklyAchievementUnlocks(run, syncAchievementState(save, run, catalog));
  for (final key in counters.keys
      .where((key) => key.startsWith(_achievementCurrentPrefix))
      .toList()) {
    final achievement = key.substring(_achievementCurrentPrefix.length);
    counters
      ..remove(key)
      ..['$_achievementPendingPrefix$achievement'] = 1;
  }

  initializeWeeklyRewardTracking(run);
}

const _unreadAchievementPrefix = 'unreadAchievement:';
const _seenAchievementPrefix = 'seenAchievement:';

Set<String> unreadCampusAchievementTracks(CampusRun run) => {
      for (final key in run.roguelikeCounters.keys)
        if (key.startsWith(_unreadAchievementPrefix))
          key.substring(_unreadAchievementPrefix.length),
    };

int unreadCampusAchievementCount(CampusRun run) =>
    unreadCampusAchievementTracks(run).length;

void markCampusAchievementsSeen(CampusRun run) {
  final counters = run.roguelikeCounters;
  for (final track in unreadCampusAchievementTracks(run)) {
    final level = counters.remove('$_unreadAchievementPrefix$track') ?? 0;
    counters['$_seenAchievementPrefix$track'] = level;
  }
}

void recordUnreadCampusAchievements(
    CampusRun run, Iterable<AchievementUnlockToast> unlocks) {
  final counters = run.roguelikeCounters;
  for (final unlock in unlocks) {
    final track = unlock.trackId;
    final key = '$_unreadAchievementPrefix$track';
    final seen = counters['$_seenAchievementPrefix$track'] ?? 0;
    if (unlock.level > seen && unlock.level > (counters[key] ?? 0)) {
      counters[key] = unlock.level;
    }
  }
}

void recordWeeklyAchievementUnlocks(
    CampusRun run, List<AchievementUnlockToast> unlocks) {
  recordUnreadCampusAchievements(run, unlocks);
  for (final unlock in unlocks) {
    run.roguelikeCounters[
        '$_achievementCurrentPrefix${unlock.trackId}:${unlock.level}'] = 1;
  }
}

List<AchievementUnlockToast> syncAchievementState(
  GameSave save,
  CampusRun run, [
  GameCatalog? catalog,
]) {
  final state = AchievementState.fromJson(save.campusAchievementState);
  final unlocks = updateAchievements(state, run,
      unlockedEndingId: campusAchievementEnding(run, catalog));
  save.campusAchievementState = state.toJson();
  return unlocks;
}

void reconcileSavedAchievements(GameSave save, GameCatalog catalog) {
  final runs = {
    ...save.campusSlots.values,
    if (save.campus case final run?) run
  };
  if (runs.isEmpty && save.campusAchievementState.isEmpty) return;
  for (final run in runs) {
    if (!run.demo) syncAchievementState(save, run, catalog);
  }
  final state = AchievementState.fromJson(save.campusAchievementState);
  if (reconcileAchievementLevels(state).isNotEmpty) {
    save.campusAchievementState = state.toJson();
  }
  final bonus = AchievementBonusSnapshot.fromState(state);
  for (final run in runs) {
    if (!run.demo) bonus.applyTo(run);
  }
}

List<AchievementUnlockToast> pendingWeeklyAchievementUnlocks(CampusRun run) {
  final unlocks = <AchievementUnlockToast>[];
  for (final key in run.roguelikeCounters.keys) {
    if (!key.startsWith(_achievementPendingPrefix)) continue;
    final encoded = key.substring(_achievementPendingPrefix.length);
    final separator = encoded.lastIndexOf(':');
    if (separator <= 0) continue;
    final trackId = encoded.substring(0, separator);
    final level = int.tryParse(encoded.substring(separator + 1));
    final track = campusAchievementTracksById[trackId];
    if (level == null || track == null) continue;
    final tier = track.tiers.where((item) => item.level == level).firstOrNull;
    if (tier == null) continue;
    unlocks.add(AchievementUnlockToast(
      trackId: trackId,
      titleZh: track.titleZh,
      level: level,
      rewardDescZh: tier.rewardDescZh,
    ));
  }
  unlocks.sort((left, right) {
    final byTrack = left.trackId.compareTo(right.trackId);
    return byTrack != 0 ? byTrack : left.level.compareTo(right.level);
  });
  return List.unmodifiable(unlocks);
}

List<WeeklyBreakthrough> pendingWeeklyBreakthroughs(CampusRun run) {
  final breakthroughs = <WeeklyBreakthrough>[];
  for (final key in run.roguelikeCounters.keys) {
    if (!key.startsWith(_breakthroughPendingPrefix)) continue;
    final encoded = key.substring(_breakthroughPendingPrefix.length);
    final separator = encoded.lastIndexOf(':');
    if (separator <= 0) continue;
    final threshold = int.tryParse(encoded.substring(separator + 1));
    if (threshold == null) continue;
    breakthroughs.add(WeeklyBreakthrough(
      stat: encoded.substring(0, separator),
      threshold: threshold,
    ));
  }
  const order = {'academic': 0, 'tech': 1, 'social': 2, 'energy': 3};
  breakthroughs.sort((left, right) {
    final byStat = (order[left.stat] ?? 99).compareTo(order[right.stat] ?? 99);
    return byStat != 0 ? byStat : left.threshold.compareTo(right.threshold);
  });
  return List.unmodifiable(breakthroughs);
}

bool hasPendingWeeklyRewards(CampusRun run) =>
    pendingWeeklyAchievementUnlocks(run).isNotEmpty ||
    pendingWeeklyBreakthroughs(run).isNotEmpty;

void acknowledgeWeeklyRewards(CampusRun run) {
  run.roguelikeCounters.removeWhere(
    (key, _) =>
        key.startsWith(_achievementPendingPrefix) ||
        key.startsWith(_breakthroughPendingPrefix),
  );
}

Map<String, int> _trackedStats(CampusRun run) => {
      'academic': run.academic,
      'tech': run.tech,
      'social': run.social,
    };
