import 'package:flutter/widgets.dart';

import 'scene/campus_event_playback_timing.dart';
import 'scene/campus_scene_clock.dart';

class CampusEventPlayback<T> extends StatefulWidget {
  const CampusEventPlayback({
    super.key,
    required this.occurrence,
    required this.onEnd,
    required this.builder,
    required this.createCache,
    this.milliseconds = 4400,
  });

  final int occurrence;
  final int milliseconds;
  final VoidCallback onEnd;
  final Widget Function(double progress, T cache) builder;
  final T Function() createCache;

  @override
  State<CampusEventPlayback<T>> createState() => _CampusEventPlaybackState<T>();
}

class _CampusEventPlaybackState<T> extends State<CampusEventPlayback<T>> {
  late T _cache;

  @override
  void initState() {
    super.initState();
    _cache = widget.createCache();
  }

  @override
  void didUpdateWidget(CampusEventPlayback<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.occurrence != widget.occurrence) {
      _cache = widget.createCache();
    }
  }

  @override
  Widget build(BuildContext context) => CampusSceneClock(
        duration: campusEventTotalDuration(
          widget.milliseconds,
          occurrence: widget.occurrence,
        ),
        onEnd: widget.onEnd,
        builder: (progress) => widget.builder(progress, _cache),
      );
}
