import 'package:flutter/material.dart';

import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';

class CampusDialogueOverlay extends StatefulWidget {
  const CampusDialogueOverlay({
    super.key,
    required this.scene,
    required this.run,
    required this.appearance,
    required this.onChoice,
  });

  final DialogueScene scene;
  final CampusRun run;
  final CampusAppearance appearance;
  final Future<void> Function(
    DialogueChoice choice,
    DialogueRiskResolution? risk,
  ) onChoice;

  @override
  State<CampusDialogueOverlay> createState() => _CampusDialogueOverlayState();
}

class _CampusDialogueOverlayState extends State<CampusDialogueOverlay> {
  bool _visible = false;
  String? _feedback;
  final _revealedRiskChances = <String, double>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  Future<void> _choose(DialogueChoice choice) async {
    final risk = resolveDialogueRisk(
      widget.run,
      choice,
      insightBoosted: _revealedRiskChances.containsKey(choice.choiceId),
    );
    setState(() => _feedback = risk == null
        ? context.choose(choice.resultTextEn, choice.resultTextZh)
        : context.choose(risk.feedbackEn, risk.feedbackZh));
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    setState(() => _visible = false);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (mounted) await widget.onChoice(choice, risk);
  }

  void _revealRisk(DialogueChoice choice) {
    final item = CampusShopEngine.firstRiskInsightConsumable(widget.run);
    if (item == null ||
        !CampusShopEngine.consumeForRiskInsight(widget.run, item.id)) {
      return;
    }
    setState(() {
      _revealedRiskChances[choice.choiceId] = dialogueRiskSuccessChance(
        widget.run,
        choice,
        insightBoosted: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final speaker = context.choose(
      widget.scene.speakerNameEn,
      widget.scene.speakerNameZh,
    );
    final style = campusDialogueSpeakerStyle(
      widget.run,
      widget.scene.speakerNameEn,
      widget.scene.speakerNameZh,
    );
    final bond =
        style.faculty || style.ta ? CampusBond.mentor : CampusBond.friendship;
    return AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: _visible ? 1 : 0,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          offset: _visible ? Offset.zero : const Offset(0, .08),
          child: Container(
            key: const ValueKey('campus-dialogue-overlay'),
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: panelInk,
              border: Border.all(color: cardLine),
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: seafoam,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            speaker,
                            style: const TextStyle(
                              color: panelInk,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        for (final line in (context.isChinese
                                ? widget.scene.linesZh
                                : widget.scene.linesEn)
                            .take(2))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(line,
                                style: const TextStyle(height: 1.42)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: panelLift,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: CampusContactAvatar(
                      bond,
                      size: 68,
                      npc: style,
                      facingLeft: true,
                      expressionTag: widget.scene.expressionTag,
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                if (_feedback != null)
                  AnimatedOpacity(
                    opacity: _feedback == null ? 0 : 1,
                    duration: const Duration(milliseconds: 120),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _feedback!,
                        key: const ValueKey('dialogue-feedback'),
                        style: const TextStyle(
                          color: sand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                for (final choice in widget.scene.choices)
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: _DialogueChoiceButton(
                      choice: choice,
                      revealedChance: _revealedRiskChances[choice.choiceId],
                      insightItem: CampusShopEngine.firstRiskInsightConsumable(
                          widget.run),
                      onReveal: _feedback == null && choice.isRisky
                          ? () => _revealRisk(choice)
                          : null,
                      onPressed:
                          _feedback == null ? () => _choose(choice) : null,
                    ),
                  ),
              ]),
            ),
          ),
        ));
  }
}

class _DialogueChoiceButton extends StatelessWidget {
  const _DialogueChoiceButton({
    required this.choice,
    required this.revealedChance,
    required this.insightItem,
    required this.onReveal,
    required this.onPressed,
  });

  final DialogueChoice choice;
  final double? revealedChance;
  final CampusItem? insightItem;
  final VoidCallback? onReveal;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final river = choice.choiceId.startsWith('if_stage3_enter:');
    final chance = revealedChance == null
        ? null
        : context.choose(
            '${(revealedChance! * 100).round()}% success',
            '成功率 ${(revealedChance! * 100).round()}%',
          );
    final riskColor = !choice.isRisky
        ? seafoam
        : choice.riskBaseChance < .5
            ? alert
            : sand;
    final riskFill = !choice.isRisky
        ? panelInk
        : Color.alphaBlend(riskColor.withValues(alpha: .22), panelInk);
    final label = context.choose(choice.labelEn, choice.labelZh);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(children: [
        SizedBox(
          width: double.infinity,
          child: river
              ? FilledButton(
                  key: ValueKey(choice.choiceId),
                  style: FilledButton.styleFrom(
                    backgroundColor: riskFill,
                    foregroundColor: gameInk,
                    side: BorderSide(color: riskColor, width: 1.5),
                  ),
                  onPressed: onPressed,
                  child: Text(label),
                )
              : OutlinedButton(
                  key: ValueKey(choice.choiceId),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: riskFill,
                    side: BorderSide(color: riskColor, width: 1.5),
                  ),
                  onPressed: onPressed,
                  child: Text(label),
                ),
        ),
        if (choice.requiredItemId case final itemId?)
          Positioned(
            right: 8,
            top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: panelLift,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                  '${context.choose('Item', '物品')} · '
                  '${context.isChinese ? campusItemsById[itemId]?.nameZh ?? itemId : campusItemsById[itemId]?.nameEn ?? itemId}',
                  style: const TextStyle(color: seafoam, fontSize: 10)),
            ),
          ),
      ]),
      if (choice.isRisky && (revealedChance != null || insightItem != null))
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 3),
          child: TextButton.icon(
            key: ValueKey('reveal-risk-${choice.choiceId}'),
            onPressed: revealedChance == null ? onReveal : null,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              foregroundColor: revealedChance == null ? riskColor : seafoam,
              disabledForegroundColor: seafoam,
              backgroundColor: revealedChance == null
                  ? riskColor.withValues(alpha: .08)
                  : seafoam.withValues(alpha: .10),
            ),
            icon: Icon(
              revealedChance == null
                  ? Icons.visibility_rounded
                  : Icons.check_circle_outline_rounded,
              size: 15,
            ),
            label: Text(
              chance ??
                  context.choose(
                    'Use 1 ${insightItem!.nameEn} to reveal odds',
                    '用 1 个「${insightItem!.nameZh}」看胜率',
                  ),
              style: const TextStyle(fontSize: 11.5),
            ),
          ),
        ),
    ]);
  }
}
