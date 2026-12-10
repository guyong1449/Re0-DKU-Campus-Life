import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/ui/campus_orientation_week.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';

void main() {
  testWidgets('onboarding keeps course search collapsed without a preset button',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: CampusOnboardingFlow(onComplete: (_) {}),
    ));

    Finder keyed(String key) => find.byKey(ValueKey(key));
    await tester.tap(keyed('onboarding-next-0'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1150));
    for (final _ in campusOrientationScenes) {
      await tester.tap(keyed('orientation-next'));
      await tester.pump();
    }
    await tester.tap(keyed('onboarding-next-1'));
    await tester.pump();
    await tester.tap(keyed('onboarding-next-2'));
    await tester.pump();

    expect(keyed('onboarding-course-step'), findsOneWidget);
    expect(keyed('use-major-preset'), findsNothing);
    expect(keyed('onboarding-course-tree'), findsOneWidget);
    expect(keyed('onboarding-course-search'), findsNothing);
    final search = keyed('onboarding-course-filter-toggle');
    await tester.tap(search);
    await tester.pump();
    expect(keyed('onboarding-course-search'), findsOneWidget);
    await tester.tap(search);
    await tester.pump();
    expect(keyed('onboarding-course-search'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
