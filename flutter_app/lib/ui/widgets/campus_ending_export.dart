import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import 'campus_character_fx_palette.dart';

class CampusEndingExportView extends StatefulWidget {
  const CampusEndingExportView({
    super.key,
    required this.title,
    required this.builder,
    this.appearance,
  });

  final String title;
  final Widget Function(Key cardEnd) builder;
  final CampusAppearance? appearance;

  @override
  State<CampusEndingExportView> createState() => _CampusEndingExportViewState();
}

class _CampusEndingExportViewState extends State<CampusEndingExportView> {
  final _sheet = GlobalKey();
  final _cardEnd = GlobalKey();
  bool? _exportingCard;
  bool get _busy => _exportingCard != null;
  static const _channel = MethodChannel('edu.dku.cs306/ending-export');

  Future<void> _export(bool card) async {
    if (_busy) return;
    setState(() => _exportingCard = card);
    Directory? temporary;
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final sheet = _sheet.currentContext;
      if (sheet == null || !sheet.mounted) return;
      final images = <Future<void>>[];
      void preload(Element element) {
        if (element.widget case final Image image) {
          images.add(precacheImage(image.image, element));
        }
        element.visitChildren(preload);
      }

      // The report may be exported before its portrait and art finish decoding.
      sheet.visitChildElements(preload);
      if (images.isNotEmpty) {
        await Future.wait(images);
        if (!mounted) return;
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!mounted || !sheet.mounted) return;

      final boundary = sheet.findRenderObject()! as _EndingLayer;
      final end = _cardEnd.currentContext!.findRenderObject()! as RenderBox;
      final height = card
          ? end.localToGlobal(Offset(0, end.size.height), ancestor: boundary).dy
          : boundary.size.height;
      final label = card
          ? context.choose('Card', '卡片')
          : context.choose('Full report', '长图');
      final name = '${widget.title}-$label.png';
      temporary = await Directory.systemTemp.createTemp('cs306-ending-');
      final file = File('${temporary.path}/ending.png');
      await _writeEndingPng(boundary, height, file);
      if (!mounted) return;
      final saved = await _channel
          .invokeMethod<bool>('savePng', {'path': file.path, 'name': name});
      if (mounted && saved == true) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.choose('Image saved', '图片已保存'))));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(context.choose(
                'Could not save the image. Try again.', '图片保存失败，请重试'))));
      }
    } finally {
      try {
        if (temporary != null) await temporary.delete(recursive: true);
      } finally {
        if (mounted) setState(() => _exportingCard = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final triad = widget.appearance == null
        ? null
        : campusCharacterFxTriad(widget.appearance!.look);
    final primary = triad == null
        ? const Color(0xff2c6f65)
        : Color.lerp(const Color(0xff1e2a32), triad[0], 0.72)!;
    final secondary = triad == null
        ? const Color(0xff385f7c)
        : Color.lerp(const Color(0xff1e2a32), triad[1], 0.68)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _busy ? null : () => _export(true),
              icon: _exportingCard == true
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ))
                  : const Icon(Icons.style_outlined, size: 18),
              label: Text(context.choose('Export card', '导出纪念卡片')),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: secondary,
                side: BorderSide(color: secondary.withValues(alpha: 0.45)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _busy ? null : () => _export(false),
              icon: _exportingCard == false
                  ? SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: secondary,
                      ))
                  : const Icon(Icons.image_outlined, size: 18),
              label: Text(context.choose('Export full image', '导出完整长图')),
            ),
          ),
        ]),
      ),
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.14),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: _ExportBoundary(key: _sheet, child: widget.builder(_cardEnd)),
        ),
      ),
    ]);
  }
}

class _ExportBoundary extends SingleChildRenderObjectWidget {
  const _ExportBoundary({required super.key, required super.child});

  @override
  RenderRepaintBoundary createRenderObject(BuildContext context) =>
      _EndingLayer();
}

class _EndingLayer extends RenderRepaintBoundary {
  Future<ui.Image> capture(Rect area, double scale) =>
      (layer! as OffsetLayer).toImage(area, pixelRatio: scale);
}

// Render one strip at a time: a full career can exceed the GPU texture limit.
Future<void> _writeEndingPng(
    _EndingLayer boundary, double height, File file) async {
  // An integer scale keeps adjacent strips on the same pixel grid.
  final scale = boundary.size.width <= 600 ? 2.0 : 1.0;
  final width = (boundary.size.width * scale).ceil();
  final rows = (height * scale).ceil();
  final output = file.openWrite();
  try {
    output.add(const [137, 80, 78, 71, 13, 10, 26, 10]);
    final header = ByteData(13)
      ..setUint32(0, width)
      ..setUint32(4, rows)
      ..setUint8(8, 8)
      ..setUint8(9, 6);
    _chunk(output, 'IHDR', header.buffer.asUint8List());
    final compressed = zlib.encoder.startChunkedConversion(_ImageData(output));
    for (var top = 0; top < rows; top += 512) {
      final count = math.min(512, rows - top);
      final area = Rect.fromLTWH(0, top / scale, width / scale, count / scale);
      final image = await boundary.capture(area, scale);
      try {
        final data =
            await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
        if (data == null) throw StateError('No pixel data');
        final pixels =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        final stride = width * 4;
        final scanlines = Uint8List((stride + 1) * count);
        for (var row = 0; row < count; row++) {
          final start =
              row * (stride + 1) + 1; // Zero filter byte precedes each PNG row.
          scanlines.setRange(start, start + stride, pixels, row * stride);
        }
        compressed.add(scanlines);
      } finally {
        image.dispose();
      }
      await output.flush();
    }
    compressed.close();
    _chunk(output, 'IEND', const []);
  } finally {
    await output.close();
  }
}

class _ImageData implements Sink<List<int>> {
  const _ImageData(this.output);
  final IOSink output;
  @override
  void add(List<int> bytes) => _chunk(output, 'IDAT', bytes);
  @override
  void close() {}
}

final _crcTable = List<int>.generate(256, (i) {
  var crc = i;
  for (var bit = 0; bit < 8; bit++) {
    crc = (crc & 1) == 0 ? crc >>> 1 : (crc >>> 1) ^ 0xedb88320;
  }
  return crc;
});

void _chunk(IOSink output, String type, List<int> data) {
  final tag = type.codeUnits;
  var crc = 0xffffffff;
  for (final b in tag) {
    crc = (crc >>> 8) ^ _crcTable[(crc ^ b) & 255];
  }
  for (final b in data) {
    crc = (crc >>> 8) ^ _crcTable[(crc ^ b) & 255];
  }
  output.add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List());
  output.add(tag);
  output.add(data);
  output
      .add((ByteData(4)..setUint32(0, crc ^ 0xffffffff)).buffer.asUint8List());
}
