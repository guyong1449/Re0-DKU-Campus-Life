part of 'campus_event_scene.dart';

// Real-time envelope so fast scene playback never shortens the readable hold.
const _storyBubbleFadeIn = .12;
const _storyBubbleHold = 1.0;
const _storyBubbleFadeOut = .65;
const _storyBubbleDuration =
    _storyBubbleFadeIn + _storyBubbleHold + _storyBubbleFadeOut;

@visibleForTesting
double campusStoryBubbleOpacity(double age) {
  if (age < 0 || age >= _storyBubbleDuration) return 0;
  if (age < _storyBubbleFadeIn) {
    return Curves.easeOut.transform(age / _storyBubbleFadeIn);
  }
  final fade = age - _storyBubbleFadeIn - _storyBubbleHold;
  if (fade <= 0) return 1;
  return 1 - Curves.easeInOut.transform(fade / _storyBubbleFadeOut);
}

class _StoryBubbleTrack {
  String? _mark;
  double _start = -10;
  double _last = -1;

  (String, double)? sample(double seconds, String? candidate) {
    if (seconds < _last) {
      _mark = null;
      _start = -10;
    }
    _last = seconds;
    final age = seconds - _start;
    if (_mark != null && age < _storyBubbleDuration) {
      return (_mark!, campusStoryBubbleOpacity(age));
    }
    // A brief gap prevents an unchanged expression from immediately flashing
    // a second bubble. The mark cannot swap while the current bubble is open.
    _mark = null;
    if (candidate == null || age < _storyBubbleDuration + .55) return null;
    _mark = candidate;
    _start = seconds;
    return (_mark!, 0);
  }
}

@visibleForTesting
Offset campusStoryBubbleCenter(Offset feet, double scale,
    {required bool right}) {
  const edge = 18.0;
  final gap = 13 + 13 * scale;
  final prefer = feet.dx + (right ? gap : -gap);
  final side = prefer < edge || prefer > 300 - edge
      ? feet.dx + (right ? -gap : gap)
      : prefer;
  return Offset(side.clamp(edge, 300 - edge),
      (feet.dy - 45 * scale - 11).clamp(46.0, 140.0));
}

/// A walking route pauses at each end and turns before retracing its steps.
@visibleForTesting
({double x, bool right, double stride}) campusWalkingLoopPose(
    double phase, {required double from, required double to}) {
  final p = phase % 1;
  final returning = p >= .5;
  final local = (p % .5) / .5;
  final u = ((local - .09) / .82).clamp(0.0, 1.0);
  final walk = Curves.easeInOut.transform(u);
  final x = from + (to - from) * (returning ? 1 - walk : walk);
  final stride = u == 0 || u == 1
      ? 0.0
      : campusActorTravelStride((to - from).abs() * walk, 1) *
          math.sin(math.pi * u).clamp(0.0, 1.0);
  return (x: x, right: returning ? to < from : to > from, stride: stride);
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
({double x, bool paused, double stride}) campusPhotographyWorkshopWalk(
    double seconds, {required bool guide, double speed = 1}) {
  // Quiet entrance, a real viewing stop, then a complete offscreen exit.
  // The guide leads by .85 seconds (.5 minimum even on faster replays).
  const period = 9.2;
  final phase = (seconds + (guide ? math.max(.85, .5 * speed) : 0)) % period;
  final stop = guide ? 181.0 : 132.0;
  const entered = 3.6;
  const depart = 5.0;
  const gone = 9.0;
  double ease(double t) => t * t * (3 - 2 * t);
  double stride(double p, double travelled) =>
      campusActorTravelStride(travelled, .85) * (4 * p * (1 - p));
  if (phase < entered) {
    final p = phase / entered;
    final travelled = (stop + 32) * ease(p);
    return (x: -32 + travelled, paused: false, stride: stride(p, travelled));
  }
  if (phase <= depart) return (x: stop, paused: true, stride: 0.0);
  final p = ((phase - depart) / (gone - depart)).clamp(0.0, 1.0);
  final travelled = (332 - stop) * ease(p);
  return (x: stop + travelled, paused: false, stride: stride(p, travelled));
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
  final p = phase % 1;
  final low = left - margin;
  final high = rightEdge + margin;
  return right ? low + (high - low) * p : high - (high - low) * p;
}

typedef CampusClassroomCue = ({bool professor, String mark, double opacity});

CampusClassroomCue? campusClassroomCue(double seconds, int seed) {
  if (seconds < 0) return null;
  const beat = 2.35;
  final turn = (seconds / beat).floor();
  final hash = ((seed * 521 + turn * 227) ^ (turn * 2081)) & 0x7fffffff;
  final professor = hash % 7 < 4;
  final mark = switch ((hash ~/ 7) % 5) {
    0 || 1 => '…',
    2 => '?',
    3 => '!',
    _ => null,
  };
  final p = (seconds % beat - (.22 + (hash % 19) * .035)) / 1.06;
  if (p <= 0 || p >= 1 || mark == null) return null;
  return (professor: professor, mark: mark, opacity: math.sin(math.pi * p));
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
    walkSpeed: 40,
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
      drum * .85 + (sceneAmbientPhase ?? 0) * 2 * math.pi * (5 + drum);

  void _drawOneWayTrackRun(Canvas c) {
    final moving = sceneAmbientPhase != null && progress < _resultStart;
    final right = entrance.walkDirection > 0;
    for (final other in [if (hasScenePartner) true, false]) {
      final phase = castPhase(sceneAmbientPhase ?? 0, other ? 1 : 0);
      final x = moving
          ? campusSportLaneX(phase, right: right)
          : (other ? 174.0 : 112.0);
      final y = source == 'fridayRun'
          ? (other ? 140.0 : 149.0)
          : campusTrackLaneY(x, other ? 1.5 : 2.5);
      if (x < -22 || x > 322) continue;
      final stride = moving ? math.sin(phase * math.pi * 20) * .82 : 0.0;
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
    final photography = _isPhotographyWorkshop(id, source);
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
            gesture: guide && paused ? 4.5 : 0);
        continue;
      }
      final phase = castPhase((sceneAmbientPhase ?? .45) + .12, guide ? 1 : 0);
      final easeIn = ((phase - .10) / .34).clamp(0.0, 1.0);
      final easeOut = ((phase - .58) / .42).clamp(0.0, 1.0);
      final gap = phase < .10
          ? 105 * phase / .10
          : 105 + Curves.easeOutCubic.transform(easeIn) * 57 +
              Curves.easeInCubic.transform(easeOut) * 181;
      final x = active ? -25 + gap % 356 : (guide ? 187.0 : 111.0);
      final paused = phase > .40 && phase < .61;
      final stride = active && !paused ? math.sin(gap * .40) * .53 : 0.0;
      final face = active && paused
          ? (guide ? CampusSpriteExpression.talk : CampusSpriteExpression.smirk)
          : null;
      runner(c, Offset(x, guide ? 136 : 148), guide, true, stride, false,
          guide ? companion ?? character : character, scale: .85,
          castFriend: guide, expression: face,
          gesture: guide && paused ? 4.5 : 0);
    }
  }

  void _drawSoftNote(Canvas c, double x, double y, Color color) {
    oval(c, x - 1.6, y + 3.8, 4.7, 3.4, color);
    line(c, x + .3, y + 3.6, x + .3, y - 4, color, 1.25);
    outline(c, Path()..moveTo(x + .3, y - 4)
      ..quadraticBezierTo(x + 4.8, y - 3.1, x + 4.5, y + .3), color, 1.2);
  }

  void _drawLateNightDm(Canvas c) {
    final p = sceneAmbientPhase ?? 0;
    final sway = math.sin(p * 2 * math.pi);
    runner(c, const Offset(100, 146), false, true, 0, false, character,
        seated: true, lockPosition: true, frontHand: Offset(12, -21 + sway));
    final y = 120.0 + sway;
    box(c, 112, y, 6.8, 12.2, 1.3, const Color(0xff405768));
    box(c, 113, y + 1.1, 4.8, 8.7, .7, const Color(0xffc4dbd8));
    box(c, 113.5, y + 3, 2.8, 1.25, .5, const Color(0xff71978c));
    box(c, 114.5, y + 5.3, 2.8, 1.25, .5, const Color(0xffd6a66c));
  }

  CampusSpriteExpression _expressionBeat(CampusSpriteExpression face, int slot) {
    if (progress >= _resultStart) return face;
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

  void _drawActorStoryCue(
    Canvas c,
    Offset feet,
    double scale,
    CampusSpriteExpression face,
    bool companion,
    _StoryBubbleTrack? track,
    String? forcedMark,
  ) {
    final motionTime = spriteMotionSeconds;
    if (id == 'ev_midnight_dm' || id == 'family' || motionTime == null ||
        track == null || progress >= _resultStart) {
      return;
    }
    final seconds = motionTime / spriteMotionSpeed;
    final classroom =
        id.startsWith('classroom:') || id.startsWith('weekly_class:');
    String? mark = forcedMark;
    if (forcedMark == null && classroom) {
      final cue = campusClassroomCue(seconds, _castHash(id) + reactionVariant * 13);
      if (cue?.professor == companion) mark = cue?.mark;
    } else if (forcedMark == null) {
      mark = switch (face) {
        CampusSpriteExpression.surprise || CampusSpriteExpression.squeeze => '!',
        CampusSpriteExpression.stern || CampusSpriteExpression.smirk
          when spec.activity == CampusSceneActivity.debug ||
               spec.activity == CampusSceneActivity.revision => '?',
        CampusSpriteExpression.talk when spec.setting != CampusSetting.theatre => '…',
        _ => null,
      };
    }
    // Keep tracking offscreen so a re-entry cannot leave a stale bubble.
    final cue = track.sample(seconds, mark);
    if (feet.dx < 18 || feet.dx > 282 || feet.dy - 43 * scale < 44) return;
    final anchor = campusStoryBubbleCenter(feet, scale, right: companion);
    if (cue != null) {
      _drawActorBubble(c, anchor, feet.dx, cue.$1, cue.$2);
      return;
    }
    // Motion dashes and sparkles are not speech; retain their lighter rhythm.
    if (sceneAmbientPhase == null) return;
    final isStar = face == CampusSpriteExpression.smile ||
        face == CampusSpriteExpression.grin ||
        face == CampusSpriteExpression.bright;
    if (!isStar && spec.activity != CampusSceneActivity.jog) return;
    final beat = ((seconds + (_castHash(id) % 23) * .07 +
        (companion ? .65 : 0)) % 2.65 - .55) / .78;
    if (beat <= 0 || beat >= 1) return;
    final shade = (isStar ? const Color(0xffe8c88c) : const Color(0xffe9e0d0))
        .withValues(alpha: .78 * math.sin(math.pi * beat));
    if (isStar) {
      _drawSceneGlint(c, anchor.dx, anchor.dy, 3.7, shade);
      dot(c, anchor.dx + 6, anchor.dy - 5, 1.1, shade);
    } else {
      line(c, anchor.dx - 4, anchor.dy, anchor.dx + 1, anchor.dy - 1.4, shade, 1);
      line(c, anchor.dx - 6, anchor.dy + 3, anchor.dx - 2, anchor.dy + 2, shade, 1);
    }
  }

  void _drawActorBubble(Canvas c, Offset center, double feetX, String mark,
      double opacity) {
    if (opacity <= 0) return;
    final tail = feetX < center.dx ? -1.0 : 1.0;
    final border = const Color(0xff7e807d).withValues(alpha: opacity);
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
    outline(c, shape, border, 1);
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
    final strength = math.sin(p * math.pi);
    final amber = const Color(0xffc18b39).withValues(alpha: strength * .88);
    final light = const Color(0xfffcf1cc).withValues(alpha: strength * .92);
    final action = spec.activity;
    switch (action) {
      case CampusSceneActivity.piano ||
            CampusSceneActivity.perform ||
            CampusSceneActivity.soundcheck ||
            CampusSceneActivity.audience:
        for (var i = 0; i < 2; i++) {
          final q = (p + i * .38) % 1;
          final alpha = math.sin(q * math.pi);
          final x = 158 + i * 17 + 8 * q, y = 101 - 27 * q;
          final ink = (i.isEven ? const Color(0xffc9811c) : const Color(0xff357fac))
              .withValues(alpha: alpha * .94);
          oval(c, x, y, 5.1, 3.7, ink);
          line(c, x + 2, y, x + 2, y - 9, ink, 1.2);
          outline(
              c,
              Path()
                ..moveTo(x + 2, y - 9)
                ..quadraticBezierTo(x + 6, y - 9, x + 7, y - 5),
              ink,
              1.2);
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
          _drawSceneGlint(c, 154 + 15 * p, 115 - 13 * p, 4.4, amber);
          _drawSceneGlint(c, 172, 118 - 8 * p, 2.6, light);
        }
      case CampusSceneActivity.travelPhoto ||
            CampusSceneActivity.hangPhoto ||
            CampusSceneActivity.viewPhoto ||
            CampusSceneActivity.portrait:
        for (final dx in [-1.0, 1.0]) {
          final x = 150 + dx * (14 - 2 * strength);
          for (final dy in [-1.0, 1.0]) {
            final y = 96 + dy * 10;
            line(c, x, y, x - dx * 4, y, light, 1.3);
            line(c, x, y, x, y - dy * 4, light, 1.3);
          }
        }
        _drawSceneGlint(c, 170, 85, 3.1, light);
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
          runner(c, Offset(218 + wave * 5, 148), true, false, wave * .18, false,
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
