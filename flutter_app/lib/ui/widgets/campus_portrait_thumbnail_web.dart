import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../../domain/models/campus_appearance.dart';

// Only the staged Web build advertises thumbnails. Plain flutter run keeps
// the existing assets without probing URLs that might not exist.
final _thumbnails = web.document
    .querySelector('meta[name="campus-thumbnails"]')
    ?.getAttribute('content')
    ?.split(' ')
    .toSet();

Widget studioThumbnail(CampusPortraitLook look, Widget original) {
  final stem = '${look.name}-${look.welcomeSmileFrame.name}';
  if (_thumbnails?.contains(stem) != true) return original;
  return ClipRect(
    child: Image.asset(
      'studio-thumbnails/$stem.webp',
      scale: 1,
      key: ValueKey('wata-face:${look.name}'),
      width: 72,
      height: 72,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => original,
    ),
  );
}
