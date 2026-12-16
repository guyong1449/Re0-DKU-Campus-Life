import 'package:archive/archive.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_batch_export.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_export.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets(
      'PNG tiles join without gaps and ZIP preserves both names and images',
      (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(Center(
      child: CampusEndingExportBoundary(
        key: key,
        child: const SizedBox(
          width: 100,
          height: 300,
          child: Column(children: [
            SizedBox(
                width: 100,
                height: 256,
                child: ColoredBox(color: Color(0xffff0000))),
            SizedBox(
                width: 100,
                height: 44,
                child: ColoredBox(color: Color(0xff0000ff))),
          ]),
        ),
      ),
    ));
    final layer = tester.renderObject<CampusEndingExportLayer>(find.byKey(key));
    await tester.runAsync(() async {
      final card = await encodeCampusEndingPng(layer, 256);
      final full = await encodeCampusEndingPng(layer, 300);
      expect(img.decodePng(card)!.height, 512);
      final report = img.decodePng(full)!;
      expect(report.width, 200);
      expect(report.height, 600);
      expect(report.getPixel(10, 511).r, 255);
      expect(report.getPixel(10, 512).b, 255);
      expect(report.getPixel(10, 599).b, 255);
      final files = {'01_卡片.png': card, '02_Long.png': full};
      final zip =
          ZipDecoder().decodeBytes(encodeCampusEndingZip(files), verify: true);
      expect(zip.length, 2);
      for (final entry in files.entries) {
        expect(zip.findFile(entry.key)!.content, entry.value);
      }
    });
  });
}
