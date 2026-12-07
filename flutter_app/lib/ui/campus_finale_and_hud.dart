part of 'campus_pages.dart';

class _RoguelikeFinalePage extends StatelessWidget {
  const _RoguelikeFinalePage({
    required this.run,
    required this.appearance,
    required this.catalog,
    required this.onHome,
    required this.onNewRun,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final GameCatalog catalog;
  final VoidCallback onHome;
  final Future<void> Function() onNewRun;

  @override
  Widget build(BuildContext context) {
    final keepsakes = [
      for (final id in run.memories)
        if (_keepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];
    final ending = evaluateRoguelikeEnding(run);
    final endingTitle = context.choose(ending.titleEn, ending.titleZh);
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
                catalog: catalog,
                cardEndKey: cardEnd,
                appearance: appearance,
                keepsakes: [for (final keepsake in keepsakes) keepsake.label],
                keepsakeIcons: {
                  for (final keepsake in keepsakes)
                    keepsake.label: keepsake.item,
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Material(
          color: panelInk,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('campus-finale-home'),
                  onPressed: onHome,
                  icon: const Icon(Icons.home_outlined),
                  label: Text(context.choose('Back home', '返回首页')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('campus-finale-new-run'),
                  onPressed: onNewRun,
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(context.choose('Start a new run', '开启新局')),
                ),
              ),
            ]),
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
  });

  final CampusRun run;
  final bool showWeekDetails;
  final String timeLabel;
  final VoidCallback? onHome;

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
            'Hot streak · next study/research +25%',
            '手感火热 · 下次学业/科研 +25%',
          ),
          color: alert,
        ),
      if ((run.roguelikeCounters['steadyMindWeek'] ?? 0) > 0)
        (
          id: 'steady-mind',
          icon: Icons.shield_outlined,
          label: context.choose(
            'Steady mind · energy cost −2 this week',
            '稳住心态 · 本周精力消耗 −2',
          ),
          color: energyMint,
        ),
      for (final (buff, id, icon, color) in [
        (WeeklyClassBuff.notes, 'class-notes', Icons.menu_book_outlined, energyMint),
        (WeeklyClassBuff.practice, 'class-lab', Icons.science_outlined, sky),
        (WeeklyClassBuff.ask, 'class-faculty', Icons.school_outlined, alert),
      ])
        if (buff.remaining(run) > 0)
          (id: id, icon: icon,
            label: context.choose(buff.label(run).$1, buff.label(run).$2),
            color: color),
      if ((run.roguelikeCounters['tailwindRiskChecks'] ?? 0) > 0)
        (
          id: 'tailwind',
          icon: Icons.air_rounded,
          label: context.choose(
            'Tailwind · next risky choice +15%',
            '顺风局 · 下次高风险胜率 +15%',
          ),
          color: sky,
        ),
    ];
    return Container(
      key: const ValueKey('roguelike-double-hud'),
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 7),
      decoration: const BoxDecoration(
        color: panelInk,
        border: Border(bottom: BorderSide(color: cardLine)),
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
                  Text(
                    wellRested > 0
                        ? context.choose(
                            'Well Rested · $wellRested spark-boosted',
                            '精神饱满 · 剩 $wellRested 次火花加成',
                          )
                        : context.choose(
                            'Free to plan this week',
                            '自由安排本周',
                          ),
                    key: const ValueKey('campus-well-rested-status'),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              key: const ValueKey('campus-in-game-home'),
              onPressed: onHome,
              icon: const Icon(Icons.home_outlined),
              tooltip: context.choose('Back home', '返回首页'),
            ),
          ]),
        if (showWeekDetails) const SizedBox(height: 7),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth >= 590 ? 3 : 2;
            final sparkChance = CampusTaskBoardEngine.inspirationChance(run);
            final sparkPercent = (sparkChance * 100).round();
            final sparkMult = CampusTaskBoardEngine.sparkMultiplierLabel(
                CampusTaskBoardEngine.totalSparkMultiplier(run, sparkChance));
            final stats = <Widget>[
              _GrowthStat(Icons.school_outlined,
                  context.choose('Academic', '学业'), run.academic, academicMist),
              _GrowthStat(Icons.code_rounded,
                  context.choose('Skill', '技能'), run.tech, professionalMist),
              _GrowthStat(Icons.favorite_border_rounded,
                  context.choose('Social', '人际'), run.social, socialClayMist),
              _GrowthStat(Icons.payments_outlined,
                  context.choose('Money', '金钱'), run.money, moneyMist,
                  key: const ValueKey('campus-money-stat'), prefix: '¥'),
              _GrowthStat(
                Icons.bolt_rounded,
                context.choose('Energy', '精力'),
                run.energy,
                energyMist,
                key: const ValueKey('campus-energy-stat'),
                suffix: ' / $energyMax',
              ),
              _GrowthStat(
                Icons.auto_awesome_rounded,
                context.choose('Spark', '火花'),
                sparkPercent,
                const Color(0xfff1eaf8),
                key: const ValueKey('campus-spark-stat'),
                suffix: '% · ×$sparkMult',
              ),
            ];
            return Column(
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
        if (showWeekDetails && buffs.isNotEmpty) ...[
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
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: .58)),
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

class _GrowthStat extends StatelessWidget {
  const _GrowthStat(this.icon, this.label, this.value, this.fill,
      {super.key, this.prefix = '', this.suffix = ''});

  final IconData icon;
  final String label;
  final int value;
  final Color fill;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final number = '$prefix$value$suffix';
    const style =
        TextStyle(fontSize: 11, color: gameInk, fontWeight: FontWeight.w800);
    return Semantics(
      label: '$label $number',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration:
            BoxDecoration(color: fill, borderRadius: BorderRadius.circular(11)),
        child: Row(children: [
          Icon(icon, size: 15, color: gameInk),
          const SizedBox(width: 6),
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 9),
          Flexible(
            child: Text(number,
                textAlign: TextAlign.end,
                style: style.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()])),
          ),
        ]),
      ),
    );
  }
}

class _EnterActionHint extends StatelessWidget {
  const _EnterActionHint({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: .55)),
        ),
        child: Text(
          context.choose('Enter', '进入'),
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class _WeeklyActionCard extends StatelessWidget {
  const _WeeklyActionCard({
    required this.option,
    required this.tag,
    required this.stats,
    this.deadlineLabel,
    this.mealRecoveryHint = false,
    this.armed = false,
    required this.enabled,
    required this.onTap,
  });

  final _RoguelikeActionOption option;
  final CampusActivityTag tag;
  final List<({String label, Color color})> stats;
  final String? deadlineLabel;
  final bool mealRecoveryHint;
  final bool armed;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        key: ValueKey(_cardKey),
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: _ActionStripe(
            action: option.actionId,
            highlight: mealRecoveryHint,
            withGradient: true,
            width: 3.5,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: enabled && armed
                    ? Border.all(color: option.color, width: 1.4)
                    : null,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Semantics(
                selected: enabled && armed,
                child: _wideContent(context),
              ),
            ),
          ),
        ),
      );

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
          Icon(option.icon, color: option.color, size: 23),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        _description.title(context.isChinese),
                        style: campusAction,
                      ),
                    ),
                    if (deadlineLabel case final label?) ...[
                      const SizedBox(width: 6),
                      Container(
                        key: ValueKey('weekly-deadline-${option.eventId}'),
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
                  ],
                ),
                if (deadlineLabel == null &&
                    tag.source != CampusActivitySource.urgent)
                  Text(
                    tag.label(context.isChinese),
                    key: ValueKey('campus-activity-tag-$_cardKey'),
                    style: TextStyle(
                      color: option.color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                if (armed) ...[
                  const SizedBox(height: 3),
                  Text(
                    _description.detail(context.isChinese),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: softInk, height: 1.3),
                  ),
                ],
                if (stats.isNotEmpty || mealRecoveryHint) ...[
                  const SizedBox(height: 4),
                  Wrap(spacing: 7, runSpacing: 3, crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (stats.isNotEmpty) _costText(),
                      if (mealRecoveryHint)
                        Row(
                          key: ValueKey('meal-recovery-${option.sceneSource}'),
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.bolt_rounded, size: 14, color: eventGold),
                            SizedBox(width: 2),
                            Text('+15',
                                style: TextStyle(color: eventGold, fontWeight: FontWeight.w800)),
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
            _EnterActionHint(color: option.color),
          ] else
            Icon(Icons.chevron_right_rounded, color: option.color),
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
  Widget _costText() => Wrap(
        key: ValueKey('weekly-action-cost-${option.actionId}'),
        spacing: 8,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final stat in stats)
            if (stat.label.startsWith('BOLT:'))
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_rounded, size: 13.5, color: stat.color),
                  Text(
                    stat.label.substring(5),
                    style: TextStyle(
                      color: stat.color,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              )
            else
              Text(stat.label,
                  style: TextStyle(
                    color: stat.color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  )),
        ],
      );
}

Color _brightStripeColor(String action, {bool highlight = false}) => highlight
    ? const Color(0xffd49a2a)
    : switch (action) {
        'research' => const Color(0xff3879ad),
        'social' => const Color(0xffc05e65),
        'meal' || 'rest' => const Color(0xffc38627),
        'life' || 'club' || 'weekly-campus-outings' => const Color(0xffd4832a),
        'work' => const Color(0xff825aab),
        _ => const Color(0xff39845c),
      };

Color _deepActionInk(String action, {bool highlight = false}) => highlight
    ? const Color(0xff805410)
    : switch (action) {
        'research' => const Color(0xff345775),
        'social' => const Color(0xff943d42),
        'meal' || 'rest' => const Color(0xff805410),
        'life' || 'club' || 'weekly-campus-outings' => const Color(0xff9c5a18),
        'work' => const Color(0xff614779),
        _ => const Color(0xff2d5e43),
      };

class _ActionStripe extends StatelessWidget {
  const _ActionStripe({
    required this.action,
    required this.child,
    this.short = false,
    this.highlight = false,
    this.withGradient = false,
    this.width = 3.5,
    this.headerHeight = 25,
  });

  final String action;
  final bool short;
  final bool highlight;
  final bool withGradient;
  final double width;
  final double headerHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = _brightStripeColor(action, highlight: highlight);
    final body = withGradient
        ? DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color.lerp(panelInk, color, highlight ? .16 : .11)!,
                  Color.lerp(panelInk, color, highlight ? .05 : .035)!,
                  panelInk.withValues(alpha: 0),
                ],
                stops: const [0.0, 0.58, 1.0],
              ),
            ),
            child: child,
          )
        : child;
    return Stack(children: [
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
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color,
                  Color.lerp(color, panelInk, .48)!,
                ],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    ]);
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
  'keepsake:micEncore': ('Open mic soundcheck', '开放麦试音'),
  'keepsake:cultureBooth': ('Culture expo stall', '文化展摊位'),
  'mentor': ('Internship mentor', '实习导师'),
  'portfolio': ('Portfolio case', '作品集案例'),
  'project': ('Personal project', '个人项目'),
  'holiday': ('Summer postcard', '暑假明信片'),
};
