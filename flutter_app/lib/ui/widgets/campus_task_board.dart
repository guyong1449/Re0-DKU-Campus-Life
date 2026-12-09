import '../../domain/engine/campus_spark_engine.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_task_card.dart';

import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';
import 'campus_stat_value.dart';

/// Shared flame Hit pill reused across the HUD, Task Board, and Spark help dialog.
class CampusFlowComboBadge extends StatelessWidget {
  const CampusFlowComboBadge({
    super.key,
    required this.combo,
    this.showMax = false,
    this.showSparkBonus = true,
    this.compact = false,
    this.onTap,
  });

  final int combo;
  final bool showMax;
  final bool showSparkBonus;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final active = combo > 0;
    final pct =
        (combo * CampusSparkAndTaskBalance.comboInspirationBonus * 100).round();
    final label = showMax
        ? '×$combo / ×${CampusSparkAndTaskBalance.maxFlowCombo}'
        : CampusTerms.hitCombo(combo, showSparkBonus ? pct : null);
    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 8.5,
        vertical: compact ? 4.5 : 4,
      ),
      decoration: BoxDecoration(
        color: flameComboAccent.withValues(alpha: active ? .14 : .08),
        borderRadius: BorderRadius.circular(compact ? 10 : 999),
        border: Border.all(
          color: flameComboAccent.withValues(alpha: active ? .42 : .24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: compact ? 13.5 : 14,
            color: flameComboAccent.withValues(alpha: active ? 1.0 : .68),
          ),
          const SizedBox(width: 3.5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: flameComboInk.withValues(alpha: active ? 1.0 : .72),
                fontSize: compact ? 10.5 : 11.5,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(compact ? 10 : 999),
      child: InkWell(
        borderRadius: BorderRadius.circular(compact ? 10 : 999),
        onTap: onTap,
        child: pill,
      ),
    );
  }
}

Future<void> showCampusSparkHelp(BuildContext context, CampusRun run) {
  final spark = CampusSparkEngine.inspirationBreakdown(run);
  final pipeline = ItemModifierPipeline.forRun(run);
  int percent(double value) => (value * 100).round();
  final chance = spark.chance;
  final chancePercent = percent(chance);
  final base = percent(spark.base);
  final combo = percent(spark.combo);
  final early = percent(spark.earlyRest);
  final miss = percent(spark.missStreak);
  final gear = percent(spark.gearAndDrink);
  final low = percent(spark.lowEnergy);
  final multiplier = CampusSparkEngine.sparkMultiplierLabel(
    CampusSparkEngine.totalSparkMultiplier(run, chance),
  );
  final sparkEnergy = CampusSparkEngine.sparkEnergyRecoveryForRun(run, pipeline: pipeline);
  final sparkMoney = pipeline.sparkMoneyBonus;

  final currentCombo =
      run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
  const hardPity = CampusSparkAndTaskBalance.sparkHardPityStreak;
  const clutchThreshold = CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold;
  final clutchPct = percent(CampusSparkAndTaskBalance.lowEnergyAdrenalineBonus);
  const clutchEnergy = CampusSparkAndTaskBalance.lowEnergySparkRecoveryBonus;
  const cashOutMin = CampusSparkAndTaskBalance.flowComboCashOutMinStacks;
  const dropMin = CampusSparkAndTaskBalance.flowComboCashOutDropThreshold;
  const boostMin = CampusSparkAndTaskBalance.flowComboMultiplierThreshold;
  final overflowRatioLabel = CampusSparkEngine.sparkMultiplierLabel(
    CampusSparkAndTaskBalance.overflowChanceToMultiplierRatio,
  );
  final chancePartsEn = <String>[
    'Base $base%',
    if (combo > 0) '${CampusTerms.hit} +$combo%',
    if (early > 0) 'Early rest +$early%',
    if (spark.hardPity) 'Hard pity 100%' else if (miss > 0) 'Pity +$miss%',
    if (gear > 0) 'Gear +$gear%',
    if (low > 0) '${CampusTerms.bounceBack} +$low%',
  ];
  final chancePartsZh = <String>[
    '基础 $base%',
    if (combo > 0) '${CampusTerms.hit} +$combo%',
    if (early > 0) '早休 +$early%',
    if (spark.hardPity) '保底必亮 100%' else if (miss > 0) '保底 +$miss%',
    if (gear > 0) '装备/饮品 +$gear%',
    if (low > 0) '${CampusTerms.bounceBack} +$low%',
  ];

  Widget metricCard({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    required Color fill,
    Key? valueKey,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: .28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13.5, color: accent),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent.withValues(alpha: .88),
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
              key: valueKey,
              style: TextStyle(
                color: accent,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                height: 1.1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget miniChip(IconData icon, String label, Color accent, Color fill) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: .32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: accent),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('campus-spark-help-dialog'),
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: const Row(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 19, color: sparkAccent),
          SizedBox(width: 7),
          Text(CampusTerms.spark),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                metricCard(
                  icon: Icons.auto_awesome_rounded,
                  label: context.choose('Chance', '触发概率'),
                  value: '$chancePercent%',
                  accent: sparkAccent,
                  fill: sparkMist,
                ),
                const SizedBox(width: 8),
                metricCard(
                  icon: Icons.trending_up_rounded,
                  label: context.choose('Multiplier', '当前倍率'),
                  value: '×$multiplier',
                  accent: sparkAccent,
                  fill: sparkMist,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              key: const ValueKey('campus-spark-help-chance'),
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final part in (context.isChinese ? chancePartsZh : chancePartsEn))
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: surfaceCard,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: borderDefault),
                    ),
                    child: Text(
                      part,
                      style: const TextStyle(
                        color: softInk,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CampusFlowComboBadge(
                        combo: currentCombo,
                        showMax: true,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          context.choose(
                            '${CampusTerms.hit} (+${(CampusSparkAndTaskBalance.comboInspirationBonus * 100).round()}% each)',
                            '${CampusTerms.hit}（每层 +${(CampusSparkAndTaskBalance.comboInspirationBonus * 100).round()}%）',
                          ),
                          style: const TextStyle(
                            color: gameInk,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    context.choose(
                      '1. Actions roll for Spark, guaranteed after $hardPity misses in a row. Below $clutchThreshold Energy, ${CampusTerms.bounceBack} adds +$clutchPct% chance and +$clutchEnergy Spark Energy.\n'
                      '2. Chaining task board cards scales rewards linearly and boosts Spark multiplier & Energy from ×$boostMin. Cash out at ×$cashOutMin+ for extra Money & Energy (×$dropMin+ drops 1 item).\n'
                      '3. Spark chance over 100% converts 1:$overflowRatioLabel into extra multiplier.',
                      '1. 行动都会概率触发 ${CampusTerms.spark} ，最多连续 $hardPity 次未触发后下次必亮；精力低于 $clutchThreshold 进入${CampusTerms.bounceBack}可多拿 +$clutchPct% 概率与 +$clutchEnergy 回精。\n'
                      '2. 跟着任务板连做叠 Hit 会线性加奖励，$boostMin 层起还会加 ${CampusTerms.spark} 倍率与回精；叠满 $cashOutMin 层以上随时可以结算 Hit 换金钱与精力（满 $dropMin 层额外掉 1 件道具）。\n'
                      '3. 概率超过 100% 不会浪费，超出部分按 1:$overflowRatioLabel 自动转为倍率。',
                    ),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              key: const ValueKey('campus-spark-help-effect'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: sparkMist.withValues(alpha: .65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sparkAccent.withValues(alpha: .25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.card_giftcard_rounded,
                        size: 16, color: sparkAccent),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      context.choose(
                        'Boosts gains by current multiplier & guarantees 1 drop',
                        '本次收益按当前倍率放大，并保底掉 1 件道具',
                      ),
                      style: const TextStyle(
                        color: sparkAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (sparkEnergy > 0 || sparkMoney > 0) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.choose('Refund', '触发返还'),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (sparkEnergy > 0)
                    miniChip(
                      Icons.bolt_rounded,
                      context.choose('+$sparkEnergy E', '+$sparkEnergy 精力'),
                      energyAccent,
                      energyMist,
                    ),
                  if (sparkMoney > 0)
                    miniChip(
                      Icons.payments_outlined,
                      '+¥$sparkMoney',
                      moneyAccent,
                      moneyMist,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              key: const ValueKey('campus-spark-help-lead'),
              spacing: 5,
              runSpacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (label, icon) in [
                  (CampusTerms.study, CampusStatMark.academic.icon),
                  (CampusTerms.research, CampusStatMark.tech.icon),
                  (CampusTerms.social, CampusStatMark.social.icon),
                  (CampusTerms.club, Icons.groups_outlined),
                  (CampusTerms.life, Icons.wb_sunny_outlined),
                  (CampusTerms.work, Icons.work_outline_rounded),
                ])
                  miniChip(icon, label, sparkAccent, sparkMist),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              context.choose(
                'Meals and rest do not trigger Spark.',
                '以上行动可触发（用餐与休整不触发）。',
              ),
              style: const TextStyle(
                color: softInk,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text(CampusTerms.gotIt),
        ),
      ],
    ),
  );
}

class CampusTaskBoard extends StatefulWidget {
  const CampusTaskBoard({
    super.key,
    required this.run,
    required this.onTask,
    required this.onRefresh,
    required this.onUnlock,
    this.onCashOut,
    this.costLabelForAction,
    this.beforeCards = const SizedBox.shrink(),
    this.showDailyCards = true,
    this.disarmToken = 0,
  });

  final CampusRun run;
  final Widget beforeCards;
  final bool showDailyCards;
  final int disarmToken;
  final ValueChanged<CampusTaskCard> onTask;
  final Future<bool> Function() onRefresh;
  final Future<bool> Function()? onCashOut;
  final Future<bool> Function(String itemId) onUnlock;
  final String Function(String actionId)? costLabelForAction;

  @override
  State<CampusTaskBoard> createState() => _CampusTaskBoardState();
}

class _CampusTaskBoardState extends State<CampusTaskBoard> {
  bool _busy = false;
  int? _armedTaskId;
  DateTime? _armedAt;

  @override
  void didUpdateWidget(covariant CampusTaskBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.disarmToken != widget.disarmToken && _armedTaskId != null) {
      _armedTaskId = null;
      _armedAt = null;
    }
  }

  void _armOrStartTask(CampusTaskCard card) {
    if (_busy) return;
    if (_armedTaskId != card.id) {
      setState(() {
        _armedTaskId = card.id;
        _armedAt = DateTime.now();
      });
      return;
    }
    if (_armedAt != null &&
        DateTime.now().difference(_armedAt!) <
            const Duration(milliseconds: 150)) {
      return;
    }
    setState(() {
      _armedTaskId = null;
      _armedAt = null;
    });
    widget.onTask(card);
  }

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unlock(String itemId) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onUnlock(itemId);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cashOut() async {
    final action = widget.onCashOut;
    if (_busy || action == null) return;
    setState(() {
      _busy = true;
      _armedTaskId = null;
      _armedAt = null;
    });
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final refreshPrice = CampusTaskBoardEngine.refreshPrice(run);
    final locked = run.lockedTaskCard;
    final pipeline = ItemModifierPipeline.forRun(run);
    final combo = run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
    final sparkEnergy = CampusSparkEngine.sparkEnergyRecoveryForRun(run, pipeline: pipeline);
    final sparkMoney = pipeline.sparkMoneyBonus;
    final cashOut = CampusTaskBoardEngine.previewCashOut(run);
    final canCashOut = cashOut != null && widget.onCashOut != null;
    Widget cashOutButton() => OutlinedButton(
          key: const ValueKey('campus-hit-cashout-button'),
          onPressed: _busy ? null : _cashOut,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Wrap(
            spacing: 5,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(CampusTerms.cashOut),
              if (cashOut != null) ...[
                CampusStatValue(stat: CampusStatMark.money,
                    value: cashOut.money, prefix: '¥', compact: true),
                if (cashOut.energy != 0)
                  CampusStatValue(stat: CampusStatMark.energy,
                      value: cashOut.energy, compact: true),
                if (cashOut.dropsItem)
                  const CampusStatValue(stat: CampusStatMark.item,
                      value: 1, compact: true),
              ],
            ],
          ),
        );
    return Column(
      key: const ValueKey('campus-task-board'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showDailyCards) ...[
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (combo > 0)
                      CampusFlowComboBadge(
                        key: const ValueKey('campus-flow-combo-badge'),
                        combo: combo,
                      ),
                    if (canCashOut) cashOutButton(),
                    if (sparkEnergy > 0 || sparkMoney > 0)
                      Container(
                        key: const ValueKey('campus-spark-refund-badge'),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: energyAccent.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: energyAccent.withValues(alpha: .35),
                          ),
                        ),
                        child: Tooltip(
                          message: context.choose('Rewards on Spark', '触发 Spark 时返还'),
                          child: Wrap(
                            spacing: 5,
                            runSpacing: 3,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Icon(CampusStatMark.spark.icon,
                                  color: CampusStatMark.spark.color, size: 14),
                              if (sparkEnergy > 0)
                                CampusStatValue(stat: CampusStatMark.energy,
                                    value: sparkEnergy, compact: true),
                              if (sparkMoney > 0)
                                CampusStatValue(stat: CampusStatMark.money,
                                    value: sparkMoney, prefix: '¥', compact: true),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const ValueKey('campus-task-refresh'),
                onPressed: _busy || run.money < refreshPrice ? null : _refresh,
                icon: const Icon(Icons.sync_rounded, size: 17),
                label: Text(
                  refreshPrice == 0
                      ? context.choose('Free', '免费')
                      : '¥$refreshPrice',
                  semanticsLabel: refreshPrice == 0
                      ? context.choose('Refresh tasks for free', '免费换一批任务')
                      : context.choose(
                          'Refresh tasks for ¥$refreshPrice',
                          '花费 ¥$refreshPrice 换一批任务',
                        ),
                  maxLines: 1,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  minimumSize: const Size(44, 44),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (!widget.showDailyCards && canCashOut)
          Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [CampusFlowComboBadge(combo: combo), cashOutButton()],
          ),
        widget.beforeCards,
        if (widget.showDailyCards)
          for (final card in run.taskBoard)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: _TaskCard(
                card: card,
                armed: _armedTaskId == card.id,
                costLabel: widget.costLabelForAction?.call(card.actionId) ?? '',
                onTap: _busy ? null : () => _armOrStartTask(card),
              ),
            ),
        if (locked != null)
          _LockedTaskCard(
            card: locked,
            costLabel: widget.costLabelForAction?.call(locked.actionId) ?? '',
            run: run,
            busy: _busy,
            onTask: () => widget.onTask(locked),
            onUnlock: _unlock,
          ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.card,
    required this.onTap,
    required this.costLabel,
    this.armed = false,
  });

  final String costLabel;
  final bool armed;

  final CampusTaskCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final template = CampusTaskBoardEngine.templateFor(card);

    final actionColor = campusActionAccent(card.actionId);
    final textInk = campusActionInk(card.actionId);
    final armedFill = Color.lerp(surfaceCard, actionColor, .14)!;
    return Material(
      key: ValueKey('campus-task-card-${card.id}'),
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: armed ? armedFill : surfaceCard,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: armed ? actionColor : borderSubtle,
                  width: armed ? 1.5 : .9,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
                child: Row(
                  children: [
                    Icon(_actionIcon(card.actionId), color: textInk, size: 20),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.choose(template.titleEn, template.titleZh),
                            style: campusAction,
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 2,
                            children: [
                              if (costLabel.isNotEmpty) ...[
                                _CostLabelView(
                                  key: ValueKey('campus-task-cost-${card.id}'),
                                  label: costLabel,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (armed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: actionColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              campusEnterLabel,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 3),
                            Icon(Icons.arrow_forward_rounded,
                                size: 13, color: Colors.white),
                          ],
                        ),
                      )
                    else
                      Icon(Icons.chevron_right_rounded, color: textInk),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: armed ? 5.0 : 3.5,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ValueKey('campus-task-stripe-${card.actionId}'),
                  decoration: BoxDecoration(
                    color: actionColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedTaskCard extends StatefulWidget {
  const _LockedTaskCard({
    required this.card,
    required this.costLabel,
    required this.run,
    required this.busy,
    required this.onTask,
    required this.onUnlock,
  });

  final CampusTaskCard card;
  final String costLabel;
  final CampusRun run;
  final bool busy;
  final VoidCallback onTask;
  final Future<void> Function(String itemId) onUnlock;

  @override
  State<_LockedTaskCard> createState() => _LockedTaskCardState();
}

class _LockedTaskCardState extends State<_LockedTaskCard> {
  bool _armedUnlock = false;
  Timer? _pulseTimer;
  bool _unlockPulse = false;

  @override
  void dispose() {
    _pulseTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _LockedTaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card.id != widget.card.id ||
        oldWidget.card.unlocked != widget.card.unlocked) {
      _armedUnlock = false;
    }
  }

  Future<void> _handleUnlockTap(String itemId) async {
    if (widget.busy) return;
    if (!_armedUnlock) {
      CampusAudio.playSoftTap();
      setState(() => _armedUnlock = true);
      return;
    }
    setState(() {
      _armedUnlock = false;
      _unlockPulse = true;
    });
    CampusAudio.feedbackForShopPurchase();
    await widget.onUnlock(itemId);
    if (mounted) {
      _pulseTimer?.cancel();
      _pulseTimer = Timer(const Duration(milliseconds: 420), () {
        if (mounted) setState(() => _unlockPulse = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final template = CampusTaskBoardEngine.templateFor(card);
    final itemId = CampusTaskBoardEngine.unlockItemId(widget.run, card);
    final item = campusItemsById[itemId];
    final accent = campusItemRarityAccent(card.rarity);
    final isRare = card.rarity == CampusItemRarity.rare;
    final canTap = !widget.busy && (card.unlocked || itemId != null);
    final rewardMark = CampusStatMark.forKey(template.rewardStat ?? '');
    final actionLabel = card.unlocked
        ? context.choose('Start', '开始')
        : item == null
            ? context.choose(
                isRare ? 'Rare item' : 'Locked',
                isRare ? '需稀有' : '待解锁',
              )
            : _armedUnlock
                ? context.choose('Confirm →', '确认解锁 →')
                : context.choose('Unlock', '解锁');
    final actionTooltip = !card.unlocked && item != null
        ? context.choose(
            isRare ? 'Unlock with ${item.nameEn}' : 'Use ${item.nameEn}',
            isRare ? '持有${item.nameZh}解锁' : '用${item.nameZh}解锁',
          )
        : null;

    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            AnimatedContainer(
              key: ValueKey('campus-locked-task-${card.id}'),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 42),
              decoration: BoxDecoration(
                color: _armedUnlock
                    ? Color.lerp(surfaceCard, accent, .12)
                    : surfaceCard,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: _unlockPulse || _armedUnlock || card.unlocked
                      ? accent.withValues(alpha: _unlockPulse ? .85 : .55)
                      : borderSubtle,
                  width: _unlockPulse || _armedUnlock ? 1.4 : .9,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
              child: Row(
                children: [
                  if (!card.unlocked && item != null)
                    CampusProductIcon(item: item, size: 24)
                  else
                    Icon(Icons.inventory_2_outlined, size: 19, color: accent),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      context.choose(template.titleEn, template.titleZh),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: gameInk,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (rewardMark != null) ...[
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(rewardMark.icon, size: 13, color: rewardMark.color),
                        const SizedBox(width: 2),
                        Text(
                          '+${template.rewardAmount}',
                          style: TextStyle(
                            color: rewardMark.color,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(width: 7),
                  if (canTap)
                    Tooltip(
                      message: actionTooltip ?? '',
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 96),
                        child: OutlinedButton(
                          key: ValueKey('campus-locked-task-action-${card.id}'),
                          onPressed: card.unlocked
                              ? widget.onTask
                              : () => _handleUnlockTap(itemId!),
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                _armedUnlock || card.unlocked
                                    ? surfaceCard
                                    : accent,
                            backgroundColor: _armedUnlock || card.unlocked
                                ? accent
                                : Color.lerp(surfaceCard, accent, .10),
                            side: BorderSide(
                              color: accent.withValues(alpha: .55),
                              width: 1.0,
                            ),
                            minimumSize: const Size(0, 28),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            actionLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 92),
                      child: Container(
                        key: ValueKey('campus-locked-task-action-${card.id}'),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: surfaceCardMuted,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: borderSubtle,
                            width: .8,
                          ),
                        ),
                        child: Text(
                          actionLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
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
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _actionIcon(String actionId) => switch (actionId) {
      'class' => Icons.menu_book_outlined,
      'research' => Icons.science_outlined,
      'social' => Icons.people_outline_rounded,
      'meal' => Icons.ramen_dining_outlined,
      'work' => Icons.payments_outlined,
      'life' => Icons.park_outlined,
      _ => Icons.check_circle_outline_rounded,
    };

class _CostLabelView extends StatelessWidget {
  const _CostLabelView({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final parts = label.split(' · ');
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final part in parts)
          if (part.startsWith('BOLT:'))
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt_rounded, size: 13.5, color: energyAccent),
                Text(
                  part.substring(5),
                  style: const TextStyle(
                    color: energyAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ],
            )
          else
            Text(
              part,
              style: const TextStyle(
                color: energyAccent,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
      ],
    );
  }
}
