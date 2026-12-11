import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusTerms;
import '../../domain/engine/campus_dialogue_engine.dart'
    show choiceMeetsStatRequirements, dialogueChoiceRequiredCash;
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_week_settlement.dart'
    show CampusWeekSettlement;
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_action_card.dart';
import '../campus_dashboard_action_option.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_options.dart';
import 'campus_stat_value.dart';
import 'campus_dashboard_energy_guide.dart'
    show campusEarlyRestSparkPercent, showCampusEnergyRulesDialog;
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

  String _restForecast(CampusDashboardActionOption option) {
    final scene = _options.resolveOptionScene(option);
    final energyByChoice = {
      for (final choice in scene.choices)
        if (choiceMeetsStatRequirements(run, choice) &&
            run.money >= dialogueChoiceRequiredCash(run, choice))
          choice.choiceId: run.energy +
              (CampusStatPreviewEngine.previewChoice(
                    run,
                    scene,
                    choice,
                    actionId: option.actionId,
                    sceneSource: option.sceneSource,
                    includeBaseAction: true,
                  ).guaranteed['energy'] ??
                  0),
    };
    final expected = energyByChoice.values.toSet().toList()..sort();
    if (expected.isEmpty) {
      expected.add(CampusWeekSettlement.restEnergyPreview(run));
    }
    final cap = CampusActionRules.energyMaxForRun(run);
    final sleep = energyByChoice['rest_sleep:rest'];
    final otherChoices = {
      for (final entry in energyByChoice.entries)
        if (entry.key != 'rest_sleep:rest') entry.value,
    };
    final others = otherChoices.length == 1 ? otherChoices.single : null;
    if (sleep != null && others != null && sleep != others) {
      return context.choose(
        'Next week’s energy · Early sleep $sleep · Other $others (max $cap)',
        '下周精力 · 早睡 $sleep · 其他 $others（上限 $cap）',
      );
    }
    final value = expected.length == 1
        ? '${expected.single}'
        : '${expected.first}–${expected.last}';
    return context.choose(
      'Next week’s energy $value / $cap',
      '下周精力 $value / $cap',
    );
  }

  Widget _recoveryChoice(CampusDashboardActionOption option,
      {required VoidCallback onChoose}) {
    final isRest = option.actionId == 'rest';
    final endsRun = isRest && run.totalWeekPlayed == run.campaignWeeks;
    final restForecast = isRest && !endsRun ? _restForecast(option) : null;
    final earlyRestEligible =
        restForecast != null && CampusWeekSettlement.isDeepRestEligible(run);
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
    final insufficientFunds = run.money < price;
    final canEnter =
        !_busy && !_weekSession.weekendPromptScheduled && !insufficientFunds;
    final armed = canEnter && _isArmed(option);
    final subtitleWidget =
        energyLabel == null && price == 0 && extraDeltas.isEmpty && !isRest
            ? null
            : Wrap(
                spacing: 10,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (restForecast != null)
                    Text(
                      restForecast,
                      key: const ValueKey('campus-rest-next-week-energy'),
                      style: const TextStyle(
                        color: energyAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  if (endsRun)
                    Text(
                      context.choose('Ends the run', '结束本局'),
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
                  if (earlyRestEligible)
                    Semantics(
                      label: context.choose(
                        '${CampusTerms.wellRested}, next ${CampusBalanceConfig.wellRestedActionCount} actions ${CampusTerms.spark} plus $campusEarlyRestSparkPercent percentage points',
                        '${CampusTerms.wellRested}，下周前 ${CampusBalanceConfig.wellRestedActionCount} 次行动 ${CampusTerms.spark} 增加 $campusEarlyRestSparkPercent 个百分点',
                      ),
                      excludeSemantics: true,
                      child: Row(
                        key: const ValueKey('campus-early-rest-spark-bonus'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CampusStatMark.spark.icon,
                              size: 13.5, color: sparkAccent),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              '+$campusEarlyRestSparkPercent% ×${CampusBalanceConfig.wellRestedActionCount}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: sparkAccent,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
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
          opacity: insufficientFunds ? 0.48 : 1.0,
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
