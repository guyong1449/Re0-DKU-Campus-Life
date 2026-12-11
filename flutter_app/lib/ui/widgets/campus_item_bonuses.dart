import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_shop_engine.dart' show CampusItemSynergy;
import '../../domain/models/campus_item.dart' as model;
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

enum CampusItemBonusKind {
  academicFlat,
  academicPercent,
  techFlat,
  techPercent,
  socialFlat,
  socialPercent,
  socialCostReductionPercent,
  moneyFlat,
  moneyGainPercent,
  shopDiscountPercent,
  energyFlat,
  energyMax,
  energyCostReductionPercent,
  restBonus,
  weeklyRestBonus,
  sparkChancePercent,
  sparkIgnitionChancePercent,
  sparkMultiplierPoints,
  sparkIgnitionMultiplierPoints,
  lowEnergySparkMultiplierPoints,
  sparkEnergyRecovery,
  sparkMoneyBonus,
  crossMajorEventWeightPercent,
  weeklyEventCapBonus,
  riskChancePercent,
}

class CampusItemBonusEntry {
  const CampusItemBonusEntry({
    required this.kind,
    required this.value,
  });

  final CampusItemBonusKind kind;
  final int value;

  CampusStatMark get stat => switch (kind) {
        CampusItemBonusKind.academicFlat ||
        CampusItemBonusKind.academicPercent =>
          CampusStatMark.academic,
        CampusItemBonusKind.techFlat ||
        CampusItemBonusKind.techPercent =>
          CampusStatMark.tech,
        CampusItemBonusKind.socialFlat ||
        CampusItemBonusKind.socialPercent ||
        CampusItemBonusKind.socialCostReductionPercent =>
          CampusStatMark.social,
        CampusItemBonusKind.moneyFlat ||
        CampusItemBonusKind.moneyGainPercent ||
        CampusItemBonusKind.shopDiscountPercent ||
        CampusItemBonusKind.sparkMoneyBonus =>
          CampusStatMark.money,
        CampusItemBonusKind.energyFlat ||
        CampusItemBonusKind.energyMax ||
        CampusItemBonusKind.energyCostReductionPercent ||
        CampusItemBonusKind.restBonus ||
        CampusItemBonusKind.weeklyRestBonus ||
        CampusItemBonusKind.sparkEnergyRecovery =>
          CampusStatMark.energy,
        CampusItemBonusKind.sparkChancePercent ||
        CampusItemBonusKind.sparkIgnitionChancePercent ||
        CampusItemBonusKind.sparkMultiplierPoints ||
        CampusItemBonusKind.sparkIgnitionMultiplierPoints ||
        CampusItemBonusKind.lowEnergySparkMultiplierPoints =>
          CampusStatMark.spark,
        CampusItemBonusKind.crossMajorEventWeightPercent =>
          CampusStatMark.crossMajor,
        CampusItemBonusKind.weeklyEventCapBonus => CampusStatMark.eventCap,
        CampusItemBonusKind.riskChancePercent => CampusStatMark.chance,
      };

  IconData get icon => switch (kind) {
        CampusItemBonusKind.energyMax => Icons.battery_charging_full_rounded,
        CampusItemBonusKind.restBonus => Icons.bedtime_outlined,
        CampusItemBonusKind.weeklyRestBonus => Icons.bedtime_rounded,
        CampusItemBonusKind.shopDiscountPercent => Icons.local_offer_outlined,
        _ => stat.icon,
      };

  Color get color => stat.color;

  bool get isReduction => switch (kind) {
        CampusItemBonusKind.energyCostReductionPercent ||
        CampusItemBonusKind.socialCostReductionPercent ||
        CampusItemBonusKind.shopDiscountPercent =>
          true,
        _ => false,
      };

  bool get isPercent => switch (kind) {
        CampusItemBonusKind.academicPercent ||
        CampusItemBonusKind.techPercent ||
        CampusItemBonusKind.socialPercent ||
        CampusItemBonusKind.socialCostReductionPercent ||
        CampusItemBonusKind.moneyGainPercent ||
        CampusItemBonusKind.shopDiscountPercent ||
        CampusItemBonusKind.energyCostReductionPercent ||
        CampusItemBonusKind.sparkChancePercent ||
        CampusItemBonusKind.sparkIgnitionChancePercent ||
        CampusItemBonusKind.crossMajorEventWeightPercent ||
        CampusItemBonusKind.riskChancePercent =>
          true,
        _ => false,
      };

  bool get isMultiplier => switch (kind) {
        CampusItemBonusKind.sparkMultiplierPoints ||
        CampusItemBonusKind.sparkIgnitionMultiplierPoints ||
        CampusItemBonusKind.lowEnergySparkMultiplierPoints =>
          true,
        _ => false,
      };

  bool get isCurrency => switch (kind) {
        CampusItemBonusKind.moneyFlat ||
        CampusItemBonusKind.sparkMoneyBonus =>
          true,
        _ => false,
      };

  int get signedDisplayValue => isReduction ? -value.abs() : value;

  String get formattedValue {
    final v = signedDisplayValue;
    final sign = v < 0 ? '−' : '+';
    if (isMultiplier) {
      return '$sign${(v.abs() / 100).toStringAsFixed(2)}×';
    }
    final prefix = isCurrency ? '¥' : '';
    final suffix = isPercent ? '%' : '';
    return '$sign$prefix${v.abs()}$suffix';
  }

  String compactQualifier(bool isChinese) => '';

  String compactText(bool isChinese) => formattedValue;

  String detailedLabel(bool isChinese) => switch (kind) {
        CampusItemBonusKind.academicFlat => isChinese
            ? '立刻加${CampusStatMark.academic.zh}'
            : '${CampusStatMark.academic.en} now',
        CampusItemBonusKind.academicPercent =>
          isChinese ? CampusStatMark.academic.zh : CampusStatMark.academic.en,
        CampusItemBonusKind.techFlat => isChinese
            ? '立刻加${CampusStatMark.tech.zh}'
            : '${CampusStatMark.tech.en} now',
        CampusItemBonusKind.techPercent =>
          isChinese ? CampusStatMark.tech.zh : CampusStatMark.tech.en,
        CampusItemBonusKind.socialFlat => isChinese
            ? '立刻加${CampusStatMark.social.zh}'
            : '${CampusStatMark.social.en} now',
        CampusItemBonusKind.socialPercent =>
          isChinese ? CampusStatMark.social.zh : CampusStatMark.social.en,
        CampusItemBonusKind.socialCostReductionPercent => isChinese
            ? '${CampusStatMark.social.zh}开销'
            : '${CampusStatMark.social.en} cost',
        CampusItemBonusKind.moneyFlat => isChinese
            ? '立刻得${CampusStatMark.money.zh}'
            : '${CampusStatMark.money.en} now',
        CampusItemBonusKind.moneyGainPercent => isChinese ? '收入' : 'Income',
        CampusItemBonusKind.shopDiscountPercent =>
          isChinese ? '购买价格' : 'Shop price',
        CampusItemBonusKind.energyFlat => value < 0
            ? (isChinese
                ? '消耗${CampusStatMark.energy.zh}'
                : CampusStatMark.energy.en)
            : (isChinese
                ? '立刻回${CampusStatMark.energy.zh}'
                : '${CampusStatMark.energy.en} now'),
        CampusItemBonusKind.energyMax => isChinese
            ? '${CampusStatMark.energy.zh}上限'
            : '${CampusStatMark.energy.en} cap',
        CampusItemBonusKind.energyCostReductionPercent => isChinese
            ? '${CampusStatMark.energy.zh}消耗'
            : '${CampusStatMark.energy.en} cost',
        CampusItemBonusKind.restBonus => isChinese ? '休息恢复' : 'Rest recovery',
        CampusItemBonusKind.weeklyRestBonus =>
          isChinese ? '每周休整恢复' : 'Weekly rest recovery',
        CampusItemBonusKind.sparkChancePercent => isChinese
            ? '${CampusTerms.spark} 概率'
            : '${CampusTerms.spark} chance',
        CampusItemBonusKind.sparkIgnitionChancePercent => isChinese
            ? '下次 ${CampusTerms.spark} 判定概率'
            : 'Next ${CampusTerms.spark} roll chance',
        CampusItemBonusKind.sparkMultiplierPoints => isChinese
            ? '装备后 ${CampusTerms.spark}'
            : '${CampusTerms.spark} when equipped',
        CampusItemBonusKind.sparkIgnitionMultiplierPoints => isChinese
            ? '下次 ${CampusTerms.spark} 判定倍率'
            : 'Next ${CampusTerms.spark} roll multiplier',
        CampusItemBonusKind.lowEnergySparkMultiplierPoints => isChinese
            ? '${CampusTerms.bounceBack}（<${CampusModifierCaps.lowEnergySparkThreshold}）${CampusTerms.spark}'
            : '${CampusTerms.bounceBack} (<${CampusModifierCaps.lowEnergySparkThreshold}) ${CampusTerms.spark}',
        CampusItemBonusKind.sparkEnergyRecovery => isChinese
            ? '${CampusTerms.spark} 回${CampusStatMark.energy.zh}'
            : '${CampusTerms.spark} ${CampusStatMark.energy.en}',
        CampusItemBonusKind.sparkMoneyBonus => isChinese
            ? '${CampusTerms.spark} 加${CampusStatMark.money.zh}'
            : '${CampusTerms.spark} ${CampusStatMark.money.en}',
        CampusItemBonusKind.crossMajorEventWeightPercent => isChinese
            ? '跨专业事件权重'
            : 'Cross-major event weight',
        CampusItemBonusKind.weeklyEventCapBonus =>
          isChinese ? '每周事件上限' : 'Weekly event cap',
        CampusItemBonusKind.riskChancePercent =>
          isChinese ? CampusStatMark.chance.zh : CampusStatMark.chance.en,
      };

  String effectLine(bool isChinese) =>
      '${detailedLabel(isChinese)} $formattedValue';
}

CampusItemBonusKind? campusItemBonusKindForKey(String key) => switch (key) {
      'academic' => CampusItemBonusKind.academicFlat,
      'academicPercent' => CampusItemBonusKind.academicPercent,
      'tech' => CampusItemBonusKind.techFlat,
      'techPercent' => CampusItemBonusKind.techPercent,
      'social' => CampusItemBonusKind.socialFlat,
      'socialPercent' => CampusItemBonusKind.socialPercent,
      'socialCostReductionPercent' =>
        CampusItemBonusKind.socialCostReductionPercent,
      'money' => CampusItemBonusKind.moneyFlat,
      'moneyGainPercent' => CampusItemBonusKind.moneyGainPercent,
      'shopDiscountPercent' => CampusItemBonusKind.shopDiscountPercent,
      'energy' => CampusItemBonusKind.energyFlat,
      'energyMax' => CampusItemBonusKind.energyMax,
      'energyCostReductionPercent' =>
        CampusItemBonusKind.energyCostReductionPercent,
      'restBonus' => CampusItemBonusKind.restBonus,
      'weeklyRestBonus' => CampusItemBonusKind.weeklyRestBonus,
      'inspirationPercent' => CampusItemBonusKind.sparkChancePercent,
      'sparkIgnitionPercent' => CampusItemBonusKind.sparkIgnitionChancePercent,
      'sparkMultiplierPoints' => CampusItemBonusKind.sparkMultiplierPoints,
      'sparkIgnitionMultiplierPoints' =>
        CampusItemBonusKind.sparkIgnitionMultiplierPoints,
      'lowEnergySparkMultiplierPoints' =>
        CampusItemBonusKind.lowEnergySparkMultiplierPoints,
      'sparkEnergyRecovery' => CampusItemBonusKind.sparkEnergyRecovery,
      'sparkMoneyBonus' => CampusItemBonusKind.sparkMoneyBonus,
      'crossMajorEventWeightPercent' =>
        CampusItemBonusKind.crossMajorEventWeightPercent,
      'weeklyEventCapBonus' => CampusItemBonusKind.weeklyEventCapBonus,
      'riskChancePercent' => CampusItemBonusKind.riskChancePercent,
      _ => null,
    };

/// Resolves and aggregates item stat modifiers into canonical, non-duplicated
/// display entries. Modifiers sharing the same semantic [CampusItemBonusKind]
/// are summed before display and zero totals are omitted.
List<CampusItemBonusEntry> resolveCampusItemBonuses(
  Map<String, int> statModifiers,
) {
  final totals = <CampusItemBonusKind, int>{};
  for (final entry in statModifiers.entries) {
    final kind = campusItemBonusKindForKey(entry.key);
    if (kind == null || entry.value == 0) continue;
    totals.update(kind, (sum) => sum + entry.value, ifAbsent: () => entry.value);
  }
  return List.unmodifiable([
    for (final kind in CampusItemBonusKind.values)
      if ((totals[kind] ?? 0) != 0)
        CampusItemBonusEntry(kind: kind, value: totals[kind]!),
  ]);
}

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
    final entries = resolveCampusItemBonuses(item.statModifiers);
    final bonuses = [
      for (final entry in entries)
        _ItemBonus(
          entry: entry,
          detailed: detailed,
          compact: compact,
        ),
    ];
    if (detailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: bonuses,
      );
    }
    return Wrap(
      alignment: compact ? WrapAlignment.center : WrapAlignment.start,
      spacing: compact ? 6 : 8,
      runSpacing: 4,
      children: bonuses,
    );
  }
}

class _ItemBonus extends StatelessWidget {
  const _ItemBonus({
    required this.entry,
    required this.detailed,
    required this.compact,
  });

  final CampusItemBonusEntry entry;
  final bool detailed;
  final bool compact;

  List<Widget> _buildLeadingIcons(double iconSize, double fontSize) {
    final arrowStyle = TextStyle(
      color: entry.color,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.1,
    );
    return switch (entry.kind) {
      CampusItemBonusKind.sparkEnergyRecovery => <Widget>[
          Icon(CampusStatMark.spark.icon,
              size: iconSize, color: CampusStatMark.spark.color),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: Text('→', style: arrowStyle),
          ),
          Icon(CampusStatMark.energy.icon, size: iconSize, color: entry.color),
        ],
      CampusItemBonusKind.sparkMoneyBonus => <Widget>[
          Icon(CampusStatMark.spark.icon,
              size: iconSize, color: CampusStatMark.spark.color),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: Text('→', style: arrowStyle),
          ),
          Icon(CampusStatMark.money.icon, size: iconSize, color: entry.color),
        ],
      CampusItemBonusKind.lowEnergySparkMultiplierPoints => <Widget>[
          Icon(CampusStatMark.energy.icon,
              size: iconSize, color: CampusStatMark.energy.color),
          Text(
            '↓',
            style: arrowStyle.copyWith(color: CampusStatMark.energy.color),
          ),
          const SizedBox(width: 2),
          Icon(CampusStatMark.spark.icon, size: iconSize, color: entry.color),
        ],
      CampusItemBonusKind.socialCostReductionPercent => <Widget>[
          Icon(CampusStatMark.social.icon, size: iconSize, color: entry.color),
          const SizedBox(width: 1.5),
          Icon(CampusStatMark.money.icon, size: iconSize, color: entry.color),
        ],
      CampusItemBonusKind.restBonus || CampusItemBonusKind.weeklyRestBonus =>
        <Widget>[
          Icon(entry.icon, size: iconSize, color: entry.color),
          const SizedBox(width: 1.5),
          Icon(CampusStatMark.energy.icon, size: iconSize, color: entry.color),
        ],
      _ => <Widget>[
          Icon(entry.icon, size: iconSize, color: entry.color),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final isChinese = context.isChinese;
    final title = entry.detailedLabel(isChinese);
    final iconSize = compact ? 12.5 : 15.0;
    final fontSize = compact ? 11.0 : 13.0;
    final mark = Tooltip(
      message: '$title ${entry.formattedValue}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._buildLeadingIcons(iconSize, fontSize),
          const SizedBox(width: 2.5),
          Flexible(
            child: Text(
              entry.formattedValue,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: entry.color,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (!detailed) return mark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyle(color: entry.color))),
        const SizedBox(width: 8),
        mark,
      ]),
    );
  }
}

/// Icon-first visual strip for a [CampusItemSynergy]'s effects.
class CampusSynergyEffects extends StatelessWidget {
  const CampusSynergyEffects({
    super.key,
    required this.synergy,
    this.iconSize = 13,
    this.fontSize = 11.5,
  });

  final CampusItemSynergy synergy;
  final double iconSize;
  final double fontSize;

  Widget _chip(List<Widget> children) => Row(
        mainAxisSize: MainAxisSize.min,
        children: children,
      );

  TextStyle _style(Color color) => TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        height: 1.2,
      );

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    if (synergy.sparkEnergyRecovery > 0) {
      items.add(_chip([
        Icon(CampusStatMark.spark.icon,
            size: iconSize, color: CampusStatMark.spark.color),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text('→', style: _style(softInk)),
        ),
        Icon(CampusStatMark.energy.icon,
            size: iconSize, color: CampusStatMark.energy.color),
        const SizedBox(width: 2),
        Text('+${synergy.sparkEnergyRecovery}',
            style: _style(CampusStatMark.energy.color)),
      ]));
    }
    if (synergy.sparkMoneyBonus > 0) {
      items.add(_chip([
        Icon(CampusStatMark.spark.icon,
            size: iconSize, color: CampusStatMark.spark.color),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text('→', style: _style(softInk)),
        ),
        Icon(CampusStatMark.money.icon,
            size: iconSize, color: CampusStatMark.money.color),
        const SizedBox(width: 2),
        Text('+¥${synergy.sparkMoneyBonus}',
            style: _style(CampusStatMark.money.color)),
      ]));
    }
    if (synergy.sparkMultiplierPoints > 0) {
      items.add(_chip([
        Icon(CampusStatMark.spark.icon,
            size: iconSize, color: CampusStatMark.spark.color),
        const SizedBox(width: 2.5),
        Text(
          '+${(synergy.sparkMultiplierPoints / 100).toStringAsFixed(2)}×',
          style: _style(CampusStatMark.spark.color),
        ),
      ]));
    }
    if (synergy.inspirationPercent > 0) {
      items.add(_chip([
        Icon(CampusStatMark.spark.icon,
            size: iconSize, color: CampusStatMark.spark.color),
        const SizedBox(width: 2.5),
        Text(
          '+${synergy.inspirationPercent}%',
          style: _style(CampusStatMark.spark.color),
        ),
      ]));
    }
    if (synergy.sparkAutoRefreshBoard) {
      items.add(_chip([
        Icon(CampusStatMark.spark.icon,
            size: iconSize, color: CampusStatMark.spark.color),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text('→', style: _style(softInk)),
        ),
        Icon(Icons.refresh_rounded, size: iconSize, color: seafoam),
        const SizedBox(width: 2),
        Text('+1', style: _style(seafoam)),
      ]));
    }
    if (synergy.energyCostReductionPercent > 0) {
      items.add(_chip([
        Icon(CampusStatMark.energy.icon,
            size: iconSize, color: CampusStatMark.energy.color),
        const SizedBox(width: 2.5),
        Text(
          '−${synergy.energyCostReductionPercent}%',
          style: _style(CampusStatMark.energy.color),
        ),
      ]));
    }
    if (synergy.moneyGainPercent > 0) {
      items.add(_chip([
        Icon(CampusStatMark.money.icon,
            size: iconSize, color: CampusStatMark.money.color),
        const SizedBox(width: 2.5),
        Text(
          '+${synergy.moneyGainPercent}%',
          style: _style(CampusStatMark.money.color),
        ),
      ]));
    }
    for (final entry in synergy.statPercentBonuses.entries) {
      if (entry.value == 0) continue;
      final mark = CampusStatMark.forKey(entry.key);
      if (mark == null) continue;
      items.add(_chip([
        Icon(mark.icon, size: iconSize, color: mark.color),
        const SizedBox(width: 2.5),
        Text(
          '${entry.value > 0 ? '+' : '−'}${entry.value.abs()}%',
          style: _style(mark.color),
        ),
      ]));
    }
    return Tooltip(
      message: context.choose(synergy.effectEn, synergy.effectZh),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: items,
      ),
    );
  }
}

/// Numerical effects shown on an immediately usable supply.
List<CampusStatValue> consumableModifierValues(
  BuildContext context,
  model.CampusItem item,
) {
  final isChinese = context.isChinese;
  return [
    for (final entry in resolveCampusItemBonuses(item.statModifiers))
      CampusStatValue(
        stat: entry.stat,
        value: entry.signedDisplayValue,
        formattedValue: entry.formattedValue,
        label: entry.detailedLabel(isChinese),
        compact: true,
      ),
  ];
}

List<String> campusItemEffectLines(model.CampusItem item, bool isChinese) {
  final statLine = resolveCampusItemBonuses(item.statModifiers)
      .map((entry) => entry.effectLine(isChinese))
      .where((label) => label.isNotEmpty)
      .join(' · ');
  return [
    if (statLine.isNotEmpty) statLine,
  ];
}

Color campusItemAccentColor(model.CampusItem item) {
  final modifiers = item.statModifiers;
  if ((modifiers['energyMax'] ?? 0) > 0 ||
      (modifiers['weeklyRestBonus'] ?? 0) > 0 ||
      (modifiers['energy'] ?? 0) > 0 ||
      (modifiers['restBonus'] ?? 0) > 0 ||
      (modifiers['sparkEnergyRecovery'] ?? 0) > 0 ||
      (modifiers['energyCostReductionPercent'] ?? 0) > 0) {
    return CampusStatMark.energy.color;
  }
  if ((modifiers['academic'] ?? 0) > 0 ||
      (modifiers['academicPercent'] ?? 0) > 0) {
    return CampusStatMark.academic.color;
  }
  if ((modifiers['tech'] ?? 0) > 0 || (modifiers['techPercent'] ?? 0) > 0) {
    return CampusStatMark.tech.color;
  }
  if ((modifiers['social'] ?? 0) > 0 ||
      (modifiers['socialPercent'] ?? 0) > 0 ||
      (modifiers['socialCostReductionPercent'] ?? 0) > 0) {
    return CampusStatMark.social.color;
  }
  if ((modifiers['money'] ?? 0) > 0 ||
      (modifiers['moneyGainPercent'] ?? 0) > 0 ||
      (modifiers['sparkMoneyBonus'] ?? 0) > 0 ||
      (modifiers['shopDiscountPercent'] ?? 0) > 0) {
    return CampusStatMark.money.color;
  }
  return switch (item.category) {
    'tech' => CampusStatMark.tech.color,
    'social' => CampusStatMark.social.color,
    'money' => CampusStatMark.money.color,
    'energy' => CampusStatMark.energy.color,
    'academic' || 'consumable' => CampusStatMark.academic.color,
    _ => CampusFallbackPolicy.failMissingConfig(
      'item_bonuses',
      'Unknown item category "${item.category}" for "${item.id}".',
    ),
  };
}
