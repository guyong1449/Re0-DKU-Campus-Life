import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedRandom implements Random {
  const _FixedRandom(this.value);

  final double value;

  @override
  bool nextBool() => value < 0.5;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor().clamp(0, max - 1);
}

void main() {
  group('11 R10.1 IF route state machines', () {
    for (final route in campusIfRoutes) {
      test('${route.displayNameZh} can advance from S1 through S3', () {
        final run = CampusRun(route.id.hashCode, campaignWeeks: 7)
          ..totalWeekPlayed = 1;
        _prepareStage1(run, route.id);
        expect(route.stage1Condition(run, route.taskIds.first), isTrue);
        final stage1 = route.stage1SceneFor(run);
        final hook = stage1.choices.first;
        applyDialogueChoice(run, stage1, hook);
        expect(run.ifProgress[route.id]?.stage, 1);

        run.totalWeekPlayed = 3;
        final stage2 = resolvePostAnimationDialogue(
          run,
          route.taskIds.first,
          rng: const _FixedRandom(0),
        );
        expect(stage2.sceneId, 'if_${route.id}_stage2');
        expect(run.ifProgress[route.id]?.stage, 1);
        applyDialogueChoice(run, stage2, stage2.choices.first);
        expect(run.ifProgress[route.id]?.stage, 2);

        _prepareStage3(run, route.id);
        expect(route.stage3Condition(run, route.taskIds.first), isTrue);
        run.totalWeekPlayed = 6;
        final stage3 = resolvePostAnimationDialogue(
          run,
          route.taskIds.first,
          rng: const _FixedRandom(0),
        );
        expect(stage3.sceneId, 'if_${route.id}_stage3');
        expect(stage1.speakerNameZh, isNot(contains('IF')));
        expect(stage2.speakerNameZh, isNot(contains('IF')));
        expect(stage3.speakerNameZh, isNot(contains('IF')));
        expect(stage1.speakerNameEn, isNot(contains('IF')));
        expect(stage2.speakerNameEn, isNot(contains('IF')));
        expect(stage3.speakerNameEn, isNot(contains('IF')));
        final expectedStage3 = route.stage3SceneFor(run);
        expect(stage3.choices.map((choice) => choice.choiceId), [
          'if_stage3_enter:${route.id}',
          'if_stage3_decline:${route.id}',
        ]);
        expect(
          stage3.choices.map((choice) => choice.labelZh),
          expectedStage3.choices.map((choice) => choice.labelZh),
        );
        if (stage3.visualVariant == null) {
          expect(stage3.choices.map((choice) => choice.labelZh),
              [route.story.enterZh, route.story.declineZh]);
        }
        applyDialogueChoice(run, stage3, stage3.choices.first);
        expect(run.ifProgress[route.id]?.stage, 3);
        expect(run.enteredIfRouteId, route.id);
      });
    }

    test('Stage 1 routes can coexist without the legacy two-route cap', () {
      final run = CampusRun(20, campaignWeeks: 7);
      for (final id in ['pride', 'greed', 'sloth']) {
        final route = campusIfRoutesById[id]!;
        applyDialogueChoice(
            run, route.stage1Scene, route.stage1Scene.choices.first);
      }
      expect(
        run.ifProgress.values.where((progress) => progress.stage >= 1).length,
        3,
      );
    });

    test('Stage 2 no longer locks out another active route', () {
      final run = CampusRun(21, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..ifProgress = {
          'pride': IfRouteProgress(stage: 1),
          'greed': IfRouteProgress(stage: 1),
        };
      final pride = resolvePostAnimationDialogue(
        run,
        'class',
        rng: const _FixedRandom(0),
      );
      expect(pride.sceneId, 'if_pride_stage2');
      applyDialogueChoice(run, pride, pride.choices.first);
      expect(run.ifProgress['pride']?.stage, 2);

      final greed = resolvePostAnimationDialogue(
        run,
        'baseline',
        rng: const _FixedRandom(0),
      );
      expect(greed.sceneId, 'if_greed_stage2');
      applyDialogueChoice(run, greed, greed.choices.first);
      expect(run.ifProgress['greed']?.stage, 2);
      expect(run.lockedIfRouteId, isNull);
    });

    test('real UI scene sources activate routes through canonical actions', () {
      const cases = [
        ('pride', 'class', 'gcc'),
        ('gluttony', 'research', 'lab'),
        ('wrath', 'social', 'peerMeal'),
        ('vainglory', 'meal', 'dateMeet'),
        ('greed', 'work', 'fair'),
      ];
      for (final (routeId, actionId, sceneSource) in cases) {
        final run = CampusRun(routeId.hashCode, campaignWeeks: 7)
          ..totalWeekPlayed = 3
          ..ifProgress = {routeId: IfRouteProgress(stage: 1)};
        final scene = resolvePostAnimationDialogue(
          run,
          actionId,
          sceneSource: sceneSource,
          forceIfOpportunity: true,
        );
        expect(scene.sceneId, 'if_${routeId}_stage2',
            reason: '$actionId -> $sceneSource should activate $routeId');
        expect(run.ifProgress[routeId]?.stage, 1);
        applyDialogueChoice(run, scene, scene.choices.first);
        expect(run.ifProgress[routeId]?.stage, 2);
      }
    });

    test('declining Stage 3 unlocks the route and permits week 7 dialogue', () {
      final run = CampusRun(22, campaignWeeks: 7)
        ..totalWeekPlayed = 6
        ..academic = CampusIfRouteBalance.prideStage3AcademicSprint
        ..social = CampusIfRouteBalance.prideStage3MaxSocialSprint
        ..ifProgress = {'pride': IfRouteProgress(stage: 2)}
        ..lockedIfRouteId = 'pride';
      final finale = resolvePostAnimationDialogue(
        run,
        'class',
        rng: const _FixedRandom(0),
      );
      applyDialogueChoice(run, finale, finale.choices.last);
      expect(run.ifProgress['pride']?.declinedStage3, isTrue);
      expect(run.lockedIfRouteId, isNull);
      expect(run.enteredIfRouteId, isNull);

      run.totalWeekPlayed = 7;
      final week7 = resolvePostAnimationDialogue(
        run,
        'class',
        rng: const _FixedRandom(0),
      );
      expect(week7.sceneId, isNot('if_pride_stage3'));
      expect(run.totalWeekPlayed, 7);
    });
  });

  group('six-node social network and item dialogue', () {
    test('all six network nodes persist with levels and recent memory', () {
      final run = CampusRun(30);
      const actions = {
        'roommate': 'dormCoop',
        'study_partner': 'swapNotes',
        'crush': 'dateMeet',
        'senior': 'majorMixer',
        'rival': 'courseShowcase',
        'mentor_club': 'help',
      };
      for (final entry in actions.entries) {
        recordCampusNetworkInteraction(
          run,
          entry.value,
          contactId: entry.key == 'crush' ? 'crush_2' : null,
          points: 25,
        );
      }
      final restored = CampusRun.fromJson(run.toJson());
      expect(restored.socialNetwork.keys,
          unorderedEquals([...actions.keys.where((id) => id != 'crush'), 'crush_2']));
      expect(restored.socialNetwork.values.every((node) => node.level >= 2),
          isTrue);
      expect(restored.socialNetwork['crush_2']?.level, 2);
      expect(
        restored.socialNetwork['roommate']?.recentInteractions,
        contains('dormCoop'),
      );
    });

    test('one contact node and three crush slots round-trip', () {
      final run = CampusRun(30);
      for (final id in ['crush_1', 'crush_2', 'crush_3']) {
        expect(run.markCrush(id), isTrue);
      }
      expect(run.markCrush('study_partner'), isFalse);
      recordCampusNetworkInteraction(run, 'dateMeet',
          contactId: 'crush_2', points: 28);
      final restored = CampusRun.fromJson(run.toJson());
      expect(restored.lv2ContactCount, 1);
      restored.applyContactCustomization('crush_2', isCrush: false);
      expect(restored.crushIds, isNot(contains('crush_2')));
      expect(restored.socialNetwork['crush_2']?.familiarityPoints, 28);
    });

    test('crossing Lv2 emits the Lv1 and Lv2 milestones in order', () {
      final run = CampusRun(31)..totalWeekPlayed = 3;
      recordCampusNetworkInteraction(run, 'dormCoop', points: 25);
      final level1 = resolvePostAnimationDialogue(
        run,
        'meal',
        rng: const _FixedRandom(0),
      );
      expect(level1.sceneId, 'network_milestone:roommate:1');
      final level2 = resolvePostAnimationDialogue(
        run,
        'meal',
        rng: const _FixedRandom(0),
      );
      expect(level2.sceneId, 'network_milestone:roommate:2');
      expect(level2.choices.first.requiredContactId, 'roommate');
    });

    test('equipped items do not inject item-gated choices and unknown actions fail fast', () {
      final run = CampusRun(32)
        ..totalWeekPlayed = 1
        ..ownedItemIds = ['ai_membership']
        ..equippedItemIds = ['ai_membership'];
      final scene = resolvePostAnimationDialogue(
        run,
        'gcc',
        rng: const _FixedRandom(0.99),
      );
      expect(scene.sceneId, 'regular:gcc');
      expect(scene.choices, isNotEmpty);
      expect(scene.choices.where((c) => c.requiredItemId != null), isEmpty);
      expect(
        () => resolvePostAnimationDialogue(run, 'ordinaryAction'),
        throwsStateError,
      );
    });
  });
}

void _prepareStage1(CampusRun run, String routeId) {
  switch (routeId) {
    case 'pride':
      run.academic = CampusIfRouteBalance.prideStage1AcademicSprint;
    case 'greed':
      run.roguelikeCounters['academicOnlyWeeks'] =
          CampusIfRouteBalance.greedStage1AcademicOnlyWeeks;
    case 'sloth':
      run
        ..energy = CampusIfRouteBalance.slothStage1MaxEnergy
        ..roguelikeCounters['gameCount'] =
            CampusIfRouteBalance.slothStage1SingleActivityCount;
    case 'vainglory':
      run.roguelikeCounters['vaingloryACount'] =
          CampusIfRouteBalance.vaingloryStage1MinTotal;
    case 'gluttony':
      run
        ..socialNetwork['senior'] = CampusNetworkNode(
            level: CampusIfRouteBalance.gluttonyStage1SeniorMinLevel)
        ..ownedItemIds = ['senior_usb_drive'];
    case 'advent':
      run.roguelikeCounters['adventCount'] =
          CampusIfRouteBalance.adventStage1MinCount;
    case 'galaxy_railway':
      run
        ..energy = CampusIfRouteBalance.galaxyStage1MaxEnergy
        ..memories.add('mem:listened_stream');
    case 'wrath':
      run.roguelikeCounters['consecutiveNegativeEvents'] =
          CampusIfRouteBalance.wrathStage1NegativeStreak;
    case 'envy':
      run
        ..memories.add('regret:broken_partner')
        ..memories.add('mem:microwave_rewind')
        ..socialNetwork['roommate'] =
            CampusNetworkNode(level: 2, familiarityPoints: 20)
        ..socialNetwork['study_partner'] =
            CampusNetworkNode(level: 2, familiarityPoints: 20)
        ..socialNetwork['senior'] =
            CampusNetworkNode(level: 2, familiarityPoints: 20);
    case 'esports':
      run.roguelikeCounters['gameCount'] =
          CampusIfRouteBalance.esportsStage1MinCount;
    case 'wanderer':
      run.roguelikeCounters['wandererCount'] =
          CampusIfRouteBalance.wandererStage1MinCount;
  }
}

void _prepareStage3(CampusRun run, String routeId) {
  switch (routeId) {
    case 'pride':
      run
        ..academic = CampusIfRouteBalance.prideStage3AcademicSprint
        ..social = CampusIfRouteBalance.prideStage3MaxSocialSprint;
    case 'greed':
      run
        ..academic = CampusIfRouteBalance.greedStage3AcademicSprint
        ..tech = CampusIfRouteBalance.greedStage3TechSprint
        ..energy = CampusIfRouteBalance.greedStage3MaxEnergy;
    case 'sloth':
      run
        ..roguelikeCounters['gameCount'] =
            CampusIfRouteBalance.slothStage3MinTotal
        ..academic = CampusIfRouteBalance.slothStage3MaxAcademicSprint;
    case 'vainglory':
      run.roguelikeCounters['vaingloryACount'] =
          CampusIfRouteBalance.vaingloryStage3SingleTrackCount;
    case 'gluttony':
      run.roguelikeCounters['imitationCount'] =
          CampusIfRouteBalance.gluttonyStage3MinTotal;
    case 'advent':
      run.roguelikeCounters['adventCount'] =
          CampusIfRouteBalance.adventStage3MinCount;
    case 'galaxy_railway':
      run.roguelikeCounters['galaxyCount'] =
          CampusIfRouteBalance.galaxyStage3MinCount;
    case 'wrath':
      run
        ..roguelikeCounters['wrathCount'] =
            CampusIfRouteBalance.wrathStage3MinCount
        ..social = CampusIfRouteBalance.wrathStage3MaxSocialSprint;
    case 'envy':
      run
        ..socialNetwork['roommate'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..socialNetwork['study_partner'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..socialNetwork['senior'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..socialNetwork['mentor_club'] =
            CampusNetworkNode(level: 3, familiarityPoints: 30)
        ..memories.add('mem:rewound_rainy_door')
        ..memories.add('mem:rewound_midnight_call');
    case 'esports':
      run
        ..roguelikeCounters['gameCount'] =
            CampusIfRouteBalance.esportsStage3MinTotal
        ..memories.add('mem:network_referral:roommate');
    case 'wanderer':
      run
        ..money = CampusEndingBalance.wandererLightMoneyThreshold
        ..roguelikeCounters['wandererCount'] =
            CampusIfRouteBalance.wandererStage3MinCount;
  }
}
