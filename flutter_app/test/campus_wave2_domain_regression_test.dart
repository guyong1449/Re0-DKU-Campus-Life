import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_week_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_meta_handler.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_task_board_handler.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:flutter_test/flutter_test.dart';

DialogueScene _stubScene({
  required String sceneId,
  required List<DialogueChoice> choices,
}) =>
    DialogueScene(
      sceneId: sceneId,
      speakerNameZh: '同学',
      speakerNameEn: 'Peer',
      expressionTag: 'neutral',
      linesEn: const ['Line'],
      linesZh: const ['台词'],
      choices: choices,
    );

void main() {
  group('Wave-2 Domain Regression Tests', () {
    test('[High 1] drainsEnergy triggers at exact 0 remaining energy', () {
      final run = CampusRun.fresh(42)..energy = 2;
      final choice = DialogueChoice(
        choiceId: 'drain_two',
        labelEn: 'Push hard',
        labelZh: '硬扛一下',
        resultTextEn: 'Done.',
        resultTextZh: '做完了。',
        statDeltas: const {'energy': -2, 'academic': 3},
      );
      final scene = _stubScene(sceneId: 'test_drain', choices: [choice]);

      final exactZero = CampusStatPreviewEngine.previewChoice(run, scene, choice);
      expect(exactZero.guaranteed['energy'], -2);
      expect(exactZero.drainsEnergy, isTrue);

      run.energy = 3;
      final oneLeft = CampusStatPreviewEngine.previewChoice(run, scene, choice);
      expect(oneLeft.guaranteed['energy'], -2);
      expect(oneLeft.drainsEnergy, isFalse);
    });

    test('[High 2] previewChoice merges IF route stage rewards with stage guards', () {
      final route = campusIfRoutesById['wrath']!;
      final run = CampusRun.fresh(7);

      DialogueChoice ifChoice(String prefix) => DialogueChoice(
            choiceId: '$prefix:${route.id}',
            labelEn: 'IF choice',
            labelZh: 'IF 选项',
            resultTextEn: 'Result',
            resultTextZh: '结果',
          );

      // Stage 0 -> stage 1 hook reward is included
      final hookChoice = ifChoice('if_stage1_hook');
      final hookScene = _stubScene(sceneId: 'if_hook', choices: [hookChoice]);
      final stage1Preview =
          CampusStatPreviewEngine.previewChoice(run, hookScene, hookChoice);
      for (final entry in route.stageRewards[1]!.entries) {
        if (entry.value != 0) {
          expect(stage1Preview.guaranteed[entry.key], entry.value);
        }
      }

      // Already at stage 1 -> stage 1 hook reward is guarded off, stage 2 follow applies
      run.ifProgress[route.id] = IfRouteProgress(stage: 1);
      final guardedStage1 =
          CampusStatPreviewEngine.previewChoice(run, hookScene, hookChoice);
      expect(guardedStage1.guaranteed, isEmpty);

      final followChoice = ifChoice('if_stage2_follow');
      final followScene =
          _stubScene(sceneId: 'if_follow', choices: [followChoice]);
      final stage2Preview =
          CampusStatPreviewEngine.previewChoice(run, followScene, followChoice);
      for (final entry in route.stageRewards[2]!.entries) {
        if (entry.value != 0) {
          expect(stage2Preview.guaranteed[entry.key], entry.value);
        }
      }

      // Stage 2 -> stage 3 enter & decline rewards apply; once declined at stage 3, guarded off
      run.ifProgress[route.id] = IfRouteProgress(stage: 2);
      final enterChoice = ifChoice('if_stage3_enter');
      final enterScene =
          _stubScene(sceneId: 'if_enter', choices: [enterChoice]);
      final stage3Preview =
          CampusStatPreviewEngine.previewChoice(run, enterScene, enterChoice);
      for (final entry in route.stageRewards[3]!.entries) {
        if (entry.value != 0) {
          expect(stage3Preview.guaranteed[entry.key], entry.value);
        }
      }

      run.ifProgress[route.id] =
          IfRouteProgress(stage: 3, declinedStage3: true);
      final declineChoice = ifChoice('if_stage3_decline');
      final declineScene =
          _stubScene(sceneId: 'if_decline', choices: [declineChoice]);
      final guardedDecline =
          CampusStatPreviewEngine.previewChoice(run, declineScene, declineChoice);
      expect(guardedDecline.guaranteed, isEmpty);
    });

    test('[High 3] previewChoice simulates energy in settlement order and preserves overcap', () {
      // Starting at cap: choice spends 20 energy then recovers 20 back to cap,
      // then base action 'class' spends actionCost. Net guaranteed energy = -actionCost.
      final run = CampusRun.fresh(11);
      final cap = CampusActionRules.energyMaxForRun(run);
      final classCost = CampusActionRules.actionEnergyCost(run, 'class');
      run.energy = cap;
      final choice = DialogueChoice(
        choiceId: 'order_check',
        labelEn: 'Paced study',
        labelZh: '稳步自习',
        resultTextEn: 'Balanced.',
        resultTextZh: '节奏正好。',
        statDeltas: const {'energy': -20},
        energyRecovery: 20,
      );
      final scene = _stubScene(sceneId: 'test_order', choices: [choice]);
      final preview = CampusStatPreviewEngine.previewChoice(
        run,
        scene,
        choice,
        actionId: 'class',
        includeBaseAction: true,
      );
      expect(preview.guaranteed['energy'], -classCost);

      // Overcap energy preservation: if run.energy > cap, a positive
      // energyRecovery must not clamp energy downward to cap.
      final overcapRun = CampusRun.fresh(11)..energy = cap + 10;
      final recoverOnly = DialogueChoice(
        choiceId: 'overcap_check',
        labelEn: 'Quick stretch',
        labelZh: '伸个懒腰',
        resultTextEn: 'Refreshed.',
        resultTextZh: '舒展了一下。',
        energyRecovery: 20,
      );
      final overcapScene =
          _stubScene(sceneId: 'test_overcap', choices: [recoverOnly]);
      final overcapPreview = CampusStatPreviewEngine.previewChoice(
        overcapRun,
        overcapScene,
        recoverOnly,
      );
      expect(overcapPreview.guaranteed['energy'], isNull);
    });

    test('[High 4] extendSprintToFullCampaign clears stale recap counters and opens Week 8 course selection', () {
      final run = CampusRun.fresh(99, campaignWeeks: 7)
        ..totalWeekPlayed = 7
        ..sessionIndex = 2
        ..weekInSession = 3
        ..phase = CampusPhase.finale;
      run.roguelikeCounters
        ..['campaignComplete'] = 1
        ..['weekendShopPromptPending'] = 1
        ..['weekRecapSeen'] = 1
        ..['lastSettledWeek'] = 7
        ..['lastWeekPostSettlementFlowCombo'] = 0
        ..['lastWeekFlowComboDelta'] = -3
        ..['lastWeekAcademicDelta'] = 12;

      CampusRoguelikeEngine.extendSprintToFullCampaign(run);

      expect(run.campaignWeeks, CampusBalanceConfig.fullCampaignWeeks);
      expect(run.totalWeekPlayed, 8);
      expect(run.weekInSession, 4);
      expect(run.roguelikeCounters.containsKey('weekendShopPromptPending'), isFalse);
      expect(run.roguelikeCounters.containsKey('weekRecapSeen'), isFalse);
      expect(run.roguelikeCounters.containsKey('lastSettledWeek'), isFalse);
      expect(
        run.roguelikeCounters.keys.where((k) => k.startsWith('lastWeek')),
        isEmpty,
      );
      expect(run.counters.courseSelectionRequired, isTrue);
      expect(run.courseSelectionOpen, isTrue);
    });

    test('[Medium 5 & 6] settle records lastSettledWeek, zeroes final-week combo snapshot, and resets weekRecapSeen', () {
      final run = CampusRun.fresh(123, campaignWeeks: 7)
        ..totalWeekPlayed = 6
        ..weekInSession = 2
        ..flowCombo = 3;
      run.roguelikeCounters['weekRecapSeen'] = 1;

      CampusWeekSettlement.settle(run, exhausted: false);
      expect(run.roguelikeCounters['lastSettledWeek'], 6);
      expect(run.roguelikeCounters.containsKey('weekRecapSeen'), isFalse);

      CampusMetaHandler.acknowledge(run, CampusAcknowledgement.weekendShop);
      expect(run.roguelikeCounters['weekRecapSeen'], 1);

      // Now settle final Week 7 with active flowCombo = 4
      run.flowCombo = 4;
      CampusWeekSettlement.settle(run, exhausted: false);
      expect(run.roguelikeCounters['lastSettledWeek'], 7);
      expect(run.flowCombo, 0);
      expect(run.roguelikeCounters['lastWeekPostSettlementFlowCombo'], 0);
      expect(run.roguelikeCounters['lastWeekFlowComboDelta'], -4);
      expect(run.roguelikeCounters.containsKey('weekRecapSeen'), isFalse);
    });

    test('[Medium 7] legacy-save codec sanitizes invalid traitId, seasonPlan, and task cards', () {
      final run = CampusRun.fresh(55);
      final json = run.toJson();
      json['traitId'] = 'retired_trait_v1';
      json['currentSeasonPlan'] = 'retired_plan_v1';
      json['taskBoard'] = [
        {
          'id': 1,
          'templateId': 'nonexistent_template_id',
          'actionId': 'class',
          'rarity': CampusItemRarity.common.name,
          'offeredWeek': 1,
          'requiresUnlock': false,
          'unlocked': true,
        },
        {
          'id': 2,
          'templateId': campusTaskTemplates.keys.first,
          'actionId': 'class',
          'rarity': CampusItemRarity.common.name,
          'offeredWeek': 1,
          'requiresUnlock': false,
          'unlocked': true,
        },
      ];
      json['lockedTaskCard'] = {
        'id': 3,
        'templateId': 'nonexistent_locked_template',
        'actionId': 'class',
        'rarity': CampusItemRarity.rare.name,
        'offeredWeek': 1,
        'requiresUnlock': true,
        'unlocked': false,
      };

      final restored = CampusRun.fromJson(json);
      expect(restored.traitId, 'perfect_gpa');
      expect(restored.currentSeasonPlan, isNull);
      expect(restored.taskBoard.length, 1);
      expect(restored.taskBoard.first.id, 2);
      expect(restored.lockedTaskCard, isNull);

      expect(
        () => CampusTaskBoardEngine.templateFor(
          const CampusTaskCard(
            id: 99,
            templateId: 'unknown_runtime_template',
            actionId: 'class',
            rarity: CampusItemRarity.common,
            offeredWeek: 1,
          ),
        ),
        throwsStateError,
      );
    });

    test('[Medium 9] majorCatalog lookups fail fast on unknown IDs', () {
      expect(() => majorPack('unknown_major_xyz'), throwsStateError);
      expect(() => majorDivision('unknown_major_xyz'), throwsStateError);
      expect(() => courseTitleZh('UNKNOWN_999'), throwsStateError);
      expect(() => courseCredits('UNKNOWN_999'), throwsStateError);
      expect(() => courseWorkload('UNKNOWN_999'), throwsStateError);
      expect(() => courseCode('UNKNOWN_999'), throwsStateError);
    });

    test('[Low 10, 13, 14] centralized constants, skip-class clamp, and season plan handler', () {
      expect(CampusIfRouteBalance.maxStage, 3);
      expect(CampusEndingBalance.crushMaxLevel, 3);

      // Skip-class academic penalty clamps at 0 when run.academic < 2
      final lowAcadRun = CampusRun.fresh(77)..academic = 1;
      final skipChoice = DialogueChoice(
        choiceId: 'weekly_class:skip',
        labelEn: 'Skip',
        labelZh: '翘课',
        resultTextEn: 'Skipped.',
        resultTextZh: '翘掉了。',
        statDeltas: const {'academic': -2},
      );
      final skipScene =
          _stubScene(sceneId: 'weekly_class:TEST', choices: [skipChoice]);
      final skipPreview = CampusStatPreviewEngine.previewChoice(
        lowAcadRun,
        skipScene,
        skipChoice,
        weeklyClassBuff: WeeklyClassBuff.skip,
      );
      expect(skipPreview.guaranteed['academic'], -1);

      // Season plan handler uses campusSeasonPlanConfigs directly
      final planRun = CampusRun.fresh(88);
      for (final planId in campusSeasonPlanConfigs.keys) {
        CampusTaskBoardHandler.apply(planRun, SelectSeasonPlanCommand(planId));
        expect(planRun.currentSeasonPlan, planId);
      }
      expect(
        () => CampusTaskBoardHandler.apply(
          planRun,
          const SelectSeasonPlanCommand('invalid_plan_id'),
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
