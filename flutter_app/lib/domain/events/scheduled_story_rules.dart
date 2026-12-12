import 'dart:math' show max;

import '../engine/campus_achievement_engine.dart';
import '../engine/campus_balance_config.dart';
import '../engine/campus_research_state.dart';
import '../engine/campus_fallback_policy.dart';

import '../engine/campus_dialogue_engine.dart' show dialogueChoiceMoneyCost;
import '../engine/campus_engine.dart';
import '../engine/campus_gameplay_action_rules.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import 'scheduled_story.dart';
import 'story_data.dart';

final approvedCampusEvents = _checkedApprovedCampusEvents();

final approvedCampusEventsById = {
  for (final event in approvedCampusEvents) event.id: event,
};

const _studyFlow = [
  'workshop:code',
  'workshop:reading',
  'workshop:interview',
  'acad:majorMixer',
  'acad:ecoHumanities',
  'acad:guestLecture',
  'acad:profCoffee',
];
const _lifeFlow = [
  'workshop:film',
  'workshop:photo',
  'outing:galleryTour',
  'outing:kunquOpera',
  'outing:theatreBackstage',
  'outing:podcastLive',
  'outing:gardenWalk',
  'outing:cultureFest',
  'outing:nightRun',
  'outing:nyuQiantan',
  'outing:xjtluCup',
  'outing:poolSwim',
  'outing:pianoRoom',
  'outing:arcadePlay',
];
const _socialFlow = [
  'outing:bayBoardGame',
  'acad:profLunch',
  'outing:parcelKit',
  'outing:mammamiaPizza',
  'outing:goobneChicken',
  'outing:arcadePlay',
];
const _socialEventRequiredContacts = <String, String>{
  'outing:bayBoardGame': 'che',
  'outing:parcelKit': 'mentor_club',
};
const approvedSeasonalEvents = {
  'festival:midAutumnRiddle': (true, 2),
  'festival:mooncake': (true, 2),
  'festival:nationalDay': (true, 3),
  'festival:hauntedHouse': (true, 4),
  'festival:halloweenPumpkin': (true, 4),
  'festival:thanksgivingKitchen': (true, 5),
  'festival:newYearDumpling': (true, 6),
  'festival:winterReturn': (false, 1),
  'festival:baySpringFireworks': (false, 1),
  'festival:springPicnic': (false, 2),
  'festival:earthDay': (false, 3),
  'festival:mayDayTrip': (false, 4),
};

/// IDs reachable through rotation, seasonal scheduling, or staged research.
Set<String> get campusScheduledTriggerIds => {
      ..._studyFlow,
      ..._lifeFlow,
      ..._socialFlow,
      ...approvedResearchFlow,
      ...approvedClubFlow,
      ...approvedPaperFlow,
      ...approvedSeasonalEvents.keys,
      ...approvedScheduledMilestones.keys,
    };

List<ScheduledCampusStory> _checkedApprovedCampusEvents() {
  final events = authoredCampusStories.scheduled;
  final authored = events.map((event) => event.id).toSet();
  const sharedFlowEventIds = <String>{'outing:arcadePlay'};
  final flowGroups = <String, List<String>>{
    'study': _studyFlow,
    'life': _lifeFlow,
    'social': _socialFlow,
    'research': approvedResearchFlow,
    'club': approvedClubFlow,
    'paper': approvedPaperFlow,
  };
  final seenFlowByEvent = <String, String>{};
  for (final entry in flowGroups.entries) {
    if (entry.value.toSet().length != entry.value.length) {
      throw StateError('Duplicate event inside flow "${entry.key}".');
    }
    for (final id in entry.value) {
      final previous = seenFlowByEvent[id];
      if (previous != null && !sharedFlowEventIds.contains(id)) {
        throw StateError(
          'Unexpected cross-flow duplicate "$id" in "${entry.key}" and "$previous".',
        );
      }
      seenFlowByEvent[id] = entry.key;
    }
  }
  final assigned = campusScheduledTriggerIds;
  if (authored.difference(assigned).isNotEmpty ||
      assigned.difference(authored).isNotEmpty) {
    throw StateError('Scheduled event pool mismatch: '
        'unassigned=${authored.difference(assigned)}, '
        'unknown=${assigned.difference(authored)}');
  }
  final seenHashByEvent = <int, String>{};
  for (final event in events) {
    final hash = approvedStoryHash(event.id);
    final previous = seenHashByEvent[hash];
    if (previous != null && previous != event.id) {
      throw StateError(
        'Duplicate approvedStoryHash $hash for "${event.id}" and "$previous".',
      );
    }
    seenHashByEvent[hash] = event.id;
  }
  return events;
}

const _socialFestivals = {
  'festival:mooncake',
  'festival:thanksgivingKitchen',
  'festival:newYearDumpling',
};

String approvedActionFamily(String actionId) => switch (actionId) {
      'life' || 'club' => 'life',
      'social' || 'meal' => 'social',
      _ => actionId,
    };

bool approvedCoreEntry(String actionId, String? source) => switch (actionId) {
      'class' => source == null || source == 'gcc',
      'research' => source == null || source == 'lab',
      'life' => source == null || source == 'baySunset',
      'club' => source == null || source == 'expo',
      'social' || 'meal' => source == null || source == 'peerMeal',
      _ => false,
    };

List<String> approvedFestivalsForWeek(CampusRun run, String family) {
  final term = CampusRun.termForCampaignWeek(run.totalWeekPlayed);
  final sprint = run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks;
  final (first, last) = sprint
      ? (run.totalWeekPlayed <= CampusBalanceConfig.sprintFallEndWeek
          ? (1, CampusBalanceConfig.sprintFallEndWeek)
          : (
              CampusBalanceConfig.sprintFallEndWeek + 1,
              CampusBalanceConfig.sprintCampaignWeeks
            ))
      : CampusRun.campaignTermWeeks(term);
  final fall = sprint ? first == 1 : term.isEven;
  final week = run.totalWeekPlayed - first + 1;
  return [
    for (final entry in approvedSeasonalEvents.entries)
      if (entry.value.$1 == fall &&
          (entry.value.$2 - 1).clamp(0, last - first) + 1 <= week &&
          (family == 'life' || _socialFestivals.contains(entry.key)) &&
          run.sceneSeenCount(entry.key) == 0)
        entry.key,
  ].reversed.toList(growable: false);
}

/// Fixed semester-node campus milestones (auto-shown like seasonal festivals).
const approvedScheduledMilestones = <String, (bool, int)>{
  'acad:majorMixer': (true, 1),
  'outing:goobneChicken': (true, 4),
  'outing:cultureFest': (true, 5),
  'outing:xjtluCup': (true, 6),
  'outing:nyuQiantan': (false, 4),
  'acad:srsPoster': (false, 5),
  'acad:ballroomConference': (false, 6),
};

List<String> approvedMilestonesForWeek(CampusRun run) {
  final term = CampusRun.termForCampaignWeek(run.totalWeekPlayed);
  final sprint = run.campaignWeeks == CampusBalanceConfig.sprintCampaignWeeks;
  final (first, last) = sprint
      ? (run.totalWeekPlayed <= CampusBalanceConfig.sprintFallEndWeek
          ? (1, CampusBalanceConfig.sprintFallEndWeek)
          : (
              CampusBalanceConfig.sprintFallEndWeek + 1,
              CampusBalanceConfig.sprintCampaignWeeks
            ))
      : CampusRun.campaignTermWeeks(term);
  final fall = sprint ? first == 1 : term.isEven;
  final week = run.totalWeekPlayed - first + 1;
  return [
    for (final entry in approvedScheduledMilestones.entries)
      if (entry.value.$1 == fall &&
          (entry.value.$2 - 1).clamp(0, last - first) + 1 <= week &&
          isApprovedEventUnlockedForWeek(run, entry.key) &&
          run.sceneSeenCount(entry.key) == 0)
        entry.key,
  ];
}

/// Auto-shown seasonal festival or fixed semester milestone for the current week.
List<ScheduledCampusStory> autoFestivalsForWeek(CampusRun run) {
  if (run.demo || run.phase == CampusPhase.finale) return const [];
  return [
    for (final id in approvedFestivalsForWeek(run, 'life'))
      if (approvedCampusEventsById[id] case final event?) event,
    for (final id in approvedMilestonesForWeek(run))
      if (approvedCampusEventsById[id] case final event?) event,
  ];
}

const approvedInterSchoolEvents = {
  'outing:nyuQiantan',
  'outing:xjtluCup',
};

const approvedOffCampusPersonalEvents = {
  'outing:bayBoardGame',
  'outing:mammamiaPizza',
  'outing:goobneChicken',
  'outing:arcadePlay',
  'outing:kunquOpera',
  'outing:theatreBackstage',
};

int interSchoolUnlockWeek(CampusRun run) =>
    run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks
        ? CampusBalanceConfig.interSchoolUnlockWeekSprint
        : CampusBalanceConfig.interSchoolUnlockWeekFull;

bool isApprovedEventUnlockedForWeek(CampusRun run, String id) {
  final week = run.totalWeekPlayed;
  if (approvedInterSchoolEvents.contains(id)) {
    return week >= interSchoolUnlockWeek(run);
  }
  if (approvedOffCampusPersonalEvents.contains(id)) {
    return week >= CampusBalanceConfig.offCampusEventUnlockWeek;
  }
  if (!CampusResearchState.of(run).isScheduledEventUnlocked(id)) {
    return false;
  }
  return true;
}

bool isApprovedEventEligibleForFamily(CampusRun run, String id, String family) {
  if (!isApprovedEventUnlockedForWeek(run, id)) return false;
  if (family == 'social') {
    final requiredContact = _socialEventRequiredContacts[id];
    if (requiredContact != null && !run.hasMetClassmate(requiredContact)) {
      return false;
    }
  }
  return true;
}

ScheduledCampusStory? nextApprovedPaperEvent(CampusRun run) {
  if (!CampusResearchState.of(run).canAdvancePaperChain) return null;
  if (run.demo || run.phase == CampusPhase.finale) return null;
  for (final (i, id) in approvedPaperFlow.indexed) {
    if (run.memories.contains('approvedCompleted:$id')) continue;
    final count = run.roguelikeCounters['researchActionCount'] ?? 0;
    if (count >= (i + 1) * 2 &&
        (i == 0 ||
            run.memories
                .contains('approvedCompleted:${approvedPaperFlow[i - 1]}'))) {
      return approvedCampusEventsById[id];
    }
    break;
  }
  return null;
}

ScheduledCampusStory? selectApprovedCampusEvent(CampusRun run, String actionId,
    {String? sceneSource}) {
  if (sceneSource != null && sceneSource.startsWith('approved:')) {
    final id = sceneSource.substring('approved:'.length);
    if (approvedPaperFlow.contains(id) &&
        (actionId != 'research' || nextApprovedPaperEvent(run)?.id != id)) {
      return null;
    }
    return approvedCampusEventsById[id];
  }
  if (!approvedCoreEntry(actionId, sceneSource) ||
      run.demo ||
      run.phase == CampusPhase.finale) {
    return null;
  }
  final family = approvedActionFamily(actionId);
  final pending = run.roguelikeCounters['approvedPending:$family'];
  if (run.roguelikeCounters['approvedPendingWeek:$family'] ==
          run.totalWeekPlayed &&
      pending != null) {
    final id = approvedCampusEventsById.keys
        .where((id) =>
            approvedStoryHash(id) == pending &&
            !approvedPaperFlow.contains(id) &&
            isApprovedEventEligibleForFamily(run, id, family))
        .firstOrNull;
    if (id != null) return approvedCampusEventsById[id];
  }
  // Paper chain milestones are surfaced directly at the top of the Research tab.
  final rawCandidates = switch (family) {
    'class' => _studyFlow,
    'research' => approvedResearchFlow,
    'life' when actionId == 'club' => [
        ...approvedClubFlow,
        ..._lifeFlow.where((id) => id != 'outing:poolSwim')
      ],
    'life' => _lifeFlow,
    'social' => _socialFlow,
    _ => const <String>[],
  };
  final candidates = rawCandidates
      .where((id) => isApprovedEventEligibleForFamily(run, id, family))
      .toList(growable: false);
  if (candidates.isEmpty) return null;
  final freshThisWeek = candidates
      .where((id) =>
          run.roguelikeCounters['approvedOpenedWeek:$id'] !=
          run.totalWeekPlayed)
      .toList();
  if (freshThisWeek.isEmpty) return null;
  final pool = freshThisWeek;
  final ordinal = run.roguelikeCounters['approvedCoreStarts:$family'] ?? 0;
  final offset = (run.seed + run.totalWeekPlayed * 3 + ordinal) % pool.length;
  final rotated = [...pool.skip(offset), ...pool.take(offset)];
  int exposure(String id) {
    final seen = run.sceneSeenCount(id);
    final skillMajor =
        const {'amcs', 'ds', 'comp_design'}.contains(run.majorId) ||
            run.enrolledCourseIds
                .any((c) => c.startsWith('CS') || c.startsWith('DATA'));
    if (seen == 0) return 0;
    if (id.startsWith('workshop:') && seen < 12) return 1;
    if (skillMajor && (id == 'acad:algoRelay' || id == 'acad:mathModel')) {
      return 2 + seen ~/ 2;
    }
    return 2 + seen;
  }

  return approvedCampusEventsById[
      rotated.reduce((a, b) => exposure(a) <= exposure(b) ? a : b)];
}

/// Discovery is separate from completion: backing out keeps the footprint,
/// but reopening the same action does not re-roll the event or its artwork.
void recordApprovedCampusVisit(CampusRun run, ScheduledCampusStory event,
    String actionId, String sceneKey) {
  final family = approvedActionFamily(actionId);
  final counters = run.roguelikeCounters;
  if (counters['approvedOpenedWeek:${event.id}'] == run.totalWeekPlayed) return;
  final index = event.sceneKeys.indexOf(sceneKey);
  if (index < 0) throw StateError('Invalid approved scene key');
  if (event.workshop && run.sceneSeenCount(event.id) == 0) {
    counters['approvedSceneStart:${event.id}'] = index;
  }
  counters['approvedOpenedWeek:${event.id}'] = run.totalWeekPlayed;
  counters['approvedOpenedScene:${event.id}'] = index;
  if (!approvedPaperFlow.contains(event.id)) {
    counters['approvedPending:$family'] = approvedStoryHash(event.id);
    counters['approvedPendingWeek:$family'] = run.totalWeekPlayed;
  }
  run.markSceneSeen(event.id);
  if (sceneKey != event.id) run.markSceneSeen(sceneKey);
}

int approvedCampusOptionBaseReward(int raw, {double rewardScale = 1.0}) =>
    CampusBalanceConfig.scalePositiveDelta(raw, rewardScale);

void completeApprovedCampusEvent(CampusRun run, ScheduledCampusStory event,
    String actionId, String sceneKey) {
  if (!event.sceneKeys.contains(sceneKey)) {
    throw StateError('Invalid approved campus event settlement');
  }
  final isPaper = approvedPaperFlow.contains(event.id);
  if (isPaper &&
      (actionId != 'research' || nextApprovedPaperEvent(run)?.id != event.id)) {
    throw StateError('This paper step is no longer available');
  }
  final family = approvedActionFamily(actionId);
  recordApprovedCampusVisit(run, event, actionId, sceneKey);
  if (!isPaper) {
    run.roguelikeCounters
      ..remove('approvedPending:$family')
      ..remove('approvedPendingWeek:$family')
      ..['approvedLastWeek:$family'] = run.totalWeekPlayed
      ..update('approvedCoreStarts:$family', (n) => n + 1, ifAbsent: () => 1);
  }
  run.addMemory('approvedCompleted:${event.id}');
}

/// The authored option replaces the base action's cost and payout, but does
/// not bypass the usual action progression, inventory or save transaction.
void settleApprovedCampusOption(CampusRun run, ScheduledCampusStory event,
    String actionId, String sceneKey, DialogueChoice choice,
    {required bool earnedRewards,
    required int energyCap,
    double rewardScale = 1,
    double sparkMultiplier = 1,
    CampusSparkContext? sparkContext}) {
  if (!choice.choiceId.startsWith('${event.id}:')) {
    throw StateError('Invalid approved campus event settlement');
  }
  if (choice.statDeltas.containsKey('money')) {
    CampusFallbackPolicy.failMissingConfig(
      'approved.statDeltas',
      'Use moneyDelta instead of statDeltas["money"] on choice "${choice.choiceId}".',
    );
  }
  if (choice.energyRecovery != 0) {
    CampusFallbackPolicy.failMissingConfig(
      'approved.energyRecovery',
      'Approved choice "${choice.choiceId}" does not support energyRecovery.',
    );
  }
  if (choice.grantItemId != null) {
    CampusFallbackPolicy.failMissingConfig(
      'approved.grantItemId',
      'Approved choice "${choice.choiceId}" does not support grantItemId.',
    );
  }
  final cost = dialogueChoiceMoneyCost(run, choice);
  final energy = choice.statDeltas['energy'] ?? 0;
  if (cost > run.money || -energy > run.energy) {
    throw StateError('Unaffordable option');
  }
  completeApprovedCampusEvent(run, event, actionId, sceneKey);
  final counters = run.roguelikeCounters;
  int scaledPositive(int raw) => earnedRewards
      ? approvedCampusOptionBaseReward(raw, rewardScale: rewardScale)
      : 0;
  final energyDelta = energy < 0 ? energy : scaledPositive(energy);
  if (energyDelta < 0) {
    run.energy += energyDelta;
  } else if (energyDelta > 0 && run.energy < energyCap) {
    run.energy = (run.energy + energyDelta).clamp(0, energyCap);
  }
  if (cost > 0) {
    CampusActionRules.applyMoneyDelta(run, -cost, countAsEarned: false);
  } else if (choice.moneyDelta > 0 && earnedRewards) {
    final moneyGain = CampusSparkEngine.boostPositiveReward(
        run, 'money', scaledPositive(choice.moneyDelta), sparkMultiplier,
        sparkContext: sparkContext);

    final enhancedMoney = AchievementBonusSnapshot.enhancedPayout(
      run,
      moneyGain,
      source: 'work:money',
    );
    CampusActionRules.applyMoneyDelta(run, enhancedMoney);
  }
  final academicDelta = choice.statDeltas['academic'] ?? 0;
  final techDelta = choice.statDeltas['tech'] ?? 0;
  final socialDelta = choice.statDeltas['social'] ?? 0;
  if (academicDelta < 0) run.academic = max(0, run.academic + academicDelta);
  if (techDelta < 0) run.tech = max(0, run.tech + techDelta);
  if (socialDelta < 0) run.social = max(0, run.social + socialDelta);
  if (earnedRewards) {
    final academicGain = CampusSparkEngine.boostPositiveReward(
        run, 'academic', scaledPositive(max(0, academicDelta)), sparkMultiplier,
        sparkContext: sparkContext);
    final techGain = CampusSparkEngine.boostPositiveReward(
        run, 'tech', scaledPositive(max(0, techDelta)), sparkMultiplier,
        sparkContext: sparkContext);
    final socialGain = CampusSparkEngine.boostPositiveReward(
        run, 'social', scaledPositive(max(0, socialDelta)), sparkMultiplier,
        sparkContext: sparkContext);
    run
      ..academic += academicGain
      ..tech += techGain
      ..social += socialGain;
    for (final entry in choice.counterDeltas.entries) {
      counters.update(entry.key, (n) => n + entry.value,
          ifAbsent: () => entry.value);
    }
    for (final tag in choice.storyTags) {
      run.addMemory(tag);
    }
  }
}
