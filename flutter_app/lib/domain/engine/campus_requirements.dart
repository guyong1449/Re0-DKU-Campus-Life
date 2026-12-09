import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_catalog.dart';
import 'campus_balance_config.dart';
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
    if (run.hasCustomPronoun ||
        run.pronouns == 'he' ||
        run.pronouns == 'she' ||
        run.gender == 'man' ||
        run.gender == 'woman') {
      return collegeDailyLifeTitleFor(run);
    }
    return _title;
  }
}

CampusCopy collegeDailyLifeTitleFor(CampusRun run) {
  if (run.hasCustomPronoun) {
    final custom = run.pronouns.trim();
    final needsSpace = RegExp(r'[A-Za-z0-9]$').hasMatch(custom);
    final zh = needsSpace ? '$custom 大学生的日常' : '$custom大学生的日常';
    return ('Daily Lives of College $custom', zh);
  }
  if (run.pronouns == 'he') {
    return ('Daily Lives of College Boys', '男子大学生的日常');
  }
  if (run.pronouns == 'she') {
    return ('Daily Lives of College Girls', '女子大学生的日常');
  }
  return switch (run.gender) {
    'man' => ('Daily Lives of College Boys', '男子大学生的日常'),
    'woman' => ('Daily Lives of College Girls', '女子大学生的日常'),
    _ => ('Daily Lives of College Students', '男子/女子大学生的日常'),
  };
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
    this.posterQuoteSourceZh = '',
    this.posterQuoteSourceEn = '',
    this.isHiddenIf = false,
  });

  final String id;
  final String titleZh;
  final String titleEn;
  final String monologueZh;
  final String monologueEn;
  final String posterQuoteZh;
  final String posterQuoteEn;
  final String posterQuoteSourceZh;
  final String posterQuoteSourceEn;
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

RoguelikeEnding _endingFromCatalog(String id, [CampusRun? run]) {
  return r101EndingFor(id, run);
}

class CompositeEndingReport {
  const CompositeEndingReport({
    required this.primaryEnding,
    required this.eligibleMainEndings,
    required this.completedIfEndings,
    required this.secondaryArcs,
  });

  final RoguelikeEnding primaryEnding;
  final List<RoguelikeEnding> eligibleMainEndings;
  final List<RoguelikeEnding> completedIfEndings;
  final List<RoguelikeEnding> secondaryArcs;

  List<RoguelikeEnding> get allAchievedEndings => [
        primaryEnding,
        ...secondaryArcs,
      ];

  /// Stable-order list of every achieved ending in this run so the finale
  /// picker does not reorder chips when the player switches primary ending.
  List<RoguelikeEnding> get selectableEndings {
    final seen = <String>{};
    final ordered = <RoguelikeEnding>[];
    for (final ending in [
      ...completedIfEndings.reversed,
      ...eligibleMainEndings,
      primaryEnding,
    ]) {
      if (seen.add(ending.id)) {
        ordered.add(ending);
      }
    }
    return List.unmodifiable(ordered);
  }

  Set<String> get allUnlockedIds => {
        for (final ending in allAchievedEndings)
          if (ending.id != sprintUnfinishedEnding.id) ending.id,
      };
}

String _ifEndingIdForRoute(String routeId) =>
    const {'advent', 'galaxy_railway', 'esports', 'wanderer'}.contains(routeId)
        ? routeId
        : 'if_$routeId';

int _boundedEndingMemory(CampusRun run, String id) {
  final score = _endingMemoryScore(run, id);
  return score > CampusEndingBalance.endingMemoryBonusCap ? CampusEndingBalance.endingMemoryBonusCap : score;
}

CompositeEndingReport evaluateCompositeRoguelikeEnding(CampusRun run) {
  final completedIfIds = <String>[];
  final orderedRouteIds = <String>[
    ...run.enteredIfRouteIds,
    if (run.enteredIfRouteId != null &&
        !run.enteredIfRouteIds.contains(run.enteredIfRouteId))
      run.enteredIfRouteId!,
    for (final entry in run.ifProgress.entries)
      if (entry.value.stage == 3 &&
          !entry.value.declinedStage3 &&
          !run.enteredIfRouteIds.contains(entry.key) &&
          run.enteredIfRouteId != entry.key)
        entry.key,
  ];
  for (final routeId in orderedRouteIds) {
    final route = campusIfRoutesById[routeId];
    final progress = route == null ? null : run.ifProgress[route.id];
    if (route != null &&
        progress?.stage == 3 &&
        progress?.declinedStage3 != true) {
      final endingId = _ifEndingIdForRoute(route.id);
      if (!completedIfIds.contains(endingId)) completedIfIds.add(endingId);
    }
  }
  final completedIfEndings = [
    for (final id in completedIfIds) _endingFromCatalog(id, run),
  ];

  final acadMin = campusEndingThreshold(run, full: CampusEndingBalance.academicMinFull, sprint: CampusEndingBalance.academicMinSprint);
  final acadPeak = campusEndingThreshold(run, full: CampusEndingBalance.academicPeakFull, sprint: CampusEndingBalance.academicPeakSprint);
  final techPeak = campusEndingThreshold(run, full: CampusEndingBalance.techPeakFull, sprint: CampusEndingBalance.techPeakSprint);
  final careerTech = campusEndingThreshold(run, full: CampusEndingBalance.careerTechFull, sprint: CampusEndingBalance.careerTechSprint);
  final careerSoc = campusEndingThreshold(run, full: CampusEndingBalance.careerSocialFull, sprint: CampusEndingBalance.careerSocialSprint);
  final socialPeak = campusEndingThreshold(run, full: CampusEndingBalance.socialPeakFull, sprint: CampusEndingBalance.socialPeakSprint);
  final tycoonMinMoney = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinMoneyFull, sprint: CampusEndingBalance.tycoonMinMoneySprint);
  final tycoonMinEarned = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinTotalEarnedFull, sprint: CampusEndingBalance.tycoonMinTotalEarnedSprint);
  final candidates = <(String, int)>[
    if (run.inRomanceRoute && run.academic >= acadMin)
      (
        'meeting_you',
        ((run.highestCrushLevel - 3) * 10 + 10).clamp(0, 30) +
            _boundedEndingMemory(run, 'meeting_you')
      ),
    if (run.academic >= acadPeak)
      (
        'this_war_of_mine',
        (15 + (run.academic - acadPeak) ~/ 2).clamp(15, 30) +
            _boundedEndingMemory(run, 'this_war_of_mine')
      ),
    if (run.tech >= techPeak && _hasResearchCoreEvent(run))
      (
        'dream_within_dream',
        (10 + (run.tech - techPeak) ~/ 2).clamp(10, 30) +
            _boundedEndingMemory(run, 'dream_within_dream')
      ),
    if (run.tech >= careerTech && run.social >= careerSoc && _hasCareerOrShowcaseEvent(run))
      (
        'trade_time_for_world',
        (8 + ((run.tech - careerTech) + (run.social - careerSoc)) ~/ 4).clamp(8, 30) +
            _boundedEndingMemory(run, 'trade_time_for_world')
      ),
    if (run.social >= socialPeak &&
        (run.roguelikeCounters['lifeTravelClubActions'] ?? 0) >=
            campusEndingThreshold(
              run,
              full: CampusEndingBalance.danceHallMinLifeActionsFull,
              sprint: CampusEndingBalance.danceHallMinLifeActionsSprint,
            ) &&
        run.academic >= acadMin)
      (
        'dance_hall',
        (8 + (run.social - socialPeak) ~/ 2).clamp(8, 30) +
            _boundedEndingMemory(run, 'dance_hall')
      ),
    if (run.money >= tycoonMinMoney && run.totalMoneyEarned >= tycoonMinEarned && run.academic >= acadMin)
      (
        'campus_tycoon',
        (10 + (run.money - tycoonMinMoney) ~/ 100).clamp(10, 30) +
            _boundedEndingMemory(run, 'campus_tycoon')
      ),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  final brokeMinEarned = campusEndingThreshold(
    run,
    full: CampusEndingBalance.brokeMinTotalEarnedFull,
    sprint: CampusEndingBalance.brokeMinTotalEarnedSprint,
  );
  final eligibleMainEndings = [
    for (final item in candidates) _endingFromCatalog(item.$1, run),
    if (run.money <= CampusEndingBalance.brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned)
      _endingFromCatalog('broke_survivor', run),
  ];

  final achievedPool = <RoguelikeEnding>[
    ...completedIfEndings.reversed,
    ...eligibleMainEndings,
  ];
  final overrideId = run.primaryEndingOverrideId;
  RoguelikeEnding? primary;
  if (overrideId != null) {
    for (final candidate in achievedPool) {
      if (candidate.id == overrideId) {
        primary = candidate;
        break;
      }
    }
  }
  if (primary == null) {
    if (completedIfEndings.isNotEmpty) {
      primary = completedIfEndings.last;
    } else if (candidates.isNotEmpty) {
      primary = _endingFromCatalog(candidates.first.$1, run);
    } else if (run.campaignWeeks <= 7) {
      primary = (run.money <= CampusEndingBalance.brokeMaxMoney &&
              run.totalMoneyEarned >= brokeMinEarned)
          ? _endingFromCatalog('broke_survivor', run)
          : sprintUnfinishedEnding;
    } else {
      final outsideMainstreamTrack =
          run.academic <= campusEndingThreshold(run, full: CampusEndingBalance.unresolvableMaxAcademicFull, sprint: CampusEndingBalance.unresolvableMaxAcademicSprint);
      if (outsideMainstreamTrack) {
        primary = _endingFromCatalog('unresolvable', run);
      } else if (run.money <= CampusEndingBalance.brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned) {
        primary = _endingFromCatalog('broke_survivor', run);
      } else {
        primary = _endingFromCatalog('college_daily_life', run);
      }
    }
  }

  final seenSecondary = <String>{primary.id};
  final secondaryArcs = <RoguelikeEnding>[];
  for (final ending in achievedPool) {
    if (seenSecondary.add(ending.id)) {
      secondaryArcs.add(ending);
    }
  }

  return CompositeEndingReport(
    primaryEnding: primary,
    eligibleMainEndings: List.unmodifiable(eligibleMainEndings),
    completedIfEndings: List.unmodifiable(completedIfEndings),
    secondaryArcs: List.unmodifiable(secondaryArcs),
  );
}

int campusEndingThreshold(
  CampusRun run, {
  required int full,
  required int sprint,
}) =>
    run.campaignWeeks <= 7 ? sprint : full;

RoguelikeEnding evaluateRoguelikeEnding(CampusRun run) =>
    evaluateCompositeRoguelikeEnding(run).primaryEnding;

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
              'Dating ${campusPeerName(run, peer.key).$1}',
              '和${campusPeerName(run, peer.key).$2}在一起'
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
