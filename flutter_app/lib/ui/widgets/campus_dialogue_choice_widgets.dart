import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_item_sources.dart';
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dialogue_choice_effects.dart'
    show CampusDialogueUnlockedChoiceReveal;
import 'campus_option_card.dart';
import 'campus_stat_value.dart';




class CampusDialogueChoiceButton extends StatelessWidget {
  const CampusDialogueChoiceButton({
    super.key,
    required this.scene,
    required this.choice,
    required this.run,
    required this.preview,
    this.actorContactId,
    required this.chance,
    this.locked = false,
    required this.onPressed,
    this.unlockPulse = 0,
  });

  final DialogueScene scene;
  final DialogueChoice choice;
  final CampusRun run;
  final CampusChoicePreview preview;
  final String? actorContactId;
  final double? chance;
  final bool locked;
  final VoidCallback? onPressed;
  final int unlockPulse;

  String _statName(BuildContext context, String stat) => switch (stat) {
        'money' => context.choose(CampusTerms.money, '资金'),
        _ => switch (_requireStatMark(stat, 'dialogue-choice-stat')) {
            final mark => context.choose(mark.en, mark.zh),
          },
      };

  Widget _withItemGrant(BuildContext context, Widget title) {
    final itemId = preview.grantItemId;
    if (itemId == null) return title;
    final daily = campusDailyItemSources[choice.choiceId];
    if (daily != null && daily.itemId != itemId) return title;
    final drop = campusItemsById[itemId];
    if (drop == null) {
      CampusFallbackPolicy.failMissingConfig(
        'dialogue-choice-grant',
        'Unknown itemId "$itemId" for choice "${choice.choiceId}".',
      );
    }
    final collected = daily != null && !campusCanClaimDailyDrop(run, itemId);
    if (!collected && !drop.isConsumable && run.ownedItemIds.contains(itemId)) {
      return title;
    }
    final conditional = choice.isRisky && !collected;
    final itemName = context.choose(drop.nameEn, drop.nameZh);
    final rewardLabel = conditional
        ? context.choose('Possible +1 $itemName', '可能获得 +1 $itemName')
        : '+1 $itemName';
    final badgeColor = collected ? softInk : seafoam;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        title,
        CampusTag(
          key: ValueKey(
            '${daily == null ? 'choice-grant' : 'daily-drop'}-${choice.choiceId}',
          ),
          style: collected
              ? CampusTagStyle.fromColors(ink: softInk, mist: panelInk)
              : CampusTagStyle.stat('academic'),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                collected
                    ? Icons.check_circle_outline_rounded
                    : Icons.card_giftcard_rounded,
                size: 12,
                color: badgeColor,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  collected ? CampusTerms.collected : rewardLabel,
                  maxLines: conditional ? null : 1,
                  overflow:
                      conditional ? TextOverflow.clip : TextOverflow.ellipsis,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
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
    final statChecks = choiceStatChecks(run, choice,
        sceneActorContactId: actorContactId, requiredMoney: preview.requiredMoney);
    final unmetChecks = statChecks.where((check) => !check.met).toList();
    final statLocked = unmetChecks.isNotEmpty;
    final isLocked = statLocked || locked;
    final riskStat = choice.riskStat;
    final riskColor = _riskStatColor(riskStat);
    final label = context.choose(choice.labelEn, choice.labelZh);

    final previewItems = campusChoicePreviewItems(
      context,
      preview,
      run: run,
      actorContactId: actorContactId,
    );
    final guaranteedItems = previewItems.guaranteed;
    final probabilisticItems = choice.isRisky
        ? previewItems.probabilistic
        : const <CampusStatDeltaItem>[];

    final choiceAccent = isLocked
        ? lockedStripe
        : river
            ? actionWorkAccent
            : choice.isRisky
                ? riskColor
                : actionStudyAccent;

    final Widget? trailingBadge = statLocked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, check) in unmetChecks.indexed) ...[
                if (i > 0) const SizedBox(height: 4),
                Builder(
                  builder: (context) {
                    final mark = _requireStatMark(
                      check.stat,
                      'dialogue-choice-requirement',
                    );
                    final reqLabel =
                        '${_statName(context, check.stat)} ${check.current}/${check.required}';
                    return CampusTag(
                      key: ValueKey(
                          'campus-choice-req-${choice.choiceId}-${check.stat}'),
                      style: CampusTagStyle.fromColors(
                        ink: lockedMetaInk,
                        mist: lockedPillFill, fillAlpha: 1.0, outlineAlpha: 0.42,
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      radius: 14,
                      child: Tooltip(
                        message: reqLabel,
                        child: Semantics(
                          label: reqLabel,
                          excludeSemantics: true,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_rounded,
                                size: 12,
                                color: lockedMetaInk,
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                mark.icon,
                                size: 12,
                                color: lockedMetaInk,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${check.current}/${check.required}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: lockedMetaInk,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          )
        : isLocked
            ? CampusTag(
                key: ValueKey('campus-choice-locked-${choice.choiceId}'),
                style: CampusTagStyle.fromColors(
                  ink: lockedMetaInk,
                  mist: lockedPillFill, fillAlpha: 1.0, outlineAlpha: 0.42,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                radius: 14,
                child: const Icon(
                  Icons.lock_rounded,
                  size: 12,
                  color: lockedMetaInk,
                ),
              )
            : choice.isRisky
                ? _RiskChancePill(
                    key: ValueKey('dialogue-risk-hint-${choice.choiceId}'),
                    statLabel: _statName(context, riskStat!),
                    stat: riskStat,
                    chance: chance!,
                  )
                : null;

    final hasMeta = guaranteedItems.isNotEmpty ||
        probabilisticItems.isNotEmpty ||
        preview.comboMilestones.isNotEmpty;

    final title = Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: isLocked ? lockedInk : gameInk,
        height: 1.32,
      ),
    );
    final card = CampusOptionCard(
      key: ValueKey(choice.choiceId),
      accentColor: choiceAccent,
      locked: isLocked,
      onTap: isLocked ? null : onPressed,
      title: isLocked ? title : _withItemGrant(context, title),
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
                    muted: isLocked,
                    fontSize: 12,
                  ),
                if (preview.comboMilestones.isNotEmpty) ...[
                  if (guaranteedItems.isNotEmpty ||
                      probabilisticItems.isNotEmpty)
                    const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      for (final milestone in preview.comboMilestones)
                        CampusComboMilestonePreviewTag(
                          milestone: milestone,
                          onSuccessOnly: choice.isRisky,
                          muted: isLocked,
                          fontSize: 11,
                        ),
                    ],
                  ),
                ],
              ],
            ),
      trailing: trailingBadge,
    );
    final accent = statChecks.isEmpty
        ? choiceAccent
        : campusStatInk(statChecks.first.stat);
    return unlockPulse <= 0
        ? card
        : CampusDialogueUnlockedChoiceReveal(
            key: ValueKey('dialogue-choice-unlock-${choice.choiceId}'),
            token: unlockPulse,
            color: accent,
            child: card,
          );
  }
}

Color _riskStatColor(String? stat) => stat == null || stat.isEmpty ? softInk : campusStatInk(stat);

CampusStatMark _requireStatMark(String stat, String domain) {
  final mark = CampusStatMark.forKey(stat);
  if (mark == null) {
    CampusFallbackPolicy.failMissingConfig(
      domain,
      'Unknown stat key "$stat" has no CampusStatMark.',
    );
  }
  return mark;
}

class _RiskChancePill extends StatelessWidget {
  const _RiskChancePill(
      {super.key,
      required this.statLabel,
      required this.stat,
      required this.chance});
  final String statLabel;
  final String stat;
  final double chance;

  @override
  Widget build(BuildContext context) {
    final mark = _requireStatMark(stat, 'dialogue-risk-hint');
    final color = campusStatInk(stat);
    final percent = '${(chance * 100).round()}%';
    final fullLabel = context.choose(
      '$statLabel success chance $percent',
      '$statLabel胜率 $percent',
    );
    return Tooltip(
      message: fullLabel,
      child: Semantics(
        label: fullLabel,
        excludeSemantics: true,
        child: CampusTag.stat(
          stat: stat,
          padding: const EdgeInsets.fromLTRB(7, 4, 7, 4),
          radius: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.casino_outlined, size: 13, color: color),
              const SizedBox(width: 3),
              Icon(mark.icon, size: 13, color: color),
              const SizedBox(width: 3),
              Text(
                '· $percent',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: color, fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
