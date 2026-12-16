import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:image/image.dart' as img;

import '../../platform/browser_files.dart';
import '../language.dart';
import 'campus_ending_export.dart' show campusEndingExportChannel;

enum _ReplayFormat {
  png('PNG', 'savePng'),
  gif('GIF', 'saveGif');

  const _ReplayFormat(this.label, this.method);

  final String label;
  final String method;
}

/// Saves the replay viewport without its in-app controls.
class CampusReplayExport extends StatefulWidget {
  const CampusReplayExport({
    super.key,
    required this.child,
    required this.title,
    required this.duration,
  });

  final Widget child;
  final String title;
  final Duration duration;

  @override
  State<CampusReplayExport> createState() => _CampusReplayExportState();
}

class _CampusReplayExportState extends State<CampusReplayExport> {
  final _captureKey = GlobalKey();
  bool _busy = false;
  int _restart = 0;

  RenderRepaintBoundary get _boundary =>
      _captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;

  bool get _canCapture => mounted && ModalRoute.of(context)?.isActive != false;

  Future<void> _export(_ReplayFormat format) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      if (format == _ReplayFormat.gif) _restart++;
    });
    Directory? temporary;
    try {
      final firstPaint = await _nextPaint();
      if (!_canCapture) return;
      final boundary = _boundary;
      final longestSide = boundary.size.longestSide;
      if (longestSide <= 0) throw StateError('The replay has no paint area');
      final bytes = switch (format) {
        _ReplayFormat.png => await _capturePng(
            boundary,
            math.min(2.0, 1280 / longestSide),
          ),
        _ReplayFormat.gif => await _captureGif(
            boundary,
            math.min(1.5, 480 / longestSide),
            firstPaint,
          ),
      };
      if (!_canCapture || bytes == null) return;

      final extension = format.name;
      final safeTitle =
          widget.title.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ').trim();
      final name = safeTitle.isEmpty ? 'replay' : safeTitle;
      if (kIsWeb) {
        downloadBrowserFile(bytes, '$name.$extension', 'image/$extension');
        return;
      }
      temporary = await Directory.systemTemp.createTemp('cs306-replay-');
      final file = File('${temporary.path}/replay.$extension');
      await file.writeAsBytes(bytes);
      if (!_canCapture) return;
      await campusEndingExportChannel.invokeMethod<bool>(format.method, {
        'path': file.path,
        'name': '$name.$extension',
      });
    } catch (error, stackTrace) {
      debugPrint('Could not export replay: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(context.choose(
              'Could not save the file. Try again.',
              '文件保存失败，请重试',
            )),
          ),
        );
      }
    } finally {
      if (temporary != null) {
        try {
          await temporary.delete(recursive: true);
        } on FileSystemException catch (error) {
          debugPrint('Could not delete temporary replay: $error');
        }
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Uint8List?> _captureGif(
    RenderRepaintBoundary boundary,
    double scale,
    Duration firstPaint,
  ) async {
    final duration = widget.duration.inMicroseconds.clamp(100000, 12000000);
    // Sample at up to 12 fps and keep the frame budget even for longer scenes.
    final interval = math.max(83334, (duration / 95).ceil());
    final frames = <_ReplayFrame>[];
    var elapsed = 0;
    while (_canCapture) {
      final image = await boundary.toImage(pixelRatio: scale);
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null) {
          throw StateError('The replay frame has no pixel data');
        }
        if (frames.isNotEmpty &&
            (image.width != frames.first.width ||
                image.height != frames.first.height)) {
          throw StateError('The replay viewport resized during capture');
        }
        final pixels =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        frames.add((
          width: image.width,
          height: image.height,
          micros: math.min(elapsed, duration),
          pixels: kIsWeb ? pixels : TransferableTypedData.fromList([pixels]),
        ));
      } finally {
        image.dispose();
      }
      if (elapsed >= duration) break;

      // Measure the same frame clock as the animation. Slow readback can
      // skip intermediate samples, but the last sample waits for the end.
      final target = math.min(duration, (elapsed ~/ interval + 1) * interval);
      do {
        if (!_canCapture) return null;
        elapsed = (await _nextPaint() - firstPaint).inMicroseconds;
      } while (elapsed < target);
    }
    return _canCapture ? compute(_encodeGif, frames) : null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        RepaintBoundary(
          key: _captureKey,
          child: KeyedSubtree(key: ValueKey(_restart), child: widget.child),
        ),
        PositionedDirectional(
          top: 4,
          end: 4,
          child: Material(
            color: colors.surface.withValues(alpha: .9),
            shape: const CircleBorder(),
            child: PopupMenuButton<_ReplayFormat>(
              key: const ValueKey('campus-replay-export'),
              tooltip: context.choose('Export replay', '导出回放'),
              enabled: !_busy,
              onSelected: _export,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded),
              itemBuilder: (_) => [
                for (final format in _ReplayFormat.values)
                  PopupMenuItem(value: format, child: Text(format.label)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<Duration> _nextPaint() {
  final result = Completer<Duration>();
  final binding = SchedulerBinding.instance;
  binding.addPostFrameCallback(result.complete);
  binding.scheduleFrame();
  return result.future;
}

Future<Uint8List> _capturePng(
  RenderRepaintBoundary boundary,
  double scale,
) async {
  final image = await boundary.toImage(pixelRatio: scale);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('The replay image has no PNG data');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
  }
}

typedef _ReplayFrame = ({
  int width,
  int height,
  int micros,
  Object pixels,
});

Future<Uint8List> _encodeGif(List<_ReplayFrame> frames) async {
  final encoder = img.GifEncoder(dither: img.DitherKernel.none);
  for (var i = 0; i < frames.length; i++) {
    // Web compute runs on the UI thread. Yield between frames.
    if (kIsWeb && i > 0) await Future<void>.delayed(Duration.zero);
    final frame = frames[i];
    final pixels = frame.pixels;
    final time = (frame.micros / 10000).round();
    final nextTime = i + 1 < frames.length
        ? (frames[i + 1].micros / 10000).round()
        : time + 10;
    encoder.addFrame(
      img.Image.fromBytes(
        width: frame.width,
        height: frame.height,
        bytes: pixels is Uint8List
            ? pixels.buffer
            : (pixels as TransferableTypedData).materialize(),
        bytesOffset: pixels is Uint8List ? pixels.offsetInBytes : 0,
        numChannels: 4,
      ),
      duration: math.max(2, nextTime - time),
    );
  }
  return encoder.finish()!;
}
