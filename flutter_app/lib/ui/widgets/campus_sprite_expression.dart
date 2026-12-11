import '../../domain/models/campus_appearance.dart';

enum CampusSpriteExpression {
  calm,
  smile,
  grin,
  smirk,
  bright,
  squeeze,
  surprise,
  stern,
  tired,
  sad,
  blink,
  talk,
}

CampusSpriteExpression spriteExpressionForMood(CampusPortraitMood mood) =>
    switch (mood) {
      CampusPortraitMood.neutral => CampusSpriteExpression.calm,
      CampusPortraitMood.smile => CampusSpriteExpression.smile,
      CampusPortraitMood.openSmile => CampusSpriteExpression.smirk,
      CampusPortraitMood.joy => CampusSpriteExpression.grin,
      CampusPortraitMood.tired => CampusSpriteExpression.tired,
      CampusPortraitMood.sad => CampusSpriteExpression.sad,
      CampusPortraitMood.angry => CampusSpriteExpression.stern,
      CampusPortraitMood.surprised => CampusSpriteExpression.surprise,
    };

CampusSpriteExpression spriteExpressionFor(CampusExpression expression) =>
    switch (expression) {
      CampusExpression.talk => CampusSpriteExpression.talk,
      CampusExpression.triumphant ||
      CampusExpression.blushHappyLaugh ||
      CampusExpression.blushHappySmile =>
        CampusSpriteExpression.bright,
      CampusExpression.neutral ||
      CampusExpression.smile ||
      CampusExpression.laugh ||
      CampusExpression.happySmile ||
      CampusExpression.happyLaugh ||
      CampusExpression.resignedSmile ||
      CampusExpression.resignedLaugh ||
      CampusExpression.angry ||
      CampusExpression.angryTalk ||
      CampusExpression.blush ||
      CampusExpression.blushLaugh ||
      CampusExpression.blushSmile ||
      CampusExpression.blushTalk ||
      CampusExpression.challengingLaugh ||
      CampusExpression.challengingSmile ||
      CampusExpression.flustered ||
      CampusExpression.flusteredLaugh ||
      CampusExpression.flusteredSmile ||
      CampusExpression.flusteredTalk ||
      CampusExpression.sad ||
      CampusExpression.sadTalk ||
      CampusExpression.scared ||
      CampusExpression.scaredLaugh ||
      CampusExpression.scaredSmile ||
      CampusExpression.scaredTalk ||
      CampusExpression.surprised ||
      CampusExpression.surprisedSmile ||
      CampusExpression.surprisedTalk ||
      CampusExpression.surprisedLaugh ||
      CampusExpression.sweat ||
      CampusExpression.sweatLaugh ||
      CampusExpression.sweatSmile ||
      CampusExpression.sweatTalk ||
      CampusExpression.embarrassedLaughClosed ||
      CampusExpression.embarrassedSmileClosed ||
      CampusExpression.furious ||
      CampusExpression.furiousTalk ||
      CampusExpression.furiousLaugh ||
      CampusExpression.furiousLaughClosed ||
      CampusExpression.furiousSmile ||
      CampusExpression.furiousSmileClosed ||
      CampusExpression.furiousPoliteLaugh ||
      CampusExpression.furiousPoliteSmile ||
      CampusExpression.worriedSweat ||
      CampusExpression.worriedSweatTalk ||
      CampusExpression.sadLaugh ||
      CampusExpression.sadSmile ||
      CampusExpression.seriousLaugh ||
      CampusExpression.seriousSmile ||
      CampusExpression.focused ||
      CampusExpression.refreshed ||
      CampusExpression.tired ||
      CampusExpression.dismayed ||
      CampusExpression.moved =>
        spriteExpressionForMood(CampusPortraitMood.fromExpression(expression)),
    };

/// A short, readable change of both eyes and mouth using existing faces.
CampusSpriteExpression campusSceneExpressionBeat(
  CampusSpriteExpression face, {
  required double seconds,
  required int variant,
  double? cutProgress,
}) {
  if (seconds < 0) return face;
  final cycle = (seconds / 6.4).floor();
  final phase = seconds % 6.4;
  final inBeat = cutProgress != null
      ? cutProgress >= .31 && cutProgress < .60
      : phase >= .46 && phase < 1.36;
  if (!inBeat) return face;

  return switch (face) {
    CampusSpriteExpression.stern ||
    CampusSpriteExpression.sad ||
    CampusSpriteExpression.squeeze => CampusSpriteExpression.smile,
    CampusSpriteExpression.tired => CampusSpriteExpression.smile,
    CampusSpriteExpression.smirk ||
    CampusSpriteExpression.grin => CampusSpriteExpression.bright,
    CampusSpriteExpression.bright ||
    CampusSpriteExpression.smile ||
    CampusSpriteExpression.talk ||
    CampusSpriteExpression.surprise => CampusSpriteExpression.bright,
    CampusSpriteExpression.calm || CampusSpriteExpression.blink =>
      (variant + cycle).isEven
          ? CampusSpriteExpression.smile
          : CampusSpriteExpression.bright,
  };
}

/// Only a deliberately authored beat can widen the eyes. Surprise otherwise
/// changes the mouth independently, with no eye-size jump or recovery.
class CampusSpriteEyeMotion {
  double? _lastTime;
  double? _recoveryStart;
  bool _wasWide = false;

  bool get isRecovering => _recoveryStart != null;

  ({double width, double height, double y})? sample(
    double seconds,
    CampusSpriteExpression face, {
    bool allowWide = false,
  }) {
    if (_lastTime != null && seconds < _lastTime!) {
      _wasWide = false;
      _recoveryStart = null;
    }
    _lastTime = seconds;
    final wide = allowWide && face == CampusSpriteExpression.surprise;
    if (_wasWide && !wide) _recoveryStart = seconds;
    _wasWide = wide;
    if (wide) {
      _recoveryStart = null;
      return (width: 3.56, height: 3.56, y: -33.2);
    }

    final start = _recoveryStart;
    if (start == null) return null;
    final elapsed = seconds - start;
    final narrow = switch (face) {
      CampusSpriteExpression.blink ||
      CampusSpriteExpression.bright ||
      CampusSpriteExpression.tired ||
      CampusSpriteExpression.stern ||
      CampusSpriteExpression.squeeze ||
      CampusSpriteExpression.smirk ||
      CampusSpriteExpression.sad =>
        true,
      CampusSpriteExpression.calm ||
      CampusSpriteExpression.smile ||
      CampusSpriteExpression.grin ||
      CampusSpriteExpression.surprise ||
      CampusSpriteExpression.talk =>
        false,
    };
    if (elapsed >= (narrow ? .37 : .60)) {
      _recoveryStart = null;
      return null;
    }
    double ease(double t) {
      final u = t.clamp(0.0, 1.0);
      return u * u * (3 - 2 * u);
    }

    // Ease back to the exact normal round eye, then give it a readable hold.
    if (elapsed < .10) {
      final p = ease(elapsed / .10);
      return (width: 3.56 - .80 * p, height: 3.56 - .80 * p, y: -33.2 + .2 * p);
    }
    if (elapsed < .24) return (width: 2.76, height: 2.76, y: -33);
    final pinch = elapsed < .37
        ? ease((elapsed - .24) / .13)
        : 1 - ease((elapsed - .42) / .18);
    return (
      width: 2.76 - .31 * pinch,
      height: 2.76 - .72 * pinch,
      y: -33 + .2 * pinch
    );
  }
}
