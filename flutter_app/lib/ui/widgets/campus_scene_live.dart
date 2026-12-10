part of 'campus_event_scene.dart';

typedef _ActorCueTrack = CampusActorCueTrack;

typedef _SceneEffect = ({
  List<Rect> candidates,
  Rect? actor,
  void Function(Canvas, Rect) draw,
});

bool _isRainDoorDeparture(String id) => id == 'rainyHallwayDoor';

class _SceneAmbient extends StatefulWidget {
  const _SceneAmbient(
      {super.key,
      required this.active,
      required this.builder,
      this.kind = CampusAmbientLoop.breathing,
      this.actorSeed,
      this.speed = 1});
  final CampusAmbientLoop kind;
  final bool active;
  final int? actorSeed;
  final double speed;
  final Widget Function(double?, CampusActorPose?, double?, _SpriteEyeTracks) builder;

  @override
  State<_SceneAmbient> createState() => _SceneAmbientState();
}

class _SceneAmbientState extends State<_SceneAmbient>
    with SingleTickerProviderStateMixin {
  late final _clock = CampusAmbientActorClock(this);
  final _actor = CampusAmbientActorController(
    walkSpeed: 40 * campusWalkPace,
    minimumStep: 10,
    dwellMax: 1.8,
    gestureDuration: 1.45,
  );
  final _SpriteEyeTracks _eyeTracks = {};
  bool _moving = false;
  double _lastRawSeconds = 0;
  double _scaledSeconds = 0;

  void _sync() {
    _moving = widget.active && TickerMode.of(context);
    _clock.sync(_moving);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_SceneAmbient oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: _clock,
          builder: (_, child) {
            if (!_moving) {
              _eyeTracks.clear();
              return widget.builder(null, null, null, _eyeTracks);
            }
            final raw = _clock.seconds;
            if (raw > _lastRawSeconds) {
              _scaledSeconds += (raw - _lastRawSeconds) * widget.speed;
              _lastRawSeconds = raw;
            }
            final period = widget.kind.period.inMilliseconds / 1000;
            final seconds = _scaledSeconds;
            final seed = widget.actorSeed;
            final actor = seed == null
                ? null
                : _actor.sample(
                    seconds,
                    const (Offset(-12, 0), Offset(12, 0), Offset.zero),
                    seed,
                  );
            return widget.builder(
                seconds % period / period, actor, seconds, _eyeTracks);
          },
        ),
      );
}

extension _SceneAccentShapes on _CampusBrushes {
  void _drawSceneGlint(Canvas c, double x, double y, double r, Color shade) {
    final painter = this;
    if (painter is _EventPainter) {
      painter._queuePropEffect(c, Rect.fromCircle(center: Offset(x, y), radius: r),
          (canvas) => _paintSceneGlint(canvas, x, y, r, shade), canFloat: true);
    } else {
      _paintSceneGlint(c, x, y, r, shade);
    }
  }

  void _paintSceneGlint(Canvas c, double x, double y, double r, Color shade) {
    shade = CampusScenePalette.accent(shade);
    fill(
        c,
        Path()
          ..moveTo(x, y - r)
          ..lineTo(x + r * .65, y)
          ..lineTo(x, y + r)
          ..lineTo(x - r * .65, y)
          ..close(),
        shade);
  }

  void _drawScenePuff(Canvas c, double x, double y, double r, Color shade) {
    shade = CampusScenePalette.accent(shade);
    oval(c, x, y, 2.6 * r, 1.45 * r, shade);
    dot(c, x + r, y - .75 * r, .54 * r, shade);
  }
}
