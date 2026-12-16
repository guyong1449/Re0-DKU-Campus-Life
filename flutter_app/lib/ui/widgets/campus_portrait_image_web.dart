import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../platform/portrait_io.dart' show File;

/// Crops and pack entries get unique paths. Let Flutter cache decoded images
/// across rebuilds without keeping a second in-memory copy of the whole library.
class CampusPortraitImage extends ImageProvider<CampusPortraitImage> {
  const CampusPortraitImage(this.file);

  final File file;

  @override
  Future<CampusPortraitImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    CampusPortraitImage key,
    ImageDecoderCallback decode,
  ) =>
      MultiFrameImageStreamCompleter(
        codec: key._decode(decode),
        scale: 1,
        debugLabel: key.file.path,
      );

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = await file.readAsBytes();
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is CampusPortraitImage && file.path == other.file.path;

  @override
  int get hashCode => file.path.hashCode;
}
