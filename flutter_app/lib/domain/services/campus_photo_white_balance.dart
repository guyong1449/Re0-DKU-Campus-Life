import 'dart:math' as math;
import 'dart:ui' as ui;

import '../engine/campus_character_rosters.dart' show CampusNpcHeritage;
import '../models/campus_actor_profile.dart' show campusNpcSkinSwatches;

/// A bounded correction for rendered sRGB portraits. The gains preserve the
/// reference luminance and never determine the lightness of the subject's skin.
class CampusPhotoWhiteBalance {
  const CampusPhotoWhiteBalance._(this.red, this.green, this.blue);

  static const identity = CampusPhotoWhiteBalance._(1, 1, 1);

  final double red;
  final double green;
  final double blue;

  /// Applies a separate exposure offset to the rendered sRGB crop.
  CampusPhotoWhiteBalance withExposure(double stops) {
    if (!stops.isFinite || stops == 0) return this;
    final gain = math.pow(2, stops / 2.2).toDouble();
    return CampusPhotoWhiteBalance._(red * gain, green * gain, blue * gain);
  }

  ui.Color apply(ui.Color color) {
    int corrected(double channel, double gain) =>
        (channel * gain * 255).round().clamp(0, 255);
    return ui.Color.fromARGB(
      (color.a * 255).round(),
      corrected(color.r, red),
      corrected(color.g, green),
      corrected(color.b, blue),
    );
  }

  /// Align a shaded cheek's cast to the diffuse-lit cheek at its own luma,
  /// then flatten the two samples to one sprite colour. A difference in
  /// brightness alone does not establish mixed illumination.
  ui.Color applyToSkin(ui.Color base, (ui.Color, ui.Color)? cheeks) {
    if (cheeks == null) return apply(base);
    double luma(ui.Color c) => .2126 * c.r + .7152 * c.g + .0722 * c.b;
    final (a, b) = cheeks;
    final (lit, shade) = luma(a) >= luma(b) ? (a, b) : (b, a);
    final litY = luma(lit);
    final shadeY = luma(shade);
    if (shadeY < .055 || litY > .87 || litY - shadeY < .055) {
      return apply(base);
    }
    final chromaDelta = math.max(
      ((lit.r - lit.g) / litY - (shade.r - shade.g) / shadeY).abs(),
      ((lit.b - lit.g) / litY - (shade.b - shade.g) / shadeY).abs(),
    );
    if (chromaDelta < .14) return apply(base);
    final scale = shadeY / litY;
    final target = ui.Color.from(
      alpha: 1,
      red: lit.r * scale,
      green: lit.g * scale,
      blue: lit.b * scale,
    );
    final aligned = ui.Color.lerp(shade, target, .85)!;
    return apply(ui.Color.lerp(lit, aligned, .23)!);
  }

  /// Restores a small amount of colour when a nearby diffuse skin sample
  /// supports it. Highlights, deep shadows and very pale skin keep their luma.
  ui.Color reduceGraySkin(ui.Color base, Iterable<ui.Color> faceSamples) {
    double luma(ui.Color c) => .2126 * c.r + .7152 * c.g + .0722 * c.b;
    double chroma(ui.Color c) => math.max(c.r, math.max(c.g, c.b)) -
        math.min(c.r, math.min(c.g, c.b));
    final y = luma(base);
    final c = chroma(base);
    if (y < .34 || y > .91 || c > .185) return base;
    ui.Color? reference;
    var closest = .105;
    for (final sample in faceSamples.map(apply)) {
      final distance = (luma(sample) - y).abs();
      final tone = chroma(sample);
      if (distance >= closest || tone < math.max(.13, c + .037) ||
          tone > .42 || sample.r - sample.g < .025 ||
          sample.g - sample.b < -.012) {
        continue;
      }
      reference = sample;
      closest = distance;
    }
    if (reference == null) return base;
    final offset = y - luma(reference);
    final red = reference.r + offset - base.r;
    final green = reference.g + offset - base.g;
    final blue = reference.b + offset - base.b;
    final largest = math.max(red.abs(), math.max(green.abs(), blue.abs()));
    final strength = math.min(.68, .049 / largest);
    return ui.Color.from(
      alpha: base.a,
      red: (base.r + red * strength).clamp(0, 1),
      green: (base.g + green * strength).clamp(0, 1),
      blue: (base.b + blue * strength).clamp(0, 1),
    );
  }

  /// Reconstructs a flat fill from the white-balanced face and diffuse patches.
  ui.Color finishPhotoSkin(
    ui.Color corrected, {
    ui.Color? forehead,
    (ui.Color, ui.Color)? cheeks,
    bool sideLit = false,
    bool backlit = false,
  }) {
    double luma(ui.Color c) => .2126 * c.r + .7152 * c.g + .0722 * c.b;
    final patches = [
      if (forehead != null) forehead,
      if (cheeks case (final left, final right)) ...[left, right],
    ];
    final faceLuma = luma(corrected);
    final cheekGap = cheeks == null
        ? 0.0
        : (luma(apply(cheeks.$1)) - luma(apply(cheeks.$2))).abs();
    final uneven = ((cheekGap - .035) / .16).clamp(0.0, 1.0);
    final shadow = math.max(backlit ? .85 : (sideLit ? .34 : 0.0), uneven);
    ui.Color? diffuse;
    var diffuseLuma = faceLuma + .027;
    for (final patch in patches.map(apply)) {
      final y = luma(patch);
      final warmth = patch.r - patch.b;
      if (y > diffuseLuma &&
          y < .92 &&
          y - faceLuma < .24 &&
          warmth >= .045 &&
          warmth <= .44) {
        diffuse = patch;
        diffuseLuma = y;
      }
    }
    var skin = corrected;
    if (diffuse != null) {
      // Recover a bounded amount of brightness from an actual facial patch.
      final maxLift = faceLuma < .46 ? .035 + .015 * shadow : .048 + .030 * shadow;
      final mix = math.min(.55, maxLift / (diffuseLuma - faceLuma));
      skin = ui.Color.lerp(skin, diffuse, mix)!;
    }
    skin = reduceGraySkin(skin, patches);
    final measuredLuma = luma(skin);
    var distance = double.infinity;
    var reference = skin;
    for (final hex in [
      for (final (value, _, _) in campusNpcSkinSwatches) value,
      CampusNpcHeritage.afroDeep.skinHex,
    ]) {
      final candidate = ui.Color(hex);
      final delta = (luma(candidate) - measuredLuma).abs() +
          .65 * ((candidate.r - candidate.g) - (skin.r - skin.g)).abs() +
          .65 * ((candidate.g - candidate.b) - (skin.g - skin.b)).abs();
      if (delta < distance) {
        reference = candidate;
        distance = delta;
      }
    }

    // Use the already-corrected cheek or forehead as evidence of remaining cast.
    final chroma = math.max(skin.r, math.max(skin.g, skin.b)) -
        math.min(skin.r, math.min(skin.g, skin.b));
    final lowChroma = ((.21 - chroma) / .155).clamp(0.0, 1.0);
    final coolCast = ((skin.b - skin.g) / .095).clamp(0.0, 1.0);
    final cast = math.max(lowChroma, coolCast);
    final amount = .025 + cast * (.10 + .41 * shadow);
    final referenceLuma = luma(reference);
    final shadowLift = (referenceLuma - measuredLuma).clamp(0.0, .045) *
        cast * shadow;
    final offset = measuredLuma + shadowLift - referenceLuma;
    final aligned = ui.Color.from(
      alpha: skin.a,
      red: (reference.r + offset).clamp(0.0, 1.0),
      green: (reference.g + offset).clamp(0.0, 1.0),
      blue: (reference.b + offset).clamp(0.0, 1.0),
    );
    return ui.Color.lerp(skin, aligned, amount)!;
  }

  ui.ColorFilter? get filter => this == identity
      ? null
      : ui.ColorFilter.matrix([
          red,
          0,
          0,
          0,
          0,
          0,
          green,
          0,
          0,
          0,
          0,
          0,
          blue,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);

  /// Reads an opaque, approximately neutral highlight. The caller can supply
  /// an explicitly identified white or gray reference region.
  static CampusPhotoWhiteBalance estimate(
    List<int> rgba, {
    double strength = .60,
    bool knownReference = false,
  }) =>
      _estimate(rgba, strength: strength, knownReference: knownReference) ??
      identity;

  static CampusPhotoWhiteBalance? fromNeutralReference(List<int> rgba) =>
      _estimate(rgba, strength: 1, knownReference: true);

  /// Correct only when independently sampled regions suggest the same cast.
  static CampusPhotoWhiteBalance fromMatchingPatches(
      List<int> left, List<int> right) {
    final first = _estimate(left, strength: .60, knownReference: false);
    final second = _estimate(right, strength: .60, knownReference: false);
    if (first == null || second == null) return identity;
    const tolerance = .022;
    if ((first.red - second.red).abs() > tolerance ||
        (first.green - second.green).abs() > tolerance ||
        (first.blue - second.blue).abs() > tolerance) {
      return identity;
    }
    if (identical(first, identity) && identical(second, identity)) return identity;
    return CampusPhotoWhiteBalance._(
      (first.red + second.red) / 2,
      (first.green + second.green) / 2,
      (first.blue + second.blue) / 2,
    );
  }

  static CampusPhotoWhiteBalance? _estimate(
    List<int> rgba, {
    required double strength,
    required bool knownReference,
  }) {
    final samples = <(double, double, double)>[];
    for (var i = 0; i + 3 < rgba.length; i += 4) {
      final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
      if (rgba[i + 3] < 245) continue;
      final lo = math.min(r, math.min(g, b));
      final hi = math.max(r, math.max(g, b));
      if (lo < (knownReference ? 85 : 120) || hi > 252) continue;
      if ((hi - lo) / hi > (knownReference ? .23 : .14)) continue;
      final y = .2126 * r + .7152 * g + .0722 * b;
      samples.add((r / y, g / y, b / y));
    }
    final support = knownReference ? .60 : .65;
    if (samples.length < math.max(24, rgba.length ~/ 4 * support)) {
      return null;
    }
    (double, double) centreAndSpread(
        double Function((double, double, double)) channel) {
      final values = samples.map(channel).toList()..sort();
      final size = values.length;
      return (values[size ~/ 2], values[size * 3 ~/ 4] - values[size ~/ 4]);
    }

    final (r, rSpread) = centreAndSpread((p) => p.$1);
    final (g, gSpread) = centreAndSpread((p) => p.$2);
    final (b, bSpread) = centreAndSpread((p) => p.$3);
    if (math.max(rSpread, math.max(gSpread, bSpread)) > .045) return null;
    if (math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)) < .015) {
      return identity;
    }
    final limit = knownReference ? .16 : .085;
    double gain(double channel) =>
        1 + ((1 / channel - 1) * strength.clamp(0, 1)).clamp(-limit, limit);
    return CampusPhotoWhiteBalance._(gain(r), gain(g), gain(b));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CampusPhotoWhiteBalance &&
          other.red == red &&
          other.green == green &&
          other.blue == blue;

  @override
  int get hashCode => Object.hash(red, green, blue);
}
