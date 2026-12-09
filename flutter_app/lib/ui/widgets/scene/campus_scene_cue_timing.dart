import 'package:flutter/animation.dart' show Curves;

/// Shared by all small foreground cues in the event viewport.
class CampusSceneCueTiming {
  const CampusSceneCueTiming._();

  static const fadeIn = .32;
  static const hold = 1.15;
  static const fadeOut = .75;
  static const period = 4.4;
  static const actorStartGap = .5;
  static const duration = fadeIn + hold + fadeOut;

  /// Uses elapsed seconds so course, stroll and short-scene loops share timing.
  static ({double opacity, double progress}) sample(
    double seconds, {
    double delay = 0,
    double offset = 0,
  }) {
    final age = (seconds + offset) % period - delay;
    return (
      opacity: opacity(age),
      progress: (age / duration).clamp(0.0, 1.0),
    );
  }

  static double opacity(double age) {
    if (age < 0 || age >= duration) return 0;
    if (age < fadeIn) return Curves.easeOut.transform(age / fadeIn);
    final fade = age - fadeIn - hold;
    return fade <= 0 ? 1 : 1 - Curves.easeInOut.transform(fade / fadeOut);
  }
}
