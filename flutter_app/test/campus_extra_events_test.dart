import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('64 events keep the requested bilingual category split', () {
    expect(campusExtraEvents, hasLength(64));
    expect(campusExtraEvents.map((event) => event.id).toSet(), hasLength(64));
    expect(campusExtraEvents.where((event) => event.group == 'major'),
        hasLength(33));
    expect(campusExtraEvents.where((event) => event.group == 'daily'),
        hasLength(15));
    expect(campusExtraEvents.where((event) => event.group == 'side_hustle'),
        hasLength(8));
    expect(campusExtraEvents.where((event) => event.group == 'tension'),
        hasLength(8));

    final existingSceneSources = {
      ...campusProgrammes.values
          .map((task) => task.sceneSource)
          .whereType<String>(),
      ...campusRouteTasks.keys,
      ...campusRouteTasks.values
          .map((task) => task.sceneSource)
          .whereType<String>(),
      ...campusDialogueTaskIdsByCategory.values.expand((ids) => ids),
      'swim',
    };
    for (final event in campusExtraEvents) {
      expect(event.lineZh.runes.length, inInclusiveRange(15, 35),
          reason: event.id);
      expect(event.lineEn, isNotEmpty, reason: event.id);
      expect(event.dialogue.linesZh, [event.lineZh]);
      expect(event.dialogue.linesEn, [event.lineEn]);
      expect(event.dialogue.choices.length, inInclusiveRange(2, 3),
          reason: event.id);
      expect(event.dialogue.choices.any((choice) => choice.isRisky), isTrue,
          reason: '${event.id} needs a high-risk choice');
      expect(existingSceneSources, contains(event.sceneSource),
          reason: '${event.id} must reuse an existing CampusEventScene source');
      expect(
        const {'class', 'research', 'club', 'meal', 'work', 'rest'},
        contains(event.actionId),
      );
    }
  });

  test('removed dorm and shared-document events stay gone', () {
    expect(campusExtraEventsById, isNot(contains('silent_alarm')));
    expect(campusExtraEventsById, isNot(contains('shared_doc_invisible')));
  });

  test('library closing event includes the second security reminder', () {
    final event = campusExtraEventsById['study_room_socket']!;
    expect(event.titleZh, '过了十一点保安催场');
    expect(event.lineZh, contains('又写了一小时'));
    expect(event.lineZh, contains('站在身后'));
    expect(event.dialogue.speakerNameZh, '图书馆保安');
    expect(event.dialogue.choices, hasLength(3));
    expect(
        event.dialogue.choices.where((choice) => choice.isRisky), hasLength(1));
    expect(event.dialogue.choices.where((choice) => !choice.isRisky),
        hasLength(2));
  });

  test('all 15 majors have at least two exclusive events', () {
    final declaredMajorIds =
        majorDivisionIds.values.expand((ids) => ids).toSet();
    expect(declaredMajorIds, hasLength(15));
    expect(majorPacks, hasLength(16));
    for (final majorId in declaredMajorIds) {
      final exclusive = campusExtraEvents.where(
        (event) =>
            event.majorIds.length == 1 && event.majorIds.single == majorId,
      );
      expect(exclusive.length, greaterThanOrEqualTo(2), reason: majorId);
    }
  });

  test('major, item, contact, money and IF links are all represented', () {
    expect(
      campusExtraEvents.where((event) => event.majorIds.isNotEmpty),
      hasLength(greaterThanOrEqualTo(15)),
    );
    final choices = campusExtraEvents.expand((event) => event.dialogue.choices);
    expect(
        choices.where((choice) => choice.requiredItemId != null), isNotEmpty);
    expect(choices.where((choice) => choice.requiredContactId != null),
        isNotEmpty);
    expect(choices.where((choice) => choice.moneyDelta > 0), isNotEmpty);
    expect(choices.where((choice) => choice.isIfHook), isNotEmpty);

    final run = CampusRun(7);
    final itemEvent = campusExtraEventsById['ai_fake_library']!;
    expect(itemEvent.dialogueFor(run).choices, hasLength(2));
    run.ownedItemIds.add('ai_coding_assistant');
    expect(itemEvent.dialogueFor(run).choices, hasLength(3));
  });

  test('selectors expose the whole event pool and weight matching majors', () {
    final seen = <String>{};
    for (var seed = 1; seed <= 200; seed++) {
      final run = CampusRun(seed)..majorId = 'amcs';
      for (var week = 1; week <= 24; week++) {
        seen.add(campusExtraEventFor(run, week: week).id);
      }
    }
    expect(seen, campusExtraEventsById.keys.toSet());

    var matching = 0;
    var nonMatching = 0;
    for (var seed = 1; seed <= 3000; seed++) {
      final behavioral = CampusRun(seed)..majorId = 'behavioral';
      final other = CampusRun(seed)..majorId = 'materials';
      final randomSeed = seed * 97;
      final behavioralDraw = campusExtraEventsForWeek(
        behavioral,
        rng: Random(randomSeed),
        commit: false,
      );
      final otherDraw = campusExtraEventsForWeek(
        other,
        rng: Random(randomSeed),
        commit: false,
      );
      matching += behavioralDraw
          .where((event) => event.majorIds.contains('behavioral'))
          .length;
      nonMatching += otherDraw
          .where((event) => event.majorIds.contains('behavioral'))
          .length;
    }
    expect(matching, greaterThan(nonMatching * 1.5));
  });

  test('stratified PRD scheduler gives one or two events with cooldowns', () {
    expect(
      campusExtraEvents
          .where((event) => event.pool == CampusEventPool.opportunity),
      hasLength(22),
    );
    expect(
      campusExtraEvents
          .where((event) => event.pool == CampusEventPool.pressure),
      hasLength(22),
    );
    expect(
      campusExtraEvents
          .where((event) => event.pool == CampusEventPool.turnaround),
      hasLength(20),
    );

    final run = CampusRun(2026)..majorId = 'global_health';
    final recent = <String>[];
    var secondEventDrought = 0;
    var longestSecondEventDrought = 0;
    final poolsSeen = <CampusEventPool>{};
    for (var week = 1; week <= 24; week++) {
      run.totalWeekPlayed = week;
      final events = campusExtraEventsForWeek(run);
      expect(events.length, inInclusiveRange(1, 2));
      expect(events.map((event) => event.id).toSet(), hasLength(events.length));
      for (final event in events) {
        expect(recent, isNot(contains(event.id)), reason: 'week $week');
        poolsSeen.add(event.pool);
        recent.add(event.id);
        if (recent.length > 6) recent.removeAt(0);
      }
      if (events.length == 2) {
        secondEventDrought = 0;
      } else {
        secondEventDrought++;
        longestSecondEventDrought = max(
          longestSecondEventDrought,
          secondEventDrought,
        );
      }
      expect(campusExtraEventsForWeek(run).map((event) => event.id),
          events.map((event) => event.id));
    }
    expect(longestSecondEventDrought, lessThanOrEqualTo(5));
    expect(poolsSeen, CampusEventPool.values.toSet());
  });

  test('low points favor turnarounds and surplus cash favors pressure', () {
    var healthyTurnarounds = 0;
    var lowTurnarounds = 0;
    var normalPressure = 0;
    var surplusPressure = 0;
    for (var seed = 1; seed <= 3000; seed++) {
      final healthy = CampusRun(seed)
        ..energy = 70
        ..money = 400;
      final low = CampusRun(seed)
        ..energy = 20
        ..money = 400
        ..roguelikeCounters['lastRiskMissWeek'] = 1;
      final surplus = CampusRun(seed)
        ..energy = 70
        ..money = 1200;
      final randomSeed = seed * 193;
      healthyTurnarounds += campusExtraEventsForWeek(
        healthy,
        rng: Random(randomSeed),
        commit: false,
      ).where((event) => event.pool == CampusEventPool.turnaround).length;
      lowTurnarounds += campusExtraEventsForWeek(
        low,
        rng: Random(randomSeed),
        commit: false,
      ).where((event) => event.pool == CampusEventPool.turnaround).length;
      normalPressure += campusExtraEventsForWeek(
        healthy,
        rng: Random(randomSeed + 1),
        commit: false,
      ).where((event) => event.pool == CampusEventPool.pressure).length;
      surplusPressure += campusExtraEventsForWeek(
        surplus,
        rng: Random(randomSeed + 1),
        commit: false,
      ).where((event) => event.pool == CampusEventPool.pressure).length;
    }
    expect(lowTurnarounds, greaterThan(healthyTurnarounds * 2));
    expect(surplusPressure, greaterThan(normalPressure * 1.5));
  });

  test('equipped passives raise matching opportunity-event weight', () {
    var baselineResearch = 0;
    var equippedResearch = 0;
    for (var seed = 1; seed <= 4000; seed++) {
      final baseline = CampusRun(seed);
      final equipped = CampusRun(seed)
        ..ownedItemIds = ['cloud_gpu_pack']
        ..equippedItemIds = ['cloud_gpu_pack'];
      final randomSeed = seed * 389;
      baselineResearch += campusExtraEventsForWeek(
        baseline,
        rng: Random(randomSeed),
        commit: false,
      )
          .where((event) =>
              event.pool == CampusEventPool.opportunity &&
              event.actionId == 'research')
          .length;
      equippedResearch += campusExtraEventsForWeek(
        equipped,
        rng: Random(randomSeed),
        commit: false,
      )
          .where((event) =>
              event.pool == CampusEventPool.opportunity &&
              event.actionId == 'research')
          .length;
    }
    expect(equippedResearch, greaterThan(baselineResearch * 1.05));
  });

  test('event choices apply money, contacts and an IF stage-one hook', () {
    final run = CampusRun(13);
    const success = DialogueRiskResolution(
      outcome: DialogueRiskOutcome.success,
      successChance: 1,
      insightBoosted: false,
      feedbackZh: '成功',
      feedbackEn: 'Success',
    );
    final tutoring = campusExtraEventsById['peer_tutoring']!;
    final paid = tutoring.dialogue.choices
        .singleWhere((choice) => choice.moneyDelta > 0);
    applyDialogueChoice(run, tutoring.dialogue, paid, riskResolution: success);
    expect(run.money, 420);
    expect(run.totalMoneyEarned, 120);

    final survey = campusExtraEventsById['health_community_survey']!;
    final contact = survey.dialogue.choices
        .singleWhere((choice) => choice.requiredContactId != null);
    applyDialogueChoice(run, survey.dialogue, contact, riskResolution: success);
    expect(run.socialNetwork['mentor_club']?.familiarityPoints, 6);

    final localModel = campusExtraEventsById['local_model_todo']!;
    final hook =
        localModel.dialogue.choices.singleWhere((choice) => choice.isIfHook);
    applyDialogueChoice(run, localModel.dialogue, hook,
        riskResolution: success);
    expect(run.ifProgress['advent']?.stage, 1);
  });
}
