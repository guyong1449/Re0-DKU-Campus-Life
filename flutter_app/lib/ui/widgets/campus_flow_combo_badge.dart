part of 'campus_task_board.dart';

/// Shared flame Hit pill reused across the HUD, Task Board, and Spark help dialog.
class CampusFlowComboBadge extends StatelessWidget {
  const CampusFlowComboBadge({
    super.key,
    required this.combo,
    this.showMax = false,
    this.showSparkBonus = true,
    this.compact = false,
    this.cashOutReady = false,
    this.onTap,
  });

  final int combo;
  final bool showMax;
  final bool showSparkBonus;
  final bool cashOutReady;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const totalSegments = CampusSparkAndTaskBalance.flowComboMilestoneSecond;
    const firstMilestone = CampusSparkAndTaskBalance.flowComboMilestoneFirst;
    final clamped = combo.clamp(0, totalSegments);
    final active = clamped > 0;
    final pct =
        (clamped * CampusSparkAndTaskBalance.comboInspirationBonus * 100)
            .round();
    final label = CampusTerms.hitProgress(
      clamped,
      pct: showSparkBonus && !showMax ? pct : null,
      showCycleMax: showMax,
    );
    final radius = BorderRadius.circular(compact ? 10 : 12);
    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 4 : 4.5,
      ),
      decoration: BoxDecoration(
        color: flameComboAccent.withValues(
            alpha: cashOutReady ? .20 : (active ? .13 : .07)),
        borderRadius: radius,
        border: Border.all(
          color: flameComboAccent.withValues(
              alpha: cashOutReady ? .72 : (active ? .40 : .22)),
          width: cashOutReady ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: compact ? 13 : 13.5,
                color: flameComboAccent.withValues(alpha: active ? 1.0 : .68),
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: flameComboInk.withValues(alpha: active ? 1.0 : .78),
                    fontSize: compact ? 10.5 : 11.5,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 3 : 3.5),
          Row(
            key: const ValueKey('campus-hit-progress-bar'),
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < totalSegments; i++) ...[
                if (i == firstMilestone)
                  const SizedBox(width: 4)
                else if (i > 0)
                  const SizedBox(width: 2),
                _HitProgressNode(
                  key: ValueKey('campus-hit-seg-${i + 1}'),
                  filled: i < clamped,
                  milestoneTier: i == totalSegments - 1
                      ? 2
                      : (i == firstMilestone - 1 ? 1 : 0),
                  compact: compact,
                ),
              ],
            ],
          ),
        ],
      ),
    );
    final nextMilestoneTarget =
        clamped + 1 >= totalSegments ? totalSegments : firstMilestone;
    final cashOutHint = nextMilestoneTarget >= totalSegments
        ? context.choose(
            'Next task triggers $totalSegments/$totalSegments milestone (+¥${CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward}, +${CampusSparkAndTaskBalance.flowComboMilestoneEnergyReward} ${CampusTerms.energy}, rare ${CampusTerms.item})',
            '再完成 1 个任务触发 $totalSegments/$totalSegments 里程碑（+¥${CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward}、+${CampusSparkAndTaskBalance.flowComboMilestoneEnergyReward} 精力、保底稀有${CampusStatMark.item.zh}）',
          )
        : context.choose(
            'Next task triggers $firstMilestone/$totalSegments milestone (+¥${CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward}, +${CampusSparkAndTaskBalance.flowComboMilestoneEnergyReward} ${CampusTerms.energy})',
            '再完成 1 个任务触发 $firstMilestone/$totalSegments 里程碑（+¥${CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward}、+${CampusSparkAndTaskBalance.flowComboMilestoneEnergyReward} 精力）',
          );
    Widget wrapReady(Widget child) => !cashOutReady
        ? child
        : Tooltip(
            message: cashOutHint,
            child: CampusSyncGlowPulse(
              key: const ValueKey('campus-hit-cashout-pulse'),
              active: true,
              color: flameComboAccent,
              borderRadius: compact ? 10 : 999,
              child: child,
            ),
          );
    if (onTap == null) return wrapReady(pill);
    return wrapReady(Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: pill,
      ),
    ));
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
  final sparkDetails = CampusSparkEngine.sparkBreakdown(
    run,
    chance,
    rawChance: spark.rawChance,
  );
  final multiplier = CampusSparkEngine.sparkMultiplierLabel(
    sparkDetails.totalMultiplier,
  );
  final missCount = run.counters.sparkMissStreak;
  final sparkEnergy = CampusSparkEngine.sparkEnergyRecoveryForRun(run, pipeline: pipeline);
  final sparkMoney = pipeline.sparkMoneyBonus;

  final currentCombo =
      run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
  final comboPct = percent(CampusSparkAndTaskBalance.comboInspirationBonus);
  const weeklyDecay = CampusSparkAndTaskBalance.weeklyRestFlowComboDecay;
  const hardPity = CampusSparkAndTaskBalance.sparkHardPityStreak;
  const clutchThreshold = CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold;
  final clutchPct = percent(CampusSparkAndTaskBalance.lowEnergyAdrenalineBonus);
  const clutchEnergy = CampusSparkAndTaskBalance.lowEnergySparkRecoveryBonus;
  const milestoneFirst = CampusSparkAndTaskBalance.flowComboMilestoneFirst;
  const milestoneSecond = CampusSparkAndTaskBalance.flowComboMilestoneSecond;
  const milestoneMoney = CampusSparkAndTaskBalance.flowComboMilestoneMoneyReward;
  const milestoneEnergy = CampusSparkAndTaskBalance.flowComboMilestoneEnergyReward;
  const boostMin = CampusSparkAndTaskBalance.flowComboMultiplierThreshold;
  final overflowRatioLabel = CampusSparkEngine.sparkMultiplierLabel(
    CampusSparkAndTaskBalance.overflowChanceToMultiplierRatio,
  );
  final chancePartsEn = <String>[
    'Base $base%',
    if (combo > 0) '${CampusTerms.hit} +$combo%',
    if (early > 0) 'Early rest +$early%',
    if (spark.hardPity) 'Next action GUARANTEED' else if (miss > 0) 'Pity +$miss% ($missCount/$hardPity)',
    if (gear > 0) 'Items & ignition +$gear%',
    if (low > 0) '${CampusTerms.bounceBack} +$low%',
  ];
  final chancePartsZh = <String>[
    '基础 $base%',
    if (combo > 0) '${CampusTerms.hit} +$combo%',
    if (early > 0) '早休 +$early%',
    if (spark.hardPity) '下次符合条件的行动必触发' else if (miss > 0) '保底 +$miss% ($missCount/$hardPity)',
    if (gear > 0) '道具与点燃 +$gear%',
    if (low > 0) '${CampusTerms.bounceBack} +$low%',
  ];
  final multiplierParts = [
    context.choose('Base ×', '基础 ×') +
        CampusSparkEngine.sparkMultiplierLabel(sparkDetails.base),
    for (final source in sparkDetails.sources.skip(1))
      if (source.amount > 0)
        '${context.choose(source.en, source.zh)} +'
        '${CampusSparkEngine.sparkMultiplierLabel(source.amount)}',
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
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: accent,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statPill(
    CampusStatMark stat,
    int value,
    Color fill, {
    String prefix = '',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: stat.color.withValues(alpha: .32)),
      ),
      child: CampusStatValue(
        stat: stat,
        value: value,
        prefix: prefix,
        compact: true,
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
      title: Row(
        children: [
          Icon(
            CampusStatMark.spark.icon,
            size: 19,
            color: CampusStatMark.spark.color,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              context.choose('Spark', '火花（Spark）'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.choose(
                'When Spark triggers, this action earns more positive stat and money rewards. The multiplier below shows how much.',
                '火花触发时，这次行动获得的正向属性和金钱收益会增加。倍率越高，增加得越多。',
              ),
              style: const TextStyle(color: gameInk, height: 1.4),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                metricCard(
                  icon: CampusStatMark.spark.icon,
                  label: context.choose('Base action chance', '行动触发率'),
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
            const SizedBox(height: 8),
            Text(
              multiplierParts.join(' · '),
              key: const ValueKey('campus-spark-help-multiplier-sources'),
              style: const TextStyle(color: softInk, height: 1.4),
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
                            '${CampusTerms.hit} (+$comboPct% each)',
                            '${CampusTerms.hit}（每层 +$comboPct%）',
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
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      miniChip(
                        Icons.local_fire_department_rounded,
                        context.choose(
                          'Next week ${CampusTerms.hit} -$weeklyDecay',
                          '跨周 ${CampusTerms.hit} -$weeklyDecay',
                        ),
                        flameComboAccent,
                        flameComboAccent.withValues(alpha: .10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.choose(
                      '1. After $hardPity missed rolls, the next eligible action is guaranteed to trigger Spark.\n'
                      'Below $clutchThreshold ${CampusTerms.energy}, ${CampusTerms.bounceBack} adds +$clutchPct% chance & +$clutchEnergy refund\n'
                      '2. Complete task board tasks for ${CampusTerms.hit}. At $boostMin stacks it also boosts the Spark multiplier and energy refund.\n'
                      'Reaching $milestoneFirst stacks auto-grants +¥$milestoneMoney & +$milestoneEnergy ${CampusTerms.energy}, and $milestoneSecond stacks also guarantee 1 rare ${CampusTerms.item} drop and reset the cycle\n'
                      '3. ${CampusTerms.spark} chance over 100% converts 1:$overflowRatioLabel into extra multiplier',
                      '1. 连续 $hardPity 次可触发的行动都未触发，下次符合条件的行动必触发火花。\n'
                      '低于 $clutchThreshold ${CampusStatMark.energy.zh}进入 ${CampusTerms.bounceBack}，+$clutchPct% 概率与 +$clutchEnergy 回复\n'
                      '2. 完成任务板上的任务会叠 ${CampusTerms.hit}。从 $boostMin 层起还会提高火花倍率和精力返还。\n'
                      '每叠满 $milestoneFirst 层自动发 ¥$milestoneMoney 并回 $milestoneEnergy 点${CampusStatMark.energy.zh}，叠满 $milestoneSecond 层额外保底掉 1 件稀有${CampusStatMark.item.zh}并重置循环\n'
                      '3. 实际触发率超过 100% 的部分按 1:$overflowRatioLabel 转为倍率。',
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
                color: energyMist.withValues(alpha: .78),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xffb57b24).withValues(alpha: .32),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.card_giftcard_rounded,
                        size: 16, color: Color(0xff8c5a18)),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      context.choose(
                        'If the action has a drop pool, Spark also guarantees an item.',
                        '有掉落池的行动触发火花时，还会获得一件道具。',
                      ),
                      style: const TextStyle(
                        color: Color(0xff8c5a18),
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
                    statPill(CampusStatMark.energy, sparkEnergy, energyMist),
                  if (sparkMoney > 0)
                    statPill(
                      CampusStatMark.money,
                      sparkMoney,
                      moneyMist,
                      prefix: '¥',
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
                  (CampusTerms.study, CampusActionMark.classAction.icon),
                  (CampusTerms.research, CampusActionMark.research.icon),
                  (CampusTerms.social, CampusActionMark.social.icon),
                  (CampusTerms.club, CampusActionMark.club.icon),
                  (CampusTerms.life, CampusActionMark.life.icon),
                  (CampusTerms.work, CampusActionMark.work.icon),
                ])
                  miniChip(icon, label, sparkAccent, sparkMist),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              context.choose(
                'Eligible actions in these categories can trigger Spark. Study may have a higher chance from achievements.',
                '以上类别中的普通行动可以触发火花。上课的概率还可能受成就加成。',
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

class _HitProgressNode extends StatelessWidget {
  const _HitProgressNode({
    super.key,
    required this.filled,
    required this.milestoneTier,
    required this.compact,
  });

  final bool filled;
  final int milestoneTier;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isMilestone = milestoneTier > 0;
    final accent = milestoneTier == 2 ? sparkAccent : flameComboAccent;
    final width = isMilestone ? (compact ? 9.0 : 10.5) : (compact ? 7.0 : 8.5);
    final height = isMilestone ? (compact ? 5.5 : 6.0) : (compact ? 3.5 : 4.0);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: filled
            ? accent
            : accent.withValues(alpha: isMilestone ? .22 : .16),
        borderRadius: BorderRadius.circular(isMilestone ? 2.5 : 999),
        border: isMilestone
            ? Border.all(
                color: accent.withValues(alpha: filled ? .95 : .55),
                width: 1,
              )
            : null,
      ),
    );
  }
}
