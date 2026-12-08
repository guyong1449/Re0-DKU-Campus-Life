import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every welcome smile has both asset sizes and the default is m16-f', () {
    const look = CampusPortraitLook.m16;
    expect(look.welcomeSmileFrame, CampusPortraitFrame.f);
    expect(campusReactionFrame(look, CampusExpression.smile),
        CampusPortraitFrame.f);
    expect(campusReactionFrame(look, CampusExpression.laugh),
        CampusPortraitFrame.g);
    expect(
        look.welcomeSmileFrame, isNot(look.frameFor(CampusExpression.neutral)));
    for (final look in CampusPortraitLook.values) {
      expect(File(look.asset(look.welcomeSmileFrame)).existsSync(), isTrue);
      expect(
          File(look.resultAsset(look.welcomeSmileFrame)).existsSync(), isTrue);
    }
  });

  test('every usable open and closed mouth pose has complete offline art', () {
    for (final look in CampusPortraitLook.values) {
      for (final frame in CampusPortraitFrame.values) {
        if (look.idleBlinkFrame == null) {
          expect(look.hasPreparedBlink(frame), isFalse);
          expect(look.hasPreparedOpenEyes(frame), isFalse);
          continue;
        }
        final closed = !look.isClosedEyeFrame(frame);
        expect(look.hasPreparedBlink(frame), closed);
        for (final (full, result) in [
          (false, false),
          (false, true),
          if (look.hasFullPortrait(frame)) (true, false),
        ]) {
          final f = File(look.preparedEyeAsset(frame,
              closed: closed, fullBody: full, resultFraming: result));
          expect(f.existsSync(), isTrue, reason: f.path);
        }
      }
    }
    expect(CampusPortraitLook.m07White.happyPortraitFrames,
        {CampusPortraitFrame.a, CampusPortraitFrame.b});
    expect(CampusPortraitLook.m07Black.happyPortraitFrames,
        {CampusPortraitFrame.a, CampusPortraitFrame.b});
    expect(CampusPortraitLook.m16.happyPortraitFrames,
        {CampusPortraitFrame.f, CampusPortraitFrame.g});
  });

  testWidgets('a blinking portrait only changes expression on the fourth beat',
      (tester) async {
    const look = CampusPortraitLook.f03;
    const normal = CampusPortraitFrame.a;
    await _mountIdlePortrait(tester, look, normal);
    expect(_idleFrame(tester), normal);
    var elapsed = 0;
    Future<void> at(int ms) async {
      await tester.pump(Duration(milliseconds: ms - elapsed));
      elapsed = ms;
    }

    CampusPortraitAssetPose pose() =>
        tester.widget<CampusPortrait>(find.byType(CampusPortrait)).assetPose;
    for (final start in [1950, 3500]) {
      await at(start + 50);
      expect(_idleFrame(tester), normal);
      expect(pose(), CampusPortraitAssetPose.blink);
      await at(start + 200);
      expect(_idleFrame(tester), normal);
      expect(pose(), CampusPortraitAssetPose.original);
    }
    await at(4100);
    expect(_idleFrame(tester), normal);
    await at(4900);
    expect(_idleFrame(tester), normal);
    await at(5100);
    expect(_idleFrame(tester), normal);
    expect(pose(), CampusPortraitAssetPose.blink);
    await at(5250);
    expect(_idleFrame(tester), normal);
    await at(6900);
    final fourthBeat = _idleFrame(tester);
    expect(fourthBeat, isNot(normal));
    expect(look.happyPortraitFrames, contains(fourthBeat));
    await at(7300);
    expect(_idleFrame(tester), fourthBeat);
    await at(7999);
    expect(_idleFrame(tester), fourthBeat);
    await at(8000);
    expect(_idleFrame(tester), normal);
    await at(8800 + 2000);
    expect(_idleFrame(tester), normal);
    expect(pose(), CampusPortraitAssetPose.blink);
    await at(8800 + 4100);
    expect(_idleFrame(tester), normal);
  });

  testWidgets('non-blinking looks change every 4.4 s and hold for 2.6 s',
      (tester) async {
    const normal = CampusPortraitFrame.g;
    for (final (look, alternatives) in [
      (CampusPortraitLook.m03, {CampusPortraitFrame.a, CampusPortraitFrame.f}),
      (CampusPortraitLook.f04, {CampusPortraitFrame.d, CampusPortraitFrame.e}),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _mountIdlePortrait(tester, look, normal);
      var elapsed = 0;
      Future<void> at(int ms) async {
        await tester.pump(Duration(milliseconds: ms - elapsed));
        elapsed = ms;
        expect(
            tester
                .widget<CampusPortrait>(find.byType(CampusPortrait))
                .assetPose,
            CampusPortraitAssetPose.original);
      }

      await at(4399);
      expect(_idleFrame(tester), normal);
      await at(4400);
      final first = _idleFrame(tester);
      expect(alternatives, contains(first));
      await at(6999);
      expect(_idleFrame(tester), first);
      await at(7000);
      expect(_idleFrame(tester), normal);
      await at(8799);
      expect(_idleFrame(tester), normal);
      await at(8800);
      final second = _idleFrame(tester);
      expect(alternatives, contains(second));
      expect(second, isNot(first));
      await at(11399);
      expect(_idleFrame(tester), second);
      await at(11400);
      expect(_idleFrame(tester), normal);
      await at(13200);
      expect(_idleFrame(tester), first);
    }
  });

  test('custom open-mouth defaults still enter the no-blink expression cycle',
      () {
    const normal = CampusPortraitFrame.b;
    for (final look in [CampusPortraitLook.m03, CampusPortraitLook.f04]) {
      final cycle = CampusPortraitIdleCycle();
      expect(cycle.pose(look, normal, 4399),
          (normal, CampusPortraitAssetPose.original));
      final (frame, pose) = cycle.pose(look, normal, 4400);
      expect(frame, isNot(normal));
      expect(pose, CampusPortraitAssetPose.original);
      expect(cycle.pose(look, normal, 7000),
          (normal, CampusPortraitAssetPose.original));
    }
  });

  testWidgets('reduced motion keeps a head tap from starting effects',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(
          child: CampusHalfPortrait(
            size: 160,
            headshot: true,
            appearance: CampusAppearance(portraitLook: CampusPortraitLook.m16),
          ),
        ),
      ),
    ));
    await tester
        .tap(find.byKey(const ValueKey('campus-half-portrait-head-hit')));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('campus-portrait-idle-fx')), findsNothing);
    expect(find.byKey(const ValueKey('campus-portrait-tap-fx')), findsNothing);
    expect(
        tester
            .widget<Transform>(
                find.byKey(const ValueKey('campus-portrait-idle-transform')))
            .transform
            .isIdentity(),
        isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'only the large onboarding portrait blinks; every selection tile is static',
      (tester) async {
    const look = CampusPortraitLook.m16;
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: CampusOnboardingFlow(
        initialAppearance: const CampusAppearance(portraitLook: look),
        onComplete: (_) {},
      ),
    ));
    await tester.pump();

    CampusPortrait preview(String key) => tester.widget<CampusPortrait>(
          find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(CampusPortrait)),
        );
    const main = 'onboarding-preview:m16';
    const tile = 'onboarding-look:m16';
    final grid = find.byKey(const ValueKey('onboarding-character-grid'));
    expect(find.descendant(of: grid, matching: find.byType(CampusHalfPortrait)),
        findsNothing);
    expect(preview(main).frame, look.welcomeSmileFrame);
    expect(preview(tile).frame, look.welcomeSmileFrame);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(preview(main).frame, look.welcomeSmileFrame);
    expect(preview(main).assetPose, CampusPortraitAssetPose.blink);
    expect(preview(tile).frame, look.welcomeSmileFrame);
    expect(preview(tile).assetPose, CampusPortraitAssetPose.original);
    await tester.pump(const Duration(milliseconds: 4900));
    expect(preview(main).frame, isNot(look.welcomeSmileFrame));
    expect(preview(tile).frame, look.welcomeSmileFrame);
    expect(preview(tile).assetPose, CampusPortraitAssetPose.original);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large portraits use a small whole-portrait sway and backdrop',
      (tester) async {
    const base = CampusPortraitFrame.a;
    await _mountIdlePortrait(tester, CampusPortraitLook.f03, base);
    final transform =
        find.byKey(const ValueKey('campus-portrait-idle-transform'));
    expect(
        find.byKey(const ValueKey('campus-portrait-idle-fx')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 950));
    final matrix = tester.widget<Transform>(transform).transform;
    expect(matrix.entry(1, 0).abs(), greaterThan(.001));
    expect(matrix.entry(1, 0).abs(), lessThan(.009));
    expect((matrix.entry(1, 1) - 1).abs(), lessThan(.003));
    expect(_idleFrame(tester), base);
  });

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
    for (final look in CampusPortraitLook.values) {
      for (final expression in reached) {
        final frame = campusReactionFrame(look, expression);
        expect(File(look.asset(frame)).existsSync(), isTrue,
            reason: '${look.name}/${expression.name}');
        expect(File(look.resultAsset(frame)).existsSync(), isTrue,
            reason: '${look.name}/${expression.name} result crop');
      }
    }
  });
}

Future<void> _mountIdlePortrait(
  WidgetTester tester,
  CampusPortraitLook look,
  CampusPortraitFrame normal,
) async {
  await tester.pumpWidget(MaterialApp(
    home: Center(
      child: CampusHalfPortrait(
        size: 160,
        headshot: true,
        appearance: CampusAppearance(portraitLook: look, idleFaceFrame: normal),
      ),
    ),
  ));
  await tester.pump();
}

CampusPortraitFrame _idleFrame(WidgetTester tester) =>
    tester.widget<CampusPortrait>(find.byType(CampusPortrait)).frame!;
