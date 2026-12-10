import 'package:flutter/widgets.dart';

/// Game performance clocks preserve authored time, even under the OS motion
/// preference. TickerMode still silences off-screen routes.
class CampusSceneClock extends StatefulWidget {
  const CampusSceneClock({
    super.key,
    required this.duration,
    required this.builder,
    this.onEnd,
  });

  final Duration duration;
  final Widget Function(double progress) builder;
  final VoidCallback? onEnd;

  @override
  State<CampusSceneClock> createState() => _CampusSceneClockState();
}

class _CampusSceneClockState extends State<CampusSceneClock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: widget.duration,
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_notifyFinished);
    _clock.forward();
  }

  @override
  void didUpdateWidget(CampusSceneClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _clock.duration = widget.duration;
      if (_clock.isAnimating) {
        _clock.forward(from: _clock.value);
      }
    }
  }

  void _notifyFinished(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onEnd?.call();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _clock,
        builder: (context, _) => widget.builder(_clock.value),
      );
}
