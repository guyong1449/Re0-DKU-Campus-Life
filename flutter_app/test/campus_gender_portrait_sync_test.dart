import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/campus_orientation_week.dart';
import 'package:dku_amcs_os_simulator/ui/campus_page_contract.dart';
import 'package:dku_amcs_os_simulator/ui/campus_start_page.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_studio.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_custom_portrait_cropper.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_player_sprite_editor.dart';

void main() {
  testWidgets('studio preview moves the figure right and edits colours without losing accessories',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var appearance = const CampusAppearance(
      spriteMode: CampusPlayerSpriteMode.custom,
      customSprite: CampusSpriteCustomization(
        hairStyle: 'curtainBob',
        hairColorHex: 0xff211e1a,
        skinColorHex: 0xffb68771,
        glasses: true,
      ),
    );
    const photoKey = ValueKey('profile-portrait-for-layout');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, update) => CampusStudioPreviewCard(
              appearance: appearance,
              displayName: 'Alex',
              previewKey: photoKey,
              onAppearanceChanged: (value) => update(() => appearance = value),
            ),
          ),
        ),
      ),
    ));
    expect(tester.getCenter(find.text('Alex')).dx,
        lessThan(tester.getCenter(find.byKey(photoKey)).dx));
    final backdrop = find.byKey(const ValueKey('studio-preview-backdrop'));
    final before = tester.widget<Container>(backdrop).decoration;
    await tester.tap(find.byKey(const ValueKey('studio-background-dark')));
    await tester.pump();
    expect(tester.widget<Container>(backdrop).decoration, isNot(before));
    final slider = find.byKey(const ValueKey('studio-color-lightness'));
    tester.widget<Slider>(slider).onChanged!(.28);
    await tester.pump();
    final reloaded = CampusAppearance.fromJson(appearance.toJson());
    expect(reloaded.effectiveSprite?.skinColorHex, isNot(0xffb68771));
    expect(reloaded.effectiveSprite?.hairStyle, 'curtainBob');
    expect(reloaded.effectiveSprite?.hairColorHex, 0xff211e1a);
    expect(reloaded.effectiveSprite?.glasses, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all portrait filters fit and open on a narrow profile',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    CampusPortraitLook? chosen;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: CampusStudioLookPicker(
              selectedLook: CampusPortraitLook.m16,
              onSelected: (look) => chosen = look,
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Style A'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('studio-look:f04')));
    expect(chosen, CampusPortraitLook.f04);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'onboarding auto-syncs gender and pronouns with portrait look even when initialPronouns is passed',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    CampusOnboardingSelection? submitted;
    await tester.pumpWidget(MaterialApp(
      home: CampusOnboardingFlow(
        initialAppearance:
            const CampusAppearance(portraitLook: CampusPortraitLook.f01),
        initialPronouns: 'she',
        onComplete: (selection) => submitted = selection,
      ),
    ));

    Finder keyed(String key) => find.byKey(ValueKey(key));
    expect(find.byType(CampusProfileStudioEditor), findsOneWidget);
    expect(find.byType(CampusCustomPortraitActionBar), findsOneWidget);
    expect(find.byType(CampusPlayerSpriteModeBar), findsOneWidget);

    final maleLook = keyed('studio-look:${CampusPortraitLook.m14.name}');
    await tester.scrollUntilVisible(
      maleLook,
      200,
      scrollable: find.descendant(
        of: find.byType(CampusStudioLookPicker),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(maleLook);
    await tester.pump();

    await tester.tap(keyed('onboarding-next-0'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1150));
    for (final _ in campusOrientationScenes) {
      await tester.tap(keyed('orientation-next'));
      await tester.pump();
    }
    await tester.tap(keyed('onboarding-next-1'));
    await tester.pump();
    await tester.tap(keyed('onboarding-next-2'));
    await tester.pump();
    await tester.tap(keyed('onboarding-next-3'));
    await tester.pump();

    expect(submitted, isNotNull);
    expect(submitted!.appearance.look, CampusPortraitLook.m14);
    expect(submitted!.gender, 'man');
    expect(submitted!.pronouns, 'he');
  });

  testWidgets('onboarding preserves manual pronoun override across look changes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    CampusOnboardingSelection? submitted;
    await tester.pumpWidget(MaterialApp(
      home: CampusOnboardingFlow(
        initialAppearance:
            const CampusAppearance(portraitLook: CampusPortraitLook.f01),
        initialPronouns: 'she',
        onComplete: (selection) => submitted = selection,
      ),
    ));

    Finder keyed(String key) => find.byKey(ValueKey(key));
    await tester.tap(keyed('campus-profile-pronoun-she'));
    await tester.pump();

    final maleLook = keyed('studio-look:${CampusPortraitLook.m03.name}');
    await tester.scrollUntilVisible(
      maleLook,
      200,
      scrollable: find.descendant(
        of: find.byType(CampusStudioLookPicker),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(maleLook);
    await tester.pump();

    await tester.tap(keyed('onboarding-next-0'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1150));
    for (final _ in campusOrientationScenes) {
      await tester.tap(keyed('orientation-next'));
      await tester.pump();
    }
    await tester.tap(keyed('onboarding-next-1'));
    await tester.pump();
    await tester.tap(keyed('onboarding-next-2'));
    await tester.pump();
    await tester.tap(keyed('onboarding-next-3'));
    await tester.pump();

    expect(submitted, isNotNull);
    expect(submitted!.appearance.look, CampusPortraitLook.m03);
    expect(submitted!.gender, 'woman');
    expect(submitted!.pronouns, 'she');
  });

  testWidgets(
      'profile studio auto-syncs gender and pronouns with portrait look unless manually overridden',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    ({
      String name,
      CampusAppearance appearance,
      String gender,
      String pronouns,
    })? saved;

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            saved = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CampusProfileStudioPage(
                  name: 'Alex',
                  appearance:
                      CampusAppearance(portraitLook: CampusPortraitLook.f01),
                  pronouns: 'she',
                ),
              ),
            );
          },
          child: const Text('Open'),
        ),
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CampusCustomPortraitActionBar), findsOneWidget);
    final maleLook =
        find.byKey(ValueKey('studio-look:${CampusPortraitLook.m15.name}'));
    await tester.scrollUntilVisible(
      maleLook,
      200,
      scrollable: find.descendant(
        of: find.byType(CampusStudioLookPicker),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(maleLook);
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('campus-profile-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(saved, isNotNull);
    expect(saved!.appearance.look, CampusPortraitLook.m15);
    expect(saved!.gender, 'man');
    expect(saved!.pronouns, 'he');
  });

  testWidgets(
      'profile studio preserves manual pronoun override across look changes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    ({
      String name,
      CampusAppearance appearance,
      String gender,
      String pronouns,
    })? saved;

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            saved = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CampusProfileStudioPage(
                  name: 'Alex',
                  appearance:
                      CampusAppearance(portraitLook: CampusPortraitLook.f01),
                  pronouns: 'she',
                ),
              ),
            );
          },
          child: const Text('Open'),
        ),
      ),
    ));

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('campus-profile-pronoun-she')));
    await tester.pump();

    final maleLook =
        find.byKey(ValueKey('studio-look:${CampusPortraitLook.m03.name}'));
    await tester.scrollUntilVisible(
      maleLook,
      200,
      scrollable: find.descendant(
        of: find.byType(CampusStudioLookPicker),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(maleLook);
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('campus-profile-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(saved, isNotNull);
    expect(saved!.appearance.look, CampusPortraitLook.m03);
    expect(saved!.gender, 'woman');
    expect(saved!.pronouns, 'she');
  });

  testWidgets('chooseCampusStart defaults gender and pronouns to portrait look',
      (tester) async {
    CampusStart? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await chooseCampusStart(
              context,
              const CampusAppearance(portraitLook: CampusPortraitLook.m03),
              'grad',
              studentName: 'Alex',
            );
          },
          child: const Text('Launch'),
        ),
      ),
    ));

    await tester.tap(find.text('Launch'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.gender, 'man');
    expect(result!.pronouns, 'he');
  });
}
