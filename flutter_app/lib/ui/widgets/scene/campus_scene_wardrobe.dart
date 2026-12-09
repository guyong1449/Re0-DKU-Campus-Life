import 'dart:math' as math;
import 'dart:ui';

/// Reserves visible shirt colors for the whole scene, not just this frame.
/// An actor keeps the reservation while offscreen and on re-entry.
final class CampusSceneWardrobe {
  CampusSceneWardrobe({
    required Color player,
    required Color? partner,
    required Iterable<Color> alternatives,
    this.matchingUniformShirt,
  })  : _alternatives = alternatives.toSet(),
        playerShirt = player {
    _used.add(player);
    partnerShirt = switch (partner) {
      null => null,
      _
          when player == matchingUniformShirt &&
              partner == matchingUniformShirt =>
        partner,
      _ => _reserve(partner),
    };
  }

  final Set<Color> _alternatives;
  final Set<Color> _used = {};
  final Map<Object, Color> _extras = {};
  final Color playerShirt;
  late final Color? partnerShirt;

  /// Allows the authored lead pair to share this exact uniform swatch. Extra
  /// actors still reserve their own colors; no activity gets a blanket opt-out.
  final Color? matchingUniformShirt;

  Color shirtForExtra(Object slot, Color preferred) =>
      _extras.putIfAbsent(slot, () => _reserve(preferred));

  Color _reserve(Color preferred) {
    const visibleSeparation = .014;
    double clearance(Color candidate) => _used.fold(double.infinity,
        (gap, other) => math.min(gap, _distance(candidate, other)));

    if (clearance(preferred) >= visibleSeparation) {
      _used.add(preferred);
      return preferred;
    }
    Color? choice;
    var displacement = double.infinity;
    Color? mostDistinct;
    var bestClearance = 0.0;
    for (final candidate in _alternatives) {
      if (candidate == matchingUniformShirt) continue;
      final gap = clearance(candidate);
      if (gap > bestClearance) {
        mostDistinct = candidate;
        bestClearance = gap;
      }
      if (gap < visibleSeparation) continue;
      final delta = _distance(candidate, preferred);
      if (delta < displacement) {
        choice = candidate;
        displacement = delta;
      }
    }
    // Crowds can outlive the palette (including an intentionally empty
    // candidate set). Keep the slot stable and the scene drawable.
    final assigned = choice ?? mostDistinct ?? preferred;
    _used.add(assigned);
    return assigned;
  }

  static double _distance(Color a, Color b) {
    final r = a.r - b.r, g = a.g - b.g, blue = a.b - b.b;
    return .30 * r * r + .50 * g * g + .20 * blue * blue;
  }
}
