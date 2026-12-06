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
        title: Text(context.choose('Sparks & combos', '火花与连击')),
        content: SingleChildScrollView(
          child: Text(context.choose(
            'A spark has a $chance% chance to trigger when an action ends. If it triggers, action gains are ×$multiplier and eligible activities guarantee one item drop. It does not spawn a new event.\n\n'
                'Combo $combo/3: complete a task card without getting distracted or failing the choice to add one stack. Each stack gives the next task card +1 reward and adds 6 percentage points to your spark chance. A failed choice, distraction, or a new week resets it.\n\n'
                'Spark multiplier: below 25% ×1.5; 25%–39% ×1.8; 40%–54% ×2.2; 55% or more ×2.6. Equipment, achievements and drinks can raise it to ×3.0. Base chance is 12%; each eligible action without a spark adds 8 percentage points until one triggers. Ending the week early with at least 30 energy adds 15 points for the next two actions.',
            '行动结算时有 $chance% 的概率触发火花。触发后，本次行动收益 ×$multiplier，有掉落的行动还会保底给一件道具。不额外刷事件。\n\n'
                '连击 $combo/3：完成任务卡且没有走神、选项没有失败，就叠一层。每层让下张任务卡奖励 +1，火花概率 +6 个百分点。走神、选项失败或进入新的一周都会清零。\n\n'
                '火花倍率：低于 25% 时 ×1.5，达到 25% 时 ×1.8、40% 时 ×2.2、55% 时 ×2.6。叠加装备、成就和饮品后最高 ×3.0。基础概率是 12%；每次符合条件的行动没有触发火花，下次加 8 个百分点，触发后清零。至少还剩 30 精力时提早休整，下周前两次行动各加 15 个百分点。',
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
                        icon: Icons.local_fire_department_outlined,
                        label: context.choose('Combo $completionBonus/3',
                            '连击 $completionBonus/3'),
                        color: alert,
                      ),
                      const SizedBox(height: 4),
                      _ActivityMetric(
                        key: const ValueKey('campus-inspiration-rate'),
                        icon: Icons.auto_awesome_outlined,
                        label: context.choose('Spark chance $inspiration%',
                            '火花概率 $inspiration%'),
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
              costLabel: widget.costLabelForAction?.call(card.actionId) ?? '',
              onTap: _busy ? null : () => widget.onTask(card),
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
  });

  final String costLabel;

  final CampusTaskCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final template = CampusTaskBoardEngine.templateFor(card);
    final tag = campusActivityTagFor(actionId: card.actionId);
    final actionColor = _actionColor(card.actionId);
    return Material(
      key: ValueKey('campus-task-card-${card.id}'),
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 9, 9),
              child: Row(
                children: [
                  Icon(_actionIcon(card.actionId),
                      color: actionColor, size: 20),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.choose(template.titleEn, template.titleZh),
                            style: campusAction),
                        Text(
                          tag.label(context.isChinese),
                          key: ValueKey('campus-task-tag-${card.id}'),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (costLabel.isNotEmpty)
                          Text(
                            costLabel,
                            key: ValueKey('campus-task-cost-${card.id}'),
                            style: const TextStyle(
                              color: energyAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, color: actionColor),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 5,
              bottom: 5,
              width: 4,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ValueKey('campus-task-stripe-${card.actionId}'),
                  decoration: BoxDecoration(
                    color: actionColor,
                    borderRadius: BorderRadius.circular(4),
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
            Text(costLabel,
                style: const TextStyle(
                    color: energyAccent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800)),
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
      'research' => sky,
      'social' || 'meal' => alert,
      'life' => const Color(0xff9b762f),
      'work' => const Color(0xff825aab),
      _ => seafoam,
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
