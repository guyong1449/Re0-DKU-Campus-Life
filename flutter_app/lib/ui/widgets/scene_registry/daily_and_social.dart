import 'workshop_specs.dart';
import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const dailyAndSocial = <String, CampusSceneSpec>{
  // Authored daily actions and earlier standalone scene variants.
  'ac': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.remote, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'algoRelay': CampusSceneSpec(
      CampusSetting.computerClass, CampusSceneActivity.contest, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档')),
  'alumniCoffee': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Alumnus', '校友')),
  'arcadeDate': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.rollingToken,
      speaker: ('Companion', '同伴'),
      playbackOverride: CampusScenePlayback.pingPong),
  'arcadeSnake': CampusSceneSpec(
      CampusSetting.trayReturn, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.trays,
      speaker: ('Friend', '朋友'),
      playbackOverride: CampusScenePlayback.pingPong),
  'archive': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compare, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'audioEdit': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'band': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'baseline': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'bayBoardGame': CampusSceneSpec(
      CampusSetting.bayRoundRoom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友')),
  'bayNightRun': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.midnight),
  'bayRide': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'baySunset': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening),
  'boardLost': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'boardgameTeach': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'bookTranslation': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'boothShift': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Clubmate', '社团同伴')),
  'campusCatPlay': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'canteen': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'canteenNight': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Meal buddy', '饭搭子')),
  'cat': CampusSceneSpec(
      CampusSetting.catLane, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'cc3': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.ask, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'cloudHold': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'clubMusical': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'clubRehearsal': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'clubShowcase': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'clubWelcome': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'commonsMaze': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'compare': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'conference': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学'),
      posterStyle: CampusPosterStyle.scientific),
  'contact': CampusSceneSpec(
      CampusSetting.facultyOffice, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'countdown': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.countdown, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友')),
  'couplets': CampusSceneSpec(
      CampusSetting.workshop, CampusSceneActivity.couplet, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'courseShowcase': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'cultureAfterparty': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.cart, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club teammate', '社团队友')),
  'cultureBooth': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.packBooth, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'data': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dataWalk': CampusSceneSpec(CampusSetting.computerClass,
      CampusSceneActivity.compute, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dateInvite': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Companion', '同伴')),
  'dateTogether': CampusSceneSpec(
      CampusSetting.academicWaterCourt, CampusSceneActivity.meet, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Companion', '同伴')),
  'dateWalk': CampusSceneSpec(
      CampusSetting.academicWaterCourt, CampusSceneActivity.tour, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Companion', '同伴'),
      walkingRoute: CampusWalkingRoute.offscreenWrap),
  'demoLab': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'demoProjection': CampusSceneSpec(CampusSetting.projectionStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'demoRehearsal': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'designFeedback': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Test participant', '受试同学')),
  'desk': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'diceThesis': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档')),
  'dining:noodles': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dining:salad': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dining:sandwich': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dining:steak': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dinner': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'dormCoop': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Roommate', '室友')),
  'dormReplay': CampusSceneSpec(CampusSetting.dormLounge,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Roommate', '室友')),
  'dragonBoat': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.zongzi, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'dryer': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.dry, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dumplingAlibi': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'earthDay': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Environmental club member', '环保社同学')),
  'ecoHumanities': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Speaker', '主讲人')),
  'exhibit': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Photographer friend', '摄影展的朋友')),
  'expo': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.booth, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'fair': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Alumnus', '校友')),
  'family': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working,
      cueMode: CampusSceneCueMode.phoneMessage),
  'farewell': CampusSceneSpec(
      CampusSetting.clubroom, CampusSceneActivity.gameTable, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'fieldNotebook': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'filmScoreRoom': CampusSceneSpec(
      CampusSetting.avLounge, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'fridayRun': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.jog, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ('Running partner', '跑友')),
  'friendPhoto': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'friendProject': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'friendTea': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'friendsgiving': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'galleryTalk': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Curator', '策展人')),
  'gardenClub': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.water, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'goobne': CampusSceneSpec(
      CampusSetting.chicken, CampusSceneActivity.chicken, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening),
  'gpuAuction': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'gradPhoto': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.portrait, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'srsPoster': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Poster visitor', '看展的同学'),
      posterStyle: CampusPosterStyle.scientific),
  'ballroomConference': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Tablemate', '同桌')),
  'cctTheaterTalk': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.audience, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Classmate', '同学')),
  'baySpringFireworks': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.meet, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友')),
  'greenTrail': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'group': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'guestLecture': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Guest speaker', '主讲人')),
  'guestMethods': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Visiting scholar', '来访学者')),
  'gym': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'hackSprint': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.debug, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'hackTeam': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.prototype, EventAct.repair,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友')),
  'halloween': CampusSceneSpec(
      CampusSetting.haunted, CampusSceneActivity.watchScare, EventAct.hunt,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Friend', '朋友')),
  'hangPrints': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'hangzhou': CampusSceneSpec(
      CampusSetting.hangzhou, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'hangzhouDay': CampusSceneSpec(
      CampusSetting.hangzhou, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'help': CampusSceneSpec(
      CampusSetting.facultyOffice, CampusSceneActivity.ask, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'homeMatch': CampusSceneSpec(CampusSetting.stadiumStand,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'innovation': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.submit, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'intern': CampusSceneSpec(
      CampusSetting.corporateOffice, CampusSceneActivity.write, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'kunquSinging': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Kunqu club member', '戏曲社同学')),
  'kunquWalk': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'lab': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('Research partner', '科研搭档')),
  'labUpdate': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'labWrapup': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'lake': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
      walkingRoute: CampusWalkingRoute.offscreenWrap),
  'lakePicnic': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.picnic, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'laundryFold': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.wash, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'lessonOffline': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'libraryCheckNotes': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'libraryClose': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'majorMixer': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长 / 学姐')),
  'makerShow': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.present, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Research partner', '科研搭档')),
  'mammamia': CampusSceneSpec(
      CampusSetting.pizzeria, CampusSceneActivity.pizza, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening),
  'mapStories': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'mathModel': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.model, EventAct.homework,
      isSolo: false, lighting: CampusSceneLighting.midnight,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友')),
  'mayDay': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.ride, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'mentor': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授')),
  'mentorJunior': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.mentor, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'micEncore': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.perform, EventAct.music,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      interaction: CampusWalkingInteraction.soundcheck,
      speaker: ('Club member', '社团同学'),
      playbackOverride: CampusScenePlayback.pingPong),
  'midAutumn': CampusSceneSpec(
      CampusSetting.lanterns, CampusSceneActivity.riddle, EventAct.readRiddle,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Meal buddy', '饭搭子')),
  'mock': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.interview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Interviewer', '面试官')),
  'moonCake': CampusSceneSpec(
      CampusSetting.lanterns, CampusSceneActivity.mooncake, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Meal buddy', '饭搭子')),
  'morningSeat': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'music': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'musicListening': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'nationalDay': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Friend', '朋友')),
  'newYearTable': CampusSceneSpec(
      CampusSetting.kitchen, CampusSceneActivity.dumpling, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'campusBreakfast': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.morning),
  'noodlePickup': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'nyuChallenge': CampusSceneSpec(
      CampusSetting.nyuQiantan, CampusSceneActivity.prototype, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'nyuQiantan': CampusSceneSpec(
      CampusSetting.nyuQiantan, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Exchange student', '交流同学')),
  'officeMap': CampusSceneSpec(
      CampusSetting.facultyMapOffice, CampusSceneActivity.ask, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'online': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meeting teammate', '会议组员')),
  'openRehearsal': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'oralHistory': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'paperDecision': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.accept, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.morning),
  'paperDraft': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.write, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'paperReply': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.revision, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'paperSubmit': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.submit, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'parcelKit': CampusSceneSpec(
      CampusSetting.parcelDesk, CampusSceneActivity.booth, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Activity teammate', '活动搭档')),
  'parkRun': CampusSceneSpec(
      CampusSetting.sportsLawn, CampusSceneActivity.volunteerRun, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing,
      walkingRoute: CampusWalkingRoute.offscreenWrap),
  'peer': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.peerReview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'personal': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.sleep, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'photoCrit': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'pilot': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'pitch': CampusSceneSpec(
      CampusSetting.innovationStudio, CampusSceneActivity.write, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Teammate', '同学')),
  'plannedLab': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'podcastLive': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Podcast host', '播客主播')),
  'poster': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Activity teammate', '活动搭档')),
  'posterBlank': CampusSceneSpec(
      CampusSetting.printCorner, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Classmate', '同班同学')),
  'posterWalk': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.poster, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Classmate', '同学')),
  'profCoffee': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授')),
  'profLunch': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Professor', '教授')),
  'projectInterview': CampusSceneSpec(
      CampusSetting.mediaBooth, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'publicArchive': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.viewPhoto, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'pumpkinCarve': CampusSceneSpec(
      CampusSetting.workshop, CampusSceneActivity.pumpkin, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'rain': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.drink, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'readingCircle': CampusSceneSpec(
      CampusSetting.readingSteps, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'referral': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长学姐')),
  'registration:seats': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.meet, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'relationship:zhou:dating': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.meet, EventAct.date,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Partner', '恋人')),
  'relationship:zhou:friends': CampusSceneSpec(
      CampusSetting.academicFront, CampusSceneActivity.part, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Friend', '朋友')),
  'seminar': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学')),
  'shanghai': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'shanghaiDay': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'share': CampusSceneSpec(
      CampusSetting.lecture, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'shareTable': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Meal buddy', '饭搭子')),
  'shuttle': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening),
  'sortRush': CampusSceneSpec(
      CampusSetting.market, CampusSceneActivity.find, EventAct.hunt,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'soundCheck': CampusSceneSpec(
      CampusSetting.backstage, CampusSceneActivity.soundcheck, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Club member', '社团同学')),
  'source': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.interview, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Interviewee', '受访者')),
  'speakerQuestion': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.ask, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Conference attendee', '参会同学')),
  'springPicnic': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.picnic, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  'srs': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.listen, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'stalls': CampusSceneSpec(
      CampusSetting.foodCart, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'studentFilm': CampusSceneSpec(
      CampusSetting.screeningRoom, CampusSceneActivity.audience, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'studyBuddy': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Study partner', '同学')),
  'studyRoomCoop': CampusSceneSpec(
      CampusSetting.groupGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Study partner', '自习搭档')),
  'swapNotes': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.peerReview, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'swim': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'takeout': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.meal,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'teachBack': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'teammate': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.peerReview, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '队友')),
  'thanksKitchen': CampusSceneSpec(
      CampusSetting.kitchen, CampusSceneActivity.prep, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Dinner buddy', '饭搭子')),
  'theatre': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.audience, EventAct.music,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'theatreNight': CampusSceneSpec(
      CampusSetting.theatre, CampusSceneActivity.backstage, EventAct.music,
      isSolo: false, lighting: CampusSceneLighting.evening, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'tieredShorts': CampusSceneSpec(
      CampusSetting.tieredCinema, CampusSceneActivity.audience, EventAct.music,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Fellow viewer', '一起看片的同学')),
  'topicExperiment': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'track': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'trackLaps': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening),
  'translationLab': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Project partner', '项目搭档')),
  'travel': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking),
  'visit': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.listen, EventAct.talk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'visitorDay': CampusSceneSpec(
      CampusSetting.lake, CampusSceneActivity.tour, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking,
      speaker: ('Visiting friend', '外校朋友'),
      walkingRoute: CampusWalkingRoute.offscreenWrap),
  'volunteer': CampusSceneSpec(
      CampusSetting.atrium, CampusSceneActivity.mentor, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Freshman', '新生')),
  'washer': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.wash, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'washerUnion': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.payment, EventAct.laundry,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'winterBreak': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.card, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Friend', '朋友')),
  ...workshopSceneSpecs,
  'wuhanCherryLane': CampusSceneSpec(
      CampusSetting.wuhanCherryLane, CampusSceneActivity.travelPhoto, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'xjtluCentral': CampusSceneSpec(
      CampusSetting.xjtluCentral, CampusSceneActivity.tour, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking,
      walkingRoute: CampusWalkingRoute.offscreenWrap),
  'xjtluCup': CampusSceneSpec(CampusSetting.stadiumStand,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Teammate', '校队队友')),
};
