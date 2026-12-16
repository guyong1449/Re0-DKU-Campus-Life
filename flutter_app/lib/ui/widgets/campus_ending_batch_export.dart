import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../../platform/browser_files.dart';
import '../campus_audio.dart';
import '../campus_keepsake_copy.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report.dart';
import 'campus_career_report_colors.dart';
import 'campus_career_report_style.dart';
import 'campus_ending_export.dart';
import 'campus_item_icon.dart';

Future<void> showCampusEndingBatchExportDialog(
  BuildContext context, {
  required CampusRun run,
  required CampusAppearance appearance,
  required GameCatalog catalog,
  Set<String> unlockedEndingIds = const {},
  String? initialEndingId,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => _CampusEndingBatchExportDialog(
      run: run,
      appearance: appearance,
      catalog: catalog,
      unlockedEndingIds: unlockedEndingIds,
      initialEndingId: initialEndingId,
    ),
  );
}

class _CampusEndingBatchExportDialog extends StatefulWidget {
  const _CampusEndingBatchExportDialog({
    required this.run,
    required this.appearance,
    required this.catalog,
    required this.unlockedEndingIds,
    this.initialEndingId,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final GameCatalog catalog;
  final Set<String> unlockedEndingIds;
  final String? initialEndingId;

  @override
  State<_CampusEndingBatchExportDialog> createState() =>
      _CampusEndingBatchExportDialogState();
}

class _CampusEndingBatchExportDialogState
    extends State<_CampusEndingBatchExportDialog> {
  bool _exportCard = true;
  bool _includeQuote = true;
  bool _includeMonologue = true;

  bool _exporting = false;
  bool _cancelled = false;
  int _completedCount = 0;
  int _totalCount = 0;
  String _currentTitle = '';

  late final List<String> _regularIds;
  late final List<String> _hiddenIds;
  late final List<String> _allIds;
  late final Set<String> _effectiveUnlockedIds;
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _regularIds = [
      for (final ending in roguelikeEndingCatalog.values)
        if (!ending.isHiddenIf) ending.id,
      sprintUnfinishedEnding.id,
    ];
    _hiddenIds = [
      for (final ending in roguelikeEndingCatalog.values)
        if (ending.isHiddenIf) ending.id,
    ];
    _allIds = [..._regularIds, ..._hiddenIds];

    final composite = evaluateCompositeRoguelikeEnding(widget.run);
    final finished = widget.run.phase == CampusPhase.finale ||
        widget.run.roguelikeCounters['campaignComplete'] == 1;
    _effectiveUnlockedIds = <String>{
      for (final id in _allIds)
        if (widget.unlockedEndingIds.contains(id) ||
            widget.unlockedEndingIds.contains('sprint:$id') ||
            (finished && composite.allUnlockedIds.contains(id)))
          id,
    };

    if (_effectiveUnlockedIds.isNotEmpty) {
      _selectedIds = {..._effectiveUnlockedIds};
    } else if (widget.initialEndingId != null &&
        _allIds.contains(widget.initialEndingId)) {
      _selectedIds = {widget.initialEndingId!};
    } else {
      _selectedIds = {..._regularIds};
    }
  }

  String _safeFileName(String name) =>
      name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-').trim();

  Future<void> _startBatchExport() async {
    if (_exporting || _selectedIds.isEmpty) return;
    final orderedIds = [
      for (final id in _allIds)
        if (_selectedIds.contains(id)) id,
    ];
    if (orderedIds.isEmpty) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final overlay = Overlay.of(context, rootOverlay: true);
    final isChinese = context.isChinese;
    final keepsakes = [
      for (final id in widget.run.memories)
        if (campusKeepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];
    final keepsakeLabels = [for (final k in keepsakes) k.label];
    final keepsakeIcons = {for (final k in keepsakes) k.label: k.item};

    setState(() {
      _exporting = true;
      _cancelled = false;
      _completedCount = 0;
      _totalCount = orderedIds.length;
      _currentTitle = '';
    });

    final singleMode = orderedIds.length == 1;
    Directory? temporary;
    OverlayEntry? entry;

    try {
      final webFiles = <String, Uint8List>{};
      if (!kIsWeb) {
        temporary = await Directory.systemTemp.createTemp(
          singleMode ? 'cs306-ending-' : 'cs306-ending-batch-',
        );
      }
      final preparedFiles = <Map<String, String>>[];

      for (var i = 0; i < orderedIds.length; i++) {
        if (!mounted || _cancelled) break;
        final endingId = orderedIds[i];
        final ending = r101EndingFor(endingId, widget.run);
        final endingTitle = isChinese ? ending.titleZh : ending.titleEn;

        if (mounted) {
          setState(() {
            _completedCount = i;
            _currentTitle = endingTitle;
          });
        }

        final sheetKey = GlobalKey();
        final cardEndKey = GlobalKey();

        entry = OverlayEntry(
          builder: (_) => Positioned(
            left: -2400,
            top: 0,
            child: IgnorePointer(
              child: Material(
                type: MaterialType.transparency,
                child: SizedBox(
                  width: 390,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: CampusExportScope(
                      exporting: true,
                      child: CampusEndingExportBoundary(
                        key: sheetKey,
                        child: ColoredBox(
                          color: careerReportPaper,
                          child: CampusCareerReport(
                            run: widget.run,
                            catalog: widget.catalog,
                            cardEndKey: cardEndKey,
                            appearance: widget.appearance,
                            previewEndingId: endingId,
                            unlockedEndingIds: _effectiveUnlockedIds,
                            keepsakes: keepsakeLabels,
                            keepsakeIcons: keepsakeIcons,
                            showEndingQuote: _includeQuote,
                            showEndingMonologue: _includeMonologue,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        overlay.insert(entry);
        await WidgetsBinding.instance.endOfFrame;
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || _cancelled) break;

        final sheet = sheetKey.currentContext;
        if (sheet != null && sheet.mounted) {
          final images = <Future<void>>[];
          void preload(Element element) {
            if (element.widget case final Image image) {
              images.add(
                precacheImage(image.image, element).catchError((_) {}),
              );
            }
            element.visitChildren(preload);
          }

          sheet.visitChildElements(preload);
          if (images.isNotEmpty) {
            await Future.wait(images);
            if (!mounted || _cancelled) break;
            await WidgetsBinding.instance.endOfFrame;
          }

          if (!mounted || _cancelled) break;
          if (sheet.mounted) {
            var boundary = sheet.findRenderObject()! as CampusEndingExportLayer;
            if (!boundary.hasCaptureLayer) {
              await WidgetsBinding.instance.endOfFrame;
              if (!mounted || _cancelled || !sheet.mounted) break;
              boundary = sheet.findRenderObject()! as CampusEndingExportLayer;
            }
            final cardEndRender =
                cardEndKey.currentContext?.findRenderObject() as RenderBox?;
            final height = (_exportCard && cardEndRender != null)
                ? cardEndRender
                    .localToGlobal(
                      Offset(0, cardEndRender.size.height),
                      ancestor: boundary,
                    )
                    .dy
                : boundary.size.height;

            final suffix = _exportCard
                ? (isChinese ? '卡片' : 'Card')
                : (isChinese ? '长图' : 'Long');
            final indexTag = (i + 1).toString().padLeft(2, '0');
            final exportName = singleMode
                ? '${_safeFileName(endingTitle)}-$suffix.png'
                : '${indexTag}_${_safeFileName(endingTitle)}-$suffix.png';
            if (kIsWeb) {
              webFiles[exportName] =
                  await encodeCampusEndingPng(boundary, height);
            } else {
              final tempFileName =
                  singleMode ? 'ending.png' : 'ending_$indexTag.png';
              final file = File('${temporary!.path}/$tempFileName');
              await writeCampusEndingPng(boundary, height, file);
              preparedFiles.add({'path': file.path, 'name': exportName});
            }
          }
        }

        entry.remove();
        entry = null;
      }

      if (!mounted ||
          _cancelled ||
          (preparedFiles.isEmpty && webFiles.isEmpty)) {
        if (mounted) {
          setState(() => _exporting = false);
        }
        return;
      }

      if (mounted) {
        setState(() {
          _completedCount = orderedIds.length;
          _currentTitle = isChinese ? '正在保存…' : 'Saving…';
        });
      }

      var savedCount = 0;
      try {
        if (kIsWeb) {
          if (singleMode) {
            downloadBrowserFile(
                webFiles.values.single, webFiles.keys.single, 'image/png');
          } else {
            downloadBrowserFile(encodeCampusEndingZip(webFiles),
                'DKU-Endings.zip', 'application/zip');
          }
          savedCount = webFiles.length;
        } else if (singleMode) {
          final saved = await campusEndingExportChannel.invokeMethod<bool>(
            'savePng',
            preparedFiles.first,
          );
          savedCount = saved == true ? 1 : 0;
        } else {
          final count = await campusEndingExportChannel.invokeMethod<int>(
            'savePngBatch',
            {'files': preparedFiles},
          );
          savedCount = count ?? 0;
        }
      } on MissingPluginException {
        final home =
            Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
        if (home != null && home.isNotEmpty) {
          final stamp = DateTime.now().millisecondsSinceEpoch;
          final outDir = Directory('$home/Downloads/DKU-Endings-$stamp')
            ..createSync(recursive: true);
          for (final item in preparedFiles) {
            final src = File(item['path']!);
            final dst = File('${outDir.path}/${item['name']}');
            await dst.writeAsBytes(await src.readAsBytes(), flush: true);
            savedCount++;
          }
        }
      }

      if (mounted) {
        navigator.pop();
      }
      if (savedCount > 0) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              isChinese
                  ? '已导出 $savedCount 张结局图片'
                  : 'Exported $savedCount ending ${savedCount == 1 ? 'image' : 'images'}',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _exporting = false);
      }
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            isChinese ? '图片导出失败，请重试' : 'Could not export images. Try again.',
          ),
        ),
      );
    } finally {
      entry?.remove();
      if (temporary != null) {
        try {
          await temporary.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.choose;
    final selectedCount = _selectedIds.length;

    return PopScope(
      canPop: !_exporting,
      child: Dialog(
        key: const ValueKey('campus-batch-export-dialog'),
        elevation: 0,
        backgroundColor: careerReportPaper,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderDefault, width: 0.75),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 580),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('Batch Export Endings', '批量导出结局'),
                        style: careerReportTitleStyle.copyWith(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w500,
                          color: careerReportInk,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    if (!_exporting)
                      IconButton(
                        tooltip: tr('Close', '关闭'),
                        onPressed: () => Navigator.of(context).pop(),
                        visualDensity: VisualDensity.compact,
                        splashRadius: 18,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: careerReportMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 0.6, color: careerReportRule),
              if (_exporting)
                _buildProgressBody(context)
              else
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _sectionLabel(tr('Format', '导出形式')),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _minimalToggle(
                                key: const ValueKey('batch-export-format-card'),
                                label: tr('Card', '卡片'),
                                selected: _exportCard,
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(() => _exportCard = true);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _minimalToggle(
                                key: const ValueKey('batch-export-format-long'),
                                label: tr('Long', '长图'),
                                selected: !_exportCard,
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(() => _exportCard = false);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _sectionLabel(tr('Content', '包含内容')),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _minimalToggle(
                                key:
                                    const ValueKey('batch-export-toggle-quote'),
                                label: tr('Epigraph', '外部引文'),
                                selected: _includeQuote,
                                showCheck: true,
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(
                                    () => _includeQuote = !_includeQuote,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _minimalToggle(
                                key: const ValueKey(
                                  'batch-export-toggle-monologue',
                                ),
                                label: tr('Monologue', '结局正文'),
                                selected: _includeMonologue,
                                showCheck: true,
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(
                                    () =>
                                        _includeMonologue = !_includeMonologue,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _sectionLabel(
                                tr(
                                  'Endings · $selectedCount / ${_allIds.length}',
                                  '结局范围 · $selectedCount / ${_allIds.length}',
                                ),
                              ),
                            ),
                            if (_effectiveUnlockedIds.isNotEmpty)
                              _quietLink(
                                label: tr('Unlocked', '已解锁'),
                                onTap: () {
                                  CampusAudio.playSoftTap();
                                  setState(() {
                                    _selectedIds
                                      ..clear()
                                      ..addAll(_effectiveUnlockedIds);
                                  });
                                },
                              ),
                            _quietLink(
                              label: tr('All', '全选'),
                              onTap: () {
                                CampusAudio.playSoftTap();
                                setState(() {
                                  _selectedIds
                                    ..clear()
                                    ..addAll(_allIds);
                                });
                              },
                            ),
                            _quietLink(
                              label: tr('Clear', '清空'),
                              onTap: () {
                                CampusAudio.playSoftTap();
                                setState(() => _selectedIds.clear());
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _groupHeader(tr('Regular', '常规结局')),
                        for (final id in _regularIds) _endingRow(context, id),
                        const SizedBox(height: 10),
                        _groupHeader(tr('Hidden IF', '隐藏 IF')),
                        for (final id in _hiddenIds) _endingRow(context, id),
                      ],
                    ),
                  ),
                ),
              const Divider(height: 1, thickness: 0.6, color: careerReportRule),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: _exporting
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => setState(() => _cancelled = true),
                            style: TextButton.styleFrom(
                              foregroundColor: careerReportMuted,
                              textStyle: careerReportLabelStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            child: Text(tr('Cancel', '取消')),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: careerReportMuted,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              textStyle: careerReportLabelStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            child: Text(tr('Cancel', '取消')),
                          ),
                          const Spacer(),
                          FilledButton(
                            key: const ValueKey('batch-export-confirm'),
                            onPressed:
                                selectedCount == 0 ? null : _startBatchExport,
                            style: FilledButton.styleFrom(
                              elevation: 0,
                              backgroundColor: seafoam,
                              foregroundColor: const Color(0xfffffaf2),
                              disabledBackgroundColor:
                                  careerReportRule.withValues(alpha: 0.7),
                              disabledForegroundColor: careerReportMuted,
                              minimumSize: const Size(0, 36),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: careerReportLabelStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.4,
                              ),
                            ),
                            child: Text(
                              tr(
                                'Export $selectedCount',
                                '导出 $selectedCount 张',
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBody(BuildContext context) {
    final tr = context.choose;
    final progress =
        _totalCount > 0 ? (_completedCount / _totalCount).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _currentTitle.isEmpty
                      ? tr('Preparing…', '准备中…')
                      : _currentTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: careerReportLabelStyle.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: careerReportInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$_completedCount / $_totalCount',
                style: careerReportLabelStyle.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: careerReportMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 2.5,
              backgroundColor: careerReportRule,
              color: seafoam,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: careerReportLabelStyle.copyWith(
          fontSize: 11.8,
          fontWeight: FontWeight.w400,
          color: careerReportMuted,
          letterSpacing: 0.4,
        ),
      );

  Widget _groupHeader(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          text,
          style: careerReportLabelStyle.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: careerReportMuted.withValues(alpha: 0.8),
            letterSpacing: 0.3,
          ),
        ),
      );

  Widget _quietLink({required String label, required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            label,
            style: careerReportLabelStyle.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: seafoam,
            ),
          ),
        ),
      );

  Widget _minimalToggle({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool showCheck = false,
  }) {
    final bg = selected
        ? Color.lerp(careerReportPaper, seafoam, 0.08)!
        : careerReportPaper;
    final border = selected ? seafoam.withValues(alpha: 0.65) : borderDefault;
    final fg = selected ? seafoam : careerReportInk;

    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: const Cubic(0.23, 1.0, 0.32, 1.0),
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 0.75),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showCheck) ...[
              Icon(
                selected ? Icons.check_rounded : Icons.remove_rounded,
                size: 13.5,
                color: selected ? seafoam : careerReportMuted,
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: careerReportLabelStyle.copyWith(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _endingRow(BuildContext context, String endingId) {
    final tr = context.choose;
    final ending = r101EndingFor(endingId, widget.run);
    final title = tr(ending.titleEn, ending.titleZh);
    final selected = _selectedIds.contains(endingId);
    final unlocked = _effectiveUnlockedIds.contains(endingId);
    final hasQuote = ending.posterQuoteZh.isNotEmpty;

    return InkWell(
      key: ValueKey('batch-export-ending-$endingId'),
      onTap: () {
        CampusAudio.playSoftTap();
        setState(() {
          if (selected) {
            _selectedIds.remove(endingId);
          } else {
            _selectedIds.add(endingId);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: careerReportRule, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                color: selected ? seafoam : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: selected ? seafoam : borderDefault,
                  width: 0.85,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 11,
                      color: Color(0xfffffaf2),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: careerReportLabelStyle.copyWith(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  color: unlocked
                      ? careerReportInk
                      : careerReportInk.withValues(alpha: 0.62),
                ),
              ),
            ),
            if (hasQuote) ...[
              const SizedBox(width: 6),
              Text(
                tr('Quote', '引文'),
                style: careerReportLabelStyle.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w400,
                  color: careerReportMuted.withValues(alpha: 0.72),
                ),
              ),
            ],
            if (!unlocked) ...[
              const SizedBox(width: 6),
              Text(
                tr('Locked', '未解锁'),
                style: careerReportLabelStyle.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w400,
                  color: careerReportMuted.withValues(alpha: 0.58),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// One download avoids browsers blocking successive automatic downloads.
Uint8List encodeCampusEndingZip(Map<String, Uint8List> files) {
  final archive = Archive();
  for (final file in files.entries) {
    archive.addFile(ArchiveFile.bytes(file.key, file.value)
      ..compression = CompressionType.none);
  }
  return ZipEncoder().encodeBytes(archive);
}
