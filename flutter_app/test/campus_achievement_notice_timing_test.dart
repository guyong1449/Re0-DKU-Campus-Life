import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_notice_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('achievement notices finish after the shorter per-line time', (
    tester,
  ) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: buildCampusWeekNoticeStrip(
            key: const ValueKey('test-achievement-notice'),
            label: 'achievement-unlock-strip',
            lines: const [
              (icon: Icons.star, color: Colors.amber, text: 'First', detail: null, detailWidget: null),
              (icon: Icons.star, color: Colors.amber, text: 'Second', detail: null, detailWidget: null),
            ],
            onFinished: () => finished = true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2400));
    expect(finished, isFalse);
    await tester.pump(const Duration(milliseconds: 250));
    expect(finished, isTrue);
  });
}
