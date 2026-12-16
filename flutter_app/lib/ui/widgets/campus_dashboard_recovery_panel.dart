import 'package:flutter/material.dart';

import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_week_settlement.dart';
import '../../domain/engine/campus_gameplay_models.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_action_card.dart';
import '../campus_dashboard_action_option.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_options.dart';
import 'campus_option_card.dart';
import 'campus_stat_value.dart';
import 'campus_dashboard_energy_guide.dart'
    show showCampusEnergyRulesDialog;
import '../../domain/engine/campus_gameplay_action_rules.dart';

class CampusDashboardRecoveryPanel {
  const CampusDashboardRecoveryPanel({
    required ValueGetter<int> actionSlot,
    required void Function(CampusDashboardActionOption, VoidCallback)
        armOrEnter,
    required ValueGetter<bool> busy,
    required this.context,
    required bool Function(CampusDashboardActionOption) isArmed,
    required CampusDashboardOptions options,
    required ValueGetter<CampusRun> run,
    required Future<void> Function(CampusDashboardActionOption selected,
            {int? taskCardId, String? targetContactId})
        startAction,
    required CampusDashboardWeekSession weekSession,
  })  : _getActionSlot = actionSlot,
        _armOrEnter = armOrEnter,
        _getBusy = busy,
        _isArmed = isArmed,
        _options = options,
        _getRun = run,
        _startAction = startAction,
        _weekSession = weekSession;

  final ValueGetter<int> _getActionSlot;
  final void Function(CampusDashboardActionOption, VoidCallback) _armOrEnter;
  final ValueGetter<bool> _getBusy;
  final BuildContext context;
  final bool Function(CampusDashboardActionOption) _isArmed;
  final CampusDashboardOptions _options;
  final ValueGetter<CampusRun> _getRun;
  final Future<void> Function(CampusDashboardActionOption selected,
      {int? taskCardId, String? targetContactId}) _startAction;
  final CampusDashboardWeekSession _weekSession;

  bool get _busy => _getBusy();
  CampusRun get run => _getRun();

  void showEnergyRulesDialog() {
    showCampusEnergyRulesDialog(
      context,
      getRun: () => run,
      getActionSlot: _getActionSlot,
    );
  }

  Widget recoveryPanel(
    CampusDashboardActionOption rest, {
    List<CampusDashboardActionOption> extraOptions = const [],
    Widget Function(CampusDashboardActionOption, {bool flat})? actionCard,
    bool includeMeals = true,
    bool includeRest = true,
    String groupKey = 'campus-action-group-meal',
  }) {
    return Column(
      key: const ValueKey('campus-recovery-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          key: ValueKey(groupKey),
          color: panelInk,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (actionCard != null)
                for (final extra in extraOptions) actionCard(extra, flat: true),
              if (includeMeals)
                for (final meal in _options.recoveryMeals(context))
                  _recoveryChoice(meal, onChoose: () => _startAction(meal)),
              if (includeRest)
                _recoveryChoice(rest, onChoose: () => _startAction(rest)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recoveryChoice(CampusDashboardActionOption option,
      {required VoidCallback onChoose}) {
    final isRest = option.actionId == 'rest';
    final endsRun = isRest && run.totalWeekPlayed == run.campaignWeeks;
    final nextEnergy = isRest && !endsRun
        ? CampusWeekSettlement.restEnergyPreview(run)
        : null;
    final deltas = CampusStatPreviewEngine.previewBaseActionDeltas(
      run,
      option.actionId,
      sceneSource: option.sceneSource,
    );
    final energy = deltas['energy'] ?? 0;
    final moneyDelta = deltas['money'] ?? 0;
    final price = moneyDelta < 0 ? -moneyDelta : 0;
    final extraDeltas = [
      for (final entry in deltas.entries)
        if (entry.key != 'energy' && entry.key != 'money' && entry.value != 0)
          entry,
    ];
    final energyLabel = isRest
        ? null
        : switch (energy) {
            > 0 => '+$energy',
            < 0 => '−${-energy}',
            _ => null,
          };
    final key = isRest ? 'rest' : 'meal-${option.sceneSource}';
    final requiredMoney = isRest ? 0 : _options.requiredMealMoney(option);
    final insufficientFunds = run.money < requiredMoney;
    final weeklyLocked = !isRest &&
        option.sceneSource == 'peerMeal' &&
        run.roguelikeCounters['weeklyEventDone:meal:peerMeal'] ==
            run.totalWeekPlayed;
    final canEnter = !_busy &&
        !_weekSession.weekendPromptScheduled &&
        !insufficientFunds &&
        !weeklyLocked;
    final mealCost = isRest
        ? 0
        : CampusActionRules.actionEnergyCost(
            run,
            option.actionId,
            meal: CampusRecoveryMeal.forSource(option.sceneSource),
          );
    final comboMilestones = !isRest && run.energy >= mealCost
        ? CampusTaskBoardEngine.previewMatchingTasks(
            run,
            option.actionId,
            energyBeforeTasks: run.energy,
          ).milestones
        : const <CampusFlowComboMilestonePreview>[];
    final armed = canEnter && _isArmed(option);
    final subtitleWidget = energyLabel == null &&
            price == 0 &&
            extraDeltas.isEmpty &&
            comboMilestones.isEmpty &&
            !isRest
        ? null
            : Wrap(
                spacing: 10,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (isRest)
                    Text(
                      endsRun
                          ? context.choose('Ends the run', '结束本局')
                          : context.choose('Ends this week', '结束本周'),
                      style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400),
                    ),
                  if (nextEnergy != null) ...[
                    Text(
                      context.choose(
                        'Next week · $nextEnergy energy (+${nextEnergy - run.energy})',
                        '下周精力 $nextEnergy（+${nextEnergy - run.energy}）',
                      ),
                      key: const ValueKey('rest-energy-preview'),
                      style: const TextStyle(
                          color: energyAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800),
                    ),
                    Text(
                      CampusWeekSettlement.isDeepRestEligible(run)
                          ? context.choose(
                              'Deep rest fully restores your energy.',
                              '这次是深度休整，精力回满。',
                            )
                          : context.choose(
                              'More energy left usually means a bigger recovery, up to your cap.',
                              '剩余精力越多，通常恢复得越多，最多回满。',
                            ),
                      style: const TextStyle(color: softInk, fontSize: 11.5),
                    ),
                  ],
                  if (energyLabel != null)
                    Semantics(
                      label: context.choose(
                          'Energy $energyLabel', '精力 $energyLabel'),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CampusStatMark.energy.icon,
                              size: 14.5, color: energyAccent),
                          Flexible(
                            child: Text(energyLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: energyAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  if (price > 0)
                    Semantics(
                      label: context.choose(
                        '${CampusStatMark.money.en} −¥$price',
                        '${CampusStatMark.money.zh} −¥$price',
                      ),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CampusStatMark.money.icon,
                            size: 14,
                            color: moneyAccent,
                          ),
                          const SizedBox(width: 2),
                          Text('−¥$price',
                              style: const TextStyle(
                                  color: moneyAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  for (final entry in extraDeltas)
                    Builder(builder: (context) {
                      final mark = CampusStatMark.forKey(entry.key)!;
                      final formatted =
                          CampusStatRange.exact(entry.value).format(entry.key);
                      final color = entry.value < 0 ? alert : mark.color;
                      return Semantics(
                        label: context.choose(
                          '${mark.en} $formatted',
                          '${mark.zh} $formatted',
                        ),
                        excludeSemantics: true,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(mark.icon, size: 14, color: color),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                formatted,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  for (final milestone in comboMilestones)
                    CampusComboMilestonePreviewTag(
                      milestone: milestone,
                      fontSize: 10.5,
                    ),
                ],
              );
    final armedFill = Color.lerp(panelInk, energyAccent, .14)!;
    return Material(
      key: ValueKey('weekly-action-card-$key'),
      color: armed ? armedFill : Colors.transparent,
      child: InkWell(
        onTap: canEnter && !armed ? () => _armOrEnter(option, onChoose) : null,
        child: Opacity(
          opacity: insufficientFunds || weeklyLocked ? 0.48 : 1.0,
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
                                energyAccent, recoveryStripeHighlight, .38)!,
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(option.title,
                                          style: campusAction),
                                    ),
                                    if (weeklyLocked || insufficientFunds) ...[
                                      const SizedBox(width: 8),
                                      CampusTag(
                                        style: CampusTagStyle.fromColors(
                                          ink: softInk,
                                          mist: surfaceCard,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                                Icons.lock_outline_rounded,
                                                size: 11,
                                                color: softInk),
                                            const SizedBox(width: 3),
                                            Text(
                                              weeklyLocked
                                                  ? context.choose(
                                                      'Done this week', '本周已约')
                                                  : campusActivityMoneyRequirement(
                                                      context, requiredMoney),
                                              style: const TextStyle(
                                                color: softInk,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (subtitleWidget != null) ...[
                                  const SizedBox(height: 3),
                                  subtitleWidget,
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          armed
                              ? CampusEnterActionButton(
                                  color: energyAccent,
                                  onPressed: canEnter
                                      ? () => _armOrEnter(option, onChoose)
                                      : null,
                                )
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
}
