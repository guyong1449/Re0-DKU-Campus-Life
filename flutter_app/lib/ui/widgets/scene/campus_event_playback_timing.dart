const _eventPlaybackRate = 1.2;

const campusSceneResultStart = .70;

double campusEventSpeedMultiplier(int occurrence) => 1.0;

Duration campusEventDuration(int originalMilliseconds, {int occurrence = 1}) =>
    Duration(
        microseconds: ((originalMilliseconds >= 1000
                    ? 3000000
                    : originalMilliseconds * 1000 / _eventPlaybackRate) /
                campusEventSpeedMultiplier(occurrence))
            .round());

/// Total playback time, including the final-frame pause before the result.
Duration campusEventTotalDuration(int originalMilliseconds,
    {int occurrence = 1}) {
  if (originalMilliseconds < 1000) {
    return campusEventDuration(originalMilliseconds, occurrence: occurrence);
  }
  return Duration(
      microseconds: (4000000 / campusEventSpeedMultiplier(occurrence)).round());
}
