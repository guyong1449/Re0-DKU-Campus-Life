import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_week_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_meta_handler.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in [const Locale('zh'), const Locale('en')]) {
    testWidgets(
        'IF history renders the finale after the last recap (${locale.languageCode})',
        (tester) async {
      final muted = CampusAudio.muted;
      CampusAudio.mutedNotifier.value = true;
      addTearDown(() => CampusAudio.mutedNotifier.value = muted);
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync(),
      );
      final run = CampusRun.fresh(42, campaignWeeks: 7)
        ..weekInSession = 7
        ..totalWeekPlayed = 7
        ..energy = 50
        ..enrolledCourseIds = ['CS101']
        ..ifProgress['greed'] = IfRouteProgress(stage: 1);
      const sceneId = 'if_greed_stage2';
      final dialogue =
          resolvePostAnimationDialogue(run, 'class', sceneSource: sceneId);
      expect(dialogue.sceneId, sceneId);
      final choice = dialogue.choices.singleWhere(
        (item) => item.choiceId == 'if_stage2_follow:greed',
      );
      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'class',
          scene: dialogue,
          choice: choice,
          sceneSource: sceneId,
        ),
      )!;
      final completed = prepared.draft;
      expect(
          CampusWeekSettlement.settle(completed, exhausted: false)
              .campaignComplete,
          isTrue);
      final reloaded = CampusRun.fromJson(completed.toJson());
      expect(reloaded.phase, CampusPhase.finale);
      expect(reloaded.careerWeeks[7]!.actions.map((action) => action.id),
          contains(sceneId));

      await tester.pumpWidget(MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.3,
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: CampusRoguelikeDashboard(
          run: reloaded,
          appearance: const CampusAppearance(),
          catalog: catalog,
          onHome: () {},
          onSettleAction: (_, __, ___, ____) =>
              throw StateError('Already settled'),
          onDiscoverScene: (_, __, ___, ____, _____) async => true,
          onWeekendShopPromptSeen: (_) async {
            CampusMetaHandler.acknowledge(
                reloaded, CampusAcknowledgement.weekendShop);
            return true;
          },
        ),
      ));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final close = find.byKey(const ValueKey('weekend-achievements-close'));
      expect(close.hitTestable(), findsOneWidget);
      await tester.tap(close);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final endingId = evaluateRoguelikeEnding(reloaded).id;
      expect(close, findsNothing);
      expect(find.byKey(const ValueKey('campus-finale-page')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-section-overview')),
          findsOneWidget);
      expect(find.byKey(ValueKey('ending-scene-$endingId')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
