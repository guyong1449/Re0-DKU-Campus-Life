part of 'campus_event_scene.dart';

class _EventPlayback extends StatelessWidget {
  const _EventPlayback({
    super.key,
    required this.reduced,
    required this.occurrence,
    required this.onEnd,
    required this.builder,
    this.milliseconds = 4400,
  });

  final bool reduced;
  final int occurrence;
  final int milliseconds;
  final VoidCallback onEnd;
  final Widget Function(double progress) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: campusEventTotalDuration(reduced ? 550 : milliseconds,
            occurrence: occurrence, reduced: reduced),
        onEnd: onEnd,
        builder: (context, progress, _) => builder(progress),
      );
}
