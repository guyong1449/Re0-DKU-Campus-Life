import 'dart:math';
import '../engine/campus_catalog.dart';
import '../engine/campus_shop_engine.dart';
import '../models/campus_run.dart';
import 'campus_story_event.dart';
import 'story_draw_order.dart';

import 'queued_story.dart';
import 'stories/academic_stories.dart';
import 'stories/academic_stories_2.dart';
import 'stories/academic_stories_3.dart';
import 'stories/career_crisis_stories.dart';
import 'stories/career_crisis_stories_2.dart';
import 'stories/life_stories.dart';
import 'stories/social_stories.dart';
import 'stories/social_stories_2.dart';

final campusExtraEvents = campusStoriesInDrawOrder<QueuedCampusStory>([
  ...academicStories,
  ...academicStories2,
  ...academicStories3,
  ...lifeStories,
  ...socialStories,
  ...socialStories2,
  ...careerCrisisStories,
  ...careerCrisisStories2,
]);

final campusExtraEventsById = Map<String, QueuedCampusStory>.unmodifiable({
  for (final event in campusExtraEvents) event.id: event,
});

/// Visible degree-related projects for an action direction. Unscheduled
/// story anchors stay in the narrative rather than appearing in this menu.
List<QueuedCampusStory> campusMajorProjectsForDirection(
    CampusRun run, String actionId) {
  String direction(String id) => id == 'meal' ? 'social' : id;
  final currentWeek = run.totalWeekPlayed;
  return [
    for (final event in campusExtraEvents)
      if (event.matchesMajorAffinity(run) &&
          event.anchorRouteIds.isEmpty &&
          direction(event.actionId) == direction(actionId) &&
          event.isEligible(run) &&
          !run.memories
              .contains('completedWeeklyEvent:$currentWeek:${event.id}'))
        event,
  ];
}

void completeCampusExtraEvent(CampusRun run, String eventId,
    {bool successful = true}) {
  if (run.scheduledRandomEventWeek != run.totalWeekPlayed) {
    ensureWeeklyExtraEventsScheduled(run);
  }
  final event = campusExtraEventsById[eventId];
  final pending = event?.pendingFor(run);
  if (successful &&
      pending?.dueWeek == run.totalWeekPlayed &&
      (event?.pool == CampusEventPool.pressure ||
          event?.delayStrategy == CampusDelayStrategy.coreCrisis) &&
      (pending?.delayed == true || run.energy <= 25) &&
      !run.memories
          .contains('completedWeeklyEvent:${run.totalWeekPlayed}:$eventId')) {
    run.roguelikeCounters.update('extremeDeadlineCount', (value) => value + 1,
        ifAbsent: () => 1);
  }
  run.memories
    ..add('extraEvent:$eventId')
    ..add('completedWeeklyEvent:${run.totalWeekPlayed}:$eventId');
  run.memories.remove('expiredExtraEvent:$eventId');
  run.pendingExtraEvents.removeWhere((pending) => pending.eventId == eventId);
}

void reconcileCampusExtraEventDeadlines(
  CampusRun run, {
  int? week,
}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  final retained = <CampusPendingExtraEvent>[];
  for (final pending in run.pendingExtraEvents) {
    final event = campusExtraEventsById[pending.eventId];
    if (event == null || _previousCompletionBlocksPending(run, event)) {
      continue;
    }
    if (event.id == courseRegistrationEventId &&
        (pending.offeredWeek != currentWeek ||
            !isCourseRegistrationWeek(run, currentWeek))) {
      continue;
    }
    if (currentWeek > pending.dueWeek) {
      run.memories.add('expiredExtraEvent:${pending.eventId}');
      final crisis = rewindCrisisStates[pending.eventId];
      if (event.delayStrategy == CampusDelayStrategy.coreCrisis &&
          crisis != null &&
          !run.memories.contains(crisis.regret)) {
        run.memories.add(crisis.regret);
      }
      continue;
    }
    if (currentWeek > pending.offeredWeek) pending.delayed = true;
    retained.add(pending);
  }
  run.pendingExtraEvents = retained;
}

bool _previousCompletionBlocksPending(CampusRun run, QueuedCampusStory event) =>
    event.id != courseRegistrationEventId &&
    run.memories.contains('extraEvent:${event.id}') &&
    !event.isRewindRevisit(run);

void _ensurePendingExtraEvent(
  CampusRun run,
  QueuedCampusStory event,
  int currentWeek,
) {
  if (run.pendingExtraEvents.any((pending) => pending.eventId == event.id) ||
      _previousCompletionBlocksPending(run, event)) {
    return;
  }
  run.pendingExtraEvents.add(
    CampusPendingExtraEvent(
      eventId: event.id,
      offeredWeek: currentWeek,
      dueWeek: min(run.campaignWeeks, currentWeek + event.deadlineWeeks - 1),
    ),
  );
}

/// Fixed semester-node extra events guaranteed to surface on key term weeks.
QueuedCampusStory? scheduledExtraMilestoneForWeek(CampusRun run, {int? week}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  final registration = _scheduledCourseRegistration(run, currentWeek);
  if (registration != null) return registration;
  final term = CampusRun.termForCampaignWeek(currentWeek);
  final sprint = run.campaignWeeks <= 7;
  final first = sprint ? 1 : CampusRun.campaignTermWeeks(term).$1;
  final termWeek = currentWeek - first + 1;
  final candidateIds = switch (termWeek) {
    3 => ((run.seed + term).isEven)
        ? const ['ev_presentation_2am', 'showcase_topic_clash']
        : const ['showcase_topic_clash', 'ev_presentation_2am'],
    4 => const ['dorm_mahjong_after_midterm'],
    _ => const <String>[],
  };
  for (final id in candidateIds) {
    final event = campusExtraEventsById[id];
    if (event == null) continue;
    if (!event.isEligible(run)) continue;
    if (run.memories.contains('completedWeeklyEvent:$currentWeek:$id')) {
      continue;
    }
    return event;
  }
  return null;
}

QueuedCampusStory? _scheduledCourseRegistration(CampusRun run, int week) {
  if (!isCourseRegistrationWeek(run, week) ||
      run.memories
          .contains('completedWeeklyEvent:$week:$courseRegistrationEventId')) {
    return null;
  }
  return campusExtraEventsById[courseRegistrationEventId];
}

List<QueuedCampusStory> peekCampusExtraEventsForWeek(CampusRun run,
        {int? week, Random? rng}) =>
    _weeklyExtraEvents(run, week: week, rng: rng, commit: false);

List<QueuedCampusStory> ensureWeeklyExtraEventsScheduled(CampusRun run,
        {int? week, Random? rng}) =>
    _weeklyExtraEvents(run, week: week, rng: rng, commit: true);

List<QueuedCampusStory> campusExtraEventsForWeek(CampusRun run,
        {int? week, Random? rng, bool commit = true}) =>
    commit
        ? ensureWeeklyExtraEventsScheduled(run, week: week, rng: rng)
        : peekCampusExtraEventsForWeek(run, week: week, rng: rng);

const campusBaseWeeklyExtraEventCap = 4;
const campusMaxWeeklyExtraEventCap = 5;

int weeklyExtraEventCap(CampusRun run) => (campusBaseWeeklyExtraEventCap +
        CampusShopEngine.ownedEventCapUpgradeBonus(run))
    .clamp(campusBaseWeeklyExtraEventCap, campusMaxWeeklyExtraEventCap);

List<QueuedCampusStory> _weeklyExtraEvents(
  CampusRun run, {
  int? week,
  Random? rng,
  required bool commit,
}) {
  final currentWeek = week ?? run.totalWeekPlayed;
  final registration = _scheduledCourseRegistration(run, currentWeek);
  if (commit) reconcileCampusExtraEventDeadlines(run, week: currentWeek);
  if (run.scheduledRandomEventWeek == currentWeek) {
    final restored = [
      for (final id in run.scheduledRandomEventIds)
        if (campusExtraEventsById[id] case final event?)
          if (event.isEligible(run, week: currentWeek, allowCrossMajor: true) &&
              !run.memories.contains('completedWeeklyEvent:$currentWeek:$id'))
            event,
    ];
    final addRegistration = registration != null &&
        !restored.any((event) => event.id == registration.id);
    if (addRegistration) {
      restored.insert(0, registration);
      final cap = weeklyExtraEventCap(run);
      if (restored.length > cap) restored.removeLast();
    }
    if (commit) {
      if (addRegistration) {
        run.scheduledRandomEventIds = [for (final event in restored) event.id];
      }
      for (final event in restored) {
        _ensurePendingExtraEvent(run, event, currentWeek);
      }
    }
    return List.unmodifiable(restored);
  }

  final random = rng ?? Random(run.seed * 7919 + currentWeek * 104729);
  final cap = weeklyExtraEventCap(run);
  final extraPity = run.randomEventPity['secondEvent'] ?? 0;
  final isSprint = run.campaignWeeks <= 7;
  final fullCapChance =
      min(1.0, (isSprint ? .75 : .65) + extraPity * (isSprint ? .25 : .20));
  final eventCount = max(campusBaseWeeklyExtraEventCap, cap - 1) +
      (random.nextDouble() < fullCapChance ? 1 : 0);
  final carriedPending = run.pendingExtraEvents
      .where((pending) =>
          pending.eventId != courseRegistrationEventId &&
          pending.offeredWeek < currentWeek &&
          pending.dueWeek >= currentWeek &&
          (!run.memories.contains('extraEvent:${pending.eventId}') ||
              campusExtraEventsById[pending.eventId]?.isRewindRevisit(run) ==
                  true))
      .toList();
  carriedPending.sort((a, b) => a.dueWeek.compareTo(b.dueWeek));
  final carried = <QueuedCampusStory>[
    for (final pending in carriedPending.take(cap))
      if (campusExtraEventsById[pending.eventId] case final event?) event,
  ];
  final maxCarried = max(0, cap - 1 - (registration != null ? 1 : 0));
  final carriedCount = min(carried.length, maxCarried);
  final selected = <QueuedCampusStory>[
    if (registration != null) registration,
    ...carried.take(carriedCount),
  ];
  final localRecent = [...run.recentRandomEventIds];
  final pity = Map<String, int>.of(run.randomEventPity);
  final targetCount = min(cap, max(eventCount, selected.length));
  final fixedMilestone = rng == null
      ? scheduledExtraMilestoneForWeek(run, week: currentWeek)
      : null;
  if (fixedMilestone != null &&
      selected.length < targetCount &&
      !selected.any((event) => event.id == fixedMilestone.id)) {
    selected.add(fixedMilestone);
    localRecent
      ..remove(fixedMilestone.id)
      ..add(fixedMilestone.id);
  }

  if (selected.length < targetCount &&
      (currentWeek >= 2 ||
          (run.roguelikeCounters['rewindRevisitsPending'] ?? 0) > 0)) {
    final anchor = _drawRouteAnchor(run, currentWeek, random,
        commit: commit, excluded: selected.map((event) => event.id).toSet());
    if (anchor != null) {
      selected.add(anchor);
      localRecent
        ..remove(anchor.id)
        ..add(anchor.id);
    }
  }

  for (var draw = selected.length; draw < targetCount; draw++) {
    final pool = _drawPool(run, pity, random);
    final candidates = _cooldownCandidates(run, pool, localRecent, selected);
    if (candidates.isEmpty) break;
    final event = _drawEvent(run, candidates, random);
    selected.add(event);
    localRecent
      ..remove(event.id)
      ..add(event.id);
    while (localRecent.length > 6) {
      localRecent.removeAt(0);
    }
    for (final candidatePool in CampusEventPool.values) {
      pity[candidatePool.name] = candidatePool == event.pool
          ? 0
          : min(6, (pity[candidatePool.name] ?? 0) + 1);
    }
  }

  if (commit) {
    for (final event in selected) {
      _ensurePendingExtraEvent(run, event, currentWeek);
    }
    run
      ..scheduledRandomEventWeek = currentWeek
      ..scheduledRandomEventIds = [for (final event in selected) event.id]
      ..recentRandomEventIds = localRecent
      ..randomEventPity = pity;
    run.randomEventPity['secondEvent'] =
        selected.length >= cap ? 0 : extraPity + 1;
    run.roguelikeCounters.update(
      'randomEventsScheduled',
      (value) => value + selected.length - carriedCount,
      ifAbsent: () => selected.length - carriedCount,
    );
  }
  return List.unmodifiable(selected);
}

QueuedCampusStory? _drawRouteAnchor(
  CampusRun run,
  int week,
  Random random, {
  required bool commit,
  required Set<String> excluded,
}) {
  final rewindRevisits = campusExtraEvents
      .where((event) =>
          !excluded.contains(event.id) &&
          event.isRewindRevisit(run) &&
          event.isEligible(run))
      .toList();
  if (rewindRevisits.isNotEmpty) {
    return rewindRevisits[random.nextInt(rewindRevisits.length)];
  }

  final rewind = campusExtraEventsById['canteen_microwave_rewind'];
  if (rewind != null &&
      !excluded.contains(rewind.id) &&
      rewind.isEligible(run)) {
    return rewind;
  }

  final referralNode = campusNetworkReferralNodeForWeek(run, week);
  if (referralNode != null) {
    final referralEventId = switch (referralNode) {
      'senior' => 'senior_group_meeting_invite',
      'mentor_club' => 'campus_livehouse_encore',
      'roommate' => 'esports_scrim_invite',
      'study_partner' => 'library_tea_room',
      'crush' => 'dayuwan_sunset_bike',
      'rival' => 'showcase_topic_clash',
      _ => null,
    };
    final referral = campusExtraEventsById[referralEventId];
    if (referral != null &&
        !excluded.contains(referral.id) &&
        referral.isEligible(run)) {
      if (commit) run.memories.add('mem:network_referral:$referralNode');
      return referral;
    }
  }

  final activeRoutes = _activeAnchorRoutes(run);
  final recentIds = run.recentRandomEventIds.toSet();
  final anchors = campusExtraEvents
      .where((event) =>
          event.weightedAnchorRoutes.isNotEmpty &&
          event.id != courseRegistrationEventId &&
          !excluded.contains(event.id) &&
          event.isEligible(run) &&
          !recentIds.contains(event.id) &&
          (!run.memories.contains('extraEvent:${event.id}') ||
              event.isRewindRevisit(run)))
      .toList();
  if (anchors.isEmpty) return null;

  final leading = _leadingRegularAnchor(run);
  if (week == 6 && !_routeHasMemory(run, leading)) {
    final forced =
        anchors.where((event) => event.anchorRouteIds.contains(leading));
    if (forced.isNotEmpty) return forced.first;
  }

  final weights = [
    for (final event in anchors)
      event.weightedAnchorRoutes.any(activeRoutes.contains) ? 3 : 1,
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var index = 0; index < anchors.length; index++) {
    roll -= weights[index];
    if (roll < 0) return anchors[index];
  }
  return anchors.last;
}

Set<String> _activeAnchorRoutes(CampusRun run) => {
      _leadingRegularAnchor(run),
      if ((run.roguelikeCounters['prideCount'] ?? 0) >= 1) 'pride',
      if ((run.roguelikeCounters['greedCount'] ?? 0) >= 1) 'greed',
      if ((run.roguelikeCounters['gameCount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['streamCount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['sleepCount'] ?? 0) >= 1)
        'sloth',
      if ((run.roguelikeCounters['vaingloryACount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['vaingloryBCount'] ?? 0) >= 1)
        'vainglory',
      if ((run.roguelikeCounters['gluttonyCount'] ?? 0) >= 1 ||
          (run.roguelikeCounters['imitationCount'] ?? 0) >= 1)
        'gluttony',
      if ((run.roguelikeCounters['wrathCount'] ?? 0) >= 1) 'wrath',
      if ((run.roguelikeCounters['envyCount'] ?? 0) >= 1) 'envy',
      if ((run.roguelikeCounters['adventCount'] ?? 0) >= 1) 'advent',
      if ((run.roguelikeCounters['wandererCount'] ?? 0) >= 1) 'wanderer',
      if ((run.roguelikeCounters['esportsCount'] ?? 0) >= 1) 'esports',
      if ((run.roguelikeCounters['galaxyCount'] ?? 0) >= 1) 'galaxy_railway',
      if (run.inRomanceRoute ||
          run.highestCrushLevel >= 2 ||
          run.memories.contains('mem:lust_invitation')) ...{'meeting_you'},
    };

String _leadingRegularAnchor(CampusRun run) {
  final scores = <String, int>{
    'this_war_of_mine': run.academic,
    'dream_within_dream': run.tech,
    'dance_hall': run.social,
    'trade_time_for_world': (run.tech + run.social) ~/ 2,
    'meeting_you': run.highestCrushLevel * 20,
  };
  return scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

bool _routeHasMemory(CampusRun run, String routeId) {
  const routeMemories = <String, Set<String>>{
    'this_war_of_mine': {
      'mem:perfected_draft',
      'mem:gpa_anxiety_push',
      'mem:shared_study',
    },
    'dream_within_dream': {'mem:kept_outlier', 'mem:shared_research'},
    'dance_hall': {
      'mem:livehouse_pack',
      'mem:held_everyone_together',
      'mem:shared_social',
    },
    'trade_time_for_world': {
      'mem:prototype_user',
      'mem:shared_research',
      'mem:shared_work',
    },
    'meeting_you': {
      'mem:rescheduled_date',
      'mem:friend_dinner',
      'mem:shared_social',
    },
  };
  return routeMemories[routeId]?.any(run.memories.contains) ?? false;
}

CampusEventPool _drawPool(
  CampusRun run,
  Map<String, int> pity,
  Random random,
) {
  final longestMissed =
      CampusEventPool.values.map((pool) => pity[pool.name] ?? 0).reduce(max);
  if (longestMissed >= 4) {
    final guaranteed = CampusEventPool.values
        .where((pool) => (pity[pool.name] ?? 0) == longestMissed)
        .toList();
    return guaranteed[random.nextInt(guaranteed.length)];
  }
  final weights = <CampusEventPool, int>{
    CampusEventPool.opportunity:
        100 + (pity[CampusEventPool.opportunity.name] ?? 0) * 18,
    CampusEventPool.pressure: 62 +
        (pity[CampusEventPool.pressure.name] ?? 0) * 18 +
        (run.money >= 900 ? 90 : 0) +
        (run.energy >= 85 ? 30 : 0),
    CampusEventPool.turnaround: 45 +
        (pity[CampusEventPool.turnaround.name] ?? 0) * 18 +
        (run.energy <= 30 ? 170 : 0) +
        ((run.roguelikeCounters['lastRiskMissWeek'] ?? -2) >=
                run.totalWeekPlayed - 1
            ? 110
            : 0),
  };
  var roll =
      random.nextInt(weights.values.fold(0, (sum, value) => sum + value));
  for (final pool in CampusEventPool.values) {
    roll -= weights[pool]!;
    if (roll < 0) return pool;
  }
  return CampusEventPool.opportunity;
}

List<QueuedCampusStory> _cooldownCandidates(
  CampusRun run,
  CampusEventPool pool,
  List<String> recent,
  List<QueuedCampusStory> selected,
) {
  final selectedIds = selected.map((event) => event.id).toSet();
  final eligible = campusExtraEvents
      .where((event) =>
          event.anchorRouteIds.isEmpty &&
          event.id != 'canteen_microwave_rewind' &&
          event.isEligible(run, allowCrossMajor: true) &&
          !run.memories.contains(
              'completedWeeklyEvent:${run.totalWeekPlayed}:${event.id}') &&
          !selectedIds.contains(event.id))
      .toList();
  final recentIds = recent.toSet();
  final lastTwo = recent.skip(max(0, recent.length - 2)).toSet();
  for (final tier in [
    eligible
        .where((event) => event.pool == pool && !recentIds.contains(event.id)),
    eligible.where((event) => !recentIds.contains(event.id)),
    eligible
        .where((event) => event.pool == pool && !lastTwo.contains(event.id)),
    eligible.where((event) => !lastTwo.contains(event.id)),
  ]) {
    if (tier.isNotEmpty) return tier.toList();
  }
  return eligible;
}

int campusEventDrawWeight(CampusRun run, QueuedCampusStory event) {
  final pipeline = ItemModifierPipeline.forRun(run);
  final majorMatched = event.matchesMajorAffinity(run);
  final seenBefore = run.memories.contains('extraEvent:${event.id}');
  final noveltyMultiplier = event.isRewindRevisit(run)
      ? 1.0
      : seenBefore
          ? 0.45
          : 1.8;
  return min(
    600,
    max(
      1,
      (100 *
              noveltyMultiplier *
              (majorMatched ? 2.5 : 1) *
              (hasEventRelevanceBoost(event.id, run) ? 1.8 : 1) *
              (event.majorIds.length > 1
                  ? pipeline.crossMajorEventWeightMultiplier
                  : 1) *
              (event.weightedAnchorRoutes
                      .any(_activeAnchorRoutes(run).contains)
                  ? 3
                  : 1) *
              (event.isRewindRevisit(run) ? 8 : 1) *
              (event.pool == CampusEventPool.opportunity
                  ? pipeline.opportunityWeightMultiplier(
                      _opportunityWeightStat(event))
                  : 1))
          .round(),
    ),
  );
}

String _opportunityWeightStat(QueuedCampusStory event) {
  final riskStats = event.dialogue.choices
      .where((choice) => choice.isRisky)
      .map((choice) => choice.riskStat)
      .whereType<String>()
      .toSet();
  return riskStats.length == 1
      ? riskStats.single
      : _primaryStat(event.actionId);
}

QueuedCampusStory _drawEvent(
  CampusRun run,
  List<QueuedCampusStory> candidates,
  Random random,
) {
  final weights = [
    for (final event in candidates) campusEventDrawWeight(run, event),
  ];
  var roll = random.nextInt(weights.fold(0, (sum, value) => sum + value));
  for (var index = 0; index < candidates.length; index++) {
    roll -= weights[index];
    if (roll < 0) return candidates[index];
  }
  return candidates.last;
}

String _primaryStat(String actionId) => switch (actionId) {
      'class' => 'academic',
      'research' => 'tech',
      'club' || 'meal' => 'social',
      'work' => 'money',
      _ => 'energy',
    };
