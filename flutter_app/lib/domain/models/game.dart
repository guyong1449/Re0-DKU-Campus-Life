import 'dart:convert';

import 'campus_appearance.dart';
import 'campus_run.dart';

typedef Json = Map<String, dynamic>;

class CourseDefinition {
  final String id;
  final String code;
  final String name, nameEn;
  final int credits;
  final int workload;
  final int difficulty;
  final bool group;
  final String category;

  CourseDefinition(Json data)
      : id = data['id'] as String,
        code = data['code'] as String,
        name = data['name'] as String,
        nameEn = (data['nameEn'] ?? data['code']) as String,
        credits = data['credits'] as int,
        workload = data['w'] as int,
        difficulty = data['diff'] as int,
        group = data['group'] as bool,
        category = data['cat'] as String;

}

class EventCard {
  final int id;
  final String name;
  final String effect;
  final String concept;
  final String nameEn, effectEn, conceptEn;
  final String trigger;

  EventCard(Json data)
      : id = data['id'] as int,
        name = data['name'] as String,
        effect = data['effect'] as String,
        concept = data['osConcept'] as String,
        nameEn = data['nameEn'] as String,
        effectEn = data['effectEn'] as String,
        conceptEn = data['osConceptEn'] as String,
        trigger = data['trigger'] as String;
}

class GameCatalog {
  final Map<String, CourseDefinition> courses;
  final Map<int, EventCard> events;

  GameCatalog(String curriculum, String events)
      : courses = _index(
          (jsonDecode(curriculum) as Json)['courses'],
          'assets/curriculum.json',
          CourseDefinition.new,
          (course) => course.id,
        ),
        events = _index(
          jsonDecode(events),
          'assets/events.json',
          EventCard.new,
          (event) => event.id,
        );

  static Map<K, T> _index<K, T>(
    Object? rows,
    String source,
    T Function(Json row) decode,
    K Function(T item) id,
  ) {
    if (rows is! List) throw FormatException('Expected a list in $source');
    final index = <K, T>{};
    for (final (position, row) in rows.indexed) {
      if (row is! Json) {
        throw FormatException('Expected an object at $source row $position');
      }
      final T item;
      try {
        item = decode(row);
      } on TypeError {
        throw FormatException('Invalid fields at $source row $position');
      }
      final key = id(item);
      if (index.containsKey(key)) {
        throw FormatException('Duplicate ID $key in $source');
      }
      index[key] = item;
    }
    return Map<K, T>.unmodifiable(index);
  }
}

class GameSave {
  static const campusSlotIds = ['slot_1', 'slot_2', 'slot_3'];
  static final RegExp _campusSlotPattern = RegExp(r'^slot_([1-9]\d*)$');
  static bool isValidCampusSlotId(Object? id) =>
      id is String && campusSlotNumber(id) > 0;
  static int campusSlotNumber(String slotId) {
    final digits = _campusSlotPattern.firstMatch(slotId)?.group(1);
    return digits == null ? 0 : int.tryParse(digits, radix: 10) ?? 0;
  }
  List<String> get orderedCampusSlotIds {
    final ids = <String>{
      ...campusSlotIds,
      ...campusSlots.keys.where(isValidCampusSlotId),
      for (final id in campusSlotOrder)
        if (isValidCampusSlotId(id)) id,
    };
    if (isValidCampusSlotId(activeCampusSlot)) ids.add(activeCampusSlot);
    final ordered = <String>[];
    for (final id in campusSlotOrder) {
      if (ids.remove(id)) ordered.add(id);
    }
    final remaining = ids.toList()
      ..sort((a, b) => campusSlotNumber(a).compareTo(campusSlotNumber(b)));
    ordered.addAll(remaining);
    return ordered;
  }
  String nextNewCampusSlotId({Iterable<String> additionalSlotIds = const []}) {
    final ids = {...orderedCampusSlotIds, ...additionalSlotIds};
    final maxNum = ids
        .map(campusSlotNumber)
        .fold(0, (a, b) => a > b ? a : b);
    final next = maxNum + 1;
    if (next > maxNum) return 'slot_$next';
    // The largest integer slot cannot be incremented. Reuse the first gap.
    var available = 1;
    while (ids.contains('slot_$available')) {
      available++;
    }
    return 'slot_$available';
  }
  String nextAvailableCampusSlotId() {
    for (final id in orderedCampusSlotIds) {
      if (!campusSlots.containsKey(id)) return id;
    }
    return nextNewCampusSlotId();
  }

  static const defaultLanguage = 'zh';
  String language = defaultLanguage;
  CampusAppearance appearance = const CampusAppearance();
  String _studentName = '';
  bool seenAiNotice = false;
  Json campusAchievementState = {};
  CampusRun? campus;
  String activeCampusSlot = 'slot_1';
  Map<String, CampusRun> campusSlots = {};
  Map<String, String> campusSlotNames = {};
  List<String> campusSlotOrder = [];
  static const loungeThemeKeys = {'sunlit', 'bayDusk', 'lateLamp'};
  static String? validLoungeThemeOverride(Object? value) =>
      value is String && loungeThemeKeys.contains(value) ? value : null;
  static String? validLoungeKey(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  static List<String>? validLoungeResidentIds(Object? value) {
    if (value is! List) return null;
    final seen = <String>{};
    return [
      for (final raw in value)
        if (raw is String && raw.trim().isNotEmpty && seen.add(raw.trim()))
          raw.trim(),
    ];
  }

  String? loungeThemeOverride;
  List<String>? loungeResidentIds;
  String? loungeSceneId;
  String? loungeSettingOverride;
  String? loungeActivityOverride;
  String? loungeExpressionOverride;
  String? loungeFxOverride;
  CampusRun? campusDemo;

  String get studentName =>
      CampusRun.validStudentName(campus?.studentName) ?? _studentName;

  set studentName(String name) {
    _studentName = name;
    campus?.studentName = name;
  }

  void syncActiveCampusSlot() {
    if (!isValidCampusSlotId(activeCampusSlot)) {
      activeCampusSlot = campusSlotIds.first;
    }
    if (campus == null) {
      campusSlots.remove(activeCampusSlot);
    } else {
      campusSlots[activeCampusSlot] = campus!;
    }
  }

  GameSave();

  GameSave.fromJson(Json json)
      : language = json['language'] == 'en' ? 'en' : defaultLanguage,
        appearance = CampusAppearance.fromJson(json['appearance']),
        _studentName = CampusRun.validStudentName(json['studentName']) ?? '',
        seenAiNotice = json['seenAiNotice'] as bool? ?? false,
        loungeThemeOverride =
            validLoungeThemeOverride(json['loungeThemeOverride']),
        loungeResidentIds = validLoungeResidentIds(json['loungeResidentIds']),
        loungeSceneId = validLoungeKey(json['loungeSceneId']),
        loungeSettingOverride = validLoungeKey(json['loungeSettingOverride']),
        loungeActivityOverride = validLoungeKey(json['loungeActivityOverride']),
        loungeExpressionOverride =
            validLoungeKey(json['loungeExpressionOverride']),
        loungeFxOverride = validLoungeKey(json['loungeFxOverride']),
        campusAchievementState = Map<String, dynamic>.from(
          json['campusAchievementState'] as Map? ?? const {},
        ),
        campus = json['campus'] == null
            ? null
            : CampusRun.fromJson(json['campus'] as Json),
        activeCampusSlot =
            isValidCampusSlotId(json['activeCampusSlot'])
                ? json['activeCampusSlot'] as String
                : campusSlotIds.first,
        campusSlots = {
          for (final entry
              in (json['campusSlots'] as Map? ?? const {}).entries)
            if (isValidCampusSlotId(entry.key) && entry.value is Map)
              entry.key as String:
                  CampusRun.fromJson(Map<String, dynamic>.from(entry.value as Map)),
        },
        campusSlotNames = {
          for (final entry
              in (json['campusSlotNames'] as Map? ?? const {}).entries)
            if (isValidCampusSlotId(entry.key) &&
                entry.value is String &&
                (entry.value as String).trim().isNotEmpty)
              entry.key as String: (entry.value as String).trim(),
        },
        campusSlotOrder = [
          for (final raw in (json['campusSlotOrder'] as List? ?? const []))
            if (isValidCampusSlotId(raw)) raw as String,
        ],
        campusDemo = json['campusDemo'] == null
            ? null
            : CampusRun.fromJson(json['campusDemo'] as Json) {
    campus ??= campusSlots[activeCampusSlot];
    syncActiveCampusSlot();
  }

  Json toJson() {
    syncActiveCampusSlot();
    return {
      'language': language,
      'appearance': appearance.toJson(),
      if (_studentName.isNotEmpty) 'studentName': _studentName,
      'seenAiNotice': seenAiNotice,
      if (loungeThemeOverride != null)
        'loungeThemeOverride': loungeThemeOverride,
      if (loungeResidentIds != null)
        'loungeResidentIds': loungeResidentIds,
      if (loungeSceneId != null) 'loungeSceneId': loungeSceneId,
      if (loungeSettingOverride != null)
        'loungeSettingOverride': loungeSettingOverride,
      if (loungeActivityOverride != null)
        'loungeActivityOverride': loungeActivityOverride,
      if (loungeExpressionOverride != null)
        'loungeExpressionOverride': loungeExpressionOverride,
      if (loungeFxOverride != null) 'loungeFxOverride': loungeFxOverride,
      if (campusAchievementState.isNotEmpty)
        'campusAchievementState': campusAchievementState,
      'campus': campus?.toJson(),
      'activeCampusSlot': activeCampusSlot,
      if (campusSlots.isNotEmpty)
        'campusSlots': {
          for (final entry in campusSlots.entries) entry.key: entry.value.toJson(),
        },
      if (campusSlotNames.isNotEmpty) 'campusSlotNames': campusSlotNames,
      if (campusSlotOrder.isNotEmpty) 'campusSlotOrder': campusSlotOrder,
      'campusDemo': campusDemo?.toJson(),
    };
  }
}
