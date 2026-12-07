import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_task_card.dart';
import '../../domain/models/campus_activity.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';
import 'campus_stat_value.dart';

Future<void> showCampusSparkHelp(BuildContext context, CampusRun run) {
  final chance = CampusTaskBoardEngine.inspirationChance(run);
  final chancePercent = (chance * 100).round();
  final recentTaskBonus = run.flowCombo.clamp(0, 5) *
      (CampusTaskBoardEngine.comboInspirationBonus * 100).round();
  final earlyRestActive = (run.roguelikeCounters['wellRestedActions'] ?? 0) > 0;
  final earlyRestBonus = earlyRestActive
      ? (CampusTaskBoardEngine.wellRestedInspirationBonus * 100).round()
      : 0;
  final missStreakBonus =
      (run.roguelikeCounters['sparkMissStreak'] ?? 0).clamp(0, 9) *
          (CampusTaskBoardEngine.sparkMissStreakBonus * 100).round();
  final gearAndDrinkBonus =
      ((CampusTaskBoardEngine.equipmentInspirationBonus(run) +
                  (run.roguelikeCounters['sparkIgnitionPercent'] ?? 0) / 100) *
              100)
          .round();
  final multiplier = CampusTaskBoardEngine.sparkMultiplierLabel(
    CampusTaskBoardEngine.totalSparkMultiplier(run, chance),
  );
  final belowThreshold =
      run.energy < CampusTaskBoardEngine.sparkMinEnergyThreshold &&
          (run.roguelikeCounters['sparkIgnitionPercent'] ?? 0) <= 0;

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
          const Icon(Icons.auto_awesome_rounded, size: 19, color: moneyAccent),
          const SizedBox(width: 7),
          Text(context.choose('Spark', '火花')),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.choose(
                'Spark applies to every study / research / social / life / work action when Energy ≥ 25. Meals / rest are excluded',
                '火花对所有学习 / 科研 / 社交 / 生活 / 打工行动生效（精力 < 25 额外 +10% 残血加成），连击可跨周保留，仅用餐 / 休整除外',
              ),
              key: const ValueKey('campus-spark-help-lead'),
              style: const TextStyle(
                color: gameInk,
                fontWeight: FontWeight.w800,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.choose(
                'Live chance $chancePercent% · Base 22% / combo +$recentTaskBonus% / early rest +$earlyRestBonus%${earlyRestActive ? ' active' : ''} / miss streak +$missStreakBonus% / gear / synergy +$gearAndDrinkBonus%${belowThreshold ? '' : ''}${run.energy < 25 ? ' · Low-energy +10%' : ''}',
                '当前概率 $chancePercent% · 基础 22% / 跨周连击 +$recentTaskBonus% / 早休 +$earlyRestBonus%${earlyRestActive ? ' 生效中' : ''} / 连续未触发 +$missStreakBonus% / 装备联动 +$gearAndDrinkBonus%${run.energy < 25 ? ' · 残血 +10%' : ''}',
              ),
              key: const ValueKey('campus-spark-help-chance'),
              style: const TextStyle(color: softInk, height: 1.45),
            ),
            const SizedBox(height: 10),
            Text(
              context.choose(
                'Current multiplier ×$multiplier · Boosted gains + 1 guaranteed drop on eligible actions',
                '当前倍率 ×$multiplier · 收益提升且符合掉落条件的行动保底 1 件道具',
              ),
              key: const ValueKey('campus-spark-help-effect'),
              style: const TextStyle(
                color: moneyAccent,
                fontWeight: FontWeight.w800,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(context.choose('Got it', '知道了')),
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

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final refreshPrice = CampusTaskBoardEngine.refreshPrice(run);
    final locked = run.lockedTaskCard;
    return Column(
      key: const ValueKey('campus-task-board'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showDailyCards) ...[
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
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
          ),
          const SizedBox(height: 8),
        ],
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
    final tag = campusActivityTagFor(actionId: card.actionId);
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
                              if (tag.source != CampusActivitySource.daily)
                                Text(
                                  tag.label(context.isChinese),
                                  key: ValueKey('campus-task-tag-${card.id}'),
                                  style: TextStyle(
                                    color: textInk.withValues(alpha: .88),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              if (costLabel.isNotEmpty) ...[
                                if (tag.source != CampusActivitySource.daily)
                                  const Text(' · ',
                                      style: TextStyle(
                                          color: softInk, fontSize: 11)),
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              context.choose('Tap to go', '再点进入'),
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
    CampusAudio.playShopBuy();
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
                  if (card.unlocked) ...[
                    Icon(
                      Icons.lock_open_rounded,
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: 5),
                  ] else if (isRare) ...[
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: 5),
                  ],
                  CampusItemRarityBadge(
                    rarity: card.rarity,
                    isChinese: context.isChinese,
                  ),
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

Color _actionColor(String actionId) => switch (actionId) {
      'research' => const Color(0xff3879ad),
      'social' => const Color(0xffc05e65),
      'meal' || 'rest' => const Color(0xffc38627),
      'life' => const Color(0xffd4832a),
      'work' => const Color(0xff825aab),
      _ => const Color(0xff39845c),
    };

Color _actionInk(String actionId) => switch (actionId) {
      'research' => const Color(0xff345775),
      'social' => const Color(0xff943d42),
      'meal' || 'rest' => const Color(0xff805410),
      'life' => const Color(0xff9c5a18),
      'work' => const Color(0xff614779),
      _ => const Color(0xff2d5e43),
    };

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
