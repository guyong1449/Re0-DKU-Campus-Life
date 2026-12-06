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
      _ =>
        spriteExpressionForMood(CampusPortraitMood.fromExpression(expression)),
    };
