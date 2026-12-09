import 'dart:ui' show Rect;

/// Prioritize the side facing away from the nearest cast member. The alternate
/// side still works if the preferred slot is cut off or contains a prop.
Iterable<Rect> campusOutsideFirst(
    List<Rect> candidates, Rect? actor, Iterable<Rect> cast) {
  if (actor == null) return candidates;
  Rect? nearest;
  var closest = double.infinity;
  for (final other in cast) {
    if (other == actor || (other.center.dx - actor.center.dx).abs() < 4) {
      continue;
    }
    final distance = (other.center - actor.center).distanceSquared;
    if (distance < closest) {
      closest = distance;
      nearest = other;
    }
  }
  if (nearest == null) return candidates;
  final preferRight = nearest.center.dx < actor.center.dx;
  bool outside(Rect candidate) =>
      (candidate.center.dx > actor.center.dx) == preferRight;
  return [
    ...candidates.where(outside),
    ...candidates.where((candidate) => !outside(candidate)),
  ];
}

/// Skip decorative cues rather than put them on a face, prop, or other cue.
Rect? campusFreeSceneCue(Iterable<Rect> candidates, Iterable<Rect> occupied) {
  const frame = Rect.fromLTRB(2, 36, 298, 160);
  for (final rect in candidates) {
    if (frame.contains(rect.topLeft) &&
        frame.contains(rect.bottomRight) &&
        !occupied.any((other) => other.overlaps(rect.inflate(2)))) {
      return rect;
    }
  }
  return null;
}
