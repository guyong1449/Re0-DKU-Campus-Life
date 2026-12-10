import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/campus_appearance.dart';

/// Handles importing custom portrait images, extracting a flat-editorial
/// 3-color palette on warm paper (#FFFAF2), and exporting cropped PNGs to
/// persistent app storage without third-party plugins.
class CampusCustomPortraitService {
  static const _importChannel =
      MethodChannel('edu.dku.cs306/portrait-import');
  static const _storageChannel = MethodChannel('edu.dku.cs306/storage');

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
    String? basePath;
    if (!kIsWeb && Platform.isAndroid) {
      try {
        basePath =
            await _storageChannel.invokeMethod<String>('filesDirectory');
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

  /// Opens the platform image picker and copies the chosen file into persistent
  /// storage. Returns `null` if the user cancels.
  static Future<String?> pickImageFile() async {
    if (kIsWeb) {
      throw UnsupportedError('Custom portrait import is not supported on web.');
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
    final result = await Process.run(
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

  static Future<String> _copyIntoStorage(String sourcePath) async {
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
        '${dir.path}${Platform.pathSeparator}source_$stamp.$ext';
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

  /// Renders [srcRect] from [source] to a PNG of [targetWidth] x [targetHeight].
  static Future<Uint8List> _renderCroppedPng(
    ui.Image source,
    Rect srcRect,
    int targetWidth,
    int targetHeight,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble()),
    );
    final dstRect =
        Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble());
    final paint = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.high;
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
  }) async {
    final dir = await resolveStorageDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final avatarPath =
        '${dir.path}${Platform.pathSeparator}avatar_$stamp.png';
    final bustPath =
        '${dir.path}${Platform.pathSeparator}bust_$stamp.png';

    final clampedAvatar = _clampSrcRect(avatarSrcRect, sourceImage);
    final clampedBust = _clampSrcRect(bustSrcRect, sourceImage);

    final avatarBytes = await _renderCroppedPng(
      sourceImage,
      clampedAvatar,
      avatarOutputSize,
      avatarOutputSize,
    );
    final bustBytes = await _renderCroppedPng(
      sourceImage,
      clampedBust,
      bustOutputWidth,
      bustOutputHeight,
    );

    await File(avatarPath).writeAsBytes(avatarBytes, flush: true);
    await File(bustPath).writeAsBytes(bustBytes, flush: true);

    final normalizedPalette = paletteColors.length >= 3
        ? List<int>.unmodifiable(paletteColors.take(3))
        : defaultEditorialPalette;

    return CampusCustomPortrait(
      avatarPath: avatarPath,
      bustPath: bustPath,
      sourcePath: sourcePath,
      paletteColors: normalizedPalette,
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
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, sampleSize.toDouble(), sampleSize.toDouble()),
    );
    canvas.drawImageRect(
      image,
      src,
      Rect.fromLTWH(0, 0, sampleSize.toDouble(), sampleSize.toDouble()),
      Paint()..filterQuality = FilterQuality.low,
    );
    final picture = recorder.endRecording();
    final sampled = await picture.toImage(sampleSize, sampleSize);
    ByteData? rgba;
    try {
      rgba = await sampled.toByteData(format: ui.ImageByteFormat.rawRgba);
    } finally {
      sampled.dispose();
      picture.dispose();
    }
    if (rgba == null) return defaultEditorialPalette;

    final bytes = rgba.buffer.asUint8List();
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
}
