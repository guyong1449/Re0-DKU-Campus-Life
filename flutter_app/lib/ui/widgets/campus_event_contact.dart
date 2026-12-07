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

CampusEventContact? campusEventContact(CampusRun run, DialogueScene scene) {
  final en = scene.speakerNameEn.toLowerCase().trim();
  final zh = scene.speakerNameZh.trim();
  bool matches(RelationshipCopy name) =>
      name.$1.toLowerCase() == en || name.$2 == zh;
  CampusEventContact faculty(RelationshipCopy name) => (
        id: 'professor:${name.$2}',
        styleKey: 'professor:${name.$2}',
        name: run.contactDisplayName('professor:${name.$2}', name),
        bond: CampusBond.mentor
      );
  CampusEventContact peer(String id, RelationshipCopy name) => (
        id: id,
        styleKey: 'peer:$id',
        name: run.contactDisplayName(id, name),
        bond: CampusBond.friendship
      );
  CampusEventContact relationship(
    String id,
    RelationshipCopy name,
    CampusBond bond,
  ) =>
      (
        id: id,
        styleKey: campusRecurringContacts.containsKey(id)
            ? 'contact-$id'
            : 'contact-${bond.name}',
        name: run.contactDisplayName(id, campusRecurringContacts[id] ?? name),
        bond: bond,
      );

  final knownRelationship = switch (scene.sceneId) {
    'extra:fieldwork_dialect' => (
        id: 'resident:fieldwork',
        styleKey: 'npc:resident',
        name: (scene.speakerNameEn, scene.speakerNameZh),
        bond: CampusBond.friendship,
      ),
    'extra:behavior_subject' ||
    'extra:interactive_installation' =>
      peer('che', campusPeers['che']!.name),
    'extra:dayuwan_water_sample' => peer('he', campusPeers['he']!.name),
    'extra:curation_labels' ||
    'extra:offcampus_shoot_referral' =>
      peer('yan', campusPeers['yan']!.name),
    'extra:film_construction_audio' ||
    'extra:campus_livehouse_encore' =>
      peer('maya', campusPeers['maya']!.name),
    'extra:roommate_game_queue' ||
    'extra:gym_badminton_deuce' ||
    'extra:roommate_late_lamp' =>
      relationship(
        'roommate',
        ('Roommate', '室友'),
        CampusBond.friendship,
      ),
    'extra:teammate_missing' ||
    'extra:crisis_rainy_door' => relationship(
        'study_partner',
        ('Project partner', '项目搭档'),
        CampusBond.friendship,
      ),
    'extra:summer_research_rival' ||
    'extra:showcase_topic_clash' =>
      relationship(
        'rival',
        ('Research buddy · Xiao Sun', '科研搭子 · 小孙'),
        CampusBond.friendship,
      ),
    'extra:encrypted_usb' ||
    'extra:sem_grid_drop' ||
    'extra:senior_group_meeting_invite' ||
    'extra:copy_mentor_schedule' =>
      relationship(
        'senior',
        ('Senior student', '学长 / 学姐'),
        CampusBond.friendship,
      ),
    'extra:library_rain_walk' ||
    'extra:dayuwan_sunset_bike' ||
    'extra:library_opposite_seat' ||
    'extra:extra_iced_coffee' =>
      relationship(
        'crush',
        ('Someone special', '心动对象'),
        CampusBond.romance,
      ),
    'extra:lawson_oden_midnight' => (
        id: 'crush',
        styleKey: 'npc:familiar',
        name: run.contactDisplayName('crush', ('Familiar face', '熟人')),
        bond: CampusBond.romance,
      ),
    _ => null,
  };
  if (knownRelationship != null) return knownRelationship;
  for (final entry in campusPeers.entries) {
    if (matches(entry.value.name) || matches(campusPeerName(run, entry.key))) {
      return peer(entry.key, entry.value.name);
    }
  }
  for (final course in {...run.enrolledCourseIds, ...run.courses}) {
    final name = run.instructor(course);
    if (matches(name)) return faculty(name);
  }
  for (final name in run.professorEncounters.values) {
    if (matches(name)) return faculty(name);
  }

  final ordinary = _ordinaryEventContact(run, scene,
      (scene.speakerNameEn, scene.speakerNameZh));
  if (ordinary != null) return ordinary;

  if (RegExp(r'^(prof|instructor|research mentor)').hasMatch(en) ||
      zh.contains('老师') ||
      zh.contains('教授')) {
    final course = run.enrolledCourseIds.firstOrNull;
    return faculty(
        course == null ? run.visitingProfessor : run.instructor(course));
  }
  if (en.startsWith('roommate') || zh == '室友') {
    return relationship(
      'roommate',
      ('Roommate', '室友'),
      CampusBond.friendship,
    );
  }
  return null;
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
  final raw = (chinese ? name.$2 : name.$1).trim();
  final split = raw.split(RegExp(r'\s*[/|／]\s*'));
  if (split.length == 2 && split[0].isNotEmpty && split[1].isNotEmpty) {
    final firstIsZh = RegExp(r'[\u4e00-\u9fff]').hasMatch(split[0]);
    final secondIsZh = RegExp(r'[\u4e00-\u9fff]').hasMatch(split[1]);
    if (firstIsZh != secondIsZh) {
      return chinese
          ? (firstIsZh ? split[0] : split[1])
          : (firstIsZh ? split[1] : split[0]);
    }
  }
  if (chinese) return raw;
  final value = raw;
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

/// Visual cast only. Gameplay may still assign encounters for relationship bookkeeping.
CampusEventContact? campusAuthoredEventContact(
  CampusRun run,
  DialogueScene scene,
  (String, String)? role,
) {
  final en = scene.speakerNameEn.trim().toLowerCase();
  final zh = scene.speakerNameZh.trim();
  bool matches(RelationshipCopy name) =>
      name.$1.toLowerCase() == en || name.$2 == zh;
  for (final entry in campusPeers.entries) {
    if (matches(entry.value.name) || matches(campusPeerName(run, entry.key))) {
      return (
        id: entry.key,
        styleKey: 'peer:${entry.key}',
        name: campusPeerName(run, entry.key),
        bond: CampusBond.friendship
      );
    }
  }
  for (final name in {
    for (final id in {...run.courses, ...run.enrolledCourseIds})
      run.instructor(id),
    ...run.professorEncounters.values,
    run.visitingProfessor,
  }) {
    if (matches(name)) {
      final key = 'professor:${name.$2}';
      return (
        id: key,
        styleKey: key,
        name: run.contactDisplayName(key, name),
        bond: CampusBond.mentor
      );
    }
  }
  final ordinary = _ordinaryEventContact(
      run, scene, role ?? (scene.speakerNameEn, scene.speakerNameZh));
  if (ordinary != null) return ordinary;
  final namedRole = role ??
      switch (en) {
        'classmate' ||
        'roommate' ||
        'teammate' ||
        'friend' ||
        'professor' ||
        'instructor' ||
        'teaching assistant' ||
        'ta' =>
          (scene.speakerNameEn, scene.speakerNameZh),
        _ => null,
      };
  if (namedRole == null) return null;
  final key = 'role:${scene.sceneId}:${namedRole.$1}';
  final fallback = _withClassmateName(run.seed, key, namedRole);
  return (
    id: key,
    styleKey: key,
    name: run.contactDisplayName(key, fallback),
    bond: CampusBond.friendship,
  );
}

RelationshipCopy _withClassmateName(
  int seed,
  String key,
  RelationshipCopy role,
) {
  final en = role.$1.trim().toLowerCase();
  final zh = role.$2.trim();
  if (en != 'classmate' &&
      en != 'student from another major' &&
      zh != '同学' &&
      zh != '同组同学' &&
      zh != '同班同学' &&
      zh != '跨专业同学' &&
      zh != '旁专业同学' &&
      zh != '旁专业的同学') {
    return role;
  }
  const roster = <(String, String)>[
    ('Lin Che', '林澈'),
    ('Zhou An', '周安'),
    ('Chen Yu', '陈予'),
    ('He Ning', '何宁'),
    ('Fang Ran', '方然'),
    ('Gao Xing', '高星'),
    ('Song Yan', '宋言'),
    ('Xu Qing', '许清'),
    ('Daniel', '丹尼尔'),
    ('Sofia', '索菲亚'),
    ('Oliver', '奥利弗'),
    ('Priya', '普丽娅'),
  ];
  var hash = seed;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final person = roster[hash % roster.length];
  return ('${role.$1} · ${person.$1}', '${role.$2} · ${person.$2}');
}

CampusEventContact? _ordinaryEventContact(
  CampusRun run,
  DialogueScene scene,
  RelationshipCopy name,
) {
  final en = name.$1.trim().toLowerCase();
  final zh = name.$2.trim();
  final key = switch ((en, zh)) {
    ('clerk' || 'store clerk' || 'shop clerk', _) || (_, '店员') =>
      'npc:clerk',
    ('security guard' || 'guard', _) || (_, '保安') => 'npc:guard',
    ('familiar face' || 'acquaintance', _) || (_, '熟人') => 'npc:familiar',
    ('passerby' || 'passer-by' || 'bystander', _) || (_, '路人') =>
      'npc:passerby',
    ('seller', _) || (_, '卖家') => 'npc:seller',
    ('interviewer', _) || (_, '面试官') => 'professor:mock-interviewer',
    ('curator', _) || (_, '策展人' || '策展同学') => 'npc:curator',
    (_, '科研导师' || '主持老师') => 'professor:$zh',
    _ when RegExp(r'^(teaching assistant|ta\b)').hasMatch(en) ||
        zh.contains('助教') =>
      'ta:${scene.sceneId}',
    _ => null,
  };
  if (key == null) return null;
  final id = 'role:${scene.sceneId}:${name.$1}';
  return (
    id: id,
    styleKey: key,
    name: run.contactDisplayName(id, name),
    bond: key.startsWith('professor:') ? CampusBond.mentor : CampusBond.friendship,
  );
}

bool campusEventContactUsesPortrait(CampusEventContact contact) => false;
