import 'dart:math' as math;
import 'package:flutter/rendering.dart' show Offset;

/// The four contact poses allowed by the short, armless sprite rig.
enum CampusHandPose { hold, raise, desk, chest }

Offset campusHandPoseOffset(CampusHandPose pose, double motion, {bool rear = false}) {
  final u = motion.clamp(0.0, 1.0);
  final hand = switch (pose) {
    CampusHandPose.hold => Offset(10.4 + u, -21 - 1.7 * u),
    CampusHandPose.raise => Offset(9 + 1.7 * u, -22 - 5 * u),
    CampusHandPose.desk => Offset(8.8 + 2 * u, -16.0 - 2.2 * u),
    CampusHandPose.chest => Offset(7.1 + .9 * u, -24.2 - 2 * u),
  };
  return rear ? Offset(-hand.dx * .84, hand.dy + 1.2) : hand;
}

double campusActorTravelStride(double distance, double scale) =>
    .64 * math.sin(distance * math.pi / (8 * math.max(.4, scale)) + .6);
