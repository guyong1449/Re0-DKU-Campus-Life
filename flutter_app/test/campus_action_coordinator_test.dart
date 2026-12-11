import 'package:dku_amcs_os_simulator/domain/models/campus_content_tag.dart';
import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_week_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_meta_handler.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedRoll implements Random {
  _FixedRoll(this.roll);
  final double roll;
  int calls = 0;

  @override
  double nextDouble() {
    calls++;
    return roll;
  }

  @override
  bool nextBool() => roll < .5;

  @override
  int nextInt(int max) => (roll * max).floor();
}

CampusRun _run() {
  final run = CampusRun.fresh(40, campaignWeeks: 24)
    ..enrolledCourseIds = ['MATH105', 'CS101'];
  CampusRoguelikeEngine.initializeNewRun(run);
  run
    ..energy = 90
    ..money = 300;
  run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
  return run;
}

DialogueChoice _choice({
  String id = 'fixture-choice',
  Map<String, int> stats = const {},
  Map<String, int> requirements = const {},
  String? risk,
  Set<CampusContentTag> tags = const {},
  int recovery = 0,
}) =>
    DialogueChoice(
      choiceId: id,
      tags: tags,
      labelZh: '选项',
      labelEn: 'Choice',
      statDeltas: stats,
      requiredStats: requirements,
      energyRecovery: recovery,
      fixedEffects: true,
      riskStat: risk,
      riskBaseChance: .5,
      riskNearTextZh: '擦边',
      riskNearTextEn: 'Near miss',
      riskMissTextZh: '没成',
      riskMissTextEn: 'Miss',
      resultTextZh: '完成',
      resultTextEn: 'Done',
    );

const _contact = CampusEncounterContact(
  id: 'maya',
  bond: CampusBond.friendship,
  name: ('Maya', 'Maya'),
);

CampusPreparedAction? _prepare(
  CampusRun run,
  DialogueChoice choice, {
  String actionId = 'research',
  CampusEncounterContact? contact,
  DialogueScene? scene,
  String source = 'fixture',
  Random? rng,
  CampusStoryEffect? storyEffect,
}) =>
    CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: run,
      actionId: actionId,
      sceneSource: source,
      scene: scene ??
          DialogueScene(
            sceneId: 'fixture',
            speakerNameZh: '同学',
            speakerNameEn: 'Classmate',
            expressionTag: 'neutral',
          ),
      choice: choice,
      contact: contact,
      storyEffect: storyEffect,
      rng: rng,
    ));

CampusRun _settle(CampusPreparedAction prepared, String actionId) {
  performCampusAction(
    prepared.draft,
    actionId,
    settlement: prepared.settlement,
  );
  return prepared.draft;
}

void main() {
  test('roundtable preview equals the persisted-shape non-Spark settlement', () {
    final run = _run()..flowCombo = 3;
    CampusTaskBoardEngine.ensureBoard(run);
    run.taskBoard = [
      const CampusTaskCard(id: 77, templateId: 'weekly_social',
          actionId: 'social', rarity: CampusItemRarity.common, offeredWeek: 1),
    ];
    final event = approvedCampusEventsById['acad:majorMixer']!;
    final scene = event.dialogueFor(run);
    final source = event.sceneKeyFor(run);
    final choice = scene.choices.first;
    final forecast = CampusStatPreviewEngine.previewChoice(run, scene, choice,
        actionId: 'social', includeBaseAction: true);
    final prepared = _prepare(run, choice, actionId: 'social',
        scene: scene, source: source, rng: _FixedRoll(.9999))!;
    final settled = _settle(prepared, 'social');
    expect(settled.social - run.social, forecast.guaranteed['social']);
    expect(settled.academic - run.academic, forecast.guaranteed['academic']);
    expect(settled.energy - run.energy, forecast.guaranteed['energy']);
  });

  test('rest preview equals the actual final energy and attendance loss', () {
    final run = _run()..energy = 75;
    final scene = campusRegularDialogueScene('rest')!;
    final choice = scene.choices.first;
    final forecast = CampusStatPreviewEngine.previewChoice(run, scene, choice,
        actionId: 'rest', includeBaseAction: true);
    final settled = _settle(_prepare(run, choice, actionId: 'rest',
        scene: scene, source: 'rest', rng: _FixedRoll(.9999))!, 'rest');
    expect(settled.energy - run.energy, forecast.guaranteed['energy']);
    expect(settled.academic - run.academic, forecast.guaranteed['academic']);
  });

  test('locked ordinary choice cannot spend a roll or grant an award', () {
    final run = _run()..tech = 20;
    final roll = _FixedRoll(0);
    final prepared = _prepare(
      run,
      _choice(requirements: {'tech': 50}, risk: 'tech'),
      rng: roll,
    );
    expect(prepared, isNull);
    expect(roll.calls, 0);
    expect(run.sceneSeenCount('fixture'), 0);
  });

  test('unaffordable action still pays full rewards and forces exhausted week settlement', () {
    final run = _run()..energy = 1;
    final roll = _FixedRoll(0);
    final choice = _choice(stats: {'tech': 20}, risk: 'tech', recovery: 30);
    final prepared = _prepare(
      run,
      choice,
      rng: roll,
      contact: _contact,
    )!;
    expect(prepared.exhaustedBeforeAction, isTrue);
    expect(prepared.draft.tech, greaterThan(run.tech));
    expect(prepared.draft.sceneSeenCount('fixture'), 1);
    expect(prepared.episode, isNotNull);
    expect(roll.calls, greaterThan(0));
    final techAfterChoice = prepared.draft.tech;
    final settled = _settle(prepared, 'research');
    expect(settled.totalWeekPlayed, run.totalWeekPlayed + 1);
    expect(settled.tech, greaterThan(techAfterChoice));
    expect(settled.roguelikeCounters['lastWeekEnergyRecoveryDelta'], settled.energy);
  });

  test('story rewards cannot change the odds shown before choosing', () {
    final run = _run()..tech = 30;
    final choice = _choice(risk: 'tech');
    final odds = dialogueRiskSuccessChance(run, choice);
    final prepared = _prepare(
      run,
      choice,
      rng: _FixedRoll(.99),
      storyEffect: (draft, _, __) => draft.tech = 150,
    )!;
    expect(prepared.risk!.successChance, odds);
  });
  test('meal outing counts use authored tags, not ID matching', () {
    final run = _run();
    final tagged = _choice(tags: {CampusContentTag.mealOuting});
    final roundTrip = DialogueChoice.fromJson(tagged.toJson());
    final outing =
        _prepare(run, roundTrip, actionId: 'life', rng: _FixedRoll(.99))!;
    expect(outing.draft.counters.mealOutingCount,
        run.counters.mealOutingCount + 1);
    final meal =
        _prepare(run, roundTrip, actionId: 'meal', rng: _FixedRoll(.99))!;
    expect(meal.draft.counters.mealOutingCount, run.counters.mealOutingCount);
  });

  test(
      'scheduler merges a single Spark roll into the choice and action receipt',
      () async {
    final run = _run();
    final roll = _FixedRoll(0);
    final prepared = _prepare(run, _choice(stats: {'tech': 3}), rng: roll)!;
    expect(roll.calls, 1);
    expect(run.sceneSeenCount('fixture'), 0);
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final result = await SchedulerWorker.execute(
      catalog,
      GameSave()..campus = prepared.draft,
      GameAction.campus,
      {
        'action': 'roguelikeAction',
        'taskId': 'research',
        'settlement': prepared.settlement,
      },
      1001,
    );
    final settled = result.save.campus!;
    final receipt = CampusActionCoordinator.summarizeSettlement(
      prepared,
      settled,
      settledSpark: result.sparkContext,
    );
    expect(receipt.inspired, isTrue);
    expect(receipt.sparkBreakdown, isNotNull);
    final gains = receipt.sparkGains['tech']!;
    expect(gains.$1, greaterThan(3));
    expect(gains.$2, settled.tech - run.tech);
    expect(receipt.choiceChanges['tech'], greaterThan(3));
    expect(receipt.actionChanges['tech'],
        settled.tech - run.tech - receipt.choiceChanges['tech']!);
  });

  test('a choice that crosses a mastery threshold keeps its previewed cost',
      () async {
    final run = _run()
      ..totalWeekPlayed = 7
      ..tech = CampusBalanceConfig.masteryTier2ThresholdFor(sprint: false) - 1;
    final event = campusExtraEventsById['reaction_time_calibration']!;
    final scene = event.dialogueFor(run);
    final choice = scene.choices.first;
    final source = event.id;
    final forecast = CampusStatPreviewEngine.previewChoice(run, scene, choice,
        actionId: 'research', sceneSource: source, includeBaseAction: true);
    final prepared = _prepare(run, choice,
        scene: scene, source: source, rng: _FixedRoll(.9999))!;
    final cost = CampusActionRules.actionEnergyCost(run, 'research');
    expect(prepared.draft.tech, greaterThan(run.tech));
    expect(CampusActionRules.actionEnergyCost(prepared.draft, 'research'),
        lessThan(cost));

    final result = await SchedulerWorker.execute(
      GameCatalog('{"courses":[]}', '[]'),
      GameSave()..campus = run,
      GameAction.campus,
      {
        'action': 'roguelikeAction',
        'taskId': 'research',
        'settlement': prepared.settlement,
      },
      0,
      campusDraft: prepared.draft,
    );

    expect(result.actionEnergyCost, cost);
    expect(result.save.campus!.energy - run.energy, forecast.guaranteed['energy']);
  });

  test('approved choices enforce requirements and do not pay base energy twice',
      () {
    final run = _run();
    final event = selectApprovedCampusEvent(run, 'class')!;
    final scene = event.dialogueFor(run);
    final source = event.sceneKeyFor(run);
    final locked = _choice(
        id: scene.choices.first.choiceId, requirements: {'academic': 9999});
    expect(
        _prepare(run, locked, actionId: 'class', scene: scene, source: source),
        isNull);
    expect(run.sceneSeenCount(source), 0);
    final prepared = _prepare(run, scene.choices.first,
        actionId: 'class',
        scene: scene,
        source: source,
        rng: _FixedRoll(.9999))!;
    expect(prepared.settlement.approvedChoiceApplied, isTrue);
    final settled = _settle(prepared, 'class');
    final receipt =
        CampusActionCoordinator.summarizeSettlement(prepared, settled);
    expect(settled.roguelikeCounters, isNot(contains('lastActionEnergyCost')));
    expect(receipt.actionChanges['energy'], isNull);
    expect(settled.memories, contains('approvedCompleted:${event.id}'));
  });

  test('risk outcome records romance without inventing contact affinity', () {
    for (final (roll, outcome, romance) in const [
      (0.0, DialogueRiskOutcome.success, 'date'),
      (.9999, DialogueRiskOutcome.miss, 'rejection'),
    ]) {
      final run = _run()..energy = 50;
      final prepared = _prepare(
        run,
        _choice(
            id: 'authored_date_option',
            risk: 'social',
            recovery: 5,
            tags: {CampusContentTag.romanticDate}),
        actionId: 'meal',
        contact: _contact,
        rng: _FixedRoll(roll),
      )!;
      final receipt = CampusActionCoordinator.summarizeSettlement(
        prepared,
        prepared.draft,
      );
      expect(receipt.risk?.outcome, outcome);
      expect(prepared.settlement.actionFlipped,
          outcome == DialogueRiskOutcome.miss);
      expect(prepared.episode!.romanticOutcome, romance);
      expect(receipt.affinityByContact, isEmpty);
      expect(
          receipt.choiceRecovery, outcome == DialogueRiskOutcome.miss ? 0 : 5);
    }
  });

  test('an exhausted action separates weekly recovery and allowance', () {
    final run = _run();
    run.energy = CampusActionRules.actionEnergyCost(run, 'research');
    final prepared = _prepare(run, _choice(), rng: _FixedRoll(.9999))!;
    final result = performCampusAction(
        prepared.draft, 'research',
        settlement: prepared.settlement);
    final settled = prepared.draft;
    final receipt = CampusActionCoordinator.summarizeSettlement(
        prepared, settled,
        actionEnergyCost: result.metrics.actionEnergyCost,
        actionGain: result.metrics.actionGain);
    expect(settled.totalWeekPlayed, run.totalWeekPlayed + 1);
    expect(receipt.actionChanges['energy'], -run.energy);
    expect(receipt.weekChanges['energy'], settled.energy);
    expect(receipt.weekChanges['money'] ?? 0, settled.money - run.money);
    expect(receipt.actionChanges['money'], isNull);
  });

  test('the invited actor owns routine affinity instead of the default role', () {
    final run = _run();
    final choice = _choice(stats: const {'social': 3});
    final scene = DialogueScene(
      sceneId: 'regular:peerMeal', contactId: 'roommate',
      speakerNameZh: '室友', expressionTag: 'warm', choices: [choice],
    );
    final prepared = _prepare(
      run, choice, scene: scene, actionId: 'meal', contact: _contact,
    )!;
    final receipt = CampusActionCoordinator.summarizeSettlement(
      prepared, prepared.draft,
    );
    expect(prepared.draft.socialNetwork['roommate']?.familiarityPoints ?? 0, 0);
    expect(receipt.affinityByContact.keys, ['maya']);
    expect(receipt.affinityByContact['maya'],
        prepared.draft.socialNetwork['maya']!.familiarityPoints);
    expect(prepared.episode?.affinity, receipt.affinityByContact['maya']);
  });

  test('encounter history adds one record per week, slot and scene', () {
    final first = _prepare(_run(), _choice(), contact: _contact)!;
    expect(first.firstMeeting, isTrue);
    expect(first.addedEpisode, isTrue);
    final second = _prepare(first.draft, _choice(), contact: _contact)!;
    expect(second.firstMeeting, isFalse);
    expect(second.addedEpisode, isFalse);
    expect(second.draft.studentHistory[_contact.id], hasLength(1));
    expect(
        CampusActionCoordinator.summarizeSettlement(second, second.draft)
            .affinityChange,
        0);
  });

  test('paid meals recover energy without costing energy and reset on rest',
      () {
    var run = CampusRun.fresh(15, campaignWeeks: 24)
      ..energy = 30
      ..money = 100;
    performCampusAction(run, 'meal',
        settlement:
            const CampusActionSettlement(meal: CampusRecoveryMeal.canteen));
    expect(run.energy, greaterThan(30));
    expect(run.money, lessThan(100));
    expect(
        CampusActionRules.actionEnergyCost(run, 'meal',
            meal: CampusRecoveryMeal.canteen),
        0);
    run = CampusRun.fromJson(run.toJson());
    performCampusAction(run, 'rest');
    expect(CampusActionRules.recoveryMealsUsed(run), 0);
  });

  test('a trip ticket and its meal must fit the same budget', () {
    final run = _run();
    const source = 'noodlePickup';
    final mealPrice = CampusActionRules.recoveryMealPrice(
      run,
      CampusRecoveryMeal.forSource(source),
    );
    final choice = _choice(id: 'if_stage1_hook:wanderer');
    expect(dialogueChoiceRequiredCash(run, choice), 45);

    run.money = mealPrice + 44;
    expect(_prepare(run, choice, actionId: 'meal', source: source), isNull);

    run.money++;
    final prepared = _prepare(run, choice, actionId: 'meal', source: source)!;
    expect(prepared.draft.money, mealPrice);
    expect(_settle(prepared, 'meal').money, 0);
  });

  test('a near miss leaves the confirmed meal charge available', () {
    final run = _run();
    const source = 'campusBreakfast';
    final price = CampusActionRules.recoveryMealPrice(
      run,
      CampusRecoveryMeal.forSource(source),
    );
    expect(price, greaterThan(0));
    run.money = price + 2;
    final choice = _choice(risk: 'academic');
    final chance = dialogueRiskSuccessChance(run, choice);
    final prepared = _prepare(
      run,
      choice,
      actionId: 'meal',
      source: source,
      rng: _FixedRoll(chance + .02),
    )!;
    expect(prepared.risk?.outcome, DialogueRiskOutcome.nearMiss);
    expect(prepared.draft.money, price);
    expect(run.money, price + 2);
    expect(_settle(prepared, 'meal').money, 0);
  });

  test('meal cannot overfill the energy cap or spend unavailable funds', () {
    final run = CampusRun.fresh(22)
      ..energy = 96
      ..money = 15;
    performCampusAction(run, 'meal',
        settlement:
            const CampusActionSettlement(meal: CampusRecoveryMeal.canteen));
    expect(
        run.energy, lessThanOrEqualTo(CampusActionRules.energyMaxForRun(run)));
    expect(run.money, 0);
    expect(
        () => performCampusAction(run, 'meal',
            settlement:
                const CampusActionSettlement(meal: CampusRecoveryMeal.friends)),
        throwsFormatException);
  });

  test('approved work previews fatigue surcharge and pays full rewards on forced exhaustion',
      () {
    final run = _run()
      ..flowCombo = 2;
    run.counters.actionSlot = 12; // triggers high weeklyFatigueSurcharge > choice energy req
    final fatigue = CampusActionRules.weeklyFatigueSurcharge(run);
    expect(fatigue, greaterThan(0));
    final workBase = CampusStatPreviewEngine.previewBaseActionDeltas(
      run, 'work', isApproved: true,
    );
    expect(workBase['energy'], -fatigue);

    run.energy = fatigue - 1;
    final event = approvedCampusEventsById['acad:majorMixer']!;
    final scene = event.dialogueFor(run);
    final choice = scene.choices.first;
    run.taskBoard = [
      const CampusTaskCard(
        id: 88,
        templateId: 'weekly_social',
        actionId: 'social',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
    ];
    final taskReward = CampusTaskBoardEngine.previewMatchingTaskRewards(
      run,
      'social',
    )['social']!;
    final preview = CampusStatPreviewEngine.previewChoice(
      run, scene, choice,
      actionId: 'social', includeBaseAction: true,
    );
    expect(preview.drainsEnergy, isTrue);
    expect(preview.guaranteed['social'], greaterThan(taskReward));
    expect(preview.extraNotes, isEmpty);

    final cardPreview = CampusStatPreviewEngine.previewActionCard(
      run,
      actionId: 'social',
      sceneSource: event.sceneKeyFor(run),
      resolvedScene: scene,
    );
    expect(cardPreview.deltas['social']!.max, greaterThan(0));

    final riskyRun = _run()..energy = 1;
    final riskyScene = campusRegularDialogueScene('baySunset')!;
    final riskyCard = CampusStatPreviewEngine.previewActionCard(
      riskyRun,
      actionId: 'life',
      sceneSource: 'baySunset',
      resolvedScene: riskyScene,
    );
    expect(riskyCard.hasRisk, isTrue);
    expect(riskyCard.deltas['social']?.max ?? 0, greaterThan(0));

    final prepared = _prepare(
      run, choice,
      actionId: 'social',
      scene: scene,
      source: event.sceneKeyFor(run),
      rng: _FixedRoll(.9999),
    )!;
    expect(prepared.exhaustedBeforeAction, isTrue);
    expect(prepared.settlement.approvedChoiceApplied, isTrue);
    expect(prepared.draft.social, greaterThan(run.social));
    final settled = _settle(prepared, 'social');
    expect(settled.totalWeekPlayed, run.totalWeekPlayed + 1);
    expect(settled.social - run.social, preview.guaranteed['social']);
  });

  test('week settlement records post-settlement combo until acknowledgement',
      () {
    final run = _run()..flowCombo = 5;
    CampusWeekSettlement.settle(run, exhausted: false);
    final postCombo = run.flowCombo;
    expect(run.roguelikeCounters['lastWeekPostSettlementFlowCombo'], postCombo);
    CampusMetaHandler.acknowledge(run, CampusAcknowledgement.weekendShop);
    expect(run.roguelikeCounters.containsKey('weekendShopPromptPending'), isFalse);
  });
}
