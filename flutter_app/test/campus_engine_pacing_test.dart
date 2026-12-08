import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('major catalog and free course selection', () {
    test('contains fifteen complete packs and reuses AMCS courses', () {
      expect(majorPacks.keys, {
        'undecided',
        'amcs',
        'ds',
        'comp_design',
        'mol_bio',
        'materials',
        'env_sci',
        'behavioral',
        'econ_pe',
        'ppe',
        'inst_gov',
        'cultures_soc',
        'media_arts',
        'humanities',
        'global_china',
        'global_health',
      });
      for (final pack in majorPacks.values) {
        if (pack.id != 'undecided') {
          expect(pack.coreCourseIds.length, inInclusiveRange(6, 8));
          expect(pack.electiveCourseIds, isNotEmpty);
        }
        expect(pack.techLabelZh, isNotEmpty);
        expect(pack.techLabelEn, isNotEmpty);
        expect(pack.starterHintZh, isNotEmpty);
        expect(pack.starterHintEn, isNotEmpty);
      }
      expect(amcsPackUsesExistingCatalog, isTrue);
      expect(allMajorCoursesHaveMetadata, isTrue);
      expect(majorDivision('comp_design'), 'natural_applied');
      expect(majorDivision('ppe'), 'social_sciences');
      expect(majorDivision('global_china'), 'arts_humanities');
      expect(courseTitleZh('GCHINA108'), '从帝国到民族国家');
      expect(courseTitleEn('CS101'), isNot('CS101'));
      expect(courseCredits('CS101'), greaterThan(0));
      for (final pack in majorPacks.values) {
        for (final id in {...pack.coreCourseIds, ...pack.electiveCourseIds}) {
          expect(courseCredits(id), 4, reason: '${pack.id}: $id');
        }
      }
      expect(courseCredits('CCORE101'), 4);
      expect(courseCredits('EAP101A'), 2);
      expect(courseCredits('WRIT101'), 2);
      expect(courseCredits('PE101'), 0);
      expect(
        selectableCourseIdsForMajor('amcs'),
        containsAll(['MATH105', 'DS101', 'MEDIART101', 'CCORE101']),
      );
      expect(
        selectableCourseIdsForMajor('undecided'),
        containsAll(['MATH105', 'DS101', 'MEDIART101', 'CCORE101']),
      );
    });

    test('session one swaps MATH 105 and CS 101 instead of adding both', () {
      const invalid = ['MATH105', 'CS101'];
      expect(selectedCourseCredits(invalid), campusRoguelikeCreditLimit(1));
      expect(fitsCampusCourseLoad(invalid, sessionIndex: 1), isFalse);
      expect(isValidCourseSelection('amcs', invalid, sessionIndex: 1), isFalse);

      const before = {'MATH105', 'EAP101A', 'WRIT101'};
      final selected = campusCoursesAfterTap(before, 'CS101', 1);
      expect(selected, {'CS101', 'EAP101A', 'WRIT101'});
      expect(isValidCourseSelection('amcs', selected, sessionIndex: 1), isTrue);
    });

    test('validates per-session credit caps and cross-major progress', () {
      const selection = ['MATH105', 'DS101', 'MEDIART101'];
      expect(
        isValidCourseSelection(
          'amcs',
          ['MATH105', 'DS101'],
          sessionIndex: 1,
        ),
        isFalse,
      );
      expect(
        isValidCourseSelection('amcs', selection, sessionIndex: 1),
        isFalse,
      );
      expect(
        isValidCourseSelection(
          'amcs',
          ['MATH105', 'DS101', 'WRIT101'],
          sessionIndex: 2,
        ),
        isTrue,
      );
      expect(
        isValidCourseSelection(
          'amcs',
          ['MATH105', 'EAP101A', 'WRIT101', 'PE101'],
          sessionIndex: 1,
        ),
        isTrue,
      );
      for (final majorId in majorPacks.keys.where((id) => id != 'undecided')) {
        final preset = presetCourseIdsForMajor(majorId, sessionIndex: 1);
        expect(isValidCourseSelection(majorId, preset, sessionIndex: 1), isTrue,
            reason: majorId);
        expect(selectedCourseCredits(preset), 8, reason: majorId);
        expect(preset.where((id) => courseCredits(id) == 4), hasLength(1),
            reason: majorId);
      }
      expect(campusRoguelikeCreditLimit(1), 8);
      expect(campusRoguelikeCreditLimit(2), 10);
      expect(courseCredits('PE101'), 0);
      expect(formatCourseCredits(courseCredits('PE101')), '0');
      expect(crossMajorCourseCount('amcs', selection), 2);
      expect(fullStackGeneralistProgress('amcs', selection), 2);
      expect(crossMajorEventWeightBonuses('amcs', selection), {
        'ds': 0.20,
        'media_arts': 0.20,
      });
      expect(
        crossMajorCourseCount(
          'amcs',
          ['MATH105', 'CCORE101', 'EAP101A'],
        ),
        0,
      );
    });
  });

  group('24-week pacing', () {
    test('weekly main list stays within the five-to-seven card budget', () {
      expect(
        CampusRoguelikeEngine.curatedCardsPerWeek,
        inInclusiveRange(5, 7),
      );
    });

    test('ten sessions cover exactly 24 weeks with the required mapping', () {
      expect(CampusRoguelikeEngine.totalCampaignWeeks, 24);
      expect(
        CampusRoguelikeEngine.displayedWeeksForSession(1),
        [1, 3, 5, 7],
      );
      expect(
        CampusRoguelikeEngine.displayedWeeksForSession(2),
        [1, 3, 5, 7],
      );
      for (var session = 3; session <= 10; session++) {
        expect(
          CampusRoguelikeEngine.displayedWeeksForSession(session),
          [2, 6],
        );
      }

      var session = 1;
      var week = 1;
      var totalWeek = 1;
      var actionSlot = 1;
      var settledWeeks = 0;
      var actionCount = 0;
      var seasonTransitions = 0;
      var allowance = 0;
      while (true) {
        actionCount++;
        final result = CampusRoguelikeEngine.advanceAfterAction(
          sessionIndex: session,
          weekInSession: week,
          totalWeekPlayed: totalWeek,
          actionSlot: actionSlot,
        );
        if (result.weekSettled) {
          settledWeeks++;
          expect(result.refreshShop, isTrue);
          expect(result.checkAchievements, isTrue);
        }
        if (result.requiresSeasonPlan) {
          seasonTransitions++;
          expect(result.requiresCourseSelection, isTrue);
        }
        allowance += result.allowanceGranted;
        session = result.sessionIndex;
        week = result.weekInSession;
        totalWeek = result.totalWeekPlayed;
        actionSlot = result.nextActionSlot;
        if (result.campaignComplete) break;
      }

      expect(settledWeeks, 24);
      expect(actionCount, 24 * 5);
      expect(session, 10);
      expect(totalWeek, 24);
      expect(seasonTransitions, 9);
      expect(allowance, 9 * CampusRoguelikeEngine.sessionAllowance);
    });

    test('the base fifth action slot settles the week', () {
      for (var slot = 1;
          slot < CampusRoguelikeEngine.actionSlotsPerWeek;
          slot++) {
        final result = CampusRoguelikeEngine.advanceAfterAction(
          sessionIndex: 1,
          weekInSession: 1,
          totalWeekPlayed: 1,
          actionSlot: slot,
        );
        expect(result.nextActionSlot, slot + 1);
        expect(result.weekSettled, isFalse);
      }

      final fifth = CampusRoguelikeEngine.advanceAfterAction(
        sessionIndex: 1,
        weekInSession: 1,
        totalWeekPlayed: 1,
        actionSlot: 5,
      );
      expect(fifth.weekSettled, isTrue);
      expect(fifth.weekInSession, 2);
      expect(fifth.totalWeekPlayed, 2);
    });

    test('a new session pauses for course selection with the later cap', () {
      final run = CampusRun.fresh(31)
        ..sessionIndex = 1
        ..weekInSession = 4
        ..totalWeekPlayed = 4
        ..enrolledCourseIds = ['MATH105', 'CS101'];
      run.roguelikeCounters['actionSlot'] = 5;
      final result = CampusRoguelikeEngine.performAction(run, 'rest');
      expect(result.requiresCourseSelection, isTrue);
      expect(run.sessionIndex, 2);
      expect(run.roguelikeCounters['courseSelectionRequired'], 1);
      expect(campusRoguelikeCreditLimit(run.sessionIndex), 10);
    });

    test('seven-week sprint covers exactly 35 base AP without course selection',
        () {
      var week = 1;
      var totalWeek = 1;
      var actionSlot = 1;
      var actionCount = 0;
      var seasonTransitions = 0;
      var allowance = 0;
      while (true) {
        actionCount++;
        final result = CampusRoguelikeEngine.advanceAfterAction(
          sessionIndex: 1,
          weekInSession: week,
          totalWeekPlayed: totalWeek,
          actionSlot: actionSlot,
          campaignWeeks: 7,
        );
        expect(result.requiresCourseSelection, isFalse);
        if (result.requiresSeasonPlan) seasonTransitions++;
        allowance += result.allowanceGranted;
        week = result.weekInSession;
        totalWeek = result.totalWeekPlayed;
        actionSlot = result.nextActionSlot;
        if (result.campaignComplete) break;
      }

      expect(actionCount, 7 * 5);
      expect(week, 7);
      expect(totalWeek, 7);
      expect(actionSlot, 5);
      expect(seasonTransitions, 1);
      expect(allowance, CampusRoguelikeEngine.sessionAllowance);
    });

    test('legacy AP upgrades now improve energy pacing', () {
      final run = CampusRun.fresh(93)..money = 1000;
      expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 5);

      expect(CampusShopEngine.purchase(run, 'dual_core_schedule'), isFalse);
      expect(CampusShopEngine.purchase(run, 'time_block_planner'), isTrue);
      expect(CampusRoguelikeEngine.energyMaxForRun(run), 115);
      expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 5);
      expect(CampusShopEngine.purchase(run, 'dual_core_schedule'), isFalse);
      run.totalWeekPlayed = 12;
      expect(CampusShopEngine.purchase(run, 'dual_core_schedule'), isTrue);
      expect(
        CampusShopEngine.ownedPacingUpgradeModifier(run, 'weeklyRestBonus'),
        15,
      );
      expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 5);
      expect(CampusShopEngine.purchase(run, 'time_block_planner'), isFalse);
      final restored = CampusRun.fromJson(run.toJson());
      expect(CampusRoguelikeEngine.energyMaxForRun(restored), 115);
      expect(
        CampusShopEngine.ownedPacingUpgradeModifier(
          restored,
          'weeklyRestBonus',
        ),
        15,
      );
    });

    test('a legacy sixth-slot save settles safely under energy pacing', () {
      final run = CampusRun.fresh(94)..enrolledCourseIds = ['MATH105', 'CS101'];
      run.roguelikeCounters['actionSlot'] = 6;
      expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 5);
      final result = CampusRoguelikeEngine.performAction(run, 'rest');
      expect(result.weekSettled, isTrue);
      expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 5);
    });

    test('seven-week work rewards are accelerated', () {
      final standard = CampusRun.fresh(81);
      final sprint = CampusRun.fresh(81, campaignWeeks: 7);
      CampusRoguelikeEngine.initializeNewRun(standard);
      CampusRoguelikeEngine.initializeNewRun(sprint);

      CampusRoguelikeEngine.performAction(
        standard,
        'work',
        rng: Random(19),
      );
      CampusRoguelikeEngine.performAction(
        sprint,
        'work',
        rng: Random(19),
      );

      expect(
        sprint.roguelikeCounters['lastActionGain'],
        2 * standard.roguelikeCounters['lastActionGain']!,
      );
    });
  });

  group('energy, stats and GPA', () {
    test('zero energy always triggers the sleep-in safety guard', () {
      for (final settledEnergy in [0, -1, -40]) {
        final result = CampusRoguelikeEngine.resolveEnergySafety(settledEnergy);
        expect(result.triggeredSleepIn, isTrue);
        expect(result.energy, 65);
        expect(result.skipNextActionSlots, 0);
        expect(result.dormMushroomProgress, 1);
      }
      final safe = CampusRoguelikeEngine.resolveEnergySafety(12);
      expect(safe.triggeredSleepIn, isFalse);
      expect(safe.energy, 12);
    });

    test('regular growth no longer stalls at the old bottlenecks', () {
      expect(
        CampusRoguelikeEngine.regularGrowthChance(
          currentValue: 70,
          energyBeforeAction: 80,
        ),
        1.0,
      );
      expect(
        CampusRoguelikeEngine.regularGrowthChance(
          currentValue: 85,
          energyBeforeAction: 80,
        ),
        1.0,
      );
      expect(
        CampusRoguelikeEngine.regularGrowthChance(
          currentValue: 99,
          energyBeforeAction: 20,
        ),
        1.0,
      );
    });

    test('low energy raises only the three IF hook weights', () {
      expect(CampusRoguelikeEngine.dialogueHookWeightMultipliers(30), {
        'sloth': 1.20,
        'galaxy_railway': 1.20,
        'wrath': 1.20,
      });
      expect(
        CampusRoguelikeEngine.dialogueHookWeightMultipliers(31).values,
        everyElement(1.0),
      );
    });

    test('academic maps linearly to a capped GPA', () {
      expect(CampusRoguelikeEngine.gpaForAcademic(0), 2.0);
      expect(CampusRoguelikeEngine.gpaForAcademic(90), 2.5);
      expect(CampusRoguelikeEngine.gpaForAcademic(180), 3.0);
      expect(CampusRoguelikeEngine.gpaForAcademic(360), 4.0);
      expect(CampusRoguelikeEngine.gpaForAcademic(500), 4.0);
    });
  });

  group('traits and season plans', () {
    test('four traits apply initial offsets and passive modifiers', () {
      expect(
        CampusRoguelikeEngine.initialStatsForTrait('perfect_gpa').academic,
        70,
      );
      expect(
        CampusRoguelikeEngine.modifierProfile(traitId: 'perfect_gpa')
            .academicMultiplier,
        1.15,
      );
      expect(
        CampusRoguelikeEngine.initialStatsForTrait('tech_lover').tech,
        30,
      );
      expect(
        CampusRoguelikeEngine.modifierProfile(traitId: 'tech_lover')
            .techMultiplier,
        1.20,
      );
      final fun = CampusRoguelikeEngine.modifierProfile(traitId: 'have_fun');
      expect(fun.energyMax, 110);
      expect(fun.weekendRecoveryBonus, 8);
      expect(
        CampusRoguelikeEngine.initialStatsForTrait('have_fun').energy,
        78,
      );
      expect(
        CampusRoguelikeEngine.initialStatsForTrait('popular_maybe').social,
        40,
      );
      expect(
        CampusRoguelikeEngine.socialCost(
          baseCost: 100,
          traitId: 'popular_maybe',
        ),
        75,
      );

      final run = CampusRun(5)..traitId = 'tech_lover';
      CampusRoguelikeEngine.initializeNewRun(run);
      expect(
        [run.academic, run.energy, run.tech, run.social, run.money],
        [60, 64, 30, 30, 300],
      );
      expect(
        ['perfect_gpa', 'tech_lover', 'have_fun', 'popular_maybe', 'neutral']
            .map((trait) =>
                CampusRoguelikeEngine.initialStatsForTrait(trait).energy),
        everyElement(inInclusiveRange(60, 78)),
      );

      final seen = CampusRun.fresh(306);
      expect(seen.markSceneSeen('lab'), 1);
      expect(seen.markSceneSeen('lab'), 2);
      expect(seen.sceneSeenCount('lab'), 2);
    });

    test('six season plans apply their exact one-session modifiers', () {
      expect(
        CampusRoguelikeEngine.modifierProfile(
          traitId: 'neutral',
          currentSeasonPlan: 'want_gpa',
        ).academicMultiplier,
        1.20,
      );
      expect(
        CampusRoguelikeEngine.modifierProfile(
          traitId: 'neutral',
          currentSeasonPlan: 'grind_hard',
        ).techMultiplier,
        1.25,
      );
      expect(
        CampusRoguelikeEngine.modifierProfile(
          traitId: 'neutral',
          currentSeasonPlan: 'play_hard',
        ).socialMultiplier,
        1.25,
      );
      expect(
        CampusRoguelikeEngine.moneyGain(
          baseGain: 100,
          traitId: 'neutral',
          currentSeasonPlan: 'make_money',
        ),
        150,
      );
      expect(
        CampusRoguelikeEngine.energyCost(
          baseCost: 20,
          traitId: 'neutral',
          currentSeasonPlan: 'take_rest',
        ),
        17,
      );
      expect(
        CampusRoguelikeEngine.restRecovery(
          baseRecovery: 10,
          traitId: 'neutral',
          currentSeasonPlan: 'take_rest',
        ),
        18,
      );
      expect(
        CampusRoguelikeEngine.modifierProfile(
          traitId: 'neutral',
          currentSeasonPlan: 'bored_of_routine',
        ).activeIfStage2Chance,
        0.95,
      );
      expect(
        CampusRoguelikeEngine.ifRouteTriggerChance(
          baseChance: 0.20,
          routeStage: 2,
          currentSeasonPlan: 'bored_of_routine',
        ),
        0.95,
      );
      expect(
        CampusRoguelikeEngine.ifRouteTriggerChance(
          baseChance: 0.20,
          routeStage: 1,
          currentSeasonPlan: 'bored_of_routine',
        ),
        0.20,
      );
    });
  });
}
