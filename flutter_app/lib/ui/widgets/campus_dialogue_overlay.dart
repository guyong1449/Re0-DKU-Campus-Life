import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_portrait.dart';

class CampusDialogueOverlay extends StatefulWidget {
  const CampusDialogueOverlay({
    super.key,
    required this.scene,
    required this.appearance,
    required this.onChoice,
  });

  final DialogueScene scene;
  final CampusAppearance appearance;
  final ValueChanged<DialogueChoice> onChoice;

  @override
  State<CampusDialogueOverlay> createState() => _CampusDialogueOverlayState();
}

class _CampusDialogueOverlayState extends State<CampusDialogueOverlay> {
  bool _visible = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  Future<void> _choose(DialogueChoice choice) async {
    setState(() =>
        _feedback = context.choose(choice.resultTextEn, choice.resultTextZh));
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    setState(() => _visible = false);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (mounted) widget.onChoice(choice);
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
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(line,
                                          style: const TextStyle(height: 1.42)),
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
      );
}

class _DialogueChoiceButton extends StatelessWidget {
  const _DialogueChoiceButton({required this.choice, required this.onPressed});

  final DialogueChoice choice;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final river = choice.choiceId.startsWith('if_stage3_enter:');
    return Stack(children: [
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
            child: Text('物品 · ${campusItemsById[itemId]?.nameZh ?? itemId}',
                style: const TextStyle(color: seafoam, fontSize: 10)),
          ),
        ),
    ]);
  }
}
