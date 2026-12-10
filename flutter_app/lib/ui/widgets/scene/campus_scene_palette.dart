import 'package:flutter/painting.dart' show Color, HSLColor;

/// Shared swatches are opt-in; authored venue colors keep their art direction.
abstract final class CampusScenePalette {
  static const warmStar = Color(0xfff4de9a);
  /// Decorative accents share the star's brightness while retaining their hue
  /// and opacity. The saturation ceiling keeps them in the same soft range.
  static Color accent(Color tint, {double lightnessOffset = 0}) {
    final original = HSLColor.fromColor(tint);
    final reference = HSLColor.fromColor(warmStar);
    return original
        .withLightness((reference.lightness + lightnessOffset).clamp(0.0, 1.0))
        .withSaturation(original.saturation.clamp(0.0, reference.saturation))
        .toColor();
  }

  static const bubbleOutline = Color(0xff65b8ef);
  static const cuePaper = Color(0xfff7f0df);
  static const cueInk = Color(0xff405262);
}
