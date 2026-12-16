import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'campus_audio_catalog.dart';

export 'campus_audio_catalog.dart' show CampusBgmScene;

/// App-wide SFX and looping campus BGM manager backed by `audioplayers`.
///
/// Gracefully no-ops platform audio calls in widget tests or environments
/// without audio bindings so tests remain completely deterministic.
class CampusAudio {
  CampusAudio._();

  static final ValueNotifier<bool> mutedNotifier = ValueNotifier<bool>(false);
  static bool get muted => mutedNotifier.value;

  static _CampusBgmPlayer? _bgmPlayer;
  static final List<AudioPlayer> _sfxPool = [];
  static int _sfxSlot = 0;
  static bool _bgmRequested = false;
  static bool _foreground = true;
  static CampusBgmScene _scene = CampusBgmScene.daily;
  static CampusBgmScene? _loadedScene;
  static Duration? _dailyPosition;
  static double _bgmVolume = 0;
  static bool _bgmPaused = true;
  static int _bgmRevision = 0;
  static Future<void> _bgmCommands = Future<void>.value();
  static const _fadeStep = Duration(milliseconds: 25);
  static const _fadeOutSteps = 4;
  static const _fadeInSteps = 6;

  static void setScene(CampusBgmScene scene) {
    if (_scene == scene) return;
    _scene = scene;
    if (_bgmRequested && !muted && _foreground) unawaited(_queueBgm());
  }

  static final AudioContext _bgmContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
    ),
  );

  static final AudioContext _sfxContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
    ),
  );

  static AudioPlayer _ensureSfxPlayer() {
    if (_sfxPool.length < 4) {
      final p = AudioPlayer();
      _sfxPool.add(p);
      return p;
    }
    return _sfxPool[(_sfxSlot++) % _sfxPool.length];
  }

  static Future<void> ensureBgmStarted() {
    if (_bgmRequested || muted || !_foreground) return _bgmCommands;
    _bgmRequested = true;
    return _queueBgm();
  }

  static Future<void> _queueBgm() {
    final revision = ++_bgmRevision;
    _bgmCommands = _bgmCommands.then((_) async {
      if (revision != _bgmRevision) return;
      try {
        await _syncBgm(revision);
      } catch (error) {
        if (revision == _bgmRevision) _bgmRequested = false;
        if (kDebugMode) debugPrint('CampusAudio BGM unavailable: $error');
      }
    });
    return _bgmCommands;
  }

  static Future<void> _syncBgm(int revision) async {
    if (muted || !_foreground) {
      if (!_bgmPaused) {
        await _bgmPlayer?.pause();
        _bgmPaused = true;
      }
      return;
    }

    _bgmPlayer ??= await _CampusBgmPlayer.open(_bgmContext);
    if (revision != _bgmRevision) return;

    final player = _bgmPlayer!;
    final next = _scene;
    if (_loadedScene != next) {
      if (_loadedScene != null) {
        if (!_bgmPaused) {
          await _fadeBgm(player, 0, _fadeOutSteps, revision);
        }
        if (revision != _bgmRevision) return;
        if (_loadedScene == CampusBgmScene.daily) {
          _dailyPosition = await player.getCurrentPosition();
        }
        if (revision != _bgmRevision) return;
        await player.stop();
        _loadedScene = null;
        _bgmPaused = true;
        if (revision != _bgmRevision) return;
      }
      await player.play(
        '$campusAudioAssetDirectory${next.file}',
        volume: 0,
        position: next == CampusBgmScene.daily ? _dailyPosition : null,
      );
      _bgmVolume = 0;
      _loadedScene = next;
      _bgmPaused = false;
    } else if (_bgmPaused) {
      await player.setVolume(0);
      _bgmVolume = 0;
      await player.resume();
      _bgmPaused = false;
    }
    await _fadeBgm(
        player, campusPlaybackVolume(next.volume), _fadeInSteps, revision);
  }

  static Future<void> _fadeBgm(
    _CampusBgmPlayer player,
    double target,
    int steps,
    int revision,
  ) async {
    final start = _bgmVolume;
    if (start == target) return;
    for (var step = 1; step <= steps; step++) {
      await Future<void>.delayed(_fadeStep);
      if (revision != _bgmRevision) return;
      final t = step / steps;
      final eased = t * t * (3 - 2 * t);
      final volume = start + (target - start) * eased;
      await player.setVolume(volume);
      _bgmVolume = volume;
    }
  }

  static Future<void> setAppForeground(bool foreground) {
    if (_foreground == foreground) return _bgmCommands;
    _foreground = foreground;
    if (_bgmRequested) return _queueBgm();
    return kIsWeb ? Future<void>.value() : ensureBgmStarted();
  }

  static Future<void> toggleMute() async {
    mutedNotifier.value = !muted;
    await (_bgmRequested ? _queueBgm() : ensureBgmStarted());
    if (!muted && _foreground) playSoftTap();
  }

  static void feedbackForHeadPat({bool angry = false}) {
    if (muted) return;
    unawaited(ensureBgmStarted());
    if (angry) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  static void playSoftTap() {
    if (muted) return;
    HapticFeedback.selectionClick();
    _cue(CampusSoundCue.softTap);
  }

  static void playChoiceTap() => _cue(CampusSoundCue.softTap);

  static void feedbackForChoiceSettlement({
    int affinity = 0,
    bool recovery = false,
  }) {
    if (muted) return;
    if (affinity >= 5) {
      HapticFeedback.mediumImpact();
    } else if (affinity > 0 || recovery) {
      HapticFeedback.lightImpact();
    }
  }

  static void playCheckResult({required bool success}) => _cue(
        success ? CampusSoundCue.checkSuccess : CampusSoundCue.checkMiss,
      );

  static void playWeekStart() => _cue(CampusSoundCue.weekStart);

  static void playWeekRecap({required bool milestone}) => _cue(
        milestone ? CampusSoundCue.stageComplete : CampusSoundCue.weekRecap,
      );

  static void feedbackForTabSwitch() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.selectionClick();
  }

  static void feedbackForShopPurchase() {
    if (muted) return;
    HapticFeedback.lightImpact();
    _cue(CampusSoundCue.rarePickup);
  }

  static void feedbackForEquip() {
    if (muted) return;
    HapticFeedback.selectionClick();
    _cue(CampusSoundCue.softTap);
  }

  static void playAchievementUnlock() {
    if (muted) return;
    HapticFeedback.heavyImpact();
    _cue(CampusSoundCue.achievement);
  }

  static void playItemDrop({required bool rare, required bool epic}) {
    feedbackForItemRarity(rare: rare, epic: epic);
    if (rare || epic) _cue(CampusSoundCue.rarePickup);
  }

  static void feedbackForItemRarity({required bool rare, required bool epic}) {
    if (muted) return;
    if (epic) {
      HapticFeedback.heavyImpact();
    } else if (rare) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  static void feedbackForSparkBurst() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.lightImpact();
  }

  static void feedbackForChoiceUnlock() {
    if (muted) return;
    HapticFeedback.mediumImpact();
  }

  static void _cue(CampusSoundCue cue) {
    if (muted || !_foreground) return;
    unawaited(
      _playSfx('$campusAudioAssetDirectory${cue.file}', volume: cue.volume),
    );
  }

  static Future<void> _playSfx(String assetPath,
      {required double volume}) async {
    try {
      final player = _ensureSfxPlayer();
      await player.setAudioContext(_sfxContext);
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(campusPlaybackVolume(volume));
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CampusAudio SFX skipped ($assetPath): $e');
      }
    }
  }
}

class _CampusBgmPlayer {
  const _CampusBgmPlayer(this._fallback);

  static const _android = MethodChannel('edu.dku.cs306/bgm');
  final AudioPlayer? _fallback;

  static Future<_CampusBgmPlayer> open(AudioContext context) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        if (await _android.invokeMethod<bool>('available') == true) {
          return const _CampusBgmPlayer(null);
        }
      } on MissingPluginException {
        // Desktop widget tests and hosts without the Android channel.
      }
    }
    final player = AudioPlayer();
    try {
      await player.setAudioContext(context);
      await player.setReleaseMode(ReleaseMode.loop);
      return _CampusBgmPlayer(player);
    } catch (_) {
      unawaited(player.dispose().catchError((Object _) {}));
      rethrow;
    }
  }

  Future<void> play(String file,
      {required double volume, Duration? position}) async {
    if (_fallback case final player?) {
      await player.play(AssetSource(file), volume: volume, position: position);
      return;
    }
    await setVolume(volume);
    await _android.invokeMethod<void>('play', {
      'asset': 'assets/$file',
      'positionMs': position?.inMilliseconds,
    });
  }

  Future<void> setVolume(double volume) =>
      _fallback?.setVolume(volume) ??
      _android.invokeMethod<void>('volume', {'value': volume});

  Future<void> pause() =>
      _fallback?.pause() ?? _android.invokeMethod<void>('pause');

  Future<void> resume() =>
      _fallback?.resume() ?? _android.invokeMethod<void>('resume');

  Future<void> stop() =>
      _fallback?.stop() ?? _android.invokeMethod<void>('stop');

  Future<Duration?> getCurrentPosition() async {
    if (_fallback case final player?) return player.getCurrentPosition();
    final milliseconds = await _android.invokeMethod<int>('position');
    return milliseconds == null ? null : Duration(milliseconds: milliseconds);
  }
}
