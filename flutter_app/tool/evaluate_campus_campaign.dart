import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';

enum Player {
  mixed('have_fun', 'take_rest', 'social', ''),
  scholar('perfect_gpa', 'want_gpa', 'academic', 'class'),
  researcher('tech_lover', 'grind_hard', 'tech', 'research'),
  social('popular_maybe', 'play_hard', 'social', 'social'),
  hit('have_fun', 'make_money', 'money', 'work');

  const Player(this.trait, this.plan, this.stat, this.preferred);
  final String trait, plan, stat, preferred;
}

enum Lane { normal, festival, queued, route, milestone }

typedef Card = ({String action, String source});
typedef Play = ({
  Card card,
  DialogueScene scene,
  Lane lane,
  String? eventId,
  CampusStoryEffect? effect,
});

const actions = <Card>[
  (action: 'class', source: 'gcc'),
  (action: 'research', source: 'lab'),
  (action: 'social', source: 'peerMeal'),
  (action: 'club', source: 'expo'),
  (action: 'life', source: 'baySunset'),
  (action: 'work', source: 'fair'),
];
const meals = <Card>[
  (action: 'meal', source: 'campusBreakfast'),
  (action: 'meal', source: 'noodlePickup'),
  (action: 'meal', source: 'peerMeal'),
];
const rest = (action: 'rest', source: 'rest');

/// Headless player policies, not a claim about how often real players do
/// anything. No action-count cutoff, no save-file writes and no injected
/// grades, cash, relationships, plot progress or ending. Randomized voluntary
/// rest is a player decision, never a constraint on continuing the game.
/// Run from flutter_app: dart run tool/evaluate_campus_campaign.dart 4 700001
void main(List<String> args) {
  final seeds = args.isEmpty ? 1 : int.parse(args.first);
  final firstSeed = args.length < 2 ? 700001 : int.parse(args[1]);
  if (seeds < 1 || args.length > 2) {
    throw ArgumentError(
        'Usage: evaluate_campus_campaign.dart [seeds] [firstSeed]');
  }
  final catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync());
  for (final weeks in [7, 24]) {
    for (final player in Player.values) {
      final endings = <String, int>{};
      var failed = 0;
      for (var i = 0; i < seeds; i++) {
        final seed = firstSeed + i;
        final majors = CampusRun.supportedMajorIds.toList()..sort();
        final major = majors[(seed - firstSeed).abs() % majors.length];
        final profiler = Campaign(catalog, player, seed, weeks, major);
        try {
          final record = profiler.play();
          endings.update(record['ending'] as String, (n) => n + 1,
              ifAbsent: () => 1);
          stdout.writeln(jsonEncode({'type': 'campaign', ...record}));
        } catch (error, stack) {
          failed++;
          stderr.writeln(jsonEncode({
            'type': 'error',
            'seed': seed,
            'weeks': weeks,
            'player': player.name,
            'action': profiler.last,
            'error': '$error',
            'location': stack.toString().split(String.fromCharCode(10)).first,
          }));
        }
      }
      stdout.writeln(jsonEncode({
        'type': 'summary',
        'weeks': weeks,
        'player': player.name,
        'samples': seeds,
        'completed': seeds - failed,
        'errors': failed,
        'endings': endings,
      }));
      if (failed > 0) exitCode = 1;
    }
  }
}

class Campaign {
  Campaign(GameCatalog catalog, this.player, this.seed, this.weeks, this.major)
      : engine = GameEngine(catalog, seed),
        decision = Random(seed ^ 0x391fa3);

  final GameEngine engine;
  final Player player;
  final int seed, weeks;
  final String major;
  final Random decision;
  GameSave save = GameSave();
  CampusRun get run => save.campus!;
  String last = 'start';
  final totals = <String, int>{};
  final weekRows = <Json>[];
  final itemFirstWeek = <String, int>{};
  final itemSource = <String, String>{};
  final seen = <String, int>{};
  final choiceOutcomes = <String, int>{};

  void add(String key, [int by = 1]) {
    totals.update(key, (n) => n + by, ifAbsent: () => by);
  }

  void command(String kind, [Json args = const {}]) {
    last = kind;
    save = engine.apply(save, GameAction.campus, {'action': kind, ...args});
  }

  List<String> _selectCourses(int session, [CampusRun? progress]) {
    bool valid(List<String> ids) => isValidCourseSelection(
          major,
          ids,
          sessionIndex: session,
          progress: progress,
        );
    final preset = presetCourseIdsForMajor(
      major,
      sessionIndex: session,
      progress: progress,
    );
    if (valid(preset)) return preset;
    add('unavailableCoursePresets');
    // Choose only combinations the actual selector accepts.
    final selected = <String>[];
    for (final id in selectableCourseIdsForMajor(major)) {
      if (valid([...selected, id])) selected.add(id);
    }
    if (!valid(selected)) {
      throw StateError('No valid course selection: $major, session $session');
    }
    return selected;
  }

  Json play() {
    command('start', {
      'seed': seed,
      'campaignWeeks': weeks,
      'majorId': major,
      'traitId': player.trait,
      'courseIds': _selectCourses(1),
    });
    var currentWeek = 0;
    var turns = 0;
    var sparkRolls = 0;
    var sparkHits = 0;
    var sparkGain = 0.0;
    var maxHit = 0;
    var actionEnergy = 0;
    var milestoneEnergy = 0;
    var weeklyStartEnergy = 0;
    var weeklyStartMoney = 0;
    var actionNetEnergy = 0;
    while (run.phase != CampusPhase.finale) {
      final week = run.totalWeekPlayed;
      if (currentWeek != week) {
        currentWeek = week;
        turns = 0;
        sparkRolls = sparkHits =
            maxHit = actionEnergy = milestoneEnergy = actionNetEnergy = 0;
        sparkGain = 0;
        weeklyStartEnergy = run.energy;
        weeklyStartMoney = run.money;
        if (run.courseSelectionOpen) {
          command('roguelikeCourses', {
            'courseIds': _selectCourses(run.sessionIndex, run),
          });
          add('courseSelections');
        }
        if (run.weekInSession == 1) {
          command('roguelikeSeasonPlan', {'planId': player.plan});
          add('termPlans');
        }
        _shop(week);
      }
      if (CampusWeeklyClassEngine.needsClass(run)) {
        final lesson = CampusWeeklyClassEngine.buildSession(run);
        final choices = lesson.dialogue.choices.where((choice) {
          final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
          return buff != null &&
              CampusWeeklyClassEngine.energyCost(run, buff) <= run.energy;
        }).toList();
        final favorite = player == Player.researcher
            ? WeeklyClassBuff.practice
            : WeeklyClassBuff.notes;
        final choice =
            choices.where((c) => c.choiceId == favorite.choiceId).firstOrNull ??
                choices.first;
        command(
            'roguelikeWeeklyClass', {'taskId': choice.choiceId, 'week': week});
        add('weeklyClassChoices');
        continue;
      }
      final owned = run.ownedItemIds.toSet();
      final plan = _next(turns);
      final choices = _options(plan);
      final choice = _choose(choices);
      final approved = approvedCampusEventsById[plan.scene.sceneId];
      var source = plan.card.source;
      if (approved != null) {
        source = approved.sceneKeyFor(run);
        if (plan.lane != Lane.festival) {
          command('roguelikeDiscoverScene', {
            'actionId': plan.card.action,
            'source': plan.card.source,
            'eventId': approved.id,
            'sceneKey': source,
            'week': week,
          });
        }
      }
      final primaryCard = player == Player.hit &&
              plan.lane == Lane.normal &&
              plan.card.action != 'rest'
          ? CampusTaskBoardEngine.matchingActiveCards(run, plan.card.action)
              .firstOrNull
              ?.id
          : null;
      final prepared =
          CampusActionCoordinator.prepareChoice(CampusActionRequest(
        previousRun: run,
        actionId: plan.card.action,
        scene: plan.scene,
        choice: choice,
        sceneSource: source,
        pendingEventId: plan.eventId,
        pendingTaskCardId: primaryCard,
        pendingTargetContactId: source == 'dateMeet' ? run.activeCrushId : null,
        storyEffect: plan.effect,
      ));
      if (prepared == null) {
        throw StateError('Unselectable choice ${choice.choiceId}');
      }
      final beforeEnergy = run.energy;
      final beforeEmergency =
          run.roguelikeCounters['emergencyRecoveryCount'] ?? 0;
      save.campus = prepared.draft;
      last = 'settle week $week ${plan.scene.sceneId} ${choice.choiceId}';
      CampusActionMetrics metrics = emptyCampusActionMetrics;
      save = engine.apply(
          save,
          GameAction.campus,
          {
            'action': 'roguelikeAction',
            'taskId': plan.card.action,
            'settlement': prepared.settlement,
          },
          (value) => metrics = value);
      add('lane:${plan.lane.name}');
      if (plan.card.action != 'rest' && !prepared.exhaustedBeforeAction) {
        add('action:${plan.card.action}');
        turns++;
        actionEnergy += metrics.actionEnergyCost;
      }
      seen.update(plan.scene.sceneId, (n) => n + 1, ifAbsent: () => 1);
      if (prepared.risk case final risk?) {
        choiceOutcomes.update(risk.outcome.name, (n) => n + 1,
            ifAbsent: () => 1);
      }
      if (prepared.settlement.performance?.sparkContext case final spark?) {
        sparkRolls++;
        if (spark.triggered) {
          sparkHits++;
          sparkGain += spark.gainMultiplier;
        }
      }
      for (final milestone in metrics.hitMilestones) {
        add('hitMilestones');
        add('hitMilestone:${milestone.milestoneStacks}');
        milestoneEnergy += milestone.energyGained;
        if (milestone.milestoneStacks > maxHit) {
          maxHit = milestone.milestoneStacks;
        }
        if (milestone.droppedItemId case final itemId?) {
          itemFirstWeek.putIfAbsent(itemId, () => week);
          itemSource.putIfAbsent(itemId, () => 'hitMilestone');
        }
      }
      if (run.flowCombo > maxHit) maxHit = run.flowCombo;
      _recordNewItems(owned, week, 'action:${plan.lane.name}');
      final ended =
          run.totalWeekPlayed != week || run.phase == CampusPhase.finale;
      if (!ended) actionNetEnergy += run.energy - beforeEnergy;
      if (ended) {
        final emergency =
            (run.roguelikeCounters['emergencyRecoveryCount'] ?? 0) >
                beforeEmergency;
        if (emergency) add('forcedRest');
        weekRows.add({
          'week': week,
          'actions': turns,
          'sparkRolls': sparkRolls,
          'sparkHits': sparkHits,
          'meanSparkMultiplier': sparkHits == 0 ? null : sparkGain / sparkHits,
          'peakHit': maxHit,
          'hitEnergy': milestoneEnergy,
          'actionEnergyCost': actionEnergy,
          'netEnergyDuringActionsExcludingWeekTransition': actionNetEnergy,
          'startEnergy': weeklyStartEnergy,
          'startCash': weeklyStartMoney,
          'endingEnergy': run.roguelikeCounters['lastWeekEndingEnergy'],
          'cashAfterSettlement': run.money,
          'endReason': emergency ? 'exhausted' : 'playerChoseRest',
          'equipment': run.equippedItemIds.toList(),
        });
      }
    }
    if (weekRows.length != weeks) {
      throw StateError('Expected $weeks settled weeks, got ${weekRows.length}');
    }
    return {
      'player': player.name,
      'seed': seed,
      'major': major,
      'weeks': weeks,
      'ending': evaluateRoguelikeEnding(run).id,
      'stats': {
        'academic': run.academic,
        'research': run.tech,
        'social': run.social,
        'money': run.money,
        'energy': run.energy
      },
      'counts': totals,
      'weekTrace': weekRows,
      'scenes': seen,
      'choiceOutcomes': choiceOutcomes,
      'firstAcquiredWeek': itemFirstWeek,
      'firstAcquiredFrom': itemSource,
      'highestCrushLevel': run.highestCrushLevel,
      'ifStages': {
        for (final entry in run.ifProgress.entries) entry.key: entry.value.stage
      },
    };
  }

  void _recordNewItems(Set<String> before, int week, String source) {
    for (final id in run.ownedItemIds.where((id) => !before.contains(id))) {
      itemFirstWeek.putIfAbsent(id, () => week);
      itemSource.putIfAbsent(id, () => source);
    }
  }

  void _shop(int week) {
    if (run.equippedItemIds.length >= CampusRun.maxEquippedItems) return;
    final before = run.ownedItemIds.toSet();
    final offers = run.weeklyShopOfferIds.toList();
    if (player == Player.hit) {
      int score(String id) {
        final mods =
            campusItemsById[id]?.statModifiers ?? const <String, int>{};
        return (mods['sparkEnergyRecovery'] ?? 0) * 10 +
            (mods['energyCostReductionPercent'] ?? 0);
      }

      offers.sort((a, b) => score(b).compareTo(score(a)));
    } else {
      offers.shuffle(decision);
    }
    for (final id in offers) {
      if (campusItemsById[id]?.isConsumable != false || before.contains(id)) {
        continue;
      }
      try {
        command('roguelikePurchase', {'itemId': id});
      } on CampusActionError {
        // The visible offer may still be unaffordable or unavailable for purchase.
        continue;
      }
      _recordNewItems(before, week, 'shop');
      add('purchases');
      break;
    }
  }

  Play _resolve(Card card, Lane lane,
      {QueuedCampusStory? event,
      bool guaranteedRoute = false,
      bool stageOne = true}) {
    CampusStoryEffect? effect;
    final preview = CampusRun.fromJson(run.toJson());
    final scene = event?.dialogueFor(preview) ??
        resolvePostAnimationDialogue(
          preview,
          card.action,
          sceneSource: card.source,
          forceIfOpportunity: guaranteedRoute,
          includeIfRoutes: lane == Lane.route,
          includeMilestones: lane == Lane.milestone,
          includeStageOne: stageOne,
          allowApproved: lane == Lane.normal && _mealPrice(card) == 0,
          onStoryEffect: (value) => effect = value,
        );
    return (
      card: card,
      scene: scene,
      lane: lane,
      eventId: event?.id,
      effect: effect
    );
  }

  int _mealPrice(Card card) => card.action == 'meal'
      ? CampusActionRules.recoveryMealPrice(
          run, CampusRecoveryMeal.forSource(card.source))
      : 0;

  List<DialogueChoice> _options(Play play) {
    final approved = approvedCampusEventsById[play.scene.sceneId] != null;
    return [
      for (final c in play.scene.choices)
        if (choiceMeetsStatRequirements(run, c) &&
            dialogueChoiceRequiredCash(run, c) +
                    (approved ? 0 : _mealPrice(play.card)) <=
                run.money &&
            (!approved || (c.statDeltas['energy'] ?? 0) >= -run.energy) &&
            (c.requiredItemId == null ||
                run.ownedItemIds.contains(c.requiredItemId) ||
                (run.consumables[c.requiredItemId] ?? 0) > 0))
          c,
    ];
  }

  DialogueChoice _choose(List<DialogueChoice> choices) {
    final explored = decision.nextDouble() < .18;
    if (explored) return choices[decision.nextInt(choices.length)];
    final safe = choices.where((c) => !c.isRisky).toList();
    final base = safe.isEmpty ? choices : safe;
    final relevant = base
        .where((c) =>
            (c.statDeltas[player.stat] ?? 0) > 0 ||
            (player.stat == 'money' && c.moneyDelta > 0))
        .toList();
    final pool = relevant.isEmpty ? base : relevant;
    return pool[decision.nextInt(pool.length)];
  }

  Play _next(int turns) {
    if (autoFestivalForWeek(run) case final festival?) {
      final play = (
        card: (action: 'life', source: festival.sceneKeyFor(run)),
        scene: festival.dialogueFor(run),
        lane: Lane.festival,
        eventId: null,
        effect: (CampusRun draft, double _, Object? __) {
          draft.roguelikeCounters['autoFestivalShownWeek'] =
              draft.totalWeekPlayed;
        },
      );
      if (_options(play).isNotEmpty) return play;
    }
    // Rest has a positive probability after activity, varying with current
    // energy and policy. There is no weekly step limit or synthetic stop.
    final ratio = run.energy / CampusActionRules.energyMaxForRun(run);
    if (turns > 0 &&
        decision.nextDouble() <
            (player == Player.hit ? .025 : .075) + (1 - ratio) * .10) {
      return _resolve(rest, Lane.normal);
    }
    final cards = [
      ...actions,
      ...meals,
      if (run.crushIds.isNotEmpty) (action: 'meal', source: 'dateMeet'),
    ];
    if (decision.nextDouble() < .36) {
      Play? route;
      var rank = 0;
      for (final card in [...cards, rest]) {
        if (_mealPrice(card) > run.money) continue;
        var play =
            _resolve(card, Lane.route, guaranteedRoute: true, stageOne: false);
        if (!play.scene.isIfScene && rank < 1) {
          play = _resolve(card, Lane.route);
        }
        if (!play.scene.isIfScene || _options(play).isEmpty) continue;
        final id = play.scene.sceneId;
        final score = id.endsWith('_stage3')
            ? 3
            : id.endsWith('_stage2')
                ? 2
                : 1;
        if (score > rank) {
          route = play;
          rank = score;
        }
        if (rank == 3) break;
      }
      if (route != null) return route;
      for (final card in cards) {
        final play = _resolve(card, Lane.milestone, stageOne: false);
        if (play.scene.isMilestoneScene && _options(play).isNotEmpty) {
          return play;
        }
      }
      final queued = campusExtraEventsForWeek(run).toList()..shuffle(decision);
      for (final event in queued) {
        final play = _resolve(
            (action: event.actionId, source: event.sceneSource), Lane.queued,
            event: event);
        if (_options(play).isNotEmpty) return play;
      }
    }
    cards.shuffle(decision);
    final wantsMeal = ratio < .42;
    if (wantsMeal ||
        (player.preferred.isNotEmpty && decision.nextDouble() < .72)) {
      int weight(Card c) => wantsMeal &&
              CampusActionRules.canUseRecoveryMeal(
                  run, CampusRecoveryMeal.forSource(c.source))
          ? 2
          : c.action == player.preferred
              ? 1
              : 0;
      cards.sort((a, b) => weight(b).compareTo(weight(a)));
    }
    for (final card in cards) {
      if (_mealPrice(card) > run.money) continue;
      final play = _resolve(card, Lane.normal);
      if (_options(play).isNotEmpty) return play;
    }
    return _resolve(rest, Lane.normal);
  }
}
