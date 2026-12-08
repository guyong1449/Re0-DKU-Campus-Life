part of 'campus_dialogue_overlay.dart';

class _DialogueOutcome extends StatelessWidget {
  const _DialogueOutcome({
    super.key,
    required this.message,
    required this.settlement,
    required this.contact,
    required this.contactRun,
    this.outline,
    required this.appearance,
    required this.onContinue,
  });

  final String message;
  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun contactRun;
  final Color? outline;
  DialogueRiskOutcome? get outcome => settlement.risk?.outcome;
  final CampusAppearance appearance;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final motion = reduced
        ? Duration.zero
        : switch (outcome) {
            DialogueRiskOutcome.success => const Duration(milliseconds: 420),
            DialogueRiskOutcome.nearMiss => const Duration(milliseconds: 680),
            DialogueRiskOutcome.miss => const Duration(milliseconds: 500),
            null => const Duration(milliseconds: 280),
          };
    final card = TweenAnimationBuilder<double>(
      key: const ValueKey('dialogue-feedback-card'),
      duration: motion,
      curve: Curves.linear,
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      builder: (context, progress, child) {
        final visual = _outcomeCardVisual(outcome, progress);
        return Opacity(
          opacity: visual.opacity,
          child: Transform.translate(
            offset: Offset(visual.dx, visual.dy),
            child: Transform.scale(
              scale: visual.scale,
              child: Container(
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 6),
                decoration: BoxDecoration(
                  color: panelInk,
                  border: Border.all(color: outline ?? cardLine),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Semantics(
        liveRegion: true,
        child: Builder(builder: (context) {
          final body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder<double>(
                duration: motion,
                curve: Curves.easeOutCubic,
                tween: Tween(begin: reduced ? 1 : 0, end: 1),
                builder: (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    key: const ValueKey('dialogue-outcome-state-slide'),
                    offset: Offset(-24 * (1 - progress), 0),
                    child: child,
                  ),
                ),
                child: _OutcomeStateBar(outcome: outcome),
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                key: const ValueKey('dialogue-player-smile-motion'),
                duration: reduced ? Duration.zero : campusDialogueFaceDuration,
                tween: Tween(begin: reduced ? 1 : 0, end: 1),
                builder: (context, phase, _) {
                  final glide = Curves.easeOutCubic.transform(phase);
                  final face = settlement.expression;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 6, 10),
                              child: Text(
                                message,
                                key: const ValueKey('dialogue-feedback'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: eventInk,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional.bottomCenter,
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(top: 2, bottom: 2),
                                child: IgnorePointer(
                                  child: CampusSettlementSprite(
                                    key: const ValueKey(
                                        'dialogue-settlement-sprite'),
                                    appearance: appearance,
                                    expression: face,
                                    size: const Size(48, 52),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Opacity(
                        opacity: glide,
                        child: Transform.translate(
                          key: const ValueKey('dialogue-player-reaction-slide'),
                          offset: Offset(28 * (1 - glide) - 8, 0),
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.bottomCenter,
                            children: [
                              if (!_isFailureMood(outcome, face))
                                Positioned(
                                  left: -8,
                                  right: -6,
                                  top: -10,
                                  bottom: 4,
                                  child: ClipRect(
                                    child: CampusSettlementMoodLayer(
                                      key: const ValueKey(
                                          'dialogue-portrait-stars'),
                                      miss: false,
                                      look: appearance.look,
                                      seed: appearance.look.index * 37 +
                                          face.index * 13,
                                    ),
                                  ),
                                ),
                              _AnimatedOutcomePortrait(
                                key: const ValueKey('dialogue-player-reaction'),
                                size: 126,
                                appearance: appearance,
                                expression: face,
                                outcome: outcome,
                              ),
                              if (_isFailureMood(outcome, face))
                                Positioned.fill(
                                  child: CampusSettlementMoodLayer(
                                    key: const ValueKey('dialogue-miss-mood'),
                                    miss: true,
                                    look: appearance.look,
                                    seed: appearance.look.index * 37 +
                                        face.index * 13,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              _SettlementDetails(
                  settlement: settlement, contact: contact, run: contactRun),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.zero,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: const ValueKey('dialogue-continue'),
                      onPressed: onContinue,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('Continue'),
                    ),
                  ),
                ),
              ),
            ],
          );
          return Scrollable.maybeOf(context) == null
              ? SingleChildScrollView(child: body)
              : body;
        }),
      ),
    );
    return card;
  }
}

bool _isFailureMood(DialogueRiskOutcome? outcome, CampusExpression face) {
  if (outcome == DialogueRiskOutcome.miss ||
      outcome == DialogueRiskOutcome.nearMiss) {
    return true;
  }
  return switch (face) {
    CampusExpression.sad ||
    CampusExpression.sadTalk ||
    CampusExpression.angry ||
    CampusExpression.angryTalk ||
    CampusExpression.flustered ||
    CampusExpression.flusteredLaugh ||
    CampusExpression.flusteredSmile ||
    CampusExpression.flusteredTalk ||
    CampusExpression.scared ||
    CampusExpression.scaredLaugh ||
    CampusExpression.scaredSmile ||
    CampusExpression.scaredTalk ||
    CampusExpression.sweat ||
    CampusExpression.sweatLaugh ||
    CampusExpression.sweatSmile ||
    CampusExpression.sweatTalk ||
    CampusExpression.furious ||
    CampusExpression.furiousTalk ||
    CampusExpression.furiousLaugh ||
    CampusExpression.furiousLaughClosed ||
    CampusExpression.furiousSmile ||
    CampusExpression.furiousSmileClosed ||
    CampusExpression.furiousPoliteLaugh ||
    CampusExpression.furiousPoliteSmile ||
    CampusExpression.embarrassedLaughClosed ||
    CampusExpression.embarrassedSmileClosed =>
      true,
    _ => false,
  };
}

class _SettlementDetails extends StatelessWidget {
  const _SettlementDetails(
      {required this.settlement, required this.contact, required this.run});

  final CampusDialogueSettlement settlement;
  final CampusEventContact? contact;
  final CampusRun run;

  static const _statOrder = ['academic', 'tech', 'social', 'money', 'energy'];

  Map<String, int> _mergedActionChanges() {
    final totals = <String, int>{};
    void addAll(Map<String, int> source) {
      for (final entry in source.entries) {
        if (entry.value == 0) continue;
        totals.update(entry.key, (v) => v + entry.value,
            ifAbsent: () => entry.value);
      }
    }

    addAll(settlement.actionChanges);
    addAll(settlement.choiceChanges);
    if (settlement.choiceRecovery > 0) {
      totals.update('energy', (v) => v + settlement.choiceRecovery,
          ifAbsent: () => settlement.choiceRecovery);
    }
    final ordered = <String, int>{};
    for (final stat in _statOrder) {
      final v = totals.remove(stat);
      if (v != null && v != 0 && !settlement.sparkGains.containsKey(stat)) {
        ordered[stat] = v;
      }
    }
    for (final entry in totals.entries) {
      if (entry.value != 0 && !settlement.sparkGains.containsKey(entry.key)) {
        ordered[entry.key] = entry.value;
      }
    }
    return ordered;
  }

  int? _statBefore(String stat, int delta) {
    final after = switch (stat) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'money' => run.money,
      'energy' => run.energy,
      _ => null,
    };
    if (after == null) return null;
    final weekDelta = settlement.weekChanges[stat] ?? 0;
    return after - weekDelta - delta;
  }

  @override
  Widget build(BuildContext context) {
    final mergedChanges = _mergedActionChanges();
    final hasContactAffinity = contact != null &&
        settlement.affinityChange != 0 &&
        !settlement.choiceChanges.containsKey('affinity') &&
        !settlement.actionChanges.containsKey('affinity');
    final hasAnyDelta = mergedChanges.isNotEmpty ||
        hasContactAffinity ||
        settlement.spark != null ||
        settlement.sparkGains.isNotEmpty;
    return Column(
      key: const ValueKey('campus-action-delta'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAnyDelta)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10),
            child: Wrap(
              key: const ValueKey('dialogue-outcome-deltas'),
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (settlement.spark case final spark?)
                  _SparkBurstBadge(
                    key: const ValueKey('campus-inspired-result'),
                    label: context.choose('Spark ×$spark', '火花 ×$spark'),
                    accent: sparkAccent,
                    onTap: settlement.sparkBreakdown == null
                        ? null
                        : () => _showSparkBreakdown(
                              context, settlement.sparkBreakdown!),
                  ),
                if (settlement.spark != null &&
                    settlement.sparkGains.isNotEmpty)
                  for (final entry in settlement.sparkGains.entries)
                    Builder(builder: (_) {
                      final before = _statBefore(entry.key, entry.value.$2);
                      final text = before != null
                          ? (entry.key == 'money'
                              ? '¥$before + ${entry.value.$2}'
                              : '$before + ${entry.value.$2}')
                          : '+${entry.value.$2}';
                      return _OutcomeDeltaPill(
                        key: ValueKey('dialogue-delta-${entry.key}'),
                        label:
                            '${_sparkStat(context, entry.key)} +${entry.value.$2}',
                        displayText: text,
                        stat: entry.key,
                        value: entry.value.$2,
                      );
                    }),
                for (final (i, entry) in mergedChanges.entries.indexed)
                  _StaggeredSettlementReveal(
                    delayMs: i * 55,
                    child: _OutcomeDeltaPill(
                      key: ValueKey('dialogue-delta-${entry.key}'),
                      label: _OutcomeDeltaPills.statLabel(
                          context, entry.key, entry.value),
                      stat: entry.key,
                      value: entry.value,
                      beforeValue: _statBefore(entry.key, entry.value),
                    ),
                  ),
                if (hasContactAffinity)
                  _StaggeredSettlementReveal(
                    delayMs: mergedChanges.length * 55,
                    child: _SettlementTag(
                      key: const ValueKey('campus-event-affinity'),
                      fill: socialClayMist.withValues(alpha: .85),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            campusContactDisplayName(
                                contact!.name, context.isChinese),
                            style: const TextStyle(
                              color: eventInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(CampusStatMark.affinity.icon,
                              size: 13.5, color: CampusStatMark.affinity.color),
                          const SizedBox(width: 3),
                          Text(
                            '${settlement.affinityChange > 0 ? '+' : ''}${settlement.affinityChange}',
                            style: TextStyle(
                              color: CampusStatMark.affinity.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (settlement.weekChanges.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.choose('Week settlement', '本周结算'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                _OutcomeDeltaPills(
                  changes: settlement.weekChanges,
                  includeWrapperKey: false,
                ),
              ],
            ),
          ),
        if (!hasAnyDelta &&
            settlement.weekChanges.isEmpty &&
            settlement.drops.isEmpty)
          Text(context.choose('No stat change', '本次数值无变化')),
        if (settlement.weeklyClassBuff case final buff?)
          _StaggeredSettlementReveal(
            delayMs: 140,
            child: _SettlementTag(
              key: const ValueKey('weekly-class-settlement-buff'),
              margin: const EdgeInsets.only(bottom: 6),
              fill: academicMist.withValues(alpha: .85),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: seafoam.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up_rounded,
                            size: 12, color: seafoam),
                        const SizedBox(width: 3),
                        Text(
                          context.choose('Buff', '增益'),
                          style: const TextStyle(
                            color: seafoam,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      context.choose(buff.$1, buff.$2),
                      style: const TextStyle(
                        color: eventInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (settlement.wellRestedBuff)
          _StaggeredSettlementReveal(
            delayMs: 140,
            child: _SettlementTag(
              key: const ValueKey('well-rested-settlement-buff'),
              margin: const EdgeInsets.only(bottom: 6),
              fill: sparkMist.withValues(alpha: .92),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: sparkAccent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up_rounded,
                            size: 12, color: sparkAccent),
                        const SizedBox(width: 3),
                        Text(
                          context.choose('Buff', '增益'),
                          style: const TextStyle(
                            color: sparkAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.choose(
                            'Well Rested · Next ${CampusBalanceConfig.wellRestedActionCount} actions Spark +${(CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round()}%',
                            '精神饱满 · 下周前 ${CampusBalanceConfig.wellRestedActionCount} 次行动火花 +${(CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round()}%',
                          ),
                          style: const TextStyle(
                            color: eventInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.choose(
                            'Rested after at most ${CampusBalanceConfig.deepRestMaxActions} action(s)',
                            '本周行动不超过 ${CampusBalanceConfig.deepRestMaxActions} 次时早休触发',
                          ),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 10.5,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (settlement.drops.isNotEmpty)
          _StaggeredSettlementReveal(
            delayMs: settlement.weeklyClassBuff != null ? 210 : 140,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  context.choose('Obtained', '本次获得'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        Column(
          key: settlement.surprise
              ? const ValueKey('campus-surprise-drop')
              : null,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, (id, amount)) in settlement.drops.indexed)
              if (campusItemsById[id] case final item?)
                _StaggeredSettlementReveal(
                  delayMs: (settlement.weeklyClassBuff != null ? 260 : 180) +
                      index * 130,
                  child: _LootDropJuiceCard(
                    rarity: item.rarity,
                    surprise: settlement.surprise,
                    seed: index * 31 + id.hashCode,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => showCampusDroppedItemsDialog(
                          context, [(id, amount)],
                          contact: contact),
                      child: Container(
                        key: ValueKey('campus-event-drop-$id'),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            panelInk,
                            campusItemRarityAccent(item.rarity),
                            item.rarity == CampusItemRarity.common ? .09 : .15,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: campusItemRarityAccent(item.rarity)
                                .withValues(alpha: .72),
                            width: item.rarity == CampusItemRarity.common
                                ? 1.15
                                : 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            CampusProductIcon(item: item, size: 18),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.choose(item.nameEn, item.nameZh),
                                    style: const TextStyle(
                                      color: eventInk,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                  if (id == settlement.giftItemId &&
                                      contact != null)
                                    Text(
                                      context.choose(
                                        'Gift from ${campusContactDisplayName(contact!.name, false)}',
                                        '${campusContactDisplayName(contact!.name, true)}赠',
                                      ),
                                      style: const TextStyle(
                                        color: softInk,
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: campusItemRarityAccent(item.rarity)
                                    .withValues(alpha: .14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '+$amount',
                                style: TextStyle(
                                  color: campusItemRarityAccent(item.rarity),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}


Future<void> _showSparkBreakdown(
    BuildContext context, CampusSparkBreakdown breakdown) {
  String factor(double value) => CampusSparkEngine.sparkMultiplierLabel(value);
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-spark-breakdown-dialog'),
      scrollable: true,
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Text(
        dialog.choose('Spark breakdown', '火花倍率拆解'),
        style: campusHeading.copyWith(color: sparkAccent, fontSize: 17),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, source) in breakdown.sources.indexed)
            if (source.amount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(dialog.choose(source.en, source.zh))),
                    const SizedBox(width: 12),
                    Text(index == 0
                        ? '×${factor(source.amount)}'
                        : '+${factor(source.amount)}×'),
                  ],
                ),
              ),
          const Divider(color: cardLine),
          Row(
            children: [
              Expanded(child: Text(dialog.choose('Final multiplier', '最终倍率'))),
              const SizedBox(width: 12),
              Text(
                '×${factor(breakdown.totalMultiplier)}',
                key: const ValueKey('campus-spark-breakdown-total'),
                style: const TextStyle(
                  color: sparkAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(dialog.choose('Close', '关闭')),
        ),
      ],
    ),
  );
}
