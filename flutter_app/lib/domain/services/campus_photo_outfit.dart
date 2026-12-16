import 'dart:typed_data';

/// A 48x64 RGBA bust, already white-balanced by the caller. Only override
/// the palette fallback when both shoulders frame a lighter shirt.
({String clothes, int shirt, int collar})? detectPhotoOutfit(Uint8List pixels) {
  if (pixels.length != 48 * 64 * 4) return null;
  int color(int x, int y) {
    final i = (y * 48 + x) * 4;
    if (pixels[i + 3] < 240) return -1;
    return (pixels[i] << 16) | (pixels[i + 1] << 8) | pixels[i + 2];
  }

  int red(int c) => c >> 16;
  int green(int c) => (c >> 8) & 255;
  int blue(int c) => c & 255;
  int light(int c) => (red(c) + 2 * green(c) + blue(c)) >> 2;
  bool dark(int c) => c >= 0 && light(c) < 110 && red(c) - blue(c) < 25;
  bool linen(int c) =>
      c >= 0 &&
      light(c) > 150 &&
      red(c) - blue(c) < 16 &&
      red(c) - green(c) < 12 &&
      blue(c) - red(c) < 85;
  int median(List<int> values) {
    values.sort((a, b) => light(a).compareTo(light(b)));
    return values[values.length ~/ 2];
  }

  final left = <int>[], right = <int>[], inner = <int>[];
  final widths = <int>[];
  var ties = 0;
  var last = -1;
  for (var y = 45; y <= 62; y++) {
    final a = [
      for (var x = 4; x < 13; x++)
        if (dark(color(x, y))) color(x, y)
    ];
    final b = [
      for (var x = 35; x < 44; x++)
        if (dark(color(x, y))) color(x, y)
    ];
    if (a.length < 6 || b.length < 6) continue;
    final xs = [
      for (var x = 13; x < 35; x++)
        if (linen(color(x, y))) x
    ];
    if (xs.length < 5 ||
        xs.length > 20 ||
        (xs.first + xs.last - 47).abs() > 10) {
      continue;
    }
    // A tie splits the light shirt into two strips across several rows.
    final gaps = xs.last - xs.first + 1 - xs.length;
    if (gaps > 6) continue;
    if (gaps >= 2) {
      final gap = [
        for (var x = xs.first + 1; x < xs.last; x++)
          if (!linen(color(x, y))) x
      ];
      if (gap.last - gap.first + 1 != gaps ||
          gap.first - xs.first < 2 ||
          xs.last - gap.last < 2 ||
          !gap.any((x) => dark(color(x, y)))) {
        continue;
      }
      ties++;
    }
    if (last >= 0 && y - last > 3) return null;
    last = y;
    widths.add(xs.last - xs.first + 1);
    left.addAll(a);
    right.addAll(b);
    inner.addAll(xs.map((x) => color(x, y)));
  }
  if (widths.length < 7 || last < 57) return null;
  final l = median(left), r = median(right);
  if ((red(l) - red(r)).abs() +
          (green(l) - green(r)).abs() +
          (blue(l) - blue(r)).abs() >
      95) {
    return null;
  }
  // Dark bands continuous above the shoulders may be hair or background.
  for (final start in [5, 36]) {
    var count = 0;
    for (var y = 26; y < 40; y++) {
      for (var x = start; x < start + 7; x++) {
        final c = color(x, y);
        final side = start == 5 ? l : r;
        if (c >= 0 &&
            (red(c) - red(side)).abs() +
                    (green(c) - green(side)).abs() +
                    (blue(c) - blue(side)).abs() <
                64) {
          count++;
        }
      }
    }
    if (count > 58) return null;
  }
  final outer = median([...left, ...right]), collar = median(inner);
  if (light(collar) - light(outer) < 85) return null;
  // Compare three rows at either end to suppress isolated highlights.
  final taper = widths.take(3).reduce((a, b) => a + b) -
      widths.reversed.take(3).reduce((a, b) => a + b);
  if (ties < 5 && taper < 4) return null;
  return (
    clothes: ties >= 5 ? 'tailoredSuit' : 'blazer',
    shirt: 0xff000000 | outer,
    collar: 0xff000000 | collar
  );
}
