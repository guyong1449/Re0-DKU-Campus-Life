import 'package:dku_amcs_os_simulator/domain/engine/campus_approved_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_footprints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

CampusRun _run(int seed, {int weeks = 24}) {
  final run = CampusRun.fresh(seed, campaignWeeks: weeks)
    ..enrolledCourseIds = ['CS101', 'MATH105', 'CCORE101'];
  CampusRoguelikeEngine.initializeNewRun(run);
  return run;
}

void main() {
  test('visiting persists the discovery and preserves the same scene on reopen',
      () {
    var run = _run(19);
    final event = selectApprovedCampusEvent(run, 'class')!;
    final key = event.sceneKeyFor(run);
    recordApprovedCampusVisit(run, event, 'class', key);
    run = CampusRun.fromJson(run.toJson());
    expect(run.sceneSeenCount(event.id), 1);
    expect(run.memories, isNot(contains('approvedCompleted:${event.id}')));
    expect(selectApprovedCampusEvent(run, 'class')?.id, event.id);
    expect(event.sceneKeyFor(run), key);
    recordApprovedCampusVisit(run, event, 'class', key);
    expect(run.sceneSeenCount(event.id), 1);
  });

  test('every workshop plays each of its 12 distinct variants before repeating',
      () {
    for (final event in approvedCampusEvents.where((event) => event.workshop)) {
      final run = _run(13);
      final keys = <String>{};
      final family = switch (event.id) {
        'workshop:research' => 'research',
        'workshop:film' || 'workshop:photo' => 'life',
        _ => 'class',
      };
      for (var i = 0; i < 12; i++) {
        final key = event.sceneKeyFor(run);
        expect(keys.add(key), isTrue, reason: event.id);
        recordApprovedCampusVisit(run, event, family, key);
        run.totalWeekPlayed++;
      }
      expect(keys, event.sceneKeys.toSet());
    }
  });

  test('paper milestones are sequential and survive save/reload', () {
    var run = _run(11);
    final ids = ['paperDraft', 'paperSubmit', 'paperReply', 'paperDecision'];
    run.roguelikeCounters['researchActionCount'] = 100;
    for (final (index, id) in ids.indexed) {
      run.roguelikeCounters['researchActionCount'] = (index + 1) * 2 - 1;
      expect(selectApprovedCampusEvent(run, 'research')?.id, isNot('acad:$id'));
      run.roguelikeCounters['researchActionCount'] = (index + 1) * 2;
      final e = selectApprovedCampusEvent(run, 'research')!;
      expect(e.id, 'acad:$id');
      settleApprovedCampusOption(run, e, 'research', e.sceneKeyFor(run),
          e.dialogueFor(run).choices.first,
          earnedRewards: true, energyCap: 100);
      CampusRoguelikeEngine.performAction(run, 'research');
      run = CampusRun.fromJson(run.toJson());
      expect(run.sceneSeenCount('acad:$id'), 1);
      expect(run.memories, contains('approvedCompleted:acad:$id'));
      run.totalWeekPlayed++;
    }
  });

  test('seeded campaigns exercise all authored IDs without getting stuck', () {
    final seen = <String>{};
    final variants = <String>{};
    var total = 0;
    const actions = ['class', 'research', 'life', 'social', 'club', 'meal'];
    for (var seed = 0; seed < 256; seed++) {
      final run = _run(seed, weeks: seed.isEven ? 24 : 7);
      for (var step = 0;
          (run.roguelikeCounters['campaignComplete'] ?? 0) == 0;
          step++) {
        expect(step, lessThan(400), reason: 'campaign got stuck: seed $seed');
        final festival = autoFestivalForWeek(run);
        if (festival != null) {
          run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
          final key = festival.sceneKeyFor(run);
          final fScene = festival.dialogueFor(run);
          final fChoice = fScene.choices
              .firstWhere((choice) => choiceMeetsStatRequirements(run, choice));
          if (!festival.id.startsWith('legacyFestival:')) seen.add(festival.id);
          settleApprovedCampusOption(run, festival, 'life', key, fChoice,
              earnedRewards: true,
              energyCap: CampusRoguelikeEngine.energyMaxForRun(run));
          total++;
        }
        final slot = run.roguelikeCounters['actionSlot'] ?? 1;
        if (slot > 8 || run.energy < 10) {
          CampusRoguelikeEngine.performAction(run, 'rest');
          continue;
        }
        final id = actions[(step + seed) % actions.length];
        final scene = resolvePostAnimationDialogue(run, id,
            allowApproved: true, suppressStoryMilestone: true);
        final event = approvedCampusEventsById[scene.sceneId];
        if (event != null) {
          final key = event.sceneKeyFor(run);
          final choice = scene.choices
              .firstWhere((choice) => choiceMeetsStatRequirements(run, choice));
          if (!event.id.startsWith('legacyFestival:')) seen.add(event.id);
          if (event.workshop) variants.add(key);
          settleApprovedCampusOption(run, event, id, key, choice,
              earnedRewards: true,
              energyCap: CampusRoguelikeEngine.energyMaxForRun(run));
          total++;
        }
        CampusRoguelikeEngine.performAction(run, id);
      }
    }
    debugPrint('APPROVED_COVERAGE runs=256 deadlocks=0 '
        'events=${seen.length}/50 workshops=${variants.length}/72 completed=$total');
    expect(seen, approvedCampusEvents.map((e) => e.id).toSet());
  });

  testWidgets('visits and preview stay English at 360dp in Chinese mode',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = _run(19)..markSceneSeen('outing:mammamiaPizza');
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3), disableAnimations: true),
        child: child!,
      ),
      home: Scaffold(
          body: ListView(children: [
        CampusFootprints(run: run, appearance: const CampusAppearance()),
      ])),
    ));
    expect(find.text('Major & Workshops'), findsOneWidget);
    expect(find.text('Cross-Major Events'), findsOneWidget);
    expect(find.text('Seasons & Festivals'), findsOneWidget);
    await tester.tap(find.text('Campus Life'));
    await tester.pumpAndSettle();
    expect(find.text('Dayu Bay Pizza Night'), findsOneWidget);
    await tester.tap(find.text('Dayu Bay Pizza Night'));
    await tester.pumpAndSettle();
    expect(find.byType(CampusEventScene), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
