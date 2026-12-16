import 'dart:math' as math;

import 'campus_run_counters.dart';
import '../engine/campus_balance_config.dart';
import '../engine/campus_copy_config.dart';
import '../engine/campus_fallback_policy.dart';
import '../engine/campus_item_catalog.dart';
import '../engine/campus_social.dart'
    show campusMetClassmateIds, campusRecurringContacts;
import 'campus_action_error.dart';
import '../engine/campus_task_board.dart' show campusTaskTemplates;
import 'campus_actor_profile.dart';
import 'campus_appearance.dart';
import 'campus_faculty_directory.dart';
import 'campus_person.dart';
import 'campus_relationship.dart';
import 'campus_career.dart';
import 'campus_task_card.dart';

export 'campus_actor_profile.dart';
export 'campus_person.dart';

part 'campus_run_records.dart';
part 'campus_run_codec.dart';
part 'campus_run_faculty.dart';


enum CampusPhase { plan, finale }

class CampusRun {
  CampusRun(
    this.seed, {
    this.demo = false,
    int campaignWeeks = CampusBalanceConfig.fullCampaignWeeks,
  }) : campaignWeeks =
            campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks
                ? CampusBalanceConfig.sprintCampaignWeeks
                : CampusBalanceConfig.fullCampaignWeeks;

  CampusRun.fresh(
    this.seed, {
    int campaignWeeks = CampusBalanceConfig.fullCampaignWeeks,
  })  : demo = false,
        campaignWeeks =
            campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks
                ? CampusBalanceConfig.sprintCampaignWeeks
                : CampusBalanceConfig.fullCampaignWeeks {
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
    'undecided',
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
    if (!supportedMajorIds.contains(value)) {
      CampusFallbackPolicy.failMissingConfig(
        'run.major',
        'Unknown majorId "$value"',
      );
    }
    _majorId = value;
  }

  List<String> enrolledCourseIds = [];
  bool get canEditCurrentCourses =>
      !demo &&
      (phase == CampusPhase.plan ||
          courseSelectionOpen);
  bool get courseSelectionOpen =>
      !demo &&
      phase != CampusPhase.finale &&
      (enrolledCourseIds.isEmpty ||
          (counters.actionSlot == 1 && counters.courseSelectionRequired));
  Set<String> completedCourseIds = {};
  int _sessionIndex = 1;
  int get sessionIndex => _sessionIndex;

  /// The long campaign keeps ten saved sessions and five academic terms.
  static int termForSession(int session) => (session.clamp(1, 10) - 1) ~/ 2;

  static const _campaignTermEnds = [8, 12, 16, 20, 24];

  static int termForCampaignWeek(int week) => _campaignTermEnds.indexWhere(
      (end) => week.clamp(1, CampusBalanceConfig.fullCampaignWeeks) <= end);

  static (int, int) campaignTermWeeks(int term) => (
        term == 0 ? 1 : _campaignTermEnds[term - 1] + 1,
        _campaignTermEnds[term]
      );

  int get campusActivityYear =>
      campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks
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
      campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks ||
      termForSession(sessionIndex).isEven;

  set sessionIndex(int value) => _sessionIndex = value.clamp(1, 10);

  int _weekInSession = 1;
  int get weekInSession => _weekInSession;
  set weekInSession(int value) =>
      _weekInSession = value.clamp(1, campaignWeeks);

  int _totalWeekPlayed = 1;
  int get totalWeekPlayed => _totalWeekPlayed;
  set totalWeekPlayed(int value) =>
      _totalWeekPlayed = value.clamp(1, campaignWeeks);

  int _academic = CampusBalanceConfig.defaultStartingAcademic;
  int get academic => _academic;
  set academic(int value) => _academic = value.clamp(0, CampusBalanceConfig.maxCoreStat);

  int _tech = CampusBalanceConfig.defaultStartingTech;
  int get tech => _tech;
  set tech(int value) => _tech = value.clamp(0, CampusBalanceConfig.maxCoreStat);

  int _social = CampusBalanceConfig.defaultStartingSocial;
  int get social => _social;
  set social(int value) => _social = value.clamp(0, CampusBalanceConfig.maxCoreStat);

  int _money = CampusBalanceConfig.defaultStartingMoney;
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
  Set<String> crushIds = {};
  int romancePartnerLimit = CampusNetworkBalance.defaultRomancePartnerLimit;
  Map<String, int> roguelikeCounters = {};
  CampusRunCounters get counters => CampusRunCounters(roguelikeCounters);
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
  final List<String> researchMentorKeys = [];
  Map<String, List<CampusRelationshipEpisode>> studentHistory = {};
  final Map<String, String> contactNames = {};
  final Map<String, String> contactRoles = {};
  final Map<String, String> contactLooks = {};
  final Map<String, String> contactGenders = {};
  final Map<String, CampusContactSpriteOverride> contactSprites = {};
  final Map<String, CampusCustomPortrait> contactPortraits = {};

  /// Maps each sessionIndex (1..10) to the canonical classmate ID uniquely bound
  /// as the roommate for that semester/session.
  final Map<int, String> roommateBySession = {};

  String get activeRoommateId {
    final direct = roommateBySession[sessionIndex];
    if (direct != null && direct.isNotEmpty) return direct;
    for (var s = sessionIndex - 1; s >= 1; s--) {
      final prev = roommateBySession[s];
      if (prev != null && prev.isNotEmpty) return prev;
    }
    return 'roommate';
  }

  bool isCurrentRoommate(String id) {
    final canonical = canonicalContactId(id);
    return canonical.isNotEmpty && canonical == activeRoommateId;
  }

  bool isSameGenderAsPlayer(String id) {
    final playerWoman = playerIsWoman;
    if (playerWoman == null) return true;
    final targetWoman = contactIsWoman(id);
    return targetWoman != null && targetWoman == playerWoman;
  }

  bool canBeRoommate(String id) {
    final canonical = canonicalContactId(id);
    if (canonical.isEmpty || canonical.startsWith('professor:')) {
      return false;
    }
    return isSameGenderAsPlayer(canonical);
  }

  /// All already-known same-gender classmates eligible to be selected as the
  /// new semester's roommate (always includes current roommate if same-gender).
  List<String> eligibleSameSexRoommateFriendIds() {
    final seen = <String>{};
    final result = <String>[];
    void addIfEligible(String rawId) {
      final canonical = canonicalContactId(rawId);
      if (canonical.isEmpty ||
          canonical.startsWith('professor:') ||
          !seen.add(canonical)) {
        return;
      }
      if (canBeRoommate(canonical)) {
        result.add(canonical);
      }
    }

    addIfEligible(activeRoommateId);
    for (final id in campusMetClassmateIds(this)) {
      addIfEligible(id);
    }
    for (final id in roommateBySession.values) {
      addIfEligible(id);
    }
    return List<String>.unmodifiable(result);
  }

  /// Allocates a fresh dynamic roommate slot ID (`roommate_s<session>`) that
  /// has not been used yet in this run and strictly matches player gender.
  String allocateRandomNewRoommateId({int? forSession}) {
    final targetSession = (forSession ?? sessionIndex).clamp(2, 10);
    final used = <String>{
      ...roommateBySession.values,
      ...socialNetwork.keys,
      ...studentHistory.keys,
      activeRoommateId,
    };
    var candidate = 'roommate_s$targetSession';
    var attempt = 1;
    while (used.contains(candidate)) {
      attempt++;
      candidate = 'roommate_s${targetSession}_$attempt';
    }
    if (!canBeRoommate(candidate)) {
      throw StateError(
        'Allocated roommate "$candidate" does not match player gender "$gender".',
      );
    }
    return candidate;
  }

  /// Binds a unique same-gender roommate for [session] (either a known
  /// same-gender friend, a newly allocated same-gender roommate, or keeping
  /// the current same-gender roommate). Rejects opposite-gender candidates.
  String bindRoommateForSession({
    required int session,
    String? friendId,
    bool randomNew = false,
  }) {
    final targetSession = session.clamp(1, 10);
    if (randomNew) {
      final newId = allocateRandomNewRoommateId(forSession: targetSession);
      roommateBySession[targetSession] = newId;
      socialNetwork.putIfAbsent(newId, CampusNetworkNode.new);
      return newId;
    }
    if (friendId != null && friendId.trim().isNotEmpty) {
      final canonical = canonicalContactId(friendId);
      if (canonical.isEmpty || canonical.startsWith('professor:')) {
        throw const CampusActionError(
          'Choose a valid classmate as your roommate',
          '请选择有效的同性同学作为舍友',
        );
      }
      if (!canBeRoommate(canonical)) {
        throw const CampusActionError(
          'Roommates must be the same gender as you',
          '舍友只能选择同性同学',
        );
      }
      final isKnown = canonical == activeRoommateId ||
          canonical == 'roommate' ||
          hasMetClassmate(canonical) ||
          roommateBySession.values.contains(canonical);
      if (!isKnown) {
        throw const CampusActionError(
          'Choose a classmate you already know as your roommate',
          '请选择已认识的同性朋友作为舍友',
        );
      }
      roommateBySession[targetSession] = canonical;
      socialNetwork.putIfAbsent(canonical, CampusNetworkNode.new);
      return canonical;
    }
    final current = activeRoommateId;
    if (!canBeRoommate(current)) {
      return bindRoommateForSession(session: targetSession, randomNew: true);
    }
    roommateBySession[targetSession] = current;
    return current;
  }

  /// Ensures the active roommate always matches [playerIsWoman] after a
  /// player gender change.
  void ensureActiveRoommateMatchesPlayerGender() {
    final playerWoman = playerIsWoman;
    if (playerWoman == null) return;
    final current = activeRoommateId;
    if (CampusClassmateRoster.isRoommateSlot(current)) {
      final genderOverride = contactGenderOverrideIsWoman(current);
      if (genderOverride != null && genderOverride != playerWoman) {
        contactGenders.remove(current);
      }
      final look = customLookFor(current);
      if (look != null && look.isWoman != playerWoman) {
        contactLooks.remove(current);
      }
    }
    if (!canBeRoommate(current)) {
      final fallbackSession = sessionIndex <= 1 ? 2 : sessionIndex;
      final newId = allocateRandomNewRoommateId(forSession: fallbackSession);
      roommateBySession[sessionIndex] = newId;
      socialNetwork.putIfAbsent(newId, CampusNetworkNode.new);
    }
  }

  CampusPersonRegistry get people => CampusPersonRegistry(this);
  CampusPerson person(String id) => people.require(id);

  static String canonicalContactId(String id) {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('professor:')) {
      final key = trimmed.substring(10).trim();
      return 'professor:${CampusFacultyDirectory.find(key)?.nameZh ?? key}';
    }
    if (trimmed.startsWith('contact-')) {
      return canonicalContactId(trimmed.substring(8));
    }
    if (trimmed.startsWith('peer:')) {
      return canonicalContactId(trimmed.substring(5));
    }
    return CampusClassmateRoster.normalizeCrushId(
      CampusClassmateRoster.normalizeClassmateSlot(trimmed),
    );
  }

  String? contactGenderOverride(String id) {
    final canonical = canonicalContactId(id);
    final raw = contactGenders[canonical] ??
        contactGenders[id] ??
        (canonical == CampusClassmateRoster.primaryCrushSlot
            ? contactGenders['crush']
            : null);
    final trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  bool? contactGenderOverrideIsWoman(String id) =>
      switch (contactGenderOverride(id)) {
        'woman' => true,
        'man' => false,
        _ => null,
      };

  bool? contactIsWoman(String id) {
    final canonical = canonicalContactId(id);
    if (playerIsWoman != null &&
        (isCurrentRoommate(canonical) ||
            CampusClassmateRoster.isRoommateSlot(canonical))) {
      return playerIsWoman;
    }
    final override = contactGenderOverrideIsWoman(id);
    if (override != null) return override;
    if (canonical.startsWith('professor:')) {
      final profKey = canonical.substring(10);
      final rawName = knownProfessors()[profKey]?.name.$1 ?? profKey;
      return builtInFacultyIsWoman(rawName) ?? builtInFacultyIsWoman(profKey);
    }
    if (!CampusClassmateRoster.isRegisteredSlot(canonical)) {
      return customLookFor(canonical)?.isWoman;
    }
    return customLookFor(canonical)?.isWoman ??
        classmateIdentity(canonical).isWoman;
  }

  String displayNameFor(String id, {required bool chinese}) {
    final canonical = canonicalContactId(id);
    final custom = contactNames[canonical] ?? contactNames[id];
    if (custom != null && custom.trim().isNotEmpty) return custom.trim();
    if (canonical.startsWith('professor:')) {
      final pair = professorDisplayName(canonical);
      return chinese ? pair.$2 : pair.$1;
    }
    if (!CampusClassmateRoster.isRegisteredSlot(canonical)) {
      return canonical;
    }
    final pair = classmateName(canonical);
    return chinese ? pair.$2 : pair.$1;
  }

  CampusPortraitLook? customLookFor(String id) {
    final canonical = canonicalContactId(id);
    final raw = contactLooks[canonical] ??
        contactLooks[id] ??
        (canonical == CampusClassmateRoster.primaryCrushSlot
            ? contactLooks['crush']
            : null);
    if (raw == null || raw.isEmpty) return null;
    for (final look in CampusPortraitLook.values) {
      if (look.name == raw) return look;
    }
    return null;
  }

  CampusContactSpriteOverride? customSpriteFor(String id) {
    final canonical = canonicalContactId(id);
    final manual = contactSprites[canonical] ??
        contactSprites[id] ??
        (canonical == CampusClassmateRoster.primaryCrushSlot
            ? contactSprites['crush']
            : null);
    if (!canonical.startsWith('professor:')) return manual;
    final base = CampusFacultyDirectory.find(canonical)?.sprite;
    if (base == null) return manual;
    if (manual == null) return base;
    return base.copyWith(
      hairStyle: manual.hairStyle,
      hairColorHex: manual.hairColorHex,
      clothes: manual.clothes,
      outfitIndex: manual.outfitIndex,
      bag: manual.bag,
      glasses: manual.glasses,
      glassesShape: manual.glassesShape,
      facialHair: manual.facialHair,
      skinColorHex: manual.skinColorHex,
      shirtColorHex: manual.shirtColorHex,
      collarColorHex: manual.collarColorHex,
      irisColorHex: manual.irisColorHex,
      bagColorHex: manual.bagColorHex,
      clearCustomShirt: manual.outfitIndex != null &&
          manual.shirtColorHex == null && manual.collarColorHex == null,
    );
  }

  CampusCustomPortrait? customPortraitFor(String id) {
    final canonical = canonicalContactId(id);
    final portrait = contactPortraits[canonical] ??
        contactPortraits[id] ??
        (canonical == CampusClassmateRoster.primaryCrushSlot
            ? contactPortraits['crush']
            : null);
    return portrait != null && portrait.isValid ? portrait : null;
  }

  /// Single source of truth for whether the player has already met/unlocked a classmate.
  bool hasMetClassmate(String id) {
    final canonical = CampusClassmateRoster.normalizeClassmateSlot(id);
    return (studentHistory[canonical]?.isNotEmpty ?? false) ||
        ((socialNetwork[canonical]?.familiarityPoints ?? 0) > 0) ||
        crushIds.contains(canonical) ||
        (CampusClassmateRoster.isDynamicRoommateSlot(canonical) &&
            roommateBySession.values.contains(canonical)) ||
        contactNames.containsKey(canonical) ||
        contactRoles.containsKey(canonical) ||
        customLookFor(canonical) != null ||
        customSpriteFor(canonical) != null ||
        customPortraitFor(canonical) != null;
  }

  /// Includes legacy course and customization candidates used by gameplay.
  Map<String, ({RelationshipCopy name, Set<String> courses})> knownProfessors() =>
      _professors(metOnly: false);

  /// The people page requires attendance, an interaction or a mentorship.
  Map<String, ({RelationshipCopy name, Set<String> courses})> metProfessors() =>
      _professors(metOnly: true);

  Map<String, ({RelationshipCopy name, Set<String> courses})> _professors({
    required bool metOnly,
  }) {
    final result = <String, ({RelationshipCopy name, Set<String> courses})>{};

    void addProfessor(String key, RelationshipCopy name, [String? course]) {
      final faculty = CampusFacultyDirectory.find(key);
      final trimmedKey = faculty?.nameZh ?? key.trim();
      if (faculty != null) name = (faculty.nameEn, faculty.nameZh);
      if (trimmedKey.isEmpty ||
          isCampusSceneOnlyActorKey('professor:$trimmedKey')) {
        return;
      }
      final entry = result.putIfAbsent(
        trimmedKey,
        () => (name: name, courses: <String>{}),
      );
      if (course != null && course.isNotEmpty) {
        entry.courses.add(course);
      }
    }

    if (!metOnly) {
      for (final course in {
        ...enrolledCourseIds,
        ...completedCourseIds,
        ...courses,
        ...transcript.keys,
      }) {
        final name = instructor(course);
        if (CampusFacultyDirectory.find(name.$2) != null) continue;
        addProfessor(name.$2, name, course);
      }
    }
    for (final entry in _attendedFacultyCourses.entries) {
      if (!metOnly && CampusFacultyDirectory.find(entry.key) == null) continue;
      final name = CampusFacultyRoster.bilingualName(entry.key);
      for (final course in entry.value) {
        addProfessor(name.$2, name, course);
      }
    }
    for (final entry in studentHistory.entries) {
      if (!entry.key.startsWith('professor:') || entry.value.isEmpty) continue;
      final profKey = entry.key.substring('professor:'.length);
      addProfessor(profKey, entry.value.last.contact);
    }
    for (final name in professorEncounters.values) {
      addProfessor(name.$2, name);
    }
    if (mentorCourse case final String course when course.isNotEmpty) {
      final name = instructor(course);
      addProfessor(name.$2, name, course);
    }
    if (mentorName case final String rawName when rawName.trim().isNotEmpty) {
      final name = CampusFacultyRoster.bilingualName(rawName.trim());
      addProfessor(name.$2, name, mentorCourse);
    }
    if (hasResearchMentor) {
      final name = contact(CampusBond.mentor);
      addProfessor(name.$2, name, mentorCourse);
    }
    for (final rawKey in researchMentorKeys) {
      final profKey = _normalizeProfessorKey(rawKey).trim();
      if (profKey.isEmpty) continue;
      final name = CampusFacultyRoster.bilingualName(profKey);
      addProfessor(name.$2, name);
    }
    if (metOnly) return result;
    for (final id in {
      ...contactNames.keys,
      ...contactRoles.keys,
      ...contactLooks.keys,
      ...contactGenders.keys,
      ...contactSprites.keys,
      ...contactPortraits.keys,
    }) {
      if (!id.startsWith('professor:')) continue;
      final profKey = id.substring('professor:'.length).trim();
      if (CampusFacultyDirectory.find(profKey) != null) continue;
      if (profKey.isEmpty) continue;
      final name = CampusFacultyRoster.bilingualName(profKey);
      addProfessor(name.$2, name);
    }
    return result;
  }

  String _normalizeProfessorKey(String profKey) =>
      CampusFacultyDirectory.find(profKey)?.nameZh ??
      (profKey.startsWith('professor:') ? profKey.substring(10) : profKey);

  /// Single source of truth for whether the player has started research.
  bool get hasStartedResearch =>
      counters.researchActionCount > 0 ||
      memories.contains('roguelike:research') ||
      memories.contains('lab:joined') ||
      hasResearchMentor;

  /// True only once the player has started professor-mentored research.
  bool get hasProfessorResearch =>
      researchMentorKeys.isNotEmpty ||
      memories.contains('lab:joined') ||
      hasResearchMentor;

  /// Single authoritative research mentor key once professor research starts.
  String? get researchMentorKey {
    if (!hasProfessorResearch) return null;
    if (mentorName case final String raw when raw.trim().isNotEmpty) {
      final candidate = CampusFacultyRoster.bilingualName(raw.trim()).$2;
      if (!isCampusSceneOnlyActorKey('professor:$candidate')) return candidate;
    }
    if (mentorCourse case final String course when course.isNotEmpty) {
      return instructor(course).$2;
    }
    if (hasResearchMentor) {
      final candidate = contact(CampusBond.mentor).$2;
      if (!isCampusSceneOnlyActorKey('professor:$candidate')) return candidate;
    }
    final profEntries = studentHistory.entries
        .where((e) =>
            e.key.startsWith('professor:') &&
            !isCampusSceneOnlyActorKey(e.key) &&
            e.value.isNotEmpty)
        .toList();
    for (final entry in profEntries.reversed) {
      final hasResearchRecord = entry.value.any((ep) =>
          ep.id.contains('research') ||
          ep.title.$2 == '科研项目' ||
          ep.title.$1 == 'Research project');
      if (hasResearchRecord) {
        return entry.key.substring('professor:'.length);
      }
    }
    if (profEntries.isNotEmpty) {
      return profEntries.last.key.substring('professor:'.length);
    }
    for (final name in professorEncounters.values.toList().reversed) {
      if (!isCampusSceneOnlyActorKey('professor:${name.$2}')) return name.$2;
    }
    return knownProfessors().keys.firstOrNull;
  }

  bool get hasVisitedProfessorThisWeek =>
      counters.lastProfessorVisitWeek == totalWeekPlayed;

  bool isResearchMentor(String profKey) {
    final key = _normalizeProfessorKey(profKey).trim();
    if (key.isEmpty || isCampusSceneOnlyActorKey('professor:$key')) return false;
    final normalized = CampusFacultyRoster.bilingualName(key).$2;
    if (researchMentorKeys.contains(key) ||
        researchMentorKeys.contains(normalized)) {
      return true;
    }
    final active = researchMentorKey;
    return active != null && (active == key || active == normalized);
  }

  void addResearchMentor(String profKey, {bool setActive = true}) {
    final key = _normalizeProfessorKey(profKey).trim();
    if (key.isEmpty || isCampusSceneOnlyActorKey('professor:$key')) return;
    final normalized = CampusFacultyRoster.bilingualName(key).$2;
    if (!researchMentorKeys.contains(normalized)) {
      researchMentorKeys.add(normalized);
    }
    addMemory('lab:joined');
    addMemory('lab:mentorActive');
    if (setActive) {
      mentorName = normalized;
    }
  }

  bool isProfessorMentorLocked(String profKey) => false;

  /// Professor emailing is limited to once per week; multi-professor research
  /// is unlocked across all met professors.
  bool canEmailProfessor(String profKey) =>
      !hasVisitedProfessorThisWeek && !isProfessorMentorLocked(profKey);

  /// Canonical active professor: bound research mentor once research starts,
  /// otherwise the first enrolled course instructor, known professor, or
  /// visiting professor.
  (String key, RelationshipCopy displayName) activeProfessor() {
    final mentorKey = researchMentorKey;
    if (mentorKey != null) {
      final raw = knownProfessors()[mentorKey]?.name ??
          CampusFacultyRoster.bilingualName(mentorKey);
      return (mentorKey, contactDisplayName('professor:$mentorKey', raw));
    }
    final course = enrolledCourseIds.firstOrNull;
    final raw = course == null
        ? (knownProfessors().values.firstOrNull?.name ?? visitingProfessor)
        : instructor(course);
    return (raw.$2, contactDisplayName('professor:${raw.$2}', raw));
  }

  /// Resolves bilingual display name for a `professor:<key>` contact ID.
  /// Built-in and mapped professors default to their pinyin/English name even
  /// in Chinese UI mode unless explicitly overridden in `contactNames`.
  RelationshipCopy professorDisplayName(String contactId) {
    final key = _normalizeProfessorKey(contactId);
    final raw = knownProfessors()[key]?.name ??
        CampusFacultyRoster.bilingualName(key);
    return contactDisplayName('professor:$key',
        CampusFacultyDirectory.find(key) == null ? (raw.$1, raw.$1) : raw);
  }

  /// Single source of truth for whether the player has already met a professor.
  bool hasMetProfessor(String profKey) =>
      metProfessors().containsKey(
        _normalizeProfessorKey(profKey),
      );

  /// Applies a structured [CampusContactPatch] through [CampusPersonRegistry].
  void applyContactPatch(String id, CampusContactPatch patch) =>
      people.patch(id, patch);

  /// Shared in-place contact customization (name, role, sprite, portrait look, gender, crush status).
  void applyContactCustomization(
    String id, {
    String? name,
    String? role,
    String? lookName,
    String? gender,
    bool? isCrush,
    CampusContactSpriteOverride? sprite,
  }) =>
      applyContactPatch(
        id,
        CampusContactPatch(
          name: name,
          role: role,
          lookName: lookName,
          gender: gender,
          isCrush: isCrush,
          sprite: sprite,
        ),
      );

  bool markCrush(String id) {
    if (!CampusClassmateRoster.isRegisteredSlot(id)) return false;
    if (!crushIds.contains(id) &&
        crushIds.length >= CampusNetworkBalance.maxCrushTargets) {
      return false;
    }
    crushIds.add(id);
    socialNetwork.putIfAbsent(id, CampusNetworkNode.new);
    return true;
  }

  String get activeCrushId => romanceRouteContactId ??
      crushIds.firstOrNull ?? CampusClassmateRoster.primaryCrushSlot;

  RelationshipCopy contactDisplayName(String id, RelationshipCopy fallback) {
    final canonical = canonicalContactId(id);
    final custom = contactNames[canonical] ?? contactNames[id];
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
        CampusClassmateRoster.normalizeClassmateSlot(id),
        roommateIsWoman: playerIsWoman,
      );

  String? _customClassmateName(String id) {
    final normalized = CampusClassmateRoster.normalizeClassmateSlot(id);
    final canonical = CampusClassmateRoster.normalizeCrushId(normalized);
    return contactNames[canonical] ?? contactNames[normalized] ?? contactNames[id];
  }

  /// Resolved display name for a classmate slot (respecting manual renames).
  RelationshipCopy classmateName(String id) {
    final normalized = CampusClassmateRoster.normalizeClassmateSlot(id);
    final canonical = CampusClassmateRoster.normalizeCrushId(normalized);
    final identity = classmateIdentity(canonical);
    final custom = _customClassmateName(id);
    return custom == null ? (identity.en, identity.zh) : (custom, custom);
  }

  /// Resolve explicit gender override, then selected look, then roster default.
  bool? classmateIsWoman(String id) => contactIsWoman(id);

  /// The roster owns the default palette. Display names are editable copy.
  CampusNpcHeritage classmateHeritage(String id) => classmateIdentity(id).heritage;

  /// Unified appearance profile for any registered actor key in this run.
  CampusActorProfile actorProfile(String key, {bool? roommateIsWoman}) =>
      resolveCampusActorProfile(this, key, roommateIsWoman: roommateIsWoman);

  /// Unified appearance profile for a registered classmate or crush slot.
  CampusActorProfile classmateProfile(String id, {bool? roommateIsWoman}) {
    final normalized = CampusClassmateRoster.normalizeClassmateSlot(id);
    final canonical = CampusClassmateRoster.normalizeCrushId(normalized);
    final key = CampusClassmateRoster.isCrushSlot(canonical) ||
            CampusClassmateRoster.isDynamicRoommateSlot(canonical) ||
            campusRecurringContacts.containsKey(canonical)
        ? 'contact-$canonical'
        : 'peer:$canonical';
    return resolveCampusActorProfile(this, key,
        roommateIsWoman: roommateIsWoman);
  }

  final Map<String, RelationshipCopy> professorEncounters = {};

  final Map<String, String> _facultyNames = {};
  final Map<String, Set<String>> _attendedFacultyCourses = {};

  void recordClassAttendance(String course) {
    final key = instructor(course).$2;
    _attendedFacultyCourses.putIfAbsent(key, () => <String>{}).add(course);
  }

  // Insertion order is preserved in the saved faculty roster.
  int facultyAppearanceSlot(String name) {
    final values = _facultyNames.values.toList();
    final direct = values.indexOf(name);
    if (direct >= 0) return direct;
    return values.indexWhere((v) => CampusFacultyRoster.samePerson(v, name));
  }

  String? assignedFacultyKey(String courseId) => _facultyNames[courseId];

  void assignCourseInstructor(
    String courseId,
    String? professorName, {
    CampusCustomPortrait? packPortrait,
  }) {
    if (packPortrait != null) {
      final resolvedName = preferredProfessorPackName(packPortrait.label) ??
          preferredProfessorPackName(professorName) ??
          professorName?.trim();
      if (resolvedName == null || resolvedName.isEmpty) {
        _facultyNames.remove(courseId);
        return;
      }
      final canonicalKey = CampusFacultyRoster.bilingualName(resolvedName).$2;
      _facultyNames[courseId] = canonicalKey;
      final isWoman = packPortrait.generatedSprite?.isWoman;
      final sprite = spriteOverrideFromCustomPortrait(packPortrait);
      applyContactPatch(
        'professor:$canonicalKey',
        CampusContactPatch(
          name: resolvedName,
          gender: isWoman == null ? null : (isWoman ? 'woman' : 'man'),
          sprite: sprite,
          portrait: packPortrait,
        ),
      );
      return;
    }
    final trimmed = professorName?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _facultyNames.remove(courseId);
      return;
    }
    _facultyNames[courseId] = CampusFacultyRoster.bilingualName(trimmed).$2;
  }

  RelationshipCopy instructor(String course) {
    final custom = course == mentorCourse ? mentorName : null;
    if (custom != null) return CampusFacultyRoster.bilingualName(custom);
    return _assignedFaculty(course);
  }

  RelationshipCopy instructorDisplayName(String course) {
    final faculty = instructor(course);
    return professorDisplayName('professor:${faculty.$2}');
  }

  RelationshipCopy get visitingProfessor {
    final custom = relationships.contacts[CampusBond.mentor];
    return custom == null
        ? _assignedFaculty('@visitor')
        : CampusFacultyRoster.bilingualName(custom);
  }

  static bool? builtInFacultyIsWoman(String name) =>
      CampusFacultyRoster.isWoman(name);

  void recordProfessor(CampusRelationshipEpisode? event) {
    if (event != null && event.bond == CampusBond.mentor) {
      professorEncounters['$round/${event.id}'] = event.contact;
    }
  }

  bool get hasResearchMentor =>
      researchMentorKeys.isNotEmpty ||
      (memories.contains('lab:joined') &&
          (memories.contains('lab:mentorActive') ||
              memories.contains('lab:compared') ||
              memories.contains('lab:shared')));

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

  CampusRelationships relationships = CampusRelationships();
  // Custom invitation titles can change in settings after an invitation is taken.
  Map<String, CampusRelationshipEpisode> completedCustomInvites = {};
  int session = 0;
  int week = 0;
  CampusPhase phase = CampusPhase.plan;
  String? track;
  String? targetCourse;
  String goal = 'balanced';
  String grading = 'balanced';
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
    if (!ownedItemIds.contains(itemId)) return false;
    if (_equippedItemIds.contains(itemId)) return true;
    if (_equippedItemIds.length >= maxEquippedItems) return false;
    _equippedItemIds.add(itemId);
    return true;
  }

  bool unequipItem(String itemId) => _equippedItemIds.remove(itemId);

  int sanity = 5;
  int study = 65;
  int research = 0;
  int life = 0;
  int pe = 0;
  bool doingPe = false;
  String? waitlist;
  bool rushWaitlist = false;
  String? backup;
  String? fullCourse;
  List<String> courses = [];
  Map<String, int> transcript = {};
  final careerWeeks = <int, CampusCareerWeek>{};
  final sceneReplays = <String, CampusSceneReplay>{};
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

  void addMemory(String tag) {
    if (!memories.contains(tag)) memories.add(tag);
  }

  int get romanceScore => (relationships.points(CampusBond.romance) +
          studentHistory.values
              .expand((events) => events)
              .where((e) => e.bond == CampusBond.romance)
              .fold<int>(0, (n, e) => n + e.affinity))
      .clamp(0, 99);

  Iterable<CampusNetworkNode> get crushNodes => crushIds
      .map((id) => socialNetwork[id])
      .whereType<CampusNetworkNode>();

  int get highestCrushLevel => crushNodes.fold<int>(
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

  // An invitation or a crush is not a confirmed relationship.
  bool isDating(String id) =>
      studentHistory[id]?.any((entry) => entry.id == 'relationship:$id:dating') ??
      false;

  List<String> get romancePartnerIds {
    final partners = studentHistory.keys
        .where((id) => CampusClassmateRoster.isRegisteredSlot(id) && isDating(id))
        .toList();
    partners.sort((a, b) {
      final byAffinity = (socialNetwork[b]?.familiarityPoints ?? 0)
          .compareTo(socialNetwork[a]?.familiarityPoints ?? 0);
      return byAffinity == 0 ? a.compareTo(b) : byAffinity;
    });
    return partners;
  }

  bool canStartDating(String id) =>
      isDating(id) || romancePartnerIds.length < romancePartnerLimit;

  String? get romanceRouteContactId => romancePartnerIds.firstOrNull;

  bool get inRomanceRoute => romancePartnerIds.isNotEmpty;

  int get lv2ContactCount =>
      _countContactsAtLevel(2);

  int get lv3ContactCount =>
      _countContactsAtLevel(3);

  int _countContactsAtLevel(int level) => socialNetwork.entries
      .where((entry) => !isCampusSceneOnlyActorKey(entry.key) &&
          entry.value.level >= level)
      .length;

  RelationshipCopy get _storyCompanionPair {
    if (romanceRouteContactId case final id?) return classmateName(id);
    final crushId = activeCrushId;
    if (socialNetwork.containsKey(crushId) || hasMetClassmate(crushId)) {
      return classmateName(crushId);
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
    return classmateName(activeRoommateId);
  }

  String get storyCompanionName => _storyCompanionPair.$2;
  String get storyCompanionNameEn => _storyCompanionPair.$1;

  Set<String> get visibleMetrics => dailyLife == null
      ? metrics.keys.toSet()
      : {
          'academic',
          'life',
          'sanity',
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

  bool get hasCustomPronoun => _isCustomPronoun;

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
      _campusRunFromJson(json);

  Map<String, dynamic> toJson() => _encodeCampusRunJson();
}
