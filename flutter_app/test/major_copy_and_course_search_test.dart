import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const expected = <String, (String, String, String, String)>{
    'amcs': (
      '技术',
      'Tech',
      '以数学推导和计算机系统为主线，日常在理论证明、写代码和调试之间切换。',
      'Centered on mathematical proof and computing systems, balancing theory, coding, and debugging.',
    ),
    'ds': (
      '建模',
      'Modeling',
      '从数据清洗、统计建模到机器学习，用数据回答跨学科里的实际问题。',
      'From data cleaning and statistical modeling to machine learning, using data to answer real-world questions.',
    ),
    'comp_design': (
      '设计',
      'Design',
      '结合软件开发与交互设计，既要让原型稳定运行，也要顾及真实使用体验。',
      'Combining software engineering and interaction design to build prototypes that work well and feel intuitive.',
    ),
    'mol_bio': (
      '实验',
      'Wet Lab',
      '围绕分子与细胞实验展开，花大量时间在湿实验室里设计对照、记录结果。',
      'Built around molecular and cellular lab work, spending long hours running controls and analyzing assays.',
    ),
    'materials': (
      '材料',
      'Materials',
      '研究材料结构与性能之间的关系，日常交替进行样品制备、仪器表征与数据分析。',
      'Exploring how structure shapes material properties through synthesis, characterization, and analysis.',
    ),
    'env_sci': (
      '环境',
      'Field',
      '把野外采样、实验监测与环境政策连在一起，关注气候、水体与生态议题。',
      'Linking field sampling, lab monitoring, and environmental policy across climate, water, and ecosystems.',
    ),
    'global_health': (
      '公卫',
      'Health',
      '结合流行病学、统计方法与社区调研，关注公共卫生体系与健康公平问题。',
      'Combining epidemiology, statistics, and community fieldwork to address public health and health equity.',
    ),
    'behavioral': (
      '行为',
      'Behavior',
      '通过心理学实验、神经科学与行为数据，研究人的判断、情绪与决策机制。',
      'Using psychology experiments, neuroscience, and behavioral data to study human judgment and decision-making.',
    ),
    'econ_pe': (
      '研判',
      'Policy',
      '用计量模型和制度分析理解市场运行、公共政策与全球经济之间的互动。',
      'Applying econometrics and institutional analysis to study markets, public policy, and the global economy.',
    ),
    'ppe': (
      '论证',
      'Argument',
      '从哲学、政治与经济三个角度拆解公共议题，课程以大量阅读、研讨和论文为主。',
      'Examining public issues through philosophy, politics, and economics with heavy reading, seminars, and essays.',
    ),
    'inst_gov': (
      '治理',
      'Governance',
      '关注法律、公共机构与治理体系如何运转，比较制度设计与现实执行之间的差异。',
      'Studying how laws, public institutions, and governance systems operate from design to real-world execution.',
    ),
    'cultures_soc': (
      '田野',
      'Fieldwork',
      '以人类学和社会学视角切入日常现场，通过访谈和田野笔记观察文化与社群变化。',
      'Approaching everyday life through anthropology and sociology, using interviews and fieldwork to study communities.',
    ),
    'media_arts': (
      '创作',
      'Studio',
      '覆盖影像、声音、策展与新媒体创作，以作品集、展演和跨媒介项目为核心。',
      'Spanning film, sound, curation, and new media, centered on studio projects, exhibitions, and portfolios.',
    ),
    'humanities': (
      '阐释',
      'Text',
      '围绕历史、文学、哲学与档案细读展开，通过文本分析和写作理解思想与时代。',
      'Grounded in history, literature, philosophy, and archival close reading to interpret ideas across eras.',
    ),
    'global_china': (
      '史察',
      'China',
      '立足江南与中国现场，结合史料与田野调查，在全球视野下理解当代与历史中国。',
      'Rooted in Jiangnan and Chinese fieldwork, pairing archives with on-site research in a global context.',
    ),
  };

  test('fifteen declared majors keep the finalized bilingual copy verbatim',
      () {
    expect(expected, hasLength(15));
    for (final entry in expected.entries) {
      final pack = majorPacks[entry.key]!;
      expect(pack.techLabelZh, entry.value.$1, reason: entry.key);
      expect(pack.techLabelEn, entry.value.$2, reason: entry.key);
      expect(pack.starterHintZh, entry.value.$3, reason: entry.key);
      expect(pack.starterHintEn, entry.value.$4, reason: entry.key);
    }
  });

  test('undecided stays manual while declared majors have full presets', () {
    final undecided = majorPacks['undecided']!;
    expect(undecided.nameZh, '暂未定专业（探索中）');
    expect(undecided.nameEn, 'Undecided (Exploring)');
    expect(undecided.starterHintZh, 'DKU 通常在大二下正式确定专业；你可以先跨学部探索，但每期需要手动选课。');
    expect(undecided.starterHintEn,
        'DKU students typically declare in sophomore spring. Feel free to explore across divisions, though you will pick courses manually each session.');
    expect(presetCourseIdsForMajor('undecided', sessionIndex: 1), isEmpty);
    expect(
        selectedCourseCredits(presetCourseIdsForMajor('amcs', sessionIndex: 1)),
        8);
    expect(
        selectedCourseCredits(presetCourseIdsForMajor('amcs', sessionIndex: 2)),
        10);
  });

  test('course search matches code and both localized titles', () {
    expect(courseMatchesQuery('CS101', 'COMPSCI 101'), isTrue);
    expect(courseMatchesQuery('CS101', '计算机科学导论'), isTrue);
    expect(courseMatchesQuery('CS101', 'Introduction to Computer Science'),
        isTrue);
    expect(courseMatchesQuery('CS101', 'visual china'), isFalse);
    expect(courseIdsForDivision('arts_humanities'), contains('GCHINA108'));
  });

  test('physical education is zero credit and does not consume the cap', () {
    expect(courseCredits('PE101'), 0);
    expect(selectedCourseCredits(const ['MATH105', 'CS101', 'PE101']), 8);
    expect(selectedCourseCredits(const ['PE101']), 0);
  });
}
