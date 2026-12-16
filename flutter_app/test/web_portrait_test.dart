import 'package:dku_amcs_os_simulator/domain/models/campus_actor_profile.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/platform/portrait_io.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_studio.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_custom_portrait_cropper.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait_image.dart'
    if (dart.library.js_interop) 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait_image_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('Every built-in look has an actor palette', () {
    for (final look in CampusPortraitLook.values) {
      expect(campusPortraitPaletteHex(look), isNotNull, reason: look.name);
    }
    expect(const CampusAppearance().look, CampusPortraitLook.m16);
  });
  if (!kIsWeb) {
    testWidgets('Every wardrobe thumbnail is bundled', (tester) async {
      final manifest = await tester
          .runAsync(() => AssetManifest.loadFromAssetBundle(rootBundle));
      final assets = manifest!.listAssets().toSet();
      for (final look in CampusPortraitLook.values) {
        expect(assets, contains(look.asset(look.welcomeSmileFrame)));
      }
    });
  }
  for (final locale in const [Locale('zh'), Locale('en')]) {
    testWidgets('Wardrobe keeps all built-in looks on $locale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: CampusProfileStudioPage(
            name: 'Alex',
            appearance: CampusAppearance(),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CampusCustomPortraitActionBar), findsOneWidget);
      for (final key in [
        'custom-portrait-import-btn',
        'custom-portrait-batch-btn',
        'sprite-mode-portrait'
      ]) {
        expect(find.byKey(ValueKey(key)), findsOneWidget);
      }
      await tester.dragUntilVisible(
        find.byType(CampusStudioLookPicker),
        find.byType(ListView).first,
        const Offset(0, -160),
      );
      await tester.pump();
      for (final look in CampusPortraitLook.values) {
        expect(
            find.byKey(ValueKey('studio-look:${look.name}')), findsOneWidget);
      }
      final last = find.byKey(
          ValueKey('studio-look:${CampusPortraitLook.values.last.name}'));
      await tester.ensureVisible(last);
      await tester.pump();
      await tester.tap(last);
      await tester.pump();
      expect(
          tester
              .widget<CampusStudioLookPicker>(
                  find.byType(CampusStudioLookPicker))
              .selectedLook,
          CampusPortraitLook.values.last);
      expect(find.byKey(const ValueKey('campus-profile-save')).hitTestable(),
          findsOneWidget);
    });
  }
  testWidgets(
      'Custom portraits load from storage and absent files use built-in art',
      (tester) async {
    final dir = await tester
        .runAsync(() => Directory.systemTemp.createTemp('portrait_test_'));
    final file = File('${dir!.path}${Platform.pathSeparator}test.png');
    addTearDown(() => dir.delete(recursive: true));
    final appearance = CampusAppearance(
      portraitLook: CampusPortraitLook.f03,
      customPortrait: CampusCustomPortrait(
        avatarPath: file.path,
        bustPath: file.path,
        sourcePath: '',
        paletteColors: const [],
      ),
    );
    Future<void> buildPortrait() => tester.pumpWidget(MaterialApp(
          home: CampusPortrait(size: 120, appearance: appearance),
        ));
    await buildPortrait();
    expect(find.byKey(const ValueKey('wata-face:f03')), findsOneWidget);
    final context = tester.element(find.byType(CampusPortrait));
    await tester.runAsync(() async {
      await file.writeAsBytes(img.encodePng(img.Image(width: 3, height: 2)));
      if (!context.mounted) fail('Portrait was disposed during decoding');
      await precacheImage(
        CampusPortraitImage(file),
        context,
        onError: (error, stack) => fail('Portrait decode failed: $error'),
      ).timeout(const Duration(seconds: 10));
    });
    await buildPortrait();
    final portrait = find.byKey(ValueKey('custom-face:${file.path}'));
    await tester.pump();
    final raw = tester.widget<RawImage>(
        find.descendant(of: portrait, matching: find.byType(RawImage)));
    expect(raw.image?.width, 3);
    expect(raw.image?.height, 2);
  });
}
