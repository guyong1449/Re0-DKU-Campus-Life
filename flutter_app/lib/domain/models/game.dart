import 'dart:convert';

import '../engine/ending_engine.dart';
import '../engine/scheduler.dart';
import 'campus_appearance.dart';
import 'course.dart';
import 'campus_run.dart';
import 'campus_session.dart';

enum GamePhase { registration, planner, event, summary, track, ending }

enum Track { cs, math }

enum GameDifficulty { normal, hell }

const semesterNames = ['大一上', '大一下', '大二上', '大二下', '大三上', '大三下', '大四上', '大四下'];
const bonusPrices = {'starter': 20, 'course': 20, 'guide': 15};

typedef Json = Map<String, dynamic>;

class CourseDefinition {
  final String id;
  final String code;
  final String name;
  final int credits;
  final int workload;
  final int difficulty;
  final bool group;
  final String category;

  CourseDefinition(Json data)
      : id = data['id'] as String,
        code = data['code'] as String,
        name = data['name'] as String,
        credits = data['credits'] as int,
        workload = data['w'] as int,
        difficulty = data['diff'] as int,
        group = data['group'] as bool,
        category = data['cat'] as String;

  CourseProcess enroll({required bool requiredCourse}) => CourseProcess(
        id: id,
        code: code,
        name: name,
        credits: credits,
        burstW: workload,
        difficulty: difficulty,
        isGroup: group,
        isRequired: requiredCourse,
      );
}

class EventCard {
  final int id;
  final String name;
  final String effect;
  final String concept;
  final String trigger;

  EventCard(Json data)
      : id = data['id'] as int,
        name = data['name'] as String,
        effect = data['effect'] as String,
        concept = data['osConcept'] as String,
        trigger = data['trigger'] as String;
}

class SemesterPlan {
  final List<String> requiredCourses;
  final List<String> choice;
  final int electives;

  const SemesterPlan(this.requiredCourses, this.electives,
      [this.choice = const []]);
}

class GameCatalog {
  final Map<String, CourseDefinition> courses;
  final Map<int, EventCard> events;

  GameCatalog(String curriculum, String events)
      : courses = {
          for (final row in (jsonDecode(curriculum) as Json)['courses'] as List)
            row['id'] as String: CourseDefinition(row as Json),
          'EASTER': CourseDefinition({
            'id': 'EASTER',
            'code': 'OS 000',
            'name': '调度器生存指南',
            'credits': 4,
            'w': 2,
            'diff': 1,
            'group': false,
            'cat': 'bonus',
          }),
        },
        events = {
          for (final row in jsonDecode(events) as List)
            row['id'] as int: EventCard(row as Json),
        };

  static SemesterPlan semester(int semester, Track? track) {
    final math = track == Track.math;
    return switch (semester) {
      0 => const SemesterPlan(['MATH101', 'CS101', 'PHYS121', 'IS205'], 0),
      1 => const SemesterPlan(['MATH201', 'MATH202', 'CS201'], 1),
      2 => math
          ? const SemesterPlan(['MATH203', 'MATH303', 'MATH206'], 1)
          : const SemesterPlan(['CS203', 'CS205', 'MATH206'], 1),
      3 => math
          ? const SemesterPlan(['MATH307', 'MATH308', 'MATH302'], 1)
          : const SemesterPlan(
              ['CS308', 'MATH302'], 1, ['CS306', 'CS310', 'CS311']),
      4 => math
          ? const SemesterPlan([], 1, ['MATH401', 'MATH409'])
          : const SemesterPlan([], 2),
      5 => math
          ? const SemesterPlan([], 1, ['MATH403', 'MATH405', 'MATH406'])
          : const SemesterPlan([], 2),
      6 => const SemesterPlan(['SW1'], 1),
      7 => const SemesterPlan(['SW2'], 1),
      _ => throw RangeError.index(semester, semesterNames),
    };
  }
}

class CourseGrade {
  final String id;
  final String name;
  final int credits;
  final bool requiredCourse;
  final double progress;
  final bool warning;

  CourseGrade(CourseProcess c)
      : id = c.id,
        name = c.name,
        credits = c.credits,
        requiredCourse = c.isRequired,
        progress = c.progress,
        warning = c.missedMidterm;

  CourseGrade.fromJson(Json json)
      : id = json['id'] as String,
        name = json['name'] as String,
        credits = json['credits'] as int,
        requiredCourse = json['required'] as bool,
        progress = (json['progress'] as num).toDouble(),
        warning = json['warning'] as bool;

  String get letter =>
      switch (progress) { >= 100 => 'A', >= 80 => 'B', >= 60 => 'C', _ => 'F' };
  double get points => switch (letter) {
        'A' => warning ? 3.7 : 4,
        'B' => warning ? 2.7 : 3,
        'C' => warning ? 1.7 : 2,
        _ => 0,
      };

  Json toJson() => {
        'id': id,
        'name': name,
        'credits': credits,
        'required': requiredCourse,
        'progress': progress,
        'warning': warning,
      };
}

double weightedGpa(Iterable<CourseGrade> grades) {
  var credits = 0;
  var points = 0.0;
  for (final grade in grades) {
    credits += grade.credits;
    points += grade.points * grade.credits;
  }
  return credits == 0 ? 0 : points / credits;
}

class SemesterResult {
  final int semester;
  final List<CourseGrade> grades;
  SemesterResult(this.semester, this.grades);
  SemesterResult.fromJson(Json json)
      : semester = json['semester'] as int,
        grades = [
          for (final row in json['grades'] as List)
            CourseGrade.fromJson(row as Json)
        ];

  double get gpa => weightedGpa(grades);
  Json toJson() => {
        'semester': semester,
        'grades': [for (final grade in grades) grade.toJson()]
      };
}

class RunState {
  final GameDifficulty difficulty;
  final double targetGpa;
  final List<String> bonuses;
  final int seed;
  int semester = 0;
  int turn = 1;
  Track? track;
  GamePhase phase = GamePhase.registration;
  SchedulingStrategy strategy = SchedulingStrategy.rr;
  int sleep = 100;
  int sanity = 100;
  int sleepTotal = 0;
  int rounds = 0;
  int apTotal = 0;
  int starvations = 0;
  int warnings = 0;
  int canteen = 0;
  int reward = 0;
  int buffer = 0;
  int? event;
  int? deadline;
  EndingType? ending;
  String? delayedCourse;
  List<CourseProcess> courses = [];
  List<String> offered = [];
  List<String> retakes = [];
  List<String> slices = [];
  List<SemesterResult> history = [];
  Map<int, int> eventCounts = {};
  List<String> log = [];

  RunState({
    required this.difficulty,
    required this.targetGpa,
    required this.bonuses,
    required this.seed,
  }) : buffer = bonuses.contains('starter') ? 10 : 0;

  factory RunState.fromJson(Json json) => RunState(
        difficulty: GameDifficulty.values.byName(json['difficulty'] as String),
        targetGpa: (json['targetGpa'] as num).toDouble(),
        bonuses: List<String>.from(json['bonuses'] as List),
        seed: json['seed'] as int,
      )
        ..semester = json['semester'] as int
        ..turn = json['turn'] as int
        ..track = json['track'] == null
            ? null
            : Track.values.byName(json['track'] as String)
        ..phase = GamePhase.values.byName(json['phase'] as String)
        ..strategy =
            SchedulingStrategy.values.byName(json['strategy'] as String)
        ..sleep = json['sleep'] as int
        ..sanity = json['sanity'] as int
        ..sleepTotal = json['sleepTotal'] as int
        ..rounds = json['rounds'] as int
        ..apTotal = json['apTotal'] as int
        ..starvations = json['starvations'] as int
        ..warnings = json['warnings'] as int
        ..canteen = json['canteen'] as int
        ..reward = json['reward'] as int
        ..buffer = json['buffer'] as int
        ..event = json['event'] as int?
        ..deadline = json['deadline'] as int?
        ..ending = json['ending'] == null
            ? null
            : EndingType.values.byName(json['ending'] as String)
        ..delayedCourse = json['delayedCourse'] as String?
        ..courses = [
          for (final row in json['courses'] as List)
            CourseProcess.fromJson(row as Json)
        ]
        ..offered = List<String>.from(json['offered'] as List)
        ..retakes = List<String>.from(json['retakes'] as List)
        ..slices = List<String>.from(json['slices'] as List)
        ..history = [
          for (final row in json['history'] as List)
            SemesterResult.fromJson(row as Json)
        ]
        ..eventCounts = (json['eventCounts'] as Json)
            .map((key, value) => MapEntry(int.parse(key), value as int))
        ..log = List<String>.from(json['log'] as List);

  Json toJson() => {
        'difficulty': difficulty.name,
        'targetGpa': targetGpa,
        'bonuses': bonuses,
        'seed': seed,
        'semester': semester,
        'turn': turn,
        'track': track?.name,
        'phase': phase.name,
        'strategy': strategy.name,
        'sleep': sleep,
        'sanity': sanity,
        'sleepTotal': sleepTotal,
        'rounds': rounds,
        'apTotal': apTotal,
        'starvations': starvations,
        'warnings': warnings,
        'canteen': canteen,
        'reward': reward,
        'buffer': buffer,
        'event': event,
        'deadline': deadline,
        'ending': ending?.name,
        'delayedCourse': delayedCourse,
        'courses': [for (final course in courses) course.toJson()],
        'offered': offered,
        'retakes': retakes,
        'slices': slices,
        'history': [for (final result in history) result.toJson()],
        'eventCounts': eventCounts.map((key, value) => MapEntry('$key', value)),
        'log': log,
      };

  SemesterPlan get plan => GameCatalog.semester(semester, track);
  String? get nextRetake => retakes
      .where((id) =>
          !plan.requiredCourses.contains(id) && !plan.choice.contains(id))
      .firstOrNull;
  int get electiveSlots =>
      (plan.electives - (nextRetake == null ? 0 : 1)).clamp(0, plan.electives);
  Map<String, int> get caps => {if (delayedCourse != null) delayedCourse!: 4};
  int get eventsSeen => eventCounts.values.fold(0, (sum, n) => sum + n);
  double get forecast => weightedGpa(courses.map(CourseGrade.new));
  double get averageSleep =>
      rounds == 0 ? sleep.toDouble() : sleepTotal / rounds;
  Map<String, CourseGrade> get transcript => {
        for (final term in history)
          for (final grade in term.grades)
            grade.requiredCourse ? grade.id : '${term.semester}:${grade.id}':
                grade,
      };
  double get cumulativeGpa => weightedGpa(transcript.values);
  double get graduationProgress {
    final grades = transcript;
    var passed = 0;
    var total = 0;
    for (var i = 0; i < semesterNames.length; i++) {
      final blueprint = GameCatalog.semester(i, track);
      total +=
          blueprint.requiredCourses.length + (blueprint.choice.isEmpty ? 0 : 1);
      passed += blueprint.requiredCourses
          .where(
              (id) => grades[id]?.letter != null && grades[id]!.letter != 'F')
          .length;
      if (blueprint.choice.any(
          (id) => grades[id]?.letter != null && grades[id]!.letter != 'F')) {
        passed++;
      }
    }
    return passed / total;
  }
}

class GameSave {
  static const campusSlotIds = ['slot_1', 'slot_2', 'slot_3'];
  static final RegExp _campusSlotPattern = RegExp(r'^slot_([1-9]\d*)$');
  static bool isValidCampusSlotId(Object? id) =>
      id is String && _campusSlotPattern.hasMatch(id);
  static int campusSlotNumber(String slotId) {
    final match = _campusSlotPattern.firstMatch(slotId);
    return match == null ? 0 : int.parse(match.group(1)!);
  }
  List<String> get orderedCampusSlotIds {
    final ids = <String>{...campusSlotIds, ...campusSlots.keys};
    if (isValidCampusSlotId(activeCampusSlot)) ids.add(activeCampusSlot);
    final list = ids.toList()
      ..sort((a, b) => campusSlotNumber(a).compareTo(campusSlotNumber(b)));
    return list;
  }
  String nextNewCampusSlotId() {
    final maxNum = orderedCampusSlotIds
        .map(campusSlotNumber)
        .fold(0, (a, b) => a > b ? a : b);
    return 'slot_${maxNum + 1}';
  }
  String nextAvailableCampusSlotId() {
    for (final id in orderedCampusSlotIds) {
      if (!campusSlots.containsKey(id)) return id;
    }
    return nextNewCampusSlotId();
  }

  String language = 'en';
  CampusAppearance appearance = const CampusAppearance();
  String _studentName = '';
  String nickname = '';
  int enrollment = DateTime.now().year;
  int memory = 0;
  bool graduated = false;
  bool hint = false;
  bool seenAiNotice = false;
  Set<int> seen = {};
  Set<int> archive = {};
  Map<String, int> bonuses = {};
  Map<String, String> endings = {};
  Json campusAchievementState = {};
  RunState? run;
  CampusRun? campus;
  String activeCampusSlot = 'slot_1';
  Map<String, CampusRun> campusSlots = {};
  CampusRun? campusDemo;
  CampusSession? campusSession;

  String get studentName =>
      CampusRun.validStudentName(campus?.studentName) ?? _studentName;

  set studentName(String name) {
    _studentName = name;
    campus?.studentName = name;
  }

  void syncActiveCampusSlot() {
    if (!isValidCampusSlotId(activeCampusSlot)) {
      activeCampusSlot = campusSlotIds.first;
    }
    if (campus == null) {
      campusSlots.remove(activeCampusSlot);
    } else {
      campusSlots[activeCampusSlot] = campus!;
    }
  }

  GameSave();

  GameSave.fromJson(Json json)
      : language = json['language'] == 'zh' ? 'zh' : 'en',
        appearance = CampusAppearance.fromJson(json['appearance']),
        _studentName = CampusRun.validStudentName(json['studentName']) ?? '',
        nickname = json['nickname'] as String? ?? '',
        enrollment = json['enrollment'] as int? ?? DateTime.now().year,
        memory = json['memory'] as int? ?? 0,
        graduated = json['graduated'] as bool? ?? false,
        hint = json['hint'] as bool? ?? false,
        seenAiNotice = json['seenAiNotice'] as bool? ?? false,
        seen = Set<int>.from(json['seen'] as List? ?? const []),
        archive = Set<int>.from(json['archive'] as List? ?? const []),
        bonuses = Map<String, int>.from(json['bonuses'] as Map? ?? const {}),
        endings = Map<String, String>.from(json['endings'] as Map? ?? const {}),
        campusAchievementState = Map<String, dynamic>.from(
          json['campusAchievementState'] as Map? ?? const {},
        ),
        run =
            json['run'] == null ? null : RunState.fromJson(json['run'] as Json),
        campus = json['campus'] == null
            ? null
            : CampusRun.fromJson(json['campus'] as Json),
        activeCampusSlot =
            isValidCampusSlotId(json['activeCampusSlot'])
                ? json['activeCampusSlot'] as String
                : campusSlotIds.first,
        campusSlots = {
          for (final entry
              in (json['campusSlots'] as Map? ?? const {}).entries)
            if (isValidCampusSlotId(entry.key) && entry.value is Map)
              entry.key as String:
                  CampusRun.fromJson(Map<String, dynamic>.from(entry.value as Map)),
        },
        campusDemo = json['campusDemo'] == null
            ? null
            : CampusRun.fromJson(json['campusDemo'] as Json),
        campusSession = json['campusSession'] == null
            ? null
            : CampusSession.fromJson(json['campusSession'] as Json) {
    if (campus != null && !campusSlots.containsKey(activeCampusSlot)) {
      campusSlots[activeCampusSlot] = campus!;
    }
    campus ??= campusSlots[activeCampusSlot];
  }

  Json toJson() {
    syncActiveCampusSlot();
    return {
      'language': language,
      'appearance': appearance.toJson(),
      if (_studentName.isNotEmpty) 'studentName': _studentName,
      'nickname': nickname,
      'enrollment': enrollment,
      'memory': memory,
      'graduated': graduated,
      'hint': hint,
      'seenAiNotice': seenAiNotice,
      'seen': seen.toList(),
      'archive': archive.toList(),
      'bonuses': bonuses,
      'endings': endings,
      if (campusAchievementState.isNotEmpty)
        'campusAchievementState': campusAchievementState,
      'run': run?.toJson(),
      'campus': campus?.toJson(),
      'activeCampusSlot': activeCampusSlot,
      if (campusSlots.isNotEmpty)
        'campusSlots': {
          for (final entry in campusSlots.entries) entry.key: entry.value.toJson(),
        },
      'campusDemo': campusDemo?.toJson(),
      if (campusSession != null) 'campusSession': campusSession!.toJson(),
    };
  }
}
