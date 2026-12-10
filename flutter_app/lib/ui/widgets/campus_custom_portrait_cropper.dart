import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';

/// Opens the platform image picker (or directly re-opens [existingSourcePath]
/// for re-cropping) and launches the interactive dual-crop + auto-palette page.
Future<CampusCustomPortrait?> showCampusCustomPortraitImporter(
  BuildContext context, {
  String? existingSourcePath,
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
  return Navigator.of(context).push<CampusCustomPortrait>(
    MaterialPageRoute<CampusCustomPortrait>(
      fullscreenDialog: true,
      builder: (_) => CampusCustomPortraitCropperPage(
        initialSourcePath: sourcePath!,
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
  });

  final CampusAppearance appearance;
  final ValueChanged<CampusAppearance> onChanged;
  final bool compact;

  Future<void> _importOrRecrop(
    BuildContext context, {
    String? existingSourcePath,
  }) async {
    CampusAudio.playSoftTap();
    final result = await showCampusCustomPortraitImporter(
      context,
      existingSourcePath: existingSourcePath,
    );
    if (result != null) {
      onChanged(appearance.withCustomPortrait(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final custom = appearance.customPortrait;
    final hasCustom = custom != null && custom.isValid;
    final palette = hasCustom && custom.paletteColors.length >= 3
        ? [for (final c in custom.paletteColors.take(3)) Color(c)]
        : const <Color>[];
    final accent = palette.isNotEmpty ? palette.first : seafoam;

    if (!hasCustom) {
      return Container(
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
                      'Import custom portrait',
                      '导入自定义立绘',
                    ),
                    style: const TextStyle(
                      color: gameInk,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    context.choose(
                      'Crop avatar & bust, auto-match UI palette',
                      '截取头像与胸部半身，自动生成主题配色排版',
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
            const SizedBox(width: 8),
            OutlinedButton(
              key: const ValueKey('custom-portrait-import-btn'),
              style: OutlinedButton.styleFrom(
                foregroundColor: seafoam,
                side: BorderSide(color: seafoam.withValues(alpha: 0.55)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => _importOrRecrop(context),
              child: Text(
                context.choose('Import', '导入'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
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
                label: context.choose('Replace', '更换立绘'),
                accent: accent,
                onPressed: () => _importOrRecrop(context),
              ),
              _EditorialMiniButton(
                key: const ValueKey('custom-portrait-reset-btn'),
                icon: Icons.restart_alt_rounded,
                label: context.choose('Reset default', '恢复默认'),
                accent: softInk,
                onPressed: () {
                  CampusAudio.playSoftTap();
                  onChanged(appearance.clearCustomPortrait());
                },
              ),
            ],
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

  static _CropBoxState initialFor(
    ui.Image image, {
    required double aspect,
    required double defaultZoom,
    required double verticalBias,
  }) {
    final state = _CropBoxState(
      aspect: aspect,
      zoom: defaultZoom,
      centerX: image.width * 0.5,
      centerY: image.height * verticalBias,
    );
    state.clampTo(image);
    return state;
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
    zoom = zoom.clamp(1.0, 4.0);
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
  });

  final String initialSourcePath;

  @override
  State<CampusCustomPortraitCropperPage> createState() =>
      _CampusCustomPortraitCropperPageState();
}

class _CampusCustomPortraitCropperPageState
    extends State<CampusCustomPortraitCropperPage> {
  static const double _avatarAspect = 1.0;
  static const double _bustAspect = CampusCustomPortraitService.bustAspectRatio;

  late String _sourcePath = widget.initialSourcePath;
  ui.Image? _image;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  int _activeTab = 0; // 0: Avatar (1:1), 1: Bust (3:4)
  _CropBoxState? _avatarCrop;
  _CropBoxState? _bustCrop;
  List<int> _paletteColors =
      CampusCustomPortraitService.defaultEditorialPalette;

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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final decoded =
          await CampusCustomPortraitService.decodeImageFromFile(path);
      final avatar = _CropBoxState.initialFor(
        decoded,
        aspect: _avatarAspect,
        defaultZoom: decoded.height > decoded.width * 1.15 ? 1.35 : 1.08,
        verticalBias: 0.28,
      );
      final bust = _CropBoxState.initialFor(
        decoded,
        aspect: _bustAspect,
        defaultZoom: 1.04,
        verticalBias: 0.36,
      );
      final palette = await CampusCustomPortraitService.extractEditorialPalette(
        decoded,
        focusRect: bust.srcRect(decoded),
      );
      if (!mounted) {
        decoded.dispose();
        return;
      }
      _image?.dispose();
      setState(() {
        _sourcePath = path;
        _image = decoded;
        _avatarCrop = avatar;
        _bustCrop = bust;
        _paletteColors = palette;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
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
    final bust = _bustCrop;
    if (img == null || bust == null) return;
    CampusAudio.playSoftTap();
    final palette = await CampusCustomPortraitService.extractEditorialPalette(
      img,
      focusRect: bust.srcRect(img),
    );
    if (!mounted) return;
    setState(() => _paletteColors = palette);
  }

  void _resetCurrentCrop() {
    final img = _image;
    if (img == null) return;
    CampusAudio.playSoftTap();
    setState(() {
      if (_activeTab == 0) {
        _avatarCrop = _CropBoxState.initialFor(
          img,
          aspect: _avatarAspect,
          defaultZoom: img.height > img.width * 1.15 ? 1.35 : 1.08,
          verticalBias: 0.28,
        );
      } else {
        _bustCrop = _CropBoxState.initialFor(
          img,
          aspect: _bustAspect,
          defaultZoom: 1.04,
          verticalBias: 0.36,
        );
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
        crop.zoom = (_gestureStartZoom * details.scale).clamp(1.0, 4.0);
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
      final bustRect = bust.srcRect(img);
      final palette = await CampusCustomPortraitService.extractEditorialPalette(
        img,
        focusRect: bustRect,
      );
      final saved = await CampusCustomPortraitService.exportCroppedPortrait(
        sourceImage: img,
        sourcePath: _sourcePath,
        avatarSrcRect: avatar.srcRect(img),
        bustSrcRect: bustRect,
        paletteColors: palette,
      );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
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
                              fontWeight: FontWeight.w500,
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
                                  max: 4.0,
                                  value: (crop?.zoom ?? 1.0).clamp(1.0, 4.0),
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
                      // Live Avatar + Bust + Editorial 3-Color Theme Card Preview
                      _EditorialThemePreviewCard(
                        image: _image!,
                        avatarSrcRect: _avatarCrop!.srcRect(_image!),
                        bustSrcRect: _bustCrop!.srcRect(_image!),
                        primary: primary,
                        secondary: secondary,
                        highlight: highlight,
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
                  onPressed:
                      _loading || _saving || _image == null ? null : _confirmAndSave,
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
    required this.primary,
    required this.secondary,
    required this.highlight,
    required this.onResample,
  });

  final ui.Image image;
  final Rect avatarSrcRect;
  final Rect bustSrcRect;
  final Color primary;
  final Color secondary;
  final Color highlight;
  final VoidCallback onResample;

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
                    'Live Preview & Auto Editorial Palette',
                    '实时预览与自动生成配色排版',
                  ),
                  style: TextStyle(
                    color: deepAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: deepAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onResample,
                icon: const Icon(Icons.palette_outlined, size: 14),
                label: Text(
                  context.choose('Re-sample', '按裁切重取色'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar 1:1 preview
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
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.choose('Avatar 1:1', '头像 1:1'),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              // Bust 3:4 preview
              Column(
                children: [
                  Container(
                    width: 66,
                    height: 88,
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
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.choose('Bust 3:4', '胸部半身'),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Swatches + mini editorial layout mockup
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SwatchPill(
                            color: primary,
                            label: context.choose('Primary', '主色'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SwatchPill(
                            color: secondary,
                            label: context.choose('Accent', '辅色'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SwatchPill(
                            color: highlight,
                            label: context.choose('Glow', '高光'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color.lerp(surfaceCard, primary, 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Color.lerp(borderSubtle, primary, 0.30)!,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.choose(
                              'Card & Ending Layout Preview',
                              '主界面卡片与结局报告联动预览',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: gameInk,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            width: 48,
                            height: 1.5,
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            color: primary.withValues(alpha: 0.48),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: secondary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: secondary.withValues(alpha: 0.36),
                                  ),
                                ),
                                child: Text(
                                  context.choose('HUD & FX', '界面与特效'),
                                  style: TextStyle(
                                    color: Color.lerp(secondary, gameInk, 0.32),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: highlight.withValues(alpha: 0.24),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  context.choose('Ending Card', '结局长图'),
                                  style: TextStyle(
                                    color: deepAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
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
            ],
          ),
        ],
      ),
    );
  }
}

class _SwatchPill extends StatelessWidget {
  const _SwatchPill({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: gameInk.withValues(alpha: 0.14),
                width: 0.8,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: gameInk,
                fontSize: 10.5,
                fontWeight: FontWeight.w400,
              ),
            ),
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
  });

  final ui.Image image;
  final Rect srcRect;
  final Rect frameRect;
  final Color accent;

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
      Paint()..filterQuality = FilterQuality.medium,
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
      old.accent != accent;
}

class _CroppedThumbPainter extends CustomPainter {
  const _CroppedThumbPainter({
    required this.image,
    required this.srcRect,
  });

  final ui.Image image;
  final Rect srcRect;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      srcRect,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_CroppedThumbPainter old) =>
      old.image != image || old.srcRect != srcRect;
}
