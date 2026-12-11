import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../campus_audio.dart';
import '../language.dart';
import 'campus_color_wheel_picker.dart';
import 'campus_glasses_shape_picker.dart';
import 'campus_sprite_hair_picker.dart';

/// Shared 4-tab sprite customization widgets reused across both
/// [CampusPlayerSpriteEditorPage] and [CampusContactStudioPage].

class CampusSpriteColorsTab extends StatelessWidget {
  const CampusSpriteColorsTab({
    super.key,
    required this.colorForRegion,
    required this.onColorChanged,
    this.onColorReset,
    this.themePaletteColors,
    this.onThemeColorChanged,
    this.onThemeColorReset,
    this.enabled = true,
  });

  final int Function(CampusSpriteColorRegion region) colorForRegion;
  final void Function(CampusSpriteColorRegion region, int hex) onColorChanged;
  final void Function(CampusSpriteColorRegion region)? onColorReset;
  final List<int>? themePaletteColors;
  final void Function(int index, int hex)? onThemeColorChanged;
  final VoidCallback? onThemeColorReset;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = themePaletteColors;
    final onTheme = onThemeColorChanged;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        CampusSpriteRegionColorEditor(
          colorForRegion: colorForRegion,
          onColorChanged: onColorChanged,
          onColorReset: onColorReset,
          enabled: enabled,
        ),
        if (palette != null && palette.length >= 3 && onTheme != null) ...[
          const SizedBox(height: 12),
          CampusCollapsibleSection(
            title: context.choose('Theme Palette', '主题主辅色'),
            initiallyExpanded: true,
            child: CampusThemePaletteColorEditor(
              paletteColors: palette,
              onColorChanged: onTheme,
              onReset: onThemeColorReset,
              swatchesInitiallyExpanded: true,
              wheelInitiallyExpanded: false,
              enabled: enabled,
            ),
          ),
        ],
      ],
    );
  }
}

class CampusSpriteHairTab extends StatelessWidget {
  const CampusSpriteHairTab({
    super.key,
    required this.hairStyle,
    required this.isWoman,
    required this.hairColorHex,
    required this.hairPreviewBuilder,
    required this.onHairStyleChanged,
    required this.onHairColorChanged,
    this.onHairColorReset,
    this.enabled = true,
  });

  final String? hairStyle;
  final bool isWoman;
  final int hairColorHex;
  final Widget Function(String hairId) hairPreviewBuilder;
  final ValueChanged<String>? onHairStyleChanged;
  final ValueChanged<int>? onHairColorChanged;
  final VoidCallback? onHairColorReset;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hairColor = Color(hairColorHex);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        CampusCollapsibleSection(
          title: context.choose('Hair Style', '发型'),
          child: CampusSpriteHairPicker(
            style: hairStyle,
            isWoman: isWoman,
            previewBuilder: hairPreviewBuilder,
            onChanged: enabled ? onHairStyleChanged : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Hair Swatches', '发色板'),
          initiallyExpanded: false,
          trailing: CampusColorDot(color: hairColor),
          child: CampusCircularColorSwatches(
            colors: campusSpriteHairColorHexes,
            selectedHex: hairColorHex,
            onSelected: enabled ? onHairColorChanged : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Hair Color Wheel', '发色调色盘'),
          initiallyExpanded: false,
          trailing: CampusColorDot(color: hairColor),
          child: CampusPsColorWheel(
            color: hairColor,
            onChanged: !enabled || onHairColorChanged == null
                ? null
                : (c) => onHairColorChanged!(c.toARGB32()),
            onReset: enabled ? onHairColorReset : null,
          ),
        ),
      ],
    );
  }
}

class CampusSpriteOutfitTab extends StatelessWidget {
  const CampusSpriteOutfitTab({
    super.key,
    required this.clothes,
    required this.clothesPreviewBuilder,
    required this.onClothesChanged,
    required this.colorForRegion,
    required this.onColorChanged,
    this.onColorReset,
    this.enabled = true,
  });

  final String? clothes;
  final Widget Function(String clothesId) clothesPreviewBuilder;
  final ValueChanged<String>? onClothesChanged;
  final int Function(CampusSpriteColorRegion region) colorForRegion;
  final void Function(CampusSpriteColorRegion region, int hex) onColorChanged;
  final void Function(CampusSpriteColorRegion region)? onColorReset;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        CampusCollapsibleSection(
          title: context.choose('Outfit Style', '服装款式'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (id, en, zh) in campusSpriteClothesOptions)
                CampusSpriteOptionTile(
                  label: isZh ? zh : en,
                  selected: clothes == id,
                  width: 72,
                  previewHeight: 56,
                  onTap: !enabled || onClothesChanged == null
                      ? null
                      : () {
                          CampusAudio.playSoftTap();
                          onClothesChanged!(id);
                        },
                  child: clothesPreviewBuilder(id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CampusSpriteRegionColorEditor(
          regions: const [
            CampusSpriteColorRegion.shirt,
            CampusSpriteColorRegion.collar,
          ],
          colorForRegion: colorForRegion,
          onColorChanged: onColorChanged,
          onColorReset: onColorReset,
          swatchesInitiallyExpanded: true,
          wheelInitiallyExpanded: false,
          enabled: enabled,
        ),
      ],
    );
  }
}

class CampusSpriteGearTab extends StatelessWidget {
  const CampusSpriteGearTab({
    super.key,
    required this.bag,
    required this.bagColorHex,
    required this.glassesShape,
    required this.facialHair,
    required this.bagPreviewBuilder,
    required this.glassesPreviewBuilder,
    required this.facialHairPreviewBuilder,
    required this.onBagChanged,
    required this.onBagColorChanged,
    this.onBagColorReset,
    required this.onGlassesChanged,
    required this.onFacialHairChanged,
    this.extraFooter,
    this.enabled = true,
  });

  final String? bag;
  final int bagColorHex;
  final CampusGlassesShape? glassesShape;
  final CampusFacialHair? facialHair;
  final Widget Function(String bagId) bagPreviewBuilder;
  final Widget Function(CampusGlassesShape? shape) glassesPreviewBuilder;
  final Widget Function(CampusFacialHair choice) facialHairPreviewBuilder;
  final ValueChanged<String>? onBagChanged;
  final ValueChanged<int>? onBagColorChanged;
  final VoidCallback? onBagColorReset;
  final ValueChanged<CampusGlassesShape?>? onGlassesChanged;
  final ValueChanged<CampusFacialHair>? onFacialHairChanged;
  final Widget? extraFooter;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final bagColor = Color(bagColorHex);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        CampusCollapsibleSection(
          title: context.choose('Bag', '书包'),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (id, en, zh) in campusSpriteBagOptions)
                CampusSpriteOptionTile(
                  label: isZh ? zh : en,
                  selected: bag == id,
                  width: 72,
                  previewHeight: 56,
                  onTap: !enabled || onBagChanged == null
                      ? null
                      : () {
                          CampusAudio.playSoftTap();
                          onBagChanged!(id);
                        },
                  child: bagPreviewBuilder(id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Bag Swatches', '书包色板'),
          initiallyExpanded: false,
          trailing: CampusColorDot(color: bagColor),
          child: CampusCircularColorSwatches(
            colors: campusSpriteBagColorHexes,
            selectedHex: bagColorHex,
            onSelected: enabled ? onBagColorChanged : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Bag Color Wheel', '书包调色盘'),
          initiallyExpanded: false,
          trailing: CampusColorDot(color: bagColor),
          child: CampusPsColorWheel(
            color: bagColor,
            onChanged: !enabled || onBagColorChanged == null
                ? null
                : (c) => onBagColorChanged!(c.toARGB32()),
            onReset: enabled ? onBagColorReset : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Glasses', '眼镜'),
          child: CampusGlassesShapePicker(
            shape: glassesShape,
            previewBuilder: glassesPreviewBuilder,
            onChanged: enabled ? onGlassesChanged : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Facial Hair', '胡须'),
          child: CampusFacialHairPicker(
            style: facialHair,
            previewBuilder: facialHairPreviewBuilder,
            onChanged: enabled ? onFacialHairChanged : null,
          ),
        ),
        if (extraFooter != null) ...[
          const SizedBox(height: 10),
          extraFooter!,
        ],
      ],
    );
  }
}
