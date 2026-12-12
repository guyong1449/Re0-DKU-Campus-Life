import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_activity_tab_map.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart'
    show CampusPlayableTask;
import 'package:dku_amcs_os_simulator/domain/models/campus_content_tag.dart';

/// Build-time embedding keeps story reads synchronous, including on the game
/// worker isolate. Edit content/campus_stories/<topic>/*.json, never the .g.dart file.
void main(List<String> args) {
  if (args.isNotEmpty && (args.length != 1 || args.single != '--check')) {
    throw ArgumentError('Expected no arguments or --check.');
  }
  final sources = Directory('content/campus_stories')
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  if (sources.isEmpty) throw const FormatException('No campus story files.');
  final rows = <Map<String, dynamic>>[
    for (final source in sources)
      for (final row in jsonDecode(source.readAsStringSync()) as List)
        row as Map<String, dynamic>,
  ]..sort((a, b) {
      final kind = (a['kind'] as String).compareTo(b['kind'] as String);
      return kind == 0
          ? (a['order'] as int).compareTo(b['order'] as int)
          : kind;
    });
  final ids = <String>{};
  final counts = {'queued': 0, 'scheduled': 0};
  final validContentTags = CampusContentTag.values.map((tag) => tag.name).toSet();
  for (final row in rows) {
    final id = row['id'];
    final kind = row['kind'];
    if (id is! String ||
        id.isEmpty ||
        !ids.add(id) ||
        !counts.containsKey(kind) ||
        row['order'] != counts[kind]) {
      throw FormatException('Invalid, duplicate, or out-of-order story: $id');
    }
    _requireBilingualCopy(row['title'], 'story "$id" title');
    _requireBilingualCopy(row['opening'], 'story "$id" opening');
    _validateContentTags(row['tags'], validContentTags, 'story "$id"');
    if (kind == 'queued') {
      CampusActivityTab.requireQueuedTab(row['activityTab'], id);
      final actionId = row['actionId'];
      if (actionId is! String || CampusPlayableTask.fromWireId(actionId) == null) {
        throw FormatException('Unsupported action "$actionId" in story "$id".');
      }
      final dialogue = row['dialogue'];
      if (dialogue is! Map<String, dynamic>) {
        throw FormatException('Missing dialogue object in queued story "$id".');
      }
      if (dialogue['sceneId'] != id) {
        throw FormatException(
          'dialogue.sceneId "${dialogue['sceneId']}" does not match story id "$id".',
        );
      }
      final rawChoices = dialogue['choices'];
      if (rawChoices is! List || rawChoices.isEmpty) {
        throw FormatException('Missing dialogue choices in queued story "$id".');
      }
      final seenChoiceIds = <String>{};
      for (final rawChoice in rawChoices) {
        if (rawChoice is! Map<String, dynamic>) {
          throw FormatException('Invalid choice entry in story "$id".');
        }
        final choiceId = rawChoice['choiceId'];
        if (choiceId is! String ||
            choiceId.trim().isEmpty ||
            !seenChoiceIds.add(choiceId)) {
          throw FormatException(
            'Missing or duplicate choiceId "$choiceId" in story "$id".',
          );
        }
        _requireNonEmptyString(
          rawChoice['labelEn'],
          'story "$id" choice "$choiceId" labelEn',
        );
        _requireNonEmptyString(
          rawChoice['labelZh'],
          'story "$id" choice "$choiceId" labelZh',
        );
        _validateContentTags(
          rawChoice['tags'],
          validContentTags,
          'story "$id" choice "$choiceId"',
        );
        _validateOutcomeSceneKey(
          rawChoice,
          'story "$id" choice "$choiceId"',
        );
      }
    } else if (kind == 'scheduled') {
      final rawChoices = row['choices'];
      if (rawChoices is! List || rawChoices.isEmpty) {
        throw FormatException('Missing choices in scheduled story "$id".');
      }
      for (var i = 0; i < rawChoices.length; i++) {
        final rawChoice = rawChoices[i];
        if (rawChoice is! Map<String, dynamic>) {
          throw FormatException('Invalid choice #$i in story "$id".');
        }
        _requireBilingualCopy(
          rawChoice['label'],
          'story "$id" choice #$i label',
        );
        _requireBilingualCopy(
          rawChoice['result'],
          'story "$id" choice #$i result',
        );
        if (rawChoice['miss'] != null) {
          _requireBilingualCopy(
            rawChoice['miss'],
            'story "$id" choice #$i miss',
          );
        }
        _validateOutcomeSceneKey(
          rawChoice,
          'story "$id" choice #$i',
        );
      }
    }
    counts.update(kind as String, (i) => i + 1);
  }
  if (counts.values.contains(0)) {
    throw const FormatException('Incomplete story catalog.');
  }
  final buffer = StringBuffer('// GENERATED FILE. Run dart run '
      'tool/build_campus_story_catalog.dart.\n'
      '// dart format off\n'
      "const campusStoryCatalogJson = '['\n");
  String dartString(String s) => jsonEncode(s).replaceAll(r'$', r'\$');
  for (var i = 0; i < rows.length; i++) {
    buffer.writeln(
        '    ${dartString(jsonEncode(rows[i]) + (i + 1 < rows.length ? ',' : ''))}');
  }
  buffer.writeln("    ']';");
  final check = args.contains('--check');
  _emit('lib/domain/events/story_catalog.g.dart', buffer.toString(), check);
  _embedMetadata(check);
  if (!check) stdout.writeln('Embedded ${rows.length} campus story records.');
}

void _emit(String path, String generated, bool check) {
  final output = File(path);
  if (!check) {
    output.writeAsStringSync(Platform.isWindows
        ? generated.replaceAll('\n', '\r\n')
        : generated);
    return;
  }
  if (!output.existsSync() ||
      output.readAsStringSync().replaceAll('\r\n', '\n') != generated) {
    stderr.writeln('$path is stale. Run the generator first.');
    exitCode = 1;
  }
}

void _embedMetadata(bool check) {
  const sources = {
    'academic_metadata': 'campusAcademicMetadataJson',
    'if_copy': 'campusIfCopyJson',
    'milestone_copy': 'campusMilestoneCopyJson',
    'items': 'campusItemsJson',
    'endings': 'campusEndingsJson',
    'coursework': 'campusCourseworkJson',
    'local_outings': 'campusLocalOutingsJson',
    'programmes': 'campusProgrammesJson',
    'seasonal_visits': 'campusSeasonalVisitsJson',
    'routine_copy': 'campusRoutineCopyJson',
    'achievement_copy': 'campusAchievementCopyJson',
    'core_courses': 'campusCoreCoursesJson',
    'classroom_scenes': 'campusClassroomScenesJson',
    'orientation': 'campusOrientationJson',
    'routine_dialogues': 'campusRoutineDialoguesJson',
    'social_catalog': 'campusSocialCatalogJson',
    'workshops': 'campusWorkshopsJson',
    'invitations': 'campusInvitationsJson',
    'demo_invitation': 'campusDemoInvitationJson',
    'first_meetings': 'campusFirstMeetingsJson',
    'activity_index_copy': 'campusActivityIndexCopyJson',
    // removed legacy invitation_followups
    'relationship_stories': 'campusRelationshipStoriesJson',
    'date_steps': 'campusDateStepsJson',
    'fixed_route_tasks': 'campusFixedRouteTasksJson',
    'relationship_outings': 'campusRelationshipOutingsJson',
    'dining_tasks': 'campusDiningTasksJson',
    'weekly_tasks': 'campusWeeklyTasksJson',
    'festival_tasks': 'campusFestivalTasksJson',
    'festival_calendar_dates': 'campusFestivalCalendarDatesJson',
    'field_trip_outings': 'campusFieldTripOutingsJson',
    // removed legacy outing_choices
    'faculty_chinese_names': 'campusFacultyChineseNamesJson',
    'faculty_international_names': 'campusFacultyInternationalNamesJson',
    'classmate_chinese_names': 'campusClassmateChineseNamesJson',
    'classmate_international_names': 'campusClassmateInternationalNamesJson',
    // removed legacy outing_exit_copy
  };
  const root = 'lib/domain/engine';
  final directory = Directory('$root/generated_metadata');
  if (!check) directory.createSync(recursive: true);
  const header = '// GENERATED FILE. Run dart run '
      'tool/build_campus_story_catalog.dart.\n// dart format off\n';
  final exports = StringBuffer(header);
  for (final entry in sources.entries) {
    final data = _readMetadata(entry.key);
    final codePoints = jsonEncode(data).runes.toList(growable: false);
    final buffer = StringBuffer(header)..writeln('const ${entry.value} =');
    const chunk = 2000;
    for (var i = 0; i < codePoints.length; i += chunk) {
      final end = i + chunk < codePoints.length ? i + chunk : codePoints.length;
      final text = String.fromCharCodes(codePoints.getRange(i, end));
      buffer.writeln('    ${jsonEncode(text).replaceAll(r'$', r'\$')}${end == codePoints.length ? ';' : ''}');
    }
    final fileName = '${entry.key}.g.dart';
    _emit('${directory.path}/$fileName', buffer.toString(), check);
    exports.writeln("export 'generated_metadata/$fileName' show ${entry.value};");
  }
  _emit('$root/campus_metadata.g.dart', exports.toString(), check);
}


Map<String, dynamic> _readMetadata(String name) {
  const root = 'content/campus_metadata';
  final single = File('$root/$name.json');
  final directory = Directory('$root/$name');
  if (single.existsSync() == directory.existsSync()) {
    throw FormatException('Expected exactly one metadata source for $name');
  }
  final sources = single.existsSync()
      ? [single]
      : (directory.listSync(followLinks: false)
          .whereType<File>().where((file) => file.path.endsWith('.json'))
          .toList()..sort((a, b) => a.path.compareTo(b.path)));
  if (sources.isEmpty) throw FormatException('No metadata shards: $name');
  final orderFile = File('$root/$name/00-order.json');
  if (orderFile.existsSync()) {
    final order = jsonDecode(orderFile.readAsStringSync()) as Map<String, dynamic>;
    final key = order['key'] as String;
    final shape = order['shape'] as String;
    final ids = (order['ids'] as List).cast<String>();
    final entries = _mergeMetadataShards(name,
        sources.where((f) => f.path != orderFile.path &&
            !f.uri.path.endsWith('/00-order.json')));
    if (key.isEmpty || ids.toSet().length != ids.length ||
        ids.length != entries.length || !ids.every(entries.containsKey)) {
      throw FormatException('Metadata order does not match records: $name');
    }
    final Object collection = switch (shape) {
      'list' => [for (final id in ids) entries[id]],
      'map' => {for (final id in ids) id: entries[id]},
      _ => throw FormatException('Unknown metadata shape: $name/$shape'),
    };
    return {key: collection};
  }
  return _mergeMetadataShards(name, sources);
}

Map<String, dynamic> _mergeMetadataShards(String name, Iterable<File> sources) {
  final result = <String, dynamic>{};
  for (final file in sources) {
    final object = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    if (object.isEmpty) throw FormatException('Empty metadata file: ${file.path}');
    for (final entry in object.entries) {
      if (result.containsKey(entry.key)) {
        throw FormatException('Duplicate metadata key: $name/${entry.key}');
      }
      result[entry.key] = entry.value;
    }
  }
  return result;
}

void _requireBilingualCopy(Object? value, String context) {
  if (value is! List ||
      value.length != 2 ||
      value[0] is! String ||
      (value[0] as String).trim().isEmpty ||
      value[1] is! String ||
      (value[1] as String).trim().isEmpty) {
    throw FormatException('Expected non-empty [en, zh] copy for $context.');
  }
}

void _requireNonEmptyString(Object? value, String context) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Expected non-empty string for $context.');
  }
}

void _validateContentTags(
  Object? rawTags,
  Set<String> validContentTags,
  String context,
) {
  if (rawTags == null) return;
  if (rawTags is! List) {
    throw FormatException('Invalid tags list in $context.');
  }
  for (final tag in rawTags) {
    if (tag is! String || !validContentTags.contains(tag)) {
      throw FormatException('Unknown CampusContentTag "$tag" in $context.');
    }
  }
}

void _validateOutcomeSceneKey(Map<String, dynamic> choice, String context) {
  if (!choice.containsKey('outcomeSceneKey')) return;
  final outcomeKey = choice['outcomeSceneKey'];
  if (outcomeKey != null &&
      (outcomeKey is! String || outcomeKey.trim().isEmpty)) {
    throw FormatException('Invalid outcomeSceneKey "$outcomeKey" in $context.');
  }
}
