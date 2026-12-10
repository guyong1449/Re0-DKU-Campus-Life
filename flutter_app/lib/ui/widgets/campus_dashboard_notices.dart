import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusTerms;
import 'campus_stat_value.dart';
import '../../domain/engine/campus_weekly_rewards.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../campus_dashboard_nav_fx.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_weekly_rewards_toast.dart';
import '../../domain/engine/campus_gameplay_action_rules.dart';

class CampusDashboardWeekNoticeSlot extends StatelessWidget {
  const CampusDashboardWeekNoticeSlot({super.key, required this.notices});

  final CampusWeekNotices notices;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Widget?>(
        valueListenable: notices,
        builder: (_, notice, __) =>
            IgnorePointer(child: notice ?? const SizedBox.shrink()),
      );
}

const _recoveryChatter = [
  (
    'Friend',
    '朋友',
    'Class left me dizzy, want to get something hot to eat first?',
    '刚下课头都昏了，走，先去吃口热饭缓一缓？'
  ),
  (
    'Roommate',
    '室友',
    'You look wiped out. Grab something to eat or head back to rest.',
    '眼皮都要打架了吧，先去吃口热饭或者回宿舍歇会儿'
  ),
  (
    'Classmate',
    '同学',
    'Do not push through empty. Grab a quick meal at the canteen first.',
    '别硬撑了，先去食堂垫一口再接着干'
  ),
  (
    'Friend',
    '朋友',
    'Energy is running low. Eat something or call it an early night.',
    '精力快见底了，去吃顿饭或者早点回寝室睡一觉吧'
  ),
];

(String, String, String, String) campusRecoveryQuote(
        int week, int actionSlot) =>
    _recoveryChatter[(week + actionSlot).abs() % _recoveryChatter.length];

bool hasCampusWeekSettlementRecap(CampusRun run) {
  final counters = run.roguelikeCounters;
  return counters.containsKey('lastWeekEndReason') &&
      counters.containsKey('lastWeekEndingEnergy') &&
      counters.containsKey('lastWeekRestoredEnergy');
}

Future<void> showCampusWeeklyRecapDialog(
  BuildContext context,
  CampusRun run,
) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('weekly-recap-dialog'),
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      contentPadding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      scrollable: true,
      content: _WeeklySettlementRecap(run: run),
      actions: [
        TextButton(
          key: const ValueKey('weekly-recap-close'),
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text(CampusTerms.close),
        ),
      ],
    ),
  );
}

class _WeeklySettlementRecap extends StatelessWidget {
  const _WeeklySettlementRecap({
    required this.run,
    this.breakthroughs = const [],
  });

  final CampusRun run;
  final List<WeeklyBreakthrough> breakthroughs;

  @override
  Widget build(BuildContext context) {
    final counters = run.counters;
    final completedWeek = (run.roguelikeCounters['lastSettledWeek'] ??
            counters.lastWeekSettledWeek ??
            (run.totalWeekPlayed - 1))
        .clamp(1, run.campaignWeeks);
    final endReason = counters.lastWeekEndReason ?? 2;
    final endingEnergy = counters.lastWeekEndingEnergy ?? 0;
    final restoredEnergy = counters.lastWeekRestoredEnergy ?? endingEnergy;
    final energyDelta = restoredEnergy - endingEnergy;
    final flowComboDelta = counters.lastWeekFlowComboDelta;
    final postSettlementFlowCombo = counters.lastWeekPostSettlementFlowCombo;
    final missedStudyDelta = counters.lastWeekMissedStudyDelta;
    final allowanceDelta = counters.lastWeekAllowanceDelta;
    final earlyRestSpark = counters.lastWeekEarlyRestSpark;
    final actionsTaken = counters.lastWeekActionsTaken;
    final classesAttended = counters.lastWeekClassesAttended;
    final statDeltas = <(CampusStatMark, int, String)>[
      if (counters.lastWeekAcademicDelta != 0)
        (CampusStatMark.academic, counters.lastWeekAcademicDelta, ''),
      if (counters.lastWeekTechDelta != 0)
        (CampusStatMark.tech, counters.lastWeekTechDelta, ''),
      if (counters.lastWeekSocialDelta != 0)
        (CampusStatMark.social, counters.lastWeekSocialDelta, ''),
      if (counters.lastWeekMoneyDelta != 0)
        (CampusStatMark.money, counters.lastWeekMoneyDelta, '¥'),
    ];
    final sparkPct =
        (CampusSparkAndTaskBalance.wellRestedInspirationBonus * 100).round();

    return Column(
      key: const ValueKey('weekly-settlement-recap'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              const Icon(
                Icons.event_note_rounded,
                size: 18,
                color: seafoam,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.choose(
                    'Week $completedWeek Recap',
                    '第 $completedWeek 周总结',
                  ),
                  style: campusHeading.copyWith(
                    color: gameInk,
                    fontSize: 16.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (actionsTaken != null || classesAttended != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (actionsTaken != null)
                  Text(
                    context.choose(
                      '$actionsTaken actions',
                      '本周行动 $actionsTaken 次',
                    ),
                    style: TextStyle(
                      color: softInk.withValues(alpha: .78),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                if (classesAttended != null)
                  Text(
                    context.choose(
                      '$classesAttended classes',
                      '上课 $classesAttended 次',
                    ),
                    style: TextStyle(
                      color: softInk.withValues(alpha: .78),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        if (statDeltas.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              key: const ValueKey('weekly-recap-stat-deltas'),
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (stat, delta, prefix) in statDeltas)
                  _RecapPill.stat(
                    stat: stat.name,
                    child: CampusStatValue(
                      stat: stat,
                      value: delta,
                      prefix: prefix,
                      compact: true,
                    ),
                  ),
              ],
            ),
          ),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _RecapPill.stat(
              stat: 'energy',
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CampusStatValue(
                    stat: CampusStatMark.energy,
                    value: energyDelta,
                    compact: true,
                  ),
                  Text(
                    '$endingEnergy→$restoredEnergy',
                    style: const TextStyle(
                      color: energyAccent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (endReason == 1)
                    _RecapStatusTag.stat(
                      label: CampusTerms.wellRested,
                      stat: 'academic',
                    )
                  else if (endReason == 3)
                    _RecapStatusTag.stat(
                      label: context.choose('Exhausted rest', '力竭休整'),
                      stat: 'energy',
                    ),
                ],
              ),
            ),
            if (flowComboDelta != 0)
              _RecapPill(
                style: CampusTagStyle.fromColors(
                  ink: flameComboInk,
                  mist: flameComboAccent,
                  fillAlpha: 0.14,
                ),
                child: Wrap(
                  spacing: 5,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 13.5,
                      color: flameComboAccent,
                    ),
                    if (postSettlementFlowCombo != null) ...[
                      Text(
                        '${CampusTerms.hit} ×${postSettlementFlowCombo - flowComboDelta}→×$postSettlementFlowCombo',
                        style: const TextStyle(
                          color: flameComboInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        flowComboDelta > 0
                            ? '(+$flowComboDelta)'
                            : '($flowComboDelta)',
                        style: const TextStyle(
                          color: flameComboAccent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ] else
                      Text(
                        '${CampusTerms.hit} ${flowComboDelta > 0 ? '+$flowComboDelta' : '$flowComboDelta'}',
                        style: const TextStyle(
                          color: flameComboInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
            if (missedStudyDelta < 0)
              _RecapPill.stat(
                stat: 'social',
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CampusStatValue(
                      stat: CampusStatMark.academic,
                      value: missedStudyDelta,
                      compact: true,
                    ),
                    Text(
                      context.choose('No class attended', '本周未上课'),
                      style: const TextStyle(
                        color: alert,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            if (allowanceDelta > 0)
              _RecapPill.stat(
                stat: 'money',
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    CampusStatValue(
                      stat: CampusStatMark.money,
                      value: allowanceDelta,
                      prefix: '¥',
                      compact: true,
                    ),
                    Text(
                      context.choose('Allowance', '生活费'),
                      style: const TextStyle(
                        color: moneyAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            if (earlyRestSpark == 1)
              _RecapPill.stat(
                stat: 'spark',
                child: Wrap(
                  spacing: 4,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      CampusStatMark.spark.icon,
                      size: 13,
                      color: sparkAccent,
                    ),
                    Text(
                      '+$sparkPct% ×${CampusBalanceConfig.wellRestedActionCount}',
                      style: const TextStyle(
                        color: sparkAccent,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (breakthroughs.isNotEmpty) ...[
          const SizedBox(height: 10),
          _WeeklyBreakthroughsList(breakthroughs: breakthroughs),
        ],
      ],
    );
  }
}

class _WeeklyBreakthroughsList extends StatelessWidget {
  const _WeeklyBreakthroughsList({required this.breakthroughs});

  final List<WeeklyBreakthrough> breakthroughs;

  @override
  Widget build(BuildContext context) => Wrap(
        key: const ValueKey('weekly-recap-breakthroughs'),
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in breakthroughs) _breakthroughPill(context, item),
        ],
      );

  Widget _breakthroughPill(BuildContext context, WeeklyBreakthrough item) {
    final statKey = item.isHighEnergy ? 'energy' : item.stat;
    final mark = CampusStatMark.forKey(statKey)!;
    final accent = campusStatInk(statKey);
    final label = item.isHighEnergy
        ? context.choose(
            'High energy · ${item.threshold}',
            '精力充沛 · ${item.threshold}',
          )
        : context.choose(
            '${mark.en} breakthrough · ${item.threshold}',
            '${mark.zh}突破 · ${item.threshold}',
          );
    return _RecapPill.stat(
      stat: statKey,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            mark.icon,
            size: 13,
            color: accent,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: accent,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecapPill extends StatelessWidget {
  const _RecapPill({
    required this.style,
    required this.child,
  });

  _RecapPill.stat({
    required String stat,
    required this.child,
  }) : style = CampusTagStyle.stat(stat);

  final CampusTagStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => CampusTag(
        style: style,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: child,
      );
}

class _RecapStatusTag extends StatelessWidget {
  const _RecapStatusTag({
    required this.label,
    required this.style,
  });

  _RecapStatusTag.stat({
    required this.label,
    required String stat,
  }) : style = CampusTagStyle.stat(stat);

  final String label;
  final CampusTagStyle style;

  @override
  Widget build(BuildContext context) => CampusTag(
        style: style,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        radius: 999,
        child: Text(
          label,
          style: TextStyle(
            color: style.ink,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class CampusDashboardNotices {
  const CampusDashboardNotices({
    required ValueGetter<int> actionSlot,
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required this.context,
    required ValueGetter<bool> courseSelectionRequired,
    required ValueGetter<CampusRun> run,
    required VoidCallback scheduleWeeklyClass,
    required String? Function() takeJustMet,
    required void Function(VoidCallback) updateDashboard,
    required CampusWeekNotices weekNotices,
    required CampusDashboardWeekSession weekSession,
    required ValueGetter<Future<bool> Function()?> weekendAcknowledge,
  })  : _getActionSlot = actionSlot,
        _getBusy = busy,
        _chromeSession = chromeSession,
        _getCourseSelectionRequired = courseSelectionRequired,
        _getRun = run,
        _scheduleWeeklyClass = scheduleWeeklyClass,
        _takeJustMet = takeJustMet,
        _updateDashboard = updateDashboard,
        _weekNotices = weekNotices,
        _weekSession = weekSession,
        _getWeekendAcknowledge = weekendAcknowledge;

  final ValueGetter<int> _getActionSlot;
  final ValueGetter<bool> _getBusy;
  final CampusDashboardChromeSession _chromeSession;
  final BuildContext context;
  final ValueGetter<bool> _getCourseSelectionRequired;
  final ValueGetter<CampusRun> _getRun;
  final VoidCallback _scheduleWeeklyClass;
  final String? Function() _takeJustMet;
  final void Function(VoidCallback) _updateDashboard;
  final CampusWeekNotices _weekNotices;
  final CampusDashboardWeekSession _weekSession;
  final ValueGetter<Future<bool> Function()?> _getWeekendAcknowledge;

  int get _actionSlot => _getActionSlot();
  bool get _busy => _getBusy();
  bool get _courseSelectionRequired => _getCourseSelectionRequired();
  CampusRun get run => _getRun();
  Future<bool> Function()? get _weekendAcknowledge => _getWeekendAcknowledge();

  void scheduleWeekendShopPrompt() {
    if (_busy ||
        _weekSession.weekendPromptScheduled ||
        run.roguelikeCounters['weekendShopPromptPending'] != 1) {
      return;
    }
    _weekSession.weekendPromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) _showWeekendShopPrompt();
    });
  }

  Future<void> _showWeekendShopPrompt() async {
    final settledRun = run;
    final latest = <String, AchievementUnlockToast>{};
    for (final unlock in pendingWeeklyAchievementUnlocks(settledRun)) {
      final current = latest[unlock.trackId];
      if (current == null || current.level < unlock.level) {
        latest[unlock.trackId] = unlock;
      }
    }
    final milestone = settledRun.phase == CampusPhase.finale;
    final showWeekRecap =
        !milestone &&
        hasCampusWeekSettlementRecap(settledRun) &&
        settledRun.roguelikeCounters['weekRecapSeen'] != 1;
    final breakthroughs = milestone
        ? const <WeeklyBreakthrough>[]
        : pendingWeeklyBreakthroughs(settledRun);
    final hasDialogContent =
        showWeekRecap || latest.isNotEmpty || breakthroughs.isNotEmpty;
    if (milestone || hasDialogContent) {
      CampusAudio.playWeekRecap(milestone: milestone);
    }
    if (hasDialogContent) {
      _updateDashboard(() => _weekSession.showingWeekRecap = true);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          key: const ValueKey('weekend-achievements-dialog'),
          backgroundColor: panelInk,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: cardLine),
          ),
          contentPadding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showWeekRecap)
                _WeeklySettlementRecap(
                  run: settledRun,
                  breakthroughs: breakthroughs,
                )
              else if (breakthroughs.isNotEmpty)
                _WeeklyBreakthroughsList(breakthroughs: breakthroughs),
              if ((showWeekRecap || breakthroughs.isNotEmpty) &&
                  latest.isNotEmpty)
                const Divider(height: 20, thickness: 1, color: borderSubtle),
              if (latest.isNotEmpty)
                CampusAchievementReceipt(
                  key: const ValueKey('weekly-achievement-recap'),
                  unlocks: latest.values.toList(),
                  run: settledRun,
                  baseDelayMs: 0,
                ),
            ],
          ),
          actions: [
            TextButton.icon(
              key: const ValueKey('weekend-achievements-close'),
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: Text(
                milestone ? CampusTerms.close : CampusTerms.continueAction,
              ),
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      _updateDashboard(() => _weekSession.showingWeekRecap = false);
    }

    final acknowledge = _weekendAcknowledge;
    if (acknowledge == null) {
      settledRun.roguelikeCounters
        ..remove('weekendShopPromptPending')
        ..['weekRecapSeen'] = 1;
      acknowledgeWeeklyRewards(settledRun);
    } else {
      while (context.mounted && !await acknowledge()) {
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => PopScope(
            canPop: false,
            child: AlertDialog(
              content: Text(context.choose(
                'The weekly recap could not be saved.',
                '本周小结未能保存。',
              )),
              actions: [
                FilledButton(
                  key: const ValueKey('campus-weekend-save-retry'),
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(context.choose('Retry', '重试')),
                ),
              ],
            ),
          ),
        );
      }
    }
    if (!context.mounted) return;

    final met = _takeJustMet();
    if (settledRun.phase != CampusPhase.finale) {
      unawaited(_weekNotices.nextWeek(
        context,
        settledRun.totalWeekPlayed,
        interSchoolUnlocked:
            settledRun.totalWeekPlayed == interSchoolUnlockWeek(settledRun),
      ));
    } else {
      unawaited(_weekNotices.rewards(context, settledRun,
          met: met, showAchievements: false));
    }
    _updateDashboard(() {
      _weekSession.weekendPromptScheduled = false;
      if (run.phase != CampusPhase.finale) {
        final nextTab =
            _courseSelectionRequired ? CampusTab.courses : CampusTab.shop;
        _chromeSession.previousTabIndex = _chromeSession.selectedTab.index;
        _chromeSession.selectedTab = nextTab;
        if (nextTab == CampusTab.shop) {
          _chromeSession.showNextWeekInShop = true;
        }
      }
    });
    if (run.phase != CampusPhase.finale) _scheduleWeeklyClass();
  }

  void maybeShowLowEnergyNotice(CampusRun current) {
    if (!context.mounted) return;
    if (current.energy <= 0 ||
        current.energy > CampusActionRules.mealRecoveryHintThreshold) {
      return;
    }
    if (_weekSession.lastLowEnergyNoticeWeek == current.totalWeekPlayed) return;
    _weekSession.lastLowEnergyNoticeWeek = current.totalWeekPlayed;
    final quote = campusRecoveryQuote(current.totalWeekPlayed, _actionSlot);
    unawaited(_weekNotices.lowEnergyReminder(
      context,
      speaker: context.choose(quote.$1, quote.$2),
      line: context.choose(quote.$3, quote.$4),
      detail: null,
    ));
  }
}
