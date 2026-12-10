import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_summary.dart';
import 'campus_item_icon.dart';

export 'campus_career_report_cover.dart' show formatCampusPlayDuration;
export 'campus_ending_gallery.dart' show CampusEndingGallery;

class CampusCareerReport extends StatefulWidget {
  const CampusCareerReport({
    super.key,
    required this.run,
    required this.catalog,
    this.appearance = const CampusAppearance(),
    this.cardEndKey,
    this.keepsakes = const [],
    this.keepsakeIcons = const {},
    this.previewEndingId,
    this.unlockedEndingIds = const {},
    this.onSelectEnding,
    this.overviewTrailing,
    this.showEndingQuote = true,
    this.showEndingMonologue = true,
  });

  final CampusRun run;
  final GameCatalog catalog;
  final CampusAppearance appearance;
  final List<CampusCopy> keepsakes;
  final Map<CampusCopy, CampusItemArt> keepsakeIcons;
  final Key? cardEndKey;
  final String? previewEndingId;
  final Set<String> unlockedEndingIds;
  final ValueChanged<String>? onSelectEnding;
  final Widget? overviewTrailing;
  final bool showEndingQuote;
  final bool showEndingMonologue;

  @override
  State<CampusCareerReport> createState() => _CampusCareerReportState();
}

class _CampusCareerReportState extends State<CampusCareerReport> {
  CampusPortraitFrame? _endingPortraitFrame;

  @override
  void didUpdateWidget(covariant CampusCareerReport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appearance.look != widget.appearance.look ||
        oldWidget.appearance.hasCustomPortrait !=
            widget.appearance.hasCustomPortrait) {
      _endingPortraitFrame = null;
    }
  }

  @override
  Widget build(BuildContext context) => CampusCareerReportData(
        run: widget.run,
        catalog: widget.catalog,
        appearance: widget.appearance,
        keepsakes: widget.keepsakes,
        keepsakeIcons: widget.keepsakeIcons,
        cardEndKey: widget.cardEndKey,
        previewEndingId: widget.previewEndingId,
        unlockedEndingIds: widget.unlockedEndingIds,
        onSelectEnding: widget.onSelectEnding,
        overviewTrailing: widget.overviewTrailing,
        showEndingQuote: widget.showEndingQuote,
        showEndingMonologue: widget.showEndingMonologue,
        endingPortraitFrame: _endingPortraitFrame,
        onSelectEndingPortraitFrame: (frame) {
          if (_endingPortraitFrame != frame) {
            setState(() => _endingPortraitFrame = frame);
          }
        },
      ).buildReport(context);
}
