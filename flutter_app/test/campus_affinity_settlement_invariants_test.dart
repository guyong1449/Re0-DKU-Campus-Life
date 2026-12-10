import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_social.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/events/scheduled_story_rules.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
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

DialogueChoice _choice({
  required String id,
  Map<String, int> statDeltas = const {},
  Map<String, int> riskMissDeltas = const {},
  Map<String, int> requiredStats = const {},
  int moneyDelta = 0,
  int energyRecovery = 0,
  int contactDelta = 0,
  String? requiredContactId,
  String? riskStat,
  double riskBaseChance = 0.65,
  String? riskSupportNodeId,
  String? grantItemId,
  bool fixedEffects = false,
}) =>
    DialogueChoice(
      choiceId: id,
      labelEn: 'Choice $id',
      labelZh: '选项 $id',
      resultTextEn: 'Success $id',
      resultTextZh: '成功 $id',
      riskNearTextEn: riskStat != null ? 'Near $id' : null,
      riskNearTextZh: riskStat != null ? '险过 $id' : null,
      riskMissTextEn: riskStat != null ? 'Miss $id' : null,
      riskMissTextZh: riskStat != null ? '失败 $id' : null,
      statDeltas: statDeltas,
      riskMissDeltas: riskMissDeltas,
      requiredStats: requiredStats,
      moneyDelta: moneyDelta,
      energyRecovery: energyRecovery,
      contactDelta: contactDelta,
      requiredContactId: requiredContactId,
      riskStat: riskStat,
      riskBaseChance: riskBaseChance,
      riskSupportNodeId: riskSupportNodeId,
      grantItemId: grantItemId,
      fixedEffects: fixedEffects,
    );

DialogueScene _scene({
  required String id,
  String? contactId,
  required List<DialogueChoice> choices,
}) =>
    DialogueScene(
      sceneId: id,
      contactId: contactId,
      speakerNameEn: 'Speaker',
      speakerNameZh: '角色',
      expressionTag: 'quiet',
      linesEn: const ['Line'],
      linesZh: const ['台词'],
      choices: choices,
    );

void main() {
  group('CampusTerms constants', () {
    test('exposes all required UI term constants', () {
      expect(CampusTerms.cost, 'Cost');
      expect(CampusTerms.success, 'Success');
      expect(CampusTerms.closeCall, 'Close call');
      expect(CampusTerms.missed, 'Missed');
      expect(CampusTerms.completed, 'Completed');
      expect(CampusTerms.collected, 'Collected');
      expect(CampusTerms.academic, 'Academic');
      expect(CampusTerms.skill, 'Skill');
      expect(CampusTerms.affinity, 'Affinity');
    });
  });

  group('Social network & affinity attribution', () {
    test('excludes pseudo-key crush and solo actions, fails fast on unknown peer', () {
      final run = CampusRun.fresh(7);
      run.socialNetwork['crush'] = CampusNetworkNode();
      expect(campusTracksContactAffinity(run, 'crush'), isFalse);
      expect(campusTracksContactAffinity(run, 'crush_1'), isTrue);
      expect(campusTracksContactAffinity(run, 'roommate'), isTrue);

      for (final soloAction in const [
        'baySunset',
        'noodlePickup',
        'officeMap',
        'gcc',
        'lab',
        'offlineDemo',
        'photoCrit',
        'fair',
        'expo',
      ]) {
        expect(campusNetworkNodeForAction(soloAction), isNull,
            reason: '$soloAction should not implicitly map to a network node');
        expect(campusNetworkContactForAction(run, soloAction), isNull,
            reason: '$soloAction should not implicitly fallback to a contact');
      }

      expect(
        () => campusRelationshipContactId(run, 'peer:does_not_exist'),
        throwsStateError,
      );
    });

    test('recordCampusNetworkInteraction routes crush slot by resolved nodeId', () {
      final run = CampusRun.fresh(11);
      final node = recordCampusNetworkInteraction(
        run,
        'peerInvite',
        contactId: 'crush_2',
      );
      expect(node, isNotNull);
      expect(run.crushIds, contains('crush_2'));
      expect(run.socialNetwork['crush_2']?.familiarityPoints, greaterThan(0));
      expect(run.socialNetwork.containsKey('crush'), isFalse);
    });

    test('weekly class skip label, ask requiredContactId, and skipSocial referral', () {
      final run = CampusRun.fresh(13);
      run.enrolledCourseIds = List.of(CampusWeeklyClassEngine.majorCourses(run));
      expect(WeeklyClassBuff.skip.label(run), ('No energy cost', '不耗精力'));

      final session = CampusWeeklyClassEngine.buildSession(run);
      final askChoice = session.dialogue.choices
          .firstWhere((c) => c.choiceId == WeeklyClassBuff.ask.choiceId);
      expect(askChoice.requiredContactId, 'professor:${session.professor.$2}');

      // Raise mentor_club to just below referral trigger level, then settle skipSocial.
      final targetPoints = CampusNetworkBalance.levelThresholds[
              CampusNetworkBalance.referralTriggerLevel] -
          1;
      run.socialNetwork['mentor_club'] = CampusNetworkNode(
        familiarityPoints: targetPoints,
      );
      final settled =
          CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.skipSocial);
      expect(settled, isNotNull);
      expect(
        run.socialNetwork['mentor_club']!.level,
        greaterThanOrEqualTo(CampusNetworkBalance.referralTriggerLevel),
      );
      expect(
        run.roguelikeCounters['networkReferralDueWeek:mentor_club'],
        run.totalWeekPlayed + 1,
      );
    });
  });

  group('Dialogue settlement & clamping invariants', () {
    test('regular: scene does not add network affinity on outing_leave or riskMissed', () {
      final run = CampusRun.fresh(17);
      final leaveChoice = _choice(id: 'outing_leave:dateMeet');
      final leaveScene = _scene(
        id: 'regular:dateMeet',
        contactId: 'crush_1',
        choices: [leaveChoice],
      );
      final leavePreview = CampusStatPreviewEngine.previewChoice(
        run,
        leaveScene,
        leaveChoice,
        actionId: 'social',
        sceneSource: 'dateMeet',
        actorContactId: 'crush_1',
      );
      expect(leavePreview.guaranteed['affinity'], isNull);
      expect(leavePreview.onSuccess['affinity'], isNull);
      expect(leavePreview.guaranteedAffinity, isEmpty);
      expect(leavePreview.onSuccessAffinity, isEmpty);

      applyDialogueChoice(run, leaveScene, leaveChoice, targetContactId: 'crush_1');
      expect(run.socialNetwork['crush_1'], isNull);

      final riskyDateChoice = _choice(
        id: 'date_ask:a',
        contactDelta: 3,
        riskStat: 'social',
        riskBaseChance: 0.5,
      );
      final dateScene = _scene(
        id: 'regular:dateMeet',
        contactId: 'crush_1',
        choices: [riskyDateChoice],
      );
      applyDialogueChoice(
        run,
        dateScene,
        riskyDateChoice,
        targetContactId: 'crush_1',
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.miss,
          successChance: 0.5,
          feedbackZh: '被拒',
          feedbackEn: 'Declined',
        ),
      );
      expect(run.socialNetwork['crush_1'], isNull);
    });

    test('negative statDeltas clamp at 0 and still apply with riskMissDeltas', () {
      final run = CampusRun.fresh(19)
        ..academic = 2
        ..tech = 1
        ..social = 1
        ..energy = 5;
      final choice = _choice(
        id: 'risky_cost:a',
        statDeltas: const {'academic': -5, 'tech': 6},
        riskMissDeltas: const {'social': -4, 'energy': -10},
        riskStat: 'academic',
        riskBaseChance: 0.5,
      );
      final scene = _scene(id: 'custom:clamp_test', choices: [choice]);

      final preview = CampusStatPreviewEngine.previewChoice(run, scene, choice);
      expect(preview.guaranteed['academic'], -5);
      expect(preview.onMiss['social'], -1);

      applyDialogueChoice(
        run,
        scene,
        choice,
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.miss,
          successChance: 0.5,
          feedbackZh: '失败',
          feedbackEn: 'Miss',
        ),
      );
      expect(run.academic, 0);
      expect(run.tech, 1);
      expect(run.social, 0);
      expect(run.energy, 0);
    });

    test('applyDialogueChoice returns exact choiceRecovery even on nearMiss', () {
      final run = CampusRun.fresh(23)..energy = 50;
      final choice = _choice(
        id: 'near_miss_rec:a',
        energyRecovery: 12,
        riskStat: 'academic',
        riskBaseChance: 0.5,
      );
      final scene = _scene(id: 'custom:recovery_test', choices: [choice]);
      final recovered = applyDialogueChoice(
        run,
        scene,
        choice,
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.nearMiss,
          successChance: 0.5,
          feedbackZh: '险过',
          feedbackEn: 'Close call',
        ),
      );
      expect(recovered, 12);
    });
  });

  group('Approved settlement & coordinator invariants', () {
    test('approved option settles affinity once via unified path, clamps negative stats on miss, and fails fast on unsupported fields', () {
      final event = approvedCampusEvents.first;
      final sceneKey = event.sceneKeys.first;
      final run = CampusRun.fresh(29)..academic = 3;

      final choice = _choice(
        id: '${event.id}:test_opt',
        statDeltas: const {'academic': -10, 'social': 4},
        contactDelta: 3,
        requiredContactId: 'roommate',
      );
      final scene = _scene(
        id: event.id,
        contactId: 'study_partner',
        choices: [choice],
      );

      // Fail-fast on unsupported energyRecovery / grantItemId / statDeltas['money'].
      expect(
        () => settleApprovedCampusOption(
          run,
          event,
          'life',
          sceneKey,
          _choice(id: '${event.id}:bad_rec', energyRecovery: 5),
          earnedRewards: true,
          energyCap: 100,
        ),
        throwsStateError,
      );
      expect(
        () => settleApprovedCampusOption(
          run,
          event,
          'life',
          sceneKey,
          _choice(id: '${event.id}:bad_item', grantItemId: 'pocket_mint_tin'),
          earnedRewards: true,
          energyCap: 100,
        ),
        throwsStateError,
      );
      expect(
        () => settleApprovedCampusOption(
          run,
          event,
          'life',
          sceneKey,
          _choice(id: '${event.id}:bad_money', statDeltas: const {'money': 10}),
          earnedRewards: true,
          energyCap: 100,
        ),
        throwsStateError,
      );

      // Negative statDeltas still apply when earnedRewards is false (clamped at 0).
      final missRun = CampusRun.fresh(29)..academic = 3;
      settleApprovedCampusOption(
        missRun,
        event,
        'life',
        sceneKey,
        choice,
        earnedRewards: false,
        energyCap: 100,
      );
      expect(missRun.academic, 0);
      expect(missRun.social, CampusRun.fresh(29).social);
      expect(missRun.socialNetwork['roommate'], isNull);

      // Unified coordinator path applies affinity once to roommate and does not leak to opening contact episodeAffinity.
      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'life',
          scene: scene,
          choice: choice,
          sceneSource: sceneKey,
          contact: const CampusEncounterContact(
            id: 'study_partner',
            bond: CampusBond.friendship,
            name: ('Study Partner', '自习搭档'),
          ),
          rng: const _FixedRandom(0.99),
        ),
      );
      expect(prepared, isNotNull);
      expect(prepared!.draft.socialNetwork['roommate']?.familiarityPoints, 3);
      expect(prepared.affinityByContact, {'roommate': 3});
      expect(prepared.episode?.affinity, 0);
    });

    test('CampusActionReceipt exposes giftContactId for third-party gift recipient', () {
      final run = CampusRun.fresh(31)..energy = 100;
      final choice = _choice(
        id: 'third_party_gift:a',
        contactDelta: 2,
        requiredContactId: 'roommate',
        grantItemId: 'pocket_mint_tin',
      );
      final scene = _scene(
        id: 'custom:gift_scene',
        contactId: 'study_partner',
        choices: [choice],
      );
      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'social',
          scene: scene,
          choice: choice,
          sceneSource: 'peerMeal',
          contact: const CampusEncounterContact(
            id: 'study_partner',
            bond: CampusBond.friendship,
            name: ('Study Partner', '自习搭档'),
          ),
          rng: const _FixedRandom(0.99),
        ),
      )!;
      final settled = CampusRun.fromJson(prepared.draft.toJson());
      final adv = performCampusAction(
        settled,
        'social',
        rng: const _FixedRandom(0.99),
        settlement: prepared.settlement,
      );
      final receipt = CampusActionCoordinator.summarizeSettlement(
        prepared,
        settled,
        actionEnergyCost: adv.metrics.actionEnergyCost,
        actionGain: adv.metrics.actionGain,
      );
      expect(receipt.giftItemId, 'pocket_mint_tin');
      expect(receipt.giftContactId, 'roommate');
    });
  });

  group('Preview, multi-crush, cross-week energy, and baseline consistency', () {
    test('CampusChoicePreview separates multi-contact affinity and nulls affinityContactId', () {
      final run = CampusRun.fresh(37);
      final choice = _choice(
        id: 'third_party:a',
        contactDelta: 2,
        requiredContactId: 'mentor_club',
      );
      final scene = _scene(
        id: 'regular:dormCoop',
        contactId: 'roommate',
        choices: [choice],
      );
      final preview = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actorContactId: 'roommate',
      );
      expect(preview.guaranteedAffinity, {
        'roommate': campusNetworkInteractionPoints('roommate'),
        'mentor_club': 2,
      });
      expect(preview.affinityContactId, isNull);
    });

    test('multi-crush stat requirements and risk support resolve against sceneActorContactId', () {
      final run = CampusRun.fresh(41);
      run.markCrush('crush_1');
      run.markCrush('crush_2');
      final supportPoints = CampusNetworkBalance
          .levelThresholds[CampusBalanceConfig.riskSupportMinLevel];
      run.socialNetwork['crush_1'] = CampusNetworkNode(familiarityPoints: 1);
      run.socialNetwork['crush_2'] =
          CampusNetworkNode(familiarityPoints: supportPoints);

      final choice = _choice(
        id: 'crush_check:a',
        requiredStats: const {'affinity': 10},
        requiredContactId: 'crush',
        riskStat: 'social',
        riskBaseChance: 0.5,
        riskSupportNodeId: 'crush',
      );

      expect(choiceMeetsStatRequirements(run, choice), isFalse);
      expect(
        choiceMeetsStatRequirements(run, choice, sceneActorContactId: 'crush_2'),
        isTrue,
      );
      final checks = choiceStatChecks(
        run,
        choice,
        sceneActorContactId: 'crush_2',
      );
      expect(checks.single.current, supportPoints);
      expect(checks.single.met, isTrue);

      final chanceDefault = dialogueRiskSuccessChance(run, choice);
      final chanceCrush2 = dialogueRiskSuccessChance(
        run,
        choice,
        sceneActorContactId: 'crush_2',
      );
      expect(chanceCrush2, greaterThan(chanceDefault));
    });

    test('statDeltas containing money fails fast', () {
      final run = CampusRun.fresh(43);
      final badChoice = _choice(
        id: 'bad_money_stat:a',
        statDeltas: const {'money': 20},
      );
      final scene = _scene(id: 'custom:bad_money', choices: [badChoice]);
      expect(
        () => CampusStatPreviewEngine.previewChoice(run, scene, badChoice),
        throwsStateError,
      );
      expect(
        () => applyDialogueChoice(run, scene, badChoice),
        throwsStateError,
      );
    });

    test('cross-week rest and exhausting action split actionChanges vs weekChanges energy accurately', () {
      final run = CampusRun.fresh(47)..energy = 40;
      final restChoice = _choice(id: 'rest:a');
      final restScene = _scene(id: 'custom:rest', choices: [restChoice]);
      final preparedRest = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'rest',
          scene: restScene,
          choice: restChoice,
          sceneSource: 'rest',
          rng: const _FixedRandom(0.99),
        ),
      )!;
      final settledRest = CampusRun.fromJson(preparedRest.draft.toJson());
      final advRest = performCampusAction(
        settledRest,
        'rest',
        rng: const _FixedRandom(0.99),
        settlement: preparedRest.settlement,
      );
      final receiptRest = CampusActionCoordinator.summarizeSettlement(
        preparedRest,
        settledRest,
        actionEnergyCost: advRest.metrics.actionEnergyCost,
        actionGain: advRest.metrics.actionGain,
      );
      final expectedRestRecovery =
          settledRest.roguelikeCounters['lastWeekEnergyRecoveryDelta']!;
      expect(receiptRest.weekChanges['energy'], expectedRestRecovery);
      expect(receiptRest.actionChanges['energy'], isNull);

      // Exhausting action: choice drops energy to 5, action cost drains remaining 5 to 0, week restores energy.
      final exhaustRun = CampusRun.fresh(53)..energy = 25;
      final actionCost = CampusActionRules.actionEnergyCost(exhaustRun, 'class');
      exhaustRun.energy = actionCost;
      final drainChoice = _choice(
        id: 'drain:a',
        statDeltas: const {'energy': -5},
      );
      final drainScene = _scene(id: 'custom:drain', choices: [drainChoice]);
      final preparedDrain = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: exhaustRun,
          actionId: 'class',
          scene: drainScene,
          choice: drainChoice,
          sceneSource: 'gcc',
          rng: const _FixedRandom(0.99),
        ),
      )!;
      final settledDrain = CampusRun.fromJson(preparedDrain.draft.toJson());
      final advDrain = performCampusAction(
        settledDrain,
        'class',
        rng: const _FixedRandom(0.99),
        settlement: preparedDrain.settlement,
      );
      expect(advDrain.weekSettled, isTrue);
      final receiptDrain = CampusActionCoordinator.summarizeSettlement(
        preparedDrain,
        settledDrain,
        actionEnergyCost: advDrain.metrics.actionEnergyCost,
        actionGain: advDrain.metrics.actionGain,
      );
      final weekRecovery =
          settledDrain.roguelikeCounters['lastWeekEnergyRecoveryDelta']!;
      expect(receiptDrain.weekChanges['energy'], weekRecovery);
      expect(receiptDrain.actionChanges['energy'], -(actionCost - 5));
    });

    test('CampusActionSettlement locks pre-choice stats so preview matches settlement across thresholds', () {
      final run = CampusRun.fresh(59)
        ..energy = 100
        ..academic = 59;
      final choice = _choice(
        id: 'threshold_cross:a',
        statDeltas: const {'academic': 10},
        fixedEffects: true,
      );
      final scene = _scene(id: 'custom:threshold', choices: [choice]);
      final preview = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actionId: 'class',
        sceneSource: 'gcc',
        includeBaseAction: true,
      );
      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run,
          actionId: 'class',
          scene: scene,
          choice: choice,
          sceneSource: 'gcc',
          rng: const _FixedRandom(0.99),
        ),
      )!;
      final settled = CampusRun.fromJson(prepared.draft.toJson());
      performCampusAction(
        settled,
        'class',
        rng: const _FixedRandom(0.99),
        settlement: prepared.settlement,
      );
      expect(settled.academic - run.academic, preview.guaranteed['academic']);
    });
  });
}
