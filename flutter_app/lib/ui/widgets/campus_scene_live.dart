part of 'campus_event_scene.dart';

/// Shared by all small foreground cues in the event viewport.
class CampusSceneCueTiming {
  const CampusSceneCueTiming._();

  static const fadeIn = .32;
  static const hold = 1.15;
  static const fadeOut = .75;
  static const period = 4.4;
  static const actorStartGap = .5;
  static const duration = fadeIn + hold + fadeOut;

  static double opacity(double age) {
    if (age < 0 || age >= duration) return 0;
    if (age < fadeIn) return Curves.easeOut.transform(age / fadeIn);
    final fade = age - fadeIn - hold;
    return fade <= 0 ? 1 : 1 - Curves.easeInOut.transform(fade / fadeOut);
  }
}

// Sample real elapsed seconds. Once started, a cue finishes even if the
// expression changes; scene progress looping does not restart this timer.
class _ActorCueTrack {
  double _until = -1;
  double _last = -1;
  String? _cue;

  double get startedAt => _until - CampusSceneCueTiming.duration;

  (String, double)? sample(
      double seconds, String? candidate, double first, bool canStart) {
    if (seconds < _last) {
      _until = -1;
      _cue = null;
    }
    _last = seconds;
    if (_cue != null && seconds < _until) {
      final age = seconds - (_until - CampusSceneCueTiming.duration);
      return (_cue!, age);
    }
    _cue = null;
    if (candidate == null || !canStart || seconds < first ||
        seconds < _until +
            CampusSceneCueTiming.period - CampusSceneCueTiming.duration) {
      return null;
    }
    _cue = candidate;
    _until = seconds + CampusSceneCueTiming.duration;
    return (candidate, 0);
  }
}

typedef _SceneEffect = ({List<Rect> candidates, void Function(Canvas, Rect) draw});

/// Skip decorative cues rather than put them on a face, prop, or other cue.
@visibleForTesting
Rect? campusFreeSceneCue(
    Iterable<Rect> candidates, Iterable<Rect> occupied) {
  const frame = Rect.fromLTRB(2, 36, 298, 160);
  for (final rect in candidates) {
    if (frame.contains(rect.topLeft) &&
        frame.contains(rect.bottomRight) &&
        !occupied.any((other) => other.overlaps(rect.inflate(2)))) {
      return rect;
    }
  }
  return null;
}

/// Walking uses a separate stagger so expressions and gesture timing stay put.
const campusGroupWalkGapSeconds = .5;
const campusOffscreenReentrySeconds = 1.5;
const campusWalkPace = .8;
double campusRegularWalkPeriod(double seconds) => seconds / campusWalkPace;
const campusPavilionWalkPeriodSeconds = 8.8;

/// A delay derived from the slowest point, not the average speed.
double campusFormationGapSeconds({
  required double distance,
  required double period,
  required double minPixelSpacing,
  double paceVariation = .48,
  double speed = 1,
}) {
  assert(distance > 0 && period > 0 && paceVariation >= 0 && paceVariation < 1);
  return math.max(campusGroupWalkGapSeconds * speed,
      minPixelSpacing / (distance / period * (1 - paceVariation)));
}

double campusOneWayFormationPhase(double seconds, int slot, {
  required double distance, required double period, required double minPixelSpacing,
  double paceVariation = .48, double speed = 1,
  int? castCount,
}) {
  final gap = campusFormationGapSeconds(
    distance: distance, period: period, minPixelSpacing: minPixelSpacing,
    paceVariation: paceVariation, speed: speed,
  );
  // One clock for the whole formation: the pause begins when the last
  // person has cleared the right edge, not when the leader leaves.
  final local = castCount == null || seconds < 0 ? seconds : seconds %
      (period + (castCount - 1) * gap + campusOffscreenReentrySeconds * speed);
  return (local - slot * gap) / period;
}

double campusGroupWalkElapsed(double seconds, int slot, {double speed = 1}) =>
    seconds - slot * campusGroupWalkGapSeconds * speed;

/// Takes elapsed time, never a folded scene pose. Positions and facing are
/// sampled together: a one-way reset occurs outside the frame; a return walk
/// pauses and faces the other way before moving back.
@visibleForTesting
({double x, bool right, double stride}) campusWalkingRoutePose(
  double elapsed, {
  required double period,
  required CampusWalkingRoute route,
  required double from,
  required double to,
  double spriteScale = 1,
  double paceVariation = .48,
  int gaitSlot = 0,
}) {
  final p = (math.max(0.0, elapsed) / period) % 1;
  final distance = (to - from).abs();
  if (route == CampusWalkingRoute.offscreenWrap) {
    final walk = campusOneWayTravelProgress(p, paceVariation: paceVariation);
    final speed = 1 + paceVariation * math.cos(2 * math.pi * p);
    // Give each actor a stable stride length and lead foot, not just a
    // delayed copy of the same walk. Position and spacing are unaffected.
    final strideScale = spriteScale * switch (gaitSlot % 3) {
      1 => 1.13,
      2 => .91,
      _ => 1.0,
    };
    final lead = switch (gaitSlot % 3) { 1 => 7.0, 2 => 2.4, _ => 0.0 };
    return (
      x: from + (to - from) * walk,
      right: to > from,
      stride: campusActorTravelStride(distance * walk + lead, strideScale) *
          .55 * math.sqrt(speed),
    );
  }
  final returning = p >= .5;
  final local = (p % .5) / .5;
  final u = ((local - .09) / .82).clamp(0.0, 1.0);
  final walk = Curves.easeInOut.transform(u);
  final x = from + (to - from) * (returning ? 1 - walk : walk);
  final stride = u == 0 || u == 1
      ? 0.0
      : campusActorTravelStride(
              distance * (returning ? 1 + walk : walk), spriteScale) *
          math.sin(math.pi * u).clamp(0.0, 1.0);
  return (x: x, right: returning ? to < from : to > from, stride: stride);
}


/// Pavilion extras keep room between them even at the center of the path.
({double x, bool right, double stride})? campusPavilionWalkPose(
  double seconds, int slot, {double speed = 1, int castCount = 3}
) {
  const from = -42.0, to = 342.0, variation = .32;
  const startOffset = 1.25;
  final phase = campusOneWayFormationPhase(seconds + startOffset, slot,
      distance: to - from, period: campusPavilionWalkPeriodSeconds,
      minPixelSpacing: 50, paceVariation: variation, speed: speed, castCount: castCount);
  if (phase < 0 || phase >= 1) return null;
  return campusWalkingRoutePose(
    phase * campusPavilionWalkPeriodSeconds,
    period: campusPavilionWalkPeriodSeconds,
    route: CampusWalkingRoute.offscreenWrap,
    from: from, to: to, spriteScale: .8, paceVariation: variation,
    gaitSlot: slot,
  );
}

double campusLiveScenePose(CampusScenePlayback mode, double? phase) {
  if (phase == null) return (campusEntranceEnd + _resultStart) / 2;
  final t = phase % 1;
  final progress = mode == CampusScenePlayback.pingPong
      ? .5 - .5 * math.cos(t * 2 * math.pi) : t;
  const actionStart = campusEntranceEnd + .01;
  const actionEnd = _resultStart - .01;
  return actionStart + (actionEnd - actionStart) * progress;
}

/// Scripted one-way actions play once, then hold with the ambient clock alive.
double campusLiveForwardProgress(CampusAmbientLoop kind, double seconds) {
  final duration = math.max(.8, kind.milliseconds / 1000 - .65);
  return (seconds / duration).clamp(0.0, 1.0);
}

@visibleForTesting
({double x, bool paused, double stride, double cameraLift, bool shutter})
    campusPhotographyWorkshopWalk(double seconds,
        {required bool guide, double speed = 1}) {
  const period = 9.2;
  final phase = ((seconds + (guide ? campusGroupWalkGapSeconds * speed : 0)) *
          campusWalkPace) % period;
  final first = guide ? 152.0 : 104.0;
  final second = guide ? 224.0 : 181.0;
  double ease(double t) => t * t * (3 - 2 * t);
  ({double x, bool paused, double stride, double cameraLift, bool shutter})
      walk(double from, double to, double start, double end) {
    final p = ((phase - start) / (end - start)).clamp(0.0, 1.0);
    final travelled = (to - from) * ease(p);
    return (x: from + travelled, paused: false,
      stride: campusActorTravelStride(travelled, .85) * (4 * p * (1 - p)),
      cameraLift: 0, shutter: false);
  }

  ({double x, bool paused, double stride, double cameraLift, bool shutter})
      photo(double x, double start, double end) {
    final u = (phase - start) / (end - start);
    final lift = ease((u / .28).clamp(0.0, 1.0)) *
        ease(((1 - u) / .32).clamp(0.0, 1.0));
    return (x: x, paused: true, stride: 0, cameraLift: lift,
      shutter: u >= .48 && u < .64);
  }

  if (phase < 3.45) return walk(-32, first, 0, 3.45);
  if (phase < 4.58) return photo(first, 3.45, 4.58);
  if (phase < 5.92) return walk(first, second, 4.58, 5.92);
  if (phase < 7.02) return photo(second, 5.92, 7.02);
  return walk(second, 332, 7.02, 9.0);
}

CampusSpriteExpression campusCompanionResultFace(CampusFaceBeat beat, int flavor) =>
    switch (beat) {
      CampusFaceBeat.miss => flavor.isEven
          ? CampusSpriteExpression.sad : CampusSpriteExpression.surprise,
      CampusFaceBeat.nearMiss => flavor.isEven
          ? CampusSpriteExpression.calm : CampusSpriteExpression.surprise,
      CampusFaceBeat.success => flavor.isEven
          ? CampusSpriteExpression.smile : CampusSpriteExpression.grin,
      CampusFaceBeat.arrival => CampusSpriteExpression.calm,
    };

// The ground under the runners and the lane markings share one curve.
double campusTrackLaneY(double x, double lane) {
  final bend = 1 - (x / 184).clamp(0.0, 1.0);
  return 111 + 20 * bend * bend + lane * (10 - 3 * bend);
}

/// The discontinuity is off the visible lane, so the next lap never rewinds.
double campusSportLaneX(double phase, {required bool right,
    double left = 0, double rightEdge = 300, double margin = 29}) {
  final distance = campusOneWayTravelProgress(phase % 1);
  final low = left - margin;
  final high = rightEdge + margin;
  return right ? low + (high - low) * distance : high - (high - low) * distance;
}

/// Ease a bounded travel leg; only looping routes wrap their own clock.
@visibleForTesting
double campusOneWayTravelProgress(double phase, {double paceVariation = .48}) {
  if (phase <= 0) return 0;
  if (phase >= 1) return 1;
  final p = phase;
  // The derivative stays positive: fast, slow, fast, without reversing.
  return p + paceVariation * math.sin(2 * math.pi * p) / (2 * math.pi);
}

/// Follow one lane from outside the frame to outside the other end.
@visibleForTesting
double campusSwimLaneX(double elapsed,
    {required double period, required bool right, bool companion = false,
    double speed = 1, int? castCount}) {
  const margin = 34.0;
  final phase = campusOneWayFormationPhase(elapsed * speed, companion ? 1 : 0,
      distance: 300 + 2 * margin, period: period,
      minPixelSpacing: 54, speed: speed, castCount: castCount);
  if (castCount != null && (phase < 0 || phase >= 1)) {
    return right ? -margin : 300 + margin;
  }
  return campusSportLaneX(math.max(0.0, phase), right: right, margin: margin);
}

typedef CampusClassroomCue = ({bool professor, String mark, double opacity});

CampusClassroomCue? campusClassroomCue(double seconds, int seed) {
  if (seconds < 0) return null;
  const beat = CampusSceneCueTiming.period;
  final turn = (seconds / beat).floor();
  final hash = ((seed * 521 + turn * 227) ^ (turn * 2081)) & 0x7fffffff;
  final professor = hash % 7 < 4;
  final mark = switch ((hash ~/ 7) % 5) {
    0 || 1 => '…',
    2 => '?',
    3 => '!',
    _ => null,
  };
  final opacity = CampusSceneCueTiming.opacity(
      seconds % beat - (.30 + (hash % 13) * .045));
  if (opacity == 0 || mark == null) return null;
  return (professor: professor, mark: mark, opacity: opacity);
}

bool _isRainDoorDeparture(String id) =>
    id == 'crisis_rainy_door' || id == 'rainyHallwayDoor';

@visibleForTesting
({double x, double doorOpen, bool walking, double playerX, bool chasing})
    campusRainDoorBlocking(double progress) {
  double band(double from, double to) =>
      ((progress - from) / (to - from)).clamp(0.0, 1.0);
  final approaching = Curves.easeInOut.transform(band(.10, .35));
  final crossing = band(.35, .63);
  final leaving = Curves.easeIn.transform(band(.63, .96));
  return (
    x: 113 + 51 * approaching + 54 * crossing + 100 * leaving,
    doorOpen: Curves.easeOut.transform(band(.27, .43)) *
        (1 - Curves.easeIn.transform(band(.64, .76))),
    walking: progress > .10 && progress < .96,
    playerX: 85 + 56 * Curves.easeOutCubic.transform(band(.39, .83)),
    chasing: progress > .39 && progress < .83,
  );
}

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
  late final _clock = _AmbientActorClock(this);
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
    _moving = widget.active &&
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context);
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
          (canvas) => _paintSceneGlint(canvas, x, y, r, shade));
    } else {
      _paintSceneGlint(c, x, y, r, shade);
    }
  }

  void _paintSceneGlint(Canvas c, double x, double y, double r, Color shade) {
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
    oval(c, x, y, 2.6 * r, 1.45 * r, shade);
    dot(c, x + r, y - .75 * r, .54 * r, shade);
  }
}

extension _ContextualSolo on _EventPainter {
  // Draw at most a few unobtrusive marks, and only where the artwork supports
  // them. Neither the shimmer nor its position is reused across all activities.
  void _drawAmbientDetail(Canvas c) {
    final time = sceneAmbientPhase;
    if (time == null) return;
    final offset = (_castHash(id) % 97) / 97;
    final p = (time + offset) % 1;
    final wave = math.sin(p * math.pi);
    switch (setting) {
      case CampusSetting.garden ||
            CampusSetting.treeAvenue ||
            CampusSetting.lake ||
            CampusSetting.wuhanCherryLane ||
            CampusSetting.roofGarden ||
            CampusSetting.bayBikePath:
        final x = 49 + p * 70, y = 52 + p * 45;
        final drift = math.sin(p * 4 * math.pi) * 5;
        fill(
            c,
            Path()
              ..moveTo(x - 3, y + drift)
              ..quadraticBezierTo(x, y - 5 + drift, x + 4, y + drift)
              ..quadraticBezierTo(x, y + 3 + drift, x - 3, y + drift),
            const Color(0xffb49762).withValues(alpha: .50 * wave));
      case CampusSetting.library ||
            CampusSetting.readingWindows ||
            CampusSetting.quietCarrels ||
            CampusSetting.readingSteps:
        for (var i = 0; i < 3; i++) {
          final q = (p + i * .24) % 1;
          dot(
              c,
              205 + i * 7 - q * 10,
              63 + i * 5 + q * 23,
              .8,
              const Color(0xfff5dea1)
                  .withValues(alpha: .34 * math.sin(q * math.pi)));
        }
      case CampusSetting.digitalHub ||
            CampusSetting.computerClass ||
            CampusSetting.dormGaming ||
            CampusSetting.groupGaming:
        if (spec.activity == CampusSceneActivity.catMeet) break;
        final pulse = math.sin(p * 2 * math.pi);
        for (var i = 0; i < 3; i++) {
          final width = 4.0 + 3 * i + pulse * 1.4;
          line(c, 140, 103 + i * 3, 140 + width, 103 + i * 3,
              const Color(0xff9edcc9).withValues(alpha: .28 * wave), .65);
        }
      case CampusSetting.cafe || CampusSetting.teaRoom:
        if (spec.activity != CampusSceneActivity.drink) break;
        for (var i = 0; i < (hasScenePartner ? 2 : 1); i++) {
          final x = i == 0 ? 139.0 : 162.0, y = 108 - 8 * p;
          final curve = math.sin(p * math.pi * 2 + i) * 3;
          final trail = Path()
            ..moveTo(x, y + 4)
            ..quadraticBezierTo(x + curve, y + 1, x - curve, y - 4);
          outline(c, trail,
              const Color(0xfff9efd7).withValues(alpha: .60 * wave), .95);
        }
      case CampusSetting.dorm:
        if (spec.activity == CampusSceneActivity.phone) {
          dot(c, 139, 122, 1.3,
              const Color(0xffcce5f0).withValues(alpha: .42 * wave));
        }
      default:
        break;
    }
  }

  // Same clock for background and activity drums; reduced motion supplies no
  // ambient clock. Each indexed drum turns an integer number of times per loop.
  double _laundryDrumAngle(int drum) =>
      drum * .85 + campusOneWayTravelProgress(sceneAmbientPhase ?? 0) *
          2 * math.pi * (5 + drum);

  void _drawOneWayTrackRun(Canvas c) {
    final moving = sceneAmbientPhase != null && progress < _resultStart;
    final right = entrance.walkDirection > 0;
    for (final other in [if (hasScenePartner) true, false]) {
      const margin = 29.0;
      final phase = campusOneWayFormationPhase(timelineMilliseconds / 1000,
          other ? 1 : 0, distance: 300 + 2 * margin,
          period: spriteLoopSeconds, minPixelSpacing: 52,
          speed: spriteMotionSpeed, castCount: hasScenePartner ? 2 : 1);
      if (moving && (phase < 0 || phase >= 1)) continue;
      final x = moving
          ? campusSportLaneX(phase, right: right, margin: margin)
          : (other ? 174.0 : 112.0);
      final y = source == 'fridayRun'
          ? (other ? 140.0 : 149.0)
          : campusTrackLaneY(x, other ? 1.5 : 2.5);
      if (x < -22 || x > 322) continue;
      final travelled = (300 + 2 * margin) * campusOneWayTravelProgress(phase % 1);
      final stride = moving ? campusActorTravelStride(travelled, .86) * .82 : 0.0;
      runner(c, Offset(x, y), other, right, stride, false,
        other ? companion ?? character : character,
        castFriend: other, scale: .86, gesture: stride.abs() * 2.5,
        lockPosition: true);
      if (moving && stride.abs() > .6) {
        final tip = x + (right ? -18 : 18);
        _drawScenePuff(c, tip, y - 2, 1.9,
          const Color(0xffd6b983).withValues(alpha: stride.abs() * .65));
      }
    }
  }

  void _drawFoldingGalleryVisit(Canvas c) {
    final active = sceneAmbientPhase != null && progress < _resultStart;
    final photography = spec.photographyWorkshop;
    for (final guide in [if (hasScenePartner) true, false]) {
      if (photography) {
        final walk = campusPhotographyWorkshopWalk(timelineMilliseconds / 1000,
            guide: guide, speed: spriteMotionSpeed);
        final x = active ? walk.x : (guide ? 187.0 : 111.0);
        if (x < -23 || x > 323) continue;
        final paused = active && walk.paused;
        runner(c, Offset(x, guide ? 136 : 148), guide, true,
            active ? walk.stride : 0, false,
            guide ? companion ?? character : character,
            scale: .85, castFriend: guide, lockPosition: active,
            expression: paused
                ? (guide ? CampusSpriteExpression.talk : CampusSpriteExpression.smirk)
                : null,
            cameraLift: active && !guide ? walk.cameraLift : null,
            cameraShutter: active && !guide && walk.shutter,
            gesture: guide && paused ? 4.5 : 0);
        continue;
      }
      const from = -42.0, to = 342.0, variation = .15;
      final period = campusRegularWalkPeriod(spriteLoopSeconds);
      final routePhase = campusOneWayFormationPhase(
          timelineMilliseconds / 1000, guide ? 0 : 1,
          distance: to - from, period: period, minPixelSpacing: 48,
          paceVariation: variation, speed: spriteMotionSpeed,
          castCount: hasScenePartner ? 2 : 1);
      if (active && (routePhase < 0 || routePhase >= 1)) continue;
      final walk = campusWalkingRoutePose(routePhase * period,
          period: period, route: CampusWalkingRoute.offscreenWrap,
          from: from, to: to, spriteScale: .85, paceVariation: variation);
      final x = active ? walk.x : (guide ? 187.0 : 111.0);
      final phase = routePhase % 1;
      final slow = phase > .39 && phase < .61;
      final stride = active ? walk.stride : 0.0;
      final face = active && slow
          ? (guide ? CampusSpriteExpression.talk : CampusSpriteExpression.smirk)
          : null;
      runner(c, Offset(x, guide ? 132 : 148), guide, true, stride, false,
          guide ? companion ?? character : character, scale: .85,
          castFriend: guide, lockPosition: true, expression: face);
    }
  }

  void _drawSoftNote(Canvas c, double x, double y, Color color,
      {double delay = .7}) {
    final seconds = spriteMotionSeconds;
    if (seconds == null || sceneAmbientPhase == null ||
        progress >= _resultStart) {
      return;
    }
    final age = seconds % CampusSceneCueTiming.period - delay;
    final opacity = CampusSceneCueTiming.opacity(age);
    if (opacity <= 0) return;
    final yy = y - 10 * age / CampusSceneCueTiming.duration;
    final shade = color.withValues(alpha: opacity * color.a);
    _queuePropEffect(c, Rect.fromLTRB(x - 5, yy - 5, x + 6, yy + 6), (canvas) {
      oval(canvas, x - 1.6, yy + 3.8, 4.7, 3.4, shade);
      line(canvas, x + .3, yy + 3.6, x + .3, yy - 4, shade, 1.25);
      outline(canvas, Path()..moveTo(x + .3, yy - 4)
        ..quadraticBezierTo(x + 4.8, yy - 3.1, x + 4.5, yy + .4), shade, 1.2);
    });
  }

  void _drawMissingSkateboard(Canvas c) {
    final phase = sceneAmbientPhase == null
        ? (progress >= _resultStart ? .50 : 0.0)
        : (timelineMilliseconds / 1000 / campusRegularWalkPeriod(spriteLoopSeconds)) % 1;
    double beat(double start, double end) =>
        Curves.easeInOut.transform(((phase - start) / (end - start)).clamp(0.0, 1.0));
    final outward = beat(.02, .27);
    final returning = beat(.77, .98);
    final lift = beat(.31, .46) * (1 - beat(.56, .71));
    final playerX = 53 + 72 * (outward - returning);
    final walking = (outward > 0 && outward < 1) || (returning > 0 && returning < 1);
    final stride = walking ? campusActorTravelStride(playerX - 53, .85) : 0.0;
    final reaching = phase >= .27 && phase < .75;

    const metal = Color(0xff637a81);
    for (final x in [135.0, 173.0]) {
      line(c, x, 131, x, 158, metal, 1.7);
      line(c, x - 3, 158, x + 3, 158, metal, 1.1);
    }
    for (final y in [132.0, 143.0, 154.0]) {
      line(c, 132, y, 176, y, metal, 1.8);
    }

    void drawBoard(double x, double y, Color deck, {double angle = 0}) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      line(c, -14, 0, 14, 0, deck, 3.2);
      line(c, -17, -2, -13, 0, deck, 2);
      line(c, 13, 0, 17, -2, deck, 2);
      dot(c, -10, 3, 2.3, const Color(0xff3c484c));
      dot(c, 10, 3, 2.3, const Color(0xff3c484c));
      dot(c, 0, -.5, 1.6, const Color(0xffdcaa62));
      c.restore();
    }

    drawBoard(155, 139, const Color(0xffb27c62));
    drawBoard(153, 150, const Color(0xff6585a2));
    runner(c, Offset(playerX, 150), false, phase < .75, stride, false,
        character, lockPosition: true,
        frontHand: reaching ? CampusHandPose.hold : null,
        expression: lift > .5 ? CampusSpriteExpression.smile : null);

    // Only the top board follows the hand; the lower tiers stay occupied.
    drawBoard(154, 128 - 13 * lift, const Color(0xff4b8581), angle: -.22 * lift);
  }

  void _drawDampHoodie(Canvas c) {
    final phase = sceneAmbientPhase ?? .35;
    final lift = math.sin(phase * 2 * math.pi) * 2;
    runner(c, const Offset(120, 145), false, true, 0, false, character,
      lockPosition: true, frontHand: CampusHandPose.hold, handMotion: lift.clamp(0.0, 1.0),
      heldCloth: true,
      expression: phase > .32 && phase < .61
          ? CampusSpriteExpression.squeeze : CampusSpriteExpression.calm);
  }

  void _drawCompactRecordingStation(Canvas c) {
    final t = sceneAmbientPhase ?? 0;
    final talking = t > .20 && t < .62;
    const tone = Color(0xff3b556c);
    runner(c, const Offset(110, 147), false, true, 0, false, character,
      seated: true, lockPosition: true,
      expression: talking ? CampusSpriteExpression.talk : CampusSpriteExpression.calm);
    if (hasScenePartner) {
      runner(c, const Offset(188, 147), true, false, 0, false,
        companion ?? character, seated: true, lockPosition: true,
        castFriend: true, expression: !talking && t > .50
            ? CampusSpriteExpression.talk : CampusSpriteExpression.calm);
    }
    box(c, 126, 127, 46, 4, 1, const Color(0xffbaa487));
    line(c, 130, 131, 130, 148, tone, 1.1);
    line(c, 167, 131, 167, 148, tone, 1.1);
    for (final (i, x) in [136.0, if (hasScenePartner) 161.0].indexed) {
      box(c, x - 4, 124, 8, 2.5, 1, tone);
      line(c, x, 124, x, 117, tone, 1.3);
      oval(c, x, 116, 6.5, 5, const Color(0xff7391ac));
      if ((i == 0) == talking) dot(c, x + 2.4, 123, 1, const Color(0xff7cc7a4));
    }
  }

  void _drawLateNightDm(Canvas c) {
    final p = sceneAmbientPhase ?? 0;
    final sway = math.sin(p * 2 * math.pi);
    runner(c, const Offset(100, 146), false, true, 0, false, character,
        seated: true, lockPosition: true, frontHand: CampusHandPose.hold,
        handMotion: (sway + 1) / 2,
        heldProp: (canvas, grip) => _heldStoryPhone(canvas, grip, angle: .12));
  }

  ({double rise, double tilt, bool expressionBeat})? _castIdle(int slot) {
    if (sceneAmbientPhase == null || progress >= _resultStart) return null;
    return campusCastIdleBeat(
      timelineMilliseconds / 1000 / spriteMotionSpeed,
      slot,
      castSize: spriteTravel.length,
    );
  }

  CampusSpriteExpression _expressionBeat(CampusSpriteExpression face, int slot, bool? castBeat) {
    if (progress >= _resultStart) return face;
    if (castBeat != null) {
      return castBeat
          ? campusSceneExpressionBeat(face, seconds: .7,
              variant: reactionVariant + slot)
          : face;
    }
    final ambient = sceneAmbientPhase;
    if (ambient != null) {
      // The whole crowd must emote within the first loop. Repeat the stagger
      // bands for large crowds without resetting their entrance or movement.
      final faceSlot = slot < 2 ? slot : 2 + (slot - 2) % 10;
      final seconds = timelineMilliseconds / 1000 / spriteMotionSpeed -
          faceSlot * campusActorBeatGapSeconds;
      return campusSceneExpressionBeat(face,
          seconds: seconds, variant: reactionVariant + slot);
    }
    if (eyeSeconds == null || timelineMilliseconds <= 0) return face;
    final offset = slot * campusActorBeatGapSeconds * 1000 / timelineMilliseconds;
    return campusSceneExpressionBeat(face,
        seconds: eyeSeconds!,
        variant: reactionVariant + slot,
        cutProgress: progress - offset);
  }

  void _drawTourWalk(Canvas c, {
    double startSeconds = 0,
    void Function(Canvas, Offset)? playerProp,
  }) {
    final time = spriteMotionSeconds;
    final seconds = time == null ? null : (time - startSeconds).clamp(0.0, double.infinity);
    final walking = sceneAmbientPhase != null &&
        seconds != null && progress < _resultStart;
    final period = campusRegularWalkPeriod(spriteLoopSeconds);
    const scale = .82;
    const throughPace = .46;
    for (final friend in [if (hasScenePartner) true, false]) {
      final slot = friend ? 1 : 0;
      final oneWay = spec.walkingRoute == CampusWalkingRoute.offscreenWrap;
      const margin = 42.0;
      final laneOffset = friend ? 43.0 : -25.0;
      final elapsed = walking ? (oneWay
          ? campusOneWayFormationPhase(seconds + 1.05, slot,
              distance: 300 + margin * 2, period: period,
              minPixelSpacing: 50, paceVariation: throughPace,
              speed: spriteMotionSpeed, castCount: hasScenePartner ? 2 : 1) * period
          : campusGroupWalkElapsed(seconds + period * .16, slot)) : 0.0;
      if (walking && oneWay && (elapsed < 0 || elapsed >= period)) continue;
      final pose = campusWalkingRoutePose(elapsed, period: period,
          route: spec.walkingRoute, spriteScale: scale,
          from: oneWay ? -margin : 94 + laneOffset,
          to: oneWay ? 300 + margin : 204 + laneOffset,
          paceVariation: throughPace, gaitSlot: slot);
      // The companion occasionally looks across the lake while the player
      // keeps their eyes on the path. Neither gesture drives the feet.
      final glanceAge = (seconds ?? 0) - 1.15;
      final glancePhase = glanceAge < 0 ? 1.0 : (glanceAge % 3.7) / .82;
      final glance = walking && oneWay && friend && glancePhase < 1
          ? math.sin(glancePhase * math.pi)
          : 0.0;
      runner(c, Offset(walking ? pose.x : 148 + laneOffset, friend ? 142 : 150),
          friend, !walking || pose.right, walking ? pose.stride : 0, false,
          friend ? companion ?? character : character,
          scale: scale, lockPosition: true, castFriend: friend,
          headTilt: -.105 * glance,
          headShift: -.65 * glance,
          expression: glance > .55 ? CampusSpriteExpression.smile : null,
          frontHand: !friend && playerProp != null ? CampusHandPose.hold : null,
          heldProp: !friend ? playerProp : null);
    }
  }

  void _queueActorSceneCue(Offset feet, CampusSpriteExpression face,
      bool companion, bool facingRight, Rect actor, _ActorCueTrack track,
      {required int motionSlot}) {
    final seconds = spriteMotionSeconds;
    if (spec.activity == CampusSceneActivity.watchSunset ||
        seconds == null || sceneAmbientPhase == null ||
        progress >= _resultStart || feet.dx < 18 || feet.dx > 282) {
      return;
    }
    final classroom = spec.cueMode == CampusSceneCueMode.classroom;
    final phoneChat = spec.cueMode == CampusSceneCueMode.phoneMessage;
    String? message;
    var opacity = 0.0;
    if (classroom) {
      final cue = campusClassroomCue(seconds, _castHash(id) + reactionVariant * 13);
      if (cue?.professor == companion && cue != null) {
        message = cue.mark;
        opacity = cue.opacity;
      }
    } else if (phoneChat && !companion) {
      message = '…';
      opacity = CampusSceneCueTiming.opacity(
          seconds % CampusSceneCueTiming.period - .9);
    }

    var age = 0.0;
    var effect = message != null && opacity > 0 ? message : null;
    if (!classroom && !phoneChat) {
      final candidate = switch (face) {
        CampusSpriteExpression.surprise || CampusSpriteExpression.squeeze => '!',
        CampusSpriteExpression.stern || CampusSpriteExpression.smirk
          when spec.activity == CampusSceneActivity.debug ||
               spec.activity == CampusSceneActivity.revision => '?',
        CampusSpriteExpression.talk => '…',
        CampusSpriteExpression.smile || CampusSpriteExpression.grin ||
        CampusSpriteExpression.bright => 'star',
        _ when spec.activity == CampusSceneActivity.jog => 'motion',
        _ => null,
      };
      final sharedStart = .85 + (_castHash(id) % 17) * .047;
      final canStart = !spriteTravel.values.any((other) {
        if (identical(other.sceneCue, track)) return false;
        final age = seconds - other.sceneCue.startedAt;
        return age >= 0 && age < CampusSceneCueTiming.actorStartGap;
      });
      final active = track.sample(seconds, candidate,
          sharedStart + motionSlot * CampusSceneCueTiming.actorStartGap,
          canStart);
      if (active == null) return;
      (effect, age) = active;
      opacity = CampusSceneCueTiming.opacity(age);
    }
    if (effect == null || opacity <= 0) return;
    final smiling = effect == 'star';
    final speaking = !smiling && effect != 'motion';

    final fromRight = !facingRight;
    final sideGap = smiling ? 13.0 : 16.0;
    final rise = speaking ? 0.0 : (age / CampusSceneCueTiming.duration) * 6;
    final candidates = <Rect>[
      for (final right in [fromRight, !fromRight])
        for (final lift in [0.0, 9.0])
          Rect.fromCenter(
              center: Offset(right ? actor.right + sideGap : actor.left - sideGap,
                  actor.top + 5 - rise - lift),
              width: speaking ? 23 : 15, height: speaking ? 25 : 13),
    ];
    final mark = effect;
    final alpha = opacity;
    final queue = speaking ? _sceneSpeech : _sceneActorEffects;
    queue.add((candidates: candidates, draw: (canvas, slot) {
      final at = slot.center;
      if (speaking) {
        _drawActorBubble(canvas, at, actor.center.dx, mark, alpha);
      } else if (smiling) {
        final shade = const Color(0xfff4de9a).withValues(alpha: alpha * .90);
        final towardActor = at.dx < actor.center.dx ? 1.0 : -1.0;
        _paintSceneGlint(canvas, at.dx + towardActor, at.dy, 4.4, shade);
        dot(canvas, at.dx - 5.3 * towardActor, at.dy - 3, 1.15, shade);
      } else {
        final shade = const Color(0xffe9e0d0).withValues(alpha: alpha * .78);
        line(canvas, at.dx - 4, at.dy, at.dx + 2, at.dy - 1.4, shade, 1);
        line(canvas, at.dx - 5, at.dy + 3, at.dx, at.dy + 2, shade, 1);
      }
    }));
  }

  void _drawActorBubble(Canvas c, Offset center, double feetX, String mark,
      double opacity) {
    if (opacity <= 0) return;
    final tail = feetX < center.dx ? -1.0 : 1.0;
    final border = const Color(0xff65b8ef).withValues(alpha: opacity * .92);
    final ink = const Color(0xff485863).withValues(alpha: opacity);
    c.save();
    c.translate(center.dx, center.dy);
    c.save();
    c.scale(tail, 1);
    const round = Rect.fromLTWH(-10, -10, 20, 20);
    final shape = Path()
      ..arcTo(round, 1.25, 2 * math.pi - .55, true)
      ..quadraticBezierTo(8, 9.5, 8.5, 12)
      ..quadraticBezierTo(5.7, 11.5, 10 * math.cos(1.25), 10 * math.sin(1.25))
      ..close();
    fill(c, shape, Colors.white.withValues(alpha: opacity));
    outline(c, shape, border, .42);
    c.restore();
    switch (mark) {
      case '…':
        for (final x in [-3.8, 0.0, 3.8]) {
          dot(c, x, .65, 1, ink);
        }
      case '?':
        outline(c, Path()
          ..moveTo(-2.7, -2.1)
          ..cubicTo(-2.8, -6, 3.7, -6, 2.5, -2)
          ..quadraticBezierTo(1.8, -.5, 0, .3)
          ..lineTo(0, 1.65), ink, 1.3);
        dot(c, 0, 4, .85, ink);
      case '!':
        line(c, 0, -4.9, 0, 1.5, ink, 1.45);
        dot(c, 0, 4, .85, ink);
    }
    c.restore();
  }

  void _drawTimedPropGlint(Canvas c, Offset at, double radius, Color shade,
      {double delay = .65, double rise = 7}) {
    final seconds = spriteMotionSeconds;
    if (seconds == null || sceneAmbientPhase == null ||
        progress >= _resultStart) {
      return;
    }
    final age = (seconds % CampusSceneCueTiming.period) - delay;
    final alpha = CampusSceneCueTiming.opacity(age);
    if (alpha == 0) return;
    final drift = age / CampusSceneCueTiming.duration;
    _drawSceneGlint(c, at.dx + drift * 2, at.dy - rise * drift, radius,
        shade.withValues(alpha: alpha * shade.a));
  }

  // Foreground accents follow the activity. The ambient phase loops; the
  // story intro and the result transition do not restart with it.
  void _drawActivityAccent(Canvas c) {
    final living = sceneAmbientPhase;
    if (living == null &&
        (timelineMilliseconds <= 0 ||
            progress < campusEntranceEnd ||
            progress >= _resultStart)) {
      return;
    }
    final phase = living ??
        (progress - campusEntranceEnd) / (_resultStart - campusEntranceEnd);
    final p = (phase + (_castHash(id) % 31) / 31) % 1;
    final cueAge = ((spriteMotionSeconds ?? timelineMilliseconds / 1000) +
            (_castHash(id) % 13) * .08) % CampusSceneCueTiming.period - .55;
    final strength = CampusSceneCueTiming.opacity(cueAge);
    final amber = const Color(0xffc18b39).withValues(alpha: strength * .88);
    final light = const Color(0xfffcf1cc).withValues(alpha: strength * .92);
    final action = spec.activity;
    switch (action) {
      case CampusSceneActivity.piano ||
            CampusSceneActivity.perform ||
            CampusSceneActivity.soundcheck ||
            CampusSceneActivity.audience:
        for (var i = 0; i < 2; i++) {
          final age = cueAge - i * .72;
          final q = (age / CampusSceneCueTiming.duration).clamp(0.0, 1.0);
          final alpha = CampusSceneCueTiming.opacity(age);
          if (alpha == 0) continue;
          final x = 158 + i * 17 + 8 * q, y = 101 - 27 * q;
          final ink = (i.isEven ? const Color(0xffc9811c) : const Color(0xff357fac))
              .withValues(alpha: alpha * .94);
          _queuePropEffect(c, Rect.fromLTRB(x - 3, y - 10, x + 8, y + 2),
              (canvas) {
            oval(canvas, x, y, 5.1, 3.7, ink);
            line(canvas, x + 2, y, x + 2, y - 9, ink, 1.2);
            outline(canvas, Path()
              ..moveTo(x + 2, y - 9)
              ..quadraticBezierTo(x + 6, y - 9, x + 7, y - 5), ink, 1.2);
          });
        }
      case CampusSceneActivity.eat ||
            CampusSceneActivity.pizza ||
            CampusSceneActivity.chicken ||
            CampusSceneActivity.dumpling ||
            CampusSceneActivity.microwave ||
            CampusSceneActivity.drink:
        final cup = action == CampusSceneActivity.drink;
        if (cup &&
            (setting == CampusSetting.cafe ||
                setting == CampusSetting.teaRoom)) {
          break;
        }
        final oven = action == CampusSceneActivity.microwave;
        for (var i = 0; i < 2; i++) {
          final q = (p + i * .23) % 1;
          final x = (oven ? 184.0 : 141.0) + i * 10;
          final y = (oven ? 83.0 : 115.0) - q * 13;
          final bend = 3 * math.sin(q * math.pi * 2 + i);
          outline(
              c,
              Path()
                ..moveTo(x, y + 6)
                ..cubicTo(x + bend, y + 1, x - bend, y - 2, x - 1, y - 6),
              const Color(0xffefd9a8)
                  .withValues(alpha: .90 * math.sin(q * math.pi)),
              1.55);
        }
      case CampusSceneActivity.write ||
            CampusSceneActivity.submit ||
            CampusSceneActivity.revision ||
            CampusSceneActivity.peerReview:
        final printer = setting == CampusSetting.printCorner;
        final x = (printer ? 167.0 : 145.0) + 7 * p, y = 123 - 13 * p;
        fill(
            c,
            Path()
              ..moveTo(x - 4, y - 3)
              ..lineTo(x + 5, y - 4)
              ..lineTo(x + 6, y + 3)
              ..lineTo(x - 3, y + 5)
              ..close(),
            light);
        line(c, x - 1, y, x + 3, y - .5, amber, .85);
      case CampusSceneActivity.debug ||
            CampusSceneActivity.compute ||
            CampusSceneActivity.compare ||
            CampusSceneActivity.prototype:
        if (setting == CampusSetting.workshop ||
            setting == CampusSetting.innovationStudio) {
          final drift = (cueAge / CampusSceneCueTiming.duration).clamp(0.0, 1.0);
          if (strength > 0) {
            _drawSceneGlint(c, 154 + 10 * drift, 111 - 10 * drift, 4.2, amber);
          }
        }
      case CampusSceneActivity.travelPhoto ||
            CampusSceneActivity.hangPhoto ||
            CampusSceneActivity.viewPhoto ||
            CampusSceneActivity.portrait:
        if (strength > 0) _drawSceneGlint(c, 170, 85, 3.1, light);
      case CampusSceneActivity.ride || CampusSceneActivity.jog:
        for (var i = 0; i < 3; i++) {
          final x = 105 - (p * 22 + i * 11), y = 142 + i * 1.7;
          line(c, x, y, x - 9 - i * 2, y, amber, 1.20);
        }
        _drawScenePuff(c, 100 - p * 24, 145 - p * 6, 2.5, amber);
      case CampusSceneActivity.swim:
        for (var i = 0; i < 3; i++) {
          final dx = i * 6.0 + p * 4;
          dot(c, 148 + dx, 115 - p * (6 + i * 2), 1.25, light);
        }
      case CampusSceneActivity.doorRain:
        for (var i = 0; i < 2; i++) {
          final dx = i * 32.0;
          final q = (p + i * .4) % 1;
          outline(
              c,
              Path()
                ..addOval(Rect.fromCenter(
                  center: Offset(63 + dx, 142 - i * 3),
                  width: 7 + q * 12,
                  height: 2 + q * 3,
                )),
              const Color(0xffc7dce0)
                  .withValues(alpha: .65 * math.sin(q * math.pi)),
              .9);
        }
      default:
        break;
    }
  }

  void _drawRainDoorDeparture(Canvas c, double t) {
    final ambient = sceneAmbientPhase;
    final progress = t >= _resultStart
        ? 1.0
        : (ambient != null
            ? campusLiveForwardProgress(spec.ambientLoop, timelineMilliseconds / 1000)
            : t / _resultStart).clamp(0.0, 1.0);
    final walk = campusRainDoorBlocking(progress);
    final rain = ambient ?? progress;
    const night = Color(0xff2a4050);
    const wet = Color(0xff4d6778);
    const trim = Color(0xff8a9291);
    const rainInk = Color(0xaecbdee0);
    // The left side is indoors; the open door leads into the rain on the right.
    box(c, 195, 43, 105, 70, 0, night);
    box(c, 195, 111, 105, 51, 0, wet);
    line(c, 195, 148, 300, 148, const Color(0xff778f9b), 1.5);
    for (var i = 0; i < 15; i++) {
      final x = 204.0 + i * 6.2;
      final y = 43 + (i * 17 + rain * 93) % 91;
      line(c, x, y, x - 4, y + 10, rainInk, .8);
    }
    box(c, 153, 53, 44, 89, 2, trim);
    box(c, 157, 57, 36, 84, 1, night);
    line(c, 153, 142, 197, 142, const Color(0xffbabfbd), 2.4);
    final edge = 158 + 30 * walk.doorOpen;
    final skew = 8 * walk.doorOpen;
    fill(
        c,
        Path()
          ..moveTo(193, 56)
          ..lineTo(edge, 57 + skew)
          ..lineTo(edge, 139 - skew)
          ..lineTo(193, 141)
          ..close(),
        const Color(0xff62757c));
    line(c, edge, 57 + skew, edge, 139 - skew, const Color(0xff394b56), 1.3);
    dot(c, edge + 2, 101, 1.6, const Color(0xffd6b880));
    final slam = ((progress - .75) / .075).clamp(0.0, 1.0);
    if (slam > 0 && slam < 1) {
      final ink = Color.lerp(const Color(0xffe8d7ae), trim, slam)!;
      line(c, 150 - slam * 4, 83, 143 - slam * 7, 78, ink, 1.5);
      line(c, 149 - slam * 4, 100, 140 - slam * 6, 100, ink, 1.5);
    }
    // The player starts after their partner, then hesitates at the threshold.
    // Leaving the shelter is decided by the dialogue choice, not this intro.
    runner(
        c,
        Offset(walk.playerX, 149),
        false,
        true,
        walk.chasing ? math.sin(walk.playerX * math.pi / 8) * .7 : 0,
        false,
        character,
        gesture: walk.chasing ? 2 : .85);
    if (hasScenePartner && walk.x < 315) {
      runner(
          c,
          Offset(walk.x, 147.5),
          true,
          true,
          walk.walking ? math.sin(walk.x * math.pi / 9) * .74 : 0,
          false,
          companion ?? character,
          castFriend: true);
    }
  }

  void _drawContextualSolo(Canvas c, CampusSceneActivity action, double t) {
    final phase = sceneAmbientPhase ?? t;
    final wave = math.sin(phase * 2 * math.pi);
    switch (action) {
      case CampusSceneActivity.doorRain:
        if (_isRainDoorDeparture(id) || source == 'rainyHallwayDoor') {
          _drawRainDoorDeparture(c, t);
          return;
        }
        box(c, 0, 34, 300, 128, 0, const Color(0x5960748a));
        box(c, 156, 55, 42, 85, 3, const Color(0xff46535d));
        box(c, 161, 59, 32, 77, 2, const Color(0xff64727a));
        dot(c, 166, 102, 2, const Color(0xffd6b880));
        for (var i = 0; i < 12; i++) {
          final x = 12.0 + i * 10;
          final y = 41.0 + ((i * 23 + phase * 90) % 90);
          line(c, x, y, x - 4, y + 10, const Color(0xaecbdee0), 1);
        }
        if (hasScenePartner) {
          runner(c, const Offset(218, 148), true, false, 0, false,
              companion ?? character,
              castFriend: true, gesture: -wave);
        }
        runner(c, const Offset(147, 147), false, true, 0, false, character,
            gesture: 3 + wave);
      case CampusSceneActivity.wakeRush:
        _drawWakeupOnLoft(c, t);
      default:
        break;
    }
  }
}
