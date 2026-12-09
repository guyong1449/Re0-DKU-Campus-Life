part of 'campus_event_scene.dart';

typedef CampusActorBounds = (Offset, Offset, Offset);

enum CampusActorPhase { dwell, gesture, rest, turn, walk }

typedef CampusActorPose = ({
  Offset point,
  Offset gestureEnd,
  CampusActorPhase phase,
  double progress,
  double stride,
  bool right,
  bool blink,
  int cycle,
});

/// Feet positions are inset from the sides and from the actor's head clearance.
CampusActorBounds campusHomeRoamBounds(double width) {
  final inset = math.min(width / 2, 21.0);
  return (Offset(inset, 55), Offset(width - inset, 60), Offset(width * .5, 96));
}

CampusActorBounds _linearActorBounds(double width, double floor, double span) {
  final center = width / 2;
  final half = math.min(span, math.max(0.0, center - 24));
  return (
    Offset(center - half, floor),
    Offset(center + half, floor),
    Offset(center, floor)
  );
}

class CampusAmbientActorController {
  CampusAmbientActorController({
    required this.walkSpeed,
    this.minimumStep = 22,
    this.dwellMin = 1.2,
    this.dwellMax = 2.8,
    this.gestureDuration = 1.9,
  });

  final double walkSpeed, minimumStep, dwellMin, dwellMax, gestureDuration;
  CampusActorBounds? _bounds;
  Offset _from = Offset.zero, _to = Offset.zero;
  double _phaseStart = 0;
  double _duration = 0;
  CampusActorPhase _phase = CampusActorPhase.dwell;
  int _cycle = 0;
  bool _right = true;
  double _lastTime = 0;

  static Offset initialPoint(CampusActorBounds bounds) =>
      (bounds.$1 + bounds.$2 + bounds.$3) / 3;

  static Offset _waypoint(
    CampusActorBounds bounds,
    Offset from,
    math.Random random,
    double minimum,
  ) {
    var furthest = from;
    final centroid = initialPoint(bounds);
    final vertices = [bounds.$1, bounds.$2, bounds.$3];
    vertices.sort((a, b) =>
        (a - from).distanceSquared.compareTo((b - from).distanceSquared));
    final opposite = vertices[1 + random.nextInt(2)];
    for (var attempt = 0; attempt < 16; attempt++) {
      // Mix interior samples with three corner regions.
      var a = random.nextDouble(), b = random.nextDouble();
      if (a + b > 1) {
        a = 1 - a;
        b = 1 - b;
      }
      final interior = bounds.$1 * a + bounds.$2 * b + bounds.$3 * (1 - a - b);
      final point =
          attempt % 4 == 3 ? interior : Offset.lerp(interior, opposite, .82)!;
      if ((point - from).distance >= minimum) return point;
      if ((point - from).distanceSquared > (furthest - from).distanceSquared) {
        furthest = point;
      }
    }
    for (final vertex in vertices) {
      final point = Offset.lerp(centroid, vertex, .92)!;
      if ((point - from).distanceSquared > (furthest - from).distanceSquared) {
        furthest = point;
      }
    }
    return furthest;
  }

  static Offset homeWaypoint(int seed, int index, double width) {
    final bounds = campusHomeRoamBounds(width);
    var point = initialPoint(bounds);
    for (var i = 1; i <= index + 1; i++) {
      point = _waypoint(bounds, point, math.Random(seed ^ (i * 85727)), 22);
    }
    return point;
  }

  static bool _boundsClose(CampusActorBounds? a, CampusActorBounds b) {
    if (a == null) return false;
    return (a.$1 - b.$1).distanceSquared <= 2.25 &&
        (a.$2 - b.$2).distanceSquared <= 2.25 &&
        (a.$3 - b.$3).distanceSquared <= 2.25;
  }

  /// Immediately triggers a fresh gesture at the actor's current position.
  void triggerGesture(double seconds) {
    if (_bounds == null) return;
    final current = switch (_phase) {
      CampusActorPhase.walk when _duration > 0 => Offset.lerp(
          _from,
          _to,
          ((seconds - _phaseStart) / _duration).clamp(0.0, 1.0),
        )!,
      CampusActorPhase.turn => _from,
      _ => _to,
    };
    _from = _to = current;
    _phaseStart = seconds;
    _duration = gestureDuration;
    _phase = CampusActorPhase.gesture;
    _lastTime = seconds;
  }

  CampusActorPose sample(double seconds, CampusActorBounds bounds, int seed) {
    if (!_boundsClose(_bounds, bounds) || seconds < _lastTime) {
      _bounds = bounds;
      _from = _to = initialPoint(bounds);
      _phaseStart = seconds;
      _duration = dwellMin;
      _phase = CampusActorPhase.dwell;
      _cycle = 0;
      _right = true;
    }
    _lastTime = seconds;
    while (seconds >= _phaseStart + _duration) {
      _phaseStart += _duration;
      switch (_phase) {
        case CampusActorPhase.dwell:
          _phase = CampusActorPhase.gesture;
          _duration = gestureDuration;
        case CampusActorPhase.gesture:
          _phase = CampusActorPhase.rest;
          _duration =
              .65 + math.Random(seed ^ (_cycle * 61903)).nextDouble() * .55;
        case CampusActorPhase.rest:
          _phase = CampusActorPhase.turn;
          _from = _to;
          _to = _waypoint(bounds, _from,
              math.Random(seed ^ ((_cycle + 1) * 85727)), minimumStep);
          _duration = .27;
        case CampusActorPhase.turn:
          _phase = CampusActorPhase.walk;
          _right = _to.dx == _from.dx ? _right : _to.dx > _from.dx;
          _duration = math.max(.05, (_to - _from).distance / walkSpeed);
        case CampusActorPhase.walk:
          _phase = CampusActorPhase.dwell;
          _cycle++;
          _duration = dwellMin +
              (dwellMax - dwellMin) *
                  math.Random(seed ^ (_cycle * 29303)).nextDouble();
      }
    }
    final elapsed = seconds - _phaseStart;
    final p = _duration <= 0 ? 1.0 : (elapsed / _duration).clamp(0.0, 1.0);
    final distance = (_to - _from).distance;
    final pivot = _phase == CampusActorPhase.turn && distance > 0;
    final walking = _phase == CampusActorPhase.walk;
    final steps = math.max(1, (distance / 12).round());
    final stride = walking && distance > 1e-3
        ? math.sin(p * steps * math.pi) * .60
        : pivot
            ? math.sin(p * math.pi * 3) * math.sin(p * math.pi) * .45
            : 0.0;
    final gestureEnd = _cycle == 0 ? bounds.$2 : _from;
    return (
      point: walking
          ? Offset.lerp(_from, _to, p)!
          : pivot
              ? _from
              : _to,
      gestureEnd: gestureEnd,
      phase: _phase,
      progress: p,
      stride: stride,
      right:
          pivot && p >= .5 && _to.dx != _from.dx ? _to.dx > _from.dx : _right,
      blink: (_phase == CampusActorPhase.dwell ||
              _phase == CampusActorPhase.rest) &&
          elapsed >= .76 &&
          elapsed < .88,
      cycle: _cycle,
    );
  }
}

class _AmbientActorClock extends ChangeNotifier {
  _AmbientActorClock(TickerProvider vsync) {
    _ticker = vsync.createTicker((elapsed) {
      seconds =
          _previous + elapsed.inMicroseconds / Duration.microsecondsPerSecond;
      notifyListeners();
    });
  }

  late final Ticker _ticker;
  double seconds = 0;
  double _previous = 0;

  void sync(bool active) {
    if (active && !_ticker.isActive) {
      _previous = seconds;
      _ticker.start();
    } else if (!active && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

typedef _ActorReaction = ({double jump, double shift, double gesture});

_ActorReaction _actorReactionFor(CampusFaceBeat beat, double phase) {
  final strength = phase == 1 ? 0.0 : math.sin(phase * math.pi);
  return switch (beat) {
    CampusFaceBeat.success => (
        jump: math.sin(phase * math.pi * 4).abs() * strength * 6,
        shift: 0,
        gesture: 6 * strength,
      ),
    CampusFaceBeat.nearMiss => (
        jump: 0,
        shift: math.sin(phase * math.pi * 6) * strength * 4,
        gesture: 3 * strength,
      ),
    CampusFaceBeat.miss => (jump: 0, shift: 0, gesture: -2 * strength),
    CampusFaceBeat.arrival => (jump: 0, shift: 0, gesture: 0),
  };
}

mixin _AmbientActorDrawing on _CampusBrushes, _CampusPersonSprite {
  void drawAmbientActor(
    Canvas canvas,
    Offset feet,
    CampusAppearance appearance, {
    required bool facesRight,
    required double stride,
    required CampusSpriteExpression face,
    required double scale,
    double jump = 0,
    bool isBlinking = false,
    double gesture = 0,
    double headTilt = 0,
    double headShift = 0,
    CampusHandPose? frontHand,
    CampusHandPose? rearHand,
  }) {
    oval(canvas, feet.dx, feet.dy + scale, 37 * scale, 7 * scale,
        const Color(0x32776248));
    runner(canvas, feet - Offset(0, jump), false, facesRight, stride, false,
        appearance.character,
        paintGroundShadow: false,
        scale: scale,
        expression: face,
        isBlinking: isBlinking,
        gesture: gesture,
        headTilt: headTilt,
        headShift: headShift,
        frontHand: frontHand,
        rearHand: rearHand);
  }

  void drawActorSparks(Canvas canvas, double x, double floor, double progress) {
    final teal = const Color(0xff187f76).withValues(alpha: .69);
    final warm = const Color(0xffdc833b).withValues(alpha: .73);
    _drawSceneGlint(canvas, x + 19, floor - 40 - progress * 6, 3, warm);
    _drawSceneGlint(canvas, x - 19, floor - 30 - progress * 5, 2.2, teal);
  }
}
