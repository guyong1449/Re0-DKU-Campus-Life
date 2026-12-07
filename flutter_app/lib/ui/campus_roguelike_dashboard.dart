part of 'campus_pages.dart';

typedef _RoguelikeActionOption = ({
  String actionId,
  String title,
  String detail,
  IconData icon,
  String sceneSource,
  Color color,
  String? eventId,
  bool forceDialogue,
});

class CampusRoguelikeDashboard extends StatefulWidget {
  const CampusRoguelikeDashboard({
    super.key,
    required this.run,
    required this.appearance,
    required this.onHome,
    required this.onAction,
    this.achievementStateJson = const {},
    this.initialTab,
    this.editCoursesOnOpen = false,
    this.onEditProfile,
    this.onSettleAction,
    this.onDiscoverScene,
    this.onRenameContact,
    this.onRiskInsight,
    this.catalog,
    this.onNewRun,
    this.readSettledRun,
    this.readAchievementState,
    this.onCourses,
    this.onWeekendShopPromptSeen,
    this.onShopAction,
  });

  final CampusRun run;
  final CampusTab? initialTab;
  final bool editCoursesOnOpen;
  final VoidCallback? onEditProfile;
  final CampusAppearance appearance;
  final Map<String, dynamic> achievementStateJson;
  final GameCatalog? catalog;
  final VoidCallback onHome;
  final Future<void> Function()? onNewRun;
  final Future<bool> Function(String taskId) onAction;
  final Future<bool> Function(String taskId, CampusRun draft)? onSettleAction;
  final Future<bool> Function(String actionId, String source, String eventId,
      String sceneKey, int week)? onDiscoverScene;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final Future<bool> Function(String itemId, String sceneId, String choiceId)?
      onRiskInsight;
  final CampusRun? Function()? readSettledRun;
  final Map<String, dynamic>? Function()? readAchievementState;
  final Future<bool> Function(List<String> courseIds)? onCourses;
  final Future<bool> Function()? onWeekendShopPromptSeen;
  final Future<bool> Function(String action, String itemId)? onShopAction;

  @override
  State<CampusRoguelikeDashboard> createState() =>
      _CampusRoguelikeDashboardState();
}

// One set of destinations for both saved-game shortcuts and in-game tabs.
enum CampusTab { campus, courses, shop, collection }

class CampusBottomNavigation extends StatelessWidget {
  const CampusBottomNavigation({
    super.key,
    this.current,
    required this.onSelect,
    this.unreadAchievements = 0,
  });

  final CampusTab? current;
  final ValueChanged<CampusTab>? onSelect;
  final int unreadAchievements;

  @override
  Widget build(BuildContext context) => NavigationBar(
        key: ValueKey(current == null
            ? 'campus-home-navigation'
            : 'campus-play-navigation'),
        selectedIndex: current?.index ?? 0,
        indicatorColor:
            current == null ? Colors.transparent : const Color(0xffdcf2e7),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: onSelect == null
            ? null
            : (index) => onSelect!(CampusTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.location_city_outlined),
            selectedIcon: current == null
                ? null
                : const Icon(Icons.location_city_rounded),
            label: context.choose('Campus', '校园'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: context.choose('Courses', '课表'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront_rounded),
            label: context.choose('Shop', '小卖部'),
          ),
          NavigationDestination(
            icon: _collectionIcon(context, Icons.collections_bookmark_outlined),
            selectedIcon: _collectionIcon(context, Icons.collections_bookmark_rounded),
            label: context.choose('Collection', '收藏'),
          ),
        ],
      );

  Widget _collectionIcon(BuildContext context, IconData icon) {
    if (unreadAchievements == 0) return Icon(icon);
    final label = unreadAchievements > 99 ? '99+' : '$unreadAchievements';
    return Semantics(
      label: context.choose('$unreadAchievements new achievements',
          '$unreadAchievements 项新成就'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          Positioned(
            top: -6,
            right: -9,
            child: Container(
              key: const ValueKey('campus-collection-unread-badge'),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  center: Alignment.center,
                  radius: 0.48,
                  colors: [
                    Color(0xff1392b0),
                    Color(0xff23b5d3),
                    Color(0xff52cbe3),
                  ],
                  stops: [0.0, 0.65, 1.0],
                ),
                border: Border.all(
                  color: const Color(0xff1392b0),
                  width: 1.4,
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CampusNavIndicatorBorder extends StadiumBorder {
  const _CampusNavIndicatorBorder();

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) return;
    final rrect =
        RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.28, -0.32),
          radius: 1.05,
          colors: [
            Color(0xffb5decb),
            Color(0xffdcf2e7),
            Color(0xfff7fcfa),
          ],
          stops: [0.0, 0.56, 1.0],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rrect.deflate(0.45),
      Paint()
        ..color = const Color(0x451d6b52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }
}

class _SyncGlowPulse extends StatefulWidget {
  const _SyncGlowPulse({
    required this.active,
    required this.color,
    required this.borderRadius,
    this.fillColor,
    required this.child,
  });

  final bool active;
  final Color color;
  final double borderRadius;
  final Color? fillColor;
  final Widget child;

  @override
  State<_SyncGlowPulse> createState() => _SyncGlowPulseState();
}

class _SyncGlowPulseState extends State<_SyncGlowPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  void _sync() {
    final animate = widget.active &&
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context);
    if (animate) {
      if (!_pulse.isAnimating) {
        final phase = (DateTime.now().millisecondsSinceEpoch % 2200) / 2200.0;
        _pulse.value = phase;
        _pulse.repeat();
      }
    } else if (_pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _SyncGlowPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) => Stack(
        clipBehavior: Clip.none,
        children: [
          if (widget.fillColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SyncSparkleCuePainter(
                    t: _pulse.value,
                    accent: widget.color,
                    borderRadius: widget.borderRadius,
                    fillColor: widget.fillColor,
                    drawBars: true,
                    drawStar: false,
                  ),
                ),
              ),
            ),
          child!,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SyncSparkleCuePainter(
                  t: _pulse.value,
                  accent: widget.color,
                  borderRadius: widget.borderRadius,
                  drawBars: widget.fillColor == null,
                  drawStar: true,
                ),
              ),
            ),
          ),
        ],
      ),
      child: widget.child,
    );
  }
}

class _SyncSparkleCuePainter extends CustomPainter {
  const _SyncSparkleCuePainter({
    required this.t,
    required this.accent,
    required this.borderRadius,
    this.fillColor,
    this.drawBars = true,
    this.drawStar = true,
  });

  final double t;
  final Color accent;
  final double borderRadius;
  final Color? fillColor;
  final bool drawBars;
  final bool drawStar;

  void _star(Canvas canvas, Offset c, double r, Color color) {
    if (r <= 0.4) return;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _slantedBar(
    Canvas canvas,
    Size size,
    double centerX,
    double barWidth,
    double slant,
    Color color,
  ) {
    final path = Path()
      ..moveTo(centerX - barWidth / 2 - slant, size.height)
      ..lineTo(centerX + barWidth / 2 - slant, size.height)
      ..lineTo(centerX + barWidth / 2 + slant, 0)
      ..lineTo(centerX - barWidth / 2 + slant, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );
    if (fillColor != null) {
      canvas.drawRRect(rrect, Paint()..color = fillColor!);
    }
    // Crisp slanted semi-transparent highlight bars ("高光条") zipping across
    // behind the text & icon in ~0.85s (t: 0.0..0.38), then resting cleanly.
    final sweep = (t / 0.38).clamp(0.0, 1.0);
    if (drawBars && sweep > 0.0 && sweep < 1.0) {
      final eased = Curves.easeInOutCubic.transform(sweep);
      canvas.save();
      canvas.clipRRect(rrect);
      final slant = size.height * 0.42;
      final travel = size.width + slant * 2 + 48.0;
      final leadX = -slant - 24.0 + eased * travel;
      final envelope = math.sin(sweep * math.pi);
      // Primary bright semi-transparent highlight bar
      _slantedBar(
        canvas,
        size,
        leadX,
        15.0,
        slant,
        Colors.white.withValues(alpha: 0.56 * envelope),
      );
      // Secondary crisp thin highlight bar trailing right behind
      _slantedBar(
        canvas,
        size,
        leadX - 18.0,
        5.5,
        slant,
        Color.lerp(Colors.white, accent, 0.25)!
            .withValues(alpha: 0.46 * envelope),
      );
      canvas.restore();
    }

    // Crisp white-gold star glint at the top-right corner as the bars exit.
    final starRaw = ((t - 0.26) / 0.24).clamp(0.0, 1.0);
    if (drawStar && starRaw > 0.0 && starRaw < 1.0) {
      final twinkle = math.sin(starRaw * math.pi);
      final starCenter = Offset(size.width - 3.5, 3.0);
      _star(
        canvas,
        starCenter,
        2.8 + 4.8 * twinkle,
        const Color(0xffffe699).withValues(alpha: 0.45 + 0.55 * twinkle),
      );
      _star(
        canvas,
        starCenter,
        1.6 + 2.8 * twinkle,
        const Color(0xfffffdf4).withValues(alpha: 0.60 + 0.40 * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SyncSparkleCuePainter old) =>
      old.t != t ||
      old.accent != accent ||
      old.borderRadius != borderRadius ||
      old.fillColor != fillColor ||
      old.drawBars != drawBars ||
      old.drawStar != drawStar;
}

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

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  late AchievementState _achievementState;
  CampusTask? _activeTask;
  CampusWeeklyClassSession? _activeWeeklyClass;
  bool _weeklyClassScheduled = false;
  bool _weeklyFestivalScheduled = false;
  bool _showingRoutineIntro = false;
  bool _inWeeklyPreEvent = false;
  int? _routineIntroShownWeek;
  Timer? _routineIntroTimer;

  ApprovedCampusEvent? _pickWeeklyPreEvent({bool allowFallback = false}) {
    bool usable(ApprovedCampusEvent? event) =>
        event != null &&
        event
            .dialogueFor(run)
            .choices
            .any((choice) => choiceMeetsStatRequirements(run, choice));

    final scheduled = autoFestivalForWeek(run);
    if (usable(scheduled)) return scheduled;
    if (!allowFallback ||
        run.demo ||
        run.phase == CampusPhase.finale ||
        run.roguelikeCounters['autoFestivalShownWeek'] == run.totalWeekPlayed) {
      return null;
    }
    for (final family in const ['life', 'social']) {
      final candidate = selectApprovedCampusEvent(run, family);
      if (usable(candidate)) return candidate;
    }
    return null;
  }

  void _applyWeeklyPreEventState(ApprovedCampusEvent festival) {
    final sceneKey = festival.sceneKeyFor(run);
    final dialogue = festival.dialogueFor(run);
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    recordApprovedCampusVisit(run, festival, 'life', sceneKey);
    _busy = true;
    _showingRoutineIntro = false;
    _inWeeklyPreEvent = true;
    _activeWeeklyClass = null;
    _eventSettlement = null;
    _settledEventRun = null;
    _pendingActionId = 'life';
    _pendingEventId = null;
    _pendingTaskCardId = null;
    _pendingForceDialogue = false;
    _activeSceneOccurrence =
        run.sceneSeenCount(festival.id).clamp(1, 1 << 30);
    _dialogue = dialogue;
    _activeTask = CampusTask(
      sceneKey,
      festival.title,
      festival.body,
      'life',
      1,
      1,
      sceneSource: sceneKey,
    );
  }

  void _enterWeeklyRoutineFromIntro() {
    _routineIntroTimer?.cancel();
    if (!mounted) return;
    if (CampusWeeklyClassEngine.needsClass(run)) {
      setState(() {
        _showingRoutineIntro = false;
        _inWeeklyPreEvent = false;
        _eventSettlement = null;
        _settledEventRun = null;
        _applyWeeklyClassState();
      });
      return;
    }
    final preEvent = _pickWeeklyPreEvent(allowFallback: true);
    if (preEvent != null) {
      setState(() => _applyWeeklyPreEventState(preEvent));
      return;
    }
    setState(() => _showingRoutineIntro = false);
  }

  void _openWeeklyRoutineIntroOrClass() {
    if (_showingRoutineIntro) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced || _routineIntroShownWeek == run.totalWeekPlayed) {
      setState(() {
        _showingRoutineIntro = false;
        _inWeeklyPreEvent = false;
        _eventSettlement = null;
        _settledEventRun = null;
        _applyWeeklyClassState();
      });
      return;
    }
    _routineIntroTimer?.cancel();
    setState(() {
      _routineIntroShownWeek = run.totalWeekPlayed;
      _showingRoutineIntro = true;
    });
    _routineIntroTimer = Timer(
      const Duration(milliseconds: 1650),
      _enterWeeklyRoutineFromIntro,
    );
  }

  bool _chainNextWeeklyRoutine() {
    if (CampusWeeklyClassEngine.needsClass(run)) {
      setState(() {
        _afterEvent = null;
        _eventSettlement = null;
        _settledEventRun = null;
        _inWeeklyPreEvent = false;
        _applyWeeklyClassState();
      });
      return true;
    }
    final preEvent = _pickWeeklyPreEvent(allowFallback: true);
    if (preEvent != null) {
      setState(() {
        _afterEvent = null;
        _applyWeeklyPreEventState(preEvent);
      });
      return true;
    }
    return false;
  }

  Widget _buildWeeklyRoutineIntro() {
    final courses = CampusWeeklyClassEngine.majorCourses(run)
        .map(courseCode)
        .join(' · ');
    final preEvent = _pickWeeklyPreEvent(allowFallback: true);
    return CampusWeeklyRoutineIntroCard(
      week: run.totalWeekPlayed,
      courseCodes: courses,
      preEventTitle: preEvent == null
          ? null
          : context.choose(preEvent.title.$1, preEvent.title.$2),
      onEnter: _enterWeeklyRoutineFromIntro,
    );
  }

  Widget _energyGuideBullets(BuildContext context, {bool showHint = false}) {
    final cap = CampusRoguelikeEngine.energyMaxForRun(run);
    const floor = CampusRoguelikeEngine.exhaustedRecoveryFloor;
    final items = [
      (
        context.choose('Action cost', '行动消耗'),
        context.choose(
          'Study, research, and work cost 18–20 energy; light activities cost 12, and meals restore energy.',
          '学习、科研与打工消耗 18–20 精力；轻活动消耗 12，吃饭可恢复精力。',
        ),
      ),
      (
        context.choose('Return to dorm', '回宿舍休整'),
        context.choose(
          'Rest after ≤1 action to refill to $cap with +15% spark on your next 2 actions; after 2+ actions, you recover part of your energy.',
          '本周行动 ≤1 次早休可回满 $cap 并获前 2 次火花 +15%；行动 2 次以上则按剩余精力部分恢复。',
        ),
      ),
      (
        context.choose('Running out of energy', '精力耗尽'),
        context.choose(
          'You can still finish a key event when low, but hitting 0 ends the week right away and resets next week to 50% of cap (floor $floor).',
          '低精力时仍可强行完成关键事件，但归零会直接结束本周，下周只恢复上限的 50%（保底 $floor）。',
        ),
      ),
      (
        context.choose('Spark', '火花'),
        context.choose(
          'At Energy ≥ 25, Spark can trigger on every study / research / social / life / work action. Recent tasks / early rest / miss streaks raise its chance',
          '火花对所有学习 / 科研 / 社交 / 生活 / 打工行动生效（精力 < 25 反而触发 +10% 残血加成）；跨周连击、早休、装备词条联动可进一步放大收益与返还精力。',
        ),
      ),
      (
        context.choose('Activity tab dots', '活动标签圆点'),
        context.choose(
          'A colored dot on an activity tab means there is a "Due this week" event waiting inside that category',
          '活动标签旁出现彩色小圆点时，表示该分类下有「本周截止 / Due this week」的限时事件',
        ),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 5, right: 6),
                child: Icon(Icons.circle, size: 5, color: energyAccent),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      items[i].$1,
                      style: const TextStyle(
                        color: gameInk,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[i].$2,
                      style: const TextStyle(
                        color: softInk,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (showHint) ...[
          const SizedBox(height: 10),
          Text(
            context.choose(
              'Tap "?" at the top right anytime to reopen these tips.',
              '随时可点右上角「？」重新查看。',
            ),
            style: const TextStyle(color: softInk, fontSize: 11.5),
          ),
        ],
      ],
    );
  }

  void _showEnergyRulesDialog() {
    run.roguelikeCounters['energyGuideSeen'] = 1;
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('campus-energy-rules-dialog'),
        backgroundColor: panelInk,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: cardLine),
        ),
        title: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 18, color: energyAccent),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                dialog.choose('Energy / spark tips', '精力 / 火花小贴士'),
                style: campusHeading.copyWith(fontSize: 15),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: _energyGuideBullets(dialog, showHint: true),
        ),
        actions: [
          TextButton(
            key: const ValueKey('campus-energy-guide-dismiss'),
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(dialog.choose('Got it', '知道了')),
          ),
        ],
      ),
    );
  }

  Future<void> _quickSkipWeeklyClasses() async {
    if (_activeWeeklyClass == null || _settlingChoice || _eventSettled) return;
    setState(() => _settlingChoice = true);
    final dispatch = widget.onSettleAction;
    var latest = run;
    while (CampusWeeklyClassEngine.needsClass(latest)) {
      final notesCost =
          CampusWeeklyClassEngine.energyCost(latest, WeeklyClassBuff.notes);
      final buff = latest.energy >= notesCost
          ? WeeklyClassBuff.notes
          : WeeklyClassBuff.skip;
      final draft =
          dispatch == null ? latest : CampusRun.fromJson(latest.toJson());
      final saved = dispatch == null
          ? CampusWeeklyClassEngine.settle(draft, buff)
          : await dispatch(buff.choiceId, draft);
      if (!mounted) return;
      if (!saved) {
        setState(() => _settlingChoice = false);
        return;
      }
      latest = widget.readSettledRun?.call() ?? draft;
    }
    setState(() {
      _settlingChoice = false;
      _activeWeeklyClass = null;
      _activeTask = null;
      _dialogue = null;
      _eventSettlement = null;
      _settledEventRun = null;
      _busy = false;
    });
  }

  void _quickSkipStandaloneEvent() {
    if (_activeWeeklyClass != null || _settlingChoice || _eventSettled) return;
    final scene = _dialogue;
    if (scene != null &&
        scene.sceneId.startsWith('regular:') &&
        _activeSceneOccurrence > 1) {
      final affordable = scene.choices
          .where((c) =>
              choiceMeetsStatRequirements(run, c) && _canAffordMealChoice(c))
          .toList();
      if (affordable.isNotEmpty) {
        final safe =
            affordable.where((c) => !c.isRisky).firstOrNull ?? affordable.first;
        unawaited(_applyChoice(safe, false));
        return;
      }
    }
    if (_activeWeeklyClass != null || _settlingChoice || _eventSettled) return;
    final wasWeeklyPreEvent = _inWeeklyPreEvent;
    setState(() {
      _activeTask = null;
      _dialogue = null;
      _inWeeklyPreEvent = false;
      _pendingActionId = null;
      _pendingEventId = null;
      _pendingTaskCardId = null;
      _pendingForceDialogue = false;
      _eventSettlement = null;
      _settledEventRun = null;
      _afterEvent = null;
      _busy = false;
    });
    if (wasWeeklyPreEvent && !CampusWeeklyClassEngine.needsClass(run)) {
      unawaited(_weekNotices.dailyEventsPhase(context, run.totalWeekPlayed));
    }
    _scheduleWeekendShopPrompt();
  }

  bool get _weekendBlocksEntry => _weekendPromptScheduled ||
      (run.roguelikeCounters['weekendShopPromptPending'] == 1 &&
          _failedWeekend != (run.totalWeekPlayed, run.phase));

  bool get _canOpenWeeklyClass =>
      _selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _activeTask == null &&
      !_showingRoutineIntro &&
      CampusWeeklyClassEngine.needsClass(run);

  ApprovedCampusEvent? get _availableFestival {
    final event = autoFestivalForWeek(run);
    if (event == null) return null;
    return event
            .dialogueFor(run)
            .choices
            .any((choice) => choiceMeetsStatRequirements(run, choice))
        ? event
        : null;
  }

  bool get _canOpenWeeklyFestival =>
      _selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _activeTask == null &&
      !CampusWeeklyClassEngine.needsClass(run) &&
      !_courseSelectionRequired &&
      _availableFestival != null;

  void _scheduleWeeklyFestival() {
    if (_weeklyFestivalScheduled || !_canOpenWeeklyFestival) return;
    _weeklyFestivalScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weeklyFestivalScheduled = false;
      if (!mounted || !_canOpenWeeklyFestival) return;
      final festival = _availableFestival;
      if (festival == null) return;
      final sceneKey = festival.sceneKeyFor(run);
      final dialogue = festival.dialogueFor(run);
      run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
      _inWeeklyPreEvent = true;
      recordApprovedCampusVisit(run, festival, 'life', sceneKey);
      setState(() {
        _busy = true;
        _pendingActionId = 'life';
        _pendingEventId = null;
        _pendingTaskCardId = null;
        _pendingForceDialogue = false;
        _activeSceneOccurrence =
            run.sceneSeenCount(festival.id).clamp(1, 1 << 30);
        _dialogue = dialogue;
        _activeTask = CampusTask(
          sceneKey,
          festival.title,
          festival.body,
          'life',
          1,
          1,
          sceneSource: sceneKey,
        );
      });
    });
  }

  void _applyWeeklyClassState() {
    final session = CampusWeeklyClassEngine.buildSession(run);
    _busy = true;
    _activeWeeklyClass = session;
    _dialogue = session.dialogue;
    _activeSceneOccurrence = run.sceneSeenCount(
            CampusWeeklyClassEngine.sceneKey(session.courseId)) +
        1;
    _activeTask = CampusTask(
      session.dialogue.sceneId,
      session.title,
      ('', ''),
      'academic',
      1,
      1,
      course: session.courseId,
    );
  }

  void _scheduleWeeklyClass() {
    if (_weeklyClassScheduled || !_canOpenWeeklyClass) return;
    _weeklyClassScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weeklyClassScheduled = false;
      if (!mounted || !_canOpenWeeklyClass) return;
      _openWeeklyRoutineIntroOrClass();
    });
  }

  DialogueScene? _dialogue;
  int _activityAmbientCue = 0;
  bool _settlingChoice = false;
  CampusDialogueSettlement? _eventSettlement;
  bool get _eventSettled => _eventSettlement != null;
  CampusRun? _settledEventRun;
  VoidCallback? _afterEvent;
  String? _pendingActionId;
  String? _pendingEventId;
  int? _pendingTaskCardId;
  int? _choosingMealForTask;



  bool _pendingForceDialogue = false;
  int _activeSceneOccurrence = 1;
  bool _busy = false;
  String? _armedOptionKey;
  String _selectedActivityArea = 'meal';
  bool _backpackOpen = false;
  double? _backpackHandleTop;
  String? _armedBackpackItemId;
  DateTime? _armedAt;
  int _scrollDisarmToken = 0;

  String _optionKey(_RoguelikeActionOption option) =>
      '${run.totalWeekPlayed}|${option.actionId}|${option.sceneSource}|'
      '${option.eventId}|${option.forceDialogue}';

  void _armOrEnter(_RoguelikeActionOption option, VoidCallback onEnter) {
    if (_busy || _weekendPromptScheduled) return;
    final key = _optionKey(option);
    if (_armedOptionKey != key) {
      setState(() {
        _armedOptionKey = key;
        _armedAt = DateTime.now();
      });
      return;
    }
    if (_armedAt != null &&
        DateTime.now().difference(_armedAt!) <
            const Duration(milliseconds: 150)) {
      return;
    }
    setState(() {
      _armedOptionKey = null;
      _armedAt = null;
    });
    onEnter();
  }

  final _mealFold = ExpansibleController();
  final Map<String, bool> _expandedActionFolds = {};
  final _mealHeading = GlobalKey();
  bool _weekendPromptScheduled = false;
  final _weekNotices = CampusWeekNotices();
  int? _weekToWelcome;
  String? _justMet;
  (int, CampusPhase)? _failedWeekend;

  @override
  void dispose() {
    _routineIntroTimer?.cancel();

    _mealFold.dispose();
    _weekNotices.dispose();
    super.dispose();
  }

  late CampusTab _selectedTab;
  bool _peopleInviteExpanded = false;
  final Map<CampusTab, bool> _hudStatsExpanded = {
    for (final tab in CampusTab.values) tab: true,
  };
  int _previousTabIndex = 0;
  bool _showNextWeekInShop = false;
  bool _editingCourses = false;

  bool get _courseSelectionRequired => run.courseSelectionOpen;

  CampusRun get run => widget.run;
  int get _actionSlot => run.roguelikeCounters['actionSlot'] ?? 1;

  @override
  void initState() {
    super.initState();
    _achievementState = AchievementState.fromJson(widget.achievementStateJson);
    _selectedTab = widget.initialTab ??
        (_courseSelectionRequired ? CampusTab.courses : CampusTab.campus);
    _editingCourses = widget.editCoursesOnOpen && run.canEditCurrentCourses;
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      _applyWeeklyClassState();
    }
    _scheduleWeekendShopPrompt();
  }

  @override
  void didUpdateWidget(covariant CampusRoguelikeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.achievementStateJson != widget.achievementStateJson) {
      _achievementState =
          AchievementState.fromJson(widget.achievementStateJson);
    }
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      _applyWeeklyClassState();
    }
    _scheduleWeekendShopPrompt();
  }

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
    if (latest.isNotEmpty) {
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
    setState(() {
      _weekendPromptScheduled = false;
      _failedWeekend = saved ? null : (run.totalWeekPlayed, run.phase);
      if (saved && run.phase != CampusPhase.finale) {
        final nextTab = _courseSelectionRequired
            ? CampusTab.courses
            : CampusTab.shop;
        _previousTabIndex = _selectedTab.index;
        _selectedTab = nextTab;
        if (nextTab == CampusTab.shop) {
          _showNextWeekInShop = true;
        }
      }
    });
    if (saved && run.phase != CampusPhase.finale) _scheduleWeeklyClass();
  }

  List<_RoguelikeActionOption> _baseActions(BuildContext context) {
    final courseId = run.enrolledCourseIds.firstOrNull ??
        majorPack(run.majorId).coreCourseIds.first;
    return [
      (
        actionId: 'class',
        title: courseCode(courseId),
        detail:
            context.choose('Practice problems for this week', '刷习题 / 巩固本周内容'),
        icon: Icons.menu_book_outlined,
        sceneSource: 'gcc',
        color: seafoam,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'research',
        title: context.choose('Research / Projects', '科研 / 项目'),
        detail: context.choose('Check cluster queue / runs', '连服务器看队列 / 实验进度'),
        icon: Icons.science_outlined,
        sceneSource: 'lab',
        color: sky,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'social',
        title: context.choose('Social / Romance', '邀约 / 心动'),
        detail: context.choose('Meals / chats / bonds', '约饭 / 聊天 / 关系进展'),
        icon: Icons.volunteer_activism_rounded,
        sceneSource: 'peerMeal',
        color: const Color(0xff943d42),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Clubs and societies', '社团活动'),
        detail: context.choose('View this week\'s club activity', '查看本周社团活动详情'),
        icon: Icons.groups_2_outlined,
        sceneSource: 'expo',
        color: const Color(0xff168a78),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'life',
        title: context.choose('Take a walk around campus', '出去走走'),
        detail: context.choose('Step out for fresh air', '放下课表 / 出门透气'),
        icon: Icons.park_outlined,
        sceneSource: 'baySunset',
        color: const Color(0xff9c5a18),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'work',
        title: context.choose('Student Worker', 'Student Worker'),
        detail: context.choose(
            'DNAS / Library / Humanities Research Center / Career Services shifts',
            'DNAS / 图书馆 / 人文研究中心 / Career Services 行政 / 科研辅助岗'),
        icon: Icons.payments_outlined,
        sceneSource: 'fair',
        color: moneyAccent,
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'rest',
        title: context.choose('Return to dorm', '回宿舍休整'),
        detail: CampusRoguelikeEngine.isDeepRestEligible(run)
            ? context.choose(
                'Ends this week · ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} action taken: full cap (${CampusRoguelikeEngine.energyMaxForRun(run)}) + next 2 spark +15%',
                '结束本周 · 本周仅行动 ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} 次，下周回满上限（${CampusRoguelikeEngine.energyMaxForRun(run)}）且前 2 次火花 +15%')
            : context.choose(
                'Ends this week · ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} actions taken: recover to ${CampusRoguelikeEngine.restEnergyPreview(run)} (≤ ${CampusRoguelikeEngine.deepRestMaxActions} action for full cap)',
                '结束本周 · 本周已行动 ${CampusRoguelikeEngine.actionsTakenThisWeek(run)} 次，下周恢复至 ${CampusRoguelikeEngine.restEnergyPreview(run)}（本周 ≤ ${CampusRoguelikeEngine.deepRestMaxActions} 次行动可回满上限）'),
        icon: Icons.bedtime_outlined,
        sceneSource: 'rest',
        color: energyMint,
        eventId: null,
        forceDialogue: false,
      ),
    ];
  }

  List<_RoguelikeActionOption> _socialActions(BuildContext context) => [
        (
          actionId: 'meal',
          title: context.choose('Breakfast before class', '早八前的早餐'),
          detail: context.choose('Breakfast / iced coffee', '吃早饭 / 带冰美式'),
          icon: Icons.coffee_outlined,
          sceneSource: 'campusBreakfast',
          color: seafoam,
          eventId: null,
          forceDialogue: false,
        ),
        (
          actionId: 'meal',
          title: context.choose('Canteen meal', '食堂简餐'),
          detail: context.choose('Hot meal / milk tea', '吃热饭 / 顺路买奶茶'),
          icon: Icons.ramen_dining_outlined,
          sceneSource: 'noodlePickup',
          color: seafoam,
          eventId: null,
          forceDialogue: false,
        ),
        (
          actionId: 'meal',
          title: context.choose('Dinner with friends at Dayu Bay', '约朋友去大渔湾吃饭'),
          detail:
              context.choose('Share a table with a friend', '在大渔湾餐厅和同学拼桌聊天'),
          icon: Icons.people_outline_rounded,
          sceneSource: 'peerMeal',
          color: seafoam,
          eventId: null,
          forceDialogue: false,
        ),
        if (run.crushTargets.isNotEmpty)
          (
            actionId: 'meal',
            title: context.choose('Invite your crush', '邀约心动对象'),
            detail:
                context.choose('Ask them for a walk / drink', '约对方散步 / 喝杯东西'),
            icon: Icons.favorite_outline_rounded,
            sceneSource: 'dateMeet',
            color: const Color(0xff943d42),
            eventId: null,
            forceDialogue: false,
          ),
      ];

  List<_RoguelikeActionOption> _readyStoryActions(BuildContext context) {
    final candidates = [
      ..._baseActions(context),
      ..._socialActions(context),
    ];
    final ready = <_RoguelikeActionOption>[];
    final seenScenes = <String>{};
    for (final candidate in candidates) {
      final previewRun = CampusRun.fromJson(run.toJson());
      final scene = resolvePostAnimationDialogue(
        previewRun,
        candidate.actionId,
        sceneSource: candidate.sceneSource,
        forceIfOpportunity: true,
      );
      final isKeyScene = scene.sceneId.startsWith('if_') ||
          scene.sceneId.startsWith('network_milestone:');
      if (!isKeyScene || !seenScenes.add(scene.sceneId)) continue;
      final lines = context.isChinese ? scene.linesZh : scene.linesEn;
      ready.add((
        actionId: candidate.actionId,
        title: context.choose(scene.speakerNameEn, scene.speakerNameZh),
        detail: lines.isEmpty ? candidate.detail : lines.last,
        icon: Icons.notification_important_outlined,
        sceneSource: candidate.sceneSource,
        color: energyAccent,
        eventId: null,
        forceDialogue: true,
      ));
      if (ready.length == 2) break;
    }
    return ready;
  }

  _RoguelikeActionOption _eventOption(
    CampusExtraEvent extra, {
    bool isMajor = false,
  }) =>
      (
        actionId: extra.actionId,
        title: _say(context, extra.titleFor(run)),
        detail: _say(context, extra.introFor(run)),
        icon: switch (extra.actionId) {
          'class' => CampusStatMark.academic.icon,
          'research' => CampusStatMark.tech.icon,
          'social' => CampusStatMark.social.icon,
          'meal' || 'rest' => Icons.ramen_dining_outlined,
          'club' => Icons.groups_2_outlined,
          'work' => CampusStatMark.money.icon,
          _ => Icons.event_note_outlined,
        },
        sceneSource: extra.sceneSource,
        color: _actionColor(extra.actionId),
        eventId: extra.id,
        forceDialogue: false,
      );

  Color _actionColor(String actionId) => switch (actionId) {
        'class' => seafoam,
        'research' => sky,
        'social' => alert,
        'meal' || 'rest' => energyAccent,
        'club' => const Color(0xff168a78),
        'life' || 'weekly-campus-outings' => const Color(0xff9c5a18),
        'work' => moneyAccent,
        _ => seafoam,
      };

  CampusActivityTag _activityTagForOption(_RoguelikeActionOption option) {
    final isMajor = option.eventId != null &&
        campusMajorProjectsForDirection(run, option.actionId)
            .any((event) => event.id == option.eventId);
    final isScenery = campusOutingChoice(option.sceneSource) != null ||
        campusRotatingOuting(option.sceneSource) != null;
    return campusActivityTagFor(
      actionId: option.actionId,
      sceneSource: option.sceneSource,
      isMajor: isMajor,
      isUrgent: option.eventId != null && !isMajor,
      isScenery: isScenery,
      isStory: option.forceDialogue,
    );
  }

  _RoguelikeActionOption? _taskBoardAction(String actionId) {
    final candidates = [
      ..._baseActions(context),
      ..._socialActions(context),
    ];
    final matching = candidates
        .where((candidate) =>
            candidate.actionId == actionId ||
            campusActivityDomainFor(candidate.actionId,
                    sceneSource: candidate.sceneSource) ==
                campusActivityDomainFor(actionId))
        .toList();
    if (matching.isEmpty) return null;
    return matching.firstWhere(
      (candidate) => actionId == 'meal' && candidate.sceneSource == 'peerMeal',
      orElse: () => matching.first,
    );
  }

  void _startTaskCard(CampusTaskCard card) {
    if (card.requiresUnlock && !card.unlocked) return;
    if (card.actionId == 'meal') {
      if (_busy || _weekendPromptScheduled) return;
      final meals = _socialActions(context)
          .where((o) => o.sceneSource != 'dateMeet')
          .toList();
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: panelInk,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: cardLine),
          ),
          title: Text(
            dialog.choose('Choose a meal', '选择一顿饭'),
            style: campusHeading.copyWith(fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final meal in meals)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: Icon(meal.icon, color: const Color(0xffc38627)),
                      title: Text(meal.title, style: campusAction),
                      subtitle: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _mealPrice(meal.actionId, meal.sceneSource) > 0
                                ? '−¥${_mealPrice(meal.actionId, meal.sceneSource)} · '
                                : dialog.choose('No recovery · ', '不回精力 · '),
                            style:
                                const TextStyle(color: softInk, fontSize: 12),
                          ),
                          const Icon(Icons.bolt_rounded,
                              size: 13.5, color: energyAccent),
                          Text(
                            _mealPrice(meal.actionId, meal.sceneSource) > 0
                                ? '+$_mealRecoveryPreview'
                                : '−${CampusRoguelikeEngine.actionEnergyCost(run, meal.actionId, meal: CampusRecoveryMeal.forSource(meal.sceneSource))}',
                            style: const TextStyle(
                                color: energyAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      enabled: run.money >=
                          _mealPrice(meal.actionId, meal.sceneSource),
                      onTap: () {
                        Navigator.of(dialog).pop();
                        _startAction(meal, taskCardId: card.id);
                      },
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: Text(dialog.choose('Cancel', '取消')),
            ),
          ],
        ),
      );
      return;
    }
    final option = _taskBoardAction(card.actionId);
    if (option != null) _startAction(option, taskCardId: card.id);
  }

  DialogueScene _resolveOptionScene(_RoguelikeActionOption selected) {
    final extra = campusExtraEventsById[selected.eventId];
    final previewRun = CampusRun.fromJson(run.toJson());
    return extra?.dialogueFor(previewRun) ??
        resolvePostAnimationDialogue(
          previewRun,
          selected.actionId,
          sceneSource: selected.sceneSource,
          forceIfOpportunity: selected.forceDialogue,
          suppressStoryMilestone: !selected.forceDialogue,
          allowApproved: selected.eventId == null &&
              _mealPrice(selected.actionId, selected.sceneSource) == 0,
        );
  }

  Future<void> _startAction(
    _RoguelikeActionOption selected, {
    int? taskCardId,
  }) async {
    if (_busy || _weekendPromptScheduled) return;
    // Resolving a scene can update route progress. Use a copy until confirmed.
    final scene = _resolveOptionScene(selected);
    final approved = approvedCampusEventsById[scene.sceneId];
    final sceneKey = approved?.sceneKeyFor(run);
    if (approved != null && sceneKey != null) {
      if (run.roguelikeCounters['approvedOpenedWeek:${approved.id}'] !=
          run.totalWeekPlayed) {
        final persist = widget.onDiscoverScene;
        if (persist == null) {
          recordApprovedCampusVisit(run, approved, selected.actionId, sceneKey);
        } else {
          setState(() => _busy = true);
          final saved = await persist(selected.actionId, selected.sceneSource,
              approved.id, sceneKey, run.totalWeekPlayed);
          if (!mounted) return;
          if (!saved) {
            setState(() => _busy = false);
            return;
          }
        }
      }
    }
    final seenRun = widget.readSettledRun?.call() ?? run;
    setState(() {
      _busy = true;
      _armedOptionKey = null;
      _pendingActionId = selected.actionId;
      _pendingEventId = selected.eventId;
      _pendingTaskCardId = taskCardId;
      _choosingMealForTask = null;
      _pendingForceDialogue = selected.forceDialogue;
      _activeSceneOccurrence = approved == null
          ? run.sceneSeenCount(selected.eventId ?? selected.sceneSource) + 1
          : seenRun.sceneSeenCount(approved.id).clamp(1, 1 << 30);
      final displayScene =
          approved == null ? campusEventDisplayDialogue(scene) : scene;
      _dialogue = displayScene;
      _activeTask = CampusTask(
        sceneKey ?? selected.eventId ?? selected.sceneSource,
        approved?.title ?? (selected.title, selected.title),
        approved?.bodyFor(run) ??
            (
              displayScene.linesEn.firstOrNull ?? selected.detail,
              displayScene.linesZh.firstOrNull ?? selected.detail
            ),
        switch (selected.actionId) {
          'class' => 'academic',
          'research' => 'research',
          _ => 'life',
        },
        1,
        1,
        sceneSource: sceneKey ?? selected.sceneSource,
      );
    });
  }

  int _mealPrice(String actionId, String? source) => actionId == 'meal'
      ? CampusRoguelikeEngine.recoveryMealPrice(
          run, CampusRecoveryMeal.forSource(source))
      : 0;

  int get _mealRecoveryPreview =>
      (CampusRoguelikeEngine.energyMaxForRun(run) - run.energy)
          .clamp(0, CampusRoguelikeEngine.mealRecoveryEnergy);

  int _activeMealPrice() =>
      _mealPrice(_pendingActionId ?? '', _activeTask?.sceneSource);

  bool _canAffordMealChoice(DialogueChoice choice) {
    final price = _activeMealPrice();
    return run.money >= price + dialogueChoiceMoneyCost(run, choice);
  }

  static const _recoveryChatter = [
    (
      'Meal buddy',
      '饭搭子',
      'Class left me dizzy—want to get something hot to eat first?',
      '“刚下课头都昏了，走，先去吃口热饭缓一缓？”'
    ),
    (
      'Roommate',
      '室友',
      'You can barely keep your eyes open—grab a bite or head back to rest',
      '“我看你眼皮都快打架了，先去吃口饭，或者干脆回宿舍歇着吧”'
    ),
    (
      'Seatmate',
      '同桌',
      'Don’t push it—get a bite at the canteen so you have energy later',
      '“别硬撑了，先去食堂垫一口，待会儿才有力气”'
    ),
    (
      'Lab partner',
      '实验室搭档',
      'Let’s pause—get something to eat or head back to the dorm early',
      '“这轮先停一停，去吃顿饭或者早点回宿舍休整一下”'
    ),
  ];

  Widget _recoveryPanel(_RoguelikeActionOption rest) {
    final quote = _recoveryChatter[
        (run.totalWeekPlayed + _actionSlot - 2) % _recoveryChatter.length];
    final low = run.energy <= CampusRoguelikeEngine.mealRecoveryHintThreshold;
    final meals = _socialActions(context)
        .where((o) => o.sceneSource != 'dateMeet')
        .toList();
    return Column(
      key: const ValueKey('campus-recovery-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (low)
          Padding(
            key: const ValueKey('campus-low-energy-chatter'),
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              context.choose(
                  run.energy < CampusRoguelikeEngine.heavyActionEnergyCost
                      ? '${quote.$1}: ${quote.$3} · Can still finish an event; draining energy ends the week'
                      : '${quote.$1}: ${quote.$3}',
                  run.energy < CampusRoguelikeEngine.heavyActionEnergyCost
                      ? '${quote.$2}：${quote.$4} · 仍可强行完成事件，精力耗尽自动结束本周'
                      : '${quote.$2}：${quote.$4}'),
              style:
                  const TextStyle(color: softInk, fontSize: 11.5, height: 1.3),
            ),
          ),
        Panel(
          key: const ValueKey('campus-action-group-meal'),
          color: panelInk,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final meal in meals)
                _recoveryChoice(meal, onChoose: () {
                  final taskId = _choosingMealForTask;
                  final canUseTask = CampusRecoveryMeal.forSource(
                              meal.sceneSource) !=
                          CampusRecoveryMeal.other &&
                      taskId != null &&
                      CampusTaskBoardEngine.cardForAction(run, taskId, 'meal') !=
                          null;
                  _startAction(meal, taskCardId: canUseTask ? taskId : null);
                }),
              _recoveryChoice(rest, onChoose: () => _startAction(rest)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recoveryChoice(_RoguelikeActionOption option,
      {required VoidCallback onChoose}) {
    final isRest = option.actionId == 'rest';
    final earlyRestEligible = isRest &&
        CampusRoguelikeEngine.actionsTakenThisWeek(run) <=
            CampusRoguelikeEngine.deepRestMaxActions;
    final meal = CampusRecoveryMeal.forSource(option.sceneSource);
    final mealsUsed = CampusRoguelikeEngine.recoveryMealsUsed(run);
    const mealLimit = CampusRoguelikeEngine.weeklyRecoveryMeals;
    final recoveryQuotaUsed =
        !isRest && meal != CampusRecoveryMeal.other && mealsUsed >= mealLimit;
    final mealLimitReached = mealsUsed < 0 &&
        !isRest && meal != CampusRecoveryMeal.other && mealsUsed >= mealLimit;
    final price = _mealPrice(option.actionId, option.sceneSource);
    final energyCost = isRest
        ? 0
        : CampusRoguelikeEngine.actionEnergyCost(run, option.actionId,
            meal: meal);
    final restEnergy =
        isRest ? CampusRoguelikeEngine.restEnergyPreview(run) : 0;
    final restFills =
        isRest && restEnergy >= CampusRoguelikeEngine.energyMaxForRun(run);
    final gain = isRest
        ? (restEnergy - run.energy).clamp(0, restEnergy)
        : price > 0
            ? _mealRecoveryPreview
            : 0;
    final energyLabel = restFills
        ? context.choose('Full', '回满')
        : gain > 0
            ? '+$gain'
            : energyCost > 0
                ? '−$energyCost'
                : null;
    final key = isRest ? 'rest' : 'meal-${option.sceneSource}';
    final armed = _armedOptionKey == _optionKey(option) &&
        !_busy &&
        !_weekendPromptScheduled &&
        !mealLimitReached &&
        run.money >= price;
    final canEnter = !_busy &&
        !_weekendPromptScheduled &&
        !mealLimitReached &&
        run.money >= price;
    final subtitleWidget = mealLimitReached
        ? Text(
            context.choose(
                'Weekly recovery uses reached ($mealsUsed/$mealLimit)',
                '本周恢复次数已用完（$mealsUsed/$mealLimit）'),
            style: const TextStyle(color: softInk, fontSize: 11.5),
          )
        : energyLabel == null && price == 0 && !isRest
            ? null
            : Wrap(
                spacing: 10,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (isRest)
                    Text(
                      context.choose('Ends this week', '直接结束本周'),
                      style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600),
                    ),
                  if (energyLabel != null)
                    Semantics(
                      label: context.choose(
                          'Energy $energyLabel', '精力 $energyLabel'),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bolt_rounded,
                              size: 14.5, color: energyAccent),
                          Text(energyLabel,
                              style: const TextStyle(
                                  color: energyAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  if (price > 0)
                    Text('−¥$price',
                        style: const TextStyle(
                            color: moneyAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  if (recoveryQuotaUsed)
                    Text(
                      context.choose(
                        'Weekly recovery used ($mealsUsed/$mealLimit) · no recovery',
                        '本周补给已用完（$mealsUsed/$mealLimit）· 不回精力',
                      ),
                      style: const TextStyle(color: softInk, fontSize: 11.5),
                    ),
                  if (earlyRestEligible)
                    Semantics(
                      label: context.choose(
                        'Well Rested, next 2 actions Spark plus 15 percent',
                        '精神饱满，下周前 2 次行动火花加 15%',
                      ),
                      excludeSemantics: true,
                      child: Text(
                        context.choose(
                          '✨ Next 2 Spark +15%',
                          '✨ 下周前2次火花+15%',
                        ),
                        key: const ValueKey('campus-early-rest-spark-bonus'),
                        style: const TextStyle(
                          color: moneyAccent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              );
    final armedFill = Color.lerp(panelInk, energyAccent, .14)!;
    return Material(
      key: ValueKey('weekly-action-card-$key'),
      color: armed ? armedFill : Colors.transparent,
      child: InkWell(
        onTap: canEnter ? () => _armOrEnter(option, onChoose) : null,
        child: Opacity(
          opacity: canEnter ? 1.0 : 0.48,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: cardLine.withValues(alpha: .55),
                  width: .7,
                ),
              ),
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 7,
                  bottom: 7,
                  width: armed ? 4.5 : 3.5,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(
                                energyAccent, const Color(0xffffe28a), .38)!,
                            energyAccent,
                            Color.lerp(energyAccent, eventGold, .28)!,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Semantics(
                    selected: armed,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 9),
                      child: Row(
                        children: [
                          Icon(option.icon, color: energyAccent, size: 23),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(option.title, style: campusAction),
                                if (subtitleWidget != null) ...[
                                  const SizedBox(height: 3),
                                  subtitleWidget,
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          armed
                              ? const _EnterActionHint(color: energyAccent)
                              : const Icon(Icons.chevron_right_rounded,
                                  size: 20, color: energyAccent),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _listEnergyLabel(BuildContext context, String id) {
    if (id == 'meal') return context.choose('Choose a meal', '展开选用餐方式');
    final source = _taskBoardAction(id)?.sceneSource;
    final energy = CampusRoguelikeEngine.actionEnergyCost(run, id,
        meal: CampusRecoveryMeal.forSource(source));
    final price = _mealPrice(id, source);
    return [
      if (energy > 0) 'BOLT:−$energy',
      if (price > 0) ...[
        if (_mealRecoveryPreview > 0) 'BOLT:+$_mealRecoveryPreview',
        '−¥$price',
      ],
    ].join(' · ');
  }

  List<({String label, Color color})> _formatActionCardPreview(
    CampusActionCardPreview preview, {
    bool hideMealRecoveryEnergy = false,
  }) =>
      [
        for (final entry in preview.deltas.entries)
          if (!(hideMealRecoveryEnergy &&
              entry.key == 'energy' &&
              entry.value.min > 0))
            if (entry.key == 'energy')
              (
                label: 'BOLT:${entry.value.format(entry.key)}',
                color: energyAccent,
              )
            else
              (
                label: 'ICON:${entry.key}:${entry.value.format(entry.key)}',
                color: campusStatInk(entry.key),
              ),
        if (preview.hasRisk)
          (
            label: 'ICON:chance:',
            color: softInk,
          ),
      ];

  List<({String label, Color color})> _actionPreviewStats(
    BuildContext context,
    String id, {
    String? sceneSource,
    DialogueScene? resolvedScene,
    bool hideMealRecoveryEnergy = false,
  }) =>
      _formatActionCardPreview(
        CampusStatPreviewEngine.previewActionCard(
          run,
          actionId: id,
          sceneSource: sceneSource,
          resolvedScene: resolvedScene,
        ),
        hideMealRecoveryEnergy: hideMealRecoveryEnergy,
      );

  CampusChoicePreview _choicePreview(DialogueChoice choice) {
    final buff = _activeWeeklyClass != null
        ? CampusWeeklyClassEngine.choiceFor(choice.choiceId)
        : null;
    final scene = _dialogue;
    if (scene == null) return const CampusChoicePreview();
    return CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      choice,
      actionId: _pendingActionId,
      sceneSource: _activeTask?.sceneSource,
      includeBaseAction: true,
      weeklyClassBuff: buff,
    );
  }

  List<String> _choiceCosts(BuildContext context, DialogueChoice choice) {
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (_activeWeeklyClass != null && buff != null) {
      final cost = CampusWeeklyClassEngine.energyCost(run, buff);
      final drop = CampusWeeklyClassEngine.dropPreview(run, buff);
      return [
        context.choose('−$cost Energy', '−$cost 精力'),
        context.choose(drop.$1, drop.$2),
      ];
    }
    final energy = (approvedCampusEventsById.containsKey(_dialogue?.sceneId)
            ? 0
            : CampusRoguelikeEngine.actionEnergyCost(
                run, _pendingActionId ?? 'rest',
                meal: CampusRecoveryMeal.forSource(_activeTask?.sceneSource))) +
        -(choice.statDeltas['energy'] ?? 0).clamp(-1000000, 0);
    final baseMealPrice = _activeMealPrice();
    final extraMoney = dialogueChoiceMoneyCost(run, choice);
    return [
      if (energy > 0) context.choose('−$energy Energy', '−$energy 精力'),
      if (energy > 0 && run.energy < energy)
        context.choose(
          'Drains energy · ends week',
          '精力耗尽自动结束本周',
        ),
      if (baseMealPrice + extraMoney > 0) '−¥${baseMealPrice + extraMoney}',
      if ((choice.statDeltas['academic'] ?? 0) < 0)
        context.choose('${choice.statDeltas['academic']} Academic',
            '${choice.statDeltas['academic']} 学业'),
      if ((choice.statDeltas['tech'] ?? 0) < 0)
        context.choose('${choice.statDeltas['tech']} Skill',
            '${choice.statDeltas['tech']} 技能'),
      if ((choice.statDeltas['social'] ?? 0) < 0)
        context.choose('${choice.statDeltas['social']} Social',
            '${choice.statDeltas['social']} 人际'),
    ];
  }

  void _closeEvent() {
    if (_settlingChoice || !_eventSettled) return;
    final after = _afterEvent;
    final completed = _eventSettled;
    final wasWeeklyClass = _activeWeeklyClass != null;
    final wasWeeklyPreEvent = _inWeeklyPreEvent;
    if (completed && wasWeeklyClass && !_courseSelectionRequired && _chainNextWeeklyRoutine()) {
      after?.call();
      return;
    }
    setState(() {
      _activeTask = null;
      _activeWeeklyClass = null;
      _dialogue = null;
      _inWeeklyPreEvent = false;
      _pendingActionId = null;
      _pendingEventId = null;
      _pendingTaskCardId = null;
      _pendingForceDialogue = false;
      _busy = false;
      _eventSettlement = null;
      _settledEventRun = null;
      _afterEvent = null;
      if (completed && _courseSelectionRequired) {
        _selectedTab = CampusTab.courses;
      }
    });
    after?.call();
    if ((wasWeeklyClass || wasWeeklyPreEvent) &&
        completed &&
        !CampusWeeklyClassEngine.needsClass(run)) {
      unawaited(_weekNotices.dailyEventsPhase(context, run.totalWeekPlayed));
    }
    _scheduleWeekendShopPrompt();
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

  Future<CampusDialogueSettlement?> _applyChoice(
    DialogueChoice choice,
    bool insightBoosted,
  ) async {
    if (_activeWeeklyClass != null) return _applyWeeklyClassChoice(choice);
    final scene = _dialogue;
    final actionId = _pendingActionId;
    final source = _activeTask?.sceneSource;
    if (scene == null ||
        actionId == null ||
        source == null ||
        _settlingChoice ||
        _eventSettled ||
        !_canAffordMealChoice(choice)) {
      return null;
    }
    setState(() => _settlingChoice = true);
    final previousRun = run;
    final before = _actionStats(previousRun);
    final previousWeek = previousRun.totalWeekPlayed;
    final previousPhase = previousRun.phase;
    final ownedBefore = previousRun.ownedItemIds.toSet();
    final stacksBefore = Map<String, int>.of(previousRun.consumables);
    final earningsBefore = previousRun.totalMoneyEarned;
    final sparksBefore =
        previousRun.roguelikeCounters['performanceexceptional'] ?? 0;
    final completedEventId = _pendingEventId;
    final eventWasCompleted = completedEventId != null &&
        previousRun.memories.contains('extraEvent:$completedEventId');
    final pendingEventBefore = completedEventId == null
        ? null
        : campusExtraEventsById[completedEventId]?.pendingFor(previousRun);
    final readSettledRun = widget.readSettledRun;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final dispatch = widget.onSettleAction;
    final draft = dispatch == null
        ? previousRun
        : CampusRun.fromJson(previousRun.toJson());
    final approved = approvedCampusEventsById[scene.sceneId];
    if (approved == null) draft.markSceneSeen(source);
    if (_pendingEventId case final eventId? when eventId != source) {
      draft.markSceneSeen(eventId);
    }
    final originalCounters =
        dispatch == null ? Map<String, int>.of(draft.roguelikeCounters) : null;
    final beforeChoice = _actionStats(draft);
    draft.roguelikeCounters['preDialogueEnergy'] = draft.energy;
    final sparkEligible = actionId != 'rest' && actionId != 'meal';
    final performance = sparkEligible
        ? CampusRoguelikeEngine.prepareActionPerformance(draft, actionId)
        : null;
    final sparkMultiplier =
        performance?.tier == RoguelikePerformanceTier.exceptional
            ? performance!.gainMultiplier
            : 1.0;
    if (_pendingEventId == null && approved == null) {
      resolvePostAnimationDialogue(
        draft,
        actionId,
        sceneSource: source,
        forceIfOpportunity: _pendingForceDialogue,
        suppressStoryMilestone: !_pendingForceDialogue,
        sparkMultiplier: sparkMultiplier,
      );
    }
    int linkedAffinity() {
      final id = choice.requiredContactId;
      return draft.socialNetwork[id]?.familiarityPoints ??
          draft.crushTargets[id]?.familiarityPoints ??
          0;
    }

    final affinityBefore = linkedAffinity();
    if (approved != null && !choiceMeetsStatRequirements(draft, choice)) {
      setState(() => _settlingChoice = false);
      return null;
    }
    final risk =
        resolveDialogueRisk(draft, choice, insightBoosted: insightBoosted);
    if (approved != null) {
      settleApprovedCampusOption(draft, approved, actionId, source, choice,
          earnedRewards:
              risk == null || risk.outcome == DialogueRiskOutcome.success,
          energyCap: CampusRoguelikeEngine.energyMaxForRun(draft),
          sparkMultiplier: sparkMultiplier);
      if (risk != null) {
        recordApprovedDialogueRisk(draft, choice, risk,
            researchAction: actionId == 'research');
      }
    } else {
      applyDialogueChoice(draft, scene, choice,
          riskResolution: risk,
          sparkMultiplier: sparkMultiplier,
          labMomentumConsumedByAction: actionId == 'research');
    }
    final earnedAffinity = linkedAffinity() - affinityBefore;
    final afterChoice = _actionStats(draft);
    final task = _activeTask;
    final contact = task == null
        ? null
        : _eventContact(draft, scene, campusSceneSpec(task));
    final extra = campusExtraEventsById[_pendingEventId];
    final episode = contact == null
        ? null
        : CampusRelationshipEpisode(
            id: 'encounter:${draft.totalWeekPlayed}:$_actionSlot:${scene.sceneId}',
            bond: contact.bond,
            contact: contact.name,
            title: approved?.title ??
                (extra == null
                    ? campusEncounterActionTitle(actionId)
                    : extra.titleFor(draft)),
            message: (scene.linesEn.join(' '), scene.linesZh.join(' ')),
            action: (choice.labelEn, choice.labelZh),
            success: (
              risk?.feedbackEn ?? choice.resultTextEn,
              risk?.feedbackZh ?? choice.resultTextZh
            ),
            affinity: switch (choice.choiceId) {
              'date_ask:dateMeet' => switch (risk?.outcome) {
                  DialogueRiskOutcome.success => 2,
                  DialogueRiskOutcome.miss => -1,
                  _ => 0,
                },
              _ when risk?.outcome == DialogueRiskOutcome.miss => 0,
              _ when approved != null => earnedAffinity,
              _ when earnedAffinity != 0 => earnedAffinity,
              _ => choice.contactDelta != 0
                  ? choice.contactDelta
                  : (choice.statDeltas['social'] ?? 0),
            },
            romanticOutcome: choice.choiceId != 'date_ask:dateMeet'
                ? null
                : switch (risk?.outcome) {
                    DialogueRiskOutcome.success => 'date',
                    DialogueRiskOutcome.miss => 'rejection',
                    _ => null,
                  },
          );
    final history = contact == null
        ? null
        : draft.studentHistory.putIfAbsent(contact.id, () => []);
    final firstMeeting =
        contact?.bond != CampusBond.mentor && (history?.isEmpty ?? false);
    final contactName = contact == null
        ? null
        : campusContactDisplayName(contact.name, context.isChinese);
    final added = episode != null &&
        history != null &&
        !history.any((entry) => entry.id == episode.id);
    if (added) history.add(episode);

    if (_pendingEventId case final eventId?) {
      completeCampusExtraEvent(draft, eventId,
          successful: risk?.outcome != DialogueRiskOutcome.miss);
      draft.roguelikeCounters.update(
        'randomEventHandledCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (actionId != 'meal' &&
        (const {
              'baySunset',
              'dayuwan_sunset_bike',
              'dayuwan_evening_ride',
              'ev_dayuwan_new_spot',
            }.contains(_pendingEventId ?? source) ||
            const {
              'outing:bayBoardGame',
              'outing:mammamiaPizza',
              'outing:goobneChicken',
            }.contains(approved?.id))) {
      draft.roguelikeCounters.update(
        'mealOutingCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (source == 'majorMixer' && approved == null) {
      draft.roguelikeCounters.update(
        'crossMajorCourseCount',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    if (actionId == 'meal') {
      draft.roguelikeCounters[CampusRecoveryMeal.pendingKey] =
          CampusRecoveryMeal.forSource(source).index;
    }
    if (_pendingTaskCardId case final taskCardId?) {
      draft.roguelikeCounters['pendingTaskCardId'] = taskCardId;
    }
    if (risk?.outcome == DialogueRiskOutcome.miss) {
      draft.roguelikeCounters['pendingActionFlipped'] = 1;
    }

    final saved = dispatch == null
        ? await widget.onAction(actionId)
        : await dispatch(actionId, draft);
    if (dispatch == null) {
      draft.roguelikeCounters
        ..remove('pendingTaskCardId')
        ..remove(CampusRecoveryMeal.pendingKey)
        ..remove(approvedCoreChoiceApplied)
        ..remove('pendingSparkRoll')
        ..remove('preDialogueEnergy');
    }
    if (!saved && dispatch == null) {
      previousRun.roguelikeCounters
        ..clear()
        ..addAll(originalCounters!);
      previousRun
        ..academic = before[0]
        ..tech = before[1]
        ..social = before[2]
        ..energy = before[3]
        ..money = before.last
        ..totalMoneyEarned = earningsBefore
        ..ownedItemIds = ownedBefore.toList()
        ..consumables = stacksBefore;
      if (completedEventId != null && !eventWasCompleted) {
        previousRun.memories.remove('extraEvent:$completedEventId');
      }
      if (pendingEventBefore != null &&
          !previousRun.pendingExtraEvents
              .any((pending) => pending.eventId == completedEventId)) {
        previousRun.pendingExtraEvents.add(pendingEventBefore);
      }
    }
    if (!saved && dispatch == null && added && contact != null) {
      history.remove(episode);
      if (history.isEmpty) previousRun.studentHistory.remove(contact.id);
    }
    if (!mounted) return null;
    if (!saved) {
      setState(() => _settlingChoice = false);
      return null;
    }
    final settled = readSettledRun?.call() ?? draft;
    final choiceChanges = _statChanges(beforeChoice, afterChoice);
    final choiceRecovery = risk?.outcome == DialogueRiskOutcome.miss
        ? 0
        : ((choiceChanges['energy'] ?? 0) - (choice.statDeltas['energy'] ?? 0))
            .clamp(0, choice.energyRecovery);
    if (choiceRecovery > 0) {
      final energy = (choiceChanges['energy'] ?? 0) - choiceRecovery;
      if (energy == 0) {
        choiceChanges.remove('energy');
      } else {
        choiceChanges['energy'] = energy;
      }
    }
    final after = _actionStats(settled);
    final actionChanges = _statChanges(afterChoice, after);
    final weekChanges = <String, int>{};
    if (previousWeek != settled.totalWeekPlayed ||
        previousPhase != settled.phase) {
      const energyIndex = 3;
      final energyCost = settled.roguelikeCounters['lastActionEnergyCost'] ?? 0;
      final recovery =
          after[energyIndex] - afterChoice[energyIndex] + energyCost;
      if (recovery != 0) weekChanges['energy'] = recovery;
      if (energyCost != 0) {
        actionChanges['energy'] = -energyCost;
      } else {
        actionChanges.remove('energy');
      }
      const moneyIndex = 4;
      final gain = actionId == 'work'
          ? settled.roguelikeCounters['lastActionGain'] ?? 0
          : 0;
      final funds = after[moneyIndex] - afterChoice[moneyIndex] - gain;
      if (funds != 0) weekChanges['money'] = funds;
      if (gain != 0) {
        actionChanges['money'] = gain;
      } else {
        actionChanges.remove('money');
      }
    }
    for (final entry in _statChanges(before, beforeChoice).entries) {
      actionChanges.update(entry.key, (value) => value + entry.value,
          ifAbsent: () => entry.value);
    }
    actionChanges.removeWhere((_, value) => value == 0);
    final drops = <(String, int)>[
      for (final id in settled.ownedItemIds)
        if (!ownedBefore.contains(id)) (id, 1),
      for (final entry in settled.consumables.entries)
        if (entry.value > (stacksBefore[entry.key] ?? 0))
          (entry.key, entry.value - (stacksBefore[entry.key] ?? 0)),
    ];
    final inspired =
        (settled.roguelikeCounters['performanceexceptional'] ?? 0) >
            sparksBefore;
    final sparkCounters = settled.roguelikeCounters;
    final spark = inspired
        ? CampusTaskBoardEngine.sparkMultiplierLabel(
            (sparkCounters['lastSparkMultiplier'] ?? 115) / 100)
        : null;
    final surprise =
        drops.any((drop) => drop.$1 == settled.lastSurpriseDropItemId);
    final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
    final giftId = contact != null &&
            choice.moneyDelta >= 0 &&
            campusDailyItemSources[choice.choiceId] == null
        ? choice.grantItemId
        : null;
    final settlement = CampusDialogueSettlement(
      expression: campusReactionFace(
        scene.sceneId,
        scene.expressionTag,
        switch (risk?.outcome) {
          DialogueRiskOutcome.nearMiss => CampusFaceBeat.nearMiss,
          DialogueRiskOutcome.miss => CampusFaceBeat.miss,
          _ => CampusFaceBeat.success,
        },
        previousRun.seed + previousWeek * 17 + _activeSceneOccurrence,
      ),
      choiceChanges: choiceChanges,
      choiceRecovery: choiceRecovery,
      actionChanges: actionChanges,
      weekChanges: weekChanges,
      drops: drops,
      risk: risk,
      spark: spark,
      sparkSources: inspired
          ? [
              for (final key in [
                'Base',
                'Equipment',
                'Achievement',
                'Ignition'
              ])
                sparkCounters['lastSpark$key'] ?? 0,
            ]
          : const [],
      sparkGains: {
        if (inspired)
          for (final stat in CampusTaskBoardEngine.sparkStats)
            if (sparkCounters['sparkGain:$stat'] case final gain?)
              stat: (sparkCounters['sparkBase:$stat'] ?? 0, gain),
      },
      wellRestedBuff: actionId == 'rest' &&
          (settled.roguelikeCounters['wellRestedActions'] ?? 0) > 0,
      showSparkTip:
          inspired && (sparkCounters['performanceexceptional'] ?? 0) <= 2,
      surprise: surprise,
      achievements: unlocks,
      affinityChange: added ? episode.affinity : 0,
      giftItemId: giftId,
      rewardsRun: settled,
    );
    if (drops.isNotEmpty && mounted) {
      // Pin top HUD to pre-settlement stats while the item drop dialog is open,
      // then apply stat gains & reveal animations right after the player closes it.
      setState(() => _settledEventRun = previousRun);
      final hasEpic =
          drops.any((d) => campusItemsById[d.$1]?.rarity.name == 'epic');
      final hasRare = surprise ||
          drops.any((d) {
            final r = campusItemsById[d.$1]?.rarity;
            return r != null && r.name != 'common';
          });
      CampusAudio.playItemDrop(rare: hasRare, epic: hasEpic);
      await showCampusDroppedItemsDialog(
        context,
        drops,
        contact: contact,
      );
      if (!mounted) return null;
    }
    if (inspired) {
      CampusAudio.playSparkBurst();
    } else if (added && episode.affinity > 0) {
      CampusAudio.playAffinityUp(levelUp: episode.affinity >= 5);
    } else if (actionId == 'meal' || actionId == 'rest') {
      CampusAudio.playMealWarm();
    } else if (choiceChanges.values.any((v) => v > 0) ||
        actionChanges.values.any((v) => v > 0)) {
      CampusAudio.playStatGain();
    }
    setState(() {
      _settlingChoice = false;
      _eventSettlement = settlement;
      _settledEventRun = settled;
      _afterEvent = () {
        final weekendPending =
            settled.roguelikeCounters['weekendShopPromptPending'] == 1;
        final met = added && firstMeeting ? contactName : null;
        if (weekendPending) {
          _justMet = met;
        } else if (unlocks.isNotEmpty) {
          unawaited(_weekNotices.achievements(context, unlocks,
              met: met, run: settled));
        } else if (met != null) {
          unawaited(_weekNotices.meet(context, met));
        }
      };
    });
    return settlement;
  }

  static List<int> _actionStats(CampusRun run) =>
      [run.academic, run.tech, run.social, run.energy, run.money];

  Future<CampusDialogueSettlement?> _applyWeeklyClassChoice(
      DialogueChoice choice) async {
    final session = _activeWeeklyClass;
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (session == null || buff == null || _settlingChoice || _eventSettled) {
      return null;
    }
    final before = _actionStats(run);
    final owned = run.ownedItemIds.toSet();
    final stacks = Map<String, int>.of(run.consumables);
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final dispatch = widget.onSettleAction;
    final draft = dispatch == null ? run : CampusRun.fromJson(run.toJson());
    setState(() => _settlingChoice = true);
    final saved = dispatch == null
        ? CampusWeeklyClassEngine.settle(draft, buff)
        : await dispatch(choice.choiceId, draft);
    if (!mounted) return null;
    if (!saved) {
      setState(() => _settlingChoice = false);
      return null;
    }
    final settled = widget.readSettledRun?.call() ?? draft;
    final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
    final settlement = CampusDialogueSettlement(
      expression: campusReactionFace(session.dialogue.sceneId,
          session.dialogue.expressionTag, CampusFaceBeat.success, settled.seed),
      choiceChanges: _statChanges(before, _actionStats(settled)),
      drops: [
        for (final id in settled.ownedItemIds)
          if (!owned.contains(id)) (id, 1),
        for (final item in settled.consumables.entries)
          if (item.value > (stacks[item.key] ?? 0))
            (item.key, item.value - (stacks[item.key] ?? 0)),
      ],
      weeklyClassBuff: buff.label(settled),
      dropSourceDomain: ('Core class drop', '主课掉落'),
      achievements: unlocks,
      affinityChange: choice.contactDelta,
      rewardsRun: settled,
    );
    setState(() {
      _settlingChoice = false;
      _settledEventRun = settled;
      _eventSettlement = settlement;
      if (unlocks.isNotEmpty) {
        _afterEvent = () {
          unawaited(_weekNotices.achievements(context, unlocks, run: settled));
        };
      }
    });
    return settlement;
  }

  static Map<String, int> _statChanges(List<int> before, List<int> after) {
    const stats = ['academic', 'tech', 'social', 'energy', 'money'];
    return {
      for (var i = 0; i < stats.length; i++)
        if (after[i] != before[i]) stats[i]: after[i] - before[i],
    };
  }

  void _startCourseEditor() {
    if (_busy || !run.canEditCurrentCourses) return;
    _openCourses();
    setState(() => _editingCourses = true);
  }

  Future<void> _saveCourses(List<String> courseIds) async {
    final requiredSelection = _courseSelectionRequired;
    if (!requiredSelection &&
        (!_editingCourses || !run.canEditCurrentCourses)) {
      return;
    }
    final save = widget.onCourses;
    if (save == null) {
      setState(() {
        run
          ..enrolledCourseIds = List.of(courseIds)
          ..roguelikeCounters.remove('courseSelectionRequired');
        _editingCourses = false;
        if (requiredSelection) _selectedTab = CampusTab.campus;
      });
      return;
    }
    final saved = await save(courseIds);
    if (mounted && saved) {
      setState(() {
        _editingCourses = false;
        if (requiredSelection && !_courseSelectionRequired) {
          _selectedTab = CampusTab.campus;
          _openWeeklyRoutineIntroOrClass();
        }
      });
    }
  }

  void _selectTab(int index) {
    final tab = CampusTab.values[index];
    if (tab == _selectedTab) return;
    final welcome = tab == CampusTab.campus ? _weekToWelcome : null;
    setState(() {
      _previousTabIndex = _selectedTab.index;
      _selectedTab = tab;
      _armedOptionKey = null;
      if (tab == CampusTab.campus) _showNextWeekInShop = false;
      if (welcome != null) _weekToWelcome = null;
    });
    if (welcome != null) {
      unawaited(_weekNotices.nextWeek(context, welcome, interSchoolUnlocked: welcome == interSchoolUnlockWeek(run)));
    } else if (!_weekendPromptScheduled) {
      _weekNotices.dismiss();
    }
  }

  void _openCourses() => _selectTab(CampusTab.courses.index);

  @override
  Widget build(BuildContext context) {
    CampusAudio.setWeek(run.totalWeekPlayed, campaignWeeks: run.campaignWeeks);
    _scheduleWeeklyClass();
    _scheduleWeeklyFestival();
    if (_activeTask == null &&
        run.phase == CampusPhase.finale &&
        widget.catalog != null) {
      return _RoguelikeFinalePage(
        run: run,
        appearance: widget.appearance,
        catalog: widget.catalog!,
        onHome: widget.onHome,
        onNewRun: widget.onNewRun ?? () async => widget.onHome(),
        onExtendToFull: run.campaignWeeks <=
                CampusRoguelikeEngine.sprintCampaignWeeks
            ? () async {
                setState(() {
                  CampusRoguelikeEngine.extendSprintToFullCampaign(run);
                  _selectedTab = CampusTab.campus;
                  _weekToWelcome = run.totalWeekPlayed;
                });
                await widget.onShopAction?.call('roguelikeExtendSprint', '');
              }
            : null,
        onSelectPrimaryEnding: (endingId) async {
          await widget.onShopAction
              ?.call('roguelikeSelectPrimaryEnding', endingId);
        },
      );
    }
    return PopScope(
      canPop: _activeTask == null,
      child: Scaffold(
        backgroundColor: _activeTask == null ? pageInk : eventPaper,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _RoguelikeHud(
                    run: _settledEventRun ?? run,
                    timeLabel: _timeLabel(),
                    onHome: widget.onHome,
                    showWeekDetails: _selectedTab == CampusTab.campus,
                    statsExpanded: _hudStatsExpanded[_selectedTab] ?? true,
                    onToggleStats: () {
                      CampusAudio.playSoftTap();
                      setState(() {
                        _hudStatsExpanded[_selectedTab] =
                            !(_hudStatsExpanded[_selectedTab] ?? true);
                      });
                    },
                    onSparkTap: () =>
                        showCampusSparkHelp(context, _settledEventRun ?? run),
                    onEnergyGuide: _showEnergyRulesDialog,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        TweenAnimationBuilder<double>(
                          key: ValueKey('tab-slide-${_selectedTab.index}'),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : (_previousTabIndex == CampusTab.shop.index &&
                                      _selectedTab == CampusTab.campus)
                                  ? const Duration(milliseconds: 620)
                                  : const Duration(milliseconds: 340),
                          curve: Curves.easeInOutCubic,
                          tween: Tween(begin: 0.0, end: 1.0),
                          builder: (context, t, child) {
                            final fromShopToCampus =
                                _previousTabIndex == CampusTab.shop.index &&
                                    _selectedTab == CampusTab.campus;
                            final dx = fromShopToCampus
                                ? -0.36 * (1 - t)
                                : (_selectedTab.index >= _previousTabIndex
                                        ? 0.16
                                        : -0.16) *
                                    (1 - t);
                            return FractionalTranslation(
                              translation: Offset(dx, 0),
                              child: Opacity(
                                opacity: (0.45 + 0.55 * t).clamp(0.0, 1.0),
                                child: child,
                              ),
                            );
                          },
                          child: IndexedStack(
                            index: _selectedTab.index,
                            children: [
                              TickerMode(
                                enabled: _selectedTab == CampusTab.campus,
                                child: _campusPage(),
                              ),
                              _coursePage(canClose: !_courseSelectionRequired),
                              _shopPage(),
                              _collectionPage(),
                            ],
                          ),
                        ),
                        PositionedDirectional(
                          end: 0,
                          top: (_backpackHandleTop ?? 86.0).clamp(16.0, 260.0),
                          child: _inlineBackpackSideRail(context),
                        ),
                        _dockedBackpackHandle(context),
                        Positioned(
                          top: 12,
                          left: 14,
                          right: 14,
                          child: _WeekNoticeSlot(notices: _weekNotices),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: CampusBottomNavigation(
          current: _selectedTab,
          unreadAchievements: unreadCampusAchievementCount(run),
          onSelect: _busy ? null : (tab) => _selectTab(tab.index),
        ),
      ),
    );
  }

  CampusEventContact? _eventContact(
      CampusRun run, DialogueScene scene, CampusSceneSpec spec) {
    final approved = approvedCampusEventsById[scene.sceneId];
    if (approved != null) {
      if (approved.faculty) {
        final name = (scene.speakerNameEn, scene.speakerNameZh);
        final id = 'professor:${name.$2}';
        return (
          id: id,
          styleKey: id,
          name: run.contactDisplayName(id, name),
          bond: CampusBond.mentor
        );
      }
      return campusEventContact(run, scene) ??
          campusAuthoredEventContact(run, scene, approved.role ?? spec.speaker);
    }
    if (spec.isSolo) return null;
    return campusEventContact(run, scene) ??
        campusAuthoredEventContact(run, scene, spec.speaker);
  }

  String? _networkMilestoneSceneId(String sceneId) {
    if (!sceneId.startsWith('network_milestone:')) return null;
    final parts = sceneId.split(':');
    if (parts.length < 2) return null;
    return switch (parts[1]) {
      'roommate' => 'dormCoop',
      'crush' => 'dateMeet',
      'senior' || 'rival' => 'lab',
      'mentor_club' => 'expo',
      'study_partner' => 'gcc',
      _ => null,
    };
  }

  Widget _activeEventPage(CampusTask task) {
    final weekly = _activeWeeklyClass;
    final scene = _dialogue!;
    final isSpecialStory = scene.sceneId.startsWith('network_milestone:') ||
        scene.sceneId.startsWith('if_');
    final milestoneScene = _networkMilestoneSceneId(scene.sceneId);
    final course =
        !isSpecialStory && _pendingActionId == 'class' && task.id == 'gcc'
            ? run.enrolledCourseIds.firstOrNull ??
                majorPack(run.majorId).coreCourseIds.first
            : null;
    final sceneTask = milestoneScene != null
        ? CampusTask(milestoneScene, task.title, task.detail, 'social', 1, 1)
        : course == null
            ? task
            : CampusTask('classroom:$course', task.title, task.detail,
                'academic', 1, 1,
                course: course);
    final sceneSpec = weekly == null
        ? campusSceneSpec(sceneTask)
        : campusWeeklyClassSceneSpec(weekly);
    final instructor = weekly?.professor ??
        (course == null ? null : run.instructor(course));
    final eventContact = instructor == null
        ? _eventContact(run, scene, sceneSpec)
        : (
            id: 'professor:${instructor.$2}',
            styleKey: 'professor:${instructor.$2}',
            name: run.contactDisplayName(
                'professor:${instructor.$2}', instructor),
            bond: CampusBond.mentor,
          );
    final resolvedNpc = eventContact == null
        ? null
        : campusPersonStyle(run, eventContact.styleKey);
    return ListView(
      key: const ValueKey('campus-active-event'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        Row(children: [
          if (weekly != null)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(Icons.school_rounded, color: seafoam, size: 22),
            ),
          Expanded(
              child: Text(context.choose(task.title.$1, task.title.$2),
                  style: campusHeading.copyWith(color: eventInk))),
          if (approvedCampusEventsById[scene.sceneId]?.location
              case final location?)
            Flexible(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 2),
                child: Text(
                  context.choose(location.$1, location.$2),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: softInk),
                ),
              ),
            ),
          if (weekly != null &&
              run.totalWeekPlayed >= 3 &&
              !_eventSettled &&
              !_settlingChoice)
            IconButton(
              key: const ValueKey('weekly-class-quick-skip'),
              tooltip: context.choose(
                'Quick finish weekly routine',
                '快速跳过本周例行',
              ),
              onPressed: _quickSkipWeeklyClasses,
              icon: const Icon(
                Icons.keyboard_double_arrow_right_rounded,
                color: seafoam,
              ),
            ),
        ]),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: weekly != null ? Color.lerp(eventPaper, seafoam, .04) : eventPaper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: weekly != null ? seafoam.withValues(alpha: .32) : cardLine),
            ),
            child: Stack(
              children: [
                if (weekly != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _WeeklyRoutinePatternPainter(
                          courseCode: weekly.courseId,
                          accent: seafoam,
                        ),
                      ),
                    ),
                  ),
                CampusLiveEventViewport(
              key: ValueKey('roguelike-scene-${task.id}'),
              task: sceneTask,
              spec: sceneSpec,
              active: _selectedTab == CampusTab.campus,
              resultExpression: _eventSettlement?.expression,
              resultBeat: switch (_eventSettlement) {
                null => null,
                CampusDialogueSettlement(
                  risk: DialogueRiskResolution(
                    outcome: DialogueRiskOutcome.nearMiss
                  )
                ) =>
                  CampusFaceBeat.nearMiss,
                CampusDialogueSettlement(
                  risk: DialogueRiskResolution(
                    outcome: DialogueRiskOutcome.miss
                  )
                ) =>
                  CampusFaceBeat.miss,
                _ => CampusFaceBeat.success,
              },
              appearance: widget.appearance,
              npc: sceneSpec.isSolo ? null : resolvedNpc,
              requirePairedCast: !sceneSpec.isSolo && sceneSpec.speaker != null,
              occurrence: _activeSceneOccurrence,
              reduced: MediaQuery.disableAnimationsOf(context),
            ),
              ],
            ),
          ),
        ),
        CampusDialogueOverlay(
          key: ValueKey(scene.sceneId),
          scene: scene,
          contact: eventContact,
          contactStyle: resolvedNpc,
          castResolved: true,
          run: run,
          appearance: widget.appearance,
          title: context.choose(task.title.$1, task.title.$2),
          intro: context.choose(task.detail.$1, task.detail.$2),
          costForChoice: (choice) => _choiceCosts(context, choice),
          previewForChoice: _choicePreview,
          canChoose: _canAffordMealChoice,
          onRiskInsight: widget.onRiskInsight,
          onUseItem: (id) => _shopAction('roguelikeUseItem', id),
          onChoice: _applyChoice,
          settlement: _eventSettlement,
          onContinue: _closeEvent,
        ),
      ],
    );
  }

  Widget _campusPage() {
    if (_activeTask case final task?) return _activeEventPage(task);
    if (_showingRoutineIntro || _canOpenWeeklyClass || _canOpenWeeklyFestival) {
      return _buildWeeklyRoutineIntro();
    }
    if (_courseSelectionRequired) {
      return Center(
        child: FilledButton(
          onPressed: _openCourses,
          child:
              Text(context.choose('Choose this session’s courses', '先选本期课程')),
        ),
      );
    }
    final base = _baseActions(context);
    final researchUnlocked = run.totalWeekPlayed >= 3;
    final formalResearchOpen =
        researchUnlocked && campusHasResearchActionExperience(run);
    final offlineDemoOpen = campusCanRunOfflineDemo(run);
    const projectDirections = [
      'class',
      'research',
      'social',
      'club',
      'life',
      'work',
    ];
    final projectsByDirection = {
      for (final direction in projectDirections)
        direction: direction == 'research' && !formalResearchOpen
            ? const <CampusExtraEvent>[]
            : campusMajorProjectsForDirection(run, direction),
    };
    List<_RoguelikeActionOption> projectOptions(String direction) => [
          for (final event in projectsByDirection[direction]!)
            _eventOption(event, isMajor: true),
        ];
    final projectIds = {
      for (final projects in projectsByDirection.values)
        for (final event in projects) event.id,
    };
    final events = peekCampusExtraEventsForWeek(run)
        .where((event) => !projectIds.contains(event.id))
        .map(_eventOption)
        .toList();
    final stories = _readyStoryActions(context);
    final specials = [...stories, ...events];
    final research = researchUnlocked
        ? [
            base.firstWhere((option) => option.actionId == 'research'),
            ...projectOptions('research'),
            if (offlineDemoOpen)
              (
                actionId: 'research',
                title: context.choose('Run an idle GPU experiment', '用空闲显卡跑实验'),
                detail: context.choose(
                    'Use the lab’s idle GPU window', '用实验室暂时空闲的 GPU 机时'),
                icon: Icons.computer_rounded,
                sceneSource: 'offlineDemo',
                color: sky,
                eventId: null,
                forceDialogue: false,
              ),
          ]
        : const <_RoguelikeActionOption>[];
    List<_RoguelikeActionOption> dedupeOptions(
        Iterable<_RoguelikeActionOption> items) {
      final out = <_RoguelikeActionOption>[];
      final seen = <String>{};
      for (final opt in items) {
        final k = '${opt.eventId ?? ''}|${opt.sceneSource}';
        if (seen.add(k)) out.add(opt);
      }
      return out;
    }

    const friendOutingIds = <String>{'alumniCoffee', 'bayBoardGame'};
    final weeklyOutings = campusWeeklyOutings(run);
    _RoguelikeActionOption outingOption(dynamic outing) => (
          actionId: 'life',
          title: _say(context, outing.title),
          detail: _say(context, outing.detail),
          icon: Icons.event_available_outlined,
          sceneSource: outing.id,
          color: friendOutingIds.contains(outing.id)
              ? alert
              : const Color(0xff9c5a18),
          eventId: null,
          forceDialogue: false,
        );
    final socialFriendsOptions = dedupeOptions([
      ...projectOptions('social'),
      (
        actionId: 'social',
        title: context.choose('Meet someone new', '认识新朋友'),
        detail: context.choose(
          'Join a campus mixer or accept an intro to meet new classmates',
          '参加校园交流或同桌介绍，结识新的同学并建立联系',
        ),
        icon: Icons.person_add_alt_1_outlined,
        sceneSource: 'peerInvite',
        color: alert,
        eventId: null,
        forceDialogue: false,
      ),
      base.firstWhere((option) => option.actionId == 'social'),
      ..._socialActions(context).where((o) => o.sceneSource == 'dateMeet'),
      (
        actionId: 'life',
        title: context.choose('Hang out with friends', '和熟人一起玩'),
        detail: context.choose(
          'Maintain existing bonds · Play games or chill with friends',
          '维护已有关系 · 约熟识的朋友开黑或放松',
        ),
        icon: Icons.sports_esports_outlined,
        sceneSource: 'dormCoop',
        color: alert,
        eventId: null,
        forceDialogue: false,
      ),
      for (final outing in weeklyOutings)
        if (friendOutingIds.contains(outing.id)) outingOption(outing),
    ]);
    final clubOptions = dedupeOptions([
      ...projectOptions('club'),
      (
        actionId: 'club',
        title: context.choose('Robotics & Coding Club', '极客与算法社'),
        detail: context.choose(
            'Build demos, prep hackathons, and trade code tips',
            '打磨项目 Demo、组队黑客松、交流技术栈'),
        icon: Icons.memory_rounded,
        sceneSource: 'hackTeam',
        color: const Color(0xff168a78),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Music & Drama Society', '音乐与戏剧社'),
        detail: context.choose(
            'Rehearse in the black-box room or open-mic night',
            '在排练厅合练演出，筹备校园开放麦'),
        icon: Icons.music_note_rounded,
        sceneSource: 'clubMusical',
        color: const Color(0xff168a78),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Photography & Visual Arts', '摄影与视觉社'),
        detail: context.choose(
            'Campus photo walk and lighting critique by the lake',
            '湖畔扫街拍片、交流构图与后期调色'),
        icon: Icons.camera_alt_outlined,
        sceneSource: 'photoCrit',
        color: const Color(0xff168a78),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Running & Sports Club', '夜跑与运动社'),
        detail: context.choose(
            'Evening jog around Dayu Bay or badminton drills',
            '大渔湾夜跑打卡或体育馆羽毛球热身'),
        icon: Icons.directions_run_rounded,
        sceneSource: 'fridayRun',
        color: const Color(0xff168a78),
        eventId: null,
        forceDialogue: false,
      ),
      (
        actionId: 'club',
        title: context.choose('Board Game & Debate Club', '桌游与辩论社'),
        detail: context.choose(
            'Strategy tabletop rounds and mock policy debates',
            '策略桌游开局或模拟辩论热场'),
        icon: Icons.extension_outlined,
        sceneSource: 'bayBoardGame',
        color: const Color(0xff168a78),
        eventId: null,
        forceDialogue: false,
      ),
      base.firstWhere((option) => option.actionId == 'club'),
    ]);
    final aroundCampusOptions = dedupeOptions([
      ...projectOptions('life'),
      base.firstWhere((option) => option.actionId == 'life'),
      if (run.totalWeekPlayed >= 2)
        (
          actionId: 'life',
          title: context.choose('Weekend trip', '周边走走'),
          detail: context.choose('Take the bus out of campus', '坐车去校外走走'),
          icon: Icons.directions_bus_outlined,
          sceneSource: 'travel',
          color: const Color(0xff9c5a18),
          eventId: null,
          forceDialogue: false,
        ),
      for (final outing in weeklyOutings)
        if (!friendOutingIds.contains(outing.id)) outingOption(outing),
    ]);
    return NotificationListener<ScrollStartNotification>(
      onNotification: (notification) {
        if (notification.dragDetails != null) {
          setState(() {
            _armedOptionKey = null;
            _armedAt = null;
            _scrollDisarmToken++;
          });
        }
        return false;
      },
      child: ListView(
        key: const ValueKey('campus-daily-page'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        children: [
          if (_activeTask == null)
            Panel(
              key: const ValueKey('campus-avatar-status-summary'),
              color: const Color(0xfffdfcf8),
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _StatusCardEditorialBackdrop(
                            accent: campusCharacterFxTriad(
                              widget.appearance.look,
                            ).first,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 8, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(2, 6, 4, 10),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsetsDirectional.only(
                                            end: 44),
                                        child: Text(
                                          run.studentName.trim().isEmpty
                                              ? 'Alex'
                                              : run.studentName,
                                          key: const ValueKey(
                                              'campus-status-summary'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: campusHeading.copyWith(
                                              fontSize: 15),
                                        ),
                                      ),
                                      PositionedDirectional(
                                        end: 0,
                                        top: -10,
                                        child: Semantics(
                                          button: true,
                                          label: context.choose('Wave', '打招呼'),
                                          child: InkWell(
                                            key: const ValueKey(
                                                'campus-dashboard-player-stage'),
                                            splashColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            onTap: () => setState(
                                                () => _activityAmbientCue++),
                                            child: CampusMiniWalk(
                                              key: const ValueKey(
                                                  'campus-activity-player'),
                                              appearance: widget.appearance,
                                              cue: run.seed +
                                                  _activityAmbientCue,
                                              roamWidth: 42,
                                              active: _selectedTab ==
                                                  CampusTab.campus,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.isChinese
                                        ? majorPack(run.majorId).nameZh
                                        : majorPack(run.majorId).nameEn,
                                    key: const ValueKey('campus-status-major'),
                                    style: TextStyle(
                                      color: gameInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      height: 1.28,
                                      fontFamily: context.isChinese
                                          ? 'sans-serif'
                                          : null,
                                      fontFamilyFallback: context.isChinese
                                          ? const [
                                              'Noto Sans CJK SC',
                                              'Noto Sans SC',
                                              'Microsoft YaHei',
                                              'SimHei'
                                            ]
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.choose(
                                      'Route · ${_routeLabel(false)}',
                                      '路线 · ${_routeLabel(true)}',
                                    ),
                                    key: const ValueKey('campus-status-route'),
                                    style: const TextStyle(
                                        color: softInk, fontSize: 10.5),
                                  ),
                                  Row(children: [
                                    if (run.canEditCurrentCourses)
                                      IconButton(
                                        key: const ValueKey(
                                            'campus-status-edit-courses'),
                                        tooltip: context.choose(
                                            'Edit courses', '编辑在读课程'),
                                        padding: const EdgeInsets.only(
                                            right: 4),
                                        constraints: const BoxConstraints(
                                            minWidth: 24, minHeight: 28),
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 15,
                                        onPressed: _busy
                                            ? null
                                            : _startCourseEditor,
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                    Flexible(
                                      child: Text(
                                        run.enrolledCourseIds
                                            .map(courseCode)
                                            .join(' · '),
                                        key: const ValueKey(
                                            'campus-status-courses'),
                                        style: const TextStyle(
                                            color: softInk, fontSize: 10.5),
                                      ),
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 132,
                            height: 132,
                            child: Align(
                              alignment: AlignmentDirectional.bottomEnd,
                              child: CampusHalfPortrait(
                                key: const ValueKey('campus-status-portrait'),
                                size: 130,
                                appearance: widget.appearance,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onEditProfile != null)
                      PositionedDirectional(
                        top: 5,
                        end: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: surfaceCard.withValues(alpha: .88),
                            shape: BoxShape.circle,
                            border: Border.all(color: cardLine, width: .9),
                          ),
                          child: IconButton(
                            key: const ValueKey('campus-status-edit-profile'),
                            tooltip: context.choose('Edit profile', '编辑人物档案'),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                                width: 28, height: 28),
                            visualDensity: VisualDensity.compact,
                            iconSize: 14,
                            onPressed: _busy ? null : widget.onEditProfile,
                            icon:
                                const Icon(Icons.edit_outlined, color: softInk),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          ...[
            Padding(
              key: const ValueKey('campus-activity-heading'),
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(context.choose('Activities', '活动'),
                  style: campusHeading.copyWith(fontSize: 16)),
            ),
            if (run.roguelikeCounters['lastWeekEndReason'] == 3 &&
                _actionSlot == 1)
              Padding(
                key: const ValueKey('campus-energy-depleted-notice'),
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  context.choose(
                    'Last week ended automatically when energy ran out. Restored to ${run.energy} (rest after ≤ 1 action this week for full cap + spark).',
                    '上周精力耗尽已自动结束本周，精力已恢复至 ${run.energy}（本周仅行动 ≤ 1 次后休整即可回满上限并拿火花）。',
                  ),
                  style: const TextStyle(
                    color: energyAccent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            CampusTaskBoard(
              run: run,
              showDailyCards: false,
              disarmToken: _scrollDisarmToken,
              onTask: _startTaskCard,
              costLabelForAction: (id) => _listEnergyLabel(context, id),
              onRefresh: () => _shopAction('roguelikeTaskBoardRefresh', ''),
              onUnlock: (itemId) => _shopAction('roguelikeTaskUnlock', itemId),
              beforeCards: Panel(
                key: const ValueKey('campus-weekly-special-section'),
                color: panelInk,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.choose("This week's special", '本周特殊'),
                        style: campusHeading.copyWith(fontSize: 16)),
                    const SizedBox(height: 6),
                    if (specials.isEmpty)
                      Text(
                          context.choose(
                              'No special events this week', '本周暂无特殊事件'),
                          style: const TextStyle(color: softInk)),
                    for (final option in specials)
                      _actionCard(option, flat: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            ...() {
              final areas = <({
                String id,
                String label,
                IconData icon,
                Color color,
                List<_RoguelikeActionOption> options,
              })>[
                (
                  id: 'meal',
                  label: context.choose('Food / Rest', '用餐 / 休整'),
                  icon: Icons.ramen_dining_outlined,
                  color: energyAccent,
                  options: const [],
                ),
                (
                  id: 'research-academic',
                  label: context.choose('Academic & Research', '学业与科研'),
                  icon: CampusStatMark.academic.icon,
                  color: sky,
                  options: [
                    ...projectOptions('class'),
                    base.firstWhere((option) => option.actionId == 'class'),
                    ...research,
                  ],
                ),
                (
                  id: 'social-friends',
                  label: context.choose('Social & Friends', '社交与朋友'),
                  icon: CampusStatMark.social.icon,
                  color: alert,
                  options: socialFriendsOptions,
                ),
                (
                  id: 'clubs',
                  label: context.choose('Clubs', '社团活动'),
                  icon: Icons.groups_2_outlined,
                  color: const Color(0xff168a78),
                  options: clubOptions,
                ),
                (
                  id: 'around-campus',
                  label: context.choose('Campus & Outings', '校园与周边'),
                  icon: Icons.park_outlined,
                  color: const Color(0xffc96a2b),
                  options: aroundCampusOptions,
                ),
                (
                  id: 'work',
                  label: context.choose('Work', '打工'),
                  icon: CampusStatMark.money.icon,
                  color: moneyAccent,
                  options: [
                    ...projectOptions('work'),
                    base.firstWhere((option) => option.actionId == 'work'),
                  ],
                ),
              ];
              final activeArea = areas.firstWhere(
                (a) => a.id == _selectedActivityArea,
                orElse: () => areas.first,
              );
              final hotStreak = run.roguelikeCounters['hotStreakActions'] ?? 0;
              final wellRested =
                  run.roguelikeCounters['wellRestedActions'] ?? 0;
              return <Widget>[
                if (run.energy < 30 && activeArea.id != 'meal')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const ValueKey('activity-low-energy-jump'),
                        onPressed: () {
                          CampusAudio.playTabSwitch();
                          setState(() {
                            _selectedActivityArea = 'meal';
                            _armedOptionKey = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: energyAccent,
                          side: BorderSide(
                              color: energyAccent.withValues(alpha: .65),
                              width: 1.3),
                          backgroundColor:
                              Color.lerp(panelInk, energyAccent, .14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11)),
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: Text(
                          context.choose(
                            'Low energy · Go to Food / Rest',
                            '精力偏低 · 去用餐 / 休整',
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (hotStreak >= 1 || wellRested > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('streak-$hotStreak-$wellRested'),
                        duration: const Duration(milliseconds: 220),
                        tween: Tween(begin: 0.92, end: 1.0),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Wrap(
                          key: const ValueKey('campus-streak-spark-pill'),
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (hotStreak >= 1)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Color.lerp(
                                      panelInk, energyAccent, .14),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color:
                                          energyAccent.withValues(alpha: .48)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                        Icons.local_fire_department_rounded,
                                        size: 13,
                                        color: energyAccent),
                                    const SizedBox(width: 3),
                                    Text(
                                      '×$hotStreak',
                                      style: const TextStyle(
                                        color: energyAccent,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (wellRested > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: sparkMist,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color:
                                          sparkAccent.withValues(alpha: .45)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.auto_awesome_rounded,
                                        size: 13, color: sparkAccent),
                                    const SizedBox(width: 3),
                                    Text(
                                      context.choose('Spark +15%', '火花 +15%'),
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
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(
                    key: const ValueKey('campus-activity-area-bar'),
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final area in areas)
                        Builder(builder: (context) {
                          final selected = area.id == activeArea.id;
                          final hasHighlight = area.options.any((o) =>
                              o.eventId != null || o.forceDialogue);
                          final backpackMatch =
                              _areaHasUsefulBackpackItem(area.id);
                          final pillFill = selected
                              ? Color.lerp(panelInk, area.color, .18)!
                              : panelInk;
                          return _SyncGlowPulse(
                            active: backpackMatch,
                            color: seafoam,
                            borderRadius: 10,
                            fillColor: pillFill,
                            child: Material(
                            color: backpackMatch
                                ? Colors.transparent
                                : pillFill,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: selected
                                    ? area.color
                                    : backpackMatch
                                        ? seafoam.withValues(alpha: .65)
                                        : cardLine,
                                width: selected || backpackMatch ? 1.4 : 1.0,
                              ),
                            ),
                            child: InkWell(
                              key: ValueKey('activity-area-tab-${area.id}'),
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                CampusAudio.playTabSwitch();
                                setState(() {
                                  _selectedActivityArea = area.id;
                                  _armedOptionKey = null;
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 7),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      area.icon,
                                      size: 15,
                                      color: selected ? area.color : softInk,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      area.label,
                                      style: TextStyle(
                                        color: selected ? area.color : gameInk,
                                        fontSize: 12,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                    if (hasHighlight && !selected) ...[
                                      const SizedBox(width: 5),
                                      Container(
                                        key: ValueKey(
                                            'activity-area-dot-${area.id}'),
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: area.color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                if (activeArea.id == 'meal')
                  _recoveryPanel(base.firstWhere((o) => o.actionId == 'rest'))
                else
                  Container(
                    key: ValueKey('campus-action-group-${activeArea.id}'),
                    decoration: BoxDecoration(
                      color: panelInk,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Color.lerp(
                          cardLine,
                          campusCharacterFxTriad(widget.appearance.look).first,
                          0.28,
                        )!,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: campusCharacterFxTriad(
                                    widget.appearance.look)
                                .first
                                .withValues(alpha: 0.55),
                            width: 3.0,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (activeArea.options.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              context.choose(
                                  'No activities in this area this week',
                                  '本周该区域暂无活动'),
                              style: const TextStyle(color: softInk),
                            ),
                          )
                        else
                          for (final option in activeArea.options)
                            _actionCard(option, flat: true),
                        if (false && run.energy < 18)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 4),
                            child: OutlinedButton.icon(
                              key: const ValueKey('activity-low-energy-jump'),
                              onPressed: () {
                                CampusAudio.playTabSwitch();
                                setState(() {
                                  _selectedActivityArea = 'meal';
                                  _armedOptionKey = null;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: energyAccent,
                                side: BorderSide(
                                    color: energyAccent.withValues(alpha: .55)),
                                backgroundColor: Color.lerp(
                                    panelInk, energyAccent, .10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.bolt_rounded, size: 16),
                              label: Text(
                                context.choose(
                                  'Low energy · Go to Food / Rest',
                                  '精力偏低 · 去用餐 / 休整',
                                ),
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                      ],
                    ),
                    ),
                  ),
                const SizedBox(height: 10),
                _campusPeopleInvitePanel(context),
              ];
            }(),
          ],
        ],
      ),
    );
  }

  Widget _campusPeopleInvitePanel(BuildContext context) {
    final classmates = <({String id, String name, String role})>[];
    final professors = <({String id, String name, String role})>[];
    final peerIds = <String>{
      ...campusPeers.keys,
      ...campusRecurringContacts.keys,
    };
    for (final id in peerIds) {
      final pair = campusPeers[id]?.name ?? campusRecurringContacts[id];
      if (pair == null) continue;
      classmates.add((
        id: id,
        name: campusContactDisplayName(pair, context.isChinese),
        role: id == 'roommate'
            ? context.choose('Roommate', '室友')
            : context.choose('Classmate', '同学'),
      ));
    }
    final seenProf = <String>{};
    for (final course in run.enrolledCourseIds) {
      final pair = run.instructor(course);
      if (!seenProf.add(pair.$2)) continue;
      professors.add((
        id: pair.$2,
        name: campusContactDisplayName(pair, context.isChinese),
        role: courseCode(course),
      ));
    }
    if (run.hasResearchMentor) {
      final pair = run.contact(CampusBond.mentor);
      if (seenProf.add(pair.$2)) {
        professors.add((
          id: pair.$2,
          name: campusContactDisplayName(pair, context.isChinese),
          role: context.choose('Mentor', '导师'),
        ));
      }
    }
    if (classmates.isEmpty && professors.isEmpty) {
      return const SizedBox.shrink();
    }
    final totalCount = classmates.length + professors.length;
    return Panel(
      key: const ValueKey('campus-people-invite-panel'),
      color: panelInk,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const ValueKey('campus-people-invite-toggle'),
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              CampusAudio.playTabSwitch();
              setState(() => _peopleInviteExpanded = !_peopleInviteExpanded);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.people_outline_rounded,
                      size: 18, color: alert),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      context.choose(
                        'Hang out / Contact someone ($totalCount)',
                        '找人一起 / 联系认识的人（$totalCount）',
                      ),
                      style: campusHeading.copyWith(fontSize: 14),
                    ),
                  ),
                  Icon(
                    _peopleInviteExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: softInk,
                  ),
                ],
              ),
            ),
          ),
          if (_peopleInviteExpanded) ...[
            const SizedBox(height: 6),
            for (final p in classmates)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline_rounded,
                        size: 16, color: alert),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${p.name} · ${p.role}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: gameInk,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: ValueKey('campus-invite-peer-${p.id}'),
                      onPressed: _busy || _weekendPromptScheduled
                          ? null
                          : () => _startAction((
                                actionId: 'social',
                                title: context.choose(
                                  'Hang out with ${p.name}',
                                  '约 ${p.name} 一起活动',
                                ),
                                detail: context.choose(
                                  'Message ${p.name} to catch up on campus',
                                  '给 ${p.name} 发消息，约在校园里一起活动',
                                ),
                                icon: Icons.chat_bubble_outline_rounded,
                                sceneSource: 'peerMeal',
                                color: alert,
                                eventId: null,
                                forceDialogue: false,
                              )),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: seafoam,
                        side: BorderSide(color: seafoam.withValues(alpha: .5)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        minimumSize: const Size(0, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded,
                          size: 14),
                      label: Text(
                        context.choose('Message', '发消息'),
                        style: const TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            for (final p in professors)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    const Icon(Icons.school_outlined, size: 16, color: sky),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${p.name} · ${p.role}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: gameInk,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: ValueKey('campus-invite-prof-${p.id}'),
                      onPressed: _busy || _weekendPromptScheduled
                          ? null
                          : () => _startAction((
                                actionId: 'class',
                                title: context.choose(
                                  'Office hours with ${p.name}',
                                  '给 ${p.name} 发邮件约答疑',
                                ),
                                detail: context.choose(
                                  'Email ${p.name} for office hours or coffee chat',
                                  '给 ${p.name} 发邮件约 Office Hours 或咖啡聊聊',
                                ),
                                icon: Icons.mail_outline_rounded,
                                sceneSource: 'officeMap',
                                color: sky,
                                eventId: null,
                                forceDialogue: false,
                              )),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: sky,
                        side: BorderSide(color: sky.withValues(alpha: .5)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        minimumSize: const Size(0, 30),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.mail_outline_rounded, size: 14),
                      label: Text(
                        context.choose('Email', '发邮件'),
                        style: const TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _dockedBackpackHandle(BuildContext context) {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    if (_backpackOpen || supplies.isEmpty || _selectedTab != CampusTab.campus) {
      return const SizedBox.shrink();
    }
    final totalCount = run.consumables.values
        .fold<int>(0, (sum, v) => sum + (v > 0 ? v : 0));
    final locked = run.lockedTaskCard;
    final hasUnlock = locked != null &&
        !locked.unlocked &&
        CampusTaskBoardEngine.unlockItemId(run, locked) != null;
    final hasDialogueBoost = _dialogue != null &&
        !_eventSettled &&
        _dialogue!.choices.any((c) => c.isRisky || !choiceMeetsStatRequirements(run, c));
    final energyMax = CampusRoguelikeEngine.energyMaxForRun(run);
    final hasEnergySupply = run.energy < (energyMax * 0.80).round() &&
        supplies.any((item) => (item.statModifiers['energy'] ?? 0) > 0);
    final sparkling = hasUnlock || hasDialogueBoost || hasEnergySupply;
    final topPos = (_backpackHandleTop ?? 86.0).clamp(16.0, 420.0);
    return PositionedDirectional(
      end: 0,
      top: topPos,
      child: GestureDetector(
        onVerticalDragUpdate: (details) {
          setState(() {
            _backpackHandleTop =
                ((_backpackHandleTop ?? 86.0) + details.delta.dy)
                    .clamp(16.0, 420.0);
          });
        },
        child: _SyncGlowPulse(
          active: sparkling,
          color: seafoam,
          borderRadius: 14,
          child: _SparklingBackpackHandle(
            totalCount: totalCount,
            sparkling: sparkling,
            onTap: _settlingChoice
                ? null
                : () {
                    CampusAudio.playTabSwitch();
                    setState(() => _backpackOpen = true);
                  },
          ),
        ),
      ),
    );
  }

  Set<String> _backpackItemAreas(CampusItem item) {
    final areas = <String>{};
    if ((item.statModifiers['academic'] ?? 0) > 0 ||
        (item.statModifiers['sparkIgnitionPercent'] ?? 0) > 0 ||
        (item.statModifiers['sparkIgnitionMultiplierPoints'] ?? 0) > 0) {
      areas.add('study');
    }
    if ((item.statModifiers['tech'] ?? 0) > 0) {
      areas.add('study');
    }
    if ((item.statModifiers['social'] ?? 0) > 0) {
      areas.add('social-friends');
      areas.add('clubs');
    }
    if ((item.statModifiers['money'] ?? 0) > 0) {
      areas.add('work');
    }
    return areas;
  }

  bool _backpackItemMatchesCurrent(CampusItem item) {
    final unlocksTask = run.lockedTaskCard != null &&
        !run.lockedTaskCard!.unlocked &&
        item.rarity.index >= run.lockedTaskCard!.rarity.index;
    if (unlocksTask) return true;
    final areas = _backpackItemAreas(item);
    return areas.contains(_selectedActivityArea);
  }

  bool _areaHasUsefulBackpackItem(String areaId) {
    if (_armedBackpackItemId case final armedId?) {
      final armedItem = campusItemsById[armedId];
      if (armedItem != null && (run.consumables[armedId] ?? 0) > 0) {
        return _backpackItemAreas(armedItem).contains(areaId);
      }
    }
    for (final entry in run.consumables.entries) {
      if (entry.value <= 0) continue;
      final item = campusItemsById[entry.key];
      if (item != null && _backpackItemAreas(item).contains(areaId)) {
        return true;
      }
    }
    return false;
  }

  Widget _inlineBackpackSideRail(BuildContext context) {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    final open = _backpackOpen &&
        supplies.isNotEmpty &&
        _selectedTab == CampusTab.campus;
    final railWidth =
        (MediaQuery.sizeOf(context).width * 0.42).clamp(150.0, 196.0);
    final maxRailHeight =
        (MediaQuery.sizeOf(context).height * 0.48).clamp(180.0, 360.0);
    if (!open) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: railWidth,
        maxHeight: maxRailHeight,
      ),
      child: Container(
        key: const ValueKey('campus-inline-backpack-rail'),
        width: railWidth,
        decoration: BoxDecoration(
          color: panelInk.withValues(alpha: .97),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(14),
          ),
          border: Border.all(
            color: seafoam.withValues(alpha: .42),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .12),
              blurRadius: 12,
              offset: const Offset(-3, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                  decoration: BoxDecoration(
                    color: Color.lerp(panelInk, seafoam, .08),
                    border: const Border(bottom: BorderSide(color: cardLine)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.backpack_rounded,
                          size: 16, color: seafoam),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          context.choose('Backpack', '随身背包'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: campusHeading.copyWith(
                              fontSize: 13.5, color: seafoam),
                        ),
                      ),
                      IconButton(
                        tooltip: context.choose('Collapse', '收起'),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 28, minHeight: 28),
                        iconSize: 16,
                        onPressed: () =>
                            setState(() => _backpackOpen = false),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(8),
                    children: [
                      for (final item in supplies)
                        Builder(builder: (context) {
                          final armed = _armedBackpackItemId == item.id;
                          final energyMax =
                              CampusRoguelikeEngine.energyMaxForRun(run);
                          final recommendEnergy =
                              run.energy < (energyMax * 0.80).round() &&
                                  (item.statModifiers['energy'] ?? 0) > 0;
                          final usefulNow = _backpackItemMatchesCurrent(item);
                          final cardBorderColor = armed || usefulNow
                              ? seafoam
                              : cardLine;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: _SyncGlowPulse(
                              active: armed || usefulNow,
                              color: seafoam,
                              borderRadius: 10,
                              fillColor: armed
                                  ? Color.lerp(panelInk, seafoam, .12)!
                                  : panelInk,
                              child: Material(
                              color: (armed || usefulNow)
                                  ? Colors.transparent
                                  : panelInk,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: cardBorderColor,
                                  width: armed || usefulNow ? 1.4 : 1.0,
                                ),
                              ),
                              child: InkWell(
                                key: ValueKey(
                                    'dashboard-backpack-use-${item.id}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: _busy
                                    ? null
                                    : () {
                                        if (_armedBackpackItemId != item.id) {
                                          CampusAudio.playSoftTap();
                                          setState(() =>
                                              _armedBackpackItemId = item.id);
                                          return;
                                        }
                                        setState(
                                            () => _armedBackpackItemId = null);
                                        unawaited(_shopAction(
                                            'roguelikeUseItem', item.id));
                                      },
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CampusProductIcon(
                                              item: item, size: 22),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              context.choose(
                                                  item.nameEn, item.nameZh),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: gameInk,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '×${run.consumables[item.id] ?? 0}',
                                            style: TextStyle(
                                              color: armed || usefulNow
                                                  ? seafoam
                                                  : softInk,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      CampusItemBonuses(
                                          item: item, compact: true),
                                      if (recommendEnergy ||
                                          (run.lockedTaskCard != null &&
                                              !run.lockedTaskCard!.unlocked &&
                                              item.rarity.index >=
                                                  run.lockedTaskCard!.rarity
                                                      .index))
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            recommendEnergy
                                                ? context.choose(
                                                    'Usable now · Energy',
                                                    '当前可用 · 补精力')
                                                : context.choose(
                                                    'Unlocks weekly task',
                                                    '可解锁本周任务'),
                                            style: const TextStyle(
                                              color: seafoam,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      if (armed) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          decoration: BoxDecoration(
                                            color: seafoam,
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            context.choose(
                                                'Tap again to use →',
                                                '再点一次使用 →'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),
      ),
    );
  }

  Future<void> _showDashboardBackpackDrawer() async {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    if (supplies.isEmpty) return;
    final chosenId = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.choose('Close backpack', '关闭背包'),
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      transitionBuilder: (context, animation, secondary, child) => SlideTransition(
        position: Tween(begin: const Offset(1, 0), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic))
            .animate(animation),
        child: child,
      ),
      pageBuilder: (dialogContext, _, __) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Material(
          color: panelInk,
          child: SafeArea(
            child: SizedBox(
              width:
                  (MediaQuery.sizeOf(dialogContext).width - 24).clamp(0.0, 320.0),
              height: double.infinity,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(children: [
                    const Icon(Icons.backpack_rounded,
                        size: 20, color: seafoam),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        dialogContext.choose('Backpack', '随身背包'),
                        style: campusHeading,
                      ),
                    ),
                    IconButton(
                      tooltip: dialogContext.choose('Close', '关闭'),
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  for (final item in supplies)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          key: ValueKey('dashboard-backpack-use-${item.id}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.pop(dialogContext, item.id),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cardLine),
                            ),
                            child: Row(
                              children: [
                                CampusProductIcon(item: item, size: 22),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    dialogContext.choose(
                                        item.nameEn, item.nameZh),
                                    style: const TextStyle(
                                      color: gameInk,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  '×${run.consumables[item.id] ?? 0}',
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (chosenId != null && mounted) {
      await _shopAction('roguelikeUseItem', chosenId);
    }
  }

  List<({String label, Color color})> _approvedPreviewStats(
    BuildContext context,
    ApprovedCampusEvent approved,
  ) =>
      _formatActionCardPreview(
        CampusStatPreviewEngine.previewActionCard(
          run,
          actionId: 'life',
          sceneSource: approved.id,
          resolvedScene: approved.dialogueFor(run),
        ),
      );

  Future<void> _showClubActivitySheet(
    _RoguelikeActionOption option, {
    ApprovedCampusEvent? approved,
    required List<({String label, Color color})> stats,
  }) async {
    final body = approved?.bodyFor(run);
    final title = approved != null
        ? context.choose(approved.title.$1, approved.title.$2)
        : option.title;
    final description = body != null
        ? context.choose(body.$1, body.$2)
        : option.detail;
    final join = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: panelInk,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(option.icon, color: option.color, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: campusHeading.copyWith(
                        fontSize: 17,
                        color: option.color,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: sheetContext.choose('Close', '关闭'),
                    onPressed: () => Navigator.pop(sheetContext, false),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: const TextStyle(color: gameInk, height: 1.45),
              ),
              if (stats.isNotEmpty) ...[
                const SizedBox(height: 12),
                CampusStatDeltaRow(
                  fontSize: 12.5,
                  guaranteed: [
                    for (final stat in stats)
                      if (stat.label.startsWith('BOLT:'))
                        (
                          label: stat.label.substring(5),
                          color: stat.color,
                          isBolt: true
                        )
                      else
                        (
                          label: stat.label,
                          color: stat.color,
                          isBolt: false
                        ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('campus-club-sheet-join'),
                onPressed: () => Navigator.pop(sheetContext, true),
                style: FilledButton.styleFrom(backgroundColor: option.color),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(
                  sheetContext.choose('Join club activity', '参加社团活动'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (join == true && mounted) {
      await _startAction(option);
    }
  }

  Widget _actionCard(_RoguelikeActionOption option, {bool flat = false}) {
    final event = campusExtraEventsById[option.eventId];
    final outing = campusOutingChoice(option.sceneSource);
    final mealPrice = _mealPrice(option.actionId, option.sceneSource);
    final recoveryHint = mealPrice > 0 &&
        run.money >= mealPrice &&
        run.energy <= CampusRoguelikeEngine.mealRecoveryHintThreshold;
    final resolvedScene = mealPrice == 0 && option.actionId != 'rest'
        ? _resolveOptionScene(option)
        : null;
    final approved = resolvedScene == null
        ? null
        : approvedCampusEventsById[resolvedScene.sceneId];
    final hasApprovedChoices = approved?.dialogueFor(run).choices.any(
            (choice) => choiceMeetsStatRequirements(run, choice)) ??
        false;
    final approvedBody = approved?.bodyFor(run);
    final interceptedBySpecialScene = resolvedScene != null &&
        approved == null &&
        event == null &&
        outing == null &&
        !resolvedScene.sceneId.startsWith('regular:');
    final fallbackSceneLine = resolvedScene == null
        ? null
        : context.choose(
            resolvedScene.linesEn.firstOrNull ?? '',
            resolvedScene.linesZh.firstOrNull ?? '',
          );
    final cardStats = _actionPreviewStats(
      context,
      option.actionId,
      sceneSource: option.sceneSource,
      resolvedScene: mealPrice > 0
          ? null
          : (hasApprovedChoices && approved != null
              ? approved.dialogueFor(run)
              : resolvedScene),
      hideMealRecoveryEnergy: recoveryHint,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: flat ? 0 : 7),
      child: _WeeklyActionCard(
        option: option,
        flat: flat,
        tag: _activityTagForOption(option),
        eventPreviewTitle: hasApprovedChoices && approved != null
            ? context.choose(approved.title.$1, approved.title.$2)
            : interceptedBySpecialScene
                ? context.choose('Special story event', '特殊剧情事件')
                : null,
        eventPreviewDetail: hasApprovedChoices && approvedBody != null
            ? context.choose(approvedBody.$1, approvedBody.$2)
            : (interceptedBySpecialScene &&
                    fallbackSceneLine != null &&
                    fallbackSceneLine.isNotEmpty)
                ? fallbackSceneLine
                : null,
        mealRecoveryHint: recoveryHint,
        canForceFinish: option.actionId != 'rest' &&
            mealPrice == 0 &&
            run.energy > 0 &&
            run.energy <
                CampusRoguelikeEngine.actionEnergyCost(run, option.actionId),
        stats: cardStats,
        deadlineLabel: event == null
            ? null
            : context.choose(
                event.deadlineLabelEn(run),
                event.deadlineLabelZh(run),
              ),
        enabled: !_busy && !_weekendPromptScheduled && run.money >= mealPrice,
        armed: _armedOptionKey == _optionKey(option),
        onTap: () => _armOrEnter(option, () => _startAction(option)),
      ),
    );
  }

  Widget _actionFold({
    required String id,
    required String title,
    String? subtitle,
    bool highlighted = false,
    bool initiallyExpanded = false,
    required IconData icon,
    required List<Widget> children,
  }) {
    final accent = _brightStripeColor(id, highlight: highlighted);
    final textInk = _deepActionInk(id, highlight: highlighted);
    final isMeals = id == 'meal';
    final isExpanded = _expandedActionFolds[id] ?? initiallyExpanded;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: DecoratedBox(
        key: ValueKey('campus-action-surface-$id'),
        decoration: BoxDecoration(
          color: panelInk,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlighted ? accent.withValues(alpha: .45) : cardLine,
            width: .8,
          ),
        ),
        child: _ActionStripe(
          action: id,
          short: true,
          width: 3.5,
          headerHeight: 26,
          child: ExpansionTile(
            key: PageStorageKey('campus-action-group-$id'),
            controller: isMeals ? _mealFold : null,
            initiallyExpanded: initiallyExpanded,
            onExpansionChanged: (expanded) {
              setState(() {
                _expandedActionFolds[id] = expanded;
                if (!expanded && isMeals) _choosingMealForTask = null;
              });
              if (!expanded) return;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _activeTask == null) {
                  setState(() => _activityAmbientCue++);
                }
              });
            },
            dense: false,
            backgroundColor: Colors.transparent,
            collapsedBackgroundColor: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            tilePadding: const EdgeInsetsDirectional.fromSTEB(14, 2, 10, 2),
            childrenPadding:
                const EdgeInsetsDirectional.fromSTEB(10, 4, 8, 6),
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Icon(icon, color: textInk, size: 20),
            trailing: AnimatedRotation(
              turns: isExpanded ? 0.25 : 0.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child:
                  Icon(Icons.chevron_right_rounded, color: textInk, size: 22),
            ),
            title: Text(
              title,
              key: isMeals ? _mealHeading : null,
              style: campusHeading.copyWith(fontSize: 15, color: textInk),
            ),
            subtitle: subtitle == null
                ? null
                : Text(
                    subtitle,
                    style: TextStyle(
                      color: textInk,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
            iconColor: textInk,
            collapsedIconColor: textInk,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _collectionPage() => CampusAchievementItemsPage(
        run: run,
        achievementState: _achievementState,
        unreadAchievements: unreadCampusAchievementCount(run),
        onAchievementsSeen: () {
          if (unreadCampusAchievementCount(run) == 0) return;
          final persist = widget.onShopAction;
          if (persist == null) {
            setState(() => markCampusAchievementsSeen(run));
          } else {
            unawaited(persist('ackCampusAchievements', '').then((saved) {
              if (mounted && saved) setState(() {});
            }));
          }
        },
        onChanged: () => setState(() {}),
        onShopAction: _shopAction,
        showItems: false,
        showNetwork: true,
        showEndings: true,
        footprintsAppearance: widget.appearance,
        onRenameContact: (id, name) async {
          final persist = widget.onRenameContact;
          final changed = persist == null || await persist(id, name);
          if (mounted && changed) {
            setState(() {
              if (persist == null) run.contactNames[id] = name;
            });
          }
          return changed;
        },
      );

  Widget _coursePage({required bool canClose}) => Column(
        children: [
          if (canClose)
            Material(
              color: panelInk,
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Text(
                      context.choose('Course schedule', '本期课表'),
                      style: campusHeading.copyWith(fontSize: 17),
                    ),
                  ),
                ),
                if (run.canEditCurrentCourses)
                  TextButton.icon(
                    key: const ValueKey('campus-course-edit-toggle'),
                    onPressed: _busy
                        ? null
                        : () =>
                            setState(() => _editingCourses = !_editingCourses),
                    icon: Icon(
                        _editingCourses ? Icons.close : Icons.edit_outlined,
                        size: 16),
                    label: Text(_editingCourses
                        ? context.choose('Cancel edits', '取消编辑')
                        : ''),
                  ),
              ]),
            ),
          Expanded(child: _courseSelection()),
        ],
      );

  Widget _courseSelection() => CampusCourseSelectionPanel(
        key: ValueKey((
          run.sessionIndex,
          run.majorId,
          run.enrolledCourseIds.join(','),
          _courseSelectionRequired,
          _editingCourses,
        )),
        run: run,
        allowEdits: _editingCourses && run.canEditCurrentCourses,
        majorId: run.majorId,
        sessionIndex: run.sessionIndex,
        initialCourseIds: run.enrolledCourseIds,
        onComplete: _saveCourses,
      );

  Future<bool> _shopAction(String action, String itemId) async {
    final dispatch = widget.onShopAction;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final changed = dispatch != null
        ? await dispatch(action, itemId)
        : switch (action) {
            'roguelikePurchase' => CampusShopEngine.purchase(run, itemId),
            'roguelikeToggleLock' =>
              CampusShopEngine.toggleOfferLock(run, itemId),
            'roguelikeEquip' => CampusShopEngine.equip(run, itemId),
            'roguelikeUnequip' => CampusShopEngine.unequip(run, itemId),
            'roguelikeUseItem' => CampusShopEngine.useConsumable(run, itemId),
            'roguelikeTaskBoardRefresh' =>
              CampusTaskBoardEngine.refreshBoard(run),
            'roguelikeTaskUnlock' =>
              CampusTaskBoardEngine.unlockLockedTask(run, itemId),
            _ => false,
          };
    if (changed && mounted) {
      final settled = widget.readSettledRun?.call() ?? run;
      final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
      if (unlocks.isEmpty) {
        if (action == 'roguelikePurchase') {
          final r = campusItemsById[itemId]?.rarity;
          if (r?.name == 'epic') {
            CampusAudio.playItemDrop(epic: true);
          } else {
            CampusAudio.playShopBuy();
          }
        } else if (action == 'roguelikeEquip') {
          final r = campusItemsById[itemId]?.rarity;
          CampusAudio.playItemDrop(
              rare: r != null && r.name != 'common', epic: r?.name == 'epic');
        } else {
          CampusAudio.playSoftTap();
        }
      }
      setState(() {});
      if (unlocks.isNotEmpty) {
        final immediate = switch (action) {
          'roguelikePurchase' => const {'shop_regular', 'first_equipment'},
          'roguelikeEquip' => const {'first_equipment'},
          _ => const <String>{},
        };
        final ordered = [
          ...unlocks.where((unlock) => immediate.contains(unlock.trackId)),
          ...unlocks.where((unlock) => !immediate.contains(unlock.trackId)),
        ];
        unawaited(_weekNotices.achievements(context, ordered, run: settled));
      }
    }
    return changed;
  }

  Widget _shopPage() => ListView(
        key: const ValueKey('shop-page'),
        children: [
          if (_showNextWeekInShop && !_busy && !_courseSelectionRequired)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: FilledButton.icon(
                key: const ValueKey('shop-next-week-button'),
                onPressed: () {
                  CampusAudio.playTabSwitch();
                  _selectTab(CampusTab.campus.index);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: seafoam,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(
                  context.choose(
                    'Enter Week ${run.totalWeekPlayed}',
                    '进入第 ${run.totalWeekPlayed} 周',
                  ),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
          CampusMiniShopSheet(
            run: run,
            embedded: true,
            onBuy: (id) => _shopAction('roguelikePurchase', id),
            onToggleLock: (id) => _shopAction('roguelikeToggleLock', id),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              key: const ValueKey('shop-loadout-section'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 22, color: cardLine),
                Text(context.choose('Equipment', '装备'), style: campusHeading),
                const SizedBox(height: 10),
                CampusEquippedSlots(
                  key: const ValueKey('campus-equipped-items'),
                  keyPrefix: 'campus-equipped-item-slot',
                  run: run,
                  onUnequip: (id) => _shopAction('roguelikeUnequip', id),
                ),
                const SizedBox(height: 12),
                Text(context.choose('Owned equipment', '已拥有装备')),
                CampusOwnedItemGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-owned-equipment',
                  onEquip: (id) => _shopAction('roguelikeEquip', id),
                ),
                const Divider(height: 22, color: cardLine),
                Text(context.choose('Consumables', '消耗品'),
                    style: campusHeading),
                CampusConsumableGrid(
                  run: run,
                  shrinkWrap: true,
                  keyPrefix: 'shop-consumable',
                  onUse: (id) => _shopAction('roguelikeUseItem', id),
                ),
              ],
            ),
          ),
        ],
      );

  String _timeLabel() {
    if (run.campaignWeeks <= CampusRoguelikeEngine.sprintCampaignWeeks) {
      return context.choose(
        'Week ${run.weekInSession} / ${run.campaignWeeks}',
        '第 ${run.weekInSession} / ${run.campaignWeeks} 周',
      );
    }
    final maxInSession =
        CampusRoguelikeEngine.maxWeeksInSession(run.sessionIndex);
    return context.choose(
      'S${run.sessionIndex} · Week ${run.weekInSession}/$maxInSession',
      '第 ${run.sessionIndex} 期 · 第 ${run.weekInSession}/$maxInSession 周',
    );
  }


  String _routeLabel(bool chinese) {
    final route = switch (run.goal) {
      'gpa' => 'perfect_gpa',
      'research' => 'tech_lover',
      'romance' => 'romance',
      'life' => 'have_fun',
      _ => run.traitId,
    };
    return switch (route) {
      'perfect_gpa' => chinese ? '学业优先' : 'Academic focus',
      'tech_lover' => chinese ? '技术探索' : 'Tech exploration',
      'have_fun' => chinese ? '校园生活' : 'Campus life',
      'popular_maybe' => chinese ? '社交交流' : 'Social life',
      'romance' => chinese ? '感情路线' : 'Romance',
      _ => chinese ? '自由探索' : 'Open exploration',
    };
  }
}

class _WeeklyRoutinePatternPainter extends CustomPainter {
  const _WeeklyRoutinePatternPainter({
    required this.courseCode,
    required this.accent,
  });

  final String courseCode;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = accent.withValues(alpha: .065)
      ..strokeWidth = 1.0;
    const step = 22.0;
    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * .45, size.height),
        gridPaint,
      );
    }
    final dotPaint = Paint()..color = accent.withValues(alpha: .08);
    for (var x = 14.0; x < size.width; x += 36) {
      for (var y = 14.0; y < size.height; y += 32) {
        canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
      }
    }
    final tp = TextPainter(
      text: TextSpan(
        text: courseCode.toUpperCase(),
        style: TextStyle(
          color: accent.withValues(alpha: .085),
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 3.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 14, 10));
  }

  @override
  bool shouldRepaint(_WeeklyRoutinePatternPainter oldDelegate) =>
      oldDelegate.courseCode != courseCode || oldDelegate.accent != accent;
}

class _StatusCardEditorialBackdrop extends CustomPainter {
  const _StatusCardEditorialBackdrop({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawCircle(
      Offset(size.width - 36, size.height * 0.48),
      size.height * 0.62,
      Paint()..color = accent.withValues(alpha: .06),
    );
    final arcPaint = Paint()
      ..color = accent.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width - 14, 14), radius: 34),
      1.6,
      1.55,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width - 14, 14), radius: 44),
      1.75,
      1.25,
      false,
      arcPaint..color = accent.withValues(alpha: .08),
    );
    final linePaint = Paint()
      ..color = accent.withValues(alpha: .11)
      ..strokeWidth = 0.85;
    final rightEdge = size.width * 0.60;
    for (double y = 32; y < size.height - 12; y += 26) {
      canvas.drawLine(Offset(15, y), Offset(rightEdge, y), linePaint);
    }
    canvas.drawLine(
      Offset(6, 14),
      Offset(6, size.height - 14),
      Paint()
        ..color = accent.withValues(alpha: .42)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    // Keep the portrait top-left clear for the ambient mini character.
  }

  @override
  bool shouldRepaint(covariant _StatusCardEditorialBackdrop old) =>
      old.accent != accent;
}

class _SparklingBackpackHandle extends StatefulWidget {
  const _SparklingBackpackHandle({
    required this.totalCount,
    required this.sparkling,
    required this.onTap,
  });

  final int totalCount;
  final bool sparkling;
  final VoidCallback? onTap;

  @override
  State<_SparklingBackpackHandle> createState() =>
      _SparklingBackpackHandleState();
}

class _SparklingBackpackHandleState extends State<_SparklingBackpackHandle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        !MediaQuery.disableAnimationsOf(context) && TickerMode.of(context);
    if (animate && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!animate) {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final accent = widget.sparkling ? seafoam : softInk;
    final fill = Color.lerp(surfaceCard, accent, widget.sparkling ? .11 : .06)!;
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, child) {
        final wave = reduced
            ? 0.0
            : 0.5 + 0.5 * math.sin(_clock.value * math.pi * 2);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: fill,
              elevation: widget.sparkling ? 2.5 : 1.5,
              shadowColor: accent.withValues(alpha: .22),
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(13)),
              child: InkWell(
                key: const ValueKey('campus-docked-backpack-handle'),
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(13)),
                onTap: widget.onTap,
                child: Container(
                  width: 38,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(13)),
                    border: Border(
                      top: BorderSide(
                          color: accent.withValues(
                              alpha: widget.sparkling
                                  ? (.42 + .36 * wave)
                                  : .36),
                          width: 1.2),
                      left: BorderSide(
                          color: accent.withValues(
                              alpha: widget.sparkling
                                  ? (.42 + .36 * wave)
                                  : .36),
                          width: 1.2),
                      bottom: BorderSide(
                          color: accent.withValues(
                              alpha: widget.sparkling
                                  ? (.42 + .36 * wave)
                                  : .36),
                          width: 1.2),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.sparkling
                            ? Icons.backpack_rounded
                            : Icons.backpack_outlined,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${widget.totalCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!reduced)
              Positioned(
                left: -12,
                top: -10,
                right: 2,
                bottom: -10,
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _BackpackStarTwinklePainter(
                        clock: _clock,
                        active: widget.sparkling,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BackpackStarTwinklePainter extends CustomPainter {
  _BackpackStarTwinklePainter({required this.clock, required this.active})
      : super(repaint: clock);

  final Animation<double> clock;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final stars = active
        ? const [
            (Offset(.16, .16), 6.2, 0.0, Color(0xffd9a426)),
            (Offset(.08, .54), 4.6, 0.28, Color(0xff2c8c63)),
            (Offset(.24, .86), 5.6, 0.56, Color(0xff4a8ed4)),
            (Offset(.68, .10), 4.2, 0.78, Color(0xffe0b545)),
          ]
        : const [
            (Offset(.18, .20), 4.8, 0.0, Color(0xffd4a942)),
            (Offset(.14, .82), 3.8, 0.5, Color(0xff6da38b)),
          ];
    for (final (anchor, baseRadius, offset, color) in stars) {
      final phase = ((clock.value + offset) % 1.0);
      final twinkle = math.pow(math.sin(phase * math.pi), 2).toDouble();
      if (twinkle < 0.06) continue;
      final alpha = active ? (0.18 + 0.78 * twinkle) : (0.08 + 0.42 * twinkle);
      drawCampusFxStar(
        canvas,
        Offset(anchor.dx * size.width, anchor.dy * size.height),
        baseRadius * (0.55 + 0.55 * twinkle),
        Paint()..color = color.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackpackStarTwinklePainter old) =>
      old.clock != clock || old.active != active;
}

