import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const approvedAndCore = <String, CampusSceneSpec>{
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
      speaker: ('Travel companion', '同行同学'),
      walkingRoute: CampusWalkingRoute.offscreenWrap),
  'gardenBenchWalk': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'cultureFestBooth': CampusSceneSpec(
      CampusSetting.courtyard, CampusSceneActivity.booth, EventAct.chat,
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
