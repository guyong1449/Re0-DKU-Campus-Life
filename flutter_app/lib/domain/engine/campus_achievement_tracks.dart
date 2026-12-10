import '../models/campus_achievement.dart';
import 'campus_achievement_bonuses.dart' show AchievementBonusKind;
import 'campus_copy_config.dart' show CampusAchievementCopyCatalog, CampusTerms;

final _achievementTracksWithTargets = <AchievementTrack>[
  _tieredTrack(
    'academic_evergreen',
    'academic',
    '学海常青',
    [75, 88, 96, 100],
    hiddenTargets: [130, 175, 230, 300, 380, 460],
  ),
  _tieredTrack(
    'deadline_master',
    'academic',
    '压线交卷',
    [2, 5, 10, 18, 28],
    hiddenTargets: [42, 60, 85, 120, 160],
  ),
  _tieredTrack(
    'code_sleepless',
    'tech',
    '代码不眠夜',
    [50, 75, 90, 100],
    hiddenTargets: [130, 175, 230, 290, 360, 440],
  ),
  _tieredTrack(
    'full_stack_generalist',
    'tech',
    '全栈多面手',
    [2, 4, 8, 12, 18],
    hiddenTargets: [26, 36, 50, 68, 90],
  ),
  _tieredTrack(
    'campus_popularity',
    'social',
    '呼朋引伴',
    [60, 80, 95],
    hiddenTargets: [125, 170, 225, 290, 370, 480],
  ),
  _tieredTrack(
    'dayuwan_regular',
    'social',
    '大渔湾常客',
    [2, 6, 14, 24, 36],
    hiddenTargets: [52, 72, 100, 135, 180],
  ),
  _tieredTrack(
    'money_maker',
    'wealth',
    '勤工俭学',
    [1, 300, 1200, 3500],
    hiddenTargets: [6500, 12000, 20000, 35000, 60000, 100000],
  ),
  _tieredTrack(
    'shop_regular',
    'wealth',
    '小卖部常客',
    [2, 6, 14, 26, 40],
    hiddenTargets: [60, 85, 120, 165, 220],
  ),
  _tieredTrack(
    'dorm_mushroom',
    'life',
    '宿舍长蘑菇',
    [2, 5, 10, 18, 28],
    hiddenTargets: [42, 60, 85, 115, 150],
  ),
  _tieredTrack(
    'treasure_bag',
    'collection',
    '百宝袋',
    [3, 8, 16, 26, 38],
    hiddenTargets: [43, 47, 51, 54],
  ),
  _tieredTrack(
    'parallel_self',
    'endings',
    '平行世界的我',
    [1, 3, 6, 10, 16],
    hiddenTargets: [17, 18, 19, 20],
  ),
  _tieredTrack(
    'study_checkin',
    'academic',
    '课堂打卡',
    [3, 8, 16, 28, 45],
    hiddenTargets: [70, 100, 140, 190, 260],
  ),
  _tieredTrack(
    'research_progress',
    'tech',
    '科研推进',
    [2, 6, 14, 24, 38],
    hiddenTargets: [58, 85, 120, 165, 220],
  ),
  _tieredTrack(
    'campus_life_regular',
    'life',
    '校园生活家',
    [3, 8, 16, 28, 45],
    hiddenTargets: [70, 100, 140, 190, 260],
  ),
  _tieredTrack(
    'event_handler',
    'life',
    '临场应对',
    [3, 8, 16, 28, 45],
    hiddenTargets: [70, 100, 140, 190, 260],
  ),
  _tieredTrack(
    'first_equipment',
    'collection',
    '装备上阵',
    [1],
    hiddenTargets: [5, 12, 25, 45, 75],
  ),
  _tieredTrack(
    'inspiration_combo',
    'tech',
    '${CampusTerms.spark} 迸发',
    [2, 6, 14, 24, 36],
    hiddenTargets: [54, 78, 110, 150, 200],
  ),
  _tieredTrack(
    'hidden_spark',
    'endings',
    '初窥异象',
    [1],
    hiddenTargets: [2, 4, 6, 8, 10, 11],
    isHiddenUntilTriggered: true,
  ),
  _tieredTrack(
    'route_walker',
    'endings',
    '多线行者',
    [3, 6, 10],
    hiddenTargets: [11],
    isHiddenUntilTriggered: true,
  ),
  _tieredTrack(
    'attendance_streak',
    'academic',
    '准点出勤',
    [2, 4, 7, 12, 18],
    hiddenTargets: [20, 22, 24],
  ),
  _tieredTrack(
    'credit_collector',
    'academic',
    '广博选课',
    [3, 6, 12, 20, 30],
    hiddenTargets: [36, 44, 52],
  ),
  _tieredTrack(
    'lab_marathon',
    'tech',
    '实验室常客',
    [2, 6, 12, 20, 32],
    hiddenTargets: [48, 68, 95, 130, 175],
  ),
  _tieredTrack(
    'gpu_hunter',
    'tech',
    '夜间算力',
    [2, 5, 9, 15, 24],
    hiddenTargets: [36, 52, 72, 100, 135],
  ),
  _tieredTrack(
    'social_circle',
    'social',
    '校园熟面孔',
    [2, 5, 9, 14, 20],
    hiddenTargets: [24, 28, 32],
  ),
  _tieredTrack(
    'heartbeats',
    'social',
    '心动时刻',
    [8, 18, 32, 52, 80],
    hiddenTargets: [100, 130, 165, 200],
  ),
  _tieredTrack(
    'savvy_shopper',
    'wealth',
    '会过日子',
    [2, 6, 12, 22, 35],
    hiddenTargets: [52, 75, 105, 145, 195],
  ),
  _tieredTrack(
    'energy_manager',
    'life',
    '作息有度',
    [2, 5, 10, 16, 24],
    hiddenTargets: [36, 52, 72, 100, 135],
  ),
  _tieredTrack(
    'rare_collector',
    'collection',
    '稀有图鉴',
    [2, 5, 9, 14, 20],
    hiddenTargets: [21, 22, 23],
  ),
  _tieredTrack(
    'gear_catalog',
    'collection',
    '装备图鉴',
    [2, 5, 9, 14, 20],
    hiddenTargets: [23, 26, 29, 32],
  ),
  _tieredTrack(
    'seven_week_explorer',
    'endings',
    'Session 旅人',
    [1, 2, 3, 5, 7],
    hiddenTargets: [9, 11, 13, 15, 18, 20],
  ),
];

AchievementTrack _tieredTrack(
  String id,
  String domain,
  String title,
  List<int> targets, {
  List<int> hiddenTargets = const [],
  bool isHiddenUntilTriggered = false,
}) =>
    AchievementTrack(
      id: id,
      domain: domain,
      titleZh: title,
      isHiddenUntilTriggered: isHiddenUntilTriggered,
      tiers: [
        for (final (index, target) in targets.indexed)
          AchievementTier(
            level: index + 1,
            targetValue: target,
          ),
        for (final (index, target) in hiddenTargets.indexed)
          AchievementTier(
            level: targets.length + index + 1,
            targetValue: target,
            isHidden: true,
          ),
      ],
    );

final campusAchievementTracks = List<AchievementTrack>.unmodifiable([
  for (final track in _achievementTracksWithTargets) _withRealRewards(track),
]);

AchievementTrack _withRealRewards(AchievementTrack track) {
  final kind = AchievementBonusKind.forTrack(track.id)!;
  final (en, zh) = kind.label(kind.perTier);
  final titleZh = CampusAchievementCopyCatalog.of(track.id).titleZh;
  return AchievementTrack(
    id: track.id,
    domain: track.domain,
    titleZh: titleZh,
    isHiddenUntilTriggered: track.isHiddenUntilTriggered,
    tiers: [
      for (final tier in track.tiers)
        AchievementTier(
          level: tier.level,
          targetValue: tier.targetValue,
          rewardDescZh: zh,
          rewardDescEn: en,
          unlockShopItemId: tier.unlockShopItemId,
          isHidden: tier.isHidden,
        ),
    ],
  );
}

String campusAchievementTitleEn(String id) => CampusAchievementCopyCatalog.of(id).titleEn;

final campusAchievementTracksById = Map<String, AchievementTrack>.unmodifiable({
  for (final track in campusAchievementTracks) track.id: track,
});
