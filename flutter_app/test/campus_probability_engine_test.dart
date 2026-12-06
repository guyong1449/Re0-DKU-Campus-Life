import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedRandom implements Random {
  const _FixedRandom(this.value);

  final double value;

  @override
  bool nextBool() => value < .5;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor().clamp(0, max - 1);
}

DialogueChoice _riskyChoice() => DialogueChoice(
      choiceId: 'risk:test',
      labelZh: '冒险推进',
      labelEn: 'Push the risky option',
      statDeltas: const {'tech': 4},
      riskStat: 'tech',
      riskBaseChance: .50,
      riskIfRouteId: 'envy',
      resultTextZh: '成功推进。',
      resultTextEn: 'The push succeeds.',
      riskNearTextZh: '险些失手，但你在最后一步稳住了。',
      riskNearTextEn: 'It nearly slips, but you recover on the final step.',
      riskMissTextZh: '关键一步没接住，方案只能暂时搁下。',
      riskMissTextEn: 'The key step fails, and the plan has to wait.',
    );

DialogueScene _scene(DialogueChoice choice) => DialogueScene(
      sceneId: 'risk-test',
      speakerNameZh: '测试同学',
      speakerNameEn: 'Test student',
      expressionTag: 'test',
      choices: [choice],
    );

void main() {
  test('inspiration is explicit while energy only shifts distracted outcomes',
      () {
    final high = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 80,
      rng: const _FixedRandom(.15),
    );
    final ordinary = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 50,
      rng: const _FixedRandom(.15),
    );
    final low = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 20,
      rng: const _FixedRandom(.20),
    );
    final boosted = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 50,
      inspirationChance: .42,
      rng: const _FixedRandom(.36),
    );

    expect(high.tier, RoguelikePerformanceTier.exceptional);
    expect(ordinary.tier, RoguelikePerformanceTier.exceptional);
    expect(low.tier, RoguelikePerformanceTier.distracted);
    expect(boosted.tier, RoguelikePerformanceTier.exceptional);
    expect(high.exceptionalChance, closeTo(.12, .0001));
    expect(ordinary.exceptionalChance, closeTo(.12, .0001));
    expect(high.distractedChance, lessThan(ordinary.distractedChance));
    expect(low.distractedChance, greaterThan(ordinary.distractedChance));
  });

  test('spark preserves the displayed chance and tiers its reward multiplier',
      () {
    final spark = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 20,
      inspirationChance: .75,
      rng: const _FixedRandom(.26),
    );
    expect(spark.exceptionalChance, .75);
    expect(spark.distractedChance, .25);
    expect(spark.tier, RoguelikePerformanceTier.exceptional);
    expect(spark.gainMultiplier, 2.6);
    for (final (chance, multiplier) in [
      (.12, 1.5),
      (.25, 1.8),
      (.40, 2.2),
      (.55, 2.6),
    ]) {
      final outcome = CampusRoguelikeEngine.rollActionPerformance(
        energyBeforeAction: 50,
        inspirationChance: chance,
        rng: const _FixedRandom(.20),
      );
      expect(outcome.gainMultiplier, multiplier);
    }
    final ordinary = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 50,
      inspirationChance: .30,
      rng: const _FixedRandom(.80),
    );
    expect(ordinary.gainMultiplier, 1);
  });

  test('regular growth tightens at 70 and 85 without blocking breakthroughs',
      () {
    expect(
      CampusRoguelikeEngine.regularGrowthChance(
        currentValue: 69,
        energyBeforeAction: 50,
      ),
      1,
    );
    expect(
      CampusRoguelikeEngine.regularGrowthChance(
        currentValue: 70,
        energyBeforeAction: 50,
      ),
      closeTo(.55, .0001),
    );
    expect(
      CampusRoguelikeEngine.regularGrowthChance(
        currentValue: 85,
        energyBeforeAction: 50,
      ),
      closeTo(.22, .0001),
    );
    expect(
      CampusRoguelikeEngine.positiveStatGain(
        stat: 'tech',
        baseGain: 3,
        currentValue: 90,
        energyBeforeAction: 50,
        traitId: 'balanced',
        rng: const _FixedRandom(.99),
      ),
      0,
    );
    expect(
      CampusRoguelikeEngine.positiveStatGain(
        stat: 'tech',
        baseGain: 3,
        currentValue: 90,
        energyBeforeAction: 50,
        traitId: 'balanced',
        isRegularSmallAction: false,
        rng: const _FixedRandom(.99),
      ),
      3,
    );
  });

  test('energy and equipped passives raise risky success chance', () {
    final choice = _riskyChoice();
    final run = CampusRun.fresh(3)
      ..tech = 50
      ..energy = 50;
    final baseline = dialogueRiskSuccessChance(run, choice);
    run
      ..ownedItemIds.add('portable_high_refresh_monitor')
      ..equipItem('portable_high_refresh_monitor');
    final equipped = dialogueRiskSuccessChance(run, choice);
    run.energy = 80;
    final energized = dialogueRiskSuccessChance(run, choice);

    expect(baseline, closeTo(.50, .0001));
    expect(equipped, greaterThan(baseline));
    expect(energized, greaterThan(equipped));
  });

  test('tailwind adds fifteen points to one risky choice', () {
    final choice = _riskyChoice();
    final run = CampusRun.fresh(4)
      ..tech = 50
      ..energy = 50;
    final baseline = dialogueRiskSuccessChance(run, choice);
    run.roguelikeCounters['tailwindRiskChecks'] = 1;
    final boosted = dialogueRiskSuccessChance(run, choice);
    final risk = resolveDialogueRisk(
      run,
      choice,
      rng: const _FixedRandom(.10),
    )!;

    applyDialogueChoice(run, _scene(choice), choice, riskResolution: risk);

    expect(boosted - baseline, closeTo(.15, .0001));
    expect(run.roguelikeCounters['tailwindRiskChecks'], isNull);
  });

  test('risky choices settle success near miss and miss without deadlocks', () {
    final choice = _riskyChoice();
    final scene = _scene(choice);

    final success = CampusRun.fresh(10)
      ..tech = 50
      ..energy = 50;
    final successRisk = resolveDialogueRisk(
      success,
      choice,
      rng: const _FixedRandom(.10),
    )!;
    applyDialogueChoice(success, scene, choice, riskResolution: successRisk);
    expect(successRisk.outcome, DialogueRiskOutcome.success);
    expect(successRisk.feedbackZh, '成功推进。');
    expect(successRisk.feedbackEn, 'The push succeeds.');
    expect(success.tech, 56); // Successful risk earns at least +6.
    expect(success.roguelikeCounters['riskSuccessCount'], 1);

    final near = CampusRun.fresh(11)
      ..tech = 50
      ..energy = 50;
    final nearRisk = resolveDialogueRisk(
      near,
      choice,
      rng: const _FixedRandom(.60),
    )!;
    applyDialogueChoice(near, scene, choice, riskResolution: nearRisk);
    expect(nearRisk.outcome, DialogueRiskOutcome.nearMiss);
    expect(nearRisk.feedbackZh, '险些失手，但你在最后一步稳住了。');
    expect(
      nearRisk.feedbackEn,
      'It nearly slips, but you recover on the final step.',
    );
    expect(near.tech, 54);
    expect(near.energy, 45);
    expect(near.roguelikeCounters['riskNearMissCount'], 1);

    final miss = CampusRun.fresh(12)
      ..tech = 50
      ..energy = 50;
    final missRisk = resolveDialogueRisk(
      miss,
      choice,
      rng: const _FixedRandom(.95),
    )!;
    applyDialogueChoice(miss, scene, choice, riskResolution: missRisk);
    expect(missRisk.outcome, DialogueRiskOutcome.miss);
    expect(missRisk.feedbackZh, '关键一步没接住，方案只能暂时搁下。');
    expect(
        missRisk.feedbackEn, 'The key step fails, and the plan has to wait.');
    expect(miss.tech, 50);
    expect(miss.energy, 47);
    expect(miss.roguelikeCounters['riskMissCount'], 1);
    expect(
      miss.roguelikeCounters[campusIfRoutesById['envy']!.counterKey],
      1,
    );
  });

  test('20 point insight preserves a chance of failing the check', () {
    final run = CampusRun.fresh(23)..tech = 100..energy = 100;
    final choice = DialogueChoice(choiceId: 'capped-risk', labelZh: '检定',
        riskStat: 'tech', riskBaseChance: .8, resultTextZh: '完成');
    expect(dialogueRiskSuccessChance(run, choice, insightBoosted: true), .92);
  });

  test('affinity gates use the associated contact, not global Social', () {
    final run = CampusRun.fresh(23)..social = 100;
    final choice = DialogueChoice(choiceId: 'affinity-gate', labelZh: '跟熟人聊聊',
        requiredContactId: 'mentor-a', requiredStats: const {'affinity': 3},
        resultTextZh: '完成');
    expect(choiceMeetsStatRequirements(run, choice), isFalse);
    run.socialNetwork['mentor-a'] = CampusNetworkNode(familiarityPoints: 3);
    expect(choiceStatChecks(run, choice).single.current, 3);
    expect(choiceMeetsStatRequirements(run, choice), isTrue);
  });

  test('a consumable reveals and boosts risk chance without applying its stats',
      () {
    final run = CampusRun.fresh(14)
      ..tech = 50
      ..energy = 50
      ..consumables['pocket_mint_tin'] = 1;
    final choice = _riskyChoice();
    final hiddenChance = dialogueRiskSuccessChance(run, choice);
    final item = CampusShopEngine.firstRiskInsightConsumable(run)!;

    expect(item.id, 'pocket_mint_tin');
    expect(CampusShopEngine.consumeForRiskInsight(run, item.id), isTrue);
    final revealedChance = dialogueRiskSuccessChance(
      run,
      choice,
      insightBoosted: true,
    );

    expect(run.consumables['pocket_mint_tin'], isNull);
    expect(run.academic, 60);
    expect(revealedChance - hiddenChance, closeTo(.20, .0001));
    expect(run.roguelikeCounters['riskInsightConsumablesUsed'], 1);
  });

  test('production action settlement applies one action and advances one slot',
      () {
    final run = CampusRun(27)
      ..traitId = 'perfect_gpa'
      ..enrolledCourseIds = ['MATH105', 'CS101', 'CCORE101'];
    CampusRoguelikeEngine.initializeNewRun(run);
    final beforeTech = run.tech;
    final beforeSocial = run.social;
    final beforeMoney = run.money;

    final advance = CampusRoguelikeEngine.performAction(
      run,
      'class',
      rng: const _FixedRandom(.10),
    );

    expect(run.academic, greaterThan(70));
    expect(run.tech, beforeTech);
    expect(run.social, beforeSocial);
    expect(run.money, beforeMoney);
    expect(run.energy, lessThan(75));
    expect(advance.nextActionSlot, 2);
    expect(run.roguelikeCounters['actionSlot'], 2);
  });

  test('authored stat-gated choices report thresholds and grant stats', () {
    final run = CampusRun.fresh(42)
      ..social = 50;
    final scene = resolvePostAnimationDialogue(run, 'life');
    final mastery = scene.choices
        .singleWhere((choice) => choice.choiceId == 'share_bay_photo:baySunset');
    expect(mastery.requiredStats, {'social': 55});
    expect(choiceMeetsStatRequirements(run, mastery), isFalse);

    run.social = 55;
    expect(choiceMeetsStatRequirements(run, mastery), isTrue);
    final beforeSocial = run.social;
    applyDialogueChoice(run, scene, mastery);
    expect(run.social, greaterThan(beforeSocial));
  });
}
