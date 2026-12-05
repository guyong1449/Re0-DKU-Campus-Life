part of 'campus_appearance.dart';

enum CampusPortraitFrame { a, b, c, d, e, f, g, h }

enum CampusPortraitTheme {
  casual('Everyday', '现代便服'),
  school('School', '校园制服'),
  other('Formal & hospital', '正式便服与病号服'),
  japanese('Kimono & yukata', '和风与浴衣');

  const CampusPortraitTheme(this.english, this.chinese);
  final String english, chinese;
}

enum CampusPortraitLook {
  f03('White dress', '白连衣裙', 'agheccd'),
  f04('Red scarf', '红围巾', 'afhdddc'),
  f20('Hoodie dress', '连帽衫女生', 'abheedc'),
  m03('Black hoodie', '黑色连帽衫', 'abheccd'),
  m09('Parka', '工装外套', 'adgeccb'),
  m14('Suspenders', '背带装', 'dagcccf'),
  m16('Cardigan', '针织开衫', 'degaadf'),
  f01('Knit uniform', '针织校服', 'aghfccd', CampusPortraitTheme.school),
  f06('Sailor uniform', '水手服 · 女性06', 'aghfced', CampusPortraitTheme.school),
  f07('Sailor uniform', '水手服 · 女性07', 'aghfccd', CampusPortraitTheme.school),
  m01('School shirt', '衬衫校服', 'aehcccd', CampusPortraitTheme.school),
  m05('Stand-collar uniform', '立领制服 · 男性05', 'aghaaad',
      CampusPortraitTheme.school),
  m06('Stand-collar uniform', '立领制服 · 男性06', 'abhfccd',
      CampusPortraitTheme.school),
  f11('Hospital wear', '病号服', 'gahdcef', CampusPortraitTheme.other),
  m15('Loop tie', '环扣领带', 'aghfeed', CampusPortraitTheme.other),
  f05('Kimono', '和风女生', 'abhfced', CampusPortraitTheme.japanese),
  m04('Kimono', '和风男生', 'aghfccd', CampusPortraitTheme.japanese),
  m07Black('Yukata · dark hair', '浴衣男生 · 黑发', 'cagfeeb',
      CampusPortraitTheme.japanese),
  m07White('Yukata · white hair', '浴衣男生 · 白发', 'cagfeeb',
      CampusPortraitTheme.japanese),
  f09Black('Yukata · dark hair', '浴衣女生 · 黑发', 'abhfced',
      CampusPortraitTheme.japanese),
  f09White('Yukata · white hair', '浴衣女生 · 白发', 'abhfced',
      CampusPortraitTheme.japanese);

  const CampusPortraitLook(this.english, this.chinese, this._frames,
      [this.theme = CampusPortraitTheme.casual]);

  final String english, chinese;
  final CampusPortraitTheme theme;

  // Authored frame letters for calm, smile, joy, fatigue, sadness, anger and surprise.
  final String _frames;

  bool get isWoman => name.startsWith('f');

  String asset(CampusPortraitFrame frame) =>
      'assets/ui/wataokiba/$name-${frame.name}.png';

  CampusPortraitFrame frameFor(CampusExpression expression) {
    final mood = switch (expression) {
      CampusExpression.neutral ||
      CampusExpression.talk ||
      CampusExpression.focused ||
      CampusExpression.seriousSmile =>
        0,
      CampusExpression.laugh ||
      CampusExpression.happySmile ||
      CampusExpression.happyLaugh ||
      CampusExpression.blushHappyLaugh ||
      CampusExpression.blushHappySmile ||
      CampusExpression.challengingLaugh ||
      CampusExpression.triumphant =>
        2,
      CampusExpression.tired ||
      CampusExpression.resignedSmile ||
      CampusExpression.resignedLaugh ||
      CampusExpression.sweat ||
      CampusExpression.sweatTalk ||
      CampusExpression.worriedSweat ||
      CampusExpression.worriedSweatTalk =>
        3,
      CampusExpression.sad ||
      CampusExpression.sadTalk ||
      CampusExpression.sadSmile ||
      CampusExpression.sadLaugh ||
      CampusExpression.dismayed ||
      CampusExpression.moved =>
        4,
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
        5,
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
        6,
      _ => 1,
    };
    return CampusPortraitFrame.values[_frames.codeUnitAt(mood) - 97];
  }
}
