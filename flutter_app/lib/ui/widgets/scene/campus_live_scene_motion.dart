import 'dart:math' as math;

import 'package:flutter/animation.dart' show Curves;

import '../../../domain/engine/campus_portrait_reactions.dart' show CampusFaceBeat;
import '../campus_sprite_expression.dart' show CampusSpriteExpression;
import 'campus_actor_placement.dart' show campusEntranceEnd;
import 'campus_actor_rig.dart' show campusActorTravelStride;
import 'campus_event_playback_timing.dart' show campusSceneResultStart;
import 'campus_scene_cue_timing.dart' show CampusSceneCueTiming;
import 'campus_scene_spec.dart' show CampusScenePlayback, CampusSceneSpec;
import 'campus_walk_motion.dart';

// Sample real elapsed seconds. Once started, a cue finishes even if the
// expression changes; scene progress looping does not restart this timer.
class CampusActorCueTrack {
  double _until = -1;
  double _last = -1;
  String? _cue;

  double get startedAt => _until - CampusSceneCueTiming.duration;

  (String, double)? sample(
      double seconds, String? candidate, double first, bool canStart) {
    if (seconds < _last) {
      _until = -1;
      _cue = null;
    }
    _last = seconds;
    if (_cue != null && seconds < _until) {
      final age = seconds - (_until - CampusSceneCueTiming.duration);
      return (_cue!, age);
    }
    _cue = null;
    if (candidate == null || !canStart || seconds < first ||
        seconds < _until +
            CampusSceneCueTiming.period - CampusSceneCueTiming.duration) {
      return null;
    }
    _cue = candidate;
    _until = seconds + CampusSceneCueTiming.duration;
    return (candidate, 0);
  }
}

/// Pavilion extras keep room between them even at the center of the path.
({double x, bool right, double stride})? campusPavilionWalkPose(
  double seconds, int slot, {double speed = 1, int castCount = 3}
) {
  const route = CampusTravelLoop.pavilion;
  final margin = (route.distance - 300) / 2;
  final period = route.period(0);
  const startOffset = 1.25;
  final phase = route.phase(seconds + startOffset, slot, 0,
      speed: speed, paired: castCount > 1);
  if (phase < 0 || phase >= 1) return null;
  return campusWalkingRoutePose(
    phase * period,
    period: period,
    route: CampusWalkingRoute.offscreenWrap,
    from: -margin, to: 300 + margin, spriteScale: .8, paceVariation: route.pace,
    gaitSlot: slot,
  );
}

double campusLiveScenePose(CampusScenePlayback mode, double? phase) {
  if (phase == null) return (campusEntranceEnd + campusSceneResultStart) / 2;
  final t = phase % 1;
  final progress = mode == CampusScenePlayback.pingPong
      ? .5 - .5 * math.cos(t * 2 * math.pi) : t;
  const actionStart = campusEntranceEnd + .01;
  const actionEnd = campusSceneResultStart - .01;
  return actionStart + (actionEnd - actionStart) * progress;
}

/// Scripted one-way actions play once, then hold with the ambient clock alive.
double campusLiveForwardProgress(CampusSceneSpec spec, double seconds) {
  final primarySeconds = spec.primaryMotionMilliseconds / 1000;
  final duration = spec.motionMilliseconds == null
      ? math.max(.8, primarySeconds - .4)
      : primarySeconds;
  return (seconds / duration).clamp(0.0, 1.0);
}

({double x, bool paused, double stride, double cameraLift, bool shutter})
    campusPhotographyWorkshopWalk(double seconds,
        {required bool guide, bool paired = true, double speed = 1}) {
  const route = CampusTravelLoop.photography;
  final phase = math.max(0, route.phase(seconds, !guide && paired ? 1 : 0,
      0, paired: paired, speed: speed)) * route.period(0) * campusWalkPace;
  final first = guide ? 152.0 : 104.0;
  final second = guide ? 224.0 : 181.0;
  double ease(double t) => t * t * (3 - 2 * t);
  ({double x, bool paused, double stride, double cameraLift, bool shutter})
      walk(double from, double to, double start, double end) {
    final p = ((phase - start) / (end - start)).clamp(0.0, 1.0);
    final travelled = (to - from) * ease(p);
    return (x: from + travelled, paused: false,
      stride: campusActorTravelStride(travelled, .85) * (4 * p * (1 - p)),
      cameraLift: 0, shutter: false);
  }

  ({double x, bool paused, double stride, double cameraLift, bool shutter})
      photo(double x, double start, double end) {
    final u = (phase - start) / (end - start);
    final lift = ease((u / .28).clamp(0.0, 1.0)) *
        ease(((1 - u) / .32).clamp(0.0, 1.0));
    return (x: x, paused: true, stride: 0, cameraLift: lift,
      shutter: u >= .48 && u < .64);
  }

  if (phase < 3.45) return walk(-32, first, 0, 3.45);
  if (phase < 4.58) return photo(first, 3.45, 4.58);
  if (phase < 5.92) return walk(first, second, 4.58, 5.92);
  if (phase < 7.02) return photo(second, 5.92, 7.02);
  return walk(second, 332, 7.02, 9.0);
}

CampusSpriteExpression campusCompanionResultFace(CampusFaceBeat beat, int flavor) =>
    switch (beat) {
      CampusFaceBeat.miss => flavor.isEven
          ? CampusSpriteExpression.sad : CampusSpriteExpression.surprise,
      CampusFaceBeat.nearMiss => flavor.isEven
          ? CampusSpriteExpression.calm : CampusSpriteExpression.surprise,
      CampusFaceBeat.success => flavor.isEven
          ? CampusSpriteExpression.smile : CampusSpriteExpression.grin,
      CampusFaceBeat.arrival => CampusSpriteExpression.calm,
    };

// The ground under the runners and the lane markings share one curve.
double campusTrackLaneY(double x, double lane) {
  final bend = 1 - (x / 184).clamp(0.0, 1.0);
  return 111 + 20 * bend * bend + lane * (10 - 3 * bend);
}

/// The discontinuity is off the visible lane, so the next lap never rewinds.
double campusSportLaneX(double phase, {required bool right,
    double left = 0, double rightEdge = 300, double margin = 29}) {
  final distance = campusOneWayTravelProgress(phase % 1);
  final low = left - margin;
  final high = rightEdge + margin;
  return right ? low + (high - low) * distance : high - (high - low) * distance;
}

/// Follow one lane from outside the frame to outside the other end.
double campusSwimLaneX(double elapsed,
    {required double period, required bool right, bool companion = false,
    double speed = 1, int? castCount}) {
  const route = CampusTravelLoop.swimming;
  final margin = (route.distance - 300) / 2;
  final phase = castCount == null
      ? campusOneWayFormationPhase(elapsed * speed, companion ? 1 : 0,
          distance: route.distance, period: period,
          minPixelSpacing: route.spacing, speed: speed)
      : route.phase(elapsed, companion ? 1 : 0, period,
          speed: speed, paired: castCount > 1);
  if (castCount != null && (phase < 0 || phase >= 1)) {
    return right ? -margin : 300 + margin;
  }
  return campusSportLaneX(math.max(0.0, phase), right: right, margin: margin);
}

typedef CampusClassroomCue = ({bool professor, String mark, double opacity});

CampusClassroomCue? campusClassroomCue(double seconds, int seed) {
  if (seconds < 0) return null;
  const beat = CampusSceneCueTiming.period;
  final turn = (seconds / beat).floor();
  final hash = ((seed * 521 + turn * 227) ^ (turn * 2081)) & 0x7fffffff;
  final professor = hash % 7 < 4;
  final mark = switch ((hash ~/ 7) % 5) {
    0 || 1 => '…',
    2 => '?',
    3 => '!',
    _ => null,
  };
  final opacity = CampusSceneCueTiming.opacity(
      seconds % beat - (.30 + (hash % 13) * .045));
  if (opacity == 0 || mark == null) return null;
  return (professor: professor, mark: mark, opacity: opacity);
}

({double x, double doorOpen, bool walking, double playerX, bool chasing})
    campusRainDoorBlocking(double progress, {bool discussionRoom = false}) {
  double band(double from, double to) =>
      ((progress - from) / (to - from)).clamp(0.0, 1.0);
  final approaching = Curves.easeInOut.transform(band(.10, .35));
  final crossing = band(.35, .63);
  final leaving = Curves.easeIn.transform(band(.63, .96));
  final chase = Curves.easeOutCubic.transform(band(.39, .83));
  return (
    x: discussionRoom
        ? 129 + 28 * approaching + 51 * crossing + 108 * leaving
        : 113 + 51 * approaching + 54 * crossing + 100 * leaving,
    doorOpen: Curves.easeOut.transform(band(.27, .43)) *
        (1 - Curves.easeIn.transform(band(.64, .76))),
    walking: progress > .10 && progress < .96,
    playerX: discussionRoom ? 69 + 46 * chase : 85 + 56 * chase,
    chasing: progress > .39 && progress < .83,
  );
}
