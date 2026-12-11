import '../events/event_registry.dart';
import 'campus_fallback_policy.dart';
import 'campus_if_catalog.dart' show campusIfRoutesById;

/// Canonical 9-tab IDs for the Campus activity area bar.
abstract final class CampusActivityTab {
  static const String food = 'food';
  static const String rest = 'rest';
  static const String study = 'study';
  static const String research = 'research';
  static const String social = 'social';
  static const String clubs = 'clubs';
  static const String outings = 'outings';
  static const String work = 'work';
  static const String special = 'special';

  static const List<String> all = <String>[
    food,
    rest,
    study,
    research,
    social,
    clubs,
    outings,
    work,
    special,
  ];

  static String normalize(String raw) => normalizeActivityTabId(raw);
}

/// Validates that [raw] is a canonical [CampusActivityTab] ID, failing fast otherwise.
String normalizeActivityTabId(String raw) {
  if (CampusActivityTab.all.contains(raw)) return raw;
  CampusFallbackPolicy.failMissingConfig(
    'activity.tab',
    'Unknown CampusActivityTab ID "$raw"',
  );
}

/// Lightweight, low-penalty campus slice-of-life events eligible for the
/// weekly opening mini-theater chain (when no festival/milestone occupies the
/// slot, or as an extra opening beat).
const List<String> campusWeeklyOpeningSliceIds = <String>[
  'cat_on_keyboard',
  'piano_room_open_slot',
  'print_corner_reverse',
  'locker_wrong_meal_code',
  'laundry_rain_tumble',
  'ev_album_full',
  'ev_canteen_gpa_anxiety',
  'canteen_last_dumplings',
  'familymart_professor',
  'library_tea_room',
  'roommate_late_lamp',
  'dorm_mahjong_after_midterm',
  'track_night_run',
  'dayuwan_evening_ride',
];

String tabForActionId(String actionId, {String? sceneSource}) {
  if (sceneSource == 'dateMeet' ||
      sceneSource == 'dormCoop' ||
      sceneSource == 'peerInvite' ||
      sceneSource == 'alumniCoffee' ||
      (sceneSource != null && sceneSource.startsWith('peerInvite:'))) {
    return CampusActivityTab.social;
  }
  if (sceneSource == 'campusBreakfast' || sceneSource == 'noodlePickup') {
    return CampusActivityTab.food;
  }
  return switch (actionId) {
    'class' => CampusActivityTab.study,
    'research' => CampusActivityTab.research,
    'meal' => CampusActivityTab.food,
    'rest' => CampusActivityTab.rest,
    'social' || 'friends' => CampusActivityTab.social,
    'club' => CampusActivityTab.clubs,
    'work' => CampusActivityTab.work,
    'life' => CampusActivityTab.outings,
    _ => CampusFallbackPolicy.failMissingConfig(
        'activity.tab',
        'Unknown actionId "$actionId"',
      ),
  };
}

String tabForQueuedEvent(QueuedCampusStory event) {
  return tabForActionId(event.actionId, sceneSource: event.sceneSource);
}

/// Parses and validates an explicit `if_route:<routeId>:<stage>` scene source.
/// Throws [StateError] on any malformed source, unknown route, or invalid stage.
({String routeId, int stage}) parseIfRouteSceneSource(String sceneSource) {
  final parts = sceneSource.split(':');
  if (parts.length != 3 || parts[0] != 'if_route') {
    throw StateError('Invalid IF route scene source "$sceneSource".');
  }
  final routeId = parts[1];
  final stage = int.tryParse(parts[2]);
  if (!campusIfRoutesById.containsKey(routeId) ||
      stage == null ||
      stage < 1 ||
      stage > 3) {
    throw StateError('Unknown IF route scene source "$sceneSource".');
  }
  return (routeId: routeId, stage: stage);
}

/// Canonical tab for an IF route opportunity (single source of truth).
/// All IF opportunities belong exclusively to [CampusActivityTab.special]
/// so they never pollute unrelated daily tabs (e.g. food / rest) and every
/// tab's badge count matches its rendered special/event cards 1-to-1.
String tabForIfOpportunity(String sceneSource) {
  parseIfRouteSceneSource(sceneSource);
  return CampusActivityTab.special;
}
