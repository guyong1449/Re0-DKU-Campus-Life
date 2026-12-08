import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/engine/game_engine.dart';
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import '../workers/clock_irq_isolate.dart';
import '../workers/scheduler_isolate.dart';
import '../workers/storage_isolate.dart';

class GameController extends ChangeNotifier {
  String? requestedMeal;
  static const _storage = MethodChannel('edu.dku.cs306/storage');
  final _irq = ClockIrqIsolate();
  final clock = ValueNotifier(DateTime.now().millisecondsSinceEpoch);
  late GameCatalog catalog;
  late String _savePath;
  GameSave? save;
  bool busy = false;
  bool playVisible = false;
  bool foreground = true;
  int schedulerCalls = 0;
  int storageCalls = 0;
  int irqCalls = 0;
  double schedulerMs = 0;
  double storageMs = 0;
  String? loadError;
  String? actionError;
  bool clockRunning = false;
  bool _disposed = false;
  String? _expiredRound;
  int _pendingCampusPlaySeconds = 0;

  int get campusPlaySeconds =>
      (save?.campus?.roguelikeCounters['playSeconds'] ?? 0) +
      _pendingCampusPlaySeconds;

  Future<void> boot() async {
    busy = true;
    loadError = null;
    notifyListeners();
    try {
      final content = await Future.wait([
        rootBundle.loadString('assets/curriculum.json'),
        rootBundle.loadString('assets/events.json'),
        _storage.invokeMethod<String>('filesDirectory'),
      ]);
      catalog = GameCatalog(content[0]!, content[1]!);
      if (content[2] == null) throw StateError('无法访问 Android 本地存档目录。');
      _savePath = '${content[2]}/amcs-save.json';
      final timer = Stopwatch()..start();
      final loaded = await StorageWorker.load(_savePath);
      if (_disposed) return;
      final previousAchievements = jsonEncode(loaded.campusAchievementState);
      reconcileSavedAchievements(loaded, catalog);
      if (jsonEncode(loaded.campusAchievementState) != previousAchievements) {
        await StorageWorker.write(_savePath, loaded);
        storageCalls++;
      }
      if (_disposed) return;
      save = loaded;
      storageMs = timer.elapsedMicroseconds / 1000;
      storageCalls++;
      try {
        await _irq.start(_tick);
        clockRunning = true;
      } catch (_) {
        // A clock worker failure is visible in the monitor. Normal play still works.
        clockRunning = false;
      }
    } catch (e) {
      loadError =
          e is UnsupportedError ? '此存档由较新的版本创建。请用对应版本打开。' : '无法加载本地资料或存档。';
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> dispatch(GameAction action, [Json args = const {}]) =>
      _dispatch(action, args);

  Future<bool> dispatchCampusSettlement(String taskId, CampusRun draft) {
    if (taskId.startsWith('weekly_class:')) {
      return dispatch(GameAction.campus, {
        'action': 'roguelikeWeeklyClass',
        'week': draft.totalWeekPlayed,
        'taskId': taskId,
        'demo': draft.demo,
      });
    }
    return _dispatch(GameAction.campus, {
      'action': 'roguelikeAction',
      'taskId': taskId,
      'demo': draft.demo,
    }, draft);
  }

  Future<bool> _dispatch(GameAction action, Json args, [CampusRun? draft]) async {
    final committed = save;
    if (committed == null || busy || _disposed) return false;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      final timer = Stopwatch()..start();
      final input = draft == null ? committed : GameSave.fromJson(committed.toJson());
      if (draft != null) {
        if (draft.demo) {
          input.campusDemo = draft;
        } else {
          final committedSeconds =
              committed.campus?.roguelikeCounters['playSeconds'] ?? 0;
          final draftSeconds = draft.roguelikeCounters['playSeconds'] ?? 0;
          if (committedSeconds > draftSeconds) {
            draft.roguelikeCounters['playSeconds'] = committedSeconds;
          }
          input.campus = draft;
        }
      }
      final next = await SchedulerWorker.execute(catalog, input, action,
          args, DateTime.now().millisecondsSinceEpoch);
      schedulerMs = timer.elapsedMicroseconds / 1000;
      schedulerCalls++;
      timer.reset();
      await StorageWorker.write(_savePath, next);
      storageMs = timer.elapsedMicroseconds / 1000;
      storageCalls++;
      save = next;
      final pending = _pendingCampusPlaySeconds;
      _pendingCampusPlaySeconds = 0;
      final isFreshStart =
          action == GameAction.campus && args['action'] == 'start';
      final nextCampus = next.campus;
      if (!isFreshStart &&
          pending > 0 &&
          nextCampus != null &&
          !nextCampus.demo &&
          nextCampus.phase != CampusPhase.finale &&
          nextCampus.roguelikeCounters['campaignComplete'] != 1) {
        nextCampus.roguelikeCounters['playSeconds'] =
            (nextCampus.roguelikeCounters['playSeconds'] ?? 0) + pending;
      }
      return true;
    } catch (e) {
      actionError = e is FormatException ? e.message : '操作未保存，请重试。';
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  int secondsLeft(int deadline, int now) =>
      max(0, ((deadline - now) / 1000).ceil());

  @visibleForTesting
  void handleClockTick(int now) => _tick(now);

  void _tick(int now) {
    if (_disposed) return;
    irqCalls++;
    clock.value = now;
    final campus = save?.campus;
    if (playVisible &&
        foreground &&
        campus != null &&
        !campus.demo &&
        campus.phase != CampusPhase.finale &&
        campus.roguelikeCounters['campaignComplete'] != 1) {
      if (busy) {
        _pendingCampusPlaySeconds++;
      } else {
        campus.roguelikeCounters['playSeconds'] =
            (campus.roguelikeCounters['playSeconds'] ?? 0) + 1;
      }
    }
    final run = save?.run;
    final deadline = run?.deadline;
    if (!playVisible ||
        !foreground ||
        busy ||
        run == null ||
        deadline == null ||
        run.phase != GamePhase.planner ||
        now < deadline) {
      return;
    }
    final key = '${run.seed}:${run.semester}:${run.turn}';
    if (_expiredRound == key) return;
    _expiredRound = key;
    unawaited(dispatch(GameAction.advance));
  }

  @override
  void dispose() {
    _disposed = true;
    _irq.stop();
    clock.dispose();
    super.dispose();
  }
}
