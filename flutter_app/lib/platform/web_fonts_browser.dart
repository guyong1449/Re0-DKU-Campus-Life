import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

// Share the background load with navigation and save restoration. A failed
// request can be retried without registering the same face more than once.
Future<void>? _title;

Future<void> ensureGameFonts() {
  // Plain flutter run/build web has its original, unstaged font manifest.
  if (web.document
          .querySelector('meta[name="campus-fonts"][content="staged"]') ==
      null) {
    return Future.value();
  }
  return _title ??= _loadTitle();
}

Future<void> _loadTitle() async {
  try {
    final data = await rootBundle.load('assets/fonts/CampusTitle-Black.woff2');
    if (data.lengthInBytes < 48 ||
        data.getUint32(0) != 0x774f4632 ||
        data.getUint32(8) != data.lengthInBytes) {
      throw const FormatException('Invalid CampusTitle WOFF2 response');
    }
    await ui.loadFontFromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      fontFamily: 'CampusTitle',
    );
  } catch (_) {
    _title = null;
    rethrow;
  }
}
