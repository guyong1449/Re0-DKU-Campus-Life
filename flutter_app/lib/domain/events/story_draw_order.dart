/// Retains weighted-draw ordering independently of the topic files.
List<T> campusStoriesInDrawOrder<T>(List<(int, T)> rows) {
  rows.sort((a, b) => a.$1.compareTo(b.$1));
  for (var i = 0; i < rows.length; i++) {
    if (rows[i].$1 != i) {
      throw StateError('Missing or duplicate story draw position at $i');
    }
  }
  return List<T>.unmodifiable(rows.map((row) => row.$2));
}
