import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('major catalog and free course selection', () {
    test('contains fifteen complete packs and reuses AMCS courses', () {
      expect(majorPacks.keys, {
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
        expect(pack.coreCourseIds.length, inInclusiveRange(6, 8));
        expect(pack.electiveCourseIds, isNotEmpty);
        expect(pack.techLabelZh, isNotEmpty);
        expect(pack.starterHintZh, isNotEmpty);
      }
      expect(amcsPackUsesExistingCatalog, isTrue);
      expect(allMajorCoursesHaveMetadata, isTrue);
      expect(majorDivision('comp_design'), 'natural_applied');
      expect(majorDivision('ppe'), 'social_sciences');
      expect(majorDivision('global_china'), 'arts_humanities');
      expect(courseTitleZh('GCHINA108'), '从帝国到民族国家');
      expect(courseTitleEn('CS101'), isNot('CS101'));
      expect(courseCredits('CS101'), greaterThan(0));
      expect(
        selectableCourseIdsForMajor('amcs'),
        containsAll(['MATH105', 'DS101', 'MEDIART101', 'CCORE101']),
      );
    });

    test('validates three courses and counts cross-major progress', () {
      const selection = ['MATH105', 'DS101', 'MEDIART101'];
      expect(isValidThreeCourseSelection('amcs', selection), isTrue);
      expect(
        isValidThreeCourseSelection('amcs', ['MATH105', 'DS101']),
        isFalse,
      );
      expect(
        isValidThreeCourseSelection(
          'amcs',
          ['MATH105', 'DS101', 'NOT_A_COURSE'],
        ),
        isFalse,
      );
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
      expect(actionCount, 24 * 6);
      expect(session, 10);
      expect(totalWeek, 24);
      expect(seasonTransitions, 9);
      expect(allowance, 9 * 300);
    });

    test('only the sixth action slot settles the week', () {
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

      final sixth = CampusRoguelikeEngine.advanceAfterAction(
        sessionIndex: 1,
        weekInSession: 1,
        totalWeekPlayed: 1,
        actionSlot: 6,
      );
      expect(sixth.weekSettled, isTrue);
      expect(sixth.weekInSession, 2);
      expect(sixth.totalWeekPlayed, 2);
    });
  });

  group('energy, stats and GPA', () {
    test('zero energy always triggers the sleep-in safety guard', () {
      for (final settledEnergy in [0, -1, -40]) {
        final result = CampusRoguelikeEngine.resolveEnergySafety(settledEnergy);
        expect(result.triggeredSleepIn, isTrue);
        expect(result.energy, 35);
        expect(result.skipNextActionSlots, 1);
        expect(result.dormMushroomProgress, 1);
      }
      final safe = CampusRoguelikeEngine.resolveEnergySafety(12);
      expect(safe.triggeredSleepIn, isFalse);
      expect(safe.energy, 12);
    });

    test('high energy and 80-plus diminishing returns compose in order', () {
      expect(
        CampusRoguelikeEngine.positiveStatGain(
          stat: 'academic',
          baseGain: 10,
          currentValue: 70,
          energyBeforeAction: 80,
          traitId: 'neutral',
        ),
        12,
      );
      expect(
        CampusRoguelikeEngine.positiveStatGain(
          stat: 'academic',
          baseGain: 10,
          currentValue: 80,
          energyBeforeAction: 80,
          traitId: 'neutral',
        ),
        8,
      );
      expect(
        CampusRoguelikeEngine.positiveStatGain(
          stat: 'social',
          baseGain: 1,
          currentValue: 99,
          energyBeforeAction: 20,
          traitId: 'neutral',
        ),
        1,
      );
    });

    test('low energy raises only the three IF hook weights', () {
      expect(CampusRoguelikeEngine.dialogueHookWeightMultipliers(25), {
        'lazy': 1.20,
        'galaxy_railway': 1.20,
        'wrath': 1.20,
      });
      expect(
        CampusRoguelikeEngine.dialogueHookWeightMultipliers(26).values,
        everyElement(1.0),
      );
    });

    test('academic maps linearly to a capped GPA', () {
      expect(CampusRoguelikeEngine.gpaForAcademic(0), 2.0);
      expect(CampusRoguelikeEngine.gpaForAcademic(50), 3.0);
      expect(CampusRoguelikeEngine.gpaForAcademic(100), 4.0);
      expect(CampusRoguelikeEngine.gpaForAcademic(140), 4.0);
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
        90,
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
        [60, 75, 30, 30, 300],
      );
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
