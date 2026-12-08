import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/amcs_courses.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_engine.dart';
import '../../domain/engine/campus_expression.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import 'campus_activity_icons.dart';
import 'campus_event_scene.dart';
import 'campus_item_icon.dart';
import 'campus_portrait.dart';
import 'campus_career_report_style.dart';
import 'campus_ending_gallery.dart';

export 'campus_ending_gallery.dart' show CampusEndingGallery;

part 'campus_career_report_models.dart';
part 'campus_career_report_summary.dart';
part 'campus_career_report_sections.dart';
part 'campus_career_report_cards.dart';
part 'campus_career_report_timeline.dart';
part 'campus_career_report_highlights.dart';
part 'campus_career_report_labels.dart';

const _inkSurface = Color(0xff27383e);
const _paper = Color(0xfff5f1e6);
const _card = Color(0xfffdfbf5);
const _teal = Color(0xff2c6f65);
const _studyBlue = Color(0xff385f7c);
const _lifeTerra = Color(0xffa85d38);
const _romanceRose = Color(0xff9c4d6f);
const _gameViolet = Color(0xff5f5584);
const _restSage = Color(0xff6f7f72);
const _switchSlate = Color(0xff6d5f86);


const _actionStyle = TextStyle(
  fontWeight: FontWeight.w600,
  fontSize: 15,
  height: 1.38,
  color: careerReportInk,
);

const _goalNames = <String, CampusCopy>{
  'open': ('Open campus run', '自由探索'),
  'balanced': ('Balanced campus', '平和校园'),
  'gpa': ('Chase GPA', '冲 GPA'),
  'research': ('Chase research', '冲科研'),
  'romance': ('Fall in love', '谈一场恋爱'),
  'life': ('Free-spirited life', '随性生活'),
};

const _funEventPriority = <String>{
  'posterBlank',
  'washerUnion',
  'dumplingAlibi',
  'gpuAuction',
  'diceThesis',
  'hackSprint',
  'shuttle',
  'cultureAfterparty',
  'farewell',
  'cat',
  'boardLost',
  'takeout',
  'ac',
  'music',
  'band',
  'seminar',
  'exhibit',
};

const _memorableActivityPriority = <String>{
  'wuhanVisit',
  'hangzhouDay',
  'shanghaiDay',
  'nyuChallenge',
  'xjtluCup',
  'algoRelay',
  'mathModel',
  'clubMusical',
  'theatreNight',
  'hackTeam',
  'cultureBooth',
  'micEncore',
  'midAutumn',
  'halloween',
  'friendsgiving',
  'newYearTable',
  'countdown',
  'dragonBoat',
  'gradPhoto',
};

String formatCampusPlayDuration(int totalSeconds, {required bool chinese}) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = clamped ~/ 3600;
  final minutes = (clamped % 3600) ~/ 60;
  final seconds = clamped % 60;
  if (chinese) {
    if (hours > 0) {
      return '$hours小时${minutes.toString().padLeft(2, '0')}分${seconds.toString().padLeft(2, '0')}秒';
    }
    if (minutes > 0) {
      return '$minutes分${seconds.toString().padLeft(2, '0')}秒';
    }
    return '$seconds秒';
  }
  if (hours > 0) {
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
  }
  if (minutes > 0) {
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }
  return '${seconds}s';
}

class CampusCareerReport extends StatelessWidget {
  const CampusCareerReport({
    super.key,
    required this.run,
    required this.catalog,
    this.appearance = const CampusAppearance(),
    this.cardEndKey,
    this.keepsakes = const [],
    this.keepsakeIcons = const {},
  });

  final CampusRun run;
  final GameCatalog catalog;
  final CampusAppearance appearance;
  final List<CampusCopy> keepsakes;
  final Map<CampusCopy, CampusItemArt> keepsakeIcons;
  final Key? cardEndKey;

  @override
  Widget build(BuildContext context) => _buildReport(context);

  Widget _buildHeroBanner(
    BuildContext context,
    CampusEnding ending,
    RoguelikeEnding? currentEnding,
    CampusRouteSummary summary,
    (int, CampusWeekAction)? coverAction,
    CampusTask coverTask,
  ) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final endingTitle = currentEnding == null
        ? label(ending.titleFor(run))
        : tr(currentEnding.titleEn, currentEnding.titleZh);
    final goalLabel = label(_goalNames[run.goal] ?? _goalNames['open']!);
    final major = majorPack(run.majorId);
    final careerTag = tr(major.nameEn, major.nameZh);
    final playSeconds = run.roguelikeCounters['playSeconds'] ?? 0;

    final statusPill = currentEnding != null || run.goal == 'open'
        ? goalLabel
        : summary.reached
            ? tr('$goalLabel · Reached', '$goalLabel · 已达成')
            : goalLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: careerReportInk,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const SizedBox(
                      width: 22,
                      height: 3,
                      child: ColoredBox(color: careerReportGold),
                    ),
                    Text(
                      tr('CAREER RECORD · $careerTag', '结业档案 · $careerTag'),
                      style: const TextStyle(
                        color: careerReportGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            endingTitle,
                            style: careerReportTitleStyle.copyWith(
                              color: _paper,
                              fontSize: context.isChinese ? 28 : 24,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (run.studentName.isNotEmpty)
                                _heroTag(
                                  run.studentName,
                                  bg: _inkSurface,
                                  border: careerReportGold.withAlpha(140),
                                  fg: _paper,
                                  fontSize: 13,
                                ),
                              _heroTag(
                                statusPill,
                                bg: summary.reached && run.goal != 'open'
                                    ? _teal
                                    : _inkSurface,
                                border: summary.reached && run.goal != 'open'
                                    ? careerReportGold
                                    : _paper.withAlpha(70),
                                fg: summary.reached && run.goal != 'open'
                                    ? careerReportGold
                                    : _paper.withAlpha(220),
                              ),
                              if (playSeconds > 0)
                                KeyedSubtree(
                                  key: const ValueKey('career-report-play-duration'),
                                  child: _heroTag(
                                    tr(
                                      'Play time ${formatCampusPlayDuration(playSeconds, chinese: false)}',
                                      '本局用时 ${formatCampusPlayDuration(playSeconds, chinese: true)}',
                                    ),
                                    bg: _inkSurface,
                                    border: _paper.withAlpha(70),
                                    fg: _paper.withAlpha(220),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: _paper.withAlpha(22),
                        border: Border.all(color: careerReportGold.withAlpha(130)),
                      ),
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                      child: CampusPortrait(
                        size: 76,
                        appearance: appearance,
                        expression: campusFinaleExpression(
                          reached: ending != CampusEnding.open,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2, child: ColoredBox(color: careerReportGold)),
        CampusSceneStill(
          task: coverTask,
          run: run,
          appearance: appearance,
        ),
        if (coverAction != null)
          _sceneCaptionBar(
            context,
            coverAction.$1,
            coverAction.$2,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            fontSize: 12.5,
          ),
      ],
    );
  }

  Widget _heroTag(
    String text, {
    required Color bg,
    required Color border,
    required Color fg,
    double fontSize = 12,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, border: Border.all(color: border)),
        child: Text(
          text,
          style: TextStyle(
            color: fg,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _sceneCaptionBar(
    BuildContext context,
    int round,
    CampusWeekAction action, {
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    double fontSize = 12,
  }) =>
      ColoredBox(
        color: _inkSurface,
        child: Padding(
          padding: padding,
          child: Text(
            '${_shortRoundTag(context, round)}  /  ${_actionTitle(context, action)}',
            style: TextStyle(
              color: _paper,
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );


}
