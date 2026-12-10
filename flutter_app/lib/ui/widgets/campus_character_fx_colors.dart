import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';

/// Shared multi-preset character FX styles.
enum CampusFxPreset {
  treeRings,
  fireworkBurst,
  confettiPetals,
  bubblePop,
  ribbonArcs,
  heartsFloat,
  musicNotes,
  mixedFestival,
}

/// Shared failure/miss mood FX presets.
enum CampusFailFxPreset {
  whiteOutlinedSpirals,
  gloomZigzags,
  sweatdrops,
}

const _fxPaletteTable = <List<Color>>[
  // 0: orchid-pink, 1: terracotta-coral, 2: clear-azure,
  // 3: emerald-mint, 4: periwinkle-indigo, 5: amber-gold (default)
  [Color(0xffe06db8), Color(0xff9b72e8), Color(0xffff9b7a), Color(0xffffd166)],
  [Color(0xffd97062), Color(0xfff2a65a), Color(0xffe37da3), Color(0xffffd685)],
  [Color(0xff429dff), Color(0xff2ec4b6), Color(0xff8474ff), Color(0xff9ce5ff)],
  [Color(0xff38c985), Color(0xff36b9d8), Color(0xffa7d948), Color(0xffffc857)],
  [Color(0xff6f68ff), Color(0xff3da9fc), Color(0xffc96dd8), Color(0xffa6b1ff)],
  [Color(0xffffa62b), Color(0xffff755c), Color(0xfff4d35e), Color(0xffffb870)],
];

int _fxPaletteIndexForLook(CampusPortraitLook look) => switch (look) {
      CampusPortraitLook.f20 ||
      CampusPortraitLook.f03 ||
      CampusPortraitLook.f11 =>
        0,
      CampusPortraitLook.f01 ||
      CampusPortraitLook.f04 ||
      CampusPortraitLook.f05 =>
        1,
      CampusPortraitLook.f06 ||
      CampusPortraitLook.m01 ||
      CampusPortraitLook.m05 ||
      CampusPortraitLook.m06 ||
      CampusPortraitLook.m15 =>
        2,
      CampusPortraitLook.f07 ||
      CampusPortraitLook.m09 ||
      CampusPortraitLook.m16 =>
        3,
      CampusPortraitLook.m03 ||
      CampusPortraitLook.m07Black ||
      CampusPortraitLook.f09Black =>
        4,
      CampusPortraitLook.m14 ||
      CampusPortraitLook.m04 ||
      CampusPortraitLook.m07White ||
      CampusPortraitLook.f09White =>
        5,
    };

/// Harmonized analogous-hue flat 2D anime FX palette per character look.
List<Color> campusCharacterFxTriad(CampusPortraitLook look) =>
    _fxPaletteTable[_fxPaletteIndexForLook(look)];

/// Appearance-aware 4-color triad: uses the auto-extracted editorial palette
/// when a custom portrait is active, otherwise falls back to the built-in look.
List<Color> campusAppearanceFxTriad(CampusAppearance appearance) {
  final custom = appearance.customPortrait;
  if (custom != null && custom.paletteColors.length >= 3) {
    final primary = Color(custom.paletteColors[0]);
    final secondary = Color(custom.paletteColors[1]);
    final highlight = Color(custom.paletteColors[2]);
    final tertiary = custom.paletteColors.length >= 4
        ? Color(custom.paletteColors[3])
        : Color.lerp(primary, highlight, 0.45)!;
    return [primary, secondary, tertiary, highlight];
  }
  return campusCharacterFxTriad(appearance.look);
}

/// Primary hue shade for legacy callers.
HSLColor campusCharacterFxShade(CampusPortraitLook look) =>
    HSLColor.fromColor(campusCharacterFxTriad(look).first);

const _fxToneShifts = <(double, double)>[(0.0, 0.0), (-24.0, -0.04), (26.0, 0.09), (14.0, 0.04)];

/// Analogous neighboring-hue tone with crisp visibility for layered anime bursts.
Color campusFxTone(HSLColor base, int index, {double opacity = 1}) {
  final (hueShift, lightShift) = _fxToneShifts[index % 4];
  return base
      .withHue((base.hue + hueShift) % 360)
      .withLightness((base.lightness + lightShift).clamp(0.36, 0.86))
      .toColor()
      .withValues(alpha: (opacity * 0.94).clamp(0.0, 1.0));
}
