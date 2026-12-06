import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_catalog.dart';
import 'campus_dialogue_catalog.dart';
import 'campus_if_catalog.dart';
import 'campus_item_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_shop_engine.dart';

enum DialogueRiskOutcome { success, nearMiss, miss }

class DialogueRiskResolution {
  const DialogueRiskResolution({
    required this.outcome,
    required this.successChance,
    required this.insightBoosted,
    required this.feedbackZh,
    required this.feedbackEn,
  });

  final DialogueRiskOutcome outcome;
  final double successChance;
  final bool insightBoosted;
  final String feedbackZh;
  final String feedbackEn;
}

double dialogueRiskSuccessChance(
  CampusRun run,
  DialogueChoice choice, {
  bool insightBoosted = false,
}) {
  if (!choice.isRisky) return 1;
  final stat = choice.riskStat!;
  final coreValue = switch (stat) {
    'academic' => run.academic,
    'tech' => run.tech,
    'social' => run.social,
    'energy' => run.energy,
    'money' => run.tech,
    _ => 50,
  };
  var chance = choice.riskBaseChance + (coreValue - 50) * .003;
  if (run.energy >= 75) chance += .10;
  if (run.energy <= 25) chance -= .14;
  chance += ItemModifierPipeline.forRun(run).riskChanceBonus(stat);
  if (insightBoosted) chance += .08;
  return chance.clamp(.15, .92);
}

DialogueRiskResolution? resolveDialogueRisk(
  CampusRun run,
  DialogueChoice choice, {
  bool insightBoosted = false,
  Random? rng,
}) {
  if (!choice.isRisky) return null;
  final chance = dialogueRiskSuccessChance(
    run,
    choice,
    insightBoosted: insightBoosted,
  );
  final random = rng ?? Random(_stableChoiceSeed(run, choice.choiceId));
  final roll = random.nextDouble();
  final outcome = roll < chance
      ? DialogueRiskOutcome.success
      : roll < min(.98, chance + .18)
          ? DialogueRiskOutcome.nearMiss
          : DialogueRiskOutcome.miss;
  return DialogueRiskResolution(
    outcome: outcome,
    successChance: chance,
    insightBoosted: insightBoosted,
    feedbackZh: switch (outcome) {
      DialogueRiskOutcome.success => '稳稳拿下！',
      DialogueRiskOutcome.nearMiss => '差点翻车，好在糊弄过去了。',
      DialogueRiskOutcome.miss => '这次没成，但后劲很大。',
    },
    feedbackEn: switch (outcome) {
      DialogueRiskOutcome.success => 'Nailed it.',
      DialogueRiskOutcome.nearMiss => 'Scraped by—at a cost.',
      DialogueRiskOutcome.miss => 'Didn\'t work out this time—and it lingers.',
    },
  );
}

DialogueScene resolvePostAnimationDialogue(
  CampusRun run,
  String actionId, {
  Random? rng,
}) {
  final random = rng ?? Random(run.seed + run.totalWeekPlayed * 101);
  recordCampusPlannerExtraApUse(run, actionId);

  final stage3Route = _eligibleStage3Route(run, actionId);
  if (stage3Route != null) return stage3Route.stage3Scene;

  final stage2Route = _eligibleStage2Route(run, actionId);
  if (stage2Route != null) {
    final chance = campusPlannerIfBoost(run, stage2Route.id)
        ? 0.97
        : run.currentSeasonPlan == 'bored_of_routine'
            ? 0.95
            : 0.75;
    if (random.nextDouble() < chance) {
      final progress = run.ifProgress[stage2Route.id] ?? IfRouteProgress();
      run.ifProgress[stage2Route.id] = IfRouteProgress(
        stage: 2,
        pityCount: progress.pityCount,
        declinedStage3: progress.declinedStage3,
      );
      run.lockedIfRouteId = stage2Route.id;
      _applyIfReward(run, stage2Route, 2);
      return stage2Route.stage2Scene;
    }
  }

  final milestone = nextCampusNetworkMilestone(run);
  if (milestone != null && random.nextDouble() < 0.60) {
    final level = milestone.node.consumePendingMilestone()!;
    return _milestoneScene(milestone.nodeId, level);
  }

  final stage1Route = _eligibleStage1Route(run, actionId);
  if (stage1Route != null) {
    final progress = run.ifProgress[stage1Route.id] ?? IfRouteProgress();
    final lowEnergyBoost = run.energy <= 25 &&
            const {'sloth', 'galaxy_railway', 'wrath'}.contains(stage1Route.id)
        ? 0.20
        : 0.0;
    final plannerBoost = campusPlannerIfBoost(run, stage1Route.id) ? 0.35 : 0.0;
    final chance = min(
      1.0,
      0.40 + progress.pityCount * 0.15 + lowEnergyBoost + plannerBoost,
    );
    if (random.nextDouble() < chance) {
      final ordinary = _regularScene(run, actionId);
      return DialogueScene(
        sceneId: ordinary.sceneId,
        speakerNameZh: ordinary.speakerNameZh,
        speakerNameEn: ordinary.speakerNameEn,
        expressionTag: ordinary.expressionTag,
        linesZh: ordinary.linesZh,
        linesEn: ordinary.linesEn,
        choices: [...ordinary.choices, ...stage1Route.stage1Scene.choices],
      );
    }
    run.ifProgress[stage1Route.id] = IfRouteProgress(
      stage: 0,
      pityCount: progress.pityCount + 1,
      declinedStage3: progress.declinedStage3,
    );
  }

  return _regularScene(run, actionId);
}

void applyDialogueChoice(
  CampusRun run,
  DialogueScene scene,
  DialogueChoice choice, {
  DialogueRiskResolution? riskResolution,
}) {
  if (scene.sceneId.startsWith('regular:')) {
    final actionId = scene.sceneId.substring('regular:'.length);
    recordCampusNetworkInteraction(
      run,
      actionId,
    );
    run.memories.add('roguelikeScene:$actionId');
  }
  final risk = choice.isRisky
      ? riskResolution ?? resolveDialogueRisk(run, choice)
      : null;
  final riskMissed = risk?.outcome == DialogueRiskOutcome.miss;
  final riskSucceeded = risk?.outcome == DialogueRiskOutcome.success;
  if (risk != null) {
    final counter = switch (risk.outcome) {
      DialogueRiskOutcome.success => 'riskSuccessCount',
      DialogueRiskOutcome.nearMiss => 'riskNearMissCount',
      DialogueRiskOutcome.miss => 'riskMissCount',
    };
    run.roguelikeCounters.update(
      counter,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }
  final pipeline = ItemModifierPipeline.forRun(run);
  for (final entry in choice.statDeltas.entries) {
    if (riskMissed && entry.value > 0) continue;
    final currentValue = switch (entry.key) {
      'academic' => run.academic,
      'tech' => run.tech,
      'social' => run.social,
      'energy' => run.energy,
      _ => 0,
    };
    final baseDelta = riskSucceeded && entry.value > 0
        ? (entry.value * 1.35).round()
        : entry.value;
    final adjusted = baseDelta > 0
        ? pipeline.positiveStatGain(
            stat: entry.key,
            baseGain: baseDelta,
            currentValue: currentValue,
            energyBeforeAction: run.energy,
            traitId: run.traitId,
            currentSeasonPlan: run.currentSeasonPlan,
            isRegularSmallAction: !choice.isRisky,
          )
        : baseDelta;
    _addStat(run, entry.key, adjusted);
  }

  if (choice.moneyDelta > 0 && !riskMissed) {
    final baseMoney =
        riskSucceeded ? (choice.moneyDelta * 1.5).round() : choice.moneyDelta;
    final gain = pipeline.moneyGain(
      baseGain: baseMoney,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    run
      ..money += gain
      ..totalMoneyEarned += gain;
  } else if (choice.moneyDelta < 0) {
    final cost = pipeline.socialCost(
      baseCost: -choice.moneyDelta,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    run.money -= cost;
  }

  if (choice.contactDelta > 0 &&
      choice.requiredContactId != null &&
      !riskMissed) {
    _applyContactDelta(
      run,
      choice.requiredContactId!,
      scene.sceneId,
      choice.contactDelta + (riskSucceeded ? 2 : 0),
    );
  }
  if (choice.grantItemId case final itemId? when !riskMissed) {
    final daily = campusDailyItemSources[choice.choiceId];
    if (daily == null) {
      CampusShopEngine.grantItem(run, itemId);
    } else if (daily.itemId == itemId &&
        campusCanClaimDailyDrop(run, itemId) &&
        CampusShopEngine.grantItem(run, itemId)) {
      run.roguelikeCounters[campusDailyDropKey(run, itemId)] =
          run.totalWeekPlayed;
    }
  }

  if (risk?.outcome == DialogueRiskOutcome.nearMiss) {
    run
      ..energy -= 5
      ..money -= min(20, max(0, run.money));
  } else if (riskMissed) {
    run.energy -= 3;
    run.roguelikeCounters['lastRiskMissWeek'] = run.totalWeekPlayed;
  }

  final routeId = choice.riskIfRouteId ??
      choice.advanceIfRouteId ??
      _routeIdFromChoice(choice.choiceId);
  final route = routeId == null ? null : campusIfRoutesById[routeId];
  if (route == null) return;
  if (riskMissed) {
    run.roguelikeCounters.update(
      route.counterKey,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return;
  }
  final progress = run.ifProgress[route.id] ?? IfRouteProgress();

  if (choice.choiceId.startsWith('if_stage3_decline:')) {
    if (progress.stage < 3 || !progress.declinedStage3) {
      _applyIfReward(run, route, 3);
    }
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
      declinedStage3: true,
    );
    run.lockedIfRouteId = null;
    return;
  }
  if (choice.choiceId.startsWith('if_stage3_enter:')) {
    if (progress.stage < 3) _applyIfReward(run, route, 3);
    run.ifProgress[route.id] = IfRouteProgress(
      stage: 3,
      pityCount: progress.pityCount,
    );
    run
      ..lockedIfRouteId = route.id
      ..enteredIfRouteId = route.id;
    return;
  }
  if (choice.choiceId.startsWith('if_stage2_follow:')) {
    run.roguelikeCounters.update(
      route.counterKey,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    return;
  }
  if (choice.choiceId.startsWith('if_stage1_hook:') && progress.stage == 0) {
    if (_activeStage1Count(run) >= 2) return;
    run.ifProgress[route.id] = IfRouteProgress(stage: 1);
    _applyIfReward(run, route, 1);
  }
}

int _stableChoiceSeed(CampusRun run, String choiceId) {
  var choiceCode = 23;
  for (final unit in choiceId.codeUnits) {
    choiceCode = (choiceCode * 41 + unit) & 0x7fffffff;
  }
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  return (run.seed * 100003 +
          run.totalWeekPlayed * 1009 +
          slot * 97 +
          choiceCode) &
      0x7fffffff;
}

CampusIfRoute? _eligibleStage3Route(CampusRun run, String actionId) {
  if (run.totalWeekPlayed < _campaignWeek(run, 18)) return null;
  final lockedId = run.lockedIfRouteId;
  for (final route in campusIfRoutes) {
    final progress = run.ifProgress[route.id];
    if (progress?.stage != 2 || progress!.declinedStage3) continue;
    if (lockedId != null && lockedId != route.id) continue;
    if (route.stage3Condition(run, actionId)) return route;
  }
  return null;
}

CampusIfRoute? _eligibleStage2Route(CampusRun run, String actionId) {
  if (run.totalWeekPlayed < _campaignWeek(run, 10) ||
      run.totalWeekPlayed > _campaignWeek(run, 20)) {
    return null;
  }
  for (final route in _plannerWeightedRoutes(run)) {
    final progress = run.ifProgress[route.id];
    if (progress?.stage != 1 || !route.taskIds.contains(actionId)) continue;
    if (run.lockedIfRouteId != null && run.lockedIfRouteId != route.id) {
      continue;
    }
    if (route.stage2Condition(run, actionId)) return route;
  }
  return null;
}

CampusIfRoute? _eligibleStage1Route(CampusRun run, String actionId) {
  if (run.totalWeekPlayed < _campaignWeek(run, 3) ||
      run.totalWeekPlayed > _campaignWeek(run, 12)) {
    return null;
  }
  if (_activeStage1Count(run) >= 2) return null;
  for (final route in _plannerWeightedRoutes(run)) {
    final progress = run.ifProgress[route.id];
    if ((progress?.stage ?? 0) != 0 || !route.taskIds.contains(actionId)) {
      continue;
    }
    if (route.stage1Condition(run, actionId)) return route;
  }
  return null;
}

Iterable<CampusIfRoute> _plannerWeightedRoutes(CampusRun run) sync* {
  for (final route in campusIfRoutes) {
    if (campusPlannerIfBoost(run, route.id)) yield route;
  }
  for (final route in campusIfRoutes) {
    if (!campusPlannerIfBoost(run, route.id)) yield route;
  }
}

int _campaignWeek(CampusRun run, int standardWeek) => run.campaignWeeks == 7
    ? max(1, (standardWeek * 7 / 24).ceil())
    : standardWeek;

int _activeStage1Count(CampusRun run) =>
    run.ifProgress.values.where((progress) => progress.stage >= 1).length;

DialogueScene _regularScene(CampusRun run, String actionId) {
  final template = campusRegularDialogueScene(actionId);
  final category = campusDialogueCopies[actionId]?.category;
  final riskStat = switch (category) {
    'academic' => 'academic',
    'research' => 'tech',
    'social' => 'social',
    _ => 'energy',
  };
  final riskRoute = switch (riskStat) {
    'academic' => 'pride',
    'tech' => 'envy',
    'social' => 'lust',
    _ => 'sloth',
  };
  final choices = <DialogueChoice>[
    ...?template?.choices,
    if (template == null) ...[
      DialogueChoice(
        choiceId: 'regular_focus:$actionId',
        labelZh: '把刚才的思路记下来',
        labelEn: 'Write down the idea',
        statDeltas: const {'academic': 1},
        resultTextZh: '你把最关键的一句写进了本周笔记。',
        resultTextEn: 'You save the key idea in this week’s notes.',
      ),
      DialogueChoice(
        choiceId: 'regular_chat:$actionId',
        labelZh: '和身边的人聊两句',
        labelEn: 'Talk with someone nearby',
        statDeltas: const {'social': 1},
        resultTextZh: '短短几句话，让这次行动有了可以记住的余温。',
        resultTextEn:
            'A brief exchange gives the moment a warmth worth remembering.',
      ),
    ],
    DialogueChoice(
      choiceId: 'regular_risk:$actionId',
      labelZh: '趁手感正好再往前试一步',
      labelEn: 'Push one step further while it feels right',
      statDeltas: {riskStat: 3},
      riskStat: riskStat,
      riskBaseChance: .52,
      riskIfRouteId: riskRoute,
      resultTextZh: '这一步踩得很准，额外进展比预想中更快。',
      resultTextEn:
          'The move lands cleanly and progress comes faster than expected.',
      riskNearTextZh: '差一点就乱了节奏，好在最后还是勉强接住。',
      riskNearTextEn:
          'The rhythm almost breaks, but you catch it at the last moment.',
      riskMissTextZh: '这次用力过猛，大家对视一眼后默契地换回稳妥方案。',
      riskMissTextEn:
          'You overreach this time, and everyone quietly returns to the safer plan.',
    ),
  ];
  for (final itemId in run.equippedItemIds) {
    final item = campusItemsById[itemId];
    if (item?.unlockedChoiceTag == null) continue;
    choices.add(DialogueChoice(
      choiceId: 'item:${item!.unlockedChoiceTag}:$actionId',
      labelZh: '【${item.nameZh}】试试专属联动',
      labelEn: '【${item.nameEn}】Use item link',
      requiredItemId: item.id,
      statDeltas: const {'tech': 1, 'social': 1},
      resultTextZh: '${item.nameZh} 让现场多出了一种新的解法。',
      resultTextEn: '${item.nameEn} opens another way through the moment.',
    ));
  }
  return DialogueScene(
    sceneId: 'regular:$actionId',
    speakerNameZh: template?.speakerNameZh ?? '校园一隅',
    speakerNameEn: template?.speakerNameEn ?? 'A corner of campus',
    expressionTag: template?.expressionTag ?? 'normal',
    linesZh: template?.linesZh ?? const ['动画停下后，刚才的行动还留着一点回声。', '你决定怎样收住这一刻？'],
    linesEn: template?.linesEn ??
        const [
          'After the animation stops, the action leaves a faint echo.',
          'How will you bring this moment to a close?',
        ],
    choices: choices,
  );
}

DialogueScene _milestoneScene(String nodeId, int level) => DialogueScene(
      sceneId: 'network_milestone:$nodeId:$level',
      speakerNameZh: _networkName(nodeId),
      expressionTag: 'bond_level_$level',
      linesZh: ['熟络度跨过 Lv$level，这段关系有了新的默契。'],
      choices: [
        DialogueChoice(
          choiceId: 'network_reply:$nodeId:$level',
          labelZh: '认真回应这份默契',
          requiredContactId: nodeId,
          contactDelta: 5,
          statDeltas: const {'social': 2},
          resultTextZh: '你们都记住了这次没有敷衍的回应。',
        ),
        DialogueChoice(
          choiceId: 'network_keep:$nodeId:$level',
          labelZh: '把这件小事记在心里',
          resultTextZh: '不必说得太满，关系也已经向前走了。',
        ),
      ],
    );

String _networkName(String id) => switch (id) {
      'roommate' => '室友 / 游戏搭子',
      'study_partner' => '同专业学习伙伴',
      'crush' => '心动对象',
      'senior' => '耀眼的学长 / 学姐',
      'rival' => '同届天花板 / 竞争者',
      'mentor_club' => '导师 / 助教与社团熟人',
      _ when id.startsWith('crush_') => '心动对象',
      _ => '校园熟人',
    };

void _applyContactDelta(
  CampusRun run,
  String nodeId,
  String actionId,
  int points,
) {
  final node = run.socialNetwork[nodeId];
  if (node != null || campusNetworkTaskIds.containsKey(nodeId)) {
    run.socialNetwork
        .putIfAbsent(nodeId, CampusNetworkNode.new)
        .addInteraction(actionId, points: points);
    return;
  }
  if (nodeId.startsWith('crush_')) {
    run.crushTargets
        .putIfAbsent(nodeId, CampusNetworkNode.new)
        .addInteraction(actionId, points: points);
  }
}

void _applyIfReward(CampusRun run, CampusIfRoute route, int stage) {
  final reward = route.stageRewards[stage] ?? const <String, int>{};
  for (final entry in reward.entries) {
    _addStat(run, entry.key, entry.value);
    if (entry.key == 'money' && entry.value > 0) {
      run.totalMoneyEarned += entry.value;
    }
  }
}

void _addStat(CampusRun run, String stat, int delta) {
  switch (stat) {
    case 'academic':
      run.academic += delta;
      break;
    case 'tech':
      run.tech += delta;
      break;
    case 'social':
      run.social += delta;
      break;
    case 'energy':
      run.energy += delta;
      break;
    case 'money':
      run.money += delta;
      break;
  }
}

String? _routeIdFromChoice(String choiceId) {
  final separator = choiceId.lastIndexOf(':');
  return separator < 0 ? null : choiceId.substring(separator + 1);
}
