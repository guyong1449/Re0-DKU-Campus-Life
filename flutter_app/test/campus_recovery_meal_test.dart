import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('paid meals recover energy without costing energy and reset on rest', () {
    var run = CampusRun.fresh(15, campaignWeeks: 24)..energy = 30..money = 100;
    CampusRoguelikeEngine.performAction(run, 'meal', settlement: const CampusActionSettlement(meal: CampusRecoveryMeal.canteen));
    expect(run.energy, greaterThan(30));
    expect(run.money, lessThan(100));
    expect(CampusRoguelikeEngine.actionEnergyCost(run, 'meal', meal: CampusRecoveryMeal.canteen), 0);
    run = CampusRun.fromJson(run.toJson());
    CampusRoguelikeEngine.performAction(run, 'rest');
    expect(CampusRoguelikeEngine.recoveryMealsUsed(run), 0);
  });

  test('meal cannot overfill the energy cap or spend unavailable funds', () {
    final run = CampusRun.fresh(22)..energy = 96..money = 15;
    CampusRoguelikeEngine.performAction(run, 'meal', settlement: const CampusActionSettlement(meal: CampusRecoveryMeal.canteen));
    expect(run.energy, lessThanOrEqualTo(CampusRoguelikeEngine.energyMaxForRun(run)));
    expect(run.money, 0);
    expect(() => CampusRoguelikeEngine.performAction(run, 'meal', settlement: const CampusActionSettlement(meal: CampusRecoveryMeal.friends)), throwsFormatException);
  });
}
