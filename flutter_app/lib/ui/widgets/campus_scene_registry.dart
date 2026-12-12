import 'dart:convert';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_if_catalog.dart';
import '../../domain/engine/campus_metadata.g.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_career.dart' show CampusRecordedScene;
import '../../domain/models/campus_dialogue.dart'
    show DialogueScene, campusIfStageFromSceneId, campusIfStageSceneId;
import '../../domain/models/campus_run.dart';
import 'scene/campus_scene_spec.dart';
import 'scene/campus_walk_motion.dart';
import 'scene_registry/scene_defaults.dart';
import 'scene_registry/if_stage_specs.dart';
import 'scene_registry/ending_specs.dart';
import 'scene_registry/dining_and_locations.dart';
import 'scene_registry/campaign_stories.dart';
import 'scene_registry/daily_actions_specs.dart';
import 'scene_registry/fixed_event_specs.dart';
import 'scene_registry/social_outing_specs.dart';
import 'scene_registry/weekly_class_and_holiday_specs.dart';
import 'scene_registry/approved_and_core.dart';
import 'scene_registry/workshop_specs.dart';

/// Each occurrence resolves one visual contract; named events never follow a
/// narrative sceneSource into a different event's visuals.
bool campusUsesScientificPosters(String id, String? source) {
  final authored = (campusSceneRegistry[id] ??
          campusSceneRegistry[approvedCampusEventsById[id]?.scene])
      ?.posterStyle;
  if (authored == CampusPosterStyle.scientific) return true;
  // Classrooms are the only dynamic route allowed to inherit poster styling.
  return (id.startsWith('classroom:') || id.startsWith('weekly_class:')) &&
      campusSceneRegistry[source]?.posterStyle == CampusPosterStyle.scientific &&
      source != 'conference';
}

CampusSceneLighting campusSceneLighting(
  CampusTask task, {
  CampusRun? run,
  String? choiceId,
  String? variant,
}) =>
    campusSceneSpec(task, run: run, choiceId: choiceId, variant: variant)
        .lighting;

final _classroomSceneData =
    jsonDecode(campusClassroomScenesJson) as Map<String, dynamic>;
final _classroomCourseCodes =
    Map<String, String>.from(_classroomSceneData['courseCodes'] as Map);

String _canonicalClassroomCourse(String value) {
  final code = value.replaceAll(RegExp(r'\s+'), '').toUpperCase();
  return _classroomCourseCodes[code] ?? code;
}

final _classroomScenes = Map<String, ({
  CampusSetting setting,
  CampusSetting? scheduledSeminar,
})>.unmodifiable({
  for (final entry in (_classroomSceneData['courses']
      as Map<String, dynamic>).entries)
    entry.key: (
      setting: CampusSetting.values.byName(entry.value['setting'] as String),
      scheduledSeminar: _scheduledSeminarFor(entry.key, entry.value),
    ),
});

CampusSetting? _scheduledSeminarFor(String course, Map<String, dynamic> data) {
  if (data['useScheduledVenue'] != true) return null;
  final venue = data['scheduledSeminar'];
  if (venue is! String) {
    return CampusFallbackPolicy.failMissingConfig(
        'scene.course', 'No scheduled seminar binding for "$course"');
  }
  return CampusSetting.values.byName(venue);
}

CampusSetting _classroomSettingForCourse(String course,
    {WeeklyClassVenue? scheduledVenue}) {
  final binding = _classroomScenes[_canonicalClassroomCourse(course)];
  if (binding == null) {
    return CampusFallbackPolicy.failMissingConfig(
        'scene.course', 'No classroom binding for "$course"');
  }
  if (scheduledVenue == WeeklyClassVenue.poster) return CampusSetting.posterHall;
  final seminar = binding.scheduledSeminar;
  if (seminar == null || scheduledVenue == null) {
    return binding.setting;
  }
  return switch (scheduledVenue) {
    WeeklyClassVenue.computer => CampusSetting.computerClass,
    WeeklyClassVenue.seminar => seminar,
    WeeklyClassVenue.lab => CampusSetting.materialsLab,
    WeeklyClassVenue.media => CampusSetting.mediaClass,
    WeeklyClassVenue.poster => CampusSetting.posterHall,
  };
}

CampusSceneSpec campusWeeklyClassSceneSpec(
  CampusWeeklyClassSession session, {
  String? choiceId,
}) {
  if (choiceId == 'weekly_class:skipSocial') {
    return const CampusSceneSpec(
      CampusSetting.cafe,
      CampusSceneActivity.drink,
      EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      visualContactId: 'mentor_club',
      playback: CampusScenePlayback.pingPong,
    );
  }
  if (choiceId == 'weekly_class:skip') {
    return const CampusSceneSpec(
      CampusSetting.dorm,
      CampusSceneActivity.sleep,
      EventAct.walk,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing,
      playback: CampusScenePlayback.pingPong,
    );
  }
  if (choiceId == 'weekly_class:skipWork') {
    return const CampusSceneSpec(
      CampusSetting.parcelDesk,
      CampusSceneActivity.booth,
      EventAct.walk,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.working,
      playback: CampusScenePlayback.pingPong,
    );
  }
  final act = switch (session.activity) {
    WeeklyClassActivity.compute ||
    WeeklyClassActivity.debug ||
    WeeklyClassActivity.prototype =>
      EventAct.lab,
    WeeklyClassActivity.ask => EventAct.talk,
    WeeklyClassActivity.listen ||
    WeeklyClassActivity.model ||
    WeeklyClassActivity.write ||
    WeeklyClassActivity.peerReview ||
    WeeklyClassActivity.submit ||
    WeeklyClassActivity.present =>
      EventAct.homework,
  };
  return CampusSceneSpec(
    _classroomSettingForCourse(session.courseId, scheduledVenue: session.venue),
    CampusSceneActivity.values.byName(session.activity.name),
    act,
    isSolo: false,
    ambientLoop: CampusAmbientLoop.working,
    speaker: session.professor,
    cueMode: CampusSceneCueMode.classroom,
    playback: CampusScenePlayback.pingPong,
  );
}

final _authoredCampusSceneRegistry = <String, CampusSceneSpec>{
  ...diningAndLocations,
  ...campaignStories,
  ...dailyActionSceneSpecs,
  ...fixedEventSceneSpecs,
  ...socialOutingSceneSpecs,
  ...weeklyClassAndHolidaySceneSpecs,
  ...approvedAndCore,
  ...workshopSceneSpecs,
};

final campusSceneRegistry = _buildSceneRegistry();

final campusSceneBindingsById = _uniqueSceneBindings([
  campusSceneRegistry,
  campusEndingSpecs,
  campusEndingVariantSpecs,
  {
    for (final entry in ifStageSceneSpecs.entries)
      campusIfStageSceneId(entry.key.$1, entry.key.$2): entry.value,
  },
  {
    for (final role in const ['roommate', 'study_partner', 'senior', 'rival',
      'mentor_club'])
      for (final level in const [1, 2, 3, 4])
        CampusMilestoneCopyCatalog.sceneId(role, level):
          _networkMilestoneScene(role, level)!,
    for (final node in CampusClassmateRoster.crushSlots)
      for (final level in const [1, 2, 3, 4])
        CampusMilestoneCopyCatalog.sceneId(node, level):
          _crushMilestoneScene(node, level)!,
  },
]);


Map<String, CampusSceneSpec> _buildSceneRegistry() {
  return _uniqueSceneBindings([
    diningAndLocations, campaignStories, dailyActionSceneSpecs, fixedEventSceneSpecs, socialOutingSceneSpecs, weeklyClassAndHolidaySceneSpecs, approvedAndCore,
    workshopSceneSpecs, _activitySceneBindings(_authoredCampusSceneRegistry),
  ]);
}

Map<String, CampusSceneSpec> _uniqueSceneBindings(
    Iterable<Map<String, CampusSceneSpec>> groups) {
  final result = <String, CampusSceneSpec>{};
  for (final group in groups) {
    for (final entry in group.entries) {
      if (result.containsKey(entry.key)) {
        throw StateError('Duplicate campus scene binding: ${entry.key}');
      }
      result[entry.key] = entry.value;
    }
  }
  return Map.unmodifiable(result);
}

/// Authored stories bind by their stable copy key, never by the session or
/// the action that opened the story. Cast identity is resolved separately.
CampusTask campusVisualTaskForDialogue(CampusTask entry, String dialogueId,
    {bool hasInvitedContact = false}) {
  // The routine copy is shared with solo outings and core classes. An explicit
  // invitation uses its paired visual binding without changing that copy.
  if (hasInvitedContact) {
    final key = switch ((entry.sceneSource, dialogueId)) {
      ('baySunset', 'regular:baySunset') => 'peerInvite:baySunset',
      ('gcc', 'regular:gcc') => 'peerStudy:academic',
      _ => null,
    };
    if (key != null) {
      return CampusTask(key, entry.title, entry.detail, entry.metric, entry.ap,
          entry.points, sceneKey: key, contactBond: entry.contactBond);
    }
  }
  final story = campusEventRegistry.byId[dialogueId];
  if (story is ScheduledCampusStory) {
    if (story.sceneKeys.contains(entry.visualKey)) return entry;
    return CampusFallbackPolicy.failMissingConfig('scene.dialogue',
        'Scene "${entry.visualKey}" is not registered for schedule "$dialogueId"');
  }
  if (dialogueId == 'regular:${entry.sceneSource ?? entry.id}' ||
      dialogueId == 'regular:${entry.id}') {
    campusSceneSpec(entry);
    return entry;
  }
  final key = dialogueId;
  if (key == entry.visualKey) {
    campusSceneSpec(entry);
    return entry;
  }
  final result = CampusTask(key, entry.title, entry.detail, entry.metric,
      entry.ap, entry.points, contactBond: entry.contactBond);
  campusSceneSpec(result);
  return result;
}

/// Resolve visuals using the branch selected alongside the dialogue copy.
CampusSceneSpec campusSceneForDialogue(CampusTask task, DialogueScene dialogue,
        {String? choiceId}) =>
    campusResolveDialogueScene(task, dialogue, choiceId: choiceId);

/// Returns the explicit outcome scene key authored on the selected choice, if any.
String? campusOutcomeSceneKeyForChoice(
  DialogueScene dialogue,
  String? choiceId,
) {
  if (choiceId == null) return null;
  for (final choice in dialogue.choices) {
    if (choice.choiceId == choiceId) {
      final key = choice.outcomeSceneKey?.trim();
      return (key == null || key.isEmpty) ? null : key;
    }
  }
  return null;
}

CampusSceneSpec campusResolveDialogueScene(
  CampusTask task,
  DialogueScene dialogue, {
  String? choiceId,
}) {
  final outcomeKey = campusOutcomeSceneKeyForChoice(dialogue, choiceId);
  if (outcomeKey != null) {
    return _resolveScene(
      outcomeKey,
      task.sceneSource,
      task.metric,
      task.course,
      variant: dialogue.visualVariant,
    );
  }
  return campusSceneSpec(task,
      variant: dialogue.visualVariant, choiceId: choiceId);
}

/// Returns whether [spec] still matches the authored base scene registered for
/// [sceneId] (same setting, activity, and act). When a dialogue choice outcome
/// or stage variant switches to a different scene, authored drawers keyed by
/// [sceneId] must not hijack rendering back to the base event.
bool campusSpecMatchesAuthoredScene(String sceneId, CampusSceneSpec spec) {
  final base = campusSceneBindingsById[sceneId];
  if (base == null) return true;
  return base.setting == spec.setting &&
      base.activity == spec.activity &&
      base.act == spec.act;
}

CampusSceneSpec campusSceneSpec(
  CampusTask task, {
  CampusRun? run,
  String? choiceId,
  String? variant,
}) =>
    _resolveScene(
      task.visualKey,
      task.sceneSource,
      task.metric,
      task.course,
      run: run,
      choiceId: choiceId,
      variant: variant,
    );

CampusSceneSpec campusRecordedSceneSpec(
  CampusTask task,
  CampusRecordedScene recorded,
) {
  final spec = campusSceneSpec(task,
      choiceId: recorded.choiceId, variant: recorded.variant);
  return spec.isSolo && recorded.styleKey != null
      ? campusSceneSpecWithPartner(spec, spec.speaker)
      : spec;
}

CampusSetting eventSetting(
  CampusTask task, {
  CampusRun? run,
  String? choiceId,
  String? variant,
}) =>
    campusSceneSpec(task, run: run, choiceId: choiceId, variant: variant)
        .setting;

CampusSceneSpec? _crushMilestoneScene(String nodeId, int level) {
  const dusk = CampusSceneLighting.evening;
  const night = CampusSceneLighting.midnight;
  const day = CampusSceneLighting.daylight;
  final venue = switch ((nodeId, level)) {
    ('crush_1', 1) => (CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk, dusk),
    ('crush_1', 2) => (CampusSetting.bayBalcony, CampusSceneActivity.drink, EventAct.chat, dusk),
    ('crush_1', 3) => (CampusSetting.sportsLawn, CampusSceneActivity.audience, EventAct.date, dusk),
    ('crush_1', 4) => (CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk, night),
    ('crush_2', 1) => (CampusSetting.cafe, CampusSceneActivity.peerReview, EventAct.chat, day),
    ('crush_2', 2) => (CampusSetting.convenienceStore, CampusSceneActivity.eat, EventAct.meal, night),
    ('crush_2', 3) => (CampusSetting.treeAvenue, CampusSceneActivity.tour, EventAct.walk, dusk),
    ('crush_2', 4) => (CampusSetting.cafe, CampusSceneActivity.eat, EventAct.date, dusk),
    ('crush_3', 1) => (CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.chat, night),
    ('crush_3', 2) => (CampusSetting.atrium, CampusSceneActivity.meet, EventAct.chat, CampusSceneLighting.morning),
    ('crush_3', 3) => (CampusSetting.treeAvenue, CampusSceneActivity.tour, EventAct.walk, night),
    ('crush_3', 4) => (CampusSetting.academicWaterCourt, CampusSceneActivity.meet, EventAct.chat, dusk),
    _ => null,
  };
  if (venue == null) return null;
  final (setting, activity, act, lighting) = venue;
  return CampusSceneSpec(
    setting,
    activity,
    act,
    isSolo: false,
    lighting: lighting,
    ambientLoop: switch (activity) {
      CampusSceneActivity.doorRain => CampusAmbientLoop.rain,
      CampusSceneActivity.tour => CampusAmbientLoop.walking,
      CampusSceneActivity.microwave ||
      CampusSceneActivity.serveOden ||
      CampusSceneActivity.wakeRush ||
      CampusSceneActivity.write ||
      CampusSceneActivity.peerReview ||
      CampusSceneActivity.compute ||
      CampusSceneActivity.compare ||
      CampusSceneActivity.debug ||
      CampusSceneActivity.present ||
      CampusSceneActivity.listen ||
      CampusSceneActivity.ask ||
      CampusSceneActivity.poster ||
      CampusSceneActivity.submit ||
      CampusSceneActivity.revision ||
      CampusSceneActivity.accept ||
      CampusSceneActivity.mentor ||
      CampusSceneActivity.contest ||
      CampusSceneActivity.model ||
      CampusSceneActivity.interview ||
      CampusSceneActivity.meet ||
      CampusSceneActivity.prototype ||
      CampusSceneActivity.audience ||
      CampusSceneActivity.backstage ||
      CampusSceneActivity.soundcheck ||
      CampusSceneActivity.perform ||
      CampusSceneActivity.hangPhoto ||
      CampusSceneActivity.viewPhoto ||
      CampusSceneActivity.portrait ||
      CampusSceneActivity.booth ||
      CampusSceneActivity.packBooth ||
      CampusSceneActivity.career ||
      CampusSceneActivity.gameTable ||
      CampusSceneActivity.arcadePlay ||
      CampusSceneActivity.pizza ||
      CampusSceneActivity.chicken ||
      CampusSceneActivity.eat ||
      CampusSceneActivity.drink ||
      CampusSceneActivity.cart ||
      CampusSceneActivity.prep ||
      CampusSceneActivity.dumpling ||
      CampusSceneActivity.zongzi ||
      CampusSceneActivity.mooncake ||
      CampusSceneActivity.pumpkin ||
      CampusSceneActivity.couplet ||
      CampusSceneActivity.card ||
      CampusSceneActivity.sleep ||
      CampusSceneActivity.remote ||
      CampusSceneActivity.pickup ||
      CampusSceneActivity.roommateParcels ||
      CampusSceneActivity.roommatePacking ||
      CampusSceneActivity.watchSunset ||
      CampusSceneActivity.boardTrain ||
      CampusSceneActivity.leaveCrossing ||
      CampusSceneActivity.listenToRain ||
      CampusSceneActivity.phone ||
      CampusSceneActivity.wash ||
      CampusSceneActivity.dry ||
      CampusSceneActivity.payment ||
      CampusSceneActivity.water ||
      CampusSceneActivity.record ||
      CampusSceneActivity.volunteerRun ||
      CampusSceneActivity.picnic ||
      CampusSceneActivity.sportsWatch ||
      CampusSceneActivity.travelPhoto ||
      CampusSceneActivity.catMeet ||
      CampusSceneActivity.find ||
      CampusSceneActivity.countdown ||
      CampusSceneActivity.ride ||
      CampusSceneActivity.swim ||
      CampusSceneActivity.part ||
      CampusSceneActivity.piano ||
      CampusSceneActivity.jog ||
      CampusSceneActivity.riddle ||
      CampusSceneActivity.watchScare =>
        CampusAmbientLoop.breathing,
    },
    speaker: ('Companion', '同伴'),
    travelLoop: activity == CampusSceneActivity.tour
        ? CampusTravelLoop.beside
        : null,
    playback: switch ((nodeId, level)) {
      ('crush_3', 1) => CampusScenePlayback.pingPong,
      ('crush_3', 2) => CampusScenePlayback.forward,
      _ when activity == CampusSceneActivity.tour =>
        CampusScenePlayback.offscreenWrap,
      _ => CampusScenePlayback.pingPong,
    },
  );
}

CampusSceneSpec _resolveScene(
  String id,
  String? source,
  String metric,
  String? courseId, {
  CampusRun? run,
  String? choiceId,
  String? variant,
}) {
  if (campusIfStageFromSceneId(id) case (:final routeId, :final stage)) {
    final resolvedVariant =
        variant ?? campusIfRoutesById[routeId]?.variantKeyFor(run);
    if (choiceId != null) {
      final choiceSpec =
          ifStageChoiceSpecs[(resolvedVariant ?? routeId, stage, choiceId)] ??
              ifStageChoiceSpecs[(routeId, stage, choiceId)];
      if (choiceSpec != null) return choiceSpec;
    }
    if (resolvedVariant != null) {
      final variantSpec = ifStageVariantSpecs[(routeId, stage, resolvedVariant)];
      if (variantSpec != null) return variantSpec;
    }
  }
  final named = campusSceneBindingsById[id];
  if (named != null) return named;
  final parts = id.split(':');
  final course = switch (parts) {
    ['classroom' || 'weekly_class' || 'course', final String key] => key,
    ['weekly_class', final String key, final String week]
        when (int.tryParse(week) ?? -1) >= 0 => key,
    _ => null,
  };
  if (course != null) {
    if (courseId != null &&
        _canonicalClassroomCourse(courseId) != _canonicalClassroomCourse(course)) {
      return CampusFallbackPolicy.failMissingConfig('scene.course',
          'Scene "$id" declares course "$courseId" instead of "$course"');
    }
    final setting = _classroomSettingForCourse(course);
    return CampusSceneSpec(
      setting, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Instructor', '老师'),
      cueMode: CampusSceneCueMode.classroom,
      posterStyle: campusUsesScientificPosters(id, source)
          ? CampusPosterStyle.scientific
          : CampusPosterStyle.exhibition,
      playback: CampusScenePlayback.pingPong,
    );
  }
  return CampusFallbackPolicy.failMissingConfig(
    'scene.id',
    'Unregistered campus scene for id="$id", source="$source", metric="$metric", course="$courseId"',
  );
}

// Dynamic producers bind stable keys directly. The render registry never
// interprets week, slot, revision or contact components to select a venue.
Map<String, CampusSceneSpec> _activitySceneBindings(
    Map<String, CampusSceneSpec> base) {
  const friend = ('Friend', '朋友');
  const companion = ('Companion', '同伴');
  const professor = ('Professor', '教授');
  const dusk = CampusSceneLighting.evening;
  const loop = CampusScenePlayback.pingPong;
  const wrap = CampusScenePlayback.offscreenWrap;
  return {
    'peerInvite:lake': const CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking,
      speaker: friend,
      playback: wrap, travelLoop: CampusTravelLoop.tour),
    'peerInvite:baySunset': const CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking, lighting: dusk,
      speaker: friend,
      playback: loop, travelLoop: CampusTravelLoop.tour, loopsOnChoice: true),
    'peerInvite:shanghai': _withScenePartner(base['shanghai']!, friend),
    'peerInvite:hangzhou': _withScenePartner(base['hangzhou']!, friend),
    'peerInvite:theatre': _withScenePartner(base['theatre']!, friend),
    'peerInvite:stalls': _withScenePartner(base['stalls']!, friend),
    'peerMeal:mammamia': defaultCampusSceneSpec(CampusSetting.pizzeria,
      CampusSceneActivity.pizza, loop, EventAct.meal, false, friend, dusk),
    'peerMeal:goobne': defaultCampusSceneSpec(CampusSetting.chicken,
      CampusSceneActivity.chicken, loop, EventAct.meal, false, friend, dusk),
    'peerMeal:stalls': defaultCampusSceneSpec(CampusSetting.foodCart,
      CampusSceneActivity.eat, loop, EventAct.meal, false, friend, dusk),
    'peerStudy:academic': defaultCampusSceneSpec(CampusSetting.library,
      CampusSceneActivity.peerReview, loop, EventAct.talk, false, friend),
    'peerStudy:research': defaultCampusSceneSpec(CampusSetting.teamStudy,
      CampusSceneActivity.compare, loop, EventAct.lab, false, friend),
    'course:practice': defaultCampusSceneSpec(CampusSetting.library,
      CampusSceneActivity.write, loop, EventAct.homework),
    'course:midterm': defaultCampusSceneSpec(CampusSetting.library,
      CampusSceneActivity.write, loop, EventAct.homework),
    'course:makeup': defaultCampusSceneSpec(CampusSetting.library,
      CampusSceneActivity.write, loop, EventAct.homework),
    'facultyCustom': defaultCampusSceneSpec(CampusSetting.facultyOffice,
      CampusSceneActivity.mentor, loop, EventAct.talk, false, professor),
    'relationCustom': base['peerChat']!,
    'dateMeet:fair': defaultCampusSceneSpec(CampusSetting.posterHall,
      CampusSceneActivity.booth, loop, EventAct.chat, false, companion),
    'dateMeet:guestLecture': _withScenePartner(base['guestLecture']!, companion),
    'dateMeet:teachBack': _withScenePartner(base['teachBack']!, companion),
    'dateMeet:hackTeam': _withScenePartner(base['hackTeam']!, companion),
    'dateMeet:social': _withScenePartner(base['social']!, companion),
    'dateMeet:cultureBooth': _withScenePartner(base['cultureBooth']!, companion),
    'dateMeet:studyBuddy': _withScenePartner(base['studyBuddy']!, companion),
    'dateMeet:majorMixer': _withScenePartner(base['majorMixer']!, companion),
    'canteenNight:shareTable': base['canteen']!,
    'outing:bubbleTea': defaultCampusSceneSpec(CampusSetting.cafe,
      CampusSceneActivity.drink, loop, EventAct.meal, false, companion),
    'outing:dinner:mammamia': defaultCampusSceneSpec(CampusSetting.pizzeria,
      CampusSceneActivity.pizza, loop, EventAct.meal, false, companion, dusk),
    'outing:dinner:goobne': defaultCampusSceneSpec(CampusSetting.chicken,
      CampusSceneActivity.chicken, loop, EventAct.meal, false, companion, dusk),
    'outing:dinner:stalls': defaultCampusSceneSpec(CampusSetting.foodCart,
      CampusSceneActivity.eat, loop, EventAct.meal, false, companion, dusk),
    'outing:bistroDinner': defaultCampusSceneSpec(CampusSetting.bayBistro,
      CampusSceneActivity.eat, loop, EventAct.meal, false, companion, dusk),
    'outing:dayuBayRide': const CampusSceneSpec(CampusSetting.bayBikePath,
      CampusSceneActivity.ride, EventAct.walk,
      isSolo: false, speaker: companion, lighting: dusk,
      ambientLoop: CampusAmbientLoop.walking, playback: wrap,
      travelLoop: CampusTravelLoop.cycling),
    'outing:dayuBayStalls': defaultCampusSceneSpec(CampusSetting.foodCart,
      CampusSceneActivity.eat, loop, EventAct.meal, false, companion),
    'outing:studentMusical': defaultCampusSceneSpec(CampusSetting.theatre,
      CampusSceneActivity.audience, loop, EventAct.music, false, companion),
    'outing:friendPhotoShow': const CampusSceneSpec(CampusSetting.gallery,
      CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, speaker: companion, ambientLoop: CampusAmbientLoop.working,
      playback: wrap, travelLoop: CampusTravelLoop.gallery),
    'outcome:xjtluCup:sub': const CampusSceneSpec(
      CampusSetting.stadiumStand, CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.forward,
      drawer: CampusSceneDrawer.footballSubstitution,
      speaker: ('Teammate', '校队队友'),
    ),
    'outcome:campusBreakfast:coffee': const CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.morning,
      playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
    ),
    'outcome:noodlePickup:milkTea': const CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.meal,
      isSolo: false, speaker: ('Classmate', '同班同学'),
      visualContactId: 'role:noodlePickup:classmate',
      ambientLoop: CampusAmbientLoop.breathing,
      playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
    ),
    'outcome:travel:join': const CampusSceneSpec(
      CampusSetting.railStation, CampusSceneActivity.boardTrain, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.forward, drawer: CampusSceneDrawer.railGate,
    ),
    'outcome:travel:stay': const CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.offscreenWrap, drawer: CampusSceneDrawer.shared,
      travelLoop: CampusTravelLoop.tour, loopsOnChoice: true,
    ),
    'outcome:baySunset:walk': const CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      lighting: CampusSceneLighting.evening,
      playback: CampusScenePlayback.offscreenWrap, drawer: CampusSceneDrawer.shared,
      travelLoop: CampusTravelLoop.tour, loopsOnChoice: true,
    ),
  };
}

CampusSceneSpec campusSceneSpecWithPartner(
  CampusSceneSpec variant,
  (String, String)? speaker,
) =>
    _withScenePartner(variant, speaker);

CampusSceneSpec _withScenePartner(CampusSceneSpec variant, (String, String)? speaker) {
  return CampusSceneSpec(variant.setting, variant.activity, variant.act,
    isSolo: false,
    ambientLoop: variant.ambientLoop,
    lighting: variant.lighting,
    speaker: speaker,
    interaction: variant.interaction,
    cueMode: variant.cueMode,
    posterStyle: variant.posterStyle,
    photographyWorkshop: variant.photographyWorkshop,
    galleryArtwork: variant.galleryArtwork,
    dormLightsOut: variant.dormLightsOut,
    convenienceStoreExterior: variant.convenienceStoreExterior,
    playback: variant.playback,
    matchingUniformShirt: variant.matchingUniformShirt,
    drawer: variant.drawer, visualContactId: variant.visualContactId,
    travelLoop: variant.travelLoop, loopsOnChoice: variant.loopsOnChoice,
    motionMilliseconds: variant.motionMilliseconds);
}

CampusSceneSpec? _networkMilestoneScene(String roleId, int level) {
  const day = CampusSceneLighting.daylight;
  const dusk = CampusSceneLighting.evening;
  const night = CampusSceneLighting.midnight;
  final venue = switch ((roleId, level)) {
    ('roommate', 1) => (CampusSetting.dorm, CampusSceneActivity.roommateParcels, EventAct.chat, day),
    ('roommate', 2) => (CampusSetting.dorm, CampusSceneActivity.drink, EventAct.chat, dusk),
    ('roommate', 3) => (CampusSetting.dorm, CampusSceneActivity.eat, EventAct.chat, night),
    ('roommate', 4) => (CampusSetting.dorm, CampusSceneActivity.roommatePacking, EventAct.chat, day),
    ('study_partner', 1) => (CampusSetting.library, CampusSceneActivity.compare, EventAct.homework, day),
    ('study_partner', 2) => (CampusSetting.library, CampusSceneActivity.peerReview, EventAct.homework, day),
    ('study_partner', 3) => (CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.talk, day),
    ('study_partner', 4) => (CampusSetting.teamStudy, CampusSceneActivity.write, EventAct.homework, dusk),
    ('senior', 1) => (CampusSetting.coveredWalk, CampusSceneActivity.meet, EventAct.walk, day),
    ('senior', 2) => (CampusSetting.cafe, CampusSceneActivity.compare, EventAct.chat, day),
    ('senior', 3) => (CampusSetting.courtyard, CampusSceneActivity.peerReview, EventAct.talk, day),
    ('senior', 4) => (CampusSetting.academicFront, CampusSceneActivity.portrait, EventAct.chat, day),
    ('rival', 1) => (CampusSetting.printCorner, CampusSceneActivity.compare, EventAct.lab, day),
    ('rival', 2) => (CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab, dusk),
    ('rival', 3) => (CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk, day),
    ('rival', 4) => (CampusSetting.seminarRoom, CampusSceneActivity.peerReview, EventAct.lab, dusk),
    ('mentor_club', 1) => (CampusSetting.theatre, CampusSceneActivity.packBooth, EventAct.walk, dusk),
    ('mentor_club', 2) => (CampusSetting.posterHall, CampusSceneActivity.booth, EventAct.chat, dusk),
    ('mentor_club', 3) => (CampusSetting.theatre, CampusSceneActivity.backstage, EventAct.music, dusk),
    ('mentor_club', 4) => (CampusSetting.clubroom, CampusSceneActivity.mentor, EventAct.chat, dusk),
    _ => null,
  };
  if (venue == null) return null;
  final (setting, action, act, lighting) = venue;
  return defaultCampusSceneSpec(
    setting,
    action, action == CampusSceneActivity.packBooth || (roleId == 'senior' && level == 4)
        ? CampusScenePlayback.forward
        : CampusScenePlayback.pingPong,
    act,
    false,
    campusRecurringContacts[roleId] ??
        CampusFallbackPolicy.failMissingConfig(
            'scene.milestone', 'Missing recurring contact for "$roleId"'),
    lighting);
}
