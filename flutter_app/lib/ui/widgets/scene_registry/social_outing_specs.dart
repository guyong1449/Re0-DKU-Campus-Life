import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const socialOutingSceneSpecs = <String, CampusSceneSpec>{
  'bayNightRun': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.track),
  'boothShift': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Clubmate', '社团同伴'), playback: CampusScenePlayback.pingPong),
  'clubRehearsal': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'dormReplay': CampusSceneSpec(CampusSetting.dormLounge,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Roommate', '室友'), playback: CampusScenePlayback.pingPong),
  'filmScoreRoom': CampusSceneSpec(
      CampusSetting.avLounge, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学'), playback: CampusScenePlayback.pingPong),
  'fridayRun': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.jog, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ('Running partner', '跑友'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.track),
  'gardenClub': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.water, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'gradPhoto': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.portrait, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'greenTrail': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'hackTeam': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.prototype, EventAct.repair,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友'), playback: CampusScenePlayback.pingPong),
  'hangPrints': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档'), playback: CampusScenePlayback.pingPong),
  'hangzhou': CampusSceneSpec(
      CampusSetting.hangzhou, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'hangzhouDay': CampusSceneSpec(
      CampusSetting.hangzhou, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'help': CampusSceneSpec(
      CampusSetting.facultyOffice, CampusSceneActivity.ask, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'homeMatch': CampusSceneSpec(CampusSetting.stadiumStand,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'lake': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'laundryFold': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.wash, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'libraryClose': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'morningSeat': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'nyuChallenge': CampusSceneSpec(
      CampusSetting.nyuQiantan, CampusSceneActivity.prototype, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档'), playback: CampusScenePlayback.pingPong),
  'officeMap': CampusSceneSpec(
      CampusSetting.facultyMapOffice, CampusSceneActivity.ask, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授'), playback: CampusScenePlayback.pingPong),
  'online': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meeting teammate', '会议组员'), playback: CampusScenePlayback.pingPong),
  'parkRun': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.volunteerRun, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.volunteers),
  'peer': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.peerReview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'pitch': CampusSceneSpec(
      CampusSetting.innovationStudio, CampusSceneActivity.write, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Teammate', '同学'), playback: CampusScenePlayback.pingPong),
  'shanghai': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'shareTable': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Tablemate', '同桌'), playback: CampusScenePlayback.pingPong),
  'soundCheck': CampusSceneSpec(
      CampusSetting.backstage, CampusSceneActivity.soundcheck, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'stalls': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'swapNotes': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'theatre': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'tieredShorts': CampusSceneSpec(
      CampusSetting.tieredCinema, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学'), playback: CampusScenePlayback.pingPong),
  'track': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.track),
  'visitorDay': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Visiting friend', '外校朋友'),
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'washer': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.wash, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'wuhanCherryLane': CampusSceneSpec(
      CampusSetting.wuhanCherryLane, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'wuhanVisit': CampusSceneSpec(
    CampusSetting.wuhanCherryLane, CampusSceneActivity.travelPhoto, EventAct.walk,
    isSolo: false, ambientLoop: CampusAmbientLoop.walking,
    playback: CampusScenePlayback.forward,
    speaker: ('Wuhan University student', '武大同学')),
  'xjtluCentral': CampusSceneSpec(
      CampusSetting.xjtluCentral, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
};
