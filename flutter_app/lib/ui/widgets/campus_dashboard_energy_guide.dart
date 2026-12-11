import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusTerms;
import '../../domain/engine/campus_engine.dart';
import '../../domain/engine/campus_shop_engine.dart' show ItemModifierPipeline;
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_notices.dart' show campusRecoveryQuote;
import 'campus_stat_value.dart';
import '../../domain/engine/campus_gameplay.dart';
import '../../domain/engine/campus_gameplay_action_rules.dart';

int get campusEarlyRestSparkPercent =>
    (CampusSparkEngine.wellRestedInspirationBonus * 100).round();

void showCampusEnergyRulesDialog(
  BuildContext context, {
  required ValueGetter<CampusRun> getRun,
  required ValueGetter<int> getActionSlot,
}) {
  getRun().roguelikeCounters['energyGuideSeen'] = 1;
  showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-energy-rules-dialog'),
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Row(
        children: [
          Icon(CampusStatMark.energy.icon, size: 19, color: CampusStatMark.energy.color),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              dialog.choose(CampusStatMark.energy.en, CampusStatMark.energy.zh),
              style: campusHeading.copyWith(fontSize: 16),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: _energyGuideBullets(
          dialog,
          getRun: getRun,
          getActionSlot: getActionSlot,
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('campus-energy-guide-dismiss'),
          onPressed: () => Navigator.of(dialog).pop(),
          child: const Text(CampusTerms.gotIt),
        ),
      ],
    ),
  );
}

Widget _energyGuideBullets(
  BuildContext context, {
  required ValueGetter<CampusRun> getRun,
  required ValueGetter<int> getActionSlot,
}) {
  final cap = CampusActionRules.energyMaxForRun(getRun());
  const floor = CampusRoguelikeEngine.exhaustedRecoveryFloor;
  const heavy = CampusBalanceConfig.heavyActionEnergyCost;
  const light = CampusBalanceConfig.lightActionEnergyCost;
  const fatigueThreshold = CampusBalanceConfig.weeklyFatigueSoftThreshold;
  const fatigueStep = CampusBalanceConfig.weeklyFatigueEnergyStep;
  const deep = CampusBalanceConfig.deepRestMaxActions;
  const wellRestedActs = CampusBalanceConfig.wellRestedActionCount;
  const lowThreshold = CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold;
  final exhausted =
      (CampusBalanceConfig.exhaustedRecoveryRatio * 100).round();
  const meals = CampusBalanceConfig.weeklyRecoveryMeals;
  const mealRecovery = CampusBalanceConfig.mealRecoveryEnergy;
  final mealsLeft =
      math.max(0, meals - CampusActionRules.recoveryMealsUsed(getRun()));
  final pipeline = ItemModifierPipeline.forRun(getRun());
  final sparkRefund = CampusSparkEngine.sparkEnergyRecoveryForRun(getRun(),
      pipeline: pipeline);
  final quote = campusRecoveryQuote(getRun().totalWeekPlayed, getActionSlot());
  final isLow = getRun().energy < lowThreshold;

  Widget statBox({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    required Color fill,
  }) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: .28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 13.5, color: accent),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  color: accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      );

  Widget iconTag(
    IconData icon,
    String text,
    Color accent, {
    Color? fill,
    Widget? value,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
        decoration: BoxDecoration(
          color: fill ?? accent.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: .30)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12.5, color: accent),
            const SizedBox(width: 3.5),
            Flexible(
              child: value ??
                  Text(
                    text,
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
            ),
          ],
        ),
      );

  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isLow ? energyMist : surfaceCardMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isLow ? energyAccent.withValues(alpha: .35) : borderSubtle,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1.5),
              child: Icon(
                CampusStatMark.social.icon,
                size: 15,
                color: isLow ? energyAccent : CampusStatMark.social.color,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                context.choose(
                  '${quote.$1}: "${quote.$3}"',
                  '${quote.$2}：「${quote.$4}」',
                ),
                style: const TextStyle(
                  color: gameInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          statBox(
            icon: CampusStatMark.energy.icon,
            label: context.choose(CampusStatMark.energy.en, CampusStatMark.energy.zh),
            value: '${getRun().energy} / $cap',
            accent: isLow ? alert : CampusStatMark.energy.color,
            fill: isLow ? socialClayMist : energyMist,
          ),
          const SizedBox(width: 8),
          statBox(
            icon: Icons.ramen_dining_outlined,
            label: context.choose(
                'Meals ($mealsLeft/$meals)', '补给餐 ($mealsLeft/$meals)'),
            value: '+$mealRecovery',
            accent: actionMealAccent,
            fill: energyMist,
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          iconTag(
            CampusStatMark.energy.icon,
            context.choose(
                'Heavy -$heavy · Light -$light', '重 -$heavy · 轻 -$light'),
            energyAccent,
            fill: energyMist,
          ),
          iconTag(
            Icons.speed_rounded,
            '',
            energyAccent,
            fill: energyMist,
            value: Wrap(
              spacing: 4,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.choose(
                      '>$fatigueThreshold acts', '>$fatigueThreshold 动'),
                  style: const TextStyle(
                    color: energyAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                CampusStatValue(
                  stat: CampusStatMark.energy,
                  value: -fatigueStep,
                  suffix: context.choose('/act', '/动'),
                  label: context.choose(
                    'Extra ${CampusStatMark.energy.en} cost per action',
                    '每动额外消耗${CampusStatMark.energy.zh}',
                  ),
                  compact: true,
                ),
              ],
            ),
          ),
          iconTag(
            Icons.bedtime_outlined,
            '',
            seafoam,
            fill: academicMist,
            value: Wrap(
              spacing: 4,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.choose(
                    '≤ $deep acts → $cap ·',
                    '≤ $deep 动早休 → 满 $cap ·',
                  ),
                  style: const TextStyle(
                    color: seafoam,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CampusStatMark.spark.icon,
                      size: 12,
                      color: sparkAccent,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '+$campusEarlyRestSparkPercent% ×$wellRestedActs',
                      style: const TextStyle(
                        color: sparkAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (sparkRefund > 0)
            iconTag(
              CampusStatMark.spark.icon,
              '',
              CampusStatMark.spark.color,
              fill: sparkMist,
              value: CampusStatValue(
                stat: CampusStatMark.energy,
                value: sparkRefund,
                label: context.choose(
                  '${CampusStatMark.energy.en} recovered on ${CampusTerms.spark}',
                  '${CampusTerms.spark} 触发回复${CampusStatMark.energy.zh}',
                ),
                compact: true,
              ),
            ),
          iconTag(
            Icons.battery_alert_rounded,
            '< $lowThreshold ${CampusTerms.bounceBack}',
            alert,
            fill: socialClayMist,
          ),
          iconTag(
            Icons.battery_0_bar_rounded,
            context.choose(
              '0 → next week $exhausted% (≥$floor)',
              '0 → 下周 $exhausted% (≥$floor)',
            ),
            alert,
            fill: socialClayMist,
          ),
        ],
      ),
    ],
  );
}
