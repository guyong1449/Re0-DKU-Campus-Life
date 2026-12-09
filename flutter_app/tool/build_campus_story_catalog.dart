import 'dart:convert';
import 'dart:io';

/// Build-time embedding keeps story reads synchronous, including on the game
/// worker isolate. Edit content/campus_stories/*.json, never the .g.dart file.
void main(List<String> args) {
  if (args.isNotEmpty && (args.length != 1 || args.single != '--check')) {
    throw ArgumentError('Expected no arguments or --check.');
  }
  final sources = Directory('content/campus_stories')
      .listSync()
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
    output.writeAsStringSync(generated);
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
  };
  final buffer = StringBuffer('// GENERATED FILE. Run dart run '
      'tool/build_campus_story_catalog.dart.\n// dart format off\n');
  for (final entry in sources.entries) {
    final source = File('content/campus_metadata/${entry.key}.json');
    final data = jsonDecode(source.readAsStringSync()) as Map<String, dynamic>;
    if (data.isEmpty) throw FormatException('Empty metadata file: ${source.path}');
    final codePoints = jsonEncode(data).runes.toList(growable: false);
    buffer.writeln('const ${entry.value} =');
    const chunk = 2000;
    for (var i = 0; i < codePoints.length; i += chunk) {
      final end = i + chunk < codePoints.length ? i + chunk : codePoints.length;
      final text = String.fromCharCodes(codePoints.getRange(i, end));
      buffer.writeln('    ${jsonEncode(text).replaceAll(r'$', r'\$')}${end == codePoints.length ? ';' : ''}');
    }
  }
  _emit('lib/domain/engine/campus_metadata.g.dart', buffer.toString(), check);
}
