import 'dart:convert';

import 'campus_metadata.g.dart';
import 'campus_research_state.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_catalog.dart';
import 'campus_fallback_policy.dart';
import 'campus_balance_config.dart';
import 'campus_copy_config.dart' show CampusClassmateRoster;
import 'campus_if_catalog.dart';

part 'campus_r101_endings.dart';
part 'campus_ending_evaluator.dart';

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
    CampusResearchState.of(run).hasAnyResearchWork;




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

/// Encoded values stored in `roguelikeCounters['lastWeekEndReason']`.
enum CampusWeekEndReason {
  earlyRest(1),
  normal(2),
  exhausted(3);

  const CampusWeekEndReason(this.code);

  final int code;

  static CampusWeekEndReason fromCode(int? code) => switch (code) {
        1 => CampusWeekEndReason.earlyRest,
        3 => CampusWeekEndReason.exhausted,
        _ => CampusWeekEndReason.normal,
      };
}

bool isCampusResearchUnlocked(CampusRun run) =>
    run.totalWeekPlayed >= CampusSparkAndTaskBalance.researchTaskUnlockWeek;

/// Canonical IDs of classmates the player has already met across the recurring
/// roster, campus peers (excluding legacy aliases), and crushes.
List<String> campusUnlockedClassmateIds(CampusRun run) {
  final candidates = <String>{
    ...campusRecurringContacts.keys,
    for (final id in campusPeers.keys)
      if (!CampusClassmateRoster.legacyPeerToCore.containsKey(id)) id,
    ...run.crushIds,
  };
  return List<String>.unmodifiable([
    for (final id in candidates)
      if (run.hasMetClassmate(id)) id,
  ]);
}

String campusIfRouteIdForEnding(String endingId) =>
    endingId.startsWith('if_') ? endingId.substring(3) : endingId;

bool campusIsIfRouteCompleted(CampusRun run, String routeId) {
  final progress = run.ifProgress[routeId];
  return progress != null &&
      progress.stage == CampusIfRouteBalance.maxStage &&
      !progress.declinedStage3;
}

Set<String> campusCompletedIfRouteIds(CampusRun run) => {
      for (final entry in run.ifProgress.entries)
        if (campusIsIfRouteCompleted(run, entry.key)) entry.key,
    };

enum CampusEndingMetricKind {
  crush,
  academic,
  tech,
  social,
  money,
  earned,
  researchEvent,
  careerEvent,
  campusLife,
  week,
  ifStage,
}

class CampusEndingProgressMetric {
  const CampusEndingProgressMetric({
    required this.kind,
    required this.current,
    required this.target,
    this.atMost = false,
    this.declined = false,
  });

  final CampusEndingMetricKind kind;
  final int current;
  final int target;
  final bool atMost;
  final bool declined;
}

class CampusEndingProgress {
  const CampusEndingProgress({
    required this.metrics,
    required this.active,
  });

  final List<CampusEndingProgressMetric> metrics;
  final bool active;
}

CampusEndingProgress campusRegularEndingProgress(
  CampusRun run,
  String endingId,
) {
  final acadMin = campusEndingThreshold(
    run,
    full: CampusEndingBalance.academicMinFull,
    sprint: CampusEndingBalance.academicMinSprint,
  );
  final acadPeak = campusEndingThreshold(
    run,
    full: CampusEndingBalance.academicPeakFull,
    sprint: CampusEndingBalance.academicPeakSprint,
  );
  final techPeak = campusEndingThreshold(
    run,
    full: CampusEndingBalance.techPeakFull,
    sprint: CampusEndingBalance.techPeakSprint,
  );
  final careerTech = campusEndingThreshold(
    run,
    full: CampusEndingBalance.careerTechFull,
    sprint: CampusEndingBalance.careerTechSprint,
  );
  final careerSoc = campusEndingThreshold(
    run,
    full: CampusEndingBalance.careerSocialFull,
    sprint: CampusEndingBalance.careerSocialSprint,
  );
  final socialPeak = campusEndingThreshold(
    run,
    full: CampusEndingBalance.socialPeakFull,
    sprint: CampusEndingBalance.socialPeakSprint,
  );
  final danceHallMinLife = campusEndingThreshold(
    run,
    full: CampusEndingBalance.danceHallMinLifeActionsFull,
    sprint: CampusEndingBalance.danceHallMinLifeActionsSprint,
  );
  final tycoonMoney = campusEndingThreshold(
    run,
    full: CampusEndingBalance.tycoonMinMoneyFull,
    sprint: CampusEndingBalance.tycoonMinMoneySprint,
  );
  final tycoonEarned = campusEndingThreshold(
    run,
    full: CampusEndingBalance.tycoonMinTotalEarnedFull,
    sprint: CampusEndingBalance.tycoonMinTotalEarnedSprint,
  );
  const brokeMaxMoney = CampusEndingBalance.brokeMaxMoney;
  final brokeMinEarned = campusEndingThreshold(
    run,
    full: CampusEndingBalance.brokeMinTotalEarnedFull,
    sprint: CampusEndingBalance.brokeMinTotalEarnedSprint,
  );
  final unresolvableMinLife = campusEndingThreshold(
    run,
    full: CampusEndingBalance.unresolvableMinLifeActionsFull,
    sprint: CampusEndingBalance.unresolvableMinLifeActionsSprint,
  );
  final hasResearchEvent = campusHasResearchCoreEvent(run);
  final hasCareerEvent = campusHasCareerOrShowcaseEvent(run);
  const crushMax = CampusEndingBalance.crushMaxLevel;
  final lifeCount = run.roguelikeCounters['lifeTravelClubActions'] ?? 0;

  return switch (endingId) {
    'meeting_you' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.crush,
            current: run.highestCrushLevel,
            target: crushMax,
          ),
        ],
        active: run.romancePartnerIds.isNotEmpty || run.highestCrushLevel > 0,
      ),
    'this_war_of_mine' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.academic,
            current: run.academic,
            target: acadPeak,
          ),
        ],
        active: run.academic >= acadPeak ~/ 2,
      ),
    'dream_within_dream' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.tech,
            current: run.tech,
            target: techPeak,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.researchEvent,
            current: hasResearchEvent ? 1 : 0,
            target: 1,
          ),
        ],
        active: run.tech >= techPeak ~/ 2 && hasResearchEvent,
      ),
    'trade_time_for_world' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.tech,
            current: run.tech,
            target: careerTech,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.social,
            current: run.social,
            target: careerSoc,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.careerEvent,
            current: hasCareerEvent ? 1 : 0,
            target: 1,
          ),
        ],
        active: run.tech >= careerTech ~/ 2 &&
            run.social >= careerSoc ~/ 2 &&
            hasCareerEvent,
      ),
    'dance_hall' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.social,
            current: run.social,
            target: socialPeak,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.campusLife,
            current: lifeCount,
            target: danceHallMinLife,
          ),
        ],
        active: run.social >= socialPeak ~/ 2,
      ),
    'broke_survivor' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.money,
            current: run.money,
            target: brokeMaxMoney,
            atMost: true,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.earned,
            current: run.totalMoneyEarned,
            target: brokeMinEarned,
          ),
        ],
        active: run.money <= brokeMaxMoney &&
            run.totalMoneyEarned >= brokeMinEarned ~/ 2,
      ),
    'campus_tycoon' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.money,
            current: run.money,
            target: tycoonMoney,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.earned,
            current: run.totalMoneyEarned,
            target: tycoonEarned,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.academic,
            current: run.academic,
            target: acadMin,
          ),
        ],
        active: (run.money >= tycoonMoney * 2 ~/ 5 ||
                run.totalMoneyEarned >= tycoonEarned * 2 ~/ 5) &&
            run.academic >= acadMin,
      ),
    'unresolvable' => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.campusLife,
            current: lifeCount,
            target: unresolvableMinLife,
          ),
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.week,
            current: run.totalWeekPlayed,
            target: run.campaignWeeks,
          ),
        ],
        active: lifeCount > 0 &&
            run.academic < acadPeak &&
            run.tech < techPeak &&
            run.social < socialPeak,
      ),
    _ => CampusEndingProgress(
        metrics: [
          CampusEndingProgressMetric(
            kind: CampusEndingMetricKind.week,
            current: run.totalWeekPlayed,
            target: run.campaignWeeks,
          ),
        ],
        active: false,
      ),
  };
}

CampusEndingProgress campusIfEndingProgress(CampusRun run, String routeId) {
  const maxStage = CampusIfRouteBalance.maxStage;
  final progress = run.ifProgress[routeId];
  final stage = (progress?.stage ?? 0).clamp(0, maxStage);
  final declined = progress?.declinedStage3 == true;
  return CampusEndingProgress(
    metrics: [
      CampusEndingProgressMetric(
        kind: CampusEndingMetricKind.ifStage,
        current: stage,
        target: maxStage,
        declined: declined,
      ),
    ],
    active: stage > 0 && !declined,
  );
}

