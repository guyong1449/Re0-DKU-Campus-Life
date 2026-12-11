import 'dart:convert';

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

// Real DKU trip destinations; all scenes and outcomes are fictional.
final campusFieldTripOutings = Map<String, CampusTask>.unmodifiable(
    decodeCampusContentTasks(campusFieldTripOutingsJson));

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
