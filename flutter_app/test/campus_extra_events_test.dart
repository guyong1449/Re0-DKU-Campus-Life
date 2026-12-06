import 'package:dku_amcs_os_simulator/domain/engine/campus_approved_events.dart';
import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('campaign progress maps to four ordered academic years', () {
    for (final (week, year) in [(1, 1), (3, 2), (5, 3), (6, 4)]) {
      final run = CampusRun.fresh(71, campaignWeeks: 7)..totalWeekPlayed = week;
      expect(run.campusActivityYear, year, reason: 'sprint week $week');
    }
    for (final (session, year) in [(1, 1), (3, 2), (6, 3), (9, 4)]) {
      final run = CampusRun.fresh(72)..sessionIndex = session;
      expect(run.campusActivityYear, year, reason: 'session $session');
    }
  });

  test('senior collaboration projects wait until year four', () {
    final projects = [
      campusExtraEventsById['signature_topic_collision']!,
      campusExtraEventsById['showcase_topic_clash']!,
    ];
    final run = CampusRun.fresh(73, campaignWeeks: 7)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 1
      ..roguelikeCounters['researchActionCount'] = 1;
    for (final event in projects) {
      expect(event.isEligible(run), isFalse, reason: event.id);
    }
    run.totalWeekPlayed = 6;
    for (final event in projects) {
      expect(event.isEligible(run), isTrue, reason: event.id);
    }
  });

  test(
      'friend invitations open in year two and gain weight after one campus action',
      () {
    const ids = {
      'behavior_subject',
      'dayuwan_water_sample',
      'curation_labels',
      'film_construction_audio',
      'two_crushes_table',
      'ev_presentation_2am',
    };
    final run = CampusRun.fresh(72, campaignWeeks: 7)..totalWeekPlayed = 1;
    final baseWeights = <String, int>{};
    for (final id in ids) {
      final event = campusExtraEventsById[id]!;
      expect(event.isEligible(run), isFalse, reason: id);
      baseWeights[id] = campusEventDrawWeight(run, event);
    }
    run.roguelikeCounters['studyActionCount'] = 1;
    for (final id in ids) {
      final event = campusExtraEventsById[id]!;
      expect(event.isEligible(run), isFalse, reason: id);
      expect(campusEventDrawWeight(run, event), greaterThan(baseWeights[id]!),
          reason: id);
    }
    run.totalWeekPlayed = 3;
    for (final id in ids) {
      expect(campusExtraEventsById[id]!.isEligible(run), isTrue, reason: id);
    }
  });

  test('advanced research events wait for year three and research experience',
      () {
    const ids = {
      'ev_outlier',
      'api_quota_midnight',
      'ai_fake_library',
      'ai_bluff_report',
      'interactive_installation',
      'ev_midnight_dm',
      'ev_ai_neuro_quip',
      'local_model_todo',
    };
    final run = CampusRun.fresh(73, campaignWeeks: 7)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 1;
    final baseWeights = <String, int>{};
    for (final id in ids) {
      final event = campusExtraEventsById[id]!;
      expect(event.isEligible(run), isFalse, reason: id);
      baseWeights[id] = campusEventDrawWeight(run, event);
    }
    run.roguelikeCounters['researchActionCount'] = 1;
    for (final id in ids) {
      final event = campusExtraEventsById[id]!;
      expect(event.isEligible(run), isFalse, reason: id);
      expect(campusEventDrawWeight(run, event), greaterThan(baseWeights[id]!),
          reason: id);
    }
    run.totalWeekPlayed = 5;
    for (final id in ids) {
      expect(campusExtraEventsById[id]!.isEligible(run), isTrue, reason: id);
    }

    final techRun = CampusRun.fresh(74, campaignWeeks: 7)
      ..majorId = 'amcs'
      ..totalWeekPlayed = 5
      ..tech = 34;
    expect(campusExtraEventsById['ev_outlier']!.isEligible(techRun), isFalse);
    techRun.tech = 35;
    expect(campusExtraEventsById['ev_outlier']!.isEligible(techRun), isTrue);

    final invited = CampusRun.fresh(75, campaignWeeks: 7)
      ..totalWeekPlayed = 5
      ..socialNetwork['senior'] =
          CampusNetworkNode(level: 4, familiarityPoints: 40);
    final meeting = campusExtraEventsById['senior_group_meeting_invite']!;
    expect(meeting.isEligible(invited), isFalse);
    final baseMeetingWeight = campusEventDrawWeight(invited, meeting);
    invited.roguelikeCounters['researchActionCount'] = 1;
    expect(meeting.isEligible(invited), isTrue);
    expect(campusEventDrawWeight(invited, meeting),
        greaterThan(baseMeetingWeight));
  });

  test('partner crises respect collaboration experience', () {
    final run = CampusRun.fresh(76, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..roguelikeCounters['socialActionCount'] = 1;
    expect(campusExtraEventsById['crisis_rainy_door']!.isEligible(run), isTrue);
    expect(
        campusExtraEventsById['crisis_midnight_call']!.isEligible(run), isTrue);
    expect(campusExtraEventsById['crisis_autumn_crossroad']!.isEligible(run),
        isFalse);
    run.totalWeekPlayed = 5;
    expect(campusExtraEventsById['crisis_autumn_crossroad']!.isEligible(run),
        isTrue);
  });

  test('offline demo requires research experience plus idle GPU quota', () {
    final run = CampusRun.fresh(77, campaignWeeks: 7)..totalWeekPlayed = 5;

    expect(campusCanRunOfflineDemo(run), isFalse);
    run.ownedItemIds.add('local_open_model');
    run.roguelikeCounters['researchActionCount'] = 1;
    expect(campusCanRunOfflineDemo(run), isTrue);

    final early = CampusRun.fresh(78, campaignWeeks: 7)
      ..tech = 39
      ..roguelikeCounters['researchActionCount'] = 1
      ..equippedItemIds = ['local_open_model'];
    expect(campusCanRunOfflineDemo(early), isTrue);
  });

  test('archived opening copy and explicitly authored scenes stay distinct',
      () {
    expect(campusDialogueTaskIdsByCategory.values.expand((ids) => ids),
        hasLength(40));
    for (final id in ['baseline', 'officeMap', 'ac']) {
      expect(campusDialogueCopies[id]!.lineZh, isNotEmpty, reason: id);
      expect(campusRegularDialogueScene(id), isNull, reason: id);
    }
    const exactLines = {
      'gcc': '共享文档冷场十分钟，光标们总算同时开始蹦字了。',
      'makeupReview': '补交窗口还亮着，你的文件名已经进化到了 final_final_3。',
      'baseline': '随便跑了十分钟的基线，居然比你调了两晚的模型还高两分。',
      'cloudHold': 'GPU 队列一动不动，扣费账单倒是很准时地跳了一格。',
      'peerMeal': '小丸子刚端上桌，对方顺手就把最后一颗夹到了你碗里。',
      'shareTable': '你们对着最后一个插座客气了三轮，最后干脆把排插串成一条龙。',
      'gradPhoto': '快门按下前一秒有人喊你名字，抓拍出来的笑反倒最自然。',
      'dormCoop': '熄灯以后，耳机里那句“赢一把就睡”听起来格外有说服力。',
    };
    for (final entry in exactLines.entries) {
      expect(campusDialogueCopies[entry.key]!.lineZh, entry.value);
    }
    expect(campusDialogueCopies['dormCoop']!.speakerZh, '室友');
  });

  test('shared fallback results use the approved Chinese copy exactly', () {
    final legacy = campusExtraEvents
        .where((event) =>
            event.dialogue.choices.first.choiceId.startsWith('extra_focus:'))
        .toList();
    expect(legacy, isEmpty);
    for (final event in legacy) {
      expect(event.dialogue.choices[0].resultTextZh, '先把最火烧眉毛的那块摁下去了，长出一口气。');
      expect(event.dialogue.choices[2].resultTextZh, '见好就收，至少没给自己挖新坑。');
    }
    final source =
        File('lib/domain/engine/campus_extra_events.dart').readAsStringSync();
    expect(source, contains('配合得意外顺手，顺便约了下次一起吃饭。'));
    expect(source, contains('话没接上茬，俩人尴尬笑完各自溜了。'));
    expect(source, contains('账算得明明白白，钱到账那一刻觉得没白累。'));
    expect(source, contains('报价发出去直接已读不回，行吧，当涨见识了。'));
  });

  test('97 events merge the R10.1 pool without duplicate ids', () {
    expect(campusExtraEvents, hasLength(97));
    expect(campusExtraEvents.map((event) => event.id).toSet(), hasLength(97));
    expect(campusExtraEvents.where((event) => event.group == 'major'),
        hasLength(33));
    expect(campusExtraEvents.where((event) => event.group == 'daily'),
        hasLength(17));
    expect(campusExtraEvents.where((event) => event.group == 'side_hustle'),
        hasLength(6));
    expect(campusExtraEvents.where((event) => event.group == 'tension'),
        hasLength(3));
    expect(campusExtraEvents.where((event) => event.group == 'r101'),
        hasLength(38));

    for (final event in campusExtraEvents) {
      expect(event.lineZh, isNotEmpty, reason: event.id);
      expect(event.lineEn, isNotEmpty, reason: event.id);
      expect(event.dialogue.linesZh, [event.lineZh]);
      expect(event.dialogue.linesEn, [event.lineEn]);
      expect(
        event.dialogue.choices.length,
        event.group == 'r101' ? greaterThanOrEqualTo(2) : 3,
        reason: event.id,
      );
      expect(event.dialogue.choices.map((choice) => choice.choiceId).toSet(),
          hasLength(event.dialogue.choices.length),
          reason: event.id);
      if (event.group != 'r101') {
        expect(event.dialogue.choices.any((choice) => choice.isRisky), isTrue,
            reason: '${event.id} needs a high-risk choice');
        expect(event.dialogue.speakerNameZh, isNot('现场同学'),
            reason: '${event.id} must have a deliberate narrator or speaker');
        expect(event.dialogue.speakerNameEn, isNot('Student on site'),
            reason: '${event.id} must have a deliberate narrator or speaker');
      }
      expect(
        const {
          'class',
          'research',
          'club',
          'meal',
          'work',
          'rest',
          'social',
          'life',
        },
        contains(event.actionId),
      );
    }
  });

  test('ordinary random pool stays slim and excludes retired filler', () {
    expect(campusOrdinaryRandomEventIds.length, inInclusiveRange(25, 30));
    expect(campusOrdinaryRandomEventIds, hasLength(28));
    expect(
      campusOrdinaryRandomEventIds,
      isNot(containsAll({
        'anonymous_treehole',
        'esports_boosting',
        'dayuwan_radio',
        'mahjong_fourth_seat',
        'lawn_badminton_match',
        'peer_tutoring',
        'used_textbook_resale',
        'concert_ticket_dm',
        'event_photography',
        'takeout_mystery',
        'study_room_socket',
      })),
    );
    expect(
      campusOrdinaryRandomEventIds.every(campusExtraEventsById.containsKey),
      isTrue,
    );
  });

  test('open-class note stays catalog-only for legacy saves', () {
    expect(
      campusStoryItemSources.map((source) => source.itemId),
      isNot(contains('cross_major_timetable')),
    );
    expect(
      campusDirectedDropPools['class'],
      isNot(contains('cross_major_timetable')),
    );
    final legacyScene =
        approvedCampusEventsById['acad:majorMixer']!.dialogueFor(
      CampusRun.fresh(1),
    );
    expect(
      legacyScene.choices.map((choice) => choice.grantItemId),
      isNot(contains('cross_major_timetable')),
    );
  });

  test('experience boosts weights but never bypasses academic-year gates', () {
    final run = CampusRun.fresh(86, campaignWeeks: 7)..majorId = 'amcs';
    final invite = campusExtraEventsById['behavior_subject']!;
    final research = campusExtraEventsById['ev_outlier']!;
    final dsEvent = campusExtraEventsById['ds_label_leakage']!;
    expect(invite.isEligible(run), isFalse);
    expect(research.isEligible(run), isFalse);
    expect(dsEvent.matchesMajor(run), isTrue);
    final baseInvite = campusEventDrawWeight(run, invite);
    final baseResearch = campusEventDrawWeight(run, research);
    run.roguelikeCounters['studyActionCount'] = 1;
    expect(campusEventDrawWeight(run, invite), greaterThan(baseInvite));
    run.roguelikeCounters['researchActionCount'] = 1;
    expect(research.isEligible(run), isFalse);
    expect(campusEventDrawWeight(run, research), greaterThan(baseResearch));
    run.totalWeekPlayed = 3;
    expect(invite.isEligible(run), isTrue);
    expect(research.isEligible(run), isFalse);
    run.totalWeekPlayed = 5;
    expect(research.isEligible(run), isTrue);
  });

  test('all rewritten events use dedicated choices instead of shared copy', () {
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
    final rewritten = campusExtraEvents.where((event) => event.group != 'r101');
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

    expect(campusExtraEventsById, isNot(contains('event_photography')));
    expect(campusExtraEventsById, isNot(contains('used_textbook_resale')));
    expect(campusExtraEventsById, contains('offcampus_shoot_referral'));
    expect(campusExtraEventsById, contains('kunshan_parent_tutoring'));
  });

  test('R10.1 replacements remove the five overlapping legacy events', () {
    for (final id in const {
      'concert_ticket_dm',
      'used_textbook_resale',
      'event_photography',
      'takeout_mystery',
      'study_room_socket',
    }) {
      expect(campusExtraEventsById, isNot(contains(id)), reason: id);
    }
    for (final id in const {
      'concert_ticket_scam',
      'kunshan_parent_tutoring',
      'offcampus_shoot_referral',
      'locker_wrong_meal_code',
      'lib_security_eleven_pm',
    }) {
      expect(campusExtraEventsById, contains(id), reason: id);
    }
  });

  test('removed dorm and shared-document events stay gone', () {
    expect(campusExtraEventsById, isNot(contains('silent_alarm')));
    expect(campusExtraEventsById, isNot(contains('shared_doc_invisible')));
  });

  test('library closing event includes the second security reminder', () {
    final event = campusExtraEventsById['lib_security_eleven_pm']!;
    expect(event.lineZh, isNotEmpty);
    expect(event.dialogue.choices.length, greaterThanOrEqualTo(2));
  });

  test('themed events grant items and temporary buffs through choices', () {
    final professor = campusExtraEventsById['lawson_professor']!;
    expect(professor.dialogue.choices.first.grantItemId, 'iced_americano');
    expect(professor.dialogue.choices.first.counterDeltas['steadyMindWeek'], 1);

    final teammate = campusExtraEventsById['teammate_missing']!;
    expect(teammate.dialogue.choices.first.grantItemId, 'usbc_adapter');
    expect(
        teammate.dialogue.choices.first.counterDeltas['hotStreakActions'], 1);

    final ride = campusExtraEventsById['dayuwan_evening_ride']!;
    expect(ride.dialogue.choices.first.grantItemId, 'dayuwan_takoyaki');
    expect(ride.dialogue.choices.first.counterDeltas['tailwindRiskChecks'], 1);

    expect(
        campusExtraEventsById['cat_on_keyboard']!
            .dialogue
            .choices
            .first
            .grantItemId,
        'blind_box_figure');
  });

  test(
      'exclusive events reference valid majors and friend invites cross majors',
      () {
    final declaredMajorIds =
        majorDivisionIds.values.expand((ids) => ids).toSet();
    expect(declaredMajorIds, hasLength(15));
    expect(majorPacks, hasLength(16));
    for (final event in campusExtraEvents) {
      expect(event.majorIds.every(declaredMajorIds.contains), isTrue,
          reason: event.id);
    }
    const invitations = {
      'behavior_subject': ('Xiao Lin', '小林'),
      'dayuwan_water_sample': ('Xiao Li', '小李'),
      'curation_labels': ('Xiao Chen', '小陈'),
      'film_construction_audio': ('Xiao Wang', '小王'),
      'interactive_installation': ('Xiao Lin', '小林'),
    };
    for (final entry in invitations.entries) {
      final event = campusExtraEventsById[entry.key]!;
      expect(event.majorIds, isEmpty, reason: entry.key);
      expect(event.dialogue.speakerNameEn, entry.value.$1, reason: entry.key);
      expect(event.dialogue.speakerNameZh, entry.value.$2, reason: entry.key);
      expect(event.titleZh, contains(entry.value.$2), reason: entry.key);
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

  test('selectors keep events inside the current degree', () {
    final seen = <String>{};
    for (var seed = 1; seed <= 250; seed++) {
      final run = CampusRun(seed)..majorId = 'amcs';
      for (var week = 1; week <= 24; week++) {
        run.totalWeekPlayed = week;
        run.sessionIndex =
            week <= 8 ? (week - 1) ~/ 4 + 1 : (week - 9) ~/ 2 + 3;
        for (final event in campusExtraEventsForWeek(run, week: week)) {
          expect(event.matchesMajor(run), isTrue, reason: event.id);
          seen.add(event.id);
        }
      }
    }
    final alwaysEligible = campusExtraEvents
        .where((event) =>
            campusOrdinaryRandomEventIds.contains(event.id) &&
            !event.oneShot &&
            !event.hasEligibilityRequirements &&
            event.matchesMajor(CampusRun(1)..majorId = 'amcs'))
        .map((event) => event.id);
    expect(seen, containsAll(alwaysEligible));
  });

  test('stratified PRD scheduler gives one or two events with cooldowns', () {
    for (final pool in CampusEventPool.values) {
      expect(
          campusExtraEvents.where((event) => event.pool == pool), isNotEmpty);
    }

    final run = CampusRun(2026)
      ..majorId = 'global_health'
      ..roguelikeCounters.addAll({
        'studyActionCount': 1,
        'researchActionCount': 1,
        'socialActionCount': 1,
      });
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
        if (event.pendingFor(run)?.delayed != true) {
          final lastTwo = recent.skip(max(0, recent.length - 2));
          expect(lastTwo, isNot(contains(event.id)), reason: 'week $week');
        }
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
    final baseline = CampusRun(21)..majorId = 'amcs';
    final equipped = CampusRun(21)
      ..majorId = 'amcs'
      ..ownedItemIds = ['cloud_gpu_pack']
      ..equippedItemIds = ['cloud_gpu_pack'];
    final target = campusExtraEventsById['signature_topic_collision']!;
    final unrelated = campusExtraEvents.firstWhere((event) =>
        event.pool == CampusEventPool.opportunity && event.actionId == 'class');
    expect(target.pool, CampusEventPool.opportunity);
    expect(campusEventDrawWeight(equipped, target),
        greaterThan(campusEventDrawWeight(baseline, target)));
    expect(campusEventDrawWeight(equipped, unrelated),
        campusEventDrawWeight(baseline, unrelated));
  });

  test('the weekly schedule is read only and never refills after completion',
      () {
    final run = CampusRun.fresh(36);
    final before = run.toJson();
    expect(peekCampusExtraEventsForWeek(run), isNotEmpty);
    expect(run.toJson(), before);
    final offered = ensureWeeklyExtraEventsScheduled(run);
    expect(offered, isNotEmpty);
    final ids = List.of(run.scheduledRandomEventIds);
    for (final event in offered) {
      completeCampusExtraEvent(run, event.id);
    }
    expect(peekCampusExtraEventsForWeek(run), isEmpty);
    expect(ensureWeeklyExtraEventsScheduled(run), isEmpty);
    expect(run.scheduledRandomEventIds, ids);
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
        .firstWhere((choice) => choice.requiredContactId == 'mentor_club');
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
