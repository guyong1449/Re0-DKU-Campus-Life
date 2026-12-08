part of '../campus_pages.dart';

extension _DashboardActionsTab on _CampusRoguelikeDashboardState {
  int get _earlyRestSparkPercent =>
      (CampusSparkEngine.wellRestedInspirationBonus * 100).round();

  Widget _energyGuideBullets(BuildContext context, {bool showHint = false}) {
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    const floor = CampusRoguelikeEngine.exhaustedRecoveryFloor;
    const heavy = CampusBalanceConfig.heavyActionEnergyCost;
    const light = CampusBalanceConfig.lightActionEnergyCost;
    const deep = CampusBalanceConfig.deepRestMaxActions;
    final exhausted =
        (CampusBalanceConfig.exhaustedRecoveryRatio * 100).round();
    const meals = CampusBalanceConfig.weeklyRecoveryMeals;
    const mealRecovery = CampusBalanceConfig.mealRecoveryEnergy;
    final mealsLeft =
        math.max(0, meals - CampusRoguelikeEngine.recoveryMealsUsed(run));
    final pipeline = ItemModifierPipeline.forRun(run);
    final sparkRefund =
        CampusSparkEngine.sparkEnergyRecoveryForRun(run, pipeline: pipeline);
    final quote = _recoveryQuote(run.totalWeekPlayed, _actionSlot);
    final isLow = run.energy < 30;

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

    Widget iconTag(IconData icon, String text, Color accent) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderDefault),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12.5, color: accent),
              const SizedBox(width: 3.5),
              Text(
                text,
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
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
            color: isLow ? const Color(0xffffecd8) : surfaceCardMuted,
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
                    fontWeight: FontWeight.w700,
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
              label: context.choose('Energy', '当前精力'),
              value: '${run.energy} / $cap',
              accent: isLow ? alert : energyAccent,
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
            ),
            iconTag(
              Icons.bedtime_outlined,
              context.choose(
                '≤ $deep acts → $cap',
                '≤ $deep 动早休 → 满 $cap',
              ),
              seafoam,
            ),
            iconTag(
              CampusStatMark.spark.icon,
              context.choose(
                '+$_earlyRestSparkPercent% ×${CampusBalanceConfig.wellRestedActionCount}',
                '早休火花 +$_earlyRestSparkPercent% ×${CampusBalanceConfig.wellRestedActionCount}',
              ),
              sparkAccent,
            ),
            if (sparkRefund > 0)
              iconTag(
                CampusStatMark.spark.icon,
                context.choose('Refund +$sparkRefund E', '火花返 +$sparkRefund 精'),
                energyAccent,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1.5),
                child:
                    Icon(Icons.warning_amber_rounded, size: 15, color: alert),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.choose(
                    '< 30 pulses · 0 ends the week ($exhausted% next week, min $floor)',
                    '低于 30 闪烁提醒 · 归零直接结束本周，下周恢复 $exhausted%（保底 $floor）',
                  ),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEnergyRulesDialog() {
    run.roguelikeCounters['energyGuideSeen'] = 1;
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
            Icon(CampusStatMark.energy.icon, size: 19, color: energyAccent),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                dialog.choose('Energy', '精力'),
                style: campusHeading.copyWith(fontSize: 16),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: _energyGuideBullets(dialog, showHint: true),
        ),
        actions: [
          TextButton(
            key: const ValueKey('campus-energy-guide-dismiss'),
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(dialog.choose('Got it', '知道了')),
          ),
        ],
      ),
    );
  }

  String _optionKey(_RoguelikeActionOption option) =>
      '${run.totalWeekPlayed}|${option.actionId}|${option.sceneSource}|'
      '${option.eventId}|${option.forceDialogue}';

  void _armOrEnter(_RoguelikeActionOption option, VoidCallback onEnter) {
    if (_busy || _weekendPromptScheduled) return;
    final key = _optionKey(option);
    if (_armedOptionKey != key) {
      _updateDashboard(() {
        _armedOptionKey = key;
        _armedAt = DateTime.now();
      });
      CampusAudio.playChoiceTap();
      return;
    }
    if (_armedAt != null &&
        DateTime.now().difference(_armedAt!) <
            const Duration(milliseconds: 150)) {
      return;
    }
    _updateDashboard(() {
      _armedOptionKey = null;
      _armedAt = null;
    });
    onEnter();
  }

  List<_RoguelikeActionOption> _baseActions(BuildContext context) {
    final courseId = run.enrolledCourseIds.firstOrNull ??
        majorPack(run.majorId).coreCourseIds.first;
    return [
      (
        actionId: 'class',
        title: courseCode(courseId),
        detail:
            context.choose('Practice problems for this week', '刷习题 / 巩固本周内容'),
        icon: Icons.menu_book_outlined,
        sceneSource: 'gcc',
        color: seafoam,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'research',
        title: context.choose('Research / Projects', '科研 / 项目'),
        detail: context.choose('Check cluster queue / runs', '连服务器看队列 / 实验进度'),
        icon: Icons.science_outlined,
        sceneSource: 'lab',
        color: sky,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'social',
        title: context.choose('Social / Romance', '邀约 / 心动'),
        detail: context.choose('Meals / chats / bonds', '约饭 / 聊天 / 关系进展'),
        icon: Icons.volunteer_activism_rounded,
        sceneSource: 'peerMeal',
        color: actionSocialAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Clubs & Societies', '社团活动'),
        detail: context.choose('View this week\'s club activity', '查看本周社团活动详情'),
        icon: Icons.groups_2_outlined,
        sceneSource: 'expo',
        color: actionClubAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'life',
        title: context.choose('Take a walk around campus', '出去走走'),
        detail: context.choose('Step out for fresh air', '放下课表 / 出门透气'),
        icon: Icons.park_outlined,
        sceneSource: 'baySunset',
        color: const Color(0xff9c5a18),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'work',
        title: context.choose('Student Worker', 'Student Worker'),
        detail: context.choose('DNAS / Library / Career Services / Research RA',
            'DNAS / 图书馆 / Career Services / 科研 RA'),
        icon: Icons.payments_outlined,
        sceneSource: 'fair',
        color: moneyAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'rest',
        title: context.choose('Return to dorm', '回宿舍休整'),
        detail: CampusWeekSettlement.isDeepRestEligible(run)
            ? context.choose(
                'Ends this week · ${CampusWeekSettlement.actionsTakenThisWeek(run)} action taken: full cap (${CampusRoguelikeEngine.energyMaxForRun(run)}) + next ${CampusBalanceConfig.wellRestedActionCount} Spark +$_earlyRestSparkPercent%',
                '结束本周 · 本周仅行动 ${CampusWeekSettlement.actionsTakenThisWeek(run)} 次，下周回满上限（${CampusRoguelikeEngine.energyMaxForRun(run)}）且前 ${CampusBalanceConfig.wellRestedActionCount} 次火花 +$_earlyRestSparkPercent%')
            : context.choose(
                'Ends this week · ${CampusWeekSettlement.actionsTakenThisWeek(run)} actions taken: recover to ${CampusWeekSettlement.restEnergyPreview(run)} (≤ ${CampusRoguelikeEngine.deepRestMaxActions} action for full cap)',
                '结束本周 · 本周已行动 ${CampusWeekSettlement.actionsTakenThisWeek(run)} 次，下周恢复至 ${CampusWeekSettlement.restEnergyPreview(run)}（本周 ≤ ${CampusRoguelikeEngine.deepRestMaxActions} 次行动可回满上限）'),
        icon: Icons.bedtime_outlined,
        sceneSource: 'rest',
        color: energyMint,
        eventId: null,
        forceDialogue: false,
      ),
    ];
  }

  List<_RoguelikeActionOption> _socialActions(BuildContext context) => [
        (
          actionId: 'meal',
          title: context.choose('Breakfast before class', '早八前的早餐'),
          detail: context.choose('Breakfast / iced coffee', '吃早饭 / 带冰美式'),
          icon: Icons.coffee_outlined,
          sceneSource: 'campusBreakfast',
          color: energyAccent,
          eventId: null,
          forceDialogue: false,
        ),
        (
          actionId: 'meal',
          title: context.choose('Canteen meal', '食堂简餐'),
          detail: context.choose('Hot meal / milk tea', '吃热饭 / 顺路买奶茶'),
          icon: Icons.ramen_dining_outlined,
          sceneSource: 'noodlePickup',
          color: energyAccent,
          eventId: null,
          forceDialogue: false,
        ),
        (
          actionId: 'meal',
          title: context.choose('Dinner with friends at Dayu Bay', '约朋友去大渔湾吃饭'),
          detail:
              context.choose('Share a table with a friend', '在大渔湾餐厅和同学拼桌聊天'),
          icon: Icons.people_outline_rounded,
          sceneSource: 'peerMeal',
          color: energyAccent,
          eventId: null,
          forceDialogue: false,
        ),
        if (run.crushIds.isNotEmpty)
          (
            actionId: 'meal',
            title: context.choose('Go for a walk', '一起散步'),
            detail: context.choose(
              'Pick someone to grab a drink or walk',
              '选个人一起散步或喝杯东西',
            ),
            icon: Icons.favorite_outline_rounded,
            sceneSource: 'dateMeet',
            color: actionSocialAccent,
            eventId: null,
            forceDialogue: false,
          ),
      ];

  List<_RoguelikeActionOption> _readyStoryActions(BuildContext context) {
    final candidates = [
      ..._baseActions(context),
      ..._socialActions(context),
    ];
    final ready = <_RoguelikeActionOption>[];
    final seenScenes = <String>{};
    for (final candidate in candidates) {
      final previewRun = CampusRun.fromJson(run.toJson());
      final scene = resolvePostAnimationDialogue(
        previewRun,
        candidate.actionId,
        sceneSource: candidate.sceneSource,
        forceIfOpportunity: true,
        includeStageOne: false,
      );
      if (!scene.isSpecialStoryScene || !seenScenes.add(scene.sceneId)) {
        continue;
      }
      ready.add((
        actionId: candidate.actionId,
        title: context.choose(scene.speakerNameEn, scene.speakerNameZh),
        detail: '',
        icon: scene.isIfScene
            ? Icons.auto_stories_outlined
            : Icons.person_outline_rounded,
        sceneSource: candidate.sceneSource,
        color: scene.isIfScene
            ? const Color(0xff6e5d8c)
            : _actionColor(candidate.actionId),
        eventId: null,
        forceDialogue: true,
      ));
      if (ready.length == 2) break;
    }
    return ready;
  }

  _RoguelikeActionOption _eventOption(
    CampusExtraEvent extra, {
    bool isMajor = false,
  }) =>
      (
        actionId: extra.actionId,
        title: _say(context, extra.titleFor(run)),
        detail: _say(context, extra.introFor(run)),
        icon: extra.sceneSource == 'dormCoop'
            ? Icons.sports_esports_outlined
            : switch (extra.actionId) {
                'class' => CampusStatMark.academic.icon,
                'research' => CampusStatMark.tech.icon,
                'social' => CampusStatMark.social.icon,
                'meal' || 'rest' => Icons.ramen_dining_outlined,
                'club' => Icons.groups_2_outlined,
                'work' => CampusStatMark.money.icon,
                _ => Icons.event_note_outlined,
              },
        sceneSource: extra.sceneSource,
        color: _actionColor(extra.actionId),
        eventId: extra.id,
        forceDialogue: false,
      );

  Color _actionColor(String actionId) => switch (actionId) {
        'class' => seafoam,
        'research' => sky,
        'social' => actionSocialAccent,
        'meal' || 'rest' => energyAccent,
        'club' => actionClubAccent,
        'life' || 'weekly-campus-outings' => const Color(0xff9c5a18),
        'work' => moneyAccent,
        _ => seafoam,
      };

  CampusActivityTag _activityTagForOption(_RoguelikeActionOption option) =>
      campusActivityTagFor(
        actionId: option.actionId,
        sceneSource: option.sceneSource,
        isUrgent: option.eventId != null,
        isStory: option.forceDialogue,
      );

  _RoguelikeActionOption? _taskBoardAction(String actionId) {
    final candidates = [
      ..._baseActions(context),
      ..._socialActions(context),
    ];
    final matching = candidates
        .where((candidate) =>
            candidate.actionId == actionId ||
            campusActivityDomainFor(candidate.actionId,
                    sceneSource: candidate.sceneSource) ==
                campusActivityDomainFor(actionId))
        .toList();
    if (matching.isEmpty) return null;
    return matching.firstWhere(
      (candidate) => actionId == 'meal' && candidate.sceneSource == 'peerMeal',
      orElse: () => matching.first,
    );
  }

  Widget _recoveryPanel(_RoguelikeActionOption rest) {
    final meals = _socialActions(context)
        .where((o) => o.sceneSource != 'dateMeet')
        .toList();
    return Column(
      key: const ValueKey('campus-recovery-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          key: const ValueKey('campus-action-group-meal'),
          color: panelInk,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final meal in meals)
                _recoveryChoice(meal, onChoose: () {
                  final taskId = _choosingMealForTask;
                  final canUseTask =
                      CampusRecoveryMeal.forSource(meal.sceneSource) !=
                              CampusRecoveryMeal.other &&
                          taskId != null &&
                          CampusTaskBoardEngine.cardForAction(
                                  run, taskId, 'meal') !=
                              null;
                  _startAction(meal, taskCardId: canUseTask ? taskId : null);
                }),
              _recoveryChoice(rest, onChoose: () => _startAction(rest)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recoveryChoice(_RoguelikeActionOption option,
      {required VoidCallback onChoose}) {
    final isRest = option.actionId == 'rest';
    final earlyRestEligible = isRest &&
        CampusWeekSettlement.actionsTakenThisWeek(run) <=
            CampusRoguelikeEngine.deepRestMaxActions;
    final meal = CampusRecoveryMeal.forSource(option.sceneSource);
    final mealsUsed = CampusRoguelikeEngine.recoveryMealsUsed(run);
    const mealLimit = CampusRoguelikeEngine.weeklyRecoveryMeals;
    final mealLimitReached = mealsUsed < 0 &&
        !isRest &&
        meal != CampusRecoveryMeal.other &&
        mealsUsed >= mealLimit;
    final price = _mealPrice(option.actionId, option.sceneSource);
    final energyCost = isRest
        ? 0
        : CampusRoguelikeEngine.actionEnergyCost(run, option.actionId,
            meal: meal);
    final restEnergy = isRest ? CampusWeekSettlement.restEnergyPreview(run) : 0;
    final restFills =
        isRest && restEnergy >= CampusRoguelikeEngine.energyMaxForRun(run);
    final gain = isRest
        ? (restEnergy - run.energy).clamp(0, restEnergy)
        : price > 0
            ? _mealRecoveryPreview
            : 0;
    final energyLabel = restFills
        ? context.choose('Full', '回满')
        : gain > 0
            ? '+$gain'
            : energyCost > 0
                ? '−$energyCost'
                : null;
    final key = isRest ? 'rest' : 'meal-${option.sceneSource}';
    final armed = _armedOptionKey == _optionKey(option) &&
        !_busy &&
        !_weekendPromptScheduled &&
        !mealLimitReached &&
        run.money >= price;
    final canEnter = !_busy &&
        !_weekendPromptScheduled &&
        !mealLimitReached &&
        run.money >= price;
    final subtitleWidget = mealLimitReached
        ? Text(
            context.choose(
                'Weekly recovery uses reached ($mealsUsed/$mealLimit)',
                '本周恢复次数已用完（$mealsUsed/$mealLimit）'),
            style: const TextStyle(color: softInk, fontSize: 11.5),
          )
        : energyLabel == null && price == 0 && !isRest
            ? null
            : Wrap(
                spacing: 10,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (isRest)
                    Text(
                      context.choose('Ends this week', '直接结束本周'),
                      style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600),
                    ),
                  if (energyLabel != null)
                    Semantics(
                      label: context.choose(
                          'Energy $energyLabel', '精力 $energyLabel'),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bolt_rounded,
                              size: 14.5, color: energyAccent),
                          Text(energyLabel,
                              style: const TextStyle(
                                  color: energyAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  if (price > 0)
                    Text('−¥$price',
                        style: const TextStyle(
                            color: moneyAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  if (earlyRestEligible)
                    Semantics(
                      label: context.choose(
                        'Well Rested, next ${CampusBalanceConfig.wellRestedActionCount} actions Spark plus $_earlyRestSparkPercent percentage points',
                        '精神饱满，下周前 ${CampusBalanceConfig.wellRestedActionCount} 次行动火花增加 $_earlyRestSparkPercent 个百分点',
                      ),
                      excludeSemantics: true,
                      child: Text(
                        context.choose(
                          'Next ${CampusBalanceConfig.wellRestedActionCount} Spark +$_earlyRestSparkPercent%',
                          '下周前 ${CampusBalanceConfig.wellRestedActionCount} 次火花 +$_earlyRestSparkPercent%',
                        ),
                        key: const ValueKey('campus-early-rest-spark-bonus'),
                        style: const TextStyle(
                          color: sparkAccent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              );
    final armedFill = Color.lerp(panelInk, energyAccent, .14)!;
    return Material(
      key: ValueKey('weekly-action-card-$key'),
      color: armed ? armedFill : Colors.transparent,
      child: InkWell(
        onTap: canEnter ? () => _armOrEnter(option, onChoose) : null,
        child: Opacity(
          opacity: canEnter ? 1.0 : 0.48,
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
                  width: armed ? 4.5 : 3.5,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(
                                energyAccent, const Color(0xffffe28a), .38)!,
                            energyAccent,
                            Color.lerp(energyAccent, eventGold, .28)!,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Semantics(
                    selected: armed,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 9),
                      child: Row(
                        children: [
                          Icon(option.icon, color: energyAccent, size: 23),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(option.title, style: campusAction),
                                if (subtitleWidget != null) ...[
                                  const SizedBox(height: 3),
                                  subtitleWidget,
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          armed
                              ? const _EnterActionHint(color: energyAccent)
                              : const Icon(Icons.chevron_right_rounded,
                                  size: 20, color: energyAccent),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _listEnergyLabel(BuildContext context, String id) {
    if (id == 'meal') return context.choose('Choose a meal', '展开选用餐方式');
    final source = _taskBoardAction(id)?.sceneSource;
    final energy = CampusRoguelikeEngine.actionEnergyCost(run, id,
        meal: CampusRecoveryMeal.forSource(source));
    final price = _mealPrice(id, source);
    return [
      if (energy > 0) 'BOLT:−$energy',
      if (price > 0) ...[
        if (_mealRecoveryPreview > 0) 'BOLT:+$_mealRecoveryPreview',
        '−¥$price',
      ],
    ].join(' · ');
  }

  List<({String label, Color color})> _formatActionCardPreview(
    CampusActionCardPreview preview, {
    bool hideMealRecoveryEnergy = false,
  }) =>
      [
        for (final entry in preview.deltas.entries)
          if (!(hideMealRecoveryEnergy &&
              entry.key == 'energy' &&
              entry.value.min > 0))
            if (entry.key == 'energy')
              (
                label: 'BOLT:${entry.value.format(entry.key)}',
                color: energyAccent,
              )
            else
              (
                label: 'ICON:${entry.key}:${entry.value.format(entry.key)}',
                color: campusStatInk(entry.key),
              ),
        if (preview.hasRisk)
          (
            label: 'ICON:chance:',
            color: softInk,
          ),
      ];

  List<({String label, Color color})> _actionPreviewStats(
    BuildContext context,
    String id, {
    String? sceneSource,
    DialogueScene? resolvedScene,
    bool hideMealRecoveryEnergy = false,
  }) =>
      _formatActionCardPreview(
        CampusStatPreviewEngine.previewActionCard(
          run,
          actionId: id,
          sceneSource: sceneSource,
          resolvedScene: resolvedScene,
        ),
        hideMealRecoveryEnergy: hideMealRecoveryEnergy,
      );

  Widget _campusPage() {
    if (_activeTask case final task?) return _activeEventPage(task);
    if (_showingRoutineIntro || _canOpenWeeklyClass || _canOpenWeeklyFestival) {
      return _buildWeeklyRoutineIntro();
    }
    if (_courseSelectionRequired) {
      return Center(
        child: FilledButton(
          onPressed: _openCourses,
          child:
              Text(context.choose('Choose this session’s courses', '先选本期课程')),
        ),
      );
    }
    final base = _baseActions(context);
    final researchUnlocked = run.totalWeekPlayed >= 3;
    final formalResearchOpen =
        researchUnlocked && campusHasResearchActionExperience(run);
    final offlineDemoOpen = campusCanRunOfflineDemo(run);
    const projectDirections = [
      'class',
      'research',
      'social',
      'club',
      'life',
      'work',
    ];
    final projectsByDirection = {
      for (final direction in projectDirections)
        direction: direction == 'research' && !formalResearchOpen
            ? const <CampusExtraEvent>[]
            : campusMajorProjectsForDirection(run, direction),
    };
    List<_RoguelikeActionOption> projectOptions(String direction) => [
          for (final event in projectsByDirection[direction]!)
            _eventOption(event, isMajor: true),
        ];
    final projectIds = {
      for (final projects in projectsByDirection.values)
        for (final event in projects) event.id,
    };
    final events = peekCampusExtraEventsForWeek(run)
        .where((event) => !projectIds.contains(event.id))
        .map(_eventOption)
        .toList();
    final stories = _readyStoryActions(context);
    final specials = [...stories, ...events];
    final research = researchUnlocked
        ? [
            base.firstWhere((option) => option.actionId == 'research'),
            ...projectOptions('research'),
            if (offlineDemoOpen)
              (
                actionId: 'research',
                title: context.choose('Run an idle GPU experiment', '用空闲显卡跑实验'),
                detail: context.choose(
                    'Use the lab’s idle GPU window', '用实验室暂时空闲的 GPU 机时'),
                icon: Icons.computer_rounded,
                sceneSource: 'offlineDemo',
                color: sky,
                eventId: null,
                forceDialogue: false,
              ),
          ]
        : const <_RoguelikeActionOption>[];
    List<_RoguelikeActionOption> dedupeOptions(
        Iterable<_RoguelikeActionOption> items) {
      final out = <_RoguelikeActionOption>[];
      final seen = <String>{};
      for (final opt in items) {
        final k = '${opt.eventId ?? ''}|${opt.sceneSource}';
        if (seen.add(k)) out.add(opt);
      }
      return out;
    }

    const friendOutingIds = <String>{'alumniCoffee', 'bayBoardGame'};
    final weeklyOutings = campusWeeklyOutings(run);
    _RoguelikeActionOption outingOption(dynamic outing) => (
          actionId: 'life',
          title: _say(context, outing.title),
          detail: _say(context, outing.detail),
          icon: Icons.event_available_outlined,
          sceneSource: outing.id,
          color: friendOutingIds.contains(outing.id)
              ? alert
              : const Color(0xff9c5a18),
          eventId: null,
          forceDialogue: false,
        );
    final socialFriendsOptions = dedupeOptions([
      ...projectOptions('social'),
      (
        actionId: 'social',
        title: context.choose('Meet someone new', '认识新朋友'),
        detail: context.choose(
          'Join a campus mixer or accept an intro to meet new classmates',
          '参加校园交流或同桌介绍，结识新的同学并建立联系',
        ),
        icon: Icons.person_add_alt_1_outlined,
        sceneSource: 'peerInvite',
        color: alert,
        eventId: null,
        forceDialogue: false,
      ),
      base.firstWhere((option) => option.actionId == 'social'),
      ..._socialActions(context).where((o) => o.sceneSource == 'dateMeet'),
      (
        actionId: 'life',
        title: context.choose('Hang out with friends', '和熟人一起玩'),
        detail: context.choose(
          'Play games or relax with friends',
          '约朋友开黑或放松',
        ),
        icon: Icons.sports_esports_outlined,
        sceneSource: 'dormCoop',
        color: alert,
        eventId: null,
        forceDialogue: false,
      ),
      for (final outing in weeklyOutings)
        if (friendOutingIds.contains(outing.id)) outingOption(outing),
    ]);
    final clubOptions = dedupeOptions([
      ...projectOptions('club'),
      (
        actionId: 'club',
        title: context.choose('Robotics & Coding Club', '极客与算法社'),
        detail: context.choose(
            'Build demos, prep hackathons, and trade code tips',
            '打磨项目 Demo、组队黑客松、交流技术栈'),
        icon: Icons.memory_rounded,
        sceneSource: 'hackTeam',
        color: actionClubAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Music & Drama Society', '音乐与戏剧社'),
        detail: context.choose('Rehearse at the Theater for campus Open Mic',
            '在 Theater 排练，准备校园 Open Mic'),
        icon: Icons.music_note_rounded,
        sceneSource: 'clubMusical',
        color: actionClubAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Photography & Visual Arts', '摄影与视觉社'),
        detail: context.choose(
            'Campus photo walk and lighting critique by the lake',
            '湖畔扫街拍片、交流构图与后期调色'),
        icon: Icons.camera_alt_outlined,
        sceneSource: 'photoCrit',
        color: actionClubAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Running & Sports Club', '夜跑与运动社'),
        detail: context.choose(
            'Evening jog around Dayu Bay or badminton drills',
            '大渔湾夜跑打卡或体育馆羽毛球热身'),
        icon: Icons.directions_run_rounded,
        sceneSource: 'fridayRun',
        color: actionClubAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Board Game & Debate Club', '桌游与辩论社'),
        detail: context.choose(
            'Strategy tabletop rounds and mock policy debates',
            '策略桌游开局或模拟辩论热场'),
        icon: Icons.extension_outlined,
        sceneSource: 'bayBoardGame',
        color: actionClubAccent,
        eventId: null,
        forceDialogue: false,
      ),
      base.firstWhere((option) => option.actionId == 'club'),
    ]);
    final aroundCampusOptions = dedupeOptions([
      ...projectOptions('life'),
      base.firstWhere((option) => option.actionId == 'life'),
      if (run.totalWeekPlayed >= 2)
        (
          actionId: 'life',
          title: context.choose('Weekend trip', '周边走走'),
          detail: context.choose('Take the bus out of campus', '坐车去校外走走'),
          icon: Icons.directions_bus_outlined,
          sceneSource: 'travel',
          color: const Color(0xff9c5a18),
          eventId: null,
          forceDialogue: false,
        ),
      for (final outing in weeklyOutings)
        if (!friendOutingIds.contains(outing.id)) outingOption(outing),
    ]);
    return NotificationListener<ScrollStartNotification>(
      onNotification: (notification) {
        if (notification.dragDetails != null) {
          _updateDashboard(() {
            _armedOptionKey = null;
            _armedAt = null;
            _scrollDisarmToken++;
          });
        }
        return false;
      },
      child: ListView(
        key: const ValueKey('campus-daily-page'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        children: [
          if (_activeTask == null)
            CampusHomeProfile(
              run: run,
              catalog: widget.catalog,
              name: run.studentName,
              appearance: widget.appearance,
              activityRoute: 'Route · ${_routeLabel()}',
              onEdit: _busy ? null : widget.onEditProfile,
              onEditCourses: _busy || !run.canEditCurrentCourses
                  ? null
                  : _startCourseEditor,
            ),
          const SizedBox(height: 8),
          ...[
            Padding(
              key: const ValueKey('campus-activity-heading'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(context.choose('Activities', '活动'),
                      style: campusHeading.copyWith(fontSize: 16)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Semantics(
                            button: true,
                            label: context.choose('Wave', '打招呼'),
                            child: InkWell(
                              key: const ValueKey(
                                  'campus-dashboard-player-stage'),
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              onTap: () =>
                                  _updateDashboard(() => _activityAmbientCue++),
                              child: CampusMiniWalk(
                                key: const ValueKey('campus-activity-player'),
                                appearance: widget.appearance,
                                cue: run.seed + _activityAmbientCue,
                                portraitMode: true,
                                roamWidth:
                                    constraints.maxWidth.clamp(0.0, 168.0),
                                active: _selectedTab == CampusTab.campus,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (run.roguelikeCounters['lastWeekEndReason'] == 3 &&
                _actionSlot == 1)
              Padding(
                key: const ValueKey('campus-energy-depleted-notice'),
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  context.choose(
                    'Last week ended automatically when energy ran out. Restored to ${run.energy} (rest after at most ${CampusBalanceConfig.deepRestMaxActions} action(s) this week for full cap + spark).',
                    '上周精力耗尽已自动结束本周，精力已恢复至 ${run.energy}（本周行动不超过 ${CampusBalanceConfig.deepRestMaxActions} 次后休整即可回满上限并拿火花）。',
                  ),
                  style: const TextStyle(
                    color: energyAccent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            CampusTaskBoard(
              run: run,
              showDailyCards: false,
              disarmToken: _scrollDisarmToken,
              onTask: _startTaskCard,
              costLabelForAction: (id) => _listEnergyLabel(context, id),
              onRefresh: () => _shopAction('roguelikeTaskBoardRefresh', ''),
              onCashOut: _cashOutHit,
              onUnlock: (itemId) => _shopAction('roguelikeTaskUnlock', itemId),
              beforeCards: specials.isEmpty
                  ? Padding(
                      key: const ValueKey('campus-weekly-special-section'),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Divider(
                              color: borderDefault,
                              thickness: 1,
                              height: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              context.choose(
                                  'No special events this week', '本周暂无特殊事件'),
                              style: const TextStyle(
                                color: softInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(
                              color: borderDefault,
                              thickness: 1,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Panel(
                      key: const ValueKey('campus-weekly-special-section'),
                      color: panelInk,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(context.choose("This Week's Special", '本周特殊'),
                              style: campusHeading.copyWith(fontSize: 16)),
                          const SizedBox(height: 6),
                          for (final option in specials)
                            _actionCard(option, flat: true),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 9),
            ...() {
              final areas = <({
                String id,
                String label,
                IconData icon,
                Color color,
                List<_RoguelikeActionOption> options,
              })>[
                (
                  id: 'meal',
                  label: 'Food / Rest',
                  icon: Icons.ramen_dining_outlined,
                  color: energyAccent,
                  options: const [],
                ),
                (
                  id: 'research-academic',
                  label: 'Study / Research',
                  icon: CampusStatMark.academic.icon,
                  color: sky,
                  options: [
                    ...projectOptions('class'),
                    base.firstWhere((option) => option.actionId == 'class'),
                    ...research,
                  ],
                ),
                (
                  id: 'social-friends',
                  label: 'Social / Friends',
                  icon: CampusStatMark.social.icon,
                  color: alert,
                  options: socialFriendsOptions,
                ),
                (
                  id: 'clubs',
                  label: 'Clubs',
                  icon: Icons.groups_2_outlined,
                  color: actionClubAccent,
                  options: clubOptions,
                ),
                (
                  id: 'around-campus',
                  label: 'Campus / Outings',
                  icon: Icons.park_outlined,
                  color: const Color(0xffc96a2b),
                  options: aroundCampusOptions,
                ),
                (
                  id: 'work',
                  label: 'Work',
                  icon: CampusStatMark.money.icon,
                  color: moneyAccent,
                  options: [
                    ...projectOptions('work'),
                    base.firstWhere((option) => option.actionId == 'work'),
                  ],
                ),
              ];
              final activeArea = areas.firstWhere(
                (a) => a.id == _selectedActivityArea,
                orElse: () => areas.first,
              );
              final hotStreak = run.counters.hotStreakActions;
              final wellRested = run.counters.wellRestedActions;
              return <Widget>[
                if (run.energy < 30 && activeArea.id != 'meal')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const ValueKey('activity-low-energy-jump'),
                        onPressed: () {
                          CampusAudio.feedbackForTabSwitch();
                          _updateDashboard(() {
                            _selectedActivityArea = 'meal';
                            _armedOptionKey = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: energyAccent,
                          side: BorderSide(
                              color: energyAccent.withValues(alpha: .65),
                              width: 1.3),
                          backgroundColor:
                              Color.lerp(panelInk, energyAccent, .14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: const Text(
                          'Low Energy · Food / Rest',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (hotStreak >= 1 || wellRested > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('streak-$hotStreak-$wellRested'),
                        duration: const Duration(milliseconds: 220),
                        tween: Tween(begin: 0.92, end: 1.0),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Wrap(
                          key: const ValueKey('campus-streak-spark-pill'),
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (hotStreak >= 1)
                              _CampusBuffChip(
                                icon: Icons.local_fire_department_rounded,
                                label: context.choose(
                                  'Hot Streak ×$hotStreak',
                                  '火热手感 ×$hotStreak',
                                ),
                                color: flameComboAccent,
                              ),
                            if (wellRested > 0)
                              _CampusBuffChip(
                                icon: Icons.auto_awesome_rounded,
                                label: context.choose(
                                  'Spark +$_earlyRestSparkPercent%',
                                  '火花 +$_earlyRestSparkPercent%',
                                ),
                                color: sparkAccent,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(
                    key: const ValueKey('campus-activity-area-bar'),
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final area in areas)
                        Builder(builder: (context) {
                          final selected = area.id == activeArea.id;
                          final hasHighlight = area.options
                              .any((o) => o.eventId != null || o.forceDialogue);
                          final backpackMatch =
                              _areaHasUsefulBackpackItem(area.id);
                          final pillFill = selected
                              ? Color.lerp(panelInk, area.color, .18)!
                              : panelInk;
                          return _SyncGlowPulse(
                            active: backpackMatch,
                            color: seafoam,
                            borderRadius: 10,
                            fillColor: pillFill,
                            child: Material(
                              color:
                                  backpackMatch ? Colors.transparent : pillFill,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: selected
                                      ? area.color
                                      : backpackMatch
                                          ? seafoam.withValues(alpha: .65)
                                          : cardLine,
                                  width: selected || backpackMatch ? 1.4 : 1.0,
                                ),
                              ),
                              child: InkWell(
                                key: ValueKey('activity-area-tab-${area.id}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  _updateDashboard(() {
                                    _selectedActivityArea = area.id;
                                    _armedOptionKey = null;
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 7),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        area.icon,
                                        size: 15,
                                        color: selected ? area.color : softInk,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          area.label,
                                          style: TextStyle(
                                            color:
                                                selected ? area.color : gameInk,
                                            fontSize: 12,
                                            fontWeight: selected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (hasHighlight && !selected) ...[
                                        const SizedBox(width: 5),
                                        Container(
                                          key: ValueKey(
                                              'activity-area-dot-${area.id}'),
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: area.color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                if (activeArea.id == 'meal')
                  _recoveryPanel(base.firstWhere((o) => o.actionId == 'rest'))
                else
                  Container(
                    key: ValueKey('campus-action-group-${activeArea.id}'),
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                    decoration: BoxDecoration(
                      color: panelInk,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cardLine),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (activeArea.options.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              context.choose(
                                  'No activities in this area this week',
                                  '本周该区域暂无活动'),
                              style: const TextStyle(color: softInk),
                            ),
                          )
                        else
                          for (final option in activeArea.options)
                            _actionCard(option, flat: true),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                _campusPeopleInvitePanel(context),
              ];
            }(),
          ],
        ],
      ),
    );
  }

  Widget _actionCard(_RoguelikeActionOption option, {bool flat = false}) {
    final event = campusExtraEventsById[option.eventId];
    final outing = campusOutingChoice(option.sceneSource);
    final mealPrice = _mealPrice(option.actionId, option.sceneSource);
    final recoveryHint = mealPrice > 0 &&
        run.money >= mealPrice &&
        run.energy <= CampusRoguelikeEngine.mealRecoveryHintThreshold;
    final resolvedScene = mealPrice == 0 && option.actionId != 'rest'
        ? _resolveOptionScene(option)
        : null;
    final approved = resolvedScene == null
        ? null
        : approvedCampusEventsById[resolvedScene.sceneId];
    final hasApprovedChoices = approved != null &&
        resolvedScene!.choices
            .any((choice) => choiceMeetsStatRequirements(run, choice));
    final approvedBody = approved?.bodyFor(run);
    final interceptedBySpecialScene = resolvedScene != null &&
        approved == null &&
        event == null &&
        outing == null &&
        !resolvedScene.sceneId.startsWith('regular:');
    final fallbackSceneLine = resolvedScene == null
        ? null
        : context.choose(
            resolvedScene.linesEn.firstOrNull ?? '',
            resolvedScene.linesZh.firstOrNull ?? '',
          );
    final cardStats = _actionPreviewStats(
      context,
      option.actionId,
      sceneSource: option.sceneSource,
      resolvedScene: resolvedScene,
      hideMealRecoveryEnergy: recoveryHint,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: flat ? 0 : 7),
      child: _WeeklyActionCard(
        option: option,
        flat: flat,
        tag: _activityTagForOption(option),
        eventPreviewTitle: option.forceDialogue
            ? null
            : hasApprovedChoices
                ? context.choose(approved.title.$1, approved.title.$2)
                : interceptedBySpecialScene
                    ? context.choose('Special story event', '特殊剧情事件')
                    : null,
        eventPreviewDetail: option.forceDialogue
            ? null
            : hasApprovedChoices && approvedBody != null
                ? context.choose(approvedBody.$1, approvedBody.$2)
                : (interceptedBySpecialScene &&
                        fallbackSceneLine != null &&
                        fallbackSceneLine.isNotEmpty)
                    ? fallbackSceneLine
                    : null,
        mealRecoveryHint: recoveryHint,
        canForceFinish: option.actionId != 'rest' &&
            mealPrice == 0 &&
            run.energy > 0 &&
            run.energy <
                CampusRoguelikeEngine.actionEnergyCost(run, option.actionId),
        stats: cardStats,
        deadlineLabel: event == null
            ? null
            : context.choose(
                event.deadlineLabelEn(run),
                event.deadlineLabelZh(run),
              ),
        enabled: !_busy && !_weekendPromptScheduled && run.money >= mealPrice,
        armed: _armedOptionKey == _optionKey(option),
        onTap: () => _armOrEnter(
          option,
          () => option.sceneSource == 'dateMeet' && option.eventId == null
              ? _pickCrushInviteTarget(option)
              : _startAction(option),
        ),
      ),
    );
  }
}
