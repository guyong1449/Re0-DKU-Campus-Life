import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_export.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cancel the card picker, then save every row of the long image',
      (tester) async {
    const channel = MethodChannel('edu.dku.cs306/ending-export');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final images = <Uint8List>[];
    final names = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      names.add(args['name'] as String);
      images.add(File(args['path'] as String).readAsBytesSync());
      return names.length == 2;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: CampusEndingExportView(
                    title: 'Youth',
                    builder: (end) => Column(children: [
                          const SizedBox(
                              height: 180,
                              width: double.infinity,
                              child: ColoredBox(color: Colors.white)),
                          SizedBox(key: end, height: 10),
                          const SizedBox(
                              height: 890,
                              width: double.infinity,
                              child: ColoredBox(color: Color(0xff127855))),
                        ]))))));
    for (final icon in [Icons.photo_outlined, Icons.image_outlined]) {
      final count = images.length;
      final finder = find.ancestor(
        of: find.byIcon(icon),
        matching: find.byWidgetPredicate((widget) => widget is OutlinedButton),
      );
      final deadline = DateTime.now().add(const Duration(seconds: 10));
      while (tester.widget<OutlinedButton>(finder).onPressed == null &&
          DateTime.now().isBefore(deadline)) {
        await tester.runAsync(() => Future<void>.delayed(
              const Duration(milliseconds: 20),
            ));
        await tester.pump();
      }
      final button = tester.widget<OutlinedButton>(finder);
      expect(button.onPressed, isNotNull);
      await tester.runAsync(() async {
        button.onPressed!();
        await tester.pump();
        final until = DateTime.now().add(const Duration(seconds: 10));
        while (images.length == count && DateTime.now().isBefore(until)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(images.length, count + 1);
        await tester.binding.endOfFrame
            .timeout(const Duration(milliseconds: 10), onTimeout: () {});
      });
      await tester.pump();
    }
    expect(names, ['Youth-Card.png', 'Youth-Full report.png']);
    await tester.runAsync(() async {
      for (var i = 0; i < images.length; i++) {
        final codec = await ui.instantiateImageCodec(images[i]);
        final frame = await codec.getNextFrame();
        final im = frame.image;
        try {
          expect(im.width, 640);
          expect(im.height, i == 0 ? 380 : 2160);
          if (i == 1) {
            final bytes =
                await im.toByteData(format: ui.ImageByteFormat.rawRgba);
            expect(bytes!.getUint32(bytes.lengthInBytes - 4), 0x127855ff);
          }
        } finally {
          im.dispose();
          codec.dispose();
        }
      }
    });
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
