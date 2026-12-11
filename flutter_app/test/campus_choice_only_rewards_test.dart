import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_payout.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoSparkRoll implements Random {
  @override
  double nextDouble() => 0.9999;

  @override
  bool nextBool() => false;

  @override
  int nextInt(int max) => max - 1;
}

CampusRun _runWithBoard({int money = 300}) {
  final run = CampusRun.fresh(42, campaignWeeks: 24)
    ..enrolledCourseIds = ['MATH105', 'CS101'];
  CampusRoguelikeEngine.initializeNewRun(run);
  run
    ..money = money
    ..energy = 90
    ..flowCombo = 2
    ..taskBoard = [
      const CampusTaskCard(
        id: 1,
        templateId: 'weekly_work',
        actionId: 'work',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
      const CampusTaskCard(
        id: 2,
        templateId: 'weekly_class',
        actionId: 'class',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
      const CampusTaskCard(
        id: 3,
        templateId: 'weekly_social',
        actionId: 'social',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
    ];
  run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
  return run;
}

void main() {
  test('spending choice inside a work action never pays wages or completes work tasks', () {
    final run = _runWithBoard(money: 200);
    final choice = DialogueChoice(
      choiceId: 'synthetic_work_spend',
      labelZh: '花钱买设备',
      labelEn: 'Buy equipment',
      statDeltas: const {'tech': 3},
      moneyDelta: -80,
      fixedEffects: true,
      resultTextZh: '买下设备。',
      resultTextEn: 'Bought equipment.',
    );
    final scene = DialogueScene(
      sceneId: 'synthetic_work_spend_scene',
      speakerNameZh: '卖家',
      speakerNameEn: 'Seller',
      expressionTag: 'quiet',
      choices: [choice],
    );

    final preview = CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      choice,
      actionId: 'work',
      sceneSource: 'fair',
      includeBaseAction: true,
    );
    expect(preview.guaranteed['money'], -80);
    expect(preview.guaranteed['tech'], 3);

    final prepared = CampusActionCoordinator.prepareChoice(
      CampusActionRequest(
        previousRun: run,
        actionId: 'work',
        scene: scene,
        choice: choice,
        sceneSource: 'fair',
        rng: _NoSparkRoll(),
      ),
    )!;
    final outcome = performCampusAction(
      prepared.draft,
      'work',
      settlement: prepared.settlement,
      rng: _NoSparkRoll(),
    );

    expect(prepared.settlement.choiceOnlyRewards, isTrue);
    expect(outcome.metrics.actionGain, 0);
    expect(prepared.draft.money - run.money, -80);
    expect(prepared.draft.tech - run.tech, 3);
    expect(prepared.draft.energy - run.energy, preview.guaranteed['energy']);
    expect(prepared.draft.flowCombo, run.flowCombo);
    expect(prepared.draft.roguelikeCounters['workActionCount'] ?? 0, 0);
    expect(prepared.draft.taskBoard.any((c) => c.id == 1), isTrue);
  });

  test('mixed work stories pay wages for working choices and suppress them for decline choices', () {
    for (final (storyId, workChoiceId, declineChoiceId) in const [
      (
        'esports_boosting',
        'extra_safe:esports_boosting',
        'extra_rest:esports_boosting',
      ),
      (
        'food_vlog_ad',
        'extra_safe:food_vlog_ad',
        'extra_rest:food_vlog_ad',
      ),
    ]) {
      final story = campusExtraEventsById[storyId]!;

      // 1. Genuine work choice still pays base wages + choice money + work task reward.
      final workRun = _runWithBoard(money: 200);
      final workScene = story.dialogueFor(workRun);
      final workChoice =
          workScene.choices.firstWhere((c) => c.choiceId == workChoiceId);
      final workPreview = CampusStatPreviewEngine.previewChoice(
        workRun,
        workScene,
        workChoice,
        actionId: story.actionId,
        sceneSource: story.sceneSource,
        includeBaseAction: true,
      );
      final workPrepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: workRun,
          actionId: story.actionId,
          scene: workScene,
          choice: workChoice,
          sceneSource: story.sceneSource,
          pendingEventId: story.id,
          rng: _NoSparkRoll(),
        ),
      )!;
      final workOutcome = performCampusAction(
        workPrepared.draft,
        story.actionId,
        settlement: workPrepared.settlement,
        rng: _NoSparkRoll(),
      );
      expect(workPrepared.settlement.choiceOnlyRewards, isFalse);
      expect(workOutcome.metrics.actionGain, greaterThan(0));
      expect(workOutcome.metrics.hitMilestones, hasLength(1));
      expect(workPrepared.draft.money - workRun.money,
          workPreview.guaranteed['money']);
      expect(workPrepared.draft.energy - workRun.energy,
          workPreview.guaranteed['energy']);
      expect(workPrepared.draft.roguelikeCounters['workActionCount'], 1);
      expect(workPrepared.draft.flowCombo, workRun.flowCombo + 1);

      // 2. Declining choice pays zero wages, does not increment workActionCount,
      //    does not complete weekly_work, and matches preview 1-to-1.
      final declineRun = _runWithBoard(money: 200);
      final declineScene = story.dialogueFor(declineRun);
      final declineChoice =
          declineScene.choices.firstWhere((c) => c.choiceId == declineChoiceId);
      final declinePreview = CampusStatPreviewEngine.previewChoice(
        declineRun,
        declineScene,
        declineChoice,
        actionId: story.actionId,
        sceneSource: story.sceneSource,
        includeBaseAction: true,
      );
      expect(declinePreview.guaranteed['money'] ?? 0, 0);

      final declinePrepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: declineRun,
          actionId: story.actionId,
          scene: declineScene,
          choice: declineChoice,
          sceneSource: story.sceneSource,
          pendingEventId: story.id,
          rng: _NoSparkRoll(),
        ),
      )!;
      final declineOutcome = performCampusAction(
        declinePrepared.draft,
        story.actionId,
        settlement: declinePrepared.settlement,
        rng: _NoSparkRoll(),
      );
      expect(declinePrepared.settlement.choiceOnlyRewards, isTrue);
      expect(declineOutcome.metrics.actionGain, 0);
      expect(declinePrepared.draft.money, declineRun.money);
      expect(declinePrepared.draft.energy - declineRun.energy,
          declinePreview.guaranteed['energy']);
      expect(declinePrepared.draft.roguelikeCounters['workActionCount'] ?? 0, 0);
      expect(declinePrepared.draft.flowCombo, declineRun.flowCombo);
      expect(declinePrepared.draft.taskBoard.any((c) => c.id == 1), isTrue);
    }
  });

  test('decline/pass choices on non-work queued stories settle only choice effects', () {
    for (final (storyId, choiceId) in const [
      ('kunshan_parent_tutoring', 'kunshan_parent_tutoring:c'),
      ('offcampus_shoot_referral', 'offcampus_shoot_referral:c'),
      ('roommate_late_night_takeout', 'extra_rest:roommate_late_night_takeout'),
    ]) {
      final story = campusExtraEventsById[storyId]!;
      final run = _runWithBoard(money: 200);
      final scene = story.dialogueFor(run);
      final choice = scene.choices.firstWhere((c) => c.choiceId == choiceId);

      final preview = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actionId: story.actionId,
        sceneSource: story.sceneSource,
        includeBaseAction: true,
      );
      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: story.actionId,
          scene: scene,
          choice: choice,
          sceneSource: story.sceneSource,
          pendingEventId: story.id,
          rng: _NoSparkRoll(),
        ),
      )!;
      final outcome = performCampusAction(
        prepared.draft,
        story.actionId,
        settlement: prepared.settlement,
        rng: _NoSparkRoll(),
      );

      expect(prepared.settlement.choiceOnlyRewards, isTrue);
      expect(outcome.metrics.actionGain, 0);
      expect(prepared.draft.academic - run.academic,
          preview.guaranteed['academic'] ?? 0);
      expect(prepared.draft.social - run.social,
          preview.guaranteed['social'] ?? 0);
      expect(prepared.draft.energy - run.energy,
          preview.guaranteed['energy'] ?? 0);
      expect(prepared.draft.flowCombo, run.flowCombo);
    }
  });

  test('regular work scene still pays base wages even on zero-bonus handover choice', () {
    final run = _runWithBoard(money: 200);
    final scene = campusRegularDialogueScene('fair')!;
    final handover = scene.choices.firstWhere((c) => c.choiceId == 'pack_up:fair');
    expect(handover.moneyDelta, 0);

    final preview = CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      handover,
      actionId: 'work',
      sceneSource: 'fair',
      includeBaseAction: true,
    );
    expect(preview.guaranteed['money'] ?? 0, greaterThan(0));

    final prepared = CampusActionCoordinator.prepareChoice(
      CampusActionRequest(
        previousRun: run,
        actionId: 'work',
        scene: scene,
        choice: handover,
        sceneSource: 'fair',
        rng: _NoSparkRoll(),
      ),
    )!;
    final outcome = performCampusAction(
      prepared.draft,
      'work',
      settlement: prepared.settlement,
      rng: _NoSparkRoll(),
    );
    expect(prepared.settlement.choiceOnlyRewards, isFalse);
    expect(outcome.metrics.actionGain, greaterThan(0));
    expect(prepared.draft.money - run.money, preview.guaranteed['money']);
    expect(prepared.draft.energy - run.energy, preview.guaranteed['energy']);
    expect(prepared.draft.roguelikeCounters['workActionCount'], 1);
  });

  test('approved events never pay base work wages in preview or settlement', () {
    final run = _runWithBoard(money: 200);
    final basePreview = CampusStatPreviewEngine.previewBaseActionDeltas(
      run,
      'work',
      isApproved: true,
    );
    expect(basePreview.containsKey('money'), isFalse);

    final outcome = performCampusAction(
      run,
      'work',
      settlement: const CampusActionSettlement(approvedChoiceApplied: true),
      rng: _NoSparkRoll(),
    );
    expect(outcome.metrics.actionGain, 0);
  });

  test('catalog invariant: every queued work choice without positive pay suppresses base wages', () {
    for (final story in campusExtraEventsById.values) {
      if (story.actionId != 'work') continue;
      final run = _runWithBoard(money: 500);
      final scene = story.dialogueFor(run);
      for (final choice in scene.choices) {
        final choiceMoney =
            choice.moneyDelta + (choice.statDeltas['money'] ?? 0);
        if (choiceMoney <= 0) {
          expect(
            CampusActionRules.usesChoiceOnlyRewards(
              actionId: story.actionId,
              storyChoiceOnlyRewards: story.choiceOnlyRewards,
              choice: choice,
            ),
            isTrue,
            reason:
                '${story.id}:${choice.choiceId} has non-earning money ($choiceMoney) under actionId=work',
          );
        }
      }
    }
  });

  test('DialogueChoice.choiceOnlyRewards round-trips through JSON', () {
    final choice = DialogueChoice(
      choiceId: 'roundtrip_choice',
      labelZh: '婉拒',
      labelEn: 'Decline',
      choiceOnlyRewards: true,
      resultTextZh: '婉拒了。',
    );
    final restored = DialogueChoice.fromJson(choice.toJson());
    expect(restored.choiceOnlyRewards, isTrue);
  });

  test('study notes charge is not consumed when base reward is unchanged or suppressed', () {
    // 1. Rounding tie on standard 24w study action (baseStudyGain=1, 1*1.15 -> 1):
    //    boosted == unboosted, so notes charge must NOT be consumed.
    final standardRun = _runWithBoard()
      ..traitId = 'default'
      ..roguelikeCounters[WeeklyClassBuff.notes.key] = WeeklyClassBuff.notes.uses;
    final resolvedTie = resolveBaseCampusActionPayout(
      standardRun,
      'class',
      energyBeforeAction: standardRun.energy,
      mealPrice: 0,
      meal: CampusRecoveryMeal.other,
      approved: false,
      pipeline: ItemModifierPipeline.forRun(standardRun),
    );
    expect(resolvedTie.notesBoosted, isFalse);
    final tiePreview = CampusStatPreviewEngine.previewBaseActionDeltas(
      standardRun,
      'class',
    );
    final tieOutcome = performCampusAction(
      standardRun,
      'class',
      rng: _NoSparkRoll(),
    );
    expect(tieOutcome.metrics.actionGain, tiePreview['academic']);
    expect(WeeklyClassBuff.notes.remaining(standardRun), WeeklyClassBuff.notes.uses);

    // 2. Approved / story-only study action never consumes notes.
    final approvedRun = _runWithBoard()
      ..campaignWeeks = 7
      ..traitId = 'perfect_gpa'
      ..roguelikeCounters[WeeklyClassBuff.notes.key] = WeeklyClassBuff.notes.uses;
    final approvedOutcome = performCampusAction(
      approvedRun,
      'class',
      settlement: const CampusActionSettlement(approvedChoiceApplied: true),
      rng: _NoSparkRoll(),
    );
    expect(approvedOutcome.metrics.actionGain, 0);
    expect(WeeklyClassBuff.notes.remaining(approvedRun), WeeklyClassBuff.notes.uses);

    // 3. Choice-only research event never consumes notes.
    final choiceOnlyRun = _runWithBoard()
      ..campaignWeeks = 7
      ..traitId = 'tech_lover'
      ..roguelikeCounters[WeeklyClassBuff.notes.key] = WeeklyClassBuff.notes.uses;
    final choiceOnlyOutcome = performCampusAction(
      choiceOnlyRun,
      'research',
      settlement: const CampusActionSettlement(choiceOnlyRewards: true),
      rng: _NoSparkRoll(),
    );
    expect(choiceOnlyOutcome.metrics.actionGain, 0);
    expect(
      WeeklyClassBuff.notes.remaining(choiceOnlyRun),
      WeeklyClassBuff.notes.uses,
    );
  });

  test('study notes charge is consumed when it strictly boosts base reward and matches preview', () {
    // Sprint 7w + perfect_gpa (1.15x): unboosted 3*1.15=3.45 -> 3;
    // boosted 3*1.15*1.15=3.9675 -> 4 (strictly greater).
    final boostedRun = _runWithBoard()
      ..campaignWeeks = 7
      ..traitId = 'perfect_gpa'
      ..taskBoard = []
      ..roguelikeCounters[WeeklyClassBuff.notes.key] = WeeklyClassBuff.notes.uses;
    final resolved = resolveBaseCampusActionPayout(
      boostedRun,
      'class',
      energyBeforeAction: boostedRun.energy,
      mealPrice: 0,
      meal: CampusRecoveryMeal.other,
      approved: false,
      pipeline: ItemModifierPipeline.forRun(boostedRun),
    );
    expect(resolved.notesBoosted, isTrue);
    expect(resolved.payout, 4);

    final preview = CampusStatPreviewEngine.previewBaseActionDeltas(
      boostedRun,
      'class',
    );
    expect(preview['academic'], resolved.payout);

    final academicBefore = boostedRun.academic;
    final outcome = performCampusAction(
      boostedRun,
      'class',
      rng: _NoSparkRoll(),
    );
    expect(outcome.metrics.actionGain, preview['academic']);
    expect(boostedRun.academic - academicBefore, preview['academic']);
    expect(
      WeeklyClassBuff.notes.remaining(boostedRun),
      WeeklyClassBuff.notes.uses - 1,
    );
  });

  test('engine terms and spark copy unify Hit to Combo', () {
    expect(CampusTerms.hit, 'Combo');
    expect(CampusTerms.hitProgress(2), startsWith('Combo 2/'));
    for (final isZh in const [true, false]) {
      final summary = CampusSparkCopy.introSummary(isZh: isZh);
      expect(summary, contains('Combo'));
      expect(summary, isNot(contains('Hit')));
      for (final line in CampusSparkCopy.rulesLines(isZh: isZh)) {
        expect(line.badge, isNot(contains('Hit')));
        expect(line.text, isNot(contains('Hit')));
      }
    }
  });
}
