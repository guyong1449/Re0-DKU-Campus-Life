part of 'campus_task_board.dart';

class CampusTaskTemplate {
  const CampusTaskTemplate({
    required this.id,
    required this.actionId,
    required this.titleZh,
    required this.titleEn,
    required this.detailZh,
    required this.detailEn,
    required this.rarity,
    this.rewardStat,
    this.rewardAmount = 0,
  });

  final String id;
  final String actionId;
  final String titleZh;
  final String titleEn;
  final String detailZh;
  final String detailEn;
  final CampusItemRarity rarity;
  final String? rewardStat;
  final int rewardAmount;

  CampusActivityDomain get activityDomain =>
      campusActivityDomainFor(actionId);
}

const campusTaskTemplates = <String, CampusTaskTemplate>{
  'weekly_class': CampusTaskTemplate(
    id: 'weekly_class',
    actionId: 'class',
    titleZh: '认真上一节主课',
    titleEn: 'Finish a core class',
    detailZh: '课程行动 ×1',
    detailEn: 'Class action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'academic',
  ),
  'weekly_research': CampusTaskTemplate(
    id: 'weekly_research',
    actionId: 'research',
    titleZh: '推进一轮实验',
    titleEn: 'Advance an experiment',
    detailZh: '科研行动 ×1',
    detailEn: 'Research action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'tech',
  ),
  'weekly_social': CampusTaskTemplate(
    id: 'weekly_social',
    actionId: 'social',
    titleZh: '找朋友聊一会儿',
    titleEn: 'Catch up with someone',
    detailZh: '社交行动 ×1',
    detailEn: 'Social action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
  ),
  'weekly_meal': CampusTaskTemplate(
    id: 'weekly_meal',
    actionId: 'meal',
    titleZh: '好好吃顿饭',
    titleEn: 'Make time for a meal',
    detailZh: '用餐行动 ×1',
    detailEn: 'Meal action ×1',
    rarity: CampusItemRarity.common,
  ),
  'weekly_work': CampusTaskTemplate(
    id: 'weekly_work',
    actionId: 'work',
    titleZh: '去值一班岗',
    titleEn: 'Take a campus shift',
    detailZh: '打工行动 ×1',
    detailEn: 'Work action ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'money',
  ),
  'weekly_life': CampusTaskTemplate(
    id: 'weekly_life',
    actionId: 'life',
    titleZh: '出去逛逛放松',
    titleEn: 'Head out for a break',
    detailZh: '校园生活 ×1',
    detailEn: 'Campus life ×1',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
  ),
  'common_print_run': CampusTaskTemplate(
    id: 'common_print_run',
    actionId: 'class',
    titleZh: '截止前交定稿',
    titleEn: 'Submit final draft',
    detailZh: '普通补给开启 · 学业 +${CampusSparkAndTaskBalance.commonLockedTaskReward}',
    detailEn: 'Common supply · Academic +${CampusSparkAndTaskBalance.commonLockedTaskReward}',
    rarity: CampusItemRarity.common,
    rewardStat: 'academic',
    rewardAmount: CampusSparkAndTaskBalance.commonLockedTaskReward,
  ),
  'common_meal_intro': CampusTaskTemplate(
    id: 'common_meal_intro',
    actionId: 'meal',
    titleZh: '约饭认识新朋友',
    titleEn: 'Meal & new friend',
    detailZh: '普通补给开启 · 人际 +${CampusSparkAndTaskBalance.commonLockedTaskReward}',
    detailEn: 'Common supply · Social +${CampusSparkAndTaskBalance.commonLockedTaskReward}',
    rarity: CampusItemRarity.common,
    rewardStat: 'social',
    rewardAmount: CampusSparkAndTaskBalance.commonLockedTaskReward,
  ),
  'rare_gpu_night': CampusTaskTemplate(
    id: 'rare_gpu_night',
    actionId: 'research',
    titleZh: '趁机跑一轮实验',
    titleEn: 'Run an idle-node job',
    detailZh: '稀有道具开启 · 技能 +${CampusSparkAndTaskBalance.rareLockedTaskReward}',
    detailEn: 'Rare item · Skill +${CampusSparkAndTaskBalance.rareLockedTaskReward}',
    rarity: CampusItemRarity.rare,
    rewardStat: 'tech',
    rewardAmount: CampusSparkAndTaskBalance.rareLockedTaskReward,
  ),
  'rare_audit_session': CampusTaskTemplate(
    id: 'rare_audit_session',
    actionId: 'class',
    titleZh: '旁听跨专业课',
    titleEn: 'Cross-major audit',
    detailZh: '稀有道具开启 · 学业 +${CampusSparkAndTaskBalance.rareLockedTaskReward}',
    detailEn: 'Rare item · Academic +${CampusSparkAndTaskBalance.rareLockedTaskReward}',
    rarity: CampusItemRarity.rare,
    rewardStat: 'academic',
    rewardAmount: CampusSparkAndTaskBalance.rareLockedTaskReward,
  ),
};
