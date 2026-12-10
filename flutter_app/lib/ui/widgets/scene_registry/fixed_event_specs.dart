import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const fixedEventSceneSpecs = <String, CampusSceneSpec>{
  'ac': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.remote, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'algoRelay': CampusSceneSpec(
      CampusSetting.computerClass, CampusSceneActivity.contest, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档'), playback: CampusScenePlayback.pingPong),
  'ballroomConference': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Tablemate', '同桌'), playback: CampusScenePlayback.pingPong),
  'bayBoardGame': CampusSceneSpec(
      CampusSetting.bayRoundRoom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'bayRide': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.cycling),
  'baySpringFireworks': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.meet, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'baySunset': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'canteenNight': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'cctTheaterTalk': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.audience, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'courseShowcase': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'data': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'demoProjection': CampusSceneSpec(CampusSetting.projectionStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'demoRehearsal': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'diceThesis': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档'), playback: CampusScenePlayback.pingPong),
  'dinner': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'dormCoop': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Roommate', '室友'), playback: CampusScenePlayback.pingPong),
  'earthDay': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.find, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Environmental club member', '环保社同学'), playback: CampusScenePlayback.pingPong),
  'ecoHumanities': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Speaker', '主讲人'), playback: CampusScenePlayback.pingPong),
  'exhibit': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Photographer friend', '摄影展的朋友'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.gallery),
  'expo': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'fair': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Student Worker colleague', '值班同事'), playback: CampusScenePlayback.pingPong),
  'friendPhoto': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.gallery),
  'galleryTalk': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Curator', '策展人'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.gallery),
  'guestLecture': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Guest speaker', '主讲人'), playback: CampusScenePlayback.pingPong),
  'gym': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'halloween': CampusSceneSpec(
      CampusSetting.haunted, CampusSceneActivity.watchScare, EventAct.hunt,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'kunquSinging': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Kunqu club member', '戏曲社同学'), playback: CampusScenePlayback.pingPong),
  'lab': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('Research partner', '科研搭档'), playback: CampusScenePlayback.pingPong),
  'lessonOffline': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'libraryCheckNotes': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'majorMixer': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长 / 学姐'), playback: CampusScenePlayback.pingPong),
  'makerShow': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Maker', '制作者'), playback: CampusScenePlayback.pingPong),
  'mathModel': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.model, EventAct.homework,
      isSolo: false, lighting: CampusSceneLighting.midnight,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友'), playback: CampusScenePlayback.pingPong),
  'midAutumn': CampusSceneSpec(
      CampusSetting.lanterns, CampusSceneActivity.riddle, EventAct.readRiddle,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'music': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'newYearTable': CampusSceneSpec(
      CampusSetting.kitchen, CampusSceneActivity.dumpling, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Roommate', '室友'), playback: CampusScenePlayback.pingPong),
  'noodlePickup': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'nyuQiantan': CampusSceneSpec(
      CampusSetting.nyuQiantan, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Exchange student', '交流同学'), playback: CampusScenePlayback.pingPong),
  'paperDecision': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.accept, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.morning, playback: CampusScenePlayback.pingPong),
  'paperDraft': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Research advisor', '科研导师'), playback: CampusScenePlayback.pingPong),
  'paperReply': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.revision, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research advisor', '科研导师'), playback: CampusScenePlayback.pingPong),
  'paperSubmit': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.submit, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'parcelKit': CampusSceneSpec(
      CampusSetting.parcelDesk, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档'), playback: CampusScenePlayback.pingPong),
  'podcastLive': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Podcast host', '播客主播'), playback: CampusScenePlayback.pingPong),
  'poster': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Activity teammate', '活动搭档'), playback: CampusScenePlayback.pingPong),
  'profCoffee': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授'), playback: CampusScenePlayback.pingPong),
  'profLunch': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授'), playback: CampusScenePlayback.pingPong),
  'projectInterview': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'pumpkinCarve': CampusSceneSpec(
      CampusSetting.workshop, CampusSceneActivity.pumpkin, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'rain': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.drink, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'shanghaiDay': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'speakerQuestion': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.ask, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学'), playback: CampusScenePlayback.pingPong),
  'springPicnic': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.picnic, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'srsPoster': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Poster visitor', '看展的同学'),
      posterStyle: CampusPosterStyle.scientific, playback: CampusScenePlayback.pingPong),
  'studyRoomCoop': CampusSceneSpec(
      CampusSetting.groupGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Study partner', '自习搭档'), playback: CampusScenePlayback.pingPong),
  'swim': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.swimming),
  'teachBack': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'thanksKitchen': CampusSceneSpec(
      CampusSetting.kitchen, CampusSceneActivity.prep, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'theatreNight': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.backstage, EventAct.music,
      isSolo: false, lighting: CampusSceneLighting.evening, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Drama clubmate', '剧社同学'), playback: CampusScenePlayback.pingPong),
  'trackLaps': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.track),
  'outing:xjtluCup': CampusSceneSpec(CampusSetting.stadiumStand,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.pingPong,
      speaker: ('Teammate', '校队队友')),
  'xjtluCup': CampusSceneSpec(CampusSetting.xjtluCentral,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.forward,
      speaker: ('Teammate', '校队队友')),
};
