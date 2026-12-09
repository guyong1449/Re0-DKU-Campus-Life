import '../engine/campus_catalog.dart';
import '../engine/campus_engine.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import 'story_draw_order.dart';

import 'scheduled_story.dart';
import 'stories/academic_stories_4.dart';
import 'stories/academic_stories_exhibitions.dart';
import 'stories/career_crisis_stories_2.dart';
import 'stories/life_stories_2.dart';
import 'stories/social_stories_3.dart';
import 'stories/social_stories_fireworks.dart';

final approvedCampusEvents = List<ScheduledCampusStory>.unmodifiable([
  ...campusStoriesInDrawOrder<ScheduledCampusStory>([
    ...academicScheduledStories,
    ...lifeScheduledStories,
    ...socialScheduledStories,
    ...careerCrisisScheduledStories,
  ]),
  ...photoAcademicEvents,
  baySpringFireworks,
]);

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
  final sprint = run.campaignWeeks == 7;
  final (first, last) = sprint
      ? (run.totalWeekPlayed <= 5 ? (1, 5) : (6, 7))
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
  final sprint = run.campaignWeeks == 7;
  final (first, last) = sprint
      ? (run.totalWeekPlayed <= 5 ? (1, 5) : (6, 7))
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
ScheduledCampusStory? autoFestivalForWeek(CampusRun run) {
  if (run.demo || run.phase == CampusPhase.finale) return null;
  if (run.roguelikeCounters['autoFestivalShownWeek'] == run.totalWeekPlayed) {
    return null;
  }
  final season = approvedFestivalsForWeek(run, 'life');
  if (season.isNotEmpty) {
    return approvedCampusEventsById[season.first];
  }
  final milestones = approvedMilestonesForWeek(run);
  if (milestones.isNotEmpty) {
    return approvedCampusEventsById[milestones.first];
  }
  return null;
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

int interSchoolUnlockWeek(CampusRun run) => run.campaignWeeks <= 7 ? 3 : 4;

bool isApprovedEventUnlockedForWeek(CampusRun run, String id) {
  final week = run.totalWeekPlayed;
  if (approvedInterSchoolEvents.contains(id)) {
    return week >= interSchoolUnlockWeek(run);
  }
  if (approvedOffCampusPersonalEvents.contains(id)) return week >= 2;
  return true;
}

ScheduledCampusStory? selectApprovedCampusEvent(CampusRun run, String actionId,
    {String? sceneSource}) {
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
            isApprovedEventUnlockedForWeek(run, id))
        .firstOrNull;
    if (id != null) return approvedCampusEventsById[id];
  }
  if (family == 'research') {
    for (final (i, id) in approvedPaperFlow.indexed) {
      if (run.memories.contains('approvedCompleted:$id')) continue;
      final count = run.roguelikeCounters['researchActionCount'] ?? 0;
      if (count >= (i + 1) * 2 &&
          (i == 0 ||
              run.memories.contains('approvedCompleted:${approvedPaperFlow[i - 1]}'))) {
        return approvedCampusEventsById[id];
      }
      break;
    }
  }
  final rawCandidates = switch (family) {
    'class' => _studyFlow,
    'research' => approvedResearchFlow,
    'life' when actionId == 'club' =>
      _lifeFlow.where((id) => id != 'outing:poolSwim').toList(),
    'life' => _lifeFlow,
    'social' => _socialFlow,
    _ => const <String>[],
  };
  final candidates = rawCandidates
      .where((id) => isApprovedEventUnlockedForWeek(run, id))
      .toList(growable: false);
  if (candidates.isEmpty) return null;
  final freshThisWeek = candidates
      .where((id) =>
          run.roguelikeCounters['approvedOpenedWeek:$id'] !=
          run.totalWeekPlayed)
      .toList();
  final pool = freshThisWeek.isNotEmpty ? freshThisWeek : candidates;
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
  counters['approvedPending:$family'] = approvedStoryHash(event.id);
  counters['approvedPendingWeek:$family'] = run.totalWeekPlayed;
  run.markSceneSeen(event.id);
  run.markSceneSeen(sceneKey);
}

/// The authored option replaces the base action's cost and payout, but does
/// not bypass the usual action progression, inventory or save transaction.
void settleApprovedCampusOption(CampusRun run, ScheduledCampusStory event,
    String actionId, String sceneKey, DialogueChoice choice,
    {required bool earnedRewards,
    required int energyCap,
    double sparkMultiplier = 1,
    CampusSparkContext? sparkContext}) {
  final family = approvedActionFamily(actionId);
  if (!event.sceneKeys.contains(sceneKey) ||
      !choice.choiceId.startsWith('${event.id}:')) {
    throw StateError('Invalid approved campus event settlement');
  }
  final cost = -choice.moneyDelta;
  final energy = choice.statDeltas['energy'] ?? 0;
  if (cost > run.money || -energy > run.energy) {
    throw StateError('Unaffordable option');
  }
  recordApprovedCampusVisit(run, event, actionId, sceneKey);
  final counters = run.roguelikeCounters;
  counters.remove('approvedPending:$family');
  counters.remove('approvedPendingWeek:$family');
  counters['approvedLastWeek:$family'] = run.totalWeekPlayed;
  counters.update('approvedCoreStarts:$family', (n) => n + 1,
      ifAbsent: () => 1);
  final energyDelta = earnedRewards || energy < 0 ? energy : 0;
  if (energyDelta < 0) {
    run.energy += energyDelta;
  } else if (energyDelta > 0 && run.energy < energyCap) {
    run.energy = (run.energy + energyDelta).clamp(0, energyCap);
  }
  if (cost > 0 || earnedRewards) {
    final moneyGain = choice.moneyDelta > 0 && earnedRewards
        ? CampusSparkEngine.boostPositiveReward(
            run, 'money', choice.moneyDelta, sparkMultiplier, sparkContext: sparkContext)
        : choice.moneyDelta;
    CampusRoguelikeEngine.applyMoneyDelta(run, moneyGain);
  }
  if (earnedRewards) {
    final academicGain = CampusSparkEngine.boostPositiveReward(
        run, 'academic', choice.statDeltas['academic'] ?? 0, sparkMultiplier, sparkContext: sparkContext);
    final techGain = CampusSparkEngine.boostPositiveReward(
        run, 'tech', choice.statDeltas['tech'] ?? 0, sparkMultiplier, sparkContext: sparkContext);
    final socialGain = CampusSparkEngine.boostPositiveReward(
        run, 'social', choice.statDeltas['social'] ?? 0, sparkMultiplier, sparkContext: sparkContext);
    run
      ..academic += academicGain
      ..tech += techGain
      ..social += socialGain;
    for (final entry in choice.counterDeltas.entries) {
      counters.update(entry.key, (n) => n + entry.value,
          ifAbsent: () => entry.value);
    }
    for (final tag in choice.storyTags) {
      if (!run.memories.contains(tag)) run.memories.add(tag);
    }
    if (choice.requiredContactId case final id? when choice.contactDelta > 0) {
      recordCampusContactInteraction(
        run.socialNetwork, id, event.id, choice.contactDelta,
      );
    }
  }
  // All three options for each step leave that milestone complete, including
  // the authored late submission and partial-results alternatives.
  final memory = 'approvedCompleted:${event.id}';
  if (!run.memories.contains(memory)) run.memories.add(memory);
}
