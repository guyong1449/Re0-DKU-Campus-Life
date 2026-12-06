import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_display.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: child,
    );

void main() {
  testWidgets('badminton uses one cast in the court and dialogue', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(18, campaignWeeks: 7)
      ..totalWeekPlayed = 2
      ..enrolledCourseIds = ['MATH105', 'WRIT101']
      ..scheduledRandomEventWeek = 2
      ..scheduledRandomEventIds = ['gym_badminton_deuce']
      ..roguelikeCounters['weeklyClassDoneWeek'] = 2;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final option = find.byKey(const ValueKey('weekly-event-card-gym_badminton_deuce'));
    await tester.scrollUntilVisible(option, 120, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(option), alignment: .35);
    await tester.pumpAndSettle();
    final trigger = find.descendant(of: option, matching: find.byType(InkWell));
    await tester.tap(trigger.hitTestable());
    await tester.pumpAndSettle();
    final court = tester.widget<CampusEventScene>(find.byType(CampusEventScene));
    final dialogue = tester.widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    expect(court.requirePairedCast, isTrue);
    expect(court.npc, isNotNull);
    expect(identical(court.npc, dialogue.contactStyle), isTrue);
    expect(tester.takeException(), isNull);
  });

  test('campus meal, cluster, expo and dinner choices have distinct effects',
      () {
    final run = CampusRun.fresh(88, campaignWeeks: 7)
      ..energy = 40
      ..currentSeasonPlan = 'play_hard';
    final meal = campusRegularDialogueScene('noodlePickup')!;
    expect(meal.choices.first.statDeltas, isEmpty);
    final tea = meal.choices.last;
    final wallet = run.money;
    applyDialogueChoice(run, meal, tea);
    expect(run.money, wallet - 16);
    expect(run.energy, 40);
    expect(tea.statDeltas, {'social': 1});
    expect(
        campusRegularDialogueScene('campusBreakfast')!.choices.last.grantItemId,
        'iced_americano');
    expect(campusRegularDialogueScene('gcc')!.choices.map((c) => c.grantItemId),
        isNot(contains('printing_voucher')));

    for (final id in ['lab', 'offlineDemo']) {
      final cluster = campusRegularDialogueScene(id)!;
      expect(cluster.linesZh.single, allOf(contains('SSH'), contains('scp')));
      expect(
          cluster.choices.map((c) => c.requiredItemId), everyElement(isNull));
      expect(cluster.choices.first.statDeltas, {'energy': -2, 'tech': 3});
      expect(cluster.choices.last.statDeltas, {'energy': -1, 'tech': 2});
    }
    final expo = campusRegularDialogueScene('expo')!;
    expect(expo.choices.map((c) => c.moneyDelta), everyElement(0));
    expect(expo.choices.last.energyRecovery, 1);
    expect(campusRegularDialogueScene('fair')!.linesZh.single,
        allOf(contains('Student Worker'), contains('工时')));

    final oden = campusExtraEventsById['lawson_oden_midnight']!;
    expect(oden.lineZh, contains('全家便利店'));
    expect(oden.lineZh, contains('两个直筒纸杯'));
    expect(oden.lineEn, contains('FamilyMart'));
    expect(oden.lineEn, contains('two straight-sided paper cups'));
    expect(oden.dialogue.choices.map((c) => c.moneyDelta), [-16, -10, -9]);
    expect(oden.dialogue.choices.first.grantItemId, 'energy_drink');
    final gpa = campusExtraEventsById['ev_canteen_gpa_anxiety']!;
    expect(gpa.dialogue.choices[1].statDeltas, {'energy': 2});
    final dinner = campusExtraEventsById['ev_dayuwan_new_spot']!;
    expect(dinner.dialogue.choices.map((c) => c.moneyDelta), [-120, -85, -75]);
    expect(dinner.dialogue.choices[1].energyRecovery, 2);
    expect(dinner.lineZh, contains('AA'));
  });

  test('weekly outings cover all 16 registered activities in either campaign',
      () {
    const expected = {
      'exhibit',
      'campusCatPlay',
      'tieredShorts',
      'filmScoreRoom',
      'bayBoardGame',
      'homeMatch',
      'band',
      'clubMusical',
      'bayRide',
      'alumniCoffee',
      'fieldTripWanxiang',
      'fieldTripFilmArchive',
      'fieldTripYipuGarden',
      'fieldTripMuseumOfWu',
      'couplets',
      'dragonBoat',
    };
    for (final weeks in [7, 24]) {
      final run = CampusRun.fresh(87, campaignWeeks: weeks);
      final seen = <String>{};
      for (var week = 1; week <= weeks; week++) {
        run.totalWeekPlayed = week;
        final ids = campusWeeklyOutings(run).map((task) => task.id).toList();
        expect(ids.toSet(), hasLength(ids.length));
        expect(ids.length, inInclusiveRange(2, 3));
        final restored = CampusRun.fromJson(run.toJson());
        expect(campusWeeklyOutings(restored).map((task) => task.id), ids);
        expect(ids.contains('couplets'),
            weeks == 7 ? week == 5 : const {9, 17}.contains(week));
        expect(ids.contains('dragonBoat'),
            weeks == 7 ? week == 7 : const {12, 20}.contains(week));
        seen.addAll(ids);
      }
      expect(seen, expected);
      for (final id in seen) {
        final task = campusRotatingOuting(id)!;
        expect(campusSceneSpec(task), same(campusSceneRegistry[id]),
            reason: id);
      }
    }
  });

  test('field trips settle bilingual choices with distinct configured rewards',
      () {
    const expected = {
      'fieldTripWanxiang': ('tech', 4),
      'fieldTripFilmArchive': ('social', 4),
      'fieldTripYipuGarden': ('energy', 2),
      'fieldTripMuseumOfWu': ('academic', 4),
    };
    for (final MapEntry(key: id, value: (metric, reward)) in expected.entries) {
      final run = CampusRun.fresh(90)
        ..majorId = 'amcs'
        ..energy = 70
        ..money = 100;
      final trip = campusRotatingOuting(id)!;
      final choice = campusOutingChoice(id)!;
      final scene = resolvePostAnimationDialogue(run, 'life', sceneSource: id);
      expect(scene.sceneId, 'regular:$id');
      expect(scene.linesEn, [trip.detail.$1]);
      expect(scene.linesZh, [trip.detail.$2]);
      expect(scene.choices, hasLength(2));
      expect(scene.choices.first.labelEn, choice.label.$1);
      expect(scene.choices.first.labelZh, choice.label.$2);
      expect(scene.choices.first.resultTextEn, choice.result.$1);
      expect(scene.choices.first.resultTextZh, choice.result.$2);
      expect(scene.choices.first.statDeltas[metric], reward);
      applyDialogueChoice(run, scene, scene.choices.first);
      expect(run.money, 100);
      expect(run.energy, 70 + (choice.stats['energy'] ?? 0));
    }
  });
  test('selected outings keep their text, dedicated scene and real choices',
      () {
    final run = CampusRun.fresh(90)
      ..majorId = 'amcs'
      ..energy = 70
      ..money = 100;
    for (final id in [
      'exhibit',
      'campusCatPlay',
      'bayBoardGame',
      'alumniCoffee'
    ]) {
      final outing = campusRotatingOuting(id)!;
      final scene = resolvePostAnimationDialogue(run, 'life', sceneSource: id);
      final choice = campusOutingChoice(id)!;
      expect(scene.sceneId, 'regular:$id');
      expect(scene.linesEn, [outing.detail.$1]);
      expect(scene.linesZh, [outing.detail.$2]);
      expect(scene.choices.first.statDeltas, choice.stats);
      expect(dialogueChoiceMoneyCost(run, scene.choices.first), choice.cost);
      expect(scene.choices.last.moneyDelta, 0);
    }
    final scene = resolvePostAnimationDialogue(
      run,
      'life',
      sceneSource: 'bayBoardGame',
    );
    applyDialogueChoice(run, scene, scene.choices.first);
    expect(run.money, 82);
    expect(run.energy, 68);
    expect(run.social, 33);
  });

  for (final (locale, id) in [
    (const Locale('en'), 'exhibit'),
    (const Locale('zh'), 'bayBoardGame'),
  ]) {
    testWidgets('weekly outing $id reaches its live scene and result',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final seed = List.generate(10, (i) => i).firstWhere(
        (seed) => campusWeeklyOutings(CampusRun.fresh(seed))
            .any((task) => task.id == id),
      );
      final run = CampusRun.fresh(seed)
        ..majorId = 'amcs'
        ..energy = 70
        ..money = 100
        ..enrolledCourseIds = ['MATH105'];
      if (id == 'exhibit') run.roguelikeCounters['sparkMissStreak'] = 11;
      var commits = 0;
      await tester.pumpWidget(_app(
          CampusRoguelikeDashboard(
            run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
            appearance: const CampusAppearance(),
            onHome: () {},
            onAction: (actionId) async {
              expect(actionId, 'life');
              CampusRoguelikeEngine.performAction(run, actionId);
              commits++;
              return true;
            },
          ),
          locale: locale));
      final group = find.byKey(
        const PageStorageKey('campus-action-group-weekly-campus-outings'),
      );
      await tester.scrollUntilVisible(
        group,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(group), alignment: .5);
      await tester.pumpAndSettle();
      final groupTile =
          find.descendant(of: group, matching: find.byType(ListTile)).first;
      expect(groupTile.hitTestable(), findsOneWidget);
      await tester.tap(groupTile.hitTestable());
      await tester.pumpAndSettle();
      final card = find.byKey(ValueKey('weekly-action-card-life-$id'));
      await Scrollable.ensureVisible(tester.element(card), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(card.hitTestable());
      await tester.pumpAndSettle();
      final rendered = tester.widget<CampusEventScene>(
        find.byKey(ValueKey('roguelike-scene-$id')),
      );
      expect(rendered.spec, same(campusSceneRegistry[id]));
      expect(rendered.live, isTrue);
      final overlay = tester.widget<CampusDialogueOverlay>(
        find.byType(CampusDialogueOverlay),
      );
      final copy = campusRotatingOuting(id)!.detail;
      expect(overlay.scene.linesEn, [copy.$1]);
      expect(overlay.scene.linesZh, [copy.$2]);
      final choice = overlay.scene.choices.first;
      final button = find.byKey(ValueKey(choice.choiceId));
      await Scrollable.ensureVisible(tester.element(button), alignment: .5);
      await tester.pumpAndSettle();
      if (id == 'bayBoardGame') {
        expect(find.textContaining('−¥18'), findsOneWidget);
      }
      await tester.tap(button.hitTestable());
      await tester.pump(const Duration(seconds: 1));
      expect(
          find.byKey(const ValueKey('dialogue-feedback-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('dialogue-player-reaction')),
          findsOneWidget);
      expect(run.sceneSeenCount(id), 1);
      expect(commits, 1);
      if (id == 'bayBoardGame') expect(run.money, 82);
      if (id == 'exhibit') {
        expect(find.byKey(const ValueKey('campus-inspired-result')),
            findsOneWidget);
        expect(find.byKey(const ValueKey('campus-spark-breakdown')),
            findsOneWidget);
        expect(run.roguelikeCounters['sparkMissStreak'], 0);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Collection renames an NPC and updates the saved event copy',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final engine = CampusEngine(GameCatalog('{"courses":[]}', '[]'), 1000);
    final run = CampusRun.fresh(15)
      ..enrolledCourseIds = ['MATH105']
      ..majorId = 'behavioral'
      ..sessionIndex = 3
      ..totalWeekPlayed = 5
      ..scheduledRandomEventWeek = 5
      ..scheduledRandomEventIds = ['behavior_subject']
      ..roguelikeCounters['studyActionCount'] = 1;
    final save = GameSave()..campus = run;

    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      initialTab: CampusTab.collection,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      onRenameContact: (id, name) async {
        engine.apply(save,
            {'action': 'renameCampusContact', 'contactId': id, 'name': name});
        return true;
      },
    )));
    await tester.tap(find.byKey(const ValueKey('collection-section-people')));
    await tester.pumpAndSettle();
    final edit = find.byKey(const ValueKey('campus-rename-che'));
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('campus-contact-name-field')),
      'LinLin',
    );
    await tester.tap(find.byKey(const ValueKey('campus-contact-name-save')));
    await tester.pumpAndSettle();
    expect(find.text('LinLin'), findsOneWidget);
    final restored = GameSave.fromJson(save.toJson()).campus!;
    expect(restored.contactNames, {'che': 'LinLin'});

    final event = campusExtraEventsById['behavior_subject']!;
    expect(event.titleFor(CampusRun.fresh(2)).$2, contains(' 小林 '));
    expect(event.titleFor(restored).$2, contains(' LinLin '));
    expect(event.dialogueFor(restored).linesZh.single, contains(' LinLin '));
    expect(event.dialogueFor(restored).speakerNameEn, 'LinLin');
    expect(event.dialogueFor(restored).speakerNameZh, 'LinLin');
    expect(
        campusExtraEventsById['amcs_solver_divergence']!.titleFor(restored).$2,
        startsWith('【AMCS】'));
    await tester.tap(find.text('Campus').hitTestable());
    await tester.pumpAndSettle();
    final card =
        find.byKey(const ValueKey('weekly-event-card-behavior_subject'));
    await tester.scrollUntilVisible(card, 130,
        scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(card), alignment: .45);
    await tester.pumpAndSettle();
    await tester.tap(card.hitTestable());
    await tester.pumpAndSettle();
    final overlay = find.byType(CampusDialogueOverlay);
    expect(tester.widget<CampusDialogueOverlay>(overlay).title,
        contains(' LinLin '));
    expect(find.text('LinLin'), findsOneWidget);
    expect(find.byKey(const ValueKey('roguelike-double-hud')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('one tap opens homework with exact cost and usable healing item',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(14)
      ..enrolledCourseIds = ['MATH105']
      ..majorId = 'amcs'
      ..energy = 46
      ..currentSeasonPlan = 'take_rest'
      ..consumables['energy_drink'] = 1;
    final charge = CampusRoguelikeEngine.actionEnergyCost(run, 'class');
    var commits = 0;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (id) async {
        CampusRoguelikeEngine.performAction(run, id);
        commits++;
        return true;
      },
    )));
    final study = find.byKey(const PageStorageKey('campus-action-group-class'));
    await tester.scrollUntilVisible(
      study,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    final studyHeader = find.descendant(of: study, matching: find.byType(ListTile)).first;
    await Scrollable.ensureVisible(tester.element(studyHeader), alignment: .25);
    await tester.pumpAndSettle();
    await tester.tap(studyHeader.hitTestable());
    await tester.pumpAndSettle();
    final classCard = find.byKey(const ValueKey('weekly-action-card-class'));
    await Scrollable.ensureVisible(
      tester.element(classCard),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    expect(classCard.hitTestable(), findsOneWidget);
    await tester.tap(classCard);
    await tester.pumpAndSettle();

    expect(
        find.byKey(const ValueKey('campus-action-event-picker')), findsNothing);
    final dialogue = tester
        .widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    expect(dialogue.scene.sceneId, campusRegularDialogueScene('gcc')!.sceneId);
    final choice = find.byKey(ValueKey(dialogue.scene.choices.first.choiceId));
    expect(choice, findsOneWidget);
    expect(find.text('−$charge Energy'), findsWidgets);
    expect(run.sceneSeenCount('gcc'), 0);
    final hud = find.byKey(const ValueKey('roguelike-double-hud'));
    expect(hud, findsOneWidget);
    final supplies = find.byKey(const ValueKey('campus-event-supplies'));
    if (supplies.evaluate().isNotEmpty) {
      await Scrollable.ensureVisible(tester.element(supplies), alignment: .45);
      await tester.pumpAndSettle();
      await tester.tap(supplies.hitTestable());
      await tester.pumpAndSettle();
    }
    final use = find.byKey(const ValueKey('campus-event-use-energy_drink'));
    await Scrollable.ensureVisible(tester.element(use), alignment: .45);
    await tester.pumpAndSettle();
    await tester.tap(use.hitTestable());
    await tester.pumpAndSettle();
    expect(run.consumables.containsKey('energy_drink'), isFalse);
    expect(run.energy, 71);
    expect(commits, 0);
    final before = run.energy;
    await Scrollable.ensureVisible(tester.element(choice), alignment: .45);
    await tester.pumpAndSettle();
    await tester.tap(choice.hitTestable());
    await tester.pump(const Duration(seconds: 1));
    expect(
        find.byKey(const ValueKey('dialogue-feedback-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-continue')), findsOneWidget);
    expect(commits, 1);
    expect(hud, findsOneWidget);
    expect(find.byType(CampusMiniWalk), findsNothing);
    final portrait = tester.widget<CampusPortrait>(
        find.byKey(const ValueKey('dialogue-player-reaction')));
    final eventView = find.byKey(const ValueKey('campus-active-event'));
    final scroll =
        find.descendant(of: eventView, matching: find.byType(Scrollable)).first;
    tester.state<ScrollableState>(scroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    final scene = find.byKey(const ValueKey('roguelike-scene-gcc'));
    expect(tester.widget<CampusEventScene>(scene).resultExpression,
        portrait.expression);
    expect(
        find.descendant(
            of: hud, matching: find.textContaining('${before - charge} /')),
        findsOneWidget);
    final next = find.byKey(const ValueKey('dialogue-continue'));
    await tester.scrollUntilVisible(next, 140, scrollable: scroll);
    await Scrollable.ensureVisible(tester.element(next), alignment: .45);
    await tester.pumpAndSettle();
    await tester.tap(next.hitTestable());
    await tester.pump(const Duration(milliseconds: 220));
    expect(commits, 1);
    expect(run.energy, before - charge);
    expect(run.sceneSeenCount('gcc'), 1);
    expect(find.byKey(const ValueKey('campus-met-classmate')), findsNothing);
    expect(run.studentHistory, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets(
      'a missed choice freezes the original sprite on the portrait expression',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const eventId = 'lawson_oden_midnight';
    const choiceId = '$eventId:b';
    final event = campusExtraEventsById[eventId]!;
    final run = Iterable.generate(200, (seed) => CampusRun.fresh(seed))
        .firstWhere((candidate) {
      final choice = event
          .dialogueFor(candidate)
          .choices
          .singleWhere((item) => item.choiceId == choiceId);
      return resolveDialogueRisk(candidate, choice)?.outcome ==
          DialogueRiskOutcome.miss;
    })
      ..enrolledCourseIds = ['MATH105']
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = [eventId];
    const appearance = CampusAppearance();
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: appearance,
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('weekly-event-card-$eventId'));
    await tester.scrollUntilVisible(card.hitTestable(), 120,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(card.hitTestable());
    await tester.pumpAndSettle();

    final eventPage = find.byKey(const ValueKey('campus-active-event'));
    final eventScroll = find
        .descendant(
          of: eventPage,
          matching: find.byType(Scrollable),
        )
        .first;
    final choice = find.byKey(const ValueKey(choiceId));
    await tester.scrollUntilVisible(choice.hitTestable(), 110,
        scrollable: eventScroll);
    await tester.tap(choice.hitTestable());
    await tester.pumpAndSettle();

    final expected = campusReactionFace(event.dialogue.sceneId,
        event.dialogue.expressionTag, CampusFaceBeat.miss, run.seed + 18);
    final portrait = tester.widget<CampusPortrait>(
        find.byKey(const ValueKey('dialogue-player-reaction')));
    expect(portrait.expression, expected);
    expect(portrait.frame, campusReactionFrame(appearance.look, expected));
    expect(find.byType(CampusMiniWalk), findsNothing);

    tester.state<ScrollableState>(eventScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    final scene = find.byKey(const ValueKey('roguelike-scene-$eventId'));
    expect(tester.widget<CampusEventScene>(scene).resultExpression, expected);
    final paints =
        find.descendant(of: scene, matching: find.byType(CustomPaint));
    final dynamic painter = tester.widget<CustomPaint>(paints.first).painter;
    expect(painter.spriteExpression(false), spriteExpressionFor(expected));
    expect(painter.settledPlayerFace, spriteExpressionFor(expected));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dinner choices show all three fixed AA prices', (tester) async {
    final run = CampusRun.fresh(85)
      ..energy = 80
      ..enrolledCourseIds = ['MATH105']
      ..majorId = 'amcs'
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['ev_dayuwan_new_spot'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    final event = find.text(campusEventTitleEn(
      campusExtraEventsById['ev_dayuwan_new_spot']!,
    ));
    await Scrollable.ensureVisible(tester.element(event), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(event.hitTestable());
    await tester.pumpAndSettle();
    for (final price in [120, 85, 75]) {
      expect(find.textContaining('−¥$price'), findsOneWidget);
    }
    expect(find.textContaining('ev_dayuwan_new_spot'), findsNothing);
  });

  testWidgets('saved counts and affinity are available by tapping a classmate',
      (tester) async {
    CampusRelationshipEpisode entry(String kind, int points) =>
        CampusRelationshipEpisode(
          id: 'encounter:$kind',
          bond: CampusBond.friendship,
          contact: const ('Che', '阿澈'),
          title: const ('By the lake', '在湖边'),
          message: const ('Dinner is over', '吃完饭了'),
          action: const ('Ask them out', '约下周见面'),
          success: const ('We talked', '聊了会儿'),
          affinity: points,
          romanticOutcome: kind,
        );
    final run = CampusRun.fresh(15)
      ..studentHistory['che'] = [
        entry('date', 2),
        entry('rejection', -1),
        entry('class', 0),
        entry('meal', 0),
        entry('club', 0),
      ];
    final restored = CampusRun.fromJson(run.toJson());
    await tester.pumpWidget(_app(Scaffold(
      body: CampusNetworkSheet(run: restored),
    )));
    await tester.tap(find.text('Xiao Lin'));
    await tester.pumpAndSettle();
    expect(find.text('Affinity 1'), findsOneWidget);
    expect(find.text('Dates 1'), findsOneWidget);
    expect(find.text('Rejected 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('contact-episode-encounter:date')),
        findsNothing);
    expect(find.byKey(const ValueKey('contact-episode-encounter:class')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('contact-episode-encounter:meal')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('contact-episode-encounter:club')),
        findsOneWidget);
    expect(find.textContaining('5 encounters total'), findsOneWidget);
    expect(find.textContaining('Lv'), findsNothing);
  });
}
