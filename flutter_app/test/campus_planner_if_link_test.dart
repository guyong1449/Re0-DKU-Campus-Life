import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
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

bool _hasHook(Iterable<DialogueChoice> choices, String routeId) =>
    choices.any((choice) => choice.choiceId == 'if_stage1_hook:$routeId');

void main() {
  test('dual planner boosts greed only after every bonus AP goes to study', () {
    final run = CampusRun.fresh(301)
      ..totalWeekPlayed = 3
      ..energy = 40
      ..ownedItemIds = ['time_block_planner', 'dual_core_schedule']
      ..roguelikeCounters['actionSlot'] = 6;

    final first = resolvePostAnimationDialogue(
      run,
      'gcc',
      rng: const _FixedRandom(.99),
    );
    expect(_hasHook(first.choices, 'greed'), isFalse);

    run.roguelikeCounters['actionSlot'] = 7;
    final second = resolvePostAnimationDialogue(
      run,
      'lab',
      rng: const _FixedRandom(.70),
    );
    expect(_hasHook(second.choices, 'greed'), isTrue);
    expect(run.roguelikeCounters['plannerAcademicWeeks'], 1);
  });

  test('planner study pattern raises greed Stage 2 chance', () {
    final run = CampusRun.fresh(302)
      ..totalWeekPlayed = 3
      ..energy = 40
      ..ownedItemIds = ['time_block_planner']
      ..roguelikeCounters['actionSlot'] = 6;
    resolvePostAnimationDialogue(run, 'gcc', rng: const _FixedRandom(.99));

    run
      ..totalWeekPlayed = 10
      ..ifProgress = {'greed': IfRouteProgress(stage: 1)}
      ..lockedIfRouteId = 'greed';
    final stage2 = resolvePostAnimationDialogue(
      run,
      'baseline',
      rng: const _FixedRandom(.90),
    );
    expect(stage2.sceneId, 'if_greed_stage2');
  });

  test('repeated high-energy bonus AP leisure boosts sloth', () {
    final run = CampusRun.fresh(303)
      ..totalWeekPlayed = 3
      ..energy = 85
      ..ownedItemIds = ['time_block_planner']
      ..roguelikeCounters['actionSlot'] = 6;
    final first = resolvePostAnimationDialogue(
      run,
      'lessonOffline',
      rng: const _FixedRandom(.99),
    );
    expect(_hasHook(first.choices, 'sloth'), isFalse);

    run
      ..totalWeekPlayed = 4
      ..roguelikeCounters['actionSlot'] = 6;
    final second = resolvePostAnimationDialogue(
      run,
      'lessonOffline',
      rng: const _FixedRandom(.70),
    );
    expect(_hasHook(second.choices, 'sloth'), isTrue);
    expect(run.roguelikeCounters['plannerLeisureExtraTotal'], 2);
  });
}
