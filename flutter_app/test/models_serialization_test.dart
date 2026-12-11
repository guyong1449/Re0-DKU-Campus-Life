import 'dart:convert';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_achievement.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/domain/models/major_pack.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> jsonRoundTrip(Map<String, dynamic> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

  test('AI notice flag defaults for legacy saves and round trips', () {
    expect(GameSave.fromJson(const {}).seenAiNotice, isFalse);
    final save = GameSave()..seenAiNotice = true;
    expect(
        GameSave.fromJson(jsonRoundTrip(save.toJson())).seenAiNotice, isTrue);
  });

  group('CampusRun Phase 1 serialization', () {
    test('legacy save loads with compatible defaults', () {
      final legacy = CampusRun.fresh(17).toJson()
        ..remove('majorId')
        ..remove('enrolledCourseIds')
        ..remove('completedCourseIds')
        ..remove('sessionIndex')
        ..remove('weekInSession')
        ..remove('totalWeekPlayed')
        ..remove('academic')
        ..remove('tech')
        ..remove('social')
        ..remove('money')
        ..remove('totalMoneyEarned')
        ..remove('traitId')
        ..remove('currentSeasonPlan')
        ..remove('equippedItemIds')
        ..remove('ownedItemIds')
        ..remove('consumables')
        ..remove('weeklyShopOfferIds')
        ..remove('scheduledRandomEventWeek')
        ..remove('scheduledRandomEventIds')
        ..remove('recentRandomEventIds')
        ..remove('randomEventPity')
        ..remove('ifProgress')
        ..remove('lockedIfRouteId');
      legacy['energy'] = 7;

      final restored = CampusRun.fromJson(jsonRoundTrip(legacy));

      expect(restored.majorId, 'amcs');
      expect(restored.enrolledCourseIds, isEmpty);
      expect(restored.completedCourseIds, isEmpty);
      expect(restored.sessionIndex, 1);
      expect(restored.weekInSession, 1);
      expect(restored.totalWeekPlayed, 1);
      expect(restored.academic, 60);
      expect(restored.energy, 7);
      expect(restored.tech, 20);
      expect(restored.social, 30);
      expect(restored.money, CampusBalanceConfig.defaultStartingMoney);
      expect(restored.totalMoneyEarned, 0);
      expect(restored.traitId, 'perfect_gpa');
      expect(restored.currentSeasonPlan, isNull);
      expect(restored.equippedItemIds, isEmpty);
      expect(restored.ownedItemIds, isEmpty);
      expect(restored.consumables, isEmpty);
      expect(restored.weeklyShopOfferIds, isEmpty);
      expect(restored.scheduledRandomEventWeek, 0);
      expect(restored.scheduledRandomEventIds, isEmpty);
      expect(restored.recentRandomEventIds, isEmpty);
      expect(restored.randomEventPity, isEmpty);
      expect(restored.ifProgress, isEmpty);
      expect(restored.lockedIfRouteId, isNull);
    });

    test('complete new save survives a JSON round trip', () {
      final run = CampusRun.fresh(91)
        ..majorId = 'ds'
        ..enrolledCourseIds = ['DS101', 'MATH205']
        ..completedCourseIds = {'EAP101', 'CS101'}
        ..sessionIndex = 7
        ..weekInSession = 3
        ..totalWeekPlayed = 16
        ..academic = 87
        ..energy = 104
        ..tech = 76
        ..social = 58
        ..money = 640
        ..totalMoneyEarned = 950
        ..traitId = 'tech_lover'
        ..currentSeasonPlan = 'grind_hard'
        ..equippedItemIds = [
          'ai_membership',
          'coffee_monthly_pass',
          'campus_skateboard',
        ]
        ..ownedItemIds = [
          'ai_membership',
          'coffee_monthly_pass',
          'campus_skateboard',
          'retro_ccd_camera',
        ]
        ..consumables = {'coffee': 2, 'meal_coupon': 1}
        ..weeklyShopOfferIds = ['camera', 'notebook', 'tea']
        ..scheduledRandomEventWeek = 16
        ..scheduledRandomEventIds = ['wifi_ddl', 'reaction_time_calibration']
        ..recentRandomEventIds = [
          'cat_on_keyboard',
          'wifi_ddl',
          'reaction_time_calibration',
        ]
        ..randomEventPity = {
          'opportunity': 0,
          'pressure': 1,
          'turnaround': 3,
          'secondEvent': 2,
        }
        ..ifProgress = {
          'if_research': IfRouteProgress(stage: 2, pityCount: 3),
          'if_romance': IfRouteProgress(
            stage: 3,
            pityCount: 1,
            declinedStage3: true,
          ),
        }
        ..lockedIfRouteId = 'if_research';

      final encoded = jsonRoundTrip(run.toJson());
      final restored = CampusRun.fromJson(encoded);

      expect(restored.toJson(), encoded);
      expect(restored.energy, 104);
      expect(restored.ifProgress['if_romance']!.declinedStage3, isTrue);
    });

    test('new-mode energy defaults and expanded numeric fields are clamped',
        () {
      final json = CampusRun.fresh(23).toJson()
        ..remove('energy')
        ..['academic'] = 140
        ..['tech'] = -4
        ..['social'] = 101
        ..['money'] = -20
        ..['sessionIndex'] = 99
        ..['totalWeekPlayed'] = 0;

      final restored = CampusRun.fromJson(json);

      expect(restored.energy, 80);
      expect(restored.academic, 140);
      expect(restored.tech, 0);
      expect(restored.social, 101);
      expect(restored.money, 0);
      expect(restored.sessionIndex, 10);
      expect(restored.totalWeekPlayed, 1);
    });

    test('equipped items never exceed three slots and require ownership', () {
      final run = CampusRun.fresh(31)
        ..ownedItemIds = ['one', 'two', 'three', 'four']
        ..equippedItemIds = ['one', 'two', 'three', 'four'];
      expect(run.equippedItemIds, ['one', 'two', 'three']);
      expect(run.equipItem('four'), isFalse);
      expect(
        () => run.equippedItemIds.add('four'),
        throwsUnsupportedError,
      );

      expect(run.unequipItem('two'), isTrue);
      expect(run.equipItem('unowned'), isFalse);
      expect(run.equipItem('four'), isTrue);
      expect(run.equippedItemIds, ['one', 'three', 'four']);

      final json = run.toJson()
        ..['equippedItemIds'] = [
          'ai_membership',
          'coffee_monthly_pass',
          'campus_skateboard',
          'retro_ccd_camera',
          'literature_manager',
        ];
      expect(CampusRun.fromJson(json).equippedItemIds, [
        'ai_membership',
        'coffee_monthly_pass',
        'campus_skateboard',
      ]);
    });

    test('IF progress clamps stage and pity count', () {
      final low = IfRouteProgress.fromJson({
        'stage': -1,
        'pityCount': -5,
        'declinedStage3': true,
      });
      final high = IfRouteProgress(stage: 9, pityCount: 4);

      expect(low.toJson(), {
        'stage': 0,
        'pityCount': 0,
        'declinedStage3': true,
      });
      expect(high.stage, 3);
    });
  });

  test('independent content models round trip without loss', () {
    final major = MajorPack(
      id: 'media_arts',
      nameZh: '媒体与艺术',
      nameEn: 'Media and Arts',
      techLabelZh: '创作',
      techLabelEn: 'Studio',
      coreCourseIds: ['MED101'],
      electiveCourseIds: ['ART202'],
      signatureEventTags: ['gallery'],
      starterHintZh: '先完成一件小作品。',
      starterHintEn: 'Complete a small project first.',
    );
    final item = CampusItem(
      id: 'camera',
      nameZh: '相机',
      nameEn: 'Camera',
      category: 'equipment',
      price: 180,
      flavorTextZh: '把校园的瞬间留下来。',
      statModifiers: const {'tech': 5, 'social': 2},
      unlockedChoiceTag: 'photo_choice',
      ifAffinityRouteId: 'if_media',
    );
    final choice = DialogueChoice(
      choiceId: 'take_photo',
      labelZh: '替大家拍照',
      requiredItemId: 'camera',
      requiredContactId: 'art_club',
      statDeltas: const {'social': 3},
      moneyDelta: -10,
      contactDelta: 2,
      grantItemId: 'group_photo',
      advanceIfRouteId: 'if_media',
      isIfHook: true,
      riskStat: 'social',
      riskBaseChance: .62,
      riskIfRouteId: 'vainglory',
      riskNearTextZh: '险些错过。',
      riskNearTextEn: 'It nearly slips away.',
      riskMissTextZh: '快门慢了一拍。',
      riskMissTextEn: 'The shutter is one beat late.',
      resultTextZh: '快门声让气氛轻松下来。',
    );
    final scene = DialogueScene(
      sceneId: 'gallery_evening',
      speakerNameZh: '林同学',
      expressionTag: 'smile',
      linesZh: const ['灯刚刚亮。', '要一起看看吗？'],
      choices: [choice],
    );

    expect(MajorPack.fromJson(jsonRoundTrip(major.toJson())).toJson(),
        major.toJson());
    final legacyMajor = Map<String, dynamic>.of(major.toJson())
      ..remove('techLabelEn')
      ..remove('starterHintEn');
    final restoredLegacyMajor = MajorPack.fromJson(legacyMajor);
    expect(restoredLegacyMajor.techLabelEn, major.techLabelZh);
    expect(restoredLegacyMajor.starterHintEn, major.starterHintZh);
    expect(CampusItem.fromJson(jsonRoundTrip(item.toJson())).toJson(),
        item.toJson());
    expect(DialogueScene.fromJson(jsonRoundTrip(scene.toJson())).toJson(),
        scene.toJson());
    expect(() => major.coreCourseIds.add('OTHER'), throwsUnsupportedError);
    expect(() => item.statModifiers['tech'] = 9, throwsUnsupportedError);
    expect(() => scene.choices.add(choice), throwsUnsupportedError);
  });

  group('AchievementTrack visibility', () {
    final track = AchievementTrack(
      id: 'academic_mastery',
      domain: 'academic',
      titleZh: '学业进阶',
      tiers: const [
        AchievementTier(
          level: 1,
          targetValue: 20,
          rewardDescZh: '解锁笔记本',
          unlockShopItemId: 'notebook',
        ),
        AchievementTier(
          level: 2,
          targetValue: 50,
          rewardDescZh: '解锁平板',
          unlockShopItemId: 'tablet',
        ),
        AchievementTier(
          level: 3,
          targetValue: 90,
          rewardDescZh: '解锁奖杯',
        ),
      ],
    );

    test('returns only the immediate tier when none are unlocked', () {
      expect(track.getVisibleNextTier(0)?.level, 1);
    });

    test('returns only the immediate tier in the middle', () {
      expect(track.getVisibleNextTier(1)?.level, 2);
      expect(track.getVisibleNextTier(2)?.level, 3);
    });

    test('returns null at the highest tier', () {
      expect(track.getVisibleNextTier(3), isNull);
    });

    test('does not skip a missing tier and round trips', () {
      final sparse = AchievementTrack(
        id: 'sparse',
        domain: 'hidden',
        titleZh: '隐藏路线',
        tiers: const [
          AchievementTier(
            level: 1,
            targetValue: 1,
            rewardDescZh: '第一档',
          ),
          AchievementTier(
            level: 3,
            targetValue: 3,
            rewardDescZh: '第三档',
          ),
        ],
        isHiddenUntilTriggered: true,
      );
      expect(sparse.getVisibleNextTier(1), isNull);
      expect(
        AchievementTrack.fromJson(jsonRoundTrip(track.toJson())).toJson(),
        track.toJson(),
      );
    });
  });
}
