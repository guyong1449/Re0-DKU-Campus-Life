part of 'campus_event_scene.dart';

const _setWood = Color(0xff96654e);
const _setPaper = Color(0xffffefd4);
const _setInk = Color(0xff364958);

extension _EventSets on _EventPainter {
  void drawSetting(Canvas c, CampusSetting location, double t) {
    if (_drawingSceneProps) {
      throw StateError('Foreground drawer attempted to replace the setting: $id');
    }
    _drawSettingMaterials(c, location, t);
  }

  void _drawSettingMaterials(Canvas c, CampusSetting location, double t) {
    // All sets share the actors' ground line at y=140; the visible top is y=34.
    final beat = math.sin(t * 12);
    if (location == CampusSetting.dining &&
        spec.activity == CampusSceneActivity.microwave) {
      _r7CanteenMicrowave(c, t);
      return;
    }
    if (_r7Background(c, t)) return;
    if (_endingBackdrop(c, t)) return;
    switch (location) {
      case CampusSetting.tieredHall:
      case CampusSetting.seminarRoom:
      case CampusSetting.facultyOffice:
      case CampusSetting.cubicles:
      case CampusSetting.atrium:
      case CampusSetting.readingWindows:
      case CampusSetting.teamStudy:
      case CampusSetting.digitalHub:
      case CampusSetting.printCorner:
      case CampusSetting.mediaBooth:
      case CampusSetting.coveredWalk:
      case CampusSetting.catLane:
      case CampusSetting.dormGaming:
      case CampusSetting.groupGaming:
      case CampusSetting.dormLounge:
      case CampusSetting.stadiumStand:
      case CampusSetting.parcelDesk:
      case CampusSetting.deliveryLocker:
      case CampusSetting.tieredCinema:
      case CampusSetting.quietCarrels:
      case CampusSetting.avLounge:
      case CampusSetting.facultyMapOffice:
      case CampusSetting.bayBalcony:
      case CampusSetting.bayRoundRoom:
      case CampusSetting.bayBikePath:
      case CampusSetting.projectionStudio:
      case CampusSetting.treeAvenue:
      case CampusSetting.roofGarden:
      case CampusSetting.posterHall:
      case CampusSetting.innovationStudio:
      case CampusSetting.corporateOffice:
      case CampusSetting.backstage:
      case CampusSetting.sportsLawn:
      case CampusSetting.campusGate:
      case CampusSetting.readingSteps:
      case CampusSetting.teaRoom:
        _drawCampusSpace(c, location);
      case CampusSetting.wuhanCherryLane:
        _wuhanCherryLane(c, t);
      case CampusSetting.overpassSunset:
        _drawOverpassSunset(c, t);
      case CampusSetting.railStation || CampusSetting.airportTerminal:
        _drawTransportHall(c, airport: location == CampusSetting.airportTerminal);
      case CampusSetting.redLightCrossing:
        _drawRedLightCrossing(c, t);
      case CampusSetting.rainyDorm:
        _drawRainyDorm(c, t);
      case CampusSetting.pianoRoom:
        _pianoRoom(c, t);
      case CampusSetting.kitchen:
      case CampusSetting.workshop:
        _drawKitchenOrWorkshopSet(c, location);
      case CampusSetting.track:
        // The jogging club runs the campus path inside the clock tower's
        // courtyard, so the run keeps its landmark instead of a bare lane.
        if (source == 'fridayRun') {
          _joggingPath(c, t);
          break;
        }
        _dkuPhotoTrack(c);
      case CampusSetting.nyuQiantan:
        _qiantanCourtyard(c);
      case CampusSetting.xjtluCentral:
        _centralBuilding(c);
      case CampusSetting.shanghai:
        _lujiazui(c, t);
      case CampusSetting.hangzhou:
        _westLake(c, t);
      case CampusSetting.courtyard:
        if (id == 'cultureFestBooth') {
          _drawCultureFairSetting(c);
        } else {
          _dkuPhotoCrossing(c, t, southGate: false);
        }
      case CampusSetting.library:
        _drawCampusSpace(c, CampusSetting.readingWindows);
      case CampusSetting.theatre:
        _drawTheatreSet(c, beat);
      case CampusSetting.gallery:
        _drawGallerySet(c);
      case CampusSetting.bayBistro:
      case CampusSetting.pizzeria when spec.activity == CampusSceneActivity.pizza:
        _drawBayBistro(c);
      case CampusSetting.pizzeria:
        _drawPizzeriaSet(c, beat);
      case CampusSetting.chicken:
        _drawChickenSet(c, t);
      case CampusSetting.market:
        _drawMarketSet(c);
      case CampusSetting.lake:
        _drawLakeSet(c, t);
      case CampusSetting.foodCart:
        _drawFoodCartSet(c, t);
      case CampusSetting.lanterns:
        _drawLanternSet(c, t);
      case CampusSetting.garden:
        _drawGardenSet(c, beat);
      case CampusSetting.academicWaterCourt:
        _drawAbWaterCourt(c);
      case CampusSetting.academicFront:
        _dkuPhotoLotus(c);
      case CampusSetting.hackathon:
        _drawCampusSpace(c, CampusSetting.digitalHub);
      case CampusSetting.lab:
        _drawCampusSpace(c, CampusSetting.cubicles);
      case CampusSetting.badmintonHall:
        _drawBadmintonHallSet(c);
      case CampusSetting.biologyLab:
        _biologyLab(c, t);
      case CampusSetting.physicsLab:
        _physicsLab(c, t);
      case CampusSetting.materialsLab:
        _materialsSemLab(c, t);
      case CampusSetting.fieldwork:
        _drawFieldworkBackdrop(c);
      case CampusSetting.teachingLab:
        _drawTeachingLabSet(c);
      case CampusSetting.lecture:
      case CampusSetting.computerClass:
      case CampusSetting.hybridForum:
      case CampusSetting.mediaClass:
      case CampusSetting.screeningRoom:
        _teachingRoom(c, location, t);
      case CampusSetting.cafe:
        _drawCafeSet(c);
      case CampusSetting.laundry:
        _drawLaundrySet(c);
      case CampusSetting.arcade:
        _drawArcadeSet(c, t);
      case CampusSetting.haunted:
        _drawHauntedSet(c, beat);
      case CampusSetting.trayReturn:
        _drawTrayReturnRoom(c, t);
      case CampusSetting.dining:
        _drawDiningSet(c);
      case CampusSetting.convenienceStore when spec.convenienceStoreExterior:
        _drawFamilyMartExterior(c);
      case CampusSetting.convenienceStore:
        _drawConvenienceStoreSet(c);
      case CampusSetting.dorm:
        _drawDormLoft(c, sceneLighting, lightsOut: spec.dormLightsOut);
      case CampusSetting.clubroom:
        _drawClubroomSet(c);
      case CampusSetting.pool:
        _drawPoolSet(c, location);
    }
  }

  void _setRoom(Canvas c, Color wall, Color floor, {double horizon = 106}) {
    box(c, 0, 0, 300, 170, 0, wall);
    box(c, 0, horizon, 300, 170 - horizon, 0, floor);
    line(c, 0, horizon, 300, horizon, _setInk.withAlpha(90), 2);
  }

  void _setWindow(Canvas c, double x, double y, double w, double h) {
    final outside = switch (sceneLighting) {
      CampusSceneLighting.midnight => const Color(0xff303d4a),
      CampusSceneLighting.evening => const Color(0xff7a8b9a),
      _ => const Color(0xffa6d9db),
    };
    box(c, x, y, w, h, 3, _setWood);
    box(c, x + 3, y + 3, w - 6, h - 6, 1, outside);
    line(c, x + w / 2, y + 2, x + w / 2, y + h - 2, _setPaper, 2);
    line(c, x + 2, y + h * .55, x + w - 2, y + h * .55, _setPaper, 2);
  }

  void _setLight(Canvas c, double x, Color color) {
    line(c, x, 32, x, 48, _setInk, 1.4);
    oval(c, x, 50, 19, 7, color);
    dot(c, x, 53, 3, const Color(0xffffe7a3));
  }

  void _setCounter(Canvas c, double y, Color color) {
    box(c, 8, y, 284, 21, 2, color);
    box(c, 5, y - 3, 290, 6, 2, _setWood);
  }

  void _setShelves(Canvas c, double x) {
    box(c, x, 47, 78, 54, 1, _setWood);
    for (var row = 0; row < 2; row++) {
      final yy = 51.0 + row * 24;
      box(c, x + 3, yy, 72, 20, 1, const Color(0xff5b544a));
      for (var i = 0; i < 11; i++) {
        final h = 11.0 + (i * 3 + row) % 8;
        box(
            c,
            x + 5 + i * 6,
            yy + 19 - h,
            4,
            h,
            .6,
            [
              const Color(0xffb56c5e),
              const Color(0xff81a69c),
              _setPaper,
              const Color(0xffd5aa62)
            ][(row + i) % 4]);
      }
    }
  }
}
