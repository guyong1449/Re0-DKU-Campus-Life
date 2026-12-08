import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedRandom implements Random {
  const _FixedRandom(this.value);

  final double value;

  @override
  bool nextBool() => value < .5;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor().clamp(0, max - 1);
}

CampusRun _finishedRun() => CampusRun(101, campaignWeeks: 24)
  ..totalWeekPlayed = 24
  ..academic = 100
  ..tech = 20
  ..social = 30;

void main() {
  group('R10.1 formal ending system', () {
    test('catalog has exactly seven regular, seven sin and four short endings',
        () {
      expect(roguelikeEndingCatalog, hasLength(20));
      expect(
        roguelikeEndingCatalog.keys.toSet(),
        {
          'meeting_you',
          'this_war_of_mine',
          'dream_within_dream',
          'trade_time_for_world',
          'dance_hall',
          'unresolvable',
          'college_daily_life',
          'campus_tycoon',
          'broke_survivor',
          'if_pride',
          'if_greed',
          'if_sloth',
          'if_vainglory',
          'if_gluttony',
          'if_wrath',
          'if_envy',
          'advent',
          'galaxy_railway',
          'esports',
          'wanderer',
        },
      );
      expect(campusIfRoutes.map((route) => route.id).toSet(), {
        'pride',
        'greed',
        'sloth',
        'vainglory',
        'gluttony',
        'wrath',
        'envy',
        'advent',
        'galaxy_railway',
        'esports',
        'wanderer',
      });
    });

    test('all 20 endings are reachable at the end of a full run', () {
      final reached = <String>{};

      reached.add(evaluateRoguelikeEnding(
        _finishedRun()
          ..academic = 100
          ..crushIds.add('crush_1')
          ..socialNetwork['crush_1'] =
              CampusNetworkNode(level: 3, familiarityPoints: 30)
          ..memories.add('mem:romantic_choice:crush_1'),
      ).id);
      reached.add(evaluateRoguelikeEnding(_finishedRun()..academic = 360).id);
      reached.add(evaluateRoguelikeEnding(
        _finishedRun()
          ..tech = 320
          ..roguelikeCounters['researchPosterCoreEvents'] = 1,
      ).id);
      reached.add(evaluateRoguelikeEnding(
        _finishedRun()
          ..tech = 165
          ..social = 150
          ..roguelikeCounters['careerShowcaseEvents'] = 1,
      ).id);
      reached.add(evaluateRoguelikeEnding(
        _finishedRun()
          ..social = 320
          ..roguelikeCounters['lifeTravelClubActions'] = 8,
      ).id);
      reached.add(evaluateRoguelikeEnding(_finishedRun()..academic = 50).id);
      reached.add(evaluateRoguelikeEnding(
        _finishedRun()
          ..money = 4200
          ..totalMoneyEarned = 5500,
      ).id);
      reached.add(evaluateRoguelikeEnding(_finishedRun()
            ..money = 50
            ..totalMoneyEarned = 1000)
          .id);
      reached.add(evaluateRoguelikeEnding(_finishedRun()).id);

      for (final route in campusIfRoutes) {
        final run = _finishedRun()
          ..enteredIfRouteId = route.id
          ..ifProgress[route.id] = IfRouteProgress(stage: 3);
        reached.add(evaluateRoguelikeEnding(run).id);
      }

      expect(reached, roguelikeEndingCatalog.keys.toSet());
    });

    test('romance ending requires a real romantic choice', () {
      final run = _finishedRun()
        ..academic = 100
        ..crushIds.add('crush_1')
        ..socialNetwork['crush_1'] =
            CampusNetworkNode(level: 5, familiarityPoints: 70);
      expect(evaluateRoguelikeEnding(run).id, isNot('meeting_you'));
      run.memories.add('mem:romantic_choice:crush_1');
      expect(evaluateRoguelikeEnding(run).id, 'meeting_you');
      run.memories.add('mem:stayed_friends:crush_1');
      expect(evaluateRoguelikeEnding(run).id, isNot('meeting_you'));
    });
  });

  group('R10.1 frozen event universe', () {
    test('contains all frozen high-tension and daily event ids once', () {
      const highTension = {
        'anonymous_treehole',
        'two_crushes_table',
        'showcase_topic_clash',
        'encrypted_usb',
        'library_rain_walk',
        'concert_ticket_scam',
        'ai_bluff_report',
        'esports_scrim_invite',
      };
      const daily = {
        'dayuwan_sunset_bike',
        'familymart_oden_midnight',
        'gym_badminton_deuce',
        'campus_livehouse_encore',
        'dorm_mahjong_after_midterm',
        'course_reg_freeze',
        'lib_security_eleven_pm',
        'sem_grid_drop',
        'senior_group_meeting_invite',
        'kunshan_parent_tutoring',
        'offcampus_shoot_referral',
        'locker_wrong_meal_code',
        'laundry_rain_tumble',
        'roommate_late_lamp',
        'shanghai_weekend_last_train',
      };
      final ids = campusExtraEvents.map((event) => event.id).toList();
      for (final id in {...highTension, ...daily}) {
        expect(ids.where((value) => value == id), hasLength(1), reason: id);
      }
      expect(ids, isNot(contains('card_printer_jam')));
      expect(ids, isNot(contains('rain_bus_breakdown')));
      expect(ids, isNot(contains('summer_research_rival')));
    });

    test('three crises, one rewind and eleven process events are registered',
        () {
      const ids = {
        'crisis_rainy_door',
        'crisis_midnight_call',
        'crisis_autumn_crossroad',
        'canteen_microwave_rewind',
        'ev_outlier',
        'ev_presentation_2am',
        'ev_825_morning',
        'ev_thursday_clash',
        'ev_midnight_dm',
        'ev_ai_neuro_quip',
        'ev_sleepless_friday',
        'ev_dayuwan_new_spot',
        'ev_silent_group_chat',
        'ev_album_full',
        'ev_canteen_gpa_anxiety',
      };
      expect(
        campusExtraEvents.map((event) => event.id).toSet(),
        containsAll(ids),
      );
    });

    test('envy rewind reopens regrets and reaches the Stage 3 gate', () {
      final run = CampusRun(701, campaignWeeks: 7)
        ..totalWeekPlayed = 2
        ..socialNetwork['roommate'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..socialNetwork['study_partner'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..socialNetwork['senior'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..socialNetwork['mentor_club'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30);

      for (final eventId in [
        'crisis_rainy_door',
        'crisis_midnight_call',
      ]) {
        final event = campusExtraEventsById[eventId]!;
        final choice = event.dialogueFor(run).choices[1];
        applyDialogueChoice(run, event.dialogueFor(run), choice);
        run.memories.add('extraEvent:$eventId');
        expect(event.isEligible(run), isFalse);
      }

      run.totalWeekPlayed = 6;
      final rewindOffers = campusExtraEventsForWeek(
        run,
        week: 6,
        rng: const _FixedRandom(0),
        commit: false,
      );
      expect(rewindOffers.first.id, 'canteen_microwave_rewind');
      final rewind = rewindOffers.first;
      applyDialogueChoice(
        run,
        rewind.dialogueFor(run),
        rewind.dialogueFor(run).choices.first,
      );
      expect(run.roguelikeCounters['microwaveRewindWeek'], 6);
      expect(run.roguelikeCounters['rewindRevisitsPending'], 2);

      final stage1 = campusIfRoutesById['envy']!.stage1SceneFor(run);
      final hook = stage1.choices.singleWhere(
        (choice) => choice.choiceId == 'if_stage1_hook:envy',
      );
      applyDialogueChoice(run, stage1, hook);
      expect(run.ifProgress['envy']?.stage, 1);

      final stage2 = resolvePostAnimationDialogue(
        run,
        'social',
        rng: const _FixedRandom(0),
      );
      expect(stage2.sceneId, 'if_envy_stage2');
      applyDialogueChoice(
        run,
        stage2,
        stage2.choices.singleWhere(
          (choice) => choice.choiceId == 'if_stage2_follow:envy',
        ),
      );
      expect(run.ifProgress['envy']?.stage, 2);

      for (final week in [6, 7]) {
        run.totalWeekPlayed = week;
        final offers = campusExtraEventsForWeek(
          run,
          week: week,
          rng: const _FixedRandom(0),
          commit: false,
        );
        final crisis = offers.first;
        expect(
          {'crisis_rainy_door', 'crisis_midnight_call'},
          contains(crisis.id),
        );
        final rewindChoice = crisis
            .dialogueFor(run)
            .choices
            .singleWhere((choice) => choice.choiceId.endsWith(':c'));
        applyDialogueChoice(run, crisis.dialogueFor(run), rewindChoice);
      }

      expect(
        run.memories.where((memory) => memory.startsWith('mem:rewound_')),
        hasLength(2),
      );
      expect(run.roguelikeCounters['rewindRevisitsPending'], 0);
      final stage3 = resolvePostAnimationDialogue(
        run,
        'social',
        rng: const _FixedRandom(0),
      );
      expect(stage3.sceneId, 'if_envy_stage3');
    });

    test('encrypted USB grants the item and advances imitationCount', () {
      final run = CampusRun(702, campaignWeeks: 7)
        ..totalWeekPlayed = 2
        ..academic = 45
        ..socialNetwork['senior'] =
            CampusNetworkNode(level: 2, familiarityPoints: 20);
      final event = campusExtraEventsById['encrypted_usb']!;
      final choice = event
          .dialogueFor(run)
          .choices
          .singleWhere((choice) => choice.choiceId == 'encrypted_usb:b');
      final risk = resolveDialogueRisk(
        run,
        choice,
        rng: const _FixedRandom(.1),
      )!;
      applyDialogueChoice(
        run,
        event.dialogueFor(run),
        choice,
        riskResolution: risk,
      );

      expect(risk.outcome, DialogueRiskOutcome.success);
      expect(run.ownedItemIds, contains('senior_usb_drive'));
      expect(run.roguelikeCounters['imitationCount'], 1);
      expect(campusIfRoutesById['gluttony']!.stage1Condition(run, 'research'),
          isTrue);

      final stage1 = resolvePostAnimationDialogue(
        run,
        'research',
        rng: const _FixedRandom(0),
      );
      final hook = stage1.choices.singleWhere(
        (choice) => choice.choiceId == 'if_stage1_hook:gluttony',
      );
      applyDialogueChoice(run, stage1, hook);

      run.totalWeekPlayed = 3;
      final stage2 = resolvePostAnimationDialogue(
        run,
        'research',
        rng: const _FixedRandom(0),
      );
      applyDialogueChoice(
        run,
        stage2,
        stage2.choices.singleWhere(
          (choice) => choice.choiceId == 'if_stage2_follow:gluttony',
        ),
      );
      expect(run.roguelikeCounters['imitationCount'], 2);

      run.socialNetwork['senior'] =
          CampusNetworkNode(level: 4, familiarityPoints: 40);
      final meeting = campusExtraEventsById['senior_group_meeting_invite']!;
      applyDialogueChoice(
        run,
        meeting.dialogueFor(run),
        meeting.dialogueFor(run).choices.first,
      );
      expect(run.roguelikeCounters['imitationCount'], 3);

      run.totalWeekPlayed = 6;
      final stage3 = resolvePostAnimationDialogue(
        run,
        'research',
        rng: const _FixedRandom(0),
      );
      expect(stage3.sceneId, 'if_gluttony_stage3');
    });

    test('all route anchors use canonical route ids', () {
      final valid = {
        ...roguelikeEndingCatalog.values
            .where((ending) => !ending.isHiddenIf)
            .map((ending) => ending.id),
        ...campusIfRoutes.map((route) => route.id),
      };
      for (final event in campusExtraEvents) {
        expect(event.anchorRouteIds.difference(valid), isEmpty,
            reason: event.id);
      }
    });

    test('Thursday dinner copy switches only after entering romance', () {
      final event = campusExtraEventsById['ev_thursday_clash']!;
      final friends = event.dialogueFor(_finishedRun()).choices[1];
      expect(friends.resultTextZh, '对方蹲在台阶上递来一瓶水说店还没关门。');
      expect(friends.storyTags, ['mem:friend_dinner']);

      final romance = _finishedRun()
        ..crushIds.add('crush_1')
        ..socialNetwork['crush_1'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..memories.add('mem:romantic_choice');
      final romanticChoice = event.dialogueFor(romance).choices[1];
      expect(
        romanticChoice.resultTextZh,
        '冲出教学楼已经晚了半小时，对方拎着两杯热饮站在路灯下朝你挥手。',
      );
      expect(romanticChoice.storyTags, ['mem:rescheduled_date']);
    });
  });

  test('R101 art sources are registered without borrowed scenes', () {
    for (final id in [
      'canteenMicrowaveRewind',
      'rainyHallwayDoor',
      'midnightCallScreen',
      'autumnCrossroad',
      'adventGlowingScreen',
      'dormCurtainMorning',
      'phoneStorageAlbum',
      'lateNightMicStream',
    ]) {
      expect(campusSceneRegistry[id]?.isSolo, id != 'rainyHallwayDoor',
          reason: id);
      expect(campusSceneRegistry[id]?.activity, isNot(CampusSceneActivity.idle),
          reason: id);
    }
  });

  test('old saves default to ending hints and keep new network thresholds', () {
    final json = _finishedRun().toJson()..remove('endingHintsEnabled');
    final restored = CampusRun.fromJson(json);
    expect(restored.endingHintsEnabled, isTrue);
    expect(CampusNetworkNode(familiarityPoints: 9).level, 0);
    expect(CampusNetworkNode(familiarityPoints: 10).level, 1);
    expect(CampusNetworkNode(familiarityPoints: 20).level, 2);
    expect(CampusNetworkNode(familiarityPoints: 30).level, 3);
    expect(CampusNetworkNode(familiarityPoints: 40).level, 4);
    expect(CampusNetworkNode(familiarityPoints: 70).level, 5);
    expect(CampusNetworkNode(familiarityPoints: 100).level, 6);
  });

  test('level-three network support adds eight percent and rescues once', () {
    final choice = campusExtraEventsById['gym_badminton_deuce']!
        .dialogueFor(_finishedRun())
        .choices[1];
    final run = _finishedRun();
    final baseline = dialogueRiskSuccessChance(run, choice);
    run.socialNetwork['roommate'] =
        CampusNetworkNode(level: 3, familiarityPoints: 30);

    expect(
      dialogueRiskSuccessChance(run, choice) - baseline,
      closeTo(.08, .0001),
    );

    final rescued = resolveDialogueRisk(
      run,
      choice,
      rng: const _FixedRandom(.99),
    )!;
    expect(rescued.outcome, DialogueRiskOutcome.nearMiss);
    expect(rescued.feedbackZh, isNotEmpty);
    expect(run.roguelikeCounters['networkRescueUsed:roommate'], 1);

    final secondMiss = resolveDialogueRisk(
      run,
      choice,
      rng: const _FixedRandom(.99),
    )!;
    expect(secondMiss.outcome, DialogueRiskOutcome.miss);
  });
}
