import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../../domain/services/campus_photo_white_balance.dart';
import '../../domain/services/campus_portrait_pack.dart';
import '../../platform/portrait_io.dart' show File;
import 'campus_portrait_image.dart'
    if (dart.library.js_interop) 'campus_portrait_image_web.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_color_wheel_picker.dart';
import 'campus_event_scene.dart' show CampusPlayerSpritePreview;
import 'campus_player_sprite_editor.dart';

/// Opens the platform image picker (or directly re-opens [existingSourcePath]
/// for re-cropping) and launches the interactive dual-crop + auto-palette page.
Future<CampusCustomPortrait?> showCampusCustomPortraitImporter(
  BuildContext context, {
  String? existingSourcePath,
  bool? targetIsWoman,
}) async {
  String? sourcePath = existingSourcePath;
  if (sourcePath == null || !File(sourcePath).existsSync()) {
    try {
      sourcePath = await CampusCustomPortraitService.pickImageFile();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.choose(
                'Could not pick an image: $error',
                '无法打开图片选择器：$error',
              ),
            ),
          ),
        );
      }
      return null;
    }
  }
  if (sourcePath == null || sourcePath.isEmpty || !context.mounted) {
    return null;
  }
  if (existingSourcePath == null) {
    final match =
        await CampusCustomPortraitService.matchPortraitSource(sourcePath);
    if (!context.mounted) return null;
    if (match != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.choose(
          'Applied the matching portrait pack preset.',
          '已应用原图对应的角色包预设。',
        )),
      ));
      return match;
    }
  }
  return Navigator.of(context).push<CampusCustomPortrait>(
    MaterialPageRoute<CampusCustomPortrait>(
      fullscreenDialog: true,
      builder: (_) => CampusCustomPortraitCropperPage(
        initialSourcePath: sourcePath!,
        targetIsWoman: targetIsWoman,
      ),
    ),
  );
}

/// Reusable warm-paper editorial strip for importing, re-cropping, replacing,
/// or resetting a custom portrait across Onboarding, Wardrobe, and Studio.
class CampusCustomPortraitActionBar extends StatelessWidget {
  const CampusCustomPortraitActionBar({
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

  Future<void> _importOrRecrop(
    BuildContext context, {
    String? existingSourcePath,
  }) async {
    CampusAudio.playSoftTap();
    final result = await showCampusCustomPortraitImporter(
      context,
      existingSourcePath: existingSourcePath,
      targetIsWoman: appearance.look.isWoman,
    );
    if (result != null) {
      onChanged(appearance.withCustomPortrait(result));
    }
  }

  Future<void> _openBatchLibrary(BuildContext context) async {
    CampusAudio.playSoftTap();
    final current = appearance.customPortrait;
    final picked = await showCampusBatchPortraitLibrary(
      context,
      currentPortrait:
          current?.copyWith(generatedSprite: appearance.effectiveSprite),
    );
    if (picked != null) {
      onChanged(appearance.withCustomPortrait(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final custom = appearance.customPortrait;
    final hasCustom = custom != null && custom.isValid;
    if (iconsOnly) {
      final canRecrop = hasCustom &&
          custom.sourcePath.isNotEmpty &&
          File(custom.sourcePath).existsSync();
      Widget tool(String id, IconData icon, String tooltip, VoidCallback press) =>
          IconButton(
            key: ValueKey(id),
            tooltip: tooltip,
            icon: Icon(icon, size: 19),
            style: campusPaperToolStyle(),
            onPressed: press,
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              tool(
                hasCustom ? 'custom-portrait-replace-btn' : 'custom-portrait-import-btn',
                Icons.add_photo_alternate_outlined,
                hasCustom ? context.choose('Replace portrait', '换图') : context.choose('Import portrait', '导入立绘'),
                () => _importOrRecrop(context),
              ),
              tool(
                hasCustom ? 'custom-portrait-library-btn' : 'custom-portrait-batch-btn',
                Icons.collections_outlined,
                context.choose('Portrait Library', '批量图库'),
                () => _openBatchLibrary(context),
              ),
              if (canRecrop)
                tool(
                  'custom-portrait-recrop-btn',
                  Icons.crop_rounded,
                  context.choose('Re-crop portrait', '重新裁切'),
                  () => _importOrRecrop(context, existingSourcePath: custom.sourcePath),
                ),
              if (hasCustom)
                tool(
                  'custom-portrait-reset-btn',
                  Icons.restart_alt_rounded,
                  context.choose('Reset portrait', '恢复默认'),
                  () => onChanged(appearance.clearCustomPortrait()),
                ),
            ],
          ),
          const SizedBox(height: 8),
          CampusPlayerSpriteModeBar(
            appearance: appearance,
            onChanged: onChanged,
            iconsOnly: true,
          ),
        ],
      );
    }
    final palette = hasCustom && custom.paletteColors.length >= 3
        ? [for (final c in custom.paletteColors.take(3)) Color(c)]
        : const <Color>[];
    final accent = palette.isNotEmpty ? palette.first : seafoam;

    if (!hasCustom) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: const ValueKey('custom-portrait-import-bar'),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: surfacePanel,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderDefault),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Color.lerp(surfacePanel, seafoam, 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: seafoam.withValues(alpha: 0.28)),
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 18,
                    color: seafoam,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.choose(
                          'Import art or photo',
                          '导入立绘 / 真人照',
                        ),
                        style: const TextStyle(
                          color: gameInk,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        context.choose(
                          'Auto-match chibi & UI palette',
                          '自动生成小人与主题配色',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  key: const ValueKey('custom-portrait-import-btn'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: seafoam,
                    side: BorderSide(color: seafoam.withValues(alpha: 0.55)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _importOrRecrop(context),
                  child: Text(
                    context.choose('Import', '导入'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  key: const ValueKey('custom-portrait-batch-btn'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gameInk,
                    side: const BorderSide(color: borderDefault),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _openBatchLibrary(context),
                  child: Text(
                    context.choose('Batch', '批量'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          CampusPlayerSpriteModeBar(
            appearance: appearance,
            onChanged: onChanged,
            compact: compact,
          ),
        ],
      );
    }

    final canRecrop =
        custom.sourcePath.isNotEmpty && File(custom.sourcePath).existsSync();
    return Container(
      key: const ValueKey('custom-portrait-active-bar'),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: Color.lerp(surfacePanel, accent, 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color.lerp(borderDefault, accent, 0.42)!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.choose(
                    'Custom portrait & auto palette active',
                    '已启用自定义立绘与自动配色',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: gameInk,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (palette.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final c in palette)
                      Container(
                        width: 13,
                        height: 13,
                        margin: const EdgeInsets.only(left: 4),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: surfaceCard,
                            width: 1.2,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (canRecrop)
                _EditorialMiniButton(
                  key: const ValueKey('custom-portrait-recrop-btn'),
                  icon: Icons.crop_rounded,
                  label: context.choose('Re-crop', '重新裁切'),
                  accent: accent,
                  onPressed: () => _importOrRecrop(
                    context,
                    existingSourcePath: custom.sourcePath,
                  ),
                ),
              _EditorialMiniButton(
                key: const ValueKey('custom-portrait-replace-btn'),
                icon: Icons.photo_library_outlined,
                label: context.choose('Replace', '换图'),
                accent: accent,
                onPressed: () => _importOrRecrop(context),
              ),
              _EditorialMiniButton(
                key: const ValueKey('custom-portrait-library-btn'),
                icon: Icons.collections_outlined,
                label: context.choose('Batch', '批量图库'),
                accent: accent,
                onPressed: () => _openBatchLibrary(context),
              ),
              _EditorialMiniButton(
                key: const ValueKey('custom-portrait-reset-btn'),
                icon: Icons.restart_alt_rounded,
                label: context.choose('Reset', '恢复默认'),
                accent: softInk,
                onPressed: () {
                  CampusAudio.playSoftTap();
                  onChanged(appearance.clearCustomPortrait());
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          CampusPlayerSpriteModeBar(
            appearance: appearance,
            onChanged: onChanged,
            compact: compact,
          ),
        ],
      ),
    );
  }
}

class _EditorialMiniButton extends StatelessWidget {
  const _EditorialMiniButton({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Color.lerp(accent, gameInk, 0.25),
        backgroundColor: surfaceCard,
        side: BorderSide(color: Color.lerp(borderDefault, accent, 0.35)!),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 14),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _CropBoxState {
  static const double maxZoom = 10;

  _CropBoxState({
    required this.aspect,
    required this.zoom,
    required this.centerX,
    required this.centerY,
  });

  final double aspect;
  double zoom;
  double centerX;
  double centerY;

  static _CropBoxState fromRect(ui.Image image, Rect rect) {
    final safeW = math.max(1.0, rect.width);
    final safeH = math.max(1.0, rect.height);
    final aspect = safeW / safeH;
    final baseWidth = math.min(image.width.toDouble(), image.height * aspect);
    return _CropBoxState(
      aspect: aspect,
      zoom: (baseWidth / safeW).clamp(1.0, maxZoom).toDouble(),
      centerX: rect.center.dx,
      centerY: rect.center.dy,
    );
  }

  Rect srcRect(ui.Image image) {
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    final imgAspect = imgW / imgH;
    final double baseW;
    final double baseH;
    if (imgAspect >= aspect) {
      baseH = imgH;
      baseW = imgH * aspect;
    } else {
      baseW = imgW;
      baseH = imgW / aspect;
    }
    final rectW = (baseW / zoom).clamp(1.0, imgW);
    final rectH = (baseH / zoom).clamp(1.0, imgH);
    final halfW = rectW * 0.5;
    final halfH = rectH * 0.5;
    final cx = centerX.clamp(halfW, imgW - halfW);
    final cy = centerY.clamp(halfH, imgH - halfH);
    return Rect.fromCenter(
      center: Offset(cx, cy),
      width: rectW,
      height: rectH,
    );
  }

  void clampTo(ui.Image image) {
    zoom = zoom.clamp(1.0, maxZoom);
    final rect = srcRect(image);
    centerX = rect.center.dx;
    centerY = rect.center.dy;
  }
}

/// Interactive dual-framing cropper (1:1 Avatar + 3:4 Bust) with live
/// flat-editorial 3-color palette extraction and warm-paper card preview.
class CampusCustomPortraitCropperPage extends StatefulWidget {
  const CampusCustomPortraitCropperPage({
    super.key,
    required this.initialSourcePath,
    this.targetIsWoman,
  });

  final String initialSourcePath;
  final bool? targetIsWoman;

  @override
  State<CampusCustomPortraitCropperPage> createState() =>
      _CampusCustomPortraitCropperPageState();
}

class _CampusCustomPortraitCropperPageState
    extends State<CampusCustomPortraitCropperPage> {
  late String _sourcePath = widget.initialSourcePath;
  ui.Image? _image;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  int _activeTab = 0; // 0: Avatar (1:1), 1: Bust (3:4)
  _CropBoxState? _avatarCrop;
  _CropBoxState? _bustCrop;
  (Rect, Rect)? _initialCrops;
  List<int> _paletteColors =
      CampusCustomPortraitService.defaultEditorialPalette;
  bool _paletteEditedManually = false;
  CampusSpriteCustomization? _generatedSprite;
  bool _useGeneratedSprite = true;
  bool _photoMode = false;
  bool _whiteBalanceEnabled = true;
  double _exposureStops = 0;
  CampusPhotoWhiteBalance _whiteBalance = CampusPhotoWhiteBalance.identity;
  CampusPhotoWhiteBalance? _neutralBalance;
  CampusPortraitFeatures? _sourceFeatures;
  int _sampleRevision = 0;

  double _gestureStartZoom = 1.0;
  Offset _gestureLastFocal = Offset.zero;
  Size _lastStageSize = Size.zero;

  _CropBoxState? get _currentCrop => _activeTab == 0 ? _avatarCrop : _bustCrop;

  @override
  void initState() {
    super.initState();
    _loadImage(_sourcePath);
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _loadImage(String path) async {
    final revision = ++_sampleRevision;
    setState(() {
      _loading = true;
      _error = null;
    });
    ui.Image? decoded;
    try {
      decoded = await CampusCustomPortraitService.decodeImageFromFile(path);
      final likelyPhoto =
          await CampusCustomPortraitService.detectLikelyPhoto(decoded);
      final features = await CampusCustomPortraitService.analyzePortrait(
        decoded,
        photoMode: likelyPhoto,
      );
      final initialCrops = await CampusCustomPortraitService.initialCropRects(
        decoded,
        photoMode: likelyPhoto,
        features: features,
      );
      final avatar = _CropBoxState.fromRect(decoded, initialCrops.$1);
      final bust = _CropBoxState.fromRect(decoded, initialCrops.$2);
      final balance = likelyPhoto
          ? await CampusCustomPortraitService.estimatePhotoWhiteBalance(
              decoded,
              bustRect: initialCrops.$2,
              avatarRect: initialCrops.$1,
              features: features,
            )
          : CampusPhotoWhiteBalance.identity;
      final palette = await CampusCustomPortraitService.extractEditorialPalette(
        decoded,
        focusRect: bust.srcRect(decoded),
        whiteBalance: balance,
      );
      final sprite = await CampusCustomPortraitService.generateSpriteFromImage(
        decoded,
        avatarRect: avatar.srcRect(decoded),
        bustRect: bust.srcRect(decoded),
        editorialPalette: palette,
        photoMode: likelyPhoto,
        targetIsWoman: widget.targetIsWoman,
        whiteBalance: balance,
        features: features,
      );
      if (!mounted || revision != _sampleRevision) {
        decoded.dispose();
        return;
      }
      _image?.dispose();
      final readyImage = decoded;
      decoded = null;
      setState(() {
        _sourcePath = path;
        _image = readyImage;
        _avatarCrop = avatar;
        _bustCrop = bust;
        _initialCrops = initialCrops;
        _paletteColors = palette;
        _paletteEditedManually = false;
        _generatedSprite = sprite;
        _photoMode = likelyPhoto;
        _whiteBalanceEnabled = true;
        _exposureStops = 0;
        _whiteBalance = balance;
        _neutralBalance = null;
        _sourceFeatures = features;
        _loading = false;
      });
    } catch (error) {
      decoded?.dispose();
      if (!mounted || revision != _sampleRevision) return;
      setState(() {
        _loading = false;
        _error = '$error';
      });
    }
  }

  Future<void> _pickAnotherImage() async {
    if (_saving) return;
    CampusAudio.playSoftTap();
    try {
      final picked = await CampusCustomPortraitService.pickImageFile();
      if (picked != null && picked.isNotEmpty && mounted) {
        await _loadImage(picked);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Could not pick image: $error',
              '选图失败：$error',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _resamplePaletteFromBust() async {
    final img = _image;
    final avatar = _avatarCrop;
    final bust = _bustCrop;
    if (img == null || avatar == null || bust == null) return;
    CampusAudio.playSoftTap();
    final revision = ++_sampleRevision;
    final photoMode = _photoMode;
    final avatarRect = avatar.srcRect(img);
    final bustRect = bust.srcRect(img);
    final balance = await _balanceForCrop(img, bustRect, avatarRect);
    final palette = await CampusCustomPortraitService.extractEditorialPalette(
      img,
      focusRect: bustRect,
      whiteBalance: balance,
    );
    final sprite = await CampusCustomPortraitService.generateSpriteFromImage(
      img,
      avatarRect: avatarRect,
      bustRect: bustRect,
      editorialPalette: palette,
      photoMode: photoMode,
      targetIsWoman: widget.targetIsWoman,
      adaptMixedSkin: _whiteBalanceEnabled,
      whiteBalance: balance,
      features: _sourceFeatures,
    );
    if (!mounted || revision != _sampleRevision) return;
    setState(() {
      _paletteColors = palette;
      _paletteEditedManually = false;
      _generatedSprite = sprite;
      _whiteBalance = balance;
    });
  }

  void _setPaletteColor(int index, int hex) {
    final next = List<int>.from(_paletteColors);
    while (next.length <= index) {
      next.add(CampusCustomPortraitService.defaultEditorialPalette[
          next.length % CampusCustomPortraitService.defaultEditorialPalette.length]);
    }
    next[index] = hex;
    setState(() {
      _paletteColors = next;
      _paletteEditedManually = true;
    });
  }

  Future<CampusPhotoWhiteBalance> _balanceForCrop(
      ui.Image img, Rect bustRect, Rect avatarRect) async {
    if (!_photoMode) return CampusPhotoWhiteBalance.identity;
    final exposure = _exposureStops;
    final balance = _whiteBalanceEnabled
        ? _neutralBalance ??
            await CampusCustomPortraitService.estimatePhotoWhiteBalance(
              img,
              bustRect: bustRect,
              avatarRect: avatarRect,
              features: _sourceFeatures,
            )
        : CampusPhotoWhiteBalance.identity;
    return balance.withExposure(exposure);
  }

  Future<void> _chooseNeutralReference() async {
    final img = _image;
    if (img == null || _saving) return;
    final source = Size(img.width.toDouble(), img.height.toDouble());
    final selected = await showDialog<Rect>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.choose('White balance reference', '灰白参考')),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(dialogContext.choose(
                'Tap a gray or white surface under the same light as the face.',
                '点一下与人脸处在同一光线下的灰白墙面或纸张。',
              )),
              const SizedBox(height: 12),
              SizedBox(
                height: math.min(
                    360.0, MediaQuery.sizeOf(dialogContext).height * .44),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = applyBoxFit(
                      BoxFit.contain,
                      source,
                      constraints.biggest,
                    ).destination;
                    return Center(
                      child: GestureDetector(
                        key: const ValueKey('portrait-neutral-reference-image'),
                        onTapUp: (details) {
                          if (size.width <= 0 || size.height <= 0) return;
                          final point = details.localPosition;
                          final radius = source.shortestSide * .025;
                          Navigator.pop(
                              dialogContext,
                              Rect.fromCircle(
                                center: Offset(
                                  point.dx / size.width * source.width,
                                  point.dy / size.height * source.height,
                                ),
                                radius: radius,
                              ));
                        },
                        child: RawImage(
                          image: img,
                          width: size.width,
                          height: size.height,
                          fit: BoxFit.fill,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (_neutralBalance != null)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, Rect.zero),
              child: Text(dialogContext.choose('Use automatic', '恢复自动')),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.choose('Cancel', '取消')),
          ),
        ],
      ),
    );
    if (!mounted || selected == null || !identical(img, _image)) return;
    final balance = selected == Rect.zero
        ? null
        : await CampusCustomPortraitService.measureNeutralWhiteBalance(
            img, selected);
    if (!mounted || !identical(img, _image)) return;
    if (selected != Rect.zero && balance == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.choose(
          'Pick an evenly lit gray or white patch.',
          '请换一块光线均匀、未过曝的灰白区域。',
        )),
      ));
      return;
    }
    setState(() {
      _neutralBalance = balance;
      _whiteBalanceEnabled = true;
    });
    await _resamplePaletteFromBust();
  }

  Future<void> _changePhotoMode(bool photoMode) async {
    final image = _image;
    if (image == null || photoMode == _photoMode) return;
    final revision = ++_sampleRevision;
    setState(() {
      _photoMode = photoMode;
      _sourceFeatures = null;
    });
    final features = await CampusCustomPortraitService.analyzePortrait(
      image,
      photoMode: photoMode,
    );
    if (!mounted || revision != _sampleRevision) return;
    _sourceFeatures = features;
    await _resamplePaletteFromBust();
  }

  void _resetCurrentCrop() {
    final img = _image;
    final initial = _initialCrops;
    if (img == null || initial == null) return;
    CampusAudio.playSoftTap();
    setState(() {
      if (_activeTab == 0) {
        _avatarCrop = _CropBoxState.fromRect(img, initial.$1);
      } else {
        _bustCrop = _CropBoxState.fromRect(img, initial.$2);
      }
    });
  }

  Rect _frameRectForStage(Size stageSize, double aspect) {
    const pad = 18.0;
    final availW = math.max(40.0, stageSize.width - pad * 2);
    final availH = math.max(40.0, stageSize.height - pad * 2);
    double w;
    double h;
    if (availW / availH >= aspect) {
      h = availH;
      w = h * aspect;
    } else {
      w = availW;
      h = w / aspect;
    }
    return Rect.fromCenter(
      center: Offset(stageSize.width * 0.5, stageSize.height * 0.5),
      width: w,
      height: h,
    );
  }

  void _handleScaleStart(ScaleStartDetails details) {
    final crop = _currentCrop;
    if (crop == null) return;
    _gestureStartZoom = crop.zoom;
    _gestureLastFocal = details.localFocalPoint;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final img = _image;
    final crop = _currentCrop;
    if (img == null || crop == null || _lastStageSize.isEmpty) return;

    final frameRect = _frameRectForStage(_lastStageSize, crop.aspect);
    final delta = details.localFocalPoint - _gestureLastFocal;
    _gestureLastFocal = details.localFocalPoint;

    setState(() {
      if ((details.scale - 1.0).abs() > 0.002) {
        crop.zoom = (_gestureStartZoom * details.scale)
            .clamp(1.0, _CropBoxState.maxZoom);
      }
      final currentSrc = crop.srcRect(img);
      final imgPerStageX = currentSrc.width / frameRect.width;
      final imgPerStageY = currentSrc.height / frameRect.height;
      crop.centerX -= delta.dx * imgPerStageX;
      crop.centerY -= delta.dy * imgPerStageY;
      crop.clampTo(img);
    });
  }

  Future<void> _confirmAndSave() async {
    final img = _image;
    final avatar = _avatarCrop;
    final bust = _bustCrop;
    if (img == null || avatar == null || bust == null || _saving) return;

    setState(() => _saving = true);
    try {
      final avatarRect = avatar.srcRect(img);
      final bustRect = bust.srcRect(img);
      final balance = await _balanceForCrop(img, bustRect, avatarRect);
      final palette = _paletteEditedManually
          ? _paletteColors
          : await CampusCustomPortraitService.extractEditorialPalette(
              img,
              focusRect: bustRect,
              whiteBalance: balance,
            );
      final sprite = await CampusCustomPortraitService.generateSpriteFromImage(
        img,
        avatarRect: avatarRect,
        bustRect: bustRect,
        editorialPalette: palette,
        photoMode: _photoMode,
        targetIsWoman: widget.targetIsWoman,
        adaptMixedSkin: _whiteBalanceEnabled,
        whiteBalance: balance,
        features: _sourceFeatures,
      );
      final saved = await CampusCustomPortraitService.exportCroppedPortrait(
        sourceImage: img,
        sourcePath: _sourcePath,
        avatarSrcRect: avatarRect,
        bustSrcRect: bustRect,
        paletteColors: palette,
        generatedSprite: sprite,
        whiteBalance: balance,
      );
      final finalPortrait = saved.copyWith(
        preferDefaultSprite: !_useGeneratedSprite,
      );
      await CampusCustomPortraitService.addToPortraitLibrary(finalPortrait);
      if (!mounted) return;
      Navigator.of(context).pop(finalPortrait);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Failed to save custom portrait: $error',
              '保存自定义立绘失败：$error',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Color(_paletteColors[0]);
    final secondary = Color(_paletteColors[1]);
    final highlight = Color(_paletteColors[2]);
    final crop = _currentCrop;

    return Scaffold(
      key: const ValueKey('custom-portrait-cropper-page'),
      backgroundColor: surfaceCanvas,
      appBar: AppBar(
        backgroundColor: surfaceCanvas,
        surfaceTintColor: Colors.transparent,
        title: Text(
          context.choose('Portrait Crop & Palette', '立绘截取与自动配色'),
          style: campusHeading.copyWith(
            fontSize: 17.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _pickAnotherImage,
            icon: const Icon(Icons.photo_outlined, size: 17),
            label: Text(
              context.choose('Change', '换图'),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null || _image == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.broken_image_outlined,
                            size: 42,
                            color: softInk,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            context.choose(
                              'Could not decode the selected image.',
                              '无法读取所选图片，请尝试其他 PNG / JPG 图片。',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _pickAnotherImage,
                            child: Text(
                              context.choose('Choose another image', '重新选图'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    children: [
                      // Dual framing tab switcher
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: surfacePanel,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderDefault),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _CropTabButton(
                                key: const ValueKey('crop-tab-avatar'),
                                selected: _activeTab == 0,
                                accent: primary,
                                icon: Icons.face_retouching_natural_outlined,
                                label: context.choose(
                                  'Avatar (1:1)',
                                  '头像截取 (1:1)',
                                ),
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(() => _activeTab = 0);
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _CropTabButton(
                                key: const ValueKey('crop-tab-bust'),
                                selected: _activeTab == 1,
                                accent: primary,
                                icon: Icons.portrait_outlined,
                                label: context.choose(
                                  'Bust Portrait (3:4)',
                                  '胸部半身 (3:4)',
                                ),
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(() => _activeTab = 1);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Interactive crop stage
                      Container(
                        height: 296,
                        decoration: BoxDecoration(
                          color: const Color(0xff232a27),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderDefault),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final stageSize = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                            _lastStageSize = stageSize;
                            final activeCrop = _currentCrop!;
                            final frameRect = _frameRectForStage(
                              stageSize,
                              activeCrop.aspect,
                            );
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onScaleStart: _handleScaleStart,
                              onScaleUpdate: _handleScaleUpdate,
                              child: CustomPaint(
                                size: stageSize,
                                painter: _CropStagePainter(
                                  whiteBalance: _whiteBalance,
                                  image: _image!,
                                  srcRect: activeCrop.srcRect(_image!),
                                  frameRect: frameRect,
                                  accent: highlight,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Fine zoom slider + reset
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: surfacePanel,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderSubtle),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.zoom_in_rounded,
                              size: 18,
                              color: softInk,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${(crop?.zoom ?? 1.0).toStringAsFixed(2)}×',
                              style: const TextStyle(
                                color: gameInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: primary,
                                  thumbColor: primary,
                                  inactiveTrackColor: borderDefault,
                                  trackHeight: 2.5,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 7,
                                  ),
                                ),
                                child: Slider(
                                  key: const ValueKey('crop-zoom-slider'),
                                  min: 1.0,
                                  max: _CropBoxState.maxZoom,
                                  value: (crop?.zoom ?? 1.0)
                                      .clamp(1.0, _CropBoxState.maxZoom),
                                  onChanged: (value) {
                                    final img = _image;
                                    final active = _currentCrop;
                                    if (img == null || active == null) return;
                                    setState(() {
                                      active.zoom = value;
                                      active.clampTo(img);
                                    });
                                  },
                                ),
                              ),
                            ),
                            TextButton(
                              key: const ValueKey('crop-reset-btn'),
                              style: TextButton.styleFrom(
                                foregroundColor: softInk,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: const Size(0, 32),
                              ),
                              onPressed: _resetCurrentCrop,
                              child: Text(
                                context.choose('Reset', '居中重置'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Live Avatar + Bust + Auto Chibi + Editorial 3-Color Theme Card Preview
                      _EditorialThemePreviewCard(
                        image: _image!,
                        avatarSrcRect: _avatarCrop!.srcRect(_image!),
                        bustSrcRect: _bustCrop!.srcRect(_image!),
                        generatedSprite: _generatedSprite,
                        useGeneratedSprite: _useGeneratedSprite,
                        onUseGeneratedSpriteChanged: (v) {
                          CampusAudio.playSoftTap();
                          setState(() => _useGeneratedSprite = v);
                        },
                        photoMode: _photoMode,
                        whiteBalance: _whiteBalance,
                        whiteBalanceEnabled: _whiteBalanceEnabled,
                        hasNeutralReference: _neutralBalance != null,
                        onChooseNeutralReference: _chooseNeutralReference,
                        exposureStops: _exposureStops,
                        onExposureChanged: (value) {
                          _sampleRevision++;
                          setState(() {
                            _whiteBalance = _whiteBalance
                                .withExposure(value - _exposureStops);
                            _exposureStops = value;
                          });
                        },
                        onWhiteBalanceChanged: (value) {
                          setState(() => _whiteBalanceEnabled = value);
                          _resamplePaletteFromBust();
                        },
                        onPhotoModeChanged: _changePhotoMode,
                        primary: primary,
                        secondary: secondary,
                        highlight: highlight,
                        paletteColors: _paletteColors,
                        onPaletteColorChanged: _setPaletteColor,
                        onResample: _resamplePaletteFromBust,
                      ),
                    ],
                  ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: surfacePanel,
          border: Border(top: BorderSide(color: borderDefault)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    foregroundColor: gameInk,
                    side: const BorderSide(color: borderDefault),
                  ),
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: Text(
                    context.choose('Cancel', '取消'),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const ValueKey('crop-confirm-btn'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    backgroundColor: seafoam,
                  ),
                  onPressed: _loading || _saving || _error != null || _image == null
                      ? null
                      : _confirmAndSave,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          context.choose(
                            'Apply Portrait & Theme',
                            '确认截取并应用配色',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropTabButton extends StatelessWidget {
  const _CropTabButton({
    super.key,
    required this.selected,
    required this.accent,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final Color accent;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = Color.lerp(surfaceCard, accent, 0.14)!;
    return Material(
      color: selected ? tint : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: selected
                ? Border.all(color: accent.withValues(alpha: 0.45))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Color.lerp(accent, gameInk, 0.25) : softInk,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? gameInk : softInk,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialThemePreviewCard extends StatelessWidget {
  const _EditorialThemePreviewCard({
    required this.image,
    required this.avatarSrcRect,
    required this.bustSrcRect,
    required this.generatedSprite,
    required this.useGeneratedSprite,
    required this.onUseGeneratedSpriteChanged,
    required this.photoMode,
    required this.onPhotoModeChanged,
    required this.whiteBalance,
    required this.whiteBalanceEnabled,
    required this.onWhiteBalanceChanged,
    required this.hasNeutralReference,
    required this.onChooseNeutralReference,
    required this.exposureStops,
    required this.onExposureChanged,
    required this.primary,
    required this.secondary,
    required this.highlight,
    required this.paletteColors,
    required this.onPaletteColorChanged,
    required this.onResample,
  });

  final ui.Image image;
  final Rect avatarSrcRect;
  final Rect bustSrcRect;
  final CampusSpriteCustomization? generatedSprite;
  final bool useGeneratedSprite;
  final ValueChanged<bool> onUseGeneratedSpriteChanged;
  final bool photoMode;
  final ValueChanged<bool> onPhotoModeChanged;
  final CampusPhotoWhiteBalance whiteBalance;
  final bool whiteBalanceEnabled;
  final ValueChanged<bool> onWhiteBalanceChanged;
  final bool hasNeutralReference;
  final VoidCallback onChooseNeutralReference;
  final double exposureStops;
  final ValueChanged<double> onExposureChanged;
  final Color primary;
  final Color secondary;
  final Color highlight;
  final List<int> paletteColors;
  final void Function(int index, int hex) onPaletteColorChanged;
  final VoidCallback onResample;

  Widget _photoToolPill({
    Key? key,
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) =>
      Material(
        color: active
            ? Color.lerp(surfaceCard, primary, 0.16)!
            : surfaceCard,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            CampusAudio.playSoftTap();
            onTap();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: active
                    ? primary.withValues(alpha: 0.56)
                    : borderSubtle,
                width: active ? 1.2 : 0.9,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: active ? Color.lerp(primary, gameInk, 0.25) : softInk,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: active
                        ? Color.lerp(primary, gameInk, 0.25)
                        : gameInk,
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _miniToggle(String label, bool selected, VoidCallback onTap) =>
      Expanded(
        child: Material(
          color: selected
              ? Color.lerp(surfaceCard, primary, 0.18)!
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onTap,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: selected
                    ? Border.all(color: primary.withValues(alpha: 0.50))
                    : null,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color:
                      selected ? Color.lerp(primary, gameInk, 0.28) : softInk,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cardBorder = Color.lerp(borderDefault, primary, 0.34)!;
    final portraitBg = Color.lerp(surfaceCard, highlight, 0.15)!;
    final deepAccent = Color.lerp(primary, gameInk, 0.22)!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfacePanel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Text(
                  context.choose(
                    'Preview & Theme Palette',
                    '预览与主题配色',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: deepAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: portraitBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color.lerp(borderDefault, primary, 0.36)!,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CustomPaint(
                      painter: _CroppedThumbPainter(
                        image: image,
                        srcRect: avatarSrcRect,
                        whiteBalance: whiteBalance,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.choose('Avatar 1:1', '头像 1:1'),
                    style: const TextStyle(color: softInk, fontSize: 10.5),
                  ),
                ],
              ),
              Column(
                children: [
                  Container(
                    width: 64,
                    height: 84,
                    decoration: BoxDecoration(
                      color: portraitBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color.lerp(borderDefault, secondary, 0.36)!,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CustomPaint(
                      painter: _CroppedThumbPainter(
                        image: image,
                        srcRect: bustSrcRect,
                        whiteBalance: whiteBalance,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.choose('Bust 3:4', '半身 3:4'),
                    style: const TextStyle(color: softInk, fontSize: 10.5),
                  ),
                ],
              ),
              Column(
                children: [
                  Container(
                    width: 64,
                    height: 84,
                    decoration: BoxDecoration(
                      color: surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color.lerp(borderDefault, primary, 0.36)!,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: CampusPlayerSpritePreview(
                      appearance: const CampusAppearance(),
                      spriteOverride:
                          useGeneratedSprite ? generatedSprite : null,
                      size: 60,
                      showBackdropFx: true,
                      backdropColors: [
                        primary,
                        secondary,
                        Color.lerp(primary, highlight, 0.45)!,
                        highlight,
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.choose('Chibi', '小人'),
                    style: const TextStyle(color: softInk, fontSize: 10.5),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          CampusThemePaletteColorEditor(
            paletteColors: paletteColors,
            onColorChanged: onPaletteColorChanged,
            onReset: onResample,
            swatchesInitiallyExpanded: false,
            wheelInitiallyExpanded: false,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  context.choose('Source:', '原图类型：'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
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
                      _miniToggle(
                        context.choose('Art', '立绘'),
                        !photoMode,
                        () => onPhotoModeChanged(false),
                      ),
                      _miniToggle(
                        context.choose('Real Photo', '真人'),
                        photoMode,
                        () => onPhotoModeChanged(true),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (photoMode) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _photoToolPill(
                  key: const ValueKey('portrait-white-balance'),
                  icon: whiteBalanceEnabled
                      ? Icons.auto_fix_high_outlined
                      : Icons.auto_fix_normal_outlined,
                  label: context.choose('White balance', '自动白平衡'),
                  active: whiteBalanceEnabled,
                  onTap: () => onWhiteBalanceChanged(!whiteBalanceEnabled),
                ),
                _photoToolPill(
                  key: const ValueKey('portrait-neutral-reference'),
                  icon: Icons.colorize_outlined,
                  label: hasNeutralReference
                      ? context.choose('Change gray ref', '更换灰白参考')
                      : context.choose('Pick gray ref', '选灰白参考'),
                  active: hasNeutralReference,
                  onTap: onChooseNeutralReference,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.exposure_outlined,
                  size: 17,
                  color: softInk,
                ),
                const SizedBox(width: 5),
                Text(
                  context.choose('Exposure', '曝光亮度'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: Slider(
                    key: const ValueKey('portrait-exposure'),
                    min: -1,
                    max: 1.25,
                    divisions: 18,
                    value: exposureStops,
                    label: exposureStops.toStringAsFixed(2),
                    semanticFormatterCallback: (value) => context.choose(
                      'Exposure ${value.toStringAsFixed(2)} EV',
                      '曝光亮度 ${value.toStringAsFixed(2)} EV',
                    ),
                    onChanged: onExposureChanged,
                    onChangeEnd: (_) => onResample(),
                  ),
                ),
                SizedBox(
                  width: 42,
                  child: Text(
                    '${exposureStops >= 0 ? '+' : ''}${exposureStops.toStringAsFixed(2)}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: gameInk,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  context.choose('Default:', '默认外观：'),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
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
                      _miniToggle(
                        context.choose('Chibi', '小人'),
                        !useGeneratedSprite,
                        () => onUseGeneratedSpriteChanged(false),
                      ),
                      _miniToggle(
                        context.choose('Portrait', '立绘'),
                        useGeneratedSprite,
                        () => onUseGeneratedSpriteChanged(true),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CropStagePainter extends CustomPainter {
  const _CropStagePainter({
    required this.image,
    required this.srcRect,
    required this.frameRect,
    required this.accent,
    required this.whiteBalance,
  });

  final ui.Image image;
  final Rect srcRect;
  final Rect frameRect;
  final Color accent;
  final CampusPhotoWhiteBalance whiteBalance;

  @override
  void paint(Canvas canvas, Size size) {
    final pxScale = frameRect.width / srcRect.width;
    final dstRect = Rect.fromLTWH(
      frameRect.left - srcRect.left * pxScale,
      frameRect.top - srcRect.top * pxScale,
      image.width * pxScale,
      image.height * pxScale,
    );

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      dstRect,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = whiteBalance.filter,
    );

    // Dimmed overlay outside crop frame
    final outer = Path()..addRect(Offset.zero & size);
    final inner = Path()
      ..addRRect(RRect.fromRectAndRadius(frameRect, const Radius.circular(8)));
    final scrim = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(scrim, Paint()..color = const Color(0x9a1e2421));

    // Rule-of-thirds subtle guides inside frame
    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 2; i++) {
      final x = frameRect.left + frameRect.width * (i / 3.0);
      final y = frameRect.top + frameRect.height * (i / 3.0);
      canvas.drawLine(
        Offset(x, frameRect.top),
        Offset(x, frameRect.bottom),
        guidePaint,
      );
      canvas.drawLine(
        Offset(frameRect.left, y),
        Offset(frameRect.right, y),
        guidePaint,
      );
    }

    // Crisp crop border
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, const Radius.circular(8)),
      Paint()
        ..color = surfaceCard.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Corner editorial ticks
    final tickPaint = Paint()
      ..color = accent
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    const len = 14.0;
    void corner(Offset p, double dx, double dy) {
      canvas.drawLine(p, p + Offset(dx * len, 0), tickPaint);
      canvas.drawLine(p, p + Offset(0, dy * len), tickPaint);
    }

    corner(frameRect.topLeft, 1, 1);
    corner(frameRect.topRight, -1, 1);
    corner(frameRect.bottomLeft, 1, -1);
    corner(frameRect.bottomRight, -1, -1);
  }

  @override
  bool shouldRepaint(_CropStagePainter old) =>
      old.image != image ||
      old.srcRect != srcRect ||
      old.frameRect != frameRect ||
      old.accent != accent ||
      old.whiteBalance != whiteBalance;
}

class _CroppedThumbPainter extends CustomPainter {
  const _CroppedThumbPainter({
    required this.image,
    required this.srcRect,
    this.whiteBalance = CampusPhotoWhiteBalance.identity,
  });

  final ui.Image image;
  final Rect srcRect;
  final CampusPhotoWhiteBalance whiteBalance;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      srcRect,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = whiteBalance.filter,
    );
  }

  @override
  bool shouldRepaint(_CroppedThumbPainter old) =>
      old.image != image ||
      old.srcRect != srcRect ||
      old.whiteBalance != whiteBalance;
}

/// Opens the batch portrait importer & persistent portrait library page.
/// Returns the [CampusCustomPortrait] the user taps to apply, or `null`.
Future<CampusCustomPortrait?> showCampusBatchPortraitLibrary(
  BuildContext context, {
  CampusCustomPortrait? currentPortrait,
}) =>
    Navigator.of(context).push<CampusCustomPortrait>(
      MaterialPageRoute<CampusCustomPortrait>(
        fullscreenDialog: true,
        builder: (_) =>
            CampusBatchPortraitLibraryPage(currentPortrait: currentPortrait),
      ),
    );

class CampusBatchPortraitLibraryPage extends StatefulWidget {
  const CampusBatchPortraitLibraryPage({super.key, this.currentPortrait});

  final CampusCustomPortrait? currentPortrait;

  @override
  State<CampusBatchPortraitLibraryPage> createState() =>
      _CampusBatchPortraitLibraryPageState();
}

class _CampusBatchPortraitLibraryPageState
    extends State<CampusBatchPortraitLibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  List<CampusCustomPortrait> _items = const [];
  bool _loading = true;
  bool _importing = false;
  int _doneCount = 0;
  int _totalCount = 0;
  bool? _photoMode; // null = auto, false = art, true = real photo
  String _searchQuery = '';
  String? _selectedPack; // null = all, '' = ungrouped, non-empty = packName

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _reloadLibrary();
  }

  Future<void> _reloadLibrary() async {
    final loaded = await CampusCustomPortraitService.loadPortraitLibrary();
    if (!mounted) return;
    setState(() {
      _items = loaded;
      _loading = false;
    });
  }

  Future<void> _importPack() async {
    setState(() {
      _importing = true;
      _totalCount = 0;
    });
    try {
      final count =
          await CampusCustomPortraitService.pickAndImportPortraitPack();
      if (count == null || !mounted) return;
      await _reloadLibrary();
      if (!mounted) return;
      _packNotice(count == 0
          ? context.choose(
              'This pack is already in the library.', '这个角色包已在图库中。')
          : context.choose('Imported $count characters.', '已导入 $count 个角色。'));
    } catch (error) {
      if (mounted) {
        _packNotice(context.choose(
            "Couldn't import the pack. $error", '角色包导入失败。 $error'));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _exportPack() async {
    final current = widget.currentPortrait;
    final validCurrent = current != null &&
            File(current.avatarPath).existsSync() &&
            File(current.bustPath).existsSync()
        ? current
        : null;
    final choices = [
      if (validCurrent != null) validCurrent,
      for (final item in _items)
        if (item.avatarPath != validCurrent?.avatarPath) item,
    ];
    final pack = await showDialog<(String, List<CampusCustomPortrait>)>(
      context: context,
      builder: (_) =>
          _PortraitPackDialog(choices: choices, current: validCurrent),
    );
    if (pack == null || !mounted) return;
    setState(() {
      _importing = true;
      _totalCount = 0;
    });
    try {
      final saved = await CampusCustomPortraitService.savePortraitPack(
        name: pack.$1,
        portraits: pack.$2,
      );
      if (mounted && saved) {
        _packNotice(context.choose('Portrait pack saved.', '角色包已导出。'));
      }
    } catch (error) {
      if (mounted) {
        _packNotice(context.choose(
            "Couldn't save the pack. $error", '角色包导出失败。 $error'));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  void _packNotice(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickAndBatchImport() async {
    if (_importing) return;
    CampusAudio.playSoftTap();
    try {
      final paths = await CampusCustomPortraitService.pickMultipleImageFiles();
      if (paths.isEmpty || !mounted) return;
      setState(() {
        _importing = true;
        _doneCount = 0;
        _totalCount = paths.length;
      });
      final imported = await CampusCustomPortraitService.batchImportPortraits(
        paths,
        photoMode: _photoMode,
        onProgress: (done, total) {
          if (!mounted) return;
          setState(() {
            _doneCount = done;
            _totalCount = total;
          });
        },
      );
      final updated = await CampusCustomPortraitService.loadPortraitLibrary();
      if (!mounted) return;
      setState(() {
        _items = updated;
        _importing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Imported ${imported.length} portrait(s).',
              '已导入 ${imported.length} 套立绘与小人。',
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _importing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Batch import failed: $error',
              '批量导入失败：$error',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _recropItem(CampusCustomPortrait item) async {
    if (_importing) return;
    CampusAudio.playSoftTap();
    final updated = await showCampusCustomPortraitImporter(
      context,
      existingSourcePath: item.sourcePath,
      targetIsWoman: item.generatedSprite?.isWoman,
    );
    if (updated != null && mounted) {
      await _reloadLibrary();
    }
  }

  Future<void> _removeItem(CampusCustomPortrait item) async {
    if (_importing) return;
    CampusAudio.playSoftTap();
    final updated = await CampusCustomPortraitService.removeFromPortraitLibrary(
      item.avatarPath,
    );
    if (!mounted) return;
    setState(() {
      _items = updated;
      if (_selectedPack != null &&
          _selectedPack!.isNotEmpty &&
          !updated.any((e) => e.packName == _selectedPack)) {
        _selectedPack = null;
      }
    });
  }

  Future<void> _removeSelectedPack() async {
    final pack = _selectedPack;
    if (_importing || pack == null || pack.isEmpty) return;
    final count = _items.where((e) => e.packName == pack).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.choose('Delete Portrait Pack', '删除角色包')),
        content: Text(
          context.choose(
            'Remove "$pack" ($count portrait(s)) from the library?',
            '确定从图库中删除「$pack」（共 $count 套立绘与小人）吗？',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xffb44b4b)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.choose('Delete Pack', '删除该包')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    CampusAudio.playSoftTap();
    final updated =
        await CampusCustomPortraitService.removePortraitPackFromLibrary(pack);
    if (!mounted) return;
    setState(() {
      _items = updated;
      _selectedPack = null;
    });
  }

  Future<void> _clearLibrary() async {
    if (_importing || _items.isEmpty) return;
    final total = _items.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.choose('Clear Portrait Library', '清空立绘图库')),
        content: Text(
          context.choose(
            'Remove all $total portrait(s) from the library? Existing character saves are not removed.',
            '确定清空图库中的全部 $total 套立绘与小人吗？已应用到角色上的立绘需在人物簿中单独还原或清空。',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xffb44b4b)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.choose('Clear All', '确认清空')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    CampusAudio.playSoftTap();
    await CampusCustomPortraitService.clearPortraitLibrary();
    if (!mounted) return;
    setState(() {
      _items = const [];
      _selectedPack = null;
    });
  }

  List<String> get _packNames {
    final seen = <String>{};
    final result = <String>[];
    for (final item in _items) {
      final pack = item.packName?.trim();
      if (pack != null && pack.isNotEmpty && seen.add(pack)) {
        result.add(pack);
      }
    }
    return result;
  }

  List<CampusCustomPortrait> get _filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    return [
      for (final item in _items)
        if ((_selectedPack == null ||
                (_selectedPack!.isEmpty
                    ? (item.packName == null || item.packName!.trim().isEmpty)
                    : item.packName == _selectedPack)) &&
            (q.isEmpty ||
                (item.label?.toLowerCase().contains(q) ?? false) ||
                (item.packName?.toLowerCase().contains(q) ?? false) ||
                item.sourcePath
                    .split(RegExp(r'[/\\]'))
                    .last
                    .toLowerCase()
                    .contains(q)))
          item,
    ];
  }

  Widget _modeSegment(String label, bool? value) {
    final selected = _photoMode == value;
    return Expanded(
      child: Material(
        color: selected
            ? Color.lerp(surfaceCard, seafoam, 0.16)!
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: _importing
              ? null
              : () {
                  CampusAudio.playSoftTap();
                  setState(() => _photoMode = value);
                },
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: selected
                  ? Border.all(color: seafoam.withValues(alpha: 0.48))
                  : null,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Color.lerp(seafoam, gameInk, 0.25) : softInk,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('batch-portrait-library-page'),
      backgroundColor: surfaceCanvas,
      appBar: AppBar(
        backgroundColor: surfaceCanvas,
        surfaceTintColor: Colors.transparent,
        title: Text(
          context.choose('Portrait Library', '立绘图库'),
          style: campusHeading.copyWith(
            fontSize: 17.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _importing ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surfacePanel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderDefault),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 64,
                          child: Text(
                            context.choose('Mode:', '模式'),
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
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
                                _modeSegment(
                                  context.choose('Auto', '自动'),
                                  null,
                                ),
                                _modeSegment(
                                  context.choose('Art', '立绘'),
                                  false,
                                ),
                                _modeSegment(
                                  context.choose('Photo', '真人'),
                                  true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('batch-select-images-btn'),
                        style: FilledButton.styleFrom(
                          backgroundColor: seafoam,
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: _importing ? null : _pickAndBatchImport,
                        icon: const Icon(Icons.collections_outlined, size: 17),
                        label: Text(
                          context.choose(
                            'Select Multiple Images',
                            '多选图片批量导入',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        TextButton(
                          key: const ValueKey('portrait-pack-import'),
                          onPressed:
                              _loading || _importing ? null : _importPack,
                          child: Text(context.choose('Import Pack', '导入角色包')),
                        ),
                        TextButton(
                          key: const ValueKey('portrait-pack-export'),
                          onPressed: _loading ||
                                  _importing ||
                                  (_items.isEmpty &&
                                      widget.currentPortrait == null)
                              ? null
                              : _exportPack,
                          child: Text(context.choose('Create Pack', '制作角色包')),
                        ),
                        if (_selectedPack != null && _selectedPack!.isNotEmpty)
                          TextButton.icon(
                            key: const ValueKey('portrait-library-delete-pack'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xffb44b4b),
                            ),
                            onPressed: _loading || _importing
                                ? null
                                : _removeSelectedPack,
                            icon: const Icon(Icons.folder_delete_outlined,
                                size: 16),
                            label: Text(
                              context.choose('Delete Pack', '删除该包'),
                            ),
                          ),
                        if (_items.isNotEmpty)
                          TextButton.icon(
                            key: const ValueKey('portrait-library-clear-all'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xffb44b4b),
                            ),
                            onPressed:
                                _loading || _importing ? null : _clearLibrary,
                            icon: const Icon(Icons.delete_sweep_outlined,
                                size: 16),
                            label: Text(
                              context.choose('Clear Library', '清空图库'),
                            ),
                          ),
                      ],
                    ),
                    if (_items.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextField(
                        key: const ValueKey('portrait-library-search'),
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        style: const TextStyle(fontSize: 13, color: gameInk),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: surfaceCard,
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 18,
                            color: softInk,
                          ),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      size: 16),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                          hintText: context.choose(
                            'Search by name, tag, or pack (${_items.length})',
                            '按姓名、标签或角色包搜索（共 ${_items.length} 位）',
                          ),
                          hintStyle: const TextStyle(
                            color: softInk,
                            fontSize: 12.5,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: borderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: borderSubtle),
                          ),
                        ),
                      ),
                      if (_packNames.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  key: const ValueKey(
                                      'portrait-pack-filter-all'),
                                  label: Text(
                                    context.choose(
                                      'All (${_items.length})',
                                      '全部 (${_items.length})',
                                    ),
                                  ),
                                  selected: _selectedPack == null,
                                  onSelected: (_) =>
                                      setState(() => _selectedPack = null),
                                ),
                              ),
                              for (final pack in _packNames)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    key: ValueKey('portrait-pack-filter-$pack'),
                                    label: Text(
                                      '$pack (${_items.where((e) => e.packName == pack).length})',
                                    ),
                                    selected: _selectedPack == pack,
                                    onSelected: (_) =>
                                        setState(() => _selectedPack = pack),
                                  ),
                                ),
                              if (_items.any((e) =>
                                  e.packName == null ||
                                  e.packName!.trim().isEmpty))
                                ChoiceChip(
                                  key: const ValueKey(
                                      'portrait-pack-filter-ungrouped'),
                                  label: Text(
                                    context.choose(
                                      'Ungrouped (${_items.where((e) => e.packName == null || e.packName!.trim().isEmpty).length})',
                                      '未分组 (${_items.where((e) => e.packName == null || e.packName!.trim().isEmpty).length})',
                                    ),
                                  ),
                                  selected: _selectedPack == '',
                                  onSelected: (_) =>
                                      setState(() => _selectedPack = ''),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                    if (_importing) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _totalCount > 0
                              ? (_doneCount / _totalCount).clamp(0.0, 1.0)
                              : null,
                          color: seafoam,
                          backgroundColor: borderSubtle,
                          minHeight: 5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (_totalCount > 0)
                        Text(
                          context.choose(
                            'Processing $_doneCount / $_totalCount...',
                            '正在生成小人与配色 $_doneCount / $_totalCount...',
                          ),
                          style:
                              const TextStyle(color: softInk, fontSize: 11.5),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.photo_library_outlined,
                                  size: 40,
                                  color: softInk,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  context.choose(
                                    'No saved portraits yet',
                                    '图库里还没有已导入的图片',
                                  ),
                                  style: const TextStyle(
                                    color: gameInk,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  context.choose(
                                    'Pick multiple anime portraits or real photos to auto-crop, extract palettes, and generate matching chibis.',
                                    '支持一次多选立绘或真人照片，自动裁切头像与半身、提取配色并生成对应小人。',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _filteredItems.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(28),
                                child: Text(
                                  context.choose(
                                    'No portraits match this filter.',
                                    '没有符合搜索或分组条件的立绘。',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            )
                          : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.80,
                          ),
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            final accent = item.paletteColors.isNotEmpty
                                ? Color(item.paletteColors.first)
                                : seafoam;
                            final canRecrop = item.sourcePath.isNotEmpty &&
                                File(item.sourcePath).existsSync();
                            return Material(
                              color: surfacePanel,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: _importing
                                    ? null
                                    : () {
                                        CampusAudio.playSoftTap();
                                        Navigator.of(context).pop(item);
                                      },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Color.lerp(
                                        borderDefault,
                                        accent,
                                        0.35,
                                      )!,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      if (item.label case final label?)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 4),
                                          child: Tooltip(
                                            message: item.packName == null
                                                ? label
                                                : '${item.packName} · $label',
                                            child: Text(label,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                          ),
                                        ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Image(
                                                  image: CampusPortraitImage(
                                                    File(item.avatarPath),
                                                  ),
                                                  fit: BoxFit.cover,
                                                  height: double.infinity,
                                                  errorBuilder: (_, __, ___) =>
                                                      const Center(
                                                    child: Icon(
                                                      Icons
                                                          .broken_image_outlined,
                                                      size: 20,
                                                      color: softInk,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: surfaceCard,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: borderSubtle,
                                                  ),
                                                ),
                                                alignment: Alignment.center,
                                                child:
                                                    CampusPlayerSpritePreview(
                                                  appearance:
                                                      const CampusAppearance(),
                                                  spriteOverride:
                                                      item.generatedSprite,
                                                  size: 62,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          for (final c
                                              in item.paletteColors.take(3))
                                            Container(
                                              width: 11,
                                              height: 11,
                                              margin: const EdgeInsets.only(
                                                right: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Color(c),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: surfaceCard,
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                          const Spacer(),
                                          if (canRecrop)
                                            InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              onTap: () => _recropItem(item),
                                              child: const Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Icon(
                                                  Icons.crop_rounded,
                                                  size: 16,
                                                  color: softInk,
                                                ),
                                              ),
                                            ),
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            onTap: () => _removeItem(item),
                                            child: const Padding(
                                              padding: EdgeInsets.all(4),
                                              child: Icon(
                                                Icons.delete_outline_rounded,
                                                size: 16,
                                                color: softInk,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Color.lerp(
                                              accent,
                                              gameInk,
                                              0.25,
                                            ),
                                            backgroundColor: surfaceCard,
                                            side: BorderSide(
                                              color: accent.withValues(
                                                alpha: 0.45,
                                              ),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4,
                                            ),
                                            minimumSize: const Size(0, 30),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          onPressed: _importing
                                              ? null
                                              : () {
                                                  CampusAudio.playSoftTap();
                                                  Navigator.of(context)
                                                      .pop(item);
                                                },
                                          child: Text(
                                            context.choose('Apply', '应用'),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortraitPackDialog extends StatefulWidget {
  const _PortraitPackDialog({required this.choices, required this.current});

  final List<CampusCustomPortrait> choices;
  final CampusCustomPortrait? current;

  @override
  State<_PortraitPackDialog> createState() => _PortraitPackDialogState();
}

class _PortraitPackDialogState extends State<_PortraitPackDialog> {
  final _names = <int, String>{};
  late final _selected = <int>{if (widget.current != null) 0};
  String _name = '';

  String _defaultLabel(int index) => widget.choices[index].label ??
      context.choose('Character ${index + 1}', '角色 ${index + 1}');

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(context.choose('Create Portrait Pack', '制作角色包')),
        content: SizedBox(
          width: 340,
          height: math.min(400.0, 78.0 + widget.choices.length * 54),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: context.choose('Pack name', '角色包名称'),
                  counterText: '',
                ),
                onChanged: (value) => setState(() => _name = value.trim()),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: widget.choices.length,
                  itemBuilder: (context, index) {
                    final item = widget.choices[index];
                    final selected = _selected.contains(index);
                    final label = _defaultLabel(index);
                    return Row(
                      children: [
                        Checkbox(
                          semanticLabel: label,
                          value: selected,
                          onChanged: !selected &&
                                  _selected.length >=
                                      CampusPortraitPack.maxEntries
                              ? null
                              : (value) => setState(() {
                                    if (value == true) {
                                      _selected.add(index);
                                    } else {
                                      _selected.remove(index);
                                    }
                                  }),
                        ),
                        Image(
                          image: CampusPortraitImage(File(item.avatarPath)),
                          width: 36,
                          height: 36,
                          errorBuilder: (_, __, ___) => const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 20,
                              color: softInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: selected
                              ? TextFormField(
                                  key: ValueKey(index),
                                  initialValue: _names[index] ?? label,
                                  maxLength: 80,
                                  decoration: InputDecoration(
                                    labelText: context.choose(
                                        'Character name', '角色名称'),
                                    counterText: '',
                                  ),
                                  onChanged: (value) =>
                                      _names[index] = value.trim(),
                                )
                              : Text(label,
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            onPressed: _name.isEmpty || _selected.isEmpty
                ? null
                : () => Navigator.pop(context, (
                      _name,
                      [
                        for (final i in _selected)
                          widget.choices[i].copyWith(
                            label: _names[i]?.isNotEmpty == true
                                ? _names[i]
                                : _defaultLabel(i),
                          ),
                      ],
                    )),
            child: Text(context.choose('Save Pack', '保存角色包')),
          ),
        ],
      );
}
