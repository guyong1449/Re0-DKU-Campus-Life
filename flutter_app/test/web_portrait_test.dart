import 'package:dku_amcs_os_simulator/domain/models/campus_actor_profile.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/services/campus_custom_portrait_service.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_studio.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_custom_portrait_cropper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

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
      expect(find.byType(CampusCustomPortraitActionBar),
          kIsWeb ? findsNothing : findsOneWidget);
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
  if (kIsWeb) {
    test('Browser library never opens a native file picker', () async {
      expect(await CampusCustomPortraitService.loadPortraitLibrary(), isEmpty);
      expect(await CampusCustomPortraitService.pickAndImportPortraitPack(),
          isNull);
    });
  }
}
