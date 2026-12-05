import 'package:flutter/material.dart';

import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_portrait.dart';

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
  Widget build(BuildContext context) => Positioned.fill(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: _visible ? 1 : 0,
          child: ColoredBox(
            color: gameInk.withValues(alpha: .24),
            child: SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  offset: _visible ? Offset.zero : const Offset(0, .18),
                  child: Container(
                    key: const ValueKey('campus-dialogue-overlay'),
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height - 72,
                    ),
                    decoration: BoxDecoration(
                      color: panelInk,
                      border: Border.all(color: cardLine),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: ColoredBox(
                                  color: panelLift,
                                  child: CampusPortrait(
                                    size: 92,
                                    appearance: widget.appearance,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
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
                                        context.choose(
                                          widget.scene.speakerNameEn,
                                          widget.scene.speakerNameZh,
                                        ),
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
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: Text(line,
                                            style:
                                                const TextStyle(height: 1.42)),
                                      ),
                                  ],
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
                              revealedChance:
                                  _revealedRiskChances[choice.choiceId],
                              insightItem:
                                  CampusShopEngine.firstRiskInsightConsumable(
                                      widget.run),
                              onReveal: _feedback == null && choice.isRisky
                                  ? () => _revealRisk(choice)
                                  : null,
                              onPressed: _feedback == null
                                  ? () => _choose(choice)
                                  : null,
                            ),
                          ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(children: [
        SizedBox(
          width: double.infinity,
          child: river
              ? FilledButton(
                  key: ValueKey(choice.choiceId),
                  style: FilledButton.styleFrom(
                    backgroundColor: gameInk,
                    foregroundColor: panelInk,
                    side: const BorderSide(color: sky, width: 1.5),
                  ),
                  onPressed: onPressed,
                  child: Text(context.choose(choice.labelEn, choice.labelZh)),
                )
              : OutlinedButton(
                  key: ValueKey(choice.choiceId),
                  style: OutlinedButton.styleFrom(backgroundColor: panelInk),
                  onPressed: onPressed,
                  child: Text(context.choose(choice.labelEn, choice.labelZh)),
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
      if (choice.isRisky)
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: Wrap(spacing: 8, runSpacing: 4, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: alert,
                border: Border.all(color: gameInk),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                revealedChance == null
                    ? context.choose('Risky', '有点冒险')
                    : context.choose(
                        '${(revealedChance! * 100).round()}% success',
                        '成功率 ${(revealedChance! * 100).round()}%',
                      ),
                style: const TextStyle(
                    color: gameInk, fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
            if (revealedChance == null && insightItem != null)
              TextButton.icon(
                key: ValueKey('reveal-risk-${choice.choiceId}'),
                onPressed: onReveal,
                icon: const Icon(Icons.visibility_rounded, size: 16),
                label: Text(context.choose(
                  'Use ${insightItem!.nameEn}',
                  '用 1 个「${insightItem!.nameZh}」看胜率',
                )),
              ),
          ]),
        ),
    ]);
  }
}
