import 'package:dku_amcs_os_simulator/domain/engine/campus_invariants.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('controller boots and saves a dispatched action through its repository',
      () async {
    final repository = InMemorySaveRepository();
    final controller = GameController(repository: repository);
    addTearDown(controller.dispose);
    await controller.boot();
    expect(controller.loadError, isNull);
    expect(
        await controller.dispatch(GameAction.campus, {
          'action': 'start',
          'studentName': 'Ruo',
          'seed': 306,
        }),
        isTrue);
    final persisted = await repository.load();
    expect(persisted.campus?.seed, 306);
    expect(persisted.campus?.studentName, 'Ruo');
    expect(persisted.toJson(), controller.save!.toJson());
    expect(persisted.toJson(), isNot(contains('run')));
  });

  test('campus invariants reject invalid combo and leaked settlement keys', () {
    final run = CampusRun.fresh(306);
    assertCampusRunInvariants(run);
    run.flowCombo = 999;
    expect(
        () => assertCampusRunInvariants(run), throwsA(isA<AssertionError>()));
    run.flowCombo = 0;
    for (final key in [
      'lastActionGain',
      'lastActionEnergyCost',
      'pendingSparkRoll',
      'lastSparkChance',
      'sparkBase:tech',
      'sparkGain:money'
    ]) {
      run.roguelikeCounters[key] = 0;
      expect(
          () => assertCampusRunInvariants(run), throwsA(isA<AssertionError>()));
      run.roguelikeCounters.remove(key);
    }
  });
}
