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
