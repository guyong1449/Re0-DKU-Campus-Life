import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scene pacing shortens after each source is seen', () {
    expect(campusEventTotalDuration(4400), const Duration(seconds: 4));
    expect(campusEventTotalDuration(4400, occurrence: 2),
        const Duration(seconds: 3));
    expect(campusEventTotalDuration(4400, occurrence: 3),
        const Duration(milliseconds: 1800));
    expect(campusEventTotalDuration(4400) - campusEventDuration(4400),
        const Duration(seconds: 1));
    expect(campusEventTotalDuration(4400, reduced: true),
        const Duration(milliseconds: 180));

    final run = CampusRun.fresh(306);
    expect(run.markSceneSeen('lab'), 1);
    expect(run.markSceneSeen('lab'), 2);
    expect(run.markSceneSeen('lab'), 3);
    expect(run.sceneSeenCount('lab'), 3);
    expect(run.sceneSeenCount('peerMeal'), 0);
  });
}
