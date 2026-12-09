import '../models/campus_action_error.dart';
import '../events/event_registry.dart';
import 'campus_spark_engine.dart';
import 'campus_week_settlement.dart';

export 'campus_spark_engine.dart';
export 'campus_week_settlement.dart';
import 'campus_balance_config.dart';
import 'dart:convert';
import 'dart:math';

import '../models/campus_appearance.dart';
import '../models/campus_relationship.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_catalog.dart';
import 'campus_shop_engine.dart';
import 'campus_weekly_class.dart';
import 'campus_achievement_engine.dart';
import 'campus_task_board.dart';
import 'campus_weekly_rewards.dart';
import 'major_catalog.dart';

class CampusEngine {
  static CampusRun _requireRun(GameSave save, bool demo) =>
      (demo ? save.campusDemo : save.campus) ??
      (throw const CampusActionError("No campus save is available", "没有可用的校园存档"));

  static String _requireStringArg(Map<String, dynamic> args, String name) {
    final value = args[name];
    if (value is! String || value.trim().isEmpty) {
      throw CampusActionError("Invalid argument: $name", "无效的参数：$name");
    }
    return value;
  }

  static void _requirePlayableRun(CampusRun run) {
    if (run.demo ||
        run.phase == CampusPhase.finale ||
        run.roguelikeCounters['campaignComplete'] == 1) {
      throw const CampusActionError("This save cannot take further actions", "当前校园存档不能继续行动");
    }
  }

  CampusEngine(this.catalog, this.now);
  final GameCatalog catalog;
  final int now;

  GameSave apply(GameSave save, Json args, {void Function(CampusActionMetrics)? onActionSettled}) {
    final demo = args['demo'] == true;
    final action = args['action'];
    if (action == 'selectSlot') {
      final slotId = args['slotId'];
      if (slotId is! String || !GameSave.isValidCampusSlotId(slotId)) {
        throw const CampusActionError("Select a valid save slot", "请选择有效的存档槽位");
      }
      save.syncActiveCampusSlot();
      save.activeCampusSlot = slotId;
      save.campus = save.campusSlots[slotId];
      if (save.campus case final selected?) {
        syncAchievementState(save, selected, catalog);
      }
      return save;
    }
    if (action == 'saveAsNewSlot') {
      save.syncActiveCampusSlot();
      final sourceSlot = args['sourceSlotId'] as String?;
      final sourceRun = sourceSlot != null
          ? save.campusSlots[sourceSlot]
          : save.campus;
      if (sourceRun == null) {
        throw const CampusActionError("There is no active save to copy.", "当前没有可另存的存档");
      }
      final requestedTarget = args['slotId'];
      final targetSlot = GameSave.isValidCampusSlotId(requestedTarget)
          ? requestedTarget as String
          : save.nextAvailableCampusSlotId();
      final cloned = CampusRun.fromJson(
        Map<String, dynamic>.from(sourceRun.toJson()),
      );
      save.campusSlots[targetSlot] = cloned;
      if (args['switchToNew'] == true) {
        save.activeCampusSlot = targetSlot;
        save.campus = cloned;
      }
      return save;
    }
    if (action == 'deleteSlot') {
      final slotId = (args['slotId'] as String?) ?? save.activeCampusSlot;
      if (!GameSave.isValidCampusSlotId(slotId)) {
        throw const CampusActionError("Select a valid save slot", "请选择有效的存档槽位");
      }
      save.syncActiveCampusSlot();
      save.campusSlots.remove(slotId);
      if (save.activeCampusSlot == slotId) {
        save.campus = null;
      }
      return save;
    }
    if (action == 'start') {
      final requestedSlot = args['slotId'];
      if (!demo && requestedSlot is String) {
        if (!GameSave.isValidCampusSlotId(requestedSlot)) {
          throw const CampusActionError("Select a valid save slot", "请选择有效的存档槽位");
        }
        save.syncActiveCampusSlot();
        save.activeCampusSlot = requestedSlot;
      }
      final seed = args['seed'] as int? ?? now;
      final campaignWeeks = args['campaignWeeks'] as int? ?? 24;
      if (!demo && campaignWeeks != 7 && campaignWeeks != 24) {
        throw const CampusActionError("Select a valid campaign length", "请选择有效的游戏周数");
      }
      final created = demo
          ? CampusRun(seed, demo: true)
          : CampusRun.fresh(seed, campaignWeeks: campaignWeeks);
      if (demo) {
        save.campusDemo = created
          ..phase = CampusPhase.plan
          ..session = 6
          ..track = 'cs'
          ..courses = ['CS306'];
      } else {
        if (args.containsKey('studentName')) {
          created.studentName = _studentName(args['studentName']);
        }
        created
          ..gender = CampusRun.validGender(args['gender'])
          ..pronouns = CampusRun.validPronouns(args['pronouns'])
          ..endingHintsEnabled = args['endingHintsEnabled'] as bool? ?? true;
        final goal = args['goal'];
        if (const {'open', 'balanced', 'gpa', 'life', 'research', 'romance'}
            .contains(goal)) {
          created.goal = goal as String;
        }
        if (args.containsKey('appearance')) {
          save.appearance = CampusAppearance.fromJson(args['appearance']);
        }
        if (created.gender == 'unspecified') {
          created.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
        final majorId = args['majorId'];
        final traitId = args['traitId'];
        final selectedCourses = args['courseIds'];
        if (majorId is String || traitId is String || selectedCourses is List) {
          if (majorId is! String ||
              !majorPacks.containsKey(majorId) ||
              traitId is! String ||
              !const {
                'perfect_gpa',
                'tech_lover',
                'have_fun',
                'popular_maybe',
              }.contains(traitId) ||
              selectedCourses is! List) {
            throw const CampusActionError("Choose a valid major, trait, and course load", "请选择有效的专业、性格与课程");
          }
          created.majorId = majorId;
          if (!isValidCourseSelection(
            majorId,
            selectedCourses.whereType<String>(),
            sessionIndex: 1,
            progress: created,
          )) {
            throw const CampusActionError("Choose a valid major, trait, and course load", "请选择有效的专业、性格与课程");
          }
          created
            ..traitId = traitId
            ..enrolledCourseIds = selectedCourses.whereType<String>().toList();
          CampusRoguelikeEngine.initializeNewRun(created);
        }
        initializeWeeklyRewardTracking(created);
        final snapshots = save.campusAchievementState['runSnapshots'] as Map?;
        final prefix = 'campus:${save.activeCampusSlot}:$seed:$now';
        var ordinal = 0;
        while (snapshots?.containsKey('$prefix:$ordinal') == true) {
          ordinal++;
        }
        created.achievementRunId = '$prefix:$ordinal';
        syncAchievementState(save, created, catalog);
        CampusRoguelikeEngine.applyMoneyDelta(
          created,
          AchievementBonusSnapshot.fromRun(created)
              .points(AchievementBonusKind.startingMoney),
          countAsEarned: false,
        );
        save.campus = created;
        save.syncActiveCampusSlot();
      }
      return save;
    }
    final run = _requireRun(save, demo);
    switch (action) {
      case 'roguelikeDiscoverScene':
        _requirePlayableRun(run);
        final actionId = args['actionId'];
        final source = args['source'];
        final eventId = args['eventId'];
        final key = args['sceneKey'];
        final event = actionId is String && source is String
            ? selectApprovedCampusEvent(run, actionId, sceneSource: source) : null;
        if (event == null || event.id != eventId || key != event.sceneKeyFor(run) ||
            args['week'] != run.totalWeekPlayed || run.courseSelectionOpen) {
          throw const CampusActionError("The scene refreshed—please choose again", "场景已刷新，请重新选择");
        }
        recordApprovedCampusVisit(run, event, actionId as String, key as String);
      case 'roguelikeWeeklyClass':
        _requirePlayableRun(run);
        final id = args['taskId'];
        final buff = id is String ? CampusWeeklyClassEngine.choiceFor(id) : null;
        if (buff == null || args['week'] != run.totalWeekPlayed ||
            !CampusWeeklyClassEngine.needsClass(run)) {
          throw const CampusActionError("This week’s class is already done or unavailable", "该周课程已完成或不可用");
        }
        prepareWeeklyRewardTracking(run);
        final metrics = CampusWeeklyClassEngine.settle(run, buff)!;
        onActionSettled?.call(metrics);
        recordWeeklyBreakthroughs(run);
      case 'roguelikeAction':
        _requirePlayableRun(run);
        if (run.enrolledCourseIds.isEmpty) {
          throw const CampusActionError("This save is not in the 24-week campus mode", "当前存档不是 24 周校园模式");
        }
        if (run.courseSelectionOpen) {
          throw const CampusActionError("Choose your courses for this session first", "请先选好本期课程");
        }
        final taskId = args['taskId'];
        if (taskId is! String ||
            !const {
              'class',
              'research',
              'club',
              'social',
              'life',
              'meal',
              'work',
              'rest'
            }.contains(taskId)) {
          throw const CampusActionError("Select a valid action", "请选择有效行动");
        }
        ensureWeeklyExtraEventsScheduled(run);
        prepareWeeklyRewardTracking(run);
        final advance = CampusRoguelikeEngine.performAction(
          run,
          taskId,
          settlement: args['settlement'] as CampusActionSettlement? ??
              const CampusActionSettlement(),
        );
        recordWeeklyBreakthroughs(run);
        onActionSettled?.call(advance.metrics);
        if (advance.weekSettled) {
          settleWeeklyRewards(save, run, catalog);
          save.syncActiveCampusSlot();
          return save;
        }
      case 'editCampusProfile':
        if (demo) throw const CampusActionError("Edit your profile in a regular run", "请在正式生涯修改人物档案");
        run.studentName = _studentName(args['studentName']);
        if (args.containsKey('appearance')) {
          save.appearance = CampusAppearance.fromJson(args['appearance']);
        }
        if (args.containsKey('pronouns')) {
          run.pronouns = CampusRun.validPronouns(args['pronouns']);
        }
        if (args.containsKey('gender')) {
          run.gender = CampusRun.validGender(args['gender']);
        } else if (args.containsKey('appearance') &&
            run.gender == 'unspecified') {
          run.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
      case 'renameCampusContact':
      case 'customizeCampusContact':
        final id = args['contactId'];
        final name = relationshipText(args['name'], 24);
        if (id is! String ||
            name == null ||
            !(campusPeers.containsKey(id) ||
                campusRecurringContacts.containsKey(id) ||
                run.crushIds.contains(id) ||
                run.studentHistory.containsKey(id) ||
                {
                  for (final course in {
                    ...run.enrolledCourseIds,
                    ...run.courses
                  })
                    'professor:${run.instructor(course).$2}',
                  for (final name in run.professorEncounters.values)
                    'professor:${name.$2}',
                  'professor:${run.contact(CampusBond.mentor).$2}',
                }.contains(id))) {
          throw const CampusActionError("Enter a character name between 1 and 24 characters", "请输入 1–24 个字符的人物名字");
        }
        run.applyContactCustomization(
          id,
          name: name,
          role: args.containsKey('role')
              ? (relationshipText(args['role'], 24) ?? '')
              : null,
          lookName: args['look'] is String ? args['look'] as String : null,
          isCrush: args['isCrush'] is bool ? args['isCrush'] as bool : null,
        );
      case 'roguelikeCourses':
      case 'roguelikeEditCourses':
        final optionalEdit = action == 'roguelikeEditCourses';
        if (demo ||
            !(optionalEdit
                ? run.canEditCurrentCourses
                : run.courseSelectionOpen)) {
          throw const CampusActionError("No course change is needed right now", "当前不需要重选课程");
        }
        final selectedCourses = args['courseIds'];
        if (selectedCourses is! List ||
            !isValidCourseSelection(
              run.majorId,
              selectedCourses.whereType<String>(),
              sessionIndex: run.sessionIndex,
              progress: run,
            )) {
          throw const CampusActionError("Stay within this session’s credit limit", "请在当前学分上限内选课");
        }
        run
          ..enrolledCourseIds = selectedCourses.whereType<String>().toList()
          ..counters.courseSelectionRequired = false;
      case 'ackCampusAchievements':
        markCampusAchievementsSeen(run);
      case 'ackWeekendShopPrompt':
        run.roguelikeCounters.remove('weekendShopPromptPending');
        acknowledgeWeeklyRewards(run);
      case 'roguelikePurchase':
        _requirePlayableRun(run);
        if (!CampusShopEngine.purchase(
            run, _requireStringArg(args, 'itemId'))) {
          throw const CampusActionError("Not enough funds or this item is unavailable", "余额不足或商品不可购买");
        }
      case 'roguelikeToggleLock':
        _requirePlayableRun(run);
        if (!CampusShopEngine.toggleOfferLock(
            run, _requireStringArg(args, 'itemId'))) {
          throw const CampusActionError("Not enough funds, or this item cannot be reserved.", "余额不足或商品不可锁定");
        }
      case 'roguelikeShopRefresh':
        _requirePlayableRun(run);
        if (!CampusShopEngine.restockOffers(run)) {
          throw const CampusActionError("Not enough funds to refresh stock.", "余额不足，无法刷新补货");
        }
      case 'roguelikeExtendSprint':
        CampusRoguelikeEngine.extendSprintToFullCampaign(run);
      case 'roguelikeSelectPrimaryEnding':
        final endingId = args['itemId'];
        if (endingId is String && endingId.isNotEmpty) {
          run.primaryEndingOverrideId = endingId;
        }
      case 'roguelikeEquip':
        _requirePlayableRun(run);
        if (!CampusShopEngine.equip(run, _requireStringArg(args, 'itemId'))) {
          throw const CampusActionError("This item cannot be equipped right now", "当前无法佩戴这件物品");
        }
      case 'roguelikeUnequip':
        _requirePlayableRun(run);
        if (!CampusShopEngine.unequip(run, _requireStringArg(args, 'itemId'))) {
          throw const CampusActionError("This item cannot be unequipped right now", "当前无法卸下这件物品");
        }
      case 'roguelikeUseItem':
        _requirePlayableRun(run);
        if (!CampusShopEngine.useConsumable(
            run, _requireStringArg(args, 'itemId'))) {
          throw const CampusActionError("This item cannot be used right now", "当前无法使用这件物品");
        }
      case 'cashOutFlowCombo':
        _requirePlayableRun(run);
        if (CampusTaskBoardEngine.cashOutFlowCombo(run) == null) {
          throw const CampusActionError("Reach 3 Hit stacks before cashing out.", "Hit 满 3 层才能结算");
        }
      case 'roguelikeTaskBoardRefresh':
        _requirePlayableRun(run);
        if (!CampusTaskBoardEngine.refreshBoard(run)) {
          throw const CampusActionError("Not enough funds to refresh right now", "余额不足，暂时不能换一批");
        }
      case 'roguelikeTaskUnlock':
        _requirePlayableRun(run);
        final itemId = args['itemId'];
        if (itemId is! String ||
            !CampusTaskBoardEngine.unlockLockedTask(run, itemId)) {
          throw const CampusActionError("No matching item in your bag to unlock this task", "背包里没有符合品质的解锁道具");
        }
      case 'roguelikeSeasonPlan':
        _requirePlayableRun(run);
        final plan = args['planId'];
        if (plan is! String ||
            !const {
              'want_gpa',
              'grind_hard',
              'play_hard',
              'make_money',
              'take_rest',
              'bored_of_routine',
            }.contains(plan)) {
          throw const CampusActionError("Select a valid focus for the new session", "请选择有效的换季重心");
        }
        run
          ..currentSeasonPlan = plan
          ..chosenSeasonPlans.add(plan);
      case 'peerRelationship':
        choosePeerRelationship(run, args['person'] as String, args['choice'] as String);
      case 'relationships':
        if (demo) throw const CampusActionError("Set campus relationships in a regular run", "请在正式生涯设置校园关系");
        final raw = args['settings'] as Map;
        final updated = CampusRelationships.fromJson(raw);
        if ((raw['custom'] != null &&
                updated.custom == null &&
                updated.facultyCustom == null) ||
            (raw['facultyCustom'] != null &&
                updated.facultyCustom?.bond != CampusBond.mentor)) {
          throw const CampusActionError("Enter a valid custom event", "请填写有效的自定义事件");
        }
        final current = run.relationships;
        final changed = jsonEncode(current.custom?.toJson()) !=
            jsonEncode(updated.custom?.toJson());
        if (changed && current.custom != null) {
          final id = 'relationCustom:${current.customRevision}';
          final previous = campusSharedEpisodes(run, current.custom!.bond)
              .where((episode) => episode.id == id)
              .firstOrNull;
          if (previous != null) run.completedCustomInvites[id] = previous;
        }
        // Older settings forms only submit the peer event.
        if (!raw.containsKey('facultyCustom') &&
            updated.facultyCustom == null) {
          updated.facultyCustom = current.facultyCustom;
        }
        final facultyChanged = jsonEncode(current.facultyCustom?.toJson()) !=
            jsonEncode(updated.facultyCustom?.toJson());
        run.relationships = updated
          ..affinity = Map.of(current.affinity)
          ..customRevision = current.customRevision + (changed ? 1 : 0)
          ..facultyRevision =
              current.facultyRevision + (facultyChanged ? 1 : 0);
      default:
        throw const CampusActionError("Unknown campus action", "未知的校园操作");
    }
    if (!demo) {
      final unlocks = syncAchievementState(save, run, catalog);
      if (action == 'roguelikeAction' || action == 'roguelikeWeeklyClass' ||
          action == 'roguelikePurchase' || action == 'roguelikeUseItem' ||
          action == 'roguelikeEquip' || action == 'cashOutFlowCombo') {
        recordWeeklyAchievementUnlocks(run, unlocks);
      }
      save.syncActiveCampusSlot();
    }
    return save;
  }

  static String _studentName(Object? value) =>
      CampusRun.validStudentName(value) ??
      (throw const CampusActionError("Enter a name between 1 and 24 characters", "请输入 1 到 24 个字符的姓名"));

}

class RoguelikeStats {
  const RoguelikeStats({
    required this.academic,
    required this.energy,
    required this.tech,
    required this.social,
    required this.money,
  });

  final int academic;
  final int energy;
  final int tech;
  final int social;
  final int money;
}

class RoguelikeModifierProfile {
  const RoguelikeModifierProfile({
    this.academicMultiplier = 1,
    this.techMultiplier = 1,
    this.socialMultiplier = 1,
    this.moneyMultiplier = 1,
    this.energyCostMultiplier = 1,
    this.socialCostMultiplier = 1,
    this.restRecoveryBonus = 0,
    this.weekendRecoveryBonus = 0,
    this.energyMax = 100,
    this.activeIfStage2Chance,
  });

  final double academicMultiplier;
  final double techMultiplier;
  final double socialMultiplier;
  final double moneyMultiplier;
  final double energyCostMultiplier;
  final double socialCostMultiplier;
  final int restRecoveryBonus;
  final int weekendRecoveryBonus;
  final int energyMax;
  final double? activeIfStage2Chance;
}

typedef CampusActionMetrics = ({int actionEnergyCost, int actionGain});

const emptyCampusActionMetrics = (actionEnergyCost: 0, actionGain: 0);

class RoguelikeAdvanceResult {
  const RoguelikeAdvanceResult({
    required this.sessionIndex,
    required this.weekInSession,
    required this.totalWeekPlayed,
    required this.nextActionSlot,
    required this.weekSettled,
    required this.refreshShop,
    required this.checkAchievements,
    required this.requiresSeasonPlan,
    required this.requiresCourseSelection,
    required this.allowanceGranted,
    required this.campaignComplete,
    this.metrics = emptyCampusActionMetrics,
  });

  final int sessionIndex;
  final int weekInSession;
  final int totalWeekPlayed;
  final int nextActionSlot;
  final bool weekSettled;
  final bool refreshShop;
  final bool checkAchievements;
  final bool requiresSeasonPlan;
  final bool requiresCourseSelection;
  final int allowanceGranted;
  final bool campaignComplete;
  final CampusActionMetrics metrics;

  RoguelikeAdvanceResult withMetrics(CampusActionMetrics metrics) =>
    RoguelikeAdvanceResult(
      sessionIndex: sessionIndex, weekInSession: weekInSession,
      totalWeekPlayed: totalWeekPlayed, nextActionSlot: nextActionSlot,
      weekSettled: weekSettled, refreshShop: refreshShop,
      checkAchievements: checkAchievements, requiresSeasonPlan: requiresSeasonPlan,
      requiresCourseSelection: requiresCourseSelection, allowanceGranted: allowanceGranted,
      campaignComplete: campaignComplete, metrics: metrics,
    );
}

class EnergySafetyResult {
  const EnergySafetyResult({
    required this.energy,
    required this.skipNextActionSlots,
    required this.dormMushroomProgress,
    required this.triggeredSleepIn,
  });

  final int energy;
  final int skipNextActionSlots;
  final int dormMushroomProgress;
  final bool triggeredSleepIn;
}

enum CampusRecoveryMeal {
  other(0),
  canteen(CampusBalanceConfig.canteenMealPrice),
  friends(CampusBalanceConfig.friendsMealPrice),
  breakfast(CampusBalanceConfig.breakfastMealPrice);

  const CampusRecoveryMeal(this.price);
  final int price;

  static CampusRecoveryMeal forSource(String? source) => switch (source) {
    'campusBreakfast' => breakfast,
    'noodlePickup' => canteen,
    'peerMeal' => friends,
    _ => other,
  };
}

/// Inputs from the chosen dialogue that are needed only for this settlement.
/// Sent to the scheduler with the draft, never stored in the run counters.
class CampusActionSettlement {
  const CampusActionSettlement({
    this.taskCardId,
    this.actionFlipped = false,
    this.meal = CampusRecoveryMeal.other,
    this.approvedChoiceApplied = false,
    this.energyBeforeChoice,
    this.performance,
  });

  final int? taskCardId;
  final bool actionFlipped;
  final CampusRecoveryMeal meal;
  final bool approvedChoiceApplied;
  final int? energyBeforeChoice;
  final RoguelikePerformanceResult? performance;
}

class CampusRoguelikeEngine {
  /// Unified money mutation entry point with non-negative floor clamp and
  /// consistent `totalMoneyEarned` tracking (set `countAsEarned: false` for refunds).
  static int applyMoneyDelta(
    CampusRun run,
    int delta, {
    bool countAsEarned = true,
  }) {
    if (delta == 0) return 0;
    final before = run.money;
    final next = max(0, before + delta);
    final actual = next - before;
    run.money = next;
    if (countAsEarned && actual > 0) {
      run.totalMoneyEarned += actual;
    }
    return actual;
  }

  /// Unified affordability-checked spend helper.
  static bool spendMoney(CampusRun run, int cost) {
    if (cost < 0) return false;
    if (cost == 0) return true;
    if (run.money < cost) return false;
    run.money -= cost;
    return true;
  }

  static const sessionCount = 10;
  // Legacy pacing constants remain public for source compatibility. The live
  // roguelike loop is energy-driven and no longer ends a week at this limit.
  static const baseActionPointsPerWeek = 5;
  static const maxActionPointsPerWeek = 7;
  // Kept as a source-compatible name for callers that only need the new-run
  // baseline. Runtime pacing must use [weeklyActionPointLimit].
  static const actionSlotsPerWeek = baseActionPointsPerWeek;
  static const curatedCardsPerWeek = 6;
  static const sessionAllowance = CampusBalanceConfig.sessionAllowance;
  static const sprintCampaignWeeks = CampusBalanceConfig.sprintCampaignWeeks;
  static const sprintTransitionStartWeek =
      CampusBalanceConfig.sprintTransitionStartWeek;
  static const sprintTransitionEndWeek =
      CampusBalanceConfig.sprintTransitionEndWeek;
  static const sprintTransitionMultiplier =
      CampusBalanceConfig.sprintTransitionMultiplier;

  static bool isSprintTransitionWeek(CampusRun run) =>
      (run.roguelikeCounters['extendedFromSprint'] ?? 0) == 1 &&
      run.totalWeekPlayed >= sprintTransitionStartWeek &&
      run.totalWeekPlayed <= sprintTransitionEndWeek;

  static double sprintTransitionGainMultiplier(CampusRun run) =>
      isSprintTransitionWeek(run) ? sprintTransitionMultiplier : 1.0;

  /// Seamlessly continues a completed 7-week sprint into the 24-week campaign
  /// while keeping all stats, items, relationships, memories, and IF progress.
  static void extendSprintToFullCampaign(CampusRun run) {
    if (run.campaignWeeks >= totalCampaignWeeks) return;
    run
      ..campaignWeeks = totalCampaignWeeks
      ..sessionIndex = 2
      ..weekInSession = 4
      ..totalWeekPlayed = sprintTransitionStartWeek
      ..phase = CampusPhase.plan
      ..scheduledRandomEventWeek = 0
      ..scheduledRandomEventIds = [];
    run.roguelikeCounters
      ..['campaignComplete'] = 0
      ..['extendedFromSprint'] = 1
      ..['sprintCompleted'] = 1;
    run.counters
      ..actionSlot = 1
      ..courseSelectionRequired = true;
    CampusTaskBoardEngine.resetForNewWeek(run);
    ensureWeeklyExtraEventsScheduled(run);
  }
  static const lightActionEnergyCost =
      CampusBalanceConfig.lightActionEnergyCost;
  static const heavyActionEnergyCost =
      CampusBalanceConfig.heavyActionEnergyCost;
  static const deepRestMaxActions = CampusBalanceConfig.deepRestMaxActions;
  static const normalRestBaseRecovery =
      CampusBalanceConfig.normalRestBaseRecovery;
  static const exhaustedRecoveryRatio =
      CampusBalanceConfig.exhaustedRecoveryRatio;
  static const exhaustedRecoveryFloor =
      CampusBalanceConfig.exhaustedRecoveryFloor;
  static const wellRestedActionCount =
      CampusBalanceConfig.wellRestedActionCount;
  static const lowEnergyHookRouteIds = {
    'sloth',
    'galaxy_railway',
    'wrath',
  };

  static int weeklyActionPointLimit(CampusRun run) => baseActionPointsPerWeek;

  static int maxWeeksInSession(int sessionIndex) {
    _validateSession(sessionIndex);
    return sessionIndex <= 2 ? 4 : 2;
  }

  static List<int> displayedWeeksForSession(int sessionIndex) {
    _validateSession(sessionIndex);
    return sessionIndex <= 2 ? const [1, 3, 5, 7] : const [2, 6];
  }

  static int get totalCampaignWeeks => List.generate(
        sessionCount,
        (index) => maxWeeksInSession(index + 1),
      ).fold(0, (sum, weeks) => sum + weeks);

  static int displayedWeek(int sessionIndex, int weekInSession) {
    final weeks = displayedWeeksForSession(sessionIndex);
    if (weekInSession < 1 || weekInSession > weeks.length) {
      throw RangeError.range(weekInSession, 1, weeks.length, 'weekInSession');
    }
    return weeks[weekInSession - 1];
  }

  static RoguelikeAdvanceResult advanceAfterAction({
    required int sessionIndex,
    required int weekInSession,
    required int totalWeekPlayed,
    required int actionSlot,
    int campaignWeeks = 24,
    int actionPointLimit = baseActionPointsPerWeek,
  }) {
    if (campaignWeeks != sprintCampaignWeeks &&
        campaignWeeks != totalCampaignWeeks) {
      throw ArgumentError.value(
        campaignWeeks,
        'campaignWeeks',
        '仅支持 7 周快局或 24 周主线',
      );
    }
    if (campaignWeeks == sprintCampaignWeeks) {
      return _advanceSprintAfterAction(
        sessionIndex: sessionIndex,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        actionSlot: actionSlot,
        actionPointLimit: actionPointLimit,
      );
    }
    _validateSession(sessionIndex);
    final maxWeeks = maxWeeksInSession(sessionIndex);
    if (weekInSession < 1 || weekInSession > maxWeeks) {
      throw RangeError.range(weekInSession, 1, maxWeeks, 'weekInSession');
    }
    if (totalWeekPlayed < 1 || totalWeekPlayed > totalCampaignWeeks) {
      throw RangeError.range(
        totalWeekPlayed,
        1,
        totalCampaignWeeks,
        'totalWeekPlayed',
      );
    }
    if (actionPointLimit < baseActionPointsPerWeek ||
        actionPointLimit > maxActionPointsPerWeek) {
      throw RangeError.range(
        actionPointLimit,
        baseActionPointsPerWeek,
        maxActionPointsPerWeek,
        'actionPointLimit',
      );
    }
    if (actionSlot < 1 || actionSlot > actionPointLimit) {
      throw RangeError.range(
        actionSlot,
        1,
        actionPointLimit,
        'actionSlot',
      );
    }
    if (actionSlot < actionPointLimit) {
      return RoguelikeAdvanceResult(
        sessionIndex: sessionIndex,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        nextActionSlot: actionSlot + 1,
        weekSettled: false,
        refreshShop: false,
        checkAchievements: false,
        requiresSeasonPlan: false,
        requiresCourseSelection: false,
        allowanceGranted: 0,
        campaignComplete: false,
      );
    }

    final sessionEnded = weekInSession == maxWeeks;
    final campaignComplete = sessionEnded && sessionIndex == sessionCount;
    return RoguelikeAdvanceResult(
      sessionIndex:
          sessionEnded && !campaignComplete ? sessionIndex + 1 : sessionIndex,
      weekInSession: campaignComplete
          ? weekInSession
          : (sessionEnded ? 1 : weekInSession + 1),
      totalWeekPlayed: campaignComplete ? totalWeekPlayed : totalWeekPlayed + 1,
      nextActionSlot: campaignComplete ? actionPointLimit : 1,
      weekSettled: true,
      refreshShop: true,
      checkAchievements: true,
      requiresSeasonPlan: sessionEnded && !campaignComplete,
      requiresCourseSelection: sessionEnded && !campaignComplete,
      allowanceGranted:
          sessionEnded && !campaignComplete ? sessionAllowance : 0,
      campaignComplete: campaignComplete,
    );
  }

  static RoguelikeAdvanceResult _advanceSprintAfterAction({
    required int sessionIndex,
    required int weekInSession,
    required int totalWeekPlayed,
    required int actionSlot,
    required int actionPointLimit,
  }) {
    if (sessionIndex != 1) {
      throw RangeError.range(sessionIndex, 1, 1, 'sessionIndex');
    }
    if (weekInSession < 1 || weekInSession > sprintCampaignWeeks) {
      throw RangeError.range(
        weekInSession,
        1,
        sprintCampaignWeeks,
        'weekInSession',
      );
    }
    if (totalWeekPlayed < 1 || totalWeekPlayed > sprintCampaignWeeks) {
      throw RangeError.range(
        totalWeekPlayed,
        1,
        sprintCampaignWeeks,
        'totalWeekPlayed',
      );
    }
    if (actionPointLimit < baseActionPointsPerWeek ||
        actionPointLimit > maxActionPointsPerWeek) {
      throw RangeError.range(
        actionPointLimit,
        baseActionPointsPerWeek,
        maxActionPointsPerWeek,
        'actionPointLimit',
      );
    }
    if (actionSlot < 1 || actionSlot > actionPointLimit) {
      throw RangeError.range(
        actionSlot,
        1,
        actionPointLimit,
        'actionSlot',
      );
    }
    if (actionSlot < actionPointLimit) {
      return RoguelikeAdvanceResult(
        sessionIndex: 1,
        weekInSession: weekInSession,
        totalWeekPlayed: totalWeekPlayed,
        nextActionSlot: actionSlot + 1,
        weekSettled: false,
        refreshShop: false,
        checkAchievements: false,
        requiresSeasonPlan: false,
        requiresCourseSelection: false,
        allowanceGranted: 0,
        campaignComplete: false,
      );
    }

    final campaignComplete = totalWeekPlayed == sprintCampaignWeeks;
    final midpoint = totalWeekPlayed == 4;
    return RoguelikeAdvanceResult(
      sessionIndex: 1,
      weekInSession: campaignComplete ? sprintCampaignWeeks : weekInSession + 1,
      totalWeekPlayed:
          campaignComplete ? sprintCampaignWeeks : totalWeekPlayed + 1,
      nextActionSlot: campaignComplete ? actionPointLimit : 1,
      weekSettled: true,
      refreshShop: true,
      checkAchievements: true,
      requiresSeasonPlan: midpoint,
      requiresCourseSelection: false,
      allowanceGranted: midpoint ? sessionAllowance : 0,
      campaignComplete: campaignComplete,
    );
  }

  static RoguelikeStats initialStatsForTrait(String traitId) {
    final cfg = campusTraitConfigFor(traitId);
    return RoguelikeStats(
      academic: cfg.initialAcademic,
      energy: cfg.initialEnergy,
      tech: cfg.initialTech,
      social: cfg.initialSocial,
      money: cfg.initialMoney,
    );
  }

  static void initializeNewRun(CampusRun run) {
    final stats = initialStatsForTrait(run.traitId);
    run.counters.weekStartEnergy = stats.energy;
    run
      ..academic = stats.academic
      ..energy = stats.energy
      ..tech = stats.tech
      ..social = stats.social
      ..money = run.campaignWeeks == sprintCampaignWeeks
          ? stats.money + CampusBalanceConfig.sprintStartingMoneyBonus
          : stats.money;
    CampusTaskBoardEngine.ensureBoard(run);
    ensureWeeklyExtraEventsScheduled(run);
  }

  static const mealRecoveryEnergy = CampusBalanceConfig.mealRecoveryEnergy;
  static const mealRecoveryHintThreshold =
      CampusBalanceConfig.mealRecoveryHintThreshold;
  static const weeklyRecoveryMeals = CampusBalanceConfig.weeklyRecoveryMeals;

  static int recoveryMealsUsed(CampusRun run) =>
      run.roguelikeCounters['recoveryMealWeek'] == run.totalWeekPlayed
          ? run.roguelikeCounters['recoveryMealsUsed'] ?? 0 : 0;

  static bool canUseRecoveryMeal(CampusRun run, CampusRecoveryMeal meal) =>
      meal != CampusRecoveryMeal.other &&
      recoveryMealsUsed(run) < weeklyRecoveryMeals;

  static int recoveryMealPrice(CampusRun run, CampusRecoveryMeal meal) =>
      canUseRecoveryMeal(run, meal) ? meal.price : 0;


  /// Multiplier on class energy cost derived from enrolled courses' workload (1..5).
  static double classWorkloadEnergyMultiplier(CampusRun run) {
    if (run.enrolledCourseIds.isEmpty) return 1.0;
    final total = run.enrolledCourseIds
        .fold<int>(0, (sum, id) => sum + courseWorkload(id));
    final avg = total / run.enrolledCourseIds.length;
    return (1.0 + (avg - CampusBalanceConfig.courseWorkloadMidpoint) * CampusBalanceConfig.courseWorkloadSlope).clamp(CampusBalanceConfig.courseWorkloadMinMultiplier, CampusBalanceConfig.courseWorkloadMaxMultiplier);
  }

  /// High academic/tech mastery lowers the energy cost of matching heavy actions.
  static int masteryEnergyDiscount(CampusRun run, String actionId) =>
      switch (actionId) {
        'class' => run.academic >= CampusBalanceConfig.masteryTier2Threshold
            ? CampusBalanceConfig.masteryAcademicResearchTier2Discount
            : run.academic >= CampusBalanceConfig.masteryTier1Threshold
                ? CampusBalanceConfig.masteryTier1Discount
                : 0,
        'research' => run.tech >= CampusBalanceConfig.masteryTier2Threshold
            ? CampusBalanceConfig.masteryAcademicResearchTier2Discount
            : run.tech >= CampusBalanceConfig.masteryTier1Threshold
                ? CampusBalanceConfig.masteryTier1Discount
                : 0,
        'work' => max(run.academic, run.tech) >=
                CampusBalanceConfig.masteryTier2Threshold
            ? CampusBalanceConfig.masteryWorkTier2Discount
            : max(run.academic, run.tech) >=
                    CampusBalanceConfig.masteryTier1Threshold
                ? CampusBalanceConfig.masteryTier1Discount
                : 0,
        _ => 0,
      };

  /// Energy charged by the action itself, before dialogue effects or recovery.
  static int actionEnergyCost(
    CampusRun run,
    String actionId, {
    ItemModifierPipeline? pipeline,
    CampusRecoveryMeal meal = CampusRecoveryMeal.other,
  }) {
    if (actionId == 'rest' ||
        (actionId == 'meal' && canUseRecoveryMeal(run, meal))) {
      return 0;
    }
    final baseCost = switch (actionId) {
      'class' =>
        (heavyActionEnergyCost * classWorkloadEnergyMultiplier(run)).round(),
      'research' || 'work' => heavyActionEnergyCost,
      _ => lightActionEnergyCost,
    };
    final cost = max(
      CampusBalanceConfig.minActionEnergyCost,
      discountedEnergyCost(run, baseCost, pipeline: pipeline) -
          masteryEnergyDiscount(run, actionId),
    );
    return actionId == 'research' && WeeklyClassBuff.practice.remaining(run) > 0
        ? max(CampusBalanceConfig.minActionEnergyCost,
            cost - WeeklyClassBuff.labEnergyDiscount)
        : cost;
  }

  static int discountedEnergyCost(CampusRun run, int baseCost, {
    ItemModifierPipeline? pipeline,
  }) {
    final base = (pipeline ?? ItemModifierPipeline.forRun(run)).energyCost(
      baseCost: baseCost,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    return max(0, base);
  }

  static int energyMaxForRun(CampusRun run) {
    final profile = modifierProfile(
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    return (profile.energyMax +
                CampusShopEngine.ownedPacingUpgradeModifier(run, 'energyMax'))
            .clamp(1, CampusBalanceConfig.energyCapMaxBeforeAchievements) +
        AchievementBonusSnapshot.fromRun(run)
            .points(AchievementBonusKind.energyMax);
  }

  /// The base payout before conditional Spark or task bonuses.
  /// The preview and the live writer both use this calculation.
  static int baseActionPayout(
    CampusRun run,
    String actionId, {
    required int energyBeforeAction,
    required int mealPrice,
    required CampusRecoveryMeal meal,
    required bool approved,
    required ItemModifierPipeline pipeline,
    Random? rng,
  }) {
    final sprint = run.campaignWeeks == sprintCampaignWeeks;
    final performance = sprintTransitionGainMultiplier(run);
    if (actionId == 'work') {
      return (pipeline.moneyGain(
                baseGain: CampusBalanceConfig.baseWorkMoney(sprint: sprint),
                traitId: run.traitId,
                currentSeasonPlan: run.currentSeasonPlan,
              ) *
              performance)
          .round();
    }
    if (approved) return 0;
    final subject = switch (actionId) {
      'class' => 'academic',
      'research' => 'tech',
      'club' || 'social' || 'life' || 'meal' => 'social',
      _ => null,
    };
    if (subject == null ||
        (actionId == 'meal' && mealPrice > 0 &&
            (meal == CampusRecoveryMeal.canteen ||
                meal == CampusRecoveryMeal.breakfast))) {
      return 0;
    }
    final academic = subject != 'social';
    final multiplier = performance *
        (academic && WeeklyClassBuff.notes.remaining(run) > 0
            ? WeeklyClassBuff.notesMultiplier
            : 1.0);
    return pipeline.positiveStatGain(
      stat: subject,
      baseGain: academic
          ? CampusBalanceConfig.baseStudyGain(sprint: sprint)
          : CampusBalanceConfig.baseSocialGain(sprint: sprint),
      currentValue: switch (subject) {
        'academic' => run.academic,
        'tech' => run.tech,
        _ => run.social,
      },
      energyBeforeAction: energyBeforeAction,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
      performanceMultiplier: multiplier,
      rng: rng,
    );
  }

  static RoguelikeAdvanceResult performAction(
    CampusRun run,
    String actionId, {
    Random? rng,
    CampusActionSettlement settlement = const CampusActionSettlement(),
  }) {
    CampusEngine._requirePlayableRun(run);
    final taskCardId = settlement.taskCardId;
    final actionFlipped = settlement.actionFlipped;
    final meal = settlement.meal;
    if (!const {
      'class',
      'research',
      'club',
      'social',
      'life',
      'meal',
      'work',
      'rest'
    }.contains(actionId)) {
      throw ArgumentError.value(actionId, 'actionId', '未知校园行动');
    }
    final taskCard = taskCardId == null
        ? null
        : CampusTaskBoardEngine.cardForAction(run, taskCardId, actionId);
    if (taskCardId != null && taskCard == null) {
      throw const CampusActionError("This task card has expired—please pick another", "这张任务卡已经失效，请重新选择");
    }
    run.lastSurpriseDropItemId = null;
    final pipeline = ItemModifierPipeline.forRun(run);
    final approved = settlement.approvedChoiceApplied;
    final mealPrice = actionId == 'meal' && !approved ? recoveryMealPrice(run, meal) : 0;
    if (mealPrice > run.money) throw const CampusActionError("Not enough money for this meal", "生活费不够这顿饭");
    final actionCost = approved ? 0 : actionEnergyCost(run, actionId, pipeline: pipeline, meal: meal);
    final energyBeforeAction = settlement.energyBeforeChoice ?? run.energy;
    if (actionId != 'rest' && energyBeforeAction < actionCost) {
      return CampusWeekSettlement.settle(run, exhausted: true);
    }
    if (actionId == 'rest') {
      run.memories.add('roguelike:rest');
      return CampusWeekSettlement.settle(run, exhausted: false);
    }
    var slot = run.counters.actionSlot;
    final wellRested = run.counters.wellRestedActions > 0;
    final actionRandom = rng ??
        Random(CampusSparkEngine.stableActionSeed(
          runSeed: run.seed,
          totalWeekPlayed: run.totalWeekPlayed,
          actionSlot: slot,
          actionId: actionId,
        ));
    final counters = run.roguelikeCounters;
    final performance = CampusSparkEngine.canRollSpark(actionId)
        ? settlement.performance ??
            CampusSparkEngine.prepareActionPerformance(run, actionId, rng: actionRandom)
        : const RoguelikePerformanceResult(
            tier: RoguelikePerformanceTier.normal,
            exceptionalChance: 0,
          );
    final sparkContext = performance.sparkContext;
    final gainMultiplier = performance.gainMultiplier;
    // Keep the existing hundredth-unit rounding for a dialogue's base action.
    final spark = settlement.performance == null
        ? gainMultiplier
        : (gainMultiplier * 100).round() / 100;
    final academicAction = actionId == 'class' || actionId == 'research';
    final notesBoosted = academicAction && WeeklyClassBuff.notes.remaining(run) > 0;
    int applySpark(String stat, int base) =>
        CampusSparkEngine.boostPositiveReward(run, stat, base, spark,
            eligibleAtZero: true, sparkContext: sparkContext);
    run.roguelikeCounters.update(
      'performance${performance.tier.name}',
      (value) => value + 1,
      ifAbsent: () => 1,
    );

    var actionGain = 0;
    final basePayout = baseActionPayout(
      run, actionId,
      energyBeforeAction: energyBeforeAction,
      mealPrice: mealPrice,
      meal: meal,
      approved: approved,
      pipeline: pipeline,
      rng: actionRandom,
    );
    switch (actionId) {
      case 'class':
        if (!approved) {
        actionGain = applySpark('academic', basePayout);
        run.academic += actionGain;
        }
        run.counters.studyActionCount++;
        run.roguelikeCounters['classThisWeek'] = 1;
        break;
      case 'research':
        if (!approved) {
        actionGain = applySpark('tech', basePayout);
        run.tech += actionGain;
        }
        run.roguelikeCounters.update(
          'researchPosterCoreEvents',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.counters.researchActionCount++;
        run.roguelikeCounters.update(
          'researchActionsThisWeek',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        break;
      case 'club' || 'social' || 'life' || 'meal':
        final simpleCanteenMeal = mealPrice > 0 &&
            (meal == CampusRecoveryMeal.canteen ||
                meal == CampusRecoveryMeal.breakfast);
        if (!approved && !simpleCanteenMeal) {
        actionGain = applySpark('social', basePayout);
        run.social += actionGain;
        }
        if (!simpleCanteenMeal) {
        run.counters.socialActionCount++;
        run.roguelikeCounters.update(
          'lifeTravelClubActions',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        run.counters.campusLifeActionCount++;
        }
        if (actionId == 'meal') {
          run.counters.mealOutingCount++;
        }
        break;
      case 'work':
        actionGain = applySpark('money', basePayout);
        actionGain = AchievementBonusSnapshot.enhancedPayout(run, actionGain,
            source: 'work:money');
        applyMoneyDelta(run, actionGain);
        break;
      case 'rest':
        // Handled before the performance roll because resting ends the week.
        break;
    }
    final sparkEnergy = CampusSparkEngine.sparkEnergyRecoveryForRun(
        run, pipeline: pipeline, energyBeforeAction: energyBeforeAction);
    var comboAdvanced = false;
    final matchedCards = CampusTaskBoardEngine.matchingActiveCards(
      run,
      actionId,
      primaryCardId: taskCard?.id,
    );
    if (matchedCards.isNotEmpty) {
      var totalTaskReward = 0;
      int? firstComboBefore;
      var latestComboAfter = run.flowCombo;
      for (final matched in matchedCards) {
        final completion = CampusTaskBoardEngine.completeTask(
          run,
          matched,
          sparkMultiplier: spark,
          sparkContext: sparkContext,
          flipped: actionFlipped,
        );
        firstComboBefore ??= completion.comboBefore;
        latestComboAfter = completion.comboAfter;
        totalTaskReward += completion.rewardAmount;
      }
      run.roguelikeCounters
        ..['lastTaskComboBefore'] = firstComboBefore ?? 0
        ..['lastTaskComboAfter'] = latestComboAfter
        ..['lastTaskRewardAmount'] = totalTaskReward
        ..['lastTasksCompletedCount'] = matchedCards.length;
      comboAdvanced = latestComboAfter > (firstComboBefore ?? 0);
    } else if (actionFlipped) {
      run.flowCombo = 0;
    }
    if (performance.tier == RoguelikePerformanceTier.exceptional ||
        comboAdvanced) {
      run.counters.inspirationOrComboCount++;
    }
    if (!approved) {
    final drop = CampusTaskBoardEngine.rollDirectedDrop(
      run,
      actionId,
      inspired: performance.tier == RoguelikePerformanceTier.exceptional,
    );
    final surprise = CampusTaskBoardEngine.rollSurpriseDrop(run, actionId);
    run.roguelikeCounters['lastDailyDrop'] = drop.dropped ? 1 : 0;
    run.roguelikeCounters['lastSurpriseDrop'] = surprise.dropped ? 1 : 0;
    } else {
      counters['lastDailyDrop'] = 0;
      counters['lastSurpriseDrop'] = 0;
    }
    run.energy -= actionCost;
    if (performance.tier == RoguelikePerformanceTier.exceptional) {
      if (sparkEnergy > 0) {
        final cap = energyMaxForRun(run);
        if (run.energy < cap) run.energy = min(cap, run.energy + sparkEnergy);
      }
      final sparkMoney = pipeline.sparkMoneyBonus;
      if (sparkMoney > 0) {
        applyMoneyDelta(run, sparkMoney);
      }
      if (pipeline.sparkAutoRefreshBoard) {
        CampusTaskBoardEngine.grantFreeRefresh(run);
      }
    }
    if (mealPrice > 0) {
      final used = recoveryMealsUsed(run);
      counters
        ..['recoveryMealWeek'] = run.totalWeekPlayed
        ..['recoveryMealsUsed'] = used + 1;
      applyMoneyDelta(run, -mealPrice, countAsEarned: false);
      final cap = energyMaxForRun(run);
      if (run.energy < cap) run.energy = min(cap, run.energy + mealRecoveryEnergy);
    }
    if (notesBoosted) WeeklyClassBuff.notes.consume(run);
    if (actionId == 'research') WeeklyClassBuff.practice.consume(run);
    if (wellRested) {
      final remaining =
          max(0, run.counters.wellRestedActions - 1);
      if (remaining == 0) {
        run.counters.wellRestedActions = null;
      } else {
        run.counters.wellRestedActions = remaining;
      }
    }
    run.memories.add('roguelike:$actionId');
    if (actionId != 'class' && actionId != 'research') {
      run.roguelikeCounters['weekHadNonAcademic'] = 1;
    }
    final metrics = (actionEnergyCost: actionCost, actionGain: actionGain);
    if (run.energy <= 0) {
      return CampusWeekSettlement.settle(run, exhausted: true).withMetrics(metrics);
    }
    run.counters.actionSlot = slot + 1;
    return RoguelikeAdvanceResult(
      sessionIndex: run.sessionIndex,
      weekInSession: run.weekInSession,
      totalWeekPlayed: run.totalWeekPlayed,
      nextActionSlot: slot + 1,
      weekSettled: false,
      refreshShop: false,
      checkAchievements: false,
      requiresSeasonPlan: false,
      requiresCourseSelection: false,
      allowanceGranted: 0,
      campaignComplete: false,
      metrics: metrics,
    );
  }

  static RoguelikeModifierProfile modifierProfile({
    required String traitId,
    String? currentSeasonPlan,
  }) {
    final trait = campusTraitConfigFor(traitId);
    final plan = campusSeasonPlanConfigs[currentSeasonPlan];
    final academicMultiplier =
        trait.academicMultiplier * (plan?.academicMultiplier ?? 1.0);
    final techMultiplier =
        trait.techMultiplier * (plan?.techMultiplier ?? 1.0);
    final socialMultiplier =
        trait.socialMultiplier * (plan?.socialMultiplier ?? 1.0);
    final moneyMultiplier =
        trait.moneyMultiplier * (plan?.moneyMultiplier ?? 1.0);
    final energyCostMultiplier =
        trait.energyCostMultiplier * (plan?.energyCostMultiplier ?? 1.0);
    final socialCostMultiplier = trait.socialCostMultiplier;
    final restRecoveryBonus = plan?.restRecoveryBonus ?? 0;
    final weekendRecoveryBonus = trait.weekendRecoveryBonus;
    final energyMax = trait.energyMax;
    final activeIfStage2Chance = plan?.activeIfStage2Chance;

    return RoguelikeModifierProfile(
      academicMultiplier: academicMultiplier,
      techMultiplier: techMultiplier,
      socialMultiplier: socialMultiplier,
      moneyMultiplier: moneyMultiplier,
      energyCostMultiplier: energyCostMultiplier,
      socialCostMultiplier: socialCostMultiplier,
      restRecoveryBonus: restRecoveryBonus,
      weekendRecoveryBonus: weekendRecoveryBonus,
      energyMax: energyMax,
      activeIfStage2Chance: activeIfStage2Chance,
    );
  }

  static int positiveStatGain({
    required String stat,
    required int baseGain,
    required int currentValue,
    required int energyBeforeAction,
    required String traitId,
    String? currentSeasonPlan,
    bool isRegularSmallAction = true,
    double externalMultiplier = 1,
    double performanceMultiplier = 1,
    double growthChanceBonus = 0,
    Random? rng,
  }) {
    if (baseGain <= 0) return baseGain;
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    final statMultiplier = switch (stat) {
      'academic' => profile.academicMultiplier,
      'tech' => profile.techMultiplier,
      'social' => profile.socialMultiplier,
      'money' => profile.moneyMultiplier,
      _ => 1.0,
    };
    final adjusted = baseGain *
        statMultiplier *
        externalMultiplier *
        performanceMultiplier;
    return max(1, adjusted.round());
  }

  static double regularGrowthChance({
    required int currentValue,
    required int energyBeforeAction,
    String? currentSeasonPlan,
    bool isRegularSmallAction = true,
    double externalBonus = 0,
  }) =>
      1.0;

  static int moneyGain({
    required int baseGain,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseGain <= 0) return baseGain;
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseGain * profile.moneyMultiplier * externalMultiplier).round();
  }

  static int energyCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    if (baseCost <= 0) return 0;
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseCost * profile.energyCostMultiplier * externalMultiplier)
        .ceil();
  }

  static int restRecovery({
    required int baseRecovery,
    required String traitId,
    String? currentSeasonPlan,
    bool isWeekend = false,
    int externalBonus = 0,
  }) {
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return baseRecovery +
        profile.restRecoveryBonus +
        (isWeekend ? profile.weekendRecoveryBonus : 0) +
        externalBonus;
  }

  static int socialCost({
    required int baseCost,
    required String traitId,
    String? currentSeasonPlan,
    double externalMultiplier = 1,
  }) {
    final profile = modifierProfile(
      traitId: traitId,
      currentSeasonPlan: currentSeasonPlan,
    );
    return (baseCost * profile.socialCostMultiplier * externalMultiplier)
        .ceil();
  }

  static Map<String, double> dialogueHookWeightMultipliers(int energy) =>
      Map.unmodifiable({
        for (final routeId in lowEnergyHookRouteIds)
          routeId: energy <= exhaustedRecoveryFloor ? 1.20 : 1.0,
      });

  static double ifRouteTriggerChance({
    required double baseChance,
    required int routeStage,
    String? currentSeasonPlan,
  }) {
    final boundedBase = baseChance.clamp(0.0, 1.0);
    if (currentSeasonPlan == 'bored_of_routine' && routeStage == 2) {
      return campusSeasonPlanConfigs['bored_of_routine']?.activeIfStage2Chance ?? 0.95;
    }
    return boundedBase;
  }

  static EnergySafetyResult resolveEnergySafety(int settledEnergy) {
    if (settledEnergy > 0) {
      return EnergySafetyResult(
        energy: settledEnergy.clamp(0, 146),
        skipNextActionSlots: 0,
        dormMushroomProgress: 0,
        triggeredSleepIn: false,
      );
    }
    return const EnergySafetyResult(
      energy: 65,
      skipNextActionSlots: 0,
      dormMushroomProgress: 1,
      triggeredSleepIn: true,
    );
  }

  static double gpaForAcademic(int academic) {
    final bounded = academic.clamp(0, CampusBalanceConfig.gpaAcademicScaleMax);
    return min(4.0, 2.0 + bounded / CampusBalanceConfig.gpaAcademicScaleMax * 2.0);
  }

  static void _validateSession(int sessionIndex) {
    if (sessionIndex < 1 || sessionIndex > sessionCount) {
      throw RangeError.range(sessionIndex, 1, sessionCount, 'sessionIndex');
    }
  }
}
