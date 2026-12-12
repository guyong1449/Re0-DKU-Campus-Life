part of 'campus_dialogue_engine.dart';

int? campusNextIfStage(CampusRun run, String routeId) {
  final route = campusIfRoutesById[routeId];
  if (route == null) return null;
  final progress = run.ifProgress[routeId];
  final completedStage = progress?.stage ?? 0;
  if (run.phase == CampusPhase.finale ||
      completedStage >= CampusIfRouteBalance.maxStage ||
      progress?.declinedStage3 == true ||
      run.enteredIfRouteIds.contains(routeId) ||
      campusHasConflictingIfRoute(run, routeId)) {
    return null;
  }
  if (completedStage == 0 && !route.stage1Condition(run)) {
    return null;
  }
  if (_completedIfStageThisWeek(run, route) != null) return null;
  final skipMarker = switch (completedStage) {
    0 => 'ifSkipped',
    1 => 'ifSkippedStage2',
    _ => 'ifSkippedStage3',
  };
  return run.memories.contains('$skipMarker:$routeId:${run.totalWeekPlayed}')
      ? null
      : completedStage + 1;
}

int? _completedIfStageThisWeek(CampusRun run, CampusIfRoute route) {
  for (var stage = CampusIfRouteBalance.maxStage; stage >= 1; stage--) {
    if (CampusActionRules.weeklyEventDone(
        run, route.actionId, campusIfStageSceneId(route.id, stage))) {
      return stage;
    }
  }
  return null;
}

bool campusIsAvailableIfScene(CampusRun run, String sceneId) {
  final stage = campusIfStageFromSceneId(sceneId);
  return stage != null && campusNextIfStage(run, stage.routeId) == stage.stage;
}

int _weeklyIfRouteRank(CampusRun run, int index) {
  var hash = run.seed * 31 + run.totalWeekPlayed * 131 + index * 17;
  hash ^= (hash >> 16);
  hash = (hash * 0x45d9f3b) & 0x7fffffff;
  return hash ^ (hash >> 16);
}

/// Lists open IF routes for the current week, strictly capped at
/// [CampusIfRouteBalance.maxWeeklyVisibleRoutes] total IF routes per week
/// (including routes already settled this week), prioritizing higher stages
/// (Stage 3 > 2 > 1). Completed IF routes are hidden immediately so they never
/// linger as disabled cards or backfill extra weekly slots.
List<({CampusIfRoute route, int stage, String actionId})>
    eligibleIfOpportunitiesForRun(CampusRun run) {
  final completedThisWeek = campusIfRoutes
      .where((route) => _completedIfStageThisWeek(run, route) != null)
      .length;
  final remainingSlots =
      CampusIfRouteBalance.maxWeeklyVisibleRoutes - completedThisWeek;
  if (remainingSlots <= 0) return const [];

  final modifiers = ItemModifierPipeline.forRun(run);
  final candidates = <({
    CampusIfRoute route,
    int stage,
    String actionId,
    int planner,
    int score,
    double affinity,
    int weeklyRank,
    int index,
  })>[];

  for (final (index, route) in campusIfRoutes.indexed) {
    final stage = campusNextIfStage(run, route.id);
    if (stage == null) continue;
    candidates.add((
      route: route,
      stage: stage,
      actionId: route.actionId,
      planner: campusPlannerIfBoost(run, route.id) ? 1 : 0,
      score: ifRouteProgressScore(run, route),
      affinity: modifiers.ifAffinityMultiplier(route.id),
      weeklyRank: _weeklyIfRouteRank(run, index),
      index: index,
    ));
  }

  candidates.sort((a, b) {
    final byStage = b.stage.compareTo(a.stage);
    if (byStage != 0) return byStage;
    final byPlanner = b.planner.compareTo(a.planner);
    if (byPlanner != 0) return byPlanner;
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byAffinity = b.affinity.compareTo(a.affinity);
    if (byAffinity != 0) return byAffinity;
    final byWeekly = a.weeklyRank.compareTo(b.weeklyRank);
    return byWeekly != 0 ? byWeekly : a.index.compareTo(b.index);
  });

  return [
    for (final c in candidates.take(remainingSlots))
      (route: c.route, stage: c.stage, actionId: c.actionId),
  ];
}
