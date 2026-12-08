import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_fx_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mood marks fade independently and clear before the next cycle', () {
    expect(campusSettlementMarkOpacity(.4, .5, 2.38), 0);
    expect(campusSettlementMarkOpacity(.74, .5, 2.38), closeTo(1, .0001));
    expect(campusSettlementMarkOpacity(2.3, .5, 2.38), lessThan(.25));
    expect(campusSettlementMarkOpacity(3.4, .5, 2.38), 0);
    expect(campusSettlementMarkOpacity(.4, .24, 1.95), greaterThan(0));
    expect(campusSettlementMarkOpacity(.4, .94, 1.73), 0);
  });

  testWidgets('reduced motion hides the added outcome marks', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: CampusSettlementMoodLayer(miss: true),
      ),
    ));
    expect(find.descendant(of: find.byType(CampusSettlementMoodLayer),
      matching: find.byType(CustomPaint)), findsNothing);
  });
}
