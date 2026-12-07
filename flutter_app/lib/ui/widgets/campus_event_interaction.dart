part of 'campus_event_scene.dart';

class _EventPlayback extends StatefulWidget {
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
  final Widget Function(double progress, _SpriteEyeTracks eyes) builder;

  @override
  State<_EventPlayback> createState() => _EventPlaybackState();
}

class _EventPlaybackState extends State<_EventPlayback> {
  final _SpriteEyeTracks _eyes = {};

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: campusEventTotalDuration(
            widget.reduced ? 550 : widget.milliseconds,
            occurrence: widget.occurrence, reduced: widget.reduced),
        onEnd: widget.onEnd,
        builder: (context, progress, _) {
          if (widget.reduced) _eyes.clear();
          return widget.builder(progress, _eyes);
        },
      );
}
