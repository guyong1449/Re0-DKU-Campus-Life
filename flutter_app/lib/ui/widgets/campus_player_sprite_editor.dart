import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/models/campus_actor_profile.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_custom_portrait_cropper.dart';
import 'campus_event_scene.dart'
    show CampusPlayerSpritePreview, CampusSpriteExpression;
import 'campus_glasses_shape_picker.dart';
import 'campus_sprite_hair_picker.dart';

const campusSpriteHairColors = <(int, String, String)>[
  (0xff393438, 'Ink Black', '乌黑'),
  (0xff5a4636, 'Dark Brown', '深栗'),
  (0xff765343, 'Chestnut', '暖棕'),
  (0xff965445, 'Auburn', '栗红'),
  (0xff483953, 'Plum Ash', '深紫灰'),
  (0xff646675, 'Slate Ash', '冷灰'),
  (0xffa07a5a, 'Honey Tan', '焦糖棕'),
  (0xffefc161, 'Blonde', '浅亚麻'),
  (0xffed9fa7, 'Dusty Pink', '雾粉'),
  (0xff414856, 'Midnight', '墨蓝灰'),
];

const campusSpriteSkinColors = <(int, String, String)>[
  (0xfffff2e4, 'Porcelain', '瓷白'),
  (0xfff8e1cc, 'Ivory', '浅杏'),
  (0xfff4d4b8, 'Warm Fair', '暖肤'),
  (0xffe9c2a2, 'Natural', '自然'),
  (0xffd7a882, 'Honey', '麦色'),
  (0xffbc8a66, 'Warm Tan', '暖棕'),
];

const campusSpriteIrisColors = <(int, String, String)>[
  (0xff4a3c38, 'Espresso', '深棕'),
  (0xff8f6239, 'Amber', '琥珀'),
  (0xff3b6b58, 'Pine', '松绿'),
  (0xff4a6f91, 'Slate Blue', '雾蓝'),
  (0xff525a66, 'Charcoal', '炭灰'),
  (0xff6c4b75, 'Plum', '莓紫'),
  (0xff9a4852, 'Berry', '绯红'),
  (0xff2d2f36, 'Ink', '墨黑'),
];

const campusSpriteCollarColors = <(int, String, String)>[
  (0xfff3ede0, 'Cream', '奶白'),
  (0xffe9e2d0, 'Oat', '燕麦'),
  (0xffcbd6e2, 'Mist Blue', '浅灰蓝'),
  (0xfff2e3ce, 'Apricot', '浅杏'),
  (0xffcfe0d6, 'Sage Tint', '浅松绿'),
  (0xfff0d9dc, 'Blush', '浅雾粉'),
  (0xff454b52, 'Charcoal', '炭灰'),
  (0xff263b54, 'Navy', '藏青'),
];

const campusSpriteClothesOptions = <(String, String, String)>[
  ('casualShirt', 'Shirt', '休闲衬衫'),
  ('knit', 'Knit', '针织毛衣'),
  ('cardigan', 'Cardigan', '开衫外套'),
  ('hoodie', 'Hoodie', '连帽卫衣'),
  ('parka', 'Parka', '冲锋外套'),
  ('blazer', 'Blazer', '学院西装'),
  ('standCollar', 'Stand-Collar Jacket', '立领外套'),
  ('tailoredSuit', 'Tailored Suit', '正装西服'),
  ('dress', 'Dress', '连衣裙'),
  ('hoodieDress', 'Hoodie Dress', '卫衣裙'),
  ('sailor', 'Sailor', '学院水手领'),
  ('scarf', 'Scarf Knit', '围巾毛衣'),
];

const campusSpriteOutfitColors = <(int, int, String, String)>[
  (0xff2f5d4a, 0xffe9e2d0, 'Pine', '松林绿'),
  (0xff4f6d5a, 0xffede7d8, 'Sage', '鼠尾草绿'),
  (0xff3e6385, 0xffe8ecef, 'Denim', '牛仔蓝'),
  (0xff56738c, 0xffefece4, 'Slate Blue', '雾霾蓝'),
  (0xff243b55, 0xfff1ece1, 'Deep Navy', '藏青'),
  (0xff2e4765, 0xffcbd6e2, 'Oxford', '牛津蓝'),
  (0xff7a2e3a, 0xffefe7db, 'Burgundy', '酒红'),
  (0xff8c3b3b, 0xffece2d2, 'Crimson', '砖红'),
  (0xff9e7452, 0xfff2ece0, 'Camel', '驼色'),
  (0xffcfc5b4, 0xff5c493c, 'Oatmeal', '燕麦米'),
  (0xff454b52, 0xffe6e8ea, 'Charcoal', '炭灰'),
  (0xff2c5b63, 0xffede8dc, 'Teal', '孔雀青'),
  (0xff26436e, 0xfff3ede0, 'Duke Navy', '杜克蓝'),
  (0xff9a6e42, 0xfff4efe4, 'Ochre', '焦糖棕'),
  (0xff614a60, 0xffeee7dc, 'Plum', '梅子紫'),
];

const campusSpriteBagOptions = <(String, String, String)>[
  ('none', 'No Bag', '无包'),
  ('backpack', 'Backpack', '双肩包'),
  ('tote', 'Tote', '帆布托特'),
  ('sling', 'Sling', '斜挎包'),
  ('satchel', 'Satchel', '邮差包'),
];

/// Compact 3-way chibi sprite selector strip:
/// - Default chibi (follows built-in look)
/// - From portrait (uses portrait-generated chibi, or triggers portrait import)
/// - Custom adjust (opens interactive chibi studio editor)
class CampusPlayerSpriteModeBar extends StatelessWidget {
  const CampusPlayerSpriteModeBar({
    super.key,
    required this.appearance,
    required this.onChanged,
    this.compact = false,
    this.iconsOnly = false,
  });

  final CampusAppearance appearance;
  final ValueChanged<CampusAppearance> onChanged;
  final bool compact;
  final bool iconsOnly;

  Future<void> _selectFromPortrait(BuildContext context) async {
    CampusAudio.playSoftTap();
    final custom = appearance.customPortrait;
    if (custom != null && custom.isValid) {
      if (custom.generatedSprite != null && !custom.generatedSprite!.isEmpty) {
        onChanged(
          appearance.withSpriteConfig(
            spriteMode: CampusPlayerSpriteMode.fromPortrait,
          ),
        );
        return;
      }
      final fallbackPath = custom.sourcePath.isNotEmpty &&
              File(custom.sourcePath).existsSync()
          ? custom.sourcePath
          : custom.bustPath;
      if (fallbackPath.isNotEmpty && File(fallbackPath).existsSync()) {
        try {
          final generated =
              await CampusCustomPortraitService.generateSpriteFromImageFile(
            fallbackPath,
            targetIsWoman: appearance.look.isWoman,
          );
          if (!context.mounted) return;
          onChanged(
            appearance.withCustomPortrait(
              custom.copyWith(
                generatedSprite: generated,
                preferDefaultSprite: false,
              ),
              autoApplyGeneratedSprite: true,
            ),
          );
          return;
        } catch (_) {}
      }
    }
    // No custom portrait yet: launch importer and auto-generate chibi from it.
    if (!context.mounted) return;
    final imported = await showCampusCustomPortraitImporter(
      context,
      targetIsWoman: appearance.look.isWoman,
    );
    if (!context.mounted) return;
    if (imported != null) {
      onChanged(
        appearance.withCustomPortrait(
          imported.copyWith(preferDefaultSprite: false),
          autoApplyGeneratedSprite: true,
        ),
      );
    }
  }

  Future<void> _openAdjustEditor(BuildContext context) async {
    CampusAudio.playSoftTap();
    final updated = await showCampusPlayerSpriteEditor(context, appearance);
    if (!context.mounted) return;
    if (updated != null) {
      onChanged(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = appearance.spriteMode;
    void selectDefault() {
      CampusAudio.playSoftTap();
      onChanged(appearance.withSpriteConfig(
        spriteMode: CampusPlayerSpriteMode.defaultLook,
        clearCustomSprite: true,
      ));
    }
    if (iconsOnly) {
      final tools = <(String, String, IconData, CampusPlayerSpriteMode, VoidCallback)>[
        ('default', context.choose('Built-in chibi', '内置小人'), Icons.directions_walk_rounded, CampusPlayerSpriteMode.defaultLook, selectDefault),
        ('portrait', context.choose('Chibi from portrait', '按立绘生成小人'), Icons.face_retouching_natural, CampusPlayerSpriteMode.fromPortrait, () => _selectFromPortrait(context)),
        ('custom', context.choose('Edit chibi', '调整小人'), Icons.tune_rounded, CampusPlayerSpriteMode.custom, () => _openAdjustEditor(context)),
      ];
      return Wrap(
        key: const ValueKey('player-sprite-mode-bar'),
        spacing: 8,
        children: [
          for (final (id, label, icon, option, press) in tools)
            IconButton(
              key: ValueKey('sprite-mode-$id'),
              tooltip: label,
              icon: Icon(icon, size: 19),
              isSelected: mode == option,
              style: campusPaperToolStyle(selected: mode == option),
              onPressed: press,
            ),
        ],
      );
    }
    final hasCustom = appearance.hasCustomPortrait;
    final accent = hasCustom && appearance.customPortrait!.paletteColors.isNotEmpty
        ? Color(appearance.customPortrait!.paletteColors.first)
        : seafoam;

    return Container(
      key: const ValueKey('player-sprite-mode-bar'),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: surfacePanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: surfaceCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderDefault),
            ),
            alignment: Alignment.center,
            child: CampusPlayerSpritePreview(
              appearance: appearance,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            context.choose('Look:', '默认外观：'),
            style: const TextStyle(
              color: softInk,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: surfaceCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SpriteModePill(
                      key: const ValueKey('sprite-mode-default'),
                      label: context.choose('Chibi', '小人'),
                      selected: mode == CampusPlayerSpriteMode.defaultLook,
                      accent: accent,
                      onTap: selectDefault,
                    ),
                  ),
                  Expanded(
                    child: _SpriteModePill(
                      key: const ValueKey('sprite-mode-portrait'),
                      label: context.choose('Portrait', '立绘'),
                      selected: mode == CampusPlayerSpriteMode.fromPortrait,
                      accent: accent,
                      onTap: () => _selectFromPortrait(context),
                    ),
                  ),
                  Expanded(
                    child: _SpriteModePill(
                      key: const ValueKey('sprite-mode-custom'),
                      label: context.choose('Edit', '调整'),
                      selected: mode == CampusPlayerSpriteMode.custom,
                      accent: accent,
                      onTap: () => _openAdjustEditor(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpriteModePill extends StatelessWidget {
  const _SpriteModePill({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? Color.lerp(surfaceCard, accent, 0.18)!
        : Colors.transparent;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: selected
                ? Border.all(color: accent.withValues(alpha: 0.50), width: 1.0)
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? Color.lerp(accent, gameInk, 0.28) : softInk,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the full-screen player chibi sprite editor.
Future<CampusAppearance?> showCampusPlayerSpriteEditor(
  BuildContext context,
  CampusAppearance initial,
) =>
    Navigator.of(context).push<CampusAppearance>(
      MaterialPageRoute<CampusAppearance>(
        fullscreenDialog: true,
        builder: (_) => CampusPlayerSpriteEditorPage(initial: initial),
      ),
    );

class CampusPlayerSpriteEditorPage extends StatefulWidget {
  const CampusPlayerSpriteEditorPage({
    super.key,
    required this.initial,
  });

  final CampusAppearance initial;

  @override
  State<CampusPlayerSpriteEditorPage> createState() =>
      _CampusPlayerSpriteEditorPageState();
}

class _CampusPlayerSpriteEditorPageState
    extends State<CampusPlayerSpriteEditorPage> {
  late CampusSpriteCustomization _sprite =
      widget.initial.customSprite ??
          widget.initial.customPortrait?.generatedSprite ??
          const CampusSpriteCustomization();
  String _category = 'regionColor';
  String _colorRegion = 'hair';
  bool _photoMode = false;
  bool _extracting = false;
  bool _showFineTune = false;
  int _previewPoseIndex = 0;

  static const _previewPoses =
      <(CampusSpriteExpression, double, String, String)>[
    (CampusSpriteExpression.smile, 0.0, 'Smile', '微笑'),
    (CampusSpriteExpression.grin, 0.0, 'Happy', '开心'),
    (CampusSpriteExpression.blink, 0.0, 'Blink', '眨眼'),
    (CampusSpriteExpression.smile, 0.85, 'Walk', '走路'),
  ];

  CampusAppearance get _previewAppearance => widget.initial.withSpriteConfig(
        spriteMode: CampusPlayerSpriteMode.custom,
        customSprite: _sprite,
      );

  int _regionFallbackHex(String region) {
    final generated = widget.initial.customPortrait?.generatedSprite;
    final palette = campusPortraitPaletteHex(widget.initial.look);
    switch (region) {
      case 'hair':
        return generated?.hairColorHex ?? palette.hair;
      case 'skin':
        return generated?.skinColorHex ?? palette.skin;
      case 'iris':
        return generated?.irisColorHex ?? palette.iris;
      case 'shirt':
        return generated?.shirtColorHex ?? palette.shirt;
      case 'collar':
        return generated?.collarColorHex ?? palette.collar;
      default:
        return palette.hair;
    }
  }

  int _regionColorHex(String region) {
    switch (region) {
      case 'hair':
        return _sprite.hairColorHex ?? _regionFallbackHex('hair');
      case 'skin':
        return _sprite.skinColorHex ?? _regionFallbackHex('skin');
      case 'iris':
        return _sprite.irisColorHex ?? _regionFallbackHex('iris');
      case 'shirt':
        return _sprite.shirtColorHex ?? _regionFallbackHex('shirt');
      case 'collar':
        return _sprite.collarColorHex ?? _regionFallbackHex('collar');
      default:
        return 0xff393438;
    }
  }

  void _setRegionColor(String region, int hex) {
    setState(() {
      switch (region) {
        case 'hair':
          _sprite = _sprite.copyWith(hairColorHex: hex);
        case 'skin':
          _sprite = _sprite.copyWith(skinColorHex: hex);
        case 'iris':
          _sprite = _sprite.copyWith(irisColorHex: hex);
        case 'shirt':
          _sprite = _sprite.copyWith(shirtColorHex: hex);
        case 'collar':
          _sprite = _sprite.copyWith(collarColorHex: hex);
      }
    });
  }

  String _formatHex(int argb) =>
      '#${(argb & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  Future<void> _generateFromCurrentOrPickedPortrait() async {
    if (_extracting) return;
    CampusAudio.playSoftTap();
    setState(() => _extracting = true);
    try {
      String? imagePath;
      final custom = widget.initial.customPortrait;
      if (custom != null &&
          custom.sourcePath.isNotEmpty &&
          File(custom.sourcePath).existsSync()) {
        imagePath = custom.sourcePath;
      } else {
        imagePath = await CampusCustomPortraitService.pickImageFile();
      }
      if (imagePath == null || imagePath.isEmpty || !mounted) {
        if (mounted) setState(() => _extracting = false);
        return;
      }
      final generated =
          await CampusCustomPortraitService.generateSpriteFromImageFile(
        imagePath,
        photoMode: _photoMode,
        targetIsWoman: widget.initial.look.isWoman,
      );
      if (!mounted) return;
      setState(() {
        _sprite = generated;
        _extracting = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _extracting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Could not generate chibi from portrait: $error',
              '从立绘生成小人失败：$error',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _extractColorsOnlyFromPortrait() async {
    if (_extracting) return;
    CampusAudio.playSoftTap();
    setState(() => _extracting = true);
    try {
      String? imagePath;
      final custom = widget.initial.customPortrait;
      if (custom != null &&
          custom.sourcePath.isNotEmpty &&
          File(custom.sourcePath).existsSync()) {
        imagePath = custom.sourcePath;
      } else if (custom != null &&
          custom.bustPath.isNotEmpty &&
          File(custom.bustPath).existsSync()) {
        imagePath = custom.bustPath;
      } else {
        imagePath = await CampusCustomPortraitService.pickImageFile();
      }
      if (imagePath == null || imagePath.isEmpty || !mounted) {
        if (mounted) setState(() => _extracting = false);
        return;
      }
      final generated =
          await CampusCustomPortraitService.generateSpriteFromImageFile(
        imagePath,
        photoMode: _photoMode,
        targetIsWoman: widget.initial.look.isWoman,
      );
      if (!mounted) return;
      setState(() {
        _sprite = _sprite.copyWith(
          hairColorHex: generated.hairColorHex,
          skinColorHex: generated.skinColorHex,
          irisColorHex: generated.irisColorHex,
          shirtColorHex: generated.shirtColorHex,
          collarColorHex: generated.collarColorHex,
        );
        _extracting = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _extracting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Could not extract colors from portrait: $error',
              '从立绘提取配色失败：$error',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _pickNewPortraitForChibi() async {
    if (_extracting) return;
    CampusAudio.playSoftTap();
    setState(() => _extracting = true);
    try {
      final imagePath = await CampusCustomPortraitService.pickImageFile();
      if (imagePath == null || imagePath.isEmpty || !mounted) {
        if (mounted) setState(() => _extracting = false);
        return;
      }
      final generated =
          await CampusCustomPortraitService.generateSpriteFromImageFile(
        imagePath,
        photoMode: _photoMode,
        targetIsWoman: widget.initial.look.isWoman,
      );
      if (!mounted) return;
      setState(() {
        _sprite = generated;
        _extracting = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _extracting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Could not generate chibi from image: $error',
              '从图片生成小人失败：$error',
            ),
          ),
        ),
      );
    }
  }

  Widget _colorChip({
    required Color swatch,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      ChoiceChip(
        avatar: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: swatch,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black.withValues(alpha: .22),
              width: 1,
            ),
          ),
        ),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      );

  Widget _buildRegionColorTuner(BuildContext context, bool isZh) {
    final regions = <(String, String, String)>[
      ('hair', 'Hair', '发色'),
      ('skin', 'Skin', '肤色'),
      ('iris', 'Eyes', '瞳色'),
      ('shirt', 'Top', '上衣'),
      ('collar', 'Collar', '领口'),
    ];
    final currentHex = _regionColorHex(_colorRegion);
    final currentColor = Color(currentHex);
    final hsl = HSLColor.fromColor(currentColor);

    final presets = switch (_colorRegion) {
      'hair' => campusSpriteHairColors,
      'skin' => campusSpriteSkinColors,
      'iris' => campusSpriteIrisColors,
      'collar' => campusSpriteCollarColors,
      _ => [
          for (final (shirtHex, _, en, zh) in campusSpriteOutfitColors)
            (shirtHex, en, zh),
        ],
    };

    Widget sliderRow({
      required String label,
      required double value,
      required double min,
      required double max,
      required String readout,
      required ValueChanged<double> onChanged,
    }) =>
        Row(
          children: [
            SizedBox(
              width: 38,
              child: Text(
                label,
                style: const TextStyle(
                  color: softInk,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: seafoam,
                  thumbColor: seafoam,
                  inactiveTrackColor: borderDefault,
                  trackHeight: 2.5,
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 14),
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ),
            ),
            SizedBox(
              width: 38,
              child: Text(
                readout,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: gameInk,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 5-region segmented selector bar (equal width, zero squeeze)
        Container(
          key: const ValueKey('sprite-region-color-tabs'),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderSubtle),
          ),
          child: Row(
            children: [
              for (final (id, en, zh) in regions)
                Expanded(
                  child: Material(
                    color: _colorRegion == id
                        ? Color.lerp(surfaceCard, seafoam, 0.16)!
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    child: InkWell(
                      key: ValueKey('sprite-region-$id'),
                      borderRadius: BorderRadius.circular(7),
                      onTap: () {
                        CampusAudio.playSoftTap();
                        setState(() => _colorRegion = id);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          border: _colorRegion == id
                              ? Border.all(
                                  color: seafoam.withValues(alpha: 0.48),
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Color(_regionColorHex(id)),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: gameInk.withValues(alpha: 0.25),
                                  width: 0.7,
                                ),
                              ),
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                isZh ? zh : en,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _colorRegion == id
                                      ? Color.lerp(seafoam, gameInk, 0.25)
                                      : softInk,
                                  fontSize: 11,
                                  fontWeight: _colorRegion == id
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        
        const SizedBox(height: 10),
        // Fine HSL sliders for the active region (collapsible)
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          decoration: BoxDecoration(
            color: surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderSubtle),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: currentColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: gameInk.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      CampusAudio.playSoftTap();
                      setState(() => _showFineTune = !_showFineTune);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.choose('Fine-tune', '色相微调'),
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatHex(currentHex),
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            _showFineTune
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 16,
                            color: softInk,
                          ),
                        ],
                      ),
                    ),
                  // stray paren removed below
                  ),
                  const Spacer(),
                  TextButton(
                    key: const ValueKey('sprite-region-reset-btn'),
                    style: TextButton.styleFrom(
                      foregroundColor: softInk,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 26),
                    ),
                    onPressed: () {
                      CampusAudio.playSoftTap();
                      _setRegionColor(
                        _colorRegion,
                        _regionFallbackHex(_colorRegion),
                      );
                    },
                    child: Text(
                      context.choose('Reset', '还原此区'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
              if (_showFineTune) ...[
sliderRow(
                label: context.choose('Hue', '色相'),
                value: hsl.hue,
                min: 0,
                max: 360,
                readout: '${hsl.hue.round()}°',
                onChanged: (v) {
                  final next = hsl.withHue(v).toColor().toARGB32();
                  _setRegionColor(_colorRegion, next);
                },
              ),
              ],
              sliderRow(
                label: context.choose('Sat', '饱和'),
                value: hsl.saturation,
                min: 0,
                max: 1,
                readout: '${(hsl.saturation * 100).round()}%',
                onChanged: (v) {
                  final next = hsl.withSaturation(v).toColor().toARGB32();
                  _setRegionColor(_colorRegion, next);
                },
              ),
              sliderRow(
                label: context.choose('Light', '明度'),
                value: hsl.lightness,
                min: 0.08,
                max: 0.96,
                readout: '${(hsl.lightness * 100).round()}%',
                onChanged: (v) {
                  final next = hsl.withLightness(v).toColor().toARGB32();
                  _setRegionColor(_colorRegion, next);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Quick preset swatches for the selected region
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (hex, en, zh) in presets)
              _colorChip(
                swatch: Color(hex),
                label: isZh ? zh : en,
                selected: currentHex == hex,
                onTap: () {
                  CampusAudio.playSoftTap();
                  _setRegionColor(_colorRegion, hex);
                },
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final hasCurrentPortrait = widget.initial.hasCustomPortrait;
    final previewPose = _previewPoses[_previewPoseIndex];
    final categories = <(String, IconData, String, String)>[
      ('regionColor', Icons.tune_rounded, 'Colors', '区域调色'),
      ('hair', Icons.content_cut_rounded, 'Hair', '发型'),
      ('clothes', Icons.checkroom_rounded, 'Outfit', '衣服'),
      ('accessory', Icons.backpack_outlined, 'Accessories', '配饰'),
    ];

    return Scaffold(
      key: const ValueKey('player-sprite-editor-page'),
      backgroundColor: pageInk,
      appBar: AppBar(
        backgroundColor: pageInk,
        surfaceTintColor: Colors.transparent,
        title: Text(
          context.choose('Customize Chibi Sprite', '调整小人外观'),
          style: campusHeading.copyWith(fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          // pinned top preview + scrollable details below
          children: [
            // Live preview + portrait/photo-to-chibi shortcuts
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child:
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: panelInk,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardLine),
              ),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: surfaceCard,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: const ValueKey('sprite-preview-tap'),
                          onTap: () {
                            CampusAudio.playSoftTap();
                            setState(() {
                              _previewPoseIndex =
                                  (_previewPoseIndex + 1) % _previewPoses.length;
                            });
                          },
                          child: Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderDefault),
                            ),
                            alignment: Alignment.center,
                            child: CampusPlayerSpritePreview(
                              appearance: _previewAppearance,
                              spriteOverride: _sprite,
                              size: 94,
                              expression: previewPose.$1,
                              walkPhase: previewPose.$2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.choose(
                          'Tap · ${previewPose.$3}',
                          '点击小人换表情 · ${previewPose.$4}',
                        ),
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.choose(
                                  'Chibi Preview',
                                  '小人实时预览',
                                ),
                                style: const TextStyle(
                                  color: gameInk,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: surfaceCard,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: borderSubtle),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _SpriteModePill(
                                    label: context.choose('Art', '立绘'),
                                    selected: !_photoMode,
                                    accent: seafoam,
                                    onTap: () {
                                      CampusAudio.playSoftTap();
                                      setState(() => _photoMode = false);
                                    },
                                  ),
                                  _SpriteModePill(
                                    label: context.choose('Photo', '真人'),
                                    selected: _photoMode,
                                    accent: seafoam,
                                    onTap: () {
                                      CampusAudio.playSoftTap();
                                      setState(() => _photoMode = true);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.choose(
                            'Generate from art or photo, then fine-tune each color region.',
                            '支持立绘或真人照生成小人，再分区微调配色。',
                          ),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (hasCurrentPortrait)
                              OutlinedButton.icon(
                                key: const ValueKey('sprite-gen-current-portrait'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: seafoam,
                                  side: BorderSide(
                                    color: seafoam.withValues(alpha: 0.5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  minimumSize: const Size(0, 32),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: _extracting
                                    ? null
                                    : _generateFromCurrentOrPickedPortrait,
                                icon: const Icon(
                                  Icons.auto_awesome_outlined,
                                  size: 14,
                                ),
                                label: Text(
                                  context.choose(
                                    'Match Portrait',
                                    '从当前图生成',
                                  ),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            OutlinedButton.icon(
                              key: const ValueKey('sprite-gen-pick-portrait'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: gameInk,
                                side: const BorderSide(color: borderDefault),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: _extracting
                                  ? null
                                  : _pickNewPortraitForChibi,
                              icon: const Icon(
                                Icons.image_search_outlined,
                                size: 14,
                              ),
                              label: Text(
                                context.choose(
                                  'Pick Image',
                                  '选图生成',
                                ),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('sprite-match-colors-btn'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: gameInk,
                                side: const BorderSide(color: borderDefault),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: _extracting
                                  ? null
                                  : _extractColorsOnlyFromPortrait,
                              icon: const Icon(
                                Icons.colorize_outlined,
                                size: 14,
                              ),
                              label: Text(
                                context.choose(
                                  'Match Colors',
                                  '仅抽配色',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: panelInk,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.choose('Details', '细节调整'),
                        style: const TextStyle(
                          color: gameInk,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      if (!_sprite.isEmpty)
                        TextButton(
                          onPressed: () {
                            CampusAudio.playSoftTap();
                            setState(
                              () => _sprite = const CampusSpriteCustomization(),
                            );
                          },
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(context.choose('Reset', '恢复默认')),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (id, icon, en, zh) in categories)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              avatar: Icon(
                                icon,
                                size: 15,
                                color: _category == id ? seafoam : softInk,
                              ),
                              label: Text(context.choose(en, zh)),
                              selected: _category == id,
                              showCheckmark: false,
                              onSelected: (_) {
                                CampusAudio.playSoftTap();
                                setState(() => _category = id);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_category == 'regionColor')
                    _buildRegionColorTuner(context, isZh)
                  else if (_category == 'hair')
                    CampusSpriteHairPicker(
                      style: _sprite.hairStyle,
                      previewBuilder: (id) => ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minWidth: 74,
                          maxWidth: 74,
                          minHeight: 74,
                          maxHeight: 74,
                          child: CampusPlayerSpritePreview(
                            appearance: _previewAppearance,
                            spriteOverride: _sprite.copyWith(hairStyle: id),
                            size: 74,
                          ),
                        ),
                      ),
                      isWoman: widget.initial.look.isWoman,
                      onChanged: (id) =>
                          setState(() => _sprite = _sprite.copyWith(hairStyle: id)),
                    )
                  else if (_category == 'clothes')
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final (id, en, zh) in campusSpriteClothesOptions)
                          CampusSpriteOptionTile(
                            label: isZh ? zh : en,
                            selected: _sprite.clothes == id,
                            width: 70,
                            previewHeight: 54,
                            onTap: () {
                              CampusAudio.playSoftTap();
                              setState(
                                () => _sprite = _sprite.copyWith(clothes: id),
                              );
                            },
                            child: CampusPlayerSpritePreview(
                              appearance: _previewAppearance,
                              spriteOverride: _sprite.copyWith(clothes: id),
                              size: 54,
                            ),
                          ),
                      ],
                    )
                  else ...[
                    Text(
                      context.choose('Bag', '书包'),
                      style: const TextStyle(
                        color: softInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final (id, en, zh) in campusSpriteBagOptions)
                          CampusSpriteOptionTile(
                            label: isZh ? zh : en,
                            selected: _sprite.bag == id,
                            width: 70,
                            previewHeight: 54,
                            onTap: () {
                              CampusAudio.playSoftTap();
                              setState(
                                () => _sprite = _sprite.copyWith(bag: id),
                              );
                            },
                            child: CampusPlayerSpritePreview(
                              appearance: _previewAppearance,
                              spriteOverride: _sprite.copyWith(bag: id),
                              size: 54,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    CampusGlassesShapePicker(
                      shape: _sprite.glasses == true
                          ? _sprite.glassesShape ?? CampusGlassesShape.defaultShape
                          : null,
                      previewBuilder: (option) => ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minWidth: 74,
                          maxWidth: 74,
                          minHeight: 74,
                          maxHeight: 74,
                          child: CampusPlayerSpritePreview(
                            appearance: _previewAppearance,
                            spriteOverride: _sprite.copyWith(
                              glasses: option != null,
                              glassesShape: option,
                            ),
                            size: 74,
                          ),
                        ),
                      ),
                      onChanged: (shape) => setState(() => _sprite = _sprite.copyWith(
                        glasses: shape != null,
                        glassesShape: shape,
                      )),
                    ),
                    CampusFacialHairPicker(
                      style: _sprite.facialHair,
                      onChanged: (style) =>
                          setState(() => _sprite = _sprite.copyWith(facialHair: style)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.choose('Soft Blush', '柔和腮红'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: gameInk,
                        ),
                      ),
                      value: _sprite.isWoman ?? widget.initial.look.isWoman,
                      activeColor: seafoam,
                      onChanged: (v) {
                        CampusAudio.playSoftTap();
                        setState(() => _sprite = _sprite.copyWith(isWoman: v));
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
                  ],
                ),
              ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: panelInk,
          border: Border(top: BorderSide(color: cardLine)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.choose('Cancel', '取消')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const ValueKey('player-sprite-save-btn'),
                  onPressed: () {
                    CampusAudio.playSoftTap();
                    final nextMode = _sprite.isEmpty
                        ? CampusPlayerSpriteMode.defaultLook
                        : CampusPlayerSpriteMode.custom;
                    Navigator.of(context).pop(
                      widget.initial.withSpriteConfig(
                        spriteMode: nextMode,
                        customSprite: _sprite,
                        clearCustomSprite: _sprite.isEmpty,
                      ),
                    );
                  },
                  child: Text(context.choose('Apply Chibi', '应用小人设置')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
