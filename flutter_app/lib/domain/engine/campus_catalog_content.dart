import 'dart:convert';

import '../models/campus_relationship.dart';
import 'campus_metadata.g.dart';

typedef CampusCopy = (String, String);

Map<String, dynamic> decodeCampusContentObject(String json) =>
    jsonDecode(json) as Map<String, dynamic>;

List<Map<String, dynamic>> decodeCampusContentList(String json, String key) =>
    (decodeCampusContentObject(json)[key] as List).cast<Map<String, dynamic>>();

Map<String, Map<String, dynamic>> decodeCampusContentMap(String json, String key) =>
    (decodeCampusContentObject(json)[key] as Map).cast<String, Map<String, dynamic>>();

Map<String, CampusTask> decodeCampusContentTasks(String json) =>
    Map.unmodifiable(decodeCampusContentMap(json, 'tasks').map((id, row) {
      if (row['id'] != id) throw FormatException('Mismatched activity ID: $id');
      return MapEntry(id, decodeCampusTask(row));
    }));

CampusCopy decodeCampusCopy(dynamic raw) {
  if (raw case [final String english, final String chinese]) {
    return (english, chinese);
  }
  throw const FormatException('Expected one English and one Chinese string.');
}

CampusTask decodeCampusTask(Map<String, dynamic> j) => CampusTask(
      j['id'] as String,
      decodeCampusCopy(j['title']),
      decodeCampusCopy(j['detail']),
      j['metric'] as String,
      j['ap'] as int,
      j['points'] as int,
      from: j['from'] as int? ?? 0,
      until: j['until'] as int? ?? 8,
      course: j['course'] as String?,
      contiguous: j['contiguous'] == true,
      contactBond: j['contactBond'] == null
          ? null
          : CampusBond.values.byName(j['contactBond'] as String),
      sceneSource: j['sceneSource'] as String?,
      sceneKey: j['sceneKey'] as String?,
    );

class CampusTask {
  const CampusTask(
      this.id, this.title, this.detail, this.metric, this.ap, this.points,
      {this.from = 0,
      this.until = 8,
      this.course,
      this.contiguous = false,
      this.contactBond,
      this.sceneSource,
      this.sceneKey});
  final String id;
  final CampusCopy title;
  final CampusCopy detail;
  final String metric;
  final int ap;
  final int points;
  final int from;
  final int until;
  final String? course;
  final bool contiguous;
  final CampusBond? contactBond;
  final String? sceneSource;

  /// Optional stable key for occurrences whose gameplay ID is not a scene ID.
  final String? sceneKey;
  String get visualKey => sceneKey ?? id;
}

final campusMessageSeeds = List<(String, CampusCopy, CampusCopy, String)>.unmodifiable([
  for (final message in decodeCampusContentList(campusInvitationsJson, 'messages'))
    (message['id'] as String, decodeCampusCopy(message['title']),
      decodeCampusCopy(message['message']), message['metric'] as String),
]);

typedef PeerMeeting = ({List<String> people, CampusCopy greeting});
