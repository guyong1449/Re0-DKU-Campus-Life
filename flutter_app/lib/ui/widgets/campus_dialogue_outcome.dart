import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/engine/campus_requirements.dart' show campusEventEpigraphFor;
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_character_fx_palette.dart';
import 'campus_dialogue_outcome_details.dart';
import 'campus_dialogue_outcome_portrait.dart';
import 'campus_dialogue_outcome_settlement.dart';
import 'campus_dialogue_settlement_view_data.dart';
import 'campus_event_contact.dart';
import 'campus_event_scene.dart' show CampusSettlementSprite;

class CampusDialogueOutcome extends StatelessWidget {
  const CampusDialogueOutcome({
    super.key,
    required this.message,
    required this.settlement,
    required this.contact,
    required this.contactRun,
    this.sceneId = '',
    this.outline,
    required this.appearance,
    required this.onContinue,
  });

  final String message;
  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun contactRun;
  final String sceneId;
  final Color? outline;
  DialogueRiskOutcome? get outcome => settlement.risk?.outcome;
  final CampusAppearance appearance;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    const motion = Duration(milliseconds: 150);
    final card = TweenAnimationBuilder<double>(
      key: const ValueKey('dialogue-feedback-card'),
      duration: motion,
      curve: Curves.linear,
      tween: Tween(begin: 0, end: 1),
      builder: (context, progress, child) {
        final visual = _outcomeCardVisual(outcome, progress);
        return Opacity(
          opacity: visual.opacity,
          child: Transform.translate(
            offset: Offset(visual.dx, visual.dy),
            child: Transform.scale(
              scale: visual.scale,
              child: Container(
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 6),
                decoration: BoxDecoration(
                  color: panelInk,
                  border: Border.all(color: outline ?? cardLine),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Semantics(
        liveRegion: true,
        child: Builder(builder: (context) {
          final body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder<double>(
                duration: motion,
                curve: Curves.easeOutCubic,
                tween: Tween(begin: 0, end: 1),
                builder: (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    key: const ValueKey('dialogue-outcome-state-slide'),
                    offset: Offset(-24 * (1 - progress), 0),
                    child: child,
                  ),
                ),
                child: CampusDialogueOutcomeStateBar(outcome: outcome),
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                key: const ValueKey('dialogue-player-smile-motion'),
                duration: campusDialogueFaceDuration,
                tween: Tween(begin: 0, end: 1),
                builder: (context, phase, _) {
                  final glide = Curves.easeOutCubic.transform(phase);
                  final face = settlement.expression;
                  final failure = campusDialogueOutcomeHasFailureMood(
                    outcome,
                    face,
                  );
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 6, 10),
                              child: Text(
                                message,
                                key: const ValueKey('dialogue-feedback'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: eventInk,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional.bottomCenter,
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(top: 2, bottom: 2),
                                child: IgnorePointer(
                                  child: CampusSettlementSprite(
                                    key: const ValueKey(
                                        'dialogue-settlement-sprite'),
                                    appearance: appearance,
                                    expression: face,
                                    size: const Size(48, 52),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Opacity(
                        opacity: glide,
                        child: Transform.translate(
                          key: const ValueKey('dialogue-player-reaction-slide'),
                          offset: Offset(28 * (1 - glide) - 8, 0),
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.bottomCenter,
                            children: [
                              if (!failure)
                                Positioned(
                                  left: -20,
                                  right: -18,
                                  top: -18,
                                  bottom: -8,
                                  child: ClipRect(
                                    child: CampusSettlementMoodLayer(
                                      key: const ValueKey(
                                          'dialogue-portrait-stars'),
                                      miss: false,
                                      look: appearance.look,
                                      appearance: appearance,
                                      seed: appearance.look.index * 37 +
                                          face.index * 13,
                                    ),
                                  ),
                                ),
                              CampusDialogueOutcomePortrait(
                                key: const ValueKey('dialogue-player-reaction'),
                                size: 126,
                                appearance: appearance,
                                expression: face,
                                outcome: outcome,
                              ),
                              if (failure)
                                Positioned.fill(
                                  child: CampusSettlementMoodLayer(
                                    key: const ValueKey('dialogue-miss-mood'),
                                    miss: true,
                                    look: appearance.look,
                                    seed: appearance.look.index * 37 +
                                        face.index * 13,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (!settlement.exhaustedBeforeAction &&
                  campusEventEpigraphFor(sceneId) != null)
                Builder(builder: (context) {
                  final epigraph = campusEventEpigraphFor(sceneId)!;
                  final quoteText =
                      context.choose(epigraph.quoteEn, epigraph.quoteZh);
                  final sourceText =
                      context.choose(epigraph.sourceEn, epigraph.sourceZh);
                  return Container(
                    key: const ValueKey('dialogue-event-epigraph'),
                    margin: const EdgeInsets.only(top: 6, bottom: 4),
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    decoration: BoxDecoration(
                      color: panelLift.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                      border: Border(
                        left: BorderSide(
                          color: (outline ?? seafoam).withValues(alpha: 0.72),
                          width: 3,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          quoteText,
                          style: const TextStyle(
                            color: eventInk,
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            height: 1.45,
                          ),
                        ),
                        if (sourceText.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 12,
                                height: 1,
                                color: softInk.withValues(alpha: 0.55),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  sourceText,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              CampusDialogueOutcomeSettlement(
                  settlement: settlement, contact: contact, run: contactRun),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.zero,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: const ValueKey('dialogue-continue'),
                      onPressed: onContinue,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text(CampusTerms.continueAction),
                    ),
                  ),
                ),
              ),
            ],
          );
          return Scrollable.maybeOf(context) == null
              ? SingleChildScrollView(child: body)
              : body;
        }),
      ),
    );
    return card;
  }
}

({double opacity, double scale, double dx, double dy}) _outcomeCardVisual(
    DialogueRiskOutcome? outcome, double progress) {
  final reveal = Curves.easeOutCubic.transform(progress);
  final shake = switch (outcome) {
    DialogueRiskOutcome.nearMiss => 1.2,
    DialogueRiskOutcome.miss => 2.0,
    _ => 0.0,
  };
  return (
    opacity: reveal,
    scale: 1 +
        (outcome == DialogueRiskOutcome.success ? .012 : 0) *
            math.sin(progress * math.pi),
    dx: math.sin(progress * math.pi * 6) * shake * (1 - progress),
    dy: 4 * (1 - reveal),
  );
}
