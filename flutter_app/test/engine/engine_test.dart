import 'package:flutter_test/flutter_test.dart';
import 'package:dku_amcs_os_simulator/domain/engine/ending_engine.dart';

void main() {
  test('Kernel Panic takes highest precedence over Perfect GPA', () {
    final ending = EndingEvaluator.evaluate(
      sanity: 0,
      cumulativeGpa: 4.0,
      avgSleep: 80,
      hasAnyF: false,
      academicWarnings: 0,
      canteenEvents: 0,
      declinedTrack: false,
      seenEventCount: 15,
      hasGraduatedBefore: true,
    );
    expect(ending, EndingType.kernelPanic);
  });
}
