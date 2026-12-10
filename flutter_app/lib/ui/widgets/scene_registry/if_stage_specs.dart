import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart' show CampusTravelLoop;
import 'scene_defaults.dart';

final ifStageSceneSpecs = <(String, int), CampusSceneSpec>{
  // Pride (傲慢)
  ('pride', 1): defaultCampusSceneSpec(CampusSetting.tieredHall, CampusSceneActivity.present, CampusScenePlayback.pingPong,
      EventAct.talk, true, null, CampusSceneLighting.daylight),
  ('pride', 2): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.compute, CampusScenePlayback.forward,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('pride', 3): defaultCampusSceneSpec(CampusSetting.redLightCrossing, CampusSceneActivity.leaveCrossing, CampusScenePlayback.forward,
      EventAct.walk, false, ('Project teammate', '同组同学'), CampusSceneLighting.evening),
  // Greed (强欲)
  ('greed', 1): defaultCampusSceneSpec(CampusSetting.library, CampusSceneActivity.write, CampusScenePlayback.pingPong,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('greed', 2): defaultCampusSceneSpec(CampusSetting.library, CampusSceneActivity.compare, CampusScenePlayback.pingPong,
      EventAct.homework, true, null, CampusSceneLighting.daylight),
  ('greed', 3): defaultCampusSceneSpec(CampusSetting.library, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  // Sloth (怠惰)
  ('sloth', 1): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('sloth', 2): const CampusSceneSpec(
      CampusSetting.rainyDorm, CampusSceneActivity.listenToRain, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.rain,
      lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  ('sloth', 3): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.sleep, CampusScenePlayback.pingPong,
      EventAct.walk, true, null, CampusSceneLighting.midnight),
  // Vainglory (虚饰)
  ('vainglory', 1): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, CampusScenePlayback.pingPong,
      EventAct.chat, true, null, CampusSceneLighting.evening),
  ('vainglory', 2): defaultCampusSceneSpec(CampusSetting.bayBistro, CampusSceneActivity.payment, CampusScenePlayback.forward,
      EventAct.meal, true, null, CampusSceneLighting.evening),
  ('vainglory', 3): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, CampusScenePlayback.pingPong,
      EventAct.chat, true, null, CampusSceneLighting.evening),
  // Gluttony (暴食)
  ('gluttony', 1): defaultCampusSceneSpec(CampusSetting.library, CampusSceneActivity.compute, CampusScenePlayback.forward,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('gluttony', 2): defaultCampusSceneSpec(CampusSetting.library, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.homework, true, null, CampusSceneLighting.daylight),
  ('gluttony', 3): defaultCampusSceneSpec(CampusSetting.readingWindows, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.homework, true, null, CampusSceneLighting.midnight),
  // Wrath (愤怒)
  ('wrath', 1): defaultCampusSceneSpec(CampusSetting.teamStudy, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.homework, false, ('Teammate', '同组同学'), CampusSceneLighting.daylight),
  ('wrath', 2): defaultCampusSceneSpec(CampusSetting.coveredWalk, CampusSceneActivity.drink, CampusScenePlayback.forward,
      EventAct.chat, false, ('Teammate', '同组同学'), CampusSceneLighting.evening),
  ('wrath', 3): defaultCampusSceneSpec(CampusSetting.seminarRoom, CampusSceneActivity.phone, CampusScenePlayback.pingPong,
      EventAct.talk, false, ('Teammate', '同组同学'), CampusSceneLighting.daylight),
  // Envy (嫉妒)
  ('envy', 1): defaultCampusSceneSpec(CampusSetting.coveredWalk, CampusSceneActivity.meet, CampusScenePlayback.forward,
      EventAct.walk, false, ('Classmate', '同伴'), CampusSceneLighting.evening),
  ('envy', 2): const CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.appliance,
      lighting: CampusSceneLighting.midnight,
      playback: CampusScenePlayback.pingPong),
  ('envy', 3): defaultCampusSceneSpec(CampusSetting.dining, CampusSceneActivity.eat, CampusScenePlayback.pingPong,
      EventAct.meal, false, ('Classmate', '同伴'), CampusSceneLighting.evening),
  // Advent (降临)
  ('advent', 1): defaultCampusSceneSpec(CampusSetting.digitalHub, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  ('advent', 2): defaultCampusSceneSpec(CampusSetting.digitalHub, CampusSceneActivity.debug, CampusScenePlayback.pingPong,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  ('advent', 3): defaultCampusSceneSpec(CampusSetting.digitalHub, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  // Galaxy Railway (银河铁道)
  ('galaxy_railway', 1): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.compute, CampusScenePlayback.forward,
      EventAct.chat, true, null, CampusSceneLighting.midnight),
  ('galaxy_railway', 2): defaultCampusSceneSpec(CampusSetting.treeAvenue, CampusSceneActivity.tour, CampusScenePlayback.forward,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  ('galaxy_railway', 3): defaultCampusSceneSpec(CampusSetting.overpassSunset, CampusSceneActivity.watchSunset, CampusScenePlayback.forward,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  // Esports (上号)
  ('esports', 1): defaultCampusSceneSpec(CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, CampusScenePlayback.pingPong,
      EventAct.game, true, null, CampusSceneLighting.evening),
  ('esports', 2): defaultCampusSceneSpec(CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, CampusScenePlayback.pingPong,
      EventAct.game, true, null, CampusSceneLighting.midnight),
  ('esports', 3): defaultCampusSceneSpec(CampusSetting.dormGaming, CampusSceneActivity.compute, CampusScenePlayback.pingPong,
      EventAct.game, false, ('Roommate', '室友'), CampusSceneLighting.midnight),
  // Wanderer (漫游)
  ('wanderer', 1): defaultCampusSceneSpec(CampusSetting.railStation, CampusSceneActivity.boardTrain, CampusScenePlayback.forward,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  ('wanderer', 2): const CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      lighting: CampusSceneLighting.midnight,
      playback: CampusScenePlayback.forward),
  ('wanderer', 3): defaultCampusSceneSpec(CampusSetting.dorm, CampusSceneActivity.phone, CampusScenePlayback.pingPong,
      EventAct.chat, true, null, CampusSceneLighting.evening),
};

const ifStageVariantSpecs = <(String, int, String), CampusSceneSpec>{
  // Vainglory B-route (academic data / AI polish)
  ('vainglory', 1, 'vainglory_data'): CampusSceneSpec(
    CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.daylight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('vainglory', 2, 'vainglory_data'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.submit, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.evening,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('vainglory', 3, 'vainglory_data'): CampusSceneSpec(
    CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
    isSolo: false, speaker: ('Classmate', '同学'),
    visualContactId: 'role:if_vainglory:classmate',
    ambientLoop: CampusAmbientLoop.breathing,
    lighting: CampusSceneLighting.daylight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  // Sloth game branch
  ('sloth', 1, 'sloth_game'): CampusSceneSpec(
    CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
    lighting: CampusSceneLighting.evening,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('sloth', 2, 'sloth_game'): CampusSceneSpec(
    CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
    lighting: CampusSceneLighting.morning,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('sloth', 3, 'sloth_game'): CampusSceneSpec(
    CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
    isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  // Sloth stream branch
  ('sloth', 1, 'sloth_stream'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('sloth', 2, 'sloth_stream'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('sloth', 3, 'sloth_stream'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.compute, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  // Galaxy Railway streaming variant
  ('galaxy_railway', 1, 'galaxy_stream'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.record, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.streamingDesk,
  ),
};

const ifStageChoiceSpecs = <(String, int, String), CampusSceneSpec>{
  ('vainglory_data', 3, 'if_stage3_decline:vainglory'): CampusSceneSpec(
    CampusSetting.digitalHub, CampusSceneActivity.debug, EventAct.lab,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.evening,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('sloth', 3, 'if_stage3_decline:sloth'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.tour, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.walking,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.forward, drawer: CampusSceneDrawer.dormExit,
  ),
  ('sloth_game', 3, 'if_stage3_decline:sloth'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('sloth_stream', 3, 'if_stage3_decline:sloth'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('galaxy_stream', 2, 'if_stage2_follow:galaxy_railway'): CampusSceneSpec(
    CampusSetting.dorm, CampusSceneActivity.record, EventAct.chat,
    isSolo: true, ambientLoop: CampusAmbientLoop.working,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.streamingDesk,
  ),
  ('wanderer', 3, 'if_stage3_enter:wanderer'): CampusSceneSpec(
    CampusSetting.railStation, CampusSceneActivity.boardTrain, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.walking,
    lighting: CampusSceneLighting.evening,
    playback: CampusScenePlayback.forward, drawer: CampusSceneDrawer.railGate,
  ),
  ('envy', 3, 'if_stage3_enter:envy'): CampusSceneSpec(
    CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
    isSolo: true, ambientLoop: CampusAmbientLoop.appliance,
    lighting: CampusSceneLighting.midnight,
    playback: CampusScenePlayback.forward, drawer: CampusSceneDrawer.shared,
  ),
};

const choiceSceneSpecs = <(String, String), CampusSceneSpec>{
  ('outing:xjtluCup', 'outing:xjtluCup:1'): CampusSceneSpec(
    CampusSetting.stadiumStand, CampusSceneActivity.sportsWatch, EventAct.walk,
    isSolo: false, ambientLoop: CampusAmbientLoop.walking,
    playback: CampusScenePlayback.forward, drawer: CampusSceneDrawer.footballSubstitution,
    speaker: ('Teammate', '校队队友'),
  ),
  ('campusBreakfast', 'buy_coffee:campusBreakfast'): CampusSceneSpec(
    CampusSetting.cafe, CampusSceneActivity.drink, EventAct.meal,
    isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
    lighting: CampusSceneLighting.morning,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('noodlePickup', 'order_milk_tea:noodlePickup'): CampusSceneSpec(
    CampusSetting.cafe, CampusSceneActivity.drink, EventAct.meal,
    isSolo: false, speaker: ('Classmate', '同班同学'),
    visualContactId: 'role:noodlePickup:classmate',
    ambientLoop: CampusAmbientLoop.breathing,
    playback: CampusScenePlayback.pingPong, drawer: CampusSceneDrawer.shared,
  ),
  ('travel', 'join:travel'): CampusSceneSpec(
    CampusSetting.railStation, CampusSceneActivity.boardTrain, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.walking,
    playback: CampusScenePlayback.forward, drawer: CampusSceneDrawer.railGate,
  ),
  ('travel', 'stay:travel'): CampusSceneSpec(
    CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.walking,
    playback: CampusScenePlayback.offscreenWrap, drawer: CampusSceneDrawer.shared,
    travelLoop: CampusTravelLoop.tour, loopsOnChoice: true,
  ),
  ('baySunset', 'walk_bay:baySunset'): CampusSceneSpec(
    CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
    isSolo: true, ambientLoop: CampusAmbientLoop.walking,
    lighting: CampusSceneLighting.evening,
    playback: CampusScenePlayback.offscreenWrap, drawer: CampusSceneDrawer.shared,
    travelLoop: CampusTravelLoop.tour, loopsOnChoice: true,
  ),
};
