part of 'campus_dialogue_overlay.dart';

class _DialogueChoiceButton extends StatelessWidget {
  const _DialogueChoiceButton({
    required this.scene,
    required this.choice,
    required this.run,
    this.preview,
    required this.chance,
    required this.onPressed,
    this.unlockPulse = 0,
  });

  final DialogueScene scene;
  final DialogueChoice choice;
  final CampusRun run;
  final CampusChoicePreview? preview;
  final double? chance;
  final VoidCallback? onPressed;
  final int unlockPulse;

  String _statName(BuildContext context, String stat) => switch (stat) {
        'money' => 'Funds',
        'affinity' => 'Affinity',
        _ => CampusStatMark.forKey(stat)?.en ?? stat,
      };

  Widget _withDailyDrop(BuildContext context, Widget title) {
    final source = campusDailyItemSources[choice.choiceId];
    final drop = campusItemsById[source?.itemId];
    if (drop == null) return title;
    final available = campusCanClaimDailyDrop(run, drop.id);
    final badgeColor = available ? seafoam : softInk;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: title),
        const SizedBox(width: 8),
        Container(
          key: ValueKey('daily-drop-${choice.choiceId}'),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: available ? .12 : .08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: badgeColor.withValues(alpha: available ? .42 : .24),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                available
                    ? Icons.card_giftcard_rounded
                    : Icons.check_circle_outline_rounded,
                size: 12,
                color: badgeColor,
              ),
              const SizedBox(width: 4),
              Text(
                available
                    ? context.choose('+1 ${drop.nameEn}', '+1 ${drop.nameZh}')
                    : context.choose('Collected', '本周已领'),
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final river = choice.choiceId.startsWith('if_stage3_enter:');
    final statChecks = choiceStatChecks(run, choice);
    final unmetChecks = statChecks.where((check) => !check.met).toList();
    final statLocked = unmetChecks.isNotEmpty;
    final riskColor = _riskStatColor(choice.riskStat);
    final statLabel = _statName(context, choice.riskStat ?? '');
    final label = context.choose(choice.labelEn, choice.labelZh);
    final itemId = choice.requiredItemId;

    CampusStatDeltaItem iconDelta(
      String stat,
      int value, {
      bool drainsEnergy = false,
    }) {
      final amount = stat == 'money'
          ? (value > 0 ? '+¥$value' : '−¥${value.abs()}')
          : (value > 0 ? '+$value' : '−${value.abs()}');
      return (
        label: 'ICON:$stat:$amount',
        color: stat == 'energy' && value < 0 && drainsEnergy
            ? const Color(0xffd94b2b)
            : campusStatInk(stat),
        isBolt: false,
      );
    }

    final effectivePreview =
        preview ?? CampusStatPreviewEngine.previewChoice(run, scene, choice);
    final extraTextItems = <CampusStatDeltaItem>[
      for (final note in effectivePreview.extraNotes)
        (
          label: context.choose(note.$1, note.$2),
          color: softInk,
          isBolt: false,
        ),
    ];

    List<CampusStatDeltaItem> buildOrdered(
      Map<String, int> totals, {
      bool drainsEnergy = false,
    }) =>
        [
          for (final stat in campusStatDisplayOrder)
            if ((totals[stat] ?? 0) != 0)
              iconDelta(stat, totals[stat]!, drainsEnergy: drainsEnergy),
        ];

    final guaranteedItems = [
      ...buildOrdered(
        effectivePreview.guaranteed,
        drainsEnergy: effectivePreview.drainsEnergy,
      ),
      ...extraTextItems,
    ];
    final probabilisticItems = choice.isRisky
        ? buildOrdered(effectivePreview.onSuccess)
        : const <CampusStatDeltaItem>[];

    final choiceAccent = statLocked
        ? softInk
        : river
            ? const Color(0xff825aab)
            : choice.isRisky
                ? riskColor
                : const Color(0xff39845c);

    final Widget? trailingBadge = statLocked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, check) in unmetChecks.indexed) ...[
                if (i > 0) const SizedBox(height: 4),
                Container(
                  key: ValueKey(
                      'campus-choice-req-${choice.choiceId}-${check.stat}'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: panelInk,
                    border: Border.all(color: softInk.withValues(alpha: .42)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: softInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_statName(context, check.stat)} ${check.current}/${check.required}',
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          )
        : choice.isRisky
            ? _RiskChancePill(
                key: ValueKey('dialogue-risk-hint-${choice.choiceId}'),
                statLabel: statLabel,
                color: riskColor,
                chance: chance!,
              )
            : null;

    final hasMeta = guaranteedItems.isNotEmpty ||
        probabilisticItems.isNotEmpty ||
        itemId != null;

    final card = CampusOptionCard(
      key: ValueKey(choice.choiceId),
      accentColor: choiceAccent,
      locked: statLocked,
      onTap: statLocked ? null : onPressed,
      title: _withDailyDrop(
        context,
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: statLocked ? gameInk.withValues(alpha: .76) : gameInk,
            height: 1.32,
          ),
        ),
      ),
      meta: !hasMeta
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (guaranteedItems.isNotEmpty || probabilisticItems.isNotEmpty)
                  CampusStatDeltaRow(
                    key: guaranteedItems.isNotEmpty
                        ? ValueKey('campus-choice-cost-${choice.choiceId}')
                        : null,
                    guaranteed: guaranteedItems,
                    probabilistic: probabilisticItems,
                    muted: statLocked,
                    fontSize: 12,
                  ),
                if (itemId != null) ...[
                  if (guaranteedItems.isNotEmpty ||
                      probabilisticItems.isNotEmpty)
                    const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: panelLift,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${context.choose('Item', '物品')} · '
                      '${context.isChinese ? campusItemsById[itemId]?.nameZh ?? itemId : campusItemsById[itemId]?.nameEn ?? itemId}',
                      key: ValueKey('campus-choice-item-${choice.choiceId}'),
                      style: const TextStyle(
                        color: seafoam,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
      trailing: trailingBadge,
    );
    final accent = statChecks.isEmpty
        ? choiceAccent
        : campusStatInk(statChecks.first.stat);
    return unlockPulse <= 0 || MediaQuery.disableAnimationsOf(context)
        ? card
        : _UnlockedChoiceReveal(
            key: ValueKey('dialogue-choice-unlock-${choice.choiceId}'),
            token: unlockPulse,
            color: accent,
            child: card,
          );
  }
}

class _UnlockedChoiceReveal extends StatelessWidget {
  const _UnlockedChoiceReveal({
    super.key,
    required this.token,
    required this.color,
    required this.child,
  });

  final int token;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(('unlock-choice', token)),
      duration: const Duration(milliseconds: 900),
      tween: Tween(begin: 0, end: 1),
      child: child,
      builder: (context, progress, button) {
        if (progress >= 1) return button!;
        // 0.00..0.36: locked gray wash + lock wiggle
        // 0.36..0.68: lock opens + 4-point stars pop + gray -> green wash
        // 0.68..1.00: green wash fades smoothly to normal paper-white card
        final opened = progress >= 0.36;
        final grayColor = Color.lerp(panelLift, softInk, .10)!;
        final greenColor = Color.lerp(academicMist, seafoam, .24)!;
        Color washColor;
        if (progress < 0.32) {
          washColor = grayColor.withValues(alpha: 0.42);
        } else if (progress < 0.52) {
          final t = Curves.easeOutCubic.transform((progress - 0.32) / 0.20);
          washColor = Color.lerp(
            grayColor.withValues(alpha: 0.42),
            greenColor.withValues(alpha: 0.50),
            t,
          )!;
        } else {
          final t = Curves.easeOutCubic.transform((progress - 0.52) / 0.48);
          washColor = greenColor.withValues(alpha: 0.50 * (1.0 - t));
        }

        final shakeAngle =
            !opened ? math.sin((progress / 0.36) * math.pi * 5) * 0.24 : 0.0;
        final lockScale = opened && progress < 0.52
            ? 1.0 + 0.22 * math.sin(((progress - 0.36) / 0.16) * math.pi)
            : 1.0;
        final lockOpacity = progress < 0.66
            ? 1.0
            : (1.0 - (progress - 0.66) / 0.34).clamp(0.0, 1.0);
        final starT = opened ? ((progress - 0.36) / 0.56).clamp(0.0, 1.0) : 0.0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            button!,
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: washColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: 10,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Center(
                    child: SizedBox(
                      key: const ValueKey('dialogue-unlock-burst'),
                      width: 28,
                      height: 28,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          if (starT > 0 && starT < 1)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _UnlockStarsPainter(
                                  progress: starT,
                                  accent: color,
                                ),
                              ),
                            ),
                          Opacity(
                            opacity: lockOpacity,
                            child: Transform.rotate(
                              angle: shakeAngle,
                              child: Transform.scale(
                                scale: lockScale,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: opened ? academicMist : panelInk,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: (opened ? seafoam : softInk)
                                          .withValues(alpha: .55),
                                    ),
                                  ),
                                  child: Icon(
                                    opened
                                        ? Icons.lock_open_rounded
                                        : Icons.lock_rounded,
                                    size: 13.5,
                                    color: opened ? seafoam : softInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
  }
}

Color _riskStatColor(String? stat) => campusStatInk(stat ?? '');

class _RiskChancePill extends StatelessWidget {
  const _RiskChancePill(
      {super.key,
      required this.statLabel,
      required this.color,
      required this.chance});
  final String statLabel;
  final Color color;
  final double chance;

  @override
  Widget build(BuildContext context) {
    final percent = '${(chance * 100).round()}%';
    return Semantics(
      label: context.choose(
          '$statLabel success chance $percent', '$statLabel胜率 $percent'),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 4, 7, 4),
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: .08), panelInk),
          border: Border.all(color: color.withValues(alpha: .42)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.casino_outlined, size: 13, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '$statLabel · $percent',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: color, fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsefulSupplyGlow extends StatelessWidget {
  const _UsefulSupplyGlow({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return Container(
      key: const ValueKey('useful-supply-glow'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: seafoam.withValues(alpha: .62),
          width: 1.15,
        ),
      ),
      child: child,
    );
  }
}
