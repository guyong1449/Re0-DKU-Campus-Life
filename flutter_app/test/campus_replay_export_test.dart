import 'dart:io';

import 'package:dku_amcs_os_simulator/ui/widgets/campus_replay_export.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets(
      'Saves current PNG and restarted animated GIF, with silent cleanup on cancel',
      (tester) async {
    final methods = <String>[];
    final captures = <Uint8List>[];
    final paths = <String>[];
    final names = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    const channel = MethodChannel('edu.dku.cs306/ending-export');
    messenger.setMockMethodCallHandler(channel, (call) async {
      methods.add(call.method);
      names.add(call.arguments['name'] as String);
      final path = call.arguments['path'] as String;
      paths.add(path);
      captures.add(File(path).readAsBytesSync());
      return false;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body: Center(
        child: CampusReplayExport(
          title: 'Replay test',
          duration: const Duration(milliseconds: 800),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            builder: (_, t, __) => SizedBox(
              width: 160,
              height: 80,
              child: ColoredBox(color: Color.lerp(Colors.red, Colors.blue, t)!),
            ),
          ),
        ),
      )),
    ));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('campus-replay-export'));
    expect(button, findsOneWidget);
    expect(find.byWidgetPredicate((widget) => widget is PopupMenuButton),
        findsOneWidget);
    Future<void> save(String option, int index) async {
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('PNG'), findsOneWidget);
      expect(find.text('GIF'), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text(option));
        final clock = Stopwatch()..start();
        while (clock.elapsed < const Duration(seconds: 8)) {
          await tester.pump(const Duration(milliseconds: 16));
          await Future<void>.delayed(const Duration(milliseconds: 5));
          if (captures.length == index + 1 &&
              !File(paths[index]).parent.existsSync() &&
              tester.widget<PopupMenuButton>(button).enabled) {
            return;
          }
        }
      });
      expect(captures.length, index + 1);
      expect(names[index], 'Replay test.${option.toLowerCase()}');
      expect(File(paths[index]).parent.existsSync(), isFalse);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.widget<PopupMenuButton>(button).enabled, isTrue);
    }

    await save('PNG', 0);
    expect(methods.first, 'savePng');
    final png = img.decodePng(captures.first)!;
    expect(png.width, 320);
    expect(png.getPixel(300, 20).b, png.getPixel(20, 20).b);
    expect(png.getPixel(20, 20).b, greaterThan(png.getPixel(20, 20).r));
    await save('GIF', 1);
    expect(methods.last, 'saveGif');
    final gif = img.decodeGif(captures.last)!;
    expect(gif.numFrames, greaterThan(1));
    expect(gif.width, 240);
    final first = gif.frames.first.getPixel(5, 5);
    final last = gif.frames.last.getPixel(5, 5);
    expect(first.r, greaterThan(first.b));
    expect(last.b, closeTo(png.getPixel(20, 20).b, 2));
    expect(last.r, closeTo(png.getPixel(20, 20).r, 2));
    final duration =
        gif.frames.fold(0, (sum, frame) => sum + frame.frameDuration);
    expect(duration, inInclusiveRange(900, 920));
  });
}
