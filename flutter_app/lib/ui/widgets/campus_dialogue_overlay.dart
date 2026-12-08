import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_spark_engine.dart';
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

String _sparkFactor(int points) => (points / 100)
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'0$'), '')
    .replaceFirst(RegExp(r'\.0$'), '');

String _sparkStat(BuildContext context, String stat) {
  final pair = CampusSharedCopy.statNames[stat];
  if (pair != null) return context.choose(pair.$1, pair.$2);
  return context.choose('Affinity', '好感度');
}

class CampusDialogueSettlement {
  const CampusDialogueSettlement({
    this.expression = CampusExpression.neutral,
    this.choiceChanges = const {},
    this.choiceRecovery = 0,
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
    this.dropSourceDomain,
    this.achievements = const [],
    this.affinityChange = 0,
    this.giftItemId,
    this.rewardsRun,
  });

  final CampusExpression expression;
  final Map<String, int> choiceChanges, actionChanges, weekChanges;
  final int choiceRecovery;
  final List<(String, int)> drops;
  final DialogueRiskResolution? risk;
  final String? spark;
  final CampusSparkBreakdown? sparkBreakdown;
  final Map<String, (int, int)> sparkGains;
  final bool wellRestedBuff;
  final bool showSparkTip;
  final bool surprise;
  final (String, String)? weeklyClassBuff;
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
    if (_usingItem || _settlement != null) return;
    final lockedBefore = {
      for (final choice in widget.scene.choices)
        if (!choiceMeetsStatRequirements(widget.run, choice)) choice.choiceId,
    };
    setState(() => _usingItem = true);
    var changed = false;
    try {
      changed = await widget.onUseItem!(id);
    } catch (_) {
      if (mounted) setState(() => _usingItem = false);
      rethrow;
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
    final labels = [
      for (final (stat, en, zh) in const [
        ('energy', 'Energy', '精力'),
        ('academic', 'Academic', '学业'),
        ('tech', 'Skill', '技能'),
        ('social', 'Social', '人际'),
        ('money', 'Money', '金钱'),
        ('sparkIgnitionPercent', 'Spark', '火花'),
      ])
        if ((item.statModifiers[stat] ?? 0) > 0)
          context.choose(
              '$en +${item.statModifiers[stat]}${stat == 'sparkIgnitionPercent' ? '%' : ''}',
              '$zh +${item.statModifiers[stat]}${stat == 'sparkIgnitionPercent' ? '%' : ''}'),
      if ((item.statModifiers['sparkIgnitionMultiplierPoints'] ?? 0) > 0)
        context.choose(
            'Spark +${_sparkFactor(item.statModifiers['sparkIgnitionMultiplierPoints']!)}×',
            '火花 +${_sparkFactor(item.statModifiers['sparkIgnitionMultiplierPoints']!)}×'),
    ];
    final name = context.choose(item.nameEn, item.nameZh);
    final summary = labels.isEmpty ? name : '$name · ${labels.first}';
    return _UsefulSupplyGlow(
      active: helpful,
      child: Tooltip(
        message: labels.isEmpty ? name : '$name (${labels.join(' · ')})',
        child: ActionChip(
          key: ValueKey('campus-event-use-${item.id}'),
          avatar: CampusProductIcon(item: item, size: 18),
          label: Text(summary),
          onPressed: _usingItem || _submitting ? null : () => _useItem(item.id),
        ),
      ),
    );
  }

  final _outcomeAnchor = GlobalKey();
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
    final contact = widget.scene.isIfScene
        ? null
        : widget.castResolved
            ? widget.contact
            : widget.contact ?? campusEventContact(widget.run, widget.scene);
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
        message: context.choose(
          risk?.feedbackEn ?? choice.resultTextEn,
          risk?.feedbackZh ?? choice.resultTextZh,
        ),
        settlement: settlement,
        contact: contact,
        contactRun: widget.run,
        outline: widget.scene.sceneId.startsWith('weekly_class:')
            ? const Color(0xffa5cbed)
            : null,
        appearance: widget.appearance,
        onContinue: widget.onContinue,
      );
    }
    if (_submitting) {
      return const SizedBox(
        key: ValueKey('campus-dialogue-saving'),
        height: 48,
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
      if (widget.onUseItem != null && helpful.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 5,
          children: [
            for (final item in supplies)
              if (helpful.contains(item.id))
                _supply(context, item, helpful: true),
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
            child: Scrollable.maybeOf(context) == null
                ? SingleChildScrollView(child: dialogueBody)
                : dialogueBody,
          ),
        ));
  }
}

class _DialogueOutcome extends StatelessWidget {
  const _DialogueOutcome({
    super.key,
    required this.message,
    required this.settlement,
    required this.contact,
    required this.contactRun,
    this.outline,
    required this.appearance,
    required this.onContinue,
  });

  final String message;
  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun contactRun;
  final Color? outline;
  DialogueRiskOutcome? get outcome => settlement.risk?.outcome;
  final CampusAppearance appearance;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final motion = reduced
        ? Duration.zero
        : switch (outcome) {
            DialogueRiskOutcome.success => const Duration(milliseconds: 420),
            DialogueRiskOutcome.nearMiss => const Duration(milliseconds: 680),
            DialogueRiskOutcome.miss => const Duration(milliseconds: 500),
            null => const Duration(milliseconds: 280),
          };
    final card = TweenAnimationBuilder<double>(
      key: const ValueKey('dialogue-feedback-card'),
      duration: motion,
      curve: Curves.linear,
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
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
                tween: Tween(begin: reduced ? 1 : 0, end: 1),
                builder: (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    key: const ValueKey('dialogue-outcome-state-slide'),
                    offset: Offset(-24 * (1 - progress), 0),
                    child: child,
                  ),
                ),
                child: _OutcomeStateBar(outcome: outcome),
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                key: const ValueKey('dialogue-player-smile-motion'),
                duration: reduced ? Duration.zero : campusDialogueFaceDuration,
                tween: Tween(begin: reduced ? 1 : 0, end: 1),
                builder: (context, phase, _) {
                  final glide = Curves.easeOutCubic.transform(phase);
                  final face = settlement.expression;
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
                              if (!_isFailureMood(outcome, face))
                                Positioned(
                                  left: -8,
                                  right: -6,
                                  top: -10,
                                  bottom: 4,
                                  child: ClipRect(
                                    child: CampusSettlementMoodLayer(
                                      key: const ValueKey(
                                          'dialogue-portrait-stars'),
                                      miss: false,
                                      look: appearance.look,
                                      seed: appearance.look.index * 37 +
                                          face.index * 13,
                                    ),
                                  ),
                                ),
                              _AnimatedOutcomePortrait(
                                key: const ValueKey('dialogue-player-reaction'),
                                size: 126,
                                appearance: appearance,
                                expression: face,
                                outcome: outcome,
                              ),
                              if (_isFailureMood(outcome, face))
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
              _SettlementDetails(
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
                      label: const Text('Continue'),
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

bool _isFailureMood(DialogueRiskOutcome? outcome, CampusExpression face) {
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

class _SettlementDetails extends StatelessWidget {
  const _SettlementDetails(
      {required this.settlement, required this.contact, required this.run});

  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun run;

  static const _statOrder = ['academic', 'tech', 'social', 'money', 'energy'];

  Map<String, int> _mergedActionChanges() {
    final totals = <String, int>{};
    void addAll(Map<String, int> source) {
      for (final entry in source.entries) {
        if (entry.value == 0) continue;
        totals.update(entry.key, (v) => v + entry.value,
            ifAbsent: () => entry.value);
      }
    }

    addAll(settlement.actionChanges);
    addAll(settlement.choiceChanges);
    if (settlement.choiceRecovery > 0) {
      totals.update('energy', (v) => v + settlement.choiceRecovery,
          ifAbsent: () => settlement.choiceRecovery);
    }
    final ordered = <String, int>{};
    for (final stat in _statOrder) {
      final v = totals.remove(stat);
      if (v != null && v != 0 && !settlement.sparkGains.containsKey(stat)) {
        ordered[stat] = v;
      }
    }
    for (final entry in totals.entries) {
      if (entry.value != 0 && !settlement.sparkGains.containsKey(entry.key)) {
        ordered[entry.key] = entry.value;
      }
    }
    return ordered;
  }

  int? _statBefore(String stat, int delta) {
    final after = switch (stat) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'money' => run.money,
      'energy' => run.energy,
      _ => null,
    };
    if (after == null) return null;
    final weekDelta = settlement.weekChanges[stat] ?? 0;
    return after - weekDelta - delta;
  }

  @override
  Widget build(BuildContext context) {
    final mergedChanges = _mergedActionChanges();
    final hasContactAffinity = contact != null &&
        settlement.affinityChange != 0 &&
        !settlement.choiceChanges.containsKey('affinity') &&
        !settlement.actionChanges.containsKey('affinity');
    final hasAnyDelta = mergedChanges.isNotEmpty ||
        hasContactAffinity ||
        settlement.spark != null ||
        settlement.sparkGains.isNotEmpty;
    return Column(
      key: const ValueKey('campus-action-delta'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAnyDelta)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10),
            child: Wrap(
              key: const ValueKey('dialogue-outcome-deltas'),
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (settlement.spark case final spark?)
                  _SparkBurstBadge(
                    key: const ValueKey('campus-inspired-result'),
                    label: context.choose('Spark ×$spark', '火花 ×$spark'),
                    accent: sparkAccent,
                    onTap: settlement.sparkBreakdown == null
                        ? null
                        : () => _showSparkBreakdown(
                              context, settlement.sparkBreakdown!),
                  ),
                if (settlement.spark != null &&
                    settlement.sparkGains.isNotEmpty)
                  for (final entry in settlement.sparkGains.entries)
                    Builder(builder: (_) {
                      final before = _statBefore(entry.key, entry.value.$2);
                      final text = before != null
                          ? (entry.key == 'money'
                              ? '¥$before + ${entry.value.$2}'
                              : '$before + ${entry.value.$2}')
                          : '+${entry.value.$2}';
                      return _OutcomeDeltaPill(
                        key: ValueKey('dialogue-delta-${entry.key}'),
                        label:
                            '${_sparkStat(context, entry.key)} +${entry.value.$2}',
                        displayText: text,
                        stat: entry.key,
                        value: entry.value.$2,
                      );
                    }),
                for (final (i, entry) in mergedChanges.entries.indexed)
                  _StaggeredSettlementReveal(
                    delayMs: i * 55,
                    child: _OutcomeDeltaPill(
                      key: ValueKey('dialogue-delta-${entry.key}'),
                      label: _OutcomeDeltaPills.statLabel(
                          context, entry.key, entry.value),
                      stat: entry.key,
                      value: entry.value,
                      beforeValue: _statBefore(entry.key, entry.value),
                    ),
                  ),
                if (hasContactAffinity)
                  _StaggeredSettlementReveal(
                    delayMs: mergedChanges.length * 55,
                    child: _SettlementTag(
                      key: const ValueKey('campus-event-affinity'),
                      fill: socialClayMist.withValues(alpha: .85),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            campusContactDisplayName(
                                contact!.name, context.isChinese),
                            style: const TextStyle(
                              color: eventInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(CampusStatMark.affinity.icon,
                              size: 13.5, color: CampusStatMark.affinity.color),
                          const SizedBox(width: 3),
                          Text(
                            '${settlement.affinityChange > 0 ? '+' : ''}${settlement.affinityChange}',
                            style: TextStyle(
                              color: CampusStatMark.affinity.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (settlement.weekChanges.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.choose('Week settlement', '本周结算'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                _OutcomeDeltaPills(
                  changes: settlement.weekChanges,
                  includeWrapperKey: false,
                ),
              ],
            ),
          ),
        if (!hasAnyDelta &&
            settlement.weekChanges.isEmpty &&
            settlement.drops.isEmpty)
          Text(context.choose('No stat change', '本次数值无变化')),
        if (settlement.weeklyClassBuff case final buff?)
          _StaggeredSettlementReveal(
            delayMs: 140,
            child: _SettlementTag(
              key: const ValueKey('weekly-class-settlement-buff'),
              margin: const EdgeInsets.only(bottom: 6),
              fill: academicMist.withValues(alpha: .85),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: seafoam.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up_rounded,
                            size: 12, color: seafoam),
                        const SizedBox(width: 3),
                        Text(
                          context.choose('Buff', '增益'),
                          style: const TextStyle(
                            color: seafoam,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      context.choose(buff.$1, buff.$2),
                      style: const TextStyle(
                        color: eventInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (settlement.wellRestedBuff)
          _StaggeredSettlementReveal(
            delayMs: 140,
            child: _SettlementTag(
              key: const ValueKey('well-rested-settlement-buff'),
              margin: const EdgeInsets.only(bottom: 6),
              fill: sparkMist.withValues(alpha: .92),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: sparkAccent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up_rounded,
                            size: 12, color: sparkAccent),
                        const SizedBox(width: 3),
                        Text(
                          context.choose('Buff', '增益'),
                          style: const TextStyle(
                            color: sparkAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.choose(
                            'Well Rested · Next ${CampusBalanceConfig.wellRestedActionCount} actions Spark +${(CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round()}%',
                            '精神饱满 · 下周前 ${CampusBalanceConfig.wellRestedActionCount} 次行动火花 +${(CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round()}%',
                          ),
                          style: const TextStyle(
                            color: eventInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.choose(
                            'Rested after at most ${CampusBalanceConfig.deepRestMaxActions} action(s)',
                            '本周行动不超过 ${CampusBalanceConfig.deepRestMaxActions} 次时早休触发',
                          ),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 10.5,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (settlement.drops.isNotEmpty)
          _StaggeredSettlementReveal(
            delayMs: settlement.weeklyClassBuff != null ? 210 : 140,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  context.choose('Obtained', '本次获得'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        Column(
          key: settlement.surprise
              ? const ValueKey('campus-surprise-drop')
              : null,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, (id, amount)) in settlement.drops.indexed)
              if (campusItemsById[id] case final item?)
                _StaggeredSettlementReveal(
                  delayMs: (settlement.weeklyClassBuff != null ? 260 : 180) +
                      index * 130,
                  child: _LootDropJuiceCard(
                    rarity: item.rarity,
                    surprise: settlement.surprise,
                    seed: index * 31 + id.hashCode,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => showCampusDroppedItemsDialog(
                          context, [(id, amount)],
                          contact: contact),
                      child: Container(
                        key: ValueKey('campus-event-drop-$id'),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            panelInk,
                            campusItemRarityAccent(item.rarity),
                            item.rarity == CampusItemRarity.common ? .09 : .15,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: campusItemRarityAccent(item.rarity)
                                .withValues(alpha: .72),
                            width: item.rarity == CampusItemRarity.common
                                ? 1.15
                                : 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            CampusProductIcon(item: item, size: 18),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.choose(item.nameEn, item.nameZh),
                                    style: const TextStyle(
                                      color: eventInk,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                  if (id == settlement.giftItemId &&
                                      contact != null)
                                    Text(
                                      context.choose(
                                        'Gift from ${campusContactDisplayName(contact!.name, false)}',
                                        '${campusContactDisplayName(contact!.name, true)}赠',
                                      ),
                                      style: const TextStyle(
                                        color: softInk,
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: campusItemRarityAccent(item.rarity)
                                    .withValues(alpha: .14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '+$amount',
                                style: TextStyle(
                                  color: campusItemRarityAccent(item.rarity),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

class _StaggeredSettlementReveal extends StatelessWidget {
  const _StaggeredSettlementReveal({
    required this.delayMs,
    required this.child,
  });

  final int delayMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) return child;
    const animMs = 300;
    final totalMs = delayMs + animMs;
    final start = delayMs / totalMs;
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: totalMs),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) {
        final t = ((value - start) / (1 - start)).clamp(0.0, 1.0);
        final pop = Curves.easeOutBack.transform(t);
        final fade = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - fade)),
            child: Transform.scale(
              scale: .92 + .08 * pop,
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _OutcomeStateBar extends StatelessWidget {
  const _OutcomeStateBar({required this.outcome});

  final DialogueRiskOutcome? outcome;

  @override
  Widget build(BuildContext context) {
    final ink = switch (outcome) {
      DialogueRiskOutcome.success => seafoam,
      DialogueRiskOutcome.nearMiss => energyAccent,
      DialogueRiskOutcome.miss => alert,
      null => seafoam,
    };
    final label = switch (outcome) {
      DialogueRiskOutcome.success => context.choose('Success', '成功'),
      DialogueRiskOutcome.nearMiss => context.choose('Close call', '险胜'),
      DialogueRiskOutcome.miss => context.choose('Missed', '失手'),
      null => context.choose('Completed', '已完成'),
    };
    return Row(
      key: const ValueKey('dialogue-outcome-state'),
      children: [
        Container(
          width: 28,
          height: 4,
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            color: ink,
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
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

class _OutcomeDeltaPills extends StatelessWidget {
  const _OutcomeDeltaPills({
    required this.changes,
    this.includeWrapperKey = true,
  });

  final Map<String, int> changes;
  final bool includeWrapperKey;

  static String statLabel(BuildContext context, String stat, int value) {
    final amount = value > 0 ? '+$value' : '$value';
    if (stat == 'money') return value > 0 ? '+¥$value' : '-¥${value.abs()}';
    final mark = CampusStatMark.forKey(stat);
    final name = mark != null
        ? context.choose(mark.en, mark.zh)
        : stat == 'affinity'
            ? context.choose('Affinity', '好感')
            : stat;
    return '$amount $name';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      key: includeWrapperKey ? const ValueKey('dialogue-outcome-deltas') : null,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (i, entry) in changes.entries.indexed)
          _StaggeredSettlementReveal(
            delayMs: i * 55,
            child: _OutcomeDeltaPill(
              key: ValueKey('dialogue-delta-${entry.key}'),
              label: statLabel(context, entry.key, entry.value),
              stat: entry.key,
              value: entry.value,
            ),
          ),
      ],
    );
  }
}

/// Shared frame for settlement attributes, Spark, affinity, and buffs.
class _SettlementTag extends StatelessWidget {
  const _SettlementTag({
    super.key,
    required this.fill,
    required this.child,
    this.margin,
  });

  final Color fill;
  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xffa5cbed)),
        ),
        child: child,
      );
}

class _OutcomeDeltaPill extends StatelessWidget {
  const _OutcomeDeltaPill({
    super.key,
    required this.label,
    required this.stat,
    required this.value,
    this.beforeValue,
    this.displayText,
  });

  final String label;
  final String stat;
  final int value;
  final int? beforeValue;
  final String? displayText;

  @override
  Widget build(BuildContext context) {
    final accent = campusStatInk(stat);
    final fill = campusStatFill(stat);
    final mark = CampusStatMark.forKey(stat);
    final amountText = displayText ??
        (beforeValue != null
            ? (stat == 'money'
                ? (value > 0
                    ? '¥$beforeValue + $value'
                    : '¥$beforeValue − ${value.abs()}')
                : (value > 0
                    ? '$beforeValue + $value'
                    : '$beforeValue − ${value.abs()}'))
            : (stat == 'money'
                ? (value > 0 ? '+¥$value' : '−¥${value.abs()}')
                : (value > 0 ? '+$value' : '−${value.abs()}')));
    final iconData = mark?.icon;
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: _SettlementTag(
          fill: fill,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconData != null) ...[
                Icon(iconData, size: 13.5, color: accent),
                const SizedBox(width: 4),
              ],
              Text(
                mark != null ? amountText : label,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogueChoiceButton extends StatelessWidget {
  const _DialogueChoiceButton({
    required this.scene,
    required this.choice,
    required this.run,
    this.preview,
    required this.chance,
    required this.onPressed,
    this.unlockPulse = 0,
  });

  final DialogueScene scene;
  final DialogueChoice choice;
  final CampusRun run;
  final CampusChoicePreview? preview;
  final double? chance;
  final VoidCallback? onPressed;
  final int unlockPulse;

  String _statName(BuildContext context, String stat) => switch (stat) {
        'money' => 'Funds',
        'affinity' => 'Affinity',
        _ => CampusStatMark.forKey(stat)?.en ?? stat,
      };

  Widget _withDailyDrop(BuildContext context, Widget title) {
    final source = campusDailyItemSources[choice.choiceId];
    final drop = campusItemsById[source?.itemId];
    if (drop == null) return title;
    final available = campusCanClaimDailyDrop(run, drop.id);
    final badgeColor = available ? seafoam : softInk;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: title),
        const SizedBox(width: 8),
        Container(
          key: ValueKey('daily-drop-${choice.choiceId}'),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: available ? .12 : .08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: badgeColor.withValues(alpha: available ? .42 : .24),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                available
                    ? Icons.card_giftcard_rounded
                    : Icons.check_circle_outline_rounded,
                size: 12,
                color: badgeColor,
              ),
              const SizedBox(width: 4),
              Text(
                available
                    ? context.choose('+1 ${drop.nameEn}', '+1 ${drop.nameZh}')
                    : context.choose('Collected', '本周已领'),
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final river = choice.choiceId.startsWith('if_stage3_enter:');
    final statChecks = choiceStatChecks(run, choice);
    final unmetChecks = statChecks.where((check) => !check.met).toList();
    final statLocked = unmetChecks.isNotEmpty;
    final riskColor = _riskStatColor(choice.riskStat);
    final statLabel = _statName(context, choice.riskStat ?? '');
    final label = context.choose(choice.labelEn, choice.labelZh);
    final itemId = choice.requiredItemId;

    CampusStatDeltaItem iconDelta(
      String stat,
      int value, {
      bool drainsEnergy = false,
    }) {
      final amount = stat == 'money'
          ? (value > 0 ? '+¥$value' : '−¥${value.abs()}')
          : (value > 0 ? '+$value' : '−${value.abs()}');
      return (
        label: 'ICON:$stat:$amount',
        color: stat == 'energy' && value < 0 && drainsEnergy
            ? const Color(0xffd94b2b)
            : campusStatInk(stat),
        isBolt: false,
      );
    }

    final effectivePreview =
        preview ?? CampusStatPreviewEngine.previewChoice(run, scene, choice);
    final extraTextItems = <CampusStatDeltaItem>[
      for (final note in effectivePreview.extraNotes)
        (
          label: context.choose(note.$1, note.$2),
          color: softInk,
          isBolt: false,
        ),
    ];

    List<CampusStatDeltaItem> buildOrdered(
      Map<String, int> totals, {
      bool drainsEnergy = false,
    }) =>
        [
          for (final stat in campusStatDisplayOrder)
            if ((totals[stat] ?? 0) != 0)
              iconDelta(stat, totals[stat]!, drainsEnergy: drainsEnergy),
        ];

    final guaranteedItems = [
      ...buildOrdered(
        effectivePreview.guaranteed,
        drainsEnergy: effectivePreview.drainsEnergy,
      ),
      ...extraTextItems,
    ];
    final probabilisticItems = choice.isRisky
        ? buildOrdered(effectivePreview.onSuccess)
        : const <CampusStatDeltaItem>[];

    final choiceAccent = statLocked
        ? softInk
        : river
            ? const Color(0xff825aab)
            : choice.isRisky
                ? riskColor
                : const Color(0xff39845c);

    final Widget? trailingBadge = statLocked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, check) in unmetChecks.indexed) ...[
                if (i > 0) const SizedBox(height: 4),
                Container(
                  key: ValueKey(
                      'campus-choice-req-${choice.choiceId}-${check.stat}'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: panelInk,
                    border: Border.all(color: softInk.withValues(alpha: .42)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: softInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_statName(context, check.stat)} ${check.current}/${check.required}',
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          )
        : choice.isRisky
            ? _RiskChancePill(
                key: ValueKey('dialogue-risk-hint-${choice.choiceId}'),
                statLabel: statLabel,
                color: riskColor,
                chance: chance!,
              )
            : null;

    final hasMeta = guaranteedItems.isNotEmpty ||
        probabilisticItems.isNotEmpty ||
        itemId != null;

    final card = CampusOptionCard(
      key: ValueKey(choice.choiceId),
      accentColor: choiceAccent,
      locked: statLocked,
      onTap: statLocked ? null : onPressed,
      title: _withDailyDrop(
        context,
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: statLocked ? gameInk.withValues(alpha: .76) : gameInk,
            height: 1.32,
          ),
        ),
      ),
      meta: !hasMeta
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (guaranteedItems.isNotEmpty || probabilisticItems.isNotEmpty)
                  CampusStatDeltaRow(
                    key: guaranteedItems.isNotEmpty
                        ? ValueKey('campus-choice-cost-${choice.choiceId}')
                        : null,
                    guaranteed: guaranteedItems,
                    probabilistic: probabilisticItems,
                    muted: statLocked,
                    fontSize: 12,
                  ),
                if (itemId != null) ...[
                  if (guaranteedItems.isNotEmpty ||
                      probabilisticItems.isNotEmpty)
                    const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: panelLift,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${context.choose('Item', '物品')} · '
                      '${context.isChinese ? campusItemsById[itemId]?.nameZh ?? itemId : campusItemsById[itemId]?.nameEn ?? itemId}',
                      key: ValueKey('campus-choice-item-${choice.choiceId}'),
                      style: const TextStyle(
                        color: seafoam,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
      trailing: trailingBadge,
    );
    final accent = statChecks.isEmpty
        ? choiceAccent
        : campusStatInk(statChecks.first.stat);
    return unlockPulse <= 0 || MediaQuery.disableAnimationsOf(context)
        ? card
        : _UnlockedChoiceReveal(
            key: ValueKey('dialogue-choice-unlock-${choice.choiceId}'),
            token: unlockPulse,
            color: accent,
            child: card,
          );
  }
}

class _UnlockedChoiceReveal extends StatelessWidget {
  const _UnlockedChoiceReveal({
    super.key,
    required this.token,
    required this.color,
    required this.child,
  });

  final int token;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(('unlock-choice', token)),
      duration: const Duration(milliseconds: 900),
      tween: Tween(begin: 0, end: 1),
      child: child,
      builder: (context, progress, button) {
        if (progress >= 1) return button!;
        // 0.00..0.36: locked gray wash + lock wiggle
        // 0.36..0.68: lock opens + 4-point stars pop + gray -> green wash
        // 0.68..1.00: green wash fades smoothly to normal paper-white card
        final opened = progress >= 0.36;
        final grayColor = Color.lerp(panelLift, softInk, .10)!;
        final greenColor = Color.lerp(academicMist, seafoam, .24)!;
        Color washColor;
        if (progress < 0.32) {
          washColor = grayColor.withValues(alpha: 0.42);
        } else if (progress < 0.52) {
          final t = Curves.easeOutCubic.transform((progress - 0.32) / 0.20);
          washColor = Color.lerp(
            grayColor.withValues(alpha: 0.42),
            greenColor.withValues(alpha: 0.50),
            t,
          )!;
        } else {
          final t = Curves.easeOutCubic.transform((progress - 0.52) / 0.48);
          washColor = greenColor.withValues(alpha: 0.50 * (1.0 - t));
        }

        final shakeAngle =
            !opened ? math.sin((progress / 0.36) * math.pi * 5) * 0.24 : 0.0;
        final lockScale = opened && progress < 0.52
            ? 1.0 + 0.22 * math.sin(((progress - 0.36) / 0.16) * math.pi)
            : 1.0;
        final lockOpacity = progress < 0.66
            ? 1.0
            : (1.0 - (progress - 0.66) / 0.34).clamp(0.0, 1.0);
        final starT = opened ? ((progress - 0.36) / 0.56).clamp(0.0, 1.0) : 0.0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            button!,
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: washColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: 10,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Center(
                    child: SizedBox(
                      key: const ValueKey('dialogue-unlock-burst'),
                      width: 28,
                      height: 28,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          if (starT > 0 && starT < 1)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _UnlockStarsPainter(
                                  progress: starT,
                                  accent: color,
                                ),
                              ),
                            ),
                          Opacity(
                            opacity: lockOpacity,
                            child: Transform.rotate(
                              angle: shakeAngle,
                              child: Transform.scale(
                                scale: lockScale,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: opened ? academicMist : panelInk,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: (opened ? seafoam : softInk)
                                          .withValues(alpha: .55),
                                    ),
                                  ),
                                  child: Icon(
                                    opened
                                        ? Icons.lock_open_rounded
                                        : Icons.lock_rounded,
                                    size: 13.5,
                                    color: opened ? seafoam : softInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _UnlockStarsPainter extends CustomPainter {
  const _UnlockStarsPainter({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final burst = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - Curves.easeInQuad.transform(progress)).clamp(0.0, 1.0);
    if (fade <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final colors = [seafoam, eventGold, accent];
    const angles = [-2.55, -1.75, -0.75, 0.35, 1.45, 2.55];
    for (var i = 0; i < angles.length; i++) {
      final angle = angles[i];
      final dist = (10.0 + (i.isEven ? 11.0 : 7.5)) * burst;
      final pos =
          center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final r = (i.isEven ? 4.4 : 3.2) * (0.75 + 0.35 * (1.0 - progress));
      final star = Path()
        ..moveTo(pos.dx, pos.dy - r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - r)
        ..close();
      canvas.drawPath(
        star,
        Paint()
          ..color = colors[i % colors.length].withValues(alpha: fade * 0.92),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _UnlockStarsPainter old) =>
      old.progress != progress || old.accent != accent;
}

Color _riskStatColor(String? stat) => campusStatInk(stat ?? '');

class _RiskChancePill extends StatelessWidget {
  const _RiskChancePill(
      {super.key,
      required this.statLabel,
      required this.color,
      required this.chance});
  final String statLabel;
  final Color color;
  final double chance;

  @override
  Widget build(BuildContext context) {
    final percent = '${(chance * 100).round()}%';
    return Semantics(
      label: context.choose(
          '$statLabel success chance $percent', '$statLabel胜率 $percent'),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 4, 7, 4),
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: .08), panelInk),
          border: Border.all(color: color.withValues(alpha: .42)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.casino_outlined, size: 13, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '$statLabel · $percent',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: color, fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsefulSupplyGlow extends StatelessWidget {
  const _UsefulSupplyGlow({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return Container(
      key: const ValueKey('useful-supply-glow'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: seafoam.withValues(alpha: .62),
          width: 1.15,
        ),
      ),
      child: child,
    );
  }
}

Future<void> showCampusDroppedItemsDialog(
  BuildContext context,
  List<(String, int)> drops, {
  CampusEventContact? contact,
}) {
  final items = [
    for (final (id, amount) in drops)
      if (campusItemsById[id] case final item?) (item, amount),
  ];
  if (items.isEmpty) return Future<void>.value();
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-item-drop-dialog'),
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Row(
        children: [
          const Icon(Icons.card_giftcard_rounded, size: 18, color: seafoam),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              dialog.choose('Item obtained', '获得新物品'),
              style: campusHeading.copyWith(fontSize: 15.5),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Builder(builder: (context) {
                final (item, amount) = items[i];
                final accent = campusItemRarityAccent(item.rarity);
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: accent.withValues(alpha: .55),
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CampusProductIcon(item: item, size: 42),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              dialog.choose(item.nameEn, item.nameZh),
                              style: const TextStyle(
                                color: gameInk,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '+$amount',
                            style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            contact == null
                                ? Icons.auto_awesome_outlined
                                : contact.bond == CampusBond.mentor
                                    ? Icons.school_outlined
                                    : Icons.person_outline_rounded,
                            size: 13,
                            color: seafoam,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              contact != null
                                  ? dialog.choose(
                                      'From ${campusContactDisplayName(contact.name, false)}',
                                      '来自 ${campusContactDisplayName(contact.name, true)}',
                                    )
                                  : dialog.choose(
                                      'Campus activity drop',
                                      '校园活动掉落',
                                    ),
                              style: const TextStyle(
                                color: seafoam,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dialog.choose(
                          item.flavorTextEn.isNotEmpty
                              ? item.flavorTextEn
                              : (item.isConsumable
                                  ? 'Consumable · Use from bag or unlock common tasks'
                                  : 'Passive gear · Equip in bag for ongoing bonuses'),
                          item.flavorTextZh.isNotEmpty
                              ? item.flavorTextZh
                              : (item.isConsumable
                                  ? '消耗品 · 可在背包使用或用于解锁任务'
                                  : '装备道具 · 装备后提供持续加成'),
                        ),
                        style: const TextStyle(
                            color: softInk, fontSize: 12, height: 1.4),
                      ),
                      if (item.statModifiers.isNotEmpty ||
                          item.isConsumable) ...[
                        const SizedBox(height: 6),
                        CampusItemBonuses(item: item, compact: true),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(dialog.choose('Got it', '知道了')),
        ),
      ],
    ),
  );
}

class _LootDropJuiceCard extends StatefulWidget {
  const _LootDropJuiceCard({
    required this.rarity,
    required this.surprise,
    required this.seed,
    required this.child,
  });

  final CampusItemRarity rarity;
  final bool surprise;
  final int seed;
  final Widget child;

  @override
  State<_LootDropJuiceCard> createState() => _LootDropJuiceCardState();
}

class _LootDropJuiceCardState extends State<_LootDropJuiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void initState() {
    super.initState();
    _fx.forward();
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _fx,
      builder: (context, child) {
        final popT = (_fx.value / 0.35).clamp(0.0, 1.0);
        final scale = 0.86 + 0.14 * Curves.easeOutBack.transform(popT);
        return Transform.scale(
          scale: scale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _LootBurstPainter(
                        clock: _fx,
                        rarity: widget.rarity,
                        surprise: widget.surprise,
                        seed: widget.seed,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _LootBurstPainter extends CustomPainter {
  _LootBurstPainter({
    required this.clock,
    required this.rarity,
    required this.surprise,
    required this.seed,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final CampusItemRarity rarity;
  final bool surprise;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final fade = (1.0 - Curves.easeInQuad.transform(t)).clamp(0.0, 1.0);
    final burst = Curves.easeOutCubic.transform(t);
    final colors = switch (rarity) {
      CampusItemRarity.epic => const [
          Color(0xff9b72cf),
          Color(0xffffd166),
          Color(0xffff8fa3),
        ],
      CampusItemRarity.rare => const [
          Color(0xff38b287),
          Color(0xffffd166),
          Color(0xff56b4fc),
        ],
      CampusItemRarity.common => const [
          Color(0xff4ea8de),
          Color(0xffffd166),
          Color(0xff6fd6b3),
        ],
    };
    final count = rarity == CampusItemRarity.common && !surprise ? 8 : 14;
    final origin = Offset(22, size.height * 0.45);
    final rng = math.Random(seed);
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.3;
      final dist = (16.0 + rng.nextDouble() * 26.0) * burst;
      final pos = origin +
          Offset(math.cos(angle) * dist * 1.45, math.sin(angle) * dist);
      final c = (surprise && i % 3 == 0)
          ? const Color(0xffffd166)
          : colors[i % colors.length];
      final paint = Paint()..color = c.withValues(alpha: fade * 0.96);
      if (i.isEven) {
        final r = (3.4 + (i % 3) * 1.1) * (0.7 + 0.35 * (1 - t));
        drawCampusFxStar(canvas, pos, r, paint);
      } else {
        canvas.drawCircle(pos, 2.3 + (i % 2) * 0.9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LootBurstPainter old) =>
      old.clock != clock || old.rarity != rarity || old.seed != seed;
}

Future<void> _showSparkBreakdown(
    BuildContext context, CampusSparkBreakdown breakdown) {
  String factor(double value) => CampusSparkEngine.sparkMultiplierLabel(value);
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-spark-breakdown-dialog'),
      scrollable: true,
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Text(
        dialog.choose('Spark breakdown', '火花倍率拆解'),
        style: campusHeading.copyWith(color: sparkAccent, fontSize: 17),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, source) in breakdown.sources.indexed)
            if (source.amount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(dialog.choose(source.en, source.zh))),
                    const SizedBox(width: 12),
                    Text(index == 0
                        ? '×${factor(source.amount)}'
                        : '+${factor(source.amount)}×'),
                  ],
                ),
              ),
          const Divider(color: cardLine),
          Row(
            children: [
              Expanded(child: Text(dialog.choose('Final multiplier', '最终倍率'))),
              const SizedBox(width: 12),
              Text(
                '×${factor(breakdown.totalMultiplier)}',
                key: const ValueKey('campus-spark-breakdown-total'),
                style: const TextStyle(
                  color: sparkAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(dialog.choose('Close', '关闭')),
        ),
      ],
    ),
  );
}

class _SparkBurstBadge extends StatefulWidget {
  const _SparkBurstBadge(
      {super.key, required this.label, required this.accent, this.onTap});

  final String label;
  final Color accent;
  final VoidCallback? onTap;

  @override
  State<_SparkBurstBadge> createState() => _SparkBurstBadgeState();
}

class _SparkBurstBadgeState extends State<_SparkBurstBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _fx.forward();
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final pill = Semantics(
      label: widget.onTap == null
          ? widget.label
          : '${widget.label} · ${context.choose('Show breakdown', '查看倍率拆解')}',
      button: widget.onTap == null ? null : true,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: _SettlementTag(
            fill: sparkMist,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 14, color: widget.accent),
                const SizedBox(width: 4),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (widget.onTap != null) ...[
                  const SizedBox(width: 3),
                  Icon(Icons.expand_more_rounded, size: 13, color: widget.accent),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (reduced) return pill;
    return AnimatedBuilder(
      animation: _fx,
      builder: (context, child) {
        final popT = (_fx.value / 0.36).clamp(0.0, 1.0);
        final scale = 0.80 + 0.20 * Curves.easeOutBack.transform(popT);
        return Transform.scale(
          scale: scale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                        painter: _SparkRaysPainter(_fx, widget.accent)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: pill,
    );
  }
}

class _SparkRaysPainter extends CustomPainter {
  _SparkRaysPainter(this.clock, this.accent) : super(repaint: clock);
  final Color accent;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final fade = (1.0 - Curves.easeInQuad.transform(t)).clamp(0.0, 1.0);
    final burst = Curves.easeOutCubic.transform(t);
    final center = Offset(size.width * 0.5, size.height * 0.45);
    for (var i = 0; i < 10; i++) {
      final angle = (i / 10) * math.pi * 2;
      final r1 = (size.width * 0.34 + 6) * burst;
      final r2 = r1 + 7.5 * (1.0 - t * 0.4);
      final p1 =
          center + Offset(math.cos(angle) * r1, math.sin(angle) * (r1 * 0.45));
      final p2 =
          center + Offset(math.cos(angle) * r2, math.sin(angle) * (r2 * 0.45));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = accent.withValues(alpha: fade * .9)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkRaysPainter old) =>
      old.clock != clock || old.accent != accent;
}

/// Uses the same star glyph and color mixing as the portrait tap effect.
/// Animated settlement portrait: reuses lively breathing, blink, and happy smile
/// expression cycling on victory/normal settlement (and gentle sigh sway on miss).
class _AnimatedOutcomePortrait extends StatefulWidget {
  const _AnimatedOutcomePortrait({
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
  State<_AnimatedOutcomePortrait> createState() =>
      _AnimatedOutcomePortraitState();
}

class _AnimatedOutcomePortraitState extends State<_AnimatedOutcomePortrait>
    with TickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );
  late final AnimationController _fxClock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  final List<DateTime> _recentTaps = [];
  CampusPortraitFrame? _tapFrame;
  bool _tapAngry = false;
  int _tapSeed = 0;
  Timer? _tapResetTimer;

  bool get _isFailure => _isFailureMood(widget.outcome, widget.expression);

  CampusPortraitFrame _stableRestingFrame() {
    final look = widget.appearance.look;
    if (_isFailure) {
      final mood = CampusPortraitMood.fromExpression(widget.expression);
      if (mood == CampusPortraitMood.sad ||
          mood == CampusPortraitMood.tired ||
          mood == CampusPortraitMood.angry ||
          mood == CampusPortraitMood.surprised) {
        return campusReactionFrame(look, widget.expression);
      }
      return look.frameFor(CampusExpression.sad);
    }
    final mood = CampusPortraitMood.fromExpression(widget.expression);
    if (mood == CampusPortraitMood.smile ||
        mood == CampusPortraitMood.openSmile ||
        mood == CampusPortraitMood.joy) {
      return campusReactionFrame(look, widget.expression);
    }
    return look.welcomeSmileFrame;
  }

  void _handlePortraitTap() {
    final now = DateTime.now();
    _recentTaps.removeWhere((t) => now.difference(t).inMilliseconds > 4200);
    _recentTaps.add(now);
    final look = widget.appearance.look;
    final rng = math.Random(++_tapSeed ^ now.microsecondsSinceEpoch);
    final angry = _recentTaps.length >= 5;
    final CampusPortraitFrame nextFrame;
    if (angry) {
      final annoyedPool = [
        look.frameFor(CampusExpression.angry),
        look.frameFor(CampusExpression.angryTalk),
        look.frameFor(CampusExpression.sad),
      ];
      nextFrame = annoyedPool[rng.nextInt(annoyedPool.length)];
    } else {
      final happyPool = {
        look.welcomeSmileFrame,
        look.openSmileFrame,
        look.frameFor(CampusExpression.smile),
        look.frameFor(CampusExpression.surprised),
        ...look.idleExpressionFrames,
      }.where((f) => f != look.idleBlinkFrame).toList(growable: false);
      nextFrame = happyPool.isEmpty
          ? look.welcomeSmileFrame
          : happyPool[rng.nextInt(happyPool.length)];
    }
    CampusAudio.feedbackForHeadPat(angry: angry);
    _tapResetTimer?.cancel();
    setState(() {
      _tapFrame = nextFrame;
      _tapAngry = angry;
    });
    _fxClock.forward(from: 0);
    _tapResetTimer = Timer(Duration(milliseconds: angry ? 2200 : 1500), () {
      if (!mounted) return;
      setState(() {
        _tapFrame = null;
        _tapAngry = false;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        !MediaQuery.disableAnimationsOf(context) && TickerMode.of(context);
    if (animate && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!animate && _clock.isAnimating) {
      _clock.stop();
      _clock.value = 0;
    }
  }

  @override
  void dispose() {
    _tapResetTimer?.cancel();
    _fxClock.dispose();
    _clock.dispose();
    super.dispose();
  }

  CampusPortraitFrame _frameFor(double t) {
    if (_tapFrame != null) return _tapFrame!;
    final look = widget.appearance.look;
    final resting = _stableRestingFrame();
    final blink = look.idleBlinkPartner(resting) ?? look.idleBlinkFrame;
    if (blink != null && t >= 0.44 && t < 0.48) return blink;
    return resting;
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final isMiss = _isFailure;
    final size = widget.size;
    final portrait = reduced
        ? CampusPortrait(
            size: size,
            appearance: widget.appearance,
            expression: widget.expression,
            frame: _tapFrame ?? _stableRestingFrame(),
            resultFraming: true,
          )
        : AnimatedBuilder(
            animation: Listenable.merge([_clock, _fxClock]),
            builder: (context, _) {
              final t = _clock.value;
              double skewX;
              double breathY;
              if (_tapFrame != null) {
                final ft = _fxClock.value;
                final active = ft > 0 && ft < 0.72;
                final u = active ? (ft / 0.72).clamp(0.0, 1.0) : 0.0;
                final decay = active ? math.exp(-3.4 * u) : 0.0;
                final dir = _tapSeed.isEven ? 1.0 : -1.0;
                skewX = active
                    ? math.sin(u * math.pi * (_tapAngry ? 4.0 : 2.5)) *
                        (_tapAngry ? 0.036 : 0.026) *
                        decay *
                        dir
                    : 0.0;
                breathY = active
                    ? 1.0 +
                        math.sin(u * math.pi) *
                            (_tapAngry ? 0.012 : 0.020) *
                            decay
                    : 1.0;
              } else {
                final wave = math.sin(t * math.pi * 2);
                breathY =
                    1.0 + (isMiss ? 0.008 : 0.016) * (0.5 + 0.5 * wave);
                skewX = (isMiss ? 0.010 : 0.018) * wave;
              }
              final matrix = Matrix4.identity()
                ..setEntry(0, 1, skewX)
                ..scale(1.0, breathY, 1.0);
              return Transform(
                alignment: Alignment.bottomCenter,
                transform: matrix,
                child: CampusPortrait(
                  size: size,
                  appearance: widget.appearance,
                  expression: widget.expression,
                  frame: _frameFor(t),
                  resultFraming: true,
                ),
              );
            },
          );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          portrait,
          Positioned(
            left: size * 0.24,
            top: size * 0.14,
            width: size * 0.52,
            height: size * 0.44,
            child: GestureDetector(
              key: const ValueKey('dialogue-outcome-portrait-head-hit'),
              behavior: HitTestBehavior.opaque,
              onTap: _handlePortraitTap,
            ),
          ),
        ],
      ),
    );
  }
}
