import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dialogue_choice_widgets.dart';
import 'campus_dialogue_outcome.dart';
import 'campus_dialogue_settlement_view_data.dart';
import 'campus_event_contact.dart';
import 'campus_event_scene.dart'
    show CampusContactPortraitView, CampusNpcStyle, campusPersonStyle;
import 'campus_role_badge.dart';

export 'campus_dialogue_drop_dialog.dart' show showCampusDroppedItemsDialog;
export 'campus_dialogue_settlement_view_data.dart' show CampusDialogueSettlement;

/// Derives the display [CampusRoleKind] for a resolved [CampusEventContact]
/// in the context of [run].
CampusRoleKind campusContactRoleKind(
  CampusRun run,
  CampusEventContact contact,
) {
  final person = run.person(contact.id);
  final isRoommate = run.isCurrentRoommate(contact.id);
  final isCrush = person.isCrush || contact.bond == CampusBond.romance;
  return switch (contact.bond) {
    CampusBond.romance => CampusRoleKind.crush,
    CampusBond.mentor => CampusRoleKind.mentor,
    CampusBond.club => CampusRoleKind.club,
    CampusBond.friendship => isRoommate
        ? CampusRoleKind.roommate
        : isCrush
            ? CampusRoleKind.crush
            : run.hasMetClassmate(contact.id)
                ? CampusRoleKind.friend
                : CampusRoleKind.classmate,
  };
}

class CampusDialogueOverlay extends StatefulWidget {
  const CampusDialogueOverlay({
    super.key,
    required this.scene,
    required this.run,
    required this.appearance,
    required this.onChoice,
    this.onContinue,
    this.resultMotionPending = false,
    this.title,
    this.intro,
    this.contact,
    this.contactStyle,
    this.castResolved = false,
    this.previewForChoice,
    this.canChoose,
    this.settlement,
    this.onUseItem,
    this.sparkSuppliesAvailable = false,
  });

  final DialogueScene scene;
  final CampusRun run;
  final CampusAppearance appearance;
  final String? title, intro;
  final VoidCallback? onContinue;
  final bool resultMotionPending;
  final CampusEventContact? contact;
  final CampusNpcStyle? contactStyle;
  final bool castResolved;
  final CampusChoicePreview Function(DialogueChoice)? previewForChoice;
  final bool Function(DialogueChoice)? canChoose;
  final CampusDialogueSettlement? settlement;
  final Future<bool> Function(String)? onUseItem;
  final bool sparkSuppliesAvailable;
  final Future<CampusDialogueSettlement?> Function(
    DialogueChoice choice,
  ) onChoice;

  @override
  State<CampusDialogueOverlay> createState() => _CampusDialogueOverlayState();
}

class _CampusDialogueOverlayState extends State<CampusDialogueOverlay> {
  bool _visible = false;
  DialogueChoice? _selectedChoice;
  CampusDialogueSettlement? _settlement;
  bool _saveFailed = false;
  bool _submitting = false;
  int _unlockPulseToken = 0;
  Set<String> _unlockPulseChoices = const {};

  final _outcomeAnchor = GlobalKey();
  Timer? _entryUnlockTimer;

  bool _isAttributeUnlockGate(DialogueChoice choice) {
    const attributes = {'academic', 'tech', 'social', 'affinity'};
    return choice.requiredStats.isNotEmpty &&
        choice.requiredStats.keys.every(attributes.contains);
  }

  CampusEventContact? get _resolvedContact => widget.castResolved
      ? widget.contact
      : widget.contact ??
          (widget.scene.isIfScene
              ? null
              : campusEventContact(widget.run, widget.scene));

  void _scheduleInitialUnlockReveal() {
    _entryUnlockTimer?.cancel();
    if (_effectiveSettlement != null) return;
    final actorContactId = _resolvedContact?.id;
    final unlocked = {
      for (final choice in widget.scene.choices)
        if (_isAttributeUnlockGate(choice) &&
            choiceMeetsStatRequirements(
              widget.run,
              choice,
              sceneActorContactId: actorContactId,
            ))
          choice.choiceId,
    };
    if (unlocked.isEmpty) return;
    _entryUnlockTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted || _effectiveSettlement != null) return;
      setState(() {
        _unlockPulseChoices = unlocked;
        _unlockPulseToken++;
      });
    });
  }

  @override
  void didUpdateWidget(covariant CampusDialogueOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resultMotionPending && !widget.resultMotionPending) {
      _scrollToOutcome();
    } else if (!oldWidget.resultMotionPending && widget.resultMotionPending) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.resultMotionPending) return;
        final position = Scrollable.maybeOf(context)?.position;
        if (position != null) position.jumpTo(position.minScrollExtent);
      });
    }
    if (oldWidget.scene.sceneId != widget.scene.sceneId) {
      _unlockPulseChoices = const {};
      _scheduleInitialUnlockReveal();
    }
  }

  @override
  void dispose() {
    _entryUnlockTimer?.cancel();
    super.dispose();
  }

  CampusDialogueSettlement? get _effectiveSettlement =>
      widget.settlement ?? _settlement;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _visible = true);
        _scheduleInitialUnlockReveal();
      }
    });
  }

  Future<void> _choose(DialogueChoice choice) async {
    if (_submitting || _effectiveSettlement != null) return;
    CampusAudio.playChoiceTap();
    setState(() {
      _submitting = true;
      _selectedChoice = choice;
      _saveFailed = false;
    });
    try {
      final settlement = await widget.onChoice(choice);
      if (!mounted) return;
      setState(() {
        _settlement = widget.settlement == null ? settlement : null;
        _saveFailed = settlement == null;
      });
      if (settlement != null) _scrollToOutcome();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _scrollToOutcome() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.resultMotionPending) return;
      final result = _outcomeAnchor.currentContext;
      if (result != null && Scrollable.maybeOf(result) != null) {
        Scrollable.ensureVisible(result, alignment: .18);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final contact = _resolvedContact;
    final speaker = contact == null
        ? context.choose(
            widget.scene.speakerNameEn,
            widget.scene.speakerNameZh,
          )
        : campusContactDisplayName(contact.name, context.isChinese);
    final visible = _visible;
    final lines =
        context.isChinese ? widget.scene.linesZh : widget.scene.linesEn;
    final intro = widget.intro?.trim();
    final title =
        widget.title?.replaceFirst(RegExp(r'^(?:【[^】]+】|\[[^\]]+\])\s*'), '');
    final showSpeaker = contact != null &&
        speaker.trim().isNotEmpty &&
        speaker.trim().toLowerCase() != title?.trim().toLowerCase();
    final firstLine = lines.isEmpty ? '' : lines.first.trim();
    final sentenceEnd = RegExp(r'[。！？!?]|[.](?:\s|$)');
    final firstSentence = firstLine.split(sentenceEnd).first.trim();
    final showIntro = intro != null &&
        intro.isNotEmpty &&
        intro != firstLine &&
        intro.replaceFirst(RegExp(r'[。！？.!?]$'), '').trim() != firstSentence;
    if (_effectiveSettlement case final settlement?
        when _selectedChoice != null) {
      final choice = _selectedChoice!;
      final risk = settlement.risk;
      return CampusDialogueOutcome(
        key: _outcomeAnchor,
        message: context.choose(
          risk?.feedbackEn ?? choice.resultTextEn,
          risk?.feedbackZh ?? choice.resultTextZh,
        ),
        settlement: settlement,
        contact: contact,
        contactRun: widget.run,
        sceneId: widget.scene.sceneId,
        outline: widget.scene.sceneId.startsWith('weekly_class:')
            ? weeklyClassOutline
            : null,
        appearance: widget.appearance,
        onContinue: widget.onContinue,
      );
    }
    final contactStyle = widget.castResolved
        ? widget.contactStyle
        : (widget.contactStyle ??
                (contact == null
                    ? null
                    : campusPersonStyle(widget.run, contact.styleKey)))
            ?.avoidingPlayerLook(widget.appearance.look);
    final dialogueBody = Column(mainAxisSize: MainAxisSize.min, children: [
      if (showIntro)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(intro, style: const TextStyle(color: eventInk)),
          ),
        ),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showSpeaker) ...[
                Wrap(
                  spacing: 9,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Builder(builder: (context) {
                      final person = widget.run.person(contact.id);
                      final customRole = person.customRole;
                      final hasCustomRole = customRole != null;
                      final roleKind = campusContactRoleKind(widget.run, contact);
                      final roleLabel = hasCustomRole
                          ? customRole.trim()
                          : roleKind.defaultLabel;
                      final showNamedRole = speaker.trim().isNotEmpty &&
                          speaker.trim().toLowerCase() !=
                              roleLabel.trim().toLowerCase();
                      return Wrap(
                        spacing: 9,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          showNamedRole
                              ? CampusRoleBadge(
                                  key: const ValueKey(
                                      'campus-dialogue-speaker-role'),
                                  kind: hasCustomRole
                                      ? CampusRoleKind.custom
                                      : roleKind,
                                  label: roleLabel,
                                  accentOverride: roleKind.ink,
                                  mistOverride: roleKind.mist,
                                  iconOverride: roleKind.icon,
                                  fontSize: 11.5,
                                  iconSize: 12.5,
                                )
                              : CampusTag.stat(
                                  stat: 'academic',
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  radius: 30,
                                  child: Text(
                                    speaker,
                                    style: const TextStyle(
                                      color: seafoam,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                          if (showNamedRole)
                            Text(
                              speaker,
                              key: const ValueKey(
                                  'campus-dialogue-speaker-name'),
                              style: campusHeading.copyWith(
                                  color: eventInk, fontSize: 16),
                            ),
                        ],
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 9),
              ],
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(line,
                      style: const TextStyle(color: eventInk, height: 1.42)),
                ),
            ],
          ),
        ),
        if (contact != null && contactStyle != null) ...[
          const SizedBox(width: 9),
          Container(
            key: const ValueKey('campus-dialogue-contact-avatar'),
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: panelLift,
              borderRadius: BorderRadius.circular(15),
            ),
            clipBehavior: Clip.antiAlias,
            child: CampusContactPortraitView(
              contact.bond,
              size: 72,
              borderRadius: 15,
              npc: contactStyle,
              facingLeft: true,
              expressionTag: widget.scene.expressionTag,
            ),
          ),
        ],
      ]),
      const SizedBox(height: 10),
      if (_saveFailed)
        Semantics(
          liveRegion: true,
          child: Text(
            context.choose('Result could not be saved. Choose again to retry.',
                '结果保存失败，重新选择即可重试'),
            style: const TextStyle(color: alert),
          ),
        ),
      for (final choice in widget.scene.choices)
        Builder(builder: (context) {
          final choiceAllowed = (widget.canChoose?.call(choice) ?? true) &&
              choiceMeetsStatRequirements(
                widget.run,
                choice,
                sceneActorContactId: contact?.id,
              );
          return Padding(
            padding: const EdgeInsets.only(top: 7),
            child: CampusDialogueChoiceButton(
              scene: widget.scene,
              choice: choice,
              run: widget.run,
              preview: widget.previewForChoice?.call(choice) ??
                  CampusStatPreviewEngine.previewChoice(
                    widget.run,
                    widget.scene,
                    choice,
                    actorContactId: contact?.id,
                  ),
              actorContactId: contact?.id,
              chance: choice.isRisky
                  ? dialogueRiskSuccessChance(
                      widget.run,
                      choice,
                      sceneActorContactId: contact?.id,
                    )
                  : null,
              locked: !choiceAllowed,
              onPressed: choiceAllowed && !_submitting
                  ? () => _choose(choice)
                  : null,
              unlockPulse: _unlockPulseChoices.contains(choice.choiceId)
                  ? _unlockPulseToken
                  : 0,
            ),
          );
        }),
    ]);
    return AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: visible ? 1 : 0,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          offset: visible ? Offset.zero : const Offset(0, .08),
          child: Container(
            key: const ValueKey('campus-dialogue-overlay'),
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: eventPaper,
              border: Border.all(color: cardLine),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Scrollable.maybeOf(context) == null
                ? SingleChildScrollView(child: dialogueBody)
                : dialogueBody,
          ),
        ));
  }
}
