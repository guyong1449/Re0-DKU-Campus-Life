import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report_style.dart';
import 'campus_ending_scene.dart';
import 'campus_stat_value.dart';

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

enum _EndingCardState { locked, progressing, qualified, unlocked, primary }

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

  CampusRun get run => widget.run;
  CampusAppearance get appearance => widget.appearance;
  bool get showFeaturedHeader => widget.showFeaturedHeader;
  Set<String> get unlockedEndingIds => widget.unlockedEndingIds;
  String? get selectedEndingId => widget.selectedEndingId;
  ValueChanged<String>? get onSelectEnding => widget.onSelectEnding;

  void _handleStripTap(String endingId) {
    CampusAudio.playSoftTap();
    if (_armedEndingId == endingId) {
      setState(() => _armedEndingId = null);
      onSelectEnding?.call(endingId);
      return;
    }
    setState(() => _armedEndingId = endingId);
  }

  bool _hasHistoricalUnlock(String endingId) =>
      unlockedEndingIds.contains(endingId) ||
      unlockedEndingIds.contains('sprint:$endingId');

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
    final unlockedIfRouteIds = {
      for (final entry in run.ifProgress.entries)
        if (entry.value.stage == CampusIfRouteBalance.maxStage &&
            !entry.value.declinedStage3)
          entry.key,
    };

    bool isRegularUnlocked(String endingId) =>
        (finished && compositeUnlockedIds.contains(endingId)) ||
        _hasHistoricalUnlock(endingId);

    bool isHiddenUnlocked(String endingId) {
      final routeId = _routeIdForEnding(endingId);
      return unlockedIfRouteIds.contains(routeId) ||
          (finished && compositeUnlockedIds.contains(endingId)) ||
          _hasHistoricalUnlock(endingId);
    }

    final unlockedRegularCount =
        regularEndings.where((e) => isRegularUnlocked(e.id)).length;
    final unlockedHiddenCount =
        hiddenEndings.where((e) => isHiddenUnlocked(e.id)).length;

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
              if ((finished &&
                      current.id == ending.id &&
                      ending.id != sprintUnfinishedEnding.id) ||
                  isRegularUnlocked(ending.id))
                ending,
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
                        state: (finished &&
                                current.id == ending.id &&
                                ending.id != sprintUnfinishedEnding.id)
                            ? _EndingCardState.primary
                            : _EndingCardState.unlocked,
                        isHiddenIf: false,
                      ),
                  ],
            lockedCards: [
              for (final ending in regularEndings)
                if (!((finished &&
                        current.id == ending.id &&
                        ending.id != sprintUnfinishedEnding.id) ||
                    isRegularUnlocked(ending.id)))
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
                      state: state,
                      isHiddenIf: false,
                      clue: _endingClue(context, ending.id),
                      progress: progress,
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
              if ((finished && current.id == ending.id) ||
                  isHiddenUnlocked(ending.id))
                _unlockedEndingStrip(
                  context,
                  ending: r101EndingFor(ending.id, run),
                  state: (finished && current.id == ending.id)
                      ? _EndingCardState.primary
                      : _EndingCardState.unlocked,
                  isHiddenIf: true,
                ),
          ],
          lockedCards: [
            for (final ending in hiddenEndings)
              if (!((finished && current.id == ending.id) ||
                  isHiddenUnlocked(ending.id)))
                Builder(builder: (context) {
                  final routeId = _routeIdForEnding(ending.id);
                  final progress = _ifEndingProgress(context, routeId);
                  final state = progress.active
                      ? _EndingCardState.progressing
                      : _EndingCardState.locked;
                  return _endingCard(
                    context,
                    '??? IF',
                    state: state,
                    isHiddenIf: true,
                    clue: _endingClue(context, ending.id),
                    progress: progress,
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

  String _routeIdForEnding(String id) =>
      id.startsWith('if_') ? id.substring(3) : id;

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
    required _EndingCardState state,
    required bool isHiddenIf,
  }) =>
      _UnlockedEndingStrip(
        ending: ending,
        state: state,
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

  _EndingProgress _regularEndingProgress(BuildContext context, String id) {
    final acadMin = campusEndingThreshold(run, full: CampusEndingBalance.academicMinFull, sprint: CampusEndingBalance.academicMinSprint);
    final acadPeak = campusEndingThreshold(run, full: CampusEndingBalance.academicPeakFull, sprint: CampusEndingBalance.academicPeakSprint);
    final techPeak = campusEndingThreshold(run, full: CampusEndingBalance.techPeakFull, sprint: CampusEndingBalance.techPeakSprint);
    final careerTech = campusEndingThreshold(run, full: CampusEndingBalance.careerTechFull, sprint: CampusEndingBalance.careerTechSprint);
    final careerSoc = campusEndingThreshold(run, full: CampusEndingBalance.careerSocialFull, sprint: CampusEndingBalance.careerSocialSprint);
    final socialPeak = campusEndingThreshold(run, full: CampusEndingBalance.socialPeakFull, sprint: CampusEndingBalance.socialPeakSprint);
    final danceHallMinLife = campusEndingThreshold(
      run,
      full: CampusEndingBalance.danceHallMinLifeActionsFull,
      sprint: CampusEndingBalance.danceHallMinLifeActionsSprint,
    );
    final tycoonMoney = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinMoneyFull, sprint: CampusEndingBalance.tycoonMinMoneySprint);
    final tycoonEarned = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinTotalEarnedFull, sprint: CampusEndingBalance.tycoonMinTotalEarnedSprint);
    const brokeMaxMoney = CampusEndingBalance.brokeMaxMoney;
    final brokeMinEarned = campusEndingThreshold(
      run,
      full: CampusEndingBalance.brokeMinTotalEarnedFull,
      sprint: CampusEndingBalance.brokeMinTotalEarnedSprint,
    );
    final unresolvableMaxAcad = campusEndingThreshold(
      run,
      full: CampusEndingBalance.unresolvableMaxAcademicFull,
      sprint: CampusEndingBalance.unresolvableMaxAcademicSprint,
    );
    final hasResearchEvent = campusHasResearchCoreEvent(run);
    final hasCareerEvent = campusHasCareerOrShowcaseEvent(run);
    const crushMax = CampusEndingBalance.crushMaxLevel;
    final lifeCount = run.roguelikeCounters['lifeTravelClubActions'] ?? 0;
    return switch (id) {
      'meeting_you' => (
          segments: [
            _statSeg(
              context,
              CampusStatMark.affinity,
              '${run.highestCrushLevel}/$crushMax',
              labelEn: 'Crush Lv.${run.highestCrushLevel}/$crushMax',
              labelZh: '心动 ${run.highestCrushLevel}/$crushMax',
            ),
            _statSeg(context, CampusStatMark.academic, '${run.academic}/$acadMin'),
          ],
          active: run.romancePartnerIds.isNotEmpty && run.academic >= acadMin,
        ),
      'this_war_of_mine' => (
          segments: [
            _statSeg(context, CampusStatMark.academic, '${run.academic}/$acadPeak'),
          ],
          active: run.academic >= acadPeak ~/ 2,
        ),
      'dream_within_dream' => (
          segments: [
            _statSeg(context, CampusStatMark.tech, '${run.tech}/$techPeak'),
            _iconSeg(
              context,
              CampusActionMark.research.icon,
              CampusActionMark.research.color,
              hasResearchEvent ? '1/1' : '0/1',
              labelEn: hasResearchEvent ? 'Research event 1/1' : 'Research event 0/1',
              labelZh: hasResearchEvent ? '科研事件 1/1' : '科研事件 0/1',
            ),
          ],
          active: run.tech >= techPeak ~/ 2 && hasResearchEvent,
        ),
      'trade_time_for_world' => (
          segments: [
            _statSeg(context, CampusStatMark.tech, '${run.tech}/$careerTech'),
            _statSeg(context, CampusStatMark.social, '${run.social}/$careerSoc'),
            _iconSeg(
              context,
              Icons.co_present_outlined,
              CampusActionMark.club.color,
              hasCareerEvent ? '1/1' : '0/1',
              labelEn: hasCareerEvent
                  ? 'Work / Club / Showcase 1/1'
                  : 'Complete 1 work, club, or showcase event (0/1)',
              labelZh: hasCareerEvent
                  ? '打工/社团/展示 1/1'
                  : '需完成 1 次打工/社团/展示事件 (0/1)',
            ),
          ],
          active: run.tech >= careerTech ~/ 2 &&
              run.social >= careerSoc ~/ 2 &&
              hasCareerEvent,
        ),
      'dance_hall' => (
          segments: [
            _statSeg(context, CampusStatMark.social, '${run.social}/$socialPeak'),
            _iconSeg(
              context,
              CampusActionMark.life.icon,
              CampusActionMark.life.color,
              '$lifeCount/$danceHallMinLife',
              labelEn: 'Campus life $lifeCount/$danceHallMinLife',
              labelZh: '生活 $lifeCount/$danceHallMinLife',
            ),
            _statSeg(context, CampusStatMark.academic, '${run.academic}/$acadMin'),
          ],
          active: run.social >= socialPeak ~/ 2 && run.academic >= acadMin,
        ),
      'broke_survivor' => (
          segments: [
            _statSeg(
              context,
              CampusStatMark.money,
              '¥${run.money}≤$brokeMaxMoney',
              labelEn: 'Funds ¥${run.money}≤$brokeMaxMoney',
              labelZh: '余额 ¥${run.money}≤$brokeMaxMoney',
            ),
            _iconSeg(
              context,
              Icons.trending_up_rounded,
              CampusStatMark.money.color,
              '¥${run.totalMoneyEarned}/$brokeMinEarned',
              labelEn: 'Earned ¥${run.totalMoneyEarned}/$brokeMinEarned',
              labelZh: '累计赚取 ¥${run.totalMoneyEarned}/$brokeMinEarned',
            ),
          ],
          active: run.money <= brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned ~/ 2,
        ),
      'campus_tycoon' => (
          segments: [
            _statSeg(
              context,
              CampusStatMark.money,
              '¥${run.money}/$tycoonMoney',
              labelEn: 'Funds ¥${run.money}/$tycoonMoney',
              labelZh: '存款 ¥${run.money}/$tycoonMoney',
            ),
            _iconSeg(
              context,
              Icons.trending_up_rounded,
              CampusStatMark.money.color,
              '¥${run.totalMoneyEarned}/$tycoonEarned',
              labelEn: 'Earned ¥${run.totalMoneyEarned}/$tycoonEarned',
              labelZh: '累计赚取 ¥${run.totalMoneyEarned}/$tycoonEarned',
            ),
            _statSeg(context, CampusStatMark.academic, '${run.academic}/$acadMin'),
          ],
          active: (run.money >= tycoonMoney * 2 ~/ 5 ||
                  run.totalMoneyEarned >= tycoonEarned * 2 ~/ 5) &&
              run.academic >= acadMin,
        ),
      'unresolvable' => (
          segments: [
            _statSeg(
              context,
              CampusStatMark.academic,
              '${run.academic}≤$unresolvableMaxAcad',
              labelEn: 'Academic ${run.academic}≤$unresolvableMaxAcad',
              labelZh: '学业 ${run.academic}≤$unresolvableMaxAcad',
            ),
            _iconSeg(
              context,
              Icons.schedule_outlined,
              careerReportMuted,
              '${run.totalWeekPlayed}/${run.campaignWeeks}',
              labelEn: 'Week ${run.totalWeekPlayed}/${run.campaignWeeks}',
              labelZh: '第 ${run.totalWeekPlayed}/${run.campaignWeeks} 周',
            ),
          ],
          active: run.academic <= unresolvableMaxAcad,
        ),
      _ => (
          segments: [
            _iconSeg(
              context,
              Icons.schedule_outlined,
              careerReportMuted,
              '${run.totalWeekPlayed}/${run.campaignWeeks}',
              labelEn: 'Week ${run.totalWeekPlayed}/${run.campaignWeeks}',
              labelZh: '第 ${run.totalWeekPlayed}/${run.campaignWeeks} 周',
            ),
          ],
          active: false,
        ),
    };
  }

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
          'Max Crush bond with passing Academic',
          '心动好感满级且学业达标',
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
          'High Social, campus life actions, and passing Academic',
          '人际、生活行动与学业同时达标',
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
          'Finish the run below the Academic threshold',
          '学业低于及格线直至结业',
        ),
      'college_daily_life' => tr(
          'Finish all weeks without triggering another ending',
          '完成全部周数且未触发其他专属结局',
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

  _EndingProgress _ifEndingProgress(BuildContext context, String routeId) {
    const maxStage = CampusIfRouteBalance.maxStage;
    final p = run.ifProgress[routeId];
    final stage = (p?.stage ?? 0).clamp(0, maxStage);
    final declined = p?.declinedStage3 == true;
    return (
      segments: [
        _textSeg(declined
            ? context.choose('$stage/$maxStage · Declined', '$stage/$maxStage · 已婉拒')
            : '$stage/$maxStage'),
      ],
      active: stage > 0 && !declined,
    );
  }

  Widget _endingCard(
    BuildContext context,
    String title, {
    required _EndingCardState state,
    required bool isHiddenIf,
    String? clue,
    _EndingProgress? progress,
  }) {
    final tr = context.choose;
    final (
      Color bg,
      Color border,
      double borderWidth,
      Color? topBar,
      IconData icon,
      Color iconColor,
      Color titleColor,
      Color progressColor,
      String statusLabel,
      Color statusInk,
      Color? statusPillBg,
    ) = switch (state) {
      _EndingCardState.primary => (
          surfaceCard,
          (isHiddenIf ? _galleryIfViolet : _galleryForest)
              .withValues(alpha: 0.55),
          1.1,
          isHiddenIf ? _galleryIfViolet : _galleryForest,
          isHiddenIf ? Icons.auto_awesome_rounded : Icons.star_rounded,
          isHiddenIf ? _galleryIfViolet : _galleryForest,
          careerReportInk,
          isHiddenIf ? const Color(0xff543b70) : careerReportForestDeep,
          tr('Main', '本局主结局'),
          isHiddenIf ? _galleryIfViolet : _galleryForest,
          isHiddenIf ? surfacePanel : const Color(0xffebf3ee),
        ),
      _EndingCardState.unlocked => isHiddenIf
          ? (
              surfaceCard,
              const Color(0xffc9b6de),
              0.95,
              _galleryIfViolet.withValues(alpha: 0.65),
              Icons.auto_awesome_rounded,
              _galleryIfViolet,
              careerReportInk,
              const Color(0xff543b70),
              '',
              _galleryIfViolet,
              null,
            )
          : (
              surfaceCard,
              const Color(0xffb4cdb9),
              0.95,
              _galleryForest.withValues(alpha: 0.65),
              Icons.star_rounded,
              _galleryForest,
              careerReportInk,
              careerReportForestDeep,
              '',
              _galleryForest,
              null,
            ),
      _EndingCardState.qualified => isHiddenIf
          ? (
              surfacePanel,
              const Color(0xffd0c0e2),
              0.9,
              null,
              Icons.auto_awesome_outlined,
              _galleryIfViolet,
              careerReportInk,
              const Color(0xff5a3880),
              tr('Ready', '已达标'),
              _galleryIfViolet,
              null,
            )
          : (
              surfacePanel,
              const Color(0xffb7cfbd),
              0.9,
              null,
              Icons.star_outline_rounded,
              _galleryForest,
              careerReportInk,
              careerReportForestDeep,
              tr('Ready', '已达标'),
              _galleryForest,
              null,
            ),
      _EndingCardState.progressing => isHiddenIf
          ? (
              _gallerySlateBg,
              const Color(0xffdcd0ea),
              0.85,
              null,
              Icons.timelapse_rounded,
              _galleryIfViolet,
              careerReportInk,
              const Color(0xff634287),
              tr('In progress', '推进中'),
              _galleryIfViolet,
              null,
            )
          : (
              _gallerySlateBg,
              _gallerySlateBorder,
              0.85,
              null,
              Icons.timelapse_rounded,
              _gallerySlateInk,
              careerReportInk,
              _gallerySlateProgress,
              tr('In progress', '推进中'),
              _gallerySlateInk,
              null,
            ),
      _EndingCardState.locked => (
          _galleryLockedBg,
          _galleryLockedBorder,
          0.8,
          null,
          Icons.lock_outline_rounded,
          _galleryLockedIcon,
          _galleryLockedTitle,
          _galleryLockedMeta,
          '',
          _galleryLockedIcon,
          null,
        ),
    };

    final isLocked = state == _EndingCardState.locked;

    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: borderWidth),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (topBar != null)
              Container(
                height: state == _EndingCardState.primary ? 2.2 : 1.6,
                color: topBar,
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                10,
                topBar != null ? 8 : 10,
                10,
                10,
              ),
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
                            child: statusPillBg != null
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6.5,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusPillBg,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: statusInk.withValues(alpha: 0.25),
                                        width: 0.7,
                                      ),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: statusInk,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        height: 1.2,
                                      ),
                                    ),
                                  )
                                : Text(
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
                ],
              ),
            ),
          ],
        ),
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
    required this.state,
    required this.isHiddenIf,
    required this.armed,
    required this.clue,
    required this.onTap,
  });

  final RoguelikeEnding ending;
  final _EndingCardState state;
  final bool isHiddenIf;
  final bool armed;
  final String? clue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.choose;
    final isPrimary = state == _EndingCardState.primary;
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
