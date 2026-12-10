import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import 'campus_character_fx_colors.dart' show CampusFailFxPreset;
import 'campus_character_fx_settlement_failure.dart'
    show drawCampusSettlementFailureMood;
import 'campus_character_fx_settlement_success.dart'
    show drawCampusSettlementSuccessMood;
import 'campus_character_fx_settlement_timing.dart' show settlementMarkOpacity;

@visibleForTesting
double campusSettlementMarkOpacity(double seconds, double delay, double life) =>
    settlementMarkOpacity(seconds, delay, life);

/// Combines the 02:11 luminous eccentric-ring & bubble aesthetic with the
/// current staggered settlement mood timing:
/// - Success/normal: every character shares 4 rotating presets (bubbles & rings,
///   staggered stars & diamonds, petals & dots, hearts & notes) tinted to their
///   harmonious analogous palette.
/// - Miss/failure: every character shares 3 distinct triggerable presets
///   (white-outlined dizzy rings, zigzag gloom lines, glossy sweatdrops).
class CampusSettlementMoodLayer extends StatefulWidget {
  const CampusSettlementMoodLayer({
    super.key,
    required this.miss,
    this.seed = 0,
    this.look,
    this.appearance,
    this.failPreset,
  });

  final bool miss;
  final int seed;
  final CampusPortraitLook? look;
  final CampusAppearance? appearance;
  final CampusFailFxPreset? failPreset;

  @override
  State<CampusSettlementMoodLayer> createState() => _CampusSettlementMoodState();
}

class _CampusSettlementMoodState extends State<CampusSettlementMoodLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
    animationBehavior: AnimationBehavior.preserve,
  );
  late final int _randomPresetOffset =
      math.Random().nextInt(CampusFailFxPreset.values.length);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.of(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating && !_clock.isCompleted) {
      _clock.forward(from: _clock.value);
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
      child: CustomPaint(
        painter: _CampusSettlementMoodPainter(
          clock: _clock,
          miss: widget.miss,
          seed: widget.seed + _randomPresetOffset,
          look: widget.look,
          appearance: widget.appearance,
          failPreset: widget.failPreset,
        ),
      ),
    );
  }
}

class _CampusSettlementMoodPainter extends CustomPainter {
  _CampusSettlementMoodPainter({
    required this.clock,
    required this.miss,
    required this.seed,
    required this.look,
    required this.appearance,
    required this.failPreset,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final bool miss;
  final int seed;
  final CampusPortraitLook? look;
  final CampusAppearance? appearance;
  final CampusFailFxPreset? failPreset;

  @override
  void paint(Canvas canvas, Size size) {
    if (clock.isCompleted) return;
    final t = clock.value * 3.4;
    final unit = math.min(size.width, size.height);
    if (!miss) {
      drawCampusSettlementSuccessMood(
        canvas,
        size,
        t,
        unit,
        0,
        look: look,
        appearance: appearance,
        seed: seed,
      );
      return;
    }
    final activeFail = failPreset ??
        CampusFailFxPreset
            .values[seed.abs() % CampusFailFxPreset.values.length];
    drawCampusSettlementFailureMood(canvas, size, t, unit, activeFail);
  }

  @override
  bool shouldRepaint(_CampusSettlementMoodPainter old) =>
      old.clock != clock ||
      old.miss != miss ||
      old.seed != seed ||
      old.look != look ||
      old.appearance != appearance ||
      old.failPreset != failPreset;
}
