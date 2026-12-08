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

bool campusUsesScientificPosters(String id, String? source) {
  const science = {'srsPoster', 'acad:srsPoster'};
  if (science.contains(id)) return true;
  if (id == 'conference') return true;
  // A borrowed source must not turn an authored humanities/photo scene blue.
  return (id.startsWith('classroom:') || id.startsWith('weekly_class:')) &&
      science.contains(source);
}

bool _isPhotographyWorkshop(String id, String? source) =>
    [id, source].any((key) =>
        key == 'workshop:photo' || key?.startsWith('workshop/photo/') == true);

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
  });

  final CampusSetting setting;
  final CampusSceneActivity activity;
  final EventAct act;
  final bool isSolo;
  final CampusAmbientLoop ambientLoop;
  final CampusSceneLighting lighting;
  final (String, String)? speaker;
  final CampusWalkingInteraction? interaction;

  CampusScenePlayback get playback {
    if (setting == CampusSetting.track ||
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
      interaction == other.interaction;

  @override
  int get hashCode => Object.hash(setting, activity, act, isSolo, ambientLoop,
      lighting, speaker, interaction);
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
  'peerInvite': CampusSceneSpec(CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
    isSolo: false, ambientLoop: CampusAmbientLoop.breathing, speaker: ('New classmate', '新认识的同学')),
  'orientation:key': CampusSceneSpec(CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:class': CampusSceneSpec(CampusSetting.lecture, CampusSceneActivity.ask, EventAct.talk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:walk': CampusSceneSpec(CampusSetting.garden, CampusSceneActivity.meet, EventAct.walk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:poster': CampusSceneSpec(CampusSetting.atrium, CampusSceneActivity.booth, EventAct.repair,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:show': CampusSceneSpec(CampusSetting.theatre, CampusSceneActivity.present, EventAct.music,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:finale': CampusSceneSpec(CampusSetting.sportsLawn, CampusSceneActivity.audience, EventAct.music,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening, speaker: ('Orientation leader', '迎新领队')),
  'late_study_stream_first': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'podcast_comment_dm': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'campus_scrim_sub': CampusSceneSpec(CampusSetting.groupGaming, CampusSceneActivity.arcadePlay, EventAct.game,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Teammate', '队友')),
  'esports_replay_review': CampusSceneSpec(CampusSetting.groupGaming, CampusSceneActivity.compare, EventAct.game,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, speaker: ('Team captain', '队长')),
  'top_student_notes_share': CampusSceneSpec(CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.homework,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Classmate', '同学')),
  'copy_mentor_schedule': CampusSceneSpec(CampusSetting.lecture, CampusSceneActivity.mentor, EventAct.talk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Guest speaker', '主讲人')),
  'library_opposite_seat': CampusSceneSpec(CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.date,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Someone special', '心动对象')),
  'extra_iced_coffee': CampusSceneSpec(CampusSetting.coveredWalk, CampusSceneActivity.drink, EventAct.date,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Someone special', '心动对象')),
  'local_model_breakthrough': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.compute, EventAct.lab,
    isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'semester_notes_rag': CampusSceneSpec(CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
    isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'friday_suzhou_impulse': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening),
  'station_waiting_homework': CampusSceneSpec(CampusSetting.atrium, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working),
  // Existing painters and backgrounds, paired for the named dining/life events.
  'mammamiaPizza': CampusSceneSpec(
      CampusSetting.pizzeria, CampusSceneActivity.pizza, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'goobneChicken': CampusSceneSpec(
      CampusSetting.chicken, CampusSceneActivity.chicken, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'poolSwim': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'pianoPracticeRoom': CampusSceneSpec(
      CampusSetting.pianoRoom, CampusSceneActivity.piano, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'shoppingArcadePlay': CampusSceneSpec(
      CampusSetting.arcade, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Roommate', '室友')),

  'fieldTripWanxiang': CampusSceneSpec(
      CampusSetting.corporateOffice, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Class group', '课程小组')),
  'fieldTripFilmArchive': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Class group', '课程小组')),
  'fieldTripYipuGarden': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Class group', '课程小组')),
  'fieldTripMuseumOfWu': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Class group', '课程小组')),

  'piano_room_open_slot': CampusSceneSpec(
      CampusSetting.pianoRoom, CampusSceneActivity.piano, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'print_corner_reverse': CampusSceneSpec(CampusSetting.printCorner,
      CampusSceneActivity.revision, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'canteen_last_dumplings': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友')),
  'bike_bell_repair_shift': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  // The current campaign catalog, authored by event ID.
  'behavior_subject': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Xiao Lin', '小林')),
  'model_un_debate': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Debate teammate', '辩论队友')),
  'bio_culture_crash': CampusSceneSpec(
      CampusSetting.biologyLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Lab group', '实验组员')),
  'materials_sem_queue': CampusSceneSpec(
      CampusSetting.materialsLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dayuwan_water_sample': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.record, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('Xiao Li', '小李')),
  'curation_labels': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Xiao Chen', '小陈')),
  'film_construction_audio': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.debug, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Xiao Wang', '小王')),
  'finance_margin_call': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Groupmate', '组员')),
  'fieldwork_dialect': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Resident', '当地居民')),
  'interactive_installation': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.debug, EventAct.repair,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Xiao Lin', '小林')),
  'parametric_model_fail': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'health_community_survey': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Resident', '社区居民')),
  'archive_manuscript': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.find, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'china_oral_history': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Local resident', '老街坊')),
  'behavior_replication_check': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Lab partner', '实验搭档')),
  'ppe_argument_map': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'ppe_policy_clinic': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.ask, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Instructor', '带队老师')),
  'governance_hearing_minutes': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'governance_implementation_map': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Instructor', '带队老师')),
  'bio_faint_band': CampusSceneSpec(
      CampusSetting.biologyLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Senior student', '学姐')),
  'materials_sample_crack': CampusSceneSpec(
      CampusSetting.innovationStudio, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Lab partner', '实验搭档')),
  'environment_sensor_drift': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'econometrics_sign_flip': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Groupmate', '组员')),
  'fieldwork_consent_rewrite': CampusSceneSpec(CampusSetting.readingWindows,
      CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Interviewee', '受访者')),
  'amcs_solver_divergence': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'amcs_counterexample': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同班同学')),
  'ds_label_leakage': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ds_missing_data_audit': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'design_user_misclick': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Test participant', '受试同学')),
  'health_question_translation': CampusSceneSpec(CampusSetting.mediaBooth,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'humanities_footnote_trail': CampusSceneSpec(CampusSetting.readingWindows,
      CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'china_place_name_bridge': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长')),
  'wifi_ddl': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.submit, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'api_quota_midnight': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'roommate_game_queue': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening,
      speaker: ("Roommate", "室友")),
  'mahjong_fourth_seat': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, speaker: ('Roommate', '室友')),
  'lawn_badminton_match': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Badminton partner', '羽毛球搭档')),
  'track_night_run': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.midnight,
      speaker: ('Running partner', '夜跑搭档')),
  'pool_lane_checkin': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: false,
      speaker: ('Lane partner', '同泳道同学'),
      ambientLoop: CampusAmbientLoop.breathing),
  'dayuwan_evening_ride': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ('Riding buddy', '骑行搭档')),
  'used_monitor_meetup': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Seller', '卖家')),
  'ai_fake_library': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'takeout_mystery': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'familymart_professor': CampusSceneSpec(
      CampusSetting.convenienceStore, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Professor', '教授')),
  'library_tea_room': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Study partner', '学习搭档')),
  'cat_on_keyboard': CampusSceneSpec(
      CampusSetting.convenienceStore, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'peer_tutoring': CampusSceneSpec(CampusSetting.seminarRoom,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'club_trailer_edit': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'hrc_reimbursement': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'esports_boosting': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'food_vlog_ad': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'miniprogram_rush': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dayuwan_radio': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'teammate_missing': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'local_model_todo': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.morning),
  'crisis_rainy_door': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ('Project partner', '项目搭档')),
  'crisis_midnight_call': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'crisis_autumn_crossroad': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'canteen_microwave_rewind': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.midnight),
  'ev_outlier': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_presentation_2am': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_825_morning': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.wakeRush, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.morning),
  'ev_thursday_clash': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening),
  'ev_midnight_dm': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_ai_neuro_quip': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_sleepless_friday': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_dayuwan_new_spot': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ("Classmate", "同学")),
  'ev_silent_group_chat': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ev_album_full': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ev_canteen_gpa_anxiety': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ("Friend", "朋友")),
  'anonymous_treehole': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'two_crushes_table': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ("Classmate", "同学")),
  'showcase_topic_clash': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Classmate", "同学")),
  'encrypted_usb': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.compute, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'library_rain_walk': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ("Someone special", "心动对象")),
  'concert_ticket_scam': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ai_bluff_report': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'esports_scrim_invite': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Teammate", "队友")),
  'dayuwan_sunset_bike': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ("Friend", "朋友")),
  'familymart_oden_midnight': CampusSceneSpec(CampusSetting.convenienceStore,
      CampusSceneActivity.serveOden, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友')),
  'gym_badminton_deuce': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Partner", "球友")),
  'campus_livehouse_encore': CampusSceneSpec(
      CampusSetting.backstage, CampusSceneActivity.soundcheck, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Bandmate", "乐队同伴")),
  'dorm_mahjong_after_midterm': CampusSceneSpec(
      CampusSetting.dormLounge, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Roommate", "室友")),
  'course_reg_freeze': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'lib_security_eleven_pm': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      speaker: ("Security guard", "保安")),
  'sem_grid_drop': CampusSceneSpec(
      CampusSetting.materialsLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'senior_group_meeting_invite': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Senior student", "学长")),
  'kunshan_parent_tutoring': CampusSceneSpec(CampusSetting.seminarRoom,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Student", "学生")),
  'offcampus_shoot_referral': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.record, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Café owner', '咖啡馆店主')),
  'locker_wrong_meal_code': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening),
  'laundry_rain_tumble': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.dry, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'roommate_late_lamp': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ("Roommate", "室友")),
  'shanghai_weekend_last_train': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),

  // Authored daily actions and earlier standalone scene variants.
  'ac': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.remote, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'algoRelay': CampusSceneSpec(
      CampusSetting.computerClass, CampusSceneActivity.contest, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档')),
  'alumniCoffee': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Alumnus', '校友')),
  'arcadeDate': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.rollingToken,
      speaker: ('Companion', '同伴')),
  'arcadeSnake': CampusSceneSpec(
      CampusSetting.trayReturn, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.trays,
      speaker: ('Friend', '朋友')),
  'archive': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compare, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'audioEdit': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'band': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'baseline': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'bayBoardGame': CampusSceneSpec(
      CampusSetting.bayRoundRoom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友')),
  'bayNightRun': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.midnight),
  'bayRide': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'baySunset': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening),
  'boardLost': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'boardgameTeach': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'bookTranslation': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'boothShift': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Clubmate', '社团同伴')),
  'campusCatPlay': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'canteen': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'canteenNight': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Meal buddy', '饭搭子')),
  'cat': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'cc3': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.ask, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'cloudHold': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'clubMusical': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'clubRehearsal': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'clubShowcase': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'clubWelcome': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'commonsMaze': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'compare': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'conference': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学')),
  'contact': CampusSceneSpec(
      CampusSetting.facultyOffice, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'countdown': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.countdown, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友')),
  'couplets': CampusSceneSpec(
      CampusSetting.workshop, CampusSceneActivity.couplet, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'courseShowcase': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'cultureAfterparty': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.cart, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club teammate', '社团队友')),
  'cultureBooth': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.packBooth, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'data': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dataWalk': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dateInvite': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Companion', '同伴')),
  'dateTogether': CampusSceneSpec(
      CampusSetting.academicWaterCourt, CampusSceneActivity.meet, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Companion', '同伴')),
  'dateWalk': CampusSceneSpec(
      CampusSetting.academicWaterCourt, CampusSceneActivity.tour, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Companion', '同伴')),
  'demoLab': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'demoProjection': CampusSceneSpec(CampusSetting.projectionStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'demoRehearsal': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'designFeedback': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Test participant', '受试同学')),
  'desk': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'diceThesis': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档')),
  'dining:noodles': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dining:salad': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dining:sandwich': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dining:steak': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dinner': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'dormCoop': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Roommate', '室友')),
  'dormReplay': CampusSceneSpec(CampusSetting.dormLounge,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Roommate', '室友')),
  'dragonBoat': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.zongzi, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'dryer': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.dry, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dumplingAlibi': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'earthDay': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Environmental club member', '环保社同学')),
  'ecoHumanities': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Speaker', '主讲人')),
  'exhibit': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Photographer friend', '摄影展的朋友')),
  'expo': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.booth, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'fair': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Alumnus', '校友')),
  'family': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'farewell': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'fieldNotebook': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'filmScoreRoom': CampusSceneSpec(
      CampusSetting.avLounge, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'fridayRun': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.jog, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ('Running partner', '跑友')),
  'friendPhoto': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'friendProject': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'friendTea': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'friendsgiving': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'galleryTalk': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Curator', '策展人')),
  'gardenClub': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.water, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'goobne': CampusSceneSpec(
      CampusSetting.chicken, CampusSceneActivity.idle, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'gpuAuction': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'gradPhoto': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.portrait, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'srsPoster': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Poster visitor', '看展的同学')),
  'ballroomConference': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Tablemate', '同桌')),
  'cctTheaterTalk': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.audience, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Classmate', '同学')),
  'baySpringFireworks': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.meet, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友')),
  'greenTrail': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'group': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'guestLecture': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Guest speaker', '主讲人')),
  'guestMethods': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Visiting scholar', '来访学者')),
  'gym': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'hackSprint': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.debug, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'hackTeam': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.prototype, EventAct.repair,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友')),
  'halloween': CampusSceneSpec(
      CampusSetting.haunted, CampusSceneActivity.watchScare, EventAct.hunt,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友')),
  'hangPrints': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'hangzhou': CampusSceneSpec(
      CampusSetting.hangzhou, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'hangzhouDay': CampusSceneSpec(
      CampusSetting.hangzhou, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'help': CampusSceneSpec(
      CampusSetting.facultyOffice, CampusSceneActivity.ask, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'homeMatch': CampusSceneSpec(CampusSetting.stadiumStand,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'innovation': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.submit, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'intern': CampusSceneSpec(
      CampusSetting.corporateOffice, CampusSceneActivity.write, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'kunquSinging': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Kunqu club member', '戏曲社同学')),
  'kunquWalk': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'lab': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('Research partner', '科研搭档')),
  'labUpdate': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'labWrapup': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'lake': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'lakePicnic': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.picnic, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'laundryFold': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.wash, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'lessonOffline': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'libraryCheckNotes': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'libraryClose': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'majorMixer': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长 / 学姐')),
  'makerShow': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档')),
  'mammamia': CampusSceneSpec(
      CampusSetting.pizzeria, CampusSceneActivity.idle, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'mapStories': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'mathModel': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.model, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友')),
  'mayDay': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.ride, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'mentor': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授')),
  'mentorJunior': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.mentor, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'micEncore': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.soundcheck,
      speaker: ('Club member', '社团同学')),
  'midAutumn': CampusSceneSpec(
      CampusSetting.lanterns, CampusSceneActivity.riddle, EventAct.readRiddle,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Meal buddy', '饭搭子')),
  'mock': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.interview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Interviewer', '面试官')),
  'moonCake': CampusSceneSpec(
      CampusSetting.lanterns, CampusSceneActivity.mooncake, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Meal buddy', '饭搭子')),
  'morningSeat': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'music': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'musicListening': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'nationalDay': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Friend', '朋友')),
  'newYearTable': CampusSceneSpec(
      CampusSetting.kitchen, CampusSceneActivity.dumpling, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'campusBreakfast': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.morning),
  'noodlePickup': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'nyuChallenge': CampusSceneSpec(
      CampusSetting.nyuQiantan, CampusSceneActivity.prototype, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'nyuQiantan': CampusSceneSpec(
      CampusSetting.nyuQiantan, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Exchange student', '交流同学')),
  'officeMap': CampusSceneSpec(
      CampusSetting.facultyMapOffice, CampusSceneActivity.ask, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'online': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meeting teammate', '会议组员')),
  'openRehearsal': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'oralHistory': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'paperDecision': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.accept, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.morning),
  'paperDraft': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'paperReply': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.revision, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'paperSubmit': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.submit, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'parcelKit': CampusSceneSpec(
      CampusSetting.parcelDesk, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'parkRun': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.volunteerRun, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'peer': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.peerReview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'personal': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.sleep, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'photoCrit': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'pilot': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'pitch': CampusSceneSpec(
      CampusSetting.innovationStudio, CampusSceneActivity.write, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Teammate', '同学')),
  'plannedLab': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'podcastLive': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Podcast host', '播客主播')),
  'poster': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Activity teammate', '活动搭档')),
  'posterBlank': CampusSceneSpec(
      CampusSetting.printCorner, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Classmate', '同班同学')),
  'posterWalk': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Classmate', '同学')),
  'profCoffee': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授')),
  'profLunch': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授')),
  'projectInterview': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'publicArchive': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'pumpkinCarve': CampusSceneSpec(
      CampusSetting.workshop, CampusSceneActivity.pumpkin, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'rain': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.drink, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'readingCircle': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'referral': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'registration:seats': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.meet, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'relationship:zhou:dating': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.meet, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Partner', '恋人')),
  'relationship:zhou:friends': CampusSceneSpec(
      CampusSetting.academicFront, CampusSceneActivity.part, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Friend', '朋友')),
  'seminar': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学')),
  'shanghai': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'shanghaiDay': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'share': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'shareTable': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'shuttle': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening),
  'sortRush': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'soundCheck': CampusSceneSpec(
      CampusSetting.backstage, CampusSceneActivity.soundcheck, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'source': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.interview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Interviewee', '受访者')),
  'speakerQuestion': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.ask, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学')),
  'springPicnic': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.picnic, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'srs': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.listen, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'stalls': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'studentFilm': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'studyBuddy': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Study partner', '同学')),
  'studyRoomCoop': CampusSceneSpec(
      CampusSetting.groupGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Study partner', '自习搭档')),
  'swapNotes': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'swim': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'takeout': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'teachBack': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'teammate': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友')),
  'thanksKitchen': CampusSceneSpec(
      CampusSetting.kitchen, CampusSceneActivity.prep, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Dinner buddy', '饭搭子')),
  'theatre': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'theatreNight': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.backstage, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'tieredShorts': CampusSceneSpec(
      CampusSetting.tieredCinema, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'topicExperiment': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'track': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.idle, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'trackLaps': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening),
  'translationLab': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'travel': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'visit': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'visitorDay': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Visiting friend', '外校朋友')),
  'volunteer': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.mentor, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Freshman', '新生')),
  'washer': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.wash, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'washerUnion': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.payment, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'winterBreak': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.card, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'workshop/code/computerClass/0': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/computerClass/1': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/computerClass/2': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/computerClass/3': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/0': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/1': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/2': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/cubicles/3': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/0': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/1': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/2': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/code/digitalHub/3': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: _WorkshopSpeakers.code),
  'workshop/film/hybridForum/0': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/hybridForum/1': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/hybridForum/2': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/hybridForum/3': CampusSceneSpec(
      CampusSetting.hybridForum, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/0': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/1': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/2': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/mediaClass/3': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/0': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/1': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/2': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/film/screeningRoom/3': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.film),
  'workshop/interview/clubroom/0': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/clubroom/1': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/clubroom/2': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/clubroom/3': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/0': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/1': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/2': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/mediaBooth/3': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/0': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/1': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/2': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/interview/seminarRoom/3': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.interview),
  'workshop/photo/atrium/0': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/atrium/1': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/atrium/2': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/atrium/3': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/gallery/0': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/gallery/1': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/gallery/2': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/gallery/3': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/posterHall/0': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/posterHall/1': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/posterHall/2': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/photo/posterHall/3': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.photo),
  'workshop/reading/readingSteps/0': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/readingSteps/1': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/readingSteps/2': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/readingSteps/3': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/0': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/1': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/2': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teaRoom/3': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/0': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/1': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/2': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/reading/teamStudy/3': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.reading),
  'workshop/research/computerClass/0': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/computerClass/1': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/computerClass/2': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/computerClass/3': CampusSceneSpec(
      CampusSetting.computerClass,
      CampusSceneActivity.compare,
      EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/0': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/1': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/2': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/digitalHub/3': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/0': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/1': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/2': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'workshop/research/teamStudy/3': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: _WorkshopSpeakers.research),
  'wuhanCherryLane': CampusSceneSpec(
      CampusSetting.wuhanCherryLane, CampusSceneActivity.idle, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'wuhanVisit': CampusSceneSpec(CampusSetting.wuhanCherryLane,
      CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Student trip leader', '带队同学')),
  'xjtluCentral': CampusSceneSpec(
      CampusSetting.xjtluCentral, CampusSceneActivity.idle, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'xjtluCup': CampusSceneSpec(CampusSetting.xjtluCentral,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '校队队友')),
  // Dedicated locked scene keys for aligned approved events.
  'dormMooncake': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.mooncake, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Roommate', '室友')),
  'winterReturnDorm': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'nationalDayCampus': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'mayDayTripScene': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Travel companion', '同行同学')),
  'gardenBenchWalk': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'cultureFestBooth': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Booth volunteer', '展位同学')),
  'gcc': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Teammate', '组员')),
  'work': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'makeupReview': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'study': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'class': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'research': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Research partner', '科研搭档')),
  'meal': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'artExhibition': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'social': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'life': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'club': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.perform, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'rest': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.sleep, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight),
  'peerMeal': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友')),
  'dateMeet': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Companion', '同伴')),
  'peerChat': CampusSceneSpec(
      CampusSetting.courtyard, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'offlineDemo': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening),
  'canteenMicrowaveRewind': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.midnight),
  'rainyHallwayDoor': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ('Project partner', '项目搭档')),
  'midnightCallScreen': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'autumnCrossroad': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'adventGlowingScreen': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dormCurtainMorning': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.wakeRush, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.morning),
  'phoneStorageAlbum': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening),
  'lateNightMicStream': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'homework': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'lakeWalk': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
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
  final key = dialogueId.startsWith('extra:')
      ? dialogueId.substring('extra:'.length)
      : dialogueId;
  if (campusIfRouteIdFromSceneId(key) == null &&
      campusMilestoneContactId(key) == null &&
      !campusSceneRegistry.containsKey(key)) {
    return entry; // Selectable venues and courses already carry their visual variant.
  }
  if (key == entry.id && !dialogueId.startsWith('extra:')) return entry;
  return CampusTask(key, entry.title, entry.detail, entry.metric,
      entry.ap, entry.points, contactBond: entry.contactBond);
}

CampusSceneSpec campusSceneSpec(CampusTask task) =>
    _resolveScene(task.id, task.sceneSource, task.metric, task.course);

CampusSetting eventSetting(CampusTask task) => campusSceneSpec(task).setting;

CampusSceneSpec? _crushMilestoneScene(String nodeId, int level) {
  const dusk = CampusSceneLighting.evening;
  const night = CampusSceneLighting.midnight;
  const day = CampusSceneLighting.daylight;
  final venue = switch ((nodeId, level)) {
    ('crush_1', 1) => (CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk, dusk),
    ('crush_1', 2) => (CampusSetting.bayBalcony, CampusSceneActivity.drink, EventAct.chat, dusk),
    ('crush_1', 3) => (CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.chat, dusk),
    ('crush_1', 4) => (CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk, night),
    ('crush_2', 1) => (CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat, day),
    ('crush_2', 2) => (CampusSetting.bayBikePath, CampusSceneActivity.tour, EventAct.walk, dusk),
    ('crush_2', 3) => (CampusSetting.convenienceStore, CampusSceneActivity.eat, EventAct.meal, night),
    ('crush_2', 4) => (CampusSetting.bayBalcony, CampusSceneActivity.meet, EventAct.chat, dusk),
    ('crush_3', 1) => (CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.chat, night),
    ('crush_3', 2) => (CampusSetting.seminarRoom, CampusSceneActivity.meet, EventAct.chat, day),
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
  );
}

CampusSceneSpec _resolveScene(
    String id, String? source, String metric, String? courseId) {
  final milestone = CampusMilestoneCopyCatalog.parseSceneId(id);
  if (milestone != null) {
    final crushScene = _crushMilestoneScene(milestone.nodeId, milestone.level);
    if (crushScene != null) return crushScene;
    final (setting, action, act) = switch (milestone.roleId) {
      'roommate' => (CampusSetting.dorm, CampusSceneActivity.drink, EventAct.chat),
      'senior' => (CampusSetting.academicFront, CampusSceneActivity.meet, EventAct.walk),
      'rival' => (CampusSetting.cubicles, CampusSceneActivity.peerReview, EventAct.lab),
      'mentor_club' => (CampusSetting.posterHall, CampusSceneActivity.booth, EventAct.chat),
      'study_partner' => (CampusSetting.library, CampusSceneActivity.phone, EventAct.chat),
      _ => (CampusSetting.cafe, CampusSceneActivity.meet, EventAct.chat),
    };
    return _scene(setting, action, act, false,
        campusRecurringContacts[milestone.roleId] ?? ('Companion', '同伴'));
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
    return _scene(CampusSetting.bayBalcony, CampusSceneActivity.tour,
        EventAct.walk, false, ('Friend', '朋友'));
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
          interaction: variant.interaction);
    }
  }
  if (campusIfRouteIdFromSceneId(id) != null) {
    return _resolveIfScene(id);
  }
  final named = campusSceneRegistry[id];
  if (named != null) return named;
  if (const {'skipped', 'accepted', 'declined', 'missed', 'completed'}
      .contains(id)) {
    return campusSceneRegistry['rest'] ??
        _scene(CampusSetting.dorm, CampusSceneActivity.idle, EventAct.walk);
  }
  if (id.startsWith('classroom:') || id.startsWith('weekly_class:')) {
    final parts = id.split(':');
    final course = courseId ?? (parts.length > 1 ? parts[1] : parts.last);
    final setting = _classroomSettingForCourse(course);
    return _scene(setting, CampusSceneActivity.listen, EventAct.talk, false,
        ('Instructor', '老师'));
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
      _ => _scene(CampusSetting.gallery, CampusSceneActivity.viewPhoto,
          EventAct.talk, false, ('Companion', '同伴')),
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
    _ => _scene(CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
        false, ('Friend', '朋友'), CampusSceneLighting.evening),
  };
}

final _ifRouteSceneSpecs = <String, CampusSceneSpec>{
  'pride': _scene(CampusSetting.coveredWalk, CampusSceneActivity.idle,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  'greed': _scene(CampusSetting.library, CampusSceneActivity.write,
      EventAct.homework, true, null, CampusSceneLighting.midnight),
  'sloth': _scene(CampusSetting.dorm, CampusSceneActivity.phone,
      EventAct.chat, true, null, CampusSceneLighting.midnight),
  'vainglory': _scene(CampusSetting.bayBistro, CampusSceneActivity.idle,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  'gluttony': _scene(CampusSetting.library, CampusSceneActivity.write,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  'wrath': _scene(CampusSetting.seminarRoom, CampusSceneActivity.idle,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  'envy': _scene(CampusSetting.dining, CampusSceneActivity.microwave,
      EventAct.repair, true, null, CampusSceneLighting.midnight),
  'advent': _scene(CampusSetting.digitalHub, CampusSceneActivity.compute,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  'galaxy_railway': _scene(CampusSetting.lake, CampusSceneActivity.idle,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  'esports': _scene(CampusSetting.dorm, CampusSceneActivity.phone,
      EventAct.chat, true, null, CampusSceneLighting.midnight),
  'wanderer': _scene(CampusSetting.campusGate, CampusSceneActivity.tour,
      EventAct.walk, true, null, CampusSceneLighting.evening),
};

CampusSceneSpec _resolveIfScene(String id) {
  final routeId = campusIfRouteIdFromSceneId(id);
  return _ifRouteSceneSpecs[routeId] ??
      _scene(CampusSetting.library, CampusSceneActivity.idle,
          EventAct.walk, true, null, CampusSceneLighting.evening);
}
