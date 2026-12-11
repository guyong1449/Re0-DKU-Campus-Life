import 'dart:math' as math;

import '../engine/campus_copy_config.dart';
import '../engine/campus_social.dart'
    show campusPeers, campusRecurringContacts;
import 'campus_appearance.dart';
import 'campus_relationship.dart';
import 'campus_run.dart';

enum CampusPersonKind { classmate, crush, professor }

/// Single write DTO for updating a contact's customizable properties.
class CampusContactPatch {
  const CampusContactPatch({
    this.name,
    this.role,
    this.lookName,
    this.gender,
    this.isCrush,
    this.sprite,
  });

  final String? name;
  final String? role;
  final String? lookName;
  final String? gender;
  final bool? isCrush;
  final CampusContactSpriteOverride? sprite;

  bool get isEmpty =>
      name == null &&
      role == null &&
      lookName == null &&
      gender == null &&
      isCrush == null &&
      sprite == null;

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (role != null) 'role': role,
        if (lookName != null) 'look': lookName,
        if (gender != null) 'gender': gender,
        if (isCrush != null) 'isCrush': isCrush,
        if (sprite != null) 'sprite': sprite!.toJson(),
      };

  factory CampusContactPatch.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'];
    final parsedName = rawName is String && rawName.trim().isEmpty
        ? ''
        : relationshipText(rawName, 24);
    final rawRole = json['role'];
    final parsedRole = json.containsKey('role')
        ? (relationshipText(rawRole, 24) ?? '')
        : null;
    final rawLook = json['look'] ?? json['lookName'];
    final parsedLook = rawLook is String ? rawLook : null;
    final rawGender = json['gender'];
    final parsedGender = rawGender is String &&
            (rawGender == 'man' || rawGender == 'woman' || rawGender.isEmpty)
        ? rawGender
        : null;
    final rawCrush = json['isCrush'];
    return CampusContactPatch(
      name: parsedName,
      role: parsedRole,
      lookName: parsedLook,
      gender: parsedGender,
      isCrush: rawCrush is bool ? rawCrush : null,
      sprite: CampusContactSpriteOverride.fromJson(json['sprite']),
    );
  }
}

typedef CampusContactCustomizeCallback = Future<bool> Function(
  String id,
  CampusContactPatch patch,
);

/// Unified immutable view of a classmate, crush, or professor in a [CampusRun].
class CampusPerson {
  const CampusPerson({
    required this.id,
    required this.kind,
    required this.styleKey,
    required this.nameEn,
    required this.nameZh,
    required this.isCustomName,
    required this.customRole,
    required this.isWoman,
    required this.genderOverride,
    required this.customLook,
    required this.customSprite,
    required this.familiarityPoints,
    required this.familiarityLevel,
    required this.isCrush,
    required this.isDating,
    required this.isProfessor,
    required this.isResearchMentor,
    required this.courses,
    required this.episodes,
  });

  final String id;
  final CampusPersonKind kind;
  final String styleKey;
  final String nameEn;
  final String nameZh;
  final bool isCustomName;
  final String? customRole;
  final bool? isWoman;
  final String? genderOverride;
  final CampusPortraitLook? customLook;
  final CampusContactSpriteOverride? customSprite;
  final int familiarityPoints;
  final int familiarityLevel;
  final bool isCrush;
  final bool isDating;
  final bool isProfessor;
  final bool isResearchMentor;
  final Set<String> courses;
  final List<CampusRelationshipEpisode> episodes;

  String displayName({required bool chinese}) => chinese ? nameZh : nameEn;

  String get pronounZh => isWoman == true ? '她' : '他';

  String get subjectPronounEn =>
      isWoman == true ? 'she' : (isWoman == false ? 'he' : 'they');

  String get objectPronounEn =>
      isWoman == true ? 'her' : (isWoman == false ? 'him' : 'them');

  String get possessivePronounEn =>
      isWoman == true ? 'her' : (isWoman == false ? 'his' : 'their');
}

/// Unified read/write facade over [CampusRun]'s contact maps.
class CampusPersonRegistry {
  const CampusPersonRegistry(this.run);

  final CampusRun run;

  CampusPerson? byId(String id) {
    final canonical = CampusRun.canonicalContactId(id);
    if (canonical.isEmpty) return null;
    if (canonical.startsWith('professor:')) {
      return _buildProfessor(canonical);
    }
    return _buildClassmate(canonical);
  }

  CampusPerson require(String id) {
    final person = byId(id);
    if (person == null) {
      throw ArgumentError.value(id, 'id', 'Cannot resolve empty contact ID');
    }
    return person;
  }

  List<CampusPerson> allClassmates() {
    final ids = <String>{
      ...campusRecurringContacts.keys,
      for (final id in campusPeers.keys)
        if (!CampusClassmateRoster.legacyPeerToCore.containsKey(id)) id,
      for (final id in run.crushIds) CampusRun.canonicalContactId(id),
      for (final id in run.socialNetwork.keys)
        if (!id.startsWith('professor:')) CampusRun.canonicalContactId(id),
      for (final id in run.studentHistory.keys)
        if (!id.startsWith('professor:')) CampusRun.canonicalContactId(id),
    }..removeWhere((id) => id.isEmpty || id.startsWith('professor:'));
    return [for (final id in ids) _buildClassmate(id)];
  }

  List<CampusPerson> allProfessors() {
    final known = run.knownProfessors();
    return [
      for (final profKey in known.keys)
        _buildProfessor('professor:$profKey', knownEntry: known[profKey]),
    ];
  }

  List<CampusPerson> allKnown() => [
        ...allClassmates(),
        ...allProfessors(),
      ];

  /// Applies [patch] to [id], normalizing the key once and cleaning stale
  /// unnormalized alias entries across all 5 customization maps plus [crushIds].
  void patch(String id, CampusContactPatch patch) {
    if (patch.isEmpty) return;
    final trimmed = id.trim();
    final canonical = CampusRun.canonicalContactId(trimmed);
    final targetKey = canonical.isEmpty ? trimmed : canonical;
    if (targetKey.isEmpty) return;

    final aliases = <String>{
      if (trimmed != targetKey) trimmed,
      if (id != targetKey) id,
      if (targetKey == CampusClassmateRoster.primaryCrushSlot) 'crush',
    };

    void cleanAliases(Map<String, dynamic> map) {
      for (final alias in aliases) {
        map.remove(alias);
      }
    }

    if (patch.name != null) {
      cleanAliases(run.contactNames);
      final trimmedName = patch.name!.trim();
      if (trimmedName.isEmpty) {
        run.contactNames.remove(targetKey);
      } else {
        run.contactNames[targetKey] = trimmedName;
      }
    }

    if (patch.role != null) {
      cleanAliases(run.contactRoles);
      final trimmedRole = patch.role!.trim();
      if (trimmedRole.isEmpty) {
        run.contactRoles.remove(targetKey);
      } else {
        run.contactRoles[targetKey] = trimmedRole;
      }
    }

    if (patch.lookName != null) {
      cleanAliases(run.contactLooks);
      final lookName = patch.lookName!.trim();
      if (lookName.isEmpty) {
        run.contactLooks.remove(targetKey);
      } else if (CampusPortraitLook.values
          .any((look) => look.name == lookName)) {
        run.contactLooks[targetKey] = lookName;
      }
    }

    if (patch.gender != null) {
      cleanAliases(run.contactGenders);
      final gender = patch.gender!.trim();
      if (gender.isEmpty) {
        run.contactGenders.remove(targetKey);
      } else if (gender == 'man' || gender == 'woman') {
        run.contactGenders[targetKey] = gender;
      }
    }

    if (patch.sprite != null) {
      cleanAliases(run.contactSprites);
      if (patch.sprite!.isEmpty) {
        run.contactSprites.remove(targetKey);
      } else {
        run.contactSprites[targetKey] = patch.sprite!;
      }
    }

    if (patch.isCrush == true) {
      for (final alias in aliases) {
        run.crushIds.remove(alias);
      }
      run.markCrush(targetKey);
    } else if (patch.isCrush == false) {
      for (final alias in aliases) {
        run.crushIds.remove(alias);
      }
      run.crushIds.remove(targetKey);
    }
  }

  String? _customRoleFor(String canonical) {
    final raw = (run.contactRoles[canonical] ??
            (canonical == CampusClassmateRoster.primaryCrushSlot
                ? run.contactRoles['crush']
                : null))
        ?.trim();
    return raw == null || raw.isEmpty ? null : raw;
  }

  CampusPerson _buildProfessor(
    String canonical, {
    ({RelationshipCopy name, Set<String> courses})? knownEntry,
  }) {
    final profKey = canonical.substring(10);
    final customName = run.contactNames[canonical]?.trim();
    final isCustomName = customName != null && customName.isNotEmpty;
    final entry = knownEntry ?? run.knownProfessors()[profKey];
    final pair = isCustomName
        ? (customName, customName)
        : (entry?.name ?? CampusFacultyRoster.bilingualName(profKey));
    final episodes = List<CampusRelationshipEpisode>.unmodifiable(
      run.studentHistory[canonical] ?? const [],
    );
    final familiarityPoints =
        episodes.fold<int>(0, (sum, ep) => sum + ep.affinity);
    return CampusPerson(
      id: canonical,
      kind: CampusPersonKind.professor,
      styleKey: canonical,
      nameEn: pair.$1,
      nameZh: pair.$2,
      isCustomName: isCustomName,
      customRole: _customRoleFor(canonical),
      isWoman: run.contactIsWoman(canonical),
      genderOverride: run.contactGenderOverride(canonical),
      customLook: run.customLookFor(canonical),
      customSprite: run.customSpriteFor(canonical),
      familiarityPoints: familiarityPoints,
      familiarityLevel: 0,
      isCrush: false,
      isDating: false,
      isProfessor: true,
      isResearchMentor: run.isResearchMentor(profKey),
      courses: Set<String>.unmodifiable(entry?.courses ?? const <String>{}),
      episodes: episodes,
    );
  }

  CampusPerson _buildClassmate(String canonical) {
    final customName = (run.contactNames[canonical] ??
            (canonical == CampusClassmateRoster.primaryCrushSlot
                ? run.contactNames['crush']
                : null))
        ?.trim();
    final isCustomName = customName != null && customName.isNotEmpty;
    final pair = isCustomName
        ? (customName, customName)
        : run.classmateName(canonical);
    final isCrushSlot = CampusClassmateRoster.isCrushSlot(canonical);
    final isCrush = isCrushSlot ||
        run.crushIds.contains(canonical) ||
        (canonical == CampusClassmateRoster.primaryCrushSlot &&
            run.crushIds.contains('crush'));
    final isDating = run.isDating(canonical);
    final styleKey = isCrushSlot ||
            campusRecurringContacts.containsKey(canonical)
        ? 'contact-$canonical'
        : 'peer:$canonical';
    final node = run.socialNetwork[canonical];
    final episodes = List<CampusRelationshipEpisode>.unmodifiable(
      run.studentHistory[canonical] ?? const [],
    );
    final histAffinity =
        episodes.fold<int>(0, (sum, ep) => sum + ep.affinity);
    return CampusPerson(
      id: canonical,
      kind: isCrush ? CampusPersonKind.crush : CampusPersonKind.classmate,
      styleKey: styleKey,
      nameEn: pair.$1,
      nameZh: pair.$2,
      isCustomName: isCustomName,
      customRole: _customRoleFor(canonical),
      isWoman: run.contactIsWoman(canonical),
      genderOverride: run.contactGenderOverride(canonical),
      customLook: run.customLookFor(canonical),
      customSprite: run.customSpriteFor(canonical),
      familiarityPoints: math.max(node?.familiarityPoints ?? 0, histAffinity),
      familiarityLevel: node?.level ?? 0,
      isCrush: isCrush,
      isDating: isDating,
      isProfessor: false,
      isResearchMentor: false,
      courses: const <String>{},
      episodes: episodes,
    );
  }
}

// ---------------------------------------------------------------------------
// Bilingual (ZH + EN) third-person pronoun auto-follow
// ---------------------------------------------------------------------------

final RegExp _standaloneHeZh = RegExp(
  r'(?<![其利无排吉])他(?![们人俩处日乡山国用杀年物])',
);
final RegExp _standaloneSheZh = RegExp(r'她(?![们俩])');

String _matchCase(String source, String replacement) {
  if (source.isEmpty) return replacement;
  if (source.length > 1 && source == source.toUpperCase()) {
    return replacement.toUpperCase();
  }
  final first = source[0];
  if (first == first.toUpperCase() && first != first.toLowerCase()) {
    return replacement[0].toUpperCase() + replacement.substring(1);
  }
  return replacement;
}

final RegExp _enHeToShePattern = RegExp(
  r"\b(he['’]s|he['’]d|he['’]ll|himself|him|his|he)\b",
  caseSensitive: false,
);

final RegExp _enSheToHePattern = RegExp(
  r"\b(she['’]s|she['’]d|she['’]ll|herself|hers|her|she)\b",
  caseSensitive: false,
);

final RegExp _enHerObjectFollower = RegExp(
  r'''^(?:\s+(?:to|for|with|at|in|on|of|from|about|into|over|off|out|up|down|back|away|again|too|and|or|but|that|who|if|when|while|before|after|as|because|so|then|there|here)\b|[.,!?;:"'”’)\]]|$)''',
  caseSensitive: false,
);

final RegExp _enClauseEnd = RegExp(r'''^[.,!?;:"'”’)\]]|$''');

final RegExp _enTheyContractionPattern = RegExp(
  r"\b(they)(['’])(re|ve|ll|d)\b",
  caseSensitive: false,
);

final RegExp _enTheyVerbPattern = RegExp(
  r"\b(they)\s+(are|were|have|do|don['’]t|say|go|try|carry|reply|[a-z]+)\b",
  caseSensitive: false,
);

final RegExp _enTheyObjectPattern = RegExp(
  r'\b(themselves|theirs|their|them|they)\b',
  caseSensitive: false,
);

const Set<String> _enUninflectedAfterSingular = {
  'can',
  'could',
  'will',
  'would',
  'should',
  'might',
  'must',
  'may',
  'shall',
  'had',
  'did',
  'was',
  'let',
  'put',
  'shut',
  'set',
  'cut',
  'hit',
  'read',
  'told',
  'said',
  'made',
  'gave',
  'took',
  'came',
  'went',
  'saw',
  'knew',
  'got',
  'kept',
  'held',
  'left',
  'felt',
  'found',
  'sent',
  'sat',
  'stood',
  'ran',
  'met',
  'slipped',
  'already',
  'still',
  'just',
  'also',
  'only',
  'never',
  'even',
  'always',
  'usually',
  'quickly',
  'quietly',
  'softly',
  'finally',
  'barely',
  'nearly',
  'almost',
  'not',
};

String _inflectThirdPersonSingular(String verb) {
  final lower = verb.toLowerCase();
  final irregular = switch (lower) {
    'are' => 'is',
    'were' => 'was',
    'have' => 'has',
    'do' => 'does',
    "don't" => "doesn't",
    'don’t' => 'doesn’t',
    'say' => 'says',
    'go' => 'goes',
    'try' => 'tries',
    'carry' => 'carries',
    'reply' => 'replies',
    _ => null,
  };
  if (irregular != null) return _matchCase(verb, irregular);
  if (_enUninflectedAfterSingular.contains(lower) ||
      lower.endsWith('ed') ||
      lower.endsWith('ly')) {
    return verb;
  }
  if (RegExp(r'(?:ch|sh|s|x|z|o)$').hasMatch(lower)) {
    return '${verb}es';
  }
  if (lower.length > 2 &&
      lower.endsWith('y') &&
      !'aeiou'.contains(lower[lower.length - 2])) {
    return '${verb.substring(0, verb.length - 1)}ies';
  }
  return '${verb}s';
}

String _resolveEnglishPronouns(
  String text, {
  required bool isWoman,
  required bool convertSingularThey,
}) {
  var out = text;
  if (isWoman) {
    out = out.replaceAllMapped(_enHeToShePattern, (match) {
      final token = match.group(0)!;
      final lower = token.toLowerCase();
      final quote = token.contains('’') ? '’' : "'";
      final replacement = switch (lower) {
        'he' => 'she',
        'him' => 'her',
        'himself' => 'herself',
        "he's" || 'he’s' => 'she${quote}s',
        "he'd" || 'he’d' => 'she${quote}d',
        "he'll" || 'he’ll' => 'she${quote}ll',
        'his' => _enClauseEnd.hasMatch(out.substring(match.end))
            ? 'hers'
            : 'her',
        _ => token,
      };
      return _matchCase(token, replacement);
    });
  } else {
    out = out.replaceAllMapped(_enSheToHePattern, (match) {
      final token = match.group(0)!;
      final lower = token.toLowerCase();
      final quote = token.contains('’') ? '’' : "'";
      final replacement = switch (lower) {
        'she' => 'he',
        'hers' => 'his',
        'herself' => 'himself',
        "she's" || 'she’s' => 'he${quote}s',
        "she'd" || 'she’d' => 'he${quote}d',
        "she'll" || 'she’ll' => 'he${quote}ll',
        'her' => _enHerObjectFollower.hasMatch(out.substring(match.end))
            ? 'him'
            : 'his',
        _ => token,
      };
      return _matchCase(token, replacement);
    });
  }

  if (!convertSingularThey) return out;

  final subj = isWoman ? 'she' : 'he';
  final obj = isWoman ? 'her' : 'him';
  final poss = isWoman ? 'her' : 'his';
  final possIndep = isWoman ? 'hers' : 'his';
  final refl = isWoman ? 'herself' : 'himself';

  out = out.replaceAllMapped(_enTheyContractionPattern, (match) {
    final pronoun = match.group(1)!;
    final quote = match.group(2)!;
    final suffix = match.group(3)!.toLowerCase();
    final mappedSuffix = switch (suffix) {
      're' || 've' => 's',
      'll' => 'll',
      'd' => 'd',
      _ => suffix,
    };
    return '${_matchCase(pronoun, subj)}$quote$mappedSuffix';
  });

  out = out.replaceAllMapped(_enTheyVerbPattern, (match) {
    final pronoun = match.group(1)!;
    final verb = match.group(2)!;
    return '${_matchCase(pronoun, subj)} ${_inflectThirdPersonSingular(verb)}';
  });

  out = out.replaceAllMapped(_enTheyObjectPattern, (match) {
    final token = match.group(0)!;
    final replacement = switch (token.toLowerCase()) {
      'they' => subj,
      'them' => obj,
      'their' => poss,
      'theirs' => possIndep,
      'themselves' => refl,
      _ => token,
    };
    return _matchCase(token, replacement);
  });

  return out;
}

/// Adapts singular third-person pronouns in Chinese (`他`/`她`) and English
/// (`he`/`she`, `him`/`her`, `his`/`her`/`hers`, `himself`/`herself`, and
/// optionally singular `they`/`them`/`their`) to match [isWoman].
String resolveCampusContactPronouns(
  String text, {
  required bool? isWoman,
  required bool chinese,
  bool convertSingularThey = false,
}) {
  if (text.isEmpty || isWoman == null) return text;
  if (chinese) {
    if (isWoman) {
      if (!text.contains('他')) return text;
      return text.replaceAll(_standaloneHeZh, '她');
    }
    if (!text.contains('她')) return text;
    return text.replaceAll(_standaloneSheZh, '他');
  }
  return _resolveEnglishPronouns(
    text,
    isWoman: isWoman,
    convertSingularThey: convertSingularThey,
  );
}
