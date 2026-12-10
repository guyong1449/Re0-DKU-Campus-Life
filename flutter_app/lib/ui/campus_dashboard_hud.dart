import '../domain/engine/campus_balance_config.dart';
import '../domain/engine/campus_copy_config.dart'
    show CampusTerms;
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../domain/engine/campus_engine.dart';
import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_shop_engine.dart';
import '../domain/engine/campus_weekly_class.dart';

import '../domain/models/campus_run.dart';
import 'campus_audio.dart';
import '../domain/engine/campus_gameplay_action_rules.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_stat_value.dart';
import 'widgets/campus_dashboard_notices.dart' show hasCampusWeekSettlementRecap, showCampusWeeklyRecapDialog;
import 'widgets/campus_task_board.dart';

part 'campus_dashboard_hud_buffs.dart';
part 'campus_dashboard_hud_growth.dart';




class CampusDashboardHud extends StatelessWidget {
  const CampusDashboardHud({
    super.key,
    required this.run,
    required this.timeLabel,
    required this.onHome,
    required this.showWeekDetails,
    required this.onSparkTap,
    this.statsExpanded = true,
    this.onToggleStats,
    this.onEnergyGuide,
  });

  final CampusRun run;
  final bool showWeekDetails;
  final String timeLabel;
  final VoidCallback? onHome;
  final VoidCallback onSparkTap;
  final bool statsExpanded;
  final VoidCallback? onToggleStats;
  final VoidCallback? onEnergyGuide;

  @override
  Widget build(BuildContext context) {
    final energyMax = CampusActionRules.energyMaxForRun(run);
    final wellRested = run.counters.wellRestedActions;
    final earlyRestPct =
        (CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round();
    final buffs = <({String id, Widget content, String stat})>[
      if (wellRested > 0)
        (
          id: 'well-rested',
          content: CampusWellRestedBuffView(
            percent: earlyRestPct,
            count: wellRested,
            color: campusStatInk('spark'),
            iconSize: 13,
            fontSize: 10.5,
            tooltip:
                '${CampusTerms.wellRested} · ${CampusTerms.spark} +$earlyRestPct% ×$wellRested',
          ),
          stat: 'spark',
        ),
      for (final (buff, id) in const [
        (WeeklyClassBuff.notes, 'class-notes'),
        (WeeklyClassBuff.practice, 'class-lab'),
        (WeeklyClassBuff.ask, 'class-faculty'),
      ])
        if (buff.remaining(run) > 0)
          (
            id: id,
            content: CampusWeeklyClassBuffView(
              buff: buff,
              remaining: buff.remaining(run),
              color: campusStatInk(campusWeeklyClassBuffVisual(buff).stat),
              iconSize: 13,
              fontSize: 10.5,
              tooltip: context.choose(buff.label(run).$1, buff.label(run).$2),
            ),
            stat: campusWeeklyClassBuffVisual(buff).stat,
          ),
    ];
    return Container(
      key: const ValueKey('roguelike-double-hud'),
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 7),
      decoration: BoxDecoration(
        color: Color.lerp(pageInk, panelInk, .32),
        border: const Border(bottom: BorderSide(color: cardLine)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1634302C),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (showWeekDetails)
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          timeLabel,
                          overflow: TextOverflow.ellipsis,
                          style: campusHeading.copyWith(fontSize: 15),
                        ),
                      ),
                      if (hasCampusWeekSettlementRecap(run)) ...[
                        const SizedBox(width: 2),
                        IconButton(
                          key: const ValueKey('campus-week-recap-toggle'),
                          tooltip: context.choose(
                            'Last week recap',
                            '上周总结',
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                          visualDensity: VisualDensity.compact,
                          iconSize: 15.5,
                          color: seafoam,
                          onPressed: () =>
                              unawaited(showCampusWeeklyRecapDialog(context, run)),
                          icon: const Icon(Icons.event_note_rounded),
                        ),
                      ],
                    ],
                  ),
                  if (wellRested > 0 && !statsExpanded)
                    Text(
                      context.choose(
                        '${CampusTerms.wellRested} · $wellRested left',
                        '${CampusTerms.wellRested} · 剩余 $wellRested 次',
                      ),
                      key: const ValueKey('campus-well-rested-status'),
                      style: const TextStyle(
                        color: softInk,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    const SizedBox.shrink(
                      key: ValueKey('campus-well-rested-status'),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            if (onToggleStats != null)
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: Material(
                  color: panelInk,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: cardLine),
                  ),
                  child: InkWell(
                    key: const ValueKey('campus-hud-stats-toggle'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: onToggleStats,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            CampusTerms.stats,
                            style: TextStyle(
                              color: seafoam,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 1),
                          Icon(
                            statsExpanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 15,
                            color: seafoam,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ValueListenableBuilder<bool>(
              valueListenable: CampusAudio.mutedNotifier,
              builder: (context, isMuted, _) => IconButton(
                key: const ValueKey('campus-audio-toggle'),
                tooltip: context.choose(
                  isMuted ? 'Unmute audio' : 'Mute audio',
                  isMuted ? '开启音效与背景音乐' : '静音',
                ),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                color: isMuted ? softInk : seafoam,
                onPressed: () => unawaited(CampusAudio.toggleMute()),
                icon: Icon(isMuted
                    ? Icons.music_off_rounded
                    : Icons.music_note_rounded),
              ),
            ),
            if (onEnergyGuide != null)
              IconButton(
                key: const ValueKey('campus-energy-guide-toggle'),
                tooltip: context.choose(
                  '${CampusStatMark.energy.en} / ${CampusTerms.spark} rules',
                  '${CampusStatMark.energy.zh} / ${CampusTerms.spark} 规则',
                ),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                color: seafoam,
                onPressed: onEnergyGuide,
                icon: const Icon(Icons.help_outline_rounded),
              ),
            IconButton(
              key: const ValueKey('campus-in-game-home'),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              visualDensity: VisualDensity.compact,
              color: seafoam,
              onPressed: onHome,
              icon: const Icon(Icons.home_outlined),
              tooltip: context.choose('Back home', '返回首页'),
            ),
          ]),
        if (!showWeekDetails && onToggleStats != null)
          Padding(
            padding: EdgeInsets.only(
              left: 8,
              right: 8,
              bottom: statsExpanded ? 6 : 0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    timeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: campusHeading.copyWith(fontSize: 12),
                  ),
                ),
                Material(
                  color: panelInk,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: cardLine),
                  ),
                  child: InkWell(
                    key: const ValueKey('campus-hud-stats-toggle'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: onToggleStats,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            CampusTerms.stats,
                            style: TextStyle(
                              color: seafoam,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            statsExpanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 15,
                            color: seafoam,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (showWeekDetails && statsExpanded) const SizedBox(height: 7),
        if (statsExpanded)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth >= 590 ? 3 : 2;
            final sparkInfo = CampusSparkEngine.inspirationBreakdown(run);
            final missStreak = run.counters.sparkMissStreak
                .clamp(0, CampusSparkAndTaskBalance.sparkHardPityStreak);
            final sparkPityBadge = !sparkInfo.hardPity && missStreak > 0
                ? context.choose(
                    'Pity $missStreak/${CampusSparkAndTaskBalance.sparkHardPityStreak}',
                    '保底 $missStreak/${CampusSparkAndTaskBalance.sparkHardPityStreak}',
                  )
                : null;
            final sparkChance = sparkInfo.chance;
            final sparkPercent = (sparkChance * 100).round();
            final sparkBreakdownInfo = CampusSparkEngine.sparkBreakdown(
              run,
              sparkChance,
              rawChance: sparkInfo.rawChance,
            );
            final sparkMult = _formatHudMult(
                sparkBreakdownInfo.totalMultiplier)
                .substring(1);
            final sparkSuffix = sparkInfo.hardPity
                ? context.choose('% Max · ×$sparkMult', '% 必亮 · ×$sparkMult')
                : sparkBreakdownInfo.overflow > 0
                    ? '% · ×$sparkMult+'
                    : '% · ×$sparkMult';
            final profile = CampusActionRules.modifierProfile(
              traitId: run.traitId,
              currentSeasonPlan: run.currentSeasonPlan,
            );
            final pipeline = ItemModifierPipeline.forRun(run);
            final achBonuses = AchievementBonusSnapshot.fromRun(run);
            final academicMult = profile.academicMultiplier *
                pipeline.statMultiplier('academic');
            final techMult =
                profile.techMultiplier * pipeline.statMultiplier('tech');
            final socialMult =
                profile.socialMultiplier * pipeline.statMultiplier('social');
            final moneyMult = profile.moneyMultiplier *
                pipeline.moneyGainMultiplier *
                (1 +
                    achBonuses.fraction(AchievementBonusKind.workAndTaskBonus));
            final energyCostMult =
                profile.energyCostMultiplier * pipeline.energyCostMultiplier;
            final stats = <Widget>[
              _GrowthStat(CampusStatMark.academic, run.academic, academicMist,
                  multiplier: _formatHudMult(academicMult)),
              _GrowthStat(CampusStatMark.tech, run.tech, professionalMist,
                  multiplier: _formatHudMult(techMult)),
              _GrowthStat(CampusStatMark.social, run.social, socialClayMist,
                  multiplier: _formatHudMult(socialMult)),
              _GrowthStat(CampusStatMark.money, run.money, moneyMist,
                  key: const ValueKey('campus-money-stat'),
                  prefix: '¥',
                  multiplier: _formatHudMult(moneyMult)),
              _GrowthStat(
                CampusStatMark.energy,
                run.energy,
                energyMist,
                key: const ValueKey('campus-energy-stat'),
                suffix: ' / $energyMax',
                multiplier: _formatHudMult(energyCostMult),
                lowEnergyWarning: run.energy < CampusBalanceConfig.lowEnergyWarningThreshold,
                onTap: onEnergyGuide,
                showInfo: onEnergyGuide != null,
                semanticActionLabel: context.choose(
                  '${CampusStatMark.energy.en} ${run.energy} of $energyMax. Show ${CampusStatMark.energy.en} rules',
                  '${CampusStatMark.energy.zh} ${run.energy} / $energyMax，查看${CampusStatMark.energy.zh}规则',
                ),
              ),
              _GrowthStat(
                CampusStatMark.spark,
                sparkPercent,
                sparkMist,
                key: const ValueKey('campus-spark-stat'),
                suffix: sparkSuffix,
                subBadge: sparkPityBadge,
                highlightPulse: sparkInfo.hardPity,
                onTap: onSparkTap,
                semanticActionLabel: context.choose(
                  '${CampusTerms.spark} $sparkPercent percent${sparkInfo.hardPity ? ', guaranteed next' : (missStreak > 0 ? ', pity $missStreak of ${CampusSparkAndTaskBalance.sparkHardPityStreak}' : '')}, ×$sparkMult. Show ${CampusTerms.spark} rules',
                  '${CampusTerms.spark} $sparkPercent%${sparkInfo.hardPity ? '，下次必亮' : (missStreak > 0 ? '，保底 $missStreak/${CampusSparkAndTaskBalance.sparkHardPityStreak}' : '')}，×$sparkMult，查看 ${CampusTerms.spark} 规则',
                ),
                showInfo: true,
              ),
            ];
            return Column(
              key: const ValueKey('campus-hud-stat-grid'),
              children: [
                for (var first = 0; first < stats.length; first += columns) ...[
                  if (first != 0) const SizedBox(height: 6),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < columns; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: first + i < stats.length
                                ? stats[first + i]
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          }),
        ),
        if (showWeekDetails && statsExpanded) ...[
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              key: const ValueKey('campus-active-buffs'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final buff in buffs)
                        _CampusBuffChip(
                          key: ValueKey('campus-buff-${buff.id}'),
                          content: buff.content,
                          stat: buff.stat,
                        ),
                      if (ItemModifierPipeline.forRun(run).totalSynergyBonusPercent > 0)
                        _CampusBuffChip(
                          key: const ValueKey('campus-buff-synergy'),
                          content: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome_rounded,
                                  size: 13, color: campusStatInk('money')),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  context.choose(
                                    'Resonance +${ItemModifierPipeline.forRun(run).totalSynergyBonusPercent}%',
                                    '共鸣加成 +${ItemModifierPipeline.forRun(run).totalSynergyBonusPercent}%',
                                  ),
                                  style: TextStyle(
                                    color: campusStatInk('money'),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          stat: 'money',
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CampusFlowComboBadge(
                  key: const ValueKey('campus-hud-spark-combo'),
                  combo: run.flowCombo.clamp(
                    0,
                    CampusSparkAndTaskBalance.maxFlowCombo,
                  ),
                  compact: true,
                  cashOutReady: (run.flowCombo.clamp(
                                0,
                                CampusSparkAndTaskBalance.maxFlowCombo,
                              ) +
                              1) ==
                          CampusSparkAndTaskBalance.flowComboMilestoneFirst ||
                      (run.flowCombo.clamp(
                                0,
                                CampusSparkAndTaskBalance.maxFlowCombo,
                              ) +
                              1) ==
                          CampusSparkAndTaskBalance.flowComboMilestoneSecond,
                  onTap: onSparkTap,
                ),
              ],
            ),
          ),
        ],
      ]),
    );
  }
}
