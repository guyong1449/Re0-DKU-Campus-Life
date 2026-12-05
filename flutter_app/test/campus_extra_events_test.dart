import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('65 events keep the requested bilingual category split', () {
    expect(campusExtraEvents, hasLength(65));
    expect(campusExtraEvents.map((event) => event.id).toSet(), hasLength(65));
    expect(campusExtraEvents.where((event) => event.group == 'major'),
        hasLength(33));
    expect(campusExtraEvents.where((event) => event.group == 'daily'),
        hasLength(16));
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
      'badmintonHall',
      'swim',
    };
    for (final event in campusExtraEvents) {
      expect(event.lineZh.runes.length, inInclusiveRange(15, 55),
          reason: event.id);
      expect(event.lineEn, isNotEmpty, reason: event.id);
      expect(event.dialogue.linesZh, [event.lineZh]);
      expect(event.dialogue.linesEn, [event.lineEn]);
      expect(event.dialogue.choices, hasLength(3), reason: event.id);
      expect(event.dialogue.choices.map((choice) => choice.choiceId).toSet(),
          hasLength(3),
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

  test('all rewritten events use dedicated choices instead of shared copy', () {
    const preservedIds = {
      'anonymous_treehole',
      'two_crushes_table',
      'summer_research_rival',
      'encrypted_usb',
      'rain_bus_breakdown',
    };
    const removedZh = {
      '先把逻辑理清',
      '先做小规模复现',
      '先和现场的人聊聊',
      '先算清时间与报酬',
      '先让自己缓一缓',
      '先留出余地',
    };
    const removedEn = {
      'Clarify the logic first',
      'Run a small reproduction first',
      'Talk with the people on site',
      'Check the time and pay first',
      'Pause and recover first',
      'Leave some breathing room',
    };
    final rewritten = campusExtraEvents.where(
      (event) => !preservedIds.contains(event.id),
    );
    final safeResultsZh = <String>{};
    final riskResultsZh = <String>{};
    final restResultsZh = <String>{};
    for (final event in rewritten) {
      final choices = event.dialogue.choices;
      for (final choice in choices) {
        expect(removedZh, isNot(contains(choice.labelZh)), reason: event.id);
        expect(removedEn, isNot(contains(choice.labelEn)), reason: event.id);
      }
      final riskChoice = choices.singleWhere((choice) => choice.isRisky);
      final steadyChoices = choices.where((choice) => !choice.isRisky).toList();
      expect(safeResultsZh.add(steadyChoices[0].resultTextZh), isTrue,
          reason: '${event.id} safe result must be dedicated');
      expect(riskResultsZh.add(riskChoice.resultTextZh), isTrue,
          reason: '${event.id} risk result must be dedicated');
      expect(restResultsZh.add(steadyChoices[1].resultTextZh), isTrue,
          reason: '${event.id} rest result must be dedicated');
      expect(riskChoice.riskMissTextZh, '这次没成，但后劲很大。', reason: event.id);
      expect(riskChoice.riskMissTextEn,
          'Didn\'t work out this time—and it lingers.',
          reason: event.id);
    }

    for (final id in preservedIds) {
      final choices = campusExtraEventsById[id]!.dialogue.choices;
      expect(choices[0].choiceId, 'extra_focus:$id');
      expect(choices[2].choiceId, 'extra_pace:$id');
    }
  });

  test('requested real-world event rewrites keep exact scenes and rewards', () {
    final badminton = campusExtraEventsById['lawn_badminton_match']!;
    expect(badminton.titleZh, '体育馆羽毛球临时约球');
    expect(badminton.titleEn, 'Last-minute gym badminton');
    expect(badminton.sceneSource, 'badmintonHall');
    expect(badminton.lineZh, contains('体育馆刚空出一块晚间场地'));

    final professor = campusExtraEventsById['lawson_professor']!;
    final professorWalk = professor.dialogue.choices[1];
    expect(professorWalk.labelZh, '和教授寒暄聊到很晚，顺路又绕校园一起散了会儿步');
    expect(professorWalk.labelEn,
        'Chat with the professor late into the night and take a campus walk');
    expect(professorWalk.requiredContactId, 'mentor_club');
    expect(professorWalk.statDeltas, {'academic': 2, 'social': 3, 'energy': 2});
    expect(professorWalk.contactDelta, 4);
    expect(professorWalk.riskNearTextZh, contains('研究方向'));

    final tutoring = campusExtraEventsById['peer_tutoring']!;
    expect(tutoring.titleZh, '周末兼职家教');
    expect(tutoring.titleEn, 'Weekend tutoring gig');
    expect(tutoring.dialogue.choices[0].statDeltas, {'academic': 1});
    expect(tutoring.dialogue.choices[0].moneyDelta, 80);
    expect(tutoring.dialogue.choices[1].statDeltas, {'social': 2});
    expect(tutoring.dialogue.choices[1].moneyDelta, 160);
    expect(tutoring.dialogue.choices[2].statDeltas, {'energy': 1});
    expect(tutoring.dialogue.choices[2].moneyDelta, 60);

    final photography = campusExtraEventsById['event_photography']!;
    expect(photography.titleZh, '校外活动摄影跟拍');
    expect(photography.titleEn, 'Off-campus event photography');
    expect(photography.lineZh, contains('校内摄影活动认识的人介绍'));
    expect(photography.lineZh, contains('竖屏素材'));
    expect(photography.dialogue.choices[1].requiredItemId, 'retro_ccd_camera');

    final kunshan = campusExtraEventsById['used_textbook_resale']!;
    expect(kunshan.titleZh, '昆山本地高分学科辅导');
    expect(kunshan.titleEn, 'Local Kunshan tutoring post');
    expect(kunshan.lineZh, contains('试讲二十分钟'));
    expect(kunshan.dialogue.choices[0].statDeltas, {'academic': 1});
    expect(kunshan.dialogue.choices[0].moneyDelta, 100);
    expect(kunshan.dialogue.choices[1].statDeltas, {'academic': 2});
    expect(kunshan.dialogue.choices[1].moneyDelta, 180);
    expect(kunshan.dialogue.choices[2].statDeltas, {'energy': 1});
    expect(kunshan.dialogue.choices[2].moneyDelta, 60);
  });

  test('concert ticket DM joins the pressure pool with the exact three paths',
      () {
    final event = campusExtraEventsById['concert_ticket_dm']!;
    expect(event.titleZh, '有人私信转出演唱会门票');
    expect(event.titleEn, 'A DM offering a concert ticket');
    expect(event.sceneSource, 'music');
    expect(event.pool, CampusEventPool.pressure);
    expect(event.lineZh, '你一直蹲的歌手巡演抢票秒空，正遗憾时，忽然有人私信说手里多出一张好位置的票想原价转出。');
    expect(event.lineEn,
        'Tickets for your favorite artist sold out in seconds—then a DM pops up offering a great seat at face value.');

    final safe = event.dialogue.choices[0];
    expect(safe.labelZh, '坚持走官方实名转票平台核验，确认无误再付款去看场爽的');
    expect(safe.labelEn,
        'Verify through the official transfer platform before paying');
    expect(safe.statDeltas, {'energy': 5, 'social': 1});
    expect(safe.moneyDelta, -120);

    final risk = event.dialogue.choices[1];
    expect(risk.labelZh, '赌一把手速直接锁定内场好座，顺便认识同担搭子');
    expect(risk.labelEn, 'Take the chance on a great floor seat right away');
    expect(risk.statDeltas, {'energy': 8, 'social': 3});
    expect(risk.moneyDelta, -100);
    expect(risk.riskBaseChance, .50);
    expect(risk.riskIfRouteId, 'greed');
    expect(risk.advanceIfRouteId, 'greed');
    expect(risk.isIfHook, isTrue);

    final rest = event.dialogue.choices[2];
    expect(rest.labelZh, '觉得私信太玄乎果断婉拒，留在宿舍听现场录音');
    expect(rest.labelEn,
        'Decline the sketchy DM and listen to live recordings in the dorm');
    expect(rest.statDeltas, {'energy': 2});
    expect(rest.moneyDelta, 0);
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
      hasLength(23),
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
    final paid = tutoring.dialogue.choices.first;
    applyDialogueChoice(run, tutoring.dialogue, paid);
    expect(run.money, 380);
    expect(run.totalMoneyEarned, 80);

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
