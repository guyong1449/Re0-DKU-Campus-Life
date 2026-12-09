import 'dart:convert';

import 'campus_metadata.g.dart';
import 'campus_balance_config.dart';

part 'campus_milestone_copy.dart';

/// Single source of truth for core UI terms reused across engine copy and widgets.
class CampusTerms {
  const CampusTerms._();

  static const String spark = 'Spark';
  static const String bounceBack = 'Bounce Back';
  static const String hit = 'Hit';
  static const String study = 'Study';
  static const String research = 'Research';
  static const String social = 'Social';
  static const String energy = 'Energy';
  static const String money = 'Money';
  static const String club = 'Club';
  static const String life = 'Life';
  static const String work = 'Work';
  static const String keyChoice = 'Key Choice';

  static const String use = 'USE';
  static const String gotIt = 'Got it';
  static const String close = 'Close';
  static const String continueAction = 'Continue';
  static const String cashOut = 'Cash out';
  static const String stats = 'Stats';
  static const String wellRested = 'Well Rested';
  static const String weeklyShop = 'Weekly Shop';
  static const String item = 'Item';

  static String hitCombo(int combo, [int? pct]) =>
      combo > 0 && pct != null ? '$hit ×$combo (+$pct%)' : '$hit ×$combo';
}

// Centralized bilingual copy configuration and roster table for DKU Campus Life.
//
// This file serves two roles:
// 1. Single source of truth for shared bilingual names (all 200 built-in faculty
//    names with 1-to-1 EN/ZH forms, shared campus roles, and stat display names)
//    so English UI never leaks Chinese characters and Chinese UI never leaks
//    untranslated English names.
// 2. Central registry index documenting every narrative/event copy catalog:
//    - Story copy by topic: lib/domain/events/stories/
//    - Story lookup: lib/domain/events/event_registry.dart
//    - Ending and outing rules: campus_r101_endings.dart, campus_local_outings.dart
//    - Dialogue templates & IF routes: `campus_dialogue_catalog.dart`, `campus_if_catalog.dart`
//    - Items & shop copy: `campus_item_catalog.dart`
//    - Achievement titles & story copy: `CampusAchievementCopyCatalog` (in this file)

class CampusFacultyRoster {
  const CampusFacultyRoster._();

  static const List<String> chineseSurnames = <String>[
    '陈',
    '何',
    '周',
    '林',
    '方',
    '高',
    '张',
    '于',
    '程',
    '齐',
  ];

  static const List<String> chineseGivenNames = <String>[
    '明远',
    '知秋',
    '以安',
    '清和',
    '思源',
    '书宁',
    '景行',
    '晨星',
    '以南',
    '言秋',
  ];

  static const List<String> internationalSurnames = <String>[
    'Bennett',
    'Morgan',
    'Clarke',
    'Patel',
    'Haddad',
    'Ortiz',
    'Brooks',
    'Reed',
    'Costa',
    'Rahman',
  ];

  /// International given names in their original roster order -> isWoman.
  static const Map<String, bool> internationalGivenGender = <String, bool>{
    'Eleanor': true,
    'Daniel': false,
    'Amelia': true,
    'Oliver': false,
    'Priya': true,
    'Leila': true,
    'Sofia': true,
    'Samuel': false,
    'Aisha': true,
    'Mateo': false,
  };

  static const Map<String, String> chineseSurnameToEn = <String, String>{
    '陈': 'Chen',
    '何': 'He',
    '周': 'Zhou',
    '林': 'Lin',
    '方': 'Fang',
    '高': 'Gao',
    '张': 'Zhang',
    '于': 'Yu',
    '程': 'Cheng',
    '齐': 'Qi',
    // Legacy save compatibility
    '严': 'Yan',
  };

  static const Map<String, String> chineseGivenToEn = <String, String>{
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

  static const Map<String, String> internationalGivenToZh = <String, String>{
    'Eleanor': '埃莉诺',
    'Daniel': '丹尼尔',
    'Amelia': '阿米莉亚',
    'Oliver': '奥利弗',
    'Priya': '普丽娅',
    'Leila': '莱拉',
    'Sofia': '索菲亚',
    'Samuel': '塞缪尔',
    'Aisha': '艾莎',
    'Mateo': '马特奥',
  };

  static const Map<String, String> internationalSurnameToZh = <String, String>{
    'Bennett': '贝内特',
    'Morgan': '摩根',
    'Clarke': '克拉克',
    'Patel': '帕特尔',
    'Haddad': '哈达德',
    'Ortiz': '奥尔蒂斯',
    'Brooks': '布鲁克斯',
    'Reed': '里德',
    'Costa': '科斯塔',
    'Rahman': '拉赫曼',
  };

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
  static const List<String> canonicalSlots = <String>[
    'che',
    'maya',
    'he',
    'yan',
    'zhou',
    'roommate',
    'study_partner',
    'rival',
    'senior',
    'mentor_club',
    'crush',
  ];

  static const primaryCrushSlot = 'crush_1';
  static const crushSlots = <String>[primaryCrushSlot, 'crush_2', 'crush_3'];

  static String normalizeCrushId(String id) =>
      id == 'crush' ? primaryCrushSlot : id;

  static bool isCrushSlot(String id) =>
      id == 'crush' || crushSlots.contains(id);

  /// Chinese classmate surnames rendered in natural "Xiao <Pinyin>" / "小<姓>".
  static const List<(String en, String zh)> chineseSurnames = <(String, String)>[
    ('Lin', '林'),
    ('Wang', '王'),
    ('Li', '李'),
    ('Chen', '陈'),
    ('Zhou', '周'),
    ('Zhao', '赵'),
    ('Wu', '吴'),
    ('Sun', '孙'),
    ('Xu', '徐'),
    ('Song', '宋'),
    ('Shen', '沈'),
    ('Fang', '方'),
    ('He', '何'),
    ('Lu', '陆'),
    ('Yang', '杨'),
    ('Tang', '唐'),
    ('Su', '苏'),
    ('Jiang', '江'),
    ('Ye', '叶'),
    ('Gao', '高'),
  ];

  /// International DKU classmate pool (10 women, 10 men) with matched palettes.
  /// Both Chinese and English UI display the classmate's original English name.
  static const List<CampusClassmateIdentity> internationalStudents =
      <CampusClassmateIdentity>[
    (en: 'Maya', zh: 'Maya', isWoman: true, heritage: CampusNpcHeritage.oliveBrunette),
    (en: 'Lucas', zh: 'Lucas', isWoman: false, heritage: CampusNpcHeritage.nordicBlonde),
    (en: 'Chloe', zh: 'Chloe', isWoman: true, heritage: CampusNpcHeritage.nordicBlonde),
    (en: 'Noah', zh: 'Noah', isWoman: false, heritage: CampusNpcHeritage.warmChestnut),
    (en: 'Sofia', zh: 'Sofia', isWoman: true, heritage: CampusNpcHeritage.warmChestnut),
    (en: 'Oliver', zh: 'Oliver', isWoman: false, heritage: CampusNpcHeritage.auburnCopper),
    (en: 'Priya', zh: 'Priya', isWoman: true, heritage: CampusNpcHeritage.southAsian),
    (en: 'Mateo', zh: 'Mateo', isWoman: false, heritage: CampusNpcHeritage.oliveBrunette),
    (en: 'Hannah', zh: 'Hannah', isWoman: true, heritage: CampusNpcHeritage.auburnCopper),
    (en: 'Liam', zh: 'Liam', isWoman: false, heritage: CampusNpcHeritage.nordicBlonde),
    (en: 'Nadia', zh: 'Nadia', isWoman: true, heritage: CampusNpcHeritage.oliveBrunette),
    (en: 'Ethan', zh: 'Ethan', isWoman: false, heritage: CampusNpcHeritage.warmChestnut),
    (en: 'Amara', zh: 'Amara', isWoman: true, heritage: CampusNpcHeritage.afroDeep),
    (en: 'Arjun', zh: 'Arjun', isWoman: false, heritage: CampusNpcHeritage.southAsian),
    (en: 'Clara', zh: 'Clara', isWoman: true, heritage: CampusNpcHeritage.nordicBlonde),
    (en: 'Daniel', zh: 'Daniel', isWoman: false, heritage: CampusNpcHeritage.warmChestnut),
    (en: 'Elena', zh: 'Elena', isWoman: true, heritage: CampusNpcHeritage.warmChestnut),
    (en: 'Tariq', zh: 'Tariq', isWoman: false, heritage: CampusNpcHeritage.afroDeep),
    (en: 'Zoe', zh: 'Zoe', isWoman: true, heritage: CampusNpcHeritage.auburnCopper),
    (en: 'Leo', zh: 'Leo', isWoman: false, heritage: CampusNpcHeritage.oliveBrunette),
  ];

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
    final normalizedSlot = slotId == primaryCrushSlot ? 'crush' : slotId;
    final slotIndex = canonicalSlots.indexOf(normalizedSlot);
    final crushIndex = crushSlots.indexOf(slotId);
    if (slotIndex < 0 && crushIndex < 1) {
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

    // Choose 4 or 5 international slots out of the 11 canonical slots.
    final intlCount = 4 + (nextInt(2)); // 4 or 5 international classmates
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

/// Shared bilingual role and stat display labels reused across UI & engine.
class CampusSharedCopy {
  const CampusSharedCopy._();

  static const Map<String, (String, String)> statNames =
      <String, (String, String)>{
    'academic': ('Academic', '学业'),
    'tech': ('Skill', '技能'),
    'social': ('Social', '人际'),
    'money': ('Money', '金钱'),
    'energy': ('Energy', '精力'),
    'spark': (CampusTerms.spark, CampusTerms.spark),
    'affinity': ('Affinity', '好感'),
  };

  static const Map<String, (String, String)> commonRoles =
      <String, (String, String)>{
    'professor': ('Professor', '教授'),
    'mentor': ('Research mentor', '科研导师'),
    'guest_speaker': ('Guest speaker', '主讲人'),
    'classmate': ('Classmate', '同学'),
    'roommate': ('Roommate', '室友'),
    'friend': ('Friend', '朋友'),
    'senior': ('Senior student', '学长 / 学姐'),
    'study_partner': ('Study buddy', '学习搭子'),
    'rival': ('Research buddy', '科研搭子'),
    'crush': ('Someone special', '心动对象'),
  };
}

/// Structured copy for every regular/solo/club/office-hours campus dialogue.
///
/// Enforces a clear 3-part narrative beat so no scene jumps abruptly into a
/// choice (e.g. picking a drink) without explaining where the player is and
/// what just happened:
/// 1. [speakerEn] / [speakerZh]: Location & participant framing
/// 2. [setupEn] / [setupZh]: Premise / what just happened
/// 3. [promptEn] / [promptZh]: Natural lead-in to the player's choices
typedef CampusRoutineSceneCopy = ({
  String category,
  String speakerZh,
  String speakerEn,
  String setupZh,
  String setupEn,
  String promptZh,
  String promptEn,
});

/// Single source of truth for all regular/solo/club routine dialogue copy.
class CampusRoutineCopyCatalog {
  const CampusRoutineCopyCatalog._();

  static const Map<String, CampusRoutineSceneCopy> byId =
      <String, CampusRoutineSceneCopy>{
    'gcc': (
      category: 'academic',
      speakerZh: '同班同学',
      speakerEn: 'Classmate',
      setupZh: '刚听完这周的核心课，你留在 AB 教室整理笔记，发现作业最后还留着两道有意思的选做题。',
      setupEn:
          'Right after this week’s core class, you stay in the AB classroom to review your notes and spot two optional challenge problems at the end of the sheet.',
      promptZh: '趁思路还热乎，是自己静下心把选做题啃下来，还是拉同桌对一遍步骤？',
      promptEn:
          'While the material is fresh, work through the optional problems solo or compare steps with a classmate?',
    ),
    'lab': (
      category: 'research',
      speakerZh: 'IB 实验室搭档',
      speakerEn: 'IB lab partner',
      setupZh: '在 IB 实验室刚 SSH 连上集群，扫了眼队列，前一轮实验总算跑完了，搭档也把配置文件补齐了。',
      setupEn:
          'You SSH into the cluster from the IB lab and see the previous run finally cleared, with your lab partner’s updated config ready.',
      promptZh: '今晚是直接提交消融对照拿去组会，还是先把日志拉回本地归档清楚？',
      promptEn:
          'Submit the ablation jobs for tonight’s group meeting, or pull and archive the logs locally first?',
    ),
    'offlineDemo': (
      category: 'research',
      speakerZh: 'IB 实验室搭档',
      speakerEn: 'IB lab partner',
      setupZh: '吃完晚饭晃回 IB，连上实验室服务器一看，居然正好空着一张闲置 GPU 节点。',
      setupEn:
          'Back in IB after dinner, you check the lab server and spot an idle GPU node sitting open.',
      promptZh: '趁热把消融脚本挂上去跑一轮，还是先把上一轮能复现的日志拉回来归档？',
      promptEn:
          'Queue the ablation script while the node is open, or archive the last reproducible logs first?',
    ),
    'noodlePickup': (
      category: 'life',
      speakerZh: 'CCTW 食堂',
      speakerEn: 'CCTW Canteen',
      setupZh: '食堂刚出锅的热菜还冒着香气，你一个人端着餐盘找了个靠窗晒得到太阳的位置坐下，喝了两口热汤总算缓过劲来。',
      setupEn:
          'Fresh dishes just came out at CCTW. You grab a sunny window seat on your own, take a sip of hot soup, and finally unwind.',
      promptZh: '离下节课还有空档，是安心把这顿热饭慢慢吃完，还是饭后顺路去校内奶茶店买一杯？',
      promptEn:
          'With time left before the next class, enjoy the meal unhurriedly or stop by the campus milk tea shop afterward?',
    ),
    'campusBreakfast': (
      category: 'life',
      speakerZh: '食堂早餐档',
      speakerEn: 'Breakfast counter',
      setupZh: '离早八还有二十分钟，你独自快步走到食堂早餐窗口，刚出笼的包子和现磨咖啡香味正往外飘。',
      setupEn:
          'Twenty minutes before your 8 a.m. lecture, you walk solo to the breakfast counter where hot steamed buns and fresh coffee are ready.',
      promptZh: '先坐下来把热包子吃完，还是带一杯冰美式去教室提神？',
      promptEn:
          'Sit down for hot buns first, or grab an iced Americano to wake up on the way to class?',
    ),
    'peerMeal': (
      category: 'social',
      speakerZh: '饭搭子',
      speakerEn: 'Classmate',
      setupZh: '傍晚和同学在大渔湾小馆吃完晚饭，回校路上正好路过 FamilyMart，对方从冷柜多拿了一罐功能饮料递给你：“刚才多买了一罐，明天满课你要不要带着？”',
      setupEn:
          'After dinner with a classmate at a Dayu Bay bistro, you stop by FamilyMart on the way back to campus. They hold out an extra energy drink: “Picked up an extra one—want it for tomorrow’s classes?”',
      promptZh: '你是道谢收下放进包里，还是把饮料留给对方、顺便在门口多聊一会儿？',
      promptEn:
          'Take the drink with thanks, or let them keep it and stay to chat a bit longer?',
    ),
    'dormCoop': (
      category: 'social',
      speakerZh: '室友',
      speakerEn: 'Roommate',
      setupZh: '晚课结束回到宿舍，室友刚拉好一局联机开黑房间，转头冲你喊正好还差最后一个组队位。',
      setupEn:
          'Back in the dorm after evening classes, your roommate has a co-op lobby ready and calls over that one spot is still open.',
      promptZh: '正好放松一下上号并肩打一局，还是靠在椅子上围观歇会儿？',
      promptEn:
          'Jump in for a match together, or lean back and watch while resting?',
    ),
    'travel': (
      category: 'life',
      speakerZh: '校门公交站',
      speakerEn: 'Campus bus stop',
      setupZh: '难得这周日程留出半天空白，你背上小包走到校门公交站，下一班去校外周边街区的班车还有十分钟发车。',
      setupEn:
          'With a rare half-day open in your schedule, you walk to the campus gate bus stop—the next bus into town leaves in ten minutes.',
      promptZh: '干脆买票坐车出去换换风景，还是先留在校园湖边慢慢散个步？',
      promptEn:
          'Buy a ticket and explore off campus, or stay for a quiet walk by the campus lake?',
    ),
    'dateMeet': (
      category: 'social',
      speakerZh: '约你出来的同学',
      speakerEn: 'Classmate',
      setupZh: '傍晚收到对方发来的消息，问你要不要一起去湖心亭水边走走。晚风吹过水面，两个人并肩沿着步道慢慢散步，气氛比平时安静又自在。',
      setupEn:
          'Earlier this evening they texted to ask if you wanted to take a walk by the Water Pavilion. As a cool breeze skims the water, the two of you stroll side by side in an easy, unhurried quiet.',
      promptZh: '趁着气氛正好，是先自然聊聊这周的日常，还是顺势约对方下周再单独出来？',
      promptEn:
          'Keep things relaxed and catch up on the week, or ask if they want to hang out one-on-one again next week?',
    ),
    'expo': (
      category: 'social',
      speakerZh: '社团招新摊位',
      speakerEn: 'Club booth',
      setupZh: '这周 CCTE 中庭摆满了各个社团的招新与体验摊位，吉他试音和桌游讲解声此起彼伏，气氛很热闹。',
      setupEn:
          'Student club tables fill the CCTE atrium this week, buzzing with acoustic rehearsals and hands-on demos.',
      promptZh: '要主动留下来帮摊位招呼新生，还是拿份日程表随性逛逛认识新朋友？',
      promptEn:
          'Volunteer to help run a recruitment table, or grab a schedule and mingle at your own pace?',
    ),
    'fair': (
      category: 'social',
      speakerZh: '值班同事',
      speakerEn: 'Student Worker colleague',
      setupZh: '这周 DNAS、图书馆、人文研究中心和 Career Services 的 Student Worker 岗都很忙碌，临近下班还有最后一批材料整理与工时登记没收尾。',
      setupEn:
          'Student Worker shifts across DNAS, the Library, Humanities Research Center, and Career Services are busy today, with one last batch of filing left before closing.',
      promptZh: '多留一会儿把收尾做完补登工时，还是按点交接给下一班同学？',
      promptEn:
          'Stay a bit longer to finish and log extra hours, or hand over on time to the next student worker?',
    ),
    'baySunset': (
      category: 'life',
      speakerZh: '大渔湾步道',
      speakerEn: 'Dayu Bay boardwalk',
      setupZh: '傍晚你一个人溜达到校外的大渔湾木栈道吹风，水面映着晚霞，一只黑猫蹲在栏杆边歪着头打量你的镜头。',
      setupEn:
          'You stroll out to the Dayu Bay boardwalk at dusk by yourself. Sunset colors reflect on the water while a black cat sits by the railing looking at your camera.',
      promptZh: '举起手机给黑猫和晚霞拍几张，还是沿着水边继续多走一圈放空？',
      promptEn:
          'Snap a few photos of the black cat and sunset, or walk another loop in the lakeside breeze?',
    ),
    'lessonOffline': (
      category: 'academic',
      speakerZh: 'AB 自习区',
      speakerEn: 'AB study area',
      setupZh: '一个人在 AB 自习区看复习录屏，刚放到最关键的推导步骤，校园网突然断线，进度条在原地转了半天圈。',
      setupEn:
          'While reviewing a lecture recording solo in the AB study area, campus Wi-Fi drops right at the key derivation step.',
      promptZh: '干脆对着本地课件自己把推导顺一遍，还是先把卡点记下来回头问同学？',
      promptEn:
          'Work through the local slides yourself, or jot down the question to ask a classmate later?',
    ),
    'rest': (
      category: 'life',
      speakerZh: '宿舍',
      speakerEn: 'Dorm room',
      setupZh: '回到宿舍放下书包，桌上的台灯暖暖地亮着，这一周紧绷的课程与日程总算可以告一段落。',
      setupEn:
          'Back in your dorm, you set your backpack down under the warm desk lamp—another busy week is finally wrapping up.',
      promptZh: '睡前打算怎么给自己收个尾？',
      promptEn: 'How do you want to wind down before turning in?',
    ),
    'hackTeam': (
      category: 'club',
      speakerZh: '极客与算法社',
      speakerEn: 'Robotics & Coding Club',
      setupZh: '极客与算法社的周例会刚把黑客松原型跑通，白板上画满了架构图，队友们正讨论下一步怎么打磨 Demo。',
      setupEn:
          'The Robotics & Coding Club weekly meetup just got its hackathon prototype running, and teammates are debating how to polish the demo.',
      promptZh: '你是上手帮忙写一段核心模块代码，还是负责把展示脚本和文档理顺？',
      promptEn:
          'Jump in to code a core module, or organize the demo script and pitch deck with the team?',
    ),
    'clubMusical': (
      category: 'club',
      speakerZh: '音乐与戏剧社',
      speakerEn: 'Music & Drama Society',
      setupZh: '音乐与戏剧社正在 Theater 为校园 Open Mic 排练，舞台灯光刚调好，社长招呼大家准备走一遍完整流程。',
      setupEn:
          'The Music & Drama Society is rehearsing at the Theater for campus Open Mic, and the stage lights are set for a full run-through.',
      promptZh: '直接上台跟着大家合练一段，还是留在后台帮忙调音控光顺便聊聊天？',
      promptEn:
          'Step onstage for a rehearsal run, or help with sound and lighting backstage while chatting?',
    ),
    'photoCrit': (
      category: 'club',
      speakerZh: '摄影与视觉社',
      speakerEn: 'Photography & Visual Arts',
      setupZh: '摄影与视觉社刚结束一圈校园扫街拍片，大家坐在湖边长椅上互相翻看今天拍到的构图和光线。',
      setupEn:
          'After a campus photo walk with the Photography & Visual Arts club, everyone gathers by the lake to review lighting and framing.',
      promptZh: '把今天最满意的一张拿出来交流后期思路，还是约大家趁日落前再去补拍几张？',
      promptEn:
          'Share your favorite shot for a lighting critique, or head out for one last golden-hour shoot?',
    ),
    'fridayRun': (
      category: 'club',
      speakerZh: '夜跑与运动社',
      speakerEn: 'Running & Sports Club',
      setupZh: '夜跑与运动社在操场做完热身拉伸，晚风正好，领队问今晚要跟大部队沿大渔湾跑一圈，还是去体育馆打场轻羽毛球。',
      setupEn:
          'After warm-up stretches with the Running & Sports Club, the captain asks who is up for a Dayu Bay jog versus a light badminton session.',
      promptZh: '跟大部队跑完五公里出一身汗，还是去馆里轻松打两局聊天放松？',
      promptEn:
          'Join the 5K jog around Dayu Bay, or play a relaxed badminton match indoors?',
    ),
    'bayBoardGame': (
      category: 'club',
      speakerZh: '桌游与辩论社',
      speakerEn: 'Board Game & Debate Club',
      setupZh: '桌游与辩论社今晚开了两桌：一桌策略桌游刚摆好版图，另一边模拟辩论小组正在热身破冰。',
      setupEn:
          'The Board Game & Debate Club has two tables going tonight—a strategy board game is being set up next to a lively mock debate warm-up.',
      promptZh: '入座来一局烧脑策略桌游，还是加入旁边的模拟辩论过过嘴瘾？',
      promptEn:
          'Pull up a chair for the strategy tabletop game, or join the mock debate table?',
    ),
    'officeMap': (
      category: 'academic',
      speakerZh: '教授',
      speakerEn: 'Professor',
      setupZh: '你提前发了邮件约好 Office Hours，带着整理好的课程和科研问题敲开教授办公室的门，教授笑着示意你坐下聊。',
      setupEn:
          'After emailing ahead for office hours, you knock on the professor’s office door with your notes ready, and they wave you in to sit down.',
      promptZh: '先请教这周作业里最卡壳的推导，还是顺势聊聊后续科研与延伸阅读方向？',
      promptEn:
          'Walk through this week’s toughest problem first, or ask about research directions and readings?',
    ),
    'peerInvite': (
      category: 'social',
      speakerZh: '新认识的同学',
      speakerEn: 'New classmate',
      setupZh: '下课后在 CCTE 咖啡吧和一位新认识的同学拼到同一张桌子，聊了三句话才发现你们选了同一门通识课，连周末想去的活动都撞上了。',
      setupEn:
          'After class you share a table at the CCTE coffee counter with a new classmate. Three sentences in, you realize you are in the same general-ed course and eyeing the same weekend event.',
      promptZh: '趁聊得投机交换联系方式约一次同组自习，还是先请对方喝杯咖啡多聊半小时？',
      promptEn:
          'Swap contacts and plan a study session while the chat flows, or grab a coffee together and talk for another half hour?',
    ),
  };
}

/// Each relationship track has its own bilingual scene for every milestone.
typedef CampusMilestoneSceneCopy = ({
  (String en, String zh) setup,
  (String en, String zh) line,
  (String en, String zh) reply,
  (String en, String zh) replyResult,
  (String en, String zh) keep,
  (String en, String zh) keepResult,
});

class CampusMilestoneCopyCatalog {
  const CampusMilestoneCopyCatalog._();

  static String _trackId(String nodeId) =>
      CampusClassmateRoster.normalizeCrushId(nodeId);

  static String? roleForNode(String nodeId) {
    final trackId = _trackId(nodeId);
    if (!_campusMilestoneTracks.containsKey(trackId)) return null;
    return CampusClassmateRoster.isCrushSlot(trackId) ? 'crush' : trackId;
  }

  static String sceneId(String nodeId, int level) =>
      'network_milestone:${_trackId(nodeId)}:$level';

  static ({String nodeId, String roleId, int level})? parseSceneId(
    String sceneId,
  ) {
    final parts = sceneId.split(':');
    if (parts.length != 3 || parts.first != 'network_milestone') return null;
    final nodeId = _trackId(parts[1]);
    final roleId = roleForNode(nodeId);
    final level = int.tryParse(parts[2]);
    if (roleId == null ||
        level == null ||
        !CampusNetworkBalance.milestoneLevels.contains(level)) {
      return null;
    }
    return (nodeId: nodeId, roleId: roleId, level: level);
  }

  static CampusMilestoneSceneCopy forNode(String nodeId, int level) {
    final track = _campusMilestoneTracks[_trackId(nodeId)];
    final index = CampusNetworkBalance.milestoneLevels.indexOf(level);
    if (track == null || index < 0 || index >= track.length) {
      throw StateError('Missing authored milestone for $nodeId at Lv.$level.');
    }
    return track[index];
  }
}

typedef CampusAchievementCopy = ({
  String titleZh,
  String titleEn,
  String storyZh,
  String storyEn,
});

/// Single source of truth for achievement titles and colloquial story copy.
class CampusAchievementCopyCatalog {
  const CampusAchievementCopyCatalog._();

  static const CampusAchievementCopy fallbackStory = (
    titleZh: '校园里程碑',
    titleEn: 'Campus Milestone',
    storyZh: '这学期又多了一件可以记很久的事。',
    storyEn: 'Another campus moment worth remembering.',
  );

  static const Map<String, CampusAchievementCopy> byId =
      <String, CampusAchievementCopy>{
    'academic_evergreen': (
      titleZh: '稳拿高分',
      titleEn: 'Academic Evergreen',
      storyZh: '早八没翘、笔记没落，再硬的课也让你啃下来了。',
      storyEn:
          'Early lectures, clean notes, and steady revisions turned tough courses into familiar ground.',
    ),
    'deadline_master': (
      titleZh: '压线交卷',
      titleEn: 'Just in Time',
      storyZh: '11:58 压线提交，手都在抖但文件总算传上去了。',
      storyEn:
          'Even at 11:58 with low energy, you still got the final file across the line.',
    ),
    'code_sleepless': (
      titleZh: '代码不眠夜',
      titleEn: 'Sleepless Code',
      storyZh: '改到半夜的报错终于消了，曲线跑通那一刻比喝咖啡还清醒。',
      storyEn:
          'Late-night terminals, stubborn bugs, and the quiet thrill when the curve finally converges.',
    ),
    'full_stack_generalist': (
      titleZh: '全栈多面手',
      titleEn: 'Full-Stack Generalist',
      storyZh: '跨专业蹭课蹭多了，聊啥方向都能接上两句。',
      storyEn:
          'Crossing majors taught you to hear how different fields ask the same questions.',
    ),
    'campus_popularity': (
      titleZh: '人缘拉满',
      titleEn: 'Bring Friends Along',
      storyZh: '走哪儿都能撞见熟人，连食堂拼桌都不用提前约。',
      storyEn:
          'Hallway waves, shared tables, and people who remember your order without asking.',
    ),
    'dayuwan_regular': (
      titleZh: '大渔湾常客',
      titleEn: 'Dayu Bay Regular',
      storyZh: '食堂窗口和大渔湾新店，你比点评软件还熟。',
      storyEn:
          'From canteen counters to Dayu Bay breeze, half of campus memory tastes like warm food.',
    ),
    'money_maker': (
      titleZh: '勤工俭学',
      titleEn: 'Work-Study',
      storyZh: '值班、家教加副业，生活费自己就能赚个七七八八。',
      storyEn:
          'Shifts, tutoring, and side projects turned tight budgets into breathing room.',
    ),
    'shop_regular': (
      titleZh: '小卖部常客',
      titleEn: 'Campus Store Regular',
      storyZh: '一进小卖部，店员都知道你要拿哪一排的东西了。',
      storyEn:
          'The campus shop clerk already knows which shelf you walk straight toward.',
    ),
    'dorm_mushroom': (
      titleZh: '宿舍长蘑菇',
      titleEn: 'Dorm Hermit',
      storyZh: '实在撑不住就拉上床帘睡一觉，天塌下来明天再说。',
      storyEn:
          'When energy hits zero, pulling the curtain shut and sleeping it off works wonders.',
    ),
    'treasure_bag': (
      titleZh: '百宝袋',
      titleEn: 'Treasure Bag',
      storyZh: '包里越塞越满，每件小东西背后都有一段这学期的事。',
      storyEn:
          'Every small gadget and keepsake in your bag marks a week you actually lived through.',
    ),
    'parallel_self': (
      titleZh: '平行世界的我',
      titleEn: 'Parallel Selves',
      storyZh: '重开过这么多次，也算把大学的各种活法都试了一遍。',
      storyEn:
          'Across different choices and sessions, you met many versions of who you could become.',
    ),
    'study_checkin': (
      titleZh: '课堂打卡',
      titleEn: 'Study Check-in',
      storyZh: '平时老老实实去上课，期末真能少掉一半头发。',
      storyEn:
          'Showing up to class week after week beats any last-minute cram.',
    ),
    'research_progress': (
      titleZh: '泡在科研里',
      titleEn: 'Research Progress',
      storyZh: '跑完基线跑对照，白板刚擦干净又写满了新点子。',
      storyEn:
          'One baseline, one ablation, one more question waiting on tomorrow’s whiteboard.',
    ),
    'campus_life_regular': (
      titleZh: '校园生活家',
      titleEn: 'Campus Life Regular',
      storyZh: '社团、草坪、傍晚散步，日子没全耗在课表里。',
      storyEn:
          'Clubs, lawns, and windy evening walks kept the timetable from swallowing the week.',
    ),
    'event_handler': (
      titleZh: '见招拆招',
      titleEn: 'Thinking on Your Feet',
      storyZh: '计划总赶不上变化，好在突发状况你都处理好了',
      storyEn:
          'Campus never runs strictly on schedule—and you learned to handle surprises in stride.',
    ),
    'first_equipment': (
      titleZh: '第一件装备',
      titleEn: 'First Loadout',
      storyZh: '换上的新装备，干活确实轻松一截。',
      storyEn:
          'The right tool on your desk quietly saves an hour every single week.',
    ),
    'inspiration_combo': (
      titleZh: '${CampusTerms.spark} 迸发',
      titleEn: 'Spark Burst',
      storyZh: '手感来了挡都挡不住，一下午能干完平时的活。',
      storyEn:
          'When focus clicks into place, one good afternoon carries the whole week forward.',
    ),
    'hidden_spark': (
      titleZh: '发现隐藏线',
      titleEn: 'Hidden Spark',
      storyZh: '平时容易滑过去的小细节，偏偏让你撞进了隐藏线。',
      storyEn:
          'You noticed the quiet cracks off the main path and dared to step through.',
    ),
    'route_walker': (
      titleZh: '隐藏线常客',
      titleEn: 'Route Walker',
      storyZh: '平时容易滑过去的小细节，偏偏让你撞进了好几条隐藏线。',
      storyEn:
          'You noticed the quiet cracks off the main path and walked through more than one.',
    ),
    'attendance_streak': (
      titleZh: '准点出勤',
      titleEn: 'On Time',
      storyZh: '课一节没翘、DDL 一个没拖，全勤记录一路守到底',
      storyEn: 'No missed classes, no missed deadlines—a clean streak.',
    ),
    'credit_collector': (
      titleZh: '什么课都想听',
      titleEn: 'Wide-Ranging Coursework',
      storyZh: '成绩单拉下来老长一串，想听的课基本都选了个遍。',
      storyEn:
          'Your transcript reads like a map of everything you were curious enough to try.',
    ),
    'lab_marathon': (
      titleZh: '实验室常客',
      titleEn: 'Lab Regular',
      storyZh: '连着几周泡实验室，数据一出来你就能一眼看出门道。',
      storyEn:
          'Week after week in the lab turned scattered ideas into real experimental instincts.',
    ),
    'gpu_hunter': (
      titleZh: '夜间算力',
      titleEn: 'After-Hours Compute',
      storyZh: '半夜蹲到一张空闲显卡把实验跑完，这波血赚。',
      storyEn:
          'Catching idle GPUs past midnight and finishing the run feels like a real win.',
    ),
    'social_circle': (
      titleZh: '校园熟面孔',
      titleEn: 'Familiar Face',
      storyZh: '宿舍、课堂、社团各自认识几个，朋友圈一下就铺开了。',
      storyEn:
          'Different dorms, majors, and clubs slowly wove together into your own campus circle.',
    ),
    'heartbeats': (
      titleZh: '心动时刻',
      titleEn: 'Heartbeats',
      storyZh: '晚课出来手机一亮，看到那条消息心情一下就好了。',
      storyEn:
          'Under the streetlight after evening class, some messages make the whole week warmer.',
    ),
    'savvy_shopper': (
      titleZh: '会过日子',
      titleEn: 'Smart Spending',
      storyZh: '满减凑单、蹲折扣，每一块钱都没白花。',
      storyEn:
          'Full discounts, timed offers, and knowing exactly when to buy without regret.',
    ),
    'energy_manager': (
      titleZh: '规律作息',
      titleEn: 'A Steady Routine',
      storyZh: '见好就收早点回寝，下周精力条直接回满。',
      storyEn:
          'Stopping while you still have energy left is the secret to starting next week sharp.',
    ),
    'rare_collector': (
      titleZh: '稀有图鉴',
      titleEn: 'Rare Collector',
      storyZh: '各种少见的宝贝都让你攒齐了不少。',
      storyEn:
          'Rare finds from events and late-night drops give every run its own signature.',
    ),
    'gear_catalog': (
      titleZh: '装备图鉴',
      titleEn: 'Gear Catalog',
      storyZh: '桌上装备摆了一排，赶什么 DDL 心里都有底。',
      storyEn:
          'A full shelf of tested gear—ready for any syllabus or sudden deadline.',
    ),
    'seven_week_explorer': (
      titleZh: '七周老玩家',
      titleEn: 'Short-Session Traveler',
      storyZh: '别看只有短短七周，你已经刷出好几个不同结局了。',
      storyEn:
          'Even in a compact seven-week sprint, you have uncovered several different endings.',
    ),
  };

  static CampusAchievementCopy of(String id) => byId[id] ?? fallbackStory;
}
