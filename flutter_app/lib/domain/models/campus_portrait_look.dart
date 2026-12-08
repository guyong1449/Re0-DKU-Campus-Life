part of 'campus_appearance.dart';

enum CampusPortraitFrame { a, b, c, d, e, f, g, h }

/// Shared expression numbers for dialogue and event scripts.
enum CampusPortraitMood {
  neutral(1),
  smile(2),
  joy(3),
  tired(4),
  sad(5),
  angry(6),
  surprised(7),
  openSmile(null);

  const CampusPortraitMood(this.number);

  // These numbers are used by scripts and must stay stable.
  final int? number;

  static CampusPortraitMood? fromNumber(int number) =>
      values.where((mood) => mood.number == number).firstOrNull;

  static CampusPortraitMood fromExpression(CampusExpression expression) =>
      switch (expression) {
        CampusExpression.neutral ||
        CampusExpression.talk ||
        CampusExpression.focused =>
          neutral,
        CampusExpression.challengingSmile => openSmile,
        CampusExpression.laugh ||
        CampusExpression.happySmile ||
        CampusExpression.happyLaugh ||
        CampusExpression.blushHappyLaugh ||
        CampusExpression.blushHappySmile ||
        CampusExpression.blushLaugh ||
        CampusExpression.seriousLaugh ||
        CampusExpression.challengingLaugh ||
        CampusExpression.triumphant =>
          joy,
        CampusExpression.tired ||
        CampusExpression.sweat ||
        CampusExpression.sweatTalk ||
        CampusExpression.sweatSmile ||
        CampusExpression.sweatLaugh ||
        CampusExpression.worriedSweat ||
        CampusExpression.worriedSweatTalk =>
          tired,
        CampusExpression.sad ||
        CampusExpression.sadTalk ||
        CampusExpression.sadSmile ||
        CampusExpression.sadLaugh ||
        CampusExpression.dismayed =>
          sad,
        CampusExpression.angry ||
        CampusExpression.angryTalk ||
        CampusExpression.furious ||
        CampusExpression.furiousTalk ||
        CampusExpression.furiousLaugh ||
        CampusExpression.furiousLaughClosed ||
        CampusExpression.furiousSmile ||
        CampusExpression.furiousSmileClosed ||
        CampusExpression.furiousPoliteLaugh ||
        CampusExpression.furiousPoliteSmile =>
          angry,
        CampusExpression.scared ||
        CampusExpression.scaredTalk ||
        CampusExpression.scaredLaugh ||
        CampusExpression.scaredSmile ||
        CampusExpression.surprised ||
        CampusExpression.surprisedTalk ||
        CampusExpression.surprisedLaugh ||
        CampusExpression.surprisedSmile ||
        CampusExpression.flustered ||
        CampusExpression.flusteredTalk ||
        CampusExpression.flusteredLaugh ||
        CampusExpression.flusteredSmile =>
          surprised,
        _ => smile,
      };
}

enum CampusPortraitTheme {
  casual('Everyday', '现代便服'),
  school('School', '校园制服'),
  other('Formal & hospital', '正式便服与病号服'),
  japanese('Kimono & yukata', '和风与浴衣');

  const CampusPortraitTheme(this.english, this.chinese);
  final String english, chinese;
}

/// PNG letters in neutral, soft smile, open smile, laugh, tired, sad,
/// angry and surprised order. A look may reuse a frame for related moods.
class CampusPortraitFrameSet {
  const CampusPortraitFrameSet(this._letters) : assert(_letters.length == 8);

  final String _letters;

  CampusPortraitFrame frameFor(CampusPortraitMood mood) =>
      CampusPortraitFrame.values.byName(_letters[switch (mood) {
        CampusPortraitMood.neutral => 0,
        CampusPortraitMood.smile => 1,
        CampusPortraitMood.openSmile => 2,
        CampusPortraitMood.joy => 3,
        CampusPortraitMood.tired => 4,
        CampusPortraitMood.sad => 5,
        CampusPortraitMood.angry => 6,
        CampusPortraitMood.surprised => 7,
      }]);
}

enum CampusPortraitLook {
  f03('White dress', '白连衣裙', CampusPortraitFrameSet('cabhfecd'), (198, 132)),
  f04('Red scarf', '红围巾', CampusPortraitFrameSet('eghhfddb'), (192, 132)),
  f20('Hoodie dress', '连帽衫女生', CampusPortraitFrameSet('cafghcde'), (177, 150)),
  m03('Black hoodie', '黑色连帽衫', CampusPortraitFrameSet('aghhefcd'), (201, 123)),
  m09('Parka', '工装外套', CampusPortraitFrameSet('gcddeafh'), (195, 129)),
  m14('Suspenders', '背带装', CampusPortraitFrameSet('agbbhdcf'), (204, 144)),
  m16('Cardigan', '针织开衫', CampusPortraitFrameSet('bfgghcde'), (219, 123)),
  f01('Knit uniform', '针织校服', CampusPortraitFrameSet('eabhfecd'), (183, 126),
      CampusPortraitTheme.school),
  f06('Sailor uniform', '水手服 · 女性06', CampusPortraitFrameSet('cabhfced'),
      (174, 144), CampusPortraitTheme.school),
  f07('Sailor uniform', '水手服 · 女性07', CampusPortraitFrameSet('eabhfecd'),
      (222, 135), CampusPortraitTheme.school),
  m01('School shirt', '衬衫校服', CampusPortraitFrameSet('eabhfecd'), (207, 132),
      CampusPortraitTheme.school),
  m05('Stand-collar uniform', '立领制服 · 男性05', CampusPortraitFrameSet('cghhfaed'),
      (177, 174), CampusPortraitTheme.school),
  m06('Stand-collar uniform', '立领制服 · 男性06', CampusPortraitFrameSet('agddeecf'),
      (180, 141), CampusPortraitTheme.school),
  f11('Hospital wear', '病号服', CampusPortraitFrameSet('cabhefeg'), (198, 147),
      CampusPortraitTheme.other),
  m15('Loop tie', '环扣领带', CampusPortraitFrameSet('fabgdfec'), (192, 144),
      CampusPortraitTheme.other),
  f05('Kimono', '和风女生', CampusPortraitFrameSet('eabhfecd'), (183, 126),
      CampusPortraitTheme.japanese),
  m04('Kimono', '和风男生', CampusPortraitFrameSet('deahfdcf'), (174, 135),
      CampusPortraitTheme.japanese),
  m07Black(
      'Yukata · dark hair',
      '浴衣男生 · 黑发',
      CampusPortraitFrameSet('eabbfcdg'),
      (192, 153),
      CampusPortraitTheme.japanese),
  m07White(
      'Yukata · white hair',
      '浴衣男生 · 白发',
      CampusPortraitFrameSet('eabbfcdg'),
      (180, 156),
      CampusPortraitTheme.japanese),
  f09Black(
      'Yukata · dark hair',
      '浴衣女生 · 黑发',
      CampusPortraitFrameSet('chabfedg'),
      (186, 156),
      CampusPortraitTheme.japanese),
  f09White(
      'Yukata · white hair',
      '浴衣女生 · 白发',
      CampusPortraitFrameSet('chabfedg'),
      (198, 153),
      CampusPortraitTheme.japanese);

  const CampusPortraitLook(
      this.english, this.chinese, this.frames, this.faceCenter,
      [this.theme = CampusPortraitTheme.casual]);

  final String english, chinese;
  final CampusPortraitTheme theme;

  static const sourceSide = 384.0;

  // Midface coordinates in the source PNG, shared across A–H.
  final (int, int) faceCenter;

  final CampusPortraitFrameSet frames;

  bool get isWoman => name.startsWith('f');

  String asset(CampusPortraitFrame frame) =>
      'assets/ui/wataokiba/$name-${frame.name}.png';

  String resultAsset(CampusPortraitFrame frame) =>
      'assets/ui/wataokiba/result/$name-${frame.name}.png';

  bool hasFullPortrait(CampusPortraitFrame frame) => (switch (this) {
        f01 || f05 || f07 || m01 => 'abdeh',
        f03 || f06 => 'abcdh',
        f09Black => 'acgh',
        f09White => 'abcgh',
        f11 => 'abcgh',
        f20 => 'acefg',
        m03 => 'adgh',
        m04 => 'adefh',
        m05 => 'cdgh',
        m06 => 'adfg',
        m07Black => 'aeg',
        m07White => 'abeg',
        m09 => 'cdgh',
        m16 => 'abcdefgh',
        _ => '',
      }).contains(frame.name);

  String fullAsset(CampusPortraitFrame frame) =>
      'assets/ui/wataokiba/full/$name-${frame.name}.png';

  CampusPortraitFrame frameForMood(CampusPortraitMood mood) =>
      frames.frameFor(mood);

  CampusPortraitFrame get softSmileFrame =>
      frameForMood(CampusPortraitMood.smile);

  CampusPortraitFrame get openSmileFrame =>
      frameForMood(CampusPortraitMood.openSmile);

  CampusPortraitFrame get openLaughFrame =>
      frameForMood(CampusPortraitMood.joy);

  CampusPortraitFrame get welcomeSmileFrame => frameForMood(CampusPortraitMood.smile);

  // Used by the live portrait preview and campus profile.
  CampusPortraitFrame? get idleBlinkFrame => switch (this) {
        f04 || m03 => null,
        f11 => CampusPortraitFrame.d,
        m05 => CampusPortraitFrame.f,
        m09 => CampusPortraitFrame.e,
        m06 ||
        m07Black ||
        m07White ||
        f09Black ||
        f09White ||
        m15 ||
        m16 =>
          CampusPortraitFrame.h,
        _ => CampusPortraitFrame.g,
      };

  bool isClosedEyeFrame(CampusPortraitFrame frame) {
    if (frame == idleBlinkFrame) return true;
    return switch (this) {
      f01 || f03 || f05 || f06 || f07 || f20 || m01 || m04 || m14 =>
        frame == CampusPortraitFrame.h,
      m15 || m16 => frame == CampusPortraitFrame.g,
      _ => false,
    };
  }

  /// The prepared files are complete portraits, not eye overlays.
  bool hasPreparedBlink(CampusPortraitFrame frame) =>
      idleBlinkFrame != null && !isClosedEyeFrame(frame);

  bool hasPreparedOpenEyes(CampusPortraitFrame frame) =>
      idleBlinkFrame != null && isClosedEyeFrame(frame);

  Set<CampusPortraitFrame> get happyPortraitFrames => switch (this) {
        m04 => {CampusPortraitFrame.e, CampusPortraitFrame.a, CampusPortraitFrame.b},
        m07Black || m07White => {CampusPortraitFrame.a, CampusPortraitFrame.b},
        m09 => {CampusPortraitFrame.c, CampusPortraitFrame.d},
        m16 => {CampusPortraitFrame.f, CampusPortraitFrame.g},
        _ => {welcomeSmileFrame, openSmileFrame, openLaughFrame},
      };

  CampusPortraitFrame get idleBrightFrame => switch (this) {
        m14 => welcomeSmileFrame,
        _ => openLaughFrame,
      };

  CampusPortraitFrame get idleNeutralFrame {
    final neutral = frameForMood(CampusPortraitMood.neutral);
    return neutral == idleBlinkFrame ||
            neutral == frameForMood(CampusPortraitMood.angry) ||
            neutral == frameForMood(CampusPortraitMood.sad)
        ? welcomeSmileFrame
        : neutral;
  }

  Map<CampusPortraitFrame, (String, String)> get idleFaceChoices {
    if (this == m16) {
      return const {
        CampusPortraitFrame.b: ('Calm', '平静'),
        CampusPortraitFrame.f: ('Soft smile', '微笑'),
        CampusPortraitFrame.g: ('Big smile', '笑开'),
        CampusPortraitFrame.e: ('Surprised', '惊讶'),
        CampusPortraitFrame.a: ('Speaking', '轻轻张嘴'),
      };
    }
    (String, String) labelFor(CampusPortraitFrame frame) {
      if (frame == idleNeutralFrame) return ('Calm', '平静');
      if (frame == welcomeSmileFrame) return ('Soft smile', '微笑');
      if (frame == (this == m14 ? welcomeSmileFrame : openLaughFrame)) return ('Big smile', '笑开');
      if (frame == openSmileFrame) return ('Open smile', '灿烂笑');
      if (frame == frameForMood(CampusPortraitMood.surprised)) {
        return ('Surprised', '惊讶');
      }
      return ('Expression ${frame.name.toUpperCase()}',
          '表情 ${frame.name.toUpperCase()}');
    }

    return {
      idleNeutralFrame: ('Calm', '平静'),
      welcomeSmileFrame: ('Soft smile', '微笑'),
      for (final frame in idleExpressionFrames) frame: labelFor(frame),
    };
  }

  List<CampusPortraitFrame> get idleExpressionFrames {
    if (this == m16) {
      return const [
        CampusPortraitFrame.g,
        CampusPortraitFrame.e,
        CampusPortraitFrame.a
      ];
    }
    final reservedForStory = {
      frameForMood(CampusPortraitMood.sad),
      frameForMood(CampusPortraitMood.angry),
      frameForMood(CampusPortraitMood.tired),
    };
    return <CampusPortraitFrame>{
      this == m14 ? welcomeSmileFrame : openLaughFrame,
      frameForMood(CampusPortraitMood.surprised),
      frameForMood(CampusPortraitMood.surprised),
      frameForMood(CampusPortraitMood.joy),
      frameForMood(CampusPortraitMood.smile),
      openSmileFrame,
    }
        .where((frame) =>
            frame != welcomeSmileFrame &&
            frame != idleBlinkFrame &&
            !reservedForStory.contains(frame))
        .toList(growable: false);
  }

  String preparedEyeAsset(
    CampusPortraitFrame frame, {
    required bool closed,
    bool fullBody = false,
    bool resultFraming = false,
  }) {
    final folder = fullBody ? 'full/' : (resultFraming ? 'result/' : '');
    final pose = closed ? 'blink' : 'open';
    return 'assets/ui/wataokiba/$folder$name-$pose-${frame.name}.webp';
  }

  String assetForMood(CampusPortraitMood mood) => asset(frameForMood(mood));

  CampusPortraitFrame frameFor(CampusExpression expression) =>
      frameForMood(CampusPortraitMood.fromExpression(expression));
}
