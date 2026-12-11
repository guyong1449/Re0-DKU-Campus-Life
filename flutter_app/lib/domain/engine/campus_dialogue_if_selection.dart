part of 'campus_dialogue_engine.dart';

CampusIfRoute? _topEligibleIfRoute(
  CampusRun run,
  bool Function(CampusIfRoute route) isEligible,
) {
  final modifiers = ItemModifierPipeline.forRun(run);
  final candidates = [
    for (final (index, route) in campusIfRoutes.indexed)
      if (isEligible(route))
        (
          route: route,
          index: index,
          planner: campusPlannerIfBoost(run, route.id) ? 1 : 0,
          score: ifRouteProgressScore(run, route),
          affinity: modifiers.ifAffinityMultiplier(route.id),
        ),
  ];
  candidates.sort((a, b) {
    final planner = b.planner.compareTo(a.planner);
    if (planner != 0) return planner;
    final score = b.score.compareTo(a.score);
    if (score != 0) return score;
    final affinity = b.affinity.compareTo(a.affinity);
    return affinity != 0 ? affinity : a.index.compareTo(b.index);
  });
  return candidates.firstOrNull?.route;
}

bool _isStage3Eligible(
  CampusRun run,
  CampusIfRoute route,
  String actionId, {
  Set<String>? matchIds,
}) {
  if (run.totalWeekPlayed <
      _campaignWeek(run, CampusIfRouteBalance.stage3MinWeekFull)) {
    return false;
  }
  final progress = run.ifProgress[route.id];
  return progress != null &&
      progress.stage == 2 &&
      !progress.declinedStage3 &&
      !run.enteredIfRouteIds.contains(route.id) &&
      !campusHasConflictingIfRoute(run, route.id) &&
      (matchIds == null || route.taskIds.any(matchIds.contains)) &&
      route.stage3Condition(run, actionId);
}

bool _isStage2Eligible(
  CampusRun run,
  CampusIfRoute route,
  String actionId, {
  Set<String>? matchIds,
}) {
  if (run.totalWeekPlayed <
      _campaignWeek(run, CampusIfRouteBalance.stage2MinWeekFull)) {
    return false;
  }
  return run.ifProgress[route.id]?.stage == 1 &&
      !campusHasConflictingIfRoute(run, route.id) &&
      !run.memories
          .contains('ifSkippedStage2:${route.id}:${run.totalWeekPlayed}') &&
      (matchIds == null || route.taskIds.any(matchIds.contains)) &&
      route.stage2Condition(run, actionId);
}

bool _isStage1Eligible(
  CampusRun run,
  CampusIfRoute route,
  String actionId, {
  Set<String>? matchIds,
}) {
  final week = run.totalWeekPlayed;
  if (week < _campaignWeek(run, CampusIfRouteBalance.stage1MinWeekFull) ||
      week > _campaignWeek(run, CampusIfRouteBalance.stage1MaxWeekFull)) {
    return false;
  }
  final progress = run.ifProgress[route.id];
  return (progress?.stage ?? 0) == 0 &&
      !campusHasConflictingIfRoute(run, route.id) &&
      !run.memories.contains('ifSkipped:${route.id}:$week') &&
      (matchIds == null || route.taskIds.any(matchIds.contains)) &&
      route.stage1Condition(run, actionId);
}

CampusIfRoute? _eligibleStage3Route(
  CampusRun run,
  String actionId,
  Set<String> matchIds,
) {
  if (run.totalWeekPlayed < _campaignWeek(run, CampusIfRouteBalance.stage3MinWeekFull)) return null;
  return _topEligibleIfRoute(
    run,
    (route) => _isStage3Eligible(run, route, actionId, matchIds: matchIds),
  );
}

CampusIfRoute? _eligibleStage2Route(
  CampusRun run,
  String actionId,
  Set<String> matchIds,
) {
  if (run.totalWeekPlayed < _campaignWeek(run, CampusIfRouteBalance.stage2MinWeekFull)) return null;
  return _topEligibleIfRoute(
    run,
    (route) => _isStage2Eligible(run, route, actionId, matchIds: matchIds),
  );
}

CampusIfRoute? _eligibleStage1Route(
  CampusRun run,
  String actionId,
  Set<String> matchIds,
  Random random,
) {
  if (run.totalWeekPlayed < _campaignWeek(run, CampusIfRouteBalance.stage1MinWeekFull) ||
      run.totalWeekPlayed > _campaignWeek(run, CampusIfRouteBalance.stage1MaxWeekFull)) {
    return null;
  }
  final candidates = [
    for (final route in _plannerWeightedRoutes(run))
      if (_isStage1Eligible(run, route, actionId, matchIds: matchIds)) route,
  ];
  if (candidates.isEmpty) return null;
  final boosted =
      candidates.where((route) => campusPlannerIfBoost(run, route.id)).toList();
  final pool = boosted.isNotEmpty ? boosted : candidates;
  if (pool.length == 1) return pool.first;
  final weights = [
    for (final route in pool) max(1, 1 + ifRouteProgressScore(run, route) * 2),
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var i = 0; i < pool.length; i++) {
    roll -= weights[i];
    if (roll < 0) return pool[i];
  }
  return pool.last;
}

Iterable<CampusIfRoute> _plannerWeightedRoutes(CampusRun run) sync* {
  for (final route in campusIfRoutes) {
    if (campusPlannerIfBoost(run, route.id)) yield route;
  }
  for (final route in campusIfRoutes) {
    if (!campusPlannerIfBoost(run, route.id)) yield route;
  }
}

int _campaignWeek(CampusRun run, int standardWeek) =>
    run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks
        ? max(
            1,
            (standardWeek *
                    CampusBalanceConfig.sprintCampaignWeeks /
                    CampusBalanceConfig.fullCampaignWeeks)
                .ceil(),
          )
        : standardWeek;

String _primaryActionIdForIfRoute(CampusIfRoute route) {
  const ordered = [
    'class',
    'research',
    'social',
    'work',
    'rest',
    'meal',
    'club',
    'life',
  ];
  for (final id in ordered) {
    if (route.taskIds.contains(id)) return id;
  }
  return 'life';
}

/// Returns all currently eligible IF route opportunities (Stage 3 > 2 > 1)
/// deterministically without random trigger-chance filtering, so they can be
/// surfaced directly in the dedicated Special ("特殊") activity tab.
List<({CampusIfRoute route, int stage, String actionId})>
    eligibleIfOpportunitiesForRun(CampusRun run) {
  final modifiers = ItemModifierPipeline.forRun(run);

  final candidates = <({
    CampusIfRoute route,
    int stage,
    String actionId,
    int planner,
    int score,
    double affinity,
    int index,
  })>[];

  for (final (index, route) in campusIfRoutes.indexed) {
    final actionId = _primaryActionIdForIfRoute(route);
    int? stage;
    if (_isStage3Eligible(run, route, actionId)) {
      stage = 3;
    } else if (_isStage2Eligible(run, route, actionId)) {
      stage = 2;
    } else if (_isStage1Eligible(run, route, actionId)) {
      stage = 1;
    }
    if (stage == null) continue;
    candidates.add((
      route: route,
      stage: stage,
      actionId: actionId,
      planner: campusPlannerIfBoost(run, route.id) ? 1 : 0,
      score: ifRouteProgressScore(run, route),
      affinity: modifiers.ifAffinityMultiplier(route.id),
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
    return byAffinity != 0 ? byAffinity : a.index.compareTo(b.index);
  });

  return [
    for (final c in candidates)
      (route: c.route, stage: c.stage, actionId: c.actionId),
  ];
}
