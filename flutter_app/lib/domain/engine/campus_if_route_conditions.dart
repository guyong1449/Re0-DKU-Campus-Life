part of 'campus_if_catalog.dart';

int _counter(CampusRun run, String key) => CampusFallbackPolicy.counterOrZero(run.roguelikeCounters, key);

int _ifStat(CampusRun run, {required int full, required int sprint}) =>
    run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks
        ? sprint
        : full;


/// Returns every identifier an IF route may use for one visible campus action.
///
/// The dashboard schedules canonical actions (`class`, `research`, ...), while
/// the dialogue layer renders a concrete scene (`gcc`, `lab`, ...).  Keeping
/// both here lets old saves and event-authored scene ids continue to work
/// without making route activation depend on which id the UI happened to pass.
Set<String> campusIfActionMatchIds(
  String actionId, {
  String? sceneSource,
}) {
  final source = sceneSource ?? actionId;
  final ids = <String>{actionId, source};
  switch (source) {
    case 'gcc':
      ids.add('class');
      break;
    case 'lab':
      ids.add('research');
      break;
    case 'noodlePickup':
    case 'peerMeal':
    case 'dateMeet':
      ids.addAll(const {'social', 'meal'});
      break;
    case 'fair':
      ids.add('work');
      break;
    case 'expo':
    case 'dormCoop':
    case 'lessonOffline':
    case 'tieredShorts':
    case 'outing':
    case 'baySunset':
      ids.addAll(const {'club', 'life'});
      break;
    case 'rest':
      ids.add('rest');
      break;
  }
  return ids;
}

const _plannerAcademicActionIds = {
  'class',
  'research',
  'gcc',
  'lab',
  'baseline',
  'libraryCheckNotes',
  'officeMap',
  'srsPoster',
};
const _plannerLeisureActionIds = {
  'rest',
  'meal',
  'social',
  'life',
  'lessonOffline',
  'tieredShorts',
  'dormCoop',
  'peerMeal',
  'noodlePickup',
  'dateMeet',
};

int _plannerUpgradeCount(CampusRun run) =>
    CampusShopEngine.actionPointUpgradeIds
        .where(run.ownedItemIds.contains)
        .length;

/// Single source of truth for IF routes eligible for low-energy trigger boost.
final campusLowEnergyIfRouteIds = Set<String>.unmodifiable({
  for (final route in campusIfRoutes)
    if (route.lowEnergyBoostEligible) route.id,
});

/// Single source of truth mapping canonical IF ending IDs back to their route.
final campusIfRoutesByEndingId = Map<String, CampusIfRoute>.unmodifiable({
  for (final route in campusIfRoutes) route.endingId: route,
});

CampusIfRoute? campusIfRouteForEndingId(String endingId) =>
    campusIfRoutesByEndingId[endingId];

void recordCampusPlannerExtraApUse(CampusRun run, String actionId) {
  final upgrades = _plannerUpgradeCount(run);
  if (upgrades == 0) return;
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  final week = run.totalWeekPlayed;
  final marker = 'plannerExtraRecorded:$week:$slot';
  if (_counter(run, marker) > 0) return;

  final isAcademicPacingPush =
      _plannerAcademicActionIds.contains(actionId) && slot >= CampusIfRouteBalance.plannerAcademicMinSlot &&
          run.energy <= CampusIfRouteBalance.plannerAcademicRecordMaxEnergy;
  final isLeisurePacingBoost =
      _plannerLeisureActionIds.contains(actionId) && run.energy >= CampusIfRouteBalance.plannerLeisureRecordMinEnergy;
  if (!isAcademicPacingPush && !isLeisurePacingBoost) return;

  run.roguelikeCounters[marker] = 1;

  if (isAcademicPacingPush) {
    final weekKey = 'plannerAcademicExtra:$week';
    final used = _counter(run, weekKey) + 1;
    run.roguelikeCounters[weekKey] = used;
    final qualifiedKey = 'plannerAcademicWeek:$week';
    if (used >= CampusIfRouteBalance.plannerAcademicMinExtraPerWeek &&
        _counter(run, qualifiedKey) == 0) {
      run.roguelikeCounters[qualifiedKey] = 1;
      run.roguelikeCounters.update(
        'plannerAcademicWeeks',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return;
  }

  if (isLeisurePacingBoost) {
    run.roguelikeCounters.update(
      'plannerLeisureExtra:$week',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    run.roguelikeCounters.update(
      'plannerLeisureExtraTotal',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }
}

bool campusPlannerIfBoost(CampusRun run, String routeId) {
  if (_plannerUpgradeCount(run) == 0) return false;
  return switch (routeId) {
    'greed' => run.energy <= CampusIfRouteBalance.plannerGreedMaxEnergy &&
        _counter(run, 'plannerAcademicWeeks') >=
            CampusIfRouteBalance.plannerGreedMinWeeks,
    'sloth' =>
      run.energy >= CampusIfRouteBalance.plannerSlothMinEnergy &&
        _counter(run, 'plannerLeisureExtraTotal') >=
            CampusIfRouteBalance.plannerSlothMinLeisureTotal,
    _ => false,
  };
}

int _networkLevel(CampusRun run, String key) =>
    run.socialNetwork[key]?.level ?? 0;
bool _owned(CampusRun run, Iterable<String> ids) =>
    ids.any(run.ownedItemIds.contains);
int _slothTotal(CampusRun run) =>
    _counter(run, 'gameCount') +
    _counter(run, 'streamCount') +
    _counter(run, 'sleepCount');

/// Counts all actions that contribute to a route.
int ifRouteProgressScore(CampusRun run, CampusIfRoute route) => switch (route.id) {
  'sloth' => _slothTotal(run),
  'vainglory' => _counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount'),
  'gluttony' => _counter(run, 'imitationCount') + _counter(run, 'gluttonyCount'),
  'esports' => _counter(run, 'gameCount') + _counter(run, 'esportsCount'),
  _ => _counter(run, route.counterKey),
};

/// Mutually exclusive IF route groups: once one route in a conflicting pair
/// is active (stage >= 1 and not declined, or already entered), conflicting
/// routes are blocked from triggering or advancing.
const campusConflictingIfRoutes = <String, Set<String>>{
  'greed': {'sloth'},
  'sloth': {'greed', 'esports'},
  'esports': {'sloth'},
  'pride': {'envy', 'gluttony'},
  'envy': {'pride'},
  'gluttony': {'pride'},
};

bool campusIsIfRouteActive(CampusRun run, String routeId) {
  if (run.enteredIfRouteIds.contains(routeId)) return true;
  final progress = run.ifProgress[routeId];
  return progress != null && progress.stage >= 1 && !progress.declinedStage3;
}

bool campusHasConflictingIfRoute(CampusRun run, String routeId) {
  final conflicts = campusConflictingIfRoutes[routeId];
  if (conflicts == null || conflicts.isEmpty) return false;
  return conflicts.any((other) => campusIsIfRouteActive(run, other));
}

String? campusLockedIfVariant(CampusRun run, String routeId) {
  final prefix = 'ifVariant:$routeId:';
  for (final memory in run.memories) {
    if (memory.startsWith(prefix)) {
      final value = memory.substring(prefix.length);
      if (value.isNotEmpty) return value;
    }
  }
  return null;
}

void campusLockIfVariant(CampusRun run, String routeId, String variantKey) {
  if (campusLockedIfVariant(run, routeId) != null) return;
  run.addMemory('ifVariant:$routeId:$variantKey');
}

bool campusIsGalaxyListenerLocked(CampusRun run) {
  final locked = campusLockedIfVariant(run, 'galaxy_railway');
  if (locked != null) return locked == 'galaxy_listener';
  return run.memories.contains('mem:listened_stream') &&
      !run.memories.contains('mem:started_stream');
}

bool campusIsGalaxyStreamerLocked(CampusRun run) {
  final locked = campusLockedIfVariant(run, 'galaxy_railway');
  if (locked != null) return locked == 'galaxy_stream';
  return run.memories.contains('mem:started_stream') &&
      !run.memories.contains('mem:listened_stream');
}

/// Single canonical resolver for multi-branch IF variants across stage copy,
/// settlement counters, ending monologues, and ending scene/export rendering.
String? campusResolveIfVariant(CampusRun? run, String routeId) {
  if (run == null) return null;
  final locked = campusLockedIfVariant(run, routeId);
  if (locked != null) return locked;
  switch (routeId) {
    case 'sloth':
      final game = _counter(run, 'gameCount');
      final stream = _counter(run, 'streamCount');
      final sleep = _counter(run, 'sleepCount');
      if (game == 0 && stream == 0 && sleep == 0) return null;
      if (game >= stream && game >= sleep) return 'sloth_game';
      if (stream >= sleep) return 'sloth_stream';
      return 'sloth_sleep';
    case 'vainglory':
      return _counter(run, 'vaingloryBCount') > _counter(run, 'vaingloryACount')
          ? 'vainglory_data'
          : 'vainglory_social';
    case 'galaxy_railway':
      if (campusIsGalaxyListenerLocked(run)) return 'galaxy_listener';
      return run.memories.contains('mem:started_stream')
          ? 'galaxy_stream'
          : 'galaxy_listener';
    case 'wanderer':
      return run.money < CampusEndingBalance.wandererLightMoneyThreshold
          ? 'wanderer_light'
          : 'wanderer_full';
    default:
      return null;
  }
}

/// Resolves the active progress counter key for multi-branch IF routes so
/// Stage 2 follow-ups increment the locked sub-branch instead of flipping it.
String campusIfActiveCounterKey(CampusRun run, CampusIfRoute route) {
  switch (route.id) {
    case 'sloth':
      return switch (campusResolveIfVariant(run, 'sloth')) {
        'sloth_game' => 'gameCount',
        'sloth_stream' => 'streamCount',
        _ => 'sleepCount',
      };
    case 'vainglory':
      return campusResolveIfVariant(run, 'vainglory') == 'vainglory_data'
          ? 'vaingloryBCount'
          : 'vaingloryACount';
    default:
      return route.counterKey;
  }
}
