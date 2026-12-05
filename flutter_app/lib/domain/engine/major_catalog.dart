import '../models/major_pack.dart';
import 'amcs_courses.dart';

const sharedGeneralCourseIds = <String>[
  'CCORE101',
  'CCORE201',
  'EAP101A',
  'WRIT101',
  'GCULS101',
  'PE101',
];

final majorPacks = <String, MajorPack>{
  'amcs': MajorPack(
    id: 'amcs',
    nameZh: '应用数学与计算科学',
    nameEn: 'Applied Mathematics and Computational Sciences',
    techLabelZh: '技术',
    coreCourseIds: const [
      'MATH105',
      'CS101',
      'MATH202',
      'CS201',
      'CS203',
      'CS205',
      'CS306',
      'CS308',
    ],
    electiveCourseIds: const [
      'CS204',
      'CS208',
      'CS309',
      'CS310',
      'CS311',
      'CS401',
    ],
    signatureEventTags: const ['hackathon', 'systems_lab', 'math_modeling'],
    starterHintZh: '先把数学和编程基础搭稳，再决定向算法还是系统深入。',
  ),
  'ds': MajorPack(
    id: 'ds',
    nameZh: '数据科学',
    nameEn: 'Data Science',
    techLabelZh: '建模',
    coreCourseIds: const [
      'DS101',
      'STAT102',
      'MATH202',
      'MATH206',
      'DS201',
      'DS202',
      'CS309',
    ],
    electiveCourseIds: const ['DS301', 'DS302', 'MATH405', 'CS310'],
    signatureEventTags: const ['data_challenge', 'model_demo', 'field_data'],
    starterHintZh: '统计、代码和领域问题要一起练，模型才不会只停在分数上。',
  ),
  'econ_pe': MajorPack(
    id: 'econ_pe',
    nameZh: '经济学与公共政策',
    nameEn: 'Economics and Public Policy',
    techLabelZh: '研判',
    coreCourseIds: const [
      'ECON101',
      'ECON201',
      'ECON202',
      'ECON205',
      'PUBPOL101',
      'PUBPOL201',
      'ECON301',
    ],
    electiveCourseIds: const ['ECON302', 'ECON317', 'PUBPOL301', 'MATH317'],
    signatureEventTags: const ['policy_brief', 'market_case', 'public_forum'],
    starterHintZh: '先学会读数据和制度背景，再对现实问题作出判断。',
  ),
  'media_arts': MajorPack(
    id: 'media_arts',
    nameZh: '媒体与艺术',
    nameEn: 'Media and Arts',
    techLabelZh: '创作',
    coreCourseIds: const [
      'MEDIART101',
      'MEDIART102',
      'MEDIART201',
      'MEDIART202',
      'MEDIART206',
      'MEDIART301',
    ],
    electiveCourseIds: const ['CS208', 'MEDIART302', 'MEDIART305', 'VMS201'],
    signatureEventTags: const ['gallery', 'campus_film', 'creative_jam'],
    starterHintZh: '尽早做出第一件作品，灵感会在一次次修改里变得具体。',
  ),
  'global_health': MajorPack(
    id: 'global_health',
    nameZh: '全球健康',
    nameEn: 'Global Health',
    techLabelZh: '实验',
    coreCourseIds: const [
      'GLHLTH101',
      'BIOL110',
      'GLHLTH201',
      'GLHLTH202',
      'GLHLTH301',
      'GLHLTH302',
    ],
    electiveCourseIds: const [
      'STAT102',
      'GLHLTH305',
      'ENVIRON201',
      'ETHICS201'
    ],
    signatureEventTags: const [
      'community_fieldwork',
      'health_lab',
      'case_round'
    ],
    starterHintZh: '把实验、统计和社区现场连起来，先问清楚谁真正需要帮助。',
  ),
};

MajorPack majorPack(String majorId) =>
    majorPacks[majorId] ?? majorPacks['amcs']!;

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

bool isValidThreeCourseSelection(String majorId, Iterable<String> selectedIds) {
  final selected = selectedIds.toSet();
  if (selected.length != 3) return false;
  final available = selectableCourseIdsForMajor(majorId).toSet();
  return selected.every(available.contains);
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
