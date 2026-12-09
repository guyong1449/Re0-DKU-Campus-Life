import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_requirements.dart' show campusEventEpigraphFor;
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_spark_engine.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/engine/campus_achievement_engine.dart';
import 'campus_character_fx_palette.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_item_sources.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_spark_context.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart'
    show
        CampusContactAvatar,
        CampusNpcStyle,
        CampusSettlementSprite,
        campusPersonStyle;
import 'campus_item_bonuses.dart';
import 'campus_stat_value.dart';
import 'campus_item_icon.dart' show CampusProductIcon, campusItemRarityAccent;
import 'campus_portrait.dart';
import 'campus_event_contact.dart';
import 'campus_option_card.dart';

part 'campus_dialogue_outcome.dart';
part 'campus_dialogue_outcome_details.dart';
part 'campus_dialogue_choice_widgets.dart';
part 'campus_dialogue_drop_dialog.dart';
part 'campus_dialogue_fx.dart';

String _sparkStat(BuildContext context, String stat) {
  final pair = CampusSharedCopy.statNames[stat];
  if (pair != null) return context.choose(pair.$1, pair.$2);
  return context.choose('Affinity', '好感度');
}

class CampusDialogueSettlement {
  const CampusDialogueSettlement({
    this.choiceId,
    this.expression = CampusExpression.neutral,
    this.choiceChanges = const {},
    this.choiceRecovery = 0,
    this.exhaustedBeforeAction = false,
    this.actionChanges = const {},
    this.weekChanges = const {},
    this.drops = const [],
    this.risk,
    this.spark,
    this.sparkBreakdown,
    this.sparkGains = const {},
    this.wellRestedBuff = false,
    this.showSparkTip = false,
    this.surprise = false,
    this.weeklyClassBuff,
    this.weeklyClassBuffKind,
    this.dropSourceDomain,
    this.achievements = const [],
    this.affinityChange = 0,
    this.giftItemId,
    this.rewardsRun,
  });

  final String? choiceId;
  final CampusExpression expression;
  final Map<String, int> choiceChanges, actionChanges, weekChanges;
  final int choiceRecovery;
  final bool exhaustedBeforeAction;
  final List<(String, int)> drops;
  final DialogueRiskResolution? risk;
  final String? spark;
  final CampusSparkBreakdown? sparkBreakdown;
  final Map<String, (int, int)> sparkGains;
  final bool wellRestedBuff;
  final bool showSparkTip;
  final bool surprise;
  final (String, String)? weeklyClassBuff;
  final WeeklyClassBuff? weeklyClassBuffKind;
  final (String, String)? dropSourceDomain;
  final List<AchievementUnlockToast> achievements;
  final int affinityChange;
  final String? giftItemId;
  final CampusRun? rewardsRun;
}

class CampusDialogueOverlay extends StatefulWidget {
  const CampusDialogueOverlay({
    super.key,
    required this.scene,
    required this.run,
    required this.appearance,
    required this.onChoice,
    this.onContinue,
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
  bool _usingItem = false;
  int _unlockPulseToken = 0;
  Set<String> _unlockPulseChoices = const {};

  Future<void> _useItem(String id) async {
    if (_usingItem || _submitting || _settlement != null ||
        !CampusShopEngine.canUseConsumable(widget.run, id)) {
      return;
    }
    final lockedBefore = {
      for (final choice in widget.scene.choices)
        if (!choiceMeetsStatRequirements(widget.run, choice)) choice.choiceId,
    };
    setState(() => _usingItem = true);
    var changed = false;
    try {
      changed = await widget.onUseItem!(id);
    } catch (_) {
      changed = false;
    }
    if (!mounted) return;
    final unlocked = changed
        ? {
            for (final choice in widget.scene.choices)
              if (lockedBefore.contains(choice.choiceId) &&
                  choiceMeetsStatRequirements(widget.run, choice))
                choice.choiceId,
          }
        : <String>{};
    setState(() {
      _usingItem = false;
      if (unlocked.isNotEmpty) {
        _unlockPulseChoices = unlocked;
        _unlockPulseToken++;
      }
    });
    if (unlocked.isNotEmpty) {
      CampusAudio.feedbackForChoiceUnlock();
    } else if (changed) {
      CampusAudio.playChoiceTap();
    }
  }

  bool _itemUnlocksChoice(CampusItem item) {
    final pending = widget.scene.choices.where((choice) =>
        choice.hasStatRequirements &&
        !choiceMeetsStatRequirements(widget.run, choice));
    if (pending.isEmpty) return false;
    final trial = CampusRun.fromJson(widget.run.toJson());
    return CampusShopEngine.useConsumable(trial, item.id) &&
        pending.any((choice) => choiceMeetsStatRequirements(trial, choice));
  }

  Widget _supply(BuildContext context, CampusItem item,
      {required bool helpful}) {
    final energyDelta = item.statModifiers['energy'] ?? 0;
    final canUse = CampusShopEngine.canUseConsumable(widget.run, item.id);
    final effects = consumableModifierValues(item);
    final name = context.choose(item.nameEn, item.nameZh);
    final lowEnergy = energyDelta < 0 && widget.run.energy < -energyDelta;
    final tooltip = [
      name,
      if (lowEnergy) context.choose('Not enough energy', '精力不足'),
    ].join(' · ');
    return _UsefulSupplyGlow(
      active: helpful,
      child: Tooltip(
        message: tooltip,
        child: ActionChip(
          key: ValueKey('campus-event-use-${item.id}'),
          avatar: CampusProductIcon(item: item, size: 18),
          label: Wrap(
            spacing: 5,
            runSpacing: 3,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [Text(name), ...effects],
          ),
          onPressed: _usingItem || _submitting || !canUse
              ? null : () => _useItem(item.id),
        ),
      ),
    );
  }

  final _outcomeAnchor = GlobalKey();
  final _choicePanel = GlobalKey();
  double? _pendingPanelHeight;
  Timer? _entryUnlockTimer;

  bool _isAttributeUnlockGate(DialogueChoice choice) {
    const attributes = {'academic', 'tech', 'social', 'affinity'};
    return choice.requiredStats.isNotEmpty &&
        choice.requiredStats.keys.every(attributes.contains);
  }

  void _scheduleInitialUnlockReveal() {
    _entryUnlockTimer?.cancel();
    if (_effectiveSettlement != null) return;
    final unlocked = {
      for (final choice in widget.scene.choices)
        if (_isAttributeUnlockGate(choice) &&
            choiceMeetsStatRequirements(widget.run, choice))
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
    if (_submitting || _usingItem || _effectiveSettlement != null) return;
    CampusAudio.playChoiceTap();
    final renderBox = _choicePanel.currentContext?.findRenderObject();
    _pendingPanelHeight =
        renderBox is RenderBox && renderBox.hasSize ? renderBox.size.height : null;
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
      if (settlement != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final result = _outcomeAnchor.currentContext;
          if (mounted && result != null && Scrollable.maybeOf(result) != null) {
            Scrollable.ensureVisible(result, alignment: .18);
          }
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.castResolved
        ? widget.contact
        : widget.contact ??
            (widget.scene.isIfScene
                ? null
                : campusEventContact(widget.run, widget.scene));
    final isRoommate = contact?.id == 'roommate';
    final speaker = contact == null
        ? context.choose(
            widget.scene.speakerNameEn,
            widget.scene.speakerNameZh,
          )
        : campusContactDisplayName(contact.name, context.isChinese);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final visible = reduced || _visible;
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
      return _DialogueOutcome(
        key: _outcomeAnchor,
        message: settlement.exhaustedBeforeAction
            ? context.choose(
                'Not enough energy to finish. The week ends here.',
                '精力不够完成这次行动，本周到此结束。',
              )
            : context.choose(
                risk?.feedbackEn ?? choice.resultTextEn,
                risk?.feedbackZh ?? choice.resultTextZh,
              ),
        settlement: settlement,
        contact: contact,
        contactRun: widget.run,
        sceneId: widget.scene.sceneId,
        outline: widget.scene.sceneId.startsWith('weekly_class:')
            ? const Color(0xffa5cbed)
            : null,
        appearance: widget.appearance,
        onContinue: widget.onContinue,
      );
    }
    if (_submitting) {
      return SizedBox(
        key: const ValueKey('campus-dialogue-saving'),
        height: _pendingPanelHeight ?? 48,
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(context.choose('Saving…', '正在保存…'),
              style: const TextStyle(color: softInk)),
        ),
      );
    }
    final contactStyle = widget.castResolved
        ? widget.contactStyle
        : widget.contactStyle ??
            (contact == null
                ? null
                : campusPersonStyle(widget.run, contact.styleKey,
                    playerLook: widget.appearance.look));
    final supplies = [
      for (final entry in widget.run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    final helpful = {
      for (final item in supplies)
        if (_itemUnlocksChoice(item)) item.id
    };
    final visibleSupplies = supplies.where((item) =>
        helpful.contains(item.id) || (widget.sparkSuppliesAvailable &&
        ((item.statModifiers['sparkIgnitionPercent'] ?? 0) > 0 ||
         (item.statModifiers['sparkIgnitionMultiplierPoints'] ?? 0) > 0)));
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
                      final roleLabel = isRoommate
                          ? context.choose('Roommate', '室友')
                          : context.choose(
                              contact.bond.label.$1 == 'Friendship'
                                  ? 'Friend'
                                  : contact.bond.label.$1,
                              contact.bond.label.$2,
                            );
                      final showNamedRole = speaker.trim().isNotEmpty &&
                          speaker.trim().toLowerCase() !=
                              roleLabel.trim().toLowerCase();
                      return Wrap(
                        spacing: 9,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: academicMist,
                              border: Border.all(
                                  color: seafoam.withValues(alpha: .35)),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              showNamedRole ? roleLabel : speaker,
                              key: showNamedRole
                                  ? const ValueKey(
                                      'campus-dialogue-speaker-role')
                                  : null,
                              style: const TextStyle(
                                color: seafoam,
                                fontWeight: FontWeight.w800,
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
            child: CampusContactAvatar(
              contact.bond,
              size: 68,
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
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: _DialogueChoiceButton(
            scene: widget.scene,
            choice: choice,
            run: widget.run,
            preview: widget.previewForChoice?.call(choice),
            chance: choice.isRisky
                ? dialogueRiskSuccessChance(widget.run, choice)
                : null,
            onPressed: !_usingItem &&
                    !_submitting &&
                    (widget.canChoose?.call(choice) ?? true) &&
                    choiceMeetsStatRequirements(widget.run, choice)
                ? () => _choose(choice)
                : null,
            unlockPulse: _unlockPulseChoices.contains(choice.choiceId)
                ? _unlockPulseToken
                : 0,
          ),
        ),
      if (widget.onUseItem != null && visibleSupplies.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 5,
          children: [
            for (final item in visibleSupplies)
              _supply(context, item, helpful: helpful.contains(item.id)),
          ],
        ),
      ],
    ]);
    return AnimatedOpacity(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 180),
        opacity: visible ? 1 : 0,
        child: AnimatedSlide(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 240),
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
            child: KeyedSubtree(
              key: _choicePanel,
              child: Scrollable.maybeOf(context) == null
                  ? SingleChildScrollView(child: dialogueBody)
                  : dialogueBody,
            ),
          ),
        ));
  }
}
