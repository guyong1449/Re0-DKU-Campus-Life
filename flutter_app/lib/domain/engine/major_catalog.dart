import '../models/major_pack.dart';
import '../models/campus_run.dart';
import 'amcs_courses.dart';
import 'campus_requirements.dart';

class CampusCourseMetadata {
  const CampusCourseMetadata({
    required this.id,
    required this.code,
    required this.titleZh,
    required this.titleEn,
    required this.credits,
    required this.workload,
    required this.defaultMajorId,
  });

  final String id;
  final String code;
  final String titleZh;
  final String titleEn;
  final double credits;
  final int workload;
  final String defaultMajorId;
}

const majorDivisionIds = <String, List<String>>{
  'natural_applied': [
    'amcs',
    'ds',
    'comp_design',
    'mol_bio',
    'materials',
    'env_sci',
    'global_health',
  ],
  'social_sciences': [
    'behavioral',
    'econ_pe',
    'ppe',
    'inst_gov',
    'cultures_soc',
  ],
  'arts_humanities': ['media_arts', 'humanities', 'global_china'],
};

const sharedGeneralCourseIds = <String>[
  'CCORE101',
  'CCORE201',
  'CCORE202',
  'EAP101A',
  'EAP101B',
  'EAP102A',
  'EAP102B',
  'WRIT101',
  'WOC211',
  'GCULS101',
  'PE101',
];

final majorPacks = Map<String, MajorPack>.unmodifiable({
  'undecided': MajorPack(
    id: 'undecided',
    nameZh: '暂未定专业（探索中）',
    nameEn: 'Undecided (Exploring)',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    starterHintZh: 'DKU 通常在大二下正式确定专业；你可以先跨学部探索，但每期需要手动选课。',
    starterHintEn:
        'DKU students typically declare in sophomore spring. Feel free to explore across divisions, though you will pick courses manually each session.',
  ),
  'amcs': MajorPack(
    id: 'amcs',
    nameZh: '应用数学与计算科学',
    nameEn: 'Applied Mathematics and Computational Sciences',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'MATH105',
      'CS101',
      'MATH202',
      'CS201',
      'CS203',
      'CS205',
      'CS306',
      'CS308',
    ],
    electiveCourseIds: const [
      'CS204',
      'CS208',
      'CS309',
      'CS310',
      'CS311',
      'CS401',
    ],
    signatureEventTags: const ['hackathon', 'systems_lab', 'math_modeling'],
    starterHintZh: '以数学推导和计算机系统为主线，日常在理论证明、写代码和调试之间切换。',
    starterHintEn:
        'Centered on mathematical proof and computing systems, balancing theory, coding, and debugging.',
  ),
  'ds': MajorPack(
    id: 'ds',
    nameZh: '数据科学',
    nameEn: 'Data Science',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'DS101',
      'STAT102',
      'MATH202',
      'MATH206',
      'DS201',
      'DS202',
      'CS309',
    ],
    electiveCourseIds: const ['DS301', 'DS302', 'MATH405', 'CS310'],
    signatureEventTags: const ['data_challenge', 'model_demo', 'field_data'],
    starterHintZh: '从数据清洗、统计建模到机器学习，用数据回答跨学科里的实际问题。',
    starterHintEn:
        'From data cleaning and statistical modeling to machine learning, using data to answer real-world questions.',
  ),
  'comp_design': MajorPack(
    id: 'comp_design',
    nameZh: '计算与设计',
    nameEn: 'Computation and Design',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'CS101',
      'INFOSCI102',
      'INFOSCI103',
      'INFOSCI104',
      'STAT202',
      'CS201',
      'COMPDSGN490',
    ],
    electiveCourseIds: const ['CS208', 'INFOSCI302', 'CS310', 'MEDIART207'],
    signatureEventTags: const ['prototype', 'human_centered_ai', 'design_show'],
    starterHintZh: '结合软件开发与交互设计，既要让原型稳定运行，也要顾及真实使用体验。',
    starterHintEn:
        'Combining software engineering and interaction design to build prototypes that work well and feel intuitive.',
  ),
  'mol_bio': MajorPack(
    id: 'mol_bio',
    nameZh: '分子生物科学',
    nameEn: 'Molecular Bioscience',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'MATH105',
      'BIOL110',
      'CHEM110',
      'BIOL201',
      'BIOL202',
      'BIOL214',
      'BIOL310',
    ],
    electiveCourseIds: const ['BIOL311', 'BIOL314', 'BIOL405'],
    signatureEventTags: const ['wet_lab', 'genomics', 'microscopy'],
    starterHintZh: '围绕分子与细胞实验展开，花大量时间在湿实验室里设计对照、记录结果。',
    starterHintEn:
        'Built around molecular and cellular lab work, spending long hours running controls and analyzing assays.',
  ),
  'materials': MajorPack(
    id: 'materials',
    nameZh: '材料科学',
    nameEn: 'Materials Science',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'MATH105',
      'CHEM110',
      'PHYS121',
      'MATSCI101',
      'MATSCI201',
      'MATSCI202',
    ],
    electiveCourseIds: const ['CHEM301', 'PHYS303', 'MATSCI310'],
    signatureEventTags: const [
      'materials_lab',
      'fabrication',
      'characterization'
    ],
    starterHintZh: '研究材料结构与性能之间的关系，日常交替进行样品制备、仪器表征与数据分析。',
    starterHintEn:
        'Exploring how structure shapes material properties through synthesis, characterization, and analysis.',
  ),
  'env_sci': MajorPack(
    id: 'env_sci',
    nameZh: '环境科学',
    nameEn: 'Environmental Science',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'MATH105',
      'BIOL110',
      'CHEM110',
      'ENVIR101',
      'ENVIR102',
      'ENVIR201',
      'ENVIR202',
    ],
    electiveCourseIds: const ['ENVIR301', 'ENVIR304', 'BIOL311'],
    signatureEventTags: const ['field_sampling', 'climate_case', 'water_lab'],
    starterHintZh: '把野外采样、实验监测与环境政策连在一起，关注气候、水体与生态议题。',
    starterHintEn:
        'Linking field sampling, lab monitoring, and environmental policy across climate, water, and ecosystems.',
  ),
  'global_health': MajorPack(
    id: 'global_health',
    nameZh: '全球健康',
    nameEn: 'Global Health',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'GLHLTH101',
      'BIOL110',
      'GLHLTH201',
      'GLHLTH202',
      'GLHLTH301',
      'GLHLTH302',
    ],
    electiveCourseIds: const [
      'STAT102',
      'GLHLTH305',
      'ENVIRON201',
      'ETHICS201'
    ],
    signatureEventTags: const [
      'community_fieldwork',
      'health_lab',
      'case_round'
    ],
    starterHintZh: '结合流行病学、统计方法与社区调研，关注公共卫生体系与健康公平问题。',
    starterHintEn:
        'Combining epidemiology, statistics, and community fieldwork to address public health and health equity.',
  ),
  'behavioral': MajorPack(
    id: 'behavioral',
    nameZh: '行为科学',
    nameEn: 'Behavioral Science',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'SOSC101',
      'STATS101',
      'BEHAV101',
      'BEHAV201',
      'PSY101',
      'NEURO101',
    ],
    electiveCourseIds: const ['ECON201', 'PSY201', 'NEURO201'],
    signatureEventTags: const ['behavior_lab', 'survey', 'neuro_demo'],
    starterHintZh: '通过心理学实验、神经科学与行为数据，研究人的判断、情绪与决策机制。',
    starterHintEn:
        'Using psychology experiments, neuroscience, and behavioral data to study human judgment and decision-making.',
  ),
  'econ_pe': MajorPack(
    id: 'econ_pe',
    nameZh: '量化政治经济学',
    nameEn: 'Quantitative Political Economy',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'ECON101',
      'ECON201',
      'ECON202',
      'ECON205',
      'PUBPOL101',
      'PUBPOL201',
      'ECON301',
    ],
    electiveCourseIds: const ['ECON302', 'ECON317', 'PUBPOL301', 'MATH317'],
    signatureEventTags: const ['policy_brief', 'market_case', 'public_forum'],
    starterHintZh: '用计量模型和制度分析理解市场运行、公共政策与全球经济之间的互动。',
    starterHintEn:
        'Applying econometrics and institutional analysis to study markets, public policy, and the global economy.',
  ),
  'ppe': MajorPack(
    id: 'ppe',
    nameZh: '哲学、政治与经济学',
    nameEn: 'Philosophy, Politics, and Economics',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'SOSC101',
      'SOSC102',
      'STATS101',
      'PPE101',
      'ECON101',
      'PPE202',
      'PPE303',
    ],
    electiveCourseIds: const ['PUBPOL303', 'POLECON201', 'HIST227'],
    signatureEventTags: const ['ethics_debate', 'policy_case', 'public_reason'],
    starterHintZh: '从哲学、政治与经济三个角度拆解公共议题，课程以大量阅读、研讨和论文为主。',
    starterHintEn:
        'Examining public issues through philosophy, politics, and economics with heavy reading, seminars, and essays.',
  ),
  'inst_gov': MajorPack(
    id: 'inst_gov',
    nameZh: '制度与治理',
    nameEn: 'Institutions and Governance',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'SOSC101',
      'SOSC102',
      'POLSCI101',
      'PUBPOL101',
      'INSTGOV201',
      'INSTGOV301',
    ],
    electiveCourseIds: const ['POLSCI201', 'PUBPOL205', 'POLECON201'],
    signatureEventTags: const [
      'governance_case',
      'institution_map',
      'civic_lab'
    ],
    starterHintZh: '关注法律、公共机构与治理体系如何运转，比较制度设计与现实执行之间的差异。',
    starterHintEn:
        'Studying how laws, public institutions, and governance systems operate from design to real-world execution.',
  ),
  'cultures_soc': MajorPack(
    id: 'cultures_soc',
    nameZh: '文化与社会',
    nameEn: 'Cultures and Societies',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'SOSC101',
      'SOSC102',
      'CULANTH101',
      'SOCIOL101',
      'CULSOC201',
      'CULSOC301',
    ],
    electiveCourseIds: const ['CULANTH206', 'SOCIOL201', 'GCHINA203'],
    signatureEventTags: const ['ethnography', 'community_story', 'social_map'],
    starterHintZh: '以人类学和社会学视角切入日常现场，通过访谈和田野笔记观察文化与社群变化。',
    starterHintEn:
        'Approaching everyday life through anthropology and sociology, using interviews and fieldwork to study communities.',
  ),
  'media_arts': MajorPack(
    id: 'media_arts',
    nameZh: '媒体与艺术',
    nameEn: 'Media and Arts',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'MEDIART101',
      'MEDIART102',
      'MEDIART201',
      'MEDIART202',
      'MEDIART206',
      'MEDIART301',
    ],
    electiveCourseIds: const ['CS208', 'MEDIART302', 'MEDIART305', 'VMS201'],
    signatureEventTags: const ['gallery', 'campus_film', 'creative_jam'],
    starterHintZh: '覆盖影像、声音、策展与新媒体创作，以作品集、展演和跨媒介项目为核心。',
    starterHintEn:
        'Spanning film, sound, curation, and new media, centered on studio projects, exhibitions, and portfolios.',
  ),
  'humanities': MajorPack(
    id: 'humanities',
    nameZh: '人文科学',
    nameEn: 'Humanities',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'ARHU101',
      'ARHU102',
      'HUM101',
      'LIT101',
      'HIST101',
      'PHIL101',
    ],
    electiveCourseIds: const ['LIT208', 'HIST201', 'RELIG101'],
    signatureEventTags: const ['archive', 'translation', 'public_humanities'],
    starterHintZh: '围绕历史、文学、哲学与档案细读展开，通过文本分析和写作理解思想与时代。',
    starterHintEn:
        'Grounded in history, literature, philosophy, and archival close reading to interpret ideas across eras.',
  ),
  'global_china': MajorPack(
    id: 'global_china',
    nameZh: '全球中国学',
    nameEn: 'Global China Studies',
    techLabelZh: '技能',
    techLabelEn: 'Skill',
    coreCourseIds: const [
      'SOSC101',
      'ARHU101',
      'GCHINA108',
      'GCHINA205',
      'GCHINA305',
      'GCHINA390',
      'GCHINA490',
    ],
    electiveCourseIds: const ['GCHINA202', 'GCHINA304', 'GCHINA306'],
    signatureEventTags: const [
      'jiangnan_fieldwork',
      'china_archive',
      'global_lens'
    ],
    starterHintZh: '立足江南与中国现场，结合史料与田野调查，在全球视野下理解当代与历史中国。',
    starterHintEn:
        'Rooted in Jiangnan and Chinese fieldwork, pairing archives with on-site research in a global context.',
  ),
});

const campusCourseCatalog = <String, CampusCourseMetadata>{
  'CCORE101': CampusCourseMetadata(
      id: 'CCORE101',
      code: 'CCORE 101',
      titleZh: '世界中的中国',
      titleEn: 'China in the World',
      credits: 4,
      workload: 3,
      defaultMajorId: 'general'),
  'CCORE201': CampusCourseMetadata(
      id: 'CCORE201',
      code: 'CCORE 201',
      titleZh: '科学、技术与健康的全球挑战',
      titleEn: 'Global Challenges in Science, Technology, and Health',
      credits: 4,
      workload: 4,
      defaultMajorId: 'general'),
  'CCORE202': CampusCourseMetadata(
      id: 'CCORE202',
      code: 'CCORE 202',
      titleZh: '伦理、公民身份与反思的人生',
      titleEn: 'Ethics, Citizenship and the Examined Life',
      credits: 4,
      workload: 3,
      defaultMajorId: 'general'),
  'EAP101A': CampusCourseMetadata(
      id: 'EAP101A',
      code: 'EAP 101A',
      titleZh: '语言学习写作 A',
      titleEn: 'Writing about Language Learning A',
      credits: 2,
      workload: 2,
      defaultMajorId: 'general'),
  'EAP101B': CampusCourseMetadata(
      id: 'EAP101B',
      code: 'EAP 101B',
      titleZh: '语言学习写作 B',
      titleEn: 'Writing about Language Learning B',
      credits: 2,
      workload: 2,
      defaultMajorId: 'general'),
  'EAP102A': CampusCourseMetadata(
      id: 'EAP102A',
      code: 'EAP 102A',
      titleZh: '文化学习写作 A',
      titleEn: 'Writing about Cultural Learning A',
      credits: 2,
      workload: 2,
      defaultMajorId: 'general'),
  'EAP102B': CampusCourseMetadata(
      id: 'EAP102B',
      code: 'EAP 102B',
      titleZh: '文化学习写作 B',
      titleEn: 'Writing about Cultural Learning B',
      credits: 2,
      workload: 2,
      defaultMajorId: 'general'),
  'WRIT101': CampusCourseMetadata(
      id: 'WRIT101',
      code: 'WRITING 101',
      titleZh: '大学写作研讨',
      titleEn: 'First-Year Writing Seminar',
      credits: 2,
      workload: 2,
      defaultMajorId: 'general'),
  'WOC211': CampusCourseMetadata(
      id: 'WOC211',
      code: 'WOC 211',
      titleZh: '撰写研究计划',
      titleEn: 'Developing a Research Proposal',
      credits: 2,
      workload: 2,
      defaultMajorId: 'general'),
  'GCULS101': CampusCourseMetadata(
      id: 'GCULS101',
      code: 'GCULS 101',
      titleZh: '全球文化研究导论',
      titleEn: 'Introduction to Global Cultural Studies',
      credits: 4,
      workload: 3,
      defaultMajorId: 'general'),
  'PE101': CampusCourseMetadata(
      id: 'PE101',
      code: 'PE 101',
      titleZh: '体育与健康',
      titleEn: 'Physical Education and Wellness',
      credits: 0,
      workload: 1,
      defaultMajorId: 'general'),
  'MATH105': CampusCourseMetadata(
      id: 'MATH105',
      code: 'MATH 105',
      titleZh: '微积分',
      titleEn: 'Calculus',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'MATH202': CampusCourseMetadata(
      id: 'MATH202',
      code: 'MATH 202',
      titleZh: '线性代数',
      titleEn: 'Linear Algebra',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'MATH206': CampusCourseMetadata(
      id: 'MATH206',
      code: 'MATH 206',
      titleZh: '概率与统计',
      titleEn: 'Probability and Statistics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'MATH317': CampusCourseMetadata(
      id: 'MATH317',
      code: 'MATH 317',
      titleZh: '量化金融',
      titleEn: 'Quantitative Finance',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'MATH405': CampusCourseMetadata(
      id: 'MATH405',
      code: 'MATH 405',
      titleZh: '数据分析与机器学习数学',
      titleEn: 'Mathematics of Data Analysis and Machine Learning',
      credits: 4,
      workload: 5,
      defaultMajorId: 'amcs'),
  'CS101': CampusCourseMetadata(
      id: 'CS101',
      code: 'COMPSCI 101',
      titleZh: '计算机科学导论',
      titleEn: 'Introduction to Computer Science',
      credits: 4,
      workload: 3,
      defaultMajorId: 'amcs'),
  'CS201': CampusCourseMetadata(
      id: 'CS201',
      code: 'COMPSCI 201',
      titleZh: '程序设计与数据结构导论',
      titleEn: 'Introduction to Programming and Data Structures',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'CS203': CampusCourseMetadata(
      id: 'CS203',
      code: 'COMPSCI 203',
      titleZh: '计算机科学离散数学',
      titleEn: 'Discrete Math for Computer Science',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'CS204': CampusCourseMetadata(
      id: 'CS204',
      code: 'COMPSCI 204',
      titleZh: '人工智能导论',
      titleEn: 'Introduction to Artificial Intelligence',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'CS205': CampusCourseMetadata(
      id: 'CS205',
      code: 'COMPSCI 205',
      titleZh: '计算机组成与程序设计',
      titleEn: 'Computer Organization and Programming',
      credits: 4,
      workload: 5,
      defaultMajorId: 'amcs'),
  'CS208': CampusCourseMetadata(
      id: 'CS208',
      code: 'COMPSCI 208',
      titleZh: '计算机图形学',
      titleEn: 'Computer Graphics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'CS306': CampusCourseMetadata(
      id: 'CS306',
      code: 'COMPSCI 306',
      titleZh: '操作系统导论',
      titleEn: 'Introduction to Operating Systems',
      credits: 4,
      workload: 5,
      defaultMajorId: 'amcs'),
  'CS308': CampusCourseMetadata(
      id: 'CS308',
      code: 'COMPSCI 308',
      titleZh: '算法设计与分析',
      titleEn: 'Design and Analysis of Algorithms',
      credits: 4,
      workload: 5,
      defaultMajorId: 'amcs'),
  'CS309': CampusCourseMetadata(
      id: 'CS309',
      code: 'COMPSCI 309',
      titleZh: '机器学习基础',
      titleEn: 'Elements of Machine Learning',
      credits: 4,
      workload: 5,
      defaultMajorId: 'amcs'),
  'CS310': CampusCourseMetadata(
      id: 'CS310',
      code: 'COMPSCI 310',
      titleZh: '数据库导论',
      titleEn: 'Introduction to Databases',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'CS311': CampusCourseMetadata(
      id: 'CS311',
      code: 'COMPSCI 311',
      titleZh: '计算机网络体系结构',
      titleEn: 'Computer Network Architecture',
      credits: 4,
      workload: 4,
      defaultMajorId: 'amcs'),
  'CS401': CampusCourseMetadata(
      id: 'CS401',
      code: 'COMPSCI 401',
      titleZh: '云计算',
      titleEn: 'Cloud Computing',
      credits: 4,
      workload: 5,
      defaultMajorId: 'amcs'),
  'DS101': CampusCourseMetadata(
      id: 'DS101',
      code: 'DATA 101',
      titleZh: '数据科学导论',
      titleEn: 'Introduction to Data Science',
      credits: 4,
      workload: 3,
      defaultMajorId: 'ds'),
  'DS201': CampusCourseMetadata(
      id: 'DS201',
      code: 'DATA 201',
      titleZh: '数据获取与治理',
      titleEn: 'Data Acquisition and Governance',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ds'),
  'DS202': CampusCourseMetadata(
      id: 'DS202',
      code: 'DATA 202',
      titleZh: '数据建模与推断',
      titleEn: 'Data Modeling and Inference',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ds'),
  'DS301': CampusCourseMetadata(
      id: 'DS301',
      code: 'DATA 301',
      titleZh: '数据可视化',
      titleEn: 'Data Visualization',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ds'),
  'DS302': CampusCourseMetadata(
      id: 'DS302',
      code: 'DATA 302',
      titleZh: '大规模数据分析',
      titleEn: 'Large-Scale Data Analysis',
      credits: 4,
      workload: 5,
      defaultMajorId: 'ds'),
  'STAT102': CampusCourseMetadata(
      id: 'STAT102',
      code: 'STATS 102',
      titleZh: '数据科学导论',
      titleEn: 'Introduction to Data Science',
      credits: 4,
      workload: 3,
      defaultMajorId: 'ds'),
  'STAT202': CampusCourseMetadata(
      id: 'STAT202',
      code: 'STATS 202',
      titleZh: '建模与预测',
      titleEn: 'Modeling and Predicting',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ds'),
  'INFOSCI102': CampusCourseMetadata(
      id: 'INFOSCI102',
      code: 'INFOSCI 102',
      titleZh: '计算与问题求解',
      titleEn: 'Computation and Problem Solving',
      credits: 4,
      workload: 4,
      defaultMajorId: 'comp_design'),
  'INFOSCI103': CampusCourseMetadata(
      id: 'INFOSCI103',
      code: 'INFOSCI 103',
      titleZh: '计算、社会与文化',
      titleEn: 'Computation, Society and Culture',
      credits: 4,
      workload: 3,
      defaultMajorId: 'comp_design'),
  'INFOSCI104': CampusCourseMetadata(
      id: 'INFOSCI104',
      code: 'INFOSCI 104',
      titleZh: '数字设计',
      titleEn: 'Digital Design',
      credits: 4,
      workload: 4,
      defaultMajorId: 'comp_design'),
  'INFOSCI302': CampusCourseMetadata(
      id: 'INFOSCI302',
      code: 'INFOSCI 302',
      titleZh: '地理信息科学导论',
      titleEn: 'Introduction to Geographical Information Science',
      credits: 4,
      workload: 4,
      defaultMajorId: 'comp_design'),
  'COMPDSGN490': CampusCourseMetadata(
      id: 'COMPDSGN490',
      code: 'COMPDSGN 490',
      titleZh: '计算与设计高级研讨',
      titleEn: 'Computation and Design Senior Seminar',
      credits: 4,
      workload: 5,
      defaultMajorId: 'comp_design'),
  'BIOL110': CampusCourseMetadata(
      id: 'BIOL110',
      code: 'BIOL 110',
      titleZh: '综合科学：生物学',
      titleEn: 'Integrated Science – Biology',
      credits: 4,
      workload: 4,
      defaultMajorId: 'mol_bio'),
  'CHEM110': CampusCourseMetadata(
      id: 'CHEM110',
      code: 'CHEM 110',
      titleZh: '综合科学：化学',
      titleEn: 'Integrated Science – Chemistry',
      credits: 4,
      workload: 4,
      defaultMajorId: 'materials'),
  'PHYS121': CampusCourseMetadata(
      id: 'PHYS121',
      code: 'PHYS 121',
      titleZh: '综合科学：物理学',
      titleEn: 'Integrated Science – Physics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'materials'),
  'BIOL201': CampusCourseMetadata(
      id: 'BIOL201',
      code: 'BIOL 201',
      titleZh: '分子生物学',
      titleEn: 'Molecular Biology',
      credits: 4,
      workload: 5,
      defaultMajorId: 'mol_bio'),
  'BIOL202': CampusCourseMetadata(
      id: 'BIOL202',
      code: 'BIOL 202',
      titleZh: '细胞生物学',
      titleEn: 'Cell Biology',
      credits: 4,
      workload: 5,
      defaultMajorId: 'mol_bio'),
  'BIOL214': CampusCourseMetadata(
      id: 'BIOL214',
      code: 'BIOL 214',
      titleZh: '遗传学与基因组学',
      titleEn: 'Genetics and Genomics',
      credits: 4,
      workload: 5,
      defaultMajorId: 'mol_bio'),
  'BIOL310': CampusCourseMetadata(
      id: 'BIOL310',
      code: 'BIOL 310',
      titleZh: '生物化学',
      titleEn: 'Biochemistry',
      credits: 4,
      workload: 5,
      defaultMajorId: 'mol_bio'),
  'BIOL311': CampusCourseMetadata(
      id: 'BIOL311',
      code: 'BIOL 311',
      titleZh: '生物地球化学',
      titleEn: 'Biogeochemistry',
      credits: 4,
      workload: 5,
      defaultMajorId: 'env_sci'),
  'BIOL314': CampusCourseMetadata(
      id: 'BIOL314',
      code: 'BIOL 314',
      titleZh: '计算生物学与生物信息学',
      titleEn: 'Computational Biology and Bioinformatics',
      credits: 4,
      workload: 5,
      defaultMajorId: 'mol_bio'),
  'BIOL405': CampusCourseMetadata(
      id: 'BIOL405',
      code: 'BIOL 405',
      titleZh: '微生物生态学',
      titleEn: 'Microbial Ecology',
      credits: 4,
      workload: 5,
      defaultMajorId: 'mol_bio'),
  'MATSCI101': CampusCourseMetadata(
      id: 'MATSCI101',
      code: 'MATSCI 101',
      titleZh: '材料科学导论',
      titleEn: 'Introduction to Materials Science',
      credits: 4,
      workload: 4,
      defaultMajorId: 'materials'),
  'MATSCI201': CampusCourseMetadata(
      id: 'MATSCI201',
      code: 'MATSCI 201',
      titleZh: '材料结构与性质',
      titleEn: 'Structure and Properties of Materials',
      credits: 4,
      workload: 5,
      defaultMajorId: 'materials'),
  'MATSCI202': CampusCourseMetadata(
      id: 'MATSCI202',
      code: 'MATSCI 202',
      titleZh: '材料表征方法',
      titleEn: 'Materials Characterization',
      credits: 4,
      workload: 5,
      defaultMajorId: 'materials'),
  'MATSCI310': CampusCourseMetadata(
      id: 'MATSCI310',
      code: 'MATSCI 310',
      titleZh: '功能材料',
      titleEn: 'Functional Materials',
      credits: 4,
      workload: 5,
      defaultMajorId: 'materials'),
  'CHEM301': CampusCourseMetadata(
      id: 'CHEM301',
      code: 'CHEM 301',
      titleZh: '物理化学',
      titleEn: 'Physical Chemistry',
      credits: 4,
      workload: 5,
      defaultMajorId: 'materials'),
  'PHYS303': CampusCourseMetadata(
      id: 'PHYS303',
      code: 'PHYS 303',
      titleZh: '固体物理',
      titleEn: 'Solid State Physics',
      credits: 4,
      workload: 5,
      defaultMajorId: 'materials'),
  'ENVIR101': CampusCourseMetadata(
      id: 'ENVIR101',
      code: 'ENVIR 101',
      titleZh: '环境科学导论',
      titleEn: 'Introduction to Environmental Sciences',
      credits: 4,
      workload: 3,
      defaultMajorId: 'env_sci'),
  'ENVIR102': CampusCourseMetadata(
      id: 'ENVIR102',
      code: 'ENVIR 102',
      titleZh: '动态地球与海洋',
      titleEn: 'Dynamic Earth and Oceans',
      credits: 4,
      workload: 4,
      defaultMajorId: 'env_sci'),
  'ENVIR201': CampusCourseMetadata(
      id: 'ENVIR201',
      code: 'ENVIR 201',
      titleZh: '应用环境科学与政策',
      titleEn: 'Applied Environmental Science and Policy',
      credits: 4,
      workload: 4,
      defaultMajorId: 'env_sci'),
  'ENVIR202': CampusCourseMetadata(
      id: 'ENVIR202',
      code: 'ENVIR 202',
      titleZh: '生物多样性与保护',
      titleEn: 'Biodiversity and Conservation',
      credits: 4,
      workload: 4,
      defaultMajorId: 'env_sci'),
  'ENVIR301': CampusCourseMetadata(
      id: 'ENVIR301',
      code: 'ENVIR 301',
      titleZh: '国际环境政策',
      titleEn: 'International Environmental Policy',
      credits: 4,
      workload: 4,
      defaultMajorId: 'env_sci'),
  'ENVIR304': CampusCourseMetadata(
      id: 'ENVIR304',
      code: 'ENVIR 304',
      titleZh: '环境化学与毒理学',
      titleEn: 'Environmental Chemistry and Toxicology',
      credits: 4,
      workload: 5,
      defaultMajorId: 'env_sci'),
  'GLHLTH101': CampusCourseMetadata(
      id: 'GLHLTH101',
      code: 'GLHLTH 101',
      titleZh: '全球健康导论',
      titleEn: 'Introduction to Global Health',
      credits: 4,
      workload: 3,
      defaultMajorId: 'global_health'),
  'GLHLTH201': CampusCourseMetadata(
      id: 'GLHLTH201',
      code: 'GLHLTH 201',
      titleZh: '全球健康研究方法',
      titleEn: 'Research Methods in Global Health',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_health'),
  'GLHLTH202': CampusCourseMetadata(
      id: 'GLHLTH202',
      code: 'GLHLTH 202',
      titleZh: '流行病学',
      titleEn: 'Epidemiology',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_health'),
  'GLHLTH301': CampusCourseMetadata(
      id: 'GLHLTH301',
      code: 'GLHLTH 301',
      titleZh: '全球卫生政策',
      titleEn: 'Global Health Policy',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_health'),
  'GLHLTH302': CampusCourseMetadata(
      id: 'GLHLTH302',
      code: 'GLHLTH 302',
      titleZh: '健康系统与公平',
      titleEn: 'Health Systems and Equity',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_health'),
  'GLHLTH305': CampusCourseMetadata(
      id: 'GLHLTH305',
      code: 'GLHLTH 305',
      titleZh: '全球健康实践',
      titleEn: 'Global Health Practice',
      credits: 4,
      workload: 5,
      defaultMajorId: 'global_health'),
  'ENVIRON201': CampusCourseMetadata(
      id: 'ENVIRON201',
      code: 'ENVIRON 201',
      titleZh: '环境与健康',
      titleEn: 'Environment and Health',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_health'),
  'ETHICS201': CampusCourseMetadata(
      id: 'ETHICS201',
      code: 'ETHICS 201',
      titleZh: '健康与生命伦理',
      titleEn: 'Health and Bioethics',
      credits: 4,
      workload: 3,
      defaultMajorId: 'global_health'),
  'SOSC101': CampusCourseMetadata(
      id: 'SOSC101',
      code: 'SOSC 101',
      titleZh: '社会科学基础问题',
      titleEn: 'Foundational Questions in Social Science',
      credits: 4,
      workload: 3,
      defaultMajorId: 'behavioral'),
  'SOSC102': CampusCourseMetadata(
      id: 'SOSC102',
      code: 'SOSC 102',
      titleZh: '研究方法导论',
      titleEn: 'Introduction to Research Methods',
      credits: 4,
      workload: 3,
      defaultMajorId: 'behavioral'),
  'STATS101': CampusCourseMetadata(
      id: 'STATS101',
      code: 'STATS 101',
      titleZh: '应用统计方法导论',
      titleEn: 'Introduction to Applied Statistical Methods',
      credits: 4,
      workload: 4,
      defaultMajorId: 'behavioral'),
  'BEHAV101': CampusCourseMetadata(
      id: 'BEHAV101',
      code: 'BEHAV 101',
      titleZh: '行为科学导论',
      titleEn: 'Introduction to Behavioral Science',
      credits: 4,
      workload: 3,
      defaultMajorId: 'behavioral'),
  'BEHAV201': CampusCourseMetadata(
      id: 'BEHAV201',
      code: 'BEHAV 201',
      titleZh: '行为实验设计',
      titleEn: 'Experimental Design in Behavioral Science',
      credits: 4,
      workload: 4,
      defaultMajorId: 'behavioral'),
  'PSY101': CampusCourseMetadata(
      id: 'PSY101',
      code: 'PSY 101',
      titleZh: '心理学导论',
      titleEn: 'Introduction to Psychology',
      credits: 4,
      workload: 3,
      defaultMajorId: 'behavioral'),
  'PSY201': CampusCourseMetadata(
      id: 'PSY201',
      code: 'PSY 201',
      titleZh: '社会心理学',
      titleEn: 'Social Psychology',
      credits: 4,
      workload: 4,
      defaultMajorId: 'behavioral'),
  'NEURO101': CampusCourseMetadata(
      id: 'NEURO101',
      code: 'NEURO 101',
      titleZh: '神经科学导论',
      titleEn: 'Introduction to Neuroscience',
      credits: 4,
      workload: 4,
      defaultMajorId: 'behavioral'),
  'NEURO201': CampusCourseMetadata(
      id: 'NEURO201',
      code: 'NEURO 201',
      titleZh: '认知神经科学',
      titleEn: 'Cognitive Neuroscience',
      credits: 4,
      workload: 5,
      defaultMajorId: 'behavioral'),
  'ECON101': CampusCourseMetadata(
      id: 'ECON101',
      code: 'ECON 101',
      titleZh: '经济学原理',
      titleEn: 'Principles of Economics',
      credits: 4,
      workload: 3,
      defaultMajorId: 'econ_pe'),
  'ECON201': CampusCourseMetadata(
      id: 'ECON201',
      code: 'ECON 201',
      titleZh: '中级微观经济学 I',
      titleEn: 'Intermediate Microeconomics I',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'ECON202': CampusCourseMetadata(
      id: 'ECON202',
      code: 'ECON 202',
      titleZh: '中级宏观经济学',
      titleEn: 'Intermediate Macroeconomics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'ECON205': CampusCourseMetadata(
      id: 'ECON205',
      code: 'ECON 205',
      titleZh: '微观经济政策工具',
      titleEn: 'Microeconomic Policy Tools',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'ECON301': CampusCourseMetadata(
      id: 'ECON301',
      code: 'ECON 301',
      titleZh: '健康经济学',
      titleEn: 'Health Economics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'ECON302': CampusCourseMetadata(
      id: 'ECON302',
      code: 'ECON 302',
      titleZh: '环境经济学',
      titleEn: 'Environmental Economics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'ECON317': CampusCourseMetadata(
      id: 'ECON317',
      code: 'ECON 317',
      titleZh: '量化金融',
      titleEn: 'Quantitative Finance',
      credits: 4,
      workload: 5,
      defaultMajorId: 'econ_pe'),
  'PUBPOL101': CampusCourseMetadata(
      id: 'PUBPOL101',
      code: 'PUBPOL 101',
      titleZh: '公共政策导论',
      titleEn: 'Introduction to Public Policy',
      credits: 4,
      workload: 3,
      defaultMajorId: 'econ_pe'),
  'PUBPOL201': CampusCourseMetadata(
      id: 'PUBPOL201',
      code: 'PUBPOL 201',
      titleZh: '政策分析',
      titleEn: 'Policy Analysis',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'PUBPOL205': CampusCourseMetadata(
      id: 'PUBPOL205',
      code: 'PUBPOL 205',
      titleZh: '微观经济政策工具',
      titleEn: 'Microeconomic Policy Tools',
      credits: 4,
      workload: 4,
      defaultMajorId: 'inst_gov'),
  'PUBPOL301': CampusCourseMetadata(
      id: 'PUBPOL301',
      code: 'PUBPOL 301',
      titleZh: '全球公共政策',
      titleEn: 'Global Public Policy',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'PUBPOL303': CampusCourseMetadata(
      id: 'PUBPOL303',
      code: 'PUBPOL 303',
      titleZh: '作为价值冲突的政策选择',
      titleEn: 'Policy Choice as Value Conflict',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ppe'),
  'PPE101': CampusCourseMetadata(
      id: 'PPE101',
      code: 'PPE 101',
      titleZh: '哲学、政治与经济学导论',
      titleEn: 'Introduction to Philosophy, Politics, and Economics',
      credits: 4,
      workload: 3,
      defaultMajorId: 'ppe'),
  'PPE202': CampusCourseMetadata(
      id: 'PPE202',
      code: 'PPE 202',
      titleZh: '伦理、市场与政治',
      titleEn: 'Ethics, Markets, and Politics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ppe'),
  'PPE303': CampusCourseMetadata(
      id: 'PPE303',
      code: 'PPE 303',
      titleZh: '民主与贤能观念',
      titleEn: 'Conceptions of Democracy and Meritocracy',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ppe'),
  'POLECON201': CampusCourseMetadata(
      id: 'POLECON201',
      code: 'POLECON 201',
      titleZh: '国际政治经济学',
      titleEn: 'International Political Economy',
      credits: 4,
      workload: 4,
      defaultMajorId: 'econ_pe'),
  'HIST227': CampusCourseMetadata(
      id: 'HIST227',
      code: 'HIST 227',
      titleZh: '全球经济史',
      titleEn: 'The Global Economy in History',
      credits: 4,
      workload: 4,
      defaultMajorId: 'ppe'),
  'POLSCI101': CampusCourseMetadata(
      id: 'POLSCI101',
      code: 'POLSCI 101',
      titleZh: '政治学导论',
      titleEn: 'Introduction to Political Science',
      credits: 4,
      workload: 3,
      defaultMajorId: 'inst_gov'),
  'POLSCI201': CampusCourseMetadata(
      id: 'POLSCI201',
      code: 'POLSCI 201',
      titleZh: '比较政治制度',
      titleEn: 'Comparative Political Institutions',
      credits: 4,
      workload: 4,
      defaultMajorId: 'inst_gov'),
  'INSTGOV201': CampusCourseMetadata(
      id: 'INSTGOV201',
      code: 'INSTGOV 201',
      titleZh: '制度分析',
      titleEn: 'Institutional Analysis',
      credits: 4,
      workload: 4,
      defaultMajorId: 'inst_gov'),
  'INSTGOV301': CampusCourseMetadata(
      id: 'INSTGOV301',
      code: 'INSTGOV 301',
      titleZh: '治理与公共行动',
      titleEn: 'Governance and Public Action',
      credits: 4,
      workload: 4,
      defaultMajorId: 'inst_gov'),
  'CULANTH101': CampusCourseMetadata(
      id: 'CULANTH101',
      code: 'CULANTH 101',
      titleZh: '文化人类学导论',
      titleEn: 'Introduction to Cultural Anthropology',
      credits: 4,
      workload: 3,
      defaultMajorId: 'cultures_soc'),
  'CULANTH206': CampusCourseMetadata(
      id: 'CULANTH206',
      code: 'CULANTH 206',
      titleZh: '中国故事：地方文化与社区',
      titleEn: 'China Stories: Local Cultures and Communities',
      credits: 4,
      workload: 4,
      defaultMajorId: 'cultures_soc'),
  'SOCIOL101': CampusCourseMetadata(
      id: 'SOCIOL101',
      code: 'SOCIOL 101',
      titleZh: '社会学导论',
      titleEn: 'Introduction to Sociology',
      credits: 4,
      workload: 3,
      defaultMajorId: 'cultures_soc'),
  'SOCIOL201': CampusCourseMetadata(
      id: 'SOCIOL201',
      code: 'SOCIOL 201',
      titleZh: '社会分层与流动',
      titleEn: 'Social Stratification and Mobility',
      credits: 4,
      workload: 4,
      defaultMajorId: 'cultures_soc'),
  'CULSOC201': CampusCourseMetadata(
      id: 'CULSOC201',
      code: 'CULSOC 201',
      titleZh: '民族志方法',
      titleEn: 'Ethnographic Methods',
      credits: 4,
      workload: 4,
      defaultMajorId: 'cultures_soc'),
  'CULSOC301': CampusCourseMetadata(
      id: 'CULSOC301',
      code: 'CULSOC 301',
      titleZh: '文化、权力与社会变迁',
      titleEn: 'Culture, Power, and Social Change',
      credits: 4,
      workload: 4,
      defaultMajorId: 'cultures_soc'),
  'MEDIART101': CampusCourseMetadata(
      id: 'MEDIART101',
      code: 'MEDIART 101',
      titleZh: '艺术与媒体导论',
      titleEn: 'Introduction to Arts and Media',
      credits: 4,
      workload: 3,
      defaultMajorId: 'media_arts'),
  'MEDIART102': CampusCourseMetadata(
      id: 'MEDIART102',
      code: 'MEDIART 102',
      titleZh: '影像与声音基础',
      titleEn: 'Foundations of Image and Sound',
      credits: 4,
      workload: 4,
      defaultMajorId: 'media_arts'),
  'MEDIART201': CampusCourseMetadata(
      id: 'MEDIART201',
      code: 'MEDIART 201',
      titleZh: '媒体史与理论',
      titleEn: 'Media History and Theory',
      credits: 4,
      workload: 3,
      defaultMajorId: 'media_arts'),
  'MEDIART202': CampusCourseMetadata(
      id: 'MEDIART202',
      code: 'MEDIART 202',
      titleZh: '视觉叙事',
      titleEn: 'Visual Storytelling',
      credits: 4,
      workload: 4,
      defaultMajorId: 'media_arts'),
  'MEDIART206': CampusCourseMetadata(
      id: 'MEDIART206',
      code: 'MEDIART 206',
      titleZh: '计算机图形学',
      titleEn: 'Computer Graphics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'media_arts'),
  'MEDIART207': CampusCourseMetadata(
      id: 'MEDIART207',
      code: 'MEDIART 207',
      titleZh: '叙事结构导论',
      titleEn: 'Elements of Story',
      credits: 4,
      workload: 4,
      defaultMajorId: 'media_arts'),
  'MEDIART301': CampusCourseMetadata(
      id: 'MEDIART301',
      code: 'MEDIART 301',
      titleZh: '高级媒体实践',
      titleEn: 'Advanced Media Practice',
      credits: 4,
      workload: 5,
      defaultMajorId: 'media_arts'),
  'MEDIART302': CampusCourseMetadata(
      id: 'MEDIART302',
      code: 'MEDIART 302',
      titleZh: '当代纪录片',
      titleEn: 'Contemporary Documentary Film',
      credits: 4,
      workload: 4,
      defaultMajorId: 'media_arts'),
  'MEDIART305': CampusCourseMetadata(
      id: 'MEDIART305',
      code: 'MEDIART 305',
      titleZh: '交互媒体工作室',
      titleEn: 'Interactive Media Studio',
      credits: 4,
      workload: 5,
      defaultMajorId: 'media_arts'),
  'VMS201': CampusCourseMetadata(
      id: 'VMS201',
      code: 'VMS 201',
      titleZh: '视觉文化研究',
      titleEn: 'Visual Culture Studies',
      credits: 4,
      workload: 3,
      defaultMajorId: 'media_arts'),
  'ARHU101': CampusCourseMetadata(
      id: 'ARHU101',
      code: 'ARHU 101',
      titleZh: '阐释艺术：书面文本',
      titleEn: 'The Art of Interpretation: Written Texts',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'ARHU102': CampusCourseMetadata(
      id: 'ARHU102',
      code: 'ARHU 102',
      titleZh: '阐释艺术：图像与声音',
      titleEn: 'The Art of Interpretation: Images and Sound',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'HUM101': CampusCourseMetadata(
      id: 'HUM101',
      code: 'HUM 101',
      titleZh: '人文科学导论',
      titleEn: 'Introduction to the Humanities',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'LIT101': CampusCourseMetadata(
      id: 'LIT101',
      code: 'LIT 101',
      titleZh: '文学研究导论',
      titleEn: 'Introduction to Literary Studies',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'HIST101': CampusCourseMetadata(
      id: 'HIST101',
      code: 'HIST 101',
      titleZh: '世界史导论',
      titleEn: 'Introduction to World History',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'PHIL101': CampusCourseMetadata(
      id: 'PHIL101',
      code: 'PHIL 101',
      titleZh: '哲学导论',
      titleEn: 'Introduction to Philosophy',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'LIT208': CampusCourseMetadata(
      id: 'LIT208',
      code: 'LIT 208',
      titleZh: '从酷日本到韩流',
      titleEn: 'From Cool Japan to the Korean Wave',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'HIST201': CampusCourseMetadata(
      id: 'HIST201',
      code: 'HIST 201',
      titleZh: '历史研究方法',
      titleEn: 'Methods of Historical Research',
      credits: 4,
      workload: 4,
      defaultMajorId: 'humanities'),
  'RELIG101': CampusCourseMetadata(
      id: 'RELIG101',
      code: 'RELIG 101',
      titleZh: '宗教研究导论',
      titleEn: 'Introduction to Religious Studies',
      credits: 4,
      workload: 3,
      defaultMajorId: 'humanities'),
  'GCHINA108': CampusCourseMetadata(
      id: 'GCHINA108',
      code: 'GCHINA 108',
      titleZh: '从帝国到民族国家',
      titleEn: 'From Empire to Nation',
      credits: 4,
      workload: 3,
      defaultMajorId: 'global_china'),
  'GCHINA202': CampusCourseMetadata(
      id: 'GCHINA202',
      code: 'GCHINA 202',
      titleZh: '现代中国政治',
      titleEn: 'Modern Chinese Politics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_china'),
  'GCHINA203': CampusCourseMetadata(
      id: 'GCHINA203',
      code: 'GCHINA 203',
      titleZh: '视觉中国',
      titleEn: 'Visual China',
      credits: 4,
      workload: 3,
      defaultMajorId: 'global_china'),
  'GCHINA205': CampusCourseMetadata(
      id: 'GCHINA205',
      code: 'GCHINA 205',
      titleZh: '现代中国政治',
      titleEn: 'Modern Chinese Politics',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_china'),
  'GCHINA304': CampusCourseMetadata(
      id: 'GCHINA304',
      code: 'GCHINA 304',
      titleZh: '中美关系',
      titleEn: 'US/China Relations',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_china'),
  'GCHINA305': CampusCourseMetadata(
      id: 'GCHINA305',
      code: 'GCHINA 305',
      titleZh: '视觉中国',
      titleEn: 'Visual China',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_china'),
  'GCHINA306': CampusCourseMetadata(
      id: 'GCHINA306',
      code: 'GCHINA 306',
      titleZh: '权力的传统',
      titleEn: 'Traditions of Power',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_china'),
  'GCHINA390': CampusCourseMetadata(
      id: 'GCHINA390',
      code: 'GCHINA 390',
      titleZh: '中国艺术',
      titleEn: 'Arts of China',
      credits: 4,
      workload: 4,
      defaultMajorId: 'global_china'),
  'GCHINA490': CampusCourseMetadata(
      id: 'GCHINA490',
      code: 'GCHINA 490',
      titleZh: '中国经济转型',
      titleEn: 'China’s Economic Transition',
      credits: 4,
      workload: 5,
      defaultMajorId: 'global_china'),
};

MajorPack majorPack(String majorId) =>
    majorPacks[majorId] ?? majorPacks['amcs']!;

String majorDivision(String majorId) =>
    majorDivisionIds.entries
        .where((entry) => entry.value.contains(majorId))
        .map((entry) => entry.key)
        .firstOrNull ??
    'natural_applied';

String courseTitleZh(String id) => campusCourseCatalog[id]?.titleZh ?? id;

String courseTitleEn(String id) => campusCourseCatalog[id]?.titleEn ?? id;

double courseCredits(String id) => campusCourseCatalog[id]?.credits ?? 4;

String formatCourseCredits(num credits) => credits == credits.roundToDouble()
    ? credits.toInt().toString()
    : credits.toStringAsFixed(1);

int courseWorkload(String id) => campusCourseCatalog[id]?.workload ?? 3;

String courseCode(String id) => campusCourseCatalog[id]?.code ?? id;

Set<String> courseIdsForDivision(String divisionId) => {
      for (final majorId in majorDivisionIds[divisionId] ?? const <String>[])
        ...majorPack(majorId).coreCourseIds,
      for (final majorId in majorDivisionIds[divisionId] ?? const <String>[])
        ...majorPack(majorId).electiveCourseIds,
    };

bool courseMatchesQuery(String courseId, String query) {
  String normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('compsci', 'cs')
      .replaceAll(RegExp(r'[\s-]+'), '');

  final needle = normalize(query);
  if (needle.isEmpty) return true;
  return [
    courseId,
    courseCode(courseId),
    courseTitleZh(courseId),
    courseTitleEn(courseId),
  ].any((value) => normalize(value).contains(needle));
}

List<String> presetCourseIdsForMajor(
  String majorId, {
  required int sessionIndex,
  CampusRun? progress,
}) {
  if (majorId == 'undecided') return const [];
  final pack = majorPack(majorId);
  final gateRun = progress ?? (CampusRun.fresh(0)..majorId = majorId);
  final own =
      <String>{...pack.coreCourseIds, ...pack.electiveCourseIds}.toList();
  if (own.isEmpty) return const [];
  final offset = ((sessionIndex - 1) * 2) % own.length;
  final rotated = [...own.skip(offset), ...own.take(offset)];
  final limit = campusRoguelikeCreditLimit(sessionIndex);
  final selected = <String>[];
  var credits = 0.0;
  for (final courseId in [...rotated, ...sharedGeneralCourseIds]) {
    if (campusPassed(gateRun, courseId) ||
        campusGates(gateRun, courseId, selected).isNotEmpty) {
      continue;
    }
    final next = credits + courseCredits(courseId);
    if (!fitsCampusCourseLoad(
      [...selected, courseId],
      sessionIndex: sessionIndex,
    )) {
      continue;
    }
    selected.add(courseId);
    credits = next;
    if (credits == limit) break;
  }
  return List.unmodifiable(selected);
}

List<String> selectableCourseIdsForMajor(String majorId) {
  final own = majorPack(majorId);
  final result = <String>{
    ...own.coreCourseIds,
    ...own.electiveCourseIds,
    ...sharedGeneralCourseIds,
  };
  for (final pack in majorPacks.values) {
    if (pack.id == own.id) continue;
    result.addAll(pack.coreCourseIds);
    result.addAll(pack.electiveCourseIds);
  }
  return List.unmodifiable(result);
}

double selectedCourseCredits(Iterable<String> selectedIds) => selectedIds
    .toSet()
    .fold(0, (total, courseId) => total + courseCredits(courseId));

double campusRoguelikeCreditLimit(int sessionIndex) =>
    sessionIndex <= 1 ? 8 : 10;

// Session one allows a single four-credit course. Choosing another swaps
// only that slot, keeping any two-credit courses already picked.
Set<String> campusCoursesAfterTap(Set<String> selected, String id, int session) {
  if (selected.contains(id)) return {...selected}..remove(id);
  return {
    for (final old in selected)
      if (!(session == 1 && courseCredits(id) == 4 && courseCredits(old) == 4))
        old,
    id,
  };
}

bool fitsCampusCourseLoad(
  Iterable<String> ids, {
  required int sessionIndex,
  double? creditLimit,
}) {
  final courses = ids.toSet();
  return selectedCourseCredits(courses) <=
          (creditLimit ?? campusRoguelikeCreditLimit(sessionIndex)) &&
      (sessionIndex > 1 ||
          courses.where((id) => courseCredits(id) == 4).length <= 1);
}

bool isValidCourseSelection(
  String majorId,
  Iterable<String> selectedIds, {
  required int sessionIndex,
  CampusRun? progress,
}) {
  final listed = selectedIds.toList();
  final selected = listed.toSet();
  if (selected.isEmpty || selected.length != listed.length) return false;
  final available = selectableCourseIdsForMajor(majorId).toSet();
  final credits = selectedCourseCredits(selected);
  final gateRun = progress ?? (CampusRun.fresh(0)..majorId = majorId);
  return selected.every(available.contains) &&
      selected.every((courseId) => campusGates(
            gateRun,
            courseId,
            selected.where((other) => other != courseId),
          ).isEmpty) &&
      credits > 0 &&
      fitsCampusCourseLoad(selected, sessionIndex: sessionIndex);
}

int crossMajorCourseCount(String majorId, Iterable<String> selectedIds) {
  final own = majorPack(majorId);
  final ownCourses = {...own.coreCourseIds, ...own.electiveCourseIds};
  return selectedIds.toSet().where((courseId) {
    if (ownCourses.contains(courseId)) return false;
    if (sharedGeneralCourseIds.contains(courseId)) return false;
    return majorPacks.values.any((pack) =>
        pack.coreCourseIds.contains(courseId) ||
        pack.electiveCourseIds.contains(courseId));
  }).length;
}

Map<String, double> crossMajorEventWeightBonuses(
  String majorId,
  Iterable<String> selectedIds,
) {
  final own = majorPack(majorId);
  final ownCourses = {...own.coreCourseIds, ...own.electiveCourseIds};
  final bonuses = <String, double>{};
  for (final courseId in selectedIds.toSet()) {
    if (ownCourses.contains(courseId) ||
        sharedGeneralCourseIds.contains(courseId)) {
      continue;
    }
    for (final pack in majorPacks.values) {
      if (pack.id == own.id) continue;
      if (pack.coreCourseIds.contains(courseId) ||
          pack.electiveCourseIds.contains(courseId)) {
        bonuses.update(pack.id, (value) => value + 0.20, ifAbsent: () => 0.20);
        break;
      }
    }
  }
  return Map.unmodifiable(bonuses);
}

int fullStackGeneralistProgress(
  String majorId,
  Iterable<String> selectedIds,
) =>
    crossMajorCourseCount(majorId, selectedIds);

bool get amcsPackUsesExistingCatalog => majorPacks['amcs']!
    .coreCourseIds
    .every((courseId) => amcsCourses.containsKey(courseId));

bool get allMajorCoursesHaveMetadata =>
    majorPacks.values.every((pack) => {
          ...pack.coreCourseIds,
          ...pack.electiveCourseIds,
        }.every(campusCourseCatalog.containsKey)) &&
    sharedGeneralCourseIds.every(campusCourseCatalog.containsKey);
