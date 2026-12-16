import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data' show BytesBuilder;
import 'dart:ui' as ui;

import 'package:archive/archive.dart' as archive;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../domain/models/campus_appearance.dart';
import '../../platform/browser_files.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_style.dart';

class CampusExportScope extends InheritedWidget {
  const CampusExportScope({
    super.key,
    required this.exporting,
    required super.child,
  });

  final bool exporting;

  static bool isExporting(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CampusExportScope>()
          ?.exporting ??
      false;

  @override
  bool updateShouldNotify(CampusExportScope oldWidget) =>
      exporting != oldWidget.exporting;
}

class CampusEndingExportController extends ChangeNotifier {
  bool? _exportingCard;
  Future<void> Function(bool card)? _onExport;

  bool get isBusy => _exportingCard != null;
  bool get isExportingCard => _exportingCard == true;
  bool get isExportingFull => _exportingCard == false;

  void _attach(Future<void> Function(bool card) onExport) {
    _onExport = onExport;
  }

  void _detach(Future<void> Function(bool card) onExport) {
    if (identical(_onExport, onExport)) {
      _onExport = null;
    }
  }

  void _setExportingCard(bool? value) {
    if (_exportingCard == value) return;
    _exportingCard = value;
    notifyListeners();
  }

  Future<void> exportCard() {
    final handler = _onExport;
    if (handler == null) {
      throw StateError(
        'CampusEndingExportController is not attached to a CampusEndingExportView.',
      );
    }
    return handler(true);
  }

  Future<void> exportFull() {
    final handler = _onExport;
    if (handler == null) {
      throw StateError(
        'CampusEndingExportController is not attached to a CampusEndingExportView.',
      );
    }
    return handler(false);
  }

  @override
  void dispose() {
    _onExport = null;
    super.dispose();
  }
}

class CampusEndingExportIconButtons extends StatelessWidget {
  const CampusEndingExportIconButtons({
    super.key,
    this.appearance,
    required this.busy,
    required this.exportingCard,
    required this.exportingFull,
    required this.onExportCard,
    required this.onExportFull,
    this.onBatchExport,
  });

  final CampusAppearance? appearance;
  final bool busy;
  final bool exportingCard;
  final bool exportingFull;
  final VoidCallback onExportCard;
  final VoidCallback onExportFull;
  final VoidCallback? onBatchExport;

  @override
  Widget build(BuildContext context) {
    Widget buildIconBtn({
      required Key key,
      required IconData icon,
      required String tooltip,
      required bool loading,
      required VoidCallback onPressed,
    }) {
      return IconButton(
        key: key,
        tooltip: tooltip,
        onPressed: busy ? null : onPressed,
        style: IconButton.styleFrom(
          backgroundColor: careerReportPaper,
          foregroundColor: gameInk,
          disabledBackgroundColor: careerReportPaper.withValues(alpha: 0.6),
          disabledForegroundColor: gameInk.withValues(alpha: 0.55),
          side: const BorderSide(color: borderDefault, width: 0.75),
          minimumSize: const Size(30, 30),
          maximumSize: const Size(30, 30),
          fixedSize: const Size(30, 30),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: loading
            ? const SizedBox.square(
                dimension: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 1.7,
                  color: gameInk,
                ),
              )
            : Icon(icon, size: 15),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildIconBtn(
          key: const ValueKey('campus-export-card'),
          icon: Icons.style_outlined,
          tooltip: context.choose('Export Card', '导出卡片'),
          loading: exportingCard,
          onPressed: onExportCard,
        ),
        const SizedBox(width: 6),
        buildIconBtn(
          key: const ValueKey('campus-export-full'),
          icon: Icons.image_outlined,
          tooltip: context.choose('Export Long', '导出长图'),
          loading: exportingFull,
          onPressed: onExportFull,
        ),
        if (onBatchExport != null) ...[
          const SizedBox(width: 6),
          buildIconBtn(
            key: const ValueKey('campus-export-batch'),
            icon: Icons.collections_bookmark_outlined,
            tooltip: context.choose('Batch Export', '批量导出'),
            loading: false,
            onPressed: onBatchExport!,
          ),
        ],
      ],
    );
  }
}

class CampusEndingExportActionRow extends StatelessWidget {
  const CampusEndingExportActionRow({
    super.key,
    this.appearance,
    required this.busy,
    required this.exportingCard,
    required this.exportingFull,
    required this.onExportCard,
    required this.onExportFull,
  });

  final CampusAppearance? appearance;
  final bool busy;
  final bool exportingCard;
  final bool exportingFull;
  final VoidCallback onExportCard;
  final VoidCallback onExportFull;

  @override
  Widget build(BuildContext context) {
    final textStyle = careerReportLabelStyle.copyWith(
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.4,
    );
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            key: const ValueKey('campus-export-card'),
            style: FilledButton.styleFrom(
              elevation: 0,
              backgroundColor: careerReportPaper,
              foregroundColor: gameInk,
              disabledBackgroundColor: careerReportPaper.withValues(alpha: 0.6),
              disabledForegroundColor: gameInk.withValues(alpha: 0.55),
              side: const BorderSide(color: borderDefault, width: 0.8),
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              textStyle: textStyle,
            ),
            onPressed: busy ? null : onExportCard,
            child: _exportButtonContent(
              icon: Icons.style_outlined,
              label: context.choose('Export Card', '导出卡片'),
              loading: exportingCard,
              foreground: gameInk,
              iconSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton(
            key: const ValueKey('campus-export-full'),
            style: OutlinedButton.styleFrom(
              elevation: 0,
              backgroundColor: careerReportPaper,
              foregroundColor: gameInk,
              disabledForegroundColor: gameInk.withValues(alpha: 0.55),
              side: const BorderSide(color: borderDefault, width: 0.8),
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              textStyle: textStyle,
            ),
            onPressed: busy ? null : onExportFull,
            child: _exportButtonContent(
              icon: Icons.image_outlined,
              label: context.choose('Export Long', '导出长图'),
              loading: exportingFull,
              foreground: gameInk,
              iconSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}

Widget _exportButtonContent({
  required IconData icon,
  required String label,
  required bool loading,
  required Color foreground,
  required double iconSize,
}) {
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          SizedBox.square(
            dimension: iconSize - 1,
            child: CircularProgressIndicator(
              strokeWidth: 1.7,
              color: foreground,
            ),
          )
        else
          Icon(icon, size: iconSize, color: foreground),
        const SizedBox(width: 6),
        Text(label, maxLines: 1, softWrap: false),
      ],
    ),
  );
}

class CampusEndingExportView extends StatefulWidget {
  const CampusEndingExportView({
    super.key,
    required this.title,
    required this.builder,
    this.appearance,
    this.controller,
    this.showInlineExportBar = true,
  });

  final String title;
  final Widget Function(Key cardEnd) builder;
  final CampusAppearance? appearance;
  final CampusEndingExportController? controller;
  final bool showInlineExportBar;

  @override
  State<CampusEndingExportView> createState() => _CampusEndingExportViewState();
}

class _CampusEndingExportViewState extends State<CampusEndingExportView> {
  final _sheet = GlobalKey();
  final _reportBody = GlobalKey();
  final _cardEnd = GlobalKey();
  bool? _exportingCard;
  bool get _busy => _exportingCard != null;
  static const _channel = MethodChannel('edu.dku.cs306/ending-export');

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(_export);
  }

  @override
  void didUpdateWidget(covariant CampusEndingExportView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(_export);
      widget.controller?._attach(_export);
      widget.controller?._setExportingCard(_exportingCard);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(_export);
    super.dispose();
  }

  Future<void> _export(bool card) async {
    if (_busy) return;
    setState(() => _exportingCard = card);
    widget.controller?._setExportingCard(card);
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

      var boundary = sheet.findRenderObject()! as CampusEndingExportLayer;
      if (!boundary.hasCaptureLayer) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !sheet.mounted) return;
        boundary = sheet.findRenderObject()! as CampusEndingExportLayer;
      }
      final end = _cardEnd.currentContext!.findRenderObject()! as RenderBox;
      final height = card
          ? end.localToGlobal(Offset(0, end.size.height), ancestor: boundary).dy
          : boundary.size.height;
      final label = card
          ? context.choose('Card', '卡片')
          : context.choose('Full report', '长图');
      final name = '${widget.title}-$label.png';
      if (kIsWeb) {
        final bytes = await encodeCampusEndingPng(boundary, height);
        if (mounted) downloadBrowserFile(bytes, name, 'image/png');
        return;
      }
      temporary = await Directory.systemTemp.createTemp('cs306-ending-');
      final file = File('${temporary.path}/ending.png');
      await writeCampusEndingPng(boundary, height, file);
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
      if (mounted) {
        widget.controller?._setExportingCard(null);
        setState(() => _exportingCard = null);
      }
      if (temporary != null) {
        try {
          await temporary.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = ColoredBox(
      key: _reportBody,
      color: careerReportPaper,
      child: widget.builder(_cardEnd),
    );
    final inlineTextStyle = careerReportLabelStyle.copyWith(
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: careerReportRule, width: 0.7),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11.3),
          child: CampusExportScope(
            exporting: _busy,
            // Long reports only need a sheet-sized layer for image capture.
            child: _busy
                ? CampusEndingExportBoundary(key: _sheet, child: report)
                : report,
          ),
        ),
      ),
      if (widget.showInlineExportBar) ...[
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Icon(Icons.download_rounded, size: 15, color: softInk),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  context.choose('Export', '导出'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: careerReportLabelStyle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: softInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('campus-export-card'),
                style: FilledButton.styleFrom(
                  elevation: 0,
                  backgroundColor: careerReportPaper,
                  foregroundColor: gameInk,
                  disabledBackgroundColor:
                      careerReportPaper.withValues(alpha: 0.6),
                  disabledForegroundColor: gameInk.withValues(alpha: 0.55),
                  side: const BorderSide(
                    color: borderDefault,
                    width: 0.7,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: inlineTextStyle,
                ),
                onPressed: _busy ? null : () => _export(true),
                child: _exportButtonContent(
                  icon: Icons.style_outlined,
                  label: context.choose('Card', '卡片'),
                  loading: _exportingCard == true,
                  foreground: gameInk,
                  iconSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                key: const ValueKey('campus-export-full'),
                style: OutlinedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: careerReportPaper,
                  foregroundColor: gameInk,
                  disabledForegroundColor: gameInk.withValues(alpha: 0.55),
                  side: const BorderSide(color: borderDefault, width: 0.7),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: inlineTextStyle,
                ),
                onPressed: _busy ? null : () => _export(false),
                child: _exportButtonContent(
                  icon: Icons.image_outlined,
                  label: context.choose('Long', '长图'),
                  loading: _exportingCard == false,
                  foreground: gameInk,
                  iconSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    ]);
  }
}

const campusEndingExportChannel = MethodChannel('edu.dku.cs306/ending-export');

class CampusEndingExportBoundary extends SingleChildRenderObjectWidget {
  const CampusEndingExportBoundary({required super.key, required super.child});

  @override
  RenderRepaintBoundary createRenderObject(BuildContext context) =>
      CampusEndingExportLayer();
}

class CampusEndingExportLayer extends RenderRepaintBoundary {
  bool get hasCaptureLayer => layer is OffsetLayer;

  Future<ui.Image> capture(Rect area, double scale) {
    final captureLayer = layer;
    if (captureLayer is! OffsetLayer) {
      throw StateError('The report must be painted before it can be exported');
    }
    return captureLayer.toImage(area, pixelRatio: scale);
  }
}

// Render one strip at a time: a full career can exceed the GPU texture limit.
Future<void> writeCampusEndingPng(
    CampusEndingExportLayer boundary, double height, File file) async {
  final output = file.openWrite();
  try {
    final compressed =
        zlib.encoder.startChunkedConversion(_ImageData(output.add));
    await _renderEndingPng(boundary, height, output.add, (strip) {
      compressed.add(strip);
      return output.flush();
    }, compressed.close);
  } finally {
    await output.close();
  }
}

// Browser downloads need a complete blob and dart:io's streaming zlib is
// unavailable. Keep the GPU capture tiled, even for very long reports.
Future<Uint8List> encodeCampusEndingPng(
    CampusEndingExportLayer boundary, double height) async {
  final output = BytesBuilder(copy: false);
  final pixels = BytesBuilder(copy: false);
  await _renderEndingPng(boundary, height, output.add, (strip) async {
    pixels.add(strip);
  }, () {
    final compressed =
        const archive.ZLibEncoder().encodeBytes(pixels.takeBytes(), level: 1);
    _chunk(output.add, 'IDAT', compressed);
  });
  return output.takeBytes();
}

Future<void> _renderEndingPng(
    CampusEndingExportLayer boundary,
    double height,
    void Function(List<int>) output,
    Future<void> Function(Uint8List) addStrip,
    VoidCallback finish) async {
  // An integer scale keeps adjacent strips on the same pixel grid.
  final scale = boundary.size.width <= 600 ? 2.0 : 1.0;
  final width = math.max(1, (boundary.size.width * scale).floor());
  final rows = math.max(1, (height * scale).floor());
  output(const [137, 80, 78, 71, 13, 10, 26, 10]);
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, rows)
    ..setUint8(8, 8)
    ..setUint8(9, 6);
  _chunk(output, 'IHDR', header.buffer.asUint8List());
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
      final srcStride = image.width * 4;
      final copyBytes = math.min(stride, srcStride);
      final copyRows = math.min(count, image.height);
      final scanlines = Uint8List((stride + 1) * count);
      for (var row = 0; row < copyRows; row++) {
        final start =
            row * (stride + 1) + 1; // Zero filter byte precedes each PNG row.
        scanlines.setRange(start, start + copyBytes, pixels, row * srcStride);
      }
      await addStrip(scanlines);
    } finally {
      image.dispose();
    }
  }
  finish();
  _chunk(output, 'IEND', const []);
}

class _ImageData implements Sink<List<int>> {
  const _ImageData(this.output);
  final void Function(List<int>) output;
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

void _chunk(void Function(List<int>) output, String type, List<int> data) {
  final tag = type.codeUnits;
  var crc = 0xffffffff;
  for (final b in tag) {
    crc = (crc >>> 8) ^ _crcTable[(crc ^ b) & 255];
  }
  for (final b in data) {
    crc = (crc >>> 8) ^ _crcTable[(crc ^ b) & 255];
  }
  output((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List());
  output(tag);
  output(data);
  output((ByteData(4)..setUint32(0, crc ^ 0xffffffff)).buffer.asUint8List());
}
