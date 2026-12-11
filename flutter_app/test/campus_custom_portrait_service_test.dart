import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/services/campus_custom_portrait_service.dart';
import 'package:dku_amcs_os_simulator/domain/services/campus_photo_white_balance.dart';
import 'package:dku_amcs_os_simulator/domain/services/campus_portrait_pack.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'portrait pack preserves the crop and chibi, skips repeats and rolls back',
      (tester) async {
    await tester.runAsync(() async {
      final directory =
          await Directory.systemTemp.createTemp('campus-pack-test-');
      try {
        Future<File> makeImage(String name, int width, int height) async {
          final recorder = ui.PictureRecorder();
          Canvas(recorder).drawColor(const Color(0xff8a3428), BlendMode.src);
          final picture = recorder.endRecording();
          final image = await picture.toImage(width, height);
          try {
            final bytes =
                await image.toByteData(format: ui.ImageByteFormat.png);
            return await File('${directory.path}/$name').writeAsBytes(
              bytes!.buffer
                  .asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
            );
          } finally {
            image.dispose();
            picture.dispose();
          }
        }

        final avatar = await makeImage('avatar.png', 512, 512);
        final bust = await makeImage('bust.png', 600, 800);
        final original = await makeImage('source.png', 410, 450);
        const sprite = CampusSpriteCustomization(
          hairStyle: 'sideBraid',
          skinColorHex: 0xff885421,
          glasses: true,
          glassesShape: CampusGlassesShape.square,
        );
        final portrait = CampusCustomPortrait(
          avatarPath: avatar.path,
          bustPath: bust.path,
          sourcePath: original.path,
          label: '校友',
          paletteColors: CampusCustomPortraitService.defaultEditorialPalette,
          generatedSprite: sprite,
        );
        final file = File('${directory.path}/sample.campuspack');
        await CampusPortraitPack.write(file, name: '示例', portraits: [portrait]);
        final json = await file.readAsString();
        expect(json, isNot(contains(portrait.sourcePath)));
        final (_, extracted) = await CampusPortraitPack.extract(
          file,
          directory,
          existingEntries: {},
        );
        final item = extracted.single;
        expect(item.label, '校友');
        expect(item.packName, '示例');
        expect(item.generatedSprite, sprite);
        final renamed = await original.copy('${directory.path}/same-bits.jpg');
        final matched = await CampusCustomPortraitService.matchPortraitSource(
          renamed.path,
          library: extracted,
        );
        expect(matched?.generatedSprite, sprite);
        expect(matched?.sourcePath, renamed.path);
        expect(
          await CampusCustomPortraitService.matchPortraitSource(
            bust.path,
            library: extracted,
          ),
          isNull,
        );
        expect(
          await CampusCustomPortraitService.matchPortraitSource(
            renamed.path,
            library: [...extracted, item],
          ),
          isNull,
        );
        expect(item.paletteColors, portrait.paletteColors);
        expect(await File(item.avatarPath).readAsBytes(),
            await avatar.readAsBytes());
        expect(
            await File(item.bustPath).readAsBytes(), await bust.readAsBytes());
        final (repeatedOutput, repeatedItems) =
            await CampusPortraitPack.extract(
          file,
          directory,
          existingEntries: {item.packEntryKey!: item},
        );
        expect(repeatedOutput, isNull);
        expect(repeatedItems, isEmpty);

        final legacy = CampusCustomPortrait(
          avatarPath: item.avatarPath,
          bustPath: item.bustPath,
          sourcePath: '',
          paletteColors: item.paletteColors,
          packEntryKey: item.packEntryKey,
        );
        final (upgradedOutput, upgradedItems) =
            await CampusPortraitPack.extract(
          file,
          directory,
          existingEntries: {item.packEntryKey!: legacy},
        );
        expect(upgradedOutput, isNull);
        expect(upgradedItems.single.sourceDigest, item.sourceDigest);
        expect(upgradedItems.single.avatarPath, legacy.avatarPath);

        final raw = jsonDecode(json) as Map<String, dynamic>;
        raw['revision'] = 2;
        await file.writeAsString(jsonEncode(raw));
        final (revisionOutput, revisionItems) =
            await CampusPortraitPack.extract(
          file,
          directory,
          existingEntries: {item.packEntryKey!: item},
        );
        expect(revisionOutput, isNotNull);
        expect(revisionItems.single.packRevision, 2);
        expect(revisionItems.single.avatarPath, isNot(item.avatarPath));

        final entries = raw['entries'] as List<dynamic>;
        final broken = Map<String, dynamic>.from(entries.single as Map)
          ..['id'] = 'broken'
          ..['avatar'] = base64Encode([1, 2, 3]);
        entries.add(broken);
        await file.writeAsString(jsonEncode(raw));
        final before = directory.listSync().length;
        await expectLater(
          CampusPortraitPack.extract(file, directory, existingEntries: {}),
          throwsFormatException,
        );
        expect(directory.listSync().length, before);
      } finally {
        await directory.delete(recursive: true);
      }
    });
  });

  test('white balance reduces a neutral colour cast and preserves luminance',
      () {
    final balance = CampusPhotoWhiteBalance.estimate(
      List.generate(640, (i) => [208, 221, 238, 255][i % 4]),
      knownReference: true,
    );
    const reference = Color(0xffd0ddee);
    final result = balance.apply(reference);
    expect((result.b - result.r).abs(),
        lessThan((reference.b - reference.r).abs()));
    expect(
        result.computeLuminance(), closeTo(reference.computeLuminance(), .025));
    final saturated = CampusPhotoWhiteBalance.estimate(
      List.generate(640, (i) => [33, 111, 201, 255][i % 4]),
    );
    expect(saturated, same(CampusPhotoWhiteBalance.identity));
    final wall = CampusPhotoWhiteBalance.fromNeutralReference(
      List.generate(640, (i) => [168, 170, 159, 255][i % 4]),
    );
    final correctedWall = wall!.apply(const Color(0xffa8aa9f));
    expect((correctedWall.g - correctedWall.b).abs(), lessThan(.005));
    expect(
        CampusPhotoWhiteBalance.fromNeutralReference(
          List.generate(640, (i) => [40, 125, 215, 255][i % 4]),
        ),
        isNull);
    final brightened = balance.withExposure(.85).apply(reference);
    expect(
        brightened.computeLuminance(), greaterThan(result.computeLuminance()));
    expect(balance.withExposure(0), same(balance));
  });

  testWidgets(
      'automatic photo balance needs two agreeing references beside the face',
      (tester) async {
    await tester.runAsync(() async {
      const warmGray = Color(0xffddd2c0);
      const coolGray = Color(0xffc2d2e0);
      const face = CampusPortraitFeatures(
        face: Rect.fromLTRB(.32, .15, .68, .57),
      );
      const avatar = Rect.fromLTWH(0, 0, 200, 200);
      for (final (right, shouldCorrect) in [
        (warmGray, true),
        (coolGray, false),
        (const Color(0xffae5a37), false),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawColor(warmGray, BlendMode.src);
        canvas.drawRect(const Rect.fromLTRB(130, 0, 200, 200),
            Paint()..color = right);
        canvas.drawRect(const Rect.fromLTRB(64, 30, 136, 114),
            Paint()..color = const Color(0xffb67660));
        canvas.drawRect(const Rect.fromLTRB(0, 124, 200, 200),
            Paint()..color = coolGray);
        final picture = recorder.endRecording();
        final image = await picture.toImage(200, 200);
        try {
          final result = await CampusCustomPortraitService.estimatePhotoWhiteBalance(
            image, bustRect: avatar, avatarRect: avatar, features: face,
          );
          if (shouldCorrect) {
            final corrected = result.apply(warmGray);
            expect((corrected.r - corrected.b).abs(),
                lessThan((warmGray.r - warmGray.b).abs()));
            expect(corrected.computeLuminance(),
                closeTo(warmGray.computeLuminance(), .015));
          } else {
            expect(result, same(CampusPhotoWhiteBalance.identity));
          }
        } finally {
          image.dispose();
          picture.dispose();
        }
      }
    });
  });

  test('mixed facial light matches cheek chroma without brightening even skin', () {
    const balance = CampusPhotoWhiteBalance.identity;
    const shadowDominant = Color(0xff5c4a51);
    const litCheek = Color(0xff856559);
    const shadowCheek = Color(0xff5a4752);
    final corrected = balance.applyToSkin(shadowDominant, (litCheek, shadowCheek));
    expect(corrected.r, greaterThan(shadowDominant.r));
    expect(corrected.r, lessThan(litCheek.r));
    expect(corrected.g, greaterThan(corrected.b));
    expect(corrected.computeLuminance(), lessThan(litCheek.computeLuminance()));
    const evenTone = Color(0xff55362c);
    expect(balance.applyToSkin(evenTone, (const Color(0xff493126), evenTone)),
        evenTone);
    // A diffuse shadow with the same chromaticity is a brightness difference.
    expect(balance.applyToSkin(evenTone,
        (const Color(0xff815441), const Color(0xff533629))), evenTone);
  });

  testWidgets(
      'illustration face keeps the painted skin fill at both light and dark tones',
      (tester) async {
    await tester.runAsync(() async {
      for (final cheek in [const Color(0xfffcf1d5), const Color(0xff956440)]) {
        const crop = Rect.fromLTWH(0, 0, 64, 64);
        const features = CampusPortraitFeatures(
          face: Rect.fromLTRB(.125, .125, .875, .875),
        );
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawColor(const Color(0xff3f3146), BlendMode.src);
        canvas.drawRect(
            const Rect.fromLTRB(19, 32, 46, 47), Paint()..color = cheek);
        final picture = recorder.endRecording();
        final source = await picture.toImage(64, 64);
        try {
          final sprite =
              await CampusCustomPortraitService.generateSpriteFromImage(
            source,
            avatarRect: crop,
            bustRect: crop,
            features: features,
            editorialPalette:
                CampusCustomPortraitService.defaultEditorialPalette,
          );
          expect(sprite.skinColorHex, cheek.toARGB32());
        } finally {
          source.dispose();
          picture.dispose();
        }
      }
    });
  });

  testWidgets('photo skin samples the face and preserves deep tones',
      (tester) async {
    await tester.runAsync(() async {
      const crop = Rect.fromLTWH(0, 0, 64, 64);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, crop);
      canvas.drawColor(const Color(0xffc8d2da), BlendMode.src);
      canvas.drawRect(
        const Rect.fromLTRB(13, 33, 51, 62),
        Paint()..color = const Color(0xffd88763),
      );
      canvas.drawOval(
        const Rect.fromLTRB(23, 11, 43, 35),
        Paint()..color = const Color(0xff694236),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(64, 64);
      try {
        final sprite =
            await CampusCustomPortraitService.generateSpriteFromImage(
          image,
          avatarRect: crop,
          bustRect: crop,
          editorialPalette: CampusCustomPortraitService.defaultEditorialPalette,
          photoMode: true,
        );
        final skin = Color(sprite.skinColorHex!);
        expect(skin.r, closeTo(0x69 / 255, .06));
        expect(skin.g, closeTo(0x42 / 255, .06));
        expect(skin.b, closeTo(0x36 / 255, .06));
        expect(sprite.irisColorHex, 0xff4a403b);
        expect(sprite.isWoman, isNull);
      } finally {
        image.dispose();
        picture.dispose();
      }
    });
  });

  test('gray correction needs similar face lightness and preserves skin depth', () {
    const balance = CampusPhotoWhiteBalance.identity;
    const gray = Color(0xffb3aaad);
    const reference = Color(0xffc8a590);
    final clean = balance.reduceGraySkin(gray, const [reference]);
    expect(clean.r - clean.b, greaterThan(gray.r - gray.b));
    expect((clean.r - gray.r).abs(), lessThan(.051));
    double luma(Color c) => .2126 * c.r + .7152 * c.g + .0722 * c.b;
    expect(luma(clean), closeTo(luma(gray), .004));

    // Very fair, deep, and already colourful samples retain their exact swatch.
    for (final skin in const [Color(0xfff6f0eb), Color(0xff5c4a51), Color(0xff8b5136), Color(0xffe9cac2)]) {
      expect(balance.reduceGraySkin(skin, const [reference]), skin);
    }
    expect(balance.reduceGraySkin(gray, const [Color(0xff855638)]), gray);
    expect(balance.reduceGraySkin(gray, const []), gray);
  });

  test('known male auto styles need actual extended hair for a low silhouette', () {
    expect(CampusSpriteHairGroup.suggest('curtainBob', targetIsWoman: false), 'softPart');
    expect(
      CampusSpriteHairGroup.suggest('curtainBob', targetIsWoman: false, hasExtendedHair: true),
      'curtainBob',
    );
    expect(CampusSpriteHairGroup.suggest('curtainBob', targetIsWoman: true), 'curtainBob');
    expect(CampusSpriteHairGroup.suggest('longSweep', targetIsWoman: false), 'longSweep');
  });

  testWidgets(
      'landmarks choose the subject and calibrated colours survive export',
      (tester) async {
    await tester.runAsync(() async {
      const bounds = Rect.fromLTWH(0, 0, 120, 120);
      final recorder = ui.PictureRecorder();
      Canvas(recorder, bounds)
          .drawColor(const Color(0xffecebf2), BlendMode.src);
      final image = await recorder.endRecording().toImage(120, 120);
      try {
        const features = CampusPortraitFeatures(
          face: Rect.fromLTRB(.62, .22, .78, .39),
          skin: 0xff9a654e,
          hair: 0xff20201d,
          iris: 0xff443a36,
          hairStyle: 'crewCut',
          glasses: true,
          litSkin: 0xffb77b60,
          faceLighting: CampusFaceLighting.side,
          clothesColor: 0xff1e2338,
          facialHair: CampusFacialHair.fullBeard,
        );
        final (avatar, bust) =
            await CampusCustomPortraitService.initialCropRects(
          image,
          photoMode: true,
          features: features,
        );
        expect(avatar.center.dx, greaterThan(70));
        expect(bust.contains(features.faceIn(image).center), isTrue);
        final balance = CampusPhotoWhiteBalance.identity.withExposure(.3);
        Future<CampusSpriteCustomization> generate(bool? targetIsWoman) =>
            CampusCustomPortraitService.generateSpriteFromImage(
              image,
              avatarRect: avatar,
              bustRect: bust,
              photoMode: true,
              whiteBalance: balance,
              features: features,
              targetIsWoman: targetIsWoman,
            );

        final sprite = await generate(false);
        expect(sprite.skinColorHex, balance.apply(const Color(0xffb77b60)).toARGB32());
        expect(sprite.hairColorHex, 0xff20201d);
        expect(sprite.shirtColorHex, 0xff1e2338);
        expect(sprite.irisColorHex, balance.apply(const Color(0xff443a36)).toARGB32());
        expect(sprite.hairStyle, 'crewCut');
        expect(sprite.glasses, isTrue);
        expect(sprite.facialHair, CampusFacialHair.shortBeard);
        expect(CampusSpriteCustomization.tryFromJson(sprite.toJson()), sprite);
        expect((await generate(true)).hairStyle, 'neat');
        expect((await generate(null)).hairStyle, 'neat');
      } finally {
        image.dispose();
      }
    });
  });
}
