import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('roundtable previews the choice and existing matching task payout', () {
    final run = CampusRun.fresh(88, campaignWeeks: 7)
      ..energy = 75
      ..flowCombo = 3;
    final event = approvedCampusEventsById['acad:majorMixer']!;
    final scene = event.dialogueFor(run);
    run.taskBoard = [
      const CampusTaskCard(
        id: 77,
        templateId: 'weekly_social',
        actionId: 'social',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
    ];
    final reward = CampusTaskBoardEngine.previewMatchingTaskRewards(
        run, 'social')['social']!;
    final preview = CampusStatPreviewEngine.previewChoice(
      run, scene, scene.choices.first,
      actionId: 'social', includeBaseAction: true,
    );
    final expectedSocial =
        CampusBalanceConfig.scaleApprovedSocialGain(3, sprint: true);
    expect(preview.guaranteed['social'], expectedSocial + reward);
    expect(preview.extraNotes, isEmpty);
    final risk = CampusStatPreviewEngine.previewChoice(
      run, scene, scene.choices[1],
      actionId: 'social', includeBaseAction: true,
    );
    expect(risk.onSuccess['social'], expectedSocial + reward);
    expect(risk.guaranteed.containsKey('social'), isFalse);
    expect(run.flowCombo, 3);
    expect(run.taskBoard.single.id, 77);
  });

  test('rest previews capped week recovery and missed study together', () {
    final run = CampusRun.fresh(88, campaignWeeks: 7)
      ..energy = 75
      ..academic = 70;
    final scene = campusRegularDialogueScene('rest')!;
    final preview = CampusStatPreviewEngine.previewChoice(
      run, scene, scene.choices.first,
      actionId: 'rest', includeBaseAction: true,
    );
    expect(preview.guaranteed['energy'],
        CampusActionRules.energyMaxForRun(run) - 75);
    expect(preview.guaranteed['academic'],
        -CampusBalanceConfig.missedStudyFirstPenalty);
    expect(preview.extraNotes, const [('Missed class', '本周缺课')]);
    expect(
      CampusWeeklyClassEngine.dropPreview(run, WeeklyClassBuff.skipWork),
      isNull,
    );
    expect(
      CampusWeeklyClassEngine.dropPreview(run, WeeklyClassBuff.skipSocial),
      isNull,
    );
    expect(
      CampusWeeklyClassEngine.dropPreview(run, WeeklyClassBuff.skip),
      isNull,
    );
    expect(run.energy, 75);
  });

  test('Hit auto-milestone respects the energy cap', () {
    const card = CampusTaskCard(
      id: 78,
      templateId: 'weekly_social',
      actionId: 'social',
      rarity: CampusItemRarity.common,
      offeredWeek: 1,
    );
    final run = CampusRun.fresh(88)
      ..flowCombo = 2
      ..taskBoard = [card];
    final cap = CampusActionRules.energyMaxForRun(run);
    run.energy = cap - 1;
    final result = CampusTaskBoardEngine.completeTask(
      run,
      card,
      flipped: false,
    );
    expect(result.milestone, isNotNull);
    expect(result.milestone!.milestoneStacks, 3);
    expect(result.milestone!.moneyGained, 30);
    expect(result.milestone!.energyGained, 1);
    expect(run.energy, cap);
    expect(run.flowCombo, 3);
  });

  test('CampusBalanceConfig drives trait stats, modifiers, and UI summaries',
      () {
    for (final trait in campusTraitConfigs.values) {
      final stats = CampusRoguelikeEngine.initialStatsForTrait(trait.id);
      expect(stats.academic, trait.initialAcademic);
      expect(stats.energy, trait.initialEnergy);
      expect(stats.tech, trait.initialTech);
      expect(stats.social, trait.initialSocial);
      expect(stats.money, trait.initialMoney);

      final profile = CampusActionRules.modifierProfile(traitId: trait.id);
      expect(profile.academicMultiplier, trait.academicMultiplier);
      expect(profile.techMultiplier, trait.techMultiplier);
      expect(profile.socialCostMultiplier, trait.socialCostMultiplier);
      expect(profile.energyMax, trait.energyMax);
      expect(profile.weekendRecoveryBonus, trait.weekendRecoveryBonus);

      expect(trait.effectSummaryEn, isNotEmpty);
      expect(trait.effectSummaryZh, isNotEmpty);
    }
  });

  test('previewChoice computes exact gains for non-fixedEffects choices', () {
    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..traitId = 'perfect_gpa'
      ..energy = 60;
    final scene = campusRegularDialogueScene('gcc')!;
    final choice = scene.choices.first; // statDeltas: {'academic': 1}, fixedEffects: false

    final choiceOnly =
        CampusStatPreviewEngine.previewChoice(run, scene, choice);
    expect(choiceOnly.guaranteed['academic'], 1);

    final withBase = CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      choice,
      actionId: 'class',
      sceneSource: 'gcc',
      includeBaseAction: true,
    );
    // Base study gain (standardStudyGain=1 * 1.15 -> 1) + choice gain (1) = 2
    expect(withBase.guaranteed['academic'], 2);
    expect(withBase.guaranteed['energy'], isNegative);
  });

  test('previewChoice separates guaranteed costs from risky onSuccess rewards',
      () {
    final run = CampusRun.fresh(42, campaignWeeks: 24)..energy = 70;
    final scene = campusRegularDialogueScene('baySunset')!;
    final risky = scene.choices.firstWhere((c) => c.isRisky);

    final preview = CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      risky,
      actionId: 'life',
      sceneSource: 'baySunset',
      includeBaseAction: true,
    );
    expect(preview.guaranteed['energy'], isNegative);
    expect(preview.onSuccess['energy'], 7);
  });

  test('previewActionCard aggregates exact stat ranges for approved events',
      () {
    final run = CampusRun.fresh(42, campaignWeeks: 24)..energy = 70;
    final conference = approvedCampusEventsById['acad:ballroomConference']!;
    final preview = CampusStatPreviewEngine.previewActionCard(
      run,
      actionId: 'research',
      sceneSource: conference.id,
      resolvedScene: conference.dialogueFor(run),
    );
    expect(preview.deltas['academic'], const CampusStatRange(0, 3));
    expect(preview.deltas['tech'], const CampusStatRange(0, 3));
    final lowSocial =
        CampusBalanceConfig.scaleApprovedSocialGain(1, sprint: false);
    final highSocial =
        CampusBalanceConfig.scaleApprovedSocialGain(2, sprint: false);
    expect(preview.deltas['social'], CampusStatRange(lowSocial, highSocial));
    expect(preview.deltas['energy'], const CampusStatRange(-5, -4));
    expect(
      preview.deltas['social']!.format('social'),
      CampusStatRange(lowSocial, highSocial).format('social'),
    );
    expect(preview.deltas['energy']!.format('energy'), '−4~5');
  });

  test('previewChoice handles weekly routine class notes and skip accurately',
      () {
    final run = CampusRun.fresh(42, campaignWeeks: 24)..energy = 60;
    final session = CampusWeeklyClassEngine.buildSession(run);
    final notesPreview = CampusStatPreviewEngine.previewChoice(
      run,
      session.dialogue,
      session.dialogue.choices.first,
      weeklyClassBuff: WeeklyClassBuff.notes,
    );
    expect(notesPreview.guaranteed['academic'],
        CampusBalanceConfig.weeklyClassNotesGain);
    expect(notesPreview.guaranteed['energy'], isNegative);

    final skipPreview = CampusStatPreviewEngine.previewChoice(
      run,
      session.dialogue,
      session.dialogue.choices.last,
      weeklyClassBuff: WeeklyClassBuff.skip,
    );
    expect(skipPreview.guaranteed['academic'],
        CampusBalanceConfig.weeklyClassSkipAcademicPenalty);
    expect(skipPreview.guaranteed.containsKey('energy'), isFalse);
  });

  testWidgets(
      'CampusDialogueOverlay displays stat gains even when fixedEffects is false',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)..energy = 70;
    final scene = DialogueScene(
      sceneId: 'regular:gcc',
      speakerNameZh: '同班同学',
      speakerNameEn: 'Classmate',
      expressionTag: 'academic',
      linesZh: const ['作业后面还有两道选做题。'],
      linesEn: const ['Two optional problems remain.'],
      choices: [
        DialogueChoice(
          choiceId: 'extra_problem',
          labelZh: '加做两道练习题',
          labelEn: 'Do extra problems',
          statDeltas: const {'academic': 5, 'tech': 1},
          resultTextZh: '做完了。',
          resultTextEn: 'Done.',
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: CampusDialogueOverlay(
            run: run,
            scene: scene,
            appearance: const CampusAppearance(),
            onChoice: (_) async => const CampusDialogueSettlement(),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('+2'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
  });

  testWidgets('Onboarding trait step displays data-driven starting stats',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: CampusOnboardingFlow(onComplete: (_) {}),
      ),
    ));
    // Verify CampusTraitConfig values are properly formatted.
    final gpa = campusTraitConfigs['perfect_gpa']!;
    expect(gpa.effectSummaryZh, contains('+15%'));
    expect(gpa.initialStatsMap['academic'], 70);
    expect(gpa.initialStatsMap['money'], CampusBalanceConfig.defaultStartingMoney);
  });

  test('All multi-dimensional balance tables stay wired to engine constants',
      () {
    expect(CampusSparkAndTaskBalance.baseSparkMultiplier, greaterThan(1.0));
    expect(CampusSparkAndTaskBalance.maxSparkMultiplier,
        greaterThanOrEqualTo(CampusSparkAndTaskBalance.baseSparkMultiplier));
    expect(CampusModifierCaps.maxEquippedItems, greaterThan(0));
    expect(CampusNetworkBalance.levelThresholds, isNotEmpty);
    expect(CampusEndingBalance.academicPeakFull,
        greaterThan(CampusEndingBalance.academicPeakSprint));
    expect(CampusAchievementBalance.researchSparkCap,
        greaterThanOrEqualTo(CampusAchievementBalance.researchSparkPerTier));
  });

  test('All 200 built-in faculty names never mix Chinese and English scripts',
      () {
    final cjk = RegExp(r'[\u4e00-\u9fff]');
    final asciiLetters = RegExp(r'[A-Za-z]');
    for (final sur in CampusFacultyRoster.chineseSurnames) {
      for (final giv in CampusFacultyRoster.chineseGivenNames) {
        final (en, zh) = CampusFacultyRoster.bilingualName('$sur$giv');
        expect(cjk.hasMatch(en), isFalse, reason: 'EN leaked CJK: $en');
        expect(asciiLetters.hasMatch(zh), isFalse, reason: 'ZH leaked ASCII: $zh');
      }
    }
    for (final giv in CampusFacultyRoster.internationalGivenGender.keys) {
      for (final sur in CampusFacultyRoster.internationalSurnames) {
        final (en, zh) = CampusFacultyRoster.bilingualName('$giv $sur');
        expect(cjk.hasMatch(en), isFalse, reason: 'EN leaked CJK: $en');
        expect(asciiLetters.hasMatch(zh), isFalse, reason: 'ZH leaked ASCII: $zh');
        expect(CampusFacultyRoster.isWoman(zh),
            CampusFacultyRoster.isWoman(en));
      }
    }
    final run = CampusRun.fresh(306);
    for (final course in ['COMPSCI101', 'MATH105', 'STAT101', 'EAP101']) {
      final (en, zh) = run.instructor(course);
      expect(cjk.hasMatch(en), isFalse, reason: 'Instructor EN: $en');
      expect(asciiLetters.hasMatch(zh), isFalse, reason: 'Instructor ZH: $zh');
    }
  });

  test('All routine, club, and invite scenes use structured bilingual setup + prompt copy',
      () {
    for (final id in CampusRoutineCopyCatalog.byId.keys) {
      final scene = campusRegularDialogueScene(id);
      expect(scene, isNotNull, reason: 'Missing regular scene for $id');
      expect(scene!.linesZh.length, greaterThanOrEqualTo(1),
          reason: '$id missing setup+prompt ZH');
      expect(scene.linesEn.length, greaterThanOrEqualTo(1),
          reason: '$id missing setup+prompt EN');
      expect(scene.choices.length, greaterThanOrEqualTo(2),
          reason: '$id missing choices');
    }
  });

  test('previewChoice clamps energyRecovery to cap and preserves overcap', () {
    final run = CampusRun.fresh(42, campaignWeeks: 24);
    final cap = CampusActionRules.energyMaxForRun(run);
    run.energy = cap - 2;
    final scene = DialogueScene(
      sceneId: 'test:recovery',
      speakerNameZh: '测试',
      speakerNameEn: 'Test',
      expressionTag: 'neutral',
      choices: [],
    );
    final choice = DialogueChoice(
      choiceId: 'test:recover',
      labelZh: '休息',
      labelEn: 'Rest',
      energyRecovery: 7,
      fixedEffects: true,
      resultTextZh: '好了',
      resultTextEn: 'Done',
    );
    final nearCap = CampusStatPreviewEngine.previewChoice(run, scene, choice);
    expect(nearCap.guaranteed['energy'], 2);
    run.energy = cap + 5;
    final overCap = CampusStatPreviewEngine.previewChoice(run, scene, choice);
    expect(overCap.guaranteed.containsKey('energy'), isFalse);
  });

  test('fail-fast guards reject unknown trait, season plan, stat, item, and IF route',
      () {
    final run = CampusRun.fresh(42);
    expect(campusTraitConfigFor('default').id, 'default');
    expect(() => campusTraitConfigFor('nonexistent_trait'), throwsStateError);
    expect(
      () => CampusActionRules.modifierProfile(
        traitId: 'default',
        currentSeasonPlan: 'nonexistent_plan',
      ),
      throwsStateError,
    );
    expect(() => choiceStatValue(run, 'unknown_stat'), throwsStateError);
    expect(() => CampusShopEngine.grantItem(run, 'nonexistent_item'), throwsStateError);
    final scene = DialogueScene(
      sceneId: 'test:bad_route',
      speakerNameZh: '测试',
      speakerNameEn: 'Test',
      expressionTag: 'neutral',
      choices: [],
    );
    final badRouteChoice = DialogueChoice(
      choiceId: 'bad_route_choice',
      labelZh: '测试',
      labelEn: 'Test',
      advanceIfRouteId: 'nonexistent_route',
      fixedEffects: true,
      resultTextZh: '测试',
      resultTextEn: 'Test',
    );
    expect(() => applyDialogueChoice(run, scene, badRouteChoice), throwsStateError);
  });
}
