part of 'campus_pages.dart';

class _RoguelikeFinalePage extends StatefulWidget {
  const _RoguelikeFinalePage({
    required this.run,
    required this.appearance,
    required this.catalog,
    required this.onHome,
    required this.onNewRun,
    this.onExtendToFull,
    this.onSelectPrimaryEnding,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final GameCatalog catalog;
  final VoidCallback onHome;
  final Future<void> Function() onNewRun;
  final Future<void> Function()? onExtendToFull;
  final Future<void> Function(String endingId)? onSelectPrimaryEnding;

  @override
  State<_RoguelikeFinalePage> createState() => _RoguelikeFinalePageState();
}

class _RoguelikeFinalePageState extends State<_RoguelikeFinalePage> {
  final Set<String> _expandedArcIds = {};

  void _selectPrimary(String endingId) {
    setState(() {
      widget.run.primaryEndingOverrideId = endingId;
    });
    final persist = widget.onSelectPrimaryEnding;
    if (persist != null) {
      unawaited(persist(endingId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final keepsakes = [
      for (final id in run.memories)
        if (_keepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];
    final composite = evaluateCompositeRoguelikeEnding(run);
    final ending = composite.primaryEnding;
    final endingTitle = context.choose(ending.titleEn, ending.titleZh);
    final canExtendSprint =
        run.campaignWeeks <= CampusRoguelikeEngine.sprintCampaignWeeks &&
            widget.onExtendToFull != null;
    return Scaffold(
      key: const ValueKey('campus-finale-page'),
      backgroundColor: pageInk,
      body: SafeArea(
        child: ListView(
          key: const ValueKey('campus-finale-report-scroll'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            CampusEndingExportView(
              title: endingTitle,
              builder: (cardEnd) => CampusCareerReport(
                run: run,
                catalog: widget.catalog,
                cardEndKey: cardEnd,
                appearance: widget.appearance,
                keepsakes: [for (final keepsake in keepsakes) keepsake.label],
                keepsakeIcons: {
                  for (final keepsake in keepsakes)
                    keepsake.label: keepsake.item,
                },
              ),
            ),
            if (composite.secondaryArcs.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                key: const ValueKey('campus-composite-endings-panel'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: panelInk,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardLine),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.choose(
                        'Parallel Chapters · ${composite.allAchievedEndings.length} Endings Reached',
                        '并行章回 · 本局复合达成 ${composite.allAchievedEndings.length} 条结局',
                      ),
                      style: campusHeading.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.choose(
                        'Auto-selected main cover above. Tap any chapter below to read or switch it to the main cover.',
                        '上方已自动选定主封面；下方保留本局其余达成的 IF 与主线，可展开阅读或一键切换为主视角。',
                      ),
                      style: const TextStyle(color: softInk, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    for (final arc in composite.secondaryArcs) ...[
                      Builder(builder: (context) {
                        final expanded = _expandedArcIds.contains(arc.id);
                        return Container(
                          key: ValueKey('composite-arc-${arc.id}'),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: pageInk,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: cardLine),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      context.choose(arc.titleEn, arc.titleZh),
                                      style: campusHeading.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    key: ValueKey('switch-primary-${arc.id}'),
                                    onPressed: () => _selectPrimary(arc.id),
                                    child: Text(
                                      context.choose(
                                        'Set as cover',
                                        '设为主视角',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (arc.posterQuoteZh.isNotEmpty ||
                                  arc.posterQuoteEn.isNotEmpty)
                                Text(
                                  context.choose(
                                    arc.posterQuoteEn,
                                    arc.posterQuoteZh,
                                  ),
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              if (expanded) ...[
                                const SizedBox(height: 8),
                                Text(
                                  context.choose(
                                    arc.monologueEn,
                                    arc.monologueZh,
                                  ),
                                  style: const TextStyle(
                                    color: gameInk,
                                    fontSize: 12.5,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => setState(() {
                                    if (expanded) {
                                      _expandedArcIds.remove(arc.id);
                                    } else {
                                      _expandedArcIds.add(arc.id);
                                    }
                                  }),
                                  child: Text(
                                    expanded
                                        ? context.choose('Collapse', '收起独白')
                                        : context.choose(
                                            'Read epilogue', '展开尾声'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Material(
          color: panelInk,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (canExtendSprint) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('campus-finale-extend-24'),
                      onPressed: widget.onExtendToFull,
                      icon: const Icon(Icons.fast_forward_rounded),
                      label: Text(
                        context.choose(
                          'Keep Save & Continue to 24 Weeks',
                          '保留当前存档，继续推进到 24 周',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('campus-finale-home'),
                      onPressed: widget.onHome,
                      icon: const Icon(Icons.home_outlined),
                      label: Text(context.choose('Back home', '返回首页')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('campus-finale-new-run'),
                      onPressed: widget.onNewRun,
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(context.choose('Start a new run', '开启新局')),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoguelikeHud extends StatelessWidget {
  const _RoguelikeHud({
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
    final buffs = <({String id, IconData icon, String label, Color color})>[
      if ((run.roguelikeCounters['hotStreakActions'] ?? 0) > 0)
        (
          id: 'hot-streak',
          icon: Icons.local_fire_department_rounded,
          label: context.choose(
            'Hot streak · next study/research +${((CampusBalanceConfig.hotStreakMultiplier - 1) * 100).round()}%',
            '手感火热 · 下次学业/科研 +${((CampusBalanceConfig.hotStreakMultiplier - 1) * 100).round()}%',
          ),
          color: alert,
        ),
      if ((run.roguelikeCounters['steadyMindWeek'] ?? 0) > 0)
        (
          id: 'steady-mind',
          icon: Icons.shield_outlined,
          label: context.choose(
            'Steady mind · energy cost −${CampusBalanceConfig.steadyMindEnergyDiscount} this week',
            '稳住心态 · 本周精力消耗 −${CampusBalanceConfig.steadyMindEnergyDiscount}',
          ),
          color: energyMint,
        ),
      for (final (buff, id, icon) in [
        (WeeklyClassBuff.notes, 'class-notes', Icons.menu_book_outlined),
        (WeeklyClassBuff.practice, 'class-lab', Icons.science_outlined),
        (WeeklyClassBuff.ask, 'class-faculty', Icons.school_outlined),
      ])
        if (buff.remaining(run) > 0)
          (
            id: id,
            icon: icon,
            label: context.choose(buff.label(run).$1, buff.label(run).$2),
            color: CampusStatMark.academic.color,
          ),
      if ((run.roguelikeCounters['tailwindRiskChecks'] ?? 0) > 0)
        (
          id: 'tailwind',
          icon: Icons.air_rounded,
          label: context.choose(
            'Tailwind · next risky choice +${CampusBalanceConfig.tailwindRiskBonusPercent}%',
            '顺风局 · 下次高风险胜率 +${CampusBalanceConfig.tailwindRiskBonusPercent}%',
          ),
          color: sky,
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
                      style: campusHeading.copyWith(fontSize: 12.5)),
                  if (wellRested > 0)
                    Text(
                      context.choose(
                        'Well Rested · $wellRested spark-boosted',
                        '精神饱满 · 剩 $wellRested 次火花加成',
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
                          Text(
                            context.choose('Stats', '数值'),
                            style: const TextStyle(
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
                  '精力 / 火花规则',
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
                          Text(
                            context.choose('Stats', '数值'),
                            style: const TextStyle(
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
            final sparkChance = CampusTaskBoardEngine.inspirationChance(run);
            final sparkPercent = (sparkChance * 100).round();
            final sparkMult = _formatHudMult(
                CampusTaskBoardEngine.totalSparkMultiplier(run, sparkChance))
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
              _GrowthStat(CampusStatMark.academic.icon,
                  context.choose('Academic', '学业'), run.academic, academicMist,
                  accent: CampusStatMark.academic.color,
                  multiplier: _formatHudMult(academicMult)),
              _GrowthStat(CampusStatMark.tech.icon,
                  context.choose('Skill', '技能'), run.tech, professionalMist,
                  accent: CampusStatMark.tech.color,
                  multiplier: _formatHudMult(techMult)),
              _GrowthStat(CampusStatMark.social.icon,
                  context.choose('Social', '人际'), run.social, socialClayMist,
                  accent: CampusStatMark.social.color,
                  multiplier: _formatHudMult(socialMult)),
              _GrowthStat(CampusStatMark.money.icon,
                  context.choose('Money', '金钱'), run.money, moneyMist,
                  key: const ValueKey('campus-money-stat'),
                  accent: CampusStatMark.money.color,
                  prefix: '¥',
                  multiplier: _formatHudMult(moneyMult)),
              _GrowthStat(
                CampusStatMark.energy.icon,
                context.choose('Energy', '精力'),
                run.energy,
                energyMist,
                key: const ValueKey('campus-energy-stat'),
                accent: CampusStatMark.energy.color,
                suffix: ' / $energyMax',
                multiplier: _formatHudMult(energyCostMult),
                pulseWarning: run.energy < 30,
              ),
              _GrowthStat(
                CampusStatMark.spark.icon,
                context.choose('Spark', '火花'),
                sparkPercent,
                sparkMist,
                key: const ValueKey('campus-spark-stat'),
                accent: CampusStatMark.spark.color,
                suffix: '% · ×$sparkMult',
                onTap: onSparkTap,
                semanticActionLabel: context.choose(
                  'Spark $sparkPercent percent, multiplier $sparkMult. Show Spark rules',
                  '火花 $sparkPercent%，倍率 $sparkMult，查看火花规则',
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
        if (showWeekDetails && statsExpanded && buffs.isNotEmpty) ...[
          const SizedBox(height: 7),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              key: const ValueKey('campus-active-buffs'),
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
          borderRadius: BorderRadius.circular(20),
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
  const _GrowthStat(this.icon, this.label, this.value, this.fill,
      {super.key,
      this.accent = gameInk,
      this.prefix = '',
      this.suffix = '',
      this.multiplier,
      this.onTap,
      this.semanticActionLabel,
      this.showInfo = false,
      this.pulseWarning = false});

  final IconData icon;
  final String label;
  final int value;
  final Color fill;
  final Color accent;
  final String prefix;
  final String suffix;
  final String? multiplier;
  final VoidCallback? onTap;
  final String? semanticActionLabel;
  final bool showInfo;
  final bool pulseWarning;

  @override
  State<_GrowthStat> createState() => _GrowthStatState();
}

class _GrowthStatState extends State<_GrowthStat>
    with TickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1850),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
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

  void _syncPulse() {
    final animate = widget.pulseWarning &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.of(context);
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!animate && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _GrowthStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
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
    _pulse.dispose();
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
      final isWarn = widget.pulseWarning;
      const warnHot = Color(0xffd93829);
      final warnBorder =
          Color.lerp(const Color(0xffd97b29), warnHot, 0.25 + flash * 0.75)!;
      final bg = isWarn
          ? Color.lerp(restingFill, warnHot, flash * 0.14)!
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
                ? warnBorder.withValues(alpha: 0.55 + flash * 0.45)
                : widget.accent.withValues(alpha: math.max(0.16, flash * .78)),
            width: isWarn ? (1.45 + 0.55 * flash) : (flash > 0 ? 1.3 : 0.85),
          ),
        ),
        child: Row(children: [
          Icon(widget.icon, size: 15, color: widget.accent),
          const SizedBox(width: 5),
          Expanded(
            flex: 7,
            child: Wrap(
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

    final body = reduced
        ? buildTile(widget.value, 0, 1)
        : AnimatedBuilder(
            animation: Listenable.merge([_anim, _pulse]),
            builder: (context, _) {
              final t = _anim.value;
              final active = (_lastDelta != 0 || _secondaryChanged) && t < 1;
              final rollT = Curves.easeOutCubic.transform((t / 0.32).clamp(0.0, 1.0));
              final shown = active
                  ? (_fromValue + (_lastDelta * rollT)).round()
                  : widget.value;
              final pulseFlash = widget.pulseWarning ? _pulse.value * 0.65 : 0.0;
              final flash = math.max(
                active ? math.sin(math.min(1.0, t / 0.35) * math.pi) : 0.0,
                pulseFlash,
              );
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

class _EnterActionHint extends StatelessWidget {
  const _EnterActionHint({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              campusEnterLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.arrow_forward_rounded,
                size: 13, color: Colors.white),
          ],
        ),
      );
}

class _WeeklyActionCard extends StatelessWidget {
  const _WeeklyActionCard({
    required this.option,
    required this.tag,
    required this.stats,
    this.eventPreviewTitle,
    this.eventPreviewDetail,
    this.deadlineLabel,
    this.mealRecoveryHint = false,
    this.canForceFinish = false,
    this.flat = false,
    this.armed = false,
    required this.enabled,
    required this.onTap,
  });

  final _RoguelikeActionOption option;
  final CampusActivityTag tag;
  final List<({String label, Color color})> stats;
  final String? eventPreviewTitle;
  final String? eventPreviewDetail;
  final String? deadlineLabel;
  final bool mealRecoveryHint;
  final bool canForceFinish;
  final bool flat;
  final bool armed;
  final bool enabled;
  final VoidCallback onTap;

  Color get _cardColor => switch (option.actionId) {
        'class' => seafoam,
        'research' => sky,
        _ => option.color,
      };

  @override
  Widget build(BuildContext context) {
    final isArmed = enabled && armed;
    final armedFill = Color.lerp(panelInk, _cardColor, .14)!;
    final stripeColor = option.sceneSource == 'dormCoop'
        ? const Color(0xffc05e65)
        : _cardColor;
    if (flat) {
      return Material(
        key: ValueKey(_cardKey),
        color: isArmed ? armedFill : Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: cardLine.withValues(alpha: .55),
                  width: .7,
                ),
              ),
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 7,
                  bottom: 7,
                  width: isArmed ? 4.5 : 3.5,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(
                                stripeColor, Colors.white, .22)!,
                            stripeColor,
                            Color.lerp(stripeColor, Colors.black, .10)!,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Semantics(
                    selected: isArmed,
                    child: _wideContent(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Material(
      key: ValueKey(_cardKey),
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: enabled ? onTap : null,
        child: _ActionStripe(
          action: option.actionId,
          highlight: mealRecoveryHint,
          stripeColor: option.sceneSource == 'dormCoop'
              ? const Color(0xffc05e65)
              : null,
          backgroundColor: isArmed ? armedFill : panelInk,
          width: isArmed ? 5.0 : 3.5,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(
                color: isArmed ? _cardColor : cardLine,
                width: isArmed ? 1.6 : .8,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Semantics(
              selected: isArmed,
              child: _wideContent(context),
            ),
          ),
        ),
      ),
    );
  }

  String get _cardKey {
    if (option.eventId case final eventId?) return 'weekly-event-card-$eventId';
    if (option.forceDialogue) {
      return option.sceneSource == 'gcc'
          ? 'weekly-system-push-card'
          : 'weekly-system-push-card-${option.sceneSource}';
    }
    if (option.actionId == 'meal') {
      return 'weekly-action-card-meal-${option.sceneSource}';
    }
    if (option.actionId == 'life' && option.sceneSource != 'baySunset') {
      return 'weekly-action-card-life-${option.sceneSource}';
    }
    if (option.sceneSource == 'offlineDemo') {
      return 'weekly-action-card-offlineDemo';
    }
    if (option.actionId == 'class' && option.sceneSource != 'gcc') {
      return 'weekly-action-card-class-${option.sceneSource}';
    }
    return 'weekly-action-card-${option.actionId}';
  }

  Widget _wideContent(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        child: Row(children: [
          Icon(option.icon, color: _cardColor, size: 23),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (deadlineLabel case final label?) ...[
                  Container(
                    key: ValueKey('weekly-deadline-${option.eventId}'),
                    margin: const EdgeInsets.only(bottom: 3),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: option.color.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: option.color.withValues(alpha: .55)),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: option.color,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
                Text(
                  _description.title(context.isChinese),
                  style: campusAction,
                ),
                if (canForceFinish)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.choose(
                        'Low energy · Can force-finish (ends week)',
                        '精力不足 · 仍可强行完成（完成后结束本周）',
                      ),
                      style: const TextStyle(
                        color: energyAccent,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (eventPreviewTitle case final previewTitle?) ...[
                  const SizedBox(height: 2),
                  Text(
                    context.choose(
                      'Event · $previewTitle',
                      '触发事件 · $previewTitle',
                    ),
                    key: ValueKey('weekly-event-preview-$_cardKey'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: option.color,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ] else if (deadlineLabel == null &&
                    tag.source != CampusActivitySource.urgent &&
                    tag.source != CampusActivitySource.daily)
                  Text(
                    tag.label(context.isChinese),
                    key: ValueKey('campus-activity-tag-$_cardKey'),
                    style: TextStyle(
                      color: option.color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                if (flat || armed) ...[
                  const SizedBox(height: 3),
                  Text(
                    eventPreviewDetail ?? _description.detail(context.isChinese),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: softInk, fontSize: 12.5, height: 1.32),
                  ),
                ],
                if (stats.isNotEmpty || mealRecoveryHint) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 7,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (stats.isNotEmpty) _costText(),
                      if (mealRecoveryHint)
                        Row(
                          key: ValueKey('meal-recovery-${option.sceneSource}'),
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.bolt_rounded,
                                size: 14, color: eventGold),
                            SizedBox(width: 2),
                            Text('+${CampusBalanceConfig.mealRecoveryEnergy}',
                                style: TextStyle(
                                    color: eventGold,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (enabled && armed) ...[
            const SizedBox(width: 6),
            _EnterActionHint(color: _cardColor),
          ] else
            Icon(Icons.chevron_right_rounded, color: _cardColor),
        ]),
      );

  CampusActivityCardDescription get _description =>
      CampusActivityCardDescription(
        titleZh: option.title,
        titleEn: option.title,
        detailZh: option.detail,
        detailEn: option.detail,
        tag: tag,
        baseStat: switch (tag.domain) {
          CampusActivityDomain.study => 'academic',
          CampusActivityDomain.research => 'tech',
          CampusActivityDomain.social || CampusActivityDomain.life => 'social',
          CampusActivityDomain.work => 'money',
          CampusActivityDomain.rest => null,
        },
        randomSpark: true,
      );
  Widget _costText() => CampusStatDeltaRow(
        key: ValueKey('weekly-action-cost-${option.actionId}'),
        fontSize: 11.5,
        guaranteed: [
          for (final stat in stats)
            if (stat.label.startsWith('BOLT:'))
              (label: stat.label.substring(5), color: stat.color, isBolt: true)
            else
              (label: stat.label, color: stat.color, isBolt: false),
        ],
      );
}

Color _brightStripeColor(String action, {bool highlight = false}) => highlight
    ? const Color(0xffd49a2a)
    : switch (action) {
        'research' || 'research-academic' => const Color(0xff3879ad),
        'social' || 'club' || 'social-friends' || 'clubs' =>
          const Color(0xffc05e65),
        'meal' || 'rest' => const Color(0xffc38627),
        'life' ||
        'weekly-campus-outings' ||
        'around-campus' =>
          const Color(0xffd4832a),
        'work' => const Color(0xff825aab),
        _ => const Color(0xff39845c),
      };

Color _deepActionInk(String action, {bool highlight = false}) => highlight
    ? const Color(0xff805410)
    : switch (action) {
        'research' || 'research-academic' => const Color(0xff345775),
        'social' || 'club' || 'social-friends' || 'clubs' =>
          const Color(0xff943d42),
        'meal' || 'rest' => const Color(0xff805410),
        'life' ||
        'weekly-campus-outings' ||
        'around-campus' =>
          const Color(0xff9c5a18),
        'work' => const Color(0xff614779),
        _ => const Color(0xff2d5e43),
      };

class _ActionStripe extends StatelessWidget {
  const _ActionStripe({
    required this.action,
    required this.child,
    this.short = false,
    this.highlight = false,
    this.stripeColor,
    this.backgroundColor = panelInk,
    this.width = 3.5,
    this.headerHeight = 25,
  });

  final String action;
  final bool short;
  final bool highlight;
  final Color? stripeColor;
  final Color backgroundColor;
  final double width;
  final double headerHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = stripeColor ?? _brightStripeColor(action, highlight: highlight);
    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(children: [
        body,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: short ? null : 0,
          height: short ? 52 : null,
          width: width,
          child: IgnorePointer(
            child: DecoratedBox(
              key: ValueKey('campus-action-stripe-$action'),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class CampusStatus extends StatelessWidget {
  const CampusStatus(
      {super.key,
      required this.controller,
      this.run,
      this.inline = false,
      this.onOpenWeek});
  final VoidCallback? onOpenWeek;
  final GameController controller;
  final CampusRun? run;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final state = run ?? controller.save?.campus;
    if (state == null) {
      return Center(
          child: Text(context.choose(
              'Start a campus run to see your records.', '开始校园生涯后查看记录')));
    }
    final keepsakes = [
      for (final id in state.memories)
        if (_keepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];
    if (state.phase == CampusPhase.finale && !state.demo) {
      final endingTitle =
          campusEnding(controller.catalog, state).titleFor(state);
      final report = CampusEndingExportView(
          title: _say(context, endingTitle),
          builder: (cardEnd) => CampusCareerReport(
                  run: state,
                  catalog: controller.catalog,
                  cardEndKey: cardEnd,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  keepsakes: [
                    for (final keepsake in keepsakes) keepsake.label
                  ],
                  keepsakeIcons: {
                    for (final keepsake in keepsakes)
                      keepsake.label: keepsake.item,
                  }));
      return inline
          ? report
          : ListView(padding: semesterPadding, children: [report]);
    }
    final transcript = state.transcript;
    final summary = campusRouteSummary(controller.catalog, state);
    final finalMilestones =
        summary.milestones.where((item) => item.id != 'balance');
    final ending = state.phase == CampusPhase.finale
        ? campusEnding(controller.catalog, state)
        : null;
    final gpa = summary.gpa;
    final progress = [
      if (!inline) _CampusVitals(state),
      if (!inline) ...[
        const SizedBox(height: 10),
        CampusRelationshipPanel(
            run: state, controller: controller, onOpenWeek: onOpenWeek),
        const SizedBox(height: 10),
      ],
      Panel(
          color: panelLift,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          state.studentName.isEmpty
                              ? _when(context, state)
                              : state.studentName,
                          style: sectionStyle(context)),
                      if (state.studentName.isNotEmpty)
                        Text(_when(context, state)),
                      const SizedBox(height: 6),
                      Text(_say(context, _goals[state.goal]!),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('GPA ${gpa == null ? '—' : gpa.toStringAsFixed(2)}'),
                    ]),
              ),
              const SizedBox(width: 8),
              CampusPortrait(
                  size: 68,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  expression: ending == null
                      ? CampusExpression.neutral
                      : campusFinaleExpression(
                          reached: ending != CampusEnding.open)),
            ],
          )),
      if (ending != null) ...[
        const SizedBox(height: 10),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_say(context, ending.titleFor(state)),
                  style: sectionStyle(context)),
              if (finalMilestones.isNotEmpty) ...[
                const SizedBox(height: 9),
                Text(
                  summary.reached
                      ? context.choose('Starting goal reached', '开局目标已达成')
                      : context.choose('Starting goal progress', '开局目标完成进度'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
              ],
              for (final item in finalMilestones)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: item.done
                            ? Semantics(
                                label: context.choose('Completed', '已达成'),
                                child: CampusItemIcon(
                                    CampusItemArt.milestone(item.id),
                                    size: 20))
                            : Semantics(
                                label: context.choose('Incomplete', '未达成'),
                                child: const Icon(
                                    Icons.radio_button_unchecked_rounded,
                                    size: 20,
                                    color: softInk)),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_say(context, item.label),
                                style: campusHeading.copyWith(fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(_say(context, item.detail),
                                style: const TextStyle(color: softInk)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (summary.bonus.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final extra in summary.bonus)
                      Chip(
                        avatar: const Icon(Icons.star_rounded, size: 16),
                        label: Text(_say(context, extra)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
      const SizedBox(height: 10),
      ExpansionTile(
        title: Text(context.choose('Campus routes & endings', '校园路线与结局')),
        children: [
          ListTile(
              title: Text(context.choose(
                  'Each week, balance classes, research, campus life, and rest to keep your energy steady. Focus on what matters most to unlock a dedicated route, or keep a healthy balance for ${CampusEnding.balanced.titleFor(state).$1}.',
                  '每周在课业、科研、社交与休息间安排好节奏，保持精力在线。专注投入某个方向会走向对应专线，均衡发展则会迎来“${CampusEnding.balanced.titleFor(state).$2}”。'))),
          for (final result
              in CampusEnding.values.where((item) => item != CampusEnding.open))
            ListTile(
                title: Text(_say(context, result.titleFor(state))),
                subtitle: Text(_say(context, result.detail))),
        ],
      ),
      Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.choose('Milestones', '阶段进度'),
            style: sectionStyle(context)),
        const SizedBox(height: 7),
        Wrap(spacing: 14, runSpacing: 6, children: [
          for (final (item, label) in [
            (
              CampusItemArt.books,
              'EAP ${transcript.entries.where((entry) => entry.key.startsWith('EAP') && entry.value >= 60).length}/4'
            ),
            (
              CampusItemArt.degree,
              'Common Core ${transcript.entries.where((entry) => entry.key.startsWith('CCORE') && entry.value >= 60).length}/3'
            ),
            (CampusItemArt.medal, 'PE ${state.pe}/8'),
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [
              CampusItemIcon(item, size: 21),
              const SizedBox(width: 5),
              Text(label),
            ]),
        ]),
      ])),
      if (keepsakes.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Panel(
                child: Wrap(spacing: 7, runSpacing: 4, children: [
              for (final keepsake in keepsakes)
                Chip(
                  avatar: CampusItemIcon(keepsake.item),
                  label: Text(_say(context, keepsake.label)),
                ),
            ]))),
      const SizedBox(height: 12),
      Text(context.choose('Course record', '课程记录'),
          style: sectionStyle(context)),
      for (final row in transcript.entries)
        ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(campusCode(controller.catalog, row.key)),
            subtitle: Text(_campusMark(row.value))),
    ];
    return inline
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: progress)
        : ListView(padding: semesterPadding, children: progress);
  }
}

CampusCopy? _keepsakeLabel(String id) =>
    _keepsakes[id] ??
    (id.startsWith('keepsake:')
        ? campusPunchlines[id.substring(9)]?.keepsake
        : null);

const _keepsakes = {
  'roommate': ('Roommate game night', '室友桌游夜'),
  'poster': ('Research poster', '研究海报'),
  'sample': ('Previous experiment notes', '旧实验记录'),
  'replicatedSample': ('Replicated lab result', '复跑验证成果'),
  'keepsake:sortRush': ('Club booth shift', '社团服务台'),
  'keepsake:micEncore': ('Open Mic soundcheck', 'Open Mic 试音'),
  'keepsake:cultureBooth': ('Culture expo stall', '文化展摊位'),
  'mentor': ('Internship mentor', '实习导师'),
  'portfolio': ('Portfolio case', '作品集案例'),
  'project': ('Personal project', '个人项目'),
  'holiday': ('Summer postcard', '暑假明信片'),
};
