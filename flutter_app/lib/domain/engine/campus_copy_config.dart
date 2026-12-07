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
    'rival': ('Research buddy · Xiao Sun', '科研搭子 · 小孙'),
    'crush': ('Someone special', '心动对象'),
  };
}
