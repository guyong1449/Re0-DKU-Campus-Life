part of '../campus_pages.dart';

class _WeekNoticeSlot extends StatelessWidget {
  const _WeekNoticeSlot({required this.notices});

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
    'Class left me dizzy—want to get something hot to eat first?',
    '“刚下课头都昏了，走，先去吃口热饭缓一缓？”'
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

(String, String, String, String) _recoveryQuote(int week, int actionSlot) =>
    _recoveryChatter[(week + actionSlot).abs() % _recoveryChatter.length];

extension _DashboardNotices on _CampusRoguelikeDashboardState {
  void _scheduleWeekendShopPrompt() {
    if (_busy ||
        _weekendPromptScheduled ||
        _failedWeekend == (run.totalWeekPlayed, run.phase) ||
        run.roguelikeCounters['weekendShopPromptPending'] != 1) {
      return;
    }
    _weekendPromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showWeekendShopPrompt();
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
    recordUnreadCampusAchievements(settledRun, latest.values);
    final milestone = settledRun.phase == CampusPhase.finale;
    if (milestone || latest.isNotEmpty) {
      CampusAudio.playWeekRecap(milestone: milestone);
    }
    if (latest.isNotEmpty) {
      _updateDashboard(() => _showingWeekRecap = true);
      await showDialog<void>(
        context: context,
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
          content: CampusAchievementReceipt(
            key: const ValueKey('weekly-achievement-recap'),
            unlocks: latest.values.toList(),
            run: settledRun,
            baseDelayMs: 0,
          ),
          actions: [
            TextButton(
              key: const ValueKey('weekend-achievements-close'),
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(dialogContext.choose('Close', '关闭')),
            ),
          ],
        ),
      );
      if (!mounted) return;
      _updateDashboard(() => _showingWeekRecap = false);
    }

    final met = _justMet;
    _justMet = null;
    final acknowledge = widget.onWeekendShopPromptSeen;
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
    var saved = true;
    if (acknowledge == null) {
      settledRun.roguelikeCounters.remove('weekendShopPromptPending');
      acknowledgeWeeklyRewards(settledRun);
    } else {
      saved = await acknowledge();
    }
    if (!mounted) return;
    _updateDashboard(() {
      _weekendPromptScheduled = false;
      _failedWeekend = saved ? null : (run.totalWeekPlayed, run.phase);
      if (saved && run.phase != CampusPhase.finale) {
        final nextTab =
            _courseSelectionRequired ? CampusTab.courses : CampusTab.shop;
        _previousTabIndex = _selectedTab.index;
        _selectedTab = nextTab;
        if (nextTab == CampusTab.shop) {
          _showNextWeekInShop = true;
        }
      }
    });
    if (saved && run.phase != CampusPhase.finale) _scheduleWeeklyClass();
  }

  void _maybeShowLowEnergyNotice(CampusRun current) {
    if (!mounted) return;
    if (current.energy <= 0 ||
        current.energy > CampusRoguelikeEngine.mealRecoveryHintThreshold) {
      return;
    }
    if (_lastLowEnergyNoticeWeek == current.totalWeekPlayed) return;
    _lastLowEnergyNoticeWeek = current.totalWeekPlayed;
    final quote = _recoveryQuote(current.totalWeekPlayed, _actionSlot);
    final critical =
        current.energy < CampusRoguelikeEngine.heavyActionEnergyCost;
    unawaited(_weekNotices.lowEnergyReminder(
      context,
      speaker: context.choose(quote.$1, quote.$2),
      line: context.choose(quote.$3, quote.$4),
      detail: critical
          ? context.choose(
              'Hitting 0 Energy ends the week right away',
              '精力归零会直接结束本周',
            )
          : null,
    ));
  }

  List<AchievementUnlockToast> _settledAchievementUnlocks(
    AchievementState before,
    CampusRun settled,
  ) {
    final json = widget.readAchievementState?.call();
    final List<AchievementUnlockToast> unlocks;
    if (json == null) {
      unlocks = updateAchievements(_achievementState, settled);
    } else {
      _achievementState = AchievementState.fromJson(json);
      unlocks = achievementUnlocksBetween(before, _achievementState);
    }
    recordUnreadCampusAchievements(settled, unlocks);
    return unlocks;
  }
}
