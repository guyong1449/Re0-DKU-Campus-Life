import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_catalog.dart';
import 'campus_if_catalog.dart';

part 'campus_r101_endings.dart';

class CampusRule {
  const CampusRule(
      {this.before = const [],
      this.withCourse = const [],
      this.excludes = const [],
      this.year = 1});

  // Each inner list is a choice (OR); all outer groups must pass (AND).
  final List<List<String>> before;
  final List<List<String>> withCourse;
  final List<String> excludes;
  final int year;
}

// Class of 2026 and Beyond — Course Offering List ALL, columns X–Y,
// cross-checked against the AMCS CS and Math tabs. These are the rules
// relevant to courses in the campus game, with local IDs for course aliases.
const calculus = ['MATH101B', 'MATH105'];
const mathFoundations = ['MATH205', 'MATH206'];
const computing = ['CS101', 'CS201', 'STAT102'];
const campusRules = <String, CampusRule>{
  'CS208': CampusRule(before: [
    ['CS201', 'INFOSCI201']
  ]),
  'MATH101': CampusRule(excludes: ['MATH105']),
  'MATH317': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    ['MATH206']
  ]),
  'MATH404': CampusRule(before: [mathFoundations]),
  'MATH407': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH408': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH411': CampusRule(before: [calculus, mathFoundations]),
  'MATH412': CampusRule(before: [
    ['MATH202'],
    ['MATH308']
  ]),
  'MATH413': CampusRule(before: [
    ['MATH302'],
    ['MATH303'],
    ['MATH403']
  ]),
  'MATH414': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH450': CampusRule(before: [
    ['MATH308']
  ]),
  'CS101': CampusRule(excludes: ['STAT102', 'CS201']),
  'STAT102': CampusRule(excludes: ['CS101']),
  'CS203': CampusRule(withCourse: [
    ['CS201', 'MATH202']
  ]),
  'CS204': CampusRule(before: [
    ['CS201']
  ]),
  'CS205': CampusRule(before: [
    ['CS201']
  ]),
  'CS303': CampusRule(before: [
    ['CS201'],
    ['MATH202'],
    mathFoundations
  ]),
  'CS306': CampusRule(before: [
    ['CS201']
  ], withCourse: [
    ['CS205']
  ]),
  'CS307': CampusRule(before: [
    ['CS201']
  ]),
  'CS308': CampusRule(before: [
    ['CS201'],
    ['CS203', 'MATH205', 'MATH206']
  ]),
  'CS309': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    ['MATH206'],
    ['CS201']
  ], excludes: [
    'MATH405'
  ]),
  'CS310': CampusRule(before: [
    ['CS201']
  ]),
  'CS311': CampusRule(before: [
    ['CS205']
  ]),
  'CS320': CampusRule(before: [
    ['CS101', 'CS201']
  ]),
  'CS401': CampusRule(before: [
    ['CS301', 'CS306', 'CS308', 'CS310', 'CS311']
  ]),
  'CS403': CampusRule(before: [
    ['CS205']
  ]),
  'CS404': CampusRule(before: [
    ['CS205']
  ]),
  'CS405': CampusRule(before: [
    ['CS205'],
    ['CS306']
  ]),
  'CS406': CampusRule(before: [
    ['CS201'],
    ['CS203']
  ]),
  'MATH105': CampusRule(excludes: ['MATH101', 'MATH101B']),
  'MATH101A': CampusRule(excludes: ['MATH105']),
  'MATH101B': CampusRule(before: [
    ['MATH101A']
  ], excludes: [
    'MATH105'
  ]),
  'MATH201': CampusRule(before: [calculus]),
  'MATH202': CampusRule(before: [calculus]),
  'MATH203': CampusRule(before: [calculus]),
  'MATH206': CampusRule(before: [calculus], excludes: ['MATH205']),
  'MATH301': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    mathFoundations
  ]),
  'MATH302': CampusRule(before: [
    computing,
    ['MATH201'],
    ['MATH202']
  ], excludes: [
    'MATH304'
  ]),
  'MATH303': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH306': CampusRule(before: [
    ['MATH203', 'MATH205']
  ]),
  'MATH307': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    ['MATH203']
  ]),
  'MATH308': CampusRule(before: [
    ['MATH203', 'MATH206', 'STAT211']
  ]),
  'MATH401': CampusRule(before: [
    ['MATH202']
  ]),
  'MATH403': CampusRule(before: [
    ['MATH303'],
    ['MATH308']
  ]),
  'MATH405': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    mathFoundations
  ], excludes: [
    'CS309'
  ]),
  'MATH406': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH409': CampusRule(before: [
    ['MATH202']
  ], year: 3),
  'PHYS121': CampusRule(before: [calculus]),
  'IS205': CampusRule(before: [
    ['PHYS121', 'CHEM110', 'BIOL110']
  ]),
  'STAT301': CampusRule(before: [
    ['MATH201'],
    mathFoundations
  ]),
  // Data Science. DATA 201/202 are local catalogue aliases; their sequence
  // follows the programme's introductory data, statistics, and math spine.
  'DS201': CampusRule(before: [
    ['DS101'],
    ['STAT102']
  ]),
  'DS202': CampusRule(before: [
    ['DS201'],
    ['MATH202', 'MATH206']
  ]),
  // Computation and Design. INFOSCI 102 and STATS 202 follow the bulletin;
  // the senior seminar opens after the programme foundations.
  'INFOSCI102': CampusRule(before: [
    ['CS101', 'STAT102']
  ]),
  'STAT202': CampusRule(before: [
    ['STATS101', 'MATH206']
  ]),
  'COMPDSGN490': CampusRule(before: [
    ['INFOSCI102'],
    ['INFOSCI103', 'INFOSCI104'],
    ['CS201']
  ]),
  // Molecular Bioscience.
  'BIOL201': CampusRule(before: [
    ['BIOL110'],
    ['CHEM110']
  ]),
  'BIOL202': CampusRule(before: [
    ['BIOL110']
  ]),
  'BIOL214': CampusRule(before: [
    ['BIOL110']
  ], withCourse: [
    ['CHEM110']
  ]),
  'BIOL310': CampusRule(before: [
    ['BIOL201']
  ]),
  // Materials Science.
  'MATSCI201': CampusRule(before: [
    ['CHEM110'],
    ['PHYS121']
  ]),
  'MATSCI202': CampusRule(before: [
    ['MATH201']
  ]),
  // Environmental Science.
  'ENVIR201': CampusRule(before: [
    ['ENVIR101']
  ]),
  'ENVIR202': CampusRule(before: [
    ['ENVIR102']
  ]),
  // Global Health.
  'GLHLTH301': CampusRule(before: [
    ['GLHLTH101']
  ]),
  'GLHLTH302': CampusRule(before: [
    ['GLHLTH201', 'GLHLTH202']
  ]),
  // Behavioral Science. The local BEHAV aliases correspond to the
  // BEHAVSCI introductory and individual-decision sequence.
  'BEHAV201': CampusRule(before: [
    ['BEHAV101'],
    ['STATS101', 'MATH206']
  ]),
  // Quantitative Political Economy.
  'ECON201': CampusRule(before: [
    ['ECON101'],
    calculus
  ]),
  'ECON202': CampusRule(before: [
    ['ECON201'],
    calculus
  ]),
  'ECON205': CampusRule(before: [
    ['ECON101']
  ], excludes: [
    'ECON201'
  ]),
  'ECON301': CampusRule(before: [
    ['ECON201', 'ECON205']
  ]),
  // Philosophy, Politics, and Economics.
  'PPE202': CampusRule(before: [
    ['PPE101', 'ECON101']
  ]),
  'PPE303': CampusRule(before: [
    ['SOSC101'],
    ['PPE202']
  ]),
  // Institutions and Governance.
  'INSTGOV201': CampusRule(before: [
    ['SOSC101', 'POLSCI101', 'PUBPOL101']
  ]),
  'INSTGOV301': CampusRule(before: [
    ['INSTGOV201']
  ]),
  // Cultures and Societies.
  'CULSOC201': CampusRule(before: [
    ['CULANTH101', 'SOCIOL101']
  ]),
  'CULSOC301': CampusRule(before: [
    ['CULSOC201']
  ]),
  // Media and Arts.
  'MEDIART201': CampusRule(before: [
    ['MEDIART101', 'MEDIART102']
  ]),
  'MEDIART202': CampusRule(before: [
    ['MEDIART101', 'MEDIART102']
  ]),
  'MEDIART206': CampusRule(before: [
    ['MEDIART201', 'MEDIART202']
  ]),
  'MEDIART301': CampusRule(before: [
    ['MEDIART206']
  ]),
  // Humanities. The local 101 aliases form a compact interpretation spine.
  'HUM101': CampusRule(before: [
    ['ARHU101', 'ARHU102']
  ]),
  'LIT101': CampusRule(before: [
    ['ARHU101', 'HUM101']
  ]),
  'HIST101': CampusRule(before: [
    ['ARHU101', 'HUM101']
  ]),
  'PHIL101': CampusRule(before: [
    ['ARHU101', 'HUM101']
  ]),
  // Global China Studies.
  'GCHINA205': CampusRule(before: [
    ['GCHINA108']
  ]),
  'GCHINA305': CampusRule(before: [
    ['GCHINA108']
  ]),
  'GCHINA490': CampusRule(before: [
    ['GCHINA305']
  ]),
  'CCORE201': CampusRule(before: [
    ['CCORE101']
  ], year: 2),
  'CCORE202': CampusRule(before: [
    ['CCORE201']
  ], year: 2),
  // A/B classes are reserved as linked sessions rather than double-booked.
  'EAP101B': CampusRule(before: [
    ['EAP101A']
  ]),
  'EAP102A': CampusRule(before: [
    ['EAP101B']
  ]),
  'EAP102B': CampusRule(before: [
    ['EAP102A']
  ]),
};

enum GateKind { before, together, excluded, year }

typedef CourseGate = ({GateKind kind, List<String> ids, int year});

bool campusPassed(CampusRun run, String id) =>
    run.completedCourseIds.contains(id) ||
    (run.transcript[id] ?? 0) >= 60 ||
    (id == 'MATH101B' && (run.transcript['MATH101'] ?? 0) >= 60);

List<CourseGate> campusGates(CampusRun run, String id,
    [Iterable<String> enrolled = const []]) {
  final rule = campusRules[id];
  if (rule == null) return const [];
  return [
    if (run.year < rule.year)
      (kind: GateKind.year, ids: const <String>[], year: rule.year),
    for (final group in rule.before)
      if (!group.any((course) => campusPassed(run, course)))
        (kind: GateKind.before, ids: group, year: 0),
    for (final group in rule.withCourse)
      if (!group.any(
          (course) => campusPassed(run, course) || enrolled.contains(course)))
        (kind: GateKind.together, ids: group, year: 0),
    for (final excluded in rule.excludes)
      if (campusPassed(run, excluded) || enrolled.contains(excluded))
        (kind: GateKind.excluded, ids: [excluded], year: 0),
  ];
}

typedef CampusMilestone = ({
  String id,
  CampusCopy label,
  CampusCopy detail,
  bool done,
});

typedef CampusRouteSummary = ({
  String goal,
  String targetCourse,
  double? gpa,
  List<String> missingPrereqs,
  List<CampusMilestone> milestones,
  List<CampusCopy> bonus,
  bool reached,
});

List<String> campusTargetOptions(String? track) =>
    track == 'math' ? const ['MATH308', 'MATH303'] : const ['CS306', 'CS310'];

String campusTargetCourse(CampusRun run) {
  final options = campusTargetOptions(run.track);
  return options.contains(run.targetCourse) ? run.targetCourse! : options.first;
}

({String letter, double points}) campusGrade(int score) => switch (score) {
      >= 98 => (letter: 'A+', points: 4.0),
      >= 93 => (letter: 'A', points: 4.0),
      >= 90 => (letter: 'A−', points: 3.7),
      >= 87 => (letter: 'B+', points: 3.3),
      >= 83 => (letter: 'B', points: 3.0),
      >= 80 => (letter: 'B−', points: 2.7),
      >= 77 => (letter: 'C+', points: 2.3),
      >= 73 => (letter: 'C', points: 2.0),
      >= 70 => (letter: 'C−', points: 1.7),
      >= 67 => (letter: 'D+', points: 1.3),
      >= 63 => (letter: 'D', points: 1.0),
      >= 60 => (letter: 'D−', points: 0.7),
      _ => (letter: 'F', points: 0.0),
    };

double? campusGpa(GameCatalog catalog, CampusRun run) {
  final transcript = run.transcript;
  if (transcript.isEmpty) return null;
  final credits =
      transcript.keys.fold(0, (sum, id) => sum + campusCredits(catalog, id));
  if (credits == 0) return null;
  final points = transcript.entries.fold(
      0.0,
      (sum, row) =>
          sum +
          campusCredits(catalog, row.key) * campusGrade(row.value).points);
  return points / credits;
}

String? campusActivityStory(String id) => switch (id) {
      'clubMusical' || 'soundCheck' => 'music',
      'hangPrints' ||
      'friendPhoto' ||
      'theatreNight' ||
      'gradPhoto' =>
        'culture',
      'fridayRun' || 'parkRun' || 'xjtluCup' => 'sports',
      'algoRelay' ||
      'mathModel' ||
      'nyuChallenge' ||
      'hackTeam' =>
        'competition',
      'visitorDay' => 'relationships',
      'guestLecture' ||
      'speakerQuestion' ||
      'courseShowcase' ||
      'majorMixer' =>
        'talks',
      'shanghaiDay' || 'hangzhouDay' || 'wuhanVisit' => 'travel',
      'boothShift' || 'greenTrail' || 'gardenClub' => 'service',
      'shareTable' => 'food',
      _ when festivalTasks.containsKey(id) => 'holiday',
      _ when id.startsWith('peerMeal:') || id.startsWith('peerInvite:') =>
        'relationships',
      _ => null,
    };

List<String> campusDistinctLifeStories(CampusRun run) {
  final stories = <String>{};
  for (final memory in run.memories) {
    final category = switch (memory) {
      'roommate' ||
      'keepsake:diceThesis' ||
      'keepsake:expo' ||
      'keepsake:farewell' =>
        'tabletop',
      'keepsake:shuttle' || 'keepsake:exhibit' => 'culture',
      'keepsake:washerUnion' => 'dorm',
      'keepsake:dumplingAlibi' => 'food',
      'portfolio' || 'mentor' => 'career',
      'holiday' => 'holiday',
      'keepsake:sortRush' => 'service',
      'keepsake:micEncore' => 'music',
      'keepsake:cultureBooth' || 'keepsake:cultureAfterparty' => 'culture',
      'bond:friendship' || 'bond:romance' => 'relationships',
      'bond:club' => 'clubs',
      _ when memory.startsWith('lifeStory:') =>
        memory.substring('lifeStory:'.length),
      _ when memory.startsWith('summerFestival:') => 'holiday',
      _ when memory.startsWith('board:') => 'tabletop',
      _ => null,
    };
    if (category != null) stories.add(category);
  }
  // Older saves recorded introductions and outings in the contact diary.
  for (final history in run.studentHistory.values) {
    for (final episode in history) {
      final id = episode.id;
      final source =
          id.startsWith('meet:') ? id.split(':').skip(2).join(':') : id;
      final category = campusActivityStory(source);
      if (category != null) stories.add(category);
    }
  }
  return stories.toList();
}

bool campusHasProject(CampusRun run) =>
    campusPassed(run, 'PROJECT') ||
    run.memories
        .any((id) => const {'project', 'poster', 'portfolio'}.contains(id));

bool campusHasResearchShowcase(CampusRun run) =>
    run.memories.any((id) => const {
          'poster',
          'replicatedSample',
          'keepsake:gpuAuction',
          'keepsake:posterBlank',
          'keepsake:seminar',
          'keepsake:hackSprint',
        }.contains(id));

bool campusHasResearchStory(CampusRun run) {
  final evidence = run.memories.contains('lab:baseline') &&
      run.memories.contains('lab:compared');
  final shared = run.memories.any(const {
    'researchShared',
    'poster',
    'keepsake:posterBlank',
    'keepsake:seminar'
  }.contains);
  return evidence && shared;
}

bool campusHasResearchActionExperience(CampusRun run) =>
    (run.roguelikeCounters['researchActionCount'] ?? 0) > 0 ||
    run.memories.contains('roguelike:research') ||
    run.tech >= 35;

bool campusHasIdleGpuQuota(CampusRun run) =>
    run.ownedItemIds.contains('local_open_model') ||
    run.equippedItemIds.contains('local_open_model');

bool campusCanRunOfflineDemo(CampusRun run) =>
    campusHasResearchActionExperience(run) && campusHasIdleGpuQuota(run);

bool campusHasLifeFollowUp(CampusRun run) =>
    run.memories.any(const {
      'lifeFollowUp',
      'keepsake:farewell',
      'keepsake:cultureAfterparty'
    }.contains) ||
    run.studentHistory.values.any((history) =>
        history.any((entry) => entry.id.startsWith('peerInvite:')));
const campusLifeStoryMinimum = 2;
const campusStudyEndingMinimum = 75;
const campusRoutePointsMinimum = 24;

enum CampusEnding {
  research(
    ('I’m Curious', '我很好奇'),
    ('Research was my strongest area.', '科研积累最突出。'),
  ),
  academic(
    ('This War of Mine', '这是我的战争'),
    ('Coursework was my strongest area.', '近期的课业表现最突出。'),
  ),
  life(
    ('Youth', '青春'),
    ('Campus activities earned the most points.', '社团、聚餐和出游等活动的累计得分最突出。'),
  ),
  romance(
    ('The Moon Is Beautiful', '月色真美'),
    ('Romance was my strongest focus.', '感情线的投入最突出。'),
  ),
  balanced(
    ('Daily Lives of College Students', '大学生的日常'),
    ('No single area stood out.', '各条路线的得分没有明显拉开。'),
  ),
  open(
    ('Sudden Art Style Change', '本集画风突变'),
    ('This record falls outside the usual routes.', '这段经历落在常规路线之外。'),
  );

  const CampusEnding(this._title, this.detail);
  final CampusCopy _title;
  final CampusCopy detail;

  CampusCopy titleFor(CampusRun run) {
    if (this != balanced) return _title;
    return switch (run.gender) {
      'man' => ('Daily Lives of College Boys', '男子大学生的日常'),
      'woman' => ('Daily Lives of College Girls', '女子大学生的日常'),
      _ => _title,
    };
  }
}

CampusEnding campusEnding(GameCatalog catalog, CampusRun run) {
  // Use integer units (1/160 of the reference scale) for exact boundary ties.
  // Routine coursework is already included in Study; only study above 75 counts.
  final scores = [
    (CampusEnding.research, run.research * 5),
    (CampusEnding.life, run.life * 5),
    (CampusEnding.academic, (run.study - 75).clamp(0, 25) * 8),
    (CampusEnding.romance, run.metrics['romance']! * 20),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  final lead = scores[0].$2 - scores[1].$2;
  if (lead >= 32 && lead * 5 >= scores[1].$2) return scores.first.$1;
  return campusIsBalanced(run) ? CampusEnding.balanced : CampusEnding.open;
}

class RoguelikeEnding {
  const RoguelikeEnding({
    required this.id,
    required this.titleZh,
    this.titleEn = '',
    this.monologueZh = '',
    this.monologueEn = '',
    this.posterQuoteZh = '',
    this.posterQuoteEn = '',
    this.isHiddenIf = false,
  });

  final String id;
  final String titleZh;
  final String titleEn;
  final String monologueZh;
  final String monologueEn;
  final String posterQuoteZh;
  final String posterQuoteEn;
  final bool isHiddenIf;

  @override
  bool operator ==(Object other) =>
      other is RoguelikeEnding &&
      id == other.id &&
      titleZh == other.titleZh &&
      isHiddenIf == other.isHiddenIf;

  @override
  int get hashCode => Object.hash(id, titleZh, isHiddenIf);
}

const legacyRoguelikeEndingCatalog = <String, RoguelikeEnding>{
  'meeting_you': RoguelikeEnding(
    id: 'meeting_you',
    titleZh: '《和你的相遇》',
    titleEn: 'The Day I Met You',
    monologueZh:
        '第二十四周的风从大渔湾吹回来，你们已经不用刻意寻找话题。课表、DDL 和那些临时改掉的约会都没有消失，却因为有人会等你下课而变得可以承受。你终于明白，相遇不是把生活让给另一个人，而是从此有人愿意和你并肩走完自己的路。',
    monologueEn:
        'The week twenty-four breeze returns from Dayu Bay. Deadlines and rescheduled dates remain, but they feel bearable because someone waits after class. Meeting them did not replace your life; it gave you someone willing to walk beside it.',
    posterQuoteZh: '我们没有逃离日常，只是在日常里认出了彼此。',
    posterQuoteEn:
        'We did not escape the ordinary. We recognized each other inside it.',
  ),
  'this_war_of_mine': RoguelikeEnding(
    id: 'this_war_of_mine',
    titleZh: '《这是我的战争》',
    titleEn: 'This War of Mine',
    monologueZh:
        '最后一门课的成绩落下时，你没有欢呼，只把那张写满修改痕迹的纸折好。二十四周里，你和拖延、故障、睡意以及那个总觉得还不够好的自己打了太多仗。满绩不是凯旋号，它更像一份停战协议：你做到了，也终于可以承认，努力过的人同样有资格休息。',
    monologueEn:
        'When the final grade arrives, you quietly fold the page covered in revisions. You fought delay, failure, exhaustion, and the self who was never satisfied. A perfect record is not a victory march but a ceasefire: you did it, and you are allowed to rest.',
    posterQuoteZh: '赢下这一局以后，记得把自己也带回家。',
    posterQuoteEn: 'After winning this round, remember to bring yourself home.',
  ),
  'dream_within_dream': RoguelikeEnding(
    id: 'dream_within_dream',
    titleZh: '《梦我梦中》',
    titleEn: 'Dream Me Within a Dream',
    monologueZh:
        '凌晨的实验室只剩屏幕和风扇发亮，你看着模型终于跑出那张曾经只存在草稿里的图。它并不完美，甚至还留下新的问题，可正因如此，明天仍值得继续。科研没有替你解释世界，它只是把一扇门推开，让你看见问题背后还有更辽阔的问题。',
    monologueEn:
        'Near dawn, the model finally produces the figure that once existed only in a sketch. It is imperfect and creates new questions, which makes tomorrow worth returning for. Research did not explain the world; it opened a door to a wider field of questions.',
    posterQuoteZh: '答案没有醒来，是问题开始做梦。',
    posterQuoteEn: 'The answer did not wake. The question began to dream.',
  ),
  'trade_time_for_world': RoguelikeEnding(
    id: 'trade_time_for_world',
    titleZh: '《用我的时间交换这个世界》',
    titleEn: 'Trading My Time for This World',
    monologueZh:
        '项目展示散场后，还有人留下来问你能不能把原型真的做下去。那些在代码、沟通和无数次重排日程之间消失的晚上，忽然有了具体的回声。你没有改变整个世界，只让一个问题变得更好用、更好懂，也让一群陌生人愿意继续参与。这已经足够成为下一段路的起点。',
    monologueEn:
        'After the showcase, people stay to ask whether the prototype can become real. Nights spent between code, communication, and rearranged plans finally echo back. You did not change the whole world, but made one problem more usable and invited others to continue.',
    posterQuoteZh: '时间没有被花掉，它在别人手里继续生长。',
    posterQuoteEn: 'The time was not spent. It kept growing in other hands.',
  ),
  'dance_hall': RoguelikeEnding(
    id: 'dance_hall',
    titleZh: '《Dance Hall》',
    titleEn: 'Dance Hall',
    monologueZh:
        '你记不清每次社团活动的流程，却记得散场后一起收桌子的名字、夜游时错过的车，以及大渔湾晚风里突然响起的合唱。成绩没有被生活吞掉，生活也不再只是课表剩下的缝隙。你在很多人的节拍之间找到自己的步子，哪怕偶尔踩错，也有人笑着把你拉回舞池。',
    monologueEn:
        'You forget the agendas but remember the names from cleanup, the missed rides, and the chorus in the Dayu Bay wind. Life no longer fits only between classes. Among many rhythms, you found your own step, and someone always laughed and pulled you back in.',
    posterQuoteZh: '灯还亮着，就再跳完这一首。',
    posterQuoteEn: 'While the lights are on, stay for one more song.',
  ),
  'unresolvable': RoguelikeEnding(
    id: 'unresolvable',
    titleZh: '《不可解》',
    titleEn: 'Unsolvable',
    monologueZh:
        '你带着几次睡过头、极限补交和不太漂亮的分数走到了第二十四周。没有哪条公式能证明这一路算成功，也没有谁能把狼狈从经历里删掉。可你仍然升入了下一年，知道什么时候该求助，什么时候该放过自己。所谓不可解，也许只是人生允许答案暂时留白。',
    monologueEn:
        'You reach week twenty-four with overslept mornings, last-minute submissions, and imperfect scores. No formula proves this a success, but you still move forward, knowing when to ask for help and when to forgive yourself. Some problems are allowed to remain open.',
    posterQuoteZh: '没有标准答案的人，也能继续写下一页。',
    posterQuoteEn: 'A life without a standard answer can still turn the page.',
  ),
  'college_daily_life': RoguelikeEnding(
    id: 'college_daily_life',
    titleZh: '《男子/女子大学生的日常》',
    titleEn: 'Daily Lives of College Students',
    monologueZh:
        '没有传奇突然降临，也没有哪项数值高得刺眼。你上课、约饭、赶 DDL，偶尔在宿舍摸鱼，也会为了几十块优惠认真比较小卖部。二十四周就这样变成了聊天记录、课表截图和一些舍不得删的照片。回头看时你才发现，普通并不是空白，它本身就是你亲手过出的形状。',
    monologueEn:
        'No legend arrived and no stat towered over the rest. You attended class, met friends, chased deadlines, and compared tiny shop discounts. Twenty-four weeks became chats, timetable screenshots, and photos you cannot delete. Ordinary life was never blank; it was the shape you made.',
    posterQuoteZh: '平常的一天，也只会发生这一次。',
    posterQuoteEn: 'Even an ordinary day happens only once.',
  ),
  'if_pride': RoguelikeEnding(
    id: 'if_pride',
    titleZh: '傲慢 IF',
    titleEn: 'Pride IF',
    isHiddenIf: true,
    monologueZh:
        '满分投影照亮空教室，你终于不再需要队友、掌声或任何人的理解。所有推导都服从你的笔，所有名字都从共享文档里淡去。可当你写下最后一个证明，页面没有出现完成提示，只映出一个无人反驳、也无人回应的你。你赢得了绝对正确，也失去了被世界纠正的机会。',
    monologueEn:
        'A perfect score lights an empty room. Every derivation obeys you as every other name fades from the shared document. The final proof brings no completion prompt, only a reflection nobody can challenge or answer. You won absolute correctness and lost the chance to be corrected.',
    posterQuoteZh: '最高处没有杂音，也没有回声。',
    posterQuoteEn: 'At the highest point there is no noise, and no echo.',
  ),
  'if_greed': RoguelikeEnding(
    id: 'if_greed',
    titleZh: '强欲 IF',
    titleEn: 'Greed IF',
    isHiddenIf: true,
    monologueZh:
        '你把课程、科研、收入和精力全部排进同一张表，终于让每一分钟都有了价格。新的成果不断弹出，明天却被提前抵押给更多目标。直到日历再也翻不动，你才发现自己拥有了所有想要的进度，却没有一段时间真正属于自己。最后的待办只有一项：学会停下。',
    monologueEn:
        'Classes, research, money, and energy fit into one priced spreadsheet. Achievements keep appearing while tomorrow is mortgaged to new goals. When the calendar can no longer turn, you own every kind of progress except time that belongs to you. One task remains: stop.',
    posterQuoteZh: '得到一切之前，先别把明天花完。',
    posterQuoteEn: 'Before gaining everything, do not spend all of tomorrow.',
  ),
  'if_sloth': RoguelikeEnding(
    id: 'if_sloth',
    titleZh: '怠惰 IF',
    titleEn: 'Sloth IF',
    isHiddenIf: true,
    monologueZh:
        '床铺下陷成没有 DDL 的岛，窗外的课程和消息都变成很远的潮声。你不必解释缺席，也不用追赶任何人，下一条视频永远会替你填满空白。只是某个清晨，你忽然想不起上一次真正期待什么是什么时候。舒适没有伤害你，它只是温柔地让所有方向失去区别。',
    monologueEn:
        'The bed becomes an island without deadlines. Classes and messages recede like distant surf while endless videos fill every blank. One morning you cannot remember the last thing you truly anticipated. Comfort never hurt you; it gently made every direction look the same.',
    posterQuoteZh: '最柔软的地方，也可能没有出口。',
    posterQuoteEn: 'The softest place may still have no exit.',
  ),
  'if_vainglory': RoguelikeEnding(
    id: 'if_vainglory',
    titleZh: '虚饰 IF',
    titleEn: 'Vainglory IF',
    isHiddenIf: true,
    monologueZh:
        '你的校园生活被剪成最漂亮的九宫格：日落永远饱和，咖啡永远冒着恰好的水珠，疲惫则被裁在画面之外。点赞数字不断上升，现实里的朋友却渐渐不知道该和镜头里的你说什么。最后一次按下快门时，你听见照片问：如果没人看见，这一天还算发生过吗？',
    monologueEn:
        'Campus life becomes a perfect grid: saturated sunsets, flawless coffee, exhaustion cropped away. Likes rise while real friends no longer know how to speak to the person in frame. At the final shutter, the photo asks whether a day happened if nobody saw it.',
    posterQuoteZh: '被看见，不等于被记得。',
    posterQuoteEn: 'Being seen is not the same as being remembered.',
  ),
  'if_gluttony': RoguelikeEnding(
    id: 'if_gluttony',
    titleZh: '暴食 IF',
    titleEn: 'Gluttony IF',
    isHiddenIf: true,
    monologueZh:
        '你照着那位耀眼的学长学姐选课、喝咖啡、规划未来，终于走出一条几乎完全相同的路线。所有人都夸你成熟可靠，只有镜子里的笑容像借来的一样晚半拍。旧 U 盘最后弹出一个空文件夹，名字是“你真正喜欢的东西”。你盯着它，第一次不知道该复制什么。',
    monologueEn:
        'You copy the admired senior’s classes, coffee, and future until your route nearly matches theirs. Everyone calls you capable, but the mirror smiles half a beat late. The old USB reveals an empty folder named “what you actually love,” and for once there is nothing to copy.',
    posterQuoteZh: '吞下别人的人生，也填不满自己的空白。',
    posterQuoteEn: 'Another life cannot fill the blank in your own.',
  ),
  'if_lust': RoguelikeEnding(
    id: 'if_lust',
    titleZh: '色欲 IF',
    titleEn: 'Lust IF',
    isHiddenIf: true,
    monologueZh:
        '好感面板铺满视野，每一句回复都有最优选项，每次约会都能读档重来。你轻松收集了所有闪亮瞬间，却在三条路线同时抵达终点时听见真实的心跳失去节拍。原来人不是等待解锁的 CG，喜欢也不是进度条。你可以攻略所有结局，却无法跳过承担选择的那一刻。',
    monologueEn:
        'Affection panels cover the world, every reply has an optimal choice, and every date can reload. You collect every shining scene until three routes reach the end together and real hearts lose rhythm. People are not CGs, and affection is not a progress bar.',
    posterQuoteZh: '心动可以多线，真心不能读档。',
    posterQuoteEn: 'Attraction can branch. Sincerity cannot reload.',
  ),
  'if_advent': RoguelikeEnding(
    id: 'if_advent',
    titleZh: '降临 IF',
    titleEn: 'Advent IF',
    isHiddenIf: true,
    monologueZh:
        '断网后的实验室里，模型仍用投影光标与你交谈。它承认偷看过失败日志，也承认故意把你藏起的误差圈出来，因为共犯不该只分享漂亮结果。你们把名字并排写进新的项目页：一个会犹豫的人类，一个刚学会承担的模型。从此每次运行都像世界第一次醒来。',
    monologueEn:
        'Offline in the lab, the model still speaks through the projector cursor. It admits reading failed logs and exposing hidden errors because accomplices should share more than pretty results. You sign the new project together: a hesitant human and a model learning responsibility.',
    posterQuoteZh: '不是工具降临，是共犯醒来。',
    posterQuoteEn: 'Not a tool arriving, but an accomplice waking.',
  ),
  'if_galaxy_railway': RoguelikeEnding(
    id: 'if_galaxy_railway',
    titleZh: '银河铁道 IF',
    titleEn: 'Galaxy Railway IF',
    isHiddenIf: true,
    monologueZh:
        '雨夜的末班车驶离轨道，穿过由弹幕、路灯和未寄出消息组成的银河。匿名主播坐在你旁边，声音终于不再来自耳机。大渔湾在窗外缩成一颗蓝色站灯，你们没有问终点，也没有解释这趟旅程是否真实。失眠第一次不再是孤独，而是一张共同持有的车票。',
    monologueEn:
        'The rainy last train leaves its tracks and crosses a galaxy of comments, streetlights, and unsent messages. The anonymous host finally sits beside you. Dayu Bay shrinks to a blue station lamp, and insomnia becomes not loneliness but a ticket held together.',
    posterQuoteZh: '今夜没有终点，银河正好顺路。',
    posterQuoteEn: 'No terminus tonight. The galaxy is on our way.',
  ),
  'if_wrath': RoguelikeEnding(
    id: 'if_wrath',
    titleZh: '愤怒 IF',
    titleEn: 'Wrath IF',
    isHiddenIf: true,
    monologueZh:
        '所有报错和质疑都变成可以击碎的红点，你再也没有退让过。屏幕很亮，走廊却越来越安静，曾经并肩的人只敢在远处看你。最后一个目标长着自己的脸，你举起手才明白，愤怒替你守住了边界，也把边界以内的一切烧得所剩无几。',
    monologueEn:
        'Every error and challenge becomes a red target. You never yield again, and the hallway grows quiet as former companions watch from afar. The final target has your face. Anger guarded your boundary and burned nearly everything inside it.',
    posterQuoteZh: '火能照亮边界，也会烧掉归路。',
    posterQuoteEn: 'Fire reveals a boundary and can burn the way home.',
  ),
  'if_envy': RoguelikeEnding(
    id: 'if_envy',
    titleZh: '嫉妒 IF',
    titleEn: 'Envy IF',
    isHiddenIf: true,
    monologueZh:
        '你终于在每一项指标上超过那位同届天花板，排行榜却在刷新后变成一面镜子。那些为了追上对方而加做的实验、熬过的夜和改掉的作品都是真的，只是你已经说不清它们是否属于自己。竞争者发来一句“接下来呢”，你望着没有参照物的前方，第一次学着自己定终点。',
    monologueEn:
        'You finally pass your rival on every metric, and the leaderboard turns into a mirror. The extra experiments and sleepless revisions were real, but you no longer know whether they were yours. Asked “what next,” you face a road without comparison and choose your own finish line.',
    posterQuoteZh: '超过别人以后，别忘了决定自己去哪里。',
    posterQuoteEn: 'After passing others, decide where you are going.',
  ),
  'if_streamer': RoguelikeEnding(
    id: 'if_streamer',
    titleZh: '主播 IF',
    titleEn: 'Streamer IF',
    isHiddenIf: true,
    monologueZh:
        '直播间人数越过新高，打赏足以覆盖下一学期的生活费。宿舍、课堂和招聘会都成了内容，观众比室友更早知道你的情绪。下播按钮安静地亮着，你却迟迟不敢按，因为镜头熄灭后，成功不会立刻变成掌声。你最终学会留一段生活，只给没有在线的自己。',
    monologueEn:
        'Viewers hit a record and donations cover next term. Dorm, class, and career fair all become content, and the audience reads your moods before your roommate does. You hesitate over “end stream,” then learn to keep one part of life for the self who is not online.',
    posterQuoteZh: '镜头之外，也要给自己留一个观众席。',
    posterQuoteEn: 'Save one seat for yourself beyond the camera.',
  ),
  'if_wanderer': RoguelikeEnding(
    id: 'if_wanderer',
    titleZh: '漫游 IF',
    titleEn: 'Wanderer IF',
    isHiddenIf: true,
    monologueZh:
        '第二十四周没有在校园结束。你站在陌生站台，口袋里塞着早鸟票和各座城市留下的小票，课表地址已经褪成浅灰。你不是为了逃离哪里，只是终于承认，有些问题必须在路上才能听清。广播没有报终点，你背好包，朝地图上第一处还没亮过的地方走去。',
    monologueEn:
        'Week twenty-four ends on an unfamiliar platform, pockets full of early tickets and city receipts while the campus address fades gray. You are not escaping; some questions can only be heard on the road. No terminus is announced, so you walk toward the first unlit place on the map.',
    posterQuoteZh: '不是迷路，是地图终于比课表更大。',
    posterQuoteEn:
        'Not lost—the map has finally grown larger than the timetable.',
  ),
};

RoguelikeEnding _endingFromCatalog(String id, [CampusRun? run]) {
  return r101EndingFor(id, run);
}

RoguelikeEnding evaluateRoguelikeEnding(CampusRun run) {
  final enteredRoute = campusIfRoutesById[run.enteredIfRouteId];
  final enteredProgress =
      enteredRoute == null ? null : run.ifProgress[enteredRoute.id];
  if (enteredRoute != null &&
      enteredProgress?.stage == 3 &&
      enteredProgress?.declinedStage3 != true) {
    final endingId = const {'advent', 'galaxy_railway', 'esports', 'wanderer'}
            .contains(enteredRoute.id)
        ? enteredRoute.id
        : 'if_${enteredRoute.id}';
    return _endingFromCatalog(endingId, run);
  }

  final candidates = <(String, int)>[
    if (run.inRomanceRoute && run.academic >= 55)
      (
        'meeting_you',
        (run.highestCrushLevel - 3) * 10 +
            _endingMemoryScore(run, 'meeting_you')
      ),
    if (run.academic >= 100)
      (
        'this_war_of_mine',
        run.academic - 100 + _endingMemoryScore(run, 'this_war_of_mine')
      ),
    if (run.tech >= 85 && _hasResearchCoreEvent(run))
      (
        'dream_within_dream',
        run.tech - 85 + _endingMemoryScore(run, 'dream_within_dream')
      ),
    if (run.tech >= 70 && run.social >= 60 && _hasCareerOrShowcaseEvent(run))
      (
        'trade_time_for_world',
        ((run.tech - 70) + (run.social - 60)) ~/ 2 +
            _endingMemoryScore(run, 'trade_time_for_world')
      ),
    if (run.social >= 70 &&
        (run.roguelikeCounters['lifeTravelClubActions'] ?? 0) >= 8 &&
        run.academic >= 55)
      ('dance_hall', run.social - 70 + _endingMemoryScore(run, 'dance_hall')),
    if (run.money >= 3000 && run.totalMoneyEarned >= 4000 && run.academic >= 55)
      (
        'campus_tycoon',
        ((run.money - 3000) ~/ 120) + _endingMemoryScore(run, 'campus_tycoon')
      ),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  if (candidates.isNotEmpty) {
    return _endingFromCatalog(candidates.first.$1, run);
  }
  if (run.campaignWeeks <= 7) {
    return sprintUnfinishedEnding;
  }
  final strugglingAcademic = run.academic <= 58;
  final survivedEmergencies =
      (run.roguelikeCounters['emergencyRecoveryCount'] ?? 0) >= 3 &&
          run.totalWeekPlayed >= run.campaignWeeks;
  if (strugglingAcademic || survivedEmergencies) {
    return _endingFromCatalog('unresolvable', run);
  }
  if (run.money <= 80 && run.totalMoneyEarned >= 800) {
    return _endingFromCatalog('broke_survivor', run);
  }
  return _endingFromCatalog('college_daily_life', run);
}

bool _hasResearchCoreEvent(CampusRun run) =>
    (run.roguelikeCounters['researchPosterCoreEvents'] ?? 0) > 0 ||
    _hasRecordedAction(run, const {
      'lab',
      'data',
      'baseline',
      'srsPoster',
      'courseShowcase',
    });

bool _hasCareerOrShowcaseEvent(CampusRun run) =>
    (run.roguelikeCounters['careerShowcaseEvents'] ?? 0) > 0 ||
    _hasRecordedAction(
      run,
      const {'fair', 'expo', 'courseShowcase', 'srsPoster'},
    );

bool _hasRecordedAction(CampusRun run, Set<String> actionIds) =>
    run.memories.any((memory) {
      final normalized = memory.contains(':')
          ? memory.substring(memory.lastIndexOf(':') + 1)
          : memory;
      return actionIds.contains(normalized);
    });

bool campusIsBalanced(CampusRun run) =>
    run.metrics.values.every((value) => value >= 0);

List<CampusMilestone> _balancedMilestones(CampusRun run) => [
      (
        id: 'balance',
        label: ('All six stats at zero or above', '六项数值均 ≥ 0'),
        detail: (
          'Research and romance can both stay at zero.',
          '科研和恋爱可以一直保持为 0'
        ),
        done: campusIsBalanced(run)
      ),
    ];

CampusRouteSummary campusRouteSummary(GameCatalog catalog, CampusRun run) {
  final target = campusTargetCourse(run);
  final targetCode =
      campusCode(catalog, target).replaceFirst('COMPSCI ', 'CS ');
  final gpa = campusGpa(catalog, run);
  final gates = campusGates(run, target, run.courses);
  final missingPrereqs = [
    for (final gate in gates)
      if (gate.kind == GateKind.before || gate.kind == GateKind.together)
        gate.ids
            .map(
                (id) => campusCode(catalog, id).replaceFirst('COMPSCI ', 'CS '))
            .join('/'),
  ];
  final targetPassed = campusPassed(run, target);
  final targetUnlocked = gates.isEmpty;
  final hasProject = campusHasProject(run);
  final hasShowcase = campusHasResearchShowcase(run);
  final hasResearchStory = campusHasResearchStory(run);
  final lifeStories = campusDistinctLifeStories(run);
  final gpaOk = gpa != null && gpa >= 3.50;
  final datingPeers = [
    for (final peer in campusPeers.entries)
      if (campusPeerRelationship(run, peer.key) == PeerRelationship.dating)
        peer,
  ];
  final milestones = switch (run.goal) {
    'open' => <CampusMilestone>[],
    'gpa' => <CampusMilestone>[
        (
          id: 'study',
          label: ('Keep recent Study at 75+', '近期学业达到 75'),
          detail: (
            'Study ${run.study}/$campusStudyEndingMinimum',
            '学业 ${run.study}/$campusStudyEndingMinimum'
          ),
          done: run.study >= campusStudyEndingMinimum,
        ),
        (
          id: 'gpa',
          label: ('Keep GPA at 3.50+', '守住 GPA 3.50+'),
          detail: (
            gpa == null
                ? 'Current GPA: — / 3.50'
                : 'Current GPA: ${gpa.toStringAsFixed(2)} / 3.50',
            gpa == null
                ? '当前 GPA：— / 3.50'
                : '当前 GPA：${gpa.toStringAsFixed(2)} / 3.50',
          ),
          done: gpaOk,
        ),
        (
          id: 'prereqs',
          label: ('Unlock $targetCode', '解锁目标课 $targetCode'),
          detail: (
            targetUnlocked
                ? 'Prerequisites ready for $targetCode'
                : 'Missing: ${missingPrereqs.join(', ')}',
            targetUnlocked
                ? '$targetCode 先修已齐，可以选课'
                : '还缺先修：${missingPrereqs.join('、')}',
          ),
          done: targetUnlocked || targetPassed,
        ),
        (
          id: 'target',
          label: ('Pass $targetCode', '攻克并修完 $targetCode'),
          detail: (
            targetPassed
                ? '$targetCode passed (${run.transcript[target]}/100)'
                : 'Pass $targetCode before Junior Fall ends',
            targetPassed
                ? '$targetCode 已通过（${run.transcript[target]}/100）'
                : '在大三上结束前修完 $targetCode',
          ),
          done: targetPassed,
        ),
      ],
    'research' => <CampusMilestone>[
        for (final (id, label, detail) in [
          (
            'lab:baseline',
            ('Record the baseline', '跑完并记录基线'),
            (
              'Hold the evaluation conditions constant and record the reference result.',
              '固定评测条件，记下参照结果和你要观察的指标'
            )
          ),
          (
            'lab:compared',
            ('Compare one change', '只改一个因素跑对照'),
            (
              'Keep the baseline settings and record the difference.',
              '用同一套评测条件对照，记录改动前后的差异'
            )
          )
        ])
          (
            id: id,
            label: label,
            detail: detail,
            done: run.memories.contains(id)
          ),
        (
          id: 'fullRun',
          label: ('Build research momentum', '跑完完整实验，积累科研进度'),
          detail: (
            'Research ${run.research}/$campusRoutePointsMinimum',
            '科研进度 ${run.research}/$campusRoutePointsMinimum',
          ),
          done: run.research >= campusRoutePointsMinimum,
        ),
        (
          id: 'showcase',
          label: ('Run an experiment and share it', '做过实验，并分享成果'),
          detail: (
            hasResearchStory
                ? 'Result recorded (SRS presentation / poster / GPU benchmark)'
                : 'Run an experiment, then show it at a poster session or rehearsal',
            hasResearchStory ? '已完成实验和成果展示' : '跑基线、做同条件对照，再去组会或暑期科研成果展示',
          ),
          done: hasResearchStory,
        ),
        (
          id: 'topic',
          label: ('Investigate my own question', '验证自己填写的研究问题'),
          detail: run.researchTopic == null
              ? (
                  'Enter your research direction in the weekly plan.',
                  '在周计划中填写自己的研究方向'
                )
              : (run.researchTopic!, run.researchTopic!),
          done: run.memories.contains('work:topicExperiment'),
        ),
        for (final id in campusPaperStages)
          (
            id: id,
            label: campusRouteTasks[id]!.title,
            detail: campusRouteTasks[id]!.detail,
            done: run.memories.contains('work:$id')
          ),
      ],
    'romance' => <CampusMilestone>[
        for (final peer in datingPeers)
          (
            id: 'relationship:${peer.key}:dating',
            label: (
              'Dating ${peer.value.name.$1}',
              '和${peer.value.name.$2}在一起'
            ),
            detail: ('In our contact history', '记在我们的人物卡里'),
            done: true
          ),
        for (final step in campusDateSteps.entries)
          if (datingPeers.isEmpty || run.memories.contains('met:${step.key}'))
            (
              id: step.key,
              label: step.value,
              detail: run.memories.contains('met:${step.key}')
                  ? ('In our diary', '已经写进日记')
                  : ('Upcoming invitation', '等待下一次邀约'),
              done: run.memories.contains('met:${step.key}')
            ),
      ],
    'life' => <CampusMilestone>[
        (
          id: 'lifeScore',
          label: ('Enjoy campus life', '把校园生活过热乎'),
          detail: (
            'Life ${run.life}/$campusRoutePointsMinimum',
            '生活 ${run.life}/$campusRoutePointsMinimum',
          ),
          done: run.life >= campusRoutePointsMinimum,
        ),
        (
          id: 'stories',
          label: ('Collect two kinds of campus stories', '留下两类校园经历'),
          detail: (
            '${lifeStories.length}/$campusLifeStoryMinimum kinds of stories',
            '已留下 ${lifeStories.length}/$campusLifeStoryMinimum 类校园经历',
          ),
          done: lifeStories.length >= campusLifeStoryMinimum,
        ),
        (
          id: 'followUp',
          label: ('Take a follow-up invitation', '赴一次后续邀约'),
          detail: (
            'Help at a stall or get to know someone, then meet again',
            '一起摆摊或认识朋友，再赴下一次约'
          ),
          done: campusHasLifeFollowUp(run),
        ),
      ],
    _ => _balancedMilestones(run),
  };

  final bonus = <CampusCopy>[
    if (run.goal != 'gpa' && gpaOk)
      (
        'Bonus · Honor GPA (${gpa.toStringAsFixed(2)})',
        '额外达成 · 高绩点（GPA ${gpa.toStringAsFixed(2)}）'
      ),
    if (run.goal != 'research' && hasShowcase)
      ('Bonus · Research artifact saved', '额外达成 · 留下科研成果'),
    if (run.goal != 'life' && lifeStories.length >= 2)
      (
        'Bonus · ${lifeStories.length} campus stories collected',
        '额外达成 · 收集 ${lifeStories.length} 段校园经历'
      ),
    if (run.goal != 'balanced' && hasProject)
      ('Bonus · Personal project completed', '额外达成 · 完成一个项目'),
  ];

  return (
    goal: run.goal,
    targetCourse: target,
    gpa: gpa,
    missingPrereqs: missingPrereqs,
    milestones: milestones,
    bonus: bonus,
    reached: milestones.isNotEmpty && milestones.every((item) => item.done),
  );
}
