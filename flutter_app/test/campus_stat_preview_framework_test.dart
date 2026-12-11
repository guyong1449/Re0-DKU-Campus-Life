import 'package:dku_amcs_os_simulator/domain/engine/campus_activity_tab_map.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CampusStatPreviewEngine vs applyDialogueChoice lockstep', () {
    test('miss cash penalty clamps against reserved meal money identically', () {
      const sceneSource = 'campusBreakfast';
      final meal = CampusRecoveryMeal.forSource(sceneSource);
      final run = CampusRun.fresh(42);
      final mealPrice = CampusActionRules.recoveryMealPrice(run, meal);
      run
        ..energy = 60
        ..money = mealPrice + 25;

      final choice = DialogueChoice(
        choiceId: 'meal_risk_test',
        labelZh: '试一下限量加餐',
        labelEn: 'Try the limited add-on',
        statDeltas: const {'social': 2},
        moneyDelta: -10,
        riskStat: 'social',
        riskBaseChance: 0.5,
        riskMissDeltas: const {'money': -40},
        riskNearTextZh: '差一点',
        riskNearTextEn: 'Close',
        riskMissTextZh: '没抢到还赔了点',
        riskMissTextEn: 'Missed and lost some cash',
        resultTextZh: '顺利拿到',
        resultTextEn: 'Got it',
      );
      final scene = DialogueScene(
        sceneId: 'test:meal_risk',
        speakerNameZh: '测试',
        expressionTag: 'warm',
        linesZh: const ['测试场景'],
        choices: [choice],
      );

      final previewNoBase = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actionId: 'meal',
        sceneSource: sceneSource,
        includeBaseAction: false,
      );
      final previewWithBase = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actionId: 'meal',
        sceneSource: sceneSource,
        includeBaseAction: true,
      );

      final settled = CampusRun.fromJson(run.toJson());
      applyDialogueChoice(
        settled,
        scene,
        choice,
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.miss,
          successChance: 0.5,
          feedbackZh: '没抢到还赔了点',
          feedbackEn: 'Missed and lost some cash',
        ),
        reservedMealMoney: mealPrice,
      );

      final expectedChoiceMoneyDelta = settled.money - run.money;
      // Money after -10 upfront leaves mealPrice + 15; penalty -40 clamps to -15.
      expect(previewNoBase.guaranteed['money'], -10);
      expect(previewNoBase.onMiss['money'], -15);
      expect(
        (previewNoBase.guaranteed['money'] ?? 0) +
            (previewNoBase.onMiss['money'] ?? 0),
        expectedChoiceMoneyDelta,
      );
      expect(previewWithBase.onMiss['money'], previewNoBase.onMiss['money']);
      expect(settled.money, mealPrice);
    });

    test('nearMiss penalties clamp against reserved meal money identically', () {
      const sceneSource = 'campusBreakfast';
      final meal = CampusRecoveryMeal.forSource(sceneSource);
      final run = CampusRun.fresh(43);
      final mealPrice = CampusActionRules.recoveryMealPrice(run, meal);
      run
        ..energy = 60
        ..money = mealPrice + 5;

      final choice = DialogueChoice(
        choiceId: 'meal_nearmiss_test',
        labelZh: '硬着头皮试一次',
        labelEn: 'Give it a shot',
        statDeltas: const {'academic': 2},
        riskStat: 'academic',
        riskBaseChance: 0.5,
        riskNearTextZh: '勉强过关',
        riskNearTextEn: 'Barely made it',
        riskMissTextZh: '翻车了',
        riskMissTextEn: 'Failed',
        resultTextZh: '稳稳拿下',
        resultTextEn: 'Nailed it',
      );
      final scene = DialogueScene(
        sceneId: 'test:nearmiss_clamp',
        speakerNameZh: '测试',
        expressionTag: 'warm',
        linesZh: const ['测试场景'],
        choices: [choice],
      );

      final preview = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actionId: 'meal',
        sceneSource: sceneSource,
        includeBaseAction: false,
      );

      final settled = CampusRun.fromJson(run.toJson());
      applyDialogueChoice(
        settled,
        scene,
        choice,
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.nearMiss,
          successChance: 0.5,
          feedbackZh: '勉强过关',
          feedbackEn: 'Barely made it',
        ),
        reservedMealMoney: mealPrice,
      );

      expect(preview.onNearMiss['money'], -5);
      expect(
        preview.onNearMiss['energy'],
        CampusBalanceConfig.riskNearMissEnergyPenalty,
      );
      expect(
        (preview.guaranteed['money'] ?? 0) + (preview.onNearMiss['money'] ?? 0),
        settled.money - run.money,
      );
      expect(
        (preview.guaranteed['energy'] ?? 0) +
            (preview.onNearMiss['energy'] ?? 0),
        settled.energy - run.energy,
      );
      expect(settled.money, mealPrice);
    });
  });

  group('CampusActivityTab.normalize', () {
    test('maps legacy aliases to canonical tab IDs', () {
      expect(CampusActivityTab.normalize('meal'), CampusActivityTab.food);
      expect(
        CampusActivityTab.normalize('research-academic'),
        CampusActivityTab.study,
      );
      expect(
        CampusActivityTab.normalize('social-friends'),
        CampusActivityTab.social,
      );
      expect(CampusActivityTab.normalize('friends'), CampusActivityTab.social);
      expect(
        CampusActivityTab.normalize('around-campus'),
        CampusActivityTab.outings,
      );
      expect(normalizeActivityTabId('special'), CampusActivityTab.special);
    });
  });
}
