import 'dart:convert';
import 'dart:math' show Random;

import '../models/campus_run.dart';
import 'campus_catalog.dart' show campusPunchlines;
import 'campus_catalog_content.dart';
import 'campus_metadata.g.dart';
import 'campus_seasons.dart' show campusProgrammes, campusVisits, festivalTasks;
import 'campus_social.dart' show extraClubs;
import 'campus_workshops.dart' show campusWorkshopEditions;

// These short outings rotate separately from talks and from bookable workshops.
final campusLocalOutings = Map<String, CampusTask>.unmodifiable({
  for (final entry in ((jsonDecode(campusLocalOutingsJson)
          as Map<String, dynamic>)['tasks'] as Map<String, dynamic>)
      .entries)
    entry.key: decodeCampusTask(Map<String, dynamic>.from(entry.value as Map)),
});

Iterable<CampusTask> campusLocalPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final ids = campusLocalOutings.keys.toList();
  ids.shuffle(Random(run.seed ^ (week ~/ ids.length * 1307 + 293)));
  for (final id in {
    ids[week % ids.length],
  }) {
    yield campusLocalOutings[id]!;
  }
}

// Real DKU trip destinations; all scenes and outcomes are fictional.
final campusFieldTripOutings = Map<String, CampusTask>.unmodifiable(
    decodeCampusContentTasks(campusFieldTripOutingsJson));

/// Metadata for one deliberate participation choice. The regular campus-life
/// action still supplies the base energy cost and ordinary activity reward.
typedef CampusOutingChoice = ({
  CampusCopy label,
  CampusCopy result,
  Map<String, int> stats,
  int cost,
});

final _weeklyOutingChoices = Map<String, CampusOutingChoice>.unmodifiable({
  for (final entry in decodeCampusContentMap(campusOutingChoicesJson, 'choices').entries)
    entry.key: (
      label: decodeCampusCopy(entry.value['label']),
      result: decodeCampusCopy(entry.value['result']),
      stats: Map<String, int>.unmodifiable((entry.value['stats'] as Map).cast()),
      cost: entry.value['cost'] as int,
    ),
});

const _seasonalOutingIds = {'couplets', 'dragonBoat'};

const _offCampusWeeklyOutingIds = {
  'bayBoardGame',
  'bayRide',
  'alumniCoffee',
  'fieldTripWanxiang',
  'fieldTripFilmArchive',
  'fieldTripYipuGarden',
  'fieldTripMuseumOfWu',
};

const _interSchoolWeeklyOutingIds = {
  'homeMatch',
};

final _invitationSeeds = {
  for (final seed in campusMessageSeeds) 'invitation:${seed.$1}': seed,
};

String? campusInvitationSceneId(String key) => _invitationSeeds[key]?.$1;
String campusInvitationKey(String sceneId) => 'invitation:$sceneId';
final _invitationCopy = decodeCampusContentObject(campusInvitationFollowupsJson);
final _invitationFollowups =
    decodeCampusContentMap(campusInvitationFollowupsJson, 'choices');

CampusOutingChoice? campusOutingChoice(String id) {
  if (_weeklyOutingChoices[id] case final outing?) return outing;
  final sceneId = campusInvitationSceneId(id);
  if (sceneId == null) return null;
  if (_weeklyOutingChoices[sceneId] case final previous?) return previous;
  final authored = _invitationFollowups[sceneId];
  final original = campusPunchlines[sceneId];
  if (authored == null && original == null) {
    throw StateError('Missing authored follow-up for invitation $id');
  }
  return (
    label: authored == null ? original!.take : decodeCampusCopy(authored['label']),
    result: authored == null ? original!.success : decodeCampusCopy(authored['result']),
    stats: const <String, int>{},
    cost: 0,
  );
}

String campusWeeklyOutingDoneMarker(int week, String id) => 'weeklyOutingDone:$week:$id';
bool isCampusWeeklyOutingDoneThisWeek(CampusRun run, String id) =>
    run.memories.contains(campusWeeklyOutingDoneMarker(run.totalWeekPlayed, id));
void markCampusWeeklyOutingDoneThisWeek(CampusRun run, String id) {
  run.addMemory(campusWeeklyOutingDoneMarker(run.totalWeekPlayed, id));
}

/// A fixed deck: each invitation is available once in the first 17 weeks of
/// a full campaign, in a run-seeded order. This is an optional offer, not a popup.
Iterable<CampusTask> campusWeeklyInvitations(CampusRun run) sync* {
  if (run.demo || run.phase == CampusPhase.finale) return;
  final deck = _invitationSeeds.keys.toList()..shuffle(Random(run.seed ^ 7139));
  const perWeek = 4;
  final start = (run.totalWeekPlayed - 1) * perWeek;
  for (final id in deck.skip(start < 0 ? 0 : start).take(perWeek)) {
    if (isCampusWeeklyOutingDoneThisWeek(run, id)) continue;
    yield campusRotatingOuting(id)!;
  }
}

final _outingExits = decodeCampusContentObject(campusOutingExitCopyJson);

({CampusCopy label, CampusCopy result}) campusOutingExitCopy(String id) {
  if (campusInvitationSceneId(id) case final sceneId?) {
    if (_weeklyOutingChoices.containsKey(sceneId)) return campusOutingExitCopy(sceneId);
    final original = campusPunchlines[sceneId];
    if (original != null) return (label: original.pass, result: original.decline);
    final copy = _invitationCopy['skip'] as Map<String, dynamic>;
    return (label: decodeCampusCopy(copy['label']), result: decodeCampusCopy(copy['result']));
  }
  if (!_weeklyOutingChoices.containsKey(id)) {
    throw StateError('No authored outing exit copy: $id');
  }
  final sceneType = campusFieldTripOutings.containsKey(id) ? 'fieldTrip' : 'local';
  final copy = _outingExits[sceneType] as Map<String, dynamic>;
  return (label: decodeCampusCopy(copy['label']), result: decodeCampusCopy(copy['result']));
}

CampusTask? campusRotatingOuting(String id) {
  if (!_weeklyOutingChoices.containsKey(id)) {
    final seed = _invitationSeeds[id];
    return seed == null ? null : CampusTask(id, seed.$2, seed.$3, seed.$4, 1, 1);
  }
  if (campusFieldTripOutings[id] case final trip?) return trip;
  if (campusRouteTasks[id] case final task?) return task;
  final seed = campusMessageSeeds.where((seed) => seed.$1 == id).firstOrNull;
  return seed == null ? null : CampusTask(id, seed.$2, seed.$3, seed.$4, 1, 1);
}

List<String> _weeklyRegularOutingIds(
  CampusRun run,
  int currentWeek,
  int interSchoolWeek,
) {
  final allRegular = _weeklyOutingChoices.keys
      .where((id) => !_seasonalOutingIds.contains(id))
      .toList();
  if (allRegular.isEmpty) return const [];
  final cycle = (currentWeek - 1) ~/ 7;
  final weekInCycle = (currentWeek - 1) % 7;
  final rng = Random(run.seed ^ (cycle * 7919 + 101));
  final List<String> schedule;
  if (cycle == 0) {
    final onCampus = allRegular
        .where((id) =>
            !_offCampusWeeklyOutingIds.contains(id) &&
            !_interSchoolWeeklyOutingIds.contains(id))
        .toList()
      ..shuffle(rng);
    final offCampus = allRegular
        .where(_offCampusWeeklyOutingIds.contains)
        .toList()
      ..shuffle(rng);
    final interSchool = allRegular
        .where(_interSchoolWeeklyOutingIds.contains)
        .toList()
      ..shuffle(rng);
    final week1 = onCampus.take(3).toList();
    final preInterPool = <String>[...onCampus.skip(3), ...offCampus]
      ..shuffle(rng);
    final preInterSlots = (interSchoolWeek - 2).clamp(0, 6) * 3;
    final preInter = preInterPool.take(preInterSlots).toList();
    final postInter = <String>[
      ...preInterPool.skip(preInterSlots),
      ...interSchool,
    ]..shuffle(rng);
    schedule = <String>[...week1, ...preInter, ...postInter];
  } else {
    schedule = List<String>.of(allRegular)..shuffle(rng);
  }
  final start = (weekInCycle * 3) % schedule.length;
  final count = schedule.length < 3 ? schedule.length : 3;
  return [
    for (var i = 0; i < count; i++) schedule[(start + i) % schedule.length],
  ];
}

Iterable<CampusTask> campusWeeklyOutings(CampusRun run) sync* {
  final currentWeek = run.totalWeekPlayed;
  final interSchoolWeek = run.campaignWeeks <= 7 ? 3 : 4;
  final regular = _weeklyOutingChoices.keys.where((id) {
    if (_seasonalOutingIds.contains(id)) return false;
    if (currentWeek < interSchoolWeek &&
        _interSchoolWeeklyOutingIds.contains(id)) {
      return false;
    }
    if (currentWeek == 1 && _offCampusWeeklyOutingIds.contains(id)) {
      return false;
    }
    return true;
  }).toList();
  if (regular.isNotEmpty) {
    final picked = _weeklyRegularOutingIds(run, currentWeek, interSchoolWeek)
        .where(regular.contains)
        .toList();
    final source = picked.isNotEmpty ? picked : regular;
    const offset = 0;
    final count = regular.length < 3 ? regular.length : 3;
    for (var i = 0; i < count; i++) {
      final id = source[(offset + i) % source.length];
      if (isCampusWeeklyOutingDoneThisWeek(run, id)) continue;
      yield campusRotatingOuting(id)!;
    }
  }

  final seasonal = campusSeasonalOutingId(run);
  if (seasonal != null && !isCampusWeeklyOutingDoneThisWeek(run, seasonal)) {
    yield campusRotatingOuting(seasonal)!;
  }
}

String? campusSeasonalOutingId(CampusRun run) {
  // The long campaign shows both festivals in each spring term, never in
  // the closing fall. The sprint compresses both into its seven-week run.
  final currentWeek = run.totalWeekPlayed;
  final String? seasonal;
  if (run.campaignWeeks == 7) {
    seasonal = switch (currentWeek) {
      5 => 'couplets',
      7 => 'dragonBoat',
      _ => null,
    };
  } else {
    final term = CampusRun.termForCampaignWeek(currentWeek);
    final (firstWeek, lastWeek) = CampusRun.campaignTermWeeks(term);
    seasonal = switch (currentWeek) {
      _ when term.isEven => null,
      _ when currentWeek == firstWeek => 'couplets',
      _ when currentWeek == lastWeek => 'dragonBoat',
      _ => null,
    };
  }
  return seasonal;
}

final campusRouteTasks = Map<String, CampusTask>.unmodifiable({
  ...campusWorkshopEditions,
  ...campusLocalOutings,
  ..._fixedRouteTasks,
});

final _fixedRouteTasks = Map<String, CampusTask>.unmodifiable({
  ...campusProgrammes,
  ...extraClubs,
  ...campusVisits,
  ...festivalTasks,
  ...decodeCampusContentTasks(campusFixedRouteTasksJson),
});

Iterable<CampusTask> get campusFixedRouteTaskValues => _fixedRouteTasks.values;
