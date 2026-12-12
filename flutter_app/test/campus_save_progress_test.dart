import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_action_handler.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_card.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_lounge_stage.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_lounge_studio_page.dart';
import 'package:dku_amcs_os_simulator/workers/save_repository.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Finder byId(String id) => find.byKey(ValueKey(id));

Future<void> tap(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget);
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

void expectArrow(WidgetTester tester, Finder root,
    {String tooltip = 'Continue'}) {
  final button = tester.widget<IconButton>(
      find.descendant(of: root, matching: find.byType(IconButton)));
  expect(button.tooltip, tooltip);
  expect(button.onPressed, isNotNull);
  expect(button.style!.foregroundColor!.resolve({}), seafoam);
  expect(
      find.descendant(
          of: root, matching: find.byIcon(Icons.arrow_forward_rounded)),
      findsOneWidget);
}

void main() {
  testWidgets(
      'a saved game with retired scenery opens and persists the library',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final original = GameSave()
      ..campus = (CampusRun.fresh(306, campaignWeeks: 7)
        ..totalWeekPlayed = 2
        ..weekInSession = 2
        ..enrolledCourseIds = ['MATH105', 'EAP101A', 'WRIT101']);
    final input = original.toJson()
      ..['loungeSceneId'] = 'lounge_library'
      ..['loungeSettingOverride'] = 'dorm'
      ..['loungeActivityOverride'] = 'retired_motion'
      ..['loungeExpressionOverride'] = '{broken'
      ..['loungeFxOverride'] = '{"all":"chibi:music","player":"retired_fx"}';
    final repository = InMemorySaveRepository(GameSave.fromJson(input));
    final controller = GameController(repository: repository);
    addTearDown(controller.dispose);
    final reopened = await tester.runAsync(() async {
      await controller.boot();
      expect(controller.loadError, isNull);
      return repository.load();
    });
    final save = reopened!;
    expect(save.loungeBackdropId, 'library');
    expect(save.loungeActivityOverride, isNull);
    expect(save.loungeExpressionOverride, isNull);
    expect(save.loungeFxOverride, 'chibi:music');
    expect(save.campus!.totalWeekPlayed, 2);
    expect(save.campus!.enrolledCourseIds, original.campus!.enrolledCourseIds);
    expect(save.toJson(), isNot(contains('loungeSceneId')));
    expect(save.toJson(), isNot(contains('loungeSettingOverride')));

    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: CampusLoungeCard(
      run: save.campus!,
      appearance: save.appearance,
      savedSceneId: save.loungeBackdropId,
      savedActivityOverride: save.loungeActivityOverride,
      savedExpressionOverride: save.loungeExpressionOverride,
      savedFxOverride: save.loungeFxOverride,
    ))));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
        tester
            .widget<CampusLoungeStagePreview>(
                find.byType(CampusLoungeStagePreview))
            .sceneId,
        'library');
    await tap(tester, byId('campus-lounge-open-studio'));
    expect(find.byType(CampusLoungeStudioPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('an in-progress save with an empty timetable reopens course selection',
      () {
    final run = CampusRun.fresh(306, campaignWeeks: 7)
      ..totalWeekPlayed = 2
      ..weekInSession = 2
      ..counters.actionSlot = 4;
    expect(CampusRun.fromJson(run.toJson()).courseSelectionOpen, isTrue);
  });

  test('a corrupt primary can be replaced while retaining its readable backup',
      () async {
    final folder = await Directory.systemTemp.createTemp('campus-save-check-');
    final file = File('${folder.path}/save.json');
    final backup = File('${file.path}.bak');
    final original = GameSave()..campus = CampusRun.fresh(306);
    final originalBytes = await StorageWorker.exportBackup(original);
    await backup.writeAsBytes(originalBytes);
    final corrupt = utf8.decode(originalBytes).replaceAll(
        '"traitId":"${original.campus!.traitId}"',
        '"traitId":"unknown_invalid_trait"');
    expect(corrupt, contains('unknown_invalid_trait'));
    try {
      await file.writeAsString(corrupt);
      expect((await StorageWorker.load(file.path)).campus?.seed, 306);
      final newSave =
          await StorageWorker.readBackup(await StorageWorker.exportBackup(
        GameSave()..campus = CampusRun.fresh(307),
      ));
      await StorageWorker.write(file.path, newSave);
      expect((await StorageWorker.load(file.path)).campus?.seed, 307);
      expect(await backup.readAsBytes(), originalBytes);
    } finally {
      if (await file.exists()) await file.delete();
      if (await backup.exists()) await backup.delete();
      final partial = File('${file.path}.tmp');
      if (await partial.exists()) await partial.delete();
      await folder.delete();
    }
  });
  for (final language in ['zh', 'en']) {
    testWidgets(
        'arrow advances to the next class before result motion ends in $language',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final run = CampusRun.fresh(306, campaignWeeks: 7)
        ..totalWeekPlayed = 2
        ..weekInSession = 2
        ..energy = 30
        ..enrolledCourseIds = ['CS101', 'MATH105'];
      for (final event in autoFestivalsForWeek(run)) {
        run.markSceneSeen(event.id);
      }
      var settled = run;
      await tester.pumpWidget(MaterialApp(
        locale: Locale(language),
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.3,
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          onHome: () {},
          onWeekendShopPromptSeen: (_) async => true,
          readSettledRun: () => settled,
          onDiscoverScene: (_, __, ___, ____, _____) async => true,
          onSettleAction: (action, expected, draft, payload) async {
            expect(expected, same(settled));
            final result = CampusWeeklyClassEngine.settle(
              draft,
              CampusWeeklyClassEngine.choiceFor(action)!,
            );
            if (CampusWeeklyClassEngine.completedCount(draft) == 1 &&
                language == 'en') {
              final item =
                  campusItemsById.values.firstWhere((it) => it.isConsumable);
              draft.consumables
                  .update(item.id, (n) => n + 1, ifAbsent: () => 1);
            }
            settled = draft;
            return result;
          },
        ),
      ));
      final enter = byId('weekly-routine-enter');
      expect(enter, findsOneWidget);
      await tap(tester, enter);
      expect(byId('weekly_class:CS101:2'), findsOneWidget);
      final scroller = byId('campus-active-event');
      final skip = byId('weekly_class:skip');
      if (skip.hitTestable().evaluate().isEmpty) {
        await tester.drag(scroller, const Offset(0, -540));
        await tester.pump(const Duration(milliseconds: 600));
      }
      await tap(tester, skip);
      expect(tester.takeException(), isNull);
      final arrow = byId('dialogue-continue');
      expect(arrow, findsOneWidget);
      final viewport = tester.widget<CampusLiveEventViewport>(
          find.byType(CampusLiveEventViewport));
      expect(viewport.settledChoiceId, 'weekly_class:skip');
      final clock = find.byWidgetPredicate((w) =>
          (w.key is ValueKey) &&
          (w.key as ValueKey).value ==
              ('scene-result-actor-motion', 'weekly_class:skip'));
      expect(clock, findsOneWidget);
      await tap(tester, arrow);
      if (language == 'en') {
        final dialog = byId('campus-item-drop-dialog');
        expect(dialog, findsOneWidget);
        expect(byId('weekly_class:MATH105:2'), findsNothing);
        final acknowledgeDrop = byId('campus-item-drop-continue');
        expect(acknowledgeDrop, findsOneWidget);
        await tap(tester, acknowledgeDrop);
      }
      expect(byId('weekly_class:CS101:2'), findsNothing);
      expect(byId('weekly_class:MATH105:2'), findsOneWidget);
      expect(CampusWeeklyClassEngine.completedCount(settled), 1);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('known classmates can be messaged without a direct invite card',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final saved = CampusRun(306, demo: true, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..weekInSession = 3
      ..energy = 50
      ..enrolledCourseIds = ['CS101'];
    saved.contactNames['che'] = 'Leo';
    final run = CampusRun.fromJson(saved.toJson());
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.3,
        maxScaleFactor: 1.3,
        child: child!,
      ),
      home: CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onDiscoverScene: (_, __, ___, ____, _____) async => true,
        onSettleAction: (_, __, ___, ____) async => emptyCampusActionMetrics,
        onWeekendShopPromptSeen: (_) async => true,
      ),
    ));

    await tap(tester, byId('activity-area-tab-social'));
    expect(byId('weekly-action-card-social-peerInvite:che'), findsNothing);
    expect(byId('weekly-action-card-social-peerInvite:maya'), findsOneWidget);
    await tap(tester, byId('campus-people-invite-toggle'));
    await tap(tester, find.text('Leo'));
    final meal = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('一起吃饭'),
    );
    await tap(tester, meal);
    await tap(tester, find.text('大渔湾小馆'));
    expect(byId('campus-active-event'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('low-energy Long Night can close once and return next week',
      (tester) async {
    final muted = CampusAudio.muted;
    CampusAudio.mutedNotifier.value = true;
    addTearDown(() => CampusAudio.mutedNotifier.value = muted);
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun(306, demo: true, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..weekInSession = 3
      ..energy = 1
      ..enrolledCourseIds = ['CS101']
      ..ifProgress['greed'] = IfRouteProgress(stage: 1);
    final accepted = ValueNotifier(run);
    addTearDown(accepted.dispose);
    var settlements = 0;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.3,
        maxScaleFactor: 1.3,
        child: child!,
      ),
      home: ValueListenableBuilder(
        valueListenable: accepted,
        builder: (context, current, _) => CampusRoguelikeDashboard(
          run: current,
          appearance: const CampusAppearance(),
          onHome: () {},
          onWeekendShopPromptSeen: (_) async => true,
          readSettledRun: () => accepted.value,
          onDiscoverScene: (_, __, ___, ____, _____) async => true,
          onSettleAction: (action, expected, draft, payload) async {
            expect(expected, same(accepted.value));
            expect(action, 'class');
            expect(payload?.storyProgressOnly, isTrue);
            accepted.value = CampusRun.fromJson(draft.toJson());
            settlements++;
            return emptyCampusActionMetrics;
          },
        ),
      ),
    ));

    final card = byId('weekly-system-push-card-if-if_route:greed:2');
    CampusWeeklyActionCard currentCard() => tester.widget(find.ancestor(
        of: card, matching: find.byType(CampusWeeklyActionCard)));
    await tap(tester, byId('activity-area-tab-study'));
    await tap(tester, card);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 175)));
    await tap(tester, find.widgetWithText(FilledButton, 'Enter'));
    final arrow = byId('campus-continue-blocked-event');
    expectArrow(tester, arrow, tooltip: '继续');
    await tap(tester, arrow);
    expect(settlements, 1);
    expect(byId('campus-active-event'), findsNothing);
    expect(currentCard().enabled, isFalse);
    expect(currentCard().lockedLabel, '本周已发生');
    await tap(tester, byId('activity-area-tab-special'));
    expect(currentCard().enabled, isFalse);
    await tester.tap(card, warnIfMissed: false);
    await tester.pump();
    expect(byId('campus-active-event'), findsNothing);
    expect(accepted.value.energy, 1);
    expect(accepted.value.ifProgress['greed']!.stage, 1);

    accepted.value = CampusRun.fromJson(accepted.value.toJson())
      ..totalWeekPlayed = 4
      ..weekInSession = 4;
    await tester.pump();
    expect(currentCard().enabled, isTrue);
    expect(tester.takeException(), isNull);
  });

  test('closing a scene after the balance changes preserves the queued event',
      () {
    const id = 'familymart_professor';
    final run = CampusRun(306, demo: true, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..weekInSession = 3
      ..money = 15
      ..energy = 50
      ..scheduledRandomEventWeek = 3
      ..scheduledRandomEventIds = [id];
    final story = campusExtraEventsById[id]!;
    final scene = story.dialogueFor(run);
    run.money = 14;
    final draft = CampusActionCoordinator.prepareBlockedEvent(run, scene,
        actionId: story.actionId,
        sceneSource: story.sceneSource,
        pendingEventId: id)!;
    expect(draft.toJson(), run.toJson());
    expect(peekCampusExtraEventsForWeek(draft).map((event) => event.id),
        contains(id));
  });

  test('an unavailable free branch does not hide another branch’s price', () {
    final run = CampusRun.fresh(306)..social = 19;
    final scene = DialogueScene(
      sceneId: 'test:meal',
      speakerNameZh: '',
      expressionTag: 'quiet',
      choices: [
        DialogueChoice(
          choiceId: 'free',
          labelZh: '拼桌',
          requiredStats: const {'social': 20},
          resultTextZh: '一起吃饭。',
        ),
        DialogueChoice(
          choiceId: 'paid',
          labelZh: '买饭',
          moneyDelta: -15,
          fixedEffects: true,
          resultTextZh: '自己吃饭。',
        ),
      ],
    );
    int requiredMoney() => CampusActionCoordinator.minimumMoneyForScene(
        run, scene, actionId: 'meal', sceneSource: 'profCoffee');
    expect(requiredMoney(), 15);
    run.social = 20;
    expect(requiredMoney(), 0);
  });

  test('an explicit invitation checks the balance before recording discovery',
      () {
    const id = 'outing:goobneChicken';
    final run = CampusRun.fresh(306, campaignWeeks: 24)
      ..totalWeekPlayed = 4
      ..weekInSession = 4
      ..money = 27
      ..enrolledCourseIds = ['CS101'];
    final story = approvedCampusEventsById[id]!;
    final command = DiscoverCampusScene(
        'social', 'approved:$id', id, story.sceneKeyFor(run), 4);
    final save = GameSave()..campus = run;
    final handler = CampusActionHandler(GameCatalog('{"courses":[]}', '[]'));
    expect(
        () => handler.apply(save, run, command),
        throwsA(isA<CampusActionError>()
            .having((error) => error.english, 'required amount', contains('¥28'))));
    expect(run.sceneSeenCount(id), 0);

    run.money = 28;
    handler.apply(save, run, command);
    expect(run.sceneSeenCount(id), 1);
    expect(run.money, 28);
  });

  test('authored meal options do not also buy a recovery meal', () {
    const id = 'locker_wrong_meal_code';
    final story = campusExtraEventsById[id]!;
    for (final (branch, price) in [('a', 0), ('c', 15)]) {
      final run = CampusRun.fresh(306, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..money = price
        ..energy = 65
        ..enrolledCourseIds = ['CS101'];
      final scene = story.dialogueFor(run);
      final choice = scene.choices.singleWhere((c) => c.choiceId == '$id:$branch');
      expect(
          CampusActionCoordinator.minimumMoneyForScene(run, scene,
              actionId: story.actionId, sceneSource: story.sceneSource),
          0);
      final preview = CampusStatPreviewEngine.previewChoice(run, scene, choice,
          actionId: story.actionId,
          sceneSource: story.sceneSource,
          includeBaseAction: true);
      expect(preview.requiredMoney, price);
      expect(preview.guaranteed['money'] ?? 0, -price);
      final prepared = CampusActionCoordinator.prepareChoice(CampusActionRequest(
          previousRun: run,
          actionId: story.actionId,
          scene: scene,
          choice: choice,
          sceneSource: story.sceneSource,
          pendingEventId: id))!;
      performCampusAction(prepared.draft, story.actionId,
          settlement: prepared.settlement);
      expect(prepared.draft.money, 0);
      expect(CampusActionRules.recoveryMealsUsed(prepared.draft), 0);
    }
  });

  testWidgets('an unaffordable weekly event waits outside the opening queue',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const id = 'outing:goobneChicken';
    final run = CampusRun.fresh(306, campaignWeeks: 24)
      ..totalWeekPlayed = 4
      ..weekInSession = 4
      ..money = 27
      ..energy = 80
      ..enrolledCourseIds = ['CS101'];
    run.roguelikeCounters[CampusWeeklyClassEngine.doneKey] = 4;
    final festivals = autoFestivalsForWeek(run);
    expect(festivals.map((event) => event.id), contains(id));
    for (final festival in festivals.where((event) => event.id != id)) {
      run.markSceneSeen(festival.id);
    }
    final accepted = ValueNotifier(run);
    addTearDown(accepted.dispose);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.3,
        maxScaleFactor: 1.3,
        child: child!,
      ),
      home: ValueListenableBuilder(
        valueListenable: accepted,
        builder: (context, current, _) => CampusRoguelikeDashboard(
          run: current,
          appearance: const CampusAppearance(),
          onHome: () {},
          onWeekendShopPromptSeen: (_) async => true,
          readSettledRun: () => accepted.value,
          onDiscoverScene: (_, __, ___, ____, _____) async => true,
          onSettleAction: (action, expected, draft, payload) async {
            expect(expected, same(accepted.value));
            expect(action, 'life');
            expect(payload?.storyProgressOnly, isFalse);
            accepted.value = CampusRun.fromJson(draft.toJson());
            return emptyCampusActionMetrics;
          },
        ),
      ),
    ));
    await tester.pump();
    expect(byId('weekly-routine-enter'), findsNothing);
    expect(byId('campus-active-event'), findsNothing);
    await tap(tester, byId('activity-area-tab-special'));
    expect(byId('weekly-system-push-card-approved:$id'), findsNothing);
    expect(accepted.value.sceneSeenCount(id), 0);

    accepted.value = CampusRun.fromJson(accepted.value.toJson())..money = 28;
    await tester.pump();
    await tester.pump();
    await tap(tester, byId('weekly-routine-enter'));
    expect(byId('campus-continue-blocked-event'), findsNothing);
    await tap(tester, byId('$id:0'));
    expect(accepted.value.money, 0);
    expect(accepted.value.memories, contains('approvedCompleted:$id'));
    expect(tester.takeException(), isNull);
  });

  for (final (eventId, price, choiceId, language) in const [
    ('familymart_professor', 15, 'extra_safe', 'zh'),
    ('canteen_last_dumplings', 12, 'extra_rest', 'en'),
  ]) {
    testWidgets('$eventId requires enough money before opening', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final accepted = ValueNotifier(CampusRun(306, demo: true, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..weekInSession = 3
        ..money = price - 1
        ..energy = 50
        ..scheduledRandomEventWeek = 3
        ..scheduledRandomEventIds = [eventId]
        ..enrolledCourseIds = ['CS101']);
      addTearDown(accepted.dispose);
      var settlementCalls = 0;
      await tester.pumpWidget(MaterialApp(
        locale: Locale(language),
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.3,
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: ValueListenableBuilder(
          valueListenable: accepted,
          builder: (context, run, _) => CampusRoguelikeDashboard(
            run: run,
            appearance: const CampusAppearance(),
            onHome: () {},
            onWeekendShopPromptSeen: (_) async => true,
            readSettledRun: () => accepted.value,
            onDiscoverScene: (_, __, ___, ____, _____) async => true,
            onSettleAction: (action, expected, draft, payload) async {
              expect(expected, same(accepted.value));
              expect(action, 'meal');
              expect(payload?.storyProgressOnly, isFalse);
              accepted.value = CampusRun.fromJson(draft.toJson());
              settlementCalls++;
              return emptyCampusActionMetrics;
            },
          ),
        ),
      ));
      final card = byId('weekly-event-card-$eventId');
      CampusWeeklyActionCard currentCard() => tester.widget(
          find.ancestor(of: card, matching: find.byType(CampusWeeklyActionCard)));
      expect(currentCard().enabled, isFalse);
      expect(currentCard().lockedLabel, contains('¥$price'));
      await tap(tester, card);
      expect(byId('campus-active-event'), findsNothing);
      expect(settlementCalls, 0);
      expect(accepted.value.memories,
          isNot(contains('completedWeeklyEvent:3:$eventId')));

      accepted.value = CampusRun.fromJson(accepted.value.toJson())..money = price;
      await tester.pump();
      expect(currentCard().enabled, isTrue);
      await tap(tester, card);
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 175)));
      await tap(tester, find.widgetWithText(FilledButton, 'Enter'));
      expect(byId('campus-continue-blocked-event'), findsNothing);
      final choice = byId('$choiceId:$eventId');
      if (choice.hitTestable().evaluate().isEmpty) {
        await tester.drag(
            byId('campus-active-event'), const Offset(0, -640));
        await tester.pump(const Duration(milliseconds: 600));
      }
      await tap(tester, choice);
      expect(settlementCalls, 1);
      expect(accepted.value.money, 0);
      expect(accepted.value.memories, contains('completedWeeklyEvent:3:$eventId'));
      expect(tester.takeException(), isNull);
    });
  }
}
