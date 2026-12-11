import '../../domain/engine/campus_spark_engine.dart';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_task_card.dart';

import '../campus_dashboard_action_card.dart' show CampusEnterActionButton;
import '../campus_dashboard_nav_fx.dart' show CampusSyncGlowPulse;
import '../language.dart';
import '../theme.dart';

import 'campus_stat_value.dart';

part 'campus_flow_combo_badge.dart';
part 'campus_task_board_cards.dart';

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

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final refreshPrice = CampusTaskBoardEngine.refreshPrice(run);
    final pipeline = ItemModifierPipeline.forRun(run);
    final combo = run.flowCombo.clamp(0, CampusSparkAndTaskBalance.maxFlowCombo);
    final sparkEnergy = CampusSparkEngine.sparkEnergyRecoveryForRun(run, pipeline: pipeline);
    final sparkMoney = pipeline.sparkMoneyBonus;
    return Column(
      key: const ValueKey('campus-task-board'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showDailyCards) ...[
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CampusFlowComboBadge(
                      key: const ValueKey('campus-flow-combo-badge'),
                      combo: combo,
                    ),
                    if (sparkEnergy > 0 || sparkMoney > 0)
                      CampusTag(
                        key: const ValueKey('campus-spark-refund-badge'),
                        style: CampusTagStyle.fromColors(
                          ink: energyAccent,
                          mist: energyAccent,
                          fillAlpha: .12,
                          outlineAlpha: .35,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        radius: 999,
                        child: Tooltip(
                          message: context.choose('Rewards on ${CampusTerms.spark}', '触发 ${CampusTerms.spark} 时返还'),
                          child: Wrap(
                            spacing: 5,
                            runSpacing: 3,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Icon(CampusStatMark.spark.icon,
                                  color: CampusStatMark.spark.color, size: 14),
                              if (sparkEnergy > 0)
                                CampusStatValue(stat: CampusStatMark.energy,
                                    value: sparkEnergy, compact: true),
                              if (sparkMoney > 0)
                                CampusStatValue(stat: CampusStatMark.money,
                                    value: sparkMoney, prefix: '¥', compact: true),
                            ],
                          ),
                        ),
                      ),
                  ],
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
      ],
    );
  }
}

