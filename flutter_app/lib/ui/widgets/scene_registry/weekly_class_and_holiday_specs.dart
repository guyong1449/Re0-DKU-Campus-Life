import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';


const weeklyClassAndHolidaySceneSpecs = <String, CampusSceneSpec>{
  'alumniCoffee': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Alumnus', '校友'), playback: CampusScenePlayback.pingPong),
  'arcadeDate': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.rollingToken,
      speaker: ('Companion', '同伴'),
      playback: CampusScenePlayback.pingPong),
  'archive': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compare, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'audioEdit': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'band': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'baseline': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'boardLost': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.forward),
  'boardgameTeach': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'bookTranslation': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.pingPong),
  'campusBreakfast': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.morning, playback: CampusScenePlayback.pingPong),
  'campusCatPlay': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'canteen': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'cat': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'cc3': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.ask, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'cloudHold': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'clubMusical': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club president', '社长'), playback: CampusScenePlayback.pingPong),
  'clubShowcase': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'clubWelcome': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'compare': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'contact': CampusSceneSpec(
      CampusSetting.facultyOffice, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐'), playback: CampusScenePlayback.pingPong),
  'countdown': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.countdown, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'couplets': CampusSceneSpec(
      CampusSetting.workshop, CampusSceneActivity.couplet, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档'), playback: CampusScenePlayback.pingPong),
  'cultureAfterparty': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.cart, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club teammate', '社团队友'), playback: CampusScenePlayback.pingPong),
  'dataWalk': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'demoLab': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'designFeedback': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Test participant', '受试同学'), playback: CampusScenePlayback.pingPong),
  'desk': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'dining:noodles': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'dining:pasta': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'dining:salad': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'dining:sandwich': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'dining:steak': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'dragonBoat': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.zongzi, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档'), playback: CampusScenePlayback.pingPong),
  'dryer': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.dry, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'dumplingAlibi': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'family': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working,
      cueMode: CampusSceneCueMode.phoneMessage, playback: CampusScenePlayback.pingPong),
  'farewell': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'fieldNotebook': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.pingPong),
  'friendProject': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'friendTea': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'friendsgiving': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'goobne': CampusSceneSpec(
      CampusSetting.chicken, CampusSceneActivity.chicken, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'gpuAuction': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'group': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'guestMethods': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Visiting scholar', '来访学者'), playback: CampusScenePlayback.pingPong),
  'hackSprint': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.debug, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'innovation': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.submit, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'kunquWalk': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'labUpdate': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'labWrapup': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'lakePicnic': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.picnic, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'mammamia': CampusSceneSpec(
      CampusSetting.pizzeria, CampusSceneActivity.pizza, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'mapStories': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'mayDay': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.ride, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.cycling),
  'mentor': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授'), playback: CampusScenePlayback.pingPong),
  'mock': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.interview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Interviewer', '面试官'), playback: CampusScenePlayback.pingPong),
  'moonCake': CampusSceneSpec(
      CampusSetting.lanterns, CampusSceneActivity.mooncake, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'musicListening': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'nationalDay': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Friend', '朋友'),
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'openRehearsal': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学'), playback: CampusScenePlayback.pingPong),
  'oralHistory': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.pingPong),
  'photoCrit': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'pilot': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'posterBlank': CampusSceneSpec(
      CampusSetting.printCorner, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Classmate', '同班同学'), playback: CampusScenePlayback.pingPong),
  'posterWalk': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'publicArchive': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.gallery),
  'readingCircle': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'referral': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐'), playback: CampusScenePlayback.pingPong),
  'seminar': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学'), playback: CampusScenePlayback.pingPong),
  'share': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
  'shuttle': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'source': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.interview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Interviewee', '受访者'), playback: CampusScenePlayback.pingPong),
  'studentFilm': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学'), playback: CampusScenePlayback.pingPong),
  'takeout': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'teammate': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友'), playback: CampusScenePlayback.pingPong),
  'topicExperiment': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'translationLab': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.pingPong),
  'travel': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.tour),
  'visit': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'volunteer': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.mentor, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Freshman', '新生'), playback: CampusScenePlayback.pingPong),
  'washerUnion': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.payment, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'winterBreak': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.card, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.pingPong),
};
