import 'dart:ui' show Color, Rect;

import 'campus_walk_motion.dart';

enum CampusActivityFamily { academic, social, daily, special }

enum CampusSurfaceRequirement {
  requiredForegroundTable,
  optionalTableOrHandheld,
  none,
}

enum CampusForegroundTableStyle {
  diningWood,
  kitchenPrepIsland,
  studyDesk,
  cafeBistro,
  labBench,
  foldingBooth,
}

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

  CampusSurfaceRequirement get surfaceRequirement => switch (this) {
        CampusSceneActivity.write ||
        CampusSceneActivity.peerReview ||
        CampusSceneActivity.compute ||
        CampusSceneActivity.compare ||
        CampusSceneActivity.debug ||
        CampusSceneActivity.model ||
        CampusSceneActivity.contest ||
        CampusSceneActivity.submit ||
        CampusSceneActivity.revision ||
        CampusSceneActivity.accept ||
        CampusSceneActivity.mentor ||
        CampusSceneActivity.prototype ||
        CampusSceneActivity.booth ||
        CampusSceneActivity.packBooth ||
        CampusSceneActivity.career ||
        CampusSceneActivity.gameTable ||
        CampusSceneActivity.arcadePlay ||
        CampusSceneActivity.prep ||
        CampusSceneActivity.dumpling ||
        CampusSceneActivity.zongzi ||
        CampusSceneActivity.pumpkin ||
        CampusSceneActivity.couplet =>
          CampusSurfaceRequirement.requiredForegroundTable,
        CampusSceneActivity.drink ||
        CampusSceneActivity.mooncake ||
        CampusSceneActivity.eat ||
        CampusSceneActivity.pizza ||
        CampusSceneActivity.chicken ||
        CampusSceneActivity.picnic ||
        CampusSceneActivity.listen ||
        CampusSceneActivity.ask ||
        CampusSceneActivity.interview ||
        CampusSceneActivity.phone ||
        CampusSceneActivity.record ||
        CampusSceneActivity.card =>
          CampusSurfaceRequirement.optionalTableOrHandheld,
        CampusSceneActivity.doorRain ||
        CampusSceneActivity.microwave ||
        CampusSceneActivity.serveOden ||
        CampusSceneActivity.wakeRush ||
        CampusSceneActivity.present ||
        CampusSceneActivity.poster ||
        CampusSceneActivity.meet ||
        CampusSceneActivity.audience ||
        CampusSceneActivity.backstage ||
        CampusSceneActivity.soundcheck ||
        CampusSceneActivity.perform ||
        CampusSceneActivity.hangPhoto ||
        CampusSceneActivity.viewPhoto ||
        CampusSceneActivity.portrait ||
        CampusSceneActivity.cart ||
        CampusSceneActivity.sleep ||
        CampusSceneActivity.remote ||
        CampusSceneActivity.pickup ||
        CampusSceneActivity.roommateParcels ||
        CampusSceneActivity.roommatePacking ||
        CampusSceneActivity.watchSunset ||
        CampusSceneActivity.boardTrain ||
        CampusSceneActivity.leaveCrossing ||
        CampusSceneActivity.listenToRain ||
        CampusSceneActivity.wash ||
        CampusSceneActivity.dry ||
        CampusSceneActivity.payment ||
        CampusSceneActivity.water ||
        CampusSceneActivity.volunteerRun ||
        CampusSceneActivity.tour ||
        CampusSceneActivity.sportsWatch ||
        CampusSceneActivity.travelPhoto ||
        CampusSceneActivity.catMeet ||
        CampusSceneActivity.find ||
        CampusSceneActivity.countdown ||
        CampusSceneActivity.ride ||
        CampusSceneActivity.swim ||
        CampusSceneActivity.part ||
        CampusSceneActivity.piano ||
        CampusSceneActivity.jog ||
        CampusSceneActivity.riddle ||
        CampusSceneActivity.watchScare =>
          CampusSurfaceRequirement.none,
      };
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
  airportTerminal,
  redLightCrossing,
  rainyDorm,
}

/// Spatial contract exposed by each backdrop so props and actor motions align
/// to the real background geometry instead of confusing rear-wall furniture
/// with foreground action tables.
class CampusStageAnchors {
  const CampusStageAnchors({
    required this.hasBackdropFurniture,
    required this.builtInForegroundSurface,
    required this.allowForegroundTable,
    required this.foregroundTableStyle,
    this.leftAnchorX = 119,
    this.rightAnchorX = 181,
    this.floorY = 148,
  });

  final bool hasBackdropFurniture;
  final Rect? builtInForegroundSurface;
  final bool allowForegroundTable;
  final CampusForegroundTableStyle foregroundTableStyle;
  final double leftAnchorX;
  final double rightAnchorX;
  final double floorY;

  bool get hasBuiltInForegroundSurface => builtInForegroundSurface != null;
}

extension CampusSettingStage on CampusSetting {
  /// Settings whose background artwork includes rear/side desks, counters,
  /// shelves, or kitchen units. Rear furniture never suppresses a foreground
  /// action table.
  static const _backdropFurnitureSettings = <CampusSetting>{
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
    CampusSetting.arcade,
  };

  /// Only settings whose own backdrop/cabinet already supplies a central
  /// foreground work surface on the action plane (y = 114..134).
  static const _builtInForegroundSurfaces = <CampusSetting, Rect>{
    CampusSetting.arcade: Rect.fromLTRB(120, 114, 180, 128),
  };

  /// Settings where a styled foreground action table/desk/island/booth can be
  /// placed on the foreground action plane.
  static const _foregroundTableSettings = <CampusSetting>{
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
    CampusSetting.readingSteps,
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
    CampusSetting.atrium,
    CampusSetting.market,
    CampusSetting.posterHall,
    CampusSetting.courtyard,
    CampusSetting.garden,
    CampusSetting.clubroom,
    CampusSetting.workshop,
    CampusSetting.theatre,
    CampusSetting.railStation,
    CampusSetting.treeAvenue,
    CampusSetting.gallery,
    CampusSetting.fieldwork,
    CampusSetting.nyuQiantan,
    CampusSetting.coveredWalk,
  };

  CampusForegroundTableStyle get foregroundTableStyle => switch (this) {
        CampusSetting.kitchen => CampusForegroundTableStyle.kitchenPrepIsland,
        CampusSetting.dining ||
        CampusSetting.pizzeria ||
        CampusSetting.chicken ||
        CampusSetting.foodCart ||
        CampusSetting.bayBistro ||
        CampusSetting.bayRoundRoom ||
        CampusSetting.trayReturn =>
          CampusForegroundTableStyle.diningWood,
        CampusSetting.cafe ||
        CampusSetting.teaRoom ||
        CampusSetting.convenienceStore ||
        CampusSetting.dormLounge ||
        CampusSetting.avLounge =>
          CampusForegroundTableStyle.cafeBistro,
        CampusSetting.lab ||
        CampusSetting.hackathon ||
        CampusSetting.teachingLab ||
        CampusSetting.biologyLab ||
        CampusSetting.physicsLab ||
        CampusSetting.materialsLab ||
        CampusSetting.innovationStudio ||
        CampusSetting.workshop ||
        CampusSetting.projectionStudio =>
          CampusForegroundTableStyle.labBench,
        CampusSetting.library ||
        CampusSetting.lecture ||
        CampusSetting.dorm ||
        CampusSetting.rainyDorm ||
        CampusSetting.tieredHall ||
        CampusSetting.seminarRoom ||
        CampusSetting.facultyOffice ||
        CampusSetting.facultyMapOffice ||
        CampusSetting.cubicles ||
        CampusSetting.readingWindows ||
        CampusSetting.readingSteps ||
        CampusSetting.teamStudy ||
        CampusSetting.digitalHub ||
        CampusSetting.printCorner ||
        CampusSetting.mediaBooth ||
        CampusSetting.computerClass ||
        CampusSetting.hybridForum ||
        CampusSetting.mediaClass ||
        CampusSetting.dormGaming ||
        CampusSetting.groupGaming ||
        CampusSetting.quietCarrels ||
        CampusSetting.corporateOffice =>
          CampusForegroundTableStyle.studyDesk,
        CampusSetting.atrium ||
        CampusSetting.market ||
        CampusSetting.posterHall ||
        CampusSetting.courtyard ||
        CampusSetting.garden ||
        CampusSetting.clubroom ||
        CampusSetting.parcelDesk ||
        CampusSetting.deliveryLocker ||
        CampusSetting.theatre ||
        CampusSetting.nyuQiantan ||
        CampusSetting.xjtluCentral ||
        CampusSetting.wuhanCherryLane ||
        CampusSetting.track ||
        CampusSetting.shanghai ||
        CampusSetting.hangzhou ||
        CampusSetting.gallery ||
        CampusSetting.lake ||
        CampusSetting.laundry ||
        CampusSetting.arcade ||
        CampusSetting.lanterns ||
        CampusSetting.haunted ||
        CampusSetting.pool ||
        CampusSetting.pianoRoom ||
        CampusSetting.coveredWalk ||
        CampusSetting.catLane ||
        CampusSetting.treeAvenue ||
        CampusSetting.roofGarden ||
        CampusSetting.backstage ||
        CampusSetting.sportsLawn ||
        CampusSetting.campusGate ||
        CampusSetting.screeningRoom ||
        CampusSetting.fieldwork ||
        CampusSetting.badmintonHall ||
        CampusSetting.stadiumStand ||
        CampusSetting.tieredCinema ||
        CampusSetting.bayBalcony ||
        CampusSetting.bayBikePath ||
        CampusSetting.academicFront ||
        CampusSetting.academicWaterCourt ||
        CampusSetting.overpassSunset ||
        CampusSetting.railStation ||
        CampusSetting.airportTerminal ||
        CampusSetting.redLightCrossing =>
          CampusForegroundTableStyle.foldingBooth,
      };

  CampusStageAnchors get stageAnchors {
    final backdropFurniture = _backdropFurnitureSettings.contains(this);
    final builtInForeground = _builtInForegroundSurfaces[this];
    final allowForeground =
        builtInForeground == null && _foregroundTableSettings.contains(this);
    final hasSurfaceOption = builtInForeground != null || allowForeground;
    return CampusStageAnchors(
      hasBackdropFurniture: backdropFurniture,
      builtInForegroundSurface: builtInForeground,
      allowForegroundTable: allowForeground,
      foregroundTableStyle: foregroundTableStyle,
      leftAnchorX: hasSurfaceOption ? 108 : 119,
      rightAnchorX: hasSurfaceOption ? 192 : 181,
    );
  }
}

enum CampusAmbientLoop {
  breathing(5400),
  walking(4600),
  working(5100),
  rain(4200),
  appliance(3900),
  festival(8800);

  const CampusAmbientLoop(this.milliseconds);
  final int milliseconds;
  Duration get period => Duration(milliseconds: milliseconds);
}

const campusEndingMotionMilliseconds = 7900;

enum CampusScenePlayback {
  pingPong, forward, offscreenWrap;

  bool get loops => this != forward;
}

enum CampusSceneLighting { daylight, morning, evening, midnight }

enum CampusSceneCueMode { expression, classroom, phoneMessage }

enum CampusPosterStyle { exhibition, scientific }

enum CampusSceneDrawer { scene, shared, railGate, streamingDesk, dormExit, footballSubstitution }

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
    this.cueMode = CampusSceneCueMode.expression,
    this.posterStyle = CampusPosterStyle.exhibition,
    this.photographyWorkshop = false,
    this.galleryArtwork = true,
    this.dormLightsOut = false,
    this.convenienceStoreExterior = false,
    required this.playback,
    this.matchingUniformShirt,
    this.drawer = CampusSceneDrawer.scene,
    this.visualContactId,
    this.travelLoop,
    this.loopsOnChoice = false,
    this.motionMilliseconds,
  });

  final CampusSetting setting;
  final CampusSceneActivity activity;
  final EventAct act;
  final bool isSolo;
  final CampusAmbientLoop ambientLoop;
  final CampusSceneLighting lighting;
  final (String, String)? speaker;
  final CampusWalkingInteraction? interaction;
  final CampusSceneCueMode cueMode;
  final CampusPosterStyle posterStyle;
  final bool photographyWorkshop;
  final bool galleryArtwork;
  final bool dormLightsOut;
  final bool convenienceStoreExterior;
  final CampusScenePlayback playback;
  final Color? matchingUniformShirt;
  final CampusSceneDrawer drawer;
  final String? visualContactId;

  final CampusTravelLoop? travelLoop;
  final bool loopsOnChoice;
  final int? motionMilliseconds;

  bool get hasExitMotion =>
      drawer == CampusSceneDrawer.railGate ||
      drawer == CampusSceneDrawer.dormExit ||
      activity == CampusSceneActivity.watchSunset ||
      activity == CampusSceneActivity.leaveCrossing ||
      activity == CampusSceneActivity.boardTrain;

  int? get resultMotionMilliseconds {
    if (drawer == CampusSceneDrawer.footballSubstitution) return 2600;
    if (hasExitMotion ||
        (activity == CampusSceneActivity.microwave &&
            playback == CampusScenePlayback.forward)) {
      return primaryMotionMilliseconds;
    }
    return null;
  }

  /// Duration of the complete primary movement, shared by live staging and export.
  int get primaryMotionMilliseconds => motionMilliseconds ?? (drawer == CampusSceneDrawer.dormExit
      ? 4200
      : switch (activity) {
    CampusSceneActivity.watchSunset => 8100,
    CampusSceneActivity.leaveCrossing => 7400,
    CampusSceneActivity.boardTrain => 7300,
    CampusSceneActivity.doorRain ||
    CampusSceneActivity.microwave ||
    CampusSceneActivity.serveOden ||
    CampusSceneActivity.wakeRush ||
    CampusSceneActivity.write ||
    CampusSceneActivity.peerReview ||
    CampusSceneActivity.compute ||
    CampusSceneActivity.compare ||
    CampusSceneActivity.debug ||
    CampusSceneActivity.present ||
    CampusSceneActivity.listen ||
    CampusSceneActivity.ask ||
    CampusSceneActivity.poster ||
    CampusSceneActivity.submit ||
    CampusSceneActivity.revision ||
    CampusSceneActivity.accept ||
    CampusSceneActivity.mentor ||
    CampusSceneActivity.contest ||
    CampusSceneActivity.model ||
    CampusSceneActivity.interview ||
    CampusSceneActivity.meet ||
    CampusSceneActivity.prototype ||
    CampusSceneActivity.audience ||
    CampusSceneActivity.backstage ||
    CampusSceneActivity.soundcheck ||
    CampusSceneActivity.perform ||
    CampusSceneActivity.hangPhoto ||
    CampusSceneActivity.viewPhoto ||
    CampusSceneActivity.portrait ||
    CampusSceneActivity.booth ||
    CampusSceneActivity.packBooth ||
    CampusSceneActivity.career ||
    CampusSceneActivity.gameTable ||
    CampusSceneActivity.arcadePlay ||
    CampusSceneActivity.pizza ||
    CampusSceneActivity.chicken ||
    CampusSceneActivity.eat ||
    CampusSceneActivity.drink ||
    CampusSceneActivity.cart ||
    CampusSceneActivity.prep ||
    CampusSceneActivity.dumpling ||
    CampusSceneActivity.zongzi ||
    CampusSceneActivity.mooncake ||
    CampusSceneActivity.pumpkin ||
    CampusSceneActivity.couplet ||
    CampusSceneActivity.card ||
    CampusSceneActivity.sleep ||
    CampusSceneActivity.remote ||
    CampusSceneActivity.pickup ||
    CampusSceneActivity.roommateParcels ||
    CampusSceneActivity.roommatePacking ||
    CampusSceneActivity.listenToRain ||
    CampusSceneActivity.phone ||
    CampusSceneActivity.wash ||
    CampusSceneActivity.dry ||
    CampusSceneActivity.payment ||
    CampusSceneActivity.water ||
    CampusSceneActivity.record ||
    CampusSceneActivity.volunteerRun ||
    CampusSceneActivity.picnic ||
    CampusSceneActivity.tour ||
    CampusSceneActivity.sportsWatch ||
    CampusSceneActivity.travelPhoto ||
    CampusSceneActivity.catMeet ||
    CampusSceneActivity.find ||
    CampusSceneActivity.countdown ||
    CampusSceneActivity.ride ||
    CampusSceneActivity.swim ||
    CampusSceneActivity.part ||
    CampusSceneActivity.piano ||
    CampusSceneActivity.jog ||
    CampusSceneActivity.riddle ||
    CampusSceneActivity.watchScare =>
      ambientLoop.milliseconds,
  });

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
      cueMode == other.cueMode &&
      posterStyle == other.posterStyle &&
      photographyWorkshop == other.photographyWorkshop &&
      galleryArtwork == other.galleryArtwork &&
      dormLightsOut == other.dormLightsOut &&
      convenienceStoreExterior == other.convenienceStoreExterior &&
      playback == other.playback &&
      matchingUniformShirt == other.matchingUniformShirt &&
      drawer == other.drawer &&
      visualContactId == other.visualContactId &&
      travelLoop == other.travelLoop &&
      loopsOnChoice == other.loopsOnChoice &&
      motionMilliseconds == other.motionMilliseconds;

  @override
  int get hashCode => Object.hashAll([
      setting,
      activity,
      act,
      isSolo,
      ambientLoop,
      lighting,
      speaker,
      interaction,
      cueMode,
      posterStyle,
      photographyWorkshop,
      galleryArtwork,
      dormLightsOut,
      convenienceStoreExterior,
      playback,
      matchingUniformShirt,
      drawer,
      visualContactId, travelLoop, loopsOnChoice, motionMilliseconds]);
}
