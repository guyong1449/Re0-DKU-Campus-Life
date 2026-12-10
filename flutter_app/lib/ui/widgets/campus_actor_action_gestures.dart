import 'dart:math' as math;

import '../../domain/engine/campus_fallback_policy.dart';
import 'scene/campus_actor_rig.dart' show CampusHandPose;
import 'scene/campus_scene_spec.dart'
    show CampusSceneActivity, CampusSurfaceRequirement;

bool campusSceneUsesAmbientLocomotion(
    {required bool partner,
    required bool hasAmbientActor,
    required bool moving,
    required bool seated}) {
  return !partner && hasAmbientActor && !moving && !seated;
}

// Task gestures use the live action clock, not the old entrance cutscene.
({CampusHandPose front, CampusHandPose? rear, double motion, double headTilt, double headShift})?
    campusSceneTaskGesture(CampusSceneActivity action, double phase,
        {bool partner = false, required bool hasSurface}) {
  if (!hasSurface &&
      action.surfaceRequirement ==
          CampusSurfaceRequirement.requiredForegroundTable) {
    CampusFallbackPolicy.failMissingConfig(
      'scene.gesture',
      'Activity "${action.name}" requires a foreground table, '
      'cannot compute task gesture with hasSurface=false.',
    );
  }
  final p = (phase + (partner ? .42 : 0)) % 1;
  double pulse(double start, double end) {
    if (p <= start || p >= end) return 0;
    final t = (p - start) / (end - start);
    return math.sin(math.pi * t) * math.sin(math.pi * t);
  }

  final work = pulse(.08, .42) + .9 * pulse(.48, .80);
  final reach = pulse(.10, .71);
  switch (action) {
    case CampusSceneActivity.compute ||
          CampusSceneActivity.debug ||
          CampusSceneActivity.compare ||
          CampusSceneActivity.submit ||
          CampusSceneActivity.model ||
          CampusSceneActivity.prototype ||
          CampusSceneActivity.arcadePlay:
      final tap = work * math.sin(10 * math.pi * p);
      return (
        front: CampusHandPose.desk,
        rear: CampusHandPose.desk,
        motion: (tap + 1) / 2,
        headTilt: .11 * work,
        headShift: 2.6 * work
      );
    case CampusSceneActivity.write ||
          CampusSceneActivity.peerReview ||
          CampusSceneActivity.listen ||
          CampusSceneActivity.revision ||
          CampusSceneActivity.record:
      final strokes = math.sin(8 * math.pi * p) * work;
      return (
        front: hasSurface ? CampusHandPose.desk : CampusHandPose.hold,
        rear: hasSurface ? CampusHandPose.desk : null,
        motion: (strokes + 1) / 2,
        headTilt: .16 * work,
        headShift: 3 * work
      );
    case CampusSceneActivity.phone:
      return (
        front: hasSurface ? CampusHandPose.desk : CampusHandPose.hold,
        rear: hasSurface ? CampusHandPose.desk : null,
        motion: reach,
        headTilt: .20 * reach,
        headShift: 3.8 * reach
      );
    case CampusSceneActivity.drink:
      return (
        front: CampusHandPose.raise,
        rear: null,
        motion: reach,
        headTilt: -.20 * reach,
        headShift: -2.0 * reach
      );
    case CampusSceneActivity.dumpling ||
          CampusSceneActivity.zongzi ||
          CampusSceneActivity.mooncake ||
          CampusSceneActivity.pumpkin ||
          CampusSceneActivity.couplet:
      return (
        front: hasSurface ? CampusHandPose.desk : CampusHandPose.hold,
        rear: hasSurface ? CampusHandPose.desk : null,
        motion: math.sin(math.pi * p * 4) * work * .5 + .5,
        headTilt: .24 * reach,
        headShift: 1.8 * work,
      );
    case CampusSceneActivity.present ||
          CampusSceneActivity.poster ||
          CampusSceneActivity.mentor ||
          CampusSceneActivity.ask:
      return (
        front: reach > .28 ? CampusHandPose.raise : CampusHandPose.chest,
        rear: null,
        motion: reach,
        headTilt: -.10 * reach,
        headShift: 1.6 * reach,
      );
    case CampusSceneActivity.catMeet ||
          CampusSceneActivity.travelPhoto ||
          CampusSceneActivity.water ||
          CampusSceneActivity.wash ||
          CampusSceneActivity.dry:
      return (
        front: action == CampusSceneActivity.catMeet
            ? (hasSurface ? CampusHandPose.desk : CampusHandPose.hold)
            : action == CampusSceneActivity.travelPhoto && reach > .43
                ? CampusHandPose.raise
                : CampusHandPose.hold,
        rear: (action == CampusSceneActivity.wash ||
                    action == CampusSceneActivity.dry) &&
                hasSurface
            ? CampusHandPose.desk
            : null,
        motion: reach,
        headTilt: action == CampusSceneActivity.catMeet ? .22 * reach : .08 * reach,
        headShift: .8 * reach,
      );
    case CampusSceneActivity.gameTable:
      return (
        front: CampusHandPose.desk,
        rear: CampusHandPose.desk,
        motion: reach,
        headTilt: -.13 * reach,
        headShift: 2.4 * reach
      );
    default:
      return null;
  }
}
