import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report_colors.dart' show careerReportPaper;
import 'campus_career_report_style.dart';
import 'campus_ending_scene.dart';
import 'campus_stat_value.dart';

Set<String> _galleryUnlockedEndingIds(
  CampusRun run,
  Set<String> unlockedEndingIds,
) {
  final composite = evaluateCompositeRoguelikeEnding(run);
  final current = composite.primaryEnding;
  final compositeUnlockedIds = composite.allUnlockedIds;
  final finished = run.phase == CampusPhase.finale ||
      run.roguelikeCounters['campaignComplete'] == 1;
  final unlockedIfRouteIds = campusCompletedIfRouteIds(run);

  bool hasHistorical(String endingId) =>
      unlockedEndingIds.contains(endingId) ||
      unlockedEndingIds.contains('sprint:$endingId');

  final result = <String>{};
  for (final ending in roguelikeEndingCatalog.values) {
    if (ending.isHiddenIf) {
      final routeId = campusIfRouteIdForEnding(ending.id);
      if ((finished && current.id == ending.id) ||
          unlockedIfRouteIds.contains(routeId) ||
          (finished && compositeUnlockedIds.contains(ending.id)) ||
          hasHistorical(ending.id)) {
        result.add(ending.id);
      }
    } else if ((finished &&
            current.id == ending.id &&
            ending.id != sprintUnfinishedEnding.id) ||
        (finished && compositeUnlockedIds.contains(ending.id)) ||
        hasHistorical(ending.id)) {
      result.add(ending.id);
    }
  }
  return result;
}

const _galleryForest = careerReportForest;
const _galleryIfViolet = ifRouteInk;
const _gallerySlateInk = Color(0xff446175);
const _gallerySlateBg = surfacePanel;
const _gallerySlateBorder = Color(0xffd6c7b4);
const _gallerySlateProgress = Color(0xff3e586a);
const _galleryLockedBg = surfaceCardMuted;
const _galleryLockedBorder = borderSubtle;
const _galleryLockedIcon = Color(0xff9b8f82);
const _galleryLockedTitle = Color(0xff524a42);
const _galleryLockedMeta = Color(0xff7d7267);

enum _EndingCardState { locked, progressing, qualified }

class CampusEndingGallery extends StatefulWidget {
  const CampusEndingGallery({
    super.key,
    required this.run,
    this.appearance = const CampusAppearance(),
    this.showFeaturedHeader = true,
    this.unlockedEndingIds = const {},
    this.selectedEndingId,
    this.onSelectEnding,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final bool showFeaturedHeader;
  final Set<String> unlockedEndingIds;
  final String? selectedEndingId;
  final ValueChanged<String>? onSelectEnding;

  @override
  State<CampusEndingGallery> createState() => _CampusEndingGalleryState();
}

class _CampusEndingGalleryState extends State<CampusEndingGallery> {
  String? _armedEndingId;
  final Map<String, int> _lockedTapCounts = {};
  bool _previewDialogOpen = false;

  CampusRun get run => widget.run;
  CampusAppearance get appearance => widget.appearance;
  bool get showFeaturedHeader => widget.showFeaturedHeader;
  Set<String> get unlockedEndingIds => widget.unlockedEndingIds;
  ValueChanged<String>? get onSelectEnding => widget.onSelectEnding;

  void _handleStripTap(String endingId) {
    CampusAudio.playSoftTap();
    if (_lockedTapCounts.isNotEmpty) {
      setState(() => _lockedTapCounts.clear());
    }
    if (onSelectEnding != null) {
      if (_armedEndingId != null) {
        setState(() => _armedEndingId = null);
      }
      onSelectEnding!(endingId);
      return;
    }
    setState(() => _armedEndingId = _armedEndingId == endingId ? null : endingId);
  }

  Future<bool> _confirmLockedPreview(BuildContext context) async {
    final tr = context.choose;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: careerReportPaper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderDefault, width: 0.9),
        ),
        title: Text(
          tr('Are you sure you want to view this?', '你确认要看吗？'),
          style: campusHeading.copyWith(
            color: careerReportInk,
            fontSize: 18,
          ),
        ),
        content: Text(
          tr(
            "You haven't unlocked this ending yet. Viewing it now will spoil its story and epilogue. Are you sure you want to view it?",
            '你还没有在游戏中打出这个结局，提前查看会剧透结局剧情与画面。你确认要看吗？',
          ),
          style: careerReportBodyStyle.copyWith(
            color: careerReportInk,
            fontSize: 13.8,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('locked-ending-confirm-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(foregroundColor: careerReportMuted),
            child: Text(tr('Cancel', '先不看了')),
          ),
          FilledButton(
            key: const ValueKey('locked-ending-confirm-view'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              elevation: 0,
              backgroundColor: seafoam,
              foregroundColor: const Color(0xfffffaf2),
            ),
            child: Text(tr('Confirm & View', '确认查看')),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _handleLockedCardTap(
    BuildContext context,
    String endingId, {
    required int totalUnlockedCount,
  }) async {
    if (_previewDialogOpen) return;
    CampusAudio.playSoftTap();
    if (totalUnlockedCount <= 0) {
      if (_lockedTapCounts.isNotEmpty) {
        setState(() => _lockedTapCounts.clear());
      }
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.clearSnackBars();
      messenger?.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            context.choose(
              'Unlock at least 1 ending first before viewing locked endings.',
              '尚未打出任何结局，暂时禁止查看未解锁结局。',
            ),
          ),
        ),
      );
      return;
    }

    final nextCount = (_lockedTapCounts[endingId] ?? 0) + 1;
    if (nextCount < 3) {
      setState(() {
        _lockedTapCounts
          ..clear()
          ..[endingId] = nextCount;
      });
      return;
    }

    setState(() => _lockedTapCounts.remove(endingId));
    _previewDialogOpen = true;
    try {
      if (await _confirmLockedPreview(context) && mounted) {
        onSelectEnding?.call(endingId);
      }
    } finally {
      _previewDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final composite = evaluateCompositeRoguelikeEnding(run);
    final current = composite.primaryEnding;
    final compositeUnlockedIds = composite.allUnlockedIds;
    final finished = run.phase == CampusPhase.finale ||
        run.roguelikeCounters['campaignComplete'] == 1;
    final regularEndings =
        roguelikeEndingCatalog.values.where((ending) => !ending.isHiddenIf).toList();
    final hiddenEndings =
        roguelikeEndingCatalog.values.where((ending) => ending.isHiddenIf).toList();
    final unlockedIds = _galleryUnlockedEndingIds(run, unlockedEndingIds);

    final unlockedRegularCount =
        regularEndings.where((e) => unlockedIds.contains(e.id)).length;
    final unlockedHiddenCount =
        hiddenEndings.where((e) => unlockedIds.contains(e.id)).length;
    final totalUnlockedCount = unlockedRegularCount + unlockedHiddenCount;

    return Padding(
      key: const ValueKey('ending-gallery'),
      padding: EdgeInsets.fromLTRB(
        showFeaturedHeader ? 16 : 0,
        showFeaturedHeader ? 18 : 4,
        showFeaturedHeader ? 16 : 0,
        showFeaturedHeader ? 20 : 6,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (finished && showFeaturedHeader) ...[
          CampusEndingScene(
            endingId: current.id,
            run: run,
            appearance: appearance,
          ),
          const SizedBox(height: 10),
          Text(
            context.choose(current.titleEn, current.titleZh),
            style: campusHeading.copyWith(
              color: careerReportForestDeep,
              fontSize: 24,
              height: 1.26,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            context.choose(current.monologueEn, current.monologueZh),
            style: const TextStyle(
              color: careerReportInk,
              fontSize: 13.5,
              height: 1.72,
            ),
          ),
          const SizedBox(height: 18),
        ],
        _galleryHeader(
          context.choose(
            'Regular endings · $unlockedRegularCount / ${regularEndings.length}',
            '常规结局 · $unlockedRegularCount / ${regularEndings.length}',
          ),
          accent: _galleryForest,
        ),
        const SizedBox(height: 10),
        Builder(builder: (context) {
          final unlockedRegular = [
            for (final ending in regularEndings)
              if (unlockedIds.contains(ending.id)) ending,
          ];
          final hideSinglePrimary = !showFeaturedHeader &&
              finished &&
              unlockedRegular.length == 1 &&
              unlockedRegular.single.id == current.id;
          return _endingSection(
            unlockedStrips: hideSinglePrimary
                ? const []
                : [
                    for (final ending in unlockedRegular)
                      _unlockedEndingStrip(
                        context,
                        ending: r101EndingFor(ending.id, run),
                        isPrimary: finished &&
                            current.id == ending.id &&
                            ending.id != sprintUnfinishedEnding.id,
                        isHiddenIf: false,
                      ),
                  ],
            lockedCards: [
              for (final ending in regularEndings)
                if (!unlockedIds.contains(ending.id))
                  Builder(builder: (context) {
                    final progress = _regularEndingProgress(context, ending.id);
                    final qualified = compositeUnlockedIds.contains(ending.id);
                    final state = qualified
                        ? _EndingCardState.qualified
                        : progress.active
                            ? _EndingCardState.progressing
                            : _EndingCardState.locked;
                    final resolved = r101EndingFor(ending.id, run);
                    return _endingCard(
                      context,
                      context.choose(resolved.titleEn, resolved.titleZh),
                      endingId: ending.id,
                      state: state,
                      isHiddenIf: false,
                      clue: _endingClue(context, ending.id),
                      progress: progress,
                      tapCount: totalUnlockedCount > 0
                          ? (_lockedTapCounts[ending.id] ?? 0)
                          : 0,
                      onTap: onSelectEnding == null
                          ? null
                          : () => _handleLockedCardTap(
                                context,
                                ending.id,
                                totalUnlockedCount: totalUnlockedCount,
                              ),
                    );
                  }),
            ],
          );
        }),
        const SizedBox(height: 18),
        _galleryHeader(
          context.choose(
            'Hidden IF · $unlockedHiddenCount / ${hiddenEndings.length}',
            '隐藏 IF · $unlockedHiddenCount / ${hiddenEndings.length}',
          ),
          accent: _galleryIfViolet,
        ),
        const SizedBox(height: 10),
        _endingSection(
          unlockedStrips: [
            for (final ending in hiddenEndings)
              if (unlockedIds.contains(ending.id))
                _unlockedEndingStrip(
                  context,
                  ending: r101EndingFor(ending.id, run),
                  isPrimary: finished && current.id == ending.id,
                  isHiddenIf: true,
                ),
          ],
          lockedCards: [
            for (final ending in hiddenEndings)
              if (!unlockedIds.contains(ending.id))
                Builder(builder: (context) {
                  final routeId = campusIfRouteIdForEnding(ending.id);
                  final progress = _ifEndingProgress(context, routeId);
                  final state = progress.active
                      ? _EndingCardState.progressing
                      : _EndingCardState.locked;
                  return _endingCard(
                    context,
                    '??? IF',
                    endingId: ending.id,
                    state: state,
                    isHiddenIf: true,
                    clue: _endingClue(context, ending.id),
                    progress: progress,
                    tapCount: totalUnlockedCount > 0
                        ? (_lockedTapCounts[ending.id] ?? 0)
                        : 0,
                    onTap: onSelectEnding == null
                        ? null
                        : () => _handleLockedCardTap(
                              context,
                              ending.id,
                              totalUnlockedCount: totalUnlockedCount,
                            ),
                  );
                }),
          ],
        ),
      ]),
    );
  }

  Widget _galleryHeader(String title, {required Color accent}) => Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: campusHeading.copyWith(
                color: careerReportInk,
                fontSize: 18.5,
                height: 1.26,
              ),
            ),
          ),
        ],
      );

  Widget _endingSection({
    required List<Widget> unlockedStrips,
    required List<Widget> lockedCards,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, strip) in unlockedStrips.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            strip,
          ],
          if (unlockedStrips.isNotEmpty && lockedCards.isNotEmpty)
            const SizedBox(height: 10),
          if (lockedCards.isNotEmpty) _endingGrid(lockedCards),
        ],
      );

  Widget _unlockedEndingStrip(
    BuildContext context, {
    required RoguelikeEnding ending,
    required bool isPrimary,
    required bool isHiddenIf,
  }) =>
      _UnlockedEndingStrip(
        ending: ending,
        isPrimary: isPrimary,
        isHiddenIf: isHiddenIf,
        armed: _armedEndingId == ending.id,
        clue: _endingClue(context, ending.id),
        onTap: () => _handleStripTap(ending.id),
      );

  Widget _endingGrid(List<Widget> cards) => LayoutBuilder(
        builder: (_, constraints) {
          final columns = constraints.maxWidth >= 500 ? 3 : 2;
          return Column(
            children: [
              for (var first = 0; first < cards.length; first += columns) ...[
                if (first > 0) const SizedBox(height: 8),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var offset = 0; offset < columns; offset++) ...[
                        if (offset > 0) const SizedBox(width: 8),
                        Expanded(
                          child: first + offset < cards.length
                              ? cards[first + offset]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      );

  _EndingProgressSegment _statSeg(
    BuildContext context,
    CampusStatMark mark,
    String value, {
    String? labelEn,
    String? labelZh,
  }) =>
      (
        icon: mark.icon,
        iconColor: mark.color,
        text: value,
        label: context.choose(
          labelEn ?? '${mark.en} $value',
          labelZh ?? '${mark.zh} $value',
        ),
      );

  _EndingProgressSegment _iconSeg(
    BuildContext context,
    IconData icon,
    Color iconColor,
    String value, {
    required String labelEn,
    required String labelZh,
  }) =>
      (
        icon: icon,
        iconColor: iconColor,
        text: value,
        label: context.choose(labelEn, labelZh),
      );

  _EndingProgressSegment _textSeg(String text) =>
      (icon: null, iconColor: null, text: text, label: null);

  _EndingProgress _toUiProgress(
    BuildContext context,
    CampusEndingProgress progress,
  ) =>
      (
        segments: [
          for (final metric in progress.metrics) _metricSegment(context, metric),
        ],
        active: progress.active,
      );

  _EndingProgressSegment _metricSegment(
    BuildContext context,
    CampusEndingProgressMetric metric,
  ) =>
      switch (metric.kind) {
        CampusEndingMetricKind.crush => _statSeg(
            context,
            CampusStatMark.affinity,
            '${metric.current}/${metric.target}',
            labelEn: 'Crush Lv.${metric.current}/${metric.target}',
            labelZh: '心动 ${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.academic => _statSeg(
            context,
            CampusStatMark.academic,
            '${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.tech => _statSeg(
            context,
            CampusStatMark.tech,
            '${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.social => _statSeg(
            context,
            CampusStatMark.social,
            '${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.money => metric.atMost
            ? _statSeg(
                context,
                CampusStatMark.money,
                '¥${metric.current}≤${metric.target}',
                labelEn: 'Funds ¥${metric.current}≤${metric.target}',
                labelZh: '余额 ¥${metric.current}≤${metric.target}',
              )
            : _statSeg(
                context,
                CampusStatMark.money,
                '¥${metric.current}/${metric.target}',
                labelEn: 'Funds ¥${metric.current}/${metric.target}',
                labelZh: '存款 ¥${metric.current}/${metric.target}',
              ),
        CampusEndingMetricKind.earned => _iconSeg(
            context,
            Icons.trending_up_rounded,
            CampusStatMark.money.color,
            '¥${metric.current}/${metric.target}',
            labelEn: 'Earned ¥${metric.current}/${metric.target}',
            labelZh: '累计赚取 ¥${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.researchEvent => _iconSeg(
            context,
            CampusActionMark.research.icon,
            CampusActionMark.research.color,
            '${metric.current}/${metric.target}',
            labelEn: 'Research event ${metric.current}/${metric.target}',
            labelZh: '科研事件 ${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.careerEvent => _iconSeg(
            context,
            Icons.co_present_outlined,
            CampusActionMark.club.color,
            '${metric.current}/${metric.target}',
            labelEn: metric.current >= metric.target
                ? 'Work / Club / Showcase ${metric.current}/${metric.target}'
                : 'Complete 1 work, club, or showcase event (${metric.current}/${metric.target})',
            labelZh: metric.current >= metric.target
                ? '打工/社团/展示 ${metric.current}/${metric.target}'
                : '需完成 1 次打工/社团/展示事件 (${metric.current}/${metric.target})',
          ),
        CampusEndingMetricKind.campusLife => _iconSeg(
            context,
            CampusActionMark.life.icon,
            CampusActionMark.life.color,
            '${metric.current}/${metric.target}',
            labelEn: 'Campus life ${metric.current}/${metric.target}',
            labelZh: '生活 ${metric.current}/${metric.target}',
          ),
        CampusEndingMetricKind.week => _iconSeg(
            context,
            Icons.schedule_outlined,
            careerReportMuted,
            '${metric.current}/${metric.target}',
            labelEn: 'Week ${metric.current}/${metric.target}',
            labelZh: '第 ${metric.current}/${metric.target} 周',
          ),
        CampusEndingMetricKind.ifStage => _textSeg(
            metric.declined
                ? context.choose(
                    '${metric.current}/${metric.target} · Declined',
                    '${metric.current}/${metric.target} · 已婉拒',
                  )
                : '${metric.current}/${metric.target}',
          ),
      };

  _EndingProgress _regularEndingProgress(BuildContext context, String id) =>
      _toUiProgress(context, campusRegularEndingProgress(run, id));

  String? _endingClue(BuildContext context, String id) {
    final tr = context.choose;
    if (id.startsWith('if_')) {
      return tr(
        'Advance its hidden story chain to stage 3',
        '推进对应隐藏事件线至第 3 阶段',
      );
    }
    return switch (id) {
      'meeting_you' => tr(
          'Max Crush bond and confirm romance',
          '心动好感满级并确认恋爱关系',
        ),
      'this_war_of_mine' => tr(
          'Reach the top Academic tier',
          '学业达到顶尖门槛',
        ),
      'dream_within_dream' => tr(
          'Hit Skill target and complete a research event',
          '技能达标并完成核心科研事件',
        ),
      'trade_time_for_world' => tr(
          'Hit Skill & Social targets + work/club/showcase',
          '技能与人际达标，且完成打工/社团/展示事件',
        ),
      'dance_hall' => tr(
          'High Social and campus life actions',
          '人际与生活行动同时达标',
        ),
      'campus_tycoon' => tr(
          'High Funds & total earned with passing Academic',
          '存款与累计收入达标，且学业及格',
        ),
      'broke_survivor' => tr(
          'Finish nearly broke after earning enough',
          '累计赚取达标但结业余额极低',
        ),
      'unresolvable' => tr(
          'Take campus life actions without hitting a single-track peak',
          '多体验校园生活且未触发单线顶尖结局',
        ),
      'college_daily_life' => tr(
          run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks
              ? 'Full 24-week run without triggering another ending'
              : 'Finish all weeks without triggering another ending',
          run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks
              ? '完整局完成全部周数且未触发其他专属结局'
              : '完成全部周数且未触发其他专属结局',
        ),
      'advent' => tr(
          'Follow the late-night creation & rhythm events',
          '触发深夜创作与音律相关事件',
        ),
      'galaxy_railway' => tr(
          'Keep taking late-night walks & reflection events',
          '持续触发夜行与独处思索事件',
        ),
      'esports' => tr(
          'Commit heavily to dorm gaming & esports events',
          '多次参与宿舍开黑与电竞事件',
        ),
      'wanderer' => tr(
          'Take multiple off-campus trips and outings',
          '多次选择校外短途与远行活动',
        ),
      'sprint_unfinished' => tr(
          'Finish the 7-week sprint without triggering another ending',
          '完成 7 周快局且未触发其他专属结局',
        ),
      _ => null,
    };
  }

  _EndingProgress _ifEndingProgress(BuildContext context, String routeId) =>
      _toUiProgress(context, campusIfEndingProgress(run, routeId));

  Widget _endingCard(
    BuildContext context,
    String title, {
    required String endingId,
    required _EndingCardState state,
    required bool isHiddenIf,
    String? clue,
    _EndingProgress? progress,
    int tapCount = 0,
    VoidCallback? onTap,
  }) {
    final tr = context.choose;
    final (
      Color bg,
      Color border,
      double borderWidth,
      IconData icon,
      Color iconColor,
      Color titleColor,
      Color progressColor,
      String statusLabel,
      Color statusInk,
    ) = switch (state) {
      _EndingCardState.qualified => isHiddenIf
          ? (
              surfacePanel,
              const Color(0xffd0c0e2),
              0.9,
              Icons.auto_awesome_outlined,
              _galleryIfViolet,
              careerReportInk,
              const Color(0xff5a3880),
              tr('Ready', '已达标'),
              _galleryIfViolet,
            )
          : (
              surfacePanel,
              const Color(0xffb7cfbd),
              0.9,
              Icons.star_outline_rounded,
              _galleryForest,
              careerReportInk,
              careerReportForestDeep,
              tr('Ready', '已达标'),
              _galleryForest,
            ),
      _EndingCardState.progressing => isHiddenIf
          ? (
              _gallerySlateBg,
              const Color(0xffdcd0ea),
              0.85,
              Icons.timelapse_rounded,
              _galleryIfViolet,
              careerReportInk,
              const Color(0xff634287),
              tr('In progress', '推进中'),
              _galleryIfViolet,
            )
          : (
              _gallerySlateBg,
              _gallerySlateBorder,
              0.85,
              Icons.timelapse_rounded,
              _gallerySlateInk,
              careerReportInk,
              _gallerySlateProgress,
              tr('In progress', '推进中'),
              _gallerySlateInk,
            ),
      _EndingCardState.locked => (
          _galleryLockedBg,
          _galleryLockedBorder,
          0.8,
          Icons.lock_outline_rounded,
          _galleryLockedIcon,
          _galleryLockedTitle,
          _galleryLockedMeta,
          '',
          _galleryLockedIcon,
        ),
    };

    final isLocked = state == _EndingCardState.locked;
    final effectiveBorder = tapCount > 0
        ? (isHiddenIf ? _galleryIfViolet : _galleryForest).withValues(alpha: 0.72)
        : border;

    final cardContent = Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              if (statusLabel.isNotEmpty) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: statusInk,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: campusHeading.copyWith(
              color: titleColor,
              fontSize: 13,
              height: 1.26,
            ),
          ),
          if (progress != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _endingProgressRow(
                progress.segments,
                color: progressColor,
              ),
            ),
          if (clue != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                clue,
                style: TextStyle(
                  color: isLocked ? _galleryLockedMeta : careerReportMuted,
                  fontSize: 10,
                  height: 1.38,
                ),
              ),
            ),
          if (tapCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                context.choose(
                  'Tap ${3 - tapCount}× more to peek ($tapCount/3)',
                  '再点 ${3 - tapCount} 次确认查看（$tapCount/3）',
                ),
                style: TextStyle(
                  color: isHiddenIf ? _galleryIfViolet : _galleryForest,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
        ],
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 74),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: effectiveBorder, width: borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                key: ValueKey('ending-card-locked-$endingId'),
                onTap: onTap,
                child: cardContent,
              )
            : cardContent,
      ),
    );
  }

  Widget _endingProgressRow(
    List<_EndingProgressSegment> segments, {
    required Color color,
  }) {
    final style = TextStyle(
      color: color,
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
    );
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, segment) in segments.indexed) ...[
          if (i > 0) Text('·', style: style),
          if (segment.icon != null)
            Tooltip(
              message: segment.label!,
              child: Semantics(
                label: segment.label!,
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(segment.icon, size: 11.5, color: segment.iconColor),
                    const SizedBox(width: 2),
                    Flexible(child: Text(segment.text, style: style)),
                  ],
                ),
              ),
            )
          else
            Text(segment.text, style: style),
        ],
      ],
    );
  }
}

typedef _EndingProgressSegment = ({
  IconData? icon,
  Color? iconColor,
  String text,
  String? label,
});

typedef _EndingProgress = ({
  List<_EndingProgressSegment> segments,
  bool active,
});

class _UnlockedEndingStrip extends StatelessWidget {
  const _UnlockedEndingStrip({
    required this.ending,
    required this.isPrimary,
    required this.isHiddenIf,
    required this.armed,
    required this.clue,
    required this.onTap,
  });

  final RoguelikeEnding ending;
  final bool isPrimary;
  final bool isHiddenIf;
  final bool armed;
  final String? clue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.choose;
    final title = tr(ending.titleEn, ending.titleZh);

    final (
      Color accent,
      Color pillBg,
      Color pillInk,
      Color pillBorder,
      String statusLabel,
    ) = isPrimary
        ? (
            isHiddenIf ? _galleryIfViolet : _galleryForest,
            isHiddenIf ? surfacePanel : const Color(0xffebf3ee),
            isHiddenIf ? _galleryIfViolet : _galleryForest,
            (isHiddenIf ? _galleryIfViolet : _galleryForest)
                .withValues(alpha: 0.28),
            tr('Main', '本局主结局'),
          )
        : isHiddenIf
            ? (
                _galleryIfViolet,
                surfacePanel,
                _galleryIfViolet,
                _galleryIfViolet.withValues(alpha: 0.25),
                '',
              )
            : (
                _galleryForest,
                const Color(0xffeef5f0),
                _galleryForest,
                _galleryForest.withValues(alpha: 0.25),
                '',
              );

    final highlighted = armed;
    final borderWidth = highlighted ? 1.3 : (isPrimary ? 1.1 : 0.85);
    final borderColor = highlighted
        ? accent
        : (isPrimary ? accent.withValues(alpha: 0.55) : borderDefault);
    final monologueText = tr(ending.monologueEn, ending.monologueZh).trim();
    final triggerText = clue?.trim() ?? '';

    return Material(
      color: surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('ending-strip-${ending.id}'),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: isPrimary || highlighted ? 2.2 : 1.6,
              color: accent.withValues(
                  alpha: isPrimary || highlighted ? 0.88 : 0.55),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        isHiddenIf
                            ? Icons.auto_awesome_rounded
                            : Icons.star_rounded,
                        color: accent,
                        size: 16,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          title,
                          style: campusHeading.copyWith(
                            color: careerReportInk,
                            fontSize: 16,
                            height: 1.26,
                          ),
                        ),
                      ),
                      if (statusLabel.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: pillBg,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: pillBorder, width: 0.7),
                          ),
                          child: Text(
                            statusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: pillInk,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 6),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: accent.withValues(alpha: 0.78),
                      ),
                    ],
                  ),
                  if (armed &&
                      (monologueText.isNotEmpty || triggerText.isNotEmpty)) ...[
                    const SizedBox(height: 8),
                    Container(
                      key: ValueKey('ending-strip-details-${ending.id}'),
                      padding: const EdgeInsets.fromLTRB(10, 2, 0, 2),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: accent.withValues(alpha: 0.45),
                            width: 1.8,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (monologueText.isNotEmpty)
                            Text(
                              monologueText,
                              key: ValueKey('ending-strip-copy-${ending.id}'),
                              style: careerReportBodyStyle.copyWith(
                                color: careerReportInk.withValues(alpha: 0.88),
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                height: 1.56,
                              ),
                            ),
                          if (monologueText.isNotEmpty &&
                              triggerText.isNotEmpty)
                            const SizedBox(height: 6),
                          if (triggerText.isNotEmpty)
                            Text(
                              tr('Trigger · $triggerText', '触发条件 · $triggerText'),
                              key: ValueKey('ending-strip-trigger-${ending.id}'),
                              style: careerReportBodyStyle.copyWith(
                                color: careerReportMuted,
                                fontSize: 12,
                                height: 1.48,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
