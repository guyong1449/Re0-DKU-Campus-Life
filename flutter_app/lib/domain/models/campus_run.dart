import '../engine/campus_balance_config.dart';
import '../engine/campus_copy_config.dart';
import '../engine/scheduler.dart';
import 'campus_relationship.dart';
import 'campus_career.dart';
import 'campus_task_card.dart';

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

class IfRouteProgress {
  factory IfRouteProgress({
    int stage = 0,
    int pityCount = 0,
    bool declinedStage3 = false,
  }) =>
      IfRouteProgress._(
        stage: stage.clamp(0, 3),
        pityCount: pityCount < 0 ? 0 : pityCount,
        declinedStage3: declinedStage3,
      );

  const IfRouteProgress._({
    required this.stage,
    required this.pityCount,
    required this.declinedStage3,
  });

  factory IfRouteProgress.fromJson(Object? value) {
    final json = value is Map ? value : const <String, dynamic>{};
    return IfRouteProgress(
      stage: json['stage'] as int? ?? 0,
      pityCount: json['pityCount'] as int? ?? 0,
      declinedStage3: json['declinedStage3'] == true,
    );
  }

  final int stage;
  final int pityCount;
  final bool declinedStage3;

  Map<String, dynamic> toJson() => {
        'stage': stage,
        'pityCount': pityCount,
        'declinedStage3': declinedStage3,
      };
}

class CampusNetworkNode {
  CampusNetworkNode({
    int level = 0,
    int familiarityPoints = 0,
    Iterable<String> recentInteractions = const [],
    Iterable<int> pendingMilestoneLevels = const [],
  })  : _level = level.clamp(0, 6),
        _familiarityPoints = familiarityPoints < 0 ? 0 : familiarityPoints,
        recentInteractions = List.of(recentInteractions.take(6)),
        pendingMilestoneLevels = {
          for (final value in pendingMilestoneLevels)
            if (const {1, 2, 3, 4}.contains(value)) value,
        }.toList() {
    _level = _levelForPoints(_familiarityPoints)
        .clamp(_level, CampusNetworkBalance.maxLevel);
  }

  factory CampusNetworkNode.fromJson(Object? value) {
    final json = value is Map ? value : const <String, dynamic>{};
    return CampusNetworkNode(
      level: json['level'] as int? ?? 0,
      familiarityPoints: json['familiarityPoints'] as int? ?? 0,
      recentInteractions: CampusRun._restoredStringList(
        json['recentInteractions'],
      ),
      pendingMilestoneLevels: [
        if (json['pendingMilestoneLevels'] is List)
          for (final item in json['pendingMilestoneLevels'] as List)
            if (item is int) item,
      ],
    );
  }

  static const _thresholds = CampusNetworkBalance.levelThresholds;

  int _level;
  int _familiarityPoints;
  final List<String> recentInteractions;
  final List<int> pendingMilestoneLevels;

  int get level => _level;
  int get familiarityPoints => _familiarityPoints;

  void addInteraction(String actionId, {int points = 10}) {
    if (points <= 0) return;
    _familiarityPoints += points;
    _level = _levelForPoints(_familiarityPoints);
    recentInteractions
      ..add(actionId)
      ..removeRange(
          0, recentInteractions.length > 6 ? recentInteractions.length - 6 : 0);
  }

  int? consumePendingMilestone() {
    if (pendingMilestoneLevels.isEmpty) return null;
    return pendingMilestoneLevels.removeAt(0);
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'familiarityPoints': familiarityPoints,
        'recentInteractions': recentInteractions,
        'pendingMilestoneLevels': pendingMilestoneLevels,
      };

  static int _levelForPoints(int points) {
    var result = 0;
    for (var index = 1; index < _thresholds.length; index++) {
      if (points >= _thresholds[index]) result = index;
    }
    return result;
  }
}

class CampusPendingExtraEvent {
  CampusPendingExtraEvent({
    required this.eventId,
    required this.offeredWeek,
    required this.dueWeek,
    this.delayed = false,
  });

  final String eventId;
  final int offeredWeek;
  final int dueWeek;
  bool delayed;

  int remainingWeeks(int currentWeek) =>
      (dueWeek - currentWeek + 1).clamp(0, 24);

  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'offeredWeek': offeredWeek,
        'dueWeek': dueWeek,
        'delayed': delayed,
      };

  static CampusPendingExtraEvent? fromJson(Object? value) {
    if (value is! Map) return null;
    final eventId = value['eventId'];
    final offeredWeek = value['offeredWeek'];
    final dueWeek = value['dueWeek'];
    if (eventId is! String ||
        eventId.isEmpty ||
        offeredWeek is! int ||
        dueWeek is! int ||
        offeredWeek < 1 ||
        dueWeek < offeredWeek) {
      return null;
    }
    return CampusPendingExtraEvent(
      eventId: eventId,
      offeredWeek: offeredWeek.clamp(1, 24),
      dueWeek: dueWeek.clamp(offeredWeek, 24),
      delayed: value['delayed'] == true,
    );
  }
}

class CampusRun {
  CampusRun(this.seed, {this.demo = false, int campaignWeeks = 24})
      : campaignWeeks = campaignWeeks == 7 ? 7 : 24;

  CampusRun.fresh(this.seed, {int campaignWeeks = 24})
      : demo = false,
        campaignWeeks = campaignWeeks == 7 ? 7 : 24 {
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
  static const supportedMajorIds = {
    'amcs',
    'ds',
    'comp_design',
    'mol_bio',
    'materials',
    'env_sci',
    'behavioral',
    'econ_pe',
    'ppe',
    'inst_gov',
    'cultures_soc',
    'media_arts',
    'humanities',
    'global_china',
    'global_health',
  };
  static const maxEquippedItems = CampusModifierCaps.maxEquippedItems;
  final int seed;
  final bool demo;
  int campaignWeeks;
  String _majorId = 'amcs';
  String get majorId => _majorId;
  set majorId(String value) {
    _majorId = supportedMajorIds.contains(value) ? value : 'amcs';
  }

  List<String> enrolledCourseIds = [];
  bool get canEditCurrentCourses =>
      !demo &&
      (phase == CampusPhase.plan ||
          phase == CampusPhase.enroll ||
          courseSelectionOpen);
  bool get courseSelectionOpen =>
      !demo &&
      phase != CampusPhase.finale &&
      weekInSession == 1 &&
      (roguelikeCounters['actionSlot'] ?? 1) == 1 &&
      (roguelikeCounters['courseSelectionRequired'] == 1 ||
          (sessionIndex == 1 &&
              totalWeekPlayed == 1 &&
              enrolledCourseIds.isEmpty));
  Set<String> completedCourseIds = {};
  int _sessionIndex = 1;
  int get sessionIndex => _sessionIndex;

  /// The long campaign keeps ten saved sessions and five academic terms.
  static int termForSession(int session) => (session.clamp(1, 10) - 1) ~/ 2;

  static const _campaignTermEnds = [8, 12, 16, 20, 24];

  static int termForCampaignWeek(int week) =>
      _campaignTermEnds.indexWhere((end) => week.clamp(1, 24) <= end);

  static (int, int) campaignTermWeeks(int term) => (
        term == 0 ? 1 : _campaignTermEnds[term - 1] + 1,
        _campaignTermEnds[term]
      );

  int get campusActivityYear => campaignWeeks == 7
      ? switch (totalWeekPlayed) {
          <= 2 => 1,
          <= 4 => 2,
          _ => 3,
        }
      : switch (sessionIndex) {
          <= 2 => 1,
          <= 5 => 2,
          _ => 3,
        };

  bool get campusActivityFall =>
      campaignWeeks == 7 || termForSession(sessionIndex).isEven;

  set sessionIndex(int value) => _sessionIndex = value.clamp(1, 10);

  int _weekInSession = 1;
  int get weekInSession => _weekInSession;
  set weekInSession(int value) =>
      _weekInSession = value.clamp(1, campaignWeeks);

  int _totalWeekPlayed = 1;
  int get totalWeekPlayed => _totalWeekPlayed;
  set totalWeekPlayed(int value) =>
      _totalWeekPlayed = value.clamp(1, campaignWeeks);

  int _academic = 60;
  int get academic => _academic;
  set academic(int value) => _academic = value.clamp(0, 999);

  int _tech = 20;
  int get tech => _tech;
  set tech(int value) => _tech = value.clamp(0, 999);

  int _social = 30;
  int get social => _social;
  set social(int value) => _social = value.clamp(0, 999);

  int _money = 300;
  int get money => _money;
  set money(int value) => _money = value < 0 ? 0 : value;

  String? achievementRunId;
  int _totalMoneyEarned = 0;
  int get totalMoneyEarned => _totalMoneyEarned;
  set totalMoneyEarned(int value) {
    _totalMoneyEarned = value < 0 ? 0 : value;
  }

  String traitId = 'perfect_gpa';
  String? currentSeasonPlan;
  List<String> _equippedItemIds = [];
  List<String> ownedItemIds = [];
  Map<String, int> consumables = {};
  List<String> weeklyShopOfferIds = [];
  List<CampusTaskCard> taskBoard = [];
  CampusTaskCard? lockedTaskCard;
  int taskBoardWeek = 0;
  int nextTaskCardId = 1;
  int taskBoardRefreshWeek = 0;
  int taskBoardRefreshCount = 0;
  int dailyDropMisses = 0;
  int flowCombo = 0;
  int? lastCompletedTaskCardId;
  String? lastDailyDropItemId;
  bool lastDailyDropGuaranteed = false;
  String? lastSurpriseDropItemId;
  int scheduledRandomEventWeek = 0;
  List<String> scheduledRandomEventIds = [];
  List<CampusPendingExtraEvent> pendingExtraEvents = [];
  List<String> recentRandomEventIds = [];
  Map<String, int> randomEventPity = {};
  Map<String, IfRouteProgress> ifProgress = {};
  String? lockedIfRouteId;
  Map<String, CampusNetworkNode> socialNetwork = {};
  Map<String, CampusNetworkNode> crushTargets = {};
  Map<String, int> roguelikeCounters = {};
  Set<String> chosenSeasonPlans = {};
  String? enteredIfRouteId;
  List<String> enteredIfRouteIds = [];
  String? primaryEndingOverrideId;
  bool endingHintsEnabled = true;
  String studentName = '';
  String gender = 'unspecified';
  String pronouns = 'name';
  String? researchTopic;
  String? mentorCourse;
  String? mentorName;
  Map<String, List<CampusRelationshipEpisode>> studentHistory = {};
  final Map<String, String> contactNames = {};

  RelationshipCopy contactDisplayName(String id, RelationshipCopy fallback) {
    final custom = contactNames[id];
    return custom == null ? fallback : (custom, custom);
  }

  /// Seed-stable bilingual Chinese ("小+姓") or International classmate identity
  /// for any canonical peer / recurring contact / crush slot.
  bool? get playerIsWoman => switch (gender) {
        'woman' => true,
        'man' => false,
        _ => null,
      };

  CampusClassmateIdentity classmateIdentity(String id) =>
      CampusClassmateRoster.assignSlot(
        seed,
        id,
        roommateIsWoman: playerIsWoman,
      );

  /// Resolved display name for a classmate slot (respecting manual renames).
  RelationshipCopy classmateName(String id) {
    final identity = classmateIdentity(id);
    return contactDisplayName(id, (identity.en, identity.zh));
  }

  /// Resolved gender for a classmate slot (synced with international given names).
  bool? classmateIsWoman(String id) {
    final custom = contactNames[id];
    if (custom != null) {
      final fromCustom = CampusClassmateRoster.isWoman(custom);
      if (fromCustom != null) return fromCustom;
    }
    return classmateIdentity(id).isWoman;
  }

  /// Resolved visual heritage palette for a classmate slot.
  CampusNpcHeritage classmateHeritage(String id) {
    final custom = contactNames[id];
    if (custom != null) {
      final fromCustom = CampusClassmateRoster.heritageFor(custom);
      if (fromCustom != null) return fromCustom;
    }
    return classmateIdentity(id).heritage;
  }

  final Map<String, RelationshipCopy> professorEncounters = {};

  final Map<String, String> _facultyNames = {};
  // Insertion order is preserved in the saved faculty roster.
  int facultyAppearanceSlot(String name) {
    final values = _facultyNames.values.toList();
    final direct = values.indexOf(name);
    if (direct >= 0) return direct;
    return values.indexWhere((v) => CampusFacultyRoster.samePerson(v, name));
  }

  RelationshipCopy instructor(String course) {
    final custom = course == mentorCourse ? mentorName : null;
    if (custom != null) return CampusFacultyRoster.bilingualName(custom);
    return _assignedFaculty(course);
  }

  RelationshipCopy get visitingProfessor {
    final custom = relationships.contacts[CampusBond.mentor];
    return custom == null
        ? _assignedFaculty('@visitor')
        : CampusFacultyRoster.bilingualName(custom);
  }

  static bool? builtInFacultyIsWoman(String name) =>
      CampusFacultyRoster.isWoman(name);

  RelationshipCopy _assignedFaculty(String id) {
    final name = _facultyNames.putIfAbsent(id, () {
      const chineseFamily = CampusFacultyRoster.chineseSurnames;
      const chineseGiven = CampusFacultyRoster.chineseGivenNames;
      const family = CampusFacultyRoster.internationalSurnames;
      final givenKeys = CampusFacultyRoster.internationalGivenGender.keys;
      final used = {
        ..._facultyNames.values,
        if (mentorName != null) mentorName!,
        ...relationships.contacts.values
      };
      var first = seed;
      for (final unit in id.codeUnits) {
        first = (first * 31 + unit) & 0x7fffffff;
      }
      for (var attempt = 0;; attempt++) {
        final kind = (seed + _facultyNames.length) % 2;
        final group = (first + 37 * attempt) % 100;
        final index = group * 2 + (attempt < 100 ? kind : 1 - kind);
        final row = index ~/ 2;
        final name = index.isEven
            ? '${chineseFamily[row ~/ 10]}${chineseGiven[row % 10]}'
            : '${givenKeys.elementAt(row ~/ 10)} ${family[row % 10]}';
        if (!used.contains(name)) return name;
        // Imported catalogs may have more instructors than the built-in roster.
        if (attempt == 199) return '$name ($id)';
      }
    });
    return CampusFacultyRoster.bilingualName(name);
  }

  RelationshipCopy _restoredContact(RelationshipCopy old) {
    if (old == CampusBond.mentor.defaultContact) {
      return _assignedFaculty('@visitor');
    }
    if (old == ('Research mentor', '科研导师')) return _assignedFaculty('@mentor');
    const suffix = ' instructor';
    if (old.$1.endsWith(suffix)) {
      final course = old.$1.substring(0, old.$1.length - suffix.length);
      if (old.$2 == '$course 任课老师') return instructor(course);
    }
    if (old.$1 == old.$2) {
      return CampusFacultyRoster.bilingualName(old.$1);
    }
    return old;
  }

  CampusRelationshipEpisode? _restoreEpisode(CampusRelationshipEpisode? event) {
    if (event == null || event.bond != CampusBond.mentor) return event;
    final old = event.contact;
    final name = _restoredContact(old);
    if (old == name) return event;
    return CampusRelationshipEpisode(
        id: event.id,
        bond: event.bond,
        contact: name,
        title: event.title,
        message: (
          event.message.$1.replaceAll(old.$1, name.$1),
          event.message.$2.replaceAll(old.$2, name.$2)
        ),
        action: event.action,
        success: event.success,
        affinity: event.affinity);
  }

  void recordProfessor(CampusRelationshipEpisode? event) {
    if (event != null && event.bond == CampusBond.mentor) {
      professorEncounters['$round/${event.id}'] = event.contact;
    }
  }

  void _restoreProfessors(Map<String, dynamic> json) {
    final names = json['facultyNames'];
    if (names is Map) {
      _facultyNames.addAll({
        for (final entry in names.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String
      });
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
    if (mentorName case final String name) {
      return CampusFacultyRoster.bilingualName(name);
    }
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
  int _energy = maxEnergy;
  int get energy => _energy;
  set energy(int value) => _energy = value.clamp(
      0,
      CampusBalanceConfig.energyCapMaxBeforeAchievements +
          CampusAchievementBalance.energyMaxCap);

  List<String> get equippedItemIds => List.unmodifiable(_equippedItemIds);
  set equippedItemIds(Iterable<String> value) {
    _equippedItemIds = value.take(maxEquippedItems).toList();
  }

  bool equipItem(String itemId) {
    if (_equippedItemIds.contains(itemId)) return true;
    if (_equippedItemIds.length >= maxEquippedItems) return false;
    _equippedItemIds.add(itemId);
    return true;
  }

  bool unequipItem(String itemId) => _equippedItemIds.remove(itemId);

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
        count += week.triggers
            .where((trigger) => campusRecurringEventKey(trigger) == key)
            .length;
      }
    }
    if (id == 'peerChat') {
      count += studentHistory.values
          .expand((h) => h)
          .where((e) => e.id.startsWith('meet:'))
          .length;
    }
    if (id == 'dragonBoat') {
      count += memories.where((m) => m.startsWith('summerFestival:')).length;
    }
    return count +
        earlier
            .toSet()
            .where(
                (other) => other != id && campusRecurringEventKey(other) == key)
            .length;
  }

  int sceneSeenCount(String source) =>
      roguelikeCounters['sceneSeen:$source'] ?? 0;

  int markSceneSeen(String source) {
    final count = sceneSeenCount(source) + 1;
    roguelikeCounters['sceneSeen:$source'] = count;
    return count;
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

  int get highestCrushLevel => crushTargets.values.fold<int>(
        0,
        (highest, node) => node.level > highest ? node.level : highest,
      );

  bool get _hasTargetedRomanticChoice =>
      memories.any((memory) => memory.startsWith('mem:romantic_choice:')) ||
      studentHistory.entries.any((entry) => entry.value.any((event) =>
          event.romanticOutcome == 'date' || event.id.endsWith(':dating')));

  bool hasRomanticChoiceFor(String contactId) =>
      memories.contains('mem:romantic_choice:$contactId') ||
      (studentHistory[contactId]?.any((event) =>
              event.romanticOutcome == 'date' ||
              event.id.endsWith(':dating')) ??
          false) ||
      (!_hasTargetedRomanticChoice &&
          contactId == CampusClassmateRoster.primaryCrushSlot &&
          memories.contains('mem:romantic_choice'));

  bool stayedFriendsWith(String contactId) =>
      memories.contains('mem:stayed_friends:$contactId') ||
      (contactId == CampusClassmateRoster.primaryCrushSlot &&
          memories.contains('mem:stayed_friends')) ||
      (!hasRomanticChoiceFor(contactId) &&
          (studentHistory[contactId]?.any((event) =>
                  event.romanticOutcome == 'rejection' ||
                  event.id.endsWith(':friends')) ??
              false));

  bool get hasRomanticChoice =>
      memories.contains('mem:romantic_choice') ||
      memories.any((memory) => memory.startsWith('mem:romantic_choice:')) ||
      studentHistory.values.expand((events) => events).any(
            (event) =>
                event.romanticOutcome == 'date' || event.id.endsWith(':dating'),
          );

  bool get stayedFriends =>
      memories.contains('mem:stayed_friends') ||
      (!hasRomanticChoice &&
          studentHistory.values.expand((events) => events).any(
                (event) => event.id.endsWith(':friends'),
              ));

  String? get romanceRouteContactId {
    String? bestId;
    var bestPoints = -1;
    for (final entry in crushTargets.entries) {
      final node = entry.value;
      if (node.level < 3 ||
          !hasRomanticChoiceFor(entry.key) ||
          stayedFriendsWith(entry.key)) {
        continue;
      }
      if (node.familiarityPoints > bestPoints) {
        bestId = entry.key;
        bestPoints = node.familiarityPoints;
      }
    }
    return bestId;
  }

  bool get inRomanceRoute => romanceRouteContactId != null;

  int get lv2ContactCount =>
      socialNetwork.values.where((node) => node.level >= 2).length;

  int get lv3ContactCount =>
      socialNetwork.values.where((node) => node.level >= 3).length;

  RelationshipCopy get _storyCompanionPair {
    if (inRomanceRoute) {
      final manual = relationships.contacts[CampusBond.romance];
      if (manual != null && manual.trim().isNotEmpty) return (manual, manual);
      return classmateName(romanceRouteContactId!);
    }
    String? bestId;
    var bestScore = -1;
    for (final slot in CampusClassmateRoster.canonicalSlots) {
      if (slot == 'crush') continue;
      final score = (socialNetwork[slot]?.familiarityPoints ?? 0) +
          (studentHistory[slot]?.length ?? 0) * 3;
      if (score > bestScore && score > 0) {
        bestScore = score;
        bestId = slot;
      }
    }
    if (bestId != null) return classmateName(bestId);
    final manual = relationships.contacts[CampusBond.friendship];
    if (manual != null && manual.trim().isNotEmpty) return (manual, manual);
    return classmateName('che');
  }

  String get storyCompanionName => _storyCompanionPair.$2;
  String get storyCompanionNameEn => _storyCompanionPair.$1;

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

  factory CampusRun.fromJson(Map<String, dynamic> json) => CampusRun(
      json['seed'] as int,
      demo: json['demo'] == true,
      campaignWeeks: json['campaignWeeks'] as int? ?? 24)
    ..majorId = _restoredMajorId(json['majorId'])
    ..enrolledCourseIds = _restoredStringList(json['enrolledCourseIds'])
    ..completedCourseIds =
        _restoredStringList(json['completedCourseIds']).toSet()
    ..sessionIndex = (json['sessionIndex'] as int? ?? 1).clamp(1, 10)
    ..weekInSession = json['weekInSession'] as int? ?? 1
    ..totalWeekPlayed = json['totalWeekPlayed'] as int? ?? 1
    ..academic = (json['academic'] as int? ?? 60).clamp(0, 999)
    ..tech = (json['tech'] as int? ?? 20).clamp(0, 999)
    ..social = (json['social'] as int? ?? 30).clamp(0, 999)
    ..money = json['money'] as int? ?? 300
    ..achievementRunId = json['achievementRunId'] as String?
    ..totalMoneyEarned = json['totalMoneyEarned'] as int? ?? 0
    ..traitId = json['traitId'] as String? ?? 'perfect_gpa'
    ..currentSeasonPlan = json['currentSeasonPlan'] as String?
    ..equippedItemIds = _restoredStringList(json['equippedItemIds'])
    ..ownedItemIds = _restoredStringList(json['ownedItemIds'])
    ..consumables = _restoredStringIntMap(json['consumables'])
    ..weeklyShopOfferIds = _restoredStringList(json['weeklyShopOfferIds'])
    ..taskBoard = [
      if (json['taskBoard'] is List)
        for (final value in json['taskBoard'] as List)
          CampusTaskCard.fromJson(value),
    ]
    ..lockedTaskCard = json['lockedTaskCard'] == null
        ? null
        : CampusTaskCard.fromJson(json['lockedTaskCard'])
    ..taskBoardWeek = json['taskBoardWeek'] as int? ?? 0
    ..nextTaskCardId = json['nextTaskCardId'] as int? ?? 1
    ..taskBoardRefreshWeek = json['taskBoardRefreshWeek'] as int? ?? 0
    ..taskBoardRefreshCount = json['taskBoardRefreshCount'] as int? ?? 0
    ..dailyDropMisses = json['dailyDropMisses'] as int? ?? 0
    ..flowCombo = (json['flowCombo'] as int? ?? 0)
        .clamp(0, CampusSparkAndTaskBalance.maxFlowCombo)
    ..lastCompletedTaskCardId = json['lastCompletedTaskCardId'] as int?
    ..lastDailyDropItemId = json['lastDailyDropItemId'] as String?
    ..lastDailyDropGuaranteed = json['lastDailyDropGuaranteed'] == true
    ..lastSurpriseDropItemId = json['lastSurpriseDropItemId'] as String?
    ..scheduledRandomEventWeek =
        (json['scheduledRandomEventWeek'] as int? ?? 0).clamp(0, 24)
    ..scheduledRandomEventIds =
        _restoredStringList(json['scheduledRandomEventIds'])
    ..pendingExtraEvents = [
      if (json['pendingExtraEvents'] is List)
        for (final value in json['pendingExtraEvents'] as List)
          if (CampusPendingExtraEvent.fromJson(value) case final pending?)
            pending,
    ]
    ..recentRandomEventIds = _restoredStringList(json['recentRandomEventIds'])
    ..randomEventPity = _restoredStringIntMap(json['randomEventPity'])
    ..ifProgress = _restoredIfProgress(json['ifProgress'])
    ..lockedIfRouteId = json['lockedIfRouteId'] as String?
    ..socialNetwork = _restoredNetworkNodes(json['socialNetwork'])
    ..crushTargets = _restoredNetworkNodes(json['crushTargets'])
    ..roguelikeCounters = _restoredStringIntMap(json['roguelikeCounters'])
    ..chosenSeasonPlans = _restoredStringList(json['chosenSeasonPlans']).toSet()
    ..enteredIfRouteId = json['enteredIfRouteId'] as String?
    ..enteredIfRouteIds = _restoredEnteredIfRouteIds(
        json['enteredIfRouteIds'], json['enteredIfRouteId'] as String?)
    ..primaryEndingOverrideId = json['primaryEndingOverrideId'] as String?
    ..endingHintsEnabled = json['endingHintsEnabled'] as bool? ?? true
    ..studentName = validStudentName(json['studentName']) ?? ''
    ..gender = validGender(json['gender'])
    ..pronouns = validPronouns(json['pronouns'])
    ..researchTopic = relationshipText(json['researchTopic'], 80)
    ..mentorCourse = relationshipText(json['mentorCourse'], 32)
    ..mentorName = relationshipText(json['mentorName'], 24)
    ..relationships = CampusRelationships.fromJson(json['relationships'])
    ..contactNames.addAll({
      if (json['contactNames'] case final Map names)
        for (final entry in names.entries)
          if (entry.key is String)
            if (relationshipText(entry.value, 24) case final name?)
              entry.key as String: name,
    })
    ..studentHistory = {
      for (final entry in (json['studentHistory'] as Map? ?? {}).entries)
        if (entry.value is List)
          entry.key as String: [
            for (final raw in entry.value as List)
              if (CampusRelationshipEpisode.fromJson(raw) case final episode?)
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
    ..strategy = SchedulingStrategy.values.byName(json['strategy'] as String)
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
      for (final item
          in (json['careerWeeks'] as List? ?? const []).whereType<Map>())
        MapEntry(item['round'] as int, CampusCareerWeek.fromJson(item)),
    ])
    ..summerPaths.addEntries([
      for (final item
          in (json['summerPaths'] as List? ?? const []).whereType<Map>())
        MapEntry(item['year'] as int,
            (path: item['path'] as String, showcase: item['showcase'] == true)),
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
    ..schedule = [
      for (final slot in (json['schedule'] as List).cast<String>())
        _restoredActivity(slot)
    ]
    ..messageId = json['messageId'] as String?
    ..messageSlot = (json['messageSlot'] as int?)?.clamp(1, 3)
    ..messageAp = json['messageAp'] as int?
    ..reply = json['reply'] as String?
    ..lastMetricChange = (json['lastMetricChange'] as Map?)?.cast<String, int>()
    ..ledger = [
      for (final row in json['ledger'] as List)
        (
          _restoredActivity((row as List)[0] as String),
          row[1] as String,
          row[2] as int
        ),
    ]
    .._restoreProfessors(json);

  static String _restoredActivity(String id) => switch (id) {
        'womensDay' => 'readingCircle',
        'switch:womensDay' => 'switch:readingCircle',
        _ => id,
      };

  static String _restoredMajorId(Object? value) =>
      value is String && supportedMajorIds.contains(value) ? value : 'amcs';

  static List<String> _restoredEnteredIfRouteIds(
    Object? listValue,
    String? legacySingle,
  ) {
    final restored = _restoredStringList(listValue);
    if (legacySingle != null && !restored.contains(legacySingle)) {
      restored.add(legacySingle);
    }
    return restored;
  }

  static List<String> _restoredStringList(Object? value) => [
        if (value is List)
          for (final item in value)
            if (item is String) item,
      ];

  static Map<String, int> _restoredStringIntMap(Object? value) => {
        if (value is Map)
          for (final entry in value.entries)
            if (entry.key is String && entry.value is int)
              entry.key as String: entry.value as int,
      };

  static Map<String, IfRouteProgress> _restoredIfProgress(Object? value) => {
        if (value is Map)
          for (final entry in value.entries)
            if (entry.key is String)
              entry.key as String: IfRouteProgress.fromJson(entry.value),
      };

  static Map<String, CampusNetworkNode> _restoredNetworkNodes(Object? value) =>
      {
        if (value is Map)
          for (final entry in value.entries)
            if (entry.key is String)
              entry.key as String: CampusNetworkNode.fromJson(entry.value),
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
    if (_hasRoguelikeState(json)) {
      return (json['energy'] as int? ?? 80).clamp(0, 146);
    }
    return (json['energy'] as int).clamp(minEnergy, maxEnergy);
  }

  static bool _hasRoguelikeState(Map<String, dynamic> json) => const {
        'majorId',
        'enrolledCourseIds',
        'sessionIndex',
        'academic',
        'tech',
        'traitId',
        'ifProgress',
      }.any(json.containsKey);

  Map<String, dynamic> toJson({bool includeCheckpoint = true}) => {
        'seed': seed,
        'demo': demo,
        'campaignWeeks': campaignWeeks,
        'majorId': majorId,
        'enrolledCourseIds': enrolledCourseIds,
        'completedCourseIds': completedCourseIds.toList(),
        'sessionIndex': sessionIndex,
        'weekInSession': weekInSession,
        'totalWeekPlayed': totalWeekPlayed,
        'academic': academic,
        'tech': tech,
        'social': social,
        'money': money,
        if (achievementRunId != null) 'achievementRunId': achievementRunId,
        'totalMoneyEarned': totalMoneyEarned,
        'traitId': traitId,
        'currentSeasonPlan': currentSeasonPlan,
        'equippedItemIds': equippedItemIds,
        'ownedItemIds': ownedItemIds,
        'consumables': consumables,
        'weeklyShopOfferIds': weeklyShopOfferIds,
        'taskBoard': [for (final card in taskBoard) card.toJson()],
        'lockedTaskCard': lockedTaskCard?.toJson(),
        'taskBoardWeek': taskBoardWeek,
        'nextTaskCardId': nextTaskCardId,
        'taskBoardRefreshWeek': taskBoardRefreshWeek,
        'taskBoardRefreshCount': taskBoardRefreshCount,
        'dailyDropMisses': dailyDropMisses,
        'flowCombo': flowCombo,
        'lastCompletedTaskCardId': lastCompletedTaskCardId,
        'lastDailyDropItemId': lastDailyDropItemId,
        'lastDailyDropGuaranteed': lastDailyDropGuaranteed,
        'lastSurpriseDropItemId': lastSurpriseDropItemId,
        'scheduledRandomEventWeek': scheduledRandomEventWeek,
        'scheduledRandomEventIds': scheduledRandomEventIds,
        'pendingExtraEvents': [
          for (final pending in pendingExtraEvents) pending.toJson(),
        ],
        'recentRandomEventIds': recentRandomEventIds,
        'randomEventPity': randomEventPity,
        'ifProgress': ifProgress.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'lockedIfRouteId': lockedIfRouteId,
        'socialNetwork': socialNetwork.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'crushTargets': crushTargets.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'roguelikeCounters': roguelikeCounters,
        'chosenSeasonPlans': chosenSeasonPlans.toList(),
        'enteredIfRouteId': enteredIfRouteId,
        'enteredIfRouteIds': enteredIfRouteIds,
        if (primaryEndingOverrideId != null)
          'primaryEndingOverrideId': primaryEndingOverrideId,
        'endingHintsEnabled': endingHintsEnabled,
        'studentName': studentName,
        'gender': gender,
        'pronouns': pronouns,
        'researchTopic': researchTopic,
        'mentorCourse': mentorCourse,
        'mentorName': mentorName,
        'facultyNames': Map<String, String>.of(_facultyNames),
        if (contactNames.isNotEmpty) 'contactNames': Map.of(contactNames),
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
        if (careerWeeks.isNotEmpty)
          'careerWeeks': [for (final w in careerWeeks.values) w.toJson()],
        if (summerPaths.isNotEmpty)
          'summerPaths': [
            for (final s in summerPaths.entries)
              {
                'year': s.key,
                'path': s.value.path,
                'showcase': s.value.showcase
              }
          ],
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
