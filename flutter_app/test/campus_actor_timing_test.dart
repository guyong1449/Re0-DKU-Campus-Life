import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theatre seating uses a one-shot walk and a recurring seated sway', () {
    for (final speed in [1.0, 1.5, 2.0]) {
      const period = 5.4;
      motion(double time, int slot) =>
          campusTheatreSeatMotion(time, slot, speed: speed, period: period);
      expect(motion(.2, 0).entry, greaterThan(motion(.2, 1).entry));
      for (var slot = 0; slot < 8; slot++) {
        final seatedAt = slot * campusActorBeatGapSeconds * speed + 1.75;
        expect(motion(seatedAt, slot).entry, 1);
        expect(motion(seatedAt, slot).sway, closeTo(0, 1e-10));
        final sway = motion(seatedAt + 1, slot).sway;
        expect(sway, greaterThan(.5));
        final later = motion(seatedAt + 1 + period * 3, slot);
        expect(later.entry, 1);
        expect(later.sway, closeTo(sway, 1e-10));
      }
    }
  });

  test('actor beats are 350 ms apart in wall-clock time', () {
    for (final speed in [1.0, 1.5, 2.0]) {
      for (var slot = 1; slot < 8; slot++) {
        final a = campusActorBeatSeconds(10, slot - 1, speed: speed);
        final b = campusActorBeatSeconds(10, slot, speed: speed);
        expect((a - b) / speed, closeTo(.35, 1e-10));
      }
    }
  });

  test('all crowd slots breathe and get an individual expression beat', () {
    for (final size in [2, 6, 28]) {
      for (var slot = 0; slot < size; slot++) {
        final samples = [
          for (var t = 0; t < 100; t++)
            campusCastIdleBeat(t / 20, slot, castSize: size),
        ];
        expect(samples.any((beat) => beat.rise > 1), isTrue);
        expect(samples.any((beat) => beat.expressionBeat), isTrue);
        expect(samples.any((beat) => !beat.expressionBeat), isTrue);
      }
    }
    expect(campusCastIdleBeat(.5, 0, castSize: 2).expressionBeat, isTrue);
    expect(campusCastIdleBeat(.5, 1, castSize: 2).expressionBeat, isFalse);
  });

  test('walking has alternating strides and turns while stopped', () {
    final start = campusWalkingLoopPose(0, from: 35, to: 240);
    final turn = campusWalkingLoopPose(.5, from: 35, to: 240);
    final back = campusWalkingLoopPose(.73, from: 35, to: 240);
    final finish = campusWalkingLoopPose(1, from: 35, to: 240);
    expect(start, finish);
    expect(start.right, isTrue);
    expect(turn.x, 240);
    expect(turn.stride, 0);
    expect(turn.right, isFalse);
    expect(back.x, lessThan(turn.x));
    final strides = List.generate(35, (i) => campusWalkingLoopPose(
        .10 + i * .009, from: 35, to: 240).stride);
    expect(strides.any((step) => step > .2), isTrue);
    expect(strides.any((step) => step < -.2), isTrue);
  });

  test('photography walks in and out slowly, offset and reset offscreen', () {
    final player = campusPhotographyWorkshopWalk(3.03, guide: false);
    final guide = campusPhotographyWorkshopWalk(3.03, guide: true);
    expect(player.paused, isFalse);
    expect(guide.paused, isTrue);
    expect(campusPhotographyWorkshopWalk(4, guide: false).stride, 0);
    expect(campusPhotographyWorkshopWalk(9.1, guide: false).x, greaterThan(325));
    expect(campusPhotographyWorkshopWalk(9.2, guide: false).x, lessThan(-25));
  });

  test('bikes keep one direction and both wheel and body reset offscreen', () {
    final first = campusBayRidePose(0);
    final middle = campusBayRidePose(.25);
    final last = campusBayRidePose(.999);
    expect(first.x, lessThan(-40));
    expect(middle.x, greaterThan(first.x));
    expect(middle.bend, greaterThan(first.bend));
    expect(last.x, greaterThan(340));
    expect(last.wheel, greaterThan(middle.wheel));
    expect(campusBayRidePose(1), first);
  });

  test('skin comes from the portrait swatch, not the outfit or room', () {
    expect(campusSpriteSkin(CampusPortraitLook.f07).toARGB32(), 0xfff0d6c3);
    expect(campusSpriteSkin(CampusPortraitLook.f04).toARGB32(), 0xfff0cdbf);
  });
}
