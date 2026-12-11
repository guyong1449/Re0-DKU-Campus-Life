import 'dart:math' show max;

import '../models/campus_run.dart';
import 'campus_achievement_state.dart';
import 'campus_balance_config.dart';
import 'campus_copy_config.dart' show CampusTerms;

enum AchievementBonusKind {
  academicSpark(
      CampusAchievementBalance.academicSparkPerTier,
      CampusAchievementBalance.academicSparkCap,
      {'academic_evergreen', 'attendance_streak', 'study_checkin'}),
  researchSpark(CampusAchievementBalance.researchSparkPerTier,
      CampusAchievementBalance.researchSparkCap, {
    'code_sleepless',
    'lab_marathon',
    'inspiration_combo',
    'research_progress'
  }),
  socialRisk(
      CampusAchievementBalance.socialRiskPerTier,
      CampusAchievementBalance.socialRiskCap,
      {'campus_popularity', 'dayuwan_regular', 'heartbeats'}),
  shopDiscount(
      CampusAchievementBalance.shopDiscountPerTier,
      CampusAchievementBalance.shopDiscountCap,
      {'shop_regular', 'savvy_shopper'}),
  energyMax(
      CampusAchievementBalance.energyMaxPerTier,
      CampusAchievementBalance.energyMaxCap,
      {'energy_manager', 'campus_life_regular'}),
  rareDrop(
      CampusAchievementBalance.rareDropPerTier,
      CampusAchievementBalance.rareDropCap,
      {'treasure_bag', 'rare_collector', 'parallel_self'}),
  startingMoney(CampusAchievementBalance.startingMoneyPerTier,
      CampusAchievementBalance.startingMoneyCap, {
    'deadline_master',
    'event_handler',
    'hidden_spark',
  }),
  restRecovery(
      CampusAchievementBalance.restRecoveryPerTier,
      CampusAchievementBalance.restRecoveryCap,
      {'dorm_mushroom', 'seven_week_explorer'}),
  workAndTaskBonus(CampusAchievementBalance.workAndTaskBonusPerTier,
      CampusAchievementBalance.workAndTaskBonusCap, {
    'money_maker',
    'full_stack_generalist',
    'first_equipment',
    'route_walker',
    'credit_collector',
    'gpu_hunter',
    'social_circle',
    'gear_catalog',
  });

  const AchievementBonusKind(this.perTier, this.cap, this.trackIds);
  final int perTier;
  final int cap;
  final Set<String> trackIds;
  String get counterKey => 'achievementBonus:$name';
  static String _formatMult(int points) => (points / 100)
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0$'), '')
      .replaceFirst(RegExp(r'\.0$'), '');

  static AchievementBonusKind? forTrack(String id) =>
      values.where((kind) => kind.trackIds.contains(id)).firstOrNull;

  (String, String) label(int points) => switch (this) {
        academicSpark => ('Study Spark +$points%', '学业 ${CampusTerms.spark} 率 +$points%'),
        researchSpark => ('Spark +${_formatMult(points)}×', '${CampusTerms.spark} 倍率 +${_formatMult(points)}×'),
        socialRisk => ('Social Risk +$points%', '人际胜率 +$points%'),
        shopDiscount => ('Shop Discount +$points%', '小卖部折扣 +$points%'),
        energyMax => ('Max Energy +$points', '精力上限 +$points'),
        rareDrop => ('Rare Drops +$points%', '稀有掉落率 +$points%'),
        startingMoney => ('Starting Cash +¥$points', '开局资金 +¥$points'),
        restRecovery => ('Rest Energy +$points', '休整回精力 +$points'),
        workAndTaskBonus => ('Work & Task +$points%', '打工任务 +$points%'),
      };
}

/// AchievementState owns unlocks. The derived run snapshot travels through
/// the same save/draft boundary as shop, event and action resolution.
class AchievementBonusSnapshot {
  AchievementBonusSnapshot.fromState(AchievementState state)
      : _points = {
          for (final kind in AchievementBonusKind.values)
            kind: (kind.trackIds.fold<int>(
                      0,
                      (sum, id) => sum + max(0, state.unlockedLevels[id] ?? 0),
                    ) *
                    kind.perTier)
                .clamp(0, kind.cap),
        };

  AchievementBonusSnapshot.fromRun(CampusRun run)
      : _points = {
          for (final kind in AchievementBonusKind.values)
            kind: (run.roguelikeCounters[kind.counterKey] ?? 0)
                .clamp(0, kind.cap),
        };

  final Map<AchievementBonusKind, int> _points;
  int points(AchievementBonusKind kind) => _points[kind] ?? 0;
  double fraction(AchievementBonusKind kind) => points(kind) / 100;

  /// Pure read-only preview of [enhancedPayout] so UI previews never mutate
  /// `run.roguelikeCounters`.
  static int previewEnhancedPayout(CampusRun run, int payout,
      {required String source}) =>
      enhancedPayout(run, payout, source: source, previewCarry: {});

  /// Keep hundredths separately by payout type so small integer rewards
  /// earn the full percentage without converting a stat's fraction to cash.
  static int enhancedPayout(CampusRun run, int payout,
      {required String source, Map<String, int>? previewCarry}) {
    final percent = AchievementBonusSnapshot.fromRun(run)
        .points(AchievementBonusKind.workAndTaskBonus);
    if (percent == 0 || payout <= 0) return payout;
    final key = 'achievementPayoutRemainder:$source';
    final hundredths =
        payout * percent + (previewCarry?[key] ?? run.roguelikeCounters[key] ?? 0).clamp(0, 99);
    final remainder = hundredths % 100;
    if (previewCarry != null) {
      previewCarry[key] = remainder;
    } else if (remainder == 0) {
      run.roguelikeCounters.remove(key);
    } else {
      run.roguelikeCounters[key] = remainder;
    }
    return payout + hundredths ~/ 100;
  }

  void applyTo(CampusRun run) {
    for (final kind in AchievementBonusKind.values) {
      final value = points(kind);
      if (value == 0) {
        run.roguelikeCounters.remove(kind.counterKey);
      } else {
        run.roguelikeCounters[kind.counterKey] = value;
      }
    }
  }
}
