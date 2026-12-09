part of 'campus_event_scene.dart';

/// Each occurrence resolves one visual contract; named events never follow a
/// narrative sceneSource into a different event's visuals.
enum CampusAmbientLoop {
  breathing(5400),
  walking(4600),
  working(5100),
  rain(4200),
  appliance(3900);

  const CampusAmbientLoop(this.milliseconds);
  final int milliseconds;
  Duration get period => Duration(milliseconds: milliseconds);
}

enum CampusScenePlayback { pingPong, forward, offscreenWrap }

enum CampusSceneLighting { daylight, morning, evening, midnight }

enum CampusSceneCueMode { expression, classroom, phoneMessage }
enum CampusPosterStyle { exhibition, scientific }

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

CampusSceneLighting campusSceneLighting(CampusTask task) =>
    campusSceneSpec(task).lighting;

class CampusSceneSpec {
  const CampusSceneSpec(
    this.setting,
    this.activity,
    this.act, {
    required this.isSolo,
    required this.ambientLoop,
    this.lighting = CampusSceneLighting.daylight,
    this.speaker,
    this.interaction,
    this.walkingRoute = CampusWalkingRoute.turnBack,
    this.cueMode = CampusSceneCueMode.expression,
    this.posterStyle = CampusPosterStyle.exhibition,
    this.photographyWorkshop = false,
    this.playbackOverride,
    this.matchingUniformShirt,
  });

  final CampusSetting setting;
  final CampusSceneActivity activity;
  final EventAct act;
  final bool isSolo;
  final CampusAmbientLoop ambientLoop;
  final CampusSceneLighting lighting;
  final (String, String)? speaker;
  final CampusWalkingInteraction? interaction;
  final CampusWalkingRoute walkingRoute;
  final CampusSceneCueMode cueMode;
  final CampusPosterStyle posterStyle;
  final bool photographyWorkshop;
  final CampusScenePlayback? playbackOverride;
  final Color? matchingUniformShirt;

  CampusScenePlayback get playback {
    if (playbackOverride case final mode?) return mode;
    if (walkingRoute == CampusWalkingRoute.offscreenWrap ||
        setting == CampusSetting.track ||
        activity == CampusSceneActivity.ride ||
        activity == CampusSceneActivity.swim) {
      return CampusScenePlayback.offscreenWrap;
    }
    if (setting == CampusSetting.deliveryLocker &&
        activity == CampusSceneActivity.pickup) {
      // The hinged door has an uninterrupted opening and closing cycle.
      return CampusScenePlayback.pingPong;
    }
    return switch (activity) {
      CampusSceneActivity.doorRain ||
      CampusSceneActivity.wakeRush ||
      CampusSceneActivity.serveOden ||
      CampusSceneActivity.pickup ||
      CampusSceneActivity.packBooth ||
      CampusSceneActivity.part ||
      CampusSceneActivity.tour ||
      CampusSceneActivity.volunteerRun ||
      CampusSceneActivity.dry =>
        CampusScenePlayback.forward,
      _ when interaction != null => CampusScenePlayback.forward,
      _ => CampusScenePlayback.pingPong,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is CampusSceneSpec &&
      setting == other.setting &&
      activity == other.activity &&
      act == other.act &&
      isSolo == other.isSolo &&
      ambientLoop == other.ambientLoop &&
      lighting == other.lighting &&
      speaker == other.speaker &&
      interaction == other.interaction &&
      walkingRoute == other.walkingRoute &&
      cueMode == other.cueMode &&
      posterStyle == other.posterStyle &&
      photographyWorkshop == other.photographyWorkshop &&
      playbackOverride == other.playbackOverride &&
      matchingUniformShirt == other.matchingUniformShirt;

  @override
  int get hashCode => Object.hash(setting, activity, act, isSolo, ambientLoop,
      lighting, speaker, interaction, walkingRoute, cueMode, posterStyle,
      photographyWorkshop, playbackOverride, matchingUniformShirt);
}

CampusSetting _classroomSettingForCourse(String rawCourse,
    {WeeklyClassVenue? fallbackVenue}) {
  if (fallbackVenue == WeeklyClassVenue.poster) {
    return CampusSetting.posterHall;
  }
  final course = rawCourse.replaceAll(RegExp(r'[\s_-]+'), '').toUpperCase();
  return switch (course) {
    'CS101' || 'COMPSCI101' || 'MATH101' || 'MATH105' =>
      CampusSetting.tieredHall,
    'PE' => CampusSetting.badmintonHall,
    'CHEM110' => CampusSetting.teachingLab,
    'ARHU102' => CampusSetting.screeningRoom,
    'ARHU101' || 'IS205' => CampusSetting.mediaClass,
    'CCORE202' || 'SOSC101' => CampusSetting.hybridForum,
    _ when course.startsWith('EAP') || course.startsWith('WOC') ||
        course.startsWith('WRITING') =>
      CampusSetting.seminarRoom,
    _ when course.startsWith('BIOL') => CampusSetting.biologyLab,
    _ when course.startsWith('PHYS') => CampusSetting.physicsLab,
    _ when course.startsWith('CHEM') => CampusSetting.teachingLab,
    _ when course.startsWith('MATSCI') || course.startsWith('ENV') =>
      CampusSetting.materialsLab,
    _ when course.startsWith('MEDIA') || course.startsWith('ARTS') ||
        course.startsWith('DES') =>
      CampusSetting.mediaClass,
    _
        when ((course.startsWith('CS') || course.startsWith('COMPSCI')) &&
                course != 'CS208' &&
                course != 'COMPSCI208') ||
            course.startsWith('STAT') ||
            course.startsWith('DATA') =>
      CampusSetting.computerClass,
    _ => switch (fallbackVenue) {
        WeeklyClassVenue.computer => CampusSetting.computerClass,
        WeeklyClassVenue.seminar =>
          RegExp(r'^(MATH|STAT|PHYS|ECON|FIN|CHEM|BIOL)').hasMatch(course)
              ? CampusSetting.lecture
              : CampusSetting.seminarRoom,
        WeeklyClassVenue.lab => CampusSetting.materialsLab,
        WeeklyClassVenue.media => CampusSetting.mediaClass,
        WeeklyClassVenue.poster => CampusSetting.posterHall,
        null => CampusSetting.lecture,
      },
  };
}

CampusSceneSpec campusWeeklyClassSceneSpec(CampusWeeklyClassSession session) {
  final act = switch (session.activity) {
    WeeklyClassActivity.compute ||
    WeeklyClassActivity.debug ||
    WeeklyClassActivity.prototype =>
      EventAct.lab,
    WeeklyClassActivity.ask => EventAct.talk,
    _ => EventAct.homework,
  };
  return CampusSceneSpec(
    _classroomSettingForCourse(session.courseId, fallbackVenue: session.venue),
    CampusSceneActivity.values.byName(session.activity.name),
    act,
    isSolo: false,
    ambientLoop: CampusAmbientLoop.working,
    speaker: session.professor,
    cueMode: CampusSceneCueMode.classroom,
  );
}

abstract final class _WorkshopSpeakers {
  static const code = ('Groupmate', '同组同学');
  static const film = ('Editing partner', '剪辑搭档');
  static const interview = ('Interview partner', '访谈搭档');
  static const photo = ('Photography club member', '摄影社同学');
  static const reading = ('Reading group member', '读书会同学');
  static const research = ('Research partner', '科研搭档');
}

const _authoredCampusSceneRegistry = <String, CampusSceneSpec>{
  ..._diningAndLocations,
  ..._campaignStories,
  ..._dailyAndSocial,
  ..._approvedAndCore,
};

final campusSceneRegistry =
    Map<String, CampusSceneSpec>.unmodifiable(_authoredCampusSceneRegistry);


CampusSceneSpec _scene(
  CampusSetting setting,
  CampusSceneActivity activity, [
  EventAct act = EventAct.walk,
  bool solo = true,
  (String, String)? speaker,
  CampusSceneLighting lighting = CampusSceneLighting.daylight,
]) =>
    CampusSceneSpec(setting, activity, act,
        isSolo: solo,
        lighting: lighting,
        speaker: speaker,
        ambientLoop: act == EventAct.walk
            ? CampusAmbientLoop.walking
            : CampusAmbientLoop.working);

/// Authored stories bind by their stable copy key, never by the session or
/// the action that opened the story. Cast identity is resolved separately.
CampusTask campusVisualTaskForDialogue(CampusTask entry, String dialogueId) {
  final story = campusEventRegistry.byId[dialogueId];
  final isQueuedStory = story?.pool != null;
  final rawKey = dialogueId;
  final milestone = CampusMilestoneCopyCatalog.parseSceneId(rawKey);
  final key = milestone == null
      ? rawKey
      : CampusMilestoneCopyCatalog.sceneId(milestone.nodeId, milestone.level);
  final hasScene = campusIfRouteIdFromSceneId(key) != null ||
      milestone != null ||
      campusSceneRegistry.containsKey(key);
  if (!hasScene) {
    if (isQueuedStory || rawKey.startsWith('if_') ||
        rawKey.startsWith('network_milestone:')) {
      CampusFallbackPolicy.failMissingConfig(
          'scene.dialogue', 'No registered scene for dialogue "$dialogueId"');
    }
    return entry; // Selectable venues and courses carry their own visual key.
  }
  if (key == entry.id && !isQueuedStory) return entry;
  return CampusTask(key, entry.title, entry.detail, entry.metric,
      entry.ap, entry.points, contactBond: entry.contactBond);
}

CampusSceneSpec campusSceneSpec(CampusTask task) =>
    _resolveScene(task.id, task.sceneSource, task.metric, task.course);

CampusSetting eventSetting(CampusTask task) => campusSceneSpec(task).setting;

/// Paired authored scenes must be validated even when cast resolution failed.
bool campusHasAuthoredSceneDrawer(String sceneId) =>
    _sceneDrawers.containsKey(sceneId);

CampusSceneSpec? _crushMilestoneScene(String nodeId, int level) {
  const dusk = CampusSceneLighting.evening;
  const night = CampusSceneLighting.midnight;
  const day = CampusSceneLighting.daylight;
  final venue = switch ((nodeId, level)) {
    ('crush_1', 1) => (CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk, dusk),
    ('crush_1', 2) => (CampusSetting.bayBalcony, CampusSceneActivity.drink, EventAct.chat, dusk),
    ('crush_1', 3) => (CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.chat, dusk),
    ('crush_1', 4) => (CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk, night),
    ('crush_2', 1) => (CampusSetting.cafe, CampusSceneActivity.peerReview, EventAct.chat, day),
    ('crush_2', 2) => (CampusSetting.treeAvenue, CampusSceneActivity.tour, EventAct.walk, dusk),
    ('crush_2', 3) => (CampusSetting.convenienceStore, CampusSceneActivity.eat, EventAct.meal, night),
    ('crush_2', 4) => (CampusSetting.bayBalcony, CampusSceneActivity.meet, EventAct.chat, dusk),
    ('crush_3', 1) => (CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.chat, night),
    ('crush_3', 2) => (CampusSetting.campusGate, CampusSceneActivity.meet, EventAct.chat, CampusSceneLighting.morning),
    ('crush_3', 3) => (CampusSetting.treeAvenue, CampusSceneActivity.tour, EventAct.walk, night),
    ('crush_3', 4) => (CampusSetting.readingSteps, CampusSceneActivity.meet, EventAct.chat, dusk),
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
      _ => CampusAmbientLoop.breathing,
    },
    speaker: ('Companion', '同伴'),
    walkingRoute: activity == CampusSceneActivity.tour
        ? CampusWalkingRoute.offscreenWrap
        : CampusWalkingRoute.turnBack,
    playbackOverride: switch ((nodeId, level)) {
      ('crush_1', 3) || ('crush_3', 1) => CampusScenePlayback.pingPong,
      ('crush_3', 2) => CampusScenePlayback.forward,
      _ => null,
    },
  );
}

CampusSceneSpec _resolveScene(
    String id, String? source, String metric, String? courseId) {
  final milestone = CampusMilestoneCopyCatalog.parseSceneId(id);
  if (milestone != null) {
    final crushScene = _crushMilestoneScene(milestone.nodeId, milestone.level);
    if (crushScene != null) return crushScene;
    final trackScene = _networkMilestoneScene(milestone.roleId, milestone.level);
    if (trackScene != null) return trackScene;
    CampusFallbackPolicy.failMissingConfig(
        'scene.milestone', 'No registered scene for milestone "$id"');
  }
  if (id == 'dateMeet' && source == 'fair') {
    return _scene(CampusSetting.posterHall, CampusSceneActivity.booth,
        EventAct.chat, false, ('Companion', '同伴'));
  }
  // The legacy route ID also names an evening backdrop. Its lunch variant
  // carries shareTable as the source and uses the indoor daytime canteen.
  if (id == 'canteenNight' && source == 'shareTable') {
    return campusSceneRegistry['canteen']!;
  }
  if (id == 'sortRush' && source == 'commonsMaze') {
    return campusSceneRegistry['commonsMaze']!;
  }
  if (id.startsWith('peerInvite:') && id.endsWith(':lake')) {
    return const CampusSceneSpec(
        CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
        isSolo: false, ambientLoop: CampusAmbientLoop.walking,
        speaker: ('Friend', '朋友'), walkingRoute: CampusWalkingRoute.offscreenWrap);
  }
  if (id == 'dateMeet' || id == 'peerChat' || id.startsWith('peerInvite:')) {
    final variant = campusSceneRegistry[source];
    if (variant != null) {
      return CampusSceneSpec(variant.setting, variant.activity, variant.act,
          isSolo: false,
          ambientLoop: variant.ambientLoop,
          lighting: variant.lighting,
          speaker: campusSceneRegistry[id]?.speaker ??
              variant.speaker ??
              ('Companion', '同伴'),
          interaction: variant.interaction,
          walkingRoute: variant.walkingRoute,
          cueMode: variant.cueMode,
          posterStyle: variant.posterStyle,
          photographyWorkshop: variant.photographyWorkshop,
          playbackOverride: variant.playbackOverride,
          matchingUniformShirt: variant.matchingUniformShirt);
    }
  }
  if (campusIfRouteIdFromSceneId(id) != null) {
    return _resolveIfScene(id);
  }
  final named = campusSceneRegistry[id];
  if (named != null) return named;
  if (id.startsWith('classroom:') || id.startsWith('weekly_class:')) {
    final parts = id.split(':');
    final course = courseId ?? (parts.length > 1 ? parts[1] : parts.last);
    final setting = _classroomSettingForCourse(course);
    return CampusSceneSpec(
      setting, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Instructor', '老师'),
      cueMode: CampusSceneCueMode.classroom,
      posterStyle: campusUsesScientificPosters(id, source)
          ? CampusPosterStyle.scientific
          : CampusPosterStyle.exhibition,
    );
  }
  if (id.startsWith('dining:')) return campusSceneRegistry['meal']!;
  if (id.startsWith('peerMeal:')) {
    return _resolvePeerMealVenue(id.split(':').last);
  }
  if (id.startsWith('peerStudy:')) {
    return id.endsWith(':research')
        ? _scene(CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.lab,
            false, ('Classmate', '同学'))
        : _scene(CampusSetting.library, CampusSceneActivity.peerReview,
            EventAct.talk, false, ('Classmate', '同学'));
  }
  if (id.startsWith('outing:')) {
    if (source == 'mammamia' || source == 'goobne') {
      return _resolvePeerMealVenue(source!);
    }
    return switch (id.split(':').last) {
      '0' => _scene(CampusSetting.cafe, CampusSceneActivity.drink,
          EventAct.meal, false, ('Companion', '同伴')),
      '1' => _scene(CampusSetting.bayBistro, CampusSceneActivity.eat,
          EventAct.meal, false, ('Companion', '同伴'), CampusSceneLighting.evening),
      '2' => _scene(CampusSetting.bayBikePath, CampusSceneActivity.ride,
          EventAct.walk, false, ('Companion', '同伴'), CampusSceneLighting.evening),
      '3' => _scene(CampusSetting.foodCart, CampusSceneActivity.eat,
          EventAct.meal, false, ('Companion', '同伴')),
      '4' => _scene(CampusSetting.theatre, CampusSceneActivity.audience,
          EventAct.music, false, ('Companion', '同伴')),
      '5' => _scene(CampusSetting.gallery, CampusSceneActivity.viewPhoto,
          EventAct.talk, false, ('Companion', '同伴')),
      _ => CampusFallbackPolicy.failMissingConfig(
          'scene.outing',
          'Unknown outing scene "$id" (source="$source")',
        ),
    };
  }
  if (id.startsWith('course:') || id.startsWith('makeup:')) {
    return _scene(
        CampusSetting.library, CampusSceneActivity.write, EventAct.homework);
  }
  if (id.startsWith('facultyCustom:')) {
    return _scene(CampusSetting.facultyOffice, CampusSceneActivity.mentor,
        EventAct.talk, false, ('Professor', '教授'));
  }
  if (id.startsWith('relationCustom:') || id.startsWith('peerInvite:')) {
    return campusSceneRegistry['peerChat']!;
  }
  if (source != null) {
    final bySource = campusSceneRegistry[source];
    if (bySource != null) return bySource;
  }
  final authored =
      campusProgrammes[id]?.sceneSource ?? campusRouteTasks[id]?.sceneSource;
  final programme = campusSceneRegistry[authored];
  if (programme != null) return programme;
  throw StateError(
    'Unregistered campus scene for id="$id", source="$source", metric="$metric", course="$courseId"',
  );
}

CampusSceneSpec _resolvePeerMealVenue(String venue) {
  return switch (venue) {
    'mammamia' => _scene(CampusSetting.pizzeria, CampusSceneActivity.pizza,
        EventAct.meal, false, ('Friend', '朋友'), CampusSceneLighting.evening),
    'goobne' => _scene(CampusSetting.chicken, CampusSceneActivity.chicken,
        EventAct.meal, false, ('Friend', '朋友'), CampusSceneLighting.evening),
    'stalls' => _scene(CampusSetting.foodCart, CampusSceneActivity.eat,
        EventAct.meal, false, ('Friend', '朋友'), CampusSceneLighting.evening),
    _ => CampusFallbackPolicy.failMissingConfig(
        'scene.peerMeal',
        'Unknown peerMeal venue "$venue"',
      ),
  };
}

CampusSceneSpec? _networkMilestoneScene(String roleId, int level) {
  const day = CampusSceneLighting.daylight;
  const dusk = CampusSceneLighting.evening;
  const night = CampusSceneLighting.midnight;
  final venue = switch ((roleId, level)) {
    ('roommate', 1) => (CampusSetting.dorm, CampusSceneActivity.roommateParcels, EventAct.chat, day),
    ('roommate', 2) => (CampusSetting.dorm, CampusSceneActivity.drink, EventAct.chat, dusk),
    ('roommate', 3) => (CampusSetting.dorm, CampusSceneActivity.dry, EventAct.chat, night),
    ('roommate', 4) => (CampusSetting.dorm, CampusSceneActivity.roommatePacking, EventAct.chat, day),
    ('study_partner', 1) => (CampusSetting.library, CampusSceneActivity.compare, EventAct.homework, day),
    ('study_partner', 2) => (CampusSetting.library, CampusSceneActivity.peerReview, EventAct.homework, day),
    ('study_partner', 3) => (CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.talk, day),
    ('study_partner', 4) => (CampusSetting.teamStudy, CampusSceneActivity.write, EventAct.homework, dusk),
    ('senior', 1) => (CampusSetting.academicFront, CampusSceneActivity.meet, EventAct.walk, day),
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
  return _scene(
    setting,
    action,
    act,
    false,
    campusRecurringContacts[roleId] ?? ('Companion', '同伴'),
    lighting,
  );
}

CampusSceneSpec _resolveIfScene(String id) {
  final routeId = campusIfRouteIdFromSceneId(id);
  final stage = id.endsWith('_stage3')
      ? 3
      : id.endsWith('_stage2')
          ? 2
          : id.endsWith('_stage1')
              ? 1
              : null;
  final spec = routeId != null && stage != null
      ? _ifStageSceneSpecs[(routeId, stage)]
      : null;
  if (spec == null) {
    CampusFallbackPolicy.failMissingConfig(
      'scene.if',
      'Unregistered IF scene for id="$id" (routeId="$routeId", stage="$stage")',
    );
  }
  return spec;
}

void _lateNightDesk(_EventPainter a, Canvas c, double _) {
  a._drawLateNightDm(c);
  a.box(c, 143, 128, 8, 2, 1, const Color(0xff52616e));
  a.line(c, 147, 128, 147, 123, const Color(0xff52616e), 1);
  a.oval(c, 147, 122, 4.8, 3.8, const Color(0xff7e8e9b));
}

void _studyWhiteboard(_EventPainter a, Canvas c, double t) {
  final phase = (t / _resultStart).clamp(0.0, 1.0);
  a._drawAmbientDetail(c);
  a._sceneOccupied.add(const Rect.fromLTRB(118, 53, 187, 132));
  c.save();
  c.translate(0, -16);
  a._drawRollingWhiteboardScene(c, phase);
  c.restore();
  a.runner(c, const Offset(79, 150), false, true, 0, false, a.character);
  a.runner(c, const Offset(222, 150), true, false, 0, false,
      a.companion ?? a.character, gesture: 2 + math.sin(t * math.pi * 8) * 2);
  a._drawActivityAccent(c);
}

void _gardenSearch(_EventPainter a, Canvas c, double t) {
  a._drawAmbientDetail(c);
  a._drawGardenSearch(c, (t / _resultStart).clamp(0.0, 1.0));
  a._drawActivityAccent(c);
}
