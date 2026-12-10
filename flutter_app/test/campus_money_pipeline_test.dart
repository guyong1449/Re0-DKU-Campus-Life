import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';

void main() {
  test('living allowance adds money on week rollover without counting as earned',
      () {
    final run = CampusRun.fresh(12)
      ..campaignWeeks = CampusBalanceConfig.sprintCampaignWeeks
      ..sessionIndex = 1
      ..weekInSession = 4
      ..totalWeekPlayed = 4
      ..money = 100
      ..totalMoneyEarned = 50;

    final result = performCampusAction(run, 'rest');
    expect(result.allowanceGranted, CampusBalanceConfig.sessionAllowance);
    expect(run.money, 100 + CampusBalanceConfig.sessionAllowance);
    expect(run.totalMoneyEarned, 50);
  });

  test('task board money reward counts totalMoneyEarned once (no double counting)',
      () {
    final run = CampusRun.fresh(34)
      ..money = 100
      ..totalMoneyEarned = 0
      ..flowCombo = 1;
    const card = CampusTaskCard(
      id: 999,
      templateId: 'weekly_work',
      actionId: 'work',
      rarity: CampusItemRarity.common,
      offeredWeek: 1,
      requiresUnlock: false,
      unlocked: true,
    );
    run.taskBoard = [card];

    final preview =
        CampusTaskBoardEngine.previewMatchingTaskRewards(run, 'work');
    final completion = CampusTaskBoardEngine.completeTask(
      run,
      card,
      flipped: false,
    );
    final gained = run.money - 100;
    expect(gained, greaterThan(0));
    expect(preview['money'], completion.rewardAmount);
    expect(gained, completion.rewardAmount);
    expect(run.totalMoneyEarned, gained);
    expect(run.roguelikeCounters.containsKey('lastOverflowCash'), isFalse);
  });

  test('positiveStatGain and moneyGain apply the same moneyMultiplier', () {
    final run = CampusRun.fresh(56)
      ..traitId = 'have_fun'
      ..currentSeasonPlan = 'make_money';
    final pipeline = ItemModifierPipeline.forRun(run);

    final viaMoneyGain = pipeline.moneyGain(
      baseGain: 40,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    final viaPositiveStat = pipeline.positiveStatGain(
      stat: 'money',
      baseGain: 40,
      currentValue: run.money,
      energyBeforeAction: run.energy,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    expect(viaPositiveStat, viaMoneyGain);
  });

  test('dialogue money deltas route cleanly through applyMoneyDelta', () {
    final run = CampusRun.fresh(78)
      ..money = 50
      ..totalMoneyEarned = 0
      ..currentSeasonPlan = 'make_money';
    final scene = DialogueScene(
      sceneId: 'test:money',
      speakerNameZh: '系统',
      speakerNameEn: 'System',
      expressionTag: 'neutral',
      linesZh: const ['测试'],
      linesEn: const ['Test'],
      choices: const [],
    );

    final earnViaStat = DialogueChoice(
      choiceId: 'earn_stat',
      labelZh: '收钱',
      labelEn: 'Earn',
      statDeltas: const {},
      moneyDelta: 20,
      fixedEffects: true,
      resultTextZh: '收到钱了',
    );
    applyDialogueChoice(run, scene, earnViaStat);
    expect(run.money, 70);
    expect(run.totalMoneyEarned, 20);

    final spendChoice = DialogueChoice(
      choiceId: 'spend',
      labelZh: '花钱',
      labelEn: 'Spend',
      statDeltas: const {},
      moneyDelta: -100,
      fixedEffects: true,
      resultTextZh: '花钱了',
    );
    final affordableSpend = DialogueChoice(
      choiceId: 'spend_ok',
      labelZh: '正常花钱',
      labelEn: 'Spend',
      statDeltas: const {},
      moneyDelta: -30,
      fixedEffects: true,
      resultTextZh: '花钱了',
    );
    applyDialogueChoice(run, scene, affordableSpend);
    expect(run.money, 40);
    expect(run.totalMoneyEarned, 20);

    expect(
      () => applyDialogueChoice(run, scene, spendChoice),
      throwsStateError,
    );
    expect(run.money, 40);
    expect(run.totalMoneyEarned, 20);
  });
}
