import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import 'campus_character_fx_bursts.dart' show drawCampusFxPresetBurst;
import 'campus_character_fx_colors.dart' show CampusFxPreset;

/// Reusable character FX layer (for settlement portraits).
/// Plays a single calm, staggered preset burst and stops cleanly when [repeat] is false.
class CampusCharacterFxLayer extends StatefulWidget {
  const CampusCharacterFxLayer({
    super.key,
    required this.look,
    this.seed = 0,
    this.appearance,
    this.scale = 1.0,
    this.mutedBlue = false,
    this.foreground = false,
    this.repeat = false,
    this.duration = const Duration(milliseconds: 2200),
  });

  final CampusPortraitLook look;
  final int seed;
  final double scale;
  final bool mutedBlue;
  final bool foreground;
  final bool repeat;
  final CampusAppearance? appearance;
  final Duration duration;

  @override
  State<CampusCharacterFxLayer> createState() => _CampusCharacterFxLayerState();
}

class _CampusCharacterFxLayerState extends State<CampusCharacterFxLayer>
    with SingleTickerProviderStateMixin {
  static const _cycleSlots = 8;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: widget.repeat ? widget.duration * _cycleSlots : widget.duration,
    animationBehavior: AnimationBehavior.preserve,
  );
  bool _playedOnce = false;

  Duration get _clockDuration =>
      widget.repeat ? widget.duration * _cycleSlots : widget.duration;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = TickerMode.of(context);
    if (!animate) {
      if (_clock.isAnimating) _clock.stop();
      return;
    }
    if (widget.repeat) {
      if (!_clock.isAnimating) _clock.repeat();
    } else if (!_playedOnce) {
      _playedOnce = true;
      _clock.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant CampusCharacterFxLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final durationChanged = widget.duration != oldWidget.duration ||
        widget.repeat != oldWidget.repeat;
    if (durationChanged) {
      _clock.duration = _clockDuration;
    }
    final animate = TickerMode.of(context);
    if (!animate) {
      if (_clock.isAnimating) _clock.stop();
      return;
    }
    if (widget.repeat != oldWidget.repeat) {
      if (widget.repeat) {
        _clock.repeat();
      } else {
        if (_clock.isAnimating) _clock.stop();
        if (!_playedOnce) {
          _playedOnce = true;
          _clock.forward(from: 0);
        }
      }
    } else if (durationChanged && widget.repeat && _clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CampusAmbientFxPainter(
            clock: _clock,
            look: widget.look,
            appearance: widget.appearance,
            seed: widget.seed,
            scale: widget.scale,
            mutedBlue: widget.mutedBlue,
            foreground: widget.foreground,
            repeat: widget.repeat,
            slots: _cycleSlots,
          ),
        ),
      ),
    );
  }
}

class _CampusAmbientFxPainter extends CustomPainter {
  _CampusAmbientFxPainter({
    required this.clock,
    required this.look,
    required this.appearance,
    required this.seed,
    required this.scale,
    required this.mutedBlue,
    required this.foreground,
    required this.repeat,
    required this.slots,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final CampusPortraitLook look;
  final CampusAppearance? appearance;
  final int seed;
  final double scale;
  final bool mutedBlue;
  final bool foreground;
  final bool repeat;
  final int slots;

  void _paintWave(Canvas canvas, Size size, int cycleIndex, double localT) {
    if (localT <= 0.0 || localT >= 1.0) return;
    final rng = math.Random(seed * 71 + cycleIndex * 131 + look.index * 17);
    final preset =
        CampusFxPreset.values[rng.nextInt(CampusFxPreset.values.length)];
    final waveSeed = seed + cycleIndex * 29;
    drawCampusFxPresetBurst(
      canvas,
      size,
      look: look,
      appearance: appearance,
      preset: preset,
      t: localT,
      seed: waveSeed,
      foreground: false,
      scale: scale,
      mutedBlue: mutedBlue,
    );
    if (foreground) {
      drawCampusFxPresetBurst(
        canvas,
        size,
        look: look,
        preset: preset,
        t: localT,
        seed: waveSeed,
        foreground: true,
        scale: scale,
        mutedBlue: mutedBlue,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!repeat) {
      _paintWave(canvas, size, 0, clock.value);
      return;
    }
    final pos = clock.value * slots;
    final cycleIndex = pos.floor();
    _paintWave(canvas, size, cycleIndex, pos - cycleIndex);
  }

  @override
  bool shouldRepaint(covariant _CampusAmbientFxPainter old) =>
      old.clock != clock ||
      old.look != look ||
      old.appearance != appearance ||
      old.seed != seed ||
      old.scale != scale ||
      old.mutedBlue != mutedBlue ||
      old.foreground != foreground ||
      old.repeat != repeat ||
      old.slots != slots;
}
