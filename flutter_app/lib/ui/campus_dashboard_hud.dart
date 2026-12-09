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
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_stat_value.dart';
import 'widgets/campus_task_board.dart';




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
    final energyMax = CampusRoguelikeEngine.energyMaxForRun(run);
    final wellRested = run.roguelikeCounters['wellRestedActions'] ?? 0;
    final earlyRestPct =
        (CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round();
    final buffs = <({String id, IconData icon, String label, Color color})>[
      if (wellRested > 0)
        (
          id: 'well-rested',
          icon: CampusStatMark.spark.icon,
          label:
              '${CampusTerms.wellRested} · ${CampusTerms.spark} +$earlyRestPct% ×$wellRested',
          color: CampusStatMark.spark.color,
        ),
      for (final (buff, id, icon) in [
        (
          WeeklyClassBuff.notes,
          'class-notes',
          CampusActionMark.classAction.icon
        ),
        (
          WeeklyClassBuff.practice,
          'class-lab',
          CampusActionMark.research.icon
        ),
        (WeeklyClassBuff.ask, 'class-faculty', CampusStatMark.academic.icon),
      ])
        if (buff.remaining(run) > 0)
          (
            id: id,
            icon: icon,
            label: buff.label(run).$1,
            color: CampusStatMark.academic.color,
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
                  Text(timeLabel,
                      style: campusHeading.copyWith(fontSize: 15)),
                  if (wellRested > 0)
                    Text(
                      'Rested · $wellRested left',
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
                  'Energy / Spark rules',
                  '精力 / ${CampusTerms.spark} 规则',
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
            final sparkChance = CampusSparkEngine.inspirationChance(run);
            final sparkPercent = (sparkChance * 100).round();
            final sparkMult = _formatHudMult(
                CampusSparkEngine.totalSparkMultiplier(run, sparkChance))
                .substring(1);
            final profile = CampusRoguelikeEngine.modifierProfile(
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
                lowEnergyWarning: run.energy < 30,
                onTap: onEnergyGuide,
                showInfo: onEnergyGuide != null,
                semanticActionLabel: context.choose(
                  'Energy ${run.energy} of $energyMax. Show Energy rules',
                  '精力 ${run.energy} / $energyMax，查看精力规则',
                ),
              ),
              _GrowthStat(
                CampusStatMark.spark,
                sparkPercent,
                sparkMist,
                key: const ValueKey('campus-spark-stat'),
                suffix: '% · ×$sparkMult',
                onTap: onSparkTap,
                semanticActionLabel: context.choose(
                  'Spark $sparkPercent percent, multiplier $sparkMult. Show Spark rules',
                  '${CampusTerms.spark} $sparkPercent%，倍率 $sparkMult，查看 ${CampusTerms.spark} 规则',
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
                          icon: buff.icon,
                          label: buff.label,
                          color: buff.color,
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

class _CampusBuffChip extends StatelessWidget {
  const _CampusBuffChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Color.lerp(surfaceCard, color, .09),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: .40)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  )),
            ),
          ],
        ),
      );
}

String _formatHudMult(double value) {
  final s = value.toStringAsFixed(2);
  return '×${s.endsWith('0') ? s.substring(0, s.length - 1) : s}';
}

final _hudNumbers = RegExp(r'\d+(?:\.\d+)?');

String _rollingHudText(String? from, String to, double progress) {
  if (from == null || from == to || progress >= 1) return to;
  final previous = _hudNumbers.allMatches(from).toList();
  if (previous.length != _hudNumbers.allMatches(to).length) return to;
  var index = 0;
  return to.replaceAllMapped(_hudNumbers, (match) {
    final target = match[0]!;
    final a = double.parse(previous[index++][0]!);
    final b = double.parse(target);
    final decimals = target.contains('.') ? target.split('.').last.length : 0;
    return (a + (b - a) * progress).toStringAsFixed(decimals);
  });
}

class _GrowthStat extends StatefulWidget {
  const _GrowthStat(this.stat, this.value, this.fill,
      {super.key,
      this.prefix = '',
      this.suffix = '',
      this.multiplier,
      this.onTap,
      this.semanticActionLabel,
      this.showInfo = false,
      this.lowEnergyWarning = false});

  final CampusStatMark stat;
  final int value;
  final Color fill;
  Color get accent => stat.color;
  String get label => stat.hudEn;
  final String prefix;
  final String suffix;
  final String? multiplier;
  final VoidCallback? onTap;
  final String? semanticActionLabel;
  final bool showInfo;
  final bool lowEnergyWarning;

  @override
  State<_GrowthStat> createState() => _GrowthStatState();
}

class _GrowthStatState extends State<_GrowthStat>
    with TickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late int _fromValue = widget.value;
  String? _fromMultiplier;
  String? _fromSuffix;
  bool _secondaryChanged = false;
  int _lastDelta = 0;

  @override
  void initState() {
    super.initState();
    _anim.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _GrowthStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    final secondaryChanged = oldWidget.suffix != widget.suffix ||
        oldWidget.multiplier != widget.multiplier;
    if (oldWidget.value != widget.value || secondaryChanged) {
      _fromValue = oldWidget.value;
      _fromMultiplier = oldWidget.multiplier;
      _fromSuffix = oldWidget.suffix;
      _secondaryChanged = secondaryChanged;
      _lastDelta = widget.value - oldWidget.value;
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final style = TextStyle(
      fontSize: 11,
      color: widget.accent,
      fontWeight: FontWeight.w800,
    );
    final finalNumber = '${widget.prefix}${widget.value}${widget.suffix}';
    final semanticsLabel = widget.semanticActionLabel ??
        (widget.multiplier == null
            ? '${widget.label} $finalNumber'
            : '${widget.label} ${widget.multiplier} $finalNumber');

    Widget buildTile(int shownValue, double flash, double valueProgress) {
      final suffix = _rollingHudText(_fromSuffix, widget.suffix, valueProgress);
      final multiplier = widget.multiplier == null
          ? null
          : _rollingHudText(_fromMultiplier, widget.multiplier!, valueProgress);
      final number = '${widget.prefix}$shownValue$suffix';
      final gain = _lastDelta > 0 || _secondaryChanged;
      final restingFill = Color.lerp(widget.fill, panelInk, 0.24)!;
      final isWarn = widget.lowEnergyWarning;
      const warnHot = Color(0xffd93829);
      const warnBorder = Color(0xffb96126);
      final bg = isWarn
          ? Color.lerp(restingFill, warnHot, .06)!
          : (flash > 0 && gain
              ? Color.lerp(restingFill, widget.accent, flash * 0.24)!
              : restingFill);
      final tile = Container(
        // The highlight must reserve the same space even when invisible.
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isWarn
                ? warnBorder
                : widget.accent.withValues(alpha: math.max(0.16, flash * .78)),
            width: isWarn ? 1.45 : (flash > 0 ? 1.3 : 0.85),
          ),
        ),
        child: Row(children: [
          Icon(widget.stat.icon, size: 15, color: widget.accent),
          const SizedBox(width: 5),
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 4,
                  runSpacing: 1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(widget.label, style: style, maxLines: 1),
                    ),
                    if (multiplier != null)
                      Text(
                        multiplier,
                        style: TextStyle(
                          fontSize: 10,
                          color: widget.accent.withValues(alpha: .78),
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    if (widget.showInfo)
                      Icon(
                        Icons.info_outline_rounded,
                        size: 12,
                        color: widget.accent.withValues(alpha: .78),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            flex: 5,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                number,
                maxLines: 1,
                style: style.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ]),
      );
      if (widget.onTap == null) return tile;
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: widget.onTap,
          child: tile,
        ),
      );
    }

    final body = reduced || widget.stat == CampusStatMark.energy
        ? buildTile(widget.value, 0, 1)
        : AnimatedBuilder(
            animation: _anim,
            builder: (context, _) {
              final t = _anim.value;
              final active = (_lastDelta != 0 || _secondaryChanged) && t < 1;
              final rollT = Curves.easeOutCubic.transform((t / 0.32).clamp(0.0, 1.0));
              final shown = active
                  ? (_fromValue + (_lastDelta * rollT)).round()
                  : widget.value;
              final flash = active
                  ? math.sin(math.min(1.0, t / 0.35) * math.pi)
                  : 0.0;
              final floatFade = active
                  ? (1.0 - Curves.easeInOutCubic.transform(((t - 0.58) / 0.42).clamp(0.0, 1.0)))
                  : 0.0;
              final floatDy = active ? -5.0 - Curves.easeOutCubic.transform(t) * 18.0 : 0.0;
              final deltaLabel = _lastDelta > 0
                  ? '+${widget.prefix}$_lastDelta'
                  : '−${widget.prefix}${_lastDelta.abs()}';
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  buildTile(shown, flash, active ? rollT : 1),
                  if (active && _lastDelta != 0 && floatFade > 0.02)
                    PositionedDirectional(
                      end: 4,
                      top: floatDy,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: floatFade.clamp(0.0, 1.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7.5, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: _lastDelta > 0 ? widget.accent : softInk,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 1.5),
                                ),
                              ],
                            ),
                            child: Text(
                              deltaLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );

    return Semantics(
      button: widget.onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: body,
    );
  }
}
