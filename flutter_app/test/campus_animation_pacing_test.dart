import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('repeat multiplier is capped and the one-way pose never reverses', () {
    expect([
      for (final n in [0, 1, 2, 3, 99]) campusEventSpeedMultiplier(n)
    ], [
      1.0,
      1.0,
      1.5,
      2.0,
      2.0
    ]);
    expect(campusLiveScenePose(CampusScenePlayback.forward, .75),
        greaterThan(campusLiveScenePose(CampusScenePlayback.forward, .5)));
    expect(campusLiveScenePose(CampusScenePlayback.pingPong, .75),
        lessThan(campusLiveScenePose(CampusScenePlayback.pingPong, .5)));
    const loop = CampusAmbientLoop.breathing;
    final duration = loop.milliseconds / 1000;
    expect(campusLiveForwardProgress(loop, 0), 0);
    expect(campusLiveForwardProgress(loop, duration - .65), 1);
    expect(campusLiveForwardProgress(loop, duration * 3), 1);
    expect(campusSportLaneX(.999, right: true), greaterThan(300));
    expect(campusSportLaneX(0, right: true), lessThan(0));
  });

  test('scene pacing shortens after each source is seen', () {
    expect(campusEventTotalDuration(4400), const Duration(seconds: 4));
    expect(campusEventTotalDuration(4400, occurrence: 2),
        const Duration(microseconds: 2666667));
    expect(campusEventTotalDuration(4400, occurrence: 3),
        const Duration(seconds: 2));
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
