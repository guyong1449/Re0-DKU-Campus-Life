import 'package:flutter/material.dart';

import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_item_sources.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';
import 'campus_portrait.dart';
import 'campus_event_contact.dart';

class CampusDialogueOverlay extends StatefulWidget {
  const CampusDialogueOverlay({
    super.key,
    required this.scene,
    required this.run,
    required this.appearance,
    required this.onChoice,
    this.intro,
    this.contact,
    this.costForChoice,
    this.onUseItem,
    this.onRiskInsight,
  });

  final DialogueScene scene;
  final CampusRun run;
  final CampusAppearance appearance;
  final String? intro;
  final CampusEventContact? contact;
  final List<String> Function(DialogueChoice)? costForChoice;
  final Future<bool> Function(String)? onUseItem;
  final Future<bool> Function(String itemId, String sceneId, String choiceId)?
      onRiskInsight;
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
  DialogueChoice? _selectedChoice;
  DialogueRiskResolution? _selectedRisk;
  bool _submitting = false;
  bool _usingItem = false;

  Future<void> _useItem(String id) async {
    if (_usingItem || _feedback != null) return;
    setState(() => _usingItem = true);
    try {
      await widget.onUseItem!(id);
    } finally {
      if (mounted) setState(() => _usingItem = false);
    }
  }

  bool _hasInsight(DialogueChoice choice) =>
      CampusShopEngine.hasRiskInsight(widget.run, widget.scene.sceneId, choice.choiceId);
  final _outcomeAnchor = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  void _choose(DialogueChoice choice) {
    final risk = resolveDialogueRisk(
      widget.run,
      choice,
      insightBoosted: _hasInsight(choice),
    );
    setState(() {
      _selectedChoice = choice;
      _selectedRisk = risk;
      _feedback = risk == null
          ? context.choose(choice.resultTextEn, choice.resultTextZh)
          : context.choose(risk.feedbackEn, risk.feedbackZh);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final result = _outcomeAnchor.currentContext;
      if (mounted && result != null) {
        Scrollable.ensureVisible(
          result,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Future<void> _continue() async {
    final choice = _selectedChoice;
    if (choice == null || _submitting) return;
    setState(() {
      _submitting = true;
      _visible = false;
    });
    if (!MediaQuery.disableAnimationsOf(context)) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
    }
    if (mounted) await widget.onChoice(choice, _selectedRisk);
  }

  Future<void> _revealRisk(DialogueChoice choice) async {
    final item = CampusShopEngine.firstRiskInsightConsumable(widget.run);
    if (_usingItem || _feedback != null || item == null || _hasInsight(choice)) return;
    final sceneId = widget.scene.sceneId;
    final dispatch = widget.onRiskInsight;
    setState(() => _usingItem = true);
    try {
      if (dispatch == null) {
        CampusShopEngine.revealRisk(widget.run, item.id, sceneId, choice.choiceId);
      } else {
        await dispatch(item.id, sceneId, choice.choiceId);
      }
    } finally {
      if (mounted) setState(() => _usingItem = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.contact ?? campusEventContact(widget.run, widget.scene);
    final speaker = campusContactDisplayName(contact.name, context.isChinese);
    final style = campusPersonStyle(widget.run, contact.styleKey);
    final bond = contact.bond;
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
                if (widget.intro case final intro?)
                  if (intro.isNotEmpty &&
                      !(context.isChinese
                              ? widget.scene.linesZh
                              : widget.scene.linesEn)
                          .contains(intro))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child:
                            Text(intro, style: const TextStyle(color: softInk)),
                      ),
                    ),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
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
                if (_feedback case final feedback?)
                  _DialogueOutcome(
                    key: _outcomeAnchor,
                    message: feedback,
                    outcome: _selectedRisk?.outcome,
                    appearance: widget.appearance,
                    onContinue: _submitting ? null : _continue,
                  ),
                if (_feedback == null &&
                    widget.onUseItem != null &&
                    widget.run.consumables.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      children: [
                        for (final entry in widget.run.consumables.entries)
                          if (entry.value > 0)
                            if (campusItemsById[entry.key] case final item?)
                              ActionChip(
                                key: ValueKey('campus-event-use-${item.id}'),
                                avatar:
                                    const Icon(Icons.bolt_rounded, size: 15),
                                label: Text(context.choose(
                                  'Use ${item.nameEn} · ${entry.value}',
                                  '用${item.nameZh} · ${entry.value}',
                                )),
                                onPressed: _usingItem || _feedback != null
                                    ? null
                                    : () => _useItem(item.id),
                              ),
                      ],
                    ),
                  ),
                if (_feedback == null)
                  for (final choice in widget.scene.choices)
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: _DialogueChoiceButton(
                      choice: choice,
                      costs: widget.costForChoice?.call(choice),
                      revealedChance: _hasInsight(choice)
                            ? dialogueRiskSuccessChance(widget.run, choice, insightBoosted: true)
                            : null,
                      insightItem: CampusShopEngine.firstRiskInsightConsumable(
                          widget.run),
                      onReveal:
                          _feedback == null && !_usingItem && choice.isRisky
                              ? () => _revealRisk(choice)
                              : null,
                      onPressed: _feedback == null && !_usingItem
                          ? () => _choose(choice)
                          : null,
                    ),
                  ),
              ]),
            ),
          ),
        ));
  }
}

class _DialogueOutcome extends StatelessWidget {
  const _DialogueOutcome({
    super.key,
    required this.message,
    required this.outcome,
    required this.appearance,
    required this.onContinue,
  });

  final String message;
  final DialogueRiskOutcome? outcome;
  final CampusAppearance appearance;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);
    final expression = switch (outcome) {
      DialogueRiskOutcome.miss => CampusExpression.sad,
      DialogueRiskOutcome.nearMiss => CampusExpression.resignedSmile,
      DialogueRiskOutcome.success => CampusExpression.happySmile,
      null => CampusExpression.smile,
    };
    return TweenAnimationBuilder<double>(
      key: const ValueKey('dialogue-feedback-card'),
      duration: motion,
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, (1 - progress) * 6),
          child: child,
        ),
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 14, color: cardLine),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    message,
                    key: const ValueKey('dialogue-feedback'),
                    style: const TextStyle(color: gameInk, height: 1.4),
                  ),
                ),
                const SizedBox(width: 6),
                ClipRect(
                  child: CampusPortrait(
                    key: const ValueKey('dialogue-player-reaction'),
                    size: 100,
                    appearance: appearance,
                    expression: expression,
                    resultFraming: true,
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const ValueKey('dialogue-continue'),
                onPressed: onContinue,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(context.choose('Continue', '继续')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogueChoiceButton extends StatelessWidget {
  const _DialogueChoiceButton({
    required this.choice,
    this.costs,
    required this.revealedChance,
    required this.insightItem,
    required this.onReveal,
    required this.onPressed,
  });

  final DialogueChoice choice;
  final List<String>? costs;
  final double? revealedChance;
  final CampusItem? insightItem;
  final VoidCallback? onReveal;
  final VoidCallback? onPressed;

  Widget _withDailyDrop(BuildContext context, Widget title) {
    final source = campusDailyItemSources[choice.choiceId];
    final drop = campusItemsById[source?.itemId];
    if (drop == null) return title;
    final available = campusCanClaimDailyDrop(run, drop.id);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        Text(
          available
              ? context.choose('+1 ${drop.nameEn}', '+1 ${drop.nameZh}')
              : context.choose('Collected this week', '本周已领'),
          key: ValueKey('daily-drop-${choice.choiceId}'),
          style: TextStyle(color: available ? seafoam : softInk),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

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
    final title = costs == null
        ? Text(label)
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, textAlign: TextAlign.center),
                Text(
                  costs!.isEmpty
                      ? context.choose('No cost', '无消耗')
                      : costs!.join(' · '),
                  key: ValueKey('campus-choice-cost-${choice.choiceId}'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: costs!.isEmpty ? softInk : energyAccent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          );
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
                  child: _withDailyDrop(context, title),
                )
              : OutlinedButton(
                  key: ValueKey(choice.choiceId),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: riskFill,
                    side: BorderSide(color: riskColor, width: 1.5),
                  ),
                  onPressed: onPressed,
                  child: _withDailyDrop(context, title),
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
