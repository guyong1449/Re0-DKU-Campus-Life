part of '../campus_event_scene.dart';

final _ifStageSceneSpecs = <(String, int), CampusSceneSpec>{
  // Pride (傲慢)
  ('pride', 1): _scene(CampusSetting.seminarRoom, CampusSceneActivity.present,
      EventAct.talk, true, null, CampusSceneLighting.daylight),
  ('pride', 2): _scene(CampusSetting.dorm, CampusSceneActivity.compute,
      EventAct.homework, true, null, CampusSceneLighting.midnight),
  ('pride', 3): _scene(CampusSetting.redLightCrossing, CampusSceneActivity.leaveCrossing,
      EventAct.walk, false, ('Project teammate', '同组同学'), CampusSceneLighting.evening),
  // Greed (强欲)
  ('greed', 1): _scene(CampusSetting.library, CampusSceneActivity.write,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('greed', 2): _scene(CampusSetting.library, CampusSceneActivity.compare,
      EventAct.homework, true, null, CampusSceneLighting.daylight),
  ('greed', 3): _scene(CampusSetting.library, CampusSceneActivity.compute,
      EventAct.homework, true, null, CampusSceneLighting.midnight),
  // Sloth (怠惰)
  ('sloth', 1): _scene(CampusSetting.dorm, CampusSceneActivity.compute,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('sloth', 2): const CampusSceneSpec(
      CampusSetting.rainyDorm, CampusSceneActivity.listenToRain, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.rain,
      lighting: CampusSceneLighting.evening),
  ('sloth', 3): _scene(CampusSetting.dorm, CampusSceneActivity.sleep,
      EventAct.walk, true, null, CampusSceneLighting.midnight),
  // Vainglory (虚饰)
  ('vainglory', 1): _scene(CampusSetting.dorm, CampusSceneActivity.phone,
      EventAct.chat, true, null, CampusSceneLighting.evening),
  ('vainglory', 2): _scene(CampusSetting.bayBistro, CampusSceneActivity.payment,
      EventAct.meal, true, null, CampusSceneLighting.evening),
  ('vainglory', 3): _scene(CampusSetting.dorm, CampusSceneActivity.phone,
      EventAct.chat, true, null, CampusSceneLighting.evening),
  // Gluttony (暴食)
  ('gluttony', 1): _scene(CampusSetting.library, CampusSceneActivity.compute,
      EventAct.homework, true, null, CampusSceneLighting.evening),
  ('gluttony', 2): _scene(CampusSetting.library, CampusSceneActivity.compute,
      EventAct.homework, true, null, CampusSceneLighting.daylight),
  ('gluttony', 3): _scene(CampusSetting.readingWindows, CampusSceneActivity.compute,
      EventAct.homework, true, null, CampusSceneLighting.midnight),
  // Wrath (愤怒)
  ('wrath', 1): _scene(CampusSetting.teamStudy, CampusSceneActivity.compute,
      EventAct.homework, false, ('Teammate', '同组同学'), CampusSceneLighting.daylight),
  ('wrath', 2): _scene(CampusSetting.coveredWalk, CampusSceneActivity.drink,
      EventAct.chat, false, ('Teammate', '同组同学'), CampusSceneLighting.evening),
  ('wrath', 3): _scene(CampusSetting.seminarRoom, CampusSceneActivity.phone,
      EventAct.talk, false, ('Teammate', '同组同学'), CampusSceneLighting.daylight),
  // Envy (嫉妒)
  ('envy', 1): _scene(CampusSetting.dining, CampusSceneActivity.microwave,
      EventAct.repair, true, null, CampusSceneLighting.midnight),
  ('envy', 2): _scene(CampusSetting.coveredWalk, CampusSceneActivity.meet,
      EventAct.walk, false, ('Classmate', '同伴'), CampusSceneLighting.evening),
  ('envy', 3): _scene(CampusSetting.dining, CampusSceneActivity.eat,
      EventAct.meal, false, ('Classmate', '同伴'), CampusSceneLighting.evening),
  // Advent (降临)
  ('advent', 1): _scene(CampusSetting.digitalHub, CampusSceneActivity.compute,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  ('advent', 2): _scene(CampusSetting.digitalHub, CampusSceneActivity.debug,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  ('advent', 3): _scene(CampusSetting.digitalHub, CampusSceneActivity.compute,
      EventAct.lab, true, null, CampusSceneLighting.midnight),
  // Galaxy Railway (银河铁道)
  ('galaxy_railway', 1): _scene(CampusSetting.dorm, CampusSceneActivity.compute,
      EventAct.chat, true, null, CampusSceneLighting.midnight),
  ('galaxy_railway', 2): _scene(CampusSetting.academicFront, CampusSceneActivity.tour,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  ('galaxy_railway', 3): _scene(CampusSetting.overpassSunset, CampusSceneActivity.watchSunset,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  // Esports (上号)
  ('esports', 1): _scene(CampusSetting.dormGaming, CampusSceneActivity.arcadePlay,
      EventAct.game, true, null, CampusSceneLighting.evening),
  ('esports', 2): _scene(CampusSetting.dormGaming, CampusSceneActivity.arcadePlay,
      EventAct.game, true, null, CampusSceneLighting.midnight),
  ('esports', 3): _scene(CampusSetting.dormGaming, CampusSceneActivity.compute,
      EventAct.game, false, ('Roommate', '室友'), CampusSceneLighting.midnight),
  // Wanderer (漫游)
  ('wanderer', 1): _scene(CampusSetting.railStation, CampusSceneActivity.boardTrain,
      EventAct.walk, true, null, CampusSceneLighting.evening),
  ('wanderer', 2): _scene(CampusSetting.campusGate, CampusSceneActivity.tour,
      EventAct.walk, true, null, CampusSceneLighting.midnight),
  ('wanderer', 3): _scene(CampusSetting.dorm, CampusSceneActivity.phone,
      EventAct.chat, true, null, CampusSceneLighting.evening),
};
