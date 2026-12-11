import 'dart:convert';

import 'campus_metadata.g.dart'
    show
        campusClassmateChineseNamesJson,
        campusClassmateInternationalNamesJson,
        campusFacultyChineseNamesJson,
        campusFacultyInternationalNamesJson;

List<Map<String, dynamic>> _rosterRows(String json, String key) =>
    (jsonDecode(json)[key] as List).cast<Map<String, dynamic>>();

Map<String, String> _translations(
    Iterable<Map<String, dynamic>> rows, String from, String to) =>
    Map.unmodifiable({for (final row in rows) row[from] as String: row[to] as String});

class CampusFacultyRoster {
  const CampusFacultyRoster._();

  static final _cnSurnames = _rosterRows(campusFacultyChineseNamesJson, 'surnames');
  static final _cnGiven = _rosterRows(campusFacultyChineseNamesJson, 'givenNames');
  static final _internationalSurnames =
      _rosterRows(campusFacultyInternationalNamesJson, 'surnames');
  static final _internationalGiven =
      _rosterRows(campusFacultyInternationalNamesJson, 'givenNames');

  static final chineseSurnames = List<String>.unmodifiable([
    for (final row in _cnSurnames)
      if (row['searchOnly'] != true) row['zh'] as String,
  ]);
  static final chineseGivenNames = List<String>.unmodifiable(
      _cnGiven.map((row) => row['zh'] as String));
  static final internationalSurnames = List<String>.unmodifiable(
      _internationalSurnames.map((row) => row['en'] as String));
  static final internationalGivenGender = Map<String, bool>.unmodifiable({
    for (final row in _internationalGiven) row['en'] as String: row['isWoman'] as bool,
  });
  static final chineseSurnameToEn = _translations(_cnSurnames, 'zh', 'en');
  static final chineseGivenToEn = _translations(_cnGiven, 'zh', 'en');
  static final internationalGivenToZh = _translations(_internationalGiven, 'en', 'zh');
  static final internationalSurnameToZh = _translations(_internationalSurnames, 'en', 'zh');

  static final Map<String, String> _enSurnameToZh = <String, String>{
    for (final e in chineseSurnameToEn.entries) e.value.toLowerCase(): e.key,
  };

  static final Map<String, String> _enGivenToZh = <String, String>{
    for (final e in chineseGivenToEn.entries) e.value.toLowerCase(): e.key,
  };

  static final Map<String, String> _zhGivenToEn = <String, String>{
    for (final e in internationalGivenToZh.entries) e.value: e.key,
  };

  static final Map<String, String> _zhSurnameToEn = <String, String>{
    for (final e in internationalSurnameToZh.entries) e.value: e.key,
  };

  /// Returns `(en, zh)` for any built-in faculty name (whether passed in Chinese
  /// form, English form, or with an optional ` (id)` suffix). Non-roster custom
  /// names are returned as `(raw, raw)`.
  static (String, String) bilingualName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (trimmed, trimmed);
    var base = trimmed;
    var suffix = '';
    final suffixMatch = RegExp(r'^(.+?)(\s+\([^)]+\))$').firstMatch(trimmed);
    if (suffixMatch != null) {
      base = suffixMatch.group(1)!.trim();
      suffix = suffixMatch.group(2)!;
    }

    // 1. Chinese roster name: e.g. '陈明远' -> ('Chen Mingyuan', '陈明远')
    if (base.length == 3) {
      final surEn = chineseSurnameToEn[base.substring(0, 1)];
      final givEn = chineseGivenToEn[base.substring(1)];
      if (surEn != null && givEn != null) {
        return ('$surEn $givEn$suffix', '$base$suffix');
      }
    }

    // 2. Romanized Chinese roster name: e.g. 'Chen Mingyuan' -> ('Chen Mingyuan', '陈明远')
    final spaceParts = base.split(RegExp(r'\s+'));
    if (spaceParts.length == 2) {
      final p0 = spaceParts[0];
      final p1 = spaceParts[1];
      final zhSur = _enSurnameToZh[p0.toLowerCase()];
      final zhGiv = _enGivenToZh[p1.toLowerCase()];
      if (zhSur != null && zhGiv != null) {
        return ('$base$suffix', '$zhSur$zhGiv$suffix');
      }
      // 3. International roster name: e.g. 'Eleanor Bennett' -> ('Eleanor Bennett', '埃莉诺·贝内特')
      final givZh = internationalGivenToZh[p0];
      final surZh = internationalSurnameToZh[p1];
      if (givZh != null && surZh != null) {
        return ('$base$suffix', '$givZh·$surZh$suffix');
      }
    }

    // 4. Chinese transliterated international name: e.g. '埃莉诺·贝内特' -> ('Eleanor Bennett', '埃莉诺·贝内特')
    final dotParts = base.split(RegExp(r'[·•・]'));
    if (dotParts.length == 2) {
      final enGiv = _zhGivenToEn[dotParts[0].trim()];
      final enSur = _zhSurnameToEn[dotParts[1].trim()];
      if (enGiv != null && enSur != null) {
        return ('$enGiv $enSur$suffix', '$base$suffix');
      }
    }

    return (trimmed, trimmed);
  }

  /// Resolves gender for any built-in international faculty name in either EN or ZH.
  static bool? isWoman(String name) {
    final (en, _) = bilingualName(name);
    return internationalGivenGender[en.split(' ').first];
  }

  /// Whether two strings refer to the same faculty person across EN/ZH forms.
  static bool samePerson(String a, String b) {
    if (a == b) return true;
    final pa = bilingualName(a);
    final pb = bilingualName(b);
    return pa.$1 == pb.$1 && pa.$2 == pb.$2;
  }

  /// Visual heritage hint for built-in international faculty names.
  static CampusNpcHeritage? heritageFor(String name) {
    final (en, _) = bilingualName(name);
    final parts = en.split(' ');
    if (parts.length < 2) return null;
    final first = parts.first;
    final last = parts[1];
    if (!internationalGivenGender.containsKey(first)) return null;
    if (last == 'Patel' || last == 'Rahman' || first == 'Priya') {
      return CampusNpcHeritage.southAsian;
    }
    if (last == 'Haddad' || first == 'Leila' || first == 'Aisha') {
      return CampusNpcHeritage.oliveBrunette;
    }
    if (last == 'Ortiz' || last == 'Costa' || first == 'Mateo' || first == 'Sofia') {
      return CampusNpcHeritage.warmChestnut;
    }
    if (first == 'Eleanor' || first == 'Oliver') {
      return CampusNpcHeritage.nordicBlonde;
    }
    return CampusNpcHeritage.auburnCopper;
  }
}

/// Visual appearance palette group for campus NPCs (Chinese & international).
///
/// All swatches are tuned to the game's warm paper-ink / Morandi illustration
/// style so international classmates and faculty look naturally diverse without
/// clashing with the `#354840` ink outline or parchment backgrounds.
enum CampusNpcHeritage {
  eastAsian(
    isInternational: false,
    skinHex: 0xfff1d6c5,
    hairHexes: <int>[0xff2f2c33, 0xff463a37, 0xff5a463b, 0xff3b3744],
    irisHex: 0xff3d3135,
  ),
  nordicBlonde(
    isInternational: true,
    skinHex: 0xfff5ddd0,
    hairHexes: <int>[0xffd8b46e, 0xffc79e59, 0xffb78f54],
    irisHex: 0xff5a7d96,
  ),
  warmChestnut(
    isInternational: true,
    skinHex: 0xffeccbb5,
    hairHexes: <int>[0xff9e6f49, 0xff7e5438, 0xffb38357],
    irisHex: 0xff5c7862,
  ),
  auburnCopper(
    isInternational: true,
    skinHex: 0xfff3d8c7,
    hairHexes: <int>[0xff9f533e, 0xff8c4838, 0xffb2684b],
    irisHex: 0xff627b63,
  ),
  oliveBrunette(
    isInternational: true,
    skinHex: 0xffdfb495,
    hairHexes: <int>[0xff4c3830, 0xff3a2d2b, 0xff664b3c],
    irisHex: 0xff7a5c3f,
  ),
  southAsian(
    isInternational: true,
    skinHex: 0xffc6916d,
    hairHexes: <int>[0xff2d272a, 0xff3c302e, 0xff473733],
    irisHex: 0xff45342d,
  ),
  afroDeep(
    isInternational: true,
    skinHex: 0xff9d6d4f,
    hairHexes: <int>[0xff262226, 0xff342b29, 0xff3f312c],
    irisHex: 0xff3b2d28,
  );

  const CampusNpcHeritage({
    required this.isInternational,
    required this.skinHex,
    required this.hairHexes,
    required this.irisHex,
  });

  final bool isInternational;
  final int skinHex;
  final List<int> hairHexes;
  final int irisHex;
}

typedef CampusClassmateIdentity = ({
  String en,
  String zh,
  bool? isWoman,
  CampusNpcHeritage heritage,
});

/// Single source of truth for bilingual Chinese ("小+姓") and International
/// classmate names, genders, and visual heritage palettes.
class CampusClassmateRoster {
  const CampusClassmateRoster._();

  /// Ordered canonical classmate slots assigned uniquely per run seed.
  ///
  /// Capped at 10 classmates (5 core recurring + 4 story peers + 1 crush slot).
  static const List<String> canonicalSlots = <String>[
    'roommate',
    'study_partner',
    'rival',
    'senior',
    'mentor_club',
    'che',
    'maya',
    'he',
    'yan',
    'crush',
  ];

  /// Maps retired `campusPeers` IDs onto canonical slots.
  static const Map<String, String> legacyPeerToCore = <String, String>{
    'zhou': 'rival',
  };

  /// Normalizes a classmate or `peer:` ID onto its canonical core slot.
  static String normalizeClassmateSlot(String id) {
    final raw = id.startsWith('peer:') ? id.substring(5) : id;
    return legacyPeerToCore[raw] ?? raw;
  }

  static const primaryCrushSlot = 'crush_1';
  static const crushSlots = <String>[primaryCrushSlot, 'crush_2', 'crush_3'];

  static String normalizeCrushId(String id) =>
      id == 'crush' ? primaryCrushSlot : id;

  static bool isCrushSlot(String id) =>
      id == 'crush' || crushSlots.contains(id);

  static final RegExp _dynamicRoommatePattern =
      RegExp(r'^roommate_s(\d+)(?:_(\d+))?$');

  static bool isDynamicRoommateSlot(String id) =>
      _dynamicRoommatePattern.hasMatch(id);

  static bool isRoommateSlot(String id) =>
      id == 'roommate' || isDynamicRoommateSlot(id);

  static int? dynamicRoommateOrdinal(String id) {
    final match = _dynamicRoommatePattern.firstMatch(id);
    if (match == null) return null;
    final session = int.parse(match.group(1)!);
    final attempt = match.group(2) == null ? 0 : int.parse(match.group(2)!);
    return (session - 2).clamp(0, 100) + attempt * 10;
  }

  /// Chinese classmate surnames rendered in natural "Xiao <Pinyin>" / "小<姓>".
  static final chineseSurnames = List<(String, String)>.unmodifiable([
    for (final row in _rosterRows(campusClassmateChineseNamesJson, 'surnames'))
      (row['en'] as String, row['zh'] as String),
  ]);

  // Both language modes keep the student's original name.
  static final internationalStudents = List<CampusClassmateIdentity>.unmodifiable([
    for (final row in _rosterRows(campusClassmateInternationalNamesJson, 'students'))
      (en: row['en'] as String, zh: row['zh'] as String,
       isWoman: row['isWoman'] as bool,
       heritage: CampusNpcHeritage.values.byName(row['heritage'] as String)),
  ]);

  static final Map<String, CampusClassmateIdentity> _byEnLower = {
    for (final (en, zh) in chineseSurnames)
      'xiao ${en.toLowerCase()}': (
        en: 'Xiao $en',
        zh: '小$zh',
        isWoman: null,
        heritage: CampusNpcHeritage.eastAsian,
      ),
    for (final student in internationalStudents)
      student.en.toLowerCase(): student,
  };

  static final Map<String, CampusClassmateIdentity> _byZh = {
    for (final (en, zh) in chineseSurnames)
      '小$zh': (
        en: 'Xiao $en',
        zh: '小$zh',
        isWoman: null,
        heritage: CampusNpcHeritage.eastAsian,
      ),
    for (final student in internationalStudents) student.zh: student,
  };

  static int _mixHash(int seed, String text) {
    var h = (seed ^ 0x5bd1e995) & 0x7fffffff;
    for (final unit in text.codeUnits) {
      h = (h * 31 + unit) & 0x7fffffff;
    }
    return h;
  }

  /// Deterministically assigns a unique Chinese ("小+姓") or International
  /// classmate identity to [slotId] for a given run [seed].
  ///
  /// Across the 11 canonical slots, every run receives a balanced ~60% Chinese /
  /// ~40% international mix (6 Chinese + 5 International or 7 Chinese + 4
  /// International) with zero duplicate names.
  static CampusClassmateIdentity assignSlot(
    int seed,
    String slotId, {
    bool? roommateIsWoman,
  }) {
    final mappedSlot = normalizeClassmateSlot(slotId);
    final normalizedSlot = mappedSlot == primaryCrushSlot ? 'crush' : mappedSlot;
    final slotIndex = canonicalSlots.indexOf(normalizedSlot);
    final crushIndex = crushSlots.indexOf(mappedSlot);
    final dynamicRoommateIndex = dynamicRoommateOrdinal(mappedSlot);
    if (slotIndex < 0 && crushIndex < 1 && dynamicRoommateIndex == null) {
      // Fallback for ad-hoc classmate slots: still deterministic & bilingual.
      final h = _mixHash(seed, normalizedSlot);
      if (h % 5 < 2) {
        return internationalStudents[(h ~/ 5) % internationalStudents.length];
      }
      final (en, zh) = chineseSurnames[(h ~/ 5) % chineseSurnames.length];
      return (
        en: 'Xiao $en',
        zh: '小$zh',
        isWoman: (h % 2) == 1,
        heritage: CampusNpcHeritage.eastAsian,
      );
    }

    // Build deterministic permutation of Chinese & International pools.
    // Interleave international women & men so every run has both genders.
    final zhPool = List<(String, String)>.of(chineseSurnames);
    final intlWomen = [
      for (final s in internationalStudents)
        if (s.isWoman == true) s,
    ];
    final intlMen = [
      for (final s in internationalStudents)
        if (s.isWoman != true) s,
    ];
    var state = (seed.abs() * 1103515245 + 12345) & 0x7fffffff;
    int nextInt(int max) {
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      return state % max;
    }

    for (var i = zhPool.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = zhPool[i];
      zhPool[i] = zhPool[j];
      zhPool[j] = tmp;
    }
    for (var i = intlWomen.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = intlWomen[i];
      intlWomen[i] = intlWomen[j];
      intlWomen[j] = tmp;
    }
    for (var i = intlMen.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = intlMen[i];
      intlMen[i] = intlMen[j];
      intlMen[j] = tmp;
    }
    final womenFirst = nextInt(2) == 0;
    final intlPool = <CampusClassmateIdentity>[];
    for (var i = 0; i < intlWomen.length || i < intlMen.length; i++) {
      if (womenFirst) {
        if (i < intlWomen.length) intlPool.add(intlWomen[i]);
        if (i < intlMen.length) intlPool.add(intlMen[i]);
      } else {
        if (i < intlMen.length) intlPool.add(intlMen[i]);
        if (i < intlWomen.length) intlPool.add(intlWomen[i]);
      }
    }

    // Choose 4 international slots out of the 10 canonical slots (40%).
    const intlCount = 4;
    final slotOrder = List<int>.generate(canonicalSlots.length, (i) => i);
    for (var i = slotOrder.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = slotOrder[i];
      slotOrder[i] = slotOrder[j];
      slotOrder[j] = tmp;
    }
    final intlSlotIndices = slotOrder.take(intlCount).toSet();

    var zhCursor = 0;
    var intlCursor = 0;
    for (var i = 0; i < canonicalSlots.length; i++) {
      final isRoommate = canonicalSlots[i] == 'roommate';
      final isIntl = intlSlotIndices.contains(i);
      final CampusClassmateIdentity identity;
      if (isIntl) {
        if (isRoommate &&
            roommateIsWoman != null &&
            intlPool[intlCursor].isWoman != roommateIsWoman) {
          // Swap with the next international student of the player's gender so
          // roommates always share dorm gender without duplicating names or
          // breaking the international gender balance.
          final swapIdx = intlPool.indexWhere(
            (s) => s.isWoman == roommateIsWoman,
            intlCursor + 1,
          );
          if (swapIdx > intlCursor) {
            final tmp = intlPool[intlCursor];
            intlPool[intlCursor] = intlPool[swapIdx];
            intlPool[swapIdx] = tmp;
          }
        }
        identity = intlPool[intlCursor++];
      } else {
        final (en, zh) = zhPool[zhCursor++];
        final woman = (isRoommate && roommateIsWoman != null)
            ? roommateIsWoman
            : ((seed.abs() + i * 7 + zhCursor) % 2) == 1;
        identity = (
          en: 'Xiao $en',
          zh: '小$zh',
          isWoman: woman,
          heritage: CampusNpcHeritage.eastAsian,
        );
      }
      if (i == slotIndex) return identity;
    }
    if (dynamicRoommateIndex != null) {
      final unusedZh = zhPool.sublist(zhCursor);
      final unusedIntl = [
        for (final s in intlPool.sublist(intlCursor))
          if (roommateIsWoman == null || s.isWoman == roommateIsWoman) s,
      ];
      // Interleave unused Chinese (14) and unused same-gender international (8)
      // students into a single 22-entry pool so sessions 2..10 never collide.
      final combined = <CampusClassmateIdentity>[];
      var z = 0;
      var k = 0;
      final startWithIntl = (seed.abs() % 2) == 1;
      while (z < unusedZh.length || k < unusedIntl.length) {
        final takeIntl = k < unusedIntl.length &&
            (z >= unusedZh.length ||
                (startWithIntl
                    ? (combined.length % 5 == 0 || combined.length % 5 == 2)
                    : (combined.length % 5 == 1 || combined.length % 5 == 3)));
        if (takeIntl) {
          combined.add(unusedIntl[k++]);
        } else {
          final (en, zh) = unusedZh[z++];
          combined.add((
            en: 'Xiao $en',
            zh: '小$zh',
            isWoman: roommateIsWoman ?? ((seed.abs() + z * 11) % 2 == 1),
            heritage: CampusNpcHeritage.eastAsian,
          ));
        }
      }
      return combined[dynamicRoommateIndex % combined.length];
    }
    // Additional crush slots draw from the unused ends of the roster pools
    // with deterministic per-slot offsets so extra crushes never collide.
    final extraOffset = crushIndex - 1;
    if ((seed + crushIndex).isEven) {
      return intlPool[(intlCursor + extraOffset) % intlPool.length];
    }
    final (en, zh) = zhPool[(zhCursor + extraOffset) % zhPool.length];
    return (
      en: 'Xiao $en',
      zh: '小$zh',
      isWoman: (seed + crushIndex).isOdd,
      heritage: CampusNpcHeritage.eastAsian,
    );
  }

  static CampusClassmateIdentity? lookup(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return _byEnLower[trimmed.toLowerCase()] ?? _byZh[trimmed];
  }

  static bool isBuiltIn(String raw) => lookup(raw) != null;

  static (String, String) bilingualName(String raw) {
    final hit = lookup(raw);
    if (hit != null) return (hit.en, hit.zh);
    return (raw.trim(), raw.trim());
  }

  static bool? isWoman(String raw) => lookup(raw)?.isWoman;

  static CampusNpcHeritage? heritageFor(String raw) => lookup(raw)?.heritage;

  static bool isInternational(String raw) =>
      lookup(raw)?.heritage.isInternational ?? false;

  static bool samePerson(String a, String b) {
    if (a == b) return true;
    final pa = bilingualName(a);
    final pb = bilingualName(b);
    return pa.$1.toLowerCase() == pb.$1.toLowerCase() && pa.$2 == pb.$2;
  }
}
