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
        run, route.actionId, 'if_route:${route.id}:$stage')) {
      return stage;
    }
  }
  return null;
}

bool campusIsAvailableIfScene(CampusRun run, String source) {
  final (:routeId, :stage) = parseIfRouteSceneSource(source);
  return campusNextIfStage(run, routeId) == stage;
}

int _weeklyIfRouteRank(CampusRun run, int index) {
  var hash = run.seed * 31 + run.totalWeekPlayed * 131 + index * 17;
  hash ^= (hash >> 16);
  hash = (hash * 0x45d9f3b) & 0x7fffffff;
  return hash ^ (hash >> 16);
}

/// Lists up to [CampusIfRouteBalance.maxWeeklyVisibleRoutes] open IF routes for
/// the current week, prioritizing already-started routes (Stage 3 > 2 > 1).
List<({CampusIfRoute route, int stage, String actionId})>
    eligibleIfOpportunitiesForRun(CampusRun run) =>
        _ifOpportunitiesForRun(run, showCompleted: false);

/// Keep this week's completed cards in the list alongside open opportunities.
List<({CampusIfRoute route, int stage, String actionId})>
    visibleIfOpportunitiesForRun(CampusRun run) =>
        _ifOpportunitiesForRun(run, showCompleted: true);

List<({CampusIfRoute route, int stage, String actionId})>
    _ifOpportunitiesForRun(CampusRun run, {required bool showCompleted}) {
  final modifiers = ItemModifierPipeline.forRun(run);

  final candidates = <({
    CampusIfRoute route,
    int stage,
    String actionId,
    bool completed,
    int planner,
    int score,
    double affinity,
    int weeklyRank,
    int index,
  })>[];

  for (final (index, route) in campusIfRoutes.indexed) {
    final actionId = route.actionId;
    final completedStage =
        showCompleted ? _completedIfStageThisWeek(run, route) : null;
    final stage = completedStage ?? campusNextIfStage(run, route.id);
    if (stage == null) continue;
    candidates.add((
      route: route,
      stage: stage,
      actionId: actionId,
      completed: completedStage != null,
      planner: campusPlannerIfBoost(run, route.id) ? 1 : 0,
      score: ifRouteProgressScore(run, route),
      affinity: modifiers.ifAffinityMultiplier(route.id),
      weeklyRank: _weeklyIfRouteRank(run, index),
      index: index,
    ));
  }

  candidates.sort((a, b) {
    if (a.completed != b.completed) return a.completed ? -1 : 1;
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
    for (final (index, c) in candidates.indexed)
      if (c.completed || index < CampusIfRouteBalance.maxWeeklyVisibleRoutes)
        (route: c.route, stage: c.stage, actionId: c.actionId),
  ];
}
