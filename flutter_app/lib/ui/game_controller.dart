import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/engine/game_engine.dart';
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/engine/campus_gameplay_models.dart';
import '../domain/events/queued_story_rules.dart' deferred as stories;
import '../domain/models/campus_action_error.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import '../platform/web_fonts.dart';
import '../workers/clock_irq_isolate.dart';
import '../workers/scheduler_isolate.dart';
import '../workers/save_repository.dart';
import '../workers/storage_isolate.dart';
import 'widgets/campus_lounge_catalog.dart';

enum GameLoadFailure { newerSave, unreadableData, resources }

class GameController extends ChangeNotifier {
  GameController({SaveRepository? repository})
      : _repository = repository ?? LocalFileSaveRepository();
  final SaveRepository _repository;
  final _irq = ClockIrqIsolate();
  final clock = ValueNotifier(DateTime.now().millisecondsSinceEpoch);
  late GameCatalog catalog;
  GameSave? save;
  bool busy = false;
  bool playVisible = false;
  bool foreground = true;
  int schedulerCalls = 0;
  int storageCalls = 0;
  int irqCalls = 0;
  double schedulerMs = 0;
  double storageMs = 0;
  GameLoadFailure? loadError;
  (String, String)? actionError;
  bool clockRunning = false;
  bool _disposed = false;
  bool _catalogReady = false;
  bool _writingSave = false;
  int _pendingCampusPlaySeconds = 0;

  int get campusPlaySeconds =>
      (save?.campus?.roguelikeCounters['playSeconds'] ?? 0) +
      _pendingCampusPlaySeconds;

  // Measure each successful repository operation separately, including
  // queueing and isolate transfer but excluding controller-side migrations.
  Future<T> _measureStorage<T>(Future<T> Function() operation) async {
    final timer = Stopwatch()..start();
    final result = await operation();
    storageMs = timer.elapsedMicroseconds / 1000;
    storageCalls++;
    return result;
  }

  Future<void> boot({
    GameSave? initialProfile,
    Future<bool> Function(GameSave)? createIfAbsent,
  }) async {
    if (_disposed || busy) return;
    busy = true;
    loadError = null;
    notifyListeners();
    try {
      if (!_catalogReady) {
        try {
          // A cached failed Future would make every retry fail immediately.
          final content = await Future.wait([
            rootBundle.loadString('assets/curriculum.json', cache: !kIsWeb),
            rootBundle.loadString('assets/events.json', cache: !kIsWeb),
          ]);
          catalog = GameCatalog(content[0], content[1]);
          _catalogReady = true;
        } catch (_) {
          loadError = GameLoadFailure.resources;
          return;
        }
      }
      // Only claim a new profile after the catalog is ready. Initialize it
      // once, before storage, so a fresh visit needs no migration or backup.
      if (initialProfile != null && createIfAbsent != null) {
        _normalizeLoungeSelections(initialProfile);
        reconcileSavedAchievements(initialProfile, catalog);
        if (await _measureStorage(() => createIfAbsent(initialProfile))) {
          if (_disposed) return;
          save = initialProfile;
          await _startClock();
          return;
        }
      }
      final loaded = await _measureStorage(_repository.load);
      if (_disposed) return;
      final loungeUpdated = _normalizeLoungeSelections(loaded);
      if (!await _prepareSave(loaded)) {
        loadError = GameLoadFailure.resources;
        return;
      }
      if (_disposed) return;
      final previousAchievements = jsonEncode(loaded.campusAchievementState);
      reconcileSavedAchievements(loaded, catalog);
      if (loungeUpdated ||
          jsonEncode(loaded.campusAchievementState) != previousAchievements) {
        try {
          await _measureStorage(() => _repository.save(loaded));
        } catch (e, st) {
          debugPrint('Failed to persist migrated save during boot: $e\n$st');
          actionError = (
            'Your save loaded, but migrated settings could not be saved yet.',
            '存档已加载，但迁移后的设置暂时未能写回磁盘。',
          );
        }
      }
      if (_disposed) return;
      save = loaded;
      await _startClock();
    } catch (e) {
      loadError = e is SaveFromNewerVersionError
          ? GameLoadFailure.newerSave
          : GameLoadFailure.unreadableData;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  static bool _normalizeLoungeSelections(GameSave save) {
    final previous = (
      save.loungeBackdropId,
      save.loungeActivityOverride,
      save.loungeExpressionOverride,
      save.loungeFxOverride,
    );
    final next = (
      normalizeCampusLoungeSceneId(previous.$1),
      normalizeCampusLoungeActivityId(previous.$2),
      normalizeCampusLoungeExpressionOverride(previous.$3),
      normalizeCampusLoungeFxOverride(previous.$4),
    );
    if (next == previous) return false;
    save
      ..loungeBackdropId = next.$1
      ..loungeActivityOverride = next.$2
      ..loungeExpressionOverride = next.$3
      ..loungeFxOverride = next.$4;
    return true;
  }

  // Wait for dependencies before displaying user-supplied text or mutating
  // the loaded save. Download failures and invalid saves have different UI.
  static Future<bool> _prepareSave(GameSave save) async {
    final runs = {
      ...save.campusSlots.values,
      if (save.campus case final active?) active,
    };
    final toSchedule = runs.where((run) =>
        !run.demo &&
        run.enrolledCourseIds.isNotEmpty &&
        run.phase != CampusPhase.finale &&
        run.roguelikeCounters['campaignComplete'] != 1).toList();
    try {
      await Future.wait([
        if (toSchedule.isNotEmpty) stories.loadLibrary(),
        if (kIsWeb && (runs.isNotEmpty || save.campusSlotNames.isNotEmpty ||
            save.studentName.isNotEmpty)) ensureGameFonts(),
      ]);
    } catch (_) {
      return false;
    }
    for (final run in toSchedule) {
      stories.ensureWeeklyExtraEventsScheduled(run);
    }
    return true;
  }

  Future<void> _startClock() async {
    if (clockRunning || _disposed) return;
    try {
      await _irq.start(_tick);
      if (!_disposed) clockRunning = true;
    } catch (_) {
      // Normal play can continue without the clock worker.
      clockRunning = false;
    }
  }

  bool get canRestoreBackup =>
      save != null ||
      (_catalogReady && loadError == GameLoadFailure.unreadableData);

  bool get canStartFreshSave =>
      _catalogReady &&
      save == null &&
      loadError == GameLoadFailure.unreadableData;

  Future<bool> startFreshSave() async {
    if (_disposed || busy || !canStartFreshSave) return false;
    busy = true;
    _writingSave = true;
    actionError = null;
    notifyListeners();
    try {
      final fresh = GameSave();
      _normalizeLoungeSelections(fresh);
      reconcileSavedAchievements(fresh, catalog);
      await _measureStorage(() => _repository.save(fresh));
      if (_disposed) return false;
      save = fresh;
      loadError = null;
      _pendingCampusPlaySeconds = 0;
      await _startClock();
      return true;
    } catch (_) {
      actionError =
          ('Could not write the new save. Try again.', '新存档写入失败，请重试。');
      return false;
    } finally {
      _writingSave = false;
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> dispatch(GameAction action, [Json args = const {}]) async =>
      await _dispatch(action, args) != null;

  Future<bool> restoreBackup(GameSave incoming,
      {required GameSave? expected}) async {
    if (_disposed || busy || !canRestoreBackup || !identical(save, expected)) {
      return false;
    }
    busy = true;
    _writingSave = true;
    actionError = null;
    notifyListeners();
    try {
      _normalizeLoungeSelections(incoming);
      if (!await _prepareSave(incoming)) {
        actionError = (
          'Could not load game files. Check your connection and try again.',
          '游戏资源加载失败，请检查网络后重试。',
        );
        return false;
      }
      if (_disposed) return false;
      reconcileSavedAchievements(incoming, catalog);
      await _measureStorage(() => _repository.save(incoming));
      if (_disposed) return false;
      save = incoming;
      loadError = null;
      _pendingCampusPlaySeconds = 0;
      if (expected == null) await _startClock();
      return true;
    } catch (_) {
      actionError = (
        'Could not restore the backup save. Try again.',
        '备份存档恢复失败，请重试。',
      );
      return false;
    } finally {
      _writingSave = false;
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> saveHintPreference(CampusRun expected) async {
    final committed = save;
    if (_disposed ||
        busy ||
        committed == null ||
        !identical(committed.campus, expected)) {
      return false;
    }
    busy = true;
    _writingSave = true;
    actionError = null;
    notifyListeners();
    try {
      committed.syncActiveCampusSlot();
      await _measureStorage(() => _repository.save(committed));
      return true;
    } catch (_) {
      actionError = ('Could not save this setting. Try again.', '设置未保存，请重试。');
      return false;
    } finally {
      _writingSave = false;
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<CampusActionMetrics?> dispatchCampusSettlement(
    String taskId,
    CampusRun expectedRun,
    CampusRun draft,
    CampusActionSettlement? settlement,
  ) {
    final committed = draft.demo ? save?.campusDemo : save?.campus;
    if (!identical(committed, expectedRun)) return Future.value(null);
    if (taskId.startsWith('weekly_class:')) {
      return _dispatch(GameAction.campus, {
        'action': 'roguelikeWeeklyClass',
        'week': draft.totalWeekPlayed,
        'taskId': taskId,
        'demo': draft.demo,
      });
    }
    return _dispatch(
        GameAction.campus,
        {
          'action': 'roguelikeAction',
          'taskId': taskId,
          'demo': draft.demo,
          if (settlement != null) 'settlement': settlement,
        },
        draft);
  }

  Future<CampusActionMetrics?> _dispatch(GameAction action, Json args,
      [CampusRun? draft]) async {
    final committed = save;
    if (committed == null || busy || _disposed) return null;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      final timer = Stopwatch()..start();
      final result = await SchedulerWorker.execute(
        catalog,
        committed,
        action,
        args,
        DateTime.now().millisecondsSinceEpoch,
        campusDraft: draft,
      );
      schedulerMs = timer.elapsedMicroseconds / 1000;
      schedulerCalls++;
      if (_disposed) return null;
      final next = result.save;
      if (action == GameAction.lounge) _normalizeLoungeSelections(next);
      final oldSlot = committed.activeCampusSlot;
      final isFreshStart =
          action == GameAction.campus && args['action'] == 'start';
      final countedRun = next.activeCampusSlot != oldSlot
          ? next.campusSlots[oldSlot]
          : (isFreshStart ? null : next.campus);
      if (countedRun != null) {
        _addPlaySeconds(countedRun, _pendingCampusPlaySeconds);
      }
      // Saving is a blocking transition, not player time. Include ticks from
      // scheduling in this write, then suspend counting until it completes.
      _writingSave = true;
      // Keep pending ticks visible against the old save until publication.
      await _measureStorage(() => _repository.save(next));
      if (_disposed) return null;
      save = next;
      _pendingCampusPlaySeconds = 0;
      final settlement = args['settlement'] as CampusActionSettlement?;
      final sparkContext = settlement?.performance?.sparkContext;
      final settledSpark = result.sparkContext;
      if (sparkContext != null && settledSpark != null) {
        sparkContext.acceptSettlement(settledSpark);
      }
      return (
        actionEnergyCost: result.actionEnergyCost,
        actionGain: result.actionGain,
        hitMilestones: result.hitMilestones,
      );
    } catch (e) {
      if (committed.campus case final run?) {
        _addPlaySeconds(run, _pendingCampusPlaySeconds);
      }
      _pendingCampusPlaySeconds = 0;
      actionError = switch (e) {
        CampusActionError() => (e.english, e.message),
        FormatException() => (
            'This action is not available. Check your selection and try again.',
            '当前无法执行这个操作，请检查选择后重试。',
          ),
        _ => ('Could not save this action. Try again.', '操作未保存，请重试。'),
      };
      return null;
    } finally {
      _writingSave = false;
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  static void _addPlaySeconds(CampusRun run, int seconds) {
    if (seconds <= 0 || run.demo) return;
    run.roguelikeCounters
        .update('playSeconds', (v) => v + seconds, ifAbsent: () => seconds);
  }

  @visibleForTesting
  void handleClockTick(int now) => _tick(now);

  void _tick(int now) {
    if (_disposed) return;
    irqCalls++;
    final campus = save?.campus;
    if (playVisible &&
        foreground &&
        !_writingSave &&
        campus != null &&
        !campus.demo &&
        campus.phase != CampusPhase.finale &&
        campus.roguelikeCounters['campaignComplete'] != 1) {
      if (busy) {
        _pendingCampusPlaySeconds++;
      } else {
        _addPlaySeconds(campus, 1);
      }
    }
    clock.value = now;
  }

  @override
  void dispose() {
    _disposed = true;
    _irq.stop();
    clock.dispose();
    super.dispose();
  }
}
