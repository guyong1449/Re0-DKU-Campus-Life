import 'campus_story_event.dart';
import 'queued_story_rules.dart';
import 'scheduled_story_rules.dart';

export 'campus_story_event.dart';
export 'queued_story.dart' show CampusDelayStrategy, QueuedCampusStory, campusComputingMajors, campusScienceLabMajors, campusOrdinaryRandomEventIds;
export 'queued_story_rules.dart';
export 'scheduled_story.dart' show ApprovedCampusChoice, ScheduledCampusStory;
export 'scheduled_story_rules.dart';

class CampusEventRegistry {
  CampusEventRegistry._(Iterable<CampusStoryEvent> entries)
      : byId = _index(entries);

  final Map<String, CampusStoryEvent> byId;

  static Map<String, CampusStoryEvent> _index(
      Iterable<CampusStoryEvent> entries) {
    final result = <String, CampusStoryEvent>{};
    for (final entry in entries) {
      final id = entry.id;
      if (result.containsKey(id)) {
        throw StateError('Duplicate authored campus event key: $id');
      }
      result[id] = entry;
    }
    return Map.unmodifiable(result);
  }
}

final campusEventRegistry = CampusEventRegistry._([
  ...campusExtraEvents,
  ...approvedCampusEvents,
]);
