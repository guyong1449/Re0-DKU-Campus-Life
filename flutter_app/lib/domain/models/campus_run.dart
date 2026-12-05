import '../engine/scheduler.dart';
import 'campus_relationship.dart';
import 'campus_career.dart';

enum CampusPhase {
  enroll,
  plan,
  message,
  receipt,
  sessionEnd,
  track,
  summer,
  finale
}

class CampusRun {
  CampusRun(this.seed, {this.demo = false});

  CampusRun.fresh(this.seed) : demo = false {
    goal = 'open';
    study = 60;
    dailyLife = 60;
    sanity = 60;
  }

  // Old careers retain their original score scales and route progress.
  int? dailyLife;
  int get sanityMax => dailyLife == null ? 8 : 100;
  int get lowSanity => dailyLife == null ? 3 : 38;

  static const minEnergy = 4;
  static const maxEnergy = 8;
  final int seed;
  final bool demo;
  String studentName = '';
  String gender = 'unspecified';
  String pronouns = 'name';
  String? researchTopic;
  String? mentorCourse;
  String? mentorName;
  Map<String, List<CampusRelationshipEpisode>> studentHistory = {};
  final Map<String, RelationshipCopy> professorEncounters = {};

  final Map<String, String> _facultyNames = {};
  // Insertion order is preserved in the saved faculty roster.
  int facultyAppearanceSlot(String name) => _facultyNames.values.toList().indexOf(name);


  RelationshipCopy instructor(String course) {
    final custom = course == mentorCourse ? mentorName : null;
    if (custom != null) return (custom, custom);
    return _assignedFaculty(course);
  }

  RelationshipCopy get visitingProfessor {
    final custom = relationships.contacts[CampusBond.mentor];
    return custom == null ? _assignedFaculty('@visitor') : (custom, custom);
  }

  RelationshipCopy _assignedFaculty(String id) {
    final name = _facultyNames.putIfAbsent(id, () {
      const chineseFamily = ['陈', '何', '周', '林', '方', '高', '张', '于', '程', '齐'];
      const chineseGiven = ['明远', '知秋', '以安', '清和', '思源', '书宁', '景行', '晨星', '以南', '言秋'];
      const given = ['Eleanor', 'Daniel', 'Amelia', 'Oliver', 'Priya', 'Leila', 'Sofia', 'Samuel', 'Aisha', 'Mateo'];
      const family = ['Bennett', 'Morgan', 'Clarke', 'Patel', 'Haddad', 'Ortiz', 'Brooks', 'Reed', 'Costa', 'Rahman'];
      final used = {..._facultyNames.values, if (mentorName != null) mentorName!,
        ...relationships.contacts.values};
      var first = seed;
      for (final unit in id.codeUnits) {
        first = (first * 31 + unit) & 0x7fffffff;
      }
      for (var attempt = 0; ; attempt++) {
        final kind = (seed + _facultyNames.length) % 2;
        final group = (first + 37 * attempt) % 100;
        final index = group * 2 + (attempt < 100 ? kind : 1 - kind);
        final row = index ~/ 2;
        final name = index.isEven
            ? '${chineseFamily[row ~/ 10]}${chineseGiven[row % 10]}'
            : '${given[row ~/ 10]} ${family[row % 10]}';
        if (!used.contains(name)) return name;
        // Imported catalogs may have more instructors than the built-in roster.
        if (attempt == 199) return '$name ($id)';
      }
    });
    return (name, name);
  }

  RelationshipCopy _restoredContact(RelationshipCopy old) {
    if (old == CampusBond.mentor.defaultContact) return _assignedFaculty('@visitor');
    if (old == ('Research mentor', '科研导师')) return _assignedFaculty('@mentor');
    const suffix = ' instructor';
    if (old.$1.endsWith(suffix)) {
      final course = old.$1.substring(0, old.$1.length - suffix.length);
      if (old.$2 == '$course 任课老师') return instructor(course);
    }
    return old;
  }

  CampusRelationshipEpisode? _restoreEpisode(CampusRelationshipEpisode? event) {
    if (event == null || event.bond != CampusBond.mentor) return event;
    final old = event.contact;
    final name = _restoredContact(old);
    if (old == name) return event;
    return CampusRelationshipEpisode(
      id: event.id, bond: event.bond, contact: name, title: event.title,
      message: (event.message.$1.replaceAll(old.$1, name.$1),
                event.message.$2.replaceAll(old.$2, name.$2)),
      action: event.action, success: event.success, affinity: event.affinity);
  }

  void recordProfessor(CampusRelationshipEpisode? event) {
    if (event != null && event.bond == CampusBond.mentor) {
      professorEncounters['$round/${event.id}'] = event.contact;
    }
  }

  void _restoreProfessors(Map<String, dynamic> json) {
    final names = json['facultyNames'];
    if (names is Map) {
      _facultyNames.addAll({for (final entry in names.entries)
        if (entry.key is String && entry.value is String)
          entry.key as String: entry.value as String});
    }
    for (final course in {...transcript.keys, ...courses}) {
      instructor(course);
    }
    pendingRelationship = _restoreEpisode(pendingRelationship);
    facultyRequest = _restoreEpisode(facultyRequest);
    completedCustomInvites.updateAll((_, e) => _restoreEpisode(e)!);
    final saved = json['professorEncounters'];
    if (saved is Map) {
      for (final row in saved.entries) {
        if (row.value case [final String en, final String zh]) {
          professorEncounters[row.key as String] = _restoredContact((en, zh));
        }
      }
    } else {
      // Older saves retained the event ID, but only custom events kept a name snapshot.
      for (final id in ['profCoffee', 'profLunch']) {
        if (memories.contains('event:$id') || memories.contains('met:$id')) {
          professorEncounters['legacy/$id'] =
              completedCustomInvites[id]?.contact ?? contact(CampusBond.mentor);
        }
      }
      for (final event in completedCustomInvites.values) {
        recordProfessor(event);
      }
    }
    recordProfessor(pendingRelationship);
  }

  bool get hasResearchMentor =>
      memories.contains('lab:joined') &&
      (memories.contains('lab:mentorActive') ||
          memories.contains('lab:compared') ||
          memories.contains('lab:shared'));

  RelationshipCopy contact(CampusBond bond) {
    if (bond != CampusBond.mentor) {
      return relationships.contact(bond);
    }
    if (!memories.contains('lab:joined')) return visitingProfessor;
    if (mentorName case final String name) return (name, name);
    if (mentorCourse case final String course) {
      return instructor(course);
    }
    return _assignedFaculty('@mentor');
  }

  CampusRelationshipEpisode? facultyRequest;
  CampusRelationships relationships = CampusRelationships();
  CampusRelationshipEpisode? pendingRelationship;
  // Custom invitation titles can change in settings after an invitation is taken.
  Map<String, CampusRelationshipEpisode> completedCustomInvites = {};
  int relationshipChange = 0;
  int session = 0;
  int week = 0;
  CampusPhase phase = CampusPhase.enroll;
  String? track;
  String? targetCourse;
  String goal = 'balanced';
  String grading = 'balanced';
  SchedulingStrategy strategy = SchedulingStrategy.fcfs;
  int energy = maxEnergy;
  int sanity = 5;
  int study = 65;
  List<int> recentStudy = [];
  int? requiredProgress;
  bool deferredLab = false;
  Map<String, dynamic>? checkpoint;
  int research = 0;
  int life = 0;
  int pe = 0;
  bool doingPe = false;
  String? waitlist;
  bool rushWaitlist = false;
  String? backup;
  String? fullCourse;
  List<String> courses = [];
  Map<String, int> progress = {};
  Map<String, int> transcript = {};
  final careerWeeks = <int, CampusCareerWeek>{};
  final summerPaths = <int, ({String path, bool showcase})>{};

  int sceneOccurrence(String id, {Iterable<String> earlier = const []}) {
    final key = campusRecurringEventKey(id);
    var count = 1;
    for (final week in careerWeeks.values) {
      if (week.round < round) {
        count += week.triggers.where((trigger) => campusRecurringEventKey(trigger) == key).length;
      }
    }
    if (id == 'peerChat') {
      count += studentHistory.values.expand((h) => h).where((e) => e.id.startsWith('meet:')).length;
    }
    if (id == 'dragonBoat') {
      count += memories.where((m) => m.startsWith('summerFestival:')).length;
    }
    return count + earlier.toSet().where((other) =>
        other != id && campusRecurringEventKey(other) == key).length;
  }
  List<String> memories = [];
  List<String> schedule = [];
  String? messageId;
  int? messageAp;
  int? messageSlot;
  String? reply;
  List<(String, String, int)> ledger = [];
  Map<String, int>? lastMetricChange;

  int get romanceScore => (relationships.points(CampusBond.romance) +
          studentHistory.values
              .expand((events) => events)
              .where((e) => e.bond == CampusBond.romance)
              .fold<int>(0, (n, e) => n + e.affinity))
      .clamp(0, 99);

  Set<String> get visibleMetrics => dailyLife == null
      ? metrics.keys.toSet()
      : {
          'academic',
          'life',
          'sanity',
          if (courses.isNotEmpty ||
              transcript.isNotEmpty ||
              phase != CampusPhase.enroll)
            'energy',
          if (research > 0) 'research',
          if (romanceScore > 0 || memories.contains('bond:romance')) 'romance'
        };
  Map<String, int> get metrics => {
        'romance': romanceScore,
        'research': research,
        'life': dailyLife ?? life,
        'academic': study,
        'energy': energy,
        'sanity': sanity,
      };

  Map<String, int> get settledChanges =>
      lastMetricChange ??
      {
        for (final key in metrics.keys)
          key: ledger
              .where((row) => row.$2 == key)
              .fold(0, (a, row) => a + row.$3),
      };

  int get year => session ~/ 4 + 1;
  int get term => session ~/ 2;
  int get round => session * 2 + week + 1;

  List<String> get pendingDeadlines => [
        for (final item in memories)
          if (item.startsWith('deadline:') &&
              !memories.contains('cleared:${item.substring(9)}'))
            item.substring(9),
      ];

  static String? validStudentName(Object? value) {
    return relationshipText(value, 24);
  }

  static String validGender(Object? value) =>
      const {'man', 'woman', 'other', 'unspecified'}.contains(value)
          ? value as String
          : 'unspecified';

  static const _fixedPronouns = {'she', 'he', 'they', 'name'};

  static String validPronouns(Object? value) {
    if (value is String) {
      if (_fixedPronouns.contains(value)) return value;
      final custom = relationshipText(value, 20);
      if (custom != null) return custom;
    }
    return 'name';
  }

  bool get _isCustomPronoun =>
      !const {'she', 'he', 'they', 'name'}.contains(pronouns);

  String get displayedPronouns => switch (pronouns) {
        'she' => 'she/her',
        'he' => 'he/him',
        'they' => 'they/them',
        _ => _isCustomPronoun ? pronouns : studentName,
      };

  String get englishSubjectPronoun => switch (pronouns) {
        'she' => 'she',
        'he' => 'he',
        'they' => 'they',
        _ => _isCustomPronoun ? pronouns : studentName,
      };

  String get englishObjectPronoun => switch (pronouns) {
        'she' => 'her',
        'he' => 'him',
        'they' => 'them',
        _ => _isCustomPronoun ? pronouns : studentName,
      };

  factory CampusRun.fromJson(Map<String, dynamic> json) =>
      CampusRun(json['seed'] as int, demo: json['demo'] == true)
        ..studentName = validStudentName(json['studentName']) ?? ''
        ..gender = validGender(json['gender'])
        ..pronouns = validPronouns(json['pronouns'])
        ..researchTopic = relationshipText(json['researchTopic'], 80)
        ..mentorCourse = relationshipText(json['mentorCourse'], 32)
        ..mentorName = relationshipText(json['mentorName'], 24)
        ..relationships = CampusRelationships.fromJson(json['relationships'])
        ..studentHistory = {
          for (final entry in (json['studentHistory'] as Map? ?? {}).entries)
            if (entry.value is List)
              entry.key as String: [
                for (final raw in entry.value as List)
                  if (CampusRelationshipEpisode.fromJson(raw)
                      case final episode?)
                    episode
              ],
        }
        ..pendingRelationship =
            CampusRelationshipEpisode.fromJson(json['pendingRelationship'])
        ..completedCustomInvites = {
          if (json['completedCustomInvites'] is Map)
            for (final item in (json['completedCustomInvites'] as Map).values)
              if (CampusRelationshipEpisode.fromJson(item) case final episode?)
                episode.id: episode,
        }
        ..relationshipChange = json['relationshipChange'] as int? ?? 0
        ..session = json['session'] as int
        ..week = json['week'] as int
        ..phase = CampusPhase.values.byName(json['phase'] as String)
        ..track = json['track'] as String?
        ..targetCourse = json['targetCourse'] as String?
        ..goal = json['goal'] as String? ?? 'balanced'
        ..grading = json['grading'] as String? ?? 'balanced'
        ..strategy =
            SchedulingStrategy.values.byName(json['strategy'] as String)
        ..energy = _restoredEnergy(json)
        ..dailyLife = (json['dailyLife'] as int?)?.clamp(0, 100)
        ..sanity = (json['sanity'] as int? ?? 5)
            .clamp(0, json['dailyLife'] == null ? 8 : 100)
        ..facultyRequest =
            CampusRelationshipEpisode.fromJson(json['facultyRequest'])
        ..research = json['research'] as int
        ..life = json['life'] as int
        ..pe = json['pe'] as int
        ..doingPe = json['doingPe'] == true
        ..rushWaitlist = json['rushWaitlist'] == true
        ..waitlist = json['waitlist'] as String?
        ..backup = json['backup'] as String?
        ..fullCourse = json['fullCourse'] as String?
        ..courses = List<String>.from(json['courses'] as List)
        ..progress = Map<String, int>.from(json['progress'] as Map)
        ..careerWeeks.addEntries([
          for (final item in (json['careerWeeks'] as List? ?? const []).whereType<Map>())
            MapEntry(item['round'] as int, CampusCareerWeek.fromJson(item)),
        ])
        ..summerPaths.addEntries([
          for (final item in (json['summerPaths'] as List? ?? const []).whereType<Map>())
            MapEntry(item['year'] as int, (path: item['path'] as String, showcase: item['showcase'] == true)),
        ])
        ..transcript = Map<String, int>.from(json['transcript'] as Map)
        ..study = (json['study'] as int? ?? _restoredStudy(json)).clamp(0, 100)
        ..recentStudy = List<int>.from(json['recentStudy'] as List? ?? const [])
        ..requiredProgress = json['requiredProgress'] as int?
        ..deferredLab = json['deferredLab'] == true
        ..checkpoint = (json['checkpoint'] as Map?)?.cast<String, dynamic>()
        ..memories = [
          ...List<String>.from(json['memories'] as List),
          if (json['experimentVersion'] == null &&
              (json['memories'] as List).any((m) => const {
                    'lab:pilot',
                    'sample',
                    'replicatedSample',
                    'lab:shared',
                    'labEvidence'
                  }.contains(m)))
            'lab:baseline',
          if (json['experimentVersion'] == null &&
              (json['memories'] as List).any((m) => const {
                    'replicatedSample',
                    'lab:shared',
                    'researchShared',
                    'poster'
                  }.contains(m)))
            'lab:compared',
          if (json['experimentVersion'] == null &&
              (json['memories'] as List).contains('met:dateInvite'))
            'met:dateMeet',
          if (json['labRouteVersion'] == null &&
              (json['memories'] as List).contains('labEvidence') &&
              !(json['memories'] as List).contains('lab:joined'))
            'lab:joined'
        ]
        ..schedule = [for (final slot in (json['schedule'] as List).cast<String>()) _restoredActivity(slot)]
        ..messageId = json['messageId'] as String?
        ..messageSlot = (json['messageSlot'] as int?)?.clamp(1, 3)
        ..messageAp = json['messageAp'] as int?
        ..reply = json['reply'] as String?
        ..lastMetricChange =
            (json['lastMetricChange'] as Map?)?.cast<String, int>()
        ..ledger = [
          for (final row in json['ledger'] as List)
            (_restoredActivity((row as List)[0] as String), row[1] as String, row[2] as int),
        ]
        .._restoreProfessors(json);

  static String _restoredActivity(String id) => switch (id) {
        'womensDay' => 'readingCircle',
        'switch:womensDay' => 'switch:readingCircle',
        _ => id,
      };

  static int _restoredStudy(Map<String, dynamic> json) {
    final grades = (json['progress'] as Map).isNotEmpty
        ? json['progress'] as Map
        : json['transcript'] as Map;
    if (grades.isEmpty) return 65;
    return (grades.values.cast<int>().reduce((a, b) => a + b) / grades.length)
        .round();
  }

  static int _restoredEnergy(Map<String, dynamic> json) {
    if (json['demo'] == true && json['phase'] == 'plan') return maxEnergy;
    if (json['study'] == null && json['phase'] == 'message') {
      return (json['schedule'] as List).length.clamp(minEnergy, maxEnergy);
    }
    return (json['energy'] as int).clamp(minEnergy, maxEnergy);
  }

  Map<String, dynamic> toJson({bool includeCheckpoint = true}) => {
        'seed': seed,
        'demo': demo,
        'studentName': studentName,
        'gender': gender,
        'pronouns': pronouns,
        'researchTopic': researchTopic,
        'mentorCourse': mentorCourse,
        'mentorName': mentorName,
        'facultyNames': Map<String, String>.of(_facultyNames),
        if (studentHistory.isNotEmpty)
          'studentHistory': {
            for (final e in studentHistory.entries)
              e.key: [for (final item in e.value) item.toJson()]
          },
        if (dailyLife != null) 'dailyLife': dailyLife,
        if (facultyRequest != null) 'facultyRequest': facultyRequest!.toJson(),
        'professorEncounters': {
          for (final entry in professorEncounters.entries)
            entry.key: [entry.value.$1, entry.value.$2]
        },
        'relationships': relationships.toJson(),
        'pendingRelationship': pendingRelationship?.toJson(),
        if (completedCustomInvites.isNotEmpty)
          'completedCustomInvites': completedCustomInvites
              .map((key, value) => MapEntry(key, value.toJson())),
        'relationshipChange': relationshipChange,
        'session': session,
        'week': week,
        'phase': phase.name,
        'track': track,
        'targetCourse': targetCourse,
        'goal': goal,
        'grading': grading,
        'strategy': strategy.name,
        'energy': energy,
        'sanity': sanity,
        'study': study,
        'recentStudy': recentStudy,
        'requiredProgress': requiredProgress,
        if (deferredLab) 'deferredLab': true,
        if (includeCheckpoint) 'checkpoint': checkpoint,
        'research': research,
        'life': life,
        'pe': pe,
        'doingPe': doingPe,
        'waitlist': waitlist,
        if (rushWaitlist) 'rushWaitlist': true,
        'backup': backup,
        'fullCourse': fullCourse,
        'courses': courses,
        'progress': progress,
        'transcript': transcript,
        if (careerWeeks.isNotEmpty) 'careerWeeks': [for (final w in careerWeeks.values) w.toJson()],
        if (summerPaths.isNotEmpty) 'summerPaths': [for (final s in summerPaths.entries)
          {'year': s.key, 'path': s.value.path, 'showcase': s.value.showcase}],
        'labRouteVersion': 1,
        'experimentVersion': 1,
        'memories': memories,
        'schedule': schedule,
        'messageId': messageId,
        'messageAp': messageAp,
        'messageSlot': messageSlot,
        'reply': reply,
        'lastMetricChange': lastMetricChange,
        'ledger': [
          for (final (label, metric, value) in ledger) [label, metric, value]
        ],
      };
}
