import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_rewards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('achievement bonuses persist and seen tiers do not reappear', () {
    final run = CampusRun.fresh(809);
    final state = AchievementState(unlockedLevels: {'deadline_master': 2});
    AchievementBonusSnapshot.fromState(state).applyTo(run);
    AchievementUnlockToast tier(int level) => AchievementUnlockToast(
          trackId: 'deadline_master',
          titleZh: '',
          level: level,
          rewardDescZh: '',
        );
    recordUnreadCampusAchievements(run, [tier(1), tier(2)]);
    expect(unreadCampusAchievementCount(run), 1);
    markCampusAchievementsSeen(run);
    final restored = CampusRun.fromJson(run.toJson());
    expect(
      AchievementBonusSnapshot.fromRun(restored)
          .points(AchievementBonusKind.startingMoney),
      (2 * CampusAchievementBalance.startingMoneyPerTier)
          .clamp(0, CampusAchievementBalance.startingMoneyCap),
    );
    recordUnreadCampusAchievements(restored, [tier(1), tier(2)]);
    expect(unreadCampusAchievementCount(restored), 0);
    recordUnreadCampusAchievements(restored, [tier(3)]);
    expect(unreadCampusAchievementCount(restored), 1);
  });

  group('18-ending R10.1 evaluator', () {
    test('romance requires a real romantic choice and rejects friends-only',
        () {
      final run = _finishedRun()
        ..academic = CampusEndingBalance.academicPeakFull
        ..crushIds.add('crush_1')
        ..socialNetwork['crush_1'] = CampusNetworkNode(level: 5)
        ..memories.add('mem:romantic_choice');
      expect(evaluateRoguelikeEnding(run).titleZh, '这是我的战争');
      run.studentHistory['crush_1'] = const [
  CampusRelationshipEpisode(
    id: 'relationship:crush_1:dating',
    bond: CampusBond.romance,
    contact: ('', ''), title: ('', ''), message: ('', ''),
    action: ('', ''), success: ('', ''), affinity: 0,
  ),
];
      expect(evaluateRoguelikeEnding(run).titleZh, '和你的相遇');
    });

    test('academic boundary follows the current full-campaign peak', () {
      final below = _finishedRun()
        ..academic = CampusEndingBalance.academicPeakFull - 1;
      expect(
        evaluateRoguelikeEnding(below).titleZh,
        isNot('这是我的战争'),
      );
      final atBoundary = _finishedRun()
        ..academic = CampusEndingBalance.academicPeakFull;
      expect(evaluateRoguelikeEnding(atBoundary).titleZh, '这是我的战争');
    });

    test('research ending requires the current tech peak and a core event', () {
      final run = _finishedRun()
        ..tech = CampusEndingBalance.techPeakFull
        ..roguelikeCounters['researchPosterCoreEvents'] = 1;
      expect(evaluateRoguelikeEnding(run).titleZh, '梦我梦中');

      run.tech = CampusEndingBalance.techPeakFull - 1;
      expect(evaluateRoguelikeEnding(run).titleZh, isNot('梦我梦中'));
    });

    test('career ending accepts its exact configured boundaries', () {
      final run = _finishedRun()
        ..tech = CampusEndingBalance.careerTechFull
        ..social = CampusEndingBalance.careerSocialFull
        ..roguelikeCounters['careerShowcaseEvents'] = 1;
      expect(
        evaluateRoguelikeEnding(run).titleZh,
        '用我的时间交换这个世界',
      );
    });

    test('Dance Hall requires configured life actions and the current social peak',
        () {
      final run = _finishedRun()
        ..social = CampusEndingBalance.socialPeakFull
        ..roguelikeCounters['lifeTravelClubActions'] =
            CampusEndingBalance.danceHallMinLifeActionsFull;
      expect(evaluateRoguelikeEnding(run).titleZh, 'Dance Hall');
    });

    test(
        'unresolvable covers life-focused non-mainstream path without requiring low academic',
        () {
      final run = _finishedRun()
        ..academic = 110
        ..roguelikeCounters['lifeTravelClubActions'] =
            CampusEndingBalance.unresolvableMinLifeActionsFull;
      expect(evaluateRoguelikeEnding(run).titleZh, '不可解');

      final belowLife = _finishedRun()
        ..academic = 110
        ..roguelikeCounters['lifeTravelClubActions'] =
            CampusEndingBalance.unresolvableMinLifeActionsFull - 1;
      expect(evaluateRoguelikeEnding(belowLife).titleZh, isNot('不可解'));

      final sprintRun = CampusRun.fresh(306, campaignWeeks: 7)
        ..phase = CampusPhase.finale
        ..roguelikeCounters['campaignComplete'] = 1
        ..roguelikeCounters['lifeTravelClubActions'] =
            CampusEndingBalance.unresolvableMinLifeActionsSprint;
      expect(evaluateRoguelikeEnding(sprintRun).titleZh, '不可解');
    });

    test('balanced fallback title follows the saved gender', () {
      expect(
        evaluateRoguelikeEnding(_finishedRun()..gender = 'man').titleZh,
        '男子大学生的日常',
      );
      expect(
        evaluateRoguelikeEnding(_finishedRun()..gender = 'woman').titleZh,
        '女子大学生的日常',
      );
      expect(
        evaluateRoguelikeEnding(_finishedRun()..gender = 'other').titleZh,
        '男子/女子大学生的日常',
      );
    });

    for (final route in campusIfRoutes) {
      test('${route.displayNameZh} overrides every normal ending', () {
        final run = _finishedRun()
          ..academic = 100
          ..enteredIfRouteId = route.id
          ..ifProgress[route.id] = IfRouteProgress(stage: 3);
        final ending = evaluateRoguelikeEnding(run);
        final expectedId = const {
          'advent',
          'galaxy_railway',
          'esports',
          'wanderer',
        }.contains(route.id)
            ? route.id
            : 'if_${route.id}';
        expect(ending.id, expectedId);
        expect(ending.titleZh, roguelikeEndingCatalog[expectedId]!.titleZh);
        expect(ending.isHiddenIf, isTrue);
      });
    }
  });

  group('tiered achievement engine', () {
    test('catalog contains all seven domains and two hidden route milestones',
        () {
      expect(
        campusAchievementTracks.map((track) => track.domain).toSet(),
        {
          'academic',
          'tech',
          'social',
          'wealth',
          'life',
          'collection',
          'endings'
        },
      );
      final badges = campusAchievementTracks
          .where((track) => track.isHiddenUntilTriggered)
          .toList();
      expect(badges.map((track) => track.id), ['hidden_spark', 'route_walker']);
      expect(badges.every((track) => track.isHiddenUntilTriggered), isTrue);
    });

    test('cross-run totals use deltas, unlock immediately, and survive JSON',
        () {
      final state = AchievementState();
      final firstRun = _finishedRun(seed: 101)
        ..totalMoneyEarned = 500
        ..roguelikeCounters['extremeDeadlineCount'] = 2
        ..ownedItemIds = [
          'ai_membership',
          'custom_mechanical_keyboard',
          'literature_manager',
        ];
      final firstToasts = updateAchievements(
        state,
        firstRun,
        unlockedEndingId: 'meeting_you',
      );
      expect(
        firstToasts.map((toast) => '${toast.trackId}:${toast.level}'),
        containsAll(['money_maker:1', 'money_maker:2', 'deadline_master:1']),
      );
      expect(state.progressValues['money_maker'], 500);

      expect(updateAchievements(state, firstRun), isEmpty);
      firstRun.totalMoneyEarned = 800;
      updateAchievements(state, firstRun);
      expect(state.progressValues['money_maker'], 800);

      final secondRun = _finishedRun(seed: 102)
        ..totalMoneyEarned = 700
        ..ownedItemIds = [
          'cloud_gpu_pack',
          'local_open_model',
          'retro_ccd_camera',
        ];
      final secondToasts = updateAchievements(
        state,
        secondRun,
        unlockedEndingId: 'this_war_of_mine',
      );
      expect(state.progressValues['money_maker'], 1500);
      expect(state.unlockedLevels['money_maker'], 3);
      expect(
        secondToasts.map((toast) => '${toast.trackId}:${toast.level}'),
        contains('money_maker:3'),
      );
      expect(state.progressValues['treasure_bag'], 6);
      expect(state.unlockedLevels['treasure_bag'], 1);

      final restored = AchievementState.fromJson(state.toJson());
      expect(restored.progressValues, state.progressValues);
      expect(restored.unlockedLevels, state.unlockedLevels);
      expect(restored.unlockedEndingIds, state.unlockedEndingIds);
      expect(restored.collectedItemIds, state.collectedItemIds);
      expect(restored.runSnapshots, state.runSnapshots);
    });

    test('hidden milestones aggregate distinct S1 routes', () {
      final state = AchievementState();
      final run = _finishedRun()
        ..ifProgress['pride'] = IfRouteProgress(stage: 1);
      final toasts = updateAchievements(state, run);
      expect(
        toasts.map((toast) => toast.trackId),
        contains('hidden_spark'),
      );
      expect(state.unlockedLevels['hidden_spark'], 1);
      expect(state.unlockedLevels['route_walker'], isNull);

      run.ifProgress
        ..['greed'] = IfRouteProgress(stage: 1)
        ..['sloth'] = IfRouteProgress(stage: 1);
      final later = updateAchievements(state, run);
      expect(later.map((toast) => toast.trackId), contains('route_walker'));
      expect(state.unlockedLevels['route_walker'], 1);
    });

    test('visible models expose only the immediate next tier at every level',
        () {
      for (final track in campusAchievementTracks
          .where((candidate) => !candidate.isHiddenUntilTriggered)) {
        for (var unlocked = 0; unlocked <= track.tiers.length; unlocked++) {
          final state = AchievementState(
            unlockedLevels: {track.id: unlocked},
          );
          final view = buildVisibleAchievements(state)
              .singleWhere((candidate) => candidate.id == track.id);
          final expected = track.getVisibleNextTier(unlocked);
          expect(view.nextTier, same(expected));
          if (expected != null) {
            expect(expected.level, unlocked + 1);
            final forbidden = track.tiers
                .where((tier) => tier.level >= unlocked + 2)
                .map((tier) => tier.targetValue);
            expect(forbidden, isNot(contains(view.nextTier?.targetValue)));
          }
        }
      }
    });

    test('untriggered hidden badges reveal neither title nor first reward', () {
      final hidden = buildVisibleAchievements(AchievementState())
          .singleWhere((view) => view.id == 'hidden_spark');
      expect(hidden.titleZh, '???');
      expect(hidden.nextTier, isNull);
      expect(hidden.isHidden, isTrue);

      final revealed = buildVisibleAchievements(
        AchievementState(triggeredIfRouteIds: const {'pride'}),
      ).singleWhere((view) => view.id == 'hidden_spark');
      expect(revealed.titleZh, '发现隐藏线');
      expect(revealed.nextTier?.level, 1);
      expect(revealed.isHidden, isFalse);
    });

    test('daily campus achievements unlock at their current first-tier targets',
        () {
      final state = AchievementState();
      final run = _finishedRun()
        ..roguelikeCounters.addAll({
          'studyActionCount': 3,
          'researchActionCount': 2,
          'campusLifeActionCount': 3,
          'randomEventHandledCount': 3,
          'equipmentEquipCount': 1,
          'inspirationOrComboCount': 2,
          'shopPurchaseCount': 2,
        })
        ..ownedItemIds = [
          'energy_drink',
          'iced_americano',
          'time_block_planner',
        ];

      final unlocked = updateAchievements(state, run)
          .map((toast) => '${toast.trackId}:${toast.level}')
          .toSet();
      expect(
        unlocked,
        containsAll({
          'study_checkin:1',
          'research_progress:1',
          'campus_life_regular:1',
          'event_handler:1',
          'first_equipment:1',
          'inspiration_combo:1',
          'shop_regular:1',
          'treasure_bag:1',
        }),
      );
    });

    test('one matching action records progress without premature unlocks', () {
      final state = AchievementState();
      final run = _finishedRun()
        ..roguelikeCounters.addAll({
          'studyActionCount': 1,
          'researchActionCount': 1,
          'campusLifeActionCount': 1,
          'randomEventHandledCount': 1,
          'inspirationOrComboCount': 1,
          'shopPurchaseCount': 1,
        })
        ..ownedItemIds = ['energy_drink'];

      updateAchievements(state, run);

      for (final id in const [
        'study_checkin',
        'research_progress',
        'campus_life_regular',
        'event_handler',
        'inspiration_combo',
        'shop_regular',
        'treasure_bag',
      ]) {
        expect(state.progressValues[id], 1, reason: id);
        expect(state.unlockedLevels[id], isNull, reason: id);
      }
    });

    test('one finale sync counts every newly unlocked sprint ending', () {
      final state = AchievementState();
      final run = CampusRun.fresh(404, campaignWeeks: 7)
        ..phase = CampusPhase.finale
        ..totalWeekPlayed = 7
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..academic = CampusEndingBalance.academicPeakSprint
        ..tech = CampusEndingBalance.techPeakSprint
        ..roguelikeCounters['researchPosterCoreEvents'] = 1;

      updateAchievements(
        state,
        run,
        unlockedEndingId: evaluateRoguelikeEnding(run).id,
      );

      final sprintEndings =
          state.unlockedEndingIds.where((id) => id.startsWith('sprint:'));
      expect(sprintEndings.length, greaterThanOrEqualTo(2));
      expect(state.progressValues['seven_week_explorer'], sprintEndings.length);
    });
  });
}

CampusRun _finishedRun({int seed = 100}) => CampusRun(seed)
  ..totalWeekPlayed = 24
  ..academic = 110
  ..tech = 40
  ..social = 40;
