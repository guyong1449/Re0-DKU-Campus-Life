import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('19-ending dual evaluator', () {
    test('romance has top normal priority and rejects a multi-route triangle',
        () {
      final run = _finishedRun()
        ..academic = 90
        ..crushTargets['crush_1'] = CampusNetworkNode(level: 5);
      expect(evaluateRoguelikeEnding(run).titleZh, '《和你的相遇》');

      run.roguelikeCounters['multiCrushFlags'] = 3;
      expect(evaluateRoguelikeEnding(run).titleZh, '《这是我的战争》');
    });

    test('academic boundary is exactly 90', () {
      final below = _finishedRun()..academic = 89;
      expect(
        evaluateRoguelikeEnding(below).titleZh,
        isNot('《这是我的战争》'),
      );
      final atBoundary = _finishedRun()..academic = 90;
      expect(evaluateRoguelikeEnding(atBoundary).titleZh, '《这是我的战争》');
    });

    test('research ending requires tech 85 and a core event', () {
      final run = _finishedRun()
        ..tech = 85
        ..roguelikeCounters['researchPosterCoreEvents'] = 1;
      expect(evaluateRoguelikeEnding(run).titleZh, '《梦我梦中》');

      run.tech = 84;
      expect(evaluateRoguelikeEnding(run).titleZh, isNot('《梦我梦中》'));
    });

    test('career ending accepts its exact 70/60 boundaries', () {
      final run = _finishedRun()
        ..tech = 70
        ..social = 60
        ..roguelikeCounters['careerShowcaseEvents'] = 1;
      expect(
        evaluateRoguelikeEnding(run).titleZh,
        '《用我的时间交换这个世界》',
      );
    });

    test('Dance Hall requires eight life actions and academic 55', () {
      final run = _finishedRun()
        ..academic = 55
        ..social = 70
        ..roguelikeCounters['lifeTravelClubActions'] = 8;
      expect(evaluateRoguelikeEnding(run).titleZh, '《Dance Hall》');
    });

    test('unresolvable covers 40..58 and three recovered emergencies', () {
      for (final academic in [40, 58]) {
        final run = _finishedRun()..academic = academic;
        expect(evaluateRoguelikeEnding(run).titleZh, '《不可解》');
      }
      final recovered = _finishedRun()
        ..academic = 70
        ..roguelikeCounters['emergencyRecoveryCount'] = 3;
      expect(evaluateRoguelikeEnding(recovered).titleZh, '《不可解》');

      final outside = _finishedRun()..academic = 59;
      expect(evaluateRoguelikeEnding(outside).titleZh, isNot('《不可解》'));
    });

    test('balanced fallback title follows the saved gender', () {
      expect(
        evaluateRoguelikeEnding(_finishedRun()..gender = 'man').titleZh,
        '《男子大学生的日常》',
      );
      expect(
        evaluateRoguelikeEnding(_finishedRun()..gender = 'woman').titleZh,
        '《女子大学生的日常》',
      );
      expect(
        evaluateRoguelikeEnding(_finishedRun()..gender = 'other').titleZh,
        '《男子/女子大学生的日常》',
      );
    });

    for (final route in campusIfRoutes) {
      test('${route.displayNameZh} overrides every normal ending', () {
        final run = _finishedRun()
          ..academic = 100
          ..enteredIfRouteId = route.id
          ..ifProgress[route.id] = IfRouteProgress(stage: 3);
        final ending = evaluateRoguelikeEnding(run);
        expect(ending.id, 'if_${route.id}');
        expect(ending.titleZh, route.displayNameZh);
        expect(ending.isHiddenIf, isTrue);
      });
    }
  });

  group('tiered achievement engine', () {
    test('catalog contains all seven domains and twelve hidden IF badges', () {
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
          .where((track) => track.id.startsWith('if_badge_'))
          .toList();
      expect(badges.length, 12);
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
          'ai_coding_assistant',
          'literature_manager',
        ];
      final firstToasts = updateAchievements(
        state,
        firstRun,
        unlockedEndingId: 'meeting_you',
      );
      expect(
        firstToasts.map((toast) => '${toast.trackId}:${toast.level}'),
        containsAll(['money_maker:1', 'deadline_master:1']),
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
      expect(state.unlockedLevels['money_maker'], 2);
      expect(
        secondToasts.map((toast) => '${toast.trackId}:${toast.level}'),
        contains('money_maker:2'),
      );
      expect(state.unlockedLevels['treasure_bag'], 1);

      final restored = AchievementState.fromJson(state.toJson());
      expect(restored.progressValues, state.progressValues);
      expect(restored.unlockedLevels, state.unlockedLevels);
      expect(restored.unlockedEndingIds, state.unlockedEndingIds);
      expect(restored.collectedItemIds, state.collectedItemIds);
      expect(restored.runSnapshots, state.runSnapshots);
    });

    test('an S1 hint reveals and unlocks only its own hidden badge', () {
      final state = AchievementState();
      final run = _finishedRun()
        ..ifProgress['pride'] = IfRouteProgress(stage: 1);
      final toasts = updateAchievements(state, run);
      expect(
        toasts.map((toast) => toast.trackId),
        contains('if_badge_pride'),
      );
      expect(state.unlockedLevels['if_badge_pride'], 1);
      expect(state.unlockedLevels['if_badge_greed'], isNull);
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
          .singleWhere((view) => view.id == 'if_badge_pride');
      expect(hidden.titleZh, '???');
      expect(hidden.nextTier, isNull);
      expect(hidden.isHidden, isTrue);

      final revealed = buildVisibleAchievements(
        AchievementState(triggeredIfRouteIds: const {'pride'}),
      ).singleWhere((view) => view.id == 'if_badge_pride');
      expect(revealed.titleZh, '傲慢 IF');
      expect(revealed.nextTier?.level, 1);
      expect(revealed.isHidden, isFalse);
    });
  });
}

CampusRun _finishedRun({int seed = 100}) => CampusRun(seed)
  ..totalWeekPlayed = 24
  ..academic = 70
  ..tech = 40
  ..social = 40;
