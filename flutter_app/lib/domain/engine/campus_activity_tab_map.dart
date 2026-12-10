import '../events/event_registry.dart';
import 'campus_if_catalog.dart' show campusIfRoutesById;
import 'campus_local_outings.dart' show campusInvitationSceneId;

/// Canonical 10-tab IDs for the Campus activity area bar.
abstract final class CampusActivityTab {
  static const String food = 'food';
  static const String rest = 'rest';
  static const String study = 'study';
  static const String research = 'research';
  static const String social = 'social';
  static const String friends = 'friends';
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
    friends,
    clubs,
    outings,
    work,
    special,
  ];
}

typedef CampusTabActionRoute = ({String tab, String actionId});

/// Audited 1-to-1 routing for all 50 `invitations.g.dart` scene IDs.
const Map<String, CampusTabActionRoute> campusInvitationTabRoutes = {
  // Study
  'makeupReview': (tab: CampusActivityTab.study, actionId: 'class'),
  'lessonOffline': (tab: CampusActivityTab.study, actionId: 'class'),
  'peer': (tab: CampusActivityTab.study, actionId: 'class'),
  'help': (tab: CampusActivityTab.study, actionId: 'class'),
  'gcc': (tab: CampusActivityTab.study, actionId: 'class'),
  'cc3': (tab: CampusActivityTab.study, actionId: 'class'),
  'teammate': (tab: CampusActivityTab.study, actionId: 'class'),
  'group': (tab: CampusActivityTab.study, actionId: 'class'),
  // Research
  'cloudHold': (tab: CampusActivityTab.research, actionId: 'research'),
  'hackSprint': (tab: CampusActivityTab.research, actionId: 'research'),
  'data': (tab: CampusActivityTab.research, actionId: 'research'),
  'baseline': (tab: CampusActivityTab.research, actionId: 'research'),
  'lab': (tab: CampusActivityTab.research, actionId: 'research'),
  'archive': (tab: CampusActivityTab.research, actionId: 'research'),
  'poster': (tab: CampusActivityTab.research, actionId: 'research'),
  'seminar': (tab: CampusActivityTab.research, actionId: 'research'),
  'mentor': (tab: CampusActivityTab.research, actionId: 'research'),
  'work': (tab: CampusActivityTab.research, actionId: 'research'),
  'innovation': (tab: CampusActivityTab.research, actionId: 'research'),
  'desk': (tab: CampusActivityTab.research, actionId: 'research'),
  'posterBlank': (tab: CampusActivityTab.research, actionId: 'research'),
  'gpuAuction': (tab: CampusActivityTab.research, actionId: 'research'),
  // Food
  'family': (tab: CampusActivityTab.food, actionId: 'life'),
  'canteen': (tab: CampusActivityTab.food, actionId: 'life'),
  'takeout': (tab: CampusActivityTab.food, actionId: 'life'),
  'dumplingAlibi': (tab: CampusActivityTab.food, actionId: 'life'),
  // Rest (dorm life & campus recharge)
  'swim': (tab: CampusActivityTab.rest, actionId: 'life'),
  'cat': (tab: CampusActivityTab.rest, actionId: 'life'),
  'ac': (tab: CampusActivityTab.rest, actionId: 'life'),
  'boardLost': (tab: CampusActivityTab.rest, actionId: 'life'),
  'washer': (tab: CampusActivityTab.rest, actionId: 'life'),
  'dryer': (tab: CampusActivityTab.rest, actionId: 'life'),
  'washerUnion': (tab: CampusActivityTab.rest, actionId: 'life'),
  // Social
  'source': (tab: CampusActivityTab.social, actionId: 'social'),
  // Friends
  'cultureAfterparty': (tab: CampusActivityTab.friends, actionId: 'social'),
  'rain': (tab: CampusActivityTab.friends, actionId: 'social'),
  'band': (tab: CampusActivityTab.friends, actionId: 'social'),
  'farewell': (tab: CampusActivityTab.friends, actionId: 'social'),
  'music': (tab: CampusActivityTab.friends, actionId: 'social'),
  'exhibit': (tab: CampusActivityTab.friends, actionId: 'social'),
  'dinner': (tab: CampusActivityTab.friends, actionId: 'social'),
  'online': (tab: CampusActivityTab.friends, actionId: 'social'),
  // Clubs
  'expo': (tab: CampusActivityTab.clubs, actionId: 'club'),
  'club': (tab: CampusActivityTab.clubs, actionId: 'club'),
  'volunteer': (tab: CampusActivityTab.clubs, actionId: 'club'),
  'diceThesis': (tab: CampusActivityTab.clubs, actionId: 'club'),
  // Outings
  'shuttle': (tab: CampusActivityTab.outings, actionId: 'life'),
  'travel': (tab: CampusActivityTab.outings, actionId: 'life'),
  // Work
  'fair': (tab: CampusActivityTab.work, actionId: 'work'),
  'mock': (tab: CampusActivityTab.work, actionId: 'work'),
};

/// Audited 1-to-1 routing for all 16 `outing_choices.g.dart` IDs.
const Map<String, CampusTabActionRoute> campusOutingTabRoutes = {
  'exhibit': (tab: CampusActivityTab.friends, actionId: 'social'),
  'campusCatPlay': (tab: CampusActivityTab.rest, actionId: 'life'),
  'tieredShorts': (tab: CampusActivityTab.social, actionId: 'social'),
  'filmScoreRoom': (tab: CampusActivityTab.study, actionId: 'class'),
  'bayBoardGame': (tab: CampusActivityTab.friends, actionId: 'social'),
  'homeMatch': (tab: CampusActivityTab.outings, actionId: 'life'),
  'band': (tab: CampusActivityTab.friends, actionId: 'social'),
  'clubMusical': (tab: CampusActivityTab.friends, actionId: 'social'),
  'bayRide': (tab: CampusActivityTab.outings, actionId: 'life'),
  'alumniCoffee': (tab: CampusActivityTab.social, actionId: 'social'),
  'fieldTripWanxiang': (tab: CampusActivityTab.outings, actionId: 'life'),
  'fieldTripFilmArchive': (tab: CampusActivityTab.outings, actionId: 'life'),
  'fieldTripYipuGarden': (tab: CampusActivityTab.outings, actionId: 'life'),
  'fieldTripMuseumOfWu': (tab: CampusActivityTab.outings, actionId: 'life'),
  'couplets': (tab: CampusActivityTab.outings, actionId: 'life'),
  'dragonBoat': (tab: CampusActivityTab.outings, actionId: 'life'),
};

/// Audited UI tab overrides for `queued_story` events whose legacy `actionId`
/// maps more naturally to a different tab in the 9-tab layout.
const Map<String, String> campusQueuedEventTabOverrides = {
  // Clearly misfiled (23)
  'roommate_late_night_takeout': CampusActivityTab.food,
  'offcampus_shoot_referral': CampusActivityTab.work,
  'kunshan_parent_tutoring': CampusActivityTab.work,
  'ev_825_morning': CampusActivityTab.study,
  'dayuwan_evening_ride': CampusActivityTab.outings,
  'ev_silent_group_chat': CampusActivityTab.clubs,
  'locker_wrong_meal_code': CampusActivityTab.food,
  'laundry_rain_tumble': CampusActivityTab.rest,
  'piano_room_open_slot': CampusActivityTab.rest,
  'roommate_late_lamp': CampusActivityTab.friends,
  'library_rain_walk': CampusActivityTab.friends,
  'dorm_mahjong_after_midterm': CampusActivityTab.friends,
  'esports_replay_review': CampusActivityTab.clubs,
  'late_study_stream_first': CampusActivityTab.social,
  'roommate_game_queue': CampusActivityTab.friends,
  'crisis_rainy_door': CampusActivityTab.friends,
  'crisis_midnight_call': CampusActivityTab.friends,
  'crisis_autumn_crossroad': CampusActivityTab.friends,
  'ev_thursday_clash': CampusActivityTab.friends,
  'two_crushes_table': CampusActivityTab.friends,
  'extra_iced_coffee': CampusActivityTab.friends,
  'ev_ai_neuro_quip': CampusActivityTab.study,
  'encrypted_usb': CampusActivityTab.study,
  // Cross-boundary refinements
  'dorm_voiceover_noise': CampusActivityTab.study,
  'familymart_oden_midnight': CampusActivityTab.food,
  'esports_scrim_invite': CampusActivityTab.friends,
  'dayuwan_sunset_bike': CampusActivityTab.friends,
  'ev_dayuwan_new_spot': CampusActivityTab.food,
  'gym_badminton_deuce': CampusActivityTab.clubs,
  'track_night_run': CampusActivityTab.friends,
  'pool_lane_checkin': CampusActivityTab.friends,
  'library_tea_room': CampusActivityTab.friends,
  'club_trailer_edit': CampusActivityTab.clubs,
};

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

CampusTabActionRoute routeForOutingOrInvitation(String id,
    {String? fallbackMetric}) {
  final sceneId = campusInvitationSceneId(id) ?? id;
  if (campusOutingTabRoutes[sceneId] case final route?) return route;
  if (campusInvitationTabRoutes[sceneId] case final route?) return route;
  return switch (fallbackMetric) {
    'academic' => (tab: CampusActivityTab.study, actionId: 'class'),
    'research' => (tab: CampusActivityTab.research, actionId: 'research'),
    'social' => (tab: CampusActivityTab.social, actionId: 'social'),
    'club' => (tab: CampusActivityTab.clubs, actionId: 'club'),
    'work' => (tab: CampusActivityTab.work, actionId: 'work'),
    'meal' => (tab: CampusActivityTab.food, actionId: 'life'),
    'rest' => (tab: CampusActivityTab.rest, actionId: 'life'),
    _ => (tab: CampusActivityTab.outings, actionId: 'life'),
  };
}

String tabForActionId(String actionId, {String? sceneSource}) {
  if (sceneSource == 'dateMeet' || sceneSource == 'dormCoop') {
    return CampusActivityTab.friends;
  }
  if (sceneSource == 'peerInvite' ||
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
    'social' => CampusActivityTab.social,
    'club' => CampusActivityTab.clubs,
    'work' => CampusActivityTab.work,
    'life' => CampusActivityTab.outings,
    _ => CampusActivityTab.outings,
  };
}

String tabForQueuedEvent(QueuedCampusStory event) {
  if (campusQueuedEventTabOverrides[event.id] case final tab?) return tab;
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
