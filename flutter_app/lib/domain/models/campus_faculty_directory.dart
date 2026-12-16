import 'campus_actor_profile.dart';

part 'campus_faculty_directory.g.dart';

/// The directory is a read-only lookup, separate from each save's contacts.
class CampusDirectoryFaculty {
  const CampusDirectoryFaculty(
    this.id,
    this.nameEn,
    this.nameZh,
    this.disciplineZh,
    this.sprite,
  );

  final String id;
  final String nameEn;
  final String nameZh;
  final String disciplineZh;
  final CampusContactSpriteOverride sprite;

  String get disciplineEn => _disciplines[disciplineZh] ?? disciplineZh;
  String get contactId => 'professor:$nameZh';
}

abstract final class CampusFacultyDirectory {
  static const all = _faculty;

  static final _names = <String, CampusDirectoryFaculty>{
    for (final person in all) ...{
      person.nameZh.toLowerCase(): person,
      person.nameEn.toLowerCase(): person,
    },
  };

  static CampusDirectoryFaculty? find(String name) {
    final trimmed = name.trim();
    final key = trimmed.startsWith('professor:')
        ? trimmed.substring('professor:'.length)
        : trimmed;
    return _names[key.toLowerCase()];
  }

  static String _normalize(String text) => text
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('æ', 'ae')
      .replaceAll(RegExp(r"[\s'.’·(),&-]+"), '');

  static final _search = {
    for (final p in all)
      p: [
        p.nameEn,
        p.nameZh,
        p.id,
        p.disciplineEn,
        p.disciplineZh,
        if (_codes[p.disciplineZh] case final code?) code
      ].map(_normalize).toList(growable: false),
  };

  static List<CampusDirectoryFaculty> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return all;
    final terms = query
        .trim()
        .split(RegExp(r'\s+'))
        .map(_normalize)
        .where((t) => t.isNotEmpty)
        .toList();
    final exact = <CampusDirectoryFaculty>[];
    final matches = <CampusDirectoryFaculty>[];
    for (final entry in _search.entries) {
      final keys = entry.value;
      if (keys.contains(q)) {
        exact.add(entry.key);
      } else if (keys.any((key) => key.contains(q)) ||
          terms.every((term) => keys.any((key) => key.contains(term)))) {
        matches.add(entry.key);
      }
    }
    return [...exact, ...matches];
  }
}

const _codes = {
  '计算机科学': 'CS',
  '电子与计算机工程': 'ECE',
  '数据与计算科学': 'Data Science',
  '经济学': 'Econ',
  '数学与统计': 'Math',
  '生物学与遗传学': 'Bio',
  '心理学与行为科学': 'Psych',
};

const _disciplines = {
  '生物学与遗传学': 'Biology & Genetics',
  '化学': 'Chemistry',
  '中文与中国研究': 'Chinese & China Studies',
  '计算机科学': 'Computer Science',
  '数据与计算科学': 'Data & Computational Science',
  '计算与设计、创新创业': 'Computation, Design & Entrepreneurship',
  '电子与计算机工程': 'Electrical & Computer Engineering',
  '经济学': 'Economics',
  '教育学': 'Education',
  '英语与学术写作': 'English & Academic Writing',
  '环境政策与环境经济学': 'Environmental Policy & Economics',
  '环境科学与可持续性': 'Environmental Science & Sustainability',
  '全球健康与公共卫生': 'Global & Public Health',
  '历史学': 'History',
  '文学、人文与文化研究': 'Literature, Humanities & Culture',
  '材料科学': 'Materials Science',
  '数学与统计': 'Mathematics & Statistics',
  '媒体、艺术与影视': 'Media, Arts & Film',
  '医学物理与放射肿瘤学': 'Medical Physics & Radiation Oncology',
  '音乐与作曲': 'Music & Composition',
  '神经科学': 'Neuroscience',
  '哲学与宗教研究': 'Philosophy & Religious Studies',
  '物理学': 'Physics',
  '政治学、公共政策与国际关系': 'Politics, Public Policy & International Relations',
  '心理学与行为科学': 'Psychology & Behavioral Science',
  '社会学、人类学与考古': 'Sociology, Anthropology & Archaeology',
  '世界语言与跨文化交流': 'World Languages & Intercultural Communication',
};
