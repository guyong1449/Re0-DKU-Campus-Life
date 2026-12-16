import 'dart:convert';
import 'dart:io' as io show Process;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../platform/browser_files.dart';
import '../../platform/portrait_io.dart';
import '../models/campus_actor_profile.dart';
import '../models/campus_appearance.dart';
import 'campus_photo_outfit.dart';
import 'campus_photo_white_balance.dart';
import 'campus_portrait_pack.dart';

enum CampusFaceLighting { front, side, back, unknown }

enum CampusFaceSkinRegion { face, leftCheek, rightCheek, forehead }

/// Image-normalized landmarks and sampled features from the local detector.
class CampusPortraitFeatures {
  const CampusPortraitFeatures({
    required this.face,
    this.skin,
    this.cheekTones,
    this.litSkin,
    this.foreheadSkin,
    this.faceLighting,
    this.skinRegion,
    this.hair,
    this.iris,
    this.clothesColor,
    this.hairStyle,
    this.hasExtendedHair,
    this.glasses,
    this.facialHair,
  });

  final Rect face;
  final int? skin;
  final (int, int)? cheekTones;
  final int? litSkin;
  final int? foreheadSkin;
  final CampusFaceLighting? faceLighting;
  final CampusFaceSkinRegion? skinRegion;
  final int? hair;
  final int? iris;
  final int? clothesColor;
  final String? hairStyle;
  final bool? hasExtendedHair;
  final bool? glasses;
  final CampusFacialHair? facialHair;

  Rect faceIn(ui.Image image) => Rect.fromLTRB(
        face.left * image.width,
        face.top * image.height,
        face.right * image.width,
        face.bottom * image.height,
      );
}

/// Handles importing custom portrait images, extracting a flat-editorial
/// 3-color palette on warm paper (#FFFAF2), and exporting cropped PNGs to
/// persistent app storage without third-party plugins.
class CampusCustomPortraitService {
  static const _importChannel = MethodChannel('edu.dku.cs306/portrait-import');
  static const _storageChannel = MethodChannel('edu.dku.cs306/storage');
  static Future<void> _libraryPending = Future<void>.value();
  static Directory? testStorageDirectoryOverride;
  static int _exportSequence = 0;

  static Future<T> _updateLibrary<T>(Future<T> Function() update) {
    final next = _libraryPending.then((_) => update());
    _libraryPending = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  static const int avatarOutputSize = 512;
  static const int bustOutputWidth = 600;
  static const int bustOutputHeight = 800;
  static const double bustAspectRatio = bustOutputWidth / bustOutputHeight;

  static const List<int> defaultEditorialPalette = <int>[
    0xff3c7a62, // Calm sage-pine primary
    0xff5a8aa8, // Muted slate-blue secondary
    0xffd9a76a, // Soft warm amber highlight
  ];

  /// Resolves a persistent directory for storing imported and cropped portraits.
  static Future<Directory> resolveStorageDirectory() async {
    final testOverride = testStorageDirectoryOverride;
    if (testOverride != null) {
      if (!testOverride.existsSync()) {
        await testOverride.create(recursive: true);
      }
      return testOverride;
    }
    if (kIsWeb) return Directory('/portraits');
    String? basePath;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        basePath = await _storageChannel.invokeMethod<String>('filesDirectory');
      } catch (_) {
        basePath = null;
      }
    }
    if (basePath == null || basePath.isEmpty) {
      final env = Platform.environment;
      if (!kIsWeb && Platform.isWindows) {
        final appData = env['LOCALAPPDATA'] ?? env['APPDATA'];
        if (appData != null && appData.isNotEmpty) {
          basePath = '$appData${Platform.pathSeparator}dku_amcs_os_simulator';
        }
      } else {
        final home = env['HOME'];
        if (home != null && home.isNotEmpty) {
          basePath = '$home${Platform.pathSeparator}.dku_amcs_os_simulator';
        }
      }
    }
    basePath ??= Directory.systemTemp.path;
    final dir = Directory(
      '$basePath${Platform.pathSeparator}custom_portraits',
    );
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  // A cancelled crop or a chibi-only preview should not leave a permanent
  // source image. Keep at most the latest picker result of each kind.
  static Directory? _singleSelection;
  static Directory? _batchSelection;

  static Future<List<String>> _pickBrowserImages({required bool multiple}) async {
    final files = await pickBrowserFiles(
      accept: 'image/*',
      maxBytes: 16 * 1024 * 1024,
      maxFiles: multiple ? CampusPortraitPack.maxEntries : 1,
    );
    if (files.isEmpty) return const [];
    final dir = await Directory.systemTemp.createTemp('pick_');
    final paths = <String>[];
    try {
      for (final file in files) {
        if (file.bytes.isEmpty) continue;
        final name = file.name.replaceAll(RegExp(r'[\x00-\x1f/\\:*?"<>|]'), '_');
        final path = '${dir.path}/${paths.length}_$name';
        await File(path).writeAsBytes(file.bytes);
        paths.add(path);
      }
      if (paths.isEmpty) throw const FormatException('Empty image.');
      final previous = multiple ? _batchSelection : _singleSelection;
      if (previous != null) await previous.delete(recursive: true);
      if (multiple) {
        _batchSelection = dir;
      } else {
        _singleSelection = dir;
      }
      return paths;
    } catch (_) {
      await dir.delete(recursive: true);
      rethrow;
    }
  }

  static Future<String> _retainSource(String path) async {
    if (!kIsWeb || !path.startsWith('${Directory.systemTemp.path}/')) {
      return path;
    }
    return _copyIntoStorage(path, suffix: '_${_exportSequence++}');
  }

  /// Opens the platform image picker and copies the chosen file into persistent
  /// storage. Returns `null` if the user cancels.
  static Future<String?> pickImageFile() async {
    if (kIsWeb) {
      final paths = await _pickBrowserImages(multiple: false);
      return paths.isEmpty ? null : paths.single;
    }
    if (Platform.isAndroid) {
      final picked = await _importChannel.invokeMethod<String>('pickImage');
      if (picked == null || picked.isEmpty) return null;
      return picked;
    }
    if (Platform.isWindows) {
      final picked = await _pickImageWindows();
      if (picked == null || picked.isEmpty) return null;
      return _copyIntoStorage(picked);
    }
    throw UnsupportedError(
      'Image import is supported on Android and Windows desktop.',
    );
  }

  /// Opens the platform image picker in multi-select mode and copies all
  /// chosen images into persistent storage.
  static Future<List<String>> pickMultipleImageFiles() async {
    if (kIsWeb) {
      return _pickBrowserImages(multiple: true);
    }
    if (Platform.isAndroid) {
      try {
        final raw = await _importChannel.invokeMethod<List<Object?>>(
          'pickMultipleImages',
        );
        if (raw == null) return const [];
        return [
          for (final item in raw)
            if (item is String && item.isNotEmpty) item,
        ];
      } on MissingPluginException {
        final single = await pickImageFile();
        return single == null ? const [] : [single];
      }
    }
    if (Platform.isWindows) {
      final picked = await _pickMultipleImagesWindows();
      if (picked.isEmpty) return const [];
      final copied = <String>[];
      for (var i = 0; i < picked.length; i++) {
        copied.add(await _copyIntoStorage(picked[i], suffix: '_$i'));
      }
      return copied;
    }
    throw UnsupportedError(
      'Image import is supported on Android and Windows desktop.',
    );
  }

  static Future<List<String>> _pickMultipleImagesWindows() async {
    const script = r'''
Add-Type -AssemblyName System.Windows.Forms
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$dialog = New-Object System.Windows.Forms.OpenFileDialog
$dialog.Title = "Select Portrait or Photo Images"
$dialog.Filter = "Image Files (*.png;*.jpg;*.jpeg;*.webp;*.bmp)|*.png;*.jpg;*.jpeg;*.webp;*.bmp|All Files (*.*)|*.*"
$dialog.Multiselect = $true
if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  foreach ($f in $dialog.FileNames) { Write-Output $f }
}
''';
    final result = await io.Process.run(
      'powershell',
      ['-NoProfile', '-STA', '-Command', script],
    );
    if (result.exitCode != 0) {
      final err = (result.stderr ?? '').toString().trim();
      throw StateError(
        err.isEmpty ? 'Could not open Windows file picker.' : err,
      );
    }
    final selected = (result.stdout ?? '').toString().trim();
    if (selected.isEmpty) return const [];
    return selected
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && File(line).existsSync())
        .toList(growable: false);
  }

  static Future<String?> _pickImageWindows() async {
    const script = r'''
Add-Type -AssemblyName System.Windows.Forms
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$dialog = New-Object System.Windows.Forms.OpenFileDialog
$dialog.Title = "Select Portrait Image"
$dialog.Filter = "Image Files (*.png;*.jpg;*.jpeg;*.webp;*.bmp)|*.png;*.jpg;*.jpeg;*.webp;*.bmp|All Files (*.*)|*.*"
$dialog.Multiselect = $false
if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  Write-Output $dialog.FileName
}
''';
    final result = await io.Process.run(
      'powershell',
      ['-NoProfile', '-STA', '-Command', script],
    );
    if (result.exitCode != 0) {
      final err = (result.stderr ?? '').toString().trim();
      throw StateError(
        err.isEmpty ? 'Could not open Windows file picker.' : err,
      );
    }
    final selected = (result.stdout ?? '').toString().trim();
    if (selected.isEmpty) return null;
    final lines = selected
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.isEmpty ? null : lines.last;
  }

  static Future<String?> _pickPackWindows({required bool save}) async {
    final kind = save ? 'SaveFileDialog' : 'OpenFileDialog';
    final script = '''
Add-Type -AssemblyName System.Windows.Forms
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
\$dialog = New-Object System.Windows.Forms.$kind
\$dialog.Filter = "Campus Portrait Pack (*.campuspack)|*.campuspack"
\$dialog.DefaultExt = "campuspack"
\$dialog.AddExtension = \$true
if (\$dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  Write-Output \$dialog.FileName
}
''';
    final result = await io.Process.run(
      'powershell',
      ['-NoProfile', '-STA', '-Command', script],
      stdoutEncoding: utf8,
    );
    if (result.exitCode != 0) throw StateError('Could not open file picker.');
    final path = (result.stdout as String).trim();
    return path.isEmpty ? null : path;
  }

  static Future<int?> pickAndImportPortraitPack() async {
    if (kIsWeb) {
      final bytes = await pickBrowserFile(
        accept: '.${CampusPortraitPack.extension}',
        maxBytes: CampusPortraitPack.maxBytes,
      );
      if (bytes == null) return null;
      final dir = await Directory.systemTemp.createTemp('pack_');
      try {
        final file = File('${dir.path}/import.campuspack');
        await file.writeAsBytes(bytes);
        return await importPortraitPack(file);
      } finally {
        await dir.delete(recursive: true);
      }
    }
    if (Platform.isWindows) {
      final path = await _pickPackWindows(save: false);
      return path == null ? null : importPortraitPack(File(path));
    }
    if (Platform.isAndroid) {
      final path =
          await _importChannel.invokeMethod<String>('pickPortraitPack');
      if (path == null) return null;
      final file = File(path);
      try {
        return await importPortraitPack(file);
      } finally {
        if (await file.exists()) await file.delete();
      }
    }
    throw UnsupportedError(
        'Portrait packs are supported on Android and Windows.');
  }

  static Future<bool> savePortraitPack({
    required String name,
    required List<CampusCustomPortrait> portraits,
  }) async {
    if (!kIsWeb && !Platform.isWindows && !Platform.isAndroid) {
      throw UnsupportedError(
          'Portrait packs are supported on Android and Windows.');
    }
    final dir = await Directory.systemTemp.createTemp('cs306-portrait-pack-');
    try {
      final file =
          File('${dir.path}${Platform.pathSeparator}portraits.campuspack');
      await CampusPortraitPack.write(file, name: name, portraits: portraits);
      final fileName = '${name.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')}.campuspack';
      if (kIsWeb) {
        downloadBrowserFile(await file.readAsBytes(), fileName, 'application/octet-stream');
        return true;
      }
      if (Platform.isWindows) {
        final path = await _pickPackWindows(save: true);
        if (path == null) return false;
        await file.copy(path);
        return true;
      }
      return await _importChannel.invokeMethod<bool>('savePortraitPack', {
            'path': file.path,
            'name': fileName,
          }) ??
          false;
    } finally {
      await dir.delete(recursive: true);
    }
  }

  static Future<String> _copyIntoStorage(
    String sourcePath, {
    String suffix = '',
  }) async {
    final source = File(sourcePath);
    if (!source.existsSync()) {
      throw FileSystemException('Selected image was not found.', sourcePath);
    }
    final dir = await resolveStorageDirectory();
    final lower = sourcePath.toLowerCase();
    final ext = lower.endsWith('.jpg') || lower.endsWith('.jpeg')
        ? 'jpg'
        : lower.endsWith('.webp')
            ? 'webp'
            : lower.endsWith('.bmp')
                ? 'bmp'
                : 'png';
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final destPath =
        '${dir.path}${Platform.pathSeparator}source_$stamp$suffix.$ext';
    await source.copy(destPath);
    return destPath;
  }

  /// Decodes a local image file into a [ui.Image] for interactive cropping and
  /// pixel color sampling.
  static Future<ui.Image> decodeImageFromFile(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      throw FileSystemException('Image file does not exist.', path);
    }
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      final frame = await codec.getNextFrame();
      return frame.image;
    } finally {
      codec.dispose();
    }
  }

  static Future<CampusPortraitFeatures?> analyzePortrait(
    ui.Image image, {
    required bool photoMode,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      final longSide = math.max(image.width, image.height);
      final scale = math.min(1.0, 960 / longSide);
      final source =
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
      final bytes = await _renderCroppedPng(
        image,
        source,
        math.max(1, (image.width * scale).round()),
        math.max(1, (image.height * scale).round()),
      );
      final raw = await _importChannel.invokeMapMethod<String, Object?>(
        'analyzePortrait',
        {'image': bytes, 'photo': photoMode},
      );
      final box = raw?['face'];
      if (box is! List<Object?> ||
          box.length != 4 ||
          box.any((v) => v is! num)) {
        return null;
      }
      final face = Rect.fromLTRB(
        (box[0] as num).toDouble(),
        (box[1] as num).toDouble(),
        (box[2] as num).toDouble(),
        (box[3] as num).toDouble(),
      );
      if (!face.isFinite || face.isEmpty) return null;
      final cheekTones = switch (raw?['cheeks']) {
        [final int first, final int second] => (first, second),
        _ => null,
      };
      return CampusPortraitFeatures(
        face: face,
        skin: raw?['skin'] as int?,
        cheekTones: cheekTones,
        litSkin: raw?['litSkin'] as int?,
        foreheadSkin: raw?['foreheadSkin'] as int?,
        faceLighting: CampusFaceLighting.values.asNameMap()[raw?['faceLighting']],
        skinRegion: CampusFaceSkinRegion.values.asNameMap()[raw?['skinRegion']],
        hair: raw?['hair'] as int?,
        iris: raw?['iris'] as int?,
        clothesColor: raw?['clothesColor'] as int?,
        hairStyle: raw?['hairStyle'] as String?,
        hasExtendedHair: raw?['hasExtendedHair'] as bool?,
        glasses: raw?['glasses'] as bool?,
        facialHair: CampusFacialHair.values.asNameMap()[raw?['facialHair']],
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Renders [srcRect] from [source] to a PNG of [targetWidth] x [targetHeight].
  static Future<Uint8List> _renderCroppedPng(
    ui.Image source,
    Rect srcRect,
    int targetWidth,
    int targetHeight, {
    CampusPhotoWhiteBalance whiteBalance = CampusPhotoWhiteBalance.identity,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble()),
    );
    final dstRect =
        Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble());
    final paint = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.high
      ..colorFilter = whiteBalance.filter;
    canvas.drawImageRect(source, srcRect, dstRect, paint);
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(targetWidth, targetHeight);
    try {
      final byteData =
          await rendered.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Failed to encode cropped PNG image.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      rendered.dispose();
      picture.dispose();
    }
  }

  /// Exports both the 1:1 avatar PNG and 3:4 bust PNG to persistent app storage
  /// and returns a ready-to-save [CampusCustomPortrait].
  static Future<CampusCustomPortrait> exportCroppedPortrait({
    required ui.Image sourceImage,
    required String sourcePath,
    required Rect avatarSrcRect,
    required Rect bustSrcRect,
    required List<int> paletteColors,
    CampusSpriteCustomization? generatedSprite,
    CampusPhotoWhiteBalance whiteBalance = CampusPhotoWhiteBalance.identity,
  }) async {
    final dir = await resolveStorageDirectory();
    final stamp = '${DateTime.now().millisecondsSinceEpoch}_${_exportSequence++}';
    final avatarPath = '${dir.path}${Platform.pathSeparator}avatar_$stamp.png';
    final bustPath = '${dir.path}${Platform.pathSeparator}bust_$stamp.png';

    final clampedAvatar = _clampSrcRect(avatarSrcRect, sourceImage);
    final clampedBust = _clampSrcRect(bustSrcRect, sourceImage);

    final avatarBytes = await _renderCroppedPng(
      sourceImage,
      clampedAvatar,
      avatarOutputSize,
      avatarOutputSize,
      whiteBalance: whiteBalance,
    );
    final bustBytes = await _renderCroppedPng(
      sourceImage,
      clampedBust,
      bustOutputWidth,
      bustOutputHeight,
      whiteBalance: whiteBalance,
    );

    final normalizedPalette = paletteColors.length >= 3
        ? List<int>.unmodifiable(paletteColors.take(3))
        : defaultEditorialPalette;

    final sprite = generatedSprite ??
        await generateSpriteFromImage(
          sourceImage,
          avatarRect: clampedAvatar,
          bustRect: clampedBust,
          editorialPalette: normalizedPalette,
          whiteBalance: whiteBalance,
        );

    final avatar = File(avatarPath);
    final bust = File(bustPath);
    final String savedSource;
    try {
      await avatar.writeAsBytes(avatarBytes, flush: true);
      await bust.writeAsBytes(bustBytes, flush: true);
      savedSource = await _retainSource(sourcePath);
    } catch (_) {
      if (await avatar.exists()) await avatar.delete();
      if (await bust.exists()) await bust.delete();
      rethrow;
    }
    return CampusCustomPortrait(
      avatarPath: avatarPath,
      bustPath: bustPath,
      sourcePath: savedSource,
      paletteColors: normalizedPalette,
      generatedSprite: sprite,
    );
  }

  static Rect _clampSrcRect(Rect rect, ui.Image image) {
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    final left = rect.left.clamp(0.0, math.max(0.0, imgW - 1.0)).toDouble();
    final top = rect.top.clamp(0.0, math.max(0.0, imgH - 1.0)).toDouble();
    final right = rect.right.clamp(left + 1.0, imgW).toDouble();
    final bottom = rect.bottom.clamp(top + 1.0, imgH).toDouble();
    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// Downsamples [image] (or its [focusRect]) to 64x64 RGBA, filters out
  /// transparent pixels, pure white/black backgrounds, and low-saturation gray
  /// noise, clusters chromatic pixels across 24 hue buckets, and calibrates a
  /// flat-editorial 3-color triad `[primary, secondary, highlight]` suitable
  /// for warm paper (`#FFFAF2`).
  static Future<List<int>> extractEditorialPalette(
    ui.Image image, {
    Rect? focusRect,
    CampusPhotoWhiteBalance whiteBalance = CampusPhotoWhiteBalance.identity,
  }) async {
    const sampleSize = 64;
    final src = focusRect != null
        ? _clampSrcRect(focusRect, image)
        : Rect.fromLTWH(
            0,
            0,
            image.width.toDouble(),
            image.height.toDouble(),
          );
    final bytes = await _sampleRgba(
      image,
      src,
      sampleSize,
      sampleSize,
      whiteBalance: whiteBalance,
    );
    if (bytes == null) return defaultEditorialPalette;
    const bucketCount = 24;
    final weights = List<double>.filled(bucketCount, 0.0);
    final sinSums = List<double>.filled(bucketCount, 0.0);
    final cosSums = List<double>.filled(bucketCount, 0.0);
    final satSums = List<double>.filled(bucketCount, 0.0);
    final lightSums = List<double>.filled(bucketCount, 0.0);

    for (var i = 0; i + 3 < bytes.length; i += 4) {
      final a = bytes[i + 3];
      if (a < 96) continue;
      final r = bytes[i];
      final g = bytes[i + 1];
      final b = bytes[i + 2];
      final hsl = HSLColor.fromColor(Color.fromARGB(255, r, g, b));
      // Filter pure white/black backgrounds and low-saturation gray noise.
      if (hsl.lightness > 0.92 || hsl.lightness < 0.08) continue;
      if (hsl.saturation < 0.14) continue;

      final bucket = ((hsl.hue / 360.0) * bucketCount).floor() % bucketCount;
      final midToneBonus =
          (1.0 - (hsl.lightness - 0.52).abs() * 1.15).clamp(0.20, 1.0);
      final weight = (0.35 + hsl.saturation * 0.95) * midToneBonus;
      final rad = hsl.hue * math.pi / 180.0;
      weights[bucket] += weight;
      sinSums[bucket] += math.sin(rad) * weight;
      cosSums[bucket] += math.cos(rad) * weight;
      satSums[bucket] += hsl.saturation * weight;
      lightSums[bucket] += hsl.lightness * weight;
    }

    final ranked = <int>[
      for (var i = 0; i < bucketCount; i++)
        if (weights[i] > 0) i,
    ]..sort((a, b) => weights[b].compareTo(weights[a]));

    if (ranked.isEmpty) {
      return defaultEditorialPalette;
    }

    HSLColor bucketColor(int idx) {
      final w = weights[idx];
      var hue = math.atan2(sinSums[idx], cosSums[idx]) * 180.0 / math.pi;
      if (hue < 0) hue += 360.0;
      final sat = (satSums[idx] / w).clamp(0.0, 1.0);
      final light = (lightSums[idx] / w).clamp(0.0, 1.0);
      return HSLColor.fromAHSL(1.0, hue, sat, light);
    }

    double hueDistance(double h1, double h2) {
      final d = (h1 - h2).abs() % 360.0;
      return d > 180.0 ? 360.0 - d : d;
    }

    final primaryRaw = bucketColor(ranked.first);

    HSLColor? secondaryRaw;
    for (final idx in ranked.skip(1)) {
      if (weights[idx] < weights[ranked.first] * 0.10) break;
      final candidate = bucketColor(idx);
      if (hueDistance(primaryRaw.hue, candidate.hue) >= 28.0) {
        secondaryRaw = candidate;
        break;
      }
    }
    secondaryRaw ??= primaryRaw.withHue((primaryRaw.hue + 32.0) % 360.0);

    HSLColor? highlightRaw;
    for (final idx in ranked.skip(1)) {
      if (weights[idx] < weights[ranked.first] * 0.06) break;
      final candidate = bucketColor(idx);
      if (hueDistance(primaryRaw.hue, candidate.hue) >= 26.0 &&
          hueDistance(secondaryRaw.hue, candidate.hue) >= 26.0) {
        highlightRaw = candidate;
        break;
      }
    }
    highlightRaw ??= primaryRaw.withHue((primaryRaw.hue + 52.0) % 360.0);

    // Calibrate into flat warm-paper editorial ranges:
    // - Primary: readable and calm on warm paper (#FFFAF2)
    // - Secondary: harmonious mid-tone companion
    // - Highlight: soft, non-glaring warm/luminous accent
    final primary = _calibratePrimary(primaryRaw).toColor();
    final secondary = _calibrateSecondary(secondaryRaw).toColor();
    final highlight = _calibrateHighlight(highlightRaw).toColor();

    return List<int>.unmodifiable([
      primary.toARGB32(),
      secondary.toARGB32(),
      highlight.toARGB32(),
    ]);
  }

  static HSLColor _calibratePrimary(HSLColor raw) => raw
      .withSaturation(raw.saturation.clamp(0.42, 0.72))
      .withLightness(raw.lightness.clamp(0.38, 0.56));

  static HSLColor _calibrateSecondary(HSLColor raw) => raw
      .withSaturation(raw.saturation.clamp(0.36, 0.66))
      .withLightness(raw.lightness.clamp(0.44, 0.64));

  static HSLColor _calibrateHighlight(HSLColor raw) => raw
      .withSaturation(raw.saturation.clamp(0.40, 0.74))
      .withLightness(raw.lightness.clamp(0.64, 0.78));

  static Future<Uint8List?> _sampleRgba(
    ui.Image image,
    Rect srcRect,
    int width,
    int height, {
    CampusPhotoWhiteBalance whiteBalance = CampusPhotoWhiteBalance.identity,
  }) async {
    final clamped = _clampSrcRect(srcRect, image);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    );
    canvas.drawImageRect(
      image,
      clamped,
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = whiteBalance.filter,
    );
    final picture = recorder.endRecording();
    final sampled = await picture.toImage(width, height);
    try {
      final rgba = await sampled.toByteData(format: ui.ImageByteFormat.rawRgba);
      return rgba?.buffer.asUint8List();
    } finally {
      sampled.dispose();
      picture.dispose();
    }
  }

  static double _rgbDist(int r1, int g1, int b1, int r2, int g2, int b2) {
    final dr = (r1 - r2).toDouble();
    final dg = (g1 - g2).toDouble();
    final db = (b1 - b2).toDouble();
    return math.sqrt(dr * dr + dg * dg + db * db);
  }

  static Future<CampusPhotoWhiteBalance> estimatePhotoWhiteBalance(
    ui.Image image, {
    required Rect bustRect,
    Rect? avatarRect,
    CampusPortraitFeatures? features,
    Rect? neutralReference,
  }) async {
    if (neutralReference != null) {
      return await measureNeutralWhiteBalance(image, neutralReference) ??
          CampusPhotoWhiteBalance.identity;
    }
    final head = avatarRect ?? Rect.fromLTWH(
      bustRect.left,
      bustRect.top,
      bustRect.width,
      bustRect.height * .66,
    );
    final detected = features?.faceIn(image);
    final face = detected != null && head.contains(detected.center)
        ? detected
        : Rect.fromLTRB(
            head.left + head.width * .20,
            head.top + head.height * .21,
            head.right - head.width * .20,
            head.top + head.height * .80,
          );
    final bounds = Rect.fromLTWH(
      0, 0, image.width.toDouble(), image.height.toDouble(),
    );
    final patchWidth = face.width * .25;
    final top = face.top + face.height * .20;
    final height = face.height * .42;
    final patches = [
      Rect.fromLTWH(face.left - face.width * .36, top, patchWidth, height),
      Rect.fromLTWH(face.right + face.width * .11, top, patchWidth, height),
    ].map(bounds.intersect).toList(growable: false);
    if (patches.any((patch) => patch.width < patchWidth * .65 ||
        patch.height < height * .65 || patch.width < 8 || patch.height < 8)) {
      return CampusPhotoWhiteBalance.identity;
    }
    final samples = await Future.wait(
      patches.map((patch) => _sampleRgba(image, patch, 24, 24)),
    );
    final [left, right] = samples;
    if (left == null || right == null) return CampusPhotoWhiteBalance.identity;
    return CampusPhotoWhiteBalance.fromMatchingPatches(left, right);
  }

  static Future<CampusPhotoWhiteBalance?> measureNeutralWhiteBalance(
    ui.Image image,
    Rect reference,
  ) async {
    final samples = await _sampleRgba(image, reference, 48, 32);
    return samples == null
        ? null
        : CampusPhotoWhiteBalance.fromNeutralReference(samples);
  }

  static bool _isLikelySkin(int r, int g, int b, HSLColor hsl) {
    final hueOk = hsl.hue <= 50.0 || hsl.hue >= 338.0;
    return hueOk &&
        hsl.lightness >= 0.42 &&
        hsl.lightness <= 0.94 &&
        hsl.saturation >= 0.06 &&
        hsl.saturation <= 0.62 &&
        r >= g - 4 &&
        g >= b - 14;
  }

  /// YCbCr skin detector tuned for real-world human photos under varied lighting.
  static bool _isLikelyPhotoSkin(int r, int g, int b, HSLColor hsl) {
    final y = 0.299 * r + 0.587 * g + 0.114 * b;
    final cb = 128 - 0.168736 * r - 0.331264 * g + 0.5 * b;
    final cr = 128 + 0.5 * r - 0.418688 * g - 0.081312 * b;
    return y >= 35 &&
        y <= 241 &&
        cb >= 82 &&
        cb <= 133 &&
        cr >= 129 &&
        cr <= 180 &&
        hsl.saturation >= 0.055 &&
        hsl.saturation <= 0.68;
  }

  static (int, int, int)? _samplePhotoSkin(
    Uint8List bytes,
    List<(int, int, int)> backgrounds,
  ) {
    const size = 64;
    final samples = <(int, int, int, int, int)>[];
    for (var y = 7; y < 51; y++) {
      for (var x = 11; x < 53; x++) {
        final index = (y * size + x) * 4;
        if (bytes[index + 3] < 220) continue;
        final r = bytes[index], g = bytes[index + 1], b = bytes[index + 2];
        final hsl = HSLColor.fromColor(Color.fromARGB(255, r, g, b));
        if (_isLikelyPhotoSkin(r, g, b, hsl) &&
            !backgrounds
                .any((bg) => _rgbDist(r, g, b, bg.$1, bg.$2, bg.$3) < 18)) {
          samples.add((x, y, r, g, b));
        }
      }
    }

    // A compact patch near the upper centre is more likely to be a face than
    // an equally coloured coat, desk, or wall lower down in the crop.
    var bestScore = 0.0;
    var best = <(int, int, int, int, int)>[];
    for (var y = 12; y <= 44; y += 4) {
      for (var x = 20; x <= 44; x += 4) {
        final patch = samples
            .where((p) => (p.$1 - x).abs() <= 7 && (p.$2 - y).abs() <= 6)
            .toList();
        if (patch.length < 18) continue;
        final score = patch.length *
            (1 - (x - 32).abs() * 0.034) *
            (1 - (y - 25).abs() * 0.022);
        if (score > bestScore) {
          bestScore = score;
          best = patch;
        }
      }
    }
    if (best.isEmpty) return null;

    int luminance((int, int, int, int, int) p) =>
        299 * p.$3 + 587 * p.$4 + 114 * p.$5;
    best.sort((a, b) => luminance(a).compareTo(luminance(b)));
    // Trim shadows and specular highlights before averaging adjacent pixels.
    final low = best.length ~/ 4;
    final midtones = best.sublist(low, best.length - low);
    var r = 0, g = 0, b = 0;
    for (final p in midtones) {
      r += p.$3;
      g += p.$4;
      b += p.$5;
    }
    return (r ~/ midtones.length, g ~/ midtones.length, b ~/ midtones.length);
  }

  static (int, int, int)? _sampleIllustrationSkin(
    Uint8List bytes, {
    bool faceOnly = false,
  }) {
    final samples = <(int, int, int)>[];
    // In a localized illustration face, sample the cheek planes below the
    // eye line. Bright painted skin often has high HSL saturation near white.
    for (var y = faceOnly ? 33 : 24; y < (faceOnly ? 50 : 46); y++) {
      for (var x = faceOnly ? 21 : 18; x < (faceOnly ? 43 : 46); x++) {
        final index = (y * 64 + x) * 4;
        if (bytes[index + 3] < 140) continue;
        final pr = bytes[index], pg = bytes[index + 1], pb = bytes[index + 2];
        final candidate = faceOnly
            ? pr >= 63 &&
                pr >= pg - 3 &&
                pr >= pb + 4 &&
                pg >= pb - 4 &&
                pg >= .67 * pr
            : _isLikelySkin(pr, pg, pb,
                HSLColor.fromColor(Color.fromARGB(255, pr, pg, pb)));
        if (candidate) {
          samples.add((pr, pg, pb));
        }
      }
    }
    if (samples.length < (faceOnly ? 30 : 12)) return null;
    // The brighter midtones preserve the inked skin fill over cast shadows.
    samples.sort(
        (a, b) => (a.$1 + a.$2 * 2 + a.$3).compareTo(b.$1 + b.$2 * 2 + b.$3));
    return samples[(samples.length * (faceOnly ? .64 : .5)).floor()];
  }

  static List<(int, int, int)> _sampleCornerBackgrounds(
    Uint8List bytes,
    int w,
    int h,
  ) {
    final corners = <(int, int)>[
      (0, 0),
      (math.max(0, w - 6), 0),
      (0, math.max(0, h - 6)),
      (math.max(0, w - 6), math.max(0, h - 6)),
    ];
    final result = <(int, int, int)>[];
    for (final (cx, cy) in corners) {
      int sr = 0, sg = 0, sb = 0, count = 0;
      for (var y = cy; y < math.min(h, cy + 6); y++) {
        for (var x = cx; x < math.min(w, cx + 6); x++) {
          final idx = (y * w + x) * 4;
          if (idx + 3 >= bytes.length || bytes[idx + 3] < 140) continue;
          sr += bytes[idx];
          sg += bytes[idx + 1];
          sb += bytes[idx + 2];
          count++;
        }
      }
      if (count >= 8) {
        result.add((sr ~/ count, sg ~/ count, sb ~/ count));
      }
    }
    return result;
  }

  static bool _matchesBackground(
    int r,
    int g,
    int b,
    List<(int, int, int)> bgColors,
  ) {
    for (final (br, bg, bb) in bgColors) {
      if (_rgbDist(r, g, b, br, bg, bb) < 40) return true;
    }
    return false;
  }

  /// Heuristic check to suggest whether an imported image is a real-world
  /// photograph or an illustration.
  static Future<bool> detectLikelyPhoto(ui.Image image) async {
    const sampleSide = 64;
    final rect = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final bytes = await _sampleRgba(image, rect, sampleSide, sampleSide);
    if (bytes == null) return false;
    var transparentCount = 0;
    var subtleGradCount = 0;
    var texturedPairCount = 0;
    for (var y = 0; y < sampleSide; y++) {
      for (var x = 0; x < sampleSide - 1; x++) {
        final i1 = (y * sampleSide + x) * 4;
        final i2 = i1 + 4;
        if (bytes[i1 + 3] < 220) {
          transparentCount++;
          continue;
        }
        if (bytes[i2 + 3] < 220) continue;
        final d = _rgbDist(
          bytes[i1],
          bytes[i1 + 1],
          bytes[i1 + 2],
          bytes[i2],
          bytes[i2 + 1],
          bytes[i2 + 2],
        );
        if (d < 3.5) continue;
        texturedPairCount++;
        if (d <= 30) subtleGradCount++;
      }
    }
    if (transparentCount > sampleSide * sampleSide * 0.08) return false;
    // A studio backdrop can be flat even when the subject is a photograph.
    // Compare smooth texture against sharp edges among the changing pixels.
    return subtleGradCount >= sampleSide * sampleSide * 0.075 &&
        subtleGradCount >= texturedPairCount * 0.34;
  }

  static bool _isBackgroundWhite(HSLColor hsl) =>
      hsl.lightness > 0.94 && hsl.saturation < 0.14;

  static int? _dominantRegionColor(
    Uint8List bytes,
    int imgW,
    int imgH, {
    required int x0,
    required int y0,
    required int x1,
    required int y1,
    int? excludeSkinR,
    int? excludeSkinG,
    int? excludeSkinB,
    List<(int, int, int)> excludeBg = const [],
    bool allowDark = true,
    bool preferVibrant = false,
  }) {
    // 12 hue buckets + 1 dark neutral bucket (index 12) + 1 light/gray neutral bucket (index 13)
    const totalBuckets = 14;
    final weights = List<double>.filled(totalBuckets, 0.0);
    final rSum = List<double>.filled(totalBuckets, 0.0);
    final gSum = List<double>.filled(totalBuckets, 0.0);
    final bSum = List<double>.filled(totalBuckets, 0.0);

    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final idx = (y * imgW + x) * 4;
        if (idx + 3 >= bytes.length) continue;
        final a = bytes[idx + 3];
        if (a < 110) continue;
        final r = bytes[idx];
        final g = bytes[idx + 1];
        final b = bytes[idx + 2];
        final hsl = HSLColor.fromColor(Color.fromARGB(255, r, g, b));
        if (_isBackgroundWhite(hsl)) continue;
        if (excludeBg.isNotEmpty && _matchesBackground(r, g, b, excludeBg)) {
          continue;
        }
        if (excludeSkinR != null &&
            excludeSkinG != null &&
            excludeSkinB != null &&
            _rgbDist(r, g, b, excludeSkinR, excludeSkinG, excludeSkinB) < 42) {
          continue;
        }
        int bucket;
        double w;
        if (hsl.lightness < 0.22) {
          if (!allowDark) continue;
          bucket = 12;
          w = preferVibrant ? 0.55 : 0.95;
        } else if (hsl.saturation < 0.14) {
          bucket = 13;
          w = preferVibrant ? 0.30 : 0.65;
        } else {
          bucket = ((hsl.hue / 360.0) * 12).floor() % 12;
          w = preferVibrant
              ? (0.45 + hsl.saturation * 1.45)
              : (0.40 + hsl.saturation * 0.85);
        }
        weights[bucket] += w;
        rSum[bucket] += r * w;
        gSum[bucket] += g * w;
        bSum[bucket] += b * w;
      }
    }

    var best = -1;
    var bestW = 0.0;
    for (var i = 0; i < totalBuckets; i++) {
      if (weights[i] > bestW) {
        bestW = weights[i];
        best = i;
      }
    }
    if (best < 0 || bestW < 3.0) return null;
    final rr = (rSum[best] / bestW).round().clamp(0, 255);
    final gg = (gSum[best] / bestW).round().clamp(0, 255);
    final bb = (bSum[best] / bestW).round().clamp(0, 255);
    return Color.fromARGB(255, rr, gg, bb).toARGB32();
  }

  /// Generates a matching chibi sprite ([CampusSpriteCustomization]) directly
  /// from a portrait image's avatar and bust crops. When [photoMode] is true,
  /// applies real-world photo corner-background stripping and YCbCr skin
  /// calibration so real photos convert cleanly into flat-editorial chibis.
  static Future<CampusSpriteCustomization> generateSpriteFromImage(
    ui.Image image, {
    required Rect avatarRect,
    required Rect bustRect,
    List<int>? editorialPalette,
    bool photoMode = false,
    bool adaptMixedSkin = true,
    bool? targetIsWoman,
    CampusPhotoWhiteBalance? whiteBalance,
    CampusPortraitFeatures? features,
  }) async {
    final balance = photoMode
        ? whiteBalance ??
            await estimatePhotoWhiteBalance(
              image,
              bustRect: bustRect,
              avatarRect: avatarRect,
              features: features,
            )
        : CampusPhotoWhiteBalance.identity;
    final palette = editorialPalette ??
        await extractEditorialPalette(
          image,
          focusRect: bustRect,
          whiteBalance: balance,
        );
    final avatarBytes = await _sampleRgba(
      image,
      avatarRect,
      64,
      64,
      whiteBalance: balance,
    );
    final bustBytes = await _sampleRgba(
      image,
      bustRect,
      48,
      64,
      whiteBalance: balance,
    );
    final avatarBg = photoMode && avatarBytes != null
        ? _sampleCornerBackgrounds(avatarBytes, 64, 64)
        : const <(int, int, int)>[];
    final bustBg = photoMode && bustBytes != null
        ? _sampleCornerBackgrounds(bustBytes, 48, 64)
        : const <(int, int, int)>[];

    final detectedFace = features?.faceIn(image);
    final faceFeatures =
        detectedFace != null && avatarRect.contains(detectedFace.center)
            ? features
            : null;
    final illustrationFace = !photoMode && faceFeatures != null
        ? await _sampleRgba(image, detectedFace!, 64, 64)
        : null;
    final illustrationSkin = illustrationFace == null
        ? null
        : _sampleIllustrationSkin(illustrationFace, faceOnly: true);
    // 1. Skin colour from the avatar before sampling hair and clothes.
    int skinHex = campusDefaultSkinHex;
    int? detectedSkinR;
    int? detectedSkinG;
    int? detectedSkinB;
    if (avatarBytes != null) {
      final modelSkin = photoMode ? faceFeatures?.skin : null;
      final cheeks = adaptMixedSkin ? faceFeatures?.cheekTones : null;
      final litSkin = photoMode ? faceFeatures?.litSkin : null;
      final correctedSkin = switch ((litSkin, modelSkin)) {
        (final int tone, _) => balance.apply(Color(tone)).toARGB32(),
        (null, final int tone) => balance
            .applyToSkin(
              Color(tone),
              cheeks == null ? null : (Color(cheeks.$1), Color(cheeks.$2)),
            )
            .toARGB32(),
        _ => null,
      };
      final sample = correctedSkin != null
          ? (
              correctedSkin >> 16 & 255,
              correctedSkin >> 8 & 255,
              correctedSkin & 255
            )
          : photoMode
              ? _samplePhotoSkin(avatarBytes, avatarBg)
              : illustrationSkin ??
                  (illustrationFace == null
                      ? _sampleIllustrationSkin(avatarBytes)
                      : null);
      if (sample case (final r, final g, final b)) {
        detectedSkinR = r;
        detectedSkinG = g;
        detectedSkinB = b;
        final raw = HSLColor.fromColor(Color.fromARGB(255, r, g, b));
        final adjusted = correctedSkin != null || illustrationSkin != null
            ? raw
            : photoMode
                ? raw
                    .withSaturation(raw.saturation.clamp(0.08, 0.57))
                    .withLightness(
                      (raw.lightness + (1 - raw.lightness) * 0.035)
                          .clamp(0, 0.92),
                    )
                : raw
                    .withSaturation(raw.saturation.clamp(0.16, 0.42))
                    .withLightness(
                      raw.lightness.clamp(0.66, 0.90),
                    );
        var skin = adjusted.toColor();
        if (photoMode && adaptMixedSkin && correctedSkin != null) {
          final forehead = faceFeatures?.foreheadSkin;
          skin = balance.finishPhotoSkin(
            skin,
            forehead: forehead == null ? null : Color(forehead),
            sideLit: faceFeatures?.faceLighting == CampusFaceLighting.side,
            backlit: faceFeatures?.faceLighting == CampusFaceLighting.back,
            cheeks: cheeks == null
                ? null
                : (Color(cheeks.$1), Color(cheeks.$2)),
          );
        }
        skinHex = skin.toARGB32();
      }
    }

    // 2. Hair color from upper crown region (narrower in photo mode to skip bg)
    int hairHex = palette.isNotEmpty ? palette.first : 0xff47465b;
    if (avatarBytes != null) {
      final crown = illustrationFace == null
          ? null
          : await _sampleRgba(
              image,
              Rect.fromLTRB(
                detectedFace!.left + detectedFace.width * .11,
                detectedFace.top - detectedFace.height * .40,
                detectedFace.right - detectedFace.width * .11,
                detectedFace.top + detectedFace.height * .19,
              ),
              64,
              64,
            );
      final sampledHair = _dominantRegionColor(
        crown ?? avatarBytes,
        64,
        64,
        x0: crown != null ? 7 : (photoMode ? 16 : 10),
        y0: crown != null ? 9 : (photoMode ? 4 : 3),
        x1: crown != null ? 57 : (photoMode ? 48 : 54),
        y1: crown != null ? 60 : (photoMode ? 20 : 22),
        excludeSkinR: detectedSkinR,
        excludeSkinG: detectedSkinG,
        excludeSkinB: detectedSkinB,
        excludeBg: avatarBg,
        allowDark: true,
      );
      if (sampledHair != null) {
        final h = HSLColor.fromColor(Color(sampledHair));
        hairHex = crown != null
            ? sampledHair
            : h
                .withSaturation(
                    h.saturation.clamp(0.06, photoMode ? 0.48 : 0.68))
                .withLightness(
                  h.lightness
                      .clamp(photoMode ? 0.19 : 0.16, photoMode ? 0.72 : 0.80),
                )
                .toColor()
                .toARGB32();
      }
    }
    final modelHair = faceFeatures?.hair;
    if (modelHair != null) {
      final masked = Color(modelHair);
      final crown = Color(hairHex);
      hairHex = photoMode
          ? modelHair
          : Color.lerp(
                  masked, crown, crown.computeLuminance() > .42 ? .68 : .18)!
              .toARGB32();
    }
    final hairColor = Color(hairHex);
    final hr = (hairColor.r * 255).round();
    final hg = (hairColor.g * 255).round();
    final hb = (hairColor.b * 255).round();

    // 3. Use photo iris landmarks rather than sampling across eyelids and skin.
    final modelIris = faceFeatures?.iris;
    int irisHex = photoMode
        ? (modelIris == null ? 0xff4a403b : balance.apply(Color(modelIris)).toARGB32())
        : modelIris ?? (palette.isNotEmpty ? palette.first : hairHex);
    if (!photoMode && avatarBytes != null && modelIris == null) {
      final sampledIris = _dominantRegionColor(
        illustrationFace ?? avatarBytes,
        64,
        64,
        x0: illustrationFace == null ? 15 : 12,
        y0: illustrationFace == null ? 22 : 20,
        x1: illustrationFace == null ? 49 : 53,
        y1: illustrationFace == null ? 36 : 37,
        excludeSkinR: detectedSkinR,
        excludeSkinG: detectedSkinG,
        excludeSkinB: detectedSkinB,
        excludeBg: illustrationFace == null ? avatarBg : [(hr, hg, hb)],
        allowDark: illustrationFace == null,
        preferVibrant: true,
      );
      if (sampledIris != null) {
        final ih = HSLColor.fromColor(Color(sampledIris));
        irisHex = ih
            .withSaturation(ih.saturation.clamp(0.22, 0.72))
            .withLightness(ih.lightness.clamp(0.24, 0.62))
            .toColor()
            .toARGB32();
      }
    }
    // 4. Infer hairstyle & silhouette from lower side hair coverage + forehead bangs
    String hairStyle = 'slightPart';
    var hasLongSilhouette = false;
    if (avatarBytes != null) {
      var sideHairHits = 0;
      var sideTotal = 0;
      for (var y = 36; y < 61; y++) {
        for (final xRange in const [(4, 17), (47, 60)]) {
          for (var x = xRange.$1; x < xRange.$2; x++) {
            sideTotal++;
            final idx = (y * 64 + x) * 4;
            if (avatarBytes[idx + 3] < 110) continue;
            final r = avatarBytes[idx];
            final g = avatarBytes[idx + 1];
            final b = avatarBytes[idx + 2];
            final hsl = HSLColor.fromColor(Color.fromARGB(255, r, g, b));
            if (_isBackgroundWhite(hsl)) continue;
            if (avatarBg.isNotEmpty && _matchesBackground(r, g, b, avatarBg)) {
              continue;
            }
            if (detectedSkinR != null &&
                _rgbDist(r, g, b, detectedSkinR, detectedSkinG!,
                        detectedSkinB!) <
                    40) {
              continue;
            }
            if (_rgbDist(r, g, b, hr, hg, hb) < (photoMode ? 76 : 88)) {
              sideHairHits++;
            }
          }
        }
      }
      var bangHits = 0;
      var bangTotal = 0;
      for (var y = 15; y < 26; y++) {
        for (var x = 18; x < 46; x++) {
          bangTotal++;
          final idx = (y * 64 + x) * 4;
          if (avatarBytes[idx + 3] < 110) continue;
          final r = avatarBytes[idx];
          final g = avatarBytes[idx + 1];
          final b = avatarBytes[idx + 2];
          if (_rgbDist(r, g, b, hr, hg, hb) < 88) {
            bangHits++;
          }
        }
      }
      final sideRatio = sideTotal > 0 ? sideHairHits / sideTotal : 0.0;
      final bangRatio = bangTotal > 0 ? bangHits / bangTotal : 0.0;
      if (sideRatio >= 0.34) {
        hairStyle = bangRatio >= 0.48 ? 'straightLong' : 'waves';
        hasLongSilhouette = true;
      } else if (sideRatio >= 0.16) {
        hairStyle = bangRatio >= 0.45 ? 'bluntBob' : 'sideBob';
        hasLongSilhouette = true;
      } else {
        hairStyle = bangRatio >= 0.45 ? 'layers' : 'slightPart';
      }
    }

    final modelHairStyle = faceFeatures?.hairStyle;
    hairStyle = CampusSpriteHairGroup.suggest(
      modelHairStyle ?? hairStyle,
      targetIsWoman: targetIsWoman,
      hasExtendedHair: photoMode
          ? faceFeatures?.hasExtendedHair == true
          : CampusSpriteHairGroup.of(modelHairStyle ?? hairStyle) ==
              CampusSpriteHairGroup.long,
    );

    // 5. Shirt & collar colors from lower bust region (x: 8..40, y: 38..62)
    int shirtHex = palette.isNotEmpty ? palette.first : 0xff3e6385;
    int collarHex = 0xfff1ece1;
    if (bustBytes != null) {
      final sampledShirt = _dominantRegionColor(
        bustBytes,
        48,
        64,
        x0: photoMode ? 12 : 8,
        y0: 38,
        x1: photoMode ? 36 : 40,
        y1: 62,
        excludeSkinR: detectedSkinR,
        excludeSkinG: detectedSkinG,
        excludeSkinB: detectedSkinB,
        excludeBg: bustBg,
        allowDark: true,
      );
      if (sampledShirt != null) {
        final sh = HSLColor.fromColor(Color(sampledShirt));
        shirtHex = sh
            .withSaturation(sh.saturation.clamp(photoMode ? 0.12 : 0.08, 0.64))
            .withLightness(sh.lightness.clamp(photoMode ? 0.24 : 0.20, 0.84))
            .toColor()
            .toARGB32();
      }
    }
    final modelClothing = photoMode ? faceFeatures?.clothesColor : null;
    if (modelClothing != null) {
      shirtHex = modelClothing;
    }
    final shirtHsl = HSLColor.fromColor(Color(shirtHex));
    if (palette.length >= 2) {
      final sec = Color(palette[1]);
      final sr = (Color(shirtHex).r * 255).round();
      final sg = (Color(shirtHex).g * 255).round();
      final sb = (Color(shirtHex).b * 255).round();
      final cr = (sec.r * 255).round();
      final cg = (sec.g * 255).round();
      final cb = (sec.b * 255).round();
      if (_rgbDist(sr, sg, sb, cr, cg, cb) >= 55) {
        collarHex = palette[1];
      } else {
        collarHex = shirtHsl.lightness > 0.62 ? 0xff464c54 : 0xfff1ece1;
      }
    } else {
      collarHex = shirtHsl.lightness > 0.62 ? 0xff464c54 : 0xfff1ece1;
    }

    // 6. Choose a campus outfit from the sampled colours.
    final String clothes;
    final outfit = photoMode && bustBytes != null
        ? detectPhotoOutfit(bustBytes)
        : null;
    if (outfit != null) {
      clothes = outfit.clothes;
      shirtHex = outfit.shirt;
      collarHex = outfit.collar;
    } else if (!photoMode && (targetIsWoman ?? hasLongSilhouette)) {
      clothes = shirtHsl.lightness > 0.62
          ? 'cardigan'
          : (shirtHsl.lightness < 0.34 ? 'sailor' : 'knit');
    } else {
      clothes = shirtHsl.lightness < 0.35
          ? 'hoodie'
          : (shirtHsl.lightness > 0.64 ? 'casualShirt' : 'cardigan');
    }

    return CampusSpriteCustomization(
      hairStyle: hairStyle,
      hairColorHex: hairHex,
      skinColorHex: skinHex,
      irisColorHex: irisHex,
      clothes: clothes,
      shirtColorHex: shirtHex,
      collarColorHex: collarHex,
      bag: 'none',
      glasses: photoMode ? faceFeatures?.glasses : null,
      facialHair: photoMode ? faceFeatures?.facialHair : null,
      isWoman: photoMode ? null : targetIsWoman,
    );
  }

  static Future<(Rect avatarRect, Rect bustRect)> initialCropRects(
    ui.Image img, {
    required bool photoMode,
    CampusPortraitFeatures? features,
  }) async {
    final w = img.width.toDouble();
    final h = img.height.toDouble();
    final minSide = math.min(w, h);
    final maxBustHeight = math.min(h, w / bustAspectRatio);
    final subject = photoMode ? null : await _transparentSubjectBounds(img);

    Rect crop(Offset center, double height, double aspect) {
      final safeHeight = height.clamp(1.0, math.min(h, w / aspect)).toDouble();
      final safeWidth = (safeHeight * aspect).clamp(1.0, w).toDouble();
      final halfHeight = safeHeight / 2;
      final halfWidth = safeWidth / 2;
      final minCx = math.min(halfWidth, w - halfWidth);
      final maxCx = math.max(halfWidth, w - halfWidth);
      final minCy = math.min(halfHeight, h - halfHeight);
      final maxCy = math.max(halfHeight, h - halfHeight);
      return Rect.fromCenter(
        center: Offset(
          center.dx.clamp(minCx, maxCx).toDouble(),
          center.dy.clamp(minCy, maxCy).toDouble(),
        ),
        width: safeWidth,
        height: safeHeight,
      );
    }

    if (features != null) {
      final face = features.faceIn(img);
      final avatarHeight =
          (math.max(face.height, face.width) * (photoMode ? 1.68 : 1.92))
              .clamp(minSide / 10, minSide);
      final bustHeight = (face.height * (photoMode ? 2.85 : 3.25))
          .clamp(maxBustHeight / 10, maxBustHeight);
      return (
        crop(Offset(face.center.dx, face.center.dy - face.height * .10),
            avatarHeight, 1),
        crop(Offset(face.center.dx, face.top + bustHeight * .33), bustHeight,
            bustAspectRatio),
      );
    }

    if (subject != null) {
      final avatarHeight = math
          .max(subject.width, subject.height * .36)
          .clamp(minSide / 4, minSide / 1.08);
      final bustHeight =
          (subject.height * .67).clamp(maxBustHeight / 4, maxBustHeight / 1.04);
      return (
        crop(Offset(subject.center.dx, subject.top + avatarHeight * .55),
            avatarHeight, 1),
        crop(Offset(subject.center.dx, subject.top + bustHeight * .55),
            bustHeight, bustAspectRatio),
      );
    }

    final avatarZoom = h > w * 1.15 ? (photoMode ? 1.19 : 1.35) : 1.08;
    return (
      crop(Offset(w / 2, h * (photoMode ? .40 : .28)), minSide / avatarZoom, 1),
      crop(Offset(w / 2, h * (photoMode ? .48 : .36)), maxBustHeight / 1.04,
          bustAspectRatio),
    );
  }

  static Future<Rect?> _transparentSubjectBounds(ui.Image image) async {
    const side = 48;
    final w = image.width.toDouble(), h = image.height.toDouble();
    final pixels =
        await _sampleRgba(image, Rect.fromLTWH(0, 0, w, h), side, side);
    if (pixels == null) return null;
    var left = side, top = side, right = -1, bottom = -1, solid = 0;
    for (var y = 0; y < side; y++) {
      for (var x = 0; x < side; x++) {
        if (pixels[(y * side + x) * 4 + 3] < 150) continue;
        solid++;
        left = math.min(left, x);
        top = math.min(top, y);
        right = math.max(right, x);
        bottom = math.max(bottom, y);
      }
    }
    if (solid < side * side * .02 || solid > side * side * .40) return null;
    final bounds = Rect.fromLTRB(w * left / side, h * top / side,
        w * (right + 1) / side, h * (bottom + 1) / side);
    return bounds.width < bounds.height * .75 ? bounds : null;
  }

  /// Generates a [CampusSpriteCustomization] from a saved portrait or photo
  /// file path using sensible default avatar (1:1) and bust (3:4) crops.
  static Future<CampusSpriteCustomization> generateSpriteFromImageFile(
    String path, {
    bool? photoMode,
    bool? targetIsWoman,
  }) async {
    if (photoMode == null) {
      final matched = await matchPortraitSource(path);
      final sprite = matched?.generatedSprite;
      if (sprite != null) return sprite;
    }
    final img = await decodeImageFromFile(path);
    try {
      final isPhoto = photoMode ?? await detectLikelyPhoto(img);
      final features = await analyzePortrait(img, photoMode: isPhoto);
      final (avatarRect, bustRect) =
          await initialCropRects(img, photoMode: isPhoto, features: features);
      return await generateSpriteFromImage(
        img,
        avatarRect: avatarRect,
        bustRect: bustRect,
        photoMode: isPhoto,
        targetIsWoman: targetIsWoman,
        features: features,
      );
    } finally {
      img.dispose();
    }
  }

  /// Generates a classmate [CampusContactSpriteOverride] from a portrait or
  /// real-photo image file.
  static Future<CampusContactSpriteOverride> generateContactSpriteFromImageFile(
    String path, {
    bool? photoMode,
    bool? targetIsWoman,
  }) async {
    final sprite = await generateSpriteFromImageFile(
      path,
      photoMode: photoMode,
      targetIsWoman: targetIsWoman,
    );
    return CampusContactSpriteOverride(
      hairStyle: sprite.hairStyle,
      hairColorHex: sprite.hairColorHex,
      clothes: sprite.clothes,
      bag: sprite.bag,
      glasses: sprite.glasses,
      glassesShape: sprite.glassesShape,
      facialHair: sprite.facialHair,
      skinColorHex: sprite.skinColorHex,
      shirtColorHex: sprite.shirtColorHex,
      collarColorHex: sprite.collarColorHex,
      irisColorHex: sprite.irisColorHex,
    );
  }

  static Future<File> _libraryFile() async {
    final dir = await resolveStorageDirectory();
    return File('${dir.path}${Platform.pathSeparator}portrait_library.json');
  }

  static Future<List<CampusCustomPortrait>> _readPortraitLibraryStrict() async {
    final file = await _libraryFile();
    if (!file.existsSync()) return const [];
    final raw = jsonDecode(await file.readAsString());
    if (raw is! List) {
      throw const FormatException('Portrait library JSON root must be a list.');
    }
    final items = <CampusCustomPortrait>[];
    for (final entry in raw) {
      final parsed = CampusCustomPortrait.tryFromJson(entry);
      if (parsed != null &&
          File(parsed.avatarPath).existsSync() &&
          File(parsed.bustPath).existsSync()) {
        items.add(parsed);
      }
    }
    return items;
  }

  /// Loads previously imported custom portraits & auto-generated chibis.
  static Future<List<CampusCustomPortrait>> loadPortraitLibrary() async {
    try {
      return await _readPortraitLibraryStrict();
    } catch (_) {
      return const [];
    }
  }

  static Future<CampusCustomPortrait?> matchPortraitSource(
    String sourcePath, {
    List<CampusCustomPortrait>? library,
  }) async {
    final items = library ?? await loadPortraitLibrary();
    final candidates = items.where(
        (item) => item.packEntryKey != null && item.sourceDigest != null);
    if (candidates.isEmpty) return null;
    final digest = await CampusPortraitPack.fingerprintSource(sourcePath);
    if (digest == null) return null;
    CampusCustomPortrait? match;
    for (final item in candidates) {
      if (item.sourceDigest != digest) continue;
      // Import can have two intentional treatments of the same source.
      if (match != null) return null;
      match = item;
    }
    return match?.copyWith(sourcePath: await _retainSource(sourcePath));
  }

  static Future<void> _writePortraitLibrary(
    List<CampusCustomPortrait> items,
  ) async {
    final file = await _libraryFile();
    final temporary = File('${file.path}.tmp');
    try {
      await temporary.writeAsString(
        jsonEncode([for (final item in items) item.toJson()]),
        flush: true,
      );
      await temporary.rename(file.path);
    } finally {
      if (await temporary.exists()) await temporary.delete();
    }
  }

  static Future<int> importPortraitPack(File file) => _updateLibrary(() async {
        final existing = await _readPortraitLibraryStrict();
        final storage = await resolveStorageDirectory();
        final (output, added) = await CampusPortraitPack.extract(
          file,
          storage,
          existingEntries: {
            for (final item in existing)
              if (item.packEntryKey case final key?) key: item,
          },
        );
        if (added.isEmpty) return 0;
        try {
          final changed = added.map((item) => item.packEntryKey).toSet();
          await _writePortraitLibrary([
            ...added,
            for (final item in existing)
              if (!changed.contains(item.packEntryKey)) item,
          ]);
        } catch (_) {
          if (output != null) await output.delete(recursive: true);
          rethrow;
        }
        return added.length;
      });

  /// Prepends [item] into the persistent portrait library (deduped by avatarPath).
  static Future<List<CampusCustomPortrait>> addToPortraitLibrary(
    CampusCustomPortrait item,
  ) =>
      _updateLibrary(() async {
        final existing = await _readPortraitLibraryStrict();
        final updated = <CampusCustomPortrait>[
          item,
          for (final e in existing)
            if (e.avatarPath != item.avatarPath) e,
        ];
        await _writePortraitLibrary(updated);
        return updated;
      });

  /// Removes all portraits belonging to [packName] from the library.
  static Future<List<CampusCustomPortrait>> removePortraitPackFromLibrary(
    String packName,
  ) =>
      _updateLibrary(() async {
        final existing = await _readPortraitLibraryStrict();
        final updated = existing
            .where((e) => e.packName != packName)
            .toList(growable: false);
        await _writePortraitLibrary(updated);
        return updated;
      });

  /// Clears all entries from the persistent portrait library.
  static Future<void> clearPortraitLibrary() => _updateLibrary(() async {
        await _writePortraitLibrary(const []);
      });

  /// Removes a portrait entry from the library by [avatarPath].
  static Future<List<CampusCustomPortrait>> removeFromPortraitLibrary(
    String avatarPath,
  ) =>
      _updateLibrary(() async {
        final existing = await _readPortraitLibraryStrict();
        final updated = existing
            .where((e) => e.avatarPath != avatarPath)
            .toList(growable: false);
        await _writePortraitLibrary(updated);
        return updated;
      });

  /// Batch-imports multiple portraits or real photos: auto-crops 1:1 avatar &
  /// 3:4 bust, extracts 3-color editorial palettes, generates matching chibis,
  /// and saves them into the persistent portrait library.
  static Future<List<CampusCustomPortrait>> batchImportPortraits(
    List<String> sourcePaths, {
    bool? photoMode,
    Map<String, bool> targetIsWomanByPath = const {},
    void Function(int done, int total)? onProgress,
  }) async {
    final imported = <String, CampusCustomPortrait>{};
    final library = photoMode == null ? await loadPortraitLibrary() : null;
    for (var i = 0; i < sourcePaths.length; i++) {
      final path = sourcePaths[i];
      try {
        if (library != null) {
          final matched = await matchPortraitSource(path, library: library);
          if (matched != null) {
            imported[matched.avatarPath] = matched;
            continue;
          }
        }
        final img = await decodeImageFromFile(path);
        try {
          final isPhoto = photoMode ?? await detectLikelyPhoto(img);
          final features = await analyzePortrait(img, photoMode: isPhoto);
          final (avatarRect, bustRect) = await initialCropRects(img,
              photoMode: isPhoto, features: features);
          final balance = isPhoto
              ? await estimatePhotoWhiteBalance(
                  img,
                  bustRect: bustRect,
                  avatarRect: avatarRect,
                  features: features,
                )
              : CampusPhotoWhiteBalance.identity;
          final palette = await extractEditorialPalette(
            img,
            focusRect: bustRect,
            whiteBalance: balance,
          );
          final sprite = await generateSpriteFromImage(
            img,
            avatarRect: avatarRect,
            bustRect: bustRect,
            editorialPalette: palette,
            photoMode: isPhoto,
            targetIsWoman: targetIsWomanByPath[path],
            whiteBalance: balance,
            features: features,
          );
          final saved = await exportCroppedPortrait(
            sourceImage: img,
            sourcePath: path,
            avatarSrcRect: avatarRect,
            bustSrcRect: bustRect,
            paletteColors: palette,
            generatedSprite: sprite,
            whiteBalance: balance,
          );
          imported[saved.avatarPath] = saved;
        } finally {
          img.dispose();
        }
      } catch (_) {
        // Skip unreadable files without aborting the batch.
      } finally {
        onProgress?.call(i + 1, sourcePaths.length);
      }
    }
    final selection = _batchSelection;
    if (selection != null &&
        sourcePaths.any((path) => path.startsWith('${selection.path}/'))) {
      _batchSelection = null;
      await selection.delete(recursive: true);
    }
    if (imported.isNotEmpty) {
      await _updateLibrary(() async {
        final existing = await _readPortraitLibraryStrict();
        final merged = <CampusCustomPortrait>[
          ...imported.values.toList().reversed,
          for (final e in existing)
            if (!imported.containsKey(e.avatarPath)) e,
        ];
        await _writePortraitLibrary(merged);
      });
    }
    return imported.values.toList();
  }
}
