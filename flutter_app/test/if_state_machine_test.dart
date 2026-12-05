import 'dart:math';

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
  group('12 IF route state machines', () {
    for (final route in campusIfRoutes) {
      test('${route.displayNameZh} can advance from S1 through S3', () {
        final run = CampusRun(route.id.hashCode)..totalWeekPlayed = 3;
        _prepareStage1(run, route.id);

        final stage1 = resolvePostAnimationDialogue(
          run,
          _stage1Action(route.id),
          rng: const _FixedRandom(0),
        );
        final hook = stage1.choices.singleWhere(
          (choice) => choice.choiceId == 'if_stage1_hook:${route.id}',
        );
        applyDialogueChoice(run, stage1, hook);
        expect(run.ifProgress[route.id]?.stage, 1);

        run.totalWeekPlayed = 10;
        final stage2 = resolvePostAnimationDialogue(
          run,
          _stage1Action(route.id),
          rng: const _FixedRandom(0),
        );
        expect(stage2.sceneId, 'if_${route.id}_stage2');
        expect(run.ifProgress[route.id]?.stage, 2);
        expect(run.lockedIfRouteId, route.id);
        applyDialogueChoice(run, stage2, stage2.choices.first);

        _prepareStage3(run, route.id);
        run.totalWeekPlayed = 18;
        final stage3 = resolvePostAnimationDialogue(
          run,
          route.id == 'galaxy_railway' ? 'rain' : _stage1Action(route.id),
          rng: const _FixedRandom(0),
        );
        expect(stage3.sceneId, 'if_${route.id}_stage3');
        expect(stage3.choices.map((choice) => choice.labelZh), [
          '踏入 ${route.displayNameZh}',
          '深吸一口气，先回正常校园',
        ]);
        applyDialogueChoice(run, stage3, stage3.choices.first);
        expect(run.ifProgress[route.id]?.stage, 3);
        expect(run.enteredIfRouteId, route.id);
      });
    }

    test('at most two Stage 1 routes can be active', () {
      final run = CampusRun(20)
        ..totalWeekPlayed = 3
        ..academic = 80
        ..tech = 50
        ..energy = 20;
      _takeHook(run, 'hackSprint');
      _takeHook(run, 'lab');
      final third = resolvePostAnimationDialogue(
        run,
        'lessonOffline',
        rng: const _FixedRandom(0),
      );
      expect(
        third.choices.where((choice) => choice.isIfHook),
        isEmpty,
      );
      expect(
        run.ifProgress.values.where((progress) => progress.stage >= 1).length,
        2,
      );
    });

    test('the first Stage 2 route locks out every other route', () {
      final run = CampusRun(21)
        ..totalWeekPlayed = 10
        ..ifProgress = {
          'pride': IfRouteProgress(stage: 1),
          'greed': IfRouteProgress(stage: 1),
        };
      final pride = resolvePostAnimationDialogue(
        run,
        'hackSprint',
        rng: const _FixedRandom(0),
      );
      expect(pride.sceneId, 'if_pride_stage2');
      expect(run.lockedIfRouteId, 'pride');

      final greed = resolvePostAnimationDialogue(
        run,
        'baseline',
        rng: const _FixedRandom(0),
      );
      expect(greed.sceneId, isNot('if_greed_stage2'));
      expect(run.ifProgress['greed']?.stage, 1);
    });

    test('declining Stage 3 unlocks the route and permits week 24 dialogue',
        () {
      final run = CampusRun(22)
        ..totalWeekPlayed = 18
        ..academic = 90
        ..social = 30
        ..ifProgress = {'pride': IfRouteProgress(stage: 2)}
        ..lockedIfRouteId = 'pride';
      final finale = resolvePostAnimationDialogue(
        run,
        'gcc',
        rng: const _FixedRandom(0),
      );
      applyDialogueChoice(run, finale, finale.choices.last);
      expect(run.ifProgress['pride']?.declinedStage3, isTrue);
      expect(run.lockedIfRouteId, isNull);
      expect(run.enteredIfRouteId, isNull);

      run.totalWeekPlayed = 24;
      final week24 = resolvePostAnimationDialogue(
        run,
        'gcc',
        rng: const _FixedRandom(0),
      );
      expect(week24.sceneId, isNot('if_pride_stage3'));
      expect(run.totalWeekPlayed, 24);
    });
  });

  group('six-node social network and item dialogue', () {
    test('all six network nodes persist with levels and recent memory', () {
      final run = CampusRun(30);
      const actions = {
        'roommate': 'dormCoop',
        'study_partner': 'gcc',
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
      expect(restored.socialNetwork.keys, containsAll(actions.keys));
      expect(restored.socialNetwork.values.every((node) => node.level >= 2),
          isTrue);
      expect(restored.crushTargets['crush_2']?.level, 2);
      expect(
        restored.socialNetwork['roommate']?.recentInteractions,
        contains('dormCoop'),
      );
    });

    test('crossing Lv2 produces a milestone scene at priority 3', () {
      final run = CampusRun(31)..totalWeekPlayed = 3;
      recordCampusNetworkInteraction(run, 'dormCoop', points: 25);
      final scene = resolvePostAnimationDialogue(
        run,
        'unrelatedAction',
        rng: const _FixedRandom(0),
      );
      expect(scene.sceneId, 'network_milestone:roommate:2');
      expect(scene.choices.first.requiredContactId, 'roommate');
    });

    test('an equipped item adds one marked exclusive choice', () {
      final run = CampusRun(32)
        ..totalWeekPlayed = 1
        ..ownedItemIds = ['ai_membership']
        ..equippedItemIds = ['ai_membership'];
      final scene = resolvePostAnimationDialogue(
        run,
        'ordinaryAction',
        rng: const _FixedRandom(0.99),
      );
      final itemChoice = scene.choices.singleWhere(
        (choice) => choice.requiredItemId == 'ai_membership',
      );
      expect(itemChoice.labelZh, contains('AI 会员订阅'));
      expect(scene.choices.length, 3);
    });
  });
}

void _takeHook(CampusRun run, String actionId) {
  final scene = resolvePostAnimationDialogue(
    run,
    actionId,
    rng: const _FixedRandom(0),
  );
  final hook = scene.choices.singleWhere((choice) => choice.isIfHook);
  applyDialogueChoice(run, scene, hook);
}

String _stage1Action(String routeId) => switch (routeId) {
      'pride' => 'hackSprint',
      'greed' => 'baseline',
      'sloth' => 'lessonOffline',
      'vainglory' => 'shareTable',
      'gluttony' => 'majorMixer',
      'lust' => 'dateMeet',
      'advent' => 'lab',
      'galaxy_railway' => 'filmScoreRoom',
      'wrath' => 'makeupReview',
      'envy' => 'algoRelay',
      'streamer' => 'studyRoomCoop',
      'wanderer' => 'travel',
      _ => throw ArgumentError.value(routeId),
    };

void _prepareStage1(CampusRun run, String routeId) {
  switch (routeId) {
    case 'pride':
      run.academic = 70;
    case 'greed':
      run.roguelikeCounters['academicOnlyWeeks'] = 2;
    case 'sloth':
      run.energy = 50;
    case 'vainglory':
      run.roguelikeCounters['checkinCount'] = 2;
    case 'gluttony':
      run
        ..socialNetwork['senior'] = CampusNetworkNode(level: 2)
        ..ownedItemIds = ['senior_usb_drive'];
    case 'lust':
      run.equippedItemIds = ['galgame_guide'];
    case 'advent':
      run.tech = 40;
    case 'galaxy_railway':
      run.energy = 30;
    case 'wrath':
      run.roguelikeCounters['consecutiveNegativeEvents'] = 2;
    case 'envy':
      run
        ..academic = 70
        ..socialNetwork['rival'] = CampusNetworkNode(level: 2);
    case 'streamer':
      run.equippedItemIds = ['esports_accelerator'];
    case 'wanderer':
      run.roguelikeCounters['travelCount'] = 3;
  }
}

void _prepareStage3(CampusRun run, String routeId) {
  switch (routeId) {
    case 'pride':
      run
        ..academic = 85
        ..social = 40;
    case 'greed':
      run
        ..academic = 90
        ..tech = 80
        ..energy = 40;
    case 'sloth':
      run
        ..roguelikeCounters['idleStreamCount'] = 4
        ..academic = 60;
    case 'vainglory':
      run
        ..social = 70
        ..roguelikeCounters['postCheckinCount'] = 4;
    case 'gluttony':
      run.roguelikeCounters['imitationCount'] = 3;
    case 'lust':
      run
        ..social = 80
        ..roguelikeCounters['multiCrushFlags'] = 3;
    case 'advent':
      run
        ..tech = 70
        ..roguelikeCounters['modelEvolutionCount'] = 2;
    case 'galaxy_railway':
      run.roguelikeCounters['lateNightRadioCount'] = 2;
    case 'wrath':
      run
        ..roguelikeCounters['hardReplyCount'] = 3
        ..social = 35;
    case 'envy':
      run.roguelikeCounters['chaseCount'] = 3;
    case 'streamer':
      run
        ..totalMoneyEarned = 1200
        ..roguelikeCounters['sideHustleProgress'] = 2;
    case 'wanderer':
      run
        ..money = 600
        ..roguelikeCounters['travelCount'] = 5;
  }
}
