import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:flutter_test/flutter_test.dart';

class _Roll implements Random {
  const _Roll(this.value);
  final double value;
  @override
  double nextDouble() => value;
  @override
  bool nextBool() => value < .5;
  @override
  int nextInt(int max) => 0;
}

final _choice = DialogueChoice(
  choiceId: 'test_choice',
  labelZh: '继续',
  labelEn: 'Continue',
  resultTextZh: '完成。',
  resultTextEn: 'Done.',
  statDeltas: {'tech': 2, 'academic': -3, 'energy': -4},
  moneyDelta: -10,
  fixedEffects: true,
);
final _scene = DialogueScene(
  sceneId: 'event:test',
  speakerNameZh: '同学',
  expressionTag: 'neutral',
  linesZh: ['活动。'],
  linesEn: ['An event.'],
  choices: [_choice],
);

void main() {
  test('spark thresholds use exact probability and have no 1x branch', () {
    for (final (probability, multiplier) in [
      (0.0, 1.5),
      (.2499, 1.5),
      (.25, 1.8),
      (.3999, 1.8),
      (.40, 2.2),
      (.5499, 2.2),
      (.55, 2.6),
      (1.0, 2.6),
    ]) {
      expect(
          CampusTaskBoardEngine.sparkRewardMultiplier(probability), multiplier);
    }
  });

  test('pity rises by eight points per action and resets on one proc', () {
    final run = CampusRun.fresh(41)..energy = 100;
    expect(CampusTaskBoardEngine.inspirationChance(run), .12);
    for (var i = 1; i <= 3; i++) {
      CampusRoguelikeEngine.performAction(run, 'research',
          rng: const _Roll(.99));
      expect(run.roguelikeCounters['sparkMissStreak'], i);
      expect(CampusTaskBoardEngine.inspirationChance(run),
          closeTo(.12 + i * .08, 1e-9));
    }
    run
      ..energy = 100
      ..roguelikeCounters['sparkMissStreak'] = 11;
    expect(CampusTaskBoardEngine.inspirationChance(run), 1);
    CampusRoguelikeEngine.performAction(run, 'research',
        rng: const _Roll(.999));
    expect(run.roguelikeCounters['sparkMissStreak'], 0);
    expect(run.roguelikeCounters['lastSparkMultiplier'], 260);
  });

  test('one action spark buffs choice and action, not costs or penalties', () {
    final run = CampusRun.fresh(42)
      ..energy = 100
      ..roguelikeCounters['sparkMissStreak'] = 4;
    final baseAcademic = run.academic;
    final energy = run.energy;
    final money = run.money;
    final roll = CampusRoguelikeEngine.prepareActionPerformance(run, 'research',
        rng: const _Roll(.25));
    expect(roll.gainMultiplier, 2.2);
    run.roguelikeCounters['preDialogueEnergy'] = run.energy;
    applyDialogueChoice(run, _scene, _choice,
        sparkMultiplier: roll.gainMultiplier);
    expect(run.tech, 24);
    expect(run.academic, baseAcademic - 3);
    expect(run.money, money - 10);
    expect(run.energy, energy - 4);
    CampusRoguelikeEngine.performAction(run, 'research', rng: const _Roll(.99));
    expect(run.roguelikeCounters['performanceexceptional'], 1);
    expect(run.roguelikeCounters['sparkBase:tech'], 5);
    expect(run.roguelikeCounters['sparkGain:tech'], 11);
    expect(run.roguelikeCounters['sparkMissStreak'], 0);
    expect(
        run.energy, energy - 4 - CampusRoguelikeEngine.heavyActionEnergyCost);
  });

  test('drinks ignite only the next action; sources stack to at most 3x', () {
    final run = CampusRun.fresh(11)
      ..consumables.addAll({'iced_americano': 1, 'milk_tea_coupon': 1})
      ..roguelikeCounters['sparkMissStreak'] = 10;
    AchievementBonusSnapshot.fromState(
        AchievementState(unlockedLevels: {'code_sleepless': 5})).applyTo(run);
    expect(CampusShopEngine.useConsumable(run, 'iced_americano'), isTrue);
    expect(CampusShopEngine.useConsumable(run, 'milk_tea_coupon'), isTrue);
    final roll = CampusRoguelikeEngine.prepareActionPerformance(run, 'work',
        rng: const _Roll(.9));
    expect(roll.exceptionalChance, 1);
    expect(roll.gainMultiplier, 3);
    expect(run.roguelikeCounters['lastSparkIgnition'], 30);
    expect(run.roguelikeCounters.containsKey('sparkIgnitionPercent'), isFalse);
    expect(run.roguelikeCounters.containsKey('sparkIgnitionMultiplierPoints'),
        isFalse);
  });

  test('all nine persistent boosts are capped and enter live calculators', () {
    final run = CampusRun.fresh(19)..energy = 50;
    final unlocked = AchievementState(unlockedLevels: {
      for (final kind in AchievementBonusKind.values)
        for (final track in kind.trackIds) track: 9,
    });
    final snapshot = AchievementBonusSnapshot.fromState(unlocked);
    expect(AchievementBonusKind.values.map(snapshot.points),
        [10, 40, 8, 12, 16, 10, 150, 15, 15]);
    final risk = DialogueChoice(
      choiceId: 'risky',
      labelEn: 'Try',
      labelZh: '试试',
      resultTextEn: 'Done',
      resultTextZh: '完成',
      riskStat: 'social',
      riskBaseChance: .45,
    );
    final baseline = dialogueRiskSuccessChance(run, risk);
    snapshot.applyTo(run);
    expect(dialogueRiskSuccessChance(run, risk), closeTo(baseline + .08, 1e-9));
    expect(CampusTaskBoardEngine.inspirationChance(run, isStudy: true), .22);
    expect(CampusTaskBoardEngine.inspirationChance(run), .12);
    expect(CampusTaskBoardEngine.totalSparkMultiplier(run, .12), 1.9);
    expect(CampusRoguelikeEngine.energyMaxForRun(run), 116);
    expect(
        ItemModifierPipeline.forRun(run)
            .purchasePrice(campusItemsById['iced_americano']!),
        22);
    // A roll of .24 is above the old .18 rare threshold but below .28.
    final drop = CampusTaskBoardEngine.rollDirectedDrop(run, 'research',
        inspired: true, rng: const _Roll(.24));
    expect(campusItemsById[drop.itemId]?.rarity, CampusItemRarity.rare);
    final unboosted = CampusTaskBoardEngine.rollDirectedDrop(
        CampusRun.fresh(19), 'research',
        inspired: true, rng: const _Roll(.24));
    expect(campusItemsById[unboosted.itemId]?.rarity, CampusItemRarity.common);
    expect(
        AchievementBonusSnapshot.fromRun(CampusRun.fromJson(run.toJson()))
            .points(AchievementBonusKind.rareDrop),
        10);
  });

  test('settlement unlocks affect the following action and the next save slot',
      () {
    final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final engine = CampusEngine(catalog, 19);
    final save = GameSave();
    final run = CampusRun.fresh(44)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 75;
    run.roguelikeCounters['wellRestedWeeks'] = 1;
    save.campus = run;
    engine.apply(save, {'action': 'roguelikeAction', 'taskId': 'research'});
    expect(
        CampusTaskBoardEngine.inspirationChance(run, isStudy: true) -
            CampusTaskBoardEngine.inspirationChance(run),
        closeTo(.02, 1e-9));
    expect(CampusRoguelikeEngine.energyMaxForRun(run), greaterThan(100));
    engine.apply(save, {'action': 'roguelikeAction', 'taskId': 'class'});
    expect(
        AchievementBonusSnapshot.fromRun(run)
            .points(AchievementBonusKind.academicSpark),
        greaterThanOrEqualTo(2));
    final restored = GameSave.fromJson(save.toJson());
    engine.apply(restored, {'action': 'start', 'seed': 45});
    final next = restored.campus!;
    expect(next.seed, 45);
    expect(CampusRoguelikeEngine.energyMaxForRun(next),
        CampusRoguelikeEngine.energyMaxForRun(run));
    expect(
        AchievementBonusSnapshot.fromRun(next)
            .points(AchievementBonusKind.academicSpark),
        greaterThanOrEqualTo(2));
  });

  test('printing voucher is retired, but its old saved stack still loads', () {
    final original = CampusRun.fresh(9)..consumables['printing_voucher'] = 2;
    final run = CampusRun.fromJson(original.toJson());
    expect(run.consumables['printing_voucher'], 2);
    expect(CampusShopEngine.purchase(run, 'printing_voucher'), isFalse);
    expect(CampusShopEngine.grantItem(run, 'printing_voucher'), isFalse);
    expect(CampusShopEngine.refreshWeeklyOffers(run).map((item) => item.id),
        isNot(contains('printing_voucher')));
    expect(campusDirectedDropPools.values.expand((ids) => ids),
        isNot(contains('printing_voucher')));
    expect(campusSurpriseDropPool, isNot(contains('printing_voucher')));
  });
}
