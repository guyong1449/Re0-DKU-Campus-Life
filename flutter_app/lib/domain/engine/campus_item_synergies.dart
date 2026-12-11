part of 'campus_shop_engine.dart';

class CampusItemSynergy {
  const CampusItemSynergy({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.requirementZh,
    required this.requirementEn,
    this.sparkEnergyRecovery = 0,
    this.sparkMoneyBonus = 0,
    this.sparkMultiplierPoints = 0,
    this.inspirationPercent = 0,
    this.sparkAutoRefreshBoard = false,
    this.statPercentBonuses = const {},
    this.energyCostReductionPercent = 0,
    this.moneyGainPercent = 0,
  });

  final String id;
  final String nameZh;
  final String nameEn;
  final String requirementZh;
  final String requirementEn;
  final int sparkEnergyRecovery;
  final int sparkMoneyBonus;
  final int sparkMultiplierPoints;
  final int inspirationPercent;
  final bool sparkAutoRefreshBoard;
  final Map<String, int> statPercentBonuses;
  final int energyCostReductionPercent;
  final int moneyGainPercent;

  String get effectZh {
    final parts = <String>[];
    if (sparkEnergyRecovery > 0) {
      parts.add('${CampusTerms.spark} 返还 +$sparkEnergyRecovery 精力');
    }
    if (sparkMoneyBonus > 0) {
      parts.add('${CampusTerms.spark} 返还 +¥$sparkMoneyBonus');
    }
    if (sparkMultiplierPoints > 0) {
      parts.add(
        '${CampusTerms.spark} +${(sparkMultiplierPoints / 100).toStringAsFixed(2)}×',
      );
    }
    if (inspirationPercent > 0) {
      parts.add('${CampusTerms.spark} 概率 +$inspirationPercent%');
    }
    if (sparkAutoRefreshBoard) {
      parts.add('触发后，下次免费换一批任务');
    }
    if (energyCostReductionPercent > 0) {
      parts.add('精力消耗 -$energyCostReductionPercent%');
    }
    if (moneyGainPercent > 0) {
      parts.add('金钱收益 +$moneyGainPercent%');
    }
    for (final entry in statPercentBonuses.entries) {
      if (entry.value == 0) continue;
      final label = switch (entry.key) {
        'academic' => '学业',
        'tech' => '技能',
        'social' => '人际',
        _ => CampusFallbackPolicy.failMissingConfig('item.synergyStat', 'Unknown synergy stat "${entry.key}"'),
      };
      parts.add('$label ${entry.value > 0 ? '+' : ''}${entry.value}%');
    }
    return parts.join(' · ');
  }

  String get effectEn {
    final parts = <String>[];
    if (sparkEnergyRecovery > 0) {
      parts.add(
        '${CampusTerms.spark} refunds +$sparkEnergyRecovery ${CampusTerms.energy}',
      );
    }
    if (sparkMoneyBonus > 0) {
      parts.add('${CampusTerms.spark} refunds +¥$sparkMoneyBonus');
    }
    if (sparkMultiplierPoints > 0) {
      parts.add(
        '+${(sparkMultiplierPoints / 100).toStringAsFixed(2)}× ${CampusTerms.spark}',
      );
    }
    if (inspirationPercent > 0) {
      parts.add('${CampusTerms.spark} +$inspirationPercent%');
    }
    if (sparkAutoRefreshBoard) {
      parts.add('Next task refresh is free after ${CampusTerms.spark}');
    }
    if (energyCostReductionPercent > 0) {
      parts.add('${CampusTerms.energy} cost -$energyCostReductionPercent%');
    }
    if (moneyGainPercent > 0) {
      parts.add('${CampusTerms.money} +$moneyGainPercent%');
    }
    for (final entry in statPercentBonuses.entries) {
      if (entry.value == 0) continue;
      final label = switch (entry.key) {
        'academic' => 'Academic',
        'tech' => 'Skill',
        'social' => CampusTerms.social,
        _ => CampusFallbackPolicy.failMissingConfig('item.synergyStat', 'Unknown synergy stat "${entry.key}"'),
      };
      parts.add('$label ${entry.value > 0 ? '+' : ''}${entry.value}%');
    }
    return parts.join(' · ');
  }

  static const List<CampusItemSynergy> catalog = <CampusItemSynergy>[
    CampusItemSynergy(
      id: 'focused_pair',
      nameZh: '专注共鸣',
      nameEn: 'Focused Resonance',
      requirementZh: '装备 2 件同类道具',
      requirementEn: 'Equip 2 items from the same category',
      sparkEnergyRecovery: 3,
      sparkMultiplierPoints: 20,
    ),
    CampusItemSynergy(
      id: 'versatile_trio',
      nameZh: '多元搭配',
      nameEn: 'Balanced Loadout',
      requirementZh: '装备 3 件不同类别的道具',
      requirementEn: 'Equip items from 3 different categories',
      sparkEnergyRecovery: 3,
      inspirationPercent: 8,
      sparkAutoRefreshBoard: true,
    ),
  ];

  bool matches(List<CampusItem> items, Map<String, int> categoryCounts) =>
      switch (id) {
        'focused_pair' => categoryCounts.values.any((count) => count >= 2),
        'versatile_trio' => items.length >= 3 && categoryCounts.length >= 3,
        _ => CampusFallbackPolicy.failMissingConfig(
            'item.synergyId',
            'Unknown synergy id "$id"',
          ),
      };

  /// Summary percentage value for the compact '共鸣加成 +X%' indicator.
  int get headlineBonusPercent =>
      sparkMultiplierPoints +
      inspirationPercent +
      energyCostReductionPercent +
      moneyGainPercent +
      statPercentBonuses.values.fold<int>(0, (sum, v) => sum + v);

  ({int current, int target, bool active}) progressFor(List<CampusItem> items) {
    final counts = <String, int>{};
    for (final item in items) {
      counts.update(item.category, (v) => v + 1, ifAbsent: () => 1);
    }
    final active = matches(items, counts);
    return switch (id) {
      'focused_pair' => (
          current: counts.values.isEmpty
              ? 0
              : counts.values.reduce((a, b) => a > b ? a : b).clamp(0, 2),
          target: 2,
          active: active,
        ),
      'versatile_trio' => (
          current: counts.length.clamp(0, 3),
          target: 3,
          active: active,
        ),
      _ => CampusFallbackPolicy.failMissingConfig(
          'item.synergyId',
          'Unknown synergy id "$id"',
        ),
    };
  }
}
