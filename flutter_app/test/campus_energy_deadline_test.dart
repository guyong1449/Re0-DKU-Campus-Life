import 'dart:convert';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('energy-driven week loop', () {
    test('regular actions spend energy without a fixed AP week end', () {
      final run = CampusRun(1, campaignWeeks: 7)
        ..energy = 100
        ..roguelikeCounters['actionSlot'] = 1;

      for (var index = 0; index < 5; index++) {
        final result = CampusRoguelikeEngine.performAction(
          run,
          'social',
          rng: Random(index),
        );
        expect(result.weekSettled, isFalse);
      }

      expect(run.totalWeekPlayed, 1);
      expect(run.roguelikeCounters['actionSlot'], 6);
      expect(run.energy, 100 - 5 * CampusRoguelikeEngine.lightActionEnergyCost);
      expect(
        CampusRoguelikeEngine.actionEnergyCost(run, 'social'),
        CampusRoguelikeEngine.lightActionEnergyCost,
      );
      expect(
        CampusRoguelikeEngine.actionEnergyCost(run, 'class'),
        CampusRoguelikeEngine.heavyActionEnergyCost,
      );
    });

    test('early rest fills energy and grants two well-rested actions', () {
      final run = CampusRun(2, campaignWeeks: 7)
        ..energy = 40
        ..roguelikeCounters['actionSlot'] = 2;

      final rested = CampusRoguelikeEngine.performAction(run, 'rest');

      expect(rested.weekSettled, isTrue);
      expect(run.totalWeekPlayed, 2);
      expect(run.energy, 100);
      expect(run.roguelikeCounters['wellRestedActions'], 2);
      expect(run.roguelikeCounters['lastWeekEndReason'], 1);

      CampusRoguelikeEngine.performAction(run, 'social', rng: Random(10));
      expect(run.roguelikeCounters['wellRestedActions'], 1);
      CampusRoguelikeEngine.performAction(run, 'social', rng: Random(11));
      expect(run.roguelikeCounters['wellRestedActions'], isNull);
    });

    test(
        'zero or insufficient energy forces 50 percent of cap recovery with floor 30',
        () {
      final exhausted = CampusRun(3, campaignWeeks: 7)
        ..energy = CampusRoguelikeEngine.lightActionEnergyCost
        ..roguelikeCounters['weekStartEnergy'] = 100;
      final exhaustedResult =
          CampusRoguelikeEngine.performAction(exhausted, 'social');
      expect(exhaustedResult.weekSettled, isTrue);
      expect(exhausted.totalWeekPlayed, 2);
      expect(exhausted.energy, 50);
      expect(exhausted.roguelikeCounters['weekStartEnergy'], 50);
      expect(exhausted.roguelikeCounters['lastWeekEndReason'], 3);

      // Consecutive exhaustion still recovers 50% of cap instead of deadlocking.
      exhausted.energy = 10;
      final secondExhaust =
          CampusRoguelikeEngine.performAction(exhausted, 'class');
      expect(secondExhaust.weekSettled, isTrue);
      expect(exhausted.energy, 50);

      final insufficient = CampusRun(4, campaignWeeks: 7)
        ..energy = 10
        ..roguelikeCounters['weekStartEnergy'] = 100
        ..academic = 60;
      final forced = CampusRoguelikeEngine.performAction(insufficient, 'class');
      expect(forced.weekSettled, isTrue);
      expect(insufficient.academic, 56);
      expect(insufficient.energy, 50);
    });

    test('legacy AP upgrades now improve energy pacing with the same IDs', () {
      final run = CampusRun(5, campaignWeeks: 7)
        ..ownedItemIds = ['time_block_planner', 'dual_core_schedule']
        ..roguelikeCounters['actionSlot'] = 3
        ..energy = 10;

      expect(CampusRoguelikeEngine.energyMaxForRun(run), 115);
      final expectedRecovery = CampusRoguelikeEngine.restEnergyPreview(run);
      final rested = CampusRoguelikeEngine.performAction(run, 'rest');
      expect(rested.weekSettled, isTrue);
      expect(run.energy, expectedRecovery);
      expect(run.energy, lessThan(70));
      expect(run.energy, greaterThan(45));
      expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 5);
    });

    test('steady mind lowers weekly cost and hot streak boosts one study gain',
        () {
      final baseline = CampusRun(51, campaignWeeks: 7)
        ..academic = 40
        ..energy = 100;
      final boosted = CampusRun.fromJson(baseline.toJson())
        ..roguelikeCounters['steadyMindWeek'] = 1
        ..roguelikeCounters['hotStreakActions'] = 1;

      expect(
        CampusRoguelikeEngine.actionEnergyCost(boosted, 'class'),
        CampusRoguelikeEngine.actionEnergyCost(baseline, 'class') - 2,
      );
      CampusRoguelikeEngine.performAction(
        baseline,
        'class',
        rng: Random(9),
      );
      CampusRoguelikeEngine.performAction(
        boosted,
        'class',
        rng: Random(9),
      );

      expect(boosted.academic - 40, greaterThan(baseline.academic - 40));
      expect(boosted.roguelikeCounters['hotStreakActions'], isNull);

      CampusRoguelikeEngine.performAction(boosted, 'rest');
      expect(boosted.roguelikeCounters['steadyMindWeek'], isNull);
    });
  });

  group('extra-event deadlines', () {
    test('pending deadline state round trips for old-save compatibility', () {
      final run = CampusRun(6, campaignWeeks: 7)
        ..pendingExtraEvents = [
          CampusPendingExtraEvent(
            eventId: 'ev_presentation_2am',
            offeredWeek: 1,
            dueWeek: 2,
            delayed: true,
          ),
        ];
      final json = jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;
      final restored = CampusRun.fromJson(json);

      expect(restored.pendingExtraEvents, hasLength(1));
      expect(restored.pendingExtraEvents.single.eventId, 'ev_presentation_2am');
      expect(restored.pendingExtraEvents.single.delayed, isTrue);

      json.remove('pendingExtraEvents');
      expect(CampusRun.fromJson(json).pendingExtraEvents, isEmpty);
    });

    test('two-week tasks carry over and expose only concise delay labels', () {
      final run = CampusRun(7, campaignWeeks: 7)
        ..totalWeekPlayed = 2
        ..weekInSession = 2
        ..pendingExtraEvents = [
          CampusPendingExtraEvent(
            eventId: 'ev_presentation_2am',
            offeredWeek: 1,
            dueWeek: 2,
          ),
        ];

      final offers = campusExtraEventsForWeek(run, rng: Random(1));
      final event = campusExtraEventsById['ev_presentation_2am']!;
      expect(offers.map((item) => item.id), contains(event.id));
      expect(event.pendingFor(run)?.delayed, isTrue);
      expect(event.deadlineLabelZh(run), '本周截止');
      expect(event.deadlineLabelEn(run), 'Due this week');
      expect(event.deadlineLabelZh(run), isNot(contains('遗憾')));

      completeCampusExtraEvent(run, event.id);
      expect(
        run.pendingExtraEvents.map((pending) => pending.eventId),
        isNot(contains(event.id)),
      );
      expect(run.memories, contains('extraEvent:${event.id}'));
    });

    test('delay strategies change cost and reward in opposite directions', () {
      final rolling = campusExtraEventsById['ev_presentation_2am']!;
      final cooling = campusExtraEventsById['offcampus_shoot_referral']!;
      final fresh = CampusRun(8, campaignWeeks: 7);
      final delayed = CampusRun(8, campaignWeeks: 7)
        ..totalWeekPlayed = 2
        ..pendingExtraEvents = [
          CampusPendingExtraEvent(
            eventId: rolling.id,
            offeredWeek: 1,
            dueWeek: 2,
            delayed: true,
          ),
          CampusPendingExtraEvent(
            eventId: cooling.id,
            offeredWeek: 1,
            dueWeek: 2,
            delayed: true,
          ),
        ];

      final rollingFresh = rolling.dialogueFor(fresh).choices.first;
      final rollingDelayed = rolling.dialogueFor(delayed).choices.first;
      expect(
        rollingDelayed.statDeltas['energy'],
        (rollingFresh.statDeltas['energy'] ?? 0) - 6,
      );

      final coolingFresh = cooling.dialogueFor(fresh).choices.first;
      final coolingDelayed = cooling.dialogueFor(delayed).choices.first;
      expect(
        coolingDelayed.statDeltas['energy'] ?? 0,
        greaterThanOrEqualTo(coolingFresh.statDeltas['energy'] ?? 0),
      );
      expect(
        coolingDelayed.moneyDelta,
        lessThan(coolingFresh.moneyDelta),
      );
    });

    test('only core crises leave a hidden regret when they expire', () {
      final run = CampusRun(9, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..pendingExtraEvents = [
          CampusPendingExtraEvent(
            eventId: 'crisis_rainy_door',
            offeredWeek: 1,
            dueWeek: 2,
          ),
          CampusPendingExtraEvent(
            eventId: 'ev_presentation_2am',
            offeredWeek: 1,
            dueWeek: 2,
          ),
        ];

      reconcileCampusExtraEventDeadlines(run);

      expect(run.pendingExtraEvents, isEmpty);
      expect(run.memories, contains('regret:broken_partner'));
      expect(run.memories, isNot(contains('regret:ev_presentation_2am')));
      expect(
        run.memories,
        containsAll([
          'expiredExtraEvent:crisis_rainy_door',
          'expiredExtraEvent:ev_presentation_2am',
        ]),
      );
    });
  });
}
