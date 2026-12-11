import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog_content.dart' show CampusTask;
import '../../domain/engine/campus_dialogue_engine.dart';
import '../../domain/engine/campus_gameplay_models.dart';
import '../../domain/engine/campus_local_outings.dart'
    show campusSeasonalOutingId, campusWeeklyInvitations, campusWeeklyOutings;
import '../../domain/engine/campus_social.dart'
    show campusFriendExtraEventContactId, resolveCampusStoryNames;
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_nav_fx.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import 'campus_event_contact.dart';
import 'campus_weekly_routine_intro.dart';

class CampusDashboardWeeklyRoutine {
  const CampusDashboardWeeklyRoutine({
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required Future<CampusActionMetrics?> Function(String, CampusRun, CampusRun,
            [CampusActionSettlement?])
        commitActionDraft,
    required this.context,
    required ValueGetter<bool> courseSelectionRequired,
    VoidCallback? maybeShowFriendExtraEvents,
    ValueGetter<String?>? readActiveCampusSlot,
    required ValueGetter<CampusRun? Function()?> readSettledRun,
    required ValueGetter<CampusRun> run,
    required CampusDashboardSceneSession sceneSession,
    required void Function(VoidCallback) updateDashboard,
    required CampusDashboardWeekSession weekSession,
  })  : _getBusy = busy,
        _chromeSession = chromeSession,
        _commitActionDraft = commitActionDraft,
        _getCourseSelectionRequired = courseSelectionRequired,
        _maybeShowFriendExtraEvents = maybeShowFriendExtraEvents,
        _readActiveCampusSlot = readActiveCampusSlot,
        _getReadSettledRun = readSettledRun,
        _getRun = run,
        _sceneSession = sceneSession,
        _updateDashboard = updateDashboard,
        _weekSession = weekSession;

  final ValueGetter<bool> _getBusy;
  final CampusDashboardChromeSession _chromeSession;
  final Future<CampusActionMetrics?> Function(String, CampusRun, CampusRun,
      [CampusActionSettlement?]) _commitActionDraft;
  final BuildContext context;
  final ValueGetter<bool> _getCourseSelectionRequired;
  final VoidCallback? _maybeShowFriendExtraEvents;
  final ValueGetter<String?>? _readActiveCampusSlot;
  final ValueGetter<CampusRun? Function()?> _getReadSettledRun;
  final ValueGetter<CampusRun> _getRun;
  final CampusDashboardSceneSession _sceneSession;
  final void Function(VoidCallback) _updateDashboard;
  final CampusDashboardWeekSession _weekSession;

  bool get _busy => _getBusy();
  bool get _courseSelectionRequired => _getCourseSelectionRequired();
  CampusRun? Function()? get _readSettledRun => _getReadSettledRun();
  CampusRun get run => _getRun();

  CampusDashboardSceneScope _sceneScope(CampusRun run) =>
      campusDashboardSceneScope(run, slotId: _readActiveCampusSlot?.call());

  bool _hasAffordableChoice(List<dynamic> choices) {
    for (final choice in choices) {
      if (!choiceMeetsStatRequirements(run, choice)) continue;
      final cost = dialogueChoiceMoneyCost(run, choice);
      final energyDelta = (choice.statDeltas['energy'] as int?) ?? 0;
      if (cost <= run.money && -energyDelta <= run.energy) return true;
    }
    return false;
  }

  ScheduledCampusStory? get _availableFestival {
    final scheduled = autoFestivalForWeek(run);
    if (scheduled == null) return null;
    final dialogue = scheduled.dialogueFor(run);
    return _hasAffordableChoice(dialogue.choices) ? scheduled : null;
  }

  List<String> _weeklyHighlights() {
    final currentWeek = run.totalWeekPlayed;
    final seasonalId = campusSeasonalOutingId(run);
    final pendingById = {
      for (final pending in run.pendingExtraEvents) pending.eventId: pending,
    };
    final candidates =
        <({String title, bool seasonal, int remainingWeeks, bool fresh, int order})>[];
    final seen = <String>{};
    var order = 0;

    void addCandidate(
      String title, {
      required bool seasonal,
      required int remainingWeeks,
      required bool fresh,
    }) {
      final trimmed = title.trim();
      if (trimmed.isEmpty || !seen.add(trimmed)) return;
      candidates.add((
        title: trimmed,
        seasonal: seasonal,
        remainingWeeks: remainingWeeks,
        fresh: fresh,
        order: order++,
      ));
    }

    for (final event in peekCampusExtraEventsForWeek(run)) {
      final pending = pendingById[event.id];
      final offeredWeek = pending?.offeredWeek ?? currentWeek;
      final dueWeek = pending?.dueWeek ??
          (currentWeek + event.deadlineWeeks - 1)
              .clamp(currentWeek, run.campaignWeeks);
      final pair = event.titleFor(run);
      addCandidate(
        context.choose(pair.$1, pair.$2),
        seasonal: false,
        remainingWeeks: (dueWeek - currentWeek).clamp(0, 99),
        fresh: offeredWeek >= currentWeek,
      );
    }
    for (final invite in campusWeeklyInvitations(run)) {
      addCandidate(
        resolveCampusStoryNames(
          run,
          context.choose(invite.title.$1, invite.title.$2),
          chinese: context.isChinese,
        ),
        seasonal: false,
        remainingWeeks: 0,
        fresh: true,
      );
    }
    for (final outing in campusWeeklyOutings(run)) {
      addCandidate(
        resolveCampusStoryNames(
          run,
          context.choose(outing.title.$1, outing.title.$2),
          chinese: context.isChinese,
        ),
        seasonal: outing.id == seasonalId,
        remainingWeeks: 0,
        fresh: true,
      );
    }

    candidates.sort((a, b) {
      if (a.seasonal != b.seasonal) return a.seasonal ? -1 : 1;
      final byLimit = a.remainingWeeks.compareTo(b.remainingWeeks);
      if (byLimit != 0) return byLimit;
      if (a.fresh != b.fresh) return a.fresh ? -1 : 1;
      return a.order.compareTo(b.order);
    });
    return [for (final item in candidates.take(6)) item.title];
  }

  void _applyWeeklyPreEventState(ScheduledCampusStory festival) {
    final source = run;
    final sceneKey = festival.sceneKeyFor(source);
    _sceneSession.open(CampusDashboardActiveScene.weeklyFestival(
      scope: _sceneScope(source),
      task: CampusTask(
        sceneKey,
        festival.title,
        festival.body,
        'life',
        1,
        1,
        sceneSource: sceneKey,
      ),
      dialogue: campusPersonalizeGenericClassmateScene(
        source,
        festival.dialogueFor(source),
      ),
      // Record the marker with the committed event settlement.
      storyEffect: (draft, _, __) {
        draft.roguelikeCounters['autoFestivalShownWeek'] =
            draft.totalWeekPlayed;
      },
      occurrence: (source.sceneSeenCount(festival.id) + 1).clamp(1, 1 << 30),
    ));
  }

  void _enterWeeklyRoutineFromIntro() {
    if (!context.mounted) return;
    if (!openNextWeeklyScene()) {
      _updateDashboard(() => _sceneSession.showingRoutineIntro = false);
      _maybeShowFriendExtraEvents?.call();
    }
  }

  void applyWeeklyRoutineIntroOrClassState() {
    if (_sceneSession.showingRoutineIntro) return;
    if (_sceneSession.routineIntroShownWeek == run.totalWeekPlayed) {
      _applyWeeklyClassState();
      return;
    }
    _sceneSession.routineIntroShownWeek = run.totalWeekPlayed;
    _sceneSession.showingRoutineIntro = true;
  }

  bool openNextWeeklyScene() {
    if (CampusWeeklyClassEngine.needsClass(run)) {
      _updateDashboard(_applyWeeklyClassState);
      return true;
    }
    final preEvent = _availableFestival;
    if (preEvent != null) {
      _updateDashboard(() => _applyWeeklyPreEventState(preEvent));
      return true;
    }
    return false;
  }

  List<({String friendName, String eventTitle})> _friendWeeklyHighlights() {
    final result = <({String friendName, String eventTitle})>[];
    for (final event in peekCampusExtraEventsForWeek(run)) {
      final friendId = campusFriendExtraEventContactId(run, event.id);
      if (friendId == null) continue;
      final friendName = run.displayNameFor(
        friendId,
        chinese: context.isChinese,
      );
      final title = event.titleFor(run);
      result.add((
        friendName: friendName,
        eventTitle: context.choose(title.$1, title.$2),
      ));
    }
    return result;
  }

  Widget buildWeeklyRoutineIntro() {
    final courses =
        CampusWeeklyClassEngine.majorCourses(run).map(courseCode).join(' · ');
    final preEvent = _availableFestival;
    return CampusWeeklyRoutineIntroCard(
      week: run.totalWeekPlayed,
      courseCodes: courses,
      preEventTitle: preEvent == null
          ? null
          : resolveCampusStoryNames(
              run,
              context.choose(preEvent.title.$1, preEvent.title.$2),
              chinese: context.isChinese,
            ),
      weeklyHighlights: _weeklyHighlights(),
      friendHighlights: _friendWeeklyHighlights(),
      onEnter: _enterWeeklyRoutineFromIntro,
    );
  }

  Future<void> quickSkipWeeklyClasses() async {
    final scene = _sceneSession.active;
    if (scene == null || scene.weeklyClass == null || !scene.canSettle) return;
    final initial = _readSettledRun?.call() ?? run;
    if (_sceneSession.closeIfStale(
        scene, _sceneScope(initial), context, _updateDashboard)) {
      return;
    }
    _updateDashboard(scene.beginSettlement);
    var latest = initial;
    try {
      while (CampusWeeklyClassEngine.needsClass(latest)) {
      final buff = latest.energy > 0
          ? WeeklyClassBuff.notes
          : WeeklyClassBuff.skip;
      final draft = CampusRun.fromJson(latest.toJson());
      final saved = await _commitActionDraft(buff.choiceId, latest, draft);
      if (!context.mounted) return;
      if (saved == null) {
        _updateDashboard(() {
          if (identical(latest, initial)) {
            scene.cancelSettlement();
          } else {
            _applyWeeklyClassState(latest);
          }
        });
        return;
      }
      latest = _readSettledRun?.call() ?? draft;
      if (_sceneSession.closeIfStale(
          scene, _sceneScope(latest), context, _updateDashboard)) {
        return;
      }
    }
    } catch (_) {
      if (context.mounted) {
        _updateDashboard(() {
          if (identical(latest, initial)) {
            scene.cancelSettlement();
          } else {
            _applyWeeklyClassState(latest);
          }
        });
      }
      rethrow;
    }
    _updateDashboard(_sceneSession.close);
  }

  bool get _weekendBlocksEntry =>
      _weekSession.weekendPromptScheduled ||
      run.roguelikeCounters['weekendShopPromptPending'] == 1;

  bool get canOpenWeeklyClass =>
      _chromeSession.selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _sceneSession.active == null &&
      !_sceneSession.showingRoutineIntro &&
      CampusWeeklyClassEngine.needsClass(run);

  bool get canOpenWeeklyFestival =>
      _chromeSession.selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _sceneSession.active == null &&
      !CampusWeeklyClassEngine.needsClass(run) &&
      !_courseSelectionRequired &&
      _availableFestival != null;

  void scheduleWeeklyFestival() {
    if (_weekSession.weeklyFestivalScheduled || !canOpenWeeklyFestival) return;
    _weekSession.weeklyFestivalScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weekSession.weeklyFestivalScheduled = false;
      if (!context.mounted || !canOpenWeeklyFestival) return;
      final festival = _availableFestival;
      if (festival != null) {
        _updateDashboard(() => _applyWeeklyPreEventState(festival));
      }
    });
  }

  void _applyWeeklyClassState([CampusRun? committedRun]) {
    final source = committedRun ?? run;
    final session = CampusWeeklyClassEngine.buildSession(source);
    _sceneSession.open(CampusDashboardActiveScene.weeklyClass(
      scope: _sceneScope(source),
      task: CampusTask(
        session.dialogue.sceneId,
        session.title,
        ('', ''),
        'academic',
        1,
        1,
        course: session.courseId,
      ),
      session: session,
      occurrence: source.sceneSeenCount(
              CampusWeeklyClassEngine.sceneKey(session.courseId)) +
          1,
    ));
  }

  void scheduleWeeklyClass() {
    if (_weekSession.weeklyClassScheduled || !canOpenWeeklyClass) return;
    _weekSession.weeklyClassScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weekSession.weeklyClassScheduled = false;
      if (!context.mounted || !canOpenWeeklyClass) return;
      _updateDashboard(applyWeeklyRoutineIntroOrClassState);
    });
  }
}
