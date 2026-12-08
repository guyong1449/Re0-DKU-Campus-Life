import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';

typedef CampusEventContact = ({
  String id,
  String styleKey,
  RelationshipCopy name,
  CampusBond bond,
});

/// Resolve the story identity from its node, not from a similarly named NPC.
String? campusMilestoneContactId(String sceneId) =>
    CampusMilestoneCopyCatalog.parseSceneId(sceneId)?.nodeId;

int _contactHash(String text) {
  var h = 17;
  for (final unit in text.codeUnits) {
    h = (h * 31 + unit) & 0x7fffffff;
  }
  return h;
}

/// Canonical single-source resolver from an explicit [contactId].
CampusEventContact campusContactById(
  CampusRun run,
  String contactId, {
  RelationshipCopy? fallbackName,
}) {
  if (CampusMilestoneCopyCatalog.roleForNode(contactId) == 'crush') {
    return (
      id: contactId,
      styleKey: 'contact-$contactId',
      name: run.classmateName(contactId),
      bond: CampusBond.romance,
    );
  }
  if (campusRecurringContacts.containsKey(contactId)) {
    return (
      id: contactId,
      styleKey: 'contact-$contactId',
      name: run.classmateName(contactId),
      bond: CampusBond.friendship,
    );
  }
  if (contactId.startsWith('peer:')) {
    final peerId = contactId.substring(5);
    return (
      id: peerId,
      styleKey: 'peer:$peerId',
      name: campusPeerName(run, peerId),
      bond: CampusBond.friendship,
    );
  }
  if (campusPeers.containsKey(contactId)) {
    return (
      id: contactId,
      styleKey: 'peer:$contactId',
      name: campusPeerName(run, contactId),
      bond: CampusBond.friendship,
    );
  }
  if (contactId == 'professor:@active') {
    final course = run.enrolledCourseIds.firstOrNull;
    final prof =
        course == null ? run.visitingProfessor : run.instructor(course);
    final key = 'professor:${prof.$2}';
    return (
      id: key,
      styleKey: key,
      name: run.contactDisplayName(key, prof),
      bond: CampusBond.mentor,
    );
  }
  if (contactId.startsWith('professor:')) {
    final raw = contactId.substring(10);
    final resolved = CampusFacultyRoster.bilingualName(raw);
    final display = fallbackName != null &&
            resolved.$1 == raw &&
            resolved.$2 == raw &&
            fallbackName.$1.isNotEmpty
        ? fallbackName
        : resolved;
    return (
      id: contactId,
      styleKey: contactId,
      name: run.contactDisplayName(contactId, display),
      bond: CampusBond.mentor,
    );
  }
  if (contactId.startsWith('npc:') ||
      contactId.startsWith('ta:') ||
      contactId.startsWith('story-person:')) {
    final display = fallbackName ?? (contactId, contactId);
    return (
      id: contactId,
      styleKey: contactId,
      name: run.contactDisplayName(contactId, display),
      bond: CampusBond.friendship,
    );
  }
  final display = fallbackName ?? (contactId, contactId);
  return (
    id: contactId,
    styleKey: contactId,
    name: run.contactDisplayName(contactId, display),
    bond: CampusBond.friendship,
  );
}

CampusEventContact? campusEventContact(CampusRun run, DialogueScene scene) {
  final explicit = scene.contactId;
  if (explicit != null && explicit.isNotEmpty) {
    return campusContactById(
      run,
      explicit,
      fallbackName: (scene.speakerNameEn, scene.speakerNameZh),
    );
  }

  final milestone = CampusMilestoneCopyCatalog.parseSceneId(scene.sceneId);
  if (milestone != null) {
    return campusContactById(
      run,
      milestone.nodeId,
      fallbackName: (scene.speakerNameEn, scene.speakerNameZh),
    );
  }

  final en = scene.speakerNameEn.toLowerCase().trim();
  final zh = scene.speakerNameZh.trim();
  bool exactMatch(RelationshipCopy name) =>
      (name.$1.trim().isNotEmpty && en == name.$1.toLowerCase().trim()) ||
      (name.$2.trim().isNotEmpty && zh == name.$2.trim());

  for (final id in campusPeers.keys) {
    if (exactMatch(campusPeerName(run, id))) {
      return campusContactById(run, 'peer:$id');
    }
  }
  for (final id in campusRecurringContacts.keys) {
    if (exactMatch(run.classmateName(id))) {
      return campusContactById(run, id);
    }
  }
  if (exactMatch(run.classmateName('crush'))) {
    return campusContactById(run, 'crush');
  }
  for (final course in {...run.enrolledCourseIds, ...run.courses}) {
    final name = run.instructor(course);
    if (exactMatch(name)) {
      return campusContactById(run, 'professor:${name.$2}', fallbackName: name);
    }
  }
  for (final name in run.professorEncounters.values) {
    if (exactMatch(name)) {
      return campusContactById(run, 'professor:${name.$2}', fallbackName: name);
    }
  }

  // Named one-off story participant not in the reusable roster.
  if ((RegExp(r'^xiao [a-z]+$').hasMatch(en) && zh.startsWith('小')) ||
      CampusClassmateRoster.isBuiltIn(en) ||
      CampusClassmateRoster.isBuiltIn(zh)) {
    final key = 'story-person:${zh.isNotEmpty ? zh : en}';
    return (
      id: key,
      styleKey: key,
      name: (scene.speakerNameEn, scene.speakerNameZh),
      bond: CampusBond.friendship,
    );
  }

  final ordinary = _ordinaryEventContact(
      run, scene, (scene.speakerNameEn, scene.speakerNameZh));
  if (ordinary != null) return ordinary;

  if (en == 'roommate' || zh == '室友') {
    return campusContactById(run, 'roommate');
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
  var raw = (chinese ? name.$2 : name.$1).trim();
  final split = raw.split(RegExp(r'\s*[/|／]\s*'));
  if (split.length == 2 && split[0].isNotEmpty && split[1].isNotEmpty) {
    final firstIsZh = RegExp(r'[\u4e00-\u9fff]').hasMatch(split[0]);
    final secondIsZh = RegExp(r'[\u4e00-\u9fff]').hasMatch(split[1]);
    if (firstIsZh != secondIsZh) {
      raw = chinese
          ? (firstIsZh ? split[0] : split[1])
          : (firstIsZh ? split[1] : split[0]);
    }
  }
  final facultyResolved = CampusFacultyRoster.bilingualName(raw);
  if (facultyResolved.$1 != raw || facultyResolved.$2 != raw) {
    final international =
        CampusFacultyRoster.heritageFor(facultyResolved.$1)?.isInternational ==
            true;
    return chinese && !international ? facultyResolved.$2 : facultyResolved.$1;
  }
  final classmate = CampusClassmateRoster.lookup(raw);
  if (classmate == null) return raw;
  return chinese && !classmate.heritage.isInternational
      ? classmate.zh
      : classmate.en;
}

/// Visual cast only. Gameplay may still assign encounters for relationship bookkeeping.
CampusEventContact? campusAuthoredEventContact(
  CampusRun run,
  DialogueScene scene,
  (String, String)? role,
) {
  final direct = campusEventContact(run, scene);
  if (direct != null) return direct;

  final ordinary = _ordinaryEventContact(
      run, scene, role ?? (scene.speakerNameEn, scene.speakerNameZh));
  if (ordinary != null) return ordinary;

  final en = scene.speakerNameEn.trim().toLowerCase();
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
  final roleEn = namedRole.$1.trim().toLowerCase();
  final roleZh = namedRole.$2.trim();
  final recurringId = switch ((roleEn, roleZh)) {
    ('roommate', _) || (_, '室友') => 'roommate',
    ('club member' || 'club teammate', _) ||
    (_, '社团同学' || '社团队友') =>
      'mentor_club',
    ('study partner' || 'study buddy', _) ||
    (_, '学习搭档' || '实验搭档') =>
      'study_partner',
    ('research partner', _) || (_, '科研搭档') => 'rival',
    ('senior' || 'senior student', _) ||
    (_, '学长' || '学姐' || '学长 / 学姐') =>
      'senior',
    _ => null,
  };
  if (recurringId != null) {
    return campusContactById(run, recurringId);
  }
  const casualPeerRoles = {
    'classmate',
    'friend',
    'teammate',
    'project partner',
  };
  const casualPeerRolesZh = {
    '同学',
    '朋友',
    '同组同学',
    '同班同学',
    '队友',
    '项目搭档',
  };
  if (casualPeerRoles.contains(roleEn) || casualPeerRolesZh.contains(roleZh)) {
    final known = [
      ...campusPeers.keys
          .where((id) => run.studentHistory[id]?.isNotEmpty ?? false),
      ...campusRecurringContacts.keys.where(
        (id) =>
            (run.studentHistory[id]?.isNotEmpty ?? false) ||
            ((run.socialNetwork[id]?.familiarityPoints ?? 0) > 0),
      ),
    ];
    final pool = known.isNotEmpty ? known : campusPeers.keys.toList();
    if (pool.isNotEmpty) {
      final pickIndex =
          (run.seed.abs() + run.round * 13 + _contactHash(scene.sceneId)) %
              pool.length;
      final id = pool[pickIndex];
      return campusContactById(
        run,
        campusRecurringContacts.containsKey(id) ? id : 'peer:$id',
      );
    }
  }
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
  final person = CampusClassmateRoster.assignSlot(seed, key);
  return ('${role.$1} · ${person.en}', '${role.$2} · ${person.zh}');
}

CampusEventContact? _ordinaryEventContact(
  CampusRun run,
  DialogueScene scene,
  RelationshipCopy name,
) {
  final en = name.$1.trim().toLowerCase();
  final zh = name.$2.trim();
  final key = switch ((en, zh)) {
    ('clerk' || 'store clerk' || 'shop clerk', _) || (_, '店员') => 'npc:clerk',
    ('security guard' || 'guard', _) || (_, '保安') => 'npc:guard',
    ('familiar face' || 'acquaintance', _) || (_, '熟人') => 'npc:familiar',
    ('passerby' || 'passer-by' || 'bystander', _) ||
    (_, '路人') =>
      'npc:passerby',
    ('seller', _) || (_, '卖家') => 'npc:seller',
    ('interviewer', _) || (_, '面试官') => 'professor:mock-interviewer',
    ('interviewee', _) || (_, '受访者') => 'npc:interview-speaker',
    ('curator', _) || (_, '策展人' || '策展同学') => 'npc:curator',
    (
      'professor' ||
          'instructor' ||
          'guest speaker' ||
          'speaker' ||
          'research mentor' ||
          'advisor' ||
          'faculty advisor' ||
          'lecturer',
      _
    ) ||
    (_, '教授' || '老师' || '任课老师' || '科研导师' || '主持老师' || '主讲人' || '导师') =>
      'professor:${zh.isNotEmpty ? zh : en}',
    _
        when RegExp(r'^(teaching assistant|ta\b)').hasMatch(en) ||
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
    bond: key.startsWith('professor:')
        ? CampusBond.mentor
        : CampusBond.friendship,
  );
}
