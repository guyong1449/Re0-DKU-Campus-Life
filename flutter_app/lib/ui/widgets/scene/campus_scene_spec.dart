import 'dart:ui' show Color;

import 'campus_walk_motion.dart';

enum CampusActivityFamily { academic, social, daily, special }

enum EventAct {
  homework,
  chat,
  lab,
  date,
  music,
  game,
  meal,
  repair,
  walk,
  laundry,
  talk,
  cat,
  hunt,
  readRiddle
}

enum CampusSceneActivity {
  doorRain(CampusActivityFamily.daily),
  microwave(CampusActivityFamily.daily),
  serveOden(CampusActivityFamily.daily),
  wakeRush(CampusActivityFamily.daily),
  write(CampusActivityFamily.academic),
  peerReview(CampusActivityFamily.academic),
  compute(CampusActivityFamily.academic),
  compare(CampusActivityFamily.academic),
  debug(CampusActivityFamily.academic),
  present(CampusActivityFamily.academic),
  listen(CampusActivityFamily.academic),
  ask(CampusActivityFamily.academic),
  poster(CampusActivityFamily.academic),
  submit(CampusActivityFamily.academic),
  revision(CampusActivityFamily.academic),
  accept(CampusActivityFamily.academic),
  mentor(CampusActivityFamily.academic),
  contest(CampusActivityFamily.academic),
  model(CampusActivityFamily.academic),
  interview(CampusActivityFamily.academic),
  meet(CampusActivityFamily.academic),
  prototype(CampusActivityFamily.academic),
  audience(CampusActivityFamily.social),
  backstage(CampusActivityFamily.social),
  soundcheck(CampusActivityFamily.social),
  perform(CampusActivityFamily.social),
  hangPhoto(CampusActivityFamily.social),
  viewPhoto(CampusActivityFamily.social),
  portrait(CampusActivityFamily.social),
  booth(CampusActivityFamily.social),
  packBooth(CampusActivityFamily.social),
  career(CampusActivityFamily.social),
  gameTable(CampusActivityFamily.social),
  arcadePlay(CampusActivityFamily.social),
  pizza(CampusActivityFamily.social),
  chicken(CampusActivityFamily.social),
  eat(CampusActivityFamily.social),
  drink(CampusActivityFamily.social),
  cart(CampusActivityFamily.social),
  prep(CampusActivityFamily.social),
  dumpling(CampusActivityFamily.social),
  zongzi(CampusActivityFamily.social),
  mooncake(CampusActivityFamily.social),
  pumpkin(CampusActivityFamily.social),
  couplet(CampusActivityFamily.social),
  card(CampusActivityFamily.social),
  sleep(CampusActivityFamily.daily),
  remote(CampusActivityFamily.daily),
  pickup(CampusActivityFamily.daily),
  roommateParcels(CampusActivityFamily.daily),
  roommatePacking(CampusActivityFamily.daily),
  watchSunset(CampusActivityFamily.daily),
  boardTrain(CampusActivityFamily.daily),
  leaveCrossing(CampusActivityFamily.daily),
  listenToRain(CampusActivityFamily.daily),
  phone(CampusActivityFamily.daily),
  wash(CampusActivityFamily.daily),
  dry(CampusActivityFamily.daily),
  payment(CampusActivityFamily.daily),
  water(CampusActivityFamily.daily),
  record(CampusActivityFamily.daily),
  volunteerRun(CampusActivityFamily.daily),
  picnic(CampusActivityFamily.daily),
  tour(CampusActivityFamily.daily),
  sportsWatch(CampusActivityFamily.daily),
  travelPhoto(CampusActivityFamily.daily),
  catMeet(CampusActivityFamily.daily),
  find(CampusActivityFamily.daily),
  countdown(CampusActivityFamily.daily),
  ride(CampusActivityFamily.daily),
  swim(CampusActivityFamily.daily),
  part(CampusActivityFamily.daily),
  piano(CampusActivityFamily.special),
  jog(CampusActivityFamily.special),
  riddle(CampusActivityFamily.special),
  watchScare(CampusActivityFamily.special);

  const CampusSceneActivity(this.family);
  final CampusActivityFamily family;
}

enum CampusWalkingInteraction { soundcheck, trays, rollingToken }

enum CampusSetting {
  nyuQiantan,
  xjtluCentral,
  wuhanCherryLane,
  track,
  shanghai,
  hangzhou,
  courtyard,
  library,
  theatre,
  gallery,
  pizzeria,
  chicken,
  market,
  foodCart,
  lake,
  garden,
  lab,
  hackathon,
  lecture,
  cafe,
  laundry,
  arcade,
  lanterns,
  haunted,
  dining,
  trayReturn,
  dorm,
  pool,
  clubroom,
  pianoRoom,
  kitchen,
  workshop,
  tieredHall,
  seminarRoom,
  facultyOffice,
  cubicles,
  atrium,
  readingWindows,
  teamStudy,
  digitalHub,
  printCorner,
  mediaBooth,
  coveredWalk,
  catLane,
  treeAvenue,
  roofGarden,
  posterHall,
  innovationStudio,
  backstage,
  sportsLawn,
  campusGate,
  readingSteps,
  teaRoom,
  computerClass,
  hybridForum,
  mediaClass,
  screeningRoom,
  teachingLab,
  biologyLab,
  physicsLab,
  materialsLab,
  fieldwork,
  badmintonHall,
  dormGaming,
  groupGaming,
  dormLounge,
  stadiumStand,
  deliveryLocker,
  parcelDesk,
  tieredCinema,
  quietCarrels,
  avLounge,
  facultyMapOffice,
  bayBistro,
  bayBalcony,
  bayRoundRoom,
  bayBikePath,
  projectionStudio,
  convenienceStore,
  academicFront,
  academicWaterCourt,
  corporateOffice,
  overpassSunset,
  railStation,
  redLightCrossing,
  rainyDorm,
}

/// Spatial contract exposed by each backdrop so props and actor motions align
/// to the real background geometry instead of overlaying duplicate tables.
class CampusStageAnchors {
  const CampusStageAnchors({
    required this.hasBuiltInSurface,
    required this.allowTemporaryTable,
    this.leftAnchorX = 119,
    this.rightAnchorX = 181,
    this.floorY = 148,
  });

  final bool hasBuiltInSurface;
  final bool allowTemporaryTable;
  final double leftAnchorX;
  final double rightAnchorX;
  final double floorY;
}

extension CampusSettingStage on CampusSetting {
  /// Settings whose artwork already includes desks, counters, or tables.
  static const _builtInSurfaceSettings = <CampusSetting>{
    CampusSetting.library,
    CampusSetting.pizzeria,
    CampusSetting.chicken,
    CampusSetting.foodCart,
    CampusSetting.lab,
    CampusSetting.hackathon,
    CampusSetting.lecture,
    CampusSetting.cafe,
    CampusSetting.dining,
    CampusSetting.trayReturn,
    CampusSetting.dorm,
    CampusSetting.rainyDorm,
    CampusSetting.kitchen,
    CampusSetting.tieredHall,
    CampusSetting.seminarRoom,
    CampusSetting.facultyOffice,
    CampusSetting.facultyMapOffice,
    CampusSetting.cubicles,
    CampusSetting.readingWindows,
    CampusSetting.teamStudy,
    CampusSetting.digitalHub,
    CampusSetting.printCorner,
    CampusSetting.mediaBooth,
    CampusSetting.innovationStudio,
    CampusSetting.teaRoom,
    CampusSetting.computerClass,
    CampusSetting.hybridForum,
    CampusSetting.mediaClass,
    CampusSetting.teachingLab,
    CampusSetting.biologyLab,
    CampusSetting.physicsLab,
    CampusSetting.materialsLab,
    CampusSetting.dormGaming,
    CampusSetting.groupGaming,
    CampusSetting.dormLounge,
    CampusSetting.deliveryLocker,
    CampusSetting.parcelDesk,
    CampusSetting.quietCarrels,
    CampusSetting.avLounge,
    CampusSetting.bayBistro,
    CampusSetting.bayRoundRoom,
    CampusSetting.projectionStudio,
    CampusSetting.convenienceStore,
    CampusSetting.corporateOffice,
  };

  /// Open indoor/plaza settings where a temporary folding table makes sense
  /// for booths, tabletop games, or seasonal craft activities.
  static const _temporaryTableSettings = <CampusSetting>{
    CampusSetting.atrium,
    CampusSetting.market,
    CampusSetting.posterHall,
    CampusSetting.courtyard,
    CampusSetting.garden,
    CampusSetting.clubroom,
    CampusSetting.workshop,
  };

  CampusStageAnchors get stageAnchors {
    final builtIn = _builtInSurfaceSettings.contains(this);
    final allowTemp = !builtIn && _temporaryTableSettings.contains(this);
    return CampusStageAnchors(
      hasBuiltInSurface: builtIn,
      allowTemporaryTable: allowTemp,
      leftAnchorX: (builtIn || allowTemp) ? 108 : 119,
      rightAnchorX: (builtIn || allowTemp) ? 192 : 181,
    );
  }
}

enum CampusAmbientLoop {
  breathing(5400),
  walking(4600),
  working(5100),
  rain(4200),
  appliance(3900);

  const CampusAmbientLoop(this.milliseconds);
  final int milliseconds;
  Duration get period => Duration(milliseconds: milliseconds);
}

enum CampusScenePlayback { pingPong, forward, offscreenWrap }

enum CampusSceneLighting { daylight, morning, evening, midnight }

enum CampusSceneCueMode { expression, classroom, phoneMessage }

enum CampusPosterStyle { exhibition, scientific }

class CampusSceneSpec {
  const CampusSceneSpec(
    this.setting,
    this.activity,
    this.act, {
    required this.isSolo,
    required this.ambientLoop,
    this.lighting = CampusSceneLighting.daylight,
    this.speaker,
    this.interaction,
    this.walkingRoute = CampusWalkingRoute.turnBack,
    this.cueMode = CampusSceneCueMode.expression,
    this.posterStyle = CampusPosterStyle.exhibition,
    this.photographyWorkshop = false,
    this.playbackOverride,
    this.matchingUniformShirt,
  });

  final CampusSetting setting;
  final CampusSceneActivity activity;
  final EventAct act;
  final bool isSolo;
  final CampusAmbientLoop ambientLoop;
  final CampusSceneLighting lighting;
  final (String, String)? speaker;
  final CampusWalkingInteraction? interaction;
  final CampusWalkingRoute walkingRoute;
  final CampusSceneCueMode cueMode;
  final CampusPosterStyle posterStyle;
  final bool photographyWorkshop;
  final CampusScenePlayback? playbackOverride;
  final Color? matchingUniformShirt;

  CampusScenePlayback get playback {
    if (playbackOverride case final mode?) return mode;
    if (walkingRoute == CampusWalkingRoute.offscreenWrap ||
        setting == CampusSetting.track ||
        activity == CampusSceneActivity.ride ||
        activity == CampusSceneActivity.swim) {
      return CampusScenePlayback.offscreenWrap;
    }
    if (setting == CampusSetting.deliveryLocker &&
        activity == CampusSceneActivity.pickup) {
      // The hinged door has an uninterrupted opening and closing cycle.
      return CampusScenePlayback.pingPong;
    }
    return switch (activity) {
      CampusSceneActivity.doorRain ||
      CampusSceneActivity.wakeRush ||
      CampusSceneActivity.serveOden ||
      CampusSceneActivity.pickup ||
      CampusSceneActivity.packBooth ||
      CampusSceneActivity.part ||
      CampusSceneActivity.tour ||
      CampusSceneActivity.volunteerRun ||
      CampusSceneActivity.dry =>
        CampusScenePlayback.forward,
      _ when interaction != null => CampusScenePlayback.forward,
      _ => CampusScenePlayback.pingPong,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is CampusSceneSpec &&
      setting == other.setting &&
      activity == other.activity &&
      act == other.act &&
      isSolo == other.isSolo &&
      ambientLoop == other.ambientLoop &&
      lighting == other.lighting &&
      speaker == other.speaker &&
      interaction == other.interaction &&
      walkingRoute == other.walkingRoute &&
      cueMode == other.cueMode &&
      posterStyle == other.posterStyle &&
      photographyWorkshop == other.photographyWorkshop &&
      playbackOverride == other.playbackOverride &&
      matchingUniformShirt == other.matchingUniformShirt;

  @override
  int get hashCode => Object.hash(
      setting,
      activity,
      act,
      isSolo,
      ambientLoop,
      lighting,
      speaker,
      interaction,
      walkingRoute,
      cueMode,
      posterStyle,
      photographyWorkshop,
      playbackOverride,
      matchingUniformShirt);
}
