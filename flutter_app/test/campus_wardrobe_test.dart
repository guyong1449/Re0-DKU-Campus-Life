import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_expression.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('old saves and new portrait choices round-trip', () {
    final old = {'character': 'blond', 'hoodie': 'forest', 'scarf': 'caramel'};
    expect(CampusAppearance.fromJson(old).toJson(), old);
    final mixed = {
      ...old,
      'hair': 'waves',
      'outerwear': 'denim',
      'restingFace': 'moved',
      'portraitLook': 'm07White',
      'portraitFrame': 'h',
    };
    expect(CampusAppearance.fromJson(mixed).toJson(), mixed);
    expect(
        CampusAppearance.fromJson({
          ...old,
          'hair': 'unknown',
          'outerwear': 'missing',
          'restingFace': 'unknown',
          'portraitLook': 'unknown',
          'portraitFrame': 'h',
        }).toJson(),
        old);
  });

  test('all 21 authored looks bundle their original A–H variations', () {
    expect(CampusPortraitLook.values, hasLength(21));
    for (final look in CampusPortraitLook.values) {
      for (final frame in CampusPortraitFrame.values) {
        final path = look.asset(frame);
        expect(File(path).existsSync(), isTrue, reason: path);
        final result = look.resultAsset(frame);
        expect(File(result).existsSync(), isTrue, reason: result);
      }
    }
  });

  test('every portrait greets with its audited smile frame', () {
    for (final look in CampusPortraitLook.values) {
      expect(look.welcomeSmileFrame,
          isNot(look.frameForMood(CampusPortraitMood.neutral)),
          reason: look.name);
      expect(look.frameFor(CampusExpression.smile), look.welcomeSmileFrame);
      expect(look.frameFor(CampusExpression.resignedSmile),
          look.welcomeSmileFrame);
    }
    expect(CampusPortraitLook.f03.welcomeSmileFrame, CampusPortraitFrame.a);
    expect(
        CampusPortraitLook.f09White.welcomeSmileFrame, CampusPortraitFrame.h);
  });

  test('shared expression numbers resolve to each look’s closest frame', () {
    const expressions = {
      1: CampusExpression.neutral,
      2: CampusExpression.smile,
      3: CampusExpression.happyLaugh,
      4: CampusExpression.tired,
      5: CampusExpression.sad,
      6: CampusExpression.angry,
      7: CampusExpression.surprised,
    };
    expect(CampusPortraitMood.fromNumber(0), isNull);
    expect(CampusPortraitMood.fromNumber(8), isNull);
    for (final entry in expressions.entries) {
      final mood = CampusPortraitMood.fromNumber(entry.key)!;
      expect(CampusPortraitMood.fromExpression(entry.value), mood);
      for (final look in CampusPortraitLook.values) {
        expect(look.frameFor(entry.value), look.frameForMood(mood));
        final asset = look.assetForMood(mood);
        expect(File(asset).existsSync(), isTrue, reason: asset);
      }
    }
    const surprise = CampusPortraitMood.surprised;
    expect(
        CampusPortraitLook.f04.frameForMood(surprise), CampusPortraitFrame.b);
    expect(CampusPortraitLook.m07Black.frameForMood(surprise),
        CampusPortraitFrame.g);
  });

  test(
      'signed changes pick distinct reactions and keep critical fatigue visible',
      () {
    expect(
        campusDeltaExpression({'academic': 10}), CampusExpression.triumphant);
    expect(campusDeltaExpression({'research': 4}), CampusExpression.focused);
    expect(campusDeltaExpression({'life': 7}), CampusExpression.moved);
    expect(campusDeltaExpression({'energy': 3}), CampusExpression.refreshed);
    expect(campusDeltaExpression({'energy': -3}), CampusExpression.tired);
    expect(campusDeltaExpression({'academic': -6}), CampusExpression.dismayed);
    expect(
        campusDeltaExpression({'energy': -3, 'research': 10}, energyAfter: 4),
        CampusExpression.tired);
    expect(
        campusDeltaExpression({'energy': -1, 'research': 10}, energyAfter: 7),
        CampusExpression.triumphant);
    expect(campusDeltaExpression({'academic': 0}), CampusExpression.neutral);

    final run = CampusRun(7)
      ..ledger = [('late:course:CS306', 'academic', -6)]
      ..lastMetricChange = {'academic': 4};
    expect(campusWeekReaction(run, character: CampusCharacter.brunet),
        CampusExpression.dismayed);
  });

  testWidgets(
      'a chosen character smiles before saving without changing the resting face',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    CampusAppearance? saved;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Scaffold(body: Builder(builder: (context) {
        return TextButton(
          onPressed: () async => saved = await chooseCampusAppearance(
            context,
            const CampusAppearance(
              portraitLook: CampusPortraitLook.m07White,
              portraitFrame: CampusPortraitFrame.h,
              character: CampusCharacter.blond,
              hair: CampusHair.waves,
              outerwear: CampusOuterwear.denim,
              scarf: CampusScarf.caramel,
              restingFace: CampusExpression.smile,
            ),
            starting: false,
          ),
          child: const Text('Open wardrobe'),
        );
      })),
    ));
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('wardrobe-look:m03')));
    await tester.pumpAndSettle();
    final wardrobe = find.byKey(const ValueKey('wardrobe-page'));
    final save =
        find.descendant(of: wardrobe, matching: find.byType(FilledButton));
    await tester.tap(save);
    await tester.pump();
    expect(saved, isNull);
    final greeting = find.descendant(
      of: find.byKey(const ValueKey('wardrobe-greeting')),
      matching: find.byKey(const ValueKey('wata-result:m03')),
    );
    expect(
      (tester.widget<Image>(greeting).image as AssetImage).assetName,
      'assets/ui/wataokiba/result/m03-g.png',
    );
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(saved!.portraitLook, CampusPortraitLook.m03);
    expect(saved!.portraitFrame, CampusPortraitFrame.a);
    expect(saved!.hair, CampusHair.waves);
    expect(saved!.outerwear, CampusOuterwear.denim);
    expect(saved!.restingFace, CampusExpression.smile);
    expect(tester.takeException(), isNull);
  });
}
