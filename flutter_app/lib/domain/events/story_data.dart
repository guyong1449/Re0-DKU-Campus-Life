import 'dart:convert';

import 'story_catalog.g.dart';
import 'story_catalog_decoder.dart';

/// Lazy on each isolate; all readers see the same immutable authored catalog.
final authoredCampusStories = decodeCampusStories(
    (jsonDecode(campusStoryCatalogJson) as List).cast<Map<String, dynamic>>());
