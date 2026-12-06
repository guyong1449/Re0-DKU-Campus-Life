import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all authored expression aliases are reachable in their story context',
      () {
    final reached = <CampusExpression>{};
    for (final scene in [
      'lab',
      'date',
      'campus',
      'competition-game',
      'rival',
      'crisis'
    ]) {
      for (final beat in CampusFaceBeat.values) {
        for (var seed = 0; seed < 30; seed++) {
          reached.add(campusReactionFace(scene, '', beat, seed));
        }
      }
    }
    expect(reached, CampusExpression.values.toSet());
  });
}
