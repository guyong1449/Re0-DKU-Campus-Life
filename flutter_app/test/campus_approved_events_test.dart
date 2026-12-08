import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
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
  test('the conference follows the selected major', () {
    final conference = approvedCampusEventsById['acad:ballroomConference']!;
    final humanities = _run(7)..majorId = 'humanities';
    final amcs = _run(7)..majorId = 'amcs';
    final environment = _run(7)..majorId = 'env_sci';
    expect(conference.title, ('Academic Conference', '学术会议'));
    expect(conference.dialogueFor(amcs).linesZh.single, contains('数值实验'));
    expect(conference.dialogueFor(environment).linesZh.single, contains('营养盐'));
    expect(conference.dialogueFor(humanities).linesZh.single, contains('档案'));
  });

  test('50 event scripts, 146 choices and 72 real workshop scenes', () {
    final run = _run(7);
    expect(approvedCampusEvents.length, 50);
    expect(approvedCampusEvents.map((e) => e.id).toSet().length, 50);
    final keys = <String>{};
    final han = RegExp(r'[㐀-鿿]');
    for (final event in approvedCampusEvents) {
      final scene = event.dialogueFor(run);
      final observed = const {
        'festival:baySpringFireworks',
        'acad:ballroomConference',
        'acad:cctTheaterTalk',
        'acad:srsPoster',
      }.contains(event.id) ? 2 : 3;
      expect(scene.choices.length, observed, reason: event.id);
      expect(scene.linesZh.single, event.bodyFor(run).$2);
      expect(scene.linesEn.single, isNot(matches(han)));
      for (final choice in scene.choices) {
        expect(choice.labelEn, isNot(matches(han)));
        expect(choice.resultTextEn, isNot(matches(han)));
        expect(choice.labelZh, isNotEmpty);
        expect(choice.resultTextZh, isNotEmpty);
      }
      for (final key in event.sceneKeys) {
        final spec = campusSceneRegistry[key];
        expect(spec, isNotNull, reason: key);
        expect(spec!.setting, isNot(CampusSetting.courtyard), reason: key);
        expect(
            spec.activity,
            isNot(anyOf(
                CampusSceneActivity.pickup, CampusSceneActivity.microwave)),
            reason: key);
        if (event.workshop) keys.add(key);
      }
    }
    expect(keys.length, 72);
    expect(
        keys,
        campusSceneRegistry.keys
            .where((k) => k.startsWith('workshop/'))
            .toSet());
  });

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

  test(
      'fixed research preserves the authored base cost and applies practice once',
      () {
    final run = _run(31)
      ..tech = 50
      ..energy = 55;
    final event = approvedCampusEventsById['acad:algoRelay']!;
    final plain = event.dialogueFor(run).choices[1];
    expect(plain.statDeltas['energy'], -18);
    final plainChance = dialogueRiskSuccessChance(run, plain);
    run.roguelikeCounters[WeeklyClassBuff.practice.key] = 1;
    final practiced = event.dialogueFor(run).choices[1];
    expect(practiced.statDeltas['energy'], -14);
    expect(dialogueRiskSuccessChance(run, practiced),
        closeTo(plainChance + .06, .00001));
    settleApprovedCampusOption(
        run, event, 'research', event.sceneKeyFor(run), practiced,
        earnedRewards: true, energyCap: 100);
    CampusRoguelikeEngine.performAction(run, 'research');
    expect(run.energy, 41);
    expect(WeeklyClassBuff.practice.remaining(run), 0);
  });

  test('paid authored meal only charges its listed price; risk miss still pays',
      () {
    final run = _run(19)
      ..energy = 50
      ..money = 100
      ..social = 31;
    final e = approvedCampusEventsById['outing:mammamiaPizza']!;
    final c = e.dialogueFor(run).choices[1];
    settleApprovedCampusOption(run, e, 'meal', e.sceneKeyFor(run), c,
        earnedRewards: false, energyCap: 100);
    CampusRoguelikeEngine.performAction(run, 'meal', actionFlipped: true);
    expect(run.money, 72);
    expect(run.energy, 50);
    expect(run.social, 31);
    expect(run.sceneSeenCount(e.id), 1);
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
    expect(variants.length, greaterThanOrEqualTo(64));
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
