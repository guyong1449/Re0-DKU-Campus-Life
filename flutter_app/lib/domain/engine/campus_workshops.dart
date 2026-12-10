import 'dart:convert';
import 'dart:math' show Random;

import '../models/campus_run.dart';
import 'campus_catalog_content.dart';
import 'campus_metadata.g.dart';

final Map<String, dynamic> _workshopsJsonData =
    jsonDecode(campusWorkshopsJson) as Map<String, dynamic>;

final _venues = Map<String, CampusCopy>.unmodifiable({
  for (final entry
      in (_workshopsJsonData['venues'] as Map<String, dynamic>).entries)
    entry.key: decodeCampusCopy(entry.value),
});

final _workshops = Map<
    String,
    ({
      String action,
      String metric,
      List<String> rooms,
      List<String> scheduledRooms,
      PeerMeeting encounter,
      List<(CampusCopy, CampusCopy)> topics,
    })>.unmodifiable({
  for (final entry
      in (_workshopsJsonData['workshops'] as Map<String, dynamic>).entries)
    entry.key: () {
      final w = entry.value as Map<String, dynamic>;
      final enc = w['encounter'] as Map<String, dynamic>;
      return (
        action: w['action'] as String,
        metric: w['metric'] as String,
        rooms: List<String>.unmodifiable((w['rooms'] as List).cast<String>()),
        scheduledRooms: List<String>.unmodifiable(
            (w['scheduledRooms'] as List).cast<String>()),
        encounter: (
          people: List<String>.unmodifiable(
              (enc['people'] as List).cast<String>()),
          greeting: decodeCampusCopy(enc['greeting']),
        ),
        topics: List<(CampusCopy, CampusCopy)>.unmodifiable([
          for (final tp in w['topics'] as List)
            (
              decodeCampusCopy((tp as Map)['title']),
              decodeCampusCopy(tp['detail']),
            ),
        ]),
      );
    }(),
});

final campusWorkshopEditions = Map<String, CampusTask>.unmodifiable({
  for (final entry in _workshops.entries)
    for (final room in entry.value.rooms)
      for (final (index, topic) in entry.value.topics.indexed)
        'workshop/${entry.key}/$room/$index': CampusTask(
            'workshop/${entry.key}/$room/$index',
            (
              '${topic.$1.$1} · ${_venues[room]!.$1}',
              '${topic.$1.$2} · ${_venues[room]!.$2}'
            ),
            topic.$2,
            entry.value.metric,
            1,
            2,
            sceneSource: entry.value.action),
});

/// All runtime, scheduled and preview consumers use the same authored room
/// and beat IDs. Keep scheduled order independent of free-choice rotation.
Iterable<({String key, String room})> campusWorkshopSceneEditions(String theme) sync* {
  final workshop = _workshops[theme];
  if (workshop == null) throw StateError('Unregistered workshop: $theme');
  final ordered = workshop.scheduledRooms;
  if (ordered.toSet().length != workshop.rooms.length ||
      ordered.length != workshop.rooms.length ||
      !workshop.rooms.every(ordered.contains)) {
    throw StateError('Scheduled workshop rooms do not match $theme');
  }
  for (final (beat, _) in workshop.topics.indexed) {
    for (final room in ordered) {
      yield (key: 'workshop/$theme/$room/$beat', room: room);
    }
  }
}

PeerMeeting? campusWorkshopEncounter(String id) =>
    campusWorkshopEditions.containsKey(id)
        ? _workshops[id.split('/')[1]]?.encounter
        : null;

Iterable<CampusTask> campusWorkshopPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final groups = _workshops.keys.toList();
  final block = week ~/ (groups.length ~/ 2);
  groups.shuffle(Random(run.seed ^ (block * 1741 + 311)));
  final first = (week % (groups.length ~/ 2)) * 2;
  final ids = <String>{};
  for (final group in groups.skip(first).take(2)) {
    final editions = campusWorkshopEditions.keys
        .where((key) => key.startsWith('workshop/$group/'))
        .toList();
    final groupIndex = _workshops.keys.toList().indexOf(group);
    editions.shuffle(Random(
        run.seed ^ (groupIndex * 419 + (block ~/ editions.length) * 1723)));
    ids.add(editions[block % editions.length]);
  }
  for (final id in ids) {
    yield campusWorkshopEditions[id]!;
  }
}
