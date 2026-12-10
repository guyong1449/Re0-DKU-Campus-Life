import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const approvedAndCore = <String, CampusSceneSpec>{
  // Dedicated locked scene keys for aligned approved events.
  'dormMooncake': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.mooncake, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Roommate', '室友'), playback: CampusScenePlayback.pingPong),
  'winterReturnDorm': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.roommatePacking, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'nationalDayCampus': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'mayDayTripScene': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.meet, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Travel companion', '同行同学'), playback: CampusScenePlayback.pingPong),
  'gardenBenchWalk': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'cultureFestBooth': CampusSceneSpec(
      CampusSetting.courtyard, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.festival,
      speaker: ('Booth volunteer', '展位同学'), playback: CampusScenePlayback.pingPong),
  'gcc': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Teammate', '组员'), playback: CampusScenePlayback.pingPong),
  'work': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'makeupReview': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'study': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'class': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'research': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Research partner', '科研搭档'), playback: CampusScenePlayback.pingPong),
  'meal': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'artExhibition': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.gallery),
  'social': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'life': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'club': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.perform, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'rest': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.sleep, EventAct.walk,
      isSolo: true, dormLightsOut: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'peerMeal': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'dateMeet': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Companion', '同伴'), playback: CampusScenePlayback.pingPong),
  'peerChat': CampusSceneSpec(
      CampusSetting.courtyard, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'offlineDemo': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('IB lab partner', 'IB 实验室搭档'), playback: CampusScenePlayback.pingPong),
  'canteenMicrowaveRewind': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'rainyHallwayDoor': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.forward),
  'midnightCallScreen': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'autumnCrossroad': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'adventGlowingScreen': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'dormCurtainMorning': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.wakeRush, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.morning, playback: CampusScenePlayback.forward),
  'phoneStorageAlbum': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'lateNightMicStream': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'homework': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'lakeWalk': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
};
