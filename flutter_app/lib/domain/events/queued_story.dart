import 'dart:math';
import '../engine/campus_catalog.dart';
import '../engine/campus_research_state.dart';
import '../models/campus_content_tag.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_story_event.dart';

const courseRegistrationEventId = 'course_reg_freeze';

bool isCourseRegistrationWeek(CampusRun run, int week) {
  if (run.campaignWeeks != 24 || week < 1 || week > run.campaignWeeks) {
    return false;
  }
  // Sessions 1 and 2 each have four played weeks.
  if (week <= 8) return week == 3 || week == 7;
  // Each later pair of two-week sessions has two possible second weeks.
  final pair = (week - 9) ~/ 4;
  final secondWeekOfFirstSession = 10 + pair * 4;
  final random = Random(run.seed ^ 0x4c21 ^ (pair * 104729));
  return week == secondWeekOfFirstSession + (random.nextBool() ? 2 : 0);
}

const _yearTwoEventIds = <String>{
  'reaction_time_calibration',
  'dayuwan_water_sample',
  'curation_labels',
  'dorm_voiceover_noise',
  'two_crushes_table',
  'ev_presentation_2am',
  'ev_thursday_clash',
  'ev_silent_group_chat',
  'campus_livehouse_encore',
  'dayuwan_sunset_bike',
  'shanghai_weekend_last_train',
  'crisis_rainy_door',
  'crisis_midnight_call',
  'canteen_microwave_rewind',
  'encrypted_usb',
};

const _yearThreeEventIds = <String>{
  'ev_outlier',
  'lab_gpu_queue',
  'ai_fake_library',
  'ai_bluff_report',
  'senior_group_meeting_invite',
  'interactive_installation',
  'ev_midnight_dm',
  'ev_ai_neuro_quip',
  'local_model_todo',
  'crisis_autumn_crossroad',
  'sem_grid_drop',
  'showcase_topic_clash',
};

const _campusExperienceEventIds = <String>{
  'reaction_time_calibration',
  'dayuwan_water_sample',
  'curation_labels',
  'dorm_voiceover_noise',
  'two_crushes_table',
  'ev_presentation_2am',
  'ev_thursday_clash',
  'ev_silent_group_chat',
  'campus_livehouse_encore',
  'dayuwan_sunset_bike',
  'shanghai_weekend_last_train',
};

const _collaborationExperienceEventIds = <String>{
  'crisis_rainy_door',
  'crisis_midnight_call',
  'crisis_autumn_crossroad',
};

const _advancedResearchEventIds = <String>{
  'materials_sem_queue',
  'econometrics_sign_flip',
  'fieldwork_consent_rewrite',
  'design_user_misclick',
  'health_question_translation',
  'ev_outlier',
  'lab_gpu_queue',
  'ai_fake_library',
  'ai_bluff_report',
  'senior_group_meeting_invite',
  'interactive_installation',
  'ev_midnight_dm',
  'ev_ai_neuro_quip',
  'local_model_todo',
  'sem_grid_drop',
  'encrypted_usb',
};

bool _hasCampusActionExperience(CampusRun run) =>
    (run.roguelikeCounters['studyActionCount'] ?? 0) > 0 ||
    (run.roguelikeCounters['researchActionCount'] ?? 0) > 0 ||
    (run.roguelikeCounters['socialActionCount'] ?? 0) > 0 ||
    (run.roguelikeCounters['campusLifeActionCount'] ?? 0) > 0 ||
    run.memories.any(const {
      'roguelike:class',
      'roguelike:research',
      'roguelike:club',
      'roguelike:social',
      'roguelike:life',
      'roguelike:meal',
      'roguelike:work',
    }.contains);

bool _hasCollaborationExperience(CampusRun run) =>
    (run.roguelikeCounters['socialActionCount'] ?? 0) > 0 ||
    (run.roguelikeCounters['campusLifeActionCount'] ?? 0) > 0 ||
    run.lv2ContactCount > 0 ||
    run.memories.any((memory) {
      const prefix = 'extraEvent:';
      return memory.startsWith(prefix) &&
          _campusExperienceEventIds.contains(memory.substring(prefix.length));
    });

bool _hasResearchExperience(CampusRun run) =>
    CampusResearchState.of(run).hasAnyResearchWork ||
    (run.roguelikeCounters['researchActionCount'] ?? 0) > 0 ||
    (run.roguelikeCounters['researchPosterCoreEvents'] ?? 0) > 0 ||
    run.memories.contains('roguelike:research') ||
    run.memories.any(const {
      'poster',
      'replicatedSample',
      'keepsake:posterBlank',
      'keepsake:seminar',
      'keepsake:hackSprint',
    }.contains) ||
    run.memories.contains('lab:joined') || run.memories.contains('lab:baseline');

const _seniorCollaborativeProjects = {
  'showcase_topic_clash',
};

const campusComputingMajors = <String>{'amcs', 'ds', 'comp_design'};
const campusScienceLabMajors = <String>{'mol_bio', 'materials', 'env_sci'};
const campusResearchEventAllowedMajors = <String, Set<String>>{
  'amcs_solver_divergence': campusComputingMajors,
  'ds_label_leakage': campusComputingMajors,
  'ds_missing_data_audit': campusComputingMajors,
  'parametric_model_fail': campusComputingMajors,
  'design_user_misclick': campusComputingMajors,
  'lab_gpu_queue': campusComputingMajors,
  'ai_fake_library': campusComputingMajors,
  'local_model_todo': campusComputingMajors,
  'local_model_breakthrough': campusComputingMajors,
  'semester_notes_rag': campusComputingMajors,
  'ev_ai_neuro_quip': campusComputingMajors,
  'ev_outlier': {
    'amcs',
    'ds',
    'comp_design',
    'econ_pe',
    'behavioral',
    'ppe',
  },
  'interactive_installation': {
    'comp_design',
    'media_arts',
    'amcs',
    'ds',
  },
  'bio_culture_crash': campusScienceLabMajors,
  'bio_faint_band': campusScienceLabMajors,
  'materials_sem_queue': campusScienceLabMajors,
  'materials_sample_crack': campusScienceLabMajors,
  'sem_grid_drop': campusScienceLabMajors,
  'environment_sensor_drift': {'env_sci', 'mol_bio', 'global_health'},
  'dayuwan_water_sample': {'env_sci', 'mol_bio', 'global_health'},
  'reaction_time_calibration': {'behavioral', 'global_health'},
  'behavior_replication_check': {'behavioral', 'global_health'},
  'econometrics_sign_flip': {'econ_pe', 'ppe', 'ds', 'amcs'},
  'governance_implementation_map': {'inst_gov', 'ppe', 'econ_pe'},
  'health_community_survey': {
    'global_health',
    'behavioral',
    'cultures_soc',
    'inst_gov',
  },
  'health_question_translation': {
    'global_health',
    'behavioral',
    'cultures_soc',
    'inst_gov',
  },
  'fieldwork_consent_rewrite': {
    'global_health',
    'behavioral',
    'cultures_soc',
    'inst_gov',
  },
  'fieldwork_dialect': {'cultures_soc', 'global_china', 'humanities'},
  'china_oral_history': {'cultures_soc', 'global_china', 'humanities'},
  'china_place_name_bridge': {'cultures_soc', 'global_china', 'humanities'},
  'dorm_voiceover_noise': {
    'media_arts',
    'comp_design',
    'humanities',
    'global_china',
  },
};
const _strictScienceLabEventIds = <String>{
  'bio_culture_crash',
  'bio_faint_band',
  'materials_sem_queue',
  'materials_sample_crack',
  'sem_grid_drop',
};

bool _hasComputingProfile(CampusRun run) =>
    campusComputingMajors.contains(run.majorId) ||
    run.enrolledCourseIds.any(_isComputingCourse) ||
    run.completedCourseIds.any(_isComputingCourse);

bool _isComputingCourse(String courseId) {
  final upper = courseId.toUpperCase();
  return upper.startsWith('CS') ||
      upper.startsWith('COMPSCI') ||
      upper.startsWith('DATA') ||
      upper.startsWith('DS') ||
      upper.startsWith('MATH') ||
      upper.startsWith('STAT') ||
      upper.startsWith('INFOSCI');
}

bool _hasEventPrerequisite(String id) =>
    _collaborationExperienceEventIds.contains(id) ||
    _advancedResearchEventIds.contains(id);

bool _matchesEventPrerequisite(String id, CampusRun run) {
  if (_collaborationExperienceEventIds.contains(id)) {
    return _hasCollaborationExperience(run);
  }
  if (_advancedResearchEventIds.contains(id)) {
    return _hasResearchExperience(run);
  }
  return true;
}

bool hasEventRelevanceBoost(String id, CampusRun run) {
  const cycling = {
    'bike_bell_repair_shift',
    'dayuwan_sunset_bike',
    'dayuwan_evening_ride'
  };
  if (cycling.contains(id) &&
      cycling.any((other) =>
          other != id &&
          (run.memories.contains('extraEvent:$other') ||
              run.sceneSeenCount(other) > 0))) {
    return true;
  }
  if (_seniorCollaborativeProjects.contains(id)) {
    return _hasResearchExperience(run) || _hasCollaborationExperience(run);
  }
  if (_collaborationExperienceEventIds.contains(id)) {
    return _hasCollaborationExperience(run);
  }
  if (_advancedResearchEventIds.contains(id)) {
    return _hasResearchExperience(run);
  }
  if (_campusExperienceEventIds.contains(id)) {
    return _hasCampusActionExperience(run);
  }
  return false;
}

/// The small, repeatable campus pool. The complete catalog remains available
/// for saved pending events, route anchors, relationship invitations and IFs.
const campusOrdinaryRandomEventIds = <String>{
  'ev_825_morning',
  'wifi_ddl',
  'library_closing_security',
  'library_tea_room',
  'cat_on_keyboard',
  'roommate_late_lamp',
  'laundry_rain_tumble',
  'locker_wrong_meal_code',
  'familymart_oden_midnight',
  'roommate_game_queue',
  'gym_badminton_deuce',
  'dayuwan_evening_ride',
  'ev_album_full',
  'reaction_time_calibration',
  'dayuwan_water_sample',
  'curation_labels',
  'dorm_voiceover_noise',
  'two_crushes_table',
  'ev_presentation_2am',
  'ev_silent_group_chat',
  'campus_livehouse_encore',
  'ev_outlier',
  'lab_gpu_queue',
  'ai_fake_library',
  'interactive_installation',
  'showcase_topic_clash',
};

enum CampusDelayStrategy {
  none,
  waitForThreshold,
  coolingInterest,
  rollingDeadline,
  coreCrisis,
}

// An event's single-line opening is shared by the card and its dialogue.
DialogueScene _withExtraEventOpening(
    DialogueScene scene, String lineZh, String lineEn) {
  if (scene.linesZh.isNotEmpty && scene.linesEn.isNotEmpty) return scene;
  return DialogueScene(
    sceneId: scene.sceneId,
    contactId: scene.contactId,
    speakerNameZh: scene.speakerNameZh,
    speakerNameEn: scene.speakerNameEn,
    expressionTag: scene.expressionTag,
    linesZh: scene.linesZh.isEmpty ? [lineZh] : scene.linesZh,
    linesEn: scene.linesEn.isEmpty ? [lineEn] : scene.linesEn,
    choices: scene.choices,
  );
}

class QueuedCampusStory extends CampusStoryEvent {
  QueuedCampusStory({
    required String id,
    required String titleZh,
    required String titleEn,
    required String lineZh,
    required String lineEn,
    required this.actionId,
    required this.activityTab,
    required this.sceneSource,
    required this.pool,
    this.majorIds = const [],
    this.anchorRouteIds = const {},
    this.tags = const {},
    this.oneShot = false,
    bool Function(CampusRun run)? eligibility,
    this.deadlineWeeks = 1,
    this.delayStrategy = CampusDelayStrategy.none,
    this.usesFixedStorySettlement = false,
    this.choiceOnlyRewards = false,
    required this.cast,
    required DialogueScene dialogue,
  })  : dialogue = _withExtraEventOpening(dialogue, lineZh, lineEn),
        _specificEligibility = eligibility,
        assert(deadlineWeeks == 1 || deadlineWeeks == 2),
        super(id, (titleEn, titleZh), (lineEn, lineZh));

  String get titleZh => title.$2;
  String get titleEn => title.$1;
  String get lineZh => opening.$2;
  String get lineEn => opening.$1;
  @override
  String get sceneId => dialogue.sceneId;
  @override
  (String, String) get speaker => (dialogue.speakerNameEn, dialogue.speakerNameZh);
  @override
  String? get contactId => dialogue.contactId;
  @override
  final bool usesFixedStorySettlement;
  final bool choiceOnlyRewards;
  @override
  final CampusStoryCast cast;
  final String actionId;
  final String activityTab;
  final String sceneSource;
  @override
  final CampusEventPool pool;
  final List<String> majorIds;
  final Set<String> anchorRouteIds;
  final Set<CampusContentTag> tags;
  Set<String> get weightedAnchorRoutes => {
        ...anchorRouteIds,
        ...?_reviewedRouteAnchors[id],
      };
  final bool oneShot;
  final bool Function(CampusRun run)? _specificEligibility;
  final int deadlineWeeks;
  final CampusDelayStrategy delayStrategy;
  final DialogueScene dialogue;

  bool matchesMajor(CampusRun run) {
    final allowedMajors = campusResearchEventAllowedMajors[id];
    if (allowedMajors != null) {
      return allowedMajors.contains(run.majorId);
    }
    if (_strictScienceLabEventIds.contains(id)) {
      return campusScienceLabMajors.contains(run.majorId);
    }
    return true;
  }

  bool matchesMajorAffinity(CampusRun run) {
    if (majorIds.isEmpty) return false;
    if (majorIds.contains(run.majorId)) return true;
    if (majorIds.any(campusComputingMajors.contains) &&
        _hasComputingProfile(run)) {
      return true;
    }
    if (_strictScienceLabEventIds.contains(id) &&
        campusScienceLabMajors.contains(run.majorId)) {
      return true;
    }
    return false;
  }

  bool matchesAcademicYear(CampusRun run) {
    final firstYear = _yearThreeEventIds.contains(id)
        ? 3
        : _yearTwoEventIds.contains(id)
            ? 2
            : 1;
    return run.campusActivityYear >= firstYear;
  }

  bool matchesPrerequisiteChain(CampusRun run) =>
      _matchesEventPrerequisite(id, run);

  bool eligibility(CampusRun run) =>
      matchesPrerequisiteChain(run) &&
      (_specificEligibility?.call(run) ?? true);

  bool get hasEligibilityRequirements =>
      _hasEventPrerequisite(id) || _specificEligibility != null;

  bool _meetsSocialContactRequirement(CampusRun run) {
    if (actionId != 'social') return true;
    final canonicalIds = campusCanonicalClassmateIds(run);
    bool metContact(String? rawId) {
      if (rawId == null ||
          rawId.isEmpty ||
          isCampusSceneOnlyActorKey(rawId) ||
          rawId.startsWith('professor:')) {
        return true;
      }
      if (rawId == 'crush') {
        return run.crushIds.isNotEmpty &&
            run.hasMetClassmate(run.activeCrushId);
      }
      final normalized = campusRelationshipContactId(run, rawId);
      if (normalized == null || normalized == 'roommate') return true;
      if (!canonicalIds.contains(normalized)) return true;
      return run.hasMetClassmate(normalized);
    }

    if (!metContact(dialogue.contactId)) return false;
    final storyCast = cast;
    if (storyCast is CampusRoleStoryCast && !metContact(storyCast.styleKey)) {
      return false;
    }
    for (final choice in dialogue.choices) {
      if (!metContact(choice.requiredContactId)) return false;
    }
    return true;
  }

  bool isEligible(CampusRun run, {int? week, bool allowCrossMajor = false}) =>
      (id != courseRegistrationEventId ||
          isCourseRegistrationWeek(run, week ?? run.totalWeekPlayed)) &&
      (actionId != 'research' || (week ?? run.totalWeekPlayed) >= 3) &&
      (matchesMajor(run) ||
          (allowCrossMajor &&
              !campusResearchEventAllowedMajors.containsKey(id) &&
              majorIds.length > 1)) &&
      matchesAcademicYear(run) &&
      eligibility(run) &&
      _meetsSocialContactRequirement(run) &&
      (!oneShot ||
          !run.memories.contains('expiredExtraEvent:$id') ||
          isRewindRevisit(run)) &&
      (!oneShot ||
          !run.memories.contains('extraEvent:$id') ||
          isRewindRevisit(run));

  bool isRewindRevisit(CampusRun run) {
    if (!run.memories.contains('mem:microwave_rewind')) return false;
    final state = rewindCrisisStates[id];
    return state != null &&
        run.memories.contains(state.regret) &&
        !run.memories.contains(state.rewound);
  }

  CampusPendingExtraEvent? pendingFor(CampusRun run) {
    for (final pending in run.pendingExtraEvents) {
      if (pending.eventId == id) return pending;
    }
    return null;
  }

  String deadlineLabelZh(CampusRun run) {
    final pending = pendingFor(run);
    final remaining =
        pending?.remainingWeeks(run.totalWeekPlayed) ?? deadlineWeeks;
    return remaining >= 2 ? '下周截止' : '本周截止';
  }

  String deadlineLabelEn(CampusRun run) {
    final pending = pendingFor(run);
    final remaining =
        pending?.remainingWeeks(run.totalWeekPlayed) ?? deadlineWeeks;
    return remaining >= 2 ? 'Due next week' : 'Due this week';
  }

  CampusCopy titleFor(CampusRun run) => (
        _resolveNames(run, titleEn),
        _resolveNames(run, titleZh, chinese: true).trimLeft(),
      );

  CampusCopy introFor(CampusRun run) => (
        _resolveNames(run, lineEn),
        _resolveNames(run, lineZh, chinese: true),
      );

  static String _resolveNames(CampusRun run, String text,
          {bool chinese = false}) =>
      resolveCampusStoryNames(run, text, chinese: chinese);

  @override
  DialogueScene dialogueFor(CampusRun run) {
    String resolve(String value) =>
        _resolveNames(run, value, chinese: true).replaceAll(
          '{周四赴约结果}',
          run.inRomanceRoute
              ? '冲出教学楼已经晚了半小时，他拎着两杯热饮站在路灯下朝你挥手。'
              : '他蹲在台阶上递来一瓶水说店还没关门。',
        );
    String resolveEn(String value) => _resolveNames(run, value).replaceAll(
          '{thursdayDinnerResult}',
          run.inRomanceRoute
              ? 'You arrive half an hour late. They are still under the streetlight with two warm drinks.'
              : 'They wait on the steps with a bottle of water and say the restaurant is still open.',
        );
    final delayed = pendingFor(run)?.delayed == true;
    DialogueChoice resolveChoice(DialogueChoice choice) {
      final json = choice.toJson();
      if (id == 'ev_thursday_clash' &&
          choice.choiceId == 'ev_thursday_clash:b') {
        json['storyTags'] = [
          run.inRomanceRoute ? 'mem:rescheduled_date' : 'mem:friend_dinner',
        ];
      }
      if (run.inRomanceRoute &&
          const {'dayuwan_sunset_bike:a', 'familymart_oden_midnight:b'}
              .contains(choice.choiceId)) {
        json['storyTags'] =
            {...choice.storyTags, 'mem:lust_invitation'}.toList();
      }
      for (final key in const [
        'labelZh',
        'resultTextZh',
        'riskNearTextZh',
        'riskMissTextZh',
      ]) {
        final value = json[key];
        if (value is String) json[key] = resolve(value);
      }
      for (final key in const [
        'labelEn',
        'resultTextEn',
        'riskNearTextEn',
        'riskMissTextEn',
      ]) {
        final value = json[key];
        if (value is String) json[key] = resolveEn(value);
      }
      if (choiceOnlyRewards) json['choiceOnlyRewards'] = true;
      if (delayed) _applyDelayedChoice(json, delayStrategy);
      return DialogueChoice.fromJson(json);
    }

    return DialogueScene(
      sceneId: dialogue.sceneId,
      contactId: dialogue.contactId,
      speakerNameZh: resolve(dialogue.speakerNameZh).trim(),
      speakerNameEn: resolveEn(dialogue.speakerNameEn),
      expressionTag: dialogue.expressionTag,
      linesZh: (dialogue.linesZh.length <= 1 ? [lineZh] : dialogue.linesZh)
          .map(resolve),
      linesEn: (dialogue.linesEn.length <= 1 ? [lineEn] : dialogue.linesEn)
          .map(resolveEn),
      choices: [
        for (final choice in dialogue.choices)
          if (choice.requiredItemId == null ||
              run.ownedItemIds.contains(choice.requiredItemId) ||
              (run.consumables[choice.requiredItemId] ?? 0) > 0)
            if (choice.requiredMemoryTag == null ||
                run.memories.contains(choice.requiredMemoryTag))
              resolveChoice(choice),
      ],
    );
  }
}

void _applyDelayedChoice(
  Map<String, dynamic> json,
  CampusDelayStrategy strategy,
) {
  final rawStats = json['statDeltas'];
  final stats = <String, int>{
    if (rawStats is Map)
      for (final entry in rawStats.entries)
        if (entry.key is String && entry.value is int)
          entry.key as String: entry.value as int,
  };
  switch (strategy) {
    case CampusDelayStrategy.coolingInterest:
      for (final entry in stats.entries.toList()) {
        if (entry.key == 'energy' && entry.value < 0) {
          stats[entry.key] = min(0, entry.value + 4);
        } else if (entry.key != 'energy' && entry.value > 0) {
          stats[entry.key] = max(0, entry.value - 1);
        }
      }
      final money = json['moneyDelta'] as int? ?? 0;
      if (money > 0) json['moneyDelta'] = (money * .7).round();
      final contact = json['contactDelta'] as int? ?? 0;
      if (contact > 0) json['contactDelta'] = max(0, contact - 1);
      break;
    case CampusDelayStrategy.rollingDeadline:
      stats['energy'] = (stats['energy'] ?? 0) - 6;
      break;
    case CampusDelayStrategy.none ||
          CampusDelayStrategy.waitForThreshold ||
          CampusDelayStrategy.coreCrisis:
      break;
  }
  json['statDeltas'] = stats;
}

const _reviewedRouteAnchors = <String, Set<String>>{
  'ev_sleepless_friday': {'galaxy_railway'},
  'late_night_campus_radio': {'galaxy_railway'},
  'esports_boosting': {'galaxy_railway', 'esports'},
  'library_rain_walk': {'galaxy_railway'},
  'library_closing_security': {'galaxy_railway'},
  'roommate_late_lamp': {'galaxy_railway'},
  'ev_canteen_gpa_anxiety': {'galaxy_railway'},
  'roommate_game_queue': {'esports'},
  'ai_fake_library': {'advent'},
  'local_model_todo': {'advent'},
  'senior_group_meeting_invite': {'gluttony'},
  'ev_midnight_dm': {'gluttony'},
  'dayuwan_sunset_bike': {'wanderer', 'meeting_you'},
  'dayuwan_evening_ride': {'wanderer'},
  'familymart_oden_midnight': {'meeting_you'},
};

bool hasRegret(CampusRun run) => run.memories.any(const {
      'regret:broken_partner',
      'regret:missed_call',
      'regret:drifted_apart',
    }.contains);

typedef _RewindCrisisState = ({String regret, String rewound});

const rewindCrisisStates = <String, _RewindCrisisState>{
  'crisis_rainy_door': (
    regret: 'regret:broken_partner',
    rewound: 'mem:rewound_rainy_door',
  ),
  'crisis_midnight_call': (
    regret: 'regret:missed_call',
    rewound: 'mem:rewound_midnight_call',
  ),
  'crisis_autumn_crossroad': (
    regret: 'regret:drifted_apart',
    rewound: 'mem:rewound_crossroad',
  ),
};
