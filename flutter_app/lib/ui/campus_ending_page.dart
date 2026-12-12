import 'dart:async';
import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_gameplay_week_progression.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_keepsake_copy.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_career_report_style.dart';
import 'widgets/campus_ending_batch_export.dart';
import 'widgets/campus_ending_export.dart';
import 'widgets/campus_item_icon.dart';

const _endingPrimaryAccent = seafoam;

Widget _buildOverviewExportButtons(
  CampusEndingExportController controller,
  CampusAppearance appearance, {
  VoidCallback? onBatchExport,
}) {
  return AnimatedBuilder(
    animation: controller,
    builder: (context, _) => CampusEndingExportIconButtons(
      appearance: appearance,
      busy: controller.isBusy,
      exportingCard: controller.isExportingCard,
      exportingFull: controller.isExportingFull,
      onExportCard: () => unawaited(controller.exportCard()),
      onExportFull: () => unawaited(controller.exportFull()),
      onBatchExport: onBatchExport,
    ),
  );
}

List<({CampusCopy label, CampusItemArt item})> _keepsakesForRun(
  CampusRun run,
) =>
    [
      for (final id in run.memories)
        if (campusKeepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];

class CampusEndingPage extends StatefulWidget {
  const CampusEndingPage({
    super.key,
    required this.run,
    required this.appearance,
    required this.catalog,
    required this.onHome,
    this.onNewRun,
    this.onExtendToFull,
    this.onSelectPrimaryEnding,
    this.unlockedEndingIds = const {},
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final GameCatalog catalog;
  final VoidCallback onHome;
  final Future<void> Function()? onNewRun;
  final Future<void> Function()? onExtendToFull;
  final Future<void> Function(String endingId)? onSelectPrimaryEnding;
  final Set<String> unlockedEndingIds;

  @override
  State<CampusEndingPage> createState() => _CampusEndingPageState();
}

class _CampusEndingPageState extends State<CampusEndingPage> {
  final _scrollController = ScrollController();
  final _exportController = CampusEndingExportController();
  String? _previewEndingId;
  bool _submitting = false;

  Future<void> _extendToFull() async {
    final onExtend = widget.onExtendToFull;
    if (_submitting || onExtend == null) return;
    setState(() => _submitting = true);
    try {
      await onExtend();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _exportController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CampusEndingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run) &&
        (oldWidget.run.seed != widget.run.seed ||
            oldWidget.run.primaryEndingOverrideId !=
                widget.run.primaryEndingOverrideId)) {
      _previewEndingId = null;
    }
  }

  Future<void> _selectEnding(
    String endingId, {
    required Set<String> selectableIds,
    required String currentPrimaryId,
  }) async {
    if (_submitting) return;
    if (selectableIds.contains(endingId) &&
        widget.onSelectPrimaryEnding != null) {
      if (_previewEndingId != null) {
        setState(() => _previewEndingId = null);
      }
      if (endingId != currentPrimaryId) {
        setState(() => _submitting = true);
        try {
          await widget.onSelectPrimaryEnding!(endingId);
        } finally {
          if (mounted) setState(() => _submitting = false);
        }
      }
    } else {
      setState(() => _previewEndingId = endingId);
    }
    if (mounted && _scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final keepsakes = _keepsakesForRun(run);
    final composite = evaluateCompositeRoguelikeEnding(run);
    final selectableEndings = composite.selectableEndings;
    final selectableIds = {for (final item in selectableEndings) item.id};
    final activeEnding = _previewEndingId != null
        ? r101EndingFor(_previewEndingId!, run)
        : composite.primaryEnding;
    final endingTitle =
        context.choose(activeEnding.titleEn, activeEnding.titleZh);
    final canExtendSprint =
        run.campaignWeeks <= CampusWeekProgression.sprintCampaignWeeks &&
            widget.onExtendToFull != null;
    final primaryButtonStyle = FilledButton.styleFrom(
      elevation: 0,
      backgroundColor: _endingPrimaryAccent,
      foregroundColor: const Color(0xfffffaf2),
      minimumSize: const Size(0, 38),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      textStyle: careerReportLabelStyle.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.6,
      ),
    );
    final homeIconButton = IconButton(
      key: const ValueKey('campus-finale-home'),
      tooltip: context.choose('Home', '返回首页'),
      onPressed: widget.onHome,
      style: IconButton.styleFrom(
        backgroundColor: surfaceCard,
        foregroundColor: gameInk,
        side: const BorderSide(color: borderDefault, width: 0.9),
        minimumSize: const Size(42, 42),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
      icon: const Icon(Icons.home_outlined, size: 21),
    );
    return Scaffold(
      key: const ValueKey('campus-finale-page'),
      backgroundColor: pageInk,
      body: SafeArea(
        bottom: false,
        child: ListView(
          controller: _scrollController,
          key: const ValueKey('campus-finale-report-scroll'),
          addRepaintBoundaries: false,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            CampusEndingExportView(
              title: endingTitle,
              appearance: widget.appearance,
              controller: _exportController,
              showInlineExportBar: false,
              builder: (cardEnd) => CampusCareerReport(
                run: run,
                catalog: widget.catalog,
                cardEndKey: cardEnd,
                appearance: widget.appearance,
                previewEndingId: _previewEndingId,
                unlockedEndingIds: widget.unlockedEndingIds,
                onSelectEnding: (id) => unawaited(_selectEnding(
                  id,
                  selectableIds: selectableIds,
                  currentPrimaryId: composite.primaryEnding.id,
                )),
                overviewTrailing: _buildOverviewExportButtons(
                  _exportController,
                  widget.appearance,
                  onBatchExport: () => unawaited(
                    showCampusEndingBatchExportDialog(
                      context,
                      run: run,
                      appearance: widget.appearance,
                      catalog: widget.catalog,
                      unlockedEndingIds: widget.unlockedEndingIds,
                      initialEndingId: activeEnding.id,
                    ),
                  ),
                ),
                keepsakes: [
                  for (final keepsake in keepsakes) keepsake.label,
                ],
                keepsakeIcons: {
                  for (final keepsake in keepsakes)
                    keepsake.label: keepsake.item,
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CampusBottomActionBar(
        color: surfacePanel,
        showTopBorder: true,
        topBorderColor: borderSubtle,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: canExtendSprint
            ? Row(
                children: [
                  homeIconButton,
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('campus-finale-extend-24'),
                      style: primaryButtonStyle,
                      onPressed: _submitting ? null : _extendToFull,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(
                        context.choose(
                          'Continue to ${CampusWeekProgression.totalCampaignWeeks} Weeks',
                          '继续推进至 ${CampusWeekProgression.totalCampaignWeeks} 周',
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                heightFactor: 1,
                child: homeIconButton,
              ),
      ),
    );
  }
}

class CampusEndingPreviewPage extends StatefulWidget {
  const CampusEndingPreviewPage({
    super.key,
    required this.run,
    required this.appearance,
    required this.catalog,
    required this.initialEndingId,
    this.unlockedEndingIds = const {},
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final GameCatalog catalog;
  final String initialEndingId;
  final Set<String> unlockedEndingIds;

  @override
  State<CampusEndingPreviewPage> createState() =>
      _CampusEndingPreviewPageState();
}

class _CampusEndingPreviewPageState extends State<CampusEndingPreviewPage> {
  final _scrollController = ScrollController();
  final _exportController = CampusEndingExportController();
  late String _selectedEndingId = widget.initialEndingId;

  @override
  void didUpdateWidget(covariant CampusEndingPreviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialEndingId != widget.initialEndingId) {
      _selectedEndingId = widget.initialEndingId;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _exportController.dispose();
    super.dispose();
  }

  void _selectEnding(String endingId) {
    if (_selectedEndingId != endingId) {
      setState(() => _selectedEndingId = endingId);
    }
    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final keepsakes = _keepsakesForRun(run);
    final activeEnding = r101EndingFor(_selectedEndingId, run);
    final endingTitle =
        context.choose(activeEnding.titleEn, activeEnding.titleZh);

    return Scaffold(
      key: const ValueKey('campus-ending-preview-page'),
      backgroundColor: pageInk,
      appBar: AppBar(
        backgroundColor: surfacePanel,
        foregroundColor: gameInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          context.choose('Ending Archive', '结局档案'),
          style: campusHeading.copyWith(
            fontSize: 18,
            color: gameInk,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: borderSubtle),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          controller: _scrollController,
          key: const ValueKey('campus-ending-preview-scroll'),
          addRepaintBoundaries: false,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            CampusEndingExportView(
              title: endingTitle,
              appearance: widget.appearance,
              controller: _exportController,
              showInlineExportBar: false,
              builder: (cardEnd) => CampusCareerReport(
                run: run,
                catalog: widget.catalog,
                cardEndKey: cardEnd,
                appearance: widget.appearance,
                previewEndingId: _selectedEndingId,
                unlockedEndingIds: widget.unlockedEndingIds,
                onSelectEnding: _selectEnding,
                overviewTrailing: _buildOverviewExportButtons(
                  _exportController,
                  widget.appearance,
                  onBatchExport: () => unawaited(
                    showCampusEndingBatchExportDialog(
                      context,
                      run: run,
                      appearance: widget.appearance,
                      catalog: widget.catalog,
                      unlockedEndingIds: widget.unlockedEndingIds,
                      initialEndingId: _selectedEndingId,
                    ),
                  ),
                ),
                keepsakes: [
                  for (final keepsake in keepsakes) keepsake.label,
                ],
                keepsakeIcons: {
                  for (final keepsake in keepsakes)
                    keepsake.label: keepsake.item,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

