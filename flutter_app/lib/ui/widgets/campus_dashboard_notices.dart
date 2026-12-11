import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/engine/campus_activity_tab_map.dart'
    show CampusActivityTab, tabForQueuedEvent;
import '../../domain/engine/campus_social.dart'
    show campusFriendExtraEventContactId;
import 'campus_event_contact.dart'
    show campusContactById, campusContactDisplayName;
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusTerms;
import 'campus_stat_value.dart';
import '../../domain/engine/campus_requirements.dart' show CampusWeekEndReason;
import '../../domain/engine/campus_weekly_rewards.dart';
import '../../domain/engine/handlers/campus_meta_handler.dart';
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
    'Friend',
    '朋友',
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
      content: _WeeklySettlementRecap(
        run: run,
        completedWeek: campusWeekRecapWeek(run),
      ),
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
    required this.completedWeek,
    this.breakthroughs = const [],
  });

  final CampusRun run;
  final int completedWeek;
  final List<WeeklyBreakthrough> breakthroughs;

  @override
  Widget build(BuildContext context) {
    final counters = run.counters;
    final endReason = CampusWeekEndReason.fromCode(counters.lastWeekEndReason);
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
                  if (endReason == CampusWeekEndReason.earlyRest)
                    _RecapStatusTag.stat(
                      label: CampusTerms.wellRested,
                      stat: 'academic',
                    )
                  else if (endReason == CampusWeekEndReason.exhausted)
                    Text(
                      context.choose(CampusTerms.lowEnergyWeekEnded.$1,
                          CampusTerms.lowEnergyWeekEnded.$2),
                      style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400),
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
    final mark = CampusStatMark.forKey(statKey);
    if (mark == null) return const SizedBox.shrink();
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
    ValueGetter<String?>? activeCampusSlot,
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required this.context,
    required ValueGetter<bool> courseSelectionRequired,
    required ValueGetter<CampusRun> run,
    ValueGetter<CampusRun? Function()?>? readSettledRun,
    required VoidCallback scheduleWeeklyOpening,
    ValueChanged<String>? selectActivityArea,
    required String? Function() takeJustMet,
    required void Function(VoidCallback) updateDashboard,
    required CampusWeekNotices weekNotices,
    required CampusDashboardWeekSession weekSession,
    ValueGetter<Future<bool> Function(CampusWeekRecapIdentity)?>?
        acknowledgeRecap,
    ValueGetter<Future<bool> Function()?>? weekendAcknowledge,
  })  : _getActionSlot = actionSlot,
        _getActiveCampusSlot = activeCampusSlot,
        _getBusy = busy,
        _chromeSession = chromeSession,
        _getCourseSelectionRequired = courseSelectionRequired,
        _getRun = run,
        _getReadSettledRun = readSettledRun,
        _scheduleWeeklyOpening = scheduleWeeklyOpening,
        _selectActivityArea = selectActivityArea,
        _takeJustMet = takeJustMet,
        _updateDashboard = updateDashboard,
        _weekNotices = weekNotices,
        _weekSession = weekSession,
        _getAcknowledgeRecap = acknowledgeRecap,
        _getWeekendAcknowledge = weekendAcknowledge;

  final ValueGetter<int> _getActionSlot;
  final ValueGetter<String?>? _getActiveCampusSlot;
  final ValueGetter<bool> _getBusy;
  final CampusDashboardChromeSession _chromeSession;
  final BuildContext context;
  final ValueGetter<bool> _getCourseSelectionRequired;
  final ValueGetter<CampusRun> _getRun;
  final ValueGetter<CampusRun? Function()?>? _getReadSettledRun;
  final VoidCallback _scheduleWeeklyOpening;
  final ValueChanged<String>? _selectActivityArea;
  final String? Function() _takeJustMet;
  final void Function(VoidCallback) _updateDashboard;
  final CampusWeekNotices _weekNotices;
  final CampusDashboardWeekSession _weekSession;
  final ValueGetter<Future<bool> Function(CampusWeekRecapIdentity)?>?
      _getAcknowledgeRecap;
  final ValueGetter<Future<bool> Function()?>? _getWeekendAcknowledge;

  int get _actionSlot => _getActionSlot();
  bool get _busy => _getBusy();
  bool get _courseSelectionRequired => _getCourseSelectionRequired();
  CampusRun get run => _getRun();
  String? get _activeCampusSlot => _getActiveCampusSlot?.call();
  CampusRun? get _settledRun {
    final read = _getReadSettledRun?.call();
    return read == null ? run : read();
  }

  CampusWeekRecapIdentity? get _pendingRecap =>
      pendingCampusWeekRecap(_settledRun, _activeCampusSlot);

  void scheduleWeekendShopPrompt() {
    if (_busy || _weekSession.weekendPromptScheduled || _pendingRecap == null) {
      return;
    }
    _weekSession.weekendPromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted ||
          _busy ||
          run.roguelikeCounters['weekendShopPromptPending'] != 1) {
        _weekSession.weekendPromptScheduled = false;
        return;
      }
      _showWeekendShopPrompt();
    });
  }

  Future<void> _showWeekendShopPrompt() async {
    var completed = false;
    try {
      final settledRun = _settledRun;
      final recap = pendingCampusWeekRecap(settledRun, _activeCampusSlot);
      if (settledRun == null || recap == null) {
        completed = true;
        _scheduleLatestRecap();
        return;
      }
      final latest = <String, AchievementUnlockToast>{};
      for (final unlock in pendingWeeklyAchievementUnlocks(settledRun)) {
        final current = latest[unlock.trackId];
        if (current == null || current.level < unlock.level) {
          latest[unlock.trackId] = unlock;
        }
      }
      final milestone = settledRun.phase == CampusPhase.finale;
      final terminalFullCampaign = milestone &&
          settledRun.campaignWeeks > CampusBalanceConfig.sprintCampaignWeeks;
      final showWeekRecap = !terminalFullCampaign &&
          hasCampusWeekSettlementRecap(settledRun) &&
          settledRun.roguelikeCounters['weekRecapSeen'] != 1;
      final breakthroughs = terminalFullCampaign
          ? const <WeeklyBreakthrough>[]
          : pendingWeeklyBreakthroughs(settledRun);
      final hasDialogContent =
          showWeekRecap || latest.isNotEmpty || breakthroughs.isNotEmpty;
      if (milestone || hasDialogContent) {
        CampusAudio.playWeekRecap(milestone: milestone);
      }
      if (hasDialogContent) {
        _updateDashboard(() => _weekSession.showingWeekRecap = true);
        final confirmed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => PopScope(
            canPop: false,
            child: AlertDialog(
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
                      completedWeek: recap.week,
                      breakthroughs: breakthroughs,
                    )
                  else if (breakthroughs.isNotEmpty)
                    _WeeklyBreakthroughsList(breakthroughs: breakthroughs),
                  if ((showWeekRecap || breakthroughs.isNotEmpty) &&
                      latest.isNotEmpty)
                    const Divider(
                        height: 20, thickness: 1, color: borderSubtle),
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
                  onPressed: () => Navigator.pop(dialogContext, true),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(
                    milestone ? CampusTerms.close : CampusTerms.continueAction,
                  ),
                ),
              ],
            ),
          ),
        );
        if (!context.mounted) return;
        _updateDashboard(() => _weekSession.showingWeekRecap = false);
        if (confirmed != true) {
          _scheduleLatestRecap();
          return;
        }
      }

      final acknowledged = await _acknowledgeRecap(recap);
      if (!context.mounted) return;
      final currentRun = _settledRun;
      if (!acknowledged ||
          currentRun == null ||
          campusWeekRecapIdentity(currentRun, _activeCampusSlot) != recap) {
        _scheduleLatestRecap();
        return;
      }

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
      completed = true;
      if (run.phase != CampusPhase.finale) _scheduleWeeklyOpening();
    } finally {
      if (!completed) {
        if (context.mounted) {
          _updateDashboard(() {
            _weekSession.showingWeekRecap = false;
            _weekSession.weekendPromptScheduled = false;
          });
        } else {
          _weekSession.showingWeekRecap = false;
          _weekSession.weekendPromptScheduled = false;
        }
      }
    }
  }

  void maybeShowFriendExtraEventsPopup() {
    if (!context.mounted || _busy || _weekSession.weekendPromptScheduled) {
      return;
    }
    if (run.phase == CampusPhase.finale || _courseSelectionRequired) return;
    final fresh = <({
      String eventId,
      String friendName,
      int level,
      String title,
      String tabId,
    })>[];
    for (final event in peekCampusExtraEventsForWeek(run)) {
      final friendId = campusFriendExtraEventContactId(run, event.id);
      if (friendId == null) continue;
      final seenKey = 'friendEventPopupSeen:${event.id}';
      if (run.roguelikeCounters[seenKey] == 1 ||
          _weekSession.shownFriendEventIds.contains(event.id)) {
        continue;
      }
      final contact = campusContactById(run, friendId);
      final friendName = campusContactDisplayName(
        contact.name,
        context.isChinese,
      );
      final title = event.titleFor(run);
      final tabId = tabForQueuedEvent(event);

      fresh.add((
        eventId: event.id,
        friendName: friendName,
        level: run.socialNetwork[friendId]?.level ?? 0,
        title: context.choose(title.$1, title.$2),
        tabId: tabId,
      ));
    }
    if (fresh.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted ||
          _busy ||
          _weekSession.weekendPromptScheduled ||
          run.phase == CampusPhase.finale ||
          _courseSelectionRequired) {
        return;
      }
      final pending = fresh.where((item) {
        final seenKey = 'friendEventPopupSeen:${item.eventId}';
        return run.roguelikeCounters[seenKey] != 1 &&
            !_weekSession.shownFriendEventIds.contains(item.eventId);
      }).toList();
      if (pending.isEmpty) return;
      for (final item in pending) {
        _weekSession.shownFriendEventIds.add(item.eventId);
        run.roguelikeCounters['friendEventPopupSeen:${item.eventId}'] = 1;
      }
      CampusAudio.playSoftTap();
      unawaited(showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          key: const ValueKey('campus-friend-extra-event-dialog'),
          backgroundColor: panelInk,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: cardLine),
          ),
          title: Row(
            children: [
              Icon(
                Icons.people_outline_rounded,
                size: 19,
                color: CampusStatMark.social.color,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  dialog.choose('From a friend', '朋友带来的新事件'),
                  style: campusHeading.copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dialog.choose(
                    'A classmate you are close with brought a new campus event this week.',
                    '你和朋友的熟络度触发了本周额外事件，可以直接在校园活动里找到。',
                  ),
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < pending.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Material(
                    color: surfaceCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color:
                            CampusStatMark.social.color.withValues(alpha: .35),
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _selectActivityArea == null
                          ? null
                          : () {
                              Navigator.of(dialog).pop();
                              _selectActivityArea(pending[i].tabId);
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pending[i].title,
                                    style: const TextStyle(
                                      color: gameInk,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    dialog.choose(
                                      '${pending[i].friendName}${pending[i].level > 0 ? ' (Lv.${pending[i].level})' : ''} · ${_friendEventTabLabel(dialog, pending[i].tabId)}',
                                      '${pending[i].friendName}${pending[i].level > 0 ? '（Lv.${pending[i].level}）' : ''} · ${_friendEventTabLabel(dialog, pending[i].tabId)}',
                                    ),
                                    style: TextStyle(
                                      color: CampusStatMark.social.color,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_selectActivityArea != null)
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: softInk,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (_selectActivityArea != null && pending.length == 1)
              TextButton(
                onPressed: () {
                  Navigator.of(dialog).pop();
                  _selectActivityArea(pending.first.tabId);
                },
                child: Text(dialog.choose('Go there', '去看看')),
              ),
            TextButton(
              key: const ValueKey('campus-friend-extra-event-dismiss'),
              onPressed: () => Navigator.of(dialog).pop(),
              child: const Text(CampusTerms.gotIt),
            ),
          ],
        ),
      ));
    });
  }

  String _friendEventTabLabel(BuildContext context, String tabId) =>
      switch (tabId) {
        CampusActivityTab.study => context.choose(CampusTerms.study, '学习'),
        CampusActivityTab.research =>
          context.choose(CampusTerms.research, '科研'),
        CampusActivityTab.clubs => context.choose(CampusTerms.club, '社团'),
        CampusActivityTab.work => context.choose(CampusTerms.work, '兼职'),
        CampusActivityTab.social => context.choose('Social & Friends', '社交与朋友'),
        CampusActivityTab.outings => context.choose('Outings', '出游'),
        CampusActivityTab.food => context.choose('Food', '吃饭'),
        CampusActivityTab.rest => context.choose('Rest', '休整'),
        _ => context.choose('Campus', '校园'),
      };

  void _scheduleLatestRecap() {
    _updateDashboard(() => _weekSession.weekendPromptScheduled = false);
    scheduleWeekendShopPrompt();
  }

  Future<bool> _acknowledgeRecap(CampusWeekRecapIdentity recap) async {
    while (context.mounted) {
      final current = _settledRun;
      if (current == null ||
          pendingCampusWeekRecap(current, _activeCampusSlot) != recap) {
        return false;
      }
      final saveRequest = _getAcknowledgeRecap?.call()?.call(recap) ??
          _getWeekendAcknowledge?.call()?.call();
      if (saveRequest == null) {
        CampusMetaHandler.acknowledge(
            current, CampusAcknowledgement.weekendShop);
        return true;
      }
      if (await saveRequest) return true;
      if (!context.mounted || _pendingRecap != recap) return false;
      final retry = await showDialog<bool>(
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
              TextButton(
                key: const ValueKey('campus-weekend-save-dismiss'),
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(context.choose('Close', '先关闭')),
              ),
              FilledButton(
                key: const ValueKey('campus-weekend-save-retry'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(context.choose('Retry', '重试')),
              ),
            ],
          ),
        ),
      );
      if (retry != true) break;
    }
    return false;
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
