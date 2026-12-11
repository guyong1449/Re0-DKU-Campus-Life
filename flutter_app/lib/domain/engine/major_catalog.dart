import 'dart:convert';

import 'campus_metadata.g.dart';
import '../models/major_pack.dart';
import '../models/campus_run.dart';
import 'amcs_courses.dart';
import 'campus_fallback_policy.dart';
import 'campus_requirements.dart';

class CampusCourseMetadata {
  const CampusCourseMetadata({
    required this.id,
    required this.code,
    required this.titleZh,
    required this.titleEn,
    required this.credits,
    required this.workload,
    required this.defaultMajorId,
  });

  final String id;
  final String code;
  final String titleZh;
  final String titleEn;
  final double credits;
  final int workload;
  final String defaultMajorId;
}

const majorDivisionIds = <String, List<String>>{
  'natural_applied': [
    'amcs',
    'ds',
    'comp_design',
    'mol_bio',
    'materials',
    'env_sci',
    'global_health',
  ],
  'social_sciences': [
    'behavioral',
    'econ_pe',
    'ppe',
    'inst_gov',
    'cultures_soc',
  ],
  'arts_humanities': ['media_arts', 'humanities', 'global_china'],
};

const sharedGeneralCourseIds = <String>[
  'CCORE101',
  'CCORE201',
  'CCORE202',
  'EAP101A',
  'EAP101B',
  'EAP102A',
  'EAP102B',
  'WRIT101',
  'WOC211',
  'GCULS101',
  'PE101',
];

final _academicMetadata =
    jsonDecode(campusAcademicMetadataJson) as Map<String, dynamic>;

Map<String, T> _academicIndex<T>(
    String key, T Function(Map<String, dynamic>) decode) {
  final index = <String, T>{};
  for (final row in (_academicMetadata[key] as List).cast<Map<String, dynamic>>()) {
    final id = row['id'] as String;
    if (id.isEmpty || index.containsKey(id)) {
      throw FormatException('Invalid or duplicate academic $key ID: $id');
    }
    index[id] = decode(row);
  }
  return Map.unmodifiable(index);
}

final majorPacks = _academicIndex('majors', MajorPack.fromJson);
final campusCourseCatalog = _academicIndex('courses',
    (row) => CampusCourseMetadata(
      id: row['id'] as String,
      code: row['code'] as String,
      titleZh: row['titleZh'] as String,
      titleEn: row['titleEn'] as String,
      credits: (row['credits'] as num).toDouble(),
      workload: row['workload'] as int,
      defaultMajorId: row['defaultMajorId'] as String,
    ));

CampusCourseMetadata _requireCourse(String id) =>
    campusCourseCatalog[id] ??
    CampusFallbackPolicy.failMissingConfig(
      'major.course',
      'Unknown courseId "$id"',
    );

MajorPack majorPack(String majorId) =>
    majorPacks[majorId] ??
    CampusFallbackPolicy.failMissingConfig(
      'major.pack',
      'Unknown majorId "$majorId"',
    );

String majorDivision(String majorId) =>
    majorDivisionIds.entries
        .where((entry) => entry.value.contains(majorId))
        .map((entry) => entry.key)
        .firstOrNull ??
    CampusFallbackPolicy.failMissingConfig(
      'major.division',
      'Unknown majorId "$majorId"',
    );

String courseTitleZh(String id) => _requireCourse(id).titleZh;

String courseTitleEn(String id) => _requireCourse(id).titleEn;

double courseCredits(String id) => _requireCourse(id).credits;

String formatCourseCredits(num credits) => credits == credits.roundToDouble()
    ? credits.toInt().toString()
    : credits.toStringAsFixed(1);

int courseWorkload(String id) => _requireCourse(id).workload;

const _prerequisiteRuleCourseCodes = <String, String>{
  'CS301': 'COMPSCI 301',
  'CS303': 'COMPSCI 303',
  'CS307': 'COMPSCI 307',
  'CS320': 'COMPSCI 320',
  'CS403': 'COMPSCI 403',
  'CS404': 'COMPSCI 404',
  'CS405': 'COMPSCI 405',
  'CS406': 'COMPSCI 406',
  'INFOSCI201': 'INFOSCI 201',
  'IS205': 'INTGSCI 205',
  'MATH101': 'MATH 101',
  'MATH101A': 'MATH 101A',
  'MATH101B': 'MATH 101B',
  'MATH203': 'MATH 203',
  'MATH205': 'MATH 205',
  'MATH301': 'MATH 301',
  'MATH302': 'MATH 302',
  'MATH303': 'MATH 303',
  'MATH304': 'MATH 304',
  'MATH306': 'MATH 306',
  'MATH307': 'MATH 307',
  'MATH308': 'MATH 308',
  'MATH401': 'MATH 401',
  'MATH403': 'MATH 403',
  'MATH404': 'MATH 404',
  'MATH406': 'MATH 406',
  'MATH407': 'MATH 407',
  'MATH408': 'MATH 408',
  'MATH409': 'MATH 409',
  'MATH411': 'MATH 411',
  'MATH412': 'MATH 412',
  'MATH413': 'MATH 413',
  'MATH414': 'MATH 414',
  'MATH450': 'MATH 450',
  'STAT211': 'STATS 211',
  'STAT301': 'STATS 301',
};

String courseCode(String id) {
  final metadata = campusCourseCatalog[id];
  if (metadata != null) return metadata.code;
  final ruleCode = _prerequisiteRuleCourseCodes[id];
  if (ruleCode != null) return ruleCode;
  return _requireCourse(id).code;
}

Set<String> courseIdsForDivision(String divisionId) => {
      for (final majorId in majorDivisionIds[divisionId] ?? const <String>[])
        ...majorPack(majorId).coreCourseIds,
      for (final majorId in majorDivisionIds[divisionId] ?? const <String>[])
        ...majorPack(majorId).electiveCourseIds,
    };

final _courseSearchSeparators = RegExp(r'[\s._/·\-‐‑‒–—―−，、]+');
final _computerSciencePrefix = RegExp(r'\bcomp\s*sci(?=\s*\d)');

String _normalizeCourseSearch(String value) => String.fromCharCodes(
      value.runes.map((rune) =>
          rune >= 0xff01 && rune <= 0xff5e ? rune - 0xfee0 : rune),
    )
        .toLowerCase()
        .replaceAll(_courseSearchSeparators, ' ')
        .replaceAll(_computerSciencePrefix, 'cs')
        .replaceAll('compsci', 'cs')
        .trim();

bool courseMatchesQuery(String courseId, String query) {
  final normalizedQuery = _normalizeCourseSearch(query);
  if (normalizedQuery.isEmpty) return true;
  final fields = [
    courseId,
    courseCode(courseId),
    courseTitleZh(courseId),
    courseTitleEn(courseId),
  ].map((field) => _normalizeCourseSearch(field).replaceAll(' ', '')).toList();
  final compactQuery = normalizedQuery.replaceAll(' ', '');
  return fields.any((field) => field.contains(compactQuery)) ||
      normalizedQuery.split(' ').every(
            (term) => fields.any((field) => field.contains(term)),
          );
}

List<String> presetCourseIdsForMajor(
  String majorId, {
  required int sessionIndex,
  CampusRun? progress,
}) {
  if (majorId == 'undecided') return const [];
  final pack = majorPack(majorId);
  final gateRun = progress ?? (CampusRun.fresh(0)..majorId = majorId);
  final own =
      <String>{...pack.coreCourseIds, ...pack.electiveCourseIds}.toList();
  if (own.isEmpty) return const [];
  final offset = ((sessionIndex - 1) * 2) % own.length;
  final rotated = [...own.skip(offset), ...own.take(offset)];
  final limit = campusRoguelikeCreditLimit(sessionIndex);
  final selected = <String>[];
  var credits = 0.0;
  for (final courseId in [...rotated, ...sharedGeneralCourseIds]) {
    if (campusPassed(gateRun, courseId) ||
        campusGates(gateRun, courseId, selected).isNotEmpty) {
      continue;
    }
    final next = credits + courseCredits(courseId);
    if (!fitsCampusCourseLoad(
      [...selected, courseId],
      sessionIndex: sessionIndex,
    )) {
      continue;
    }
    selected.add(courseId);
    credits = next;
    if (credits == limit) break;
  }
  return List.unmodifiable(selected);
}

List<String> selectableCourseIdsForMajor(String majorId) {
  final own = majorPack(majorId);
  final result = <String>{
    ...own.coreCourseIds,
    ...own.electiveCourseIds,
    ...sharedGeneralCourseIds,
  };
  for (final pack in majorPacks.values) {
    if (pack.id == own.id) continue;
    result.addAll(pack.coreCourseIds);
    result.addAll(pack.electiveCourseIds);
  }
  return List.unmodifiable(result);
}

double selectedCourseCredits(Iterable<String> selectedIds) => selectedIds
    .toSet()
    .fold(0, (total, courseId) => total + courseCredits(courseId));

double campusRoguelikeCreditLimit(int sessionIndex) =>
    sessionIndex <= 1 ? 8 : 10;

// Session one allows a single four-credit course. Choosing another swaps
// only that slot, keeping any two-credit courses already picked.
Set<String> campusCoursesAfterTap(Set<String> selected, String id, int session) {
  if (selected.contains(id)) return {...selected}..remove(id);
  return {
    for (final old in selected)
      if (!(session == 1 && courseCredits(id) == 4 && courseCredits(old) == 4))
        old,
    id,
  };
}

bool fitsCampusCourseLoad(
  Iterable<String> ids, {
  required int sessionIndex,
  double? creditLimit,
}) {
  final courses = ids.toSet();
  return selectedCourseCredits(courses) <=
          (creditLimit ?? campusRoguelikeCreditLimit(sessionIndex)) &&
      (sessionIndex > 1 ||
          courses.where((id) => courseCredits(id) == 4).length <= 1);
}

bool isValidCourseSelection(
  String majorId,
  Iterable<String> selectedIds, {
  required int sessionIndex,
  CampusRun? progress,
}) {
  final listed = selectedIds.toList();
  final selected = listed.toSet();
  if (selected.isEmpty || selected.length != listed.length) return false;
  final available = selectableCourseIdsForMajor(majorId).toSet();
  final credits = selectedCourseCredits(selected);
  final gateRun = progress ?? (CampusRun.fresh(0)..majorId = majorId);
  return selected.every(available.contains) &&
      selected.every((courseId) =>
          !campusPassed(gateRun, courseId) &&
          campusGates(
            gateRun,
            courseId,
            selected.where((other) => other != courseId),
          ).isEmpty) &&
      credits > 0 &&
      fitsCampusCourseLoad(selected, sessionIndex: sessionIndex);
}

int crossMajorCourseCount(String majorId, Iterable<String> selectedIds) {
  final own = majorPack(majorId);
  final ownCourses = {...own.coreCourseIds, ...own.electiveCourseIds};
  return selectedIds.toSet().where((courseId) {
    if (ownCourses.contains(courseId)) return false;
    if (sharedGeneralCourseIds.contains(courseId)) return false;
    return majorPacks.values.any((pack) =>
        pack.coreCourseIds.contains(courseId) ||
        pack.electiveCourseIds.contains(courseId));
  }).length;
}

Map<String, double> crossMajorEventWeightBonuses(
  String majorId,
  Iterable<String> selectedIds,
) {
  final own = majorPack(majorId);
  final ownCourses = {...own.coreCourseIds, ...own.electiveCourseIds};
  final bonuses = <String, double>{};
  for (final courseId in selectedIds.toSet()) {
    if (ownCourses.contains(courseId) ||
        sharedGeneralCourseIds.contains(courseId)) {
      continue;
    }
    for (final pack in majorPacks.values) {
      if (pack.id == own.id) continue;
      if (pack.coreCourseIds.contains(courseId) ||
          pack.electiveCourseIds.contains(courseId)) {
        bonuses.update(pack.id, (value) => value + 0.20, ifAbsent: () => 0.20);
        break;
      }
    }
  }
  return Map.unmodifiable(bonuses);
}

int fullStackGeneralistProgress(
  String majorId,
  Iterable<String> selectedIds,
) =>
    crossMajorCourseCount(majorId, selectedIds);

bool get amcsPackUsesExistingCatalog => majorPacks['amcs']!
    .coreCourseIds
    .every((courseId) => amcsCourses.containsKey(courseId));

bool get allMajorCoursesHaveMetadata =>
    majorPacks.values.every((pack) => {
          ...pack.coreCourseIds,
          ...pack.electiveCourseIds,
        }.every(campusCourseCatalog.containsKey)) &&
    sharedGeneralCourseIds.every(campusCourseCatalog.containsKey);
