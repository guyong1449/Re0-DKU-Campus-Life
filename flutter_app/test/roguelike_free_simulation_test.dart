import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

enum _FreeStrategy {
  scholar,
  researcher,
  romance,
  clubLife,
  careerBuilder,
  freeform,
}

const _regularEndingIds = [
  'meeting_you',
  'this_war_of_mine',
  'dream_within_dream',
  'trade_time_for_world',
  'dance_hall',
  'unresolvable',
  'college_daily_life',
];

class _FreeMetrics {
  var runs = 0;
  var completed = 0;
  var deadlocks = 0;
  var actions = 0;
  var eventSelections = 0;
  var academicSum = 0;
  var techSum = 0;
  var socialSum = 0;
  var energySum = 0;
  var moneySum = 0;
  var academicCaps = 0;
  var techCaps = 0;
  var socialCaps = 0;
  var energyCaps = 0;
  var moneyInflow = 0;
  var moneyOutflow = 0;
  var energyRecovered = 0;
  var energySpent = 0;
  var equippedSlots = 0;
  var riskSuccess = 0;
  var riskNear = 0;
  var riskMiss = 0;
  var insightsUsed = 0;
  var exceptional = 0;
  var normal = 0;
  var distracted = 0;
  final endingCounts = <String, int>{};
  final poolCounts = <CampusEventPool, int>{};
  final seenExtraEventIds = <String>{};
  final weekEndReasonCounts = <int, int>{};

  int get riskTotal => riskSuccess + riskNear + riskMiss;

  void trackDelta(CampusRun run, int moneyBefore, int energyBefore) {
    final moneyDelta = run.money - moneyBefore;
    final energyDelta = run.energy - energyBefore;
    if (moneyDelta >= 0) {
      moneyInflow += moneyDelta;
    } else {
      moneyOutflow -= moneyDelta;
    }
    if (energyDelta >= 0) {
      energyRecovered += energyDelta;
    } else {
      energySpent -= energyDelta;
    }
  }
}

void main() {
  late _FreeMetrics metrics;

  setUpAll(() {
    metrics = _runFreeSimulation();
    final endings = {
      for (final id in _regularEndingIds)
        id: (metrics.endingCounts[id] ?? 0) / metrics.runs,
    };
    final risk = {
      'success': metrics.riskSuccess / metrics.riskTotal,
      'near': metrics.riskNear / metrics.riskTotal,
      'miss': metrics.riskMiss / metrics.riskTotal,
    };
    final means = {
      'academic': metrics.academicSum / metrics.runs,
      'tech': metrics.techSum / metrics.runs,
      'social': metrics.socialSum / metrics.runs,
      'energy': metrics.energySum / metrics.runs,
    };
    final caps = {
      'academic': metrics.academicCaps / metrics.runs,
      'tech': metrics.techCaps / metrics.runs,
      'social': metrics.socialCaps / metrics.runs,
      'energy': metrics.energyCaps / metrics.runs,
    };
    debugPrint('FREE_BALANCE_METRICS runs=${metrics.runs} '
        'deadlocks=${metrics.deadlocks} actions=${metrics.actions} '
        'events=${metrics.eventSelections} pools=${metrics.poolCounts} '
        'extraEvents=${metrics.seenExtraEventIds.length}/${campusExtraEvents.length} '
        'means=$means caps=$caps endings=$endings risk=$risk '
        'insightRate=${metrics.insightsUsed / metrics.riskTotal} '
        'avgMoney=${metrics.moneySum / metrics.runs} '
        'moneyInOut=${metrics.moneyInflow / metrics.runs}/'
        '${metrics.moneyOutflow / metrics.runs} '
        'avgEnergy=${metrics.energySum / metrics.runs} '
        'energyRecoveredSpent=${metrics.energyRecovered / metrics.runs}/'
        '${metrics.energySpent / metrics.runs} '
        'avgEquipped=${metrics.equippedSlots / metrics.runs} '
        'performance=${metrics.exceptional}/${metrics.normal}/'
        '${metrics.distracted} weekEnds=${metrics.weekEndReasonCounts}');
  });

  test('3000 free campaigns finish energy-driven weeks', () {
    expect(metrics.runs, 3000);
    expect(metrics.completed, 3000);
    expect(metrics.actions, inInclusiveRange(3000 * 24 * 2, 3000 * 24 * 8));
    expect(metrics.deadlocks, 0);
    expect(metrics.weekEndReasonCounts[1] ?? 0, greaterThan(0),
        reason: 'early rest');
    expect(metrics.weekEndReasonCounts[3] ?? 0, greaterThan(0),
        reason: 'exhaustion');
  });

  test('free runs exercise every hidden probability and event layer', () {
    expect(metrics.eventSelections, inInclusiveRange(3000 * 24, 3000 * 48));
    for (final pool in CampusEventPool.values) {
      expect(metrics.poolCounts[pool] ?? 0, greaterThan(metrics.runs * 2),
          reason: pool.name);
    }
    expect(
      metrics.seenExtraEventIds
              .where(campusOrdinaryRandomEventIds.contains)
              .length /
          campusOrdinaryRandomEventIds.length,
      greaterThanOrEqualTo(.85),
      reason: 'The slim ordinary pool still needs broad natural coverage.',
    );
    expect(metrics.exceptional, greaterThan(0));
    expect(metrics.normal, greaterThan(0));
    expect(metrics.distracted, greaterThan(0));
    expect(metrics.equippedSlots / metrics.runs, greaterThan(1.5));
  });

  test('four dimensions remain bounded under energy pacing', () {
    final statMeans = [
      metrics.academicSum / metrics.runs,
      metrics.techSum / metrics.runs,
      metrics.socialSum / metrics.runs,
    ];
    for (final mean in statMeans) {
      expect(mean, inInclusiveRange(20, 100));
    }
    expect(metrics.energySum / metrics.runs, inInclusiveRange(20, 130));
    expect(metrics.academicCaps / metrics.runs, lessThan(.90));
    expect(metrics.techCaps / metrics.runs, lessThan(.75));
    expect(metrics.socialCaps / metrics.runs, lessThan(.95));
    expect(metrics.energyCaps / metrics.runs, inInclusiveRange(.50, .90));
  });

  test('risky outcomes and consumable insights all occur naturally', () {
    // Authored scenes need not offer a risk option. Require at least one
    // actual risk selection per campaign on average, with all outcomes below.
    expect(metrics.riskTotal, greaterThan(metrics.runs));
    final success = metrics.riskSuccess / metrics.riskTotal;
    final near = metrics.riskNear / metrics.riskTotal;
    final miss = metrics.riskMiss / metrics.riskTotal;
    expect(success, inInclusiveRange(.40, .85));
    expect(near, inInclusiveRange(.05, .35));
    expect(miss, inInclusiveRange(.03, .35));
    expect(
        metrics.insightsUsed / metrics.riskTotal, inInclusiveRange(.05, .70));
  });

  test('cash and energy retain meaningful inflow and outflow', () {
    expect(metrics.moneyInflow / metrics.runs, greaterThan(1000));
    expect(metrics.moneyOutflow / metrics.runs, greaterThan(200));
    expect(metrics.moneySum / metrics.runs, inInclusiveRange(50, 5000));
    expect(metrics.energyRecovered / metrics.runs, greaterThan(100));
    expect(metrics.energySpent / metrics.runs, greaterThan(100));
    expect(metrics.energySum / metrics.runs, greaterThan(0));
  });

  test('free policies yield a broad ending mix without terminal overrides', () {
    final reached = _regularEndingIds
        .where((id) => (metrics.endingCounts[id] ?? 0) > 0)
        .toSet();
    expect(reached.length, greaterThanOrEqualTo(5));
    final largest = metrics.endingCounts.values.reduce(max) / metrics.runs;
    expect(largest, lessThan(.70));
  });
}

_FreeMetrics _runFreeSimulation() {
  final metrics = _FreeMetrics();
  for (final strategy in _FreeStrategy.values) {
    for (var index = 0; index < 500; index++) {
      final seed = strategy.index * 100000 + index + 700001;
      final run = CampusRun(seed)
        ..majorId = const [
          'humanities',
          'ds',
          'global_china',
          'media_arts',
          'global_health',
          'amcs',
        ][strategy.index]
        ..traitId = _traitFor(strategy, index)
        ..enrolledCourseIds = ['MATH105', 'CS101', 'CCORE101']
        ..currentSeasonPlan = _planFor(strategy);
      CampusRoguelikeEngine.initializeNewRun(run);
      CampusShopEngine.refreshWeeklyOffers(run, seed: seed);
      metrics.runs++;

      while ((run.roguelikeCounters['campaignComplete'] ?? 0) == 0) {
        final slot = run.roguelikeCounters['actionSlot'] ?? 1;
        final week = run.totalWeekPlayed;
        final events = campusExtraEventsForWeek(run);
        final event = slot <= events.length ? events[slot - 1] : null;
        final actionId = event?.actionId ??
            _chooseFreeAction(run, strategy, slot, seed + week * 101);
        final scene = event?.dialogueFor(run) ??
            resolvePostAnimationDialogue(
              run,
              _sceneFor(actionId, strategy),
              rng: Random(seed + week * 1009 + slot * 43),
            );
        final choice = _chooseChoice(
          run,
          scene,
          strategy,
          seed + week * 811 + slot * 67,
        );
        final moneyBeforeDialogue = run.money;
        final energyBeforeDialogue = run.energy;
        final risk = _resolveFreeRisk(
          run,
          choice,
          seed + week * 1223 + slot * 79,
        );
        applyDialogueChoice(run, scene, choice, riskResolution: risk);
        if (strategy == _FreeStrategy.romance && actionId == 'meal') {
          run.crushTargets
              .putIfAbsent('crush_1', CampusNetworkNode.new)
              .addInteraction('dateMeet', points: 10);
        }
        if (strategy == _FreeStrategy.romance && _highestCrushLevel(run) >= 3) {
          run.memories.add('mem:romantic_choice');
        }
        if (strategy == _FreeStrategy.romance && _highestCrushLevel(run) >= 4) {
          run.memories.add('mem:rescheduled_date');
        }
        if (strategy == _FreeStrategy.romance && _highestCrushLevel(run) >= 5) {
          run.memories.add('mem:made_it_up');
        }
        metrics.trackDelta(run, moneyBeforeDialogue, energyBeforeDialogue);
        if (event != null) {
          metrics.eventSelections++;
          metrics.seenExtraEventIds.add(event.id);
          metrics.poolCounts.update(
            event.pool,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
          completeCampusExtraEvent(run, event.id);
        }

        final moneyBeforeAction = run.money;
        final energyBeforeAction = run.energy;
        final advance = CampusRoguelikeEngine.performAction(run, actionId);
        metrics.actions++;
        metrics.trackDelta(run, moneyBeforeAction, energyBeforeAction);
        if (advance.weekSettled) {
          final reason = run.roguelikeCounters['lastWeekEndReason'] ?? 0;
          metrics.weekEndReasonCounts.update(
            reason,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        if (advance.weekSettled && !advance.campaignComplete) {
          _shopAndEquip(run, strategy, metrics);
          if (advance.requiresSeasonPlan) {
            run
              ..currentSeasonPlan = _planFor(strategy)
              ..chosenSeasonPlans.add(_planFor(strategy));
          }
        }
      }

      final ending = evaluateRoguelikeEnding(run);
      metrics.endingCounts.update(
        ending.id,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      metrics
        ..academicSum += run.academic
        ..techSum += run.tech
        ..socialSum += run.social
        ..energySum += run.energy
        ..moneySum += run.money
        ..academicCaps += run.academic >= 100 ? 1 : 0
        ..techCaps += run.tech >= 100 ? 1 : 0
        ..socialCaps += run.social >= 100 ? 1 : 0
        ..energyCaps +=
            run.energy >= CampusRoguelikeEngine.energyMaxForRun(run) ? 1 : 0
        ..equippedSlots += run.equippedItemIds.length
        ..riskSuccess += run.roguelikeCounters['riskSuccessCount'] ?? 0
        ..riskNear += run.roguelikeCounters['riskNearMissCount'] ?? 0
        ..riskMiss += run.roguelikeCounters['riskMissCount'] ?? 0
        ..insightsUsed +=
            run.roguelikeCounters['riskInsightConsumablesUsed'] ?? 0
        ..exceptional += run.roguelikeCounters['performanceexceptional'] ?? 0
        ..normal += run.roguelikeCounters['performancenormal'] ?? 0
        ..distracted += run.roguelikeCounters['performancedistracted'] ?? 0;
      if (run.totalWeekPlayed == 24 &&
          (run.roguelikeCounters['campaignComplete'] ?? 0) == 1 &&
          run.energy > 0) {
        metrics.completed++;
      } else {
        metrics.deadlocks++;
      }
    }
  }
  return metrics;
}

String _traitFor(_FreeStrategy strategy, int index) => switch (strategy) {
      _FreeStrategy.scholar => 'perfect_gpa',
      _FreeStrategy.researcher => 'tech_lover',
      _FreeStrategy.romance || _FreeStrategy.clubLife => 'popular_maybe',
      _FreeStrategy.careerBuilder => 'tech_lover',
      _FreeStrategy.freeform => index.isEven ? 'have_fun' : 'perfect_gpa',
    };

String _planFor(_FreeStrategy strategy) => switch (strategy) {
      _FreeStrategy.scholar => 'want_gpa',
      _FreeStrategy.researcher => 'grind_hard',
      _FreeStrategy.romance || _FreeStrategy.clubLife => 'play_hard',
      _FreeStrategy.careerBuilder => 'make_money',
      _FreeStrategy.freeform => 'take_rest',
    };

String _chooseFreeAction(
  CampusRun run,
  _FreeStrategy strategy,
  int slot,
  int seed,
) {
  if (strategy == _FreeStrategy.freeform) {
    if (run.traitId == 'have_fun') return 'work';
    return slot.isOdd ? 'rest' : 'work';
  }
  if (campusIfRoutesById.containsKey('streamer') &&
      strategy == _FreeStrategy.scholar &&
      run.academic >= 78) {
    return slot % 3 == 0 ? 'club' : 'work';
  }
  final reachedSocialGoal = switch (strategy) {
    _FreeStrategy.romance =>
      _inRomanceRoute(run) && _highestCrushLevel(run) >= 5,
    _FreeStrategy.clubLife => run.social >= 75,
    _ => false,
  };
  if (reachedSocialGoal) {
    if (slot.isEven) return 'rest';
    if (strategy == _FreeStrategy.clubLife && run.academic < 89) {
      return 'class';
    }
    return 'research';
  }
  if (run.energy <= 28) return 'rest';
  return switch (strategy) {
    _FreeStrategy.scholar => const [
        'class',
        'class',
        'class',
        'research',
        'rest',
        'class'
      ][(slot - 1) % 6],
    _FreeStrategy.researcher => const [
        'research',
        'research',
        'research',
        'work',
        'rest',
        'research',
      ][(slot - 1) % 6],
    _FreeStrategy.romance => const [
        'meal',
        'meal',
        'meal',
        'club',
        'rest',
        'meal'
      ][(slot - 1) % 6],
    _FreeStrategy.clubLife => const [
        'club',
        'club',
        'club',
        'work',
        'rest',
        'club'
      ][(slot - 1) % 6],
    _FreeStrategy.careerBuilder =>
      run.tech < 70 ? 'research' : (run.social < 60 ? 'club' : 'work'),
    _FreeStrategy.freeform => throw StateError('handled above'),
  };
}

int _highestCrushLevel(CampusRun run) => run.crushTargets.values.fold<int>(
      0,
      (highest, node) => max(highest, node.level),
    );

bool _inRomanceRoute(CampusRun run) =>
    _highestCrushLevel(run) >= 3 &&
    run.memories.contains('mem:romantic_choice');

String _sceneFor(String actionId, _FreeStrategy strategy) => switch (actionId) {
      'class' => 'gcc',
      'research' => 'lab',
      'club' => 'expo',
      'meal' => strategy == _FreeStrategy.romance ? 'dateMeet' : 'peerMeal',
      'work' => 'fair',
      _ => 'lessonOffline',
    };

DialogueChoice _chooseChoice(
  CampusRun run,
  DialogueScene scene,
  _FreeStrategy strategy,
  int seed,
) {
  final available = scene.choices.where((choice) =>
      choice.requiredItemId == null ||
      run.ownedItemIds.contains(choice.requiredItemId) ||
      run.equippedItemIds.contains(choice.requiredItemId));
  final choices = available.toList();
  final risky = choices.where((choice) => choice.isRisky).toList();
  final riskRate = switch (strategy) {
    _FreeStrategy.scholar => .20,
    _FreeStrategy.researcher => .15,
    _FreeStrategy.romance => .06,
    _FreeStrategy.clubLife => .04,
    _FreeStrategy.careerBuilder => .10,
    _FreeStrategy.freeform => run.traitId == 'have_fun' ? .05 : 0,
  };
  final random = Random(seed);
  if (risky.isNotEmpty && random.nextDouble() < riskRate) {
    return risky[random.nextInt(risky.length)];
  }
  final safe = choices.where((choice) => !choice.isRisky).toList();
  final desiredStat = switch (strategy) {
    _FreeStrategy.scholar => 'academic',
    _FreeStrategy.researcher => 'tech',
    _FreeStrategy.romance || _FreeStrategy.clubLife => 'social',
    _FreeStrategy.careerBuilder => run.tech < 70 ? 'tech' : 'social',
    _FreeStrategy.freeform => 'energy',
  };
  final matching = safe
      .where((choice) => (choice.statDeltas[desiredStat] ?? 0) > 0)
      .toList();
  if (matching.isNotEmpty) return matching[random.nextInt(matching.length)];
  if (strategy == _FreeStrategy.freeform) return safe.first;
  return safe[random.nextInt(safe.length)];
}

DialogueRiskResolution? _resolveFreeRisk(
  CampusRun run,
  DialogueChoice choice,
  int seed,
) {
  if (!choice.isRisky) return null;
  var boosted = false;
  final insight = CampusShopEngine.firstRiskInsightConsumable(run);
  if (insight != null && Random(seed + 1).nextDouble() < .55) {
    boosted = CampusShopEngine.consumeForRiskInsight(run, insight.id);
  }
  return resolveDialogueRisk(
    run,
    choice,
    insightBoosted: boosted,
    rng: Random(seed),
  );
}

void _shopAndEquip(
  CampusRun run,
  _FreeStrategy strategy,
  _FreeMetrics metrics,
) {
  final offers = [
    for (final id in run.weeklyShopOfferIds)
      if (campusItemsById[id] case final item?) item,
  ];
  final consumableCount =
      run.consumables.values.fold(0, (sum, value) => sum + value);
  if (consumableCount < 3) {
    for (final item in offers.where((item) => item.isConsumable)) {
      final moneyBefore = run.money;
      if (CampusShopEngine.purchase(run, item.id)) {
        metrics.trackDelta(run, moneyBefore, run.energy);
        break;
      }
    }
  }
  final passives = offers.where((item) => !item.isConsumable).toList()
    ..sort((left, right) =>
        _itemFit(right, strategy).compareTo(_itemFit(left, strategy)));
  final hasActionPointUpgrade = passives.any(
    (item) => (item.statModifiers['weeklyActionPoints'] ?? 0) > 0,
  );
  if (hasActionPointUpgrade || run.ownedItemIds.length < 5) {
    for (final item in passives) {
      final moneyBefore = run.money;
      if (CampusShopEngine.purchase(run, item.id)) {
        metrics.trackDelta(run, moneyBefore, run.energy);
        break;
      }
    }
  }
  for (final itemId in run.ownedItemIds) {
    if (run.equippedItemIds.length >= CampusRun.maxEquippedItems) break;
    CampusShopEngine.equip(run, itemId);
  }
}

int _itemFit(CampusItem item, _FreeStrategy strategy) {
  if ((item.statModifiers['weeklyActionPoints'] ?? 0) > 0) return 1000;
  final key = switch (strategy) {
    _FreeStrategy.scholar => 'academicPercent',
    _FreeStrategy.researcher || _FreeStrategy.careerBuilder => 'techPercent',
    _FreeStrategy.romance || _FreeStrategy.clubLife => 'socialPercent',
    _FreeStrategy.freeform => 'energyCostReductionPercent',
  };
  return item.statModifiers[key] ?? 0;
}
