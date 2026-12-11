import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dialogue_drop_dialog.dart';
import 'campus_dialogue_fx.dart';
import 'campus_dialogue_outcome_details.dart';
import 'campus_dialogue_settlement_view_data.dart';
import 'campus_dialogue_spark_breakdown_dialog.dart';
import 'campus_event_contact.dart';
import 'campus_item_icon.dart' show CampusProductIcon, campusItemRarityAccent;
import 'campus_stat_value.dart';

class CampusDialogueOutcomeSettlement extends StatelessWidget {
  const CampusDialogueOutcomeSettlement({
    super.key,
    required this.settlement,
    required this.contact,
    required this.run,
    this.beforeStats,
  });

  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun run;
  final Map<String, int>? beforeStats;

  static const _statOrder = ['academic', 'tech', 'social', 'money', 'energy'];

  Map<String, int> _orderedStatChanges() {
    final remaining = Map<String, int>.of(settlement.statChanges);
    final ordered = <String, int>{};
    for (final stat in _statOrder) {
      final v = remaining.remove(stat);
      if (v != null && v != 0) {
        ordered[stat] = v;
      }
    }
    for (final entry in remaining.entries) {
      if (entry.value != 0) {
        ordered[entry.key] = entry.value;
      }
    }
    return ordered;
  }

  int? _statBefore(String stat, int delta) {
    final explicit = beforeStats?[stat];
    if (explicit != null) return explicit;
    return _fallbackStatBefore(stat, delta);
  }

  int? _fallbackStatBefore(String stat, int delta) {
    final after = switch (stat) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'money' => run.money,
      'energy' => run.energy,
      _ => CampusFallbackPolicy.failMissingConfig(
          'dialogue_outcome_settlement',
          'Unknown stat key "$stat" in _fallbackStatBefore.',
        ),
    };
    final weekDelta = settlement.weekChanges[stat] ?? 0;
    final milestoneDelta = switch (stat) {
      'money' => settlement.hitMilestones
          .fold<int>(0, (sum, m) => sum + m.moneyGained),
      'energy' => (after - weekDelta) > 0
          ? settlement.hitMilestones
              .fold<int>(0, (sum, m) => sum + m.energyGained)
          : 0,
      'academic' || 'tech' || 'social' => 0,
      _ => CampusFallbackPolicy.failMissingConfig(
          'dialogue_outcome_settlement',
          'Unknown stat key "$stat" in milestoneDelta.',
        ),
    };
    return after - weekDelta - milestoneDelta - delta;
  }

  @override
  Widget build(BuildContext context) {
    final mergedChanges = _orderedStatChanges();
    if (settlement.affinityChange != 0 && settlement.contactAffinity.isEmpty) {
      CampusFallbackPolicy.failMissingConfig(
        'settlement.contactAffinity',
        'affinityChange (${settlement.affinityChange}) was provided without contactAffinity attribution.',
      );
    }
    final contactAffinity = settlement.contactAffinity;
    final giftSourceName = settlement.giftContactName ?? contact?.name;
    final hasAnyDelta = mergedChanges.isNotEmpty ||
        contactAffinity.isNotEmpty ||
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
                  CampusDialogueSparkBurstBadge(
                    key: const ValueKey('campus-inspired-result'),
                    label: '${CampusTerms.spark} ×$spark',
                    semanticLabel: '${CampusTerms.spark} ×$spark',
                    accent: sparkAccent,
                    onTap: settlement.sparkBreakdown == null
                        ? null
                        : () => showCampusSparkBreakdownDialog(
                              context,
                              settlement.sparkBreakdown!,
                              sparkGains: settlement.sparkGains,
                            ),
                  ),
                for (final (i, entry) in mergedChanges.entries.indexed)
                  CampusDialogueSettlementReveal(
                    delayMs: i * 55,
                    child: CampusDialogueOutcomeDeltaPill(
                      key: ValueKey('dialogue-delta-${entry.key}'),
                      label: CampusDialogueOutcomeDeltaPills.statLabel(
                          context, entry.key, entry.value),
                      stat: entry.key,
                      value: entry.value,
                      beforeValue: _statBefore(entry.key, entry.value),
                    ),
                  ),
                for (final (index, (name, change)) in contactAffinity.indexed)
                  CampusDialogueSettlementReveal(
                    delayMs: mergedChanges.length * 55,
                    child: CampusDialogueSettlementTag.stat(
                      key: ValueKey(index == 0 ? 'campus-event-affinity' : 'campus-event-affinity-$index'),
                      stat: 'affinity',
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              campusContactDisplayName(
                                  name, context.isChinese),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: eventInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(CampusStatMark.affinity.icon,
                              size: 13.5, color: CampusStatMark.affinity.color),
                          const SizedBox(width: 3),
                          Text(
                            '${change > 0 ? '+' : ''}$change',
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
        if (settlement.showSparkTip && settlement.spark != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CampusSparkHintBanner(
              key: const ValueKey('campus-spark-first-tip'),
              text: CampusSparkCopy.firstTriggerTip(
                isZh: context.isChinese,
                multiplierLabel: settlement.spark!,
              ),
              onTap: settlement.sparkBreakdown == null
                  ? null
                  : () => showCampusSparkBreakdownDialog(
                        context,
                        settlement.sparkBreakdown!,
                        sparkGains: settlement.sparkGains,
                      ),
            ),
          ),
        if (settlement.weekChanges.isNotEmpty ||
            settlement.endedWeekFromExhaustion)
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
                if (settlement.endedWeekFromExhaustion) ...[
                  const SizedBox(height: 4),
                  Text(
                    context.choose(CampusTerms.lowEnergyWeekEnded.$1,
                        CampusTerms.lowEnergyWeekEnded.$2),
                    key: const ValueKey('week-ended-low-energy'),
                    style: const TextStyle(
                        color: softInk, fontSize: 12, fontWeight: FontWeight.w400),
                  ),
                ],
                if (settlement.weekChanges.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  CampusDialogueOutcomeDeltaPills(
                    changes: settlement.weekChanges,
                    includeWrapperKey: false,
                    keyPrefix: 'week-delta',
                  ),
                ],
              ],
            ),
          ),
        if (settlement.weeklyClassBuff case final buff?
            when settlement.weeklyClassBuffKind != WeeklyClassBuff.skip)
          Builder(
            builder: (context) {
              final kind = settlement.weeklyClassBuffKind;
              if (kind == null) {
                CampusFallbackPolicy.failMissingConfig(
                  'weekly_class_settlement_buff',
                  'weeklyClassBuff is set without weeklyClassBuffKind.',
                );
              }
              final visual = campusWeeklyClassBuffVisual(kind);
              return CampusDialogueSettlementBuffChip(
                key: const ValueKey('weekly-class-settlement-buff'),
                label: context.choose(buff.$1, buff.$2),
                icon: visual.icon,
                stat: visual.stat,
                content: CampusWeeklyClassBuffView(
                  buff: kind,
                  remaining: kind.uses > 0 ? kind.uses : null,
                  color: campusStatInk(visual.stat),
                  iconSize: 14,
                  fontSize: 12,
                ),
              );
            },
          ),
        if (settlement.wellRestedBuff)
          CampusDialogueSettlementBuffChip(
            key: const ValueKey('well-rested-settlement-buff'),
            label: '${CampusTerms.wellRested} · ${CampusTerms.spark} +'
                '${(CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round()}%'
                ' ×${CampusBalanceConfig.wellRestedActionCount}',
            icon: CampusStatMark.spark.icon,
            stat: 'spark',
            content: CampusWellRestedBuffView(
              percent:
                  (CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100)
                      .round(),
              count: CampusBalanceConfig.wellRestedActionCount,
              color: campusStatInk('spark'),
              iconSize: 14,
              fontSize: 12,
            ),
          ),
        for (final milestone in settlement.hitMilestones)
          Builder(
            builder: (context) {
              final item = milestone.droppedItemId == null
                  ? null
                  : campusItemsById[milestone.droppedItemId!];
              const baseStyle = TextStyle(
                color: flameComboInk,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  key: ValueKey(
                      'campus-hit-milestone-${milestone.milestoneStacks}'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: flameComboAccent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: flameComboAccent.withValues(alpha: .38),
                    ),
                  ),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: flameComboAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.choose(
                              '${CampusTerms.hit} ${milestone.milestoneStacks}/${CampusSparkAndTaskBalance.flowComboMilestoneSecond} bonus',
                              '${CampusTerms.hit} ${milestone.milestoneStacks}/${CampusSparkAndTaskBalance.flowComboMilestoneSecond} 奖励',
                            ),
                            style: baseStyle,
                          ),
                        ],
                      ),
                      if (milestone.moneyGained > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CampusStatMark.money.icon,
                              size: 13.5,
                              color: CampusStatMark.money.color,
                            ),
                            const SizedBox(width: 2.5),
                            Text(
                              '+¥${milestone.moneyGained}',
                              style: baseStyle.copyWith(
                                color: CampusStatMark.money.color,
                              ),
                            ),
                          ],
                        ),
                      if (milestone.energyGained > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CampusStatMark.energy.icon,
                              size: 13.5,
                              color: CampusStatMark.energy.color,
                            ),
                            const SizedBox(width: 2.5),
                            Text(
                              '+${milestone.energyGained}',
                              style: baseStyle.copyWith(
                                color: CampusStatMark.energy.color,
                              ),
                            ),
                          ],
                        ),
                      if (item != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.card_giftcard_outlined,
                              size: 13.5,
                              color: flameComboInk,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              context.choose(item.nameEn, item.nameZh),
                              style: baseStyle,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        if (settlement.drops.isNotEmpty)
          CampusDialogueSettlementReveal(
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
                CampusDialogueSettlementReveal(
                  delayMs: (settlement.weeklyClassBuff != null ? 260 : 180) +
                      index * 130,
                  child: CampusDialogueLootDropCard(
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
                                      giftSourceName != null)
                                    Text(
                                      context.choose(
                                        'Gift from ${campusContactDisplayName(giftSourceName, false)}',
                                        '${campusContactDisplayName(giftSourceName, true)}赠',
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

