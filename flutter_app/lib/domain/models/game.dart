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
      id is String && _campusSlotPattern.hasMatch(id);
  static int campusSlotNumber(String slotId) {
    final match = _campusSlotPattern.firstMatch(slotId);
    return match == null ? 0 : int.parse(match.group(1)!);
  }
  List<String> get orderedCampusSlotIds {
    final ids = <String>{
      ...campusSlotIds,
      ...campusSlots.keys,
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
  String nextNewCampusSlotId() {
    final maxNum = orderedCampusSlotIds
        .map(campusSlotNumber)
        .fold(0, (a, b) => a > b ? a : b);
    return 'slot_${maxNum + 1}';
  }
  String nextAvailableCampusSlotId() {
    for (final id in orderedCampusSlotIds) {
      if (!campusSlots.containsKey(id)) return id;
    }
    return nextNewCampusSlotId();
  }

  String language = 'en';
  CampusAppearance appearance = const CampusAppearance();
  String _studentName = '';
  bool seenAiNotice = false;
  Json campusAchievementState = {};
  CampusRun? campus;
  String activeCampusSlot = 'slot_1';
  Map<String, CampusRun> campusSlots = {};
  Map<String, String> campusSlotNames = {};
  List<String> campusSlotOrder = [];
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
      : language = json['language'] == 'zh' ? 'zh' : 'en',
        appearance = CampusAppearance.fromJson(json['appearance']),
        _studentName = CampusRun.validStudentName(json['studentName']) ?? '',
        seenAiNotice = json['seenAiNotice'] as bool? ?? false,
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
    if (campus != null && !campusSlots.containsKey(activeCampusSlot)) {
      campusSlots[activeCampusSlot] = campus!;
    }
    campus ??= campusSlots[activeCampusSlot];
  }

  Json toJson() {
    syncActiveCampusSlot();
    return {
      'language': language,
      'appearance': appearance.toJson(),
      if (_studentName.isNotEmpty) 'studentName': _studentName,
      'seenAiNotice': seenAiNotice,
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
