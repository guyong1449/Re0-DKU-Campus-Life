/// Centralized bilingual copy configuration and roster table for DKU Campus Life.
///
/// This file serves two roles:
/// 1. Single source of truth for shared bilingual names (all 200 built-in faculty
///    names with 1-to-1 EN/ZH forms, shared campus roles, and stat display names)
///    so English UI never leaks Chinese characters and Chinese UI never leaks
///    untranslated English names.
/// 2. Central registry index documenting every narrative/event copy catalog:
///    - Regular & weekly approved events: `campus_approved_event_data.dart`
///    - R10.1 frozen story events & endings: `campus_r101_events.dart`, `campus_r101_endings.dart`
///    - Extra events & V3 review overrides: `campus_extra_events.dart`, `campus_extra_event_review_v3.dart`
///    - Anchor expansion & outings: `campus_anchor_expansion.dart`, `campus_local_outings.dart`
///    - Dialogue templates & IF routes: `campus_dialogue_catalog.dart`, `campus_if_catalog.dart`
///    - Items & shop copy: `campus_item_catalog.dart`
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
    final normalizedSlot =
        slotId.startsWith('crush_') ? 'crush' : slotId;
    final slotIndex = canonicalSlots.indexOf(normalizedSlot);
    if (slotIndex < 0) {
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
    return intlPool.first;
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
    'spark': ('Spark', '火花'),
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
    'study_partner': ('Project partner', '项目搭档'),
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
      setupZh: '刚听完这周的核心课，你留在 AB 教室顺手整理笔记，发现作业最后还留着两道有意思的选做题。',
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
      promptZh: '先坐下来踏实吃完热包子，还是顺手带一杯冰美式去教室提神？',
      promptEn:
          'Sit down for hot buns first, or grab an iced Americano to wake up on the way to class?',
    ),
    'peerMeal': (
      category: 'social',
      speakerZh: '饭搭子',
      speakerEn: 'Classmate',
      setupZh: '刚和同学在 CCTW 吃完午饭，顺路经过 FamilyMart 准备回教学楼，对方从冷柜多拿了一罐功能饮料递给你：“刚才多买了一罐，下午满课你要不要带着？”',
      setupEn:
          'After grabbing lunch at CCTW, you stop by FamilyMart on the way back to class. Your classmate holds out an extra energy drink: “Picked up an extra one—want it for afternoon classes?”',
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
      speakerZh: '你有好感的同学',
      speakerEn: 'Classmate',
      setupZh: '和你有好感的同学刚吃完晚饭，两人顺着湖心亭水边步道慢慢散步，晚风吹过水面，气氛比平时安静又自在。',
      setupEn:
          'After dinner with someone you like, you stroll along the Water Pavilion walkway as an evening breeze skims the water.',
      promptZh: '趁着气氛正好，是先自然聊聊这周的日常，还是鼓起勇气约对方下周单独出来？',
      promptEn:
          'Keep things relaxed and catch up on the week, or ask them out one-on-one next week?',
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
      promptZh: '多留一会儿把收尾做完顺手补登工时，还是按点交接给下一班同学？',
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
      setupZh: '音乐与戏剧社正在黑匣子排练厅为校园开放麦合练，舞台灯光刚调好，社长招呼大家准备走一遍完整流程。',
      setupEn:
          'The Music & Drama Society is rehearsing for campus open-mic night in the black-box room, and the stage lights are set for a full run-through.',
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
      promptZh: '趁聊得投机顺手交换联系方式约一次同组自习，还是先请对方喝杯咖啡多聊半小时？',
      promptEn:
          'Swap contacts and plan a study session while the chat flows, or grab a coffee together and talk for another half hour?',
    ),
  };
}

/// Structured bilingual copy for relationship level-up milestone dialogues.
typedef CampusMilestoneSceneCopy = ({
  String setupZh,
  String setupEn,
  String lineZh,
  String lineEn,
  String replyZh,
  String replyEn,
  String replyResultZh,
  String replyResultEn,
  String keepZh,
  String keepEn,
  String keepResultZh,
  String keepResultEn,
});

/// Single source of truth for the 6 relationship milestone scenes.
/// Silent fallback copy is disabled: every canonical contact node must be authored here.
class CampusMilestoneCopyCatalog {
  const CampusMilestoneCopyCatalog._();

  static const Map<String, CampusMilestoneSceneCopy> byNodeId =
      <String, CampusMilestoneSceneCopy>{
    'roommate': (
      setupZh: '晚课结束回到宿舍，室友刚从楼下便利店回来，顺手拎了两罐冰饮料。',
      setupEn:
          'Back in the dorm after evening class, your roommate returns from the convenience store downstairs with two cold cans.',
      lineZh: '室友往你桌上放了罐冰可乐：“这几周跟你合拍得很，下回组队别忘了叫我。”',
      lineEn:
          'Your roommate sets a cold soda on your desk: “We make a solid team—count me in next time.”',
      replyZh: '碰一罐，顺便约好这周末一起打两局',
      replyEn: 'Clink cans and set up a weekend game',
      replyResultZh: '两罐可乐轻轻一碰，你们当场把周末双排和夜宵时间都敲定了。',
      replyResultEn:
          'You clink cans and lock in both a weekend queue and a late-night snack run.',
      keepZh: '道声谢收下，说有空请对方吃夜宵',
      keepEn: 'Say thanks and promise a late-night snack soon',
      keepResultZh: '室友摆摆手说不急，顺手把多带的一包零食也分了你一半。',
      keepResultEn:
          'Your roommate waves it off and splits an extra pack of snacks onto your desk.',
    ),
    'study_partner': (
      setupZh: '在图书馆对完这周最后一道题，学习搭子合上平板，把一份整理好的章节目录顺手转给了你。',
      setupEn:
          'After checking the last problem at the Library, your study partner closes their tablet and sends over a neat chapter outline.',
      lineZh: '对方把整理好的复习提纲发给了你：“以后有硬课咱们还坐一排？”',
      lineEn:
          'Your study partner sends over their review notes: “Same row next tough class?”',
      replyZh: '爽快答应，把自己的笔记也同步过去',
      replyEn: 'Agree and share your own notes back',
      replyResultZh: '两份笔记合并进同一个共享文件夹，后面的复习进度条一下稳了不少。',
      replyResultEn:
          'Both sets of notes land in one shared folder, making the rest of the term feel far steadier.',
      keepZh: '回个点赞，说期中前一起去图书馆占座',
      keepEn: 'Give a thumbs-up and plan a library session',
      keepResultZh: '对方笑着比了个 OK，提前把靠窗有插座的那排座位写进了待办。',
      keepResultEn:
          'They flash an OK sign and pencil in the window row with outlets for midterm week.',
    ),
    'senior': (
      setupZh: '活动散场后天色已经暗下来，学长/学姐刚好和你同路往宿舍方向走，一路聊起前两年的选课经历。',
      setupEn:
          'As the event wraps up after dusk, the senior walks the same way toward the dorms, sharing tips from earlier terms.',
      lineZh: '对方顺路陪你走了一段：“你上手挺快的，有需要随时问我。”',
      lineEn:
          'The senior walks with you for a bit: “You pick things up fast—message me anytime.”',
      replyZh: '顺势请教一条选课和科研避坑经验',
      replyEn: 'Ask for one practical tip on courses and research',
      replyResultZh: '学长/学姐直接掏出手机给你划了两条最容易踩的坑，省掉了大半学期弯路。',
      replyResultEn:
          'They pull out their phone and flag two pitfalls on the spot, saving you half a term of detours.',
      keepZh: '道谢记下，约好有进展了再发消息汇报',
      keepEn: 'Thank them and promise to share an update later',
      keepResultZh: '到宿舍路口挥手道别时，对方顺手给你推了一份往届课程参考目录。',
      keepResultEn:
          'At the dorm turnoff, they wave goodbye and forward a handy reading list from previous years.',
    ),
    'rival': (
      setupZh: '在 IB 实验室讨论完这轮实验结果，科研搭子盯着白板上的对照曲线琢磨了两秒，合上了电脑。',
      setupEn:
          'After comparing results in the IB lab, your research partner studies the curves on the whiteboard for a moment and closes their laptop.',
      lineZh: '对方冲你点点头：“你这版思路挺扎实，下次接着切磋。”',
      lineEn:
          'They nod at you: “Solid approach—let’s compare notes again next time.”',
      replyZh: '笑着应下来，顺便交换一下参考资料',
      replyEn: 'Accept with a smile and swap references',
      replyResultZh: '你们各自发过去两篇压箱底的基线论文，约好下轮跑完再在白板前碰一次。',
      replyResultEn:
          'You each send over two favorite baseline papers and agree to compare curves again next round.',
      keepZh: '点点头收好笔记，心里暗暗记下一笔',
      keepEn: 'Nod back and save your notes for the next round',
      keepResultZh: '对方临走时顺手把白板拍了张照发给你，留了一句“下回看你的新结果”。',
      keepResultEn:
          'Before heading out, they snap a photo of the whiteboard for you: “Looking forward to your next run.”',
    ),
    'mentor_club': (
      setupZh: '社团活动收尾清点完器材，负责人把最后一张签到表收进文件夹，走到你旁边喘了口气。',
      setupEn:
          'After packing up club gear and tucking away the last sign-in sheet, the club organizer walks over to catch a breath.',
      lineZh: '对方拍拍你肩膀：“有你在现场踏实多了，后面有活动优先找你。”',
      lineEn:
          'They pat your shoulder: “Having you around makes things run smoothly.”',
      replyZh: '答应下来，顺手问问下次活动的安排',
      replyEn: 'Say yes and ask about the next event schedule',
      replyResultZh: '负责人把下个月的活动排期发进小群，顺手给你留了个最核心的策划位。',
      replyResultEn:
          'They drop next month’s schedule in the core chat and save a key planning role for you.',
      keepZh: '笑着说应该的，有空一定继续来搭把手',
      keepEn: 'Smile and say you will gladly help when free',
      keepResultZh: '负责人笑着把剩下两瓶没开的饮料塞进你包里，说下次排练见。',
      keepResultEn:
          'They tuck two unopened drinks into your bag with a grin and say see you at the next rehearsal.',
    ),
    'crush': (
      setupZh: '傍晚从图书馆出来时天边还留着一点橘色，你们沿着湖心亭步道慢慢走了半圈，话比前几周自然了许多。',
      setupEn:
          'Stepping out of the Library under a strip of dusk orange, you walk halfway around the Water Pavilion path together, the conversation coming far more easily than before.',
      lineZh: '对方停在路灯下回头看你：“最近每次碰上你，感觉这一天都会顺一点。周末要一起去大渔湾走走吗？”',
      lineEn:
          'They pause under a lamp and look back at you: “Every time I run into you lately, the day gets better. Want to walk around Dayu Bay this weekend?”',
      replyZh: '笑着答应下来，顺手定好周末见面的时间',
      replyEn: 'Say yes with a smile and pick a time for the weekend',
      replyResultZh: '你们在路灯下敲定了周六傍晚的时间，分开走了几步后手机里很快又弹出一条确认消息。',
      replyResultEn:
          'You lock in Saturday evening under the streetlight, and a warm follow-up message pops up minutes after parting.',
      keepZh: '轻声应好，说忙完这周的截止日期就发消息',
      keepEn: 'Agree softly and say you will message right after this week’s deadline',
      keepResultZh: '对方点点头说不急，挥手道别前提醒你这周别熬太晚。',
      keepResultEn:
          'They nod with an easy smile and remind you not to stay up too late before waving goodnight.',
    ),
  };

  static CampusMilestoneSceneCopy forNode(String nodeId) {
    final normalized = nodeId.startsWith('crush_') ? 'crush' : nodeId;
    final copy = byNodeId[normalized];
    if (copy == null) {
      throw StateError(
        'Missing authored milestone copy for contact node "$nodeId". '
        'Silent fallback copy is disabled.',
      );
    }
    return copy;
  }
}
