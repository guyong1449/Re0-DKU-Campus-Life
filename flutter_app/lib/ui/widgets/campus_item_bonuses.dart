import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_item.dart' as model;
import '../language.dart';
import 'campus_stat_value.dart';

class CampusItemBonuses extends StatelessWidget {
  const CampusItemBonuses({
    super.key,
    required this.item,
    this.detailed = false,
    this.compact = false,
  });

  final model.CampusItem item;
  final bool detailed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bonuses = _itemBonuses(context, item, detailed, compact);
    if (detailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: bonuses,
      );
    }
    return Wrap(
      alignment: compact ? WrapAlignment.center : WrapAlignment.start,
      spacing: compact ? 5 : 8,
      runSpacing: 4,
      children: bonuses,
    );
  }
}

class _ItemBonus extends StatelessWidget {
  const _ItemBonus({
    required this.stat,
    required this.value,
    required this.suffix,
    this.label,
    this.multiplier = false,
    required this.detailed,
    required this.compact,
  });

  final CampusStatMark stat;
  final int value;
  final String suffix;
  final String? label;
  final bool multiplier;
  final bool detailed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = label ?? context.choose(stat.en, stat.zh);
    final number = '+${(value / 100).toStringAsFixed(2)}×';
    final mark = multiplier
        ? Tooltip(
            message: '$title $number',
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(stat.icon, size: compact ? 12 : 15, color: stat.color),
              const SizedBox(width: 3),
              Text(number,
                  style: TextStyle(
                    color: stat.color,
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w800,
                  )),
            ]),
          )
        : CampusStatValue(
            stat: stat,
            value: value,
            suffix: suffix,
            label: title,
            compact: compact,
          );
    if (!detailed) return mark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyle(color: stat.color))),
        const SizedBox(width: 8),
        mark,
      ]),
    );
  }
}

List<Widget> _itemBonuses(BuildContext context, model.CampusItem item,
        bool detailed, bool compact) =>
    [
      for (final modifier in item.statModifiers.entries)
        if (_shopStat(modifier.key) case final stat?)
          _ItemBonus(
            stat: stat,
            value: modifier.key.contains('Reduction') ||
                    modifier.key == 'shopDiscountPercent'
                ? -modifier.value.abs()
                : modifier.value,
            suffix: switch (modifier.key) {
              'inspirationPercent' ||
              'sparkIgnitionPercent' =>
                '%',
              final key when key.endsWith('Percent') => '%',
              _ => '',
            },
            multiplier: modifier.key == 'sparkMultiplierPoints' ||
                modifier.key == 'sparkIgnitionMultiplierPoints' ||
                modifier.key == 'lowEnergySparkMultiplierPoints',
            detailed: detailed,
            compact: compact,
            label: switch (modifier.key) {
              'sparkIgnitionPercent' =>
                context.choose('Next action: spark chance', '下一次行动： ${CampusTerms.spark} 概率'),
              'sparkIgnitionMultiplierPoints' =>
                context.choose('Next action: spark multiplier', '下一次行动： ${CampusTerms.spark} 倍率'),
              'sparkMultiplierPoints' =>
                context.choose('Spark multiplier when equipped', '装备后 ${CampusTerms.spark} 倍率'),
              'lowEnergySparkMultiplierPoints' => context.choose(
                  '${CampusTerms.bounceBack} (<${CampusModifierCaps.lowEnergySparkThreshold} energy) spark multiplier',
                  '${CampusTerms.bounceBack}（精力低于 ${CampusModifierCaps.lowEnergySparkThreshold}） ${CampusTerms.spark} 倍率'),
              'sparkEnergyRecovery' =>
                context.choose('Energy recovered on spark', '触发 ${CampusTerms.spark} 回复精力'),
              'sparkMoneyBonus' =>
                context.choose('Extra money on spark', '触发 ${CampusTerms.spark} 额外收入'),
              'crossMajorEventWeightPercent' => context.choose(
                  'Draw weight for events shared with other majors',
                  '多专业共通事件的抽取权重'),
              'weeklyEventCapBonus' => context.choose(
                  'Weekly special event slot', '每周特殊事件上限'),
              'energyCostReductionPercent' =>
                context.choose('Energy cost', '精力消耗'),
              'socialCostReductionPercent' =>
                context.choose('Social cost', '社交消耗'),
              'shopDiscountPercent' => context.choose('Shop price', '购买价格'),
              'energyMax' => context.choose('Energy cap', '精力上限'),
              'weeklyRestBonus' =>
                context.choose('Weekly rest recovery', '每周休整恢复'),
              'restBonus' => context.choose('Rest recovery', '休息恢复'),
              _ => null,
            },
          ),
    ];

CampusStatMark? _shopStat(String key) => switch (key) {
      'academic' || 'academicPercent' => CampusStatMark.academic,
      'tech' || 'techPercent' => CampusStatMark.tech,
      'social' ||
      'socialPercent' ||
      'socialCostReductionPercent' =>
        CampusStatMark.social,
      'energy' ||
      'energyMax' ||
      'weeklyRestBonus' ||
      'restBonus' ||
      'sparkEnergyRecovery' ||
      'energyCostReductionPercent' =>
        CampusStatMark.energy,
      'money' ||
      'moneyGainPercent' ||
      'sparkMoneyBonus' ||
      'shopDiscountPercent' =>
        CampusStatMark.money,
      'crossMajorEventWeightPercent' => CampusStatMark.crossMajor,
      'weeklyEventCapBonus' => CampusStatMark.eventCap,
      'riskChancePercent' => CampusStatMark.chance,
      'inspirationPercent' ||
      'sparkIgnitionPercent' ||
      'sparkIgnitionMultiplierPoints' ||
      'lowEnergySparkMultiplierPoints' ||
      'sparkMultiplierPoints' =>
        CampusStatMark.spark,
      _ => null,
    };

/// Numerical effects shown on an immediately usable supply.
List<CampusStatValue> consumableModifierValues(model.CampusItem item) {
  final modifiers = item.statModifiers;
  return [
    for (final (key, stat, prefix, suffix) in const [
      ('energy', CampusStatMark.energy, '', ''),
      ('academic', CampusStatMark.academic, '', ''),
      ('tech', CampusStatMark.tech, '', ''),
      ('social', CampusStatMark.social, '', ''),
      ('money', CampusStatMark.money, '¥', ''),
      ('riskChancePercent', CampusStatMark.chance, '', '%'),
      ('sparkIgnitionPercent', CampusStatMark.spark, '', '%'),
    ])
      if (modifiers[key] case final int value when value != 0)
        CampusStatValue(
          stat: stat, value: value, prefix: prefix, suffix: suffix, compact: true,
        ),
    if (modifiers['sparkIgnitionMultiplierPoints']
        case final int value when value != 0)
      CampusStatValue(
        stat: CampusStatMark.spark,
        value: value,
        formattedValue: '${value > 0 ? '+' : ''}${(value / 100).toStringAsFixed(2)}×',
        label: '${CampusTerms.spark} multiplier',
        compact: true,
      ),
  ];
}
