import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_event_playback_timing.dart'
    show campusSceneResultStart;
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_scene_clock.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene_registry/approved_and_core.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene_registry/ending_specs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ending = 'ending:college_daily_life';
  test('one-way scenes use the full authored interval and hold', () {
    for (final spec in [
      approvedAndCore['rainyHallwayDoor']!,
      approvedAndCore['dormCurtainMorning']!,
      campusEndingSpecs[ending]!,
    ]) {
      final seconds = spec.primaryMotionMilliseconds / 1000;
      expect(campusLiveForwardProgress(spec, 0), 0);
      expect(campusLiveForwardProgress(spec, seconds / 2), closeTo(.5, 1e-9));
      expect(campusLiveForwardProgress(spec, seconds - .4), lessThan(1));
      expect(campusLiveForwardProgress(spec, seconds), 1);
      expect(campusLiveForwardProgress(spec, seconds + 1), 1);
    }
  });

  testWidgets(
      'ending keeps the last ambient sample and exports the same highlight',
      (tester) async {
    final spec = campusEndingSpecs[ending]!;
    Widget scene(bool active) => MaterialApp(
            home: Center(
                child: SizedBox(
          width: 300,
          height: 128,
          child: CampusLiveEventViewport(
            task: const CampusTask(ending, ('', ''), ('', ''), 'life', 0, 0),
            spec: spec,
            appearance: const CampusAppearance(),
            motion: CampusEntrance.meetAcross,
            playOnce: true,
            active: active,
          ),
        )));
    (double, double?, double) sample() {
      final dynamic painter = tester
          .widget<CustomPaint>(find
              .descendant(
                of: find.byType(CampusLiveEventViewport),
                matching: find.byType(CustomPaint),
              )
              .last)
          .painter;
      return (
        painter.timelineMilliseconds as double,
        painter.sceneAmbientPhase as double?,
        painter.progress as double
      );
    }

    final duration = (spec.primaryMotionMilliseconds * .57).round();
    await tester.pumpWidget(scene(true));
    await tester.pump(Duration(milliseconds: duration - 16));
    final before = sample();
    expect(before.$1, closeTo(duration - 16, .001));
    await tester.pump(const Duration(milliseconds: 16));
    final last = sample();
    final period = spec.ambientLoop.period.inMilliseconds;
    expect(last.$1, duration);
    expect(last.$2, closeTo((duration % period) / period, 1e-9));
    expect(
        last.$3,
        closeTo(
            campusEntranceEnd +
                .01 +
                .57 * (campusSceneResultStart - campusEntranceEnd - .02),
            1e-9));
    await tester.pump(const Duration(seconds: 1));
    expect(sample(), last);
    expect(tester.binding.transientCallbackCount, 0);

    await tester.pumpWidget(scene(false));
    expect(find.byType(CampusSceneClock), findsNothing);
    expect(sample(), last);
  });
}
