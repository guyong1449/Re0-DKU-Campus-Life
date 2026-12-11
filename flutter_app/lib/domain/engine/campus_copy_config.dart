import 'dart:convert';

import 'campus_balance_config.dart';
import 'campus_character_rosters.dart' show CampusClassmateRoster;
import 'campus_fallback_policy.dart';
import 'campus_metadata.g.dart';

export 'campus_character_rosters.dart'
    show
        CampusClassmateIdentity,
        CampusClassmateRoster,
        CampusFacultyRoster,
        CampusNpcHeritage;

part 'campus_milestone_copy.dart';

/// Single source of truth for core UI terms reused across engine copy and widgets.
class CampusTerms {
  static const lowEnergyWeekEnded =
      ('Low energy · Week ended', '精力耗尽 · 本周已结束');

  const CampusTerms._();

  static const String spark = 'Spark';
  static const String bounceBack = 'Bounce Back';
  static const String hit = 'Combo';
  static const String study = 'Study';
  static const String research = 'Research';
  static const String social = 'Social';
  static const String energy = 'Energy';
  static const String money = 'Money';
  static const String club = 'Club';
  static const String life = 'Life';
  static const String work = 'Work';
  static const String foodRest = 'Food / Rest';
  static const String keyChoice = 'Key Choice';

  static const String use = 'USE';
  static const String gotIt = 'Got it';
  static const String close = 'Close';
  static const String continueAction = 'Continue';
  static const String stats = 'Stats';
  static const String wellRested = 'Well Rested';
  static const String weeklyShop = 'Weekly Shop';
  static const String item = 'Item';
  static const String cost = 'Cost';
  static const String success = 'Success';
  static const String closeCall = 'Close call';
  static const String missed = 'Missed';
  static const String completed = 'Completed';
  static const String collected = 'Collected';
  static const String academic = 'Academic';
  static const String skill = 'Skill';
  static const String affinity = 'Affinity';

  static const List<String> classmateRolePresetsZh = [
    '室友',
    '朋友',
    '同班同学',
    '自习同学',
    '科研搭档',
    '社团同学',
    '学长/学姐',
  ];
  static const List<String> classmateRolePresetsEn = [
    'Roommate',
    'Friend',
    'Classmate',
    'Study partner',
    'Research partner',
    'Club mate',
    'Senior',
  ];
  static const String classmateRoleHintEn = 'e.g. Lab mate';
  static const String classmateRoleHintZh = '例如：实验室同学';

  static String hitProgress(int combo, {int? pct, bool showCycleMax = false}) {
    final target = showCycleMax ||
            combo >= CampusSparkAndTaskBalance.flowComboMilestoneFirst
        ? CampusSparkAndTaskBalance.flowComboMilestoneSecond
        : CampusSparkAndTaskBalance.flowComboMilestoneFirst;
    final base = '$hit $combo/$target';
    return combo > 0 && pct != null && pct > 0 ? '$base +$pct%' : base;
  }
}

/// Single source of truth for Spark / Bounce Back / Combo explanatory copy.
class CampusSparkCopy {
  const CampusSparkCopy._();

  static String _fmtMult(double v) => v
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0$'), '')
      .replaceFirst(RegExp(r'\.0$'), '');

  static String introSummary({required bool isZh}) {
    const hardPity = CampusSparkAndTaskBalance.sparkHardPityStreak;
    return isZh
        ? '每次行动都有概率触发 ${CampusTerms.spark}（灵感暴击），放大正向收益并必掉 1 件道具，连空 $hardPity 次保底触发；连续完成任务板行动可叠 ${CampusTerms.hit}（任务连击）。'
        : 'Actions roll for ${CampusTerms.spark} to boost positive gains & guarantee 1 item drop (guaranteed after $hardPity misses). Chain Task Board tasks to build ${CampusTerms.hit}.';
  }

  static String firstTriggerTip({
    required bool isZh,
    String? multiplierLabel,
  }) {
    return isZh
        ? '${CampusTerms.spark}（灵感暴击）触发：正向收益已放大，点上方徽章看明细。'
        : '${CampusTerms.spark} triggered: positive gains boosted. Tap the badge above for details.';
  }

  static List<({String badge, String text})> rulesLines({required bool isZh}) {
    final missPct =
        (CampusSparkAndTaskBalance.sparkMissStreakBonus * 100).round();
    const hardPity = CampusSparkAndTaskBalance.sparkHardPityStreak;
    const clutchThreshold =
        CampusSparkAndTaskBalance.lowEnergyAdrenalineThreshold;
    final clutchPct =
        (CampusSparkAndTaskBalance.lowEnergyAdrenalineBonus * 100).round();
    const clutchEnergy = CampusSparkAndTaskBalance.lowEnergySparkRecoveryBonus;
    final comboPct =
        (CampusSparkAndTaskBalance.comboInspirationBonus * 100).round();
    const boostMin = CampusSparkAndTaskBalance.flowComboMultiplierThreshold;
    const m1 = CampusSparkAndTaskBalance.flowComboMilestoneFirst;
    const m2 = CampusSparkAndTaskBalance.flowComboMilestoneSecond;
    final overflowRatio =
        _fmtMult(CampusSparkAndTaskBalance.overflowChanceToMultiplierRatio);
    return [
      (
        badge: isZh ? '${CampusTerms.spark}（灵感暴击）' : CampusTerms.spark,
        text: isZh
            ? '每次行动都有概率触发，放大正向收益（学业/技能/人际/金钱/好感）并必掉 1 件道具；每空 1 次 +$missPct%，连空 $hardPity 次保底触发。'
            : 'Actions roll to boost positive gains (Academic/Skill/Social/Money/Affinity) & guarantee 1 item drop; +$missPct% per miss, guaranteed after $hardPity.',
      ),
      (
        badge:
            isZh ? '越困越醒' : CampusTerms.bounceBack,
        text: isZh
            ? '精力低于 $clutchThreshold 时生效，${CampusTerms.spark} 概率 +$clutchPct%，触发时额外恢复 $clutchEnergy 点精力。'
            : 'Active below $clutchThreshold ${CampusTerms.energy}: +$clutchPct% ${CampusTerms.spark} chance and +$clutchEnergy extra ${CampusTerms.energy} refund on trigger.',
      ),
      (
        badge: isZh
            ? '${CampusTerms.hit}（任务连击）& 溢出'
            : '${CampusTerms.hit} & Overflow',
        text: isZh
            ? '连续完成任务板行动可叠 ${CampusTerms.hit}（每层 +$comboPct% 概率，$boostMin 层起加倍率与回精力，$m1/$m2 层有阶段奖励）；概率超 100% 按 1:$overflowRatio 转为倍率。'
            : 'Chain Task Board actions to stack ${CampusTerms.hit} (+$comboPct% chance/stack, bonus multiplier & ${CampusTerms.energy} refund from stack $boostMin, milestones at $m1/$m2); chance over 100% converts 1:$overflowRatio to multiplier.',
      ),
    ];
  }

  static String careerReportLabel({required bool isZh}) {
    return isZh ? '${CampusTerms.spark} 触发' : 'Sparks';
  }
}

// Central registry index for the narrative and event copy catalogs:
//    - Story copy by topic: lib/domain/events/stories/
//    - Story lookup: lib/domain/events/event_registry.dart
//    - Ending and outing rules: campus_r101_endings.dart, campus_local_outings.dart
//    - Dialogue templates & IF routes: `campus_dialogue_catalog.dart`, `campus_if_catalog.dart`
//    - Items & shop copy: `campus_item_catalog.dart`
//    - Achievement titles & story copy: `CampusAchievementCopyCatalog` (in this file)

/// Structured copy for every regular/solo/club/office-hours campus dialogue.
///
/// Enforces a clear 3-part narrative beat so no scene jumps abruptly into a
/// choice (e.g. picking a drink) without explaining where the player is and
/// what just happened:
/// 1. [speakerEn] / [speakerZh]: Location & participant framing
/// 2. [setupEn] / [setupZh]: Premise / what just happened
/// 3. [promptEn] / [promptZh]: Natural lead-in to the player's choices
typedef CampusRoutineSceneCopy = ({
  String category,
  String speakerZh,
  String speakerEn,
  String setupZh,
  String setupEn,
  String promptZh,
  String promptEn,
});

/// Single source of truth for all regular/solo/club routine dialogue copy.
class CampusRoutineCopyCatalog {
  const CampusRoutineCopyCatalog._();

  static final Map<String, ({
    String category,
    String speakerZh,
    String speakerEn,
    String setupZh,
    String setupEn,
    String promptZh,
    String promptEn,
  })> byId = Map.unmodifiable({
    for (final entry in ((jsonDecode(campusRoutineCopyJson)
            as Map<String, dynamic>)['routines'] as Map<String, dynamic>)
        .entries)
      entry.key: (
        category: (entry.value as Map)['category'] as String,
        speakerZh: (entry.value as Map)['speakerZh'] as String,
        speakerEn: (entry.value as Map)['speakerEn'] as String,
        setupZh: (entry.value as Map)['setupZh'] as String,
        setupEn: (entry.value as Map)['setupEn'] as String,
        promptZh: (entry.value as Map)['promptZh'] as String,
        promptEn: (entry.value as Map)['promptEn'] as String,
      ),
  });
}

class CampusAchievementCopyCatalog {
  const CampusAchievementCopyCatalog._();

  static CampusAchievementCopy of(String id) => byId[id] ??
      CampusFallbackPolicy.failMissingConfig(
        'achievement_copy',
        'Missing achievement copy for "$id".',
      );

  static final Map<String, ({
    String titleZh,
    String titleEn,
    String storyZh,
    String storyEn,
  })> byId = Map.unmodifiable({
    for (final entry in ((jsonDecode(campusAchievementCopyJson)
            as Map<String, dynamic>)['achievements'] as Map<String, dynamic>)
        .entries)
      entry.key: (
        titleZh: (entry.value as Map)['titleZh'] as String,
        titleEn: (entry.value as Map)['titleEn'] as String,
        storyZh: (entry.value as Map)['storyZh'] as String,
        storyEn: (entry.value as Map)['storyEn'] as String,
      ),
  });
}

typedef CampusMilestoneSceneCopy = ({
  (String en, String zh) setup,
  (String en, String zh) line,
  (String en, String zh) reply,
  (String en, String zh) replyResult,
  (String en, String zh) keep,
  (String en, String zh) keepResult,
});

class CampusMilestoneCopyCatalog {
  const CampusMilestoneCopyCatalog._();

  static String _trackId(String nodeId) =>
      CampusClassmateRoster.normalizeCrushId(nodeId);

  static String? roleForNode(String nodeId) {
    final trackId = _trackId(nodeId);
    if (!_campusMilestoneTracks.containsKey(trackId)) return null;
    return CampusClassmateRoster.isCrushSlot(trackId) ? 'crush' : trackId;
  }

  static String sceneId(String nodeId, int level) =>
      'network_milestone:${_trackId(nodeId)}:$level';

  static ({String nodeId, String roleId, int level})? parseSceneId(
    String sceneId,
  ) {
    final parts = sceneId.split(':');
    if (parts.length != 3 || parts.first != 'network_milestone') return null;
    final nodeId = _trackId(parts[1]);
    final roleId = roleForNode(nodeId);
    final level = int.tryParse(parts[2]);
    if (roleId == null ||
        level == null ||
        !CampusNetworkBalance.milestoneLevels.contains(level)) {
      return null;
    }
    return (nodeId: nodeId, roleId: roleId, level: level);
  }

  static CampusMilestoneSceneCopy forNode(String nodeId, int level) {
    final track = _campusMilestoneTracks[_trackId(nodeId)];
    final index = CampusNetworkBalance.milestoneLevels.indexOf(level);
    if (track == null || index < 0 || index >= track.length) {
      throw StateError('Missing authored milestone for $nodeId at Lv.$level.');
    }
    return track[index];
  }
}

typedef CampusAchievementCopy = ({
  String titleZh,
  String titleEn,
  String storyZh,
  String storyEn,
});

/// Single source of truth for achievement titles and colloquial story copy.
