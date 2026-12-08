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
    this.onCustomizeContact,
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
  final Future<CampusActionMetrics?> Function(
    String taskId,
    CampusRun draft,
    CampusActionSettlement? settlement,
  )? onSettleAction;
  final Future<bool> Function(String actionId, String source, String eventId,
      String sceneKey, int week)? onDiscoverScene;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final Future<bool> Function(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
  })? onCustomizeContact;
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
            label: 'Campus',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Courses',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: _collectionIcon(context, Icons.collections_bookmark_outlined),
            selectedIcon:
                _collectionIcon(context, Icons.collections_bookmark_rounded),
            label: 'Collection',
          ),
        ],
      );

  Widget _collectionIcon(BuildContext context, IconData icon) {
    if (unreadAchievements == 0) return Icon(icon);
    final label = unreadAchievements > 99 ? '99+' : '$unreadAchievements';
    return Semantics(
      label: context.choose(
          '$unreadAchievements new achievements', '$unreadAchievements 项新成就'),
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

class _SyncGlowPulse extends StatefulWidget {
  const _SyncGlowPulse({
    required this.active,
    required this.color,
    required this.borderRadius,
    this.fillColor,
    this.wiggle = false,
    required this.child,
  });

  final bool active;
  final Color color;
  final double borderRadius;
  final Color? fillColor;
  final bool wiggle;
  final Widget child;

  @override
  State<_SyncGlowPulse> createState() => _SyncGlowPulseState();
}

class _SyncGlowPulseState extends State<_SyncGlowPulse>
    with SingleTickerProviderStateMixin {
  static const _period = Duration(milliseconds: 3000);

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _period,
  );

  void _sync() {
    final animate = widget.active &&
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context);
    if (animate) {
      if (!_pulse.isAnimating) {
        final periodMs = _period.inMilliseconds;
        final phase =
            (DateTime.now().millisecondsSinceEpoch % periodMs) / periodMs;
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
      builder: (context, child) {
        final t = _pulse.value;
        final wiggleAngle = widget.wiggle && t >= 0.06 && t <= 0.28
            ? math.sin(((t - 0.06) / 0.22) * math.pi * 4) *
                0.018 *
                (1.0 - (t - 0.06) / 0.22)
            : 0.0;
        final content = Stack(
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
        );
        if (!widget.wiggle || wiggleAngle == 0.0) return content;
        return Transform.rotate(angle: wiggleAngle, child: content);
      },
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
    // behind the text & icon during the first part of the cycle, then rest.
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

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  void _updateDashboard(VoidCallback update) => setState(update);

  late AchievementState _achievementState;
  CampusTask? _activeTask;
  CampusWeeklyClassSession? _activeWeeklyClass;
  bool _weeklyClassScheduled = false;
  bool _weeklyFestivalScheduled = false;
  bool _showingRoutineIntro = false;
  bool _inWeeklyPreEvent = false;
  int? _routineIntroShownWeek;
  Timer? _routineIntroTimer;

  DialogueScene? _dialogue;
  int _activityAmbientCue = 0;
  bool _settlingChoice = false;
  CampusDialogueSettlement? _eventSettlement;
  bool get _eventSettled => _eventSettlement != null;
  CampusRun? _settledEventRun;
  VoidCallback? _afterEvent;
  String? _pendingActionId;
  String? _pendingEventId;
  String? _pendingTargetContactId;
  int? _pendingTaskCardId;
  int? _choosingMealForTask;

  CampusStoryEffect? _pendingStoryEffect;
  int _activeSceneOccurrence = 1;
  bool _busy = false;
  String? _armedOptionKey;
  String _selectedActivityArea = 'meal';
  bool _backpackOpen = false;
  double? _backpackHandleTop;
  String? _armedBackpackItemId;
  DateTime? _armedAt;
  int _scrollDisarmToken = 0;

  bool _weekendPromptScheduled = false;
  bool _showingWeekRecap = false;
  final _weekNotices = CampusWeekNotices();
  int? _lastLowEnergyNoticeWeek;
  int? _weekToWelcome;
  String? _justMet;
  (int, CampusPhase)? _failedWeekend;

  @override
  void dispose() {
    _routineIntroTimer?.cancel();
    CampusAudio.setScene(CampusBgmScene.daily);

    _weekNotices.dispose();
    super.dispose();
  }

  late CampusTab _selectedTab;
  final int _peopleOpenRequest = 0;
  final Map<CampusTab, bool> _hudStatsExpanded = {
    for (final tab in CampusTab.values) tab: tab == CampusTab.campus,
  };
  int _previousTabIndex = 0;
  bool _showNextWeekInShop = false;
  bool _editingCourses = false;

  bool get _courseSelectionRequired => run.courseSelectionOpen;

  CampusRun? _previewRun;
  CampusRun get run => _previewRun ?? widget.run;

  Future<CampusActionMetrics?> _commitActionDraft(
    String actionId,
    CampusRun draft, [
    CampusActionSettlement? settlement,
  ]) async {
    final dispatch = widget.onSettleAction;
    if (dispatch != null) return dispatch(actionId, draft, settlement);

    // A standalone dashboard can be hosted without a save controller.
    final buff = CampusWeeklyClassEngine.choiceFor(actionId);
    final metrics = buff != null
        ? CampusWeeklyClassEngine.settle(draft, buff)
        : await widget.onAction(actionId) ? emptyCampusActionMetrics : null;
    if (metrics != null) _previewRun = draft;
    return metrics;
  }

  int get _actionSlot => run.counters.actionSlot;

  @override
  void initState() {
    super.initState();
    _achievementState = AchievementState.fromJson(widget.achievementStateJson);
    _selectedTab = widget.initialTab ??
        (_courseSelectionRequired ? CampusTab.courses : CampusTab.campus);
    _previousTabIndex = _selectedTab.index;
    _editingCourses = widget.editCoursesOnOpen && run.canEditCurrentCourses;
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      if (_routineIntroShownWeek != run.totalWeekPlayed) {
        _routineIntroShownWeek = run.totalWeekPlayed;
        _showingRoutineIntro = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_showingRoutineIntro) return;
          if (MediaQuery.disableAnimationsOf(context)) {
            _enterWeeklyRoutineFromIntro();
          }
        });
      } else {
        _applyWeeklyClassState();
      }
    }
    _scheduleWeekendShopPrompt();
  }

  @override
  void didUpdateWidget(covariant CampusRoguelikeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run)) _previewRun = null;
    if (oldWidget.achievementStateJson != widget.achievementStateJson) {
      _achievementState =
          AchievementState.fromJson(widget.achievementStateJson);
    }
    CampusTaskBoardEngine.ensureBoard(run);
    if (_canOpenWeeklyClass) {
      if (_routineIntroShownWeek != run.totalWeekPlayed) {
        _routineIntroShownWeek = run.totalWeekPlayed;
        _showingRoutineIntro = true;
      } else {
        _applyWeeklyClassState();
      }
    }
    _scheduleWeekendShopPrompt();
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
      unawaited(_weekNotices.nextWeek(context, welcome,
          interSchoolUnlocked: welcome == interSchoolUnlockWeek(run)));
    } else if (!_weekendPromptScheduled) {
      _weekNotices.dismiss();
    }
  }

  void _openCourses() => _selectTab(CampusTab.courses.index);

  @override
  Widget build(BuildContext context) {
    final showingFinale = _activeTask == null &&
        run.phase == CampusPhase.finale &&
        widget.catalog != null;
    CampusAudio.setScene(_musicForPage(showingFinale));
    _scheduleWeeklyClass();
    _scheduleWeeklyFestival();
    if (showingFinale) {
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
                          duration: MediaQuery.disableAnimationsOf(context) ||
                                  _selectedTab.index == _previousTabIndex
                              ? Duration.zero
                              : (_previousTabIndex == CampusTab.shop.index &&
                                      _selectedTab == CampusTab.campus)
                                  ? const Duration(milliseconds: 620)
                                  : const Duration(milliseconds: 340),
                          curve: Curves.easeInOutCubic,
                          tween: Tween(begin: 0.0, end: 1.0),
                          builder: (context, t, child) {
                            final sameTab =
                                _selectedTab.index == _previousTabIndex;
                            final fromShopToCampus =
                                _previousTabIndex == CampusTab.shop.index &&
                                    _selectedTab == CampusTab.campus;
                            final dx = fromShopToCampus
                                ? -0.36 * (1 - t)
                                : sameTab
                                    ? 0.0
                                    : (_selectedTab.index > _previousTabIndex
                                            ? 0.16
                                            : -0.16) *
                                        (1 - t);
                            return FractionalTranslation(
                              key: ValueKey(
                                  'tab-translation-${_selectedTab.index}'),
                              translation: Offset(dx, 0),
                              child: Opacity(
                                key: ValueKey(
                                    'tab-opacity-${_selectedTab.index}'),
                                opacity: sameTab
                                    ? 1.0
                                    : (0.45 + 0.55 * t).clamp(0.0, 1.0),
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
                              _DashboardCoursesTab(
                                run: run,
                                canClose: !_courseSelectionRequired,
                                busy: _busy,
                                editing: _editingCourses,
                                selectionRequired: _courseSelectionRequired,
                                onToggleEdit: () => setState(() => _editingCourses = !_editingCourses),
                                onSave: _saveCourses,
                              ),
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

  ({
    CampusTask entry,
    DialogueScene dialogue,
    CampusTask visualTask,
    CampusSceneSpec spec,
    CampusEventContact? contact,
  })? _presentation;

  List<({String id, String name, String role, bool isCrush, bool hasInvite})>
      _unlockedClassmates(BuildContext context) {
    final peerIds = <String>{
      ...campusPeers.keys,
      ...campusRecurringContacts.keys,
      ...run.crushIds,
    };
    final result =
        <({String id, String name, String role, bool isCrush, bool hasInvite})>[];
    for (final id in peerIds) {
      if (!run.hasMetClassmate(id)) continue;
      final pair = run.classmateName(id);
      final customRole = run.contactRoles[id];
      final isCrush = run.crushIds.contains(id) ||
          CampusClassmateRoster.crushSlots.contains(id);
      final node = run.socialNetwork[id];
      final hasInvite = (node?.pendingMilestoneLevels.isNotEmpty ?? false);
      result.add((
        id: id,
        name: campusContactDisplayName(pair, context.isChinese),
        role: (customRole != null && customRole.trim().isNotEmpty)
            ? customRole.trim()
            : isCrush
                ? context.choose('Crush', '心动对象')
                : id == 'roommate'
                    ? context.choose('Roommate', '室友')
                    : context.choose('Classmate', '同学'),
        isCrush: isCrush,
        hasInvite: hasInvite,
      ));
    }
    return result;
  }

  List<({String id, String name, String role})> _unlockedProfessors(
      BuildContext context) {
    final professors = <({String id, String name, String role})>[];
    final seenProf = <String>{};
    for (final course in run.enrolledCourseIds) {
      final pair = run.instructor(course);
      if (!run.hasMetProfessor(pair.$2) || !seenProf.add(pair.$2)) continue;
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
    return professors;
  }

  Future<bool> _customizeContact(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
  }) async {
    final persist = widget.onCustomizeContact;
    final changed = persist == null ||
        await persist(
          id,
          name: name,
          role: role,
          lookName: lookName,
          isCrush: isCrush,
        );
    if (changed && mounted) {
      setState(() {
        if (persist == null) {
          run.applyContactCustomization(
            id,
            name: name,
            role: role,
            lookName: lookName,
            isCrush: isCrush,
          );
        }
      });
    }
    return changed;
  }

  void _invitePersonDirectly({
    required String targetId,
    required String displayName,
    required bool isProfessor,
    required bool isCrush,
  }) {
    if (isProfessor) {
      final cleanId =
          targetId.startsWith('professor:') ? targetId : 'professor:$targetId';
      _startAction(
        (
          actionId: 'class',
          title: context.choose(
            'Office hours with $displayName',
            '约 $displayName 聊聊（Office Hours）',
          ),
          detail: context.choose(
            'Email $displayName for office hours or coffee chat',
            '给 $displayName 发邮件约 Office Hours 或咖啡聊聊',
          ),
          icon: Icons.mail_outline_rounded,
          sceneSource: 'officeMap',
          color: sky,
          eventId: null,
          forceDialogue: false,
        ),
        targetContactId: cleanId,
      );
      return;
    }
    _startAction(
      (
        actionId: isCrush ? 'meal' : 'social',
        title: isCrush
            ? context.choose('Meet $displayName', '约 $displayName 单独散步')
            : context.choose('Hang out with $displayName', '约 $displayName 一起活动'),
        detail: isCrush
            ? context.choose(
                'Invite $displayName for a walk or drink',
                '约 $displayName 一起散步 / 喝杯东西',
              )
            : context.choose(
                'Message $displayName to catch up on campus',
                '约 $displayName 在校园里一起活动',
              ),
        icon: isCrush
            ? Icons.favorite_outline_rounded
            : Icons.chat_bubble_outline_rounded,
        sceneSource: isCrush ? 'dateMeet' : 'peerMeal',
        color: isCrush ? const Color(0xff943d42) : alert,
        eventId: null,
        forceDialogue: false,
      ),
      targetContactId: targetId,
    );
  }

  Future<void> _openPeopleInviteSheet(BuildContext context) async {
    if (_busy || _weekendPromptScheduled) return;
    final classmates = _unlockedClassmates(context);
    final professors = _unlockedProfessors(context);
    if (classmates.isEmpty && professors.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: panelInk,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final currentClassmates = _unlockedClassmates(sheetContext);
          final currentProfessors = _unlockedProfessors(sheetContext);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        sheetContext.choose(
                            'Invite someone directly', '直接约认识的人'),
                        style: campusHeading.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      for (final person in currentClassmates)
                        Builder(builder: (context) {
                          final contact = campusContactById(run, person.id);
                          final pts = run.socialNetwork[person.id]?.familiarityPoints ??
                              0;
                          final style = campusPersonStyle(run, contact.styleKey,
                              playerLook: widget.appearance.look);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Material(
                              color: surfaceCard,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                                side: BorderSide(
                                  color: person.hasInvite
                                      ? alert
                                      : person.isCrush
                                          ? const Color(0xff943d42)
                                              .withValues(alpha: .42)
                                          : cardLine,
                                  width: person.hasInvite ? 1.4 : 1.0,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _invitePersonDirectly(
                                    targetId: person.id,
                                    displayName: person.name,
                                    isProfessor: false,
                                    isCrush: person.isCrush,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  child: Row(
                                    children: [
                                      CampusContactAvatar(
                                        person.isCrush
                                            ? CampusBond.romance
                                            : CampusBond.friendship,
                                        size: 38,
                                        npc: style,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    person.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: gameInk,
                                                    ),
                                                  ),
                                                ),
                                                if (person.hasInvite) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 1.5),
                                                    decoration: BoxDecoration(
                                                      color: socialClayMist,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              999),
                                                    ),
                                                    child: Text(
                                                      sheetContext.choose(
                                                          'Invited you',
                                                          '发来邀请'),
                                                      style: const TextStyle(
                                                        color: alert,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            Text(
                                              '${person.role} · ${sheetContext.choose('Affinity $pts', '好感 $pts')}',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: person.isCrush
                                                    ? const Color(0xff943d42)
                                                    : softInk,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: sheetContext.choose(
                                            'Customize identity', '自定义身份'),
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 17,
                                        color: softInk,
                                        onPressed: () async {
                                          await showCampusContactEditor(
                                            sheetContext,
                                            name: person.name,
                                            isClassmate: true,
                                            initialRole:
                                                run.contactRoles[person.id] ??
                                                    '',
                                            initialLook: style.namedPortrait,
                                            initialIsCrush: person.isCrush,
                                            onSave: ({
                                              required String name,
                                              String? role,
                                              String? lookName,
                                              bool? isCrush,
                                            }) async {
                                              final changed =
                                                  await _customizeContact(
                                                person.id,
                                                name: name,
                                                role: role,
                                                lookName: lookName,
                                                isCrush: isCrush,
                                              );
                                              if (changed &&
                                                  sheetContext.mounted) {
                                                setSheetState(() {});
                                              }
                                              return changed;
                                            },
                                          );
                                        },
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      Icon(
                                        person.isCrush
                                            ? Icons.favorite_rounded
                                            : Icons.chevron_right_rounded,
                                        size: 18,
                                        color: person.isCrush
                                            ? const Color(0xff943d42)
                                            : softInk,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      for (final prof in currentProfessors)
                        Builder(builder: (context) {
                          final style =
                              campusPersonStyle(run, 'professor:${prof.id}');
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Material(
                              color: surfaceCard,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                                side: const BorderSide(color: cardLine),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _invitePersonDirectly(
                                    targetId: prof.id,
                                    displayName: prof.name,
                                    isProfessor: true,
                                    isCrush: false,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  child: Row(
                                    children: [
                                      CampusContactAvatar(
                                        CampusBond.mentor,
                                        size: 38,
                                        npc: style,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              prof.name,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                                color: gameInk,
                                              ),
                                            ),
                                            Text(
                                              prof.role,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: softInk,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.mail_outline_rounded,
                                          size: 17, color: sky),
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
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _campusPeopleInvitePanel(BuildContext context) {
    final classmates = _unlockedClassmates(context);
    final professors = _unlockedProfessors(context);
    if (classmates.isEmpty && professors.isEmpty) {
      return const SizedBox.shrink();
    }
    final totalCount = classmates.length + professors.length;
    final inviter = classmates.where((p) => p.hasInvite).firstOrNull;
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
              CampusAudio.feedbackForTabSwitch();
              unawaited(_openPeopleInviteSheet(context));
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
                      inviter != null
                          ? context.choose(
                              'Invite from ${inviter.name} · Contact ($totalCount)',
                              '来自 ${inviter.name} 的邀请 · 联系认识的人（$totalCount）',
                            )
                          : context.choose(
                              'Hang out / Contact someone ($totalCount)',
                              '找人一起 / 联系认识的人（$totalCount）',
                            ),
                      style: campusHeading.copyWith(fontSize: 14),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: softInk,
                  ),
                ],
              ),
            ),
          ),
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
    final totalCount =
        run.consumables.values.fold<int>(0, (sum, v) => sum + (v > 0 ? v : 0));
    final locked = run.lockedTaskCard;
    final hasUnlock = locked != null &&
        !locked.unlocked &&
        CampusTaskBoardEngine.unlockItemId(run, locked) != null;
    final hasDialogueBoost = _dialogue != null &&
        !_eventSettled &&
        _dialogue!.choices
            .any((c) => c.isRisky || !choiceMeetsStatRequirements(run, c));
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
          color: _characterDeepAccent,
          borderRadius: 14,
          child: _SparklingBackpackHandle(
            totalCount: totalCount,
            sparkling: sparkling,
            accentColor: _characterDeepAccent,
            onTap: _settlingChoice
                ? null
                : () {
                    CampusAudio.feedbackForTabSwitch();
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

  Color get _characterDeepAccent => Color.lerp(
        campusCharacterFxTriad(widget.appearance.look).first,
        gameInk,
        0.32,
      )!;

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
            color: _characterDeepAccent.withValues(alpha: .46),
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
                color: Color.lerp(panelInk, _characterDeepAccent, .10),
                border: const Border(bottom: BorderSide(color: cardLine)),
              ),
              child: Row(
                children: [
                  Icon(Icons.backpack_rounded,
                      size: 16, color: _characterDeepAccent),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      context.choose('Backpack', '随身背包'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: campusHeading.copyWith(
                          fontSize: 13.5, color: _characterDeepAccent),
                    ),
                  ),
                  IconButton(
                    tooltip: context.choose('Collapse', '收起'),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    iconSize: 16,
                    onPressed: () => setState(() => _backpackOpen = false),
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
                      final unlocksWeeklyTask = run.lockedTaskCard != null &&
                          !run.lockedTaskCard!.unlocked &&
                          item.rarity.index >= run.lockedTaskCard!.rarity.index;
                      final usefulNow = _backpackItemMatchesCurrent(item) ||
                          unlocksWeeklyTask;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: gameInk.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: _SyncGlowPulse(
                            active: armed || usefulNow,
                            color: seafoam,
                            borderRadius: 10,
                            wiggle: true,
                            fillColor: armed
                                ? Color.lerp(panelInk, seafoam, .12)!
                                : panelInk,
                            child: Material(
                              color: (armed || usefulNow)
                                  ? Colors.transparent
                                  : panelInk,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                key: ValueKey(
                                    'dashboard-backpack-use-${item.id}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: _busy
                                    ? null
                                    : () {
                                        if (_armedBackpackItemId != item.id) {
                                          CampusAudio.playSoftTap();
                                          final matchedAreas =
                                              _backpackItemAreas(item);
                                          setState(() {
                                            _armedBackpackItemId = item.id;
                                            if (matchedAreas.isNotEmpty &&
                                                !matchedAreas.contains(
                                                    _selectedActivityArea)) {
                                              _selectedActivityArea =
                                                  matchedAreas.first;
                                              _armedOptionKey = null;
                                            }
                                          });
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
                                      if (recommendEnergy)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Text(
                                            context.choose(
                                                'Usable now · Energy',
                                                '当前可用 · 补精力'),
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
                                            context.choose('Tap again to use →',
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

  Future<void> _pickCrushInviteTarget(_RoguelikeActionOption option) async {
    if (_busy || _weekendPromptScheduled) return;
    final candidateIds = run.crushIds.toList();
    if (candidateIds.isEmpty) {
      _startAction(option);
      return;
    }
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panelInk,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheetContext.choose('Who to invite?', '想约谁？'),
                style: campusHeading.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 10),
              for (final id in candidateIds)
                Builder(builder: (context) {
                  final contact = campusContactById(run, id);
                  final displayName = campusContactDisplayName(
                      contact.name, sheetContext.isChinese);
                  final isCrush = run.crushIds.contains(id) ||
                      CampusClassmateRoster.crushSlots.contains(id);
                  final pts = run.socialNetwork[id]?.familiarityPoints ??
                      0;
                  final style = campusPersonStyle(run, contact.styleKey,
                      playerLook: widget.appearance.look);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Material(
                      color: surfaceCard,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isCrush
                              ? const Color(0xff943d42).withValues(alpha: .45)
                              : cardLine,
                        ),
                      ),
                      child: InkWell(
                        key: ValueKey('crush-picker-$id'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Navigator.of(sheetContext).pop(id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          child: Row(
                            children: [
                              CampusContactAvatar(
                                contact.bond,
                                size: 36,
                                npc: style,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      style: const TextStyle(
                                        color: gameInk,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      isCrush
                                          ? sheetContext.choose(
                                              'Crush · Affinity $pts',
                                              '心动对象 · 好感 $pts',
                                            )
                                          : sheetContext.choose(
                                              'Classmate · Affinity $pts',
                                              '已结识同学 · 好感 $pts',
                                            ),
                                      style: const TextStyle(
                                        color: softInk,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isCrush
                                    ? Icons.favorite_rounded
                                    : Icons.chevron_right_rounded,
                                size: 18,
                                color:
                                    isCrush ? const Color(0xff943d42) : softInk,
                              ),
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
      ),
    );
    if (!mounted || selectedId == null) return;
    final contact = campusContactById(run, selectedId);
    final displayName =
        campusContactDisplayName(contact.name, context.isChinese);
    _startAction(
      (
        actionId: option.actionId,
        title: context.choose('Meet $displayName', '约 $displayName 单独出来'),
        detail: option.detail,
        icon: option.icon,
        sceneSource: option.sceneSource,
        color: option.color,
        eventId: option.eventId,
        forceDialogue: option.forceDialogue,
      ),
      targetContactId: selectedId,
    );
  }

  Widget _collectionPage() => CampusAchievementItemsPage(
        run: run,
        achievementState: _achievementState,
        peopleOpenRequest: _peopleOpenRequest,
        onInviteContact: (targetId, displayName, isProfessor) {
          if (_busy || _weekendPromptScheduled) return;
          CampusAudio.feedbackForTabSwitch();
          _selectTab(CampusTab.campus.index);
          final isCrush = !isProfessor &&
              (run.crushIds.contains(targetId) ||
                  CampusClassmateRoster.crushSlots.contains(targetId));
          _invitePersonDirectly(
            targetId: targetId,
            displayName: displayName,
            isProfessor: isProfessor,
            isCrush: isCrush,
          );
        },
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
        onCustomizeContact: _customizeContact,
      );

  Future<bool> _cashOutHit() async {
    final beforeMoney = run.money;
    final beforeEnergy = run.energy;
    final beforeEquipment = run.ownedItemIds.toSet();
    final beforeConsumables = Map<String, int>.of(run.consumables);
    final changed = await _shopAction('cashOutFlowCombo', '');
    if (!changed || !mounted) return changed;
    final settled = widget.readSettledRun?.call() ?? run;
    final dropId = [
      ...settled.ownedItemIds.where((id) => !beforeEquipment.contains(id)),
      ...settled.consumables.keys.where(
          (id) => settled.consumables[id]! > (beforeConsumables[id] ?? 0)),
    ].firstOrNull;
    final item = campusItemsById[dropId];
    final money = settled.money - beforeMoney;
    final energy = settled.energy - beforeEnergy;
    final receipt = [
      '+¥$money',
      if (energy > 0) context.choose('+$energy Energy', '+$energy 精力'),
      if (item != null) context.choose(item.nameEn, item.nameZh),
    ].join(' · ');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(receipt)));
    return true;
  }

  Future<bool> _shopAction(String action, String itemId,
      {bool itemFeedback = true}) async {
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
            'cashOutFlowCombo' =>
              CampusTaskBoardEngine.cashOutFlowCombo(run) != null,
            'roguelikeTaskBoardRefresh' =>
              CampusTaskBoardEngine.refreshBoard(run),
            'roguelikeTaskUnlock' =>
              CampusTaskBoardEngine.unlockLockedTask(run, itemId),
            'roguelikeShopRefresh' => CampusShopEngine.restockOffers(run),
            _ => false,
          };
    if (changed && mounted) {
      final settled = widget.readSettledRun?.call() ?? run;
      final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
      final purchase = action == 'roguelikePurchase';
      if (purchase) {
        CampusAudio.feedbackForShopPurchase();
      } else if (unlocks.isEmpty && itemFeedback) {
        if (action == 'roguelikeEquip') {
          final r = campusItemsById[itemId]?.rarity;
          CampusAudio.feedbackForItemRarity(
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
        unawaited(_weekNotices.achievements(context, ordered,
            run: settled, playSound: !purchase && itemFeedback));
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
                  CampusAudio.feedbackForTabSwitch();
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
                    '进入 Week ${run.totalWeekPlayed}',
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
            onRefresh: () => _shopAction('roguelikeShopRefresh', ''),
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
                CampusActiveSynergyBar(run: run),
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
      return 'Week ${run.totalWeekPlayed}/${run.campaignWeeks}';
    }
    return 'S${run.sessionIndex} · Week ${run.totalWeekPlayed}/${run.campaignWeeks}';
  }

  String _routeLabel() {
    final route = switch (run.goal) {
      'gpa' => 'perfect_gpa',
      'research' => 'tech_lover',
      'romance' => 'romance',
      'life' => 'have_fun',
      _ => run.traitId,
    };
    return switch (route) {
      'perfect_gpa' => 'Academic focus',
      'tech_lover' => 'Tech exploration',
      'have_fun' => 'Campus life',
      'popular_maybe' => 'Social life',
      'romance' => 'Romance',
      _ => 'Open exploration',
    };
  }
}

class _SparklingBackpackHandle extends StatefulWidget {
  const _SparklingBackpackHandle({
    required this.totalCount,
    required this.sparkling,
    required this.accentColor,
    required this.onTap,
  });

  final int totalCount;
  final bool sparkling;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  State<_SparklingBackpackHandle> createState() =>
      _SparklingBackpackHandleState();
}

class _SparklingBackpackHandleState extends State<_SparklingBackpackHandle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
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
    final accent = widget.accentColor;
    final fill = Color.lerp(surfaceCard, accent, widget.sparkling ? .14 : .08)!;
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, child) {
        final wave =
            reduced ? 0.0 : 0.5 + 0.5 * math.sin(_clock.value * math.pi * 2);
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
                              alpha:
                                  widget.sparkling ? (.42 + .36 * wave) : .36),
                          width: 1.2),
                      left: BorderSide(
                          color: accent.withValues(
                              alpha:
                                  widget.sparkling ? (.42 + .36 * wave) : .36),
                          width: 1.2),
                      bottom: BorderSide(
                          color: accent.withValues(
                              alpha:
                                  widget.sparkling ? (.42 + .36 * wave) : .36),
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
