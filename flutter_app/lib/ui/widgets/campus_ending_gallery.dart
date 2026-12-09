import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import 'campus_career_report_style.dart';
import 'campus_character_fx_palette.dart';
import 'campus_ending_scene.dart';

class CampusEndingGallery extends StatelessWidget {
  const CampusEndingGallery({
    super.key,
    required this.run,
    this.appearance = const CampusAppearance(),
    this.showFeaturedHeader = true,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final bool showFeaturedHeader;

  @override
  Widget build(BuildContext context) {
    final palette = campusCharacterFxTriad(appearance.look);
    final primary = palette[0];
    final secondary = palette[1];
    final composite = evaluateCompositeRoguelikeEnding(run);
    final current = composite.primaryEnding;
    final compositeUnlockedIds = composite.allUnlockedIds;
    final finished = run.phase == CampusPhase.finale ||
        run.roguelikeCounters['campaignComplete'] == 1;
    final regularEndings =
        roguelikeEndingCatalog.values.where((ending) => !ending.isHiddenIf).toList();
    final hiddenEndings =
        roguelikeEndingCatalog.values.where((ending) => ending.isHiddenIf).toList();
    final unlockedIfIds = {
      for (final entry in run.ifProgress.entries)
        if (entry.value.stage == 3 && !entry.value.declinedStage3) entry.key,
    };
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
          Text(context.choose(current.titleEn, current.titleZh),
              style: careerReportTitleStyle.copyWith(color: careerReportAmber, fontSize: 24)),
          const SizedBox(height: 7),
          Text(
            context.choose(current.monologueEn, current.monologueZh),
            style: const TextStyle(color: careerReportInk, fontSize: 13.5, height: 1.72),
          ),
          const SizedBox(height: 18),
        ],
        _galleryHeader(
          context.choose(
            'Regular endings · ${regularEndings.length}',
            '常规结局 · ${regularEndings.length}',
          ),
          accent: primary,
        ),
        const SizedBox(height: 10),
        _endingGrid([
          for (final ending in regularEndings)
            _endingCard(
              context.choose(r101EndingFor(ending.id, run).titleEn,
                  r101EndingFor(ending.id, run).titleZh),
              unlocked: finished && compositeUnlockedIds.contains(ending.id),
              progress: _regularEndingProgress(context, ending.id),
              accent: primary,
            ),
        ]),
        const SizedBox(height: 18),
        _galleryHeader(
          context.choose(
            'Hidden IF · ${unlockedIfIds.length} / ${hiddenEndings.length}',
            '隐藏 IF · ${unlockedIfIds.length} / ${hiddenEndings.length}',
          ),
          accent: secondary,
        ),
        const SizedBox(height: 10),
        _endingGrid([
          for (final ending in hiddenEndings)
            _endingCard(
              unlockedIfIds.contains(_routeIdForEnding(ending.id))
                  ? context.choose(ending.titleEn, ending.titleZh)
                  : '??? IF',
              unlocked: unlockedIfIds.contains(_routeIdForEnding(ending.id)),
              progress:
                  _ifEndingProgress(context, _routeIdForEnding(ending.id)),
              accent: secondary,
            ),
        ]),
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
              style: careerReportTitleStyle.copyWith(
                color: careerReportInk,
                fontSize: 18.5,
              ),
            ),
          ),
        ],
      );

  String _routeIdForEnding(String id) =>
      id.startsWith('if_') ? id.substring(3) : id;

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

  ({String label, bool active}) _regularEndingProgress(
      BuildContext context, String id) {
    final acadMin = campusEndingThreshold(run, full: CampusEndingBalance.academicMinFull, sprint: CampusEndingBalance.academicMinSprint);
    final acadPeak = campusEndingThreshold(run, full: CampusEndingBalance.academicPeakFull, sprint: CampusEndingBalance.academicPeakSprint);
    final techPeak = campusEndingThreshold(run, full: CampusEndingBalance.techPeakFull, sprint: CampusEndingBalance.techPeakSprint);
    final careerTech = campusEndingThreshold(run, full: CampusEndingBalance.careerTechFull, sprint: CampusEndingBalance.careerTechSprint);
    final careerSoc = campusEndingThreshold(run, full: CampusEndingBalance.careerSocialFull, sprint: CampusEndingBalance.careerSocialSprint);
    final socialPeak = campusEndingThreshold(run, full: CampusEndingBalance.socialPeakFull, sprint: CampusEndingBalance.socialPeakSprint);
    const danceHallMinLife = CampusEndingBalance.danceHallMinLifeActions;
    final tycoonMoney = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinMoneyFull, sprint: CampusEndingBalance.tycoonMinMoneySprint);
    final tycoonEarned = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinTotalEarnedFull, sprint: CampusEndingBalance.tycoonMinTotalEarnedSprint);
    const brokeMaxMoney = CampusEndingBalance.brokeMaxMoney;
    const brokeMinEarned = CampusEndingBalance.brokeMinTotalEarned;
    return switch (id) {
      'meeting_you' => (
          label: context.choose(
            'Lv.${run.highestCrushLevel}/3 · Acad ${run.academic}/$acadMin',
            '心动 ${run.highestCrushLevel}/3 · 学业 ${run.academic}/$acadMin',
          ),
          active: run.highestCrushLevel > 0,
        ),
      'this_war_of_mine' => (
          label: context.choose(
              'Acad ${run.academic}/$acadPeak', '学业 ${run.academic}/$acadPeak'),
          active: run.academic >= acadPeak ~/ 2,
        ),
      'dream_within_dream' => (
          label: context.choose('Skill ${run.tech}/$techPeak', '技能 ${run.tech}/$techPeak'),
          active: run.tech >= techPeak ~/ 2,
        ),
      'trade_time_for_world' => (
          label: context.choose(
            'Skill ${run.tech}/$careerTech · Social ${run.social}/$careerSoc',
            '技能 ${run.tech}/$careerTech · 人际 ${run.social}/$careerSoc',
          ),
          active: run.tech >= careerTech ~/ 2 && run.social >= careerSoc ~/ 2,
        ),
      'dance_hall' => (
          label: context.choose(
            'Social ${run.social}/$socialPeak · Life ${run.roguelikeCounters['lifeTravelClubActions'] ?? 0}/$danceHallMinLife',
            '人际 ${run.social}/$socialPeak · 生活 ${run.roguelikeCounters['lifeTravelClubActions'] ?? 0}/$danceHallMinLife',
          ),
          active: run.social >= socialPeak ~/ 2,
        ),
      'broke_survivor' => (
          label: context.choose(
            '¥${run.money}≤$brokeMaxMoney · Earned ¥${run.totalMoneyEarned}/$brokeMinEarned',
            '余额 ¥${run.money}≤$brokeMaxMoney · 赚取 ¥${run.totalMoneyEarned}/$brokeMinEarned',
          ),
          active: run.money <= brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned ~/ 2,
        ),
      'campus_tycoon' => (
          label: context.choose(
            '¥${run.money}/$tycoonMoney · Earned ¥${run.totalMoneyEarned}/$tycoonEarned',
            '存款 ¥${run.money}/$tycoonMoney · 赚取 ¥${run.totalMoneyEarned}/$tycoonEarned',
          ),
          active: run.money >= tycoonMoney * 2 ~/ 5 ||
              run.totalMoneyEarned >= tycoonEarned * 2 ~/ 5,
        ),
      _ => (
          label: context.choose(
            'W${run.totalWeekPlayed}/${run.campaignWeeks}',
            '${run.totalWeekPlayed}/${run.campaignWeeks} 周',
          ),
          active: false,
        ),
    };
  }

  ({String label, bool active}) _ifEndingProgress(
      BuildContext context, String routeId) {
    final p = run.ifProgress[routeId];
    final stage = (p?.stage ?? 0).clamp(0, 3);
    final declined = p?.declinedStage3 == true;
    return (
      label: declined
          ? context.choose('$stage/3 · Declined', '$stage/3 · 已婉拒')
          : '$stage/3',
      active: stage > 0 && !declined,
    );
  }

  Widget _endingCard(
    String title, {
    required bool unlocked,
    required Color accent,
    String? clue,
    ({String label, bool active})? progress,
  }) {
    final deepAccent = Color.lerp(careerReportInk, accent, 0.72)!;
    final unlockedBg = Color.lerp(const Color(0xfffffdf9), accent, 0.14)!;
    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: unlocked ? unlockedBg : const Color(0xfff5f1e8),
        border: Border.all(
          color: unlocked ? accent.withValues(alpha: 0.72) : careerReportRule,
          width: unlocked ? 1.3 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          children: [
            Icon(
              unlocked ? Icons.auto_awesome_rounded : Icons.lock_outline_rounded,
              color: unlocked ? deepAccent : careerReportMuted,
              size: 16,
            ),
            if (unlocked) ...[
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: careerReportTitleStyle.copyWith(
            color: careerReportInk,
            fontSize: 13,
          ),
        ),
        if (progress != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              progress.label,
              style: TextStyle(
                color: unlocked || progress.active
                    ? deepAccent
                    : careerReportMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (clue != null)
          Text(clue,
              style: const TextStyle(color: careerReportMuted, fontSize: 10)),
      ]),
    );
  }
}
