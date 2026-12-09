part of 'campus_copy_config.dart';

(String, String) _milestonePair(Object? value) => switch (value) {
      [String en, String zh] => (en, zh),
      _ => throw FormatException('Invalid milestone copy pair: $value'),
    };

final _campusMilestoneTracks = Map<String, List<CampusMilestoneSceneCopy>>.unmodifiable({
  for (final entry in (jsonDecode(campusMilestoneCopyJson) as Map<String, dynamic>).entries)
    entry.key: _milestoneTrack(entry.key, entry.value as List),
});

List<CampusMilestoneSceneCopy> _milestoneTrack(String id, List rows) {
  if (rows.length != CampusNetworkBalance.milestoneLevels.length) {
    throw FormatException('Incomplete campus milestone track: $id');
  }
  return List.unmodifiable([
    for (final row in rows.cast<Map<String, dynamic>>())
      (
        setup: _milestonePair(row['setup']),
        line: _milestonePair(row['line']),
        reply: _milestonePair(row['reply']),
        replyResult: _milestonePair(row['replyResult']),
        keep: _milestonePair(row['keep']),
        keepResult: _milestonePair(row['keepResult']),
      ),
  ]);
}
