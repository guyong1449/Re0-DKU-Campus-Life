import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const dailyActionSceneSpecs = <String, CampusSceneSpec>{
  'arcadeSnake': CampusSceneSpec(
      CampusSetting.trayReturn, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.trays,
      speaker: ('Friend', '朋友'),
      playback: CampusScenePlayback.forward),
  'commonsMaze': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.forward),
  'conference': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学'),
      posterStyle: CampusPosterStyle.scientific, playback: CampusScenePlayback.pingPong),
  'cultureBooth': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.packBooth, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.forward),
  'dateInvite': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Companion', '同伴'), playback: CampusScenePlayback.pingPong),
  'dateTogether': CampusSceneSpec(
      CampusSetting.academicWaterCourt, CampusSceneActivity.meet, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Companion', '同伴'), playback: CampusScenePlayback.pingPong),
  'dateWalk': CampusSceneSpec(
      CampusSetting.academicWaterCourt, CampusSceneActivity.tour, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Companion', '同伴'),
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'intern': CampusSceneSpec(
      CampusSetting.corporateOffice, CampusSceneActivity.write, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'mentorJunior': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.mentor, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐'), playback: CampusScenePlayback.pingPong),
  'micEncore': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.soundcheck,
      speaker: ('Club member', '社团同学'),
      playback: CampusScenePlayback.forward),
  'personal': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.sleep, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'plannedLab': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'registration:seats': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.meet, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'relationship:rival:dating': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.meet, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Partner', '恋人'), playback: CampusScenePlayback.pingPong),
  'relationship:rival:friends': CampusSceneSpec(
      CampusSetting.academicFront, CampusSceneActivity.part, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.forward),
  'sortRush': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.forward),
  'srs': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.listen, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'studyBuddy': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Study partner', '同学'), playback: CampusScenePlayback.pingPong),
};
