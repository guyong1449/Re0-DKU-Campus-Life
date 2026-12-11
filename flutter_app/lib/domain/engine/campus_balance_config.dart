import 'dart:math' as math;

import 'campus_fallback_policy.dart';

export 'campus_social.dart'
    show
        CampusFriendPassiveBuff,
        CampusFriendPassiveKind,
        CampusFriendPassiveSnapshot,
        campusFriendPassiveBuffFor,
        isCampusFriendPassiveActive;

/// Centralized, single-source-of-truth balance configuration for DKU Campus Life.
///
/// Editing any number here automatically updates:
/// 1. Engine runtime calculations (`CampusRoguelikeEngine`, `applyDialogueChoice`,
///    `CampusWeeklyClassEngine`, `ItemModifierPipeline`).
/// 2. Frontend UI previews & stat summaries (`CampusStatPreviewEngine`,
///    `CampusOnboardingFlow`, `CampusRoguelikeDashboard`, `CampusDialogueOverlay`).
class CampusBalanceConfig {
  const CampusBalanceConfig._();

  static const int maxCoreStat = 9999;

  // ---------------------------------------------------------------------------
  // Action Energy Costs (行动基础精力消耗)
  // ---------------------------------------------------------------------------
  static const int lightActionEnergyCost = 12;
  static const int heavyActionEnergyCost = 18;
  static const int minActionEnergyCost = 2;
  static const int energyCapMaxBeforeAchievements = 130;

  static const int masteryTier1Threshold = 75;
  static const int masteryTier2Threshold = 90;
  static const int masteryTier1ThresholdFull = 150;
  static const int masteryTier2ThresholdFull = 300;
  static const int masteryTier1Discount = 2;
  static const int masteryAcademicResearchTier2Discount = 4;
  static const int masteryWorkTier2Discount = 3;

  static int masteryTier1ThresholdFor({required bool sprint}) =>
      sprint ? masteryTier1Threshold : masteryTier1ThresholdFull;

  static int masteryTier2ThresholdFor({required bool sprint}) =>
      sprint ? masteryTier2Threshold : masteryTier2ThresholdFull;

  // Weekly Action Fatigue Surcharge (全学期统一单周软疲劳：无周数硬开关，靠构筑与精通突破)
  static const int weeklyFatigueSoftThreshold = 6;
  static const int weeklyFatigueEnergyStep = 2;
  static const int weeklyFatigueSteepThreshold = 11;

  static const double courseWorkloadMidpoint = 3.5;
  static const double courseWorkloadSlope = 0.10;
  static const double courseWorkloadMinMultiplier = 0.80;
  static const double courseWorkloadMaxMultiplier = 1.20;

  static const int missedStudyFirstPenalty = 4;
  static const int missedStudyRepeatPenalty = 6;
  static const int gpaAcademicScaleMax = 360;
  static const double gpaMin = 2.0;
  static const double gpaMax = 4.0;
  static const double gpaRange = gpaMax - gpaMin;

  // ---------------------------------------------------------------------------
  // Action Base Gains (常规行动基础收益)
  // ---------------------------------------------------------------------------
  static const int standardStudyGain = 1;
  static const int sprintStudyGain = 3;
  static const int standardSocialGain = 1;
  static const int sprintSocialGain = 2;
  static const int standardWorkMoney = 45;
  static const int sprintWorkMoney = 90;

  static int baseStudyGain({required bool sprint}) =>
      sprint ? sprintStudyGain : standardStudyGain;

  static int baseSocialGain({required bool sprint}) =>
      sprint ? sprintSocialGain : standardSocialGain;

  static int baseWorkMoney({required bool sprint}) =>
      sprint ? sprintWorkMoney : standardWorkMoney;

  // Work & Side-Hustle Event Bonus Tiers (兼职/外快事件额外津贴，叠加在 baseWorkMoney 之上)
  static const int workEventLowKeyBonus = 5;
  static const int workEventSafeBonus = 10;
  static const int workEventRiskBonus = 25;
  static const int workEventPremiumSafeBonus = 20;
  static const int workEventPremiumRiskBonus = 45;
  static const int snackMealPrice = 18;
  static const int majorTripBudgetCost = 450;
  static const int sprintMajorExpenseCost = 260;
  static const int eventTinySpend = 12;
  static const int eventSmallSpend = 16;
  static const int eventMediumSpend = 25;
  static const int eventOutingSpend = 75;
  static const int eventDinnerSpend = 85;
  static const int eventGearSpend = 120;
  static const int eventSmallEarn = 15;
  static const int eventMediumEarn = 30;
  static const int extraEventAffinityGain = 4;
  static const double extraEventRiskBaseChance = 0.54;

  // ---------------------------------------------------------------------------
  // Meals & Rest Recovery (餐饮与休息恢复)
  // ---------------------------------------------------------------------------
  static const int breakfastMealPrice = 10;
  static const int canteenMealPrice = 15;
  static const int friendsMealPrice = 25;
  static const int mealRecoveryEnergy = 10;
  static const int mealRecoveryHintThreshold = 45;
  static const int lowEnergyWarningThreshold =
      CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold;
  static const int weeklyRecoveryMeals = 2;

  static const int deepRestMaxActions = 1;
  static const int normalRestBaseRecovery = 44;
  static const double exhaustedRecoveryRatio = 0.30;
  static const int exhaustedRecoveryFloor = 20;
  static const int wellRestedActionCount = 2;
  static const double normalRestRecoveryBaseFactor = 0.65;
  static const double normalRestRecoveryEnergyRatioSlope = 0.55;
  static const int intensiveResearchWeeklyActionsThreshold = 3;

  // ---------------------------------------------------------------------------
  // Campaign Pacing & Economy (周期节奏与经济)
  // ---------------------------------------------------------------------------
  static const int defaultStartingAcademic = 60;
  static const int defaultStartingTech = 20;
  static const int defaultStartingSocial = 30;
  static const int sprintFallEndWeek = 5;
  static const int interSchoolUnlockWeekSprint = 3;
  static const int interSchoolUnlockWeekFull = 4;
  static const int offCampusEventUnlockWeek = 2;
  static const int defaultStartingMoney = 150;
  static const int sessionAllowance = 100;
  static const int sprintStartingMoneyBonus = 60;
  static const int shopLockPrice = 25;
  static const int sprintCampaignWeeks = 7;
  static const int fullCampaignWeeks = 24;
  static const int sprintTransitionStartWeek = 8;
  static const int sprintTransitionEndWeek = 11;
  static const double sprintTransitionMultiplier = 0.75;

  // ---------------------------------------------------------------------------
  // Dialogue & Risk Scaling (对话选项与高风险倍率)
  // ---------------------------------------------------------------------------
  static const double sprintDialogueGainMultiplier = 1.5;
  static const double standardDialogueStatGainMultiplier = 0.38;
  static const double sprintDialogueStatGainMultiplier = 0.85;
  // Approved/Scheduled Event Social Scaling (固定/周常剧情事件的人际收益系数：人际横跨 4 类行动与绝大多数事件)
  static const double approvedSocialGainMultiplier = 0.65;
  static const double approvedSocialGainSprintMultiplier = 0.75;

  static const double approvedNearMissRewardMultiplier = 0.5;

  /// Centralized float-to-int mapping for positive stat calculations.
  static int resolvePositiveDelta(num raw) =>
      raw <= 0 ? 0 : math.max(1, raw.round());

  static int scalePositiveDelta(int rawGain, double multiplier) {
    if (rawGain <= 0 || multiplier <= 0) return 0;
    return resolvePositiveDelta(rawGain * multiplier);
  }

  static int scaleApprovedSocialGain(int rawGain, {required bool sprint}) {
    if (rawGain <= 0) return rawGain;
    final multiplier = sprint
        ? approvedSocialGainSprintMultiplier
        : approvedSocialGainMultiplier;
    return scalePositiveDelta(rawGain, multiplier).clamp(1, rawGain);
  }
  static const double riskSuccessGainMultiplier = 1.5;
  static const int riskSuccessClampMin = 4;
  static const int riskSuccessClampMax = 6;
  static const int riskNearMissEnergyPenalty = -2;
  static const int riskNearMissMoneyPenalty = -15;
  static const int riskMissEnergyPenalty = -4;
  static const int riskSuccessAffinityBonus = 2;

  static const int riskStatMidpoint = 50;
  static const double riskStatSlope = 0.005;
  static const int riskStatSoftCapStart = 100;
  static const double riskStatPostSoftCapSlope = 0.15;
  static const double riskStatEffectiveMax = 130.0;
  static const int riskHighEnergyThreshold = 75;
  static const double riskHighEnergyBonus = 0.08;
  static const int riskLowEnergyThreshold = 25;
  static const double riskLowEnergyPenalty = -0.12;
  static const int riskSupportMinLevel = 3;
  static const double riskSupportLevelBonus = 0.08;
  static const double riskChanceMin = 0.15;
  static const double riskChanceMax = 0.92;
  static const double riskNearMissBand = 0.18;
  static const int riskMoneyStatDivisor = 5;
  static const int riskMoneyStatMax = 100;
  static const double riskNearMissMaxCeiling = 0.98;

  // ---------------------------------------------------------------------------
  // Weekly Routine Class (每周例行课)
  // ---------------------------------------------------------------------------
  static const int weeklyClassLowEnergyThreshold = 20;
  static const int weeklyClassEnergyCost = 12;
  static const int weeklyClassLowEnergyCost = 8;
  static const int weeklyClassAskEnergyCost = 10;
  static const int weeklyClassAskLowEnergyCost = 6;
  static const int weeklyClassNotesGain = 1;
  static const int weeklyClassNotesExamGain = 2;
  static const int weeklyClassSprintNotesGain = 4;
  static const int weeklyClassSprintNotesExamGain = 5;
  static const int weeklyClassPracticeTechGain = 2;
  static const int weeklyClassPracticeExamTechGain = 2;
  static const int weeklyClassPracticeAcademicGain = 1;
  static const int weeklyClassSprintPracticeTechGain = 3;
  static const int weeklyClassSprintPracticeExamTechGain = 5;
  static const int weeklyClassSprintPracticeAcademicGain = 2;
  static const int weeklyClassAskAcademicGain = 1;
  static const int weeklyClassSprintAskAcademicGain = 2;
  static const int weeklyClassSprintAskSocialGain = 2;
  static const int weeklyClassAskSocialGain = 1;
  static const int weeklyClassAskAffinityGain = 3;
  static const int approvedFacultyAffinityGain = 5;
  static const int weeklyClassSkipAcademicPenalty = -2;
  static const int weeklyClassSkipWorkEnergyCost = 6;
  static const int weeklyClassSkipWorkMoneyGain = 30;
  static const int weeklyClassSkipSocialEnergyCost = 4;
  static const int weeklyClassSkipSocialGain = 2;
  static const int weeklyClassSkipSocialAffinityGain = 3;
  static const double weeklyClassNotesMultiplier = 1.15;
  static const int weeklyClassLabEnergyDiscount = 4;
  static const double weeklyClassLabRiskBonus = 0.06;
  static const double weeklyClassFacultyRiskBonus = 0.08;
  static const double weeklyClassRareTimetableDropChance = 0.05;
  static const double weeklyClassSupplyDropChance = 0.35;
}

/// Declarative starting-trait definition: initial stats + passive modifiers.
/// Changing any number here updates both engine math and onboarding UI copy.
class CampusTraitConfig {
  const CampusTraitConfig({
    required this.id,
    required this.nameEn,
    required this.nameZh,
    required this.initialAcademic,
    required this.initialEnergy,
    required this.initialTech,
    required this.initialSocial,
    required this.initialMoney,
    this.academicMultiplier = 1.0,
    this.techMultiplier = 1.0,
    this.socialMultiplier = 1.0,
    this.moneyMultiplier = 1.0,
    this.energyCostMultiplier = 1.0,
    this.socialCostMultiplier = 1.0,
    this.weekendRecoveryBonus = 0,
    this.energyMax = 100,
  });

  final String id;
  final String nameEn;
  final String nameZh;
  final int initialAcademic;
  final int initialEnergy;
  final int initialTech;
  final int initialSocial;
  final int initialMoney;
  final double academicMultiplier;
  final double techMultiplier;
  final double socialMultiplier;
  final double moneyMultiplier;
  final double energyCostMultiplier;
  final double socialCostMultiplier;
  final int weekendRecoveryBonus;
  final int energyMax;

  Map<String, int> get initialStatsMap => <String, int>{
        'academic': initialAcademic,
        'tech': initialTech,
        'social': initialSocial,
        'energy': initialEnergy,
        'money': initialMoney,
      };

  String get effectSummaryEn {
    final parts = <String>[];
    if (academicMultiplier != 1.0) {
      final pct = ((academicMultiplier - 1.0) * 100).round();
      parts.add('Academic actions ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (techMultiplier != 1.0) {
      final pct = ((techMultiplier - 1.0) * 100).round();
      parts.add('Major skill actions ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (socialMultiplier != 1.0) {
      final pct = ((socialMultiplier - 1.0) * 100).round();
      parts.add('Social actions ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (moneyMultiplier != 1.0) {
      final pct = ((moneyMultiplier - 1.0) * 100).round();
      parts.add('Work income ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (energyMax != 100) {
      parts.add('$energyMax max energy');
    }
    if (weekendRecoveryBonus != 0) {
      parts.add(
          'weekend recovery ${weekendRecoveryBonus > 0 ? '+' : ''}$weekendRecoveryBonus');
    }
    if (socialCostMultiplier != 1.0) {
      final pct = ((socialCostMultiplier - 1.0) * 100).round();
      parts.add('Social costs $pct%');
    }
    return parts.join(' · ');
  }

  String get effectSummaryZh {
    final parts = <String>[];
    if (academicMultiplier != 1.0) {
      final pct = ((academicMultiplier - 1.0) * 100).round();
      parts.add('学业行动 ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (techMultiplier != 1.0) {
      final pct = ((techMultiplier - 1.0) * 100).round();
      parts.add('专业技能行动 ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (socialMultiplier != 1.0) {
      final pct = ((socialMultiplier - 1.0) * 100).round();
      parts.add('人际行动 ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (moneyMultiplier != 1.0) {
      final pct = ((moneyMultiplier - 1.0) * 100).round();
      parts.add('打工收益 ${pct >= 0 ? '+' : ''}$pct%');
    }
    if (energyMax != 100) {
      parts.add('精力上限 $energyMax');
    }
    if (weekendRecoveryBonus != 0) {
      parts.add(
          '周末多回 ${weekendRecoveryBonus > 0 ? '$weekendRecoveryBonus' : '$weekendRecoveryBonus'}');
    }
    if (socialCostMultiplier != 1.0) {
      final pct = ((socialCostMultiplier - 1.0) * 100).round();
      parts.add('人际消费 $pct%');
    }
    return parts.join('，');
  }
}

const campusTraitConfigs = <String, CampusTraitConfig>{
  'perfect_gpa': CampusTraitConfig(
    id: 'perfect_gpa',
    nameEn: 'GPA Focused',
    nameZh: '满绩梦',
    initialAcademic: 70,
    initialEnergy: 60,
    initialTech: 20,
    initialSocial: 30,
    initialMoney: CampusBalanceConfig.defaultStartingMoney,
    academicMultiplier: 1.15,
  ),
  'tech_lover': CampusTraitConfig(
    id: 'tech_lover',
    nameEn: 'Tech Enthusiast',
    nameZh: '技术党',
    initialAcademic: 60,
    initialEnergy: 64,
    initialTech: 30,
    initialSocial: 30,
    initialMoney: CampusBalanceConfig.defaultStartingMoney,
    techMultiplier: 1.15,
  ),
  'have_fun': CampusTraitConfig(
    id: 'have_fun',
    nameEn: 'Enjoy Campus Life',
    nameZh: '耍起耍起',
    initialAcademic: 55,
    initialEnergy: 78,
    initialTech: 20,
    initialSocial: 30,
    initialMoney: CampusBalanceConfig.defaultStartingMoney,
    energyMax: 110,
    weekendRecoveryBonus: 8,
  ),
  'popular_maybe': CampusTraitConfig(
    id: 'popular_maybe',
    nameEn: 'People Person',
    nameZh: '好像很受欢迎？',
    initialAcademic: 60,
    initialEnergy: 70,
    initialTech: 20,
    initialSocial: 40,
    initialMoney: CampusBalanceConfig.defaultStartingMoney,
    socialCostMultiplier: 0.75,
  ),
};

const campusDefaultTraitConfig = CampusTraitConfig(
  id: 'default',
  nameEn: 'Balanced',
  nameZh: '均衡',
  initialAcademic: 60,
  initialEnergy: 66,
  initialTech: 20,
  initialSocial: 30,
  initialMoney: CampusBalanceConfig.defaultStartingMoney,
);

CampusTraitConfig campusTraitConfigFor(String traitId) {
  if (traitId == campusDefaultTraitConfig.id) return campusDefaultTraitConfig;
  final config = campusTraitConfigs[traitId];
  if (config == null) {
    CampusFallbackPolicy.failMissingConfig(
      'balance.traitId',
      'Unknown traitId "$traitId"',
    );
  }
  return config;
}

/// Declarative seasonal-plan modifier table.
class CampusSeasonPlanConfig {
  const CampusSeasonPlanConfig({
    required this.id,
    this.academicMultiplier = 1.0,
    this.techMultiplier = 1.0,
    this.socialMultiplier = 1.0,
    this.moneyMultiplier = 1.0,
    this.energyCostMultiplier = 1.0,
    this.restRecoveryBonus = 0,
    this.activeIfStage2Chance,
  });

  final String id;
  final double academicMultiplier;
  final double techMultiplier;
  final double socialMultiplier;
  final double moneyMultiplier;
  final double energyCostMultiplier;
  final int restRecoveryBonus;
  final double? activeIfStage2Chance;
}

const campusSeasonPlanConfigs = <String, CampusSeasonPlanConfig>{
  'want_gpa': CampusSeasonPlanConfig(
    id: 'want_gpa',
    academicMultiplier: 1.20,
  ),
  'grind_hard': CampusSeasonPlanConfig(
    id: 'grind_hard',
    techMultiplier: 1.25,
  ),
  'play_hard': CampusSeasonPlanConfig(
    id: 'play_hard',
    socialMultiplier: 1.25,
  ),
  'make_money': CampusSeasonPlanConfig(
    id: 'make_money',
    moneyMultiplier: 1.50,
  ),
  'take_rest': CampusSeasonPlanConfig(
    id: 'take_rest',
    energyCostMultiplier: 0.85,
    restRecoveryBonus: 8,
  ),
  'bored_of_routine': CampusSeasonPlanConfig(
    id: 'bored_of_routine',
    activeIfStage2Chance: 0.95,
  ),
};

/// Spark, Task Board & Drop Rates (火花、任务板与掉落系统)
class CampusSparkAndTaskBalance {
  const CampusSparkAndTaskBalance._();

  static const int normalSlotCount = 4;
  static const int paidRefreshCost = 25;
  static const double baseDropChance = 0.35;
  static const double rareDropChance = 0.18;
  static const double surpriseDropChance = 0.08;
  static const double surpriseRareChance = 0.10;
  static const int dailyDropPityMisses = 2;
  static const int researchTaskUnlockWeek = 3;
  static const int rareLockedTaskUnlockWeekSprint = 3;
  static const int rareLockedTaskUnlockWeekFull = 5;
  static const double rareLockedTaskChance = 0.45;

  static const double baseInspirationChance = 0.20;
  static const double wellRestedInspirationBonus = 0.15;
  /// 绝地反击（Clutch Comeback）精力阈值与加成
  static const int lowEnergyAdrenalineThreshold = 30;
  static const double lowEnergyAdrenalineBonus = 0.08;
  static const double comboInspirationBonus = 0.03;
  static const int maxFlowCombo = 6;
  static const int weeklyRestFlowComboDecay = 3;
  static const int flowComboMultiplierThreshold = 2;
  static const double flowComboMultiplierPerStack = 0.05;
  static const double sparkMissStreakBonus = 0.07;
  static const int maxSparkMissStreak = 4;
  static const int sparkHardPityStreak = 4;
  static const double baseSparkMultiplier = 1.50;
  static const double overflowChanceToMultiplierRatio = 1.00;
  static const double maxSparkMultiplier = double.infinity;

  static const int commonLockedTaskReward = 4;
  static const int rareLockedTaskReward = 8;
  static const int taskComboStatPerStack = 1;
  static const int taskComboStatStacksPerPoint = 3;
  static const int taskComboMoneyPerStack = 5;
  static const int taskMoneyRewardUnit = 10;
  static const int baseSparkEnergyRecovery = 1;
  static const int flowComboEnergyRecoveryTier1Threshold = 2;
  static const int flowComboEnergyRecoveryTier1Bonus = 1;
  static const int flowComboEnergyRecoveryTier2Threshold = 4;
  static const int flowComboEnergyRecoveryTier2Bonus = 2;
  static const int flowComboEnergyRecoveryTier3Threshold = 6;
  static const int flowComboEnergyRecoveryTier3Bonus = 3;
  static const int flowComboMilestoneFirst = 3;
  static const int flowComboMilestoneSecond = 6;
  static const int flowComboMilestoneEnergyReward = 3;
  static const int flowComboMilestoneMoneyReward = 30;
  static const int lowEnergySparkRecoveryBonus = 1;
}

/// Equipment & Item Modifier Caps (装备词条与商店修饰上限)
class CampusModifierCaps {
  const CampusModifierCaps._();

  static const int maxEquippedItems = 3;
  static const int statPercentCap = 150;
  static const int performanceChancePercentCap = 60;
  static const int riskChancePercentCap = 20;
  static const double totalRiskChanceBonusCap = 0.20;
  static const int crossMajorWeightPercentCap = 60;
  static const int moneyGainPercentCap = 100;
  static const int energyCostReductionPercentCap = 70;
  static const int socialCostReductionPercentCap = 75;
  static const int shopDiscountPercentCap = 30;
  static const int lowEnergySparkThreshold =
      CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold;
  static const int sparkEnergyRecoveryCap = 22;
  static const int sparkMoneyBonusCap = 35;
  static const int restBonusCap = 30;
  static const double ifAffinityPerItem = 0.15;
  static const double ifAffinityBonusCap = 0.45;
  static const int shopRestockPrice = 20;
  static const int shopMaxOffersPerRefresh = 3;
  static const int shopMaxRestocksPerWeek = 2;
  static const int shopSecondRestockSprintWeek = 3;
  static const int shopSecondRestockCampaignWeek = 6;
  static const int performanceChanceDivisor = 200;
  static const int opportunityWeightMultiplierFactor = 3;
  static const int shopOfferBaseWeight = 100;
  static const int shopOfferTraitMatchBonus = 25;
  static const int shopOfferSeasonPlanMatchBonus = 20;
  static const int shopRaritySprintEarlyMaxWeek = 2;
  static const int shopRaritySprintMidMaxWeek = 5;
  static const int shopRarityFullEarlyMaxWeek = 5;
  static const int shopRarityFullMidMaxWeek = 9;
  static const int shopRarityFullLateMaxWeek = 14;
  static const Map<String, int> shopItemUnlockWeeksSprint = <String, int>{
    'dual_core_schedule': 3,
    'pomodoro_timer': 1,
    'electric_scooter': 2,
    'neck_massager': 3,
    'gan_fast_charger': 4,
  };
  static const Map<String, int> shopItemUnlockWeeksFull = <String, int>{
    'pomodoro_timer': 2,
    'time_block_planner': 4,
    'dual_core_schedule': 8,
    'electric_scooter': 9,
    'neck_massager': 10,
    'gan_fast_charger': 11,
  };
}

/// Cross-Run Achievement Bonuses (跨局成就加成)
class CampusAchievementBalance {
  const CampusAchievementBalance._();

  static const int academicSparkPerTier = 2;
  static const int academicSparkCap = 10;
  static const int researchSparkPerTier = 8;
  static const int researchSparkCap = 40;
  static const int socialRiskPerTier = 2;
  static const int socialRiskCap = 8;
  static const int shopDiscountPerTier = 3;
  static const int shopDiscountCap = 12;
  static const int energyMaxPerTier = 4;
  static const int energyMaxCap = 16;
  static const int rareDropPerTier = 2;
  static const int rareDropCap = 10;
  static const int startingMoneyPerTier = 15;
  static const int startingMoneyCap = 75;
  static const int restRecoveryPerTier = 3;
  static const int restRecoveryCap = 15;
  static const int workAndTaskBonusPerTier = 3;
  static const int workAndTaskBonusCap = 15;
}

/// Social Network & Familiarity Thresholds (人际关系与好感度等级阈值)
class CampusNetworkBalance {
  const CampusNetworkBalance._();

  static const List<int> levelThresholds = <int>[0, 10, 20, 30, 40, 70, 100];
  static const List<int> milestoneLevels = <int>[1, 2, 3, 4];
  static const int maxLevel = 6;
  static const int defaultInteractionPoints = 10;
  static const int boostedInteractionPoints = 15;
  static const int maxCrushTargets = 3;
  static const int defaultRomancePartnerLimit = 1;
  static const int maxRomancePartnerLimit = 3;
  static const int referralTriggerLevel = 3;
  static const int passiveBuffMinLevel = 3;
  static const int friendAcademicPercent = 8;
  static const int friendTechPercent = 8;
  static const int friendSocialPercent = 8;
  static const int friendWorkMoneyPercent = 10;
  static const int friendRestRecoveryBonus = 4;
  static const int friendSocialCostReductionPercent = 10;
  static const int extraFriendPercent = 6;
  static const int maxFriendStatPercent = 16;
  static const int maxFriendMoneyPercent = 16;

  static int levelForPoints(int points) {
    var level = 0;
    for (var i = 1; i < levelThresholds.length; i++) {
      if (points >= levelThresholds[i]) level = i;
    }
    return level;
  }
}

/// Ending Thresholds (结局判定阈值：24 周完整局 vs 7 周快局)
class CampusEndingBalance {
  const CampusEndingBalance._();

  static const int academicMinFull = 100;
  static const int academicMinSprint = 60;

  static const int academicPeakFull = 420;
  static const int academicPeakSprint = 210;

  static const int techPeakFull = 360;
  static const int techPeakSprint = 140;

  static const int careerTechFull = 260;
  static const int careerTechSprint = 110;
  static const int careerSocialFull = 260;
  static const int careerSocialSprint = 110;

  static const int socialPeakFull = 440;
  static const int socialPeakSprint = 200;
  static const int danceHallMinLifeActionsFull = 16;
  static const int danceHallMinLifeActionsSprint = 7;
  static const int danceHallMinLifeActions = danceHallMinLifeActionsFull;

  static const int tycoonMinMoneyFull = 8000;
  static const int tycoonMinMoneySprint = 4000;
  static const int tycoonMinTotalEarnedFull = 10000;
  static const int tycoonMinTotalEarnedSprint = 5000;
  static const int tycoonMinMoney = tycoonMinMoneyFull;
  static const int tycoonMinTotalEarned = tycoonMinTotalEarnedFull;

  static const int brokeMaxMoney = 80;
  static const int brokeMinTotalEarnedFull = 800;
  static const int brokeMinTotalEarnedSprint = 400;
  static const int brokeMinTotalEarned = brokeMinTotalEarnedFull;

  static const int unresolvableMaxAcademicFull = 90;
  static const int unresolvableMaxAcademicSprint = 50;

  static const int wandererLightMoneyThreshold = 600;
  static const int endingMemoryBonusCap = 20;
  static const int crushMaxLevel = 3;
  static const int compositeBaseScore = 10;
  static const int compositeRomanceBaseBonus = 15;
  static const int compositeRomanceLevelOffset = 3;
  static const int compositeRomancePointsPerLevel = 20;
  static const int compositeRomanceLevelBonusCap = 60;
  static const int compositeNormalizedExcessMax = 80;
  static const int compositeActionShareWeight = 25;
  static const int compositeCareerDualPeakBonus = 10;
}

/// IF Route Thresholds & Pacing Gates (IF 路线数值高/低线、计数、精力与周次统一配置)
class CampusIfRouteBalance {
  const CampusIfRouteBalance._();

  static const int maxStage = 3;
  static const double lowEnergyHookWeightMultiplier = 1.20;

  // Stage week gates (24w full; scaled proportionally for 7w sprint)
  static const int stage1MinWeekFull = 2;
  static const int stage1MaxWeekFull = 20;
  static const int stage2MinWeekFull = 6;
  static const int stage3MinWeekFull = 14;

  // Stage trigger probabilities
  static const double stage1BaseTriggerChance = 0.42;
  static const double stage1PityTriggerBonus = 0.15;
  static const double stage1LowEnergyTriggerBonus = 0.20;
  static const double stage1PlannerTriggerBonus = 0.35;
  static const double stage2BaseTriggerChance = 0.85;
  static const double stage2PlannerTriggerChance = 0.97;

  // Planner upgrade pacing thresholds
  static const int plannerAcademicMinSlot = 4;
  static const int plannerAcademicRecordMaxEnergy = 45;
  static const int plannerAcademicMinExtraPerWeek = 1;
  static const int plannerLeisureRecordMinEnergy = 75;
  static const int plannerGreedMaxEnergy = 40;
  static const int plannerGreedMinWeeks = 1;
  static const int plannerSlothMinEnergy = 80;
  static const int plannerSlothMinLeisureTotal = 2;

  // Pride IF
  static const int prideStage1AcademicFull = 120;
  static const int prideStage1AcademicSprint = 80;
  static const int prideStage1MinCount = 1;
  static const int prideStage3AcademicFull = 320;
  static const int prideStage3AcademicSprint = 150;
  static const int prideStage3MaxSocialFull = 260;
  static const int prideStage3MaxSocialSprint = 120;
  static const int prideStage3AcademicLeadFull = 80;
  static const int prideStage3AcademicLeadSprint = 35;

  // Greed IF
  static const int greedStage1AcademicOnlyWeeks = 2;
  static const int greedStage1MinCount = 1;
  static const int greedStage3AcademicFull = 300;
  static const int greedStage3AcademicSprint = 140;
  static const int greedStage3TechFull = 260;
  static const int greedStage3TechSprint = 115;
  static const int greedStage3MaxEnergy = 50;

  // Sloth IF
  static const int slothStage1SingleActivityCount = 2;
  static const int slothStage1TotalCount = 3;
  static const int slothStage1MaxEnergy = 50;
  static const int slothStage3MinTotal = 4;
  static const int slothStage3MaxAcademicFull = 260;
  static const int slothStage3MaxAcademicSprint = 120;
  static const int slothStage3OverrideTotal = 6;

  // Vainglory IF
  static const int vaingloryStage1MinTotal = 1;
  static const int vaingloryStage3SingleTrackCount = 2;
  static const int vaingloryStage3TotalCount = 3;

  // Gluttony IF
  static const int gluttonyStage1SeniorMinLevel = 2;
  static const int gluttonyStage1MinImitation = 1;
  static const int gluttonyStage3MinTotal = 2;

  // Wrath IF
  static const int wrathStage1NegativeStreak = 2;
  static const int wrathStage1MinCount = 1;
  static const int wrathStage3MinCount = 2;
  static const int wrathStage3MaxSocialFull = 300;
  static const int wrathStage3MaxSocialSprint = 120;
  static const int wrathStage3OverrideCount = 3;

  // Envy IF
  static const int envyStage1MinCount = 1;
  static const int envyStage2MinLv2Contacts = 1;
  static const int envyStage3MinLv3Contacts = 1;
  static const int envyStage3FallbackLv2Contacts = 2;
  static const int envyStage3FallbackMinCount = 2;

  // Advent
  static const int adventStage1MinCount = 1;
  static const int adventStage1TechFull = 95;
  static const int adventStage1TechSprint = 65;
  static const int adventStage3MinCount = 2;
  static const int adventStage3TechAltMinCount = 1;
  static const int adventStage3TechFull = 280;
  static const int adventStage3TechSprint = 125;

  // Galaxy Railway
  static const int galaxyStage1MaxEnergy = 48;
  static const int galaxyStage1MinCount = 1;
  static const int galaxyStage3MinCount = 2;

  // Esports
  static const int esportsStage1MinCount = 1;
  static const int esportsStage3MinTotal = 2;
  static const int esportsStage3RoommateMinLevel = 1;

  // Wanderer
  static const int wandererStage1MinCount = 2;
  static const int wandererStage1SocialAltMinCount = 1;
  static const int wandererStage1SocialFull = 110;
  static const int wandererStage1SocialSprint = 65;
  static const int wandererStage3MinCount = 2;
}

