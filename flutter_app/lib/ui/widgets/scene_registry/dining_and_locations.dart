import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const campusFirstMeetingSceneKeys = {
  'peerInvite:che': 'peerInvite',
  'peerInvite:maya': 'firstMeet:genEd',
  'peerInvite:he': 'firstMeet:libraryAtrium',
  'peerInvite:yan': 'firstMeet:dayuBayLawn',
};

const diningAndLocations = <String, CampusSceneSpec>{
  'peerInvite': CampusSceneSpec(CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
    isSolo: false, ambientLoop: CampusAmbientLoop.breathing, speaker: ('New friend', '新朋友'), playback: CampusScenePlayback.pingPong),
  'firstMeet:genEd': CampusSceneSpec(
    CampusSetting.seminarRoom, CampusSceneActivity.meet, EventAct.chat,
    isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
    speaker: ('New friend', '新朋友'), playback: CampusScenePlayback.pingPong,
  ),
  'firstMeet:libraryAtrium': CampusSceneSpec(
    CampusSetting.atrium, CampusSceneActivity.meet, EventAct.chat,
    isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
    speaker: ('New friend', '新朋友'), playback: CampusScenePlayback.pingPong,
  ),
  'firstMeet:dayuBayLawn': CampusSceneSpec(
    CampusSetting.lake, CampusSceneActivity.meet, EventAct.chat,
    isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
    lighting: CampusSceneLighting.evening,
    speaker: ('New friend', '新朋友'), playback: CampusScenePlayback.pingPong,
  ),
  'orientation:key': CampusSceneSpec(CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队'), playback: CampusScenePlayback.pingPong),
  'orientation:class': CampusSceneSpec(CampusSetting.lecture, CampusSceneActivity.ask, EventAct.talk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队'), playback: CampusScenePlayback.pingPong),
  'orientation:walk': CampusSceneSpec(CampusSetting.garden, CampusSceneActivity.meet, EventAct.walk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working,
    speaker: ('Orientation leader', '迎新领队'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.pavilion),
  'orientation:poster': CampusSceneSpec(CampusSetting.atrium, CampusSceneActivity.booth, EventAct.repair,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队'), playback: CampusScenePlayback.pingPong),
  'orientation:show': CampusSceneSpec(CampusSetting.theatre, CampusSceneActivity.present, EventAct.music,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Orientation leader', '迎新领队'), playback: CampusScenePlayback.pingPong),
  'orientation:finale': CampusSceneSpec(CampusSetting.sportsLawn, CampusSceneActivity.audience, EventAct.music,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening, speaker: ('Orientation leader', '迎新领队'), playback: CampusScenePlayback.pingPong),
  'late_study_stream_first': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'podcast_comment_dm': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      cueMode: CampusSceneCueMode.phoneMessage, playback: CampusScenePlayback.pingPong),
  'campus_scrim_sub': CampusSceneSpec(CampusSetting.groupGaming, CampusSceneActivity.arcadePlay, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'esports_replay_review': CampusSceneSpec(CampusSetting.dormGaming, CampusSceneActivity.compare, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'top_student_notes_share': CampusSceneSpec(CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.homework,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'copy_mentor_schedule': CampusSceneSpec(CampusSetting.lecture, CampusSceneActivity.mentor, EventAct.talk,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Guest speaker', '主讲人'), playback: CampusScenePlayback.pingPong),
  'library_opposite_seat': CampusSceneSpec(CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.date,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Someone special', '心动对象'), playback: CampusScenePlayback.pingPong),
  'extra_iced_coffee': CampusSceneSpec(CampusSetting.coveredWalk, CampusSceneActivity.drink, EventAct.date,
    isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Someone special', '心动对象'), playback: CampusScenePlayback.pingPong),
  'local_model_breakthrough': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.compute, EventAct.lab,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'semester_notes_rag': CampusSceneSpec(CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'friday_suzhou_impulse': CampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'station_waiting_homework': CampusSceneSpec(CampusSetting.railStation, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  // Existing painters and backgrounds, paired for the named dining/life events.
  'mammamiaPizza': CampusSceneSpec(
      CampusSetting.pizzeria, CampusSceneActivity.pizza, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'goobneChicken': CampusSceneSpec(
      CampusSetting.chicken, CampusSceneActivity.chicken, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'poolSwim': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.swimming),
  'pianoPracticeRoom': CampusSceneSpec(
      CampusSetting.pianoRoom, CampusSceneActivity.piano, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'shoppingArcadePlay': CampusSceneSpec(
      CampusSetting.arcade, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Roommate', '室友'), playback: CampusScenePlayback.pingPong),

  'fieldTripWanxiang': CampusSceneSpec(
      CampusSetting.corporateOffice, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Class group', '课程小组'), playback: CampusScenePlayback.forward, motionMilliseconds: campusFieldTripRendezvousMilliseconds),
  'fieldTripFilmArchive': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Class group', '课程小组'), playback: CampusScenePlayback.forward, motionMilliseconds: campusFieldTripRendezvousMilliseconds),
  'fieldTripYipuGarden': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Class group', '课程小组'),
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.gardenTour),
  'fieldTripMuseumOfWu': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Class group', '课程小组'), playback: CampusScenePlayback.forward, motionMilliseconds: campusFieldTripRendezvousMilliseconds),

  'piano_room_open_slot': CampusSceneSpec(
      CampusSetting.pianoRoom, CampusSceneActivity.piano, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'print_corner_reverse': CampusSceneSpec(CampusSetting.printCorner,
      CampusSceneActivity.revision, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'canteen_last_dumplings': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'bike_bell_repair_shift': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
};
