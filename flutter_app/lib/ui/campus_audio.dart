import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// App-wide SFX and looping campus BGM manager backed by `audioplayers`.
///
/// Gracefully no-ops platform audio calls in widget tests or environments
/// without audio bindings so tests remain completely deterministic.
class CampusAudio {
  CampusAudio._();

  static final ValueNotifier<bool> mutedNotifier = ValueNotifier<bool>(false);
  static bool get muted => mutedNotifier.value;

  static AudioPlayer? _bgmPlayer;
  static final List<AudioPlayer> _sfxPool = [];
  static int _sfxSlot = 0;
  static bool _bgmStarted = false;
  static bool _foreground = true;
  static int _chimeIndex = 0;
  static String _bgmAsset = 'audio/campus_bgm_early.mp3';

  static String _bgmAssetForWeek(int week, int campaignWeeks) {
    final total = campaignWeeks <= 0 ? 12 : campaignWeeks;
    final ratio = week / total;
    if (ratio >= 0.72 || week >= 10) return 'audio/campus_bgm_late.mp3';
    if (ratio >= 0.36 || week >= 5) return 'audio/campus_bgm_mid.mp3';
    return 'audio/campus_bgm_early.mp3';
  }

  static void setWeek(int week, {int campaignWeeks = 12}) {
    final next = _bgmAssetForWeek(week, campaignWeeks);
    if (next == _bgmAsset) return;
    _bgmAsset = next;
    if (!_bgmStarted || muted || !_foreground) return;
    final player = _bgmPlayer;
    if (player == null) return;
    unawaited(() async {
      try {
        await player.stop();
        await player.play(AssetSource(_bgmAsset));
      } catch (_) {}
    }());
  }

  static const _patChimes = [
    'audio/pat_chime_1.wav',
    'audio/pat_chime_2.wav',
    'audio/pat_chime_3.wav',
  ];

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

  static AudioPlayer _ensureBgmPlayer() => _bgmPlayer ??= AudioPlayer();
  static AudioPlayer _ensureSfxPlayer() {
    if (_sfxPool.length < 4) {
      final p = AudioPlayer();
      _sfxPool.add(p);
      return p;
    }
    return _sfxPool[(_sfxSlot++) % _sfxPool.length];
  }

  static Future<void> ensureBgmStarted() async {
    if (_bgmStarted || muted || !_foreground) return;
    _bgmStarted = true;
    try {
      final player = _ensureBgmPlayer();
      await player.setAudioContext(_bgmContext);
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.42);
      await player.play(AssetSource(_bgmAsset));
    } catch (e) {
      _bgmStarted = false;
      if (kDebugMode) {
        debugPrint('CampusAudio BGM start skipped: $e');
      }
    }
  }

  static Future<void> setAppForeground(bool foreground) async {
    _foreground = foreground;
    final player = _bgmPlayer;
    if (player == null) return;
    try {
      if (!foreground) {
        await player.pause();
      } else if (!muted) {
        if (_bgmStarted) {
          await player.resume();
        } else {
          await ensureBgmStarted();
        }
      }
    } catch (_) {}
  }

  static Future<void> toggleMute() async {
    final nextMuted = !mutedNotifier.value;
    mutedNotifier.value = nextMuted;
    try {
      if (nextMuted) {
        await _bgmPlayer?.pause();
      } else {
        if (_bgmStarted) {
          await _bgmPlayer?.resume();
        } else {
          await ensureBgmStarted();
        }
        playSoftTap();
      }
    } catch (_) {}
  }

  static void playHeadPat({bool angry = false}) {
    if (muted) return;
    unawaited(ensureBgmStarted());
    if (angry) {
      HapticFeedback.mediumImpact();
      unawaited(_playSfx('audio/pat_angry.wav', volume: 0.62));
    } else {
      HapticFeedback.lightImpact();
      final idx = (_chimeIndex++ + math.Random().nextInt(2)) % _patChimes.length;
      unawaited(_playSfx(_patChimes[idx], volume: 0.58));
    }
  }

  static void playChoiceTap() => playSoftTap();

  static void playSoftTap() {
    if (muted) return;
    HapticFeedback.selectionClick();
    unawaited(_playSfx('audio/ui_tap.wav', volume: 0.35));
  }

  static void playTabSwitch() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.selectionClick();
    unawaited(_playSfx('audio/tab_switch.wav', volume: 0.36));
  }

  static void playStatGain() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    unawaited(_playSfx('audio/stat_gain.wav', volume: 0.42));
  }

  static void playMealWarm() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.lightImpact();
    unawaited(_playSfx('audio/meal_warm.wav', volume: 0.52));
  }

  static void playShopBuy() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.lightImpact();
    unawaited(_playSfx('audio/shop_buy.wav', volume: 0.55));
  }

  static void playAffinityUp({bool levelUp = false}) {
    if (muted) return;
    unawaited(ensureBgmStarted());
    if (levelUp) {
      HapticFeedback.mediumImpact();
      unawaited(_playSfx('audio/affinity_up.wav', volume: 0.66));
    } else {
      HapticFeedback.lightImpact();
      unawaited(_playSfx('audio/affinity_up.wav', volume: 0.48));
    }
  }

  static void playAchievementUnlock() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.heavyImpact();
    unawaited(_playSfx('audio/achievement_unlock.wav', volume: 0.88));
  }

  static void playItemDrop({bool rare = false, bool epic = false}) {
    if (muted) return;
    unawaited(ensureBgmStarted());
    if (epic) {
      HapticFeedback.heavyImpact();
      unawaited(_playSfx('audio/item_drop_epic.wav', volume: 0.88));
    } else if (rare) {
      HapticFeedback.mediumImpact();
      unawaited(_playSfx('audio/item_drop_rare.wav', volume: 0.78));
    } else {
      HapticFeedback.lightImpact();
      unawaited(_playSfx('audio/item_drop.wav', volume: 0.68));
    }
  }

  static void playSparkBurst() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.lightImpact();
    unawaited(_playSfx('audio/spark_burst.wav', volume: 0.72));
  }

  static void playChoiceUnlock() {
    if (muted) return;
    unawaited(ensureBgmStarted());
    HapticFeedback.mediumImpact();
    unawaited(_playSfx('audio/item_drop_rare.wav', volume: 0.72));
  }

  static Future<void> _playSfx(String assetPath, {double volume = 0.72}) async {
    try {
      final player = _ensureSfxPlayer();
      await player.setAudioContext(_sfxContext);
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CampusAudio SFX skipped ($assetPath): $e');
      }
    }
  }
}
