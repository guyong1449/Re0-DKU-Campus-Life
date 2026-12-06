import '../models/campus_appearance.dart';

enum CampusFaceBeat { arrival, success, nearMiss, miss }

const campusFacePalettes = <String, List<CampusExpression>>{
  'quiet': [
    CampusExpression.neutral,
    CampusExpression.talk,
    CampusExpression.focused,
    CampusExpression.seriousSmile,
    CampusExpression.seriousLaugh,
  ],
  'warm': [
    CampusExpression.smile,
    CampusExpression.laugh,
    CampusExpression.happySmile,
    CampusExpression.happyLaugh,
    CampusExpression.refreshed,
    CampusExpression.triumphant,
    CampusExpression.moved,
  ],
  'shy': [
    CampusExpression.blush,
    CampusExpression.blushTalk,
    CampusExpression.blushSmile,
    CampusExpression.blushLaugh,
    CampusExpression.blushHappySmile,
    CampusExpression.blushHappyLaugh,
  ],
  'competitive': [
    CampusExpression.challengingSmile,
    CampusExpression.challengingLaugh,
  ],
  'awkward': [
    CampusExpression.flustered,
    CampusExpression.flusteredTalk,
    CampusExpression.flusteredSmile,
    CampusExpression.flusteredLaugh,
    CampusExpression.embarrassedSmileClosed,
    CampusExpression.embarrassedLaughClosed,
    CampusExpression.resignedSmile,
    CampusExpression.resignedLaugh,
  ],
  'pressure': [
    CampusExpression.sweat,
    CampusExpression.sweatTalk,
    CampusExpression.sweatSmile,
    CampusExpression.sweatLaugh,
    CampusExpression.worriedSweat,
    CampusExpression.worriedSweatTalk,
    CampusExpression.tired,
  ],
  'alarmed': [
    CampusExpression.scared,
    CampusExpression.scaredTalk,
    CampusExpression.scaredSmile,
    CampusExpression.scaredLaugh,
    CampusExpression.surprised,
    CampusExpression.surprisedTalk,
    CampusExpression.surprisedSmile,
    CampusExpression.surprisedLaugh,
  ],
  'conflict': [
    CampusExpression.angry,
    CampusExpression.angryTalk,
    CampusExpression.furious,
    CampusExpression.furiousTalk,
    CampusExpression.furiousLaugh,
    CampusExpression.furiousLaughClosed,
    CampusExpression.furiousSmile,
    CampusExpression.furiousSmileClosed,
    CampusExpression.furiousPoliteLaugh,
    CampusExpression.furiousPoliteSmile,
  ],
  'sad': [
    CampusExpression.sad,
    CampusExpression.sadTalk,
    CampusExpression.sadSmile,
    CampusExpression.sadLaugh,
    CampusExpression.dismayed,
  ],
};

List<CampusExpression> campusReactionCandidates(
    String sceneId, String expressionTag, CampusFaceBeat beat) {
  final scene = '$sceneId $expressionTag'.toLowerCase();
  bool has(List<String> words) => words.any(scene.contains);
  final conflict = has(['angry', 'furious', 'rival', 'clash', 'protest']);
  final romance = has(['date', 'crush', 'romance', 'blush']);
  final alarm = has(['scared', 'surpris', 'alarm', 'blackout', 'crisis']);
  final pressure =
      has(['sweat', 'deadline', 'lab', 'research', 'exam', 'queue']);
  final competition = has(['game', 'match', 'tournament', 'contest']);
  return switch (beat) {
    CampusFaceBeat.arrival => campusFacePalettes[romance
        ? 'shy'
        : alarm
            ? 'alarmed'
            : pressure
                ? 'quiet'
                : 'warm']!,
    CampusFaceBeat.success => campusFacePalettes[romance
        ? 'shy'
        : competition
            ? 'competitive'
            : 'warm']!,
    CampusFaceBeat.nearMiss => campusFacePalettes[conflict
        ? 'conflict'
        : alarm
            ? 'alarmed'
            : pressure
                ? 'pressure'
                : 'awkward']!,
    CampusFaceBeat.miss => campusFacePalettes[conflict
        ? 'conflict'
        : alarm
            ? 'alarmed'
            : pressure
                ? 'pressure'
                : 'sad']!,
  };
}

CampusExpression campusReactionFace(
    String sceneId, String expressionTag, CampusFaceBeat beat, int seed) {
  final pool = campusReactionCandidates(sceneId, expressionTag, beat);
  final salt =
      sceneId.codeUnits.fold(0, (n, code) => (n * 31 + code) & 0x7fffffff);
  return pool[(salt + seed) % pool.length];
}

CampusPortraitFrame campusReactionFrame(
        CampusPortraitLook look, CampusExpression expression) =>
    look.frameFor(expression);

const campusDialogueFaceDuration = Duration(milliseconds: 580);
