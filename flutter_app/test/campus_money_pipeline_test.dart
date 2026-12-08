import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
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

    final result = CampusRoguelikeEngine.performAction(run, 'rest');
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

    final completion = CampusTaskBoardEngine.completeTask(
      run,
      card,
      flipped: false,
    );
    final gained = run.money - 100;
    expect(gained, greaterThan(0));
    expect(completion.rewardAmount, greaterThan(0));
    expect(run.totalMoneyEarned, gained);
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
      statDeltas: const {'money': 20},
      moneyDelta: 0,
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
    applyDialogueChoice(run, scene, spendChoice);
    expect(run.money, 0);
    expect(run.totalMoneyEarned, 20);
  });

  test('low-energy fatigue keeps 20% distracted floor and 360 GPA/ending alignment', () {
    final fatigued = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: CampusBalanceConfig.riskLowEnergyThreshold,
      inspirationChance: 0.95,
    );
    expect(
      fatigued.distractedChance,
      greaterThanOrEqualTo(CampusBalanceConfig.lowEnergyMinDistractedChance),
    );
    expect(fatigued.exceptionalChance, closeTo(0.80, 1e-9));

    final rested = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 80,
      inspirationChance: 0.95,
    );
    expect(rested.exceptionalChance, closeTo(0.95, 1e-9));
    expect(rested.distractedChance, closeTo(0.05, 1e-9));

    expect(CampusBalanceConfig.gpaAcademicScaleMax, 360);
    expect(CampusRoguelikeEngine.gpaForAcademic(360), 4.0);
    expect(CampusEndingBalance.academicMinFull, 100);
    expect(CampusEndingBalance.academicPeakFull, 360);
    expect(CampusEndingBalance.academicPeakSprint, 170);
    expect(CampusModifierCaps.performanceChancePercentCap, 60);

    final run = CampusRun.fresh(88)
      ..ownedItemIds = ['cloud_gpu_pack']
      ..equippedItemIds = ['cloud_gpu_pack'];
    expect(
      ItemModifierPipeline.forRun(run).performanceChanceBonus('tech'),
      closeTo(0.275, 1e-9),
    );
  });
}
