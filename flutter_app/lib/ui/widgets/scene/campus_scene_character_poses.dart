import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/animation.dart' show Curves;

import '../campus_sprite_expression.dart' show CampusSpriteExpression;
import 'campus_scene_spec.dart' show CampusSceneActivity;

const campusWakeSpriteScale = .72;

/// The arrival is not a loop: after reaching the desk the actor stays there.
({double x, double stride, double reach, double lamp, bool facingRight})
    campusDormArrival(double seconds) {
  final walk = ((seconds - .18) / 2.05).clamp(0.0, 1.0);
  final progress = Curves.easeInOutCubic.transform(walk);
  final step = math.sin(progress * math.pi * 15) *
      math.sin(walk * math.pi).clamp(0.0, 1.0);
  final reach = math.sin(((seconds - 2.26) / .66).clamp(0.0, 1.0) * math.pi);
  return (
    x: 262 - 154 * progress,
    stride: step * .64,
    reach: reach,
    lamp: Curves.easeOutCubic.transform(((seconds - 2.56) / .25).clamp(0.0, 1.0)),
    facingRight: seconds >= 2.23,
  );
}


typedef CampusWakePose = ({
  Offset feet,
  double rotation,
  bool jumping,
  CampusSpriteExpression face
});

CampusWakePose campusWakePose(double progress) {
  final t = progress.clamp(0.0, 1.0);
  double slice(double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);
  if (t < .17) {
    return (
      feet: const Offset(119, 67),
      rotation: -math.pi / 2,
      jumping: false,
      face: CampusSpriteExpression.blink
    );
  }
  if (t < .40) {
    final p = Curves.easeOutCubic.transform(slice(.17, .40));
    return (
      feet: Offset(119 + 18 * p, 67),
      rotation: (-math.pi / 2) * (1 - p),
      jumping: false,
      face: CampusSpriteExpression.surprise
    );
  }
  if (t < .79) {
    final p = slice(.40, .79);
    return (
      feet: Offset(137 + 65 * p, 67 + 79 * p * p - 18 * math.sin(math.pi * p)),
      rotation: 0,
      jumping: true,
      face: CampusSpriteExpression.squeeze
    );
  }
  return (
    feet: Offset(202 + 10 * Curves.easeOut.transform(slice(.79, 1)), 146),
    rotation: 0,
    jumping: false,
    face:
        t < .94 ? CampusSpriteExpression.squeeze : CampusSpriteExpression.stern
  );
}

CampusSpriteExpression campusLiveSceneFace(
    CampusSceneActivity action, double phase,
    {int variant = 0, bool companion = false, double? timelineMilliseconds,
    bool preStaggered = false}) {
  if (action == CampusSceneActivity.sleep) return CampusSpriteExpression.tired;
  // Classroom lectures keep an attentive calm baseline with one reaction per 8s phrase.
  if (action == CampusSceneActivity.listen) {
    final bias = (variant % 3) * .19 + (companion && !preStaggered ? .63 : 0);
    const phrase = 8.0;
    final beat = timelineMilliseconds == null
        ? ((phase + bias / phrase) % 1) * phrase
        : timelineMilliseconds / 1000 + bias;
    final cycle = (beat / phrase).floor();
    final elapsed = beat % phrase;
    if (elapsed < .95 || elapsed >= 6.85) {
      return CampusSpriteExpression.smile;
    }
    return (cycle + (companion ? 1 : 0)).isEven
        ? CampusSpriteExpression.talk
        : CampusSpriteExpression.smile;
  }
  // Non-lecture activities spend ~30% in calm (1.80s / 6.0s) and cycle through
  // multi-beat expressive phrases staggered between protagonist and partner.
  final bias = (variant % 3) * .37 + (companion && !preStaggered ? 1.5 : 0);
  const phrase = 6.0;
  final beat = timelineMilliseconds == null
      ? ((phase + bias / phrase) % 1) * phrase
      : timelineMilliseconds / 1000 + bias;
  final cycle = (beat / phrase).floor();
  final elapsed = beat % phrase;
  if (elapsed < .65 || elapsed >= 5.55) {
    return CampusSpriteExpression.smile;
  }
  final slot = elapsed < 2.55 ? 0 : elapsed < 3.95 ? 1 : 2;
  final speakerTurn = (cycle + (companion ? 1 : 0)).isEven;
  return switch (action) {
    CampusSceneActivity.phone || CampusSceneActivity.remote => switch (slot) {
        0 => CampusSpriteExpression.smile,
        1 => cycle.isEven
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.smile,
        _ => CampusSpriteExpression.bright,
      },
    CampusSceneActivity.ask ||
    CampusSceneActivity.present ||
    CampusSceneActivity.peerReview ||
    CampusSceneActivity.interview ||
    CampusSceneActivity.mentor ||
    CampusSceneActivity.meet ||
    CampusSceneActivity.career ||
    CampusSceneActivity.poster =>
      speakerTurn
          ? switch (slot) {
              0 => CampusSpriteExpression.talk,
              1 => CampusSpriteExpression.bright,
              _ => variant.isOdd
                  ? CampusSpriteExpression.bright
                  : CampusSpriteExpression.smile,
            }
          : switch (slot) {
              0 => CampusSpriteExpression.smile,
              1 => cycle % 3 == 0
                  ? CampusSpriteExpression.surprise
                  : CampusSpriteExpression.bright,
              _ => CampusSpriteExpression.talk,
            },
    CampusSceneActivity.compute ||
    CampusSceneActivity.debug ||
    CampusSceneActivity.revision ||
    CampusSceneActivity.write ||
    CampusSceneActivity.model ||
    CampusSceneActivity.submit ||
    CampusSceneActivity.compare ||
    CampusSceneActivity.contest ||
    CampusSceneActivity.prototype ||
    CampusSceneActivity.record =>
      switch (slot) {
        0 => CampusSpriteExpression.smile,
        1 => (cycle + (companion ? 1 : 0)).isEven
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.smile,
        _ => variant == 2 && cycle.isOdd
            ? CampusSpriteExpression.smirk
            : cycle.isEven
                ? CampusSpriteExpression.bright
                : CampusSpriteExpression.smile,
      },
    CampusSceneActivity.accept ||
    CampusSceneActivity.audience ||
    CampusSceneActivity.perform ||
    CampusSceneActivity.soundcheck ||
    CampusSceneActivity.backstage ||
    CampusSceneActivity.piano ||
    CampusSceneActivity.riddle ||
    CampusSceneActivity.catMeet ||
    CampusSceneActivity.countdown ||
    CampusSceneActivity.sportsWatch =>
      switch (slot) {
        0 => CampusSpriteExpression.smile,
        1 => cycle.isEven
            ? CampusSpriteExpression.grin
            : CampusSpriteExpression.bright,
        _ => action == CampusSceneActivity.riddle && cycle.isOdd
            ? CampusSpriteExpression.surprise
            : cycle.isEven
                ? CampusSpriteExpression.bright
                : CampusSpriteExpression.grin,
      },
    CampusSceneActivity.eat ||
    CampusSceneActivity.pizza ||
    CampusSceneActivity.chicken ||
    CampusSceneActivity.dumpling ||
    CampusSceneActivity.zongzi ||
    CampusSceneActivity.mooncake ||
    CampusSceneActivity.pumpkin ||
    CampusSceneActivity.couplet ||
    CampusSceneActivity.card ||
    CampusSceneActivity.drink ||
    CampusSceneActivity.cart ||
    CampusSceneActivity.prep ||
    CampusSceneActivity.serveOden ||
    CampusSceneActivity.microwave ||
    CampusSceneActivity.picnic ||
    CampusSceneActivity.tour ||
    CampusSceneActivity.travelPhoto ||
    CampusSceneActivity.hangPhoto ||
    CampusSceneActivity.viewPhoto ||
    CampusSceneActivity.portrait ||
    CampusSceneActivity.booth ||
    CampusSceneActivity.packBooth ||
    CampusSceneActivity.gameTable ||
    CampusSceneActivity.arcadePlay =>
      switch (slot) {
        0 => speakerTurn
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.smile,
        1 => cycle.isEven
            ? CampusSpriteExpression.grin
            : CampusSpriteExpression.bright,
        _ => speakerTurn
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.talk,
      },
    CampusSceneActivity.jog ||
    CampusSceneActivity.ride ||
    CampusSceneActivity.swim ||
    CampusSceneActivity.volunteerRun =>
      switch (slot) {
        0 => CampusSpriteExpression.bright,
        1 => CampusSpriteExpression.grin,
        _ => cycle % 3 == 2
            ? CampusSpriteExpression.tired
            : CampusSpriteExpression.smile,
      },
    CampusSceneActivity.wakeRush => switch (slot) {
        0 => CampusSpriteExpression.surprise,
        1 => CampusSpriteExpression.squeeze,
        _ => CampusSpriteExpression.smile,
      },
    CampusSceneActivity.watchScare => switch (slot) {
        0 => CampusSpriteExpression.surprise,
        1 => CampusSpriteExpression.squeeze,
        _ => CampusSpriteExpression.smile,
      },
    CampusSceneActivity.watchSunset ||
    CampusSceneActivity.boardTrain ||
    CampusSceneActivity.leaveCrossing ||
    CampusSceneActivity.listenToRain ||
    CampusSceneActivity.doorRain ||
    CampusSceneActivity.part =>
      switch (slot) {
        0 => action == CampusSceneActivity.part ? CampusSpriteExpression.calm : CampusSpriteExpression.smile,
        1 => action == CampusSceneActivity.part
            ? CampusSpriteExpression.sad
            : CampusSpriteExpression.smile,
        _ => CampusSpriteExpression.bright,
      },
    CampusSceneActivity.sleep ||
    CampusSceneActivity.listen ||
    CampusSceneActivity.pickup ||
    CampusSceneActivity.roommateParcels ||
    CampusSceneActivity.roommatePacking ||
    CampusSceneActivity.wash ||
    CampusSceneActivity.dry ||
    CampusSceneActivity.payment ||
    CampusSceneActivity.water ||
    CampusSceneActivity.find =>
      switch (slot) {
        0 => CampusSpriteExpression.smile,
        1 => CampusSpriteExpression.bright,
        _ => cycle.isEven
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.smile,
      },
  };
}
