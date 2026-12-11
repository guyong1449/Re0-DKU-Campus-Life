import 'package:flutter/material.dart';

import '../../domain/engine/campus_activity_tab_map.dart'
    show parseIfRouteSceneSource;
import '../../domain/engine/campus_catalog_content.dart' show CampusCopy;
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_gameplay_models.dart'
    show CampusRecoveryMeal;
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_activity.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_action_option.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_contact.dart';
import 'campus_stat_value.dart';
import '../../domain/engine/campus_gameplay_action_rules.dart';

String campusActionCopy(BuildContext context, CampusCopy copy) =>
    context.choose(copy.$1, copy.$2);

class CampusDashboardOptions {
  const CampusDashboardOptions({
    required this.context,
    required int Function(String, String?) mealPrice,
    required ValueGetter<int> mealRecoveryPreview,
    required ValueGetter<CampusRun> run,
  })  : _mealPrice = mealPrice,
        _getMealRecoveryPreview = mealRecoveryPreview,
        _getRun = run;

  final BuildContext context;
  final int Function(String, String?) _mealPrice;
  final ValueGetter<int> _getMealRecoveryPreview;
  final ValueGetter<CampusRun> _getRun;

  int get _mealRecoveryPreview => _getMealRecoveryPreview();
  CampusRun get run => _getRun();

  List<CampusDashboardActionOption> baseActions(BuildContext context) {
    final courseId = run.enrolledCourseIds.firstOrNull ??
        majorPack(run.majorId).coreCourseIds.first;
    return [
      (
        actionId: 'class',
        title: courseCode(courseId),
        detail:
            context.choose('Practice problems for this week', '刷习题 / 巩固本周内容'),
        icon: Icons.menu_book_outlined,
        sceneSource: 'gcc',
        color: seafoam,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'research',
        title: context.choose('Research / Projects', '科研 / 项目'),
        detail: context.choose('Check cluster queue / runs', '连服务器看队列 / 实验进度'),
        icon: Icons.science_outlined,
        sceneSource: 'lab',
        color: sky,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'social',
        title: context.choose('Social / Romance', '邀约 / 心动'),
        detail: context.choose('Meals / chats / bonds', '约饭 / 聊天 / 关系进展'),
        icon: Icons.volunteer_activism_rounded,
        sceneSource: 'peerMeal',
        color: actionSocialAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'club',
        title: context.choose('Clubs & Societies', '社团活动'),
        detail: context.choose('View this week\'s club activity', '查看本周社团活动详情'),
        icon: Icons.groups_2_outlined,
        sceneSource: 'expo',
        color: actionClubAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'life',
        title: context.choose('Take a walk around campus', '出去走走'),
        detail: context.choose('Step out for fresh air', '放下课表 / 出门透气'),
        icon: Icons.park_outlined,
        sceneSource: 'baySunset',
        color: const Color(0xff9c5a18),
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'work',
        title: context.choose('Student Worker', 'Student Worker'),
        detail: context.choose('DNAS / Library / Career Services / Research RA',
            'DNAS / 图书馆 / Career Services / 科研 RA'),
        icon: Icons.payments_outlined,
        sceneSource: 'fair',
        color: moneyAccent,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
      (
        actionId: 'rest',
        title: context.choose('Crash at the dorm', '回宿舍躺平'),
        detail: context.choose(
          'Kick off your shoes, sleep in, or chat with your roommate to wrap up the week',
          '甩掉书包睡大觉、卧谈或放空，舒服收尾这一周',
        ),
        icon: Icons.bedtime_outlined,
        sceneSource: 'rest',
        color: energyMint,
        eventId: null,
        entryKind: CampusDashboardEntryKind.ordinary,
      ),
    ];
  }

  List<CampusDashboardActionOption> socialActions(BuildContext context) => [
        (
          actionId: 'meal',
          title: context.choose('Breakfast before class', '早八前的早餐'),
          detail: context.choose('Breakfast / iced coffee', '吃早饭 / 带冰美式'),
          icon: Icons.coffee_outlined,
          sceneSource: 'campusBreakfast',
          color: energyAccent,
          eventId: null,
          entryKind: CampusDashboardEntryKind.ordinary,
        ),
        (
          actionId: 'meal',
          title: context.choose('Canteen meal', '食堂简餐'),
          detail: context.choose('Hot meal / milk tea', '吃热饭 / 顺路买奶茶'),
          icon: Icons.ramen_dining_outlined,
          sceneSource: 'noodlePickup',
          color: energyAccent,
          eventId: null,
          entryKind: CampusDashboardEntryKind.ordinary,
        ),
        (
          actionId: 'meal',
          title: context.choose('Dinner with friends at Dayu Bay', '约朋友去大渔湾吃饭'),
          detail:
              context.choose('Share a table with a friend', '在大渔湾餐厅和朋友拼桌聊天'),
          icon: Icons.people_outline_rounded,
          sceneSource: 'peerMeal',
          color: energyAccent,
          eventId: null,
          entryKind: CampusDashboardEntryKind.ordinary,
        ),
        if (run.crushIds.isNotEmpty)
          (
            actionId: 'meal',
            title: context.choose('Go for a walk', '一起散步'),
            detail: context.choose(
              'Pick someone to grab a drink or walk',
              '选个人一起散步或喝杯东西',
            ),
            icon: Icons.favorite_outline_rounded,
            sceneSource: 'dateMeet',
            color: actionSocialAccent,
            eventId: null,
            entryKind: CampusDashboardEntryKind.ordinary,
          ),
      ];

  List<CampusDashboardActionOption> readyStoryActions(BuildContext context) {
    final candidates = [
      ...baseActions(context),
      ...socialActions(context),
    ];
    final ready = <CampusDashboardActionOption>[];

    // Surface all currently eligible IF route opportunities (Stage 3 > 2 > 1)
    // deterministically with explicit `if_route:<routeId>:<stage>` sources.
    for (final entry in eligibleIfOpportunitiesForRun(run)) {
      final scene = switch (entry.stage) {
        3 =>
          entry.route.stage3SceneFor(run, showHintTag: run.endingHintsEnabled),
        2 => entry.route.stage2SceneFor(run),
        1 => entry.route.stage1SceneFor(run),
        _ => throw StateError(
            'Invalid IF stage ${entry.stage} for route "${entry.route.id}".',
          ),
      };
      ready.add((
        actionId: entry.actionId,
        title: context.choose(scene.speakerNameEn, scene.speakerNameZh),
        detail: context.choose(
          scene.linesEn.firstOrNull ?? '',
          scene.linesZh.firstOrNull ?? '',
        ),
        icon: Icons.auto_stories_outlined,
        sceneSource: 'if_route:${entry.route.id}:${entry.stage}',
        color: campusActionAccent('special'),
        eventId: null,
        entryKind: CampusDashboardEntryKind.ifOpportunity,
      ));
    }

    // Slot 2: at most 1 relationship milestone card, independent of IF routes.
    for (final candidate in candidates) {
      final scene = _resolveDialogue(
        candidate,
        CampusDashboardEntryKind.milestone,
        includeStageOne: false,
      );
      if (!scene.isMilestoneScene) continue;
      ready.add((
        actionId: candidate.actionId,
        title: context.choose(scene.speakerNameEn, scene.speakerNameZh),
        detail: context.choose(
          scene.linesEn.firstOrNull ?? '',
          scene.linesZh.firstOrNull ?? '',
        ),
        icon: Icons.person_outline_rounded,
        sceneSource: candidate.sceneSource,
        color: actionColor(candidate.actionId),
        eventId: null,
        entryKind: CampusDashboardEntryKind.milestone,
      ));
      break;
    }
    return ready;
  }

  DialogueScene resolveOptionScene(
    CampusDashboardActionOption option, {
    bool allowApproved = true,
    void Function(CampusStoryEffect effect)? onStoryEffect,
  }) {
    final kind = option.entryKind;
    final isIf = kind == CampusDashboardEntryKind.ifOpportunity;
    return _resolveDialogue(
      option,
      kind,
      forceIfOpportunity: isIf,
      includeStageOne: isIf,
      allowApproved: allowApproved,
      onStoryEffect: onStoryEffect,
    );
  }

  DialogueScene _resolveDialogue(
    CampusDashboardActionOption option,
    CampusDashboardEntryKind kind, {
    bool forceIfOpportunity = false,
    required bool includeStageOne,
    bool allowApproved = true,
    void Function(CampusStoryEffect effect)? onStoryEffect,
  }) {
    // Even previews can advance route progress or consume milestones.
    final previewRun = CampusRun.fromJson(run.toJson());
    if (kind == CampusDashboardEntryKind.queued) {
      final id = option.eventId;
      final story = campusEventRegistry.byId[id];
      if (story is! QueuedCampusStory) {
        throw StateError('No queued story is registered for $id');
      }
      return story.dialogueFor(previewRun);
    }
    if (kind == CampusDashboardEntryKind.ifOpportunity) {
      parseIfRouteSceneSource(option.sceneSource);
    }
    final ordinary = kind == CampusDashboardEntryKind.ordinary;
    return resolvePostAnimationDialogue(
      previewRun,
      option.actionId,
      sceneSource: option.sceneSource,
      forceIfOpportunity: forceIfOpportunity,
      suppressStoryMilestone: ordinary,
      includeIfRoutes: kind == CampusDashboardEntryKind.ifOpportunity,
      includeMilestones: kind == CampusDashboardEntryKind.milestone,
      includeStageOne: includeStageOne,
      onStoryEffect: onStoryEffect,
      allowApproved: allowApproved &&
          ordinary &&
          !option.isFriendMeal &&
          _mealPrice(option.actionId, option.sceneSource) == 0,
    );
  }

  Iterable<CampusDashboardActionOption> recoveryMeals(BuildContext context) =>
      socialActions(context)
          .where((option) => option.sceneSource != 'dateMeet');

  ({int price, int energy}) mealPreview(CampusDashboardActionOption option) {
    final price = _mealPrice(option.actionId, option.sceneSource);
    return (
      price: price,
      energy: price > 0
          ? _mealRecoveryPreview
          : -CampusActionRules.actionEnergyCost(run, option.actionId,
              meal: CampusRecoveryMeal.forSource(option.sceneSource)),
    );
  }

  CampusDashboardActionOption eventOption(
    QueuedCampusStory extra, {
    bool isMajor = false,
  }) =>
      (
        actionId: extra.actionId,
        title: campusActionCopy(context, extra.titleFor(run)),
        detail: campusActionCopy(context, extra.introFor(run)),
        icon: extra.sceneSource == 'dormCoop'
            ? Icons.sports_esports_outlined
            : switch (extra.actionId) {
                'class' => CampusStatMark.academic.icon,
                'research' => CampusStatMark.tech.icon,
                'social' || 'friends' => CampusStatMark.social.icon,
                'meal' => Icons.ramen_dining_outlined,
                'rest' => Icons.bedtime_outlined,
                'life' => CampusActionMark.life.icon,
                'club' => Icons.groups_2_outlined,
                'work' => CampusStatMark.money.icon,
                'study' => CampusStatMark.academic.icon,
                'food' => Icons.ramen_dining_outlined,
                'outings' => CampusActionMark.life.icon,
                'clubs' => Icons.groups_2_outlined,
                'special' => Icons.event_note_outlined,
                _ => CampusFallbackPolicy.failMissingConfig(
                  'dashboard_options',
                  'Unknown queued actionId "${extra.actionId}".',
                ),
              },
        sceneSource: extra.sceneSource,
        color: actionColor(extra.actionId),
        eventId: extra.id,
        entryKind: CampusDashboardEntryKind.queued,
      );

  Color actionColor(String actionId) => campusActionAccent(actionId);

  CampusActivityTag activityTagForOption(CampusDashboardActionOption option) =>
      campusActivityTagFor(
        actionId: option.actionId,
        sceneSource: option.sceneSource,
        isUrgent: option.entryKind == CampusDashboardEntryKind.queued,
        isStory: option.entryKind.isStoryOpportunity,
      );

  CampusDashboardActionOption? taskBoardAction(String actionId) {
    final candidates = [
      ...baseActions(context),
      ...socialActions(context),
    ];
    final matching = candidates
        .where((candidate) =>
            candidate.actionId == actionId ||
            campusActivityDomainFor(candidate.actionId,
                    sceneSource: candidate.sceneSource) ==
                campusActivityDomainFor(actionId))
        .toList();
    if (matching.isEmpty) return null;
    return matching.firstWhere(
      (candidate) => actionId == 'meal' && candidate.sceneSource == 'peerMeal',
      orElse: () => matching.first,
    );
  }

  String listEnergyLabel(BuildContext context, String id) {
    if (id == 'meal') return context.choose('Choose a meal', '展开选用餐方式');
    final source = taskBoardAction(id)?.sceneSource;
    final energy = CampusActionRules.actionEnergyCost(run, id,
        meal: CampusRecoveryMeal.forSource(source));
    final price = _mealPrice(id, source);
    final workMoney = id == 'work'
        ? (CampusStatPreviewEngine.previewBaseActionDeltas(
              run,
              id,
              sceneSource: source,
            )['money'] ??
            0)
        : 0;
    return [
      if (energy > 0) 'BOLT:−$energy',
      if (workMoney > 0) 'MONEY:+¥$workMoney',
      if (price > 0) ...[
        if (_mealRecoveryPreview > 0) 'BOLT:+$_mealRecoveryPreview',
        'MONEY:−¥$price',
      ],
    ].join(' · ');
  }

  List<({String label, Color color})> _formatActionCardPreview(
    CampusActionCardPreview preview, {
    bool hideMealRecoveryEnergy = false,
  }) =>
      [
        for (final entry in preview.deltas.entries)
          if (!(hideMealRecoveryEnergy &&
              entry.key == 'energy' &&
              entry.value.min > 0))
            if (entry.key == 'energy')
              (
                label: 'BOLT:${entry.value.format(entry.key)}',
                color: energyAccent,
              )
            else
              (
                label: 'ICON:${entry.key}:${entry.value.format(entry.key)}',
                color: campusStatInk(entry.key),
              ),
        if (preview.hasRisk)
          (
            label: 'ICON:chance:',
            color: softInk,
          ),
      ];

  CampusDashboardCardSummary actionCardSummary(
    String id, {
    String? sceneSource,
    DialogueScene? resolvedScene,
    bool hideMealRecoveryEnergy = false,
  }) {
    final actorContactId = resolvedScene == null || resolvedScene.isIfScene
        ? null
        : campusEventContact(run, resolvedScene)?.id;
    final preview = CampusStatPreviewEngine.previewActionCard(
      actorContactId: actorContactId,
      run,
      actionId: id,
      sceneSource: sceneSource,
      resolvedScene: resolvedScene,
    );
    final bestEnergyDelta = preview.deltas['energy']?.max ?? 0;
    return (
      stats: _formatActionCardPreview(
        preview,
        hideMealRecoveryEnergy: hideMealRecoveryEnergy,
      ),
      comboMilestones: preview.comboMilestones,
      lowEnergy: bestEnergyDelta < 0 && run.energy <= -bestEnergyDelta,
    );
  }
}

typedef CampusDashboardCardSummary = ({
  List<({String label, Color color})> stats,
  List<CampusFlowComboMilestonePreview> comboMilestones,
  bool lowEnergy,
});
