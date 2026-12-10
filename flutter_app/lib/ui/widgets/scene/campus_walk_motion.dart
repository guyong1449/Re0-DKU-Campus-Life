import 'dart:math' as math;
import 'package:flutter/animation.dart' show Curves;
import 'campus_actor_rig.dart';

/// How a pedestrian repeats their route, independently of the scene pose.
enum CampusWalkingRoute { turnBack, offscreenWrap }

/// Walking uses a separate stagger so expressions and gesture timing stay put.
const campusGroupWalkGapSeconds = .5;
const campusOffscreenReentrySeconds = 1.5;
const campusWalkPace = .8;
double campusRegularWalkPeriod(double seconds) => seconds / campusWalkPace;
const campusPavilionWalkPeriodSeconds = 8.8;

const campusFieldTripRendezvousMilliseconds = 3750;
const campusTourWalkMargin = 20.0;
const campusTourWalkDistance = 300 + 2 * campusTourWalkMargin;
const campusTourWalkSpacing = 50.0;
const campusTourWalkPaceVariation = .46;

/// Physical routes own the clock used by both the painter and the preview.
enum CampusTravelLoop {
  tour(distance: campusTourWalkDistance, spacing: campusTourWalkSpacing,
      pace: campusTourWalkPaceVariation, slowWalk: true),
  gardenTour(distance: campusTourWalkDistance, spacing: campusTourWalkSpacing,
      pace: campusTourWalkPaceVariation, slowWalk: true, introMs: campusFieldTripRendezvousMilliseconds),
  pavilion(distance: 352, spacing: 50,
      fixedPeriod: campusPavilionWalkPeriodSeconds, pairedCount: 3),
  track(distance: 358, spacing: 52),
  swimming(distance: 368, spacing: 54),
  cycling(distance: 396, spacing: 74),
  volunteers(distance: 356, spacing: 43, pace: .32, slowWalk: true,
      soloCount: 2),
  gallery(distance: 344, spacing: 48, pace: .15, slowWalk: true),
  photography(distance: 364, spacing: 0, fixedPeriod: 9 / campusWalkPace),
  beside(distance: 437, spacing: 0, pace: .33, fixedPeriod: 8.8,
      pairedCount: 1),
  lampWalk(distance: 437, spacing: 0, pace: .33, fixedPeriod: 8.8,
      pairedCount: 1, introMs: 4200);

  const CampusTravelLoop({required this.distance, required this.spacing,
    this.pace = .48, this.slowWalk = false, this.fixedPeriod,
    this.soloCount = 1, this.pairedCount = 2, this.introMs = 0});

  final double distance, spacing, pace;
  final bool slowWalk;
  final double? fixedPeriod;
  final int soloCount, pairedCount, introMs;

  double period(double ambientSeconds) =>
      fixedPeriod ?? (slowWalk ? campusRegularWalkPeriod(ambientSeconds) : ambientSeconds);

  int _count(bool paired) => paired ? pairedCount : soloCount;

  double cycleSeconds(double ambientSeconds,
          {required bool paired, double speed = 1}) =>
      campusFormationCycleSeconds(distance: distance,
          period: period(ambientSeconds), minPixelSpacing: spacing,
          paceVariation: pace, speed: speed, castCount: _count(paired));

  double phase(double seconds, int slot, double ambientSeconds,
          {required bool paired, double speed = 1}) =>
      campusOneWayFormationPhase(seconds, slot, distance: distance,
          period: period(ambientSeconds), minPixelSpacing: spacing,
          paceVariation: pace, speed: speed, castCount: _count(paired));
}

/// A delay derived from the slowest point, not the average speed.
double campusFormationGapSeconds({
  required double distance,
  required double period,
  required double minPixelSpacing,
  double paceVariation = .48,
  double speed = 1,
}) {
  assert(distance > 0 && period > 0 && paceVariation >= 0 && paceVariation < 1);
  return math.max(campusGroupWalkGapSeconds * speed,
      minPixelSpacing / (distance / period * (1 - paceVariation)));
}

double campusFormationCycleSeconds({
  required double distance,
  required double period,
  required double minPixelSpacing,
  required int castCount,
  double paceVariation = .48,
  double speed = 1,
}) =>
    period +
    (castCount - 1) * campusFormationGapSeconds(
      distance: distance, period: period, minPixelSpacing: minPixelSpacing,
      paceVariation: paceVariation, speed: speed,
    ) +
    campusOffscreenReentrySeconds * speed;

double campusOneWayFormationPhase(double seconds, int slot, {
  required double distance, required double period, required double minPixelSpacing,
  double paceVariation = .48, double speed = 1,
  int? castCount,
}) {
  final gap = campusFormationGapSeconds(
    distance: distance, period: period, minPixelSpacing: minPixelSpacing,
    paceVariation: paceVariation, speed: speed,
  );
  // One clock for the whole formation: the pause begins when the last
  // person has cleared the right edge, not when the leader leaves.
  final local = castCount == null || seconds < 0 ? seconds : seconds %
      campusFormationCycleSeconds(distance: distance, period: period,
        minPixelSpacing: minPixelSpacing, castCount: castCount,
        paceVariation: paceVariation, speed: speed);
  return (local - slot * gap) / period;
}

/// Takes elapsed time, never a folded scene pose. Positions and facing are
/// sampled together: a one-way reset occurs outside the frame; a return walk
/// pauses and faces the other way before moving back.
({double x, bool right, double stride}) campusWalkingRoutePose(
  double elapsed, {
  required double period,
  required CampusWalkingRoute route,
  required double from,
  required double to,
  double spriteScale = 1,
  double paceVariation = .48,
  int gaitSlot = 0,
}) {
  final p = (math.max(0.0, elapsed) / period) % 1;
  final distance = (to - from).abs();
  if (route == CampusWalkingRoute.offscreenWrap) {
    final walk = campusOneWayTravelProgress(p, paceVariation: paceVariation);
    final speed = 1 + paceVariation * math.cos(2 * math.pi * p);
    // Give each actor a stable stride length and lead foot, not just a
    // delayed copy of the same walk. Position and spacing are unaffected.
    final strideScale = spriteScale * switch (gaitSlot % 3) {
      1 => 1.13,
      2 => .91,
      _ => 1.0,
    };
    final lead = switch (gaitSlot % 3) { 1 => 7.0, 2 => 2.4, _ => 0.0 };
    return (
      x: from + (to - from) * walk,
      right: to > from,
      // Traverse a full left/right gait over two step lengths.
      stride: campusActorTravelStride((distance * walk + lead) / 2, strideScale) *
          .55 * math.sqrt(speed),
    );
  }
  final returning = p >= .5;
  final local = (p % .5) / .5;
  final u = ((local - .09) / .82).clamp(0.0, 1.0);
  final walk = Curves.easeInOut.transform(u);
  final x = from + (to - from) * (returning ? 1 - walk : walk);
  final stride = u == 0 || u == 1
      ? 0.0
      : campusActorTravelStride(
              distance * (returning ? 1 + walk : walk), spriteScale) *
          math.sin(math.pi * u).clamp(0.0, 1.0);
  return (x: x, right: returning ? to < from : to > from, stride: stride);
}

/// Ease a bounded travel leg; only looping routes wrap their own clock.
double campusOneWayTravelProgress(double phase, {double paceVariation = .48}) {
  if (phase <= 0) return 0;
  if (phase >= 1) return 1;
  final p = phase;
  // The derivative stays positive: fast, slow, fast, without reversing.
  return p + paceVariation * math.sin(2 * math.pi * p) / (2 * math.pi);
}
