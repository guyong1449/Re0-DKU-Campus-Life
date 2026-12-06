import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';

typedef CampusEventContact = ({
  String id,
  String styleKey,
  RelationshipCopy name,
  CampusBond bond,
});

CampusEventContact campusEventContact(CampusRun run, DialogueScene scene) {
  final en = scene.speakerNameEn.toLowerCase().trim();
  final zh = scene.speakerNameZh.trim();
  bool matches(RelationshipCopy name) =>
      name.$1.toLowerCase() == en || name.$2 == zh;
  CampusEventContact faculty(RelationshipCopy name) => (
        id: 'professor:${name.$2}',
        styleKey: 'professor:${name.$2}',
        name: name,
        bond: CampusBond.mentor
      );
  CampusEventContact peer(String id, RelationshipCopy name) =>
      (id: id, styleKey: 'peer:$id', name: name, bond: CampusBond.friendship);

  for (final entry in campusPeers.entries) {
    if (matches(entry.value.name)) return peer(entry.key, entry.value.name);
  }
  for (final course in {...run.enrolledCourseIds, ...run.courses}) {
    final name = run.instructor(course);
    if (matches(name)) return faculty(name);
  }
  for (final name in run.professorEncounters.values) {
    if (matches(name)) return faculty(name);
  }
  if (RegExp(r'^(prof|instructor|research mentor|teaching assistant|ta\b)')
          .hasMatch(en) ||
      zh.contains('老师') ||
      zh.contains('教授') ||
      zh.contains('助教')) {
    final course = run.enrolledCourseIds.firstOrNull;
    return faculty(
        course == null ? run.visitingProfessor : run.instructor(course));
  }
  final candidates = campusPeers.entries.toList();
  final key = '${scene.sceneId}:$en';
  var hash = run.seed & 0x7fffffff;
  for (final ch in key.codeUnits) {
    hash = (31 * hash + ch) & 0x7fffffff;
  }
  final entry = candidates[hash % candidates.length];
  return peer(entry.key, entry.value.name);
}

RelationshipCopy campusEncounterActionTitle(String action) => switch (action) {
      'class' => ('Coursework', '课业'),
      'research' => ('Research project', '科研项目'),
      'work' => ('Campus shift', '校园兼职'),
      'meal' => ('Meal together', '一起吃饭'),
      'rest' => ('Back at the dorm', '回宿舍休息'),
      _ => ('Campus encounter', '校园偶遇'),
    };

String campusContactDisplayName(RelationshipCopy name, bool chinese) {
  if (chinese) return name.$2;
  final value = name.$1;
  const names = {
    '陈': 'Chen',
    '何': 'He',
    '周': 'Zhou',
    '林': 'Lin',
    '方': 'Fang',
    '高': 'Gao',
    '张': 'Zhang',
    '于': 'Yu',
    '程': 'Cheng',
    '严': 'Yan',
    '明远': 'Mingyuan',
    '知秋': 'Zhiqiu',
    '以安': 'Yi’an',
    '清和': 'Qinghe',
    '思源': 'Siyuan',
    '书宁': 'Shuning',
    '景行': 'Jingxing',
    '晨星': 'Chenxing',
    '以南': 'Yinan',
    '言秋': 'Yanqiu',
  };
  if (value.length == 3 &&
      names.containsKey(value.substring(0, 1)) &&
      names.containsKey(value.substring(1))) {
    return '${names[value.substring(0, 1)]} ${names[value.substring(1)]}';
  }
  return value;
}
