import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_achievement_engine.dart';
import 'campus_weekly_rewards_toast.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_item_sources.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart'
    show CampusContactAvatar, CampusNpcStyle, CampusSettlementSprite, campusPersonStyle;
import 'campus_item_icon.dart' show CampusProductIcon, campusItemRarityAccent;
import 'campus_portrait.dart';
import 'campus_event_contact.dart';

String _sparkFactor(int points) => (points / 100)
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'0$'), '')
    .replaceFirst(RegExp(r'\.0$'), '');

String _sparkStat(BuildContext context, String stat) => switch (stat) {
      'academic' => context.choose('Academic', '学业'),
      'tech' => context.choose('Skill', '技能'),
      'social' => context.choose('Social', '人际'),
      'money' => context.choose('Money', '金钱'),
      _ => context.choose('Affinity', '好感度'),
    };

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
    this.sparkSources = const [],
    this.sparkGains = const {},
    this.surprise = false,
    this.weeklyClassBuff,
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
  final List<int> sparkSources;
  final Map<String, (int, int)> sparkGains;
  final bool surprise;
  final (String, String)? weeklyClassBuff;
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
    this.costForChoice,
    this.canChoose,
    this.settlement,
    this.onUseItem,
    this.onRiskInsight,
  });

  final DialogueScene scene;
  final CampusRun run;
  final CampusAppearance appearance;
  final String? title, intro;
  final VoidCallback? onContinue;
  final CampusEventContact? contact;
  final CampusNpcStyle? contactStyle;
  final bool castResolved;
  final List<String> Function(DialogueChoice)? costForChoice;
  final bool Function(DialogueChoice)? canChoose;
  final CampusDialogueSettlement? settlement;
  final Future<bool> Function(String)? onUseItem;
  final Future<bool> Function(String itemId, String sceneId, String choiceId)?
      onRiskInsight;
  final Future<CampusDialogueSettlement?> Function(
    DialogueChoice choice,
    bool insightBoosted,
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
      await HapticFeedback.mediumImpact();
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

  bool _hasInsight(DialogueChoice choice) => CampusShopEngine.hasRiskInsight(
      widget.run, widget.scene.sceneId, choice.choiceId);
  final _outcomeAnchor = GlobalKey();
  CampusDialogueSettlement? get _effectiveSettlement =>
      widget.settlement ?? _settlement;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  Future<void> _choose(DialogueChoice choice) async {
    if (_submitting || _usingItem || _effectiveSettlement != null) return;
    setState(() {
      _submitting = true;
      _selectedChoice = choice;
      _saveFailed = false;
    });
    try {
      final settlement = await widget.onChoice(choice, _hasInsight(choice));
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

  Future<void> _showRiskSupplies(CampusItem item,
      List<DialogueChoice> choices) async {
    final selected = await showGeneralDialog<DialogueChoice>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.choose('Close items', '关闭道具栏'),
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero : const Duration(milliseconds: 180),
      transitionBuilder: (context, animation, secondary, child) => SlideTransition(
        position: Tween(begin: const Offset(1, 0), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
        child: child,
      ),
      pageBuilder: (context, _, __) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Material(
          color: panelInk,
          child: SafeArea(
            child: SizedBox(
              width: (MediaQuery.sizeOf(context).width - 24).clamp(0.0, 320.0),
              height: double.infinity,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(children: [
                    Expanded(child: Text(context.choose('Items', '道具'), style: campusHeading)),
                    IconButton(tooltip: context.choose('Close', '关闭'),
                        onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    CampusProductIcon(item: item, size: 28),
                    const SizedBox(width: 8),
                    Expanded(child: Text(context.choose(item.nameEn, item.nameZh))),
                  ]),
                  const SizedBox(height: 6),
                  Text(context.choose(
                    'Success chance +${CampusShopEngine.riskInsightBonusPoints} percentage points',
                    '成功率 +${CampusShopEngine.riskInsightBonusPoints}%')),
                  const SizedBox(height: 12),
                  for (final choice in choices)
                    OutlinedButton(
                      key: ValueKey('reveal-risk-${choice.choiceId}'),
                      onPressed: () => Navigator.pop(context, choice),
                      child: Text(context.choose(choice.labelEn, choice.labelZh)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (selected != null && mounted) await _revealRisk(selected);
  }

  Future<void> _revealRisk(DialogueChoice choice) async {
    final item = CampusShopEngine.firstRiskInsightConsumable(widget.run);
    if (_usingItem ||
        _settlement != null ||
        item == null ||
        _hasInsight(choice)) {
      return;
    }
    final sceneId = widget.scene.sceneId;
    final dispatch = widget.onRiskInsight;
    setState(() => _usingItem = true);
    try {
      if (dispatch == null) {
        CampusShopEngine.revealRisk(
            widget.run, item.id, sceneId, choice.choiceId);
      } else {
        await dispatch(item.id, sceneId, choice.choiceId);
      }
    } finally {
      if (mounted) setState(() => _usingItem = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.castResolved
        ? widget.contact
        : widget.contact ?? campusEventContact(widget.run, widget.scene);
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
    final showSpeaker = speaker.trim().isNotEmpty &&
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
        appearance: widget.appearance,
        onContinue: widget.onContinue,
      );
    }
    if (_submitting) {
      return Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(context.choose('Saving result…', '正在保存结果…'),
              key: const ValueKey('campus-dialogue-saving')),
        ),
      );
    }
    final contactStyle = widget.castResolved
        ? widget.contactStyle
        : widget.contactStyle ??
            (contact == null ? null : campusPersonStyle(widget.run, contact.styleKey, playerLook: widget.appearance.look));
    final supplies = [
      for (final entry in widget.run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    final helpful = {
      for (final item in supplies)
        if (_itemUnlocksChoice(item)) item.id
    };
    final riskSupply = CampusShopEngine.firstRiskInsightConsumable(widget.run);
    final boostableChoices = widget.scene.choices.where((choice) =>
        choice.isRisky && !_hasInsight(choice) &&
        (widget.canChoose?.call(choice) ?? true) &&
        choiceMeetsStatRequirements(widget.run, choice)).toList();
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
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: academicMist,
                    border: Border.all(color: seafoam.withValues(alpha: .35)),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    speaker,
                    style: const TextStyle(
                      color: seafoam,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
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
            child: campusEventContactUsesPortrait(contact)
                ? Center(
                    child: CampusPortrait(
                      size: 72,
                      appearance: const CampusAppearance()
                          .withPortrait(contactStyle.portrait),
                    ),
                  )
                : CampusContactAvatar(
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
            choice: choice,
            run: widget.run,
            costs: widget.costForChoice?.call(choice),
            chance: choice.isRisky
                ? dialogueRiskSuccessChance(widget.run, choice,
                    insightBoosted: _hasInsight(choice))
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
      if (riskSupply != null && boostableChoices.isNotEmpty)
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            key: const ValueKey('dialogue-risk-item-rail'),
            onPressed: _usingItem ? null : () => _showRiskSupplies(riskSupply, boostableChoices),
            icon: const Icon(Icons.backpack_outlined, size: 18),
            label: Text(context.choose('Items', '道具')),
          ),
        ),
      if (widget.onUseItem != null && supplies.isNotEmpty) ...[
        const SizedBox(height: 6),
        if (helpful.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(spacing: 6, runSpacing: 5, children: [
              for (final item in supplies)
                if (helpful.contains(item.id))
                  _supply(context, item, helpful: true),
            ]),
          ),
        if (helpful.length < supplies.length)
          ExpansionTile(
            key: const ValueKey('campus-event-supplies'),
            tilePadding: EdgeInsets.zero,
            leading: const Icon(Icons.backpack_outlined, size: 19),
            title: Text(context.choose('Supplies', '随身补给')),
            children: [
              Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(spacing: 6, runSpacing: 5, children: [
                    for (final item in supplies)
                      if (!helpful.contains(item.id))
                        _supply(context, item, helpful: false),
                  ])),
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
    required this.appearance,
    required this.onContinue,
  });

  final String message;
  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun contactRun;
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
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                decoration: BoxDecoration(
                  color: panelInk,
                  border: Border.all(color: cardLine),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              message,
                              key: const ValueKey('dialogue-feedback'),
                              style: const TextStyle(color: eventInk, height: 1.4),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsetsDirectional.only(start: 56),
                              child: IgnorePointer(
                                child: CampusSettlementSprite(
                                key: const ValueKey('dialogue-settlement-sprite'),
                                appearance: appearance,
                                expression: settlement.expression,
                              ),
                            ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Opacity(
                        opacity: glide,
                        child: Transform.translate(
                          key: const ValueKey('dialogue-player-reaction-slide'),
                          offset: Offset(28 * (1 - glide), 0),
                          child: CampusPortrait(
                            key: const ValueKey('dialogue-player-reaction'),
                            size: 132,
                            appearance: appearance,
                            expression: face,
                            frame: campusReactionFrame(appearance.look, face),
                            resultFraming: true,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              _SettlementDetails(
                  settlement: settlement, contact: contact, run: contactRun),
              if (settlement.achievements.isNotEmpty)
                CampusAchievementReceipt(
                  key: const ValueKey('event-achievement-recap'),
                  unlocks: settlement.achievements,
                  run: settlement.rewardsRun,
                  baseDelayMs: 220 +
                      (settlement.weeklyClassBuff != null ? 130 : 0) +
                      settlement.drops.length * 130,
                ),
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
                      label: Text(context.choose('Continue', '继续')),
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

class _SettlementDetails extends StatelessWidget {
  const _SettlementDetails(
      {required this.settlement, required this.contact, required this.run});

  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun run;

  @override
  Widget build(BuildContext context) => Column(
        key: const ValueKey('campus-action-delta'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, changes, recovery) in [
            (context.choose('Action', '行动'), settlement.actionChanges, 0),
            (
              context.choose('Choice', '选项'),
              settlement.choiceChanges,
              settlement.choiceRecovery
            ),
            (
              context.choose('Week settlement', '本周结算'),
              settlement.weekChanges,
              0
            ),
          ])
            if (changes.isNotEmpty || recovery > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                          color: eventInk,
                          fontWeight: FontWeight.w700,
                        )),
                    const SizedBox(height: 4),
                    _OutcomeDeltaPills(
                      changes: {
                        for (final entry in changes.entries)
                          if (!settlement.sparkGains.containsKey(entry.key))
                            entry.key: entry.value,
                      },
                      recovery: recovery,
                    ),
                  ],
                ),
              ),
          if (settlement.actionChanges.isEmpty &&
              settlement.choiceChanges.isEmpty &&
              settlement.choiceRecovery == 0 &&
              settlement.weekChanges.isEmpty &&
              settlement.drops.isEmpty &&
              settlement.spark == null)
            Text(context.choose('No stat change', '本次数值无变化')),
          if (settlement.weeklyClassBuff case final buff?)
            _StaggeredSettlementReveal(
              delayMs: 140,
              child: Container(
                key: const ValueKey('weekly-class-settlement-buff'),
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: academicMist.withValues(alpha: .85),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: seafoam.withValues(alpha: .38),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: seafoam.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded,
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
          if (settlement.spark case final spark?)
            Chip(
              key: const ValueKey('campus-inspired-result'),
              backgroundColor: panelInk,
              side: const BorderSide(color: energyAccent),
              avatar: const Icon(Icons.auto_awesome_rounded,
                  size: 16, color: energyAccent),
              label: Text(context.choose('Spark ×$spark', '火花触发 ×$spark')),
            ),
          if (settlement.spark != null && settlement.sparkSources.length == 4)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                key: const ValueKey('campus-spark-breakdown'),
                spacing: 10,
                runSpacing: 4,
                children: [
                  for (final (i, value) in settlement.sparkSources.indexed)
                    if (value > 0)
                      Text('${context.isChinese ? const [
                          '基础',
                          '装备',
                          '成就',
                          '饮品'
                        ][i] : const [
                          'Base',
                          'Gear',
                          'Achievements',
                          'Drink'
                        ][i]} ${i == 0 ? '×' : '+'}${_sparkFactor(value)}${i == 0 ? '' : '×'}'),
                  if (settlement.sparkSources
                          .fold(0, (sum, points) => sum + points) >
                      200)
                    Text(context.choose('Cap ×2', '上限 ×2')),
                  for (final entry in settlement.sparkGains.entries)
                    _OutcomeDeltaPill(
                      label:
                          '${_sparkStat(context, entry.key)} +${entry.value.$1} → +${entry.value.$2}',
                      stat: entry.key,
                      value: entry.value.$2,
                    ),
                ],
              ),
            ),
          if (settlement.drops.isNotEmpty ||
              (contact != null && settlement.affinityChange != 0))
            _StaggeredSettlementReveal(
              delayMs: settlement.weeklyClassBuff != null ? 210 : 140,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    context.choose('Obtained', '本次获得'),
                    style: const TextStyle(
                      color: eventInk,
                      fontWeight: FontWeight.w700,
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
              if (contact != null && settlement.affinityChange != 0)
                _StaggeredSettlementReveal(
                  delayMs: settlement.weeklyClassBuff != null ? 240 : 170,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Chip(
                        key: const ValueKey('campus-event-affinity'),
                        backgroundColor: panelInk,
                        avatar: const Icon(Icons.favorite_rounded,
                            size: 16, color: alert),
                        label: Text(
                          context.choose(
                            '${campusContactDisplayName(contact!.name, false)} · Affinity ${settlement.affinityChange > 0 ? '+' : ''}${settlement.affinityChange}',
                            '${campusContactDisplayName(contact!.name, true)} · 好感度 ${settlement.affinityChange > 0 ? '+' : ''}${settlement.affinityChange}',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (settlement.drops.isNotEmpty)
                _DropExplanationTrigger(drops: settlement.drops, contact: contact),
              for (final (index, (id, amount)) in settlement.drops.indexed)
                if (campusItemsById[id] case final item?)
                  _StaggeredSettlementReveal(
                    delayMs: (settlement.weeklyClassBuff != null ? 260 : 180) +
                        index * 130,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => _showDroppedItemsDialog(context, [(id, amount)], contact: contact),
                      child: Container(
                      key: ValueKey('campus-event-drop-$id'),
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: panelInk,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: campusItemRarityAccent(item.rarity)
                              .withValues(alpha: .42),
                          width: 1.1,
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
            ],
          ),
        ],
      );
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
  const _OutcomeDeltaPills({required this.changes, this.recovery = 0});

  final Map<String, int> changes;
  final int recovery;

  String _label(BuildContext context, String stat, int value) {
    final amount = value > 0 ? '+$value' : '$value';
    if (stat == 'money') return value > 0 ? '+¥$value' : '-¥${value.abs()}';
    final name = switch (stat) {
      'academic' => context.choose('Academic', '学业'),
      'tech' => context.choose('Skill', '技能'),
      'social' => context.choose('Social', '人际'),
      'energy' => context.choose('Energy', '精力'),
      'affinity' => context.choose('Professor affinity', '教授好感'),
      _ => stat,
    };
    return '$amount $name';
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: const ValueKey('dialogue-outcome-deltas'),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      builder: (context, progress, _) => Opacity(
        opacity: progress.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - progress)),
          child: Transform.scale(
            scale: .94 + .06 * progress,
            alignment: Alignment.bottomLeft,
            child: Wrap(
              spacing: 6,
              runSpacing: 5,
              children: [
                for (final entry in changes.entries)
                  _OutcomeDeltaPill(
                    key: ValueKey('dialogue-delta-${entry.key}'),
                    label: _label(context, entry.key, entry.value),
                    stat: entry.key,
                    value: entry.value,
                  ),
                if (recovery > 0)
                  _OutcomeDeltaPill(
                    key: const ValueKey('dialogue-delta-energy-recovery'),
                    label: _label(context, 'energy', recovery),
                    stat: 'energy',
                    value: recovery,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutcomeDeltaPill extends StatelessWidget {
  const _OutcomeDeltaPill({
    super.key,
    required this.label,
    required this.stat,
    required this.value,
  });

  final String label;
  final String stat;
  final int value;

  @override
  Widget build(BuildContext context) {
    final accent = campusStatInk(stat);
    final fill = campusStatFill(stat);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: accent.withValues(alpha: value > 0 ? .4 : .24)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: eventInk,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _DialogueChoiceButton extends StatelessWidget {
  const _DialogueChoiceButton({
    required this.choice,
    required this.run,
    this.costs,
    required this.chance,
    required this.onPressed,
    this.unlockPulse = 0,
  });

  final DialogueChoice choice;
  final CampusRun run;
  final List<String>? costs;
  final double? chance;
  final VoidCallback? onPressed;
  final int unlockPulse;

  String _statName(BuildContext context, String stat) => switch (stat) {
        'academic' => context.choose('Academic', '学业'),
        'tech' => context.choose('Skill', '技能'),
        'social' => context.choose('Social', '人际'),
        'energy' => context.choose('Energy', '精力'),
        'money' => context.choose('Funds', '资金'),
        'affinity' => context.choose('Affinity', '好感'),
        _ => stat,
      };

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
    final statChecks = choiceStatChecks(run, choice);
    final statLocked = statChecks.any((check) => !check.met);
    final riskColor = _riskStatColor(choice.riskStat);
    final riskFill = statLocked ? panelLift : panelInk;
    final statLabel = _statName(context, choice.riskStat ?? '');
    final label = context.choose(choice.labelEn, choice.labelZh);
    final itemId = choice.requiredItemId;
    final title = Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: statLocked ? softInk : gameInk)),
          if (choice.isRisky) ...[
            const SizedBox(height: 7),
            _RiskChancePill(
              key: ValueKey('dialogue-risk-hint-${choice.choiceId}'),
              statLabel: statLabel, color: riskColor, chance: chance!,
            ),
          ],
          if (statChecks.isNotEmpty) ...[
            const SizedBox(height: 5),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                for (final check in statChecks)
                  Container(
                    key: ValueKey(
                        'campus-choice-req-${choice.choiceId}-${check.stat}'),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: check.met
                          ? moneyAccent.withValues(alpha: .16)
                          : panelInk,
                      border: Border.all(
                        color: check.met ? moneyAccent : cardLine,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          check.met
                              ? Icons.lock_open_rounded
                              : Icons.lock_outline_rounded,
                          size: 12,
                          color: check.met ? moneyAccent : softInk,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${_statName(context, check.stat)} ${check.current}${check.met ? '' : '/${check.required}'}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: check.met ? moneyAccent : softInk,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          if (itemId != null) ...[
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: panelLift,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${context.choose('Item', '物品')} · '
                '${context.isChinese ? campusItemsById[itemId]?.nameZh ?? itemId : campusItemsById[itemId]?.nameEn ?? itemId}',
                key: ValueKey('campus-choice-item-${choice.choiceId}'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: seafoam,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (choice.fixedEffects &&
              (choice.energyRecovery > 0 ||
                  choice.statDeltas.values.any((delta) => delta > 0))) ...[
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final entry in choice.statDeltas.entries)
                  if (entry.value > 0)
                    Text('+${entry.value} ${_statName(context, entry.key)}'),
                if (choice.energyRecovery > 0)
                  Text(
                      '+${choice.energyRecovery} ${_statName(context, 'energy')}'),
              ],
            ),
          ],
          if (costs != null && costs!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(children: [
                for (final (index, cost) in costs!.indexed) ...[
                  if (index > 0) const TextSpan(text: ' · '),
                  TextSpan(text: cost, style: TextStyle(color: campusStatInk(
                    cost.contains('¥') ? 'money' : const ['energy', 'academic', 'tech', 'social']
                      .firstWhere((stat) => cost.endsWith(_statName(context, stat)),
                        orElse: () => ''),
                  ))),
                ],
              ]),
              key: ValueKey('campus-choice-cost-${choice.choiceId}'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
    final choiceAccent = statLocked
        ? softInk
        : river
            ? const Color(0xff825aab)
            : choice.isRisky
                ? riskColor
                : const Color(0xff39845c);
    final button =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: double.infinity,
        child: Material(
          key: ValueKey(choice.choiceId),
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: Stack(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color.lerp(riskFill, choiceAccent, statLocked ? .06 : .13)!,
                        Color.lerp(riskFill, choiceAccent, statLocked ? .02 : .04)!,
                        riskFill.withValues(alpha: 0),
                      ],
                      stops: const [0.0, 0.62, 1.0],
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      child: _withDailyDrop(context, title),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: 3.5,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            choiceAccent,
                            Color.lerp(choiceAccent, riskFill, .48)!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ]);
    return unlockPulse <= 0
        ? button
        : _UnlockedChoiceReveal(
            key: ValueKey('dialogue-choice-unlock-${choice.choiceId}'),
            token: unlockPulse,
            child: button,
          );
  }
}

class _UnlockedChoiceReveal extends StatelessWidget {
  const _UnlockedChoiceReveal({
    super.key,
    required this.token,
    required this.child,
  });

  final int token;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(('unlock-choice', token)),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 720),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      builder: (context, progress, _) {
        final bounce = math.sin(progress * math.pi);
        return Transform.translate(
          offset: Offset(0, -4 * bounce),
          child: Transform.scale(
            scale: 1 + .035 * bounce,
            child: Stack(children: [
              child,
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LayoutBuilder(builder: (context, constraints) {
                      final sweepWidth =
                          math.max(42.0, constraints.maxWidth * .3);
                      return Opacity(
                        opacity: math.sin(progress * math.pi).clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(
                            -sweepWidth +
                                (constraints.maxWidth + sweepWidth * 2) *
                                    progress,
                            0,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Transform.rotate(
                              angle: -.18,
                              child: Container(
                                width: sweepWidth,
                                decoration: BoxDecoration(
                                  color: energyMist.withValues(alpha: .55),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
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
          border: Border.all(color: color.withValues(alpha: .4)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          context.choose('$statLabel · Success chance $percent', '$statLabel · 成功率 $percent'),
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _UsefulSupplyGlow extends StatefulWidget {
  const _UsefulSupplyGlow({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_UsefulSupplyGlow> createState() => _UsefulSupplyGlowState();
}

class _UsefulSupplyGlowState extends State<_UsefulSupplyGlow>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1150));

  void _sync() {
    final moving = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (moving && !_breath.isAnimating) {
      _breath.repeat(reverse: true);
    } else if (!moving && _breath.isAnimating) {
      _breath.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_UsefulSupplyGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _breath,
      child: widget.child,
      builder: (context, child) => Container(
        key: const ValueKey('useful-supply-glow'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: sand.withValues(
                  alpha: MediaQuery.disableAnimationsOf(context)
                      ? .7
                      : .38 + .53 * Curves.easeInOut.transform(_breath.value))),
        ),
        child: child,
      ),
    );
  }
}


void _showDroppedItemsDialog(
  BuildContext context,
  List<(String, int)> drops, {
  CampusEventContact? contact,
}) {
  final items = [
    for (final (id, amount) in drops)
      if (campusItemsById[id] case final item?) (item, amount),
  ];
  if (items.isEmpty) return;
  showDialog<void>(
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
                final effectText = item.statModifiers.entries.map((e) => '${e.key} +${e.value}').join(' · ');
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: .42)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CampusProductIcon(item: item, size: 22),
                          const SizedBox(width: 8),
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
                                      'From ${campusContactDisplayName(contact.name, false)} · People event',
                                      '来自 ${campusContactDisplayName(contact.name, true)} · 人物事件获得',
                                    )
                                  : dialog.choose(
                                      'Obtained from campus activity',
                                      '校园活动掉落获得',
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
                          item.isConsumable
                              ? 'Consumable · Use from bag or unlock common tasks'
                              : 'Passive gear · Equip in bag for ongoing bonuses',
                          item.flavorTextZh.isNotEmpty
                              ? item.flavorTextZh
                              : (item.isConsumable ? '消耗品 · 可在背包使用或用于解锁任务' : '装备道具 · 装备后提供持续加成'),
                        ),
                        style: const TextStyle(color: softInk, fontSize: 12, height: 1.4),
                      ),
                      if (effectText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          effectText,
                          style: TextStyle(
                            color: accent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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

class _DropExplanationTrigger extends StatefulWidget {
  const _DropExplanationTrigger({required this.drops, this.contact});
  final List<(String, int)> drops;
  final CampusEventContact? contact;
  @override
  State<_DropExplanationTrigger> createState() => _DropExplanationTriggerState();
}

class _DropExplanationTriggerState extends State<_DropExplanationTrigger> {
  bool _shown = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _shown) return;
      _shown = true;
      _showDroppedItemsDialog(context, widget.drops, contact: widget.contact);
    });
  }
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
