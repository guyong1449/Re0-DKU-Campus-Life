import 'dart:math';
import '../engine/campus_balance_config.dart';
import '../engine/campus_catalog.dart';
import '../engine/campus_engine.dart';
import '../engine/campus_shop_engine.dart';
import '../engine/campus_weekly_class.dart';
import '../engine/major_catalog.dart';
import '../models/campus_content_tag.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import '../models/campus_spark_context.dart';
import 'campus_story_event.dart';
import 'story_draw_order.dart';

export 'campus_story_event.dart';

part 'queued_story_rules.dart';
part 'scheduled_story_rules.dart';
part 'stories/academic_stories_4.dart';
part 'stories/academic_stories.dart';
part 'stories/academic_stories_2.dart';
part 'stories/academic_stories_3.dart';
part 'stories/career_crisis_stories.dart';
part 'stories/career_crisis_stories_2.dart';
part 'stories/life_stories_2.dart';
part 'stories/life_stories.dart';
part 'stories/social_stories_3.dart';
part 'stories/social_stories.dart';
part 'stories/social_stories_2.dart';
part 'stories/academic_stories_exhibitions.dart';
part 'stories/social_stories_fireworks.dart';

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
