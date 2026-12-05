part of 'campus_event_scene.dart';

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
  bayBalcony,
  bayRoundRoom,
  bayBikePath,
  projectionStudio,
}

const _activitySpaces = <String, CampusSetting>{
  'guestLecture': CampusSetting.tieredHall,
  'speakerQuestion': CampusSetting.tieredHall,
  'peer': CampusSetting.seminarRoom,
  'teachBack': CampusSetting.seminarRoom,
  'contact': CampusSetting.facultyOffice,
  'help': CampusSetting.facultyOffice,
  'pilot': CampusSetting.cubicles,
  'baseline': CampusSetting.cubicles,
  'plannedLab': CampusSetting.cubicles,
  'majorMixer': CampusSetting.atrium,
  'visitorDay': CampusSetting.lake,
  'paperDraft': CampusSetting.readingWindows,
  'lessonOffline': CampusSetting.readingWindows,
  'group': CampusSetting.dorm,
  'teammate': CampusSetting.teamStudy,
  'studyBuddy': CampusSetting.teamStudy,
  'data': CampusSetting.digitalHub,
  'compare': CampusSetting.digitalHub,
  'posterBlank': CampusSetting.printCorner,
  'projectInterview': CampusSetting.mediaBooth,
  'swapNotes': CampusSetting.coveredWalk,
  'cat': CampusSetting.catLane,
  'campusCatPlay': CampusSetting.catLane,
  'fridayRun': CampusSetting.treeAvenue,
  'trackLaps': CampusSetting.track,
  'gradPhoto': CampusSetting.roofGarden,
  'poster': CampusSetting.posterHall,
  'conference': CampusSetting.posterHall,
  'pitch': CampusSetting.innovationStudio,
  'demoRehearsal': CampusSetting.innovationStudio,
  'soundCheck': CampusSetting.backstage,
  'parkRun': CampusSetting.sportsLawn,
  'shuttle': CampusSetting.campusGate,
  'readingCircle': CampusSetting.readingSteps,
  'bookTranslation': CampusSetting.readingSteps,
  'podcastLive': CampusSetting.hybridForum,
  'audioEdit': CampusSetting.mediaClass,
  'studentFilm': CampusSetting.screeningRoom,
  'musicListening': CampusSetting.screeningRoom,
  'dataWalk': CampusSetting.computerClass,
  'boardgameTeach': CampusSetting.clubroom,
  'desk': CampusSetting.cubicles,
  'dormCoop': CampusSetting.dormGaming,
  'studyRoomCoop': CampusSetting.groupGaming,
  'dormReplay': CampusSetting.dormLounge,
  'homeMatch': CampusSetting.stadiumStand,
  'noodlePickup': CampusSetting.deliveryLocker,
  'tieredShorts': CampusSetting.tieredCinema,
  'libraryCheckNotes': CampusSetting.quietCarrels,
  'filmScoreRoom': CampusSetting.avLounge,
  'officeMap': CampusSetting.facultyMapOffice,
  'baySunset': CampusSetting.bayBalcony,
  'bayBoardGame': CampusSetting.bayRoundRoom,
  'bayRide': CampusSetting.bayBikePath,
  'demoProjection': CampusSetting.projectionStudio,
  'takeout': CampusSetting.deliveryLocker,
  'parcelKit': CampusSetting.parcelDesk,
  'online': CampusSetting.dormGaming,
  'rain': CampusSetting.teaRoom,
};

CampusSetting eventSetting(CampusTask task) {
  final edition = campusWorkshopEditions[task.id] ?? campusWorkshopEditions[task.sceneSource];
  if (edition != null) return CampusSetting.values.byName(edition.id.split('/')[2]);
  if (task.id.startsWith('classroom:')) {
    final course = task.course ?? '';
    if (course.startsWith('EAP') || course.startsWith('WOC')) return CampusSetting.seminarRoom;
    if (course == 'CS101' || course == 'MATH101') return CampusSetting.tieredHall;
    if (course == 'PE') return CampusSetting.badmintonHall;
    if (course == 'BIOL110' || course == 'CHEM110') return CampusSetting.teachingLab;
    if (course == 'ARHU102') return CampusSetting.screeningRoom;
    if (course == 'ARHU101' || course == 'IS205') return CampusSetting.mediaClass;
    if (course == 'CCORE202' || course == 'SOSC101') return CampusSetting.hybridForum;
    if ((course.startsWith('CS') && course != 'CS208') || course.startsWith('STAT')) return CampusSetting.computerClass;
    return CampusSetting.lecture;
  }
  final assigned = _activitySpaces[task.id] ?? _activitySpaces[task.sceneSource];
  if (assigned != null) return assigned;
  final programme = campusProgrammes[task.id] ?? campusProgrammes[task.sceneSource];
  if (programme != null) {
    final source = programme.sceneSource!;
    return eventSetting(CampusTask(source, programme.title, programme.detail, programme.metric, 0, 0));
  }
  if (task.id.startsWith('dining:')) return CampusSetting.dining;
  final specific = switch (task.id) {
    'club' => CampusSetting.pianoRoom,
    'rest' => CampusSetting.dorm,
    'rain' => CampusSetting.track,
    'peer' || 'cc3' || 'mock' || 'help' => CampusSetting.lecture,
    'group' || 'teammate' => CampusSetting.library,
    'expo' || 'volunteer' || 'sortRush' => CampusSetting.market,
    'commonsMaze' => CampusSetting.garden,
    'arcadeSnake' => CampusSetting.dining,
    'pumpkinCarve' || 'couplets' => CampusSetting.workshop,
    'newYearTable' || 'thanksKitchen' => CampusSetting.kitchen,
    'moonCake' => CampusSetting.lanterns,
    'cultureAfterparty' => CampusSetting.foodCart,
    'social' when task.id == conTask.id && task.contiguous => CampusSetting.gallery,
    _ => null
  };
  if (specific != null) return specific;
  final source = task.sceneSource ?? task.id;
  final id = campusRouteTasks[source]?.sceneSource ?? source;
  if (id.startsWith('peerStudy:')) {
    return id.endsWith(':research') ? CampusSetting.lab : CampusSetting.library;
  }
  if (id.startsWith('peerMeal:')) {
    return switch (id.split(':').last) {
      'mammamia' => CampusSetting.pizzeria,
      'goobne' => CampusSetting.chicken,
      _ => CampusSetting.foodCart
    };
  }
  if (id.startsWith('outing:')) {
    return switch (id.split(':').last) {
      '0' => CampusSetting.cafe,
      '1' => CampusSetting.dining,
      '2' => CampusSetting.bayBikePath,
      '3' => CampusSetting.foodCart,
      '4' => CampusSetting.theatre,
      _ => CampusSetting.gallery
    };
  }
  return switch (id) {
    'nyuQiantan' => CampusSetting.nyuQiantan,
    'xjtluCentral' => CampusSetting.xjtluCentral,
    'wuhanCherryLane' => CampusSetting.wuhanCherryLane,
    'track' => CampusSetting.track,
    'shanghai' => CampusSetting.shanghai,
    'hangzhou' => CampusSetting.hangzhou,
    'theatre' ||
    'theatreNight' ||
    'clubMusical' ||
    'micEncore' ||
    'band' ||
    'music' ||
    'club' =>
      CampusSetting.theatre,
    'friendPhoto' || 'exhibit' => CampusSetting.gallery,
    'mammamia' => CampusSetting.pizzeria,
    'goobne' => CampusSetting.chicken,
    'stalls' => CampusSetting.foodCart,
    'fair' || 'cultureBooth' => CampusSetting.market,
    'lake' ||
    'nationalDay' ||
    'mayDay' ||
    'earthDay' ||
    'dateWalk' ||
    'lakePicnic' =>
      CampusSetting.lake,
    'gardenClub' || 'greenTrail' => CampusSetting.garden,
    'hackTeam' ||
    'hackSprint' ||
    'gcc' ||
    'help' ||
    'cloudHold' ||
    'gpuAuction' =>
      CampusSetting.hackathon,
    'guestLecture' ||
    'majorMixer' ||
    'conference' ||
    'poster' ||
    'share' ||
    'seminar' ||
    'posterBlank' ||
    'pitch' ||
    'teachBack' =>
      CampusSetting.lecture,
    // A club showcase happens in the club's own room, not in a lecture hall.
    'clubShowcase' => CampusSetting.clubroom,
    'dateInvite' ||
    'friendTea' ||
    'profCoffee' ||
    'source' ||
    'cultureAfterparty' =>
      CampusSetting.cafe,
    'washer' || 'dryer' || 'washerUnion' => CampusSetting.laundry,
    'arcadeDate' => CampusSetting.arcade,
    'diceThesis' ||
    'clubWelcome' ||
    'social' ||
    'farewell' =>
      CampusSetting.clubroom,
    'midAutumn' => CampusSetting.lanterns,
    'halloween' => CampusSetting.haunted,
    'swim' => CampusSetting.pool,
    'friendsgiving' ||
    'dragonBoat' ||
    'newYearTable' ||
    'dumplingAlibi' ||
    'canteen' ||
    'dinner' ||
    'profLunch' =>
      CampusSetting.dining,
    'group' ||
    'ac' ||
    'takeout' ||
    'online' ||
    'winterBreak' ||
    'family' ||
    'dateTogether' =>
      CampusSetting.dorm,
    'paperDraft' ||
    'paperSubmit' ||
    'paperReply' ||
    'paperDecision' ||
    'studyBuddy' =>
      CampusSetting.library,
    'visit' || 'labUpdate' || 'plannedLab' => CampusSetting.lab,
    _ when task.metric == 'research' => CampusSetting.lab,
    _ when task.metric == 'academic' => CampusSetting.library,
    _ => CampusSetting.courtyard
  };
}

extension _EventSets on _EventPainter {
  // The four dormitory wings share three stone archways on Lion Hill.
  void _wuhanCherryLane(Canvas c, double t, {required bool postcard}) {
    const granite = Color(0xffc4beb0),
        shadow = Color(0xff88887f),
        roof = Color(0xff396f6c),
        frame = Color(0xff966053),
        bark = Color(0xff755756),
        blush = Color(0xffe5a8b7),
        petal = Color(0xffffe4e5);
    box(c, 0, 34, 300, 128, 0, const Color(0xffd3e7e8));
    for (final x in [5.0, 84.0, 168.0, 249.0]) {
      oval(c, x, 81, 145, 41, const Color(0xff99b2a1));
    }
    box(c, 0, 111, 300, 51, 0, const Color(0xffd9cbb8));
    box(c, 25, 71, 250, 43, 1, granite);
    for (final y in [79.0, 96.0, 109.0]) {
      line(c, 25, y, 275, y, shadow, .8);
    }
    for (final x in [29.0, 88.0, 153.0, 215.0]) {
      box(c, x, 64, 56, 16, 0, granite);
      for (var i = 0; i < 5; i++) {
        final xx = x + 4 + i * 10;
        for (final y in [68.0, 84.0]) {
          box(c, xx, y, 5, 7, .3, frame);
          line(c, xx + 2.5, y, xx + 2.5, y + 7, granite, .65);
        }
      }
      box(c, x - 2, 62, 60, 3, .5, roof);
    }
    for (final x in [103.0, 194.0]) {
      box(c, x - 12, 52, 24, 10, 0, granite);
      for (final dx in [-8.0, -1.0, 6.0]) {
        box(c, x + dx, 54, 3, 6, .5, frame);
      }
      fill(
          c,
          Path()
            ..moveTo(x - 21, 53)
            ..quadraticBezierTo(x - 11, 52, x - 5, 43)
            ..lineTo(x + 5, 43)
            ..quadraticBezierTo(x + 11, 52, x + 21, 53)
            ..quadraticBezierTo(x, 58, x - 21, 53)
            ..close(),
          roof);
      line(c, x - 7, 43, x + 7, 43, const Color(0xff618b81), 1.8);
    }
    for (final x in [84.0, 148.0, 212.0]) {
      final arch = Path()
        ..moveTo(x - 10, 114)
        ..lineTo(x - 10, 94)
        ..arcToPoint(Offset(x + 10, 94), radius: const Radius.circular(10))
        ..lineTo(x + 10, 114)
        ..close();
      fill(c, arch, const Color(0xff5b6462));
      outline(c, arch, const Color(0xffe6ddc9), 2.5);
      for (var step = 0; step < 5; step++) {
        final half = 7.0 + step * 1.6, y = 104.0 + step * 2.6;
        line(c, x - half, y, x + half, y, const Color(0xffadaaa0), 1.3);
      }
    }
    // Side branches frame the architecture and leave the actors' faces clear.
    for (final side in [1.0, -1.0]) {
      c.save();
      if (side < 0) {
        c.translate(300, 0);
        c.scale(-1, 1);
      }
      outline(
          c,
          Path()
            ..moveTo(13, 121)
            ..quadraticBezierTo(20, 96, 14, 79)
            ..quadraticBezierTo(26, 66, 39, 58),
          bark,
          5);
      line(c, 16, 88, 4, 69, bark, 3);
      line(c, 23, 72, 66, 52, bark, 2.5);
      for (final (x, y) in [
        (5.0, 66.0),
        (15.0, 56.0),
        (30.0, 62.0),
        (40.0, 51.0),
        (58.0, 54.0),
        (67.0, 47.0),
        (22.0, 71.0)
      ]) {
        if (postcard) continue;
        oval(c, x, y, 24, 13, blush);
        for (var i = 0; i < 8; i++) {
          final xx = x + math.cos(i * 2.4) * 9, yy = y + math.sin(i * 2.4) * 4;
          dot(c, xx, yy, 2.4, i.isEven ? petal : const Color(0xfff5cbd4));
          dot(c, xx + .4, yy + .6, .65, const Color(0xffc78986));
        }
      }
      c.restore();
    }
    for (var i = 0; !postcard && i < 10; i++) {
      final a = (t * .69 + i * .159) % 1;
      final x = 20.0 + i * 28 + math.sin(a * 7 + i) * 7;
      oval(c, x, 56 + a * 75, 3.7, 1.9, petal);
    }
  }

  void drawSetting(Canvas c, CampusSetting location, double t) {
    // All sets share the actors' ground line at y=140; the visible top is y=34.
    const wood = Color(0xff96654e),
        paper = Color(0xffffefd4),
        ink = Color(0xff364958);
    void room(Color wall, Color floor, {double horizon = 106}) {
      box(c, 0, 0, 300, 170, 0, wall);
      box(c, 0, horizon, 300, 170 - horizon, 0, floor);
      line(c, 0, horizon, 300, horizon, ink.withAlpha(90), 2);
    }

    void window(double x, double y, double w, double h) {
      box(c, x, y, w, h, 3, wood);
      box(c, x + 3, y + 3, w - 6, h - 6, 1, const Color(0xffa6d9db));
      line(c, x + w / 2, y + 2, x + w / 2, y + h - 2, paper, 2);
      line(c, x + 2, y + h * .55, x + w - 2, y + h * .55, paper, 2);
    }

    void light(double x, Color color) {
      line(c, x, 32, x, 48, ink, 1.4);
      oval(c, x, 50, 19, 7, color);
      dot(c, x, 53, 3, const Color(0xffffe7a3));
    }

    void counter(double y, Color color) {
      box(c, 8, y, 284, 21, 2, color);
      box(c, 5, y - 3, 290, 6, 2, wood);
    }

    void shelves(double x) {
      box(c, x, 47, 78, 54, 1, wood);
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
                paper,
                const Color(0xffd5aa62)
              ][(row + i) % 4]);
        }
      }
    }

    final beat = math.sin(t * 12);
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
      case CampusSetting.backstage:
      case CampusSetting.sportsLawn:
      case CampusSetting.campusGate:
      case CampusSetting.readingSteps:
      case CampusSetting.teaRoom:
        _drawCampusSpace(c, location);
      case CampusSetting.wuhanCherryLane:
        _wuhanCherryLane(c, t, postcard: false);
      case CampusSetting.pianoRoom:
        _pianoRoom(c, t);
      case CampusSetting.kitchen:
      case CampusSetting.workshop:
        final kitchen = location == CampusSetting.kitchen;
        room(kitchen ? const Color(0xffe4ede3) : const Color(0xfff0ddc3),
            const Color(0xffd1b89c));
        window(25, 45, 54, 37);
        shelves(205);
        counter(
            101, kitchen ? const Color(0xff88ac9d) : const Color(0xffba9069));
        for (final xx in [35.0, 85.0, 135.0, 185.0, 235.0]) {
          box(c, xx, 106, 32, 12, 1, paper);
          line(c, xx + 14, 109, xx + 19, 109, wood, 1.3);
        }
        if (kitchen) {
          oval(c, 104, 99, 30, 5, ink);
          outline(
              c,
              Path()
                ..moveTo(99, 96)
                ..quadraticBezierTo(99, 79, 109, 86)
                ..lineTo(109, 91),
              ink,
              2);
        } else {
          for (var i = 0; i < 4; i++) {
            line(c, 132 + i * 4, 97, 130 + i * 5.0, 79 + i * 2.0, wood, 2);
          }
          box(c, 128, 92, 20, 9, 1, ink);
        }
      case CampusSetting.track:
        // The jogging club runs the campus path inside the clock tower's
        // courtyard, so the run keeps its landmark instead of a bare lane.
        if (source == 'fridayRun') {
          _joggingPath(c, t);
          break;
        }
        room(const Color(0xffcee3dd), const Color(0xffbd7767), horizon: 102);
        box(c, 0, 85, 300, 17, 0, const Color(0xff82aa83));
        for (final y in [111.0, 128.0, 148.0]) {
          line(c, 2, y, 298, y - 3, paper, 1.6);
        }
        for (final x in [22.0, 253.0]) {
          line(c, x, 102, x, 65, ink, 2);
          fill(
              c,
              Path()
                ..moveTo(x, 65)
                ..lineTo(x + 15, 68 + beat)
                ..lineTo(x, 75)
                ..close(),
              const Color(0xffd88c49));
        }
      case CampusSetting.nyuQiantan:
        _qiantanCourtyard(c);
      case CampusSetting.xjtluCentral:
        _centralBuilding(c);
      case CampusSetting.shanghai:
        _lujiazui(c, t);
      case CampusSetting.hangzhou:
        _westLake(c, t);
      case CampusSetting.courtyard:
        courtyard(c);
      case CampusSetting.library:
        room(const Color(0xffe1cdab), const Color(0xffc1ac8e));
        shelves(6);
        window(103, 46, 90, 48);
        shelves(215);
        for (final x in [31.0, 233.0]) {
          box(c, x, 99, 42, 4, 2, wood);
          line(c, x + 7, 103, x + 5, 114, wood, 2);
        }
      case CampusSetting.theatre:
        room(const Color(0xff302646), const Color(0xff865c68), horizon: 112);
        for (final x in [12.0, 274.0]) {
          box(c, x - 16, 32, 30, 83, 7, const Color(0xff934055));
          for (var i = 0; i < 4; i++) {
            line(c, x - 13 + i * 7, 35, x - 9 + i * 6, 110,
                const Color(0xff642c46), 3);
          }
        }
        for (final x in [52.0, 248.0]) {
          final target = 150 + (x - 150) * .45 + beat * 12;
          fill(
              c,
              Path()
                ..moveTo(x, 35)
                ..lineTo(target + 33, 112)
                ..lineTo(target - 32, 112)
                ..close(),
              const Color(0x50ffd894));
          oval(c, target, 111, 66, 7, const Color(0x47ffd894));
        }
        for (final x in [30.0, 255.0]) {
          box(c, x, 84, 16, 26, 2, ink);
          dot(c, x + 8, 101, 5, const Color(0xff675969));
          dot(c, x + 8, 90, 2, paper);
        }
        for (var i = 0; i < 3; i++) {
          final x = 113 + i * 37.0;
          runner(c, Offset(x, 108), i.isOdd, i.isEven,
              beat * (i.isEven ? .35 : -.35), true, character, scale: .52);
        }
        for (var i = 0; i < 13; i++) {
          box(c, i * 26.0 - 12, 150, 22, 17, 5, const Color(0xff6b334b));
        }
      case CampusSetting.gallery:
        room(const Color(0xfff5eee1), const Color(0xffcbbca7));
        for (var i = 0; i < 4; i++) {
          final x = 12 + i * 73.0;
          box(c, x, 48, 57, 39, 1, ink);
          box(c, x + 3, 51, 51, 33, 0, paper);
          c.save();
          c.clipRect(Rect.fromLTWH(x + 6, 54, 45, 26));
          box(
              c,
              x + 6,
              54,
              45,
              26,
              0,
              [
                const Color(0xffebb6a3),
                const Color(0xff98c5d4),
                const Color(0xffb6b5cd),
                const Color(0xffa6bc9f)
              ][i]);
          dot(c, x + 15 + i * 5, 61, 4, paper);
          oval(c, x + 20, 82, 53, 21, wood);
          oval(c, x + 43, 83, 49, 22, const Color(0xff547978));
          c.restore();
          box(c, x + 35, 90, 19, 2, 0, wood);
        }
      case CampusSetting.pizzeria:
        room(const Color(0xffe6c7a8), const Color(0xffbc9984));
        for (var r = 0; r < 5; r++) {
          for (var j = 0; j < 8; j++) {
            line(
                c,
                j * 40 + (r % 2) * 20.0,
                38 + r * 12.0,
                j * 40 + (r % 2) * 20.0,
                50 + r * 12.0,
                const Color(0xffcf977b),
                1);
          }
          line(c, 0, 50 + r * 12.0, 300, 50 + r * 12.0, const Color(0xffcf977b),
              1);
        }
        box(c, 23, 54, 75, 48, 19, wood);
        box(c, 33, 61, 54, 40, 17, ink);
        for (var i = 0; i < 4; i++) {
          oval(c, 42 + i * 11, 89, 10, 15 + beat * (i.isEven ? 5 : -4),
              const Color(0xffefa353));
        }
        // The peel rests beside the brick oven; the middle is the prep station.
        line(c, 89, 92, 109, 50, wood, 3);
        oval(c, 108, 55, 10, 16, const Color(0xffe0b886));
        box(c, 117, 85, 55, 9, 2, const Color(0xfff4dfb1));
        for (var i = 0; i < 3; i++) {
          oval(c, 125 + i * 14, 85, 11, 5, paper);
        }
        box(c, 118, 65, 51, 3, 1, wood);
        for (var i = 0; i < 4; i++) {
          box(c, 121 + i * 11, 56, 8, 9, 2,
              i.isEven ? const Color(0xff799483) : const Color(0xffbf795c));
          box(c, 121 + i * 11, 55, 8, 2, 1, paper);
        }
        window(189, 48, 88, 43);
        light(148, paper);
        counter(99, const Color(0xffab795c));
      case CampusSetting.chicken:
        const steel = Color(0xff92a8a0),
            darkSteel = Color(0xff526c65),
            honey = Color(0xffdca255);
        room(const Color(0xffd4dbcb), const Color(0xffb9a28a));
        for (var i = 0; i < 9; i++) {
          line(c, i * 37.0, 35, i * 37.0, 97, const Color(0xffc3cdbf), 1);
        }
        // Extractor hood, two fryer baskets and a slotted draining rack.
        box(c, 32, 34, 26, 12, 0, steel);
        fill(
            c,
            Path()
              ..moveTo(20, 44)
              ..lineTo(78, 44)
              ..lineTo(89, 55)
              ..lineTo(11, 55)
              ..close(),
            darkSteel);
        for (var i = 0; i < 2; i++) {
          final x = 10.0 + i * 42;
          box(c, x, 78, 42, 21, 2, steel);
          oval(c, x + 21, 80, 35, 9, darkSteel);
          box(c, x + 5, 74, 24, 9, 1, honey);
          for (var j = 0; j < 5; j++) {
            line(c, x + 7 + j * 4, 74, x + 7 + j * 4, 82, darkSteel, .8);
          }
          line(c, x + 27, 76, x + 37, 67, darkSteel, 2);
          box(c, x + 33, 65, 7, 3, 1, wood);
          for (var j = 0; j < 3; j++) {
            final phase = (t * .8 + j / 3) % 1;
            oval(c, x + 12 + j * 6, 75 - phase * 10, 2, 1.5,
                paper.withAlpha(((1 - phase) * 150).round()));
          }
        }
        box(c, 103, 82, 60, 14, 2, steel);
        for (var i = 0; i < 9; i++) {
          line(c, 107 + i * 6, 83, 107 + i * 6, 91, darkSteel, 1);
        }
        for (var i = 0; i < 5; i++) {
          oval(c, 112 + i * 9, 82 - i % 2 * 2, 9, 6, honey);
        }
        box(c, 191, 48, 83, 31, 2, darkSteel);
        for (var i = 0; i < 3; i++) {
          oval(c, 207 + i * 23, 62, 11, 8, honey);
          box(c, 201 + i * 23, 71, 12, 1, 0, paper);
        }
        for (var i = 0; i < 3; i++) {
          box(c, 221 + i * 10, 86, 6, 11, 2, i.isEven ? wood : honey);
          box(c, 222 + i * 10, 83, 4, 4, 1, paper);
        }
        light(179, paper);
        counter(100, const Color(0xff869b89));
      case CampusSetting.market:
        room(const Color(0xff61718a), const Color(0xffba9e86));
        for (var i = 0; i < 3; i++) {
          final x = 4.0 + i * 102;
          box(c, x + 3, 65, 85, 37, 1, wood);
          box(c, x + 6, 69, 79, 28, 0, const Color(0xff556061));
          for (var j = 0; j < 8; j++) {
            box(
                c,
                x + j * 11,
                56,
                11,
                16,
                2,
                j.isEven
                    ? [
                        const Color(0xffc96e60),
                        const Color(0xff66998e),
                        const Color(0xffe3b958)
                      ][i]
                    : paper);
          }
          for (var j = 0; j < 6; j++) {
            oval(c, x + 12 + j * 12, 95, 9, 7, const Color(0xffd68c50));
          }
          box(c, x, 98, 90, 8, 1, wood);
        }
        for (var i = 0; i < 13; i++) {
          dot(c, 8 + i * 24.0, 42 + math.sin(i * .45) * 3, 2.5, paper);
        }
      case CampusSetting.lake:
        room(const Color(0xfff3c6b0), const Color(0xffc3ac90), horizon: 117);
        dot(c, 234, 58, 12, const Color(0xffffdf9f));
        for (var i = 0; i < 12; i++) {
          oval(
              c, i * 28.0, 83, 54, 17 + (i % 3) * 5.0, const Color(0xff788f8c));
        }
        box(c, 0, 84, 300, 31, 0, const Color(0xff83b2b6));
        for (var i = 0; i < 20; i++) {
          final x = (i * 29.0 + t * 17) % 300;
          line(c, x, 89 + i % 5 * 5, x + 8, 89 + i % 5 * 5,
              paper.withAlpha(130), 1.2);
        }
        for (var i = 0; i < 9; i++) {
          box(c, i * 40.0, 106, 3, 15, 1, wood);
        }
        line(c, 0, 110, 300, 110, wood, 2);
      case CampusSetting.foodCart:
        room(const Color(0xffe6cdaf), const Color(0xffc5ad94), horizon: 91);
        for (var i = 0; i < 9; i++) {
          oval(
              c, i * 39.0, 72, 66, 18 + (i % 3) * 4.0, const Color(0xff90a397));
        }
        box(c, 0, 73, 300, 17, 0, const Color(0xff9bb9b7));
        for (var i = 0; i < 12; i++) {
          final x = (i * 29 + t * 9) % 300;
          line(c, x, 78 + i % 3 * 3, x + 9, 78 + i % 3 * 3,
              const Color(0xffc9d6c7), 1);
        }
        // Leave open pavement between carts so their frames and wheels read clearly.
        void cart(
            double x, double base, double scale, Color frame, Color canopy) {
          c.save();
          c.translate(x, base);
          c.scale(scale);
          oval(c, 41, 0, 100, 6, const Color(0x296d6755));
          for (final wheel in [14.0, 70.0]) {
            dot(c, wheel, -7, 8, _ink);
            dot(c, wheel, -7, 5.4, const Color(0xffcfcbc0));
            line(c, wheel - 4, -7, wheel + 4, -7, frame, 1);
            line(c, wheel, -11, wheel, -3, frame, 1);
            dot(c, wheel, -7, 1.8, _ink);
          }
          line(c, 77, -28, 86, -35, _ink, 2.5);
          line(c, 86, -35, 94, -35, wood, 3);
          box(c, 3, -34, 75, 22, 3, frame);
          box(c, 3, -33, 75, 3, 1, paper);
          box(c, 12, -30, 48, 13, 2, canopy);
          line(c, 9, -14, 74, -14, _ink, 1.3);
          box(c, 0, -38, 81, 4, 1, wood);
          for (final pole in [5.0, 73.0]) {
            line(c, pole, -38, pole, -67, wood, 2);
          }
          fill(
              c,
              Path()
                ..moveTo(-3, -61)
                ..lineTo(4, -70)
                ..lineTo(72, -70)
                ..lineTo(82, -61)
                ..close(),
              canopy);
          for (var i = 0; i < 8; i++) {
            box(c, -2 + i * 10, -62, 10, 4, 1, i.isEven ? canopy : paper);
          }
          box(c, 12, -43, 31, 5, 1, _ink);
          for (var i = 0; i < 4; i++) {
            final sx = 15 + i * 7.0;
            line(c, sx, -41, sx + 4, -48, wood, 1);
            oval(c, sx + 2, -45, 4, 3, const Color(0xffc9834d));
          }
          for (var i = 0; i < 2; i++) {
            box(c, 54 + i * 8, -47, 5, 9, 1, i == 0 ? paper : canopy);
            box(c, 55 + i * 8, -49, 3, 2, 1, wood);
          }
          for (var i = 0; i < 2; i++) {
            final phase = (t * .9 + i * .5) % 1;
            final sx = 23 + i * 11.0;
            final sy = -47 - phase * 9;
            outline(
                c,
                Path()
                  ..moveTo(sx, sy)
                  ..quadraticBezierTo(sx + 3, sy - 2, sx + 1, sy - 5),
                paper.withAlpha((165 * (1 - phase)).round()),
                1.2);
          }
          c.restore();
        }
        cart(11, 119, .94, const Color(0xff667f76), const Color(0xffc17f68));
        cart(219, 106, .77, const Color(0xff967453), const Color(0xff839784));
      case CampusSetting.lanterns:
        room(const Color(0xffdfc7a3), const Color(0xffb59179), horizon: 104);
        box(c, 0, 34, 300, 7, 0, const Color(0xff73524e));
        box(c, 0, 41, 300, 3, 0, const Color(0xffa77759));
        for (final x in [12.0, 105.0, 198.0, 288.0]) {
          box(c, x, 43, 4, 60, 0, const Color(0xffb38e70));
        }
        for (final x in [52.0, 243.0]) {
          dot(c, x, 73, 19, wood);
          dot(c, x, 73, 16, const Color(0xff62717c));
          c.save();
          c.clipPath(Path()
            ..addOval(Rect.fromCircle(center: Offset(x, 73), radius: 15.5)));
          if (x > 200) {
            dot(c, x + 5, 69, 6, const Color(0xffffdea0));
          }
          oval(c, x, 91, 40, 13, const Color(0xff434f55));
          line(c, x, 57, x, 89, wood, 1.7);
          c.restore();
        }
        box(c, 0, 98, 300, 5, 0, wood);
        for (final y in [117.0, 140.0]) {
          line(c, 0, y, 300, y, const Color(0xffb08c75), 1);
        }
        for (final x in [6.0, 232.0]) {
          box(c, x, 96, 59, 3, 1, wood);
          line(c, x + 4, 99, x + 3, 109, wood, 2);
          line(c, x + 55, 99, x + 56, 109, wood, 2);
          oval(c, x + 24, 94, 21, 4, paper);
          for (var i = 0; i < 3; i++) {
            oval(c, x + 18 + i * 5, 92, 6, 4, const Color(0xffbd884d));
          }
        }
        // Thin riddle strips move with each lantern, suspended from the bottom cap.
        for (final (x, drop, r, tone) in [
          (24.0, 11.0, 8.0, const Color(0xffbd6150)),
          (86.0, 17.0, 11.0, const Color(0xffd49354)),
          (150.0, 22.0, 15.0, const Color(0xffb95346)),
          (212.0, 12.0, 9.0, const Color(0xffc87f53)),
          (275.0, 18.0, 11.0, const Color(0xffbd6150))
        ]) {
          c.save();
          c.translate(x, 41);
          c.rotate(.023 * math.sin(t * 6 + x * .1));
          line(c, 0, 0, 0, drop, _ink, 1);
          oval(c, 0, drop + r, r * 2.3, r * 2, tone);
          oval(c, 0, drop + r, r * 1.4, r * 1.88, const Color(0x44ffbb6b));
          oval(c, 0, drop + r, r * .56, r * 1.85, const Color(0x55ffd38a));
          for (final y in [drop, drop + 2 * r]) {
            box(c, -r * .52, y - 1, r * 1.04, 2, 1, wood);
          }
          final y = drop + r * 2 + 4;
          line(c, 0, y - 3, 0, y + 1, wood, .9);
          fill(
              c,
              Path()
                ..moveTo(-3.5, y)
                ..lineTo(3.5, y)
                ..lineTo(3.5, y + 12)
                ..lineTo(-3.5, y + 14)
                ..close(),
              paper);
          final writing = TextPainter(
              text: const TextSpan(
                  text: '谜',
                  style: TextStyle(
                      fontFamily: 'CampusTitle',
                      height: 1,
                      fontSize: 6,
                      color: Color(0xff864e41))),
              textDirection: TextDirection.ltr)
            ..layout();
          writing.paint(c, Offset(-writing.width / 2, y + 2));
          writing.dispose();
          c.restore();
        }
      case CampusSetting.garden:
        // 校园花园：草坪 + 左侧水榭倒影 + 沿径花坛；中央 120–190 留出浇水站位。
        room(const Color(0xffcfe3e6), const Color(0xffa9c492), horizon: 104);
        // 左侧水面与临水木栈道。
        box(c, 0, 108, 64, 32, 0, const Color(0xff9fc9cf));
        for (var i = 0; i < 5; i++) {
          line(c, 6, 114 + i * 5.0, 58, 112 + i * 5.0,
              const Color(0xffcfe6e6), .8);
        }
        box(c, 0, 106, 68, 5, 0, wood);
        for (var i = 0; i < 6; i++) {
          line(c, 6 + i * 12.0, 106, 6 + i * 12.0, 111, wood, 1);
        }
        // 水边芦苇。
        for (final rx in [6.0, 16.0, 28.0, 40.0, 52.0]) {
          line(c, rx, 112, rx + 2, 98, const Color(0xff547b59), 1.2);
          oval(c, rx + 2, 97, 5, 3, const Color(0xff72915d));
        }
        // 背景成排行道树：树干落在绿篱线上，带接触阴影与支撑杆。
        for (final x in [104.0, 176.0, 252.0]) {
          oval(c, x, 104, 26, 5, const Color(0xff7d9a72));
          box(c, x - 2, 66, 5, 38, 1, wood);
          line(c, x - 7, 74, x, 66, wood, 1.4);
          line(c, x + 7, 74, x, 66, wood, 1.4);
          oval(c, x, 56, 34, 26, const Color(0xff668977));
          oval(c, x - 8, 50, 26, 18, const Color(0xff82a389));
          oval(c, x + 7, 52, 24, 17, const Color(0xff9cb597));
        }
        // 低矮绿篱横贯背景。
        oval(c, 150, 102, 300, 12, const Color(0xff8bae7f));
        // 沿径花坛（中央留出浇水站位）。
        for (final (left, n) in [(74.0, 5), (196.0, 8)]) {
          final soilW = left < 100 ? 44.0 : 80.0;
          oval(c, left + soilW / 2, 129, soilW, 11, const Color(0xff9b9878));
          oval(c, left + soilW / 2, 127, soilW - 4, 8,
              const Color(0xff796f51));
          for (var j = 0; j < n; j++) {
            final x = left + 4 + j * 10;
            final y = 126.0 + (j % 3);
            line(c, x, y, x + beat * .6, y - 8, const Color(0xff547b59), 1.2);
            oval(c, x - 2, y - 4, 6, 3, const Color(0xff72915d));
            oval(c, x + 2, y - 7, 7, 4, const Color(0xff547b59));
            if (j % 3 != 0) {
              dot(c, x + beat * .6, y - 9, 2.3,
                  j.isEven ? const Color(0xffdfb36d) : const Color(0xffc69083));
            }
          }
        }
      case CampusSetting.hackathon:
      case CampusSetting.lab:
        final hack = location == CampusSetting.hackathon;
        room(hack ? const Color(0xff394459) : const Color(0xffd7e1dc),
            hack ? const Color(0xff7c8590) : const Color(0xffa4b7ad));
        for (final x in [9.0, 105.0, 203.0]) {
          box(c, x, 51, 82, 40, 3, ink);
          box(c, x + 3, 54, 76, 33, 1,
              hack ? const Color(0xff24334c) : const Color(0xffbad6cb));
          if (hack) {
            for (var row = 0; row < 5; row++) {
              box(
                  c,
                  x + 8 + row % 2 * 5,
                  59 + row * 5.0,
                  13.0 + (row * 11 + t * 30) % 47,
                  2,
                  1,
                  row.isEven
                      ? const Color(0xff92d9c7)
                      : const Color(0xffffc77e));
            }
          } else {
            for (var j = 0; j < 8; j++) {
              line(
                  c,
                  x + 6 + j * 8,
                  72 + math.sin(j + t * 8) * 7,
                  x + 14 + j * 8,
                  72 + math.sin(j + 1 + t * 8) * 7,
                  const Color(0xff46796c),
                  1.6);
            }
          }
          box(c, x + 37, 91, 7, 6, 1, ink);
          box(c, x + 26, 96, 30, 2, 1, ink);
        }
        // A benchtop controller and patch leads sit in front of the monitors.
        box(c, 14, 91, 23, 8, 1, ink);
        box(c, 16, 93, 11, 4, 1, paper);
        for (var i = 0; i < 3; i++) {
          dot(c, 30 + i * 2, 95, 1, const Color(0xffbca070));
        }
        outline(
            c,
            Path()
              ..moveTo(38, 96)
              ..quadraticBezierTo(46, 101, 54, 96)
              ..lineTo(61, 94),
            wood,
            1.1);
        counter(101, hack ? const Color(0xff6a626c) : const Color(0xff94ab9e));
      case CampusSetting.badmintonHall:
        room(const Color(0xffdce3d9),const Color(0xff8aa69c),horizon:90);
        window(10,42,280,37);
        for(final y in [102.0,149.0]){line(c,24,y,275,y,paper,1.4);}
        for(final x in [24.0,65.0,234.0,275.0]){line(c,x,102,x,149,paper,1);}
        line(c,148,88,148,145,ink,2);
        for(var i=0;i<7;i++){line(c,148+i*3,89-i*.8,148+i*3,100-i*.8,ink,.6);}
        for(var i=0;i<3;i++){line(c,148,89+i*4,166,84+i*4,ink,.7);}
      case CampusSetting.teachingLab:
        room(const Color(0xffe0e7e4),const Color(0xffc0c8bd));
        window(12,42,115,43);window(138,42,139,43);
        counter(97,const Color(0xff83a49d));
        for(final x in [22.0,62.0,241.0,267.0]){
          box(c,x,65,8,30,1,paper);box(c,x-1,81,10,11,1,const Color(0xffafcbce));
        }
      case CampusSetting.lecture:
      case CampusSetting.computerClass:
      case CampusSetting.hybridForum:
      case CampusSetting.mediaClass:
      case CampusSetting.screeningRoom:
        _teachingRoom(c, location, t);
      case CampusSetting.cafe:
        room(const Color(0xffccd6c3), const Color(0xffbea389));
        window(16, 45, 84, 47);
        box(c, 205, 68, 40, 30, 3, const Color(0xff58746b));
        box(c, 209, 72, 32, 6, 1, paper);
        line(c, 222, 79, 222, 85, ink, 2);
        box(c, 215, 88, 13, 7, 2, paper);
        box(c, 209, 95, 31, 2, 1, ink);
        box(c, 251, 83, 16, 15, 2, wood);
        oval(c, 259, 78, 14, 13, const Color(0xffa78568));
        light(134, paper);
        counter(99, wood);
        for (var i = 0; i < 3; i++) {
          box(c, 123 + i * 15, 88, 9, 8, 2, paper);
        }
      case CampusSetting.laundry:
        room(const Color(0xffbad4d8), const Color(0xffd7d9c7));
        // Three machines stand on the back wall. The one serving the action is
        // drawn further down by the choreography, so an empty bay is kept here.
        for (var i = 0; i < 3; i++) {
          final x = 11.0 + i * 72;
          box(c, x, 56, 57, 50, 4, paper);
          box(c, x + 5, 60, 44, 5, 1, ink);
          dot(c, x + 29, 84, 15, ink);
          dot(c, x + 29, 84, 11, const Color(0xff83aab8));
          // Every drum turns while its cycle runs and stops on its own.
          final stopped = t > .30 + i * .06;
          c.save();
          c.translate(x + 29, 84);
          c.rotate(stopped ? i * .8 : t * 9 + i);
          oval(c, 0, 4, 16, 6, const Color(0xffd8e8d1));
          oval(c, 0, -2, 9, 4, const Color(0xffc6dfd2));
          c.restore();
          if (stopped) dot(c, x + 29, 84, 3, const Color(0xffd8e8d1));
        }
        // A folding ledge and a laundry basket sit on the right of the floor.
        box(c, 236, 96, 56, 3, 1, wood);
        for (final x in [239.0, 289.0]) {
          line(c, x, 99, x, 118, wood, 2);
        }
        for (var i = 0; i < 3; i++) {
          oval(c, 246 + i * 12, 89 - i * 2, 22, 7, paper);
          oval(c, 246 + i * 12, 88 - i * 2, 18, 5, const Color(0xffdceae0));
        }
      case CampusSetting.arcade:
        room(const Color(0xff42405d), const Color(0xff847692));
        for (var i = 0; i < 5; i++) {
          final x = 12 + i * 59.0;
          box(c, x, 51, 43, 57, 4, ink);
          box(c, x + 3, 55, 37, 7, 1, const Color(0xffbc859c));
          box(c, x + 6, 65, 31, 22, 2, const Color(0xff7eabb2));
          dot(c, x + 11 + (i * 4 + t * 25) % 19, 77, 2, paper);
          box(c, x + 3, 91, 37, 5, 1, const Color(0xff9c96b3));
        }
      case CampusSetting.haunted:
        room(const Color(0xff3e384e), const Color(0xff766376));
        for (var i = 0; i < 3; i++) {
          final x = 20 + i * 104.0;
          box(c, x, 47, 52, 64, 21, ink);
          box(c, x + 5, 54, 42, 58, 18, const Color(0xff2e293a));
          dot(c, x + 23, 79 + beat, 2.2, paper);
          dot(c, x + 30, 79 + beat, 2.2, paper);
        }
        for (final x in [13.0, 277.0]) {
          oval(c, x, 103, 21, 16, const Color(0xffdb8751));
          glyph(c, Icons.sentiment_satisfied, x, 103, 15, ink);
        }
      case CampusSetting.dining:
        // 食堂大厅：白墙 + 绿色瓷砖取餐背景 + 挂式菜单屏；前景中央留给就餐者与餐盘。
        room(const Color(0xfff1ece2), const Color(0xffd8d2c4), horizon: 104);
        box(c, 0, 56, 300, 44, 0, const Color(0xff79a88f));
        for (var gx = 12.0; gx < 300; gx += 12) {
          line(c, gx, 56, gx, 100, const Color(0xffcfe0d2), .7);
        }
        for (final gy in [66.0, 76.0, 86.0, 96.0]) {
          line(c, 0, gy, 300, gy, const Color(0xffcfe0d2), .7);
        }
        // 两块挂式菜单屏。
        for (final mx in [36.0, 218.0]) {
          box(c, mx, 42, 46, 22, 2, ink);
          box(c, mx + 3, 45, 40, 16, 1, paper);
          line(c, mx + 6, 49, mx + 38, 49, const Color(0xff79a88f), 1.2);
          line(c, mx + 6, 53, mx + 30, 53, const Color(0xffc1a06b), 1.2);
          line(c, mx + 6, 57, mx + 34, 57, const Color(0xff9c7a5f), 1.2);
        }
        light(145, paper);
        counter(98, const Color(0xff9c7a5f));
        // 餐盘点落在柜台台面上，带投影。
        for (var i = 0; i < 6; i++) {
          final px = 34 + i * 47.0;
          oval(c, px, 100, 20, 4, const Color(0xff8a6a50));
          oval(c, px, 97, 18, 5, paper);
          oval(c, px, 96, 11, 3, const Color(0xffcf9660));
        }
        // 两侧餐椅靠背，中央不挡人物。
        for (final cx in [10.0, 276.0]) {
          box(c, cx, 112, 14, 22, 2, const Color(0xffb9d3d6));
          box(c, cx + 2, 115, 10, 5, 1, paper);
          line(c, cx + 3, 134, cx + 3, 140, wood, 1.6);
          line(c, cx + 11, 134, cx + 11, 140, wood, 1.6);
        }
        if (id.startsWith('dining:')) {
          final (symbol, accent) = switch (id) {
            'dining:salad' => (Icons.eco_rounded, const Color(0xff4f805a)),
            'dining:noodles' => (
                Icons.ramen_dining_rounded,
                const Color(0xff9e6941)
              ),
            'dining:sandwich' => (
                Icons.bakery_dining_outlined,
                const Color(0xffad844b)
              ),
            'dining:steak' => (
                Icons.outdoor_grill_rounded,
                const Color(0xff875449)
              ),
            _ => (Icons.dinner_dining_rounded, const Color(0xffa55241))
          };
          box(c, 99, 46, 102, 26, 2, accent);
          box(c, 102, 49, 96, 20, 1, const Color(0xffffeed1));
          glyph(c, symbol, 150, 59, 17, accent);
          for (final xx in [113.0, 176.0]) {
            line(c, xx, 60, xx + 10, 60, accent, 1.5);
          }
        }
      case CampusSetting.dorm:
        // 宿舍单间：左侧衣柜 + 窗下床铺 + 右侧书桌椅；中央留出站立通话站位。
        room(const Color(0xffe9e6dd), const Color(0xffa9a79e), horizon: 108);
        window(111, 46, 74, 44);
        box(c, 114, 46, 68, 5, 1, const Color(0xffc9c2b2));
        // 左侧衣柜。
        box(c, 8, 56, 40, 52, 2, const Color(0xffa97c55));
        line(c, 28, 58, 28, 106, const Color(0xff8a6246), 1.2);
        dot(c, 24, 82, 1.6, ink);
        box(c, 6, 106, 44, 3, 1, const Color(0xff7d5a41));
        // 窗下床铺：床架 + 床垫 + 枕头，床腿落到地毯。
        box(c, 54, 88, 62, 16, 2, wood);
        box(c, 54, 84, 62, 8, 2, paper);
        oval(c, 63, 86, 16, 6, const Color(0xffe8e2d2));
        line(c, 58, 104, 58, 108, wood, 1.6);
        line(c, 112, 104, 112, 108, wood, 1.6);
        // 右侧书桌与座椅。
        box(c, 214, 80, 72, 7, 2, wood);
        line(c, 218, 87, 218, 108, wood, 1.6);
        line(c, 282, 87, 282, 108, wood, 1.6);
        box(c, 228, 78, 5, 16, 2, const Color(0xff8f9aa0));
        box(c, 226, 92, 22, 5, 2, const Color(0xffd98a3d));
        line(c, 230, 97, 230, 108, const Color(0xff8f9aa0), 1.4);
        line(c, 244, 97, 244, 108, const Color(0xff8f9aa0), 1.4);
        // 地毯铺在床与书桌之间，接地。
        oval(c, 150, 135, 104, 10, const Color(0xffc9c4b6));
        // 书桌台灯与一摞书。
        line(c, 268, 80, 268, 66, ink, 1.6);
        box(c, 262, 62, 13, 6, 2, ink);
        dot(c, 268, 69, 2, const Color(0xffffe7a3));
        box(c, 218, 76, 18, 3, 1, const Color(0xff83a299));
        box(c, 220, 73, 15, 3, 1, const Color(0xffbd8d84));
        // 墙上小相框。
        box(c, 190, 54, 18, 24, 1, wood);
        box(c, 192, 56, 14, 20, 1, paper);
        line(c, 195, 62, 203, 62, const Color(0xff82a389), 1);
        line(c, 195, 67, 201, 67, const Color(0xffd3aa69), 1);
      case CampusSetting.clubroom:
        room(const Color(0xffd8cddf), const Color(0xffae9e93));
        // The showcase runs against the board wall of the club's own room, so
        // the space keeps its notice board instead of turning into a lecture hall.
        box(c, 17, 45, 90, 43, 2, wood);
        box(c, 20, 48, 84, 37, 1, const Color(0xffceab83));
        for (var i = 0; i < 4; i++) {
          box(c, 24 + i * 18, 52 + i % 2 * 6, 15, 20, 1,
              i.isEven ? paper : const Color(0xffa4cbc2));
        }
        if (source == 'clubShowcase') {
          // The club's own room sets out the run-of-show card on the board.
          box(c, 96, 50, 34, 21, 1, paper);
          line(c, 100, 55, 126, 55, const Color(0xff7c998f), 1.1);
          line(c, 100, 59, 122, 59, const Color(0xffc1a06b), 1.1);
          line(c, 100, 63, 124, 63, const Color(0xffa4cbc2), 1.1);
          box(c, 138, 44, 38, 3, 1, const Color(0xffb7b0a2));
        }
        window(182, 46, 43, 47);
        // Folding tables and clipboards wait by the door for the shape-up.
        for (final x in [234.0, 264.0]) {
          box(c, x - 3, 66, 5, 40, 1, const Color(0xff8f8a80));
          box(c, x - 9, 62, 24, 5, 1, const Color(0xffb7b0a2));
        }
        box(c, 240, 90, 22, 5, 1, paper);
        oval(c, 151, 96, 100, 13, const Color(0xff7c998f));
        for (var i = 0; i < 4; i++) {
          box(c, 120 + i * 14, 91 + i % 2 * 3, 9, 6, 1, paper);
        }
        if (source == 'clubShowcase') {
          // The club's sheet stand faces the seats, with the run-of-show card on it.
          box(c, 124, 78, 46, 14, 2, ink);
          box(c, 127, 81, 40, 9, 1, paper);
          line(c, 131, 84, 162, 84, const Color(0xff7c998f), 1.2);
          line(c, 131, 87, 155, 87, const Color(0xffc1a06b), 1.2);
          line(c, 147, 92, 147, 104, ink, 1.6);
          line(c, 140, 104, 154, 104, ink, 1.6);
        }
      case CampusSetting.pool:
        room(const Color(0xffb7dfdf), const Color(0xff78b8c5), horizon: 79);
        for (final y in [84.0, 108.0, 131.0]) {
          line(c, 0, y, 300, y, const Color(0xffc4e1db), 1.3);
          for (var i = 0; i < 18; i++) {
            box(c, i * 17.0, y - 1, 6, 2, .8,
                i.isEven ? const Color(0xff578b9c) : paper);
          }
        }
        final edge = campusFloorFor(location).edge;
        box(c, 0, edge, 300, 162 - edge, 0, const Color(0xffc7c3b4));
        line(c, 0, edge, 300, edge, paper, 2);
        for (var i = 0; i < 13; i++) {
          line(c, i * 25.0, edge + 1, i * 25.0, 162, const Color(0xffaba99e),
              .7);
        }
    }
  }
}
