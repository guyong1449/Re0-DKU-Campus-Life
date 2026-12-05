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
  surprised(7);

  const CampusPortraitMood(this.number);

  // These numbers are used by scripts and must stay stable.
  final int number;

  static CampusPortraitMood? fromNumber(int number) =>
      values.where((mood) => mood.number == number).firstOrNull;

  static CampusPortraitMood fromExpression(CampusExpression expression) =>
      switch (expression) {
        CampusExpression.neutral ||
        CampusExpression.talk ||
        CampusExpression.focused ||
        CampusExpression.seriousSmile =>
          neutral,
        CampusExpression.laugh ||
        CampusExpression.happySmile ||
        CampusExpression.happyLaugh ||
        CampusExpression.blushHappyLaugh ||
        CampusExpression.blushHappySmile ||
        CampusExpression.challengingLaugh ||
        CampusExpression.triumphant =>
          joy,
        CampusExpression.tired ||
        CampusExpression.resignedSmile ||
        CampusExpression.resignedLaugh ||
        CampusExpression.sweat ||
        CampusExpression.sweatTalk ||
        CampusExpression.worriedSweat ||
        CampusExpression.worriedSweatTalk =>
          tired,
        CampusExpression.sad ||
        CampusExpression.sadTalk ||
        CampusExpression.sadSmile ||
        CampusExpression.sadLaugh ||
        CampusExpression.dismayed ||
        CampusExpression.moved =>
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
        CampusExpression.flusteredTalk =>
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

enum CampusPortraitLook {
  f03('White dress', '白连衣裙', 'agheccd', (198, 132)),
  f04('Red scarf', '红围巾', 'afhdddb', (192, 132)),
  f20('Hoodie dress', '连帽衫女生', 'afgeedc', (177, 150)),
  m03('Black hoodie', '黑色连帽衫', 'abheccd', (201, 123)),
  m09('Parka', '工装外套', 'adgeccb', (195, 129)),
  m14('Suspenders', '背带装', 'dagcccf', (204, 144)),
  m16('Cardigan', '针织开衫', 'degaadf', (219, 123)),
  f01('Knit uniform', '针织校服', 'aghfccd', (183, 126),
      CampusPortraitTheme.school),
  f06('Sailor uniform', '水手服 · 女性06', 'aghfced', (174, 144),
      CampusPortraitTheme.school),
  f07('Sailor uniform', '水手服 · 女性07', 'aghfccd', (222, 135),
      CampusPortraitTheme.school),
  m01('School shirt', '衬衫校服', 'aghcccd', (207, 132),
      CampusPortraitTheme.school),
  m05('Stand-collar uniform', '立领制服 · 男性05', 'aghaaad', (177, 174),
      CampusPortraitTheme.school),
  m06('Stand-collar uniform', '立领制服 · 男性06', 'aghfccd', (180, 141),
      CampusPortraitTheme.school),
  f11('Hospital wear', '病号服', 'gahdcef', (198, 147), CampusPortraitTheme.other),
  m15('Loop tie', '环扣领带', 'aghfeec', (192, 144), CampusPortraitTheme.other),
  f05('Kimono', '和风女生', 'abhfced', (183, 126), CampusPortraitTheme.japanese),
  m04('Kimono', '和风男生', 'aghfccd', (174, 135), CampusPortraitTheme.japanese),
  m07Black('Yukata · dark hair', '浴衣男生 · 黑发', 'cagfeed', (192, 153),
      CampusPortraitTheme.japanese),
  m07White('Yukata · white hair', '浴衣男生 · 白发', 'cagfeed', (180, 156),
      CampusPortraitTheme.japanese),
  f09Black('Yukata · dark hair', '浴衣女生 · 黑发', 'abhfced', (186, 156),
      CampusPortraitTheme.japanese),
  f09White('Yukata · white hair', '浴衣女生 · 白发', 'abhfced', (198, 153),
      CampusPortraitTheme.japanese);

  const CampusPortraitLook(
      this.english, this.chinese, this._frames, this.faceCenter,
      [this.theme = CampusPortraitTheme.casual]);

  final String english, chinese;
  final CampusPortraitTheme theme;

  static const sourceSide = 384.0;

  // Midface coordinates in the source PNG, shared across A–H.
  final (int, int) faceCenter;

  // Original A–H frame letters in CampusPortraitMood number order.
  final String _frames;

  bool get isWoman => name.startsWith('f');

  String asset(CampusPortraitFrame frame) =>
      'assets/ui/wataokiba/$name-${frame.name}.png';

  CampusPortraitFrame frameForMood(CampusPortraitMood mood) =>
      CampusPortraitFrame.values.byName(_frames[mood.number - 1]);

  String assetForMood(CampusPortraitMood mood) => asset(frameForMood(mood));

  CampusPortraitFrame frameFor(CampusExpression expression) =>
      frameForMood(CampusPortraitMood.fromExpression(expression));
}
