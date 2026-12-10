import 'package:flutter/material.dart';

import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/models/campus_appearance.dart';
import 'campus_portrait.dart';

/// A settlement supplies its own resting mood; animation lives in the shared portrait.
class CampusDialogueOutcomePortrait extends StatelessWidget {
  const CampusDialogueOutcomePortrait({
    super.key,
    required this.size,
    required this.appearance,
    required this.expression,
    required this.outcome,
  });

  final double size;
  final CampusAppearance appearance;
  final CampusExpression expression;
  final DialogueRiskOutcome? outcome;

  @override
  Widget build(BuildContext context) {
    final look = appearance.look;
    final failure = campusDialogueOutcomeHasFailureMood(outcome, expression);
    final mood = CampusPortraitMood.fromExpression(expression);
    final hasOutcomeMood = failure
        ? switch (mood) {
            CampusPortraitMood.sad || CampusPortraitMood.tired ||
            CampusPortraitMood.angry || CampusPortraitMood.surprised => true,
            _ => false,
          }
        : switch (mood) {
            CampusPortraitMood.smile || CampusPortraitMood.openSmile ||
            CampusPortraitMood.joy => true,
            _ => false,
          };
    final baseFrame = hasOutcomeMood
        ? campusReactionFrame(look, expression)
        : failure
            ? look.frameForMood(CampusPortraitMood.sad)
            : look.welcomeSmileFrame;
    return CampusHalfPortrait(
      key: ValueKey(('settlement-portrait', outcome, expression)),
      size: size,
      resultHeight: size,
      appearance: appearance,
      baseFrame: baseFrame,
      cheerful: !failure,
      variationFrames: failure
          ? [
              look.frameForMood(CampusPortraitMood.sad),
              look.frameForMood(CampusPortraitMood.tired),
            ]
          : look.happyPortraitFrames.toList(),
      hitKey: const ValueKey('dialogue-outcome-portrait-head-hit'),
    );
  }
}

bool campusDialogueOutcomeHasFailureMood(
  DialogueRiskOutcome? outcome,
  CampusExpression face,
) {
  if (outcome == DialogueRiskOutcome.miss ||
      outcome == DialogueRiskOutcome.nearMiss) {
    return true;
  }
  return switch (face) {
    CampusExpression.sad ||
    CampusExpression.sadTalk ||
    CampusExpression.angry ||
    CampusExpression.angryTalk ||
    CampusExpression.flustered ||
    CampusExpression.flusteredLaugh ||
    CampusExpression.flusteredSmile ||
    CampusExpression.flusteredTalk ||
    CampusExpression.scared ||
    CampusExpression.scaredLaugh ||
    CampusExpression.scaredSmile ||
    CampusExpression.scaredTalk ||
    CampusExpression.sweat ||
    CampusExpression.sweatLaugh ||
    CampusExpression.sweatSmile ||
    CampusExpression.sweatTalk ||
    CampusExpression.furious ||
    CampusExpression.furiousTalk ||
    CampusExpression.furiousLaugh ||
    CampusExpression.furiousLaughClosed ||
    CampusExpression.furiousSmile ||
    CampusExpression.furiousSmileClosed ||
    CampusExpression.furiousPoliteLaugh ||
    CampusExpression.furiousPoliteSmile ||
    CampusExpression.embarrassedLaughClosed ||
    CampusExpression.embarrassedSmileClosed =>
      true,
    _ => false,
  };
}
