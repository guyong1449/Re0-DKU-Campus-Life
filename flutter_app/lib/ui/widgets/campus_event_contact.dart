import '../../domain/events/campus_story_event.dart';
import '../../domain/events/event_registry.dart' show campusEventRegistry;
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_faculty_directory.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';

class CampusEventContact {
  const CampusEventContact.sceneOnly({
    required this.id,
    required this.styleKey,
    required this.name,
    this.bond = CampusBond.friendship,
  }) : person = null;

  CampusEventContact._fromRoster(
    CampusPerson profile, {
    required this.name,
    required this.bond,
  })  : person = profile,
        id = profile.id,
        styleKey = profile.styleKey;

  final String id;
  final String styleKey;
  final RelationshipCopy name;
  final CampusBond bond;
  final CampusPerson? person;

  String displayName(bool chinese) => campusContactDisplayName(
        name,
        chinese,
        isCustom: person == null || person!.isCustomName,
      );
}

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
  final speaker = (scene.speakerNameEn, scene.speakerNameZh);
  final name = speaker.$1.isNotEmpty || speaker.$2.isNotEmpty
      ? speaker
      : cast is CampusRoleStoryCast
          ? cast.name
          : null;
  return campusContactById(run, id, fallbackName: name);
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
  final reference = contactId.trim();
  final isRomance =
      CampusMilestoneCopyCatalog.roleForNode(reference) == 'crush';
  final activeProfessor =
      reference == 'professor:@active' ? run.activeProfessor() : null;
  final id = switch (reference) {
    'crush' => run.activeCrushId,
    'roommate' => run.activeRoommateId,
    'professor:@active' => 'professor:${activeProfessor!.$1}',
    _ => reference,
  };
  if (run.people.byId(id) case final person?) {
    final name = _customContactName(run, person.id) ??
        activeProfessor?.$2 ??
        (person.isProfessor
            ? _professorDisplayName(person.id, fallbackName)
            : (person.nameEn, person.nameZh));
    return CampusEventContact._fromRoster(
      person,
      name: name,
      bond: isRomance
          ? CampusBond.romance
          : person.isProfessor
              ? CampusBond.mentor
              : CampusBond.friendship,
    );
  }
  final sceneOnly = isCampusSceneOnlyActorKey(id);
  if (!sceneOnly && (id.startsWith('peer:') || fallbackName == null)) {
    CampusFallbackPolicy.failMissingConfig(
      'event_contact',
      'Unknown contactId "$contactId".',
    );
  }
  return CampusEventContact.sceneOnly(
    id: id,
    styleKey: id,
    name: fallbackName ?? (id, id),
    bond: id.startsWith('role:faculty:') || id.startsWith('professor:')
        ? CampusBond.mentor
        : CampusBond.friendship,
  );
}

RelationshipCopy _professorDisplayName(
    String id, RelationshipCopy? fallbackName) {
  final raw = id.substring(10);
  final name = CampusFacultyRoster.bilingualName(raw);
  if (fallbackName != null &&
      name.$1 == raw &&
      name.$2 == raw &&
      fallbackName.$1.isNotEmpty) {
    return fallbackName;
  }
  return name;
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
  if (campusEventRegistry.byId[scene.sceneId] case final story?) {
    return campusResolveStoryCast(run, scene, story.cast,
        isSolo: story.cast is CampusSoloStoryCast);
  }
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
  final faculty = CampusFacultyDirectory.find(raw);
  if (faculty != null) return chinese ? faculty.nameZh : faculty.nameEn;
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

/// Resolves a routine's authored speaker as a scene-only actor when it has no contact ID.
CampusEventContact? campusAuthoredEventContact(
  CampusRun run,
  DialogueScene scene,
  (String, String)? role,
) {
  final direct = campusEventContact(run, scene);
  if (direct != null) return direct;

  if (role != null) {
    final ordinary = _ordinaryEventContact(scene, role);
    if (ordinary != null) return ordinary;
  }

  final hasSceneSpeaker = scene.speakerNameEn.trim().isNotEmpty ||
      scene.speakerNameZh.trim().isNotEmpty;
  final namedRole = role ??
      (hasSceneSpeaker ? (scene.speakerNameEn, scene.speakerNameZh) : null);
  if (namedRole == null) return null;
  if (role == null) {
    final ordinary = _ordinaryEventContact(scene, namedRole);
    if (ordinary != null) return ordinary;
  }
  final roleKey = namedRole.$1.trim().isNotEmpty
      ? namedRole.$1.trim()
      : namedRole.$2.trim();
  if (roleKey.isEmpty) return null;
  final id = 'role:${scene.sceneId}:$roleKey';
  return campusContactById(run, id, fallbackName: namedRole);
}

CampusEventContact? _ordinaryEventContact(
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
      'role:faculty:${scene.sceneId}',
    _
        when RegExp(r'^(teaching assistant|ta\b)').hasMatch(en) ||
            zh.contains('助教') =>
      'ta:${scene.sceneId}',
    _ => null,
  };
  if (key == null) return null;
  final id = 'role:${scene.sceneId}:${name.$1}';
  return CampusEventContact.sceneOnly(
    id: id,
    styleKey: key,
    name: name,
    bond: key.startsWith('professor:') || key.startsWith('role:faculty:')
        ? CampusBond.mentor
        : CampusBond.friendship,
  );
}
