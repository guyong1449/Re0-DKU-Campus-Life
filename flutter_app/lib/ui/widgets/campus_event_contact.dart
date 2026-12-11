import '../../domain/events/campus_story_event.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';

typedef CampusEventContact = ({
  String id,
  String styleKey,
  RelationshipCopy name,
  CampusBond bond,
});

/// An authored performance takes priority over all other casting paths.
CampusEventContact? campusResolveStoryCast(
  CampusRun run,
  DialogueScene scene,
  CampusStoryCast cast, {
  required bool isSolo,
}) {
  if ((cast is CampusSoloStoryCast) != isSolo) {
    throw StateError('Scene cast and staging disagree: ${scene.sceneId}');
  }
  final id = switch (cast) {
    CampusSoloStoryCast() => null,
    CampusRoleStoryCast(:final styleKey) => styleKey,
    CampusDialogueStoryCast() => scene.contactId == null ||
            scene.contactId!.trim().isEmpty
        ? throw StateError('Scene lacks its authored contact: ${scene.sceneId}')
        : scene.contactId,
  };
  if (id == null) return null;
  final resolvedId = id == 'roommate' ? run.activeRoommateId : id;
  final name = cast is CampusRoleStoryCast ? cast.name : null;
  return campusContactById(run, resolvedId,
      fallbackName: name ?? (scene.speakerNameEn, scene.speakerNameZh));
}

/// IF portraits belong to the scene cast, independent of action encounters.
CampusEventContact? campusIfVisualContact(
    CampusRun run, String sceneId, RelationshipCopy? role) {
  if (role == null) return null;
  final key = switch (sceneId) {
    'if_esports_stage3' => run.activeRoommateId,
    'if_pride_stage3' => 'role:if_pride:project-teammate',
    'if_wrath_stage1' ||
    'if_wrath_stage2' ||
    'if_wrath_stage3' =>
      'role:if_wrath:teammate',
    'if_envy_stage1' || 'if_envy_stage3' => 'role:if_envy:classmate',
    _ => throw StateError('No in-person cast for IF scene $sceneId'),
  };
  return campusContactById(run, key, fallbackName: role);
}

/// Resolve the story identity from its node, not from a similarly named NPC.
String? campusMilestoneContactId(String sceneId) =>
    CampusMilestoneCopyCatalog.parseSceneId(sceneId)?.nodeId;

RelationshipCopy? _customContactName(CampusRun run, String contactId) {
  final canonical = CampusRun.canonicalContactId(contactId);
  final custom = (run.contactNames[canonical] ??
          run.contactNames[contactId] ??
          (canonical == CampusClassmateRoster.primaryCrushSlot
              ? run.contactNames['crush']
              : null))
      ?.trim();
  if (custom == null || custom.isEmpty) return null;
  return (custom, custom);
}

/// Canonical single-source resolver from an explicit [contactId].
CampusEventContact campusContactById(
  CampusRun run,
  String contactId, {
  RelationshipCopy? fallbackName,
}) {
  if (CampusMilestoneCopyCatalog.roleForNode(contactId) == 'crush') {
    final canonical = contactId == 'crush' ? run.activeCrushId : contactId;
    if (!CampusClassmateRoster.crushSlots.contains(canonical)) {
      final real = campusContactById(run, canonical);
      return (
        id: real.id,
        styleKey: real.styleKey,
        name: real.name,
        bond: CampusBond.romance
      );
    }
    return (
      id: canonical,
      styleKey: 'contact-$canonical',
      name: _customContactName(run, canonical) ?? run.classmateName(canonical),
      bond: CampusBond.romance,
    );
  }
  final normalizedPeer = CampusClassmateRoster.normalizeClassmateSlot(contactId);
  if (campusRecurringContacts.containsKey(normalizedPeer) ||
      CampusClassmateRoster.isDynamicRoommateSlot(normalizedPeer)) {
    return (
      id: normalizedPeer,
      styleKey: 'contact-$normalizedPeer',
      name: _customContactName(run, normalizedPeer) ??
          run.classmateName(normalizedPeer),
      bond: CampusBond.friendship,
    );
  }
  final peerId =
      contactId.startsWith('peer:') ? contactId.substring(5) : contactId;
  if (contactId.startsWith('peer:') || campusPeers.containsKey(peerId)) {
    return (
      id: peerId,
      styleKey: 'peer:$peerId',
      name: _customContactName(run, peerId) ?? campusPeerName(run, peerId),
      bond: CampusBond.friendship,
    );
  }
  if (contactId == 'professor:@active') {
    final (profKey, displayName) = run.activeProfessor();
    final key = 'professor:$profKey';
    return (
      id: key,
      styleKey: key,
      name: _customContactName(run, key) ?? displayName,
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
      name: _customContactName(run, contactId) ??
          run.contactDisplayName(contactId, display),
      bond: CampusBond.mentor,
    );
  }
  final isSyntheticPrefix = contactId.startsWith('role:') ||
      contactId.startsWith('npc:') ||
      contactId.startsWith('story-person:');
  if (!isSyntheticPrefix && fallbackName == null) {
    CampusFallbackPolicy.failMissingConfig(
      'event_contact',
      'Unknown contactId "$contactId" is not a registered contact and has no fallbackName.',
    );
  }
  final display = fallbackName ?? (contactId, contactId);
  if (_isGenericClassmateLabel(display.$1, display.$2)) {
    final named = campusNamedFallbackClassmate(run, contactId);
    return (
      id: contactId,
      styleKey: contactId,
      name: _customContactName(run, contactId) ?? named.name,
      bond: CampusBond.friendship,
    );
  }
  return (
    id: contactId,
    styleKey: contactId,
    name: _customContactName(run, contactId) ??
        run.contactDisplayName(contactId, display),
    bond: CampusBond.friendship,
  );
}

bool _isGenericClassmateLabel(String en, String zh) {
  final e = en.trim().toLowerCase();
  final z = zh.trim();
  const excludedZh = {'受试同学', '策展同学', '武大同学'};
  if (excludedZh.contains(z)) return false;
  if (z == '同学' ||
      z == '朋友' ||
      z == '熟悉的同伴' ||
      z == '同班同学' ||
      z == '同行同学' ||
      z == '展位同学' ||
      z == '同泳道同学' ||
      z == '看展的同学' ||
      z == '猜灯谜的同学' ||
      z == '摄影社同学' ||
      z == '读书会同学' ||
      z == '环保社同学' ||
      z == '戏曲社同学' ||
      z == '剧社同学' ||
      z == '交流同学' ||
      z == '隔壁同学' ||
      z == '同桌同学' ||
      z == '路过的同学' ||
      z == '旁边的同学' ||
      z == '前排同学' ||
      z == '后排同学' ||
      z == '一位同学' ||
      z == '那位同学' ||
      z == '这位同学' ||
      z.endsWith('的同学') ||
      (z.endsWith('同学') && z.length <= 5 && !z.contains('们'))) {
    return true;
  }
  if (e == 'classmate' ||
      e == 'friend' ||
      e == 'friends' ||
      e == 'close companion' ||
      e == 'fellow student' ||
      e == 'student' ||
      e == 'a classmate' ||
      e == 'nearby classmate' ||
      e == 'booth classmate' ||
      e == 'lane classmate' ||
      e == 'exchange student' ||
      e.endsWith(' classmate')) {
    return true;
  }
  return false;
}

CampusEventContact campusNamedFallbackClassmate(
  CampusRun run,
  String seedKey,
) {
  return campusContactById(run, campusPickMetClassmateId(run, seedKey));
}

DialogueScene campusPersonalizeGenericClassmateScene(
  CampusRun run,
  DialogueScene scene,
) {
  if (scene.isIfScene) return scene;
  final genericSpeaker =
      _isGenericClassmateLabel(scene.speakerNameEn, scene.speakerNameZh);
  if (!genericSpeaker) return scene;
  final named = campusNamedFallbackClassmate(run, scene.sceneId);
  final en = run.displayNameFor(named.id, chinese: false);
  final zh = run.displayNameFor(named.id, chinese: true);
  final rawContactId = scene.contactId?.trim();
  final hasCanonicalContact = rawContactId != null &&
      rawContactId.isNotEmpty &&
      !rawContactId.startsWith('role:');
  final contactId = hasCanonicalContact ? rawContactId : named.id;
  return scene.withContact(
    contactId,
    en,
    zh,
    replaceDefaultEn: scene.speakerNameEn,
    replaceDefaultZh: scene.speakerNameZh,
    prependIntroIfMissing: false,
    isWoman: run.contactIsWoman(named.id),
  );
}

/// Resolves an explicit target contact ID only when it maps to a canonical
/// tracked relationship contact (including `peer:` and `crush` aliases).
CampusEventContact? campusTrackedTargetContact(
  CampusRun run,
  String? targetContactId,
) {
  final trimmed = targetContactId?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  final canonical = campusRelationshipContactId(run, trimmed);
  if (canonical == null) return null;
  if (!campusTracksContactAffinity(run, canonical) &&
      !campusRecurringContacts.containsKey(canonical) &&
      !run.crushIds.contains(canonical)) {
    return null;
  }
  return campusContactById(run, canonical);
}

CampusEventContact? campusEventContact(CampusRun run, DialogueScene scene) {
  final explicit = scene.contactId;
  if (explicit != null && explicit.trim().isNotEmpty) {
    return campusContactById(
      run,
      explicit,
      fallbackName: (scene.speakerNameEn, scene.speakerNameZh),
    );
  }

  final milestoneNodeId = campusMilestoneContactId(scene.sceneId);
  if (milestoneNodeId != null) {
    return campusContactById(
      run,
      milestoneNodeId,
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
  for (final id in CampusClassmateRoster.crushSlots) {
    if (exactMatch(run.classmateName(id))) {
      return campusContactById(run, id);
    }
  }
  for (final course in {...run.enrolledCourseIds, ...run.courses}) {
    final name = run.instructor(course);
    if (exactMatch(name)) {
      return campusContactById(run, 'professor:${name.$2}', fallbackName: name);
    }
  }
  for (final name in run.knownProfessors().values.map((entry) => entry.name)) {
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
    return campusContactById(run, run.activeRoommateId);
  }
  return null;
}

String campusContactDisplayName(
  RelationshipCopy name,
  bool chinese, {
  bool isCustom = false,
}) {
  var raw = (chinese ? name.$2 : name.$1).trim();
  if (isCustom) return raw;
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
  final classmate = CampusClassmateRoster.lookup(raw);
  if (classmate != null) {
    return chinese && !classmate.heritage.isInternational
        ? classmate.zh
        : classmate.en;
  }
  final facultyResolved = CampusFacultyRoster.bilingualName(raw);
  if (facultyResolved.$1 != raw || facultyResolved.$2 != raw) {
    return facultyResolved.$1;
  }
  return raw;
}

/// Resolves a [CampusEventContact] display name, preserving custom user renames
/// verbatim without re-mapping through built-in faculty or classmate rosters.
String campusResolvedContactDisplayName(
  CampusRun run,
  CampusEventContact contact,
  bool chinese,
) {
  final custom = _customContactName(run, contact.id);
  if (custom != null) {
    return campusContactDisplayName(custom, chinese, isCustom: true);
  }
  return campusContactDisplayName(contact.name, chinese);
}

/// Visual cast only. Gameplay may still assign encounters for relationship bookkeeping.
CampusEventContact? campusAuthoredEventContact(
  CampusRun run,
  DialogueScene scene,
  (String, String)? role,
) {
  final direct = campusEventContact(run, scene);
  if (direct != null) return direct;

  if (role != null) {
    final ordinary = _ordinaryEventContact(run, scene, role);
    if (ordinary != null) return ordinary;
  }

  final hasSceneSpeaker = scene.speakerNameEn.trim().isNotEmpty ||
      scene.speakerNameZh.trim().isNotEmpty;
  final namedRole = role ??
      (hasSceneSpeaker ? (scene.speakerNameEn, scene.speakerNameZh) : null);
  if (namedRole == null) return null;
  final roleEn = namedRole.$1.trim().toLowerCase();
  final roleZh = namedRole.$2.trim();
  final recurringId = switch ((roleEn, roleZh)) {
    ('roommate', _) || (_, '室友') => run.activeRoommateId,
    ('club member' || 'club teammate', _) ||
    (_, '社团同学' || '社团队友') =>
      'mentor_club',
    ('study partner' || 'study buddy' || 'lab partner' || 'groupmate', _) ||
    (_, '学习搭档' || '实验搭档' || '组员' || '同组同学') =>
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
  final roleKey = namedRole.$1.trim().isNotEmpty
      ? namedRole.$1.trim()
      : namedRole.$2.trim();
  if (roleKey.isEmpty) return null;
  final id = 'role:${scene.sceneId}:$roleKey';
  if (_isGenericClassmateLabel(roleEn, roleZh)) {
    final named = campusNamedFallbackClassmate(run, id);
    return (
      id: id,
      styleKey: id,
      name: named.name,
      bond: CampusBond.friendship,
    );
  }
  return (
    id: id,
    styleKey: id,
    name: run.contactDisplayName(id, namedRole),
    bond: CampusBond.friendship,
  );
}

/// Ensures social peerMeal scenes without a concrete non-role contact are
/// bound to a named met classmate once, instead of guessing across UI layers.
DialogueScene campusResolveSocialPeerFallback(
  CampusRun run,
  DialogueScene scene, {
  required bool isPeerMealSocial,
}) {
  if (!isPeerMealSocial) return scene;
  final id = scene.contactId;
  if (id != null && id.isNotEmpty && !id.startsWith('role:')) return scene;
  final fallback = campusNamedFallbackClassmate(run, scene.sceneId);
  return scene.withContact(
    fallback.id,
    campusContactDisplayName(fallback.name, false),
    campusContactDisplayName(fallback.name, true),
    isWoman: run.contactIsWoman(fallback.id),
  );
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
    ('local resident' || 'resident', _) ||
    (_, '老街坊' || '当地居民') =>
      'npc:resident',
    ('test participant', _) || (_, '受试同学') => 'npc:study-participant',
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
