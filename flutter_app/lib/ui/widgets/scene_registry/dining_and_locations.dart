import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const diningAndLocations = <String, CampusSceneSpec>{
  'peerInvite': CampusSceneSpec(CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
    isSolo: false, ambientLoop: CampusAmbientLoop.breathing, speaker: ('New classmate', '新认识的同学')),
  'orientation:key': CampusSceneSpec(CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:class': CampusSceneSpec(CampusSetting.lecture, CampusSceneActivity.ask, EventAct.talk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:walk': CampusSceneSpec(CampusSetting.garden, CampusSceneActivity.meet, EventAct.walk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working,
    walkingRoute: CampusWalkingRoute.offscreenWrap,
    speaker: ('Orientation leader', '迎新领队')),
  'orientation:poster': CampusSceneSpec(CampusSetting.atrium, CampusSceneActivity.booth, EventAct.repair,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:show': CampusSceneSpec(CampusSetting.theatre, CampusSceneActivity.present, EventAct.music,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队')),
  'orientation:finale': CampusSceneSpec(CampusSetting.sportsLawn, CampusSceneActivity.audience, EventAct.music,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening, speaker: ('Orientation leader', '迎新领队')),
  'late_study_stream_first': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'podcast_comment_dm': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      cueMode: CampusSceneCueMode.phoneMessage),
  'campus_scrim_sub': CampusSceneSpec(CampusSetting.groupGaming, CampusSceneActivity.arcadePlay, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, speaker: ('Teammate', '队友')),
  'esports_replay_review': CampusSceneSpec(CampusSetting.dormGaming, CampusSceneActivity.compare, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, speaker: ('Team captain', '队长')),
  'top_student_notes_share': CampusSceneSpec(CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, speaker: ('Classmate', '同学')),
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
      speaker: ('Class group', '课程小组'),
      walkingRoute: CampusWalkingRoute.offscreenWrap),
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
};
