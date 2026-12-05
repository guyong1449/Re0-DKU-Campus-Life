// Public AMCS major tables, checked 2026-12-04. Cross-listings share one seat.
typedef AmcsCourse = ({
  String codes,
  String title,
  int credits,
  String cs,
  String math
});

const amcsCourses = <String, AmcsCourse>{
  'MATH101': (
    codes: 'MATH 101',
    title: 'Introductory Calculus',
    credits: 4,
    cs: 'foundation',
    math: 'foundation'
  ),
  'MATH105': (
    codes: 'MATH 105',
    title: 'Calculus',
    credits: 4,
    cs: 'foundation',
    math: 'foundation'
  ),
  'BIOL110': (
    codes: 'BIOL 110',
    title: 'Integrated Science – Biology',
    credits: 4,
    cs: 'foundation',
    math: 'foundation'
  ),
  'CHEM110': (
    codes: 'CHEM 110',
    title: 'Integrated Science – Chemistry',
    credits: 4,
    cs: 'foundation',
    math: 'foundation'
  ),
  'PHYS121': (
    codes: 'PHYS 121',
    title: 'Integrated Science – Physics',
    credits: 4,
    cs: 'foundation',
    math: 'foundation'
  ),
  'IS205': (
    codes: 'INTGSCI 205',
    title: 'Scientific Methods and Communication',
    credits: 4,
    cs: 'foundation',
    math: 'foundation'
  ),
  'CS101': (
    codes: 'COMPSCI 101',
    title: 'Introduction to Computer Science',
    credits: 4,
    cs: 'interdisciplinary',
    math: 'interdisciplinary'
  ),
  'STAT102': (
    codes: 'STATS 102',
    title: 'Introduction to Data Science',
    credits: 4,
    cs: 'interdisciplinary',
    math: 'interdisciplinary'
  ),
  'MATH201': (
    codes: 'MATH 201',
    title: 'Multivariable Calculus',
    credits: 4,
    cs: 'interdisciplinary',
    math: 'interdisciplinary'
  ),
  'MATH202': (
    codes: 'MATH 202',
    title: 'Linear Algebra',
    credits: 4,
    cs: 'interdisciplinary',
    math: 'interdisciplinary'
  ),
  'MATH206': (
    codes: 'MATH 206',
    title: 'Probability and Statistics',
    credits: 4,
    cs: 'interdisciplinary',
    math: 'interdisciplinary'
  ),
  'MATH302': (
    codes: 'MATH 302',
    title: 'Numerical Analysis',
    credits: 4,
    cs: 'interdisciplinary',
    math: 'interdisciplinary'
  ),
  'CS201': (
    codes: 'COMPSCI 201',
    title: 'Introduction to Programming and Data Structures',
    credits: 4,
    cs: 'disciplinary',
    math: 'interdisciplinary'
  ),
  'CS203': (
    codes: 'COMPSCI 203',
    title: 'Discrete Math for Computer Science',
    credits: 4,
    cs: 'disciplinary',
    math: ''
  ),
  'CS205': (
    codes: 'COMPSCI 205',
    title: 'Computer Organization and Programming',
    credits: 4,
    cs: 'disciplinary',
    math: ''
  ),
  'CS308': (
    codes: 'COMPSCI 308',
    title: 'Design and Analysis of Algorithms',
    credits: 4,
    cs: 'disciplinary',
    math: ''
  ),
  'CS306': (
    codes: 'COMPSCI 306',
    title: 'Introduction to Operating Systems',
    credits: 4,
    cs: 'disciplinary',
    math: ''
  ),
  'CS310': (
    codes: 'COMPSCI 310',
    title: 'Introduction to Databases',
    credits: 4,
    cs: 'disciplinary',
    math: ''
  ),
  'CS311': (
    codes: 'COMPSCI 311',
    title: 'Computer Network Architecture',
    credits: 4,
    cs: 'disciplinary',
    math: ''
  ),
  'CS303': (
    codes: 'COMPSCI 303',
    title: 'Search Engines',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS401': (
    codes: 'COMPSCI 401',
    title: 'Cloud Computing',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS404': (
    codes: 'COMPSCI 404',
    title: 'Computer Architecture and Hardware Design',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS405': (
    codes: 'COMPSCI 405',
    title: 'Embedded Systems',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS208': (
    codes: 'COMPSCI 208 / MEDIART 206',
    title: 'Computer Graphics',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS307': (
    codes: 'COMPSCI 307',
    title: 'Software Design and Implementation',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS320': (
    codes: 'COMPSCI 320',
    title: 'Software Reliability',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS403': (
    codes: 'COMPSCI 403',
    title: 'Programming Languages and Compilers',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS406': (
    codes: 'COMPSCI 406',
    title: 'Logic and Formal Methods',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS204': (
    codes: 'COMPSCI 204',
    title: 'Introduction to Artificial Intelligence',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'CS309': (
    codes: 'COMPSCI 309',
    title: 'Elements of Machine Learning',
    credits: 4,
    cs: 'elective',
    math: ''
  ),
  'MATH405': (
    codes: 'MATH 405',
    title: 'Mathematics of Data Analysis and Machine Learning',
    credits: 4,
    cs: 'elective',
    math: 'disciplinary'
  ),
  'MATH203': (
    codes: 'MATH 203',
    title: 'Advanced Calculus',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH303': (
    codes: 'MATH 303',
    title: 'ODE and Dynamical Systems',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH307': (
    codes: 'MATH 307',
    title: 'Complex Analysis',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH308': (
    codes: 'MATH 308',
    title: 'Real Analysis',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH401': (
    codes: 'MATH 401',
    title: 'Abstract Algebra',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH409': (
    codes: 'MATH 409',
    title: 'Topology',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH403': (
    codes: 'MATH 403',
    title: 'Partial Differential Equations',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH406': (
    codes: 'MATH 406',
    title: 'Mathematical Modeling',
    credits: 4,
    cs: '',
    math: 'disciplinary'
  ),
  'MATH301': (
    codes: 'MATH 301',
    title: 'Advanced Introduction to Probability',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'STAT301': (
    codes: 'STATS 301',
    title: 'Statistics',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH306': (
    codes: 'MATH 306',
    title: 'Number Theory',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH408': (
    codes: 'MATH 408',
    title: 'Differential Geometry',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH412': (
    codes: 'MATH 412',
    title: 'Functional Analysis',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH450': (
    codes: 'MATH 450',
    title: 'Measure and Integration',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH317': (
    codes: 'MATH 317 / ECON 317',
    title: 'Quantitative Finance',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH404': (
    codes: 'MATH 404',
    title: 'Stochastic Modeling & Computing',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH407': (
    codes: 'MATH 407 / PHYS 407',
    title: 'General Relativity',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH411': (
    codes: 'MATH 411 / ECON 411',
    title: 'Stochastic Process for Finance',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH413': (
    codes: 'MATH 413 / COMPSCI 413',
    title: 'Scientific Computing',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
  'MATH414': (
    codes: 'MATH 414',
    title: 'Optimization and Control',
    credits: 4,
    cs: '',
    math: 'elective'
  ),
};

// Typical marks for routine coursework in Campus Life.
int campusBaselineMark(String id) => switch (id) {
      'CCORE101' || 'CS203' || 'CS308' => 85,
      'PHYS121' || 'CCORE201' || 'CS201' || 'CS309' || 'CS310' || 'CS311' => 89,
      'CS205' || 'CS306' => 95,
      'MATH101' => 99,
      'MATH105' => 92,
      _ when id.startsWith('MATH') ||
          (id.startsWith('CS') && (int.tryParse(id.substring(2)) ?? 0) >= 320) => 89,
      _ => 92,
    };

// Game workload ratings, independent of official course credit.
int campusWorkload(String id) {
  if (const {
    'MATH201',
    'CS201',
    'MATH302',
    'CS203',
    'CS308',
    'CS306',
    'MATH203',
    'MATH303',
    'MATH307',
    'MATH308',
    'MATH401',
    'MATH409',
    'MATH403',
    'MATH405',
    'SW1',
    'SW2',
    'CS204',
    'CS309',
    'CS403',
    'CS404',
    'CS405',
    'CS406',
    'MATH301',
    'MATH306',
    'MATH408',
    'MATH412',
    'MATH450',
    'MATH404',
    'MATH407',
    'MATH413',
    'MATH414'
  }.contains(id)) {
    return 3;
  }
  if (const {
    'MATH101',
    'PHYS121',
    'MATH202',
    'MATH206',
    'CS205',
    'CS310',
    'CS311',
    'MATH406',
    'CS307',
    'CS401',
    'CS320',
    'CS303',
    'STAT301',
    'MATH317',
    'MATH105',
    'CS208',
    'MATH411'
  }.contains(id)) {
    return 2;
  }
  return 1;
}
