import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_task_card.dart';
import '../../domain/models/campus_activity.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';

class CampusTaskBoard extends StatefulWidget {
  const CampusTaskBoard({
    super.key,
    required this.run,
    required this.onTask,
    required this.onRefresh,
    required this.onUnlock,
    this.costLabelForAction,
    this.beforeCards = const SizedBox.shrink(),
  });

  final CampusRun run;
  final Widget beforeCards;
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

  void _armOrStartTask(CampusTaskCard card) {
    if (_busy) return;
    if (_armedTaskId != card.id) {
      setState(() => _armedTaskId = card.id);
      return;
    }
    setState(() => _armedTaskId = null);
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

  void _showSparkHelp(int combo, int chance, String multiplier) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.choose('Spark', '火花')),
        content: SingleChildScrollView(
          child: Text(context.choose(
            'Threshold: with Energy ≥ 25, study / research / social / life / work have a $chance% spark chance (meals / rest excluded)\n\n'
                'Effect: ×$multiplier gains (base ×1.5, cap ×2.0 with gear / achievements) + 1 guaranteed drop on eligible actions\n\n'
                'Chance: 15% base + 5% per recent task completed (up to +15%) + 15% well rested + 10% per miss until triggered',
            '门槛：精力 ≥ 25 时，学习 / 科研 / 社交 / 生活 / 打工有 $chance% 概率触发（用餐 / 休整不触发）\n\n'
                '效果：本次收益 ×$multiplier（基础 ×1.5，叠加道具 / 成就最高 ×2.0），可掉落行动保底给 1 件道具\n\n'
                '概率：基础 15% + 连续完成任务每次 +5%（最高 +15%）+ 早休 +15% + 未触发每次 +10% 保底',
          )),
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

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final sparkChance = CampusTaskBoardEngine.inspirationChance(run);
    final inspiration = (sparkChance * 100).round();
    final multiplier = CampusTaskBoardEngine.sparkMultiplierLabel(
        CampusTaskBoardEngine.totalSparkMultiplier(run, sparkChance));
    final completionBonus = run.flowCombo.clamp(0, 3);
    final refreshPrice = CampusTaskBoardEngine.refreshPrice(run);
    final locked = run.lockedTaskCard;
    return Column(
      key: const ValueKey('campus-task-board'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                key: const ValueKey('campus-task-spark-help'),
                borderRadius: BorderRadius.circular(8),
                onTap: () =>
                    _showSparkHelp(completionBonus, inspiration, multiplier),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Column(
                    key: const ValueKey('campus-task-dynamics'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ActivityMetric(
                        key: const ValueKey('campus-inspiration-rate'),
                        icon: Icons.auto_awesome_rounded,
                        label: context.choose(
                            'Spark $inspiration% · ×$multiplier',
                            '火花 $inspiration% · ×$multiplier'),
                        color: moneyAccent,
                      ),
                    ],
                  ),
                ),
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
        widget.beforeCards,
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

class _ActivityMetric extends StatelessWidget {
  const _ActivityMetric({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label,
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ),
        ],
      );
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
    final actionColor = _actionColor(card.actionId);
    final textInk = _actionInk(card.actionId);
    return Material(
      key: ValueKey('campus-task-card-${card.id}'),
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color.lerp(panelInk, actionColor, armed ? .18 : .11)!,
                    Color.lerp(panelInk, actionColor, armed ? .06 : .035)!,
                    panelInk.withValues(alpha: 0),
                  ],
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
                child: Row(
                  children: [
                    Icon(_actionIcon(card.actionId),
                        color: textInk, size: 20),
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
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: actionColor.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: actionColor.withValues(alpha: .55)),
                        ),
                        child: Text(
                          context.choose('Enter', '进入'),
                          style: TextStyle(
                            color: textInk,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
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
              width: 3.5,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ValueKey('campus-task-stripe-${card.actionId}'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        actionColor,
                        Color.lerp(actionColor, panelInk, .48)!,
                      ],
                    ),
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

class _LockedTaskCard extends StatelessWidget {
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
  final ValueChanged<String> onUnlock;

  @override
  Widget build(BuildContext context) {
    final template = CampusTaskBoardEngine.templateFor(card);
    final tag = campusActivityTagFor(actionId: card.actionId);
    final itemId = CampusTaskBoardEngine.unlockItemId(run, card);
    final item = campusItemsById[itemId];
    final accent = campusItemRarityAccent(card.rarity);
    final isRare = card.rarity == CampusItemRarity.rare;
    return Container(
      key: ValueKey('campus-locked-task-${card.id}'),
      decoration: BoxDecoration(
        color: campusItemRarityMist(card.rarity).withValues(alpha: .38),
        border: Border(
            left: BorderSide(color: _actionColor(card.actionId), width: 4)),
      ),
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CampusItemRarityBadge(
                rarity: card.rarity,
                isChinese: context.isChinese,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  context.choose(template.titleEn, template.titleZh),
                  style: campusAction.copyWith(color: accent),
                ),
              ),
              Icon(
                card.unlocked
                    ? Icons.lock_open_rounded
                    : isRare
                        ? Icons.auto_awesome_rounded
                        : Icons.lock_outline_rounded,
                color: accent,
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            context.choose(template.detailEn, template.detailZh),
            style: const TextStyle(color: softInk, height: 1.3),
          ),
          Text(
            tag.label(context.isChinese),
            style: const TextStyle(
              color: softInk,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (costLabel.isNotEmpty)
            _CostLabelView(label: costLabel),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: ValueKey('campus-locked-task-action-${card.id}'),
              onPressed: busy
                  ? null
                  : card.unlocked
                      ? onTask
                      : itemId == null
                          ? null
                          : () => onUnlock(itemId),
              icon: Icon(
                card.unlocked
                    ? _actionIcon(card.actionId)
                    : Icons.lock_open_rounded,
              ),
              label: Text(
                card.unlocked
                    ? context.choose('Start task', '开始任务')
                    : item == null
                        ? context.choose(
                            isRare ? 'Need 1 rare item' : 'Need 1 common item',
                            isRare ? '需要 1 件稀有道具' : '需要 1 件普通消耗品',
                          )
                        : context.choose(
                            isRare
                                ? 'Unlock with ${item.nameEn}'
                                : 'Use ${item.nameEn} to unlock',
                            isRare
                                ? '持有${item.nameZh}解锁'
                                : '消耗${item.nameZh}解锁',
                          ),
              ),
              style: FilledButton.styleFrom(backgroundColor: accent),
            ),
          ),
        ],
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
