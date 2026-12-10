import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import 'campus_career_report_style.dart';
import 'campus_character_fx_palette.dart';
import 'campus_item_icon.dart';

enum CareerReportEntryKind {
  action,
  courseAction,
  event,
  interaction,
  peerMeet,
  professor,
  grade,
}

class CareerReportTimelineEntry {
  const CareerReportTimelineEntry({
    required this.kind,
    required this.title,
    required this.accent,
    required this.icon,
    this.subtitle,
    this.badge,
    this.dateTag,
    this.highlight = false,
    this.useTitleFont = false,
    this.courseCode,
    this.credits,
    this.score,
  });

  final CareerReportEntryKind kind;
  final String title;
  final String? subtitle;
  final String? badge;
  final String? dateTag;
  final Color accent;
  final IconData icon;
  final bool highlight;
  final bool useTitleFont;
  final String? courseCode;
  final int? credits;
  final int? score;
}

class CareerReportHighlightMoment {
  const CareerReportHighlightMoment({
    required this.order,
    required this.timeLabel,
    required this.text,
    required this.tag,
    required this.dedupKey,
  });

  final int order;
  final String? timeLabel;
  final String text;
  final String tag;
  final String dedupKey;
}

class CareerReportCourseRecord {
  const CareerReportCourseRecord({
    required this.courseId,
    required this.score,
    this.round,
    this.term,
  });

  final String courseId;
  final int score;
  final int? round;
  final int? term;
}

class CareerReportWeekBucket {
  CareerReportWeekBucket(this.round, this.week);

  final int round;
  final CampusCareerWeek? week;
  final List<CareerReportTimelineEntry> entries = [];
  int get rest => week?.rest ?? 0;
  int get switches => week?.switches ?? 0;
}

class CampusCareerReportData {
  const CampusCareerReportData({
    required this.run,
    required this.catalog,
    required this.appearance,
    required this.keepsakes,
    required this.keepsakeIcons,
    required this.cardEndKey,
    this.previewEndingId,
    this.unlockedEndingIds = const {},
    this.onSelectEnding,
    this.overviewTrailing,
    this.endingPortraitFrame,
    this.onSelectEndingPortraitFrame,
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
  final CampusPortraitFrame? endingPortraitFrame;
  final ValueChanged<CampusPortraitFrame?>? onSelectEndingPortraitFrame;
  final bool showEndingQuote;
  final bool showEndingMonologue;

  List<Color> get _charPalette => campusAppearanceFxTriad(appearance);
  Color get charPrimary => _charPalette[0];
  Color get charSecondary => _charPalette[1];
  Color get charTertiary => _charPalette[2];
  Color get charHighlight => _charPalette[3];
  Color get charDeepPrimary {
    final hsl = HSLColor.fromColor(charPrimary);
    return hsl
        .withSaturation(hsl.saturation.clamp(0.36, 0.62))
        .withLightness(0.30)
        .toColor();
  }
  Color get charDeepSecondary =>
      Color.lerp(careerReportInk, charSecondary, 0.54)!;
  Color get heroBgStart =>
      Color.lerp(const Color(0xfffffaf2), charPrimary, 0.055)!;
  Color get heroBgEnd =>
      Color.lerp(const Color(0xfffcf0e2), charSecondary, 0.075)!;
  Color get portraitBackdrop =>
      Color.lerp(const Color(0xfffffdf9), charHighlight, 0.14)!;
  Color get portraitBorder =>
      Color.lerp(careerReportRuleStrong, charPrimary, 0.28)!;
  Color get reportPaper => const Color(0xfffffaf2);
  Color get cardTint => Color.lerp(careerReportTint, charSecondary, 0.045)!;
  Color get cardBorderColor => Color.lerp(careerReportRule, charPrimary, 0.18)!;
}
