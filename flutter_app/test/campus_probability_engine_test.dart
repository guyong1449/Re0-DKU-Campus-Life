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
    );

DialogueScene _scene(DialogueChoice choice) => DialogueScene(
      sceneId: 'risk-test',
      speakerNameZh: '测试同学',
      speakerNameEn: 'Test student',
      expressionTag: 'test',
      choices: [choice],
    );

void main() {
  test('energy shifts hidden exceptional and distracted outcomes', () {
    final high = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 80,
      rng: const _FixedRandom(.36),
    );
    final ordinary = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 50,
      rng: const _FixedRandom(.36),
    );
    final low = CampusRoguelikeEngine.rollActionPerformance(
      energyBeforeAction: 20,
      rng: const _FixedRandom(.20),
    );

    expect(high.tier, RoguelikePerformanceTier.exceptional);
    expect(ordinary.tier, RoguelikePerformanceTier.normal);
    expect(low.tier, RoguelikePerformanceTier.distracted);
    expect(high.exceptionalChance, greaterThan(ordinary.exceptionalChance));
    expect(low.distractedChance, greaterThan(ordinary.distractedChance));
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
      closeTo(.30, .0001),
    );
    expect(
      CampusRoguelikeEngine.regularGrowthChance(
        currentValue: 85,
        energyBeforeAction: 50,
      ),
      closeTo(.02, .0001),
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
    expect(successRisk.feedbackZh, '稳稳拿下！');
    expect(successRisk.feedbackEn, 'Nailed it.');
    expect(success.tech, 55);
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
    expect(nearRisk.feedbackZh, '差点翻车，好在糊弄过去了。');
    expect(nearRisk.feedbackEn, 'Scraped by—at a cost.');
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
    expect(missRisk.feedbackZh, '这次没成，但后劲很大。');
    expect(
      missRisk.feedbackEn,
      'Didn\'t work out this time—and it lingers.',
    );
    expect(miss.tech, 50);
    expect(miss.energy, 47);
    expect(miss.roguelikeCounters['riskMissCount'], 1);
    expect(
      miss.roguelikeCounters[campusIfRoutesById['envy']!.counterKey],
      1,
    );
  });

  test('a consumable reveals and boosts risk chance without applying its stats',
      () {
    final run = CampusRun.fresh(14)
      ..tech = 50
      ..energy = 50
      ..consumables['printing_voucher'] = 1;
    final choice = _riskyChoice();
    final hiddenChance = dialogueRiskSuccessChance(run, choice);
    final item = CampusShopEngine.firstRiskInsightConsumable(run)!;

    expect(item.id, 'printing_voucher');
    expect(CampusShopEngine.consumeForRiskInsight(run, item.id), isTrue);
    final revealedChance = dialogueRiskSuccessChance(
      run,
      choice,
      insightBoosted: true,
    );

    expect(run.consumables['printing_voucher'], isNull);
    expect(run.academic, 60);
    expect(revealedChance - hiddenChance, closeTo(.08, .0001));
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
}
