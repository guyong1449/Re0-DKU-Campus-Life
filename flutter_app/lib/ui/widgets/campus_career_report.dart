import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/amcs_courses.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_engine.dart';
import '../../domain/engine/campus_expression.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import 'campus_activity_icons.dart';
import 'campus_career_report_style.dart';
import 'campus_character_fx_palette.dart';
import 'campus_ending_gallery.dart';
import 'campus_ending_scene.dart';
import 'campus_event_scene.dart';
import 'campus_item_icon.dart';
import 'campus_portrait.dart';

export 'campus_ending_gallery.dart' show CampusEndingGallery;

part 'campus_career_report_models.dart';
part 'campus_career_report_summary.dart';
part 'campus_career_report_sections.dart';
part 'campus_career_report_cards.dart';
part 'campus_career_report_timeline.dart';
part 'campus_career_report_highlights.dart';
part 'campus_career_report_labels.dart';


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

  List<Color> get _charPalette => campusCharacterFxTriad(appearance.look);
  Color get _charPrimary => _charPalette[0];
  Color get _charSecondary => _charPalette[1];
  Color get _charTertiary => _charPalette[2];
  Color get _charHighlight => _charPalette[3];
  Color get _charDeepPrimary => Color.lerp(careerReportInk, _charPrimary, 0.72)!;
  Color get _charDeepSecondary =>
      Color.lerp(careerReportInk, _charSecondary, 0.70)!;
  Color get _heroBgStart => Color.lerp(const Color(0xff19232b), _charPrimary, 0.28)!;
  Color get _heroBgEnd => Color.lerp(const Color(0xff23313d), _charSecondary, 0.34)!;
  Color get _reportPaper => Color.lerp(const Color(0xfffaf6ee), _charPrimary, 0.045)!;
  Color get _cardTint => Color.lerp(const Color(0xfff4efe4), _charSecondary, 0.065)!;
  Color get _cardBorderColor => Color.lerp(careerReportRule, _charPrimary, 0.24)!;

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

    final statusPill = currentEnding != null
        ? (currentEnding.isHiddenIf
            ? tr('Hidden IF Ending', '隐藏 IF 结局')
            : tr('Campus Ending · W${run.totalWeekPlayed}',
                '校园结局 · 第 ${run.totalWeekPlayed} 周'))
        : run.goal == 'open'
            ? goalLabel
            : summary.reached
                ? tr('$goalLabel · Reached', '$goalLabel · 已达成')
                : goalLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_heroBgStart, _heroBgEnd],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -28,
                top: -28,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _charPrimary.withValues(alpha: 0.18),
                  ),
                ),
              ),
              Positioned(
                left: -22,
                bottom: -36,
                child: Container(
                  width: 116,
                  height: 116,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _charSecondary.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 4,
                          decoration: BoxDecoration(
                            color: _charHighlight,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr('CAREER CARD · $careerTag', '结业纪念卡 · $careerTag'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _charHighlight,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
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
                                  color: Colors.white,
                                  fontSize: context.isChinese ? 27 : 23,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 7,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (run.studentName.isNotEmpty)
                                    _heroTag(
                                      run.studentName,
                                      bg: Colors.white.withValues(alpha: 0.14),
                                      border: _charHighlight.withValues(alpha: 0.65),
                                      fg: Colors.white,
                                      fontSize: 12.5,
                                    ),
                                  if (run.pronouns != 'name' &&
                                      run.displayedPronouns.isNotEmpty)
                                    _heroTag(
                                      run.displayedPronouns,
                                      bg: Colors.white.withValues(alpha: 0.10),
                                      border: Colors.white.withValues(alpha: 0.34),
                                      fg: Colors.white.withValues(alpha: 0.92),
                                    ),
                                  _heroTag(
                                    statusPill,
                                    bg: _charPrimary.withValues(alpha: 0.30),
                                    border: _charPrimary.withValues(alpha: 0.78),
                                    fg: Colors.white,
                                  ),
                                  if (playSeconds > 0)
                                    KeyedSubtree(
                                      key: const ValueKey(
                                          'career-report-play-duration'),
                                      child: _heroTag(
                                        tr(
                                          'Play time ${formatCampusPlayDuration(playSeconds, chinese: false)}',
                                          '本局用时 ${formatCampusPlayDuration(playSeconds, chinese: true)}',
                                        ),
                                        bg: Colors.white.withValues(alpha: 0.10),
                                        border:
                                            Colors.white.withValues(alpha: 0.28),
                                        fg: Colors.white.withValues(alpha: 0.92),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color:
                                          _charHighlight.withValues(alpha: 0.75),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            _charPrimary.withValues(alpha: 0.28),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(3),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(11),
                                    child: CampusPortrait(
                                      size: 82,
                                      appearance: appearance,
                                      expression: campusFinaleExpression(
                                        reached: ending != CampusEnding.open,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: -34,
                                  bottom: -6,
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(
                                        2, 2, 2, 0),
                                    decoration: BoxDecoration(
                                      color: _reportPaper.withValues(alpha: 0.94),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color:
                                            _charSecondary.withValues(alpha: 0.75),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.22),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: CampusMiniWalk(
                                      appearance: appearance,
                                      cue: run.seed,
                                      active: false,
                                      portraitMode: true,
                                      roamWidth: 46,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_charPrimary, _charHighlight, _charSecondary],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cardBorderColor, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: _charPrimary.withValues(alpha: 0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (currentEnding != null)
                    CampusEndingScene(
                      endingId: currentEnding.id,
                      run: run,
                      appearance: appearance,
                    )
                  else ...[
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        fontSize: 12.5,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroTag(
    String text, {
    required Color bg,
    required Color border,
    required Color fg,
    double fontSize = 11.5,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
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
        color: _heroBgStart,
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
