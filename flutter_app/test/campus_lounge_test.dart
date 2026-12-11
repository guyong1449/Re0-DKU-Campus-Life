import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart'
    show CampusContactAvatar, CampusPlayerSpritePreview, CampusSceneBackdrop;
import 'package:dku_amcs_os_simulator/ui/widgets/campus_lounge_catalog.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_lounge_stage.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_lounge_studio_page.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_scene_spec.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

CampusSetting _setting(WidgetTester tester) => tester
    .widget<CampusSceneBackdrop>(find.byType(CampusSceneBackdrop).hitTestable())
    .spec
    .setting;

void main() {
  test(
      'retired lounge IDs use the library and explicit locations are respected',
      () {
    for (final id in [
      null,
      'dorm_auto',
      'dorm_sunlit',
      'dorm_bayDusk',
      'dorm_lateLamp'
    ]) {
      final save = GameSave.fromJson({
        'loungeSceneId': id,
        'loungeThemeOverride': 'sunlit',
      });
      final restored = GameSave.fromJson(save.toJson());
      expect(save.toJson().containsKey('loungeThemeOverride'), isFalse);
      expect(normalizeCampusLoungeSceneId(restored.loungeSceneId),
          campusLoungeDefaultSceneId);
      expect(campusLoungeHasAmbientActors(id, null), isTrue);
      expect(
        resolveCampusLoungeSceneSpec(
          sceneId: id,
          settingOverride: null,
          activityOverride: null,
          hasPartner: true,
        ).setting,
        CampusSetting.library,
      );
    }
    final oldDorm = resolveCampusLoungeSceneSpec(
      sceneId: 'dorm_auto',
      settingOverride: CampusSetting.dorm.name,
      activityOverride: null,
      hasPartner: true,
    );
    expect(oldDorm.setting, CampusSetting.dorm);
    expect(oldDorm.isSolo, isFalse);
    expect(normalizeCampusLoungeSceneId('rest'), 'rest');
    expect(campusLoungeHasAmbientActors('rest', null), isFalse);
    expect(campusLoungeHasAmbientActors(null, 'write'), isFalse);
  });

  for (final language in ['zh', 'en']) {
    testWidgets('library encounter and studio reset at 360 dp in $language',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const stageKey = ValueKey('campus-lounge-stage');
      const encounterKey = ValueKey('campus-lounge-encounter');
      final run = CampusRun.fresh(306)
        ..socialNetwork['senior'] = CampusNetworkNode();
      String? savedSelection;

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.3,
            maxScaleFactor: 1.3,
            child: child!,
          ),
          home: Scaffold(
            body: CampusLoungeCard(
              run: run,
              appearance: const CampusAppearance(),
              savedSceneId: 'dorm_sunlit',
              onLoungeChanged: ({
                required residentIds,
                sceneId,
                settingOverride,
                activityOverride,
                expressionOverride,
                fxOverride,
              }) {
                savedSelection = sceneId;
              },
            ),
          ),
        ),
      );
      final stage = find.byKey(stageKey);
      final cue = find.byKey(encounterKey);
      expect(_setting(tester), CampusSetting.library);
      expect(find.text(language == 'zh' ? '图书馆' : 'Library'), findsOneWidget);
      expect(find.byType(CampusPlayerSpritePreview), findsOneWidget);
      expect(find.byType(CampusContactAvatar), findsOneWidget);
      expect(cue, findsNothing);

      for (var frame = 0; frame < 115; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(cue, findsOneWidget);
      expect(
        find.descendant(of: stage, matching: find.byType(Text)),
        findsNothing,
      );
      expect(find.byIcon(Icons.waving_hand_rounded), findsNothing);

      for (var frame = 0; frame < 130; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(cue, findsNothing);

      await tester.tapAt(tester.getTopLeft(stage) + const Offset(20, 20));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CampusLoungeStudioPage), findsOneWidget);
      expect(_setting(tester), CampusSetting.library);

      final dormLabel = language == 'zh' ? '学生宿舍' : 'Student Dorm';
      await tester.tap(find.text(dormLabel).first);
      await tester.pump();
      expect(_setting(tester), CampusSetting.dorm);
      expect(savedSelection, isNot(campusLoungeDefaultSceneId));

      await tester.tap(find.byIcon(Icons.restart_alt_rounded));
      await tester.pump();
      expect(_setting(tester), CampusSetting.library);
      expect(savedSelection, campusLoungeDefaultSceneId);
      expect(tester.takeException(), isNull);
    });
  }
}
