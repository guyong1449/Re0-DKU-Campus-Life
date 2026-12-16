import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../domain/models/campus_actor_profile.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_color_wheel_picker.dart';
import 'campus_custom_portrait_cropper.dart';
import 'campus_event_scene.dart'
    show CampusPlayerSpritePreview, CampusSpriteExpression;
import 'campus_sprite_editor_tabs.dart';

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
                  if (!kIsWeb) ...[
                    Expanded(
                      child: _SpriteModePill(
                        key: const ValueKey('sprite-mode-portrait'),
                        label: context.choose('Portrait', '立绘'),
                        selected: mode == CampusPlayerSpriteMode.fromPortrait,
                        accent: accent,
                        onTap: () => _selectFromPortrait(context),
                      ),
                    ),
                  ],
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
  late final PageController _pageController = PageController(initialPage: 0);
  int _tabIndex = 0;
  bool _photoMode = false;
  bool _extracting = false;
  int _previewPoseIndex = 0;

  static const _previewPoses =
      <(CampusSpriteExpression, double, String, String)>[
    (CampusSpriteExpression.smile, 0.0, 'Smile', '微笑'),
    (CampusSpriteExpression.grin, 0.0, 'Happy', '开心'),
    (CampusSpriteExpression.blink, 0.0, 'Blink', '眨眼'),
    (CampusSpriteExpression.smile, 0.85, 'Walk', '走路'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_tabIndex == index) return;
    setState(() => _tabIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  CampusAppearance get _previewAppearance => widget.initial.withSpriteConfig(
        spriteMode: CampusPlayerSpriteMode.custom,
        customSprite: _sprite,
      );

  int _regionFallbackHex(CampusSpriteColorRegion region) {
    final generated = widget.initial.customPortrait?.generatedSprite;
    final palette = campusPortraitPaletteHex(widget.initial.look);
    return switch (region) {
      CampusSpriteColorRegion.hair => generated?.hairColorHex ?? palette.hair,
      CampusSpriteColorRegion.skin => generated?.skinColorHex ?? palette.skin,
      CampusSpriteColorRegion.iris => generated?.irisColorHex ?? palette.iris,
      CampusSpriteColorRegion.shirt => generated?.shirtColorHex ?? palette.shirt,
      CampusSpriteColorRegion.collar =>
        generated?.collarColorHex ?? palette.collar,
      CampusSpriteColorRegion.bag =>
        generated?.bagColorHex ?? campusSpriteBagColorHexes.first,
    };
  }

  int _regionColorHex(CampusSpriteColorRegion region) {
    final explicit = switch (region) {
      CampusSpriteColorRegion.hair => _sprite.hairColorHex,
      CampusSpriteColorRegion.skin => _sprite.skinColorHex,
      CampusSpriteColorRegion.iris => _sprite.irisColorHex,
      CampusSpriteColorRegion.shirt => _sprite.shirtColorHex,
      CampusSpriteColorRegion.collar => _sprite.collarColorHex,
      CampusSpriteColorRegion.bag => _sprite.bagColorHex,
    };
    return explicit ?? _regionFallbackHex(region);
  }

  void _setRegionColor(CampusSpriteColorRegion region, int hex) {
    setState(() {
      _sprite = switch (region) {
        CampusSpriteColorRegion.hair => _sprite.copyWith(hairColorHex: hex),
        CampusSpriteColorRegion.skin => _sprite.copyWith(skinColorHex: hex),
        CampusSpriteColorRegion.iris => _sprite.copyWith(irisColorHex: hex),
        CampusSpriteColorRegion.shirt => _sprite.copyWith(shirtColorHex: hex),
        CampusSpriteColorRegion.collar => _sprite.copyWith(collarColorHex: hex),
        CampusSpriteColorRegion.bag => _sprite.copyWith(bagColorHex: hex),
      };
    });
  }

  void _resetRegionColor(CampusSpriteColorRegion region) =>
      _setRegionColor(region, _regionFallbackHex(region));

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

  Widget _headCropPreview(CampusSpriteCustomization override) => ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: 74,
          maxWidth: 74,
          minHeight: 74,
          maxHeight: 74,
          child: CampusPlayerSpritePreview(
            appearance: _previewAppearance,
            spriteOverride: override,
            size: 74,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hasCurrentPortrait = widget.initial.hasCustomPortrait;
    final previewPose = _previewPoses[_previewPoseIndex];
    final tabLabels = [
      context.choose('Colors', '调色'),
      context.choose('Hair', '发型'),
      context.choose('Outfit', '穿搭'),
      context.choose('Gear', '配饰'),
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
        actions: [
          if (!_sprite.isEmpty)
            TextButton(
              onPressed: () {
                CampusAudio.playSoftTap();
                setState(() => _sprite = const CampusSpriteCustomization());
              },
              child: Text(context.choose('Reset', '恢复默认')),
            ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: panelInk,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardLine),
                ),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          color: surfacePanel,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const ValueKey('sprite-preview-tap'),
                            onTap: () {
                              CampusAudio.playSoftTap();
                              setState(() {
                                _previewPoseIndex = (_previewPoseIndex + 1) %
                                    _previewPoses.length;
                              });
                            },
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderDefault),
                              ),
                              alignment: Alignment.center,
                              child: CampusPlayerSpritePreview(
                                appearance: _previewAppearance,
                                spriteOverride: _sprite,
                                size: 86,
                                expression: previewPose.$1,
                                walkPhase: previewPose.$2,
                                showBackdropFx: true,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.choose(
                            'Tap · ${previewPose.$3}',
                            '点击换表情 · ${previewPose.$4}',
                          ),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  context.choose('Chibi Preview', '小人实时预览'),
                                  style: const TextStyle(
                                    color: gameInk,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (!kIsWeb) ...[
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: surfacePanel,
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
                            ],
                          ),
                          if (!kIsWeb) ...[
                            const SizedBox(height: 8),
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
                                        horizontal: 9,
                                        vertical: 5,
                                      ),
                                      minimumSize: const Size(0, 30),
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
                                      context.choose('Match Portrait', '从当前图生成'),
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                                OutlinedButton.icon(
                                  key: const ValueKey('sprite-gen-pick-portrait'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: gameInk,
                                    side: const BorderSide(color: borderDefault),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    minimumSize: const Size(0, 30),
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
                                    context.choose('Pick Image', '选图生成'),
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  key: const ValueKey('sprite-match-colors-btn'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: gameInk,
                                    side: const BorderSide(color: borderDefault),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    minimumSize: const Size(0, 30),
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
                                    context.choose('Match Colors', '仅抽配色'),
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            CampusStudioNav(
              labels: tabLabels,
              activeIndex: _tabIndex,
              onSelected: _selectTab,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  if (_tabIndex != index) {
                    setState(() => _tabIndex = index);
                  }
                },
                children: [
                  CampusSpriteColorsTab(
                    colorForRegion: _regionColorHex,
                    onColorChanged: _setRegionColor,
                    onColorReset: _resetRegionColor,
                  ),
                  CampusSpriteHairTab(
                    hairStyle: _sprite.hairStyle,
                    isWoman: widget.initial.look.isWoman,
                    hairColorHex: _regionColorHex(CampusSpriteColorRegion.hair),
                    hairPreviewBuilder: (id) =>
                        _headCropPreview(_sprite.copyWith(hairStyle: id)),
                    onHairStyleChanged: (id) => setState(
                      () => _sprite = _sprite.copyWith(hairStyle: id),
                    ),
                    onHairColorChanged: (hex) =>
                        _setRegionColor(CampusSpriteColorRegion.hair, hex),
                    onHairColorReset: () =>
                        _resetRegionColor(CampusSpriteColorRegion.hair),
                  ),
                  CampusSpriteOutfitTab(
                    clothes: _sprite.clothes,
                    clothesPreviewBuilder: (id) => CampusPlayerSpritePreview(
                      appearance: _previewAppearance,
                      spriteOverride: _sprite.copyWith(clothes: id),
                      size: 54,
                    ),
                    onClothesChanged: (id) => setState(
                      () => _sprite = _sprite.copyWith(clothes: id),
                    ),
                    colorForRegion: _regionColorHex,
                    onColorChanged: _setRegionColor,
                    onColorReset: _resetRegionColor,
                  ),
                  CampusSpriteGearTab(
                    bag: _sprite.bag,
                    bagColorHex: _regionColorHex(CampusSpriteColorRegion.bag),
                    glassesShape: _sprite.glasses == true
                        ? _sprite.glassesShape ?? CampusGlassesShape.defaultShape
                        : null,
                    facialHair: _sprite.facialHair,
                    bagPreviewBuilder: (id) => CampusPlayerSpritePreview(
                      appearance: _previewAppearance,
                      spriteOverride: _sprite.copyWith(bag: id),
                      size: 54,
                    ),
                    glassesPreviewBuilder: (option) => _headCropPreview(
                      _sprite.copyWith(
                        glasses: option != null,
                        glassesShape: option,
                      ),
                    ),
                    facialHairPreviewBuilder: (choice) => _headCropPreview(
                      _sprite.copyWith(facialHair: choice),
                    ),
                    onBagChanged: (id) => setState(
                      () => _sprite = _sprite.copyWith(bag: id),
                    ),
                    onBagColorChanged: (hex) =>
                        _setRegionColor(CampusSpriteColorRegion.bag, hex),
                    onBagColorReset: () =>
                        _resetRegionColor(CampusSpriteColorRegion.bag),
                    onGlassesChanged: (shape) => setState(
                      () => _sprite = _sprite.copyWith(
                        glasses: shape != null,
                        glassesShape: shape,
                      ),
                    ),
                    onFacialHairChanged: (style) => setState(
                      () => _sprite = _sprite.copyWith(facialHair: style),
                    ),
                    extraFooter: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderSubtle),
                      ),
                      child: SwitchListTile(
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
