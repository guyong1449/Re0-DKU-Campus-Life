import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';

import '../../platform/portrait_io.dart';
import '../models/campus_appearance.dart';

/// A portable snapshot of the crops and the selected chibi appearance.
class CampusPortraitPack {
  static const extension = 'campuspack';
  static const maxEntries = 32;
  static const maxBytes = 48 * 1024 * 1024;
  static const _maxImageBytes = 3 * 1024 * 1024;
  static const _format = 'cs306-portrait-pack';
  static final _keyPattern = RegExp(r'^[a-zA-Z0-9_-]{1,64}$');
  static final _sourceDigestPattern = RegExp(r'^[0-9a-f]{64}$');

  /// Matches copies and renames of the same source image without storing it.
  static Future<String?> fingerprintSource(String path) async {
    if (path.isEmpty) return null;
    try {
      return (await sha256.bind(File(path).openRead()).first).toString();
    } on FileSystemException {
      return null;
    }
  }

  static Future<void> write(
    File file, {
    required String name,
    required List<CampusCustomPortrait> portraits,
  }) async {
    final packName = _text(name);
    _checkEntryCount(portraits.length);
    final random = Random.secure();
    final id =
        List.generate(4, (_) => random.nextInt(1 << 30).toRadixString(36))
            .join('-');
    final entries = <Map<String, Object?>>[];
    var imageBytes = 0;
    for (final portrait in portraits) {
      final avatar = await _readFile(File(portrait.avatarPath), _maxImageBytes);
      final bust = await _readFile(File(portrait.bustPath), _maxImageBytes);
      imageBytes += avatar.length + bust.length;
      if (imageBytes > maxBytes * 3 ~/ 4) {
        throw const FormatException('The portrait pack is over 48 MB.');
      }
      final source = portrait.sourcePath;
      final sourceDigest =
          portrait.sourceDigest ?? await fingerprintSource(source);
      final fallbackLabel = '$packName ${entries.length + 1}';
      final rawLabel = (portrait.label ??
              (source.isEmpty
                  ? fallbackLabel
                  : File(source)
                      .uri
                      .pathSegments
                      .lastWhere((s) => s.isNotEmpty, orElse: () => '')
                      .replaceFirst(RegExp(r'\.[^.]+$'), '')))
          .trim();
      final resolvedLabel = rawLabel.isEmpty ? fallbackLabel : rawLabel;
      final label = resolvedLabel.length > 80
          ? resolvedLabel.substring(0, 80).trimRight()
          : resolvedLabel;
      entries.add({
        'id': '${entries.length + 1}',
        'label': label,
        'avatar': base64Encode(avatar),
        'bust': base64Encode(bust),
        'palette': portrait.paletteColors,
        if (sourceDigest != null) 'sourceDigest': sourceDigest,
        if (portrait.generatedSprite case final sprite?)
          'sprite': sprite.toJson(),
      });
    }
    final encoded = utf8.encode(jsonEncode({
      'format': _format,
      'version': 1,
      'id': id,
      'name': packName,
      'entries': entries,
    }));
    if (encoded.length > maxBytes) {
      throw const FormatException('The portrait pack is over 48 MB.');
    }
    await file.writeAsBytes(encoded, flush: true);
  }

  static Future<(Directory?, List<CampusCustomPortrait>)> extract(
    File file,
    Directory storage, {
    required Map<String, CampusCustomPortrait> existingEntries,
  }) async {
    final raw = jsonDecode(utf8.decode(await _readFile(file, maxBytes)));
    if (raw is! Map || raw['format'] != _format || raw['version'] != 1) {
      throw const FormatException(
          'Unsupported portrait pack format or version.');
    }
    final name = _text(raw['name']);
    final id = _key(raw['id']);
    final revision = raw['revision'] ?? 1;
    if (revision is! int || revision < 1) {
      throw const FormatException('Invalid portrait pack revision.');
    }
    final entries = raw['entries'];
    if (entries is! List) {
      throw const FormatException('Missing portrait pack entries.');
    }
    _checkEntryCount(entries.length);
    final ids = <String>{};
    Directory? output;
    final portraits = <CampusCustomPortrait>[];
    try {
      for (final entry in entries) {
        if (entry is! Map) {
          throw const FormatException('Invalid portrait pack entry.');
        }
        final entryId = _key(entry['id']);
        if (!ids.add(entryId)) {
          throw const FormatException('Duplicate character in the pack.');
        }
        final key = '$id/$entryId';
        final sourceDigest = entry['sourceDigest'];
        if (sourceDigest != null &&
            (sourceDigest is! String ||
                !_sourceDigestPattern.hasMatch(sourceDigest))) {
          throw const FormatException('Invalid source image fingerprint.');
        }
        final previous = existingEntries[key];
        if (previous != null && previous.packRevision >= revision) {
          // Older installs can gain the source match without duplicating the art.
          if (previous.sourceDigest == null && sourceDigest is String) {
            portraits.add(previous.copyWith(sourceDigest: sourceDigest));
          }
          continue;
        }
        final label = _text(entry['label']);
        final palette = entry['palette'];
        if (palette is! List || palette.length != 3 || !palette.every(_color)) {
          throw const FormatException('A portrait needs three ARGB colors.');
        }
        final sprite = _sprite(entry['sprite']);
        final avatar = await _png(entry['avatar'], 512, 512);
        final bust = await _png(entry['bust'], 600, 800);
        final dir = output ??= await storage.createTemp('pack_');
        final index = portraits.length + 1;
        final prefix = '${dir.path}${Platform.pathSeparator}$index';
        final avatarPath = '${prefix}_avatar.png';
        final bustPath = '${prefix}_bust.png';
        await File(avatarPath).writeAsBytes(avatar, flush: true);
        await File(bustPath).writeAsBytes(bust, flush: true);
        portraits.add(CampusCustomPortrait(
          avatarPath: avatarPath,
          bustPath: bustPath,
          sourcePath: '',
          paletteColors: List<int>.unmodifiable(palette.cast<int>()),
          generatedSprite: sprite,
          label: label,
          packName: name,
          packEntryKey: key,
          sourceDigest: sourceDigest as String?,
          packRevision: revision,
        ));
      }
      return (output, portraits);
    } catch (_) {
      if (output != null) await output.delete(recursive: true);
      rethrow;
    }
  }

  static Future<Uint8List> _readFile(File file, int limit) async {
    final input = await file.open();
    try {
      final length = await input.length();
      if (length <= 0 || length > limit) {
        throw const FormatException(
            'The portrait pack or image is too large or empty.');
      }
      return await input.read(length);
    } finally {
      await input.close();
    }
  }

  static String _text(Object? value) {
    if (value is! String || value.trim().isEmpty || value.length > 80) {
      throw const FormatException(
          'A portrait pack name or label is missing or too long.');
    }
    return value.trim();
  }

  static String _key(Object? value) {
    if (value is! String || !_keyPattern.hasMatch(value)) {
      throw const FormatException('Invalid portrait pack or entry ID.');
    }
    return value;
  }

  static void _checkEntryCount(int count) {
    if (count == 0 || count > maxEntries) {
      throw const FormatException('A portrait pack needs 1 to 32 characters.');
    }
  }

  static bool _color(Object? value) =>
      value is int && value >= 0 && value <= 0xffffffff;

  static CampusSpriteCustomization? _sprite(Object? value) {
    if (value == null) return null;
    if (value is! Map) throw const FormatException('Invalid chibi appearance.');
    for (final key in [
      'hairColorHex',
      'skinColorHex',
      'irisColorHex',
      'shirtColorHex',
      'collarColorHex'
    ]) {
      if (value.containsKey(key) && !_color(value[key])) {
        throw const FormatException('Invalid chibi color.');
      }
    }
    for (final key in ['hairStyle', 'clothes', 'bag']) {
      if (value.containsKey(key)) _key(value[key]);
    }
    for (final key in ['glasses', 'isWoman']) {
      if (value.containsKey(key) && value[key] is! bool) {
        throw const FormatException('Invalid chibi appearance flag.');
      }
    }
    if (value.containsKey('glassesShape') &&
        !CampusGlassesShape.values
            .asNameMap()
            .containsKey(value['glassesShape'])) {
      throw const FormatException('Invalid glasses frame shape.');
    }
    if (value.containsKey('facialHair') &&
        !CampusFacialHair.values.asNameMap().containsKey(value['facialHair'])) {
      throw const FormatException('Invalid facial hair style.');
    }
    return CampusSpriteCustomization.tryFromJson(value);
  }

  static Future<Uint8List> _png(Object? value, int width, int height) async {
    if (value is! String || value.length > ((_maxImageBytes + 2) ~/ 3) * 4) {
      throw const FormatException('Missing or oversized portrait image.');
    }
    final bytes = base64Decode(value);
    if (bytes.length < 33 || bytes.length > _maxImageBytes) {
      throw const FormatException('Invalid portrait PNG.');
    }
    final header = ByteData.sublistView(bytes);
    if (header.getUint32(0) != 0x89504e47 ||
        header.getUint32(4) != 0x0d0a1a0a ||
        header.getUint32(12) != 0x49484452 ||
        header.getUint32(16) != width ||
        header.getUint32(20) != height) {
      throw const FormatException('Invalid portrait PNG size or format.');
    }
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      if (codec.frameCount != 1) {
        throw const FormatException('A portrait pack requires static PNGs.');
      }
      final frame = await codec.getNextFrame();
      frame.image.dispose();
      return bytes;
    } finally {
      codec.dispose();
    }
  }
}
