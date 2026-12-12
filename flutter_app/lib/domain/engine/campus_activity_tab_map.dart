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

  static String requireQueuedTab(Object? value, String eventId) {
    if (value is String && value != special && all.contains(value)) {
      return value;
    }
    throw FormatException(
        'Invalid activityTab "$value" in queued story "$eventId".');
  }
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
