import 'package:dku_amcs_os_simulator/domain/services/campus_custom_portrait_service.dart';
import 'package:dku_amcs_os_simulator/domain/services/campus_portrait_pack.dart';
import 'package:dku_amcs_os_simulator/platform/portrait_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets('Crops retain the source and portable packs restore once',
      (tester) async {
    await tester.runAsync(() async {
      await initializePortraitStorage();
      final root =
          await (kIsWeb ? Directory('/portraits') : Directory.systemTemp)
              .createTemp('portrait_service_');
      final temp = await Directory.systemTemp.createTemp('pick_');
      CampusCustomPortraitService.testStorageDirectoryOverride = root;
      try {
        final source = File('${temp.path}/portrait.png');
        final pixels = img.Image(width: 96, height: 128);
        img.fill(pixels, color: img.ColorRgb8(33, 99, 128));
        final png = img.encodePng(pixels);
        await source.writeAsBytes(png);
        final imported = await CampusCustomPortraitService.batchImportPortraits(
          ['${temp.path}/absent.png', source.path],
          photoMode: false,
        );
        expect(imported.single.generatedSprite, isNotNull);
        if (kIsWeb) await source.delete();
        final saved =
            (await CampusCustomPortraitService.loadPortraitLibrary()).single;
        expect(await File(saved.sourcePath).readAsBytes(), png);
        final pack = File('${temp.path}/test.campuspack');
        await CampusPortraitPack.write(pack, name: '测试', portraits: [saved]);
        await CampusCustomPortraitService.clearPortraitLibrary();
        expect(await CampusCustomPortraitService.importPortraitPack(pack), 1);
        expect(await CampusCustomPortraitService.importPortraitPack(pack), 0);
        final match = await CampusCustomPortraitService.matchPortraitSource(
            saved.sourcePath);
        expect(match?.packName, '测试');
        expect(match?.generatedSprite, saved.generatedSprite);
        await pack.writeAsString('{}');
        await expectLater(CampusCustomPortraitService.importPortraitPack(pack),
            throwsFormatException);
        expect(
            (await CampusCustomPortraitService.loadPortraitLibrary())
                .single
                .avatarPath,
            match?.avatarPath);
      } finally {
        CampusCustomPortraitService.testStorageDirectoryOverride = null;
        await temp.delete(recursive: true);
        await root.delete(recursive: true);
      }
    });
  });
}
