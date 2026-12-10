import 'dart:math' as math;

import 'package:flutter/animation.dart';

import 'campus_scene_spec.dart';

const campusEntranceEnd = .29;

/// Whether scenery owns the actor's exact mark or ambient movement may
/// steer their body. Offscreen travel and furniture contact use fixed marks.
enum CampusActorBlocking { adaptive, fixedMark }

/// Intentional scales for shared blocking. Bespoke frame-matched art can still
/// supply a measured scale rather than silently changing its composition.
enum CampusActorDepth {
  near(1),
  mid(.86),
  far(.75),
  crowd(.68);

  const CampusActorDepth(this.scale);
  final double scale;
}

// Bounds describe foot centres in the 300-unit design viewport. They include
// clearance for the shoes and shadow, measured from the painted floor edge.
enum CampusFloor {
  plaza(114, 125, 152),
  courtyard(108, 125, 151),
  track(103, 120, 149),
  promenade(122, 137, 153),
  lakeside(117, 129, 151),
  aisle(124, 132, 150),
  stage(113, 123, 149),
  poolDeck(132, 141, 153);

  const CampusFloor(this.edge, this.back, this.front);
  final double edge, back, front;

  Offset frontRow(double x) => Offset(x, front);
  Offset backRow(double x) => Offset(x, back);

  Offset place(Offset mark, {required bool seated, required bool companion}) {
    final depth = ((mark.dy - 115) / 34).clamp(0.0, 1.0);
    // A seated pair approaches from its respective side of the table.
    final x = seated
        ? (companion ? mark.dx.clamp(198.0, 277.0) : mark.dx.clamp(22.0, 101.0))
        : mark.dx.clamp(
            this == courtyard ? 64.0 : 22.0, this == courtyard ? 225.0 : 278.0);
    return Offset(x, back + (front - back) * depth);
  }
}

CampusFloor campusFloorFor(CampusSetting setting) => switch (setting) {
      CampusSetting.bayBikePath ||
      CampusSetting.bayBalcony ||
      CampusSetting.overpassSunset ||
      CampusSetting.shanghai ||
      CampusSetting.hangzhou =>
        CampusFloor.promenade,
      CampusSetting.lake => CampusFloor.lakeside,
      CampusSetting.pool => CampusFloor.poolDeck,
      CampusSetting.coveredWalk ||
      CampusSetting.catLane ||
      CampusSetting.treeAvenue ||
      CampusSetting.sportsLawn ||
      CampusSetting.campusGate ||
      CampusSetting.roofGarden ||
      CampusSetting.courtyard =>
        CampusFloor.courtyard,
      CampusSetting.track => CampusFloor.track,
      CampusSetting.nyuQiantan ||
      CampusSetting.xjtluCentral ||
      CampusSetting.wuhanCherryLane ||
      CampusSetting.fieldwork ||
      CampusSetting.garden ||
      CampusSetting.academicFront ||
      CampusSetting.academicWaterCourt ||
      CampusSetting.railStation ||
      CampusSetting.airportTerminal ||
      CampusSetting.redLightCrossing =>
        CampusFloor.plaza,
      CampusSetting.theatre ||
      CampusSetting.gallery ||
      CampusSetting.lecture =>
        CampusFloor.stage,
      CampusSetting.rainyDorm ||
      CampusSetting.dormGaming ||
      CampusSetting.groupGaming ||
      CampusSetting.dormLounge ||
      CampusSetting.stadiumStand ||
      CampusSetting.deliveryLocker ||
      CampusSetting.parcelDesk ||
      CampusSetting.tieredCinema ||
      CampusSetting.quietCarrels ||
      CampusSetting.avLounge ||
      CampusSetting.facultyMapOffice ||
      CampusSetting.bayBistro ||
      CampusSetting.bayRoundRoom ||
      CampusSetting.projectionStudio ||
      CampusSetting.teachingLab ||
      CampusSetting.biologyLab ||
      CampusSetting.physicsLab ||
      CampusSetting.materialsLab ||
      CampusSetting.badmintonHall ||
      CampusSetting.computerClass ||
      CampusSetting.hybridForum ||
      CampusSetting.mediaClass ||
      CampusSetting.screeningRoom ||
      CampusSetting.tieredHall ||
      CampusSetting.seminarRoom ||
      CampusSetting.facultyOffice ||
      CampusSetting.cubicles ||
      CampusSetting.atrium ||
      CampusSetting.readingWindows ||
      CampusSetting.teamStudy ||
      CampusSetting.digitalHub ||
      CampusSetting.printCorner ||
      CampusSetting.mediaBooth ||
      CampusSetting.posterHall ||
      CampusSetting.innovationStudio ||
      CampusSetting.backstage ||
      CampusSetting.readingSteps ||
      CampusSetting.teaRoom ||
      CampusSetting.library ||
      CampusSetting.pizzeria ||
      CampusSetting.chicken ||
      CampusSetting.market ||
      CampusSetting.foodCart ||
      CampusSetting.lab ||
      CampusSetting.hackathon ||
      CampusSetting.cafe ||
      CampusSetting.laundry ||
      CampusSetting.arcade ||
      CampusSetting.lanterns ||
      CampusSetting.haunted ||
      CampusSetting.dining ||
      CampusSetting.trayReturn ||
      CampusSetting.convenienceStore ||
      CampusSetting.dorm ||
      CampusSetting.corporateOffice ||
      CampusSetting.kitchen ||
      CampusSetting.workshop ||
      CampusSetting.pianoRoom ||
      CampusSetting.clubroom =>
        CampusFloor.aisle,
    };

// Keep one route for the entire playback. A shuffled bag varies consecutive
// events without using the simulation's RNG or changing their outcomes.
enum CampusEntrance {
  leftTogether,
  rightTogether,
  meetAcross,
  waitForFriend,
  joinFriend,
  fromBack,
  turnIn;

  double get walkDirection => switch (this) {
        rightTogether || joinFriend || turnIn => -1,
        leftTogether || meetAcross || waitForFriend || fromBack => 1,
      };

  Offset position(double time,
      {required Offset target, required bool companion}) {
    if (time >= campusEntranceEnd) return target;
    final stagger = companion &&
            (this == leftTogether || this == rightTogether || this == fromBack)
        ? .045
        : 0.0;
    final u = Curves.easeInOut.transform(
        ((time - stagger) / (campusEntranceEnd - stagger)).clamp(0.0, 1.0));
    // Start marks are inside the clipped 300 x 128 stage, including the avatar's width.
    final start = switch (this) {
      leftTogether => Offset(companion ? 22 : 57, companion ? 127 : 141),
      rightTogether => Offset(companion ? 277 : 243, companion ? 131 : 142),
      meetAcross => Offset(companion ? 273 : 27, target.dy),
      waitForFriend => companion ? const Offset(274, 127) : target,
      joinFriend => companion ? target : const Offset(28, 147),
      fromBack => Offset(companion ? 182 : 131, companion ? 117 : 121),
      turnIn => Offset(companion ? 249 : 206, companion ? 145 : 124),
    };
    if (start == target) return target;
    final bend = switch (this) {
      turnIn => Offset(companion ? 16 : 27, -7),
      fromBack => Offset(companion ? 9 : -12, -3),
      leftTogether ||
      rightTogether ||
      meetAcross ||
      waitForFriend ||
      joinFriend =>
        Offset(0, companion ? -2 : 2),
    };
    return Offset.lerp(start, target, u)! + bend * math.sin(math.pi * u);
  }

  Offset footPosition(double time,
      {required Offset target,
      required bool companion,
      required CampusFloor floor,
      required bool seated}) {
    final path = position(time, target: target, companion: companion);
    // A sightseeing stop calls for a few steps along the rail. Preserve the
    // chosen entrance direction without sending either visitor across the whole shot.
    final shore =
        floor == CampusFloor.promenade || floor == CampusFloor.lakeside;
    final mark =
        shore ? Offset(target.dx + (path.dx - target.dx) * .30, path.dy) : path;
    return floor.place(mark, seated: seated, companion: companion);
  }
}

final _motionRandom = math.Random();
final _entrances = <CampusEntrance>[];
CampusEntrance? _lastEntrance;
CampusEntrance nextCampusEntrance() {
  if (_entrances.isEmpty) {
    _entrances.addAll(CampusEntrance.values.toList()..shuffle(_motionRandom));
    if (_entrances.last == _lastEntrance) {
      _entrances.insert(0, _entrances.removeLast());
    }
  }
  return _lastEntrance = _entrances.removeLast();
}
