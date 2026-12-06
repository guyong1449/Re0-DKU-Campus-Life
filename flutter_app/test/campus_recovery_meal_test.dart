import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two paid meals share a weekly allowance and the third is normal social', () {
    var run = CampusRun.fresh(15, campaignWeeks: 24)..energy = 30..money = 100;
    final before = run.social;
    CampusRoguelikeEngine.performAction(run, 'meal', meal: CampusRecoveryMeal.canteen);
    expect(run.energy, 45);
    expect(run.money, 85);
    run = CampusRun.fromJson(run.toJson());
    CampusRoguelikeEngine.performAction(run, 'meal', meal: CampusRecoveryMeal.friends);
    expect(run.energy, 60);
    expect(run.money, 60);
    expect(run.social, greaterThan(before));
    final normalCost = CampusRoguelikeEngine.actionEnergyCost(run, 'meal');
    CampusRoguelikeEngine.performAction(run, 'meal', meal: CampusRecoveryMeal.friends);
    expect(run.energy, 60 - normalCost);
    expect(run.money, 60);
    expect(CampusRoguelikeEngine.recoveryMealsUsed(run), 2);
    CampusRoguelikeEngine.performAction(run, 'rest');
    expect(CampusRoguelikeEngine.recoveryMealsUsed(run), 0);
    expect(CampusRoguelikeEngine.recoveryMealPrice(run, CampusRecoveryMeal.canteen), 15);
  });

  test('meal cannot overfill the energy cap or spend unavailable funds', () {
    final run = CampusRun.fresh(22)..energy = 96..money = 15;
    CampusRoguelikeEngine.performAction(run, 'meal', meal: CampusRecoveryMeal.canteen);
    expect(run.energy, CampusRoguelikeEngine.energyMaxForRun(run));
    expect(run.money, 0);
    expect(() => CampusRoguelikeEngine.performAction(run, 'meal',
        meal: CampusRecoveryMeal.friends), throwsFormatException);
    expect(CampusRoguelikeEngine.recoveryMealsUsed(run), 1);
    expect(CampusRecoveryMeal.forSource('campusBreakfast'), CampusRecoveryMeal.other);
    expect(CampusRecoveryMeal.forSource('dateMeet'), CampusRecoveryMeal.other);
  });

  test('a mixed six-action week is playable on a normal budget', () {
    final run = CampusRun.fresh(31)..energy = 100..money = 50;
    final week = run.totalWeekPlayed;
    for (final id in ['class', 'research', 'club', 'meal', 'work', 'life']) {
      final result = CampusRoguelikeEngine.performAction(run, id,
          meal: CampusRecoveryMeal.canteen);
      expect(result.weekSettled, isFalse, reason: id);
    }
    expect(run.totalWeekPlayed, week);
    expect(run.roguelikeCounters['actionSlot'], 7);
    expect(CampusRoguelikeEngine.heavyActionEnergyCost, 16);
    expect(CampusRoguelikeEngine.lightActionEnergyCost, 12);
  });
}
