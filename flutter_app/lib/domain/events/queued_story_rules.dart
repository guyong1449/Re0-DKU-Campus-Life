part of 'event_registry.dart';

const _courseRegistrationEventId = 'course_reg_freeze';

bool _isCourseRegistrationWeek(CampusRun run, int week) {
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
    run.tech >= 35;

const _seniorCollaborativeProjects = {
  'showcase_topic_clash',
};

const campusComputingMajors = <String>{'amcs', 'ds', 'comp_design'};
const campusScienceLabMajors = <String>{'mol_bio', 'materials', 'env_sci'};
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

bool _hasEventRelevanceBoost(String id, CampusRun run) {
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
  @override
  final CampusStoryCast cast;
  final String actionId;
  final String sceneSource;
  @override
  final CampusEventPool pool;
  final List<String> majorIds;
  final Set<String> anchorRouteIds;
  final Set<CampusContentTag> tags;
  Set<String> get _weightedAnchorRoutes => {
        ...anchorRouteIds,
        ...?_reviewedRouteAnchors[id],
      };
  final bool oneShot;
  final bool Function(CampusRun run)? _specificEligibility;
  final int deadlineWeeks;
  final CampusDelayStrategy delayStrategy;
  final DialogueScene dialogue;

  bool matchesMajor(CampusRun run) {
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

  bool isEligible(CampusRun run, {int? week, bool allowCrossMajor = false}) =>
      (id != _courseRegistrationEventId ||
          _isCourseRegistrationWeek(run, week ?? run.totalWeekPlayed)) &&
      (actionId != 'research' || (week ?? run.totalWeekPlayed) >= 3) &&
      (matchesMajor(run) || (allowCrossMajor && majorIds.length > 1)) &&
      matchesAcademicYear(run) &&
      eligibility(run) &&
      (!oneShot ||
          !run.memories.contains('expiredExtraEvent:$id') ||
          _isRewindRevisit(run)) &&
      (!oneShot ||
          !run.memories.contains('extraEvent:$id') ||
          _isRewindRevisit(run));

  bool _isRewindRevisit(CampusRun run) {
    if (!run.memories.contains('mem:microwave_rewind')) return false;
    final state = _rewindCrisisStates[id];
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
        _resolveNames(run, lineEn)
            .replaceAll('{对象名}', run.storyCompanionNameEn),
        _resolveNames(run, lineZh, chinese: true)
            .replaceAll('{对象名}', run.storyCompanionName),
      );

  static String _resolveNames(CampusRun run, String text,
      {bool chinese = false}) {
    final names = {
      for (final peer in campusPeers.entries) peer.key: peer.value.name,
      ...campusRecurringContacts,
    };
    final byDefault = {
      for (final entry in names.entries)
        (chinese ? entry.value.$2 : entry.value.$1): entry.key,
    };
    final pattern = byDefault.keys.map(RegExp.escape).join('|');
    final matches = chinese ? ' *($pattern) *' : r'\b(' + pattern + r')\b';
    return text.replaceAllMapped(RegExp(matches), (match) {
      final name = match.group(1)!;
      final id = byDefault[name];
      final custom = id == null
          ? name
          : (chinese ? run.classmateName(id).$2 : run.classmateName(id).$1);
      return custom;
    });
  }

  @override
  DialogueScene dialogueFor(CampusRun run) {
    String spanZh(String text) => run.campaignWeeks <= 7
        ? text
        : text.replaceAll('第七周', '第二十四周').replaceAll('这七周', '这二十四周');
    String spanEn(String text) => run.campaignWeeks <= 7
        ? text
        : text
            .replaceAll('Seven weeks', 'Twenty-four weeks')
            .replaceAll('seven weeks', 'twenty-four weeks')
            .replaceAll('week seven', 'week twenty-four');
    String resolve(String value) =>
        spanZh(_resolveNames(run, value, chinese: true)
            .replaceAll('{对象名}', ' ${run.storyCompanionName} ')
            .replaceAll(
              '{周四赴约结果}',
              run.inRomanceRoute
                  ? '冲出教学楼已经晚了半小时，对方拎着两杯热饮站在路灯下朝你挥手。'
                  : '对方蹲在台阶上递来一瓶水说店还没关门。',
            ));
    String resolveEn(String value) => spanEn(_resolveNames(run, value)
        .replaceAll('{对象名}', run.storyCompanionNameEn)
        .replaceAll(
          '{thursdayDinnerResult}',
          run.inRomanceRoute
              ? 'You arrive half an hour late. They are still under the streetlight with two warm drinks.'
              : 'They wait on the steps with a bottle of water and say the restaurant is still open.',
        ));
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
              run.equippedItemIds.contains(choice.requiredItemId))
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

bool _campusAnchorWithinJuniorFall(CampusRun run) => run.campaignWeeks == 7
    ? run.totalWeekPlayed <= 5
    : CampusRun.termForSession(run.sessionIndex) <= 4 &&
        CampusRun.termForCampaignWeek(run.totalWeekPlayed) <= 4;

QueuedCampusStory _campusAnchorEvent({
  required String id,
  required CampusCopy title,
  required CampusCopy body,
  required CampusCopy speaker,
  String? contactId,
  required CampusStoryCast cast,
  required String action,
  required CampusEventPool pool,
  required String route,
  required String expressionTag,
  required List<DialogueChoice> choices,
}) =>
    QueuedCampusStory(
      id: id,
      titleEn: title.$1,
      titleZh: title.$2,
      lineEn: body.$1,
      lineZh: body.$2,
      actionId: action,
      sceneSource: id,
      pool: pool,
      anchorRouteIds: {route},
      oneShot: true,
      usesFixedStorySettlement: true,
      cast: cast,
      eligibility: (run) =>
          _campusAnchorWithinJuniorFall(run) &&
          (id != 'extra_iced_coffee' || run.money >= 18),
      dialogue: DialogueScene(
          sceneId: id,
          contactId: contactId,
          speakerNameEn: speaker.$1,
          speakerNameZh: speaker.$2,
          expressionTag: expressionTag,
          linesZh: [body.$2],
          linesEn: [body.$1],
          choices: choices),
    );

bool _hasRegret(CampusRun run) => run.memories.any(const {
      'regret:broken_partner',
      'regret:missed_call',
      'regret:drifted_apart',
    }.contains);

final campusExtraEvents = campusStoriesInDrawOrder<QueuedCampusStory>([
  ..._academicStories,
  ..._academicStories2,
  ..._academicStories3,
  ..._lifeStories,
  ..._socialStories,
  ..._socialStories2,
  ..._careerCrisisStories,
  ..._careerCrisisStories2,
]);

final campusExtraEventsById = Map<String, QueuedCampusStory>.unmodifiable({
  for (final event in campusExtraEvents) event.id: event,
});

/// Visible degree-related projects for an action direction. Unscheduled
/// story anchors stay in the narrative rather than appearing in this menu.
List<QueuedCampusStory> campusMajorProjectsForDirection(
    CampusRun run, String actionId) {
  String direction(String id) => id == 'meal' ? 'social' : id;
  final currentWeek = run.totalWeekPlayed;
  return [
    for (final event in campusExtraEvents)
      if (event.matchesMajorAffinity(run) &&
          event.anchorRouteIds.isEmpty &&
          direction(event.actionId) == direction(actionId) &&
          event.isEligible(run) &&
          !run.memories
              .contains('completedWeeklyEvent:$currentWeek:${event.id}'))
        event,
  ];
}

void completeCampusExtraEvent(CampusRun run, String eventId,
    {bool successful = true}) {
  if (run.scheduledRandomEventWeek != run.totalWeekPlayed) {
    ensureWeeklyExtraEventsScheduled(run);
  }
  final event = campusExtraEventsById[eventId];
  final pending = event?.pendingFor(run);
  if (successful &&
      pending?.dueWeek == run.totalWeekPlayed &&
      (event?.pool == CampusEventPool.pressure ||
          event?.delayStrategy == CampusDelayStrategy.coreCrisis) &&
      (pending?.delayed == true || run.energy <= 25) &&
      !run.memories
          .contains('completedWeeklyEvent:${run.totalWeekPlayed}:$eventId')) {
    run.roguelikeCounters.update('extremeDeadlineCount', (value) => value + 1,
        ifAbsent: () => 1);
  }
  run.memories
    ..add('extraEvent:$eventId')
    ..add('completedWeeklyEvent:${run.totalWeekPlayed}:$eventId');
  run.memories.remove('expiredExtraEvent:$eventId');
  run.pendingExtraEvents.removeWhere((pending) => pending.eventId == eventId);
}

void reconcileCampusExtraEventDeadlines(
  CampusRun run, {
  int? week,
}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  final retained = <CampusPendingExtraEvent>[];
  for (final pending in run.pendingExtraEvents) {
    final event = campusExtraEventsById[pending.eventId];
    if (event == null || _previousCompletionBlocksPending(run, event)) {
      continue;
    }
    if (event.id == _courseRegistrationEventId &&
        (pending.offeredWeek != currentWeek ||
            !_isCourseRegistrationWeek(run, currentWeek))) {
      continue;
    }
    if (currentWeek > pending.dueWeek) {
      run.memories.add('expiredExtraEvent:${pending.eventId}');
      final crisis = _rewindCrisisStates[pending.eventId];
      if (event.delayStrategy == CampusDelayStrategy.coreCrisis &&
          crisis != null &&
          !run.memories.contains(crisis.regret)) {
        run.memories.add(crisis.regret);
      }
      continue;
    }
    if (currentWeek > pending.offeredWeek) pending.delayed = true;
    retained.add(pending);
  }
  run.pendingExtraEvents = retained;
}

bool _previousCompletionBlocksPending(CampusRun run, QueuedCampusStory event) =>
    event.id != _courseRegistrationEventId &&
    run.memories.contains('extraEvent:${event.id}') &&
    !event._isRewindRevisit(run);

void _ensurePendingExtraEvent(
  CampusRun run,
  QueuedCampusStory event,
  int currentWeek,
) {
  if (run.pendingExtraEvents.any((pending) => pending.eventId == event.id) ||
      _previousCompletionBlocksPending(run, event)) {
    return;
  }
  run.pendingExtraEvents.add(
    CampusPendingExtraEvent(
      eventId: event.id,
      offeredWeek: currentWeek,
      dueWeek: min(run.campaignWeeks, currentWeek + event.deadlineWeeks - 1),
    ),
  );
}

/// Fixed semester-node extra events guaranteed to surface on key term weeks.
QueuedCampusStory? scheduledExtraMilestoneForWeek(CampusRun run, {int? week}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  final registration = _scheduledCourseRegistration(run, currentWeek);
  if (registration != null) return registration;
  final term = CampusRun.termForCampaignWeek(currentWeek);
  final sprint = run.campaignWeeks <= 7;
  final first = sprint ? 1 : CampusRun.campaignTermWeeks(term).$1;
  final termWeek = currentWeek - first + 1;
  final candidateIds = switch (termWeek) {
    3 => ((run.seed + term).isEven)
        ? const ['ev_presentation_2am', 'showcase_topic_clash']
        : const ['showcase_topic_clash', 'ev_presentation_2am'],
    4 => const ['dorm_mahjong_after_midterm'],
    _ => const <String>[],
  };
  for (final id in candidateIds) {
    final event = campusExtraEventsById[id];
    if (event == null) continue;
    if (!event.isEligible(run)) continue;
    if (run.memories.contains('completedWeeklyEvent:$currentWeek:$id')) {
      continue;
    }
    return event;
  }
  return null;
}

QueuedCampusStory? _scheduledCourseRegistration(CampusRun run, int week) {
  if (!_isCourseRegistrationWeek(run, week) ||
      run.memories
          .contains('completedWeeklyEvent:$week:$_courseRegistrationEventId')) {
    return null;
  }
  return campusExtraEventsById[_courseRegistrationEventId];
}

List<QueuedCampusStory> peekCampusExtraEventsForWeek(CampusRun run,
        {int? week, Random? rng}) =>
    _weeklyExtraEvents(run, week: week, rng: rng, commit: false);

List<QueuedCampusStory> ensureWeeklyExtraEventsScheduled(CampusRun run,
        {int? week, Random? rng}) =>
    _weeklyExtraEvents(run, week: week, rng: rng, commit: true);

List<QueuedCampusStory> campusExtraEventsForWeek(CampusRun run,
        {int? week, Random? rng, bool commit = true}) =>
    commit
        ? ensureWeeklyExtraEventsScheduled(run, week: week, rng: rng)
        : peekCampusExtraEventsForWeek(run, week: week, rng: rng);

const campusBaseWeeklyExtraEventCap = 4;
const campusMaxWeeklyExtraEventCap = 5;

int weeklyExtraEventCap(CampusRun run) => (campusBaseWeeklyExtraEventCap +
        CampusShopEngine.ownedEventCapUpgradeBonus(run))
    .clamp(campusBaseWeeklyExtraEventCap, campusMaxWeeklyExtraEventCap);

List<QueuedCampusStory> _weeklyExtraEvents(
  CampusRun run, {
  int? week,
  Random? rng,
  required bool commit,
}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  final registration = _scheduledCourseRegistration(run, currentWeek);
  if (commit) reconcileCampusExtraEventDeadlines(run, week: currentWeek);
  if (run.scheduledRandomEventWeek == currentWeek) {
    final restored = [
      for (final id in run.scheduledRandomEventIds)
        if (campusExtraEventsById[id] case final event?)
          if (event.isEligible(run, week: currentWeek, allowCrossMajor: true) &&
              !run.memories.contains('completedWeeklyEvent:$currentWeek:$id'))
            event,
    ];
    final addRegistration = registration != null &&
        !restored.any((event) => event.id == registration.id);
    if (addRegistration) {
      restored.insert(0, registration);
      final cap = weeklyExtraEventCap(run);
      if (restored.length > cap) restored.removeLast();
    }
    if (commit) {
      if (addRegistration) {
        run.scheduledRandomEventIds = [for (final event in restored) event.id];
      }
      for (final event in restored) {
        _ensurePendingExtraEvent(run, event, currentWeek);
      }
    }
    return List.unmodifiable(restored);
  }

  final random = rng ?? Random(run.seed * 7919 + currentWeek * 104729);
  final cap = weeklyExtraEventCap(run);
  final extraPity = run.randomEventPity['secondEvent'] ?? 0;
  final isSprint = run.campaignWeeks <= 7;
  final fullCapChance =
      min(1.0, (isSprint ? .75 : .65) + extraPity * (isSprint ? .25 : .20));
  final eventCount = max(campusBaseWeeklyExtraEventCap, cap - 1) +
      (random.nextDouble() < fullCapChance ? 1 : 0);
  final carriedPending = run.pendingExtraEvents
      .where((pending) =>
          pending.eventId != _courseRegistrationEventId &&
          pending.offeredWeek < currentWeek &&
          pending.dueWeek >= currentWeek &&
          (!run.memories.contains('extraEvent:${pending.eventId}') ||
              campusExtraEventsById[pending.eventId]?._isRewindRevisit(run) ==
                  true))
      .toList();
  carriedPending.sort((a, b) => a.dueWeek.compareTo(b.dueWeek));
  final carried = <QueuedCampusStory>[
    for (final pending in carriedPending.take(cap))
      if (campusExtraEventsById[pending.eventId] case final event?) event,
  ];
  final maxCarried = max(0, cap - 1 - (registration != null ? 1 : 0));
  final carriedCount = min(carried.length, maxCarried);
  final selected = <QueuedCampusStory>[
    if (registration != null) registration,
    ...carried.take(carriedCount),
  ];
  final localRecent = [...run.recentRandomEventIds];
  final pity = Map<String, int>.of(run.randomEventPity);
  final targetCount = min(cap, max(eventCount, selected.length));
  final fixedMilestone = rng == null
      ? scheduledExtraMilestoneForWeek(run, week: currentWeek)
      : null;
  if (fixedMilestone != null &&
      selected.length < targetCount &&
      !selected.any((event) => event.id == fixedMilestone.id)) {
    selected.add(fixedMilestone);
    localRecent
      ..remove(fixedMilestone.id)
      ..add(fixedMilestone.id);
  }

  if (selected.length < targetCount &&
      (currentWeek >= 2 ||
          (run.roguelikeCounters['rewindRevisitsPending'] ?? 0) > 0)) {
    final anchor = _drawRouteAnchor(run, currentWeek, random,
        commit: commit, excluded: selected.map((event) => event.id).toSet());
    if (anchor != null) {
      selected.add(anchor);
      localRecent
        ..remove(anchor.id)
        ..add(anchor.id);
    }
  }

  for (var draw = selected.length; draw < targetCount; draw++) {
    final pool = _drawPool(run, pity, random);
    final candidates = _cooldownCandidates(run, pool, localRecent, selected);
    if (candidates.isEmpty) break;
    final event = _drawEvent(run, candidates, random);
    selected.add(event);
    localRecent
      ..remove(event.id)
      ..add(event.id);
    while (localRecent.length > 6) {
      localRecent.removeAt(0);
    }
    for (final candidatePool in CampusEventPool.values) {
      pity[candidatePool.name] = candidatePool == event.pool
          ? 0
          : min(6, (pity[candidatePool.name] ?? 0) + 1);
    }
  }

  if (commit) {
    for (final event in selected) {
      _ensurePendingExtraEvent(run, event, currentWeek);
    }
    run
      ..scheduledRandomEventWeek = currentWeek
      ..scheduledRandomEventIds = [for (final event in selected) event.id]
      ..recentRandomEventIds = localRecent
      ..randomEventPity = pity;
    run.randomEventPity['secondEvent'] =
        selected.length >= cap ? 0 : extraPity + 1;
    run.roguelikeCounters.update(
      'randomEventsScheduled',
      (value) => value + selected.length - carriedCount,
      ifAbsent: () => selected.length - carriedCount,
    );
  }
  return List.unmodifiable(selected);
}

QueuedCampusStory? _drawRouteAnchor(
  CampusRun run,
  int week,
  Random random, {
  required bool commit,
  required Set<String> excluded,
}) {
  final rewindRevisits = campusExtraEvents
      .where((event) =>
          !excluded.contains(event.id) &&
          event._isRewindRevisit(run) &&
          event.isEligible(run))
      .toList();
  if (rewindRevisits.isNotEmpty) {
    return rewindRevisits[random.nextInt(rewindRevisits.length)];
  }

  final rewind = campusExtraEventsById['canteen_microwave_rewind'];
  if (rewind != null &&
      !excluded.contains(rewind.id) &&
      rewind.isEligible(run)) {
    return rewind;
  }

  final referralNode = campusNetworkReferralNodeForWeek(run, week);
  if (referralNode != null) {
    final referralEventId = switch (referralNode) {
      'senior' => 'senior_group_meeting_invite',
      'mentor_club' => 'campus_livehouse_encore',
      'roommate' => 'esports_scrim_invite',
      'study_partner' => 'library_tea_room',
      'crush' => 'dayuwan_sunset_bike',
      'rival' => 'showcase_topic_clash',
      _ => null,
    };
    final referral = campusExtraEventsById[referralEventId];
    if (referral != null &&
        !excluded.contains(referral.id) &&
        referral.isEligible(run)) {
      if (commit) run.memories.add('mem:network_referral:$referralNode');
      return referral;
    }
  }

  final activeRoutes = _activeAnchorRoutes(run);
  final recentIds = run.recentRandomEventIds.toSet();
  final anchors = campusExtraEvents
      .where((event) =>
          event._weightedAnchorRoutes.isNotEmpty &&
          event.id != _courseRegistrationEventId &&
          !excluded.contains(event.id) &&
          event.isEligible(run) &&
          !recentIds.contains(event.id) &&
          (!run.memories.contains('extraEvent:${event.id}') ||
              event._isRewindRevisit(run)))
      .toList();
  if (anchors.isEmpty) return null;

  final leading = _leadingRegularAnchor(run);
  if (week == 6 && !_routeHasMemory(run, leading)) {
    final forced =
        anchors.where((event) => event.anchorRouteIds.contains(leading));
    if (forced.isNotEmpty) return forced.first;
  }

  final weights = [
    for (final event in anchors)
      event._weightedAnchorRoutes.any(activeRoutes.contains) ? 3 : 1,
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var index = 0; index < anchors.length; index++) {
    roll -= weights[index];
    if (roll < 0) return anchors[index];
  }
  return anchors.last;
}

Set<String> _activeAnchorRoutes(CampusRun run) => {
      _leadingRegularAnchor(run),
      if ((run.roguelikeCounters['prideCount'] ?? 0) >= 1) 'pride',
      if ((run.roguelikeCounters['greedCount'] ?? 0) >= 1) 'greed',
      if ((run.roguelikeCounters['gameCount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['streamCount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['sleepCount'] ?? 0) >= 1)
        'sloth',
      if ((run.roguelikeCounters['vaingloryACount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['vaingloryBCount'] ?? 0) >= 1)
        'vainglory',
      if ((run.roguelikeCounters['gluttonyCount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['imitationCount'] ?? 0) >= 1)
        'gluttony',
      if ((run.roguelikeCounters['wrathCount'] ?? 0) >= 1) 'wrath',
      if ((run.roguelikeCounters['envyCount'] ?? 0) >= 1) 'envy',
      if ((run.roguelikeCounters['adventCount'] ?? 0) >= 1) 'advent',
      if ((run.roguelikeCounters['wandererCount'] ?? 0) >= 1) 'wanderer',
      if ((run.roguelikeCounters['esportsCount'] ?? 0) >= 1) 'esports',
      if ((run.roguelikeCounters['galaxyCount'] ?? 0) >= 1) 'galaxy_railway',
      if (run.inRomanceRoute ||
          run.highestCrushLevel >= 2 ||
          run.memories.contains('mem:lust_invitation')) ...{'meeting_you'},
    };

String _leadingRegularAnchor(CampusRun run) {
  final scores = <String, int>{
    'this_war_of_mine': run.academic,
    'dream_within_dream': run.tech,
    'dance_hall': run.social,
    'trade_time_for_world': (run.tech + run.social) ~/ 2,
    'meeting_you': run.highestCrushLevel * 20,
  };
  return scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

bool _routeHasMemory(CampusRun run, String routeId) {
  const routeMemories = <String, Set<String>>{
    'this_war_of_mine': {
      'mem:perfected_draft',
      'mem:gpa_anxiety_push',
      'mem:shared_study',
    },
    'dream_within_dream': {'mem:kept_outlier', 'mem:shared_research'},
    'dance_hall': {
      'mem:livehouse_pack',
      'mem:held_everyone_together',
      'mem:shared_social',
    },
    'trade_time_for_world': {
      'mem:prototype_user',
      'mem:shared_research',
      'mem:shared_work',
    },
    'meeting_you': {
      'mem:rescheduled_date',
      'mem:friend_dinner',
      'mem:shared_social',
    },
  };
  return routeMemories[routeId]?.any(run.memories.contains) ?? false;
}

CampusEventPool _drawPool(
  CampusRun run,
  Map<String, int> pity,
  Random random,
) {
  final longestMissed =
      CampusEventPool.values.map((pool) => pity[pool.name] ?? 0).reduce(max);
  if (longestMissed >= 4) {
    final guaranteed = CampusEventPool.values
        .where((pool) => (pity[pool.name] ?? 0) == longestMissed)
        .toList();
    return guaranteed[random.nextInt(guaranteed.length)];
  }
  final weights = <CampusEventPool, int>{
    CampusEventPool.opportunity:
        100 + (pity[CampusEventPool.opportunity.name] ?? 0) * 18,
    CampusEventPool.pressure: 62 +
        (pity[CampusEventPool.pressure.name] ?? 0) * 18 +
        (run.money >= 900 ? 90 : 0) +
        (run.energy >= 85 ? 30 : 0),
    CampusEventPool.turnaround: 45 +
        (pity[CampusEventPool.turnaround.name] ?? 0) * 18 +
        (run.energy <= 30 ? 170 : 0) +
        ((run.roguelikeCounters['lastRiskMissWeek'] ?? -2) >=
                run.totalWeekPlayed - 1
            ? 110
            : 0),
  };
  var roll =
      random.nextInt(weights.values.fold(0, (sum, value) => sum + value));
  for (final pool in CampusEventPool.values) {
    roll -= weights[pool]!;
    if (roll < 0) return pool;
  }
  return CampusEventPool.opportunity;
}

List<QueuedCampusStory> _cooldownCandidates(
  CampusRun run,
  CampusEventPool pool,
  List<String> recent,
  List<QueuedCampusStory> selected,
) {
  final selectedIds = selected.map((event) => event.id).toSet();
  final eligible = campusExtraEvents
      .where((event) =>
          event.anchorRouteIds.isEmpty &&
          event.id != 'canteen_microwave_rewind' &&
          event.isEligible(run, allowCrossMajor: true) &&
          !run.memories.contains(
              'completedWeeklyEvent:${run.totalWeekPlayed}:${event.id}') &&
          !selectedIds.contains(event.id))
      .toList();
  final recentIds = recent.toSet();
  final lastTwo = recent.skip(max(0, recent.length - 2)).toSet();
  for (final tier in [
    eligible
        .where((event) => event.pool == pool && !recentIds.contains(event.id)),
    eligible.where((event) => !recentIds.contains(event.id)),
    eligible
        .where((event) => event.pool == pool && !lastTwo.contains(event.id)),
    eligible.where((event) => !lastTwo.contains(event.id)),
  ]) {
    if (tier.isNotEmpty) return tier.toList();
  }
  return eligible;
}

int campusEventDrawWeight(CampusRun run, QueuedCampusStory event) {
  final pipeline = ItemModifierPipeline.forRun(run);
  final majorMatched = event.matchesMajorAffinity(run);
  final seenBefore = run.memories.contains('extraEvent:${event.id}');
  final noveltyMultiplier = event._isRewindRevisit(run)
      ? 1.0
      : seenBefore
          ? 0.45
          : 1.8;
  return min(
    600,
    max(
      1,
      (100 *
              noveltyMultiplier *
              (majorMatched ? 2.5 : 1) *
              (_hasEventRelevanceBoost(event.id, run) ? 1.8 : 1) *
              (event.majorIds.length > 1
                  ? pipeline.crossMajorEventWeightMultiplier
                  : 1) *
              (event._weightedAnchorRoutes
                      .any(_activeAnchorRoutes(run).contains)
                  ? 3
                  : 1) *
              (event._isRewindRevisit(run) ? 8 : 1) *
              (event.pool == CampusEventPool.opportunity
                  ? pipeline.opportunityWeightMultiplier(
                      _opportunityWeightStat(event))
                  : 1))
          .round(),
    ),
  );
}

String _opportunityWeightStat(QueuedCampusStory event) {
  final riskStats = event.dialogue.choices
      .where((choice) => choice.isRisky)
      .map((choice) => choice.riskStat)
      .whereType<String>()
      .toSet();
  return riskStats.length == 1
      ? riskStats.single
      : _primaryStat(event.actionId);
}

QueuedCampusStory _drawEvent(
  CampusRun run,
  List<QueuedCampusStory> candidates,
  Random random,
) {
  final weights = [
    for (final event in candidates) campusEventDrawWeight(run, event),
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var index = 0; index < candidates.length; index++) {
    roll -= weights[index];
    if (roll < 0) return candidates[index];
  }
  return candidates.last;
}

typedef _RewindCrisisState = ({String regret, String rewound});

const _rewindCrisisStates = <String, _RewindCrisisState>{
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

String _primaryStat(String actionId) => switch (actionId) {
      'class' => 'academic',
      'research' => 'tech',
      'club' || 'meal' => 'social',
      'work' => 'money',
      _ => 'energy',
    };
