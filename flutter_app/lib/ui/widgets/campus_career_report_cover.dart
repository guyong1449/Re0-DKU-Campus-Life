import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_career.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_ending_export.dart';
import 'campus_ending_scene.dart';
import 'campus_event_scene.dart';
import 'campus_home_profile.dart'
    show CampusEditorialBackdrop, CampusHalfPortrait;
import 'campus_portrait.dart' show CampusPortrait;
import 'campus_title_mark.dart';

const _goalNames = <String, CampusCopy>{
  'open': ('Open campus run', '自由探索'),
  'balanced': ('Balanced campus', '平和校园'),
  'gpa': ('Chase GPA', '冲 GPA'),
  'research': ('Chase research', '冲科研'),
  'romance': ('Fall in love', '谈一场恋爱'),
  'life': ('Free-spirited life', '随性生活'),
};

String formatCampusPlayDuration(int totalSeconds, {required bool chinese}) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = clamped ~/ 3600;
  final minutes = (clamped % 3600) ~/ 60;
  final seconds = clamped % 60;
  if (hours > 0) {
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
  }
  if (minutes > 0) {
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }
  return '${seconds}s';
}

extension CampusCareerReportCover on CampusCareerReportData {
  Widget buildHeroBanner(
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
    final isHiddenIf = currentEnding != null && currentEnding.isHiddenIf;
    final accent = isHiddenIf ? ifRouteInk : careerReportForest;

    final statusNote = currentEnding != null
        ? (isHiddenIf ? tr('IF Node', 'IF 节点') : null)
        : run.goal == 'open'
            ? goalLabel
            : summary.reached
                ? tr('$goalLabel · Reached', '$goalLabel · 达成')
                : goalLabel;

    final identityParts = <String>[
      if (run.studentName.isNotEmpty) run.studentName,
    ];

    final cornerWash = Color.lerp(reportPaper, charPrimary, 0.14)!;
    final cornerMid = Color.lerp(reportPaper, charPrimary, 0.05)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: reportPaper,
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 0.82,
          colors: [cornerWash, cornerMid, reportPaper],
          stops: const [0.0, 0.48, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final portraitSize =
                  (constraints.maxWidth * 0.37).clamp(116.0, 152.0);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: 12,
                    child: ClipRect(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: CampusEditorialBackdrop(
                            primary: charPrimary,
                            secondary: charSecondary,
                            tertiary: charTertiary,
                            highlight: charHighlight,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 12, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                width: 108,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: SizedBox(
                                    width: 248,
                                    child: CampusTitleMark(),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (statusNote != null) ...[
                                Text(
                                  statusNote,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: careerReportLabelStyle.copyWith(
                                    color: accent,
                                    fontSize: 10.6,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 3),
                              ],
                              Text(
                                endingTitle,
                                style: careerReportTitleStyle.copyWith(
                                  fontFamily: careerReportTitleFamily,
                                  fontFamilyFallback:
                                      careerReportSerifFallback,
                                  color: careerReportInk,
                                  fontSize: context.isChinese ? 25 : 21,
                                  fontWeight: FontWeight.w900,
                                  height: 1.24,
                                  letterSpacing:
                                      context.isChinese ? 0.8 : 0.2,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                width: 28,
                                height: 1.5,
                                color: accent.withValues(alpha: 0.55),
                              ),
                              if (identityParts.isNotEmpty ||
                                  playSeconds > 0) ...[
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 3,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (identityParts.isNotEmpty)
                                      Text(
                                        identityParts.join(' · '),
                                        style: careerReportLabelStyle.copyWith(
                                          color: careerReportInk
                                              .withValues(alpha: 0.84),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    if (identityParts.isNotEmpty &&
                                        playSeconds > 0)
                                      Text(
                                        '·',
                                        style: careerReportLabelStyle.copyWith(
                                          color: careerReportMuted
                                              .withValues(alpha: 0.65),
                                          fontSize: 11.8,
                                        ),
                                      ),
                                    if (playSeconds > 0)
                                      KeyedSubtree(
                                        key: const ValueKey(
                                            'career-report-play-duration'),
                                        child: Text(
                                          tr(
                                            'Time ${formatCampusPlayDuration(playSeconds, chinese: false)}',
                                            '用时 ${formatCampusPlayDuration(playSeconds, chinese: true)}',
                                          ),
                                          style:
                                              careerReportLabelStyle.copyWith(
                                            color: careerReportMuted,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 3),
                              Text(
                                careerTag,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: careerReportLabelStyle.copyWith(
                                  color:
                                      careerReportMuted.withValues(alpha: 0.68),
                                  fontSize: 10.4,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CampusHalfPortrait(
                              key: const ValueKey(
                                  'career-report-cover-portrait'),
                              size: portraitSize,
                              appearance: appearance,
                              baseFrame: endingPortraitFrame,
                              variationFrames: endingPortraitFrame != null
                                  ? [endingPortraitFrame!]
                                  : null,
                              cheerful: endingPortraitFrame == null ||
                                  appearance.look.happyPortraitFrames
                                      .contains(endingPortraitFrame),
                            ),
                            if (!CampusExportScope.isExporting(context) &&
                                !appearance.hasCustomPortrait &&
                                onSelectEndingPortraitFrame != null)
                              PositionedDirectional(
                                end: 0,
                                bottom: 0,
                                child: IconButton(
                                  key: const ValueKey(
                                      'career-report-expression-btn'),
                                  tooltip: tr('Change expression', '切换表情'),
                                  onPressed: () {
                                    CampusAudio.playSoftTap();
                                    _showEndingExpressionPicker(context);
                                  },
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        reportPaper.withValues(alpha: 0.88),
                                    foregroundColor: careerReportInk,
                                    side: const BorderSide(
                                      color: borderDefault,
                                      width: 0.75,
                                    ),
                                    minimumSize: const Size(28, 28),
                                    maximumSize: const Size(28, 28),
                                    fixedSize: const Size(28, 28),
                                    padding: EdgeInsets.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.mood_outlined,
                                    size: 15,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    end: portraitSize - 2,
                    top: 4,
                    child: IgnorePointer(
                      child: CampusMiniWalk(
                        key: const ValueKey('career-report-cover-sprite'),
                        appearance: appearance,
                        cue: run.seed,
                        portraitMode: true,
                        triangularRoam: true,
                        roamWidth: 68,
                        active: !CampusExportScope.isExporting(context),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: currentEnding != null
                ? CampusEndingScene(
                    endingId: currentEnding.id,
                    play: true,
                    run: run,
                    appearance: appearance,
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Builder(builder: (_) {
                          final (stillSpec, stillNpc) =
                              stillCastForTask(coverTask, visual: coverAction?.$2.visual);
                          return CampusSceneStill(
                            task: coverTask,
                            run: run,
                            appearance: appearance,
                            spec: stillSpec,
                            npc: stillNpc,
                            guest: stillGuestFor(coverAction?.$2.visual),
                            settledChoiceId: coverAction?.$2.visual?.choiceId,
                          );
                        }),
                        if (coverAction != null)
                          sceneCaptionBar(
                            context,
                            coverAction.$1,
                            coverAction.$2,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            fontSize: 12,
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showEndingExpressionPicker(BuildContext context) {
    final onSelect = onSelectEndingPortraitFrame;
    if (onSelect == null) return;
    final choices = _endingExpressionChoices(appearance.look);
    final selected = endingPortraitFrame;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: reportPaper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        final tr = sheetContext.choose;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 34,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: borderDefault,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr('Ending Expression', '切换结局表情'),
                          style: careerReportTitleStyle.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: careerReportInk,
                          ),
                        ),
                      ),
                      if (selected != null)
                        TextButton(
                          key: const ValueKey('career-report-expression-reset'),
                          style: TextButton.styleFrom(
                            foregroundColor: charDeepPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            CampusAudio.playSoftTap();
                            onSelect(null);
                            Navigator.of(sheetContext).pop();
                          },
                          child: Text(
                            tr('Default', '恢复默认'),
                            style: careerReportLabelStyle.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: charDeepPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (frame, en, zh) in choices)
                        _EndingExpressionTile(
                          key: ValueKey('career-report-expression:${frame.name}'),
                          appearance: appearance,
                          frame: frame,
                          label: tr(en, zh),
                          selected: (selected ?? appearance.preferredIdleFace) ==
                              frame,
                          accent: charPrimary,
                          deepAccent: charDeepPrimary,
                          onTap: () {
                            CampusAudio.playSoftTap();
                            onSelect(frame);
                            Navigator.of(sheetContext).pop();
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

List<(CampusPortraitFrame, String, String)> _endingExpressionChoices(
  CampusPortraitLook look,
) {
  const moods = <(CampusPortraitMood, String, String)>[
    (CampusPortraitMood.neutral, 'Calm', '平静'),
    (CampusPortraitMood.smile, 'Smile', '微笑'),
    (CampusPortraitMood.openSmile, 'Bright', '灿烂笑'),
    (CampusPortraitMood.joy, 'Laugh', '大笑'),
    (CampusPortraitMood.tired, 'Tired', '疲惫'),
    (CampusPortraitMood.sad, 'Sad', '失落'),
    (CampusPortraitMood.angry, 'Angry', '生气'),
    (CampusPortraitMood.surprised, 'Surprised', '惊讶'),
  ];
  final seen = <CampusPortraitFrame>{};
  final result = <(CampusPortraitFrame, String, String)>[];
  for (final (mood, en, zh) in moods) {
    final frame = look.frameForMood(mood);
    if (seen.add(frame)) {
      result.add((frame, en, zh));
    }
  }
  return result;
}

class _EndingExpressionTile extends StatelessWidget {
  const _EndingExpressionTile({
    super.key,
    required this.appearance,
    required this.frame,
    required this.label,
    required this.selected,
    required this.accent,
    required this.deepAccent,
    required this.onTap,
  });

  final CampusAppearance appearance;
  final CampusPortraitFrame frame;
  final String label;
  final bool selected;
  final Color accent;
  final Color deepAccent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);
    return Material(
      color: selected
          ? Color.lerp(const Color(0xfffffaf2), accent, 0.16)
          : surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? accent : borderDefault,
          width: selected ? 1.6 : 0.85,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: CampusPortrait(
                    size: 54,
                    appearance: appearance,
                    frame: frame,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: careerReportLabelStyle.copyWith(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? deepAccent : careerReportInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
