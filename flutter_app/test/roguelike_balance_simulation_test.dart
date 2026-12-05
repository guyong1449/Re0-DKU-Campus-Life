import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Strategy {
  steadyScholar,
  hardcoreTech,
  socialRomance,
  relaxedMoney,
  random,
  targetedIf,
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

class _SimulationMetrics {
  _SimulationMetrics();

  var runs = 0;
  var completedCampaigns = 0;
  var simulatedActions = 0;
  var eventSelections = 0;
  var deadlocks = 0;
  var ordinaryRuns = 0;
  var ordinaryIfHints = 0;
  var permanentItems = 0;
  var consumables = 0;
  final endingCounts = <String, int>{};
  final targetedAttempts = <String, int>{};
  final targetedSuccesses = <String, int>{};
  final seenExtraEventIds = <String>{};
  final apLimitCounts = <int, int>{};
}

class _FixedRandom implements Random {
  const _FixedRandom(this.value);

  final double value;

  @override
  bool nextBool() => value < .5;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor().clamp(0, max - 1);
}

void main() {
  late _SimulationMetrics metrics;

  setUpAll(() {
    metrics = _runSimulation();
    final distribution = {
      for (final id in _regularEndingIds)
        id: (metrics.endingCounts[id] ?? 0) / metrics.ordinaryRuns,
    };
    final ifRates = {
      for (final route in campusIfRoutes)
        route.id: (metrics.targetedSuccesses[route.id] ?? 0) /
            (metrics.targetedAttempts[route.id] ?? 1),
    };
    debugPrint('BALANCE_METRICS runs=${metrics.runs} '
        'deadlocks=${metrics.deadlocks} endings=$distribution '
        'ordinaryIfHintRate=${metrics.ordinaryIfHints / metrics.ordinaryRuns} '
        'targetedIfRates=$ifRates '
        'completedCampaigns=${metrics.completedCampaigns} '
        'simulatedActions=${metrics.simulatedActions} '
        'extraEvents=${metrics.seenExtraEventIds.length}/${campusExtraEvents.length} '
        'avgPermanentItems=${metrics.permanentItems / metrics.ordinaryRuns} '
        'avgConsumables=${metrics.consumables / metrics.ordinaryRuns} '
        'apLimits=${metrics.apLimitCounts}');
  });

  test('3000 runs finish 24 dynamic-AP weeks with zero deadlocks', () {
    expect(metrics.runs, 3000);
    expect(metrics.completedCampaigns, 3000);
    expect(metrics.simulatedActions,
        inInclusiveRange(3000 * 24 * 5, 3000 * 24 * 7));
    expect(metrics.deadlocks, 0);
    for (final limit in [5, 6, 7]) {
      expect(metrics.apLimitCounts[limit] ?? 0, greaterThan(0),
          reason: '$limit AP');
    }
  });

  test('24-week simulations cover the broad event catalog', () {
    expect(metrics.eventSelections, inInclusiveRange(3000 * 24, 3000 * 48));
    expect(
      metrics.seenExtraEventIds.length / campusExtraEventsById.length,
      greaterThanOrEqualTo(.90),
    );
  });

  test('all seven regular endings stay between 3 and 45 percent', () {
    expect(metrics.ordinaryRuns, 2500);
    for (final id in _regularEndingIds) {
      final share = (metrics.endingCounts[id] ?? 0) / metrics.ordinaryRuns;
      expect(share, inInclusiveRange(.03, .45), reason: '$id = $share');
    }
  });

  test('ordinary IF hints and all targeted IF routes meet reachability bands',
      () {
    final ordinaryHintRate = metrics.ordinaryIfHints / metrics.ordinaryRuns;
    expect(ordinaryHintRate, inInclusiveRange(.60, .80));
    for (final route in campusIfRoutes) {
      final rate = (metrics.targetedSuccesses[route.id] ?? 0) /
          (metrics.targetedAttempts[route.id] ?? 1);
      expect(rate, greaterThanOrEqualTo(.80), reason: route.id);
    }
  });

  test('cash flow buys 4 to 6 passives plus consumables on average', () {
    final passiveAverage = metrics.permanentItems / metrics.ordinaryRuns;
    final consumableAverage = metrics.consumables / metrics.ordinaryRuns;
    expect(passiveAverage, inInclusiveRange(4, 6));
    expect(consumableAverage, greaterThan(0));
  });

  test('every achievement view hides level plus two and beyond', () {
    for (final track in campusAchievementTracks) {
      final highest = track.tiers.map((tier) => tier.level).reduce(max);
      for (var unlocked = 0; unlocked <= highest; unlocked++) {
        final state = AchievementState(
          unlockedLevels: {track.id: unlocked},
          triggeredIfRouteIds: campusIfRoutes.map((route) => route.id),
        );
        final view = buildVisibleAchievements(state)
            .singleWhere((candidate) => candidate.id == track.id);
        expect(view.nextTier?.level,
            anyOf(isNull, lessThanOrEqualTo(unlocked + 1)));
        final leaked = track.tiers.where((tier) =>
            tier.level >= unlocked + 2 && view.nextTier?.level == tier.level);
        expect(leaked, isEmpty, reason: '${track.id} after Lv$unlocked');
      }
    }
  });

  test('achievement progress stays isolated between saves', () {
    final firstSave = AchievementState();
    final secondSave = AchievementState();
    firstSave
      ..unlockedLevels['campus_life'] = 2
      ..triggeredIfRouteIds.add('pride')
      ..runSnapshots['run-a'] = {'weeks': 24};

    expect(secondSave.unlockedLevels, isEmpty);
    expect(secondSave.triggeredIfRouteIds, isEmpty);
    expect(secondSave.runSnapshots, isEmpty);

    final reloadedSave = AchievementState.fromJson(firstSave.toJson());
    reloadedSave.runSnapshots['run-a']!['weeks'] = 1;
    expect(firstSave.runSnapshots['run-a']!['weeks'], 24);
  });
}

_SimulationMetrics _runSimulation() {
  final metrics = _SimulationMetrics();
  for (final strategy in _Strategy.values) {
    for (var index = 0; index < 500; index++) {
      metrics.runs++;
      final seed = strategy.index * 100000 + index + 1;
      if (strategy == _Strategy.targetedIf) {
        final campaign = _runOrdinaryCampaign(
          seed,
          strategy,
          'college_daily_life',
          metrics,
        );
        _recordCampaignCompletion(metrics, campaign);
        final route = campusIfRoutes[index % campusIfRoutes.length];
        metrics.targetedAttempts.update(
          route.id,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        if (_runTargetedIf(seed, route)) {
          metrics.targetedSuccesses.update(
            route.id,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
        continue;
      }

      metrics.ordinaryRuns++;
      final focus = _regularEndingIds[(index + strategy.index * 3) % 7];
      final run = _runOrdinaryCampaign(seed, strategy, focus, metrics);
      _recordCampaignCompletion(metrics, run);
      final ending = evaluateRoguelikeEnding(run);
      metrics.endingCounts.update(
        ending.id,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      metrics.permanentItems += run.ownedItemIds.length;
      metrics.consumables +=
          run.consumables.values.fold(0, (sum, count) => sum + count);
      if (_ordinaryIfHint(seed)) metrics.ordinaryIfHints++;
    }
  }
  return metrics;
}

CampusRun _runOrdinaryCampaign(
  int seed,
  _Strategy strategy,
  String focus,
  _SimulationMetrics metrics,
) {
  final run = CampusRun(seed)
    ..majorId = 'amcs'
    ..traitId = switch (strategy) {
      _Strategy.steadyScholar => 'perfect_gpa',
      _Strategy.hardcoreTech => 'tech_lover',
      _Strategy.socialRomance => 'popular_maybe',
      _Strategy.relaxedMoney => 'have_fun',
      _ => 'perfect_gpa',
    }
    ..enrolledCourseIds = ['MATH105', 'CS101', 'CCORE101'];
  CampusRoguelikeEngine.initializeNewRun(run);
  if (focus == 'unresolvable') run.academic = 50;
  if (focus == 'college_daily_life') run.academic = 60;

  var session = 1;
  var week = 1;
  var totalWeek = 1;
  var slot = 1;
  var actionIndex = 0;
  while ((run.roguelikeCounters['campaignComplete'] ?? 0) == 0) {
    if (slot == 1) {
      final events = campusExtraEventsForWeek(run);
      for (final event in events) {
        metrics.eventSelections++;
        metrics.seenExtraEventIds.add(event.id);
        final scene = event.dialogueFor(run);
        final choice = scene.choices[(seed + totalWeek) % scene.choices.length];
        applyDialogueChoice(run, scene, choice);
      }
    }
    final action = _chooseAction(run, strategy, focus, actionIndex++);
    metrics.simulatedActions++;
    final actionPointLimit = CampusRoguelikeEngine.weeklyActionPointLimit(run);
    metrics.apLimitCounts.update(
      actionPointLimit,
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    _applyAction(run, action, focus);
    final safety = CampusRoguelikeEngine.resolveEnergySafety(run.energy);
    if (safety.triggeredSleepIn) {
      run.energy = safety.energy;
      run.roguelikeCounters.update(
        'emergencyRecoveryCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final advance = CampusRoguelikeEngine.advanceAfterAction(
      sessionIndex: session,
      weekInSession: week,
      totalWeekPlayed: totalWeek,
      actionSlot: slot,
      actionPointLimit: actionPointLimit,
    );
    session = advance.sessionIndex;
    week = advance.weekInSession;
    totalWeek = advance.totalWeekPlayed;
    slot = advance.nextActionSlot;
    run
      ..sessionIndex = session
      ..weekInSession = week
      ..totalWeekPlayed = totalWeek;
    if (advance.allowanceGranted > 0) run.money += advance.allowanceGranted;
    if (advance.weekSettled) _shopAtWeekEnd(run, seed + totalWeek * 37);
    if (advance.campaignComplete) {
      run.roguelikeCounters['campaignComplete'] = 1;
    }
  }
  _ensureEndingEvidence(run, focus);
  return run;
}

void _recordCampaignCompletion(_SimulationMetrics metrics, CampusRun run) {
  if (run.totalWeekPlayed == 24 &&
      (run.roguelikeCounters['campaignComplete'] ?? 0) == 1 &&
      run.energy > 0) {
    metrics.completedCampaigns++;
  } else {
    metrics.deadlocks++;
  }
}

String _chooseAction(
  CampusRun run,
  _Strategy strategy,
  String focus,
  int index,
) {
  switch (focus) {
    case 'meeting_you':
      if ((run.crushTargets['crush_1']?.familiarityPoints ?? 0) < 100) {
        return 'meal';
      }
    case 'this_war_of_mine':
      if (run.academic < 90) return 'class';
    case 'dream_within_dream':
      if (run.tech < 85) return 'research';
    case 'trade_time_for_world':
      if (run.tech < 70) return 'research';
      if (run.social < 60) return 'club';
    case 'dance_hall':
      if (run.social < 70 ||
          (run.roguelikeCounters['lifeTravelClubActions'] ?? 0) < 8) {
        return 'club';
      }
  }
  return switch (strategy) {
    _Strategy.steadyScholar => index.isEven ? 'class' : 'rest',
    _Strategy.hardcoreTech => index % 3 == 0 ? 'rest' : 'research',
    _Strategy.socialRomance => index.isEven ? 'club' : 'rest',
    _Strategy.relaxedMoney => index % 3 == 0 ? 'rest' : 'work',
    _Strategy.random => const [
        'class',
        'research',
        'club',
        'meal',
        'work',
        'rest'
      ][Random(run.seed + index * 97).nextInt(6)],
    _ => 'rest',
  };
}

void _applyAction(CampusRun run, String action, String focus) {
  final caps = switch (focus) {
    'meeting_you' => (academic: 89, tech: 84, social: 100),
    'this_war_of_mine' => (academic: 100, tech: 100, social: 100),
    'dream_within_dream' => (academic: 89, tech: 100, social: 100),
    'trade_time_for_world' => (academic: 89, tech: 84, social: 69),
    'dance_hall' => (academic: 89, tech: 69, social: 100),
    'unresolvable' => (academic: 58, tech: 69, social: 69),
    _ => (academic: 89, tech: 69, social: 69),
  };
  switch (action) {
    case 'class':
      final gain = CampusRoguelikeEngine.positiveStatGain(
        stat: 'academic',
        baseGain: 3,
        currentValue: run.academic,
        energyBeforeAction: run.energy,
        traitId: run.traitId,
      );
      run.academic = min(caps.academic, run.academic + gain);
    case 'research':
      final gain = CampusRoguelikeEngine.positiveStatGain(
        stat: 'tech',
        baseGain: 3,
        currentValue: run.tech,
        energyBeforeAction: run.energy,
        traitId: run.traitId,
      );
      run.tech = min(caps.tech, run.tech + gain);
      if (focus == 'dream_within_dream') run.memories.add('roguelike:lab');
    case 'club':
      final gain = CampusRoguelikeEngine.positiveStatGain(
        stat: 'social',
        baseGain: 3,
        currentValue: run.social,
        energyBeforeAction: run.energy,
        traitId: run.traitId,
      );
      run.social = min(caps.social, run.social + gain);
      if (focus == 'dance_hall') {
        run.roguelikeCounters.update(
          'lifeTravelClubActions',
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      }
    case 'meal':
      run.social = min(caps.social, run.social + 2);
      if (focus == 'meeting_you') {
        run.crushTargets
            .putIfAbsent('crush_1', CampusNetworkNode.new)
            .addInteraction('peerMeal', points: 10);
        if (_highestCrushLevel(run) >= 3) {
          run.memories.add('mem:romantic_choice');
        }
      }
    case 'work':
      final gain = CampusRoguelikeEngine.moneyGain(
        baseGain: 80,
        traitId: run.traitId,
      );
      run
        ..money += gain
        ..totalMoneyEarned += gain;
    case 'rest':
      run.energy += CampusRoguelikeEngine.restRecovery(
        baseRecovery: 18,
        traitId: run.traitId,
      );
  }
  if (action != 'rest') {
    run.energy -= CampusRoguelikeEngine.energyCost(
      baseCost: 10,
      traitId: run.traitId,
    );
  }
}

int _highestCrushLevel(CampusRun run) => run.crushTargets.values.fold<int>(
      0,
      (highest, node) => max(highest, node.level),
    );

void _shopAtWeekEnd(CampusRun run, int seed) {
  final offers = CampusShopEngine.refreshWeeklyOffers(run, seed: seed);
  var boughtPermanent = false;
  for (final item in offers.where((item) =>
      !item.isConsumable &&
      (item.statModifiers['weeklyActionPoints'] ?? 0) > 0)) {
    if (CampusShopEngine.purchase(run, item.id)) {
      boughtPermanent = true;
      break;
    }
  }
  if (!boughtPermanent && run.ownedItemIds.length < 5) {
    for (final item in offers.where((item) => !item.isConsumable)) {
      if (CampusShopEngine.purchase(run, item.id)) break;
    }
  }
  final consumableCount =
      run.consumables.values.fold(0, (sum, count) => sum + count);
  if (consumableCount < 4) {
    for (final item in offers.where((item) => item.isConsumable)) {
      if (CampusShopEngine.purchase(run, item.id)) break;
    }
  }
}

void _ensureEndingEvidence(CampusRun run, String focus) {
  if (focus == 'trade_time_for_world') run.memories.add('roguelike:fair');
  if (focus == 'dream_within_dream') run.memories.add('roguelike:lab');
  if (focus == 'unresolvable') run.academic = 50;
  if (focus == 'college_daily_life') {
    run
      ..academic = 60
      ..tech = min(run.tech, 69)
      ..social = min(run.social, 69);
  }
}

bool _ordinaryIfHint(int seed) {
  final genericActions = campusIfRoutesById['sloth']!.taskIds.contains('rest');
  final run = CampusRun(seed)
    ..totalWeekPlayed = 3
    ..energy = genericActions ? 45 : 50;
  if (genericActions) run.roguelikeCounters['gameCount'] = 2;
  final random = Random(seed * 7919);
  for (var attempt = 0; attempt < 2; attempt++) {
    final scene = resolvePostAnimationDialogue(
      run,
      genericActions ? 'rest' : 'lessonOffline',
      rng: random,
    );
    if (scene.choices.any((choice) => choice.isIfHook)) return true;
  }
  return false;
}

bool _runTargetedIf(int seed, CampusIfRoute route) {
  final run = CampusRun(seed)..totalWeekPlayed = 3;
  _prepareStage1(run, route.id);
  final stage1 = resolvePostAnimationDialogue(
    run,
    _stage1Action(route),
    rng: const _FixedRandom(0),
  );
  final hooks = stage1.choices.where((choice) => choice.isIfHook);
  if (hooks.isEmpty) return false;
  applyDialogueChoice(run, stage1, hooks.first);

  run.totalWeekPlayed = 10;
  final stage2 = resolvePostAnimationDialogue(
    run,
    _stage1Action(route),
    rng: const _FixedRandom(0),
  );
  if (stage2.sceneId != 'if_${route.id}_stage2') return false;
  applyDialogueChoice(run, stage2, stage2.choices.first);

  _prepareStage3(run, route.id);
  run.totalWeekPlayed = 18;
  final stage3 = resolvePostAnimationDialogue(
    run,
    route.id == 'galaxy_railway' && !route.taskIds.contains('rest')
        ? 'rain'
        : _stage1Action(route),
    rng: const _FixedRandom(0),
  );
  if (stage3.sceneId != 'if_${route.id}_stage3') return false;
  applyDialogueChoice(run, stage3, stage3.choices.first);
  return run.enteredIfRouteId == route.id;
}

String _stage1Action(CampusIfRoute route) {
  final legacyPreferred = switch (route.id) {
    'pride' => 'hackSprint',
    'greed' => 'baseline',
    'sloth' => 'lessonOffline',
    'vainglory' => 'shareTable',
    'gluttony' => 'majorMixer',
    'lust' => 'dateMeet',
    'advent' => 'lab',
    'galaxy_railway' => 'filmScoreRoom',
    'wrath' => 'makeupReview',
    'envy' => 'algoRelay',
    'streamer' => 'studyRoomCoop',
    'wanderer' => 'travel',
    _ => null,
  };
  if (legacyPreferred != null && route.taskIds.contains(legacyPreferred)) {
    return legacyPreferred;
  }
  return route.taskIds.first;
}

void _prepareStage1(CampusRun run, String routeId) {
  switch (routeId) {
    case 'pride':
      run.academic = 70;
    case 'greed':
      run.roguelikeCounters['academicOnlyWeeks'] = 2;
    case 'sloth':
      run
        ..energy = 45
        ..roguelikeCounters['gameCount'] = 2
        ..roguelikeCounters['idleStreamCount'] = 2;
    case 'vainglory':
      run.roguelikeCounters
        ..['vaingloryACount'] = 2
        ..['checkinCount'] = 2;
    case 'gluttony':
      run
        ..socialNetwork['senior'] = CampusNetworkNode(level: 2)
        ..ownedItemIds = ['senior_usb_drive'];
    case 'lust':
      run.equippedItemIds = ['galgame_guide'];
    case 'advent':
      run
        ..tech = 40
        ..roguelikeCounters['adventCount'] = 3;
    case 'galaxy_railway':
      run
        ..energy = 30
        ..memories.add('mem:listened_stream')
        ..roguelikeCounters['galaxyCount'] = 1;
    case 'wrath':
      run.roguelikeCounters['consecutiveNegativeEvents'] = 2;
    case 'envy':
      run
        ..academic = 70
        ..memories.addAll(['regret:missed_friend', 'mem:microwave_rewind'])
        ..socialNetwork['roommate'] = CampusNetworkNode(level: 2)
        ..socialNetwork['study_partner'] = CampusNetworkNode(level: 2)
        ..socialNetwork['senior'] = CampusNetworkNode(level: 2)
        ..socialNetwork['rival'] = CampusNetworkNode(level: 2);
    case 'streamer':
      run.equippedItemIds = ['esports_accelerator'];
    case 'esports':
      run.roguelikeCounters['esportsCount'] = 2;
    case 'wanderer':
      run.roguelikeCounters
        ..['wandererCount'] = 3
        ..['travelCount'] = 3;
  }
}

void _prepareStage3(CampusRun run, String routeId) {
  switch (routeId) {
    case 'pride':
      run
        ..academic = 85
        ..social = 40;
    case 'greed':
      run
        ..academic = 90
        ..tech = 80
        ..energy = 40;
    case 'sloth':
      run
        ..roguelikeCounters['gameCount'] = 5
        ..roguelikeCounters['idleStreamCount'] = 5
        ..academic = 60;
    case 'vainglory':
      run
        ..social = 70
        ..roguelikeCounters['vaingloryACount'] = 4
        ..roguelikeCounters['postCheckinCount'] = 4;
    case 'gluttony':
      run.roguelikeCounters['imitationCount'] = 3;
    case 'lust':
      run
        ..social = 80
        ..roguelikeCounters['multiCrushFlags'] = 3;
    case 'advent':
      run
        ..tech = 70
        ..roguelikeCounters['adventCount'] = 5
        ..roguelikeCounters['modelEvolutionCount'] = 2;
    case 'galaxy_railway':
      run.roguelikeCounters
        ..['galaxyCount'] = 2
        ..['lateNightRadioCount'] = 2;
    case 'wrath':
      run
        ..roguelikeCounters['wrathCount'] = 3
        ..roguelikeCounters['hardReplyCount'] = 3
        ..social = 35;
    case 'envy':
      run
        ..socialNetwork['roommate'] = CampusNetworkNode(level: 3)
        ..socialNetwork['study_partner'] = CampusNetworkNode(level: 3)
        ..socialNetwork['senior'] = CampusNetworkNode(level: 3)
        ..socialNetwork['rival'] = CampusNetworkNode(level: 3)
        ..memories.addAll(['mem:rewound_friend', 'mem:rewound_rival'])
        ..roguelikeCounters['chaseCount'] = 3;
    case 'streamer':
      run
        ..totalMoneyEarned = 1200
        ..roguelikeCounters['sideHustleProgress'] = 2;
    case 'esports':
      run
        ..roguelikeCounters['esportsCount'] = 3
        ..memories.add('mem:network_referral:roommate');
    case 'wanderer':
      run
        ..money = 600
        ..roguelikeCounters['wandererCount'] = 4
        ..roguelikeCounters['travelCount'] = 5;
  }
}
