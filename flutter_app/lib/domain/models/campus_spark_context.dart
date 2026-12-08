import '../engine/campus_copy_config.dart';

/// Additive multiplier sources before the existing final multiplier floor.
/// Kept outside CampusRun so a single action never adds save counters.
class CampusSparkBreakdown {
  const CampusSparkBreakdown({
    required this.base,
    required this.overflow,
    required this.flowCombo,
    required this.equipment,
    required this.achievement,
    required this.ignition,
    required this.totalMultiplier,
  });

  final double base;
  final double overflow;
  final double flowCombo;
  final double equipment;
  final double achievement;
  final double ignition;
  final double totalMultiplier;

  List<({String zh, String en, double amount})> get sources => [
        (zh: '基础', en: 'Base', amount: base),
        (zh: '概率溢出', en: 'Chance overflow', amount: overflow),
        (zh: CampusTerms.hit, en: CampusTerms.hit, amount: flowCombo),
        (zh: '装备', en: 'Equipment', amount: equipment),
        (zh: '成就', en: 'Achievement', amount: achievement),
        (zh: '点燃', en: 'Ignition', amount: ignition),
      ];
}

/// One shared roll and reward ledger for dialogue, action and task rewards.
/// Reward amounts are recorded before stat caps, matching settlement display.
class CampusSparkContext {
  CampusSparkContext({
    required this.triggered,
    required this.chance,
    required this.rawChance,
    required this.breakdown,
  });

  final bool triggered;
  final double chance;
  final double rawChance;
  final CampusSparkBreakdown breakdown;
  final Map<String, int> _base = {};
  final Map<String, int> _boosted = {};

  double get gainMultiplier => triggered ? breakdown.totalMultiplier : 1.0;
  Map<String, int> get base => Map.unmodifiable(_base);
  Map<String, int> get boosted => Map.unmodifiable(_boosted);

  void recordReward(String stat, int base, int boosted) {
    _base.update(stat, (value) => value + base, ifAbsent: () => base);
    _boosted.update(stat, (value) => value + boosted, ifAbsent: () => boosted);
  }

  /// Replace the draft ledger only after its scheduler snapshot is saved.
  void acceptSettlement(CampusSparkContext settled) {
    _base
      ..clear()
      ..addAll(settled._base);
    _boosted
      ..clear()
      ..addAll(settled._boosted);
  }
}
