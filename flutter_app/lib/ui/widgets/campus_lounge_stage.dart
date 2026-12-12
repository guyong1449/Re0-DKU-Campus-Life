import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart'
    show
        CampusAmbientCatCoat,
        CampusAmbientCatSprite,
        CampusContactAvatar,
        CampusHandPose,
        CampusNpcStyle,
        CampusPlayerSpritePreview,
        CampusSceneBackdrop,
        CampusSpriteExpression,
        campusPersonStyle;
import 'campus_lounge_catalog.dart';
import 'campus_lounge_scene_viewport.dart';
import 'campus_lounge_studio_page.dart';
import 'scene/campus_scene_cue_art.dart';
import 'scene/campus_scene_cue_timing.dart';
import 'scene/campus_scene_palette.dart';
import 'scene/campus_scene_spec.dart';

enum _LoungeActorMode { walking, resting, greeting }

class _LoungeActorState {
  _LoungeActorState({
    required this.id,
    required this.isPlayer,
    required this.x,
    required this.depth,
    required this.targetX,
    required this.facingRight,
    required this.phaseOffset,
    required this.speed,
    this.person,
    this.npcStyle,
  });

  final String id;
  final bool isPlayer;
  CampusPerson? person;
  CampusNpcStyle? npcStyle;

  double x; // normalized [0.10 .. 0.88]
  final double depth; // normalized [0.0 .. 1.0] vertical floor band
  double targetX;
  bool facingRight;
  final double phaseOffset;
  final double speed;
  double stride = 0;
  double walkPhase = 0;
  double modeTimer = 0;
  _LoungeActorMode mode = _LoungeActorMode.walking;
  CampusSpriteExpression? greetingExpression;

  double pokeTimer = 0;
  int pokeCount = 0;
  double lastPokeElapsed = -10;
  bool isComboPoke = false;
  bool isDragging = false;
}

class _LoungeCatState {
  _LoungeCatState({
    required this.coat,
    required this.x,
    required this.targetX,
    required this.facingLeft,
    required this.modeTimer,
  });

  final CampusAmbientCatCoat coat;
  double x;
  double targetX;
  bool facingLeft;
  bool isWalking = false;
  double modeTimer;
  bool isDragging = false;
  double dragYOffset = 0;
  double pokeTimer = 0;
  String? carriedByActorId;
}

typedef CampusLoungeChanged = void Function({
  required List<String>? residentIds,
  String? sceneId,
  String? activityOverride,
  String? expressionOverride,
  String? fxOverride,
});

/// Compact home preview card with a simple header, live animated stage preview,
/// and right arrow opening [CampusLoungeStudioPage].
class CampusLoungeCard extends StatelessWidget {
  const CampusLoungeCard({
    super.key,
    required this.run,
    required this.appearance,
    this.savedResidentIds,
    this.savedSceneId,
    this.savedActivityOverride,
    this.savedExpressionOverride,
    this.savedFxOverride,
    this.onLoungeChanged,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final List<String>? savedResidentIds;
  final String? savedSceneId;
  final String? savedActivityOverride;
  final String? savedExpressionOverride;
  final String? savedFxOverride;
  final CampusLoungeChanged? onLoungeChanged;

  void _openStudio(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CampusLoungeStudioPage(
          run: run,
          appearance: appearance,
          initialResidentIds: savedResidentIds,
          initialSceneId: savedSceneId,
          initialActivityOverride: savedActivityOverride,
          initialExpressionOverride: savedExpressionOverride,
          initialFxOverride: savedFxOverride,
          onChanged: ({
            required List<String>? residentIds,
            String? sceneId,
            String? activityOverride,
            String? expressionOverride,
            String? fxOverride,
          }) {
            onLoungeChanged?.call(
              residentIds: residentIds,
              sceneId: sceneId,
              activityOverride: activityOverride,
              expressionOverride: expressionOverride,
              fxOverride: fxOverride,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setting = resolveCampusLoungeScenePlan(
      sceneId: savedSceneId,
      activityOverride: savedActivityOverride,
      hasPartner: false,
    ).backdrop.setting;

    return Container(
      key: const ValueKey('campus-lounge-card'),
      decoration: BoxDecoration(
        color: panelInk,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderSubtle, width: 1.0),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: const ValueKey('campus-lounge-open-studio'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => _openStudio(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: seafoam,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      loungeSettingLabel(setting, isZh: context.isChinese),
                      style: const TextStyle(
                        color: gameInk,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: softInk,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          CampusLoungeStagePreview(
            run: run,
            appearance: appearance,
            residentIds: savedResidentIds,
            sceneId: savedSceneId,
            activityOverride: savedActivityOverride,
            expressionOverride: savedExpressionOverride,
            fxOverride: savedFxOverride,
            height: 166.0,
            onBackdropTap: () => _openStudio(context),
          ),
        ],
      ),
    );
  }
}

class CampusLoungeStagePreview extends StatefulWidget {
  const CampusLoungeStagePreview({
    super.key,
    required this.run,
    required this.appearance,
    this.residentIds,
    this.sceneId,
    this.activityOverride,
    this.expressionOverride,
    this.fxOverride,
    this.selectedActorId,
    this.onActorSelected,
    this.height = 166.0,
    this.onBackdropTap,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final List<String>? residentIds;
  final String? sceneId;
  final String? activityOverride;
  final String? expressionOverride;
  final String? fxOverride;
  final String? selectedActorId;
  final ValueChanged<String>? onActorSelected;
  final double height;
  final VoidCallback? onBackdropTap;

  @override
  State<CampusLoungeStagePreview> createState() =>
      _CampusLoungeStagePreviewState();
}

class _CampusLoungeStagePreviewState extends State<CampusLoungeStagePreview>
    with SingleTickerProviderStateMixin {
  static const double _actorSpriteSize = 64.0;
  static const int _maxPartners = 3;

  late final Ticker _ticker;
  final ValueNotifier<int> _frameTick = ValueNotifier<int>(0);
  Duration _lastElapsed = Duration.zero;
  double _elapsedSeconds = 0;
  final math.Random _rng = math.Random(306);

  List<CampusPerson> _roster = const [];
  final List<String> _stationedIds = [];
  final List<_LoungeActorState> _actors = [];
  _LoungeCatState? _cat;

  final Map<String, double> _encounterCooldowns = {};
  ({String aId, String bId, double age, bool isWarm})? _activeEncounter;

  _LoungeActorState? get _primaryPartner =>
      _actors.where((a) => !a.isPlayer).firstOrNull;

  bool get _usesAmbientActors =>
      campusLoungeHasAmbientActors(widget.activityOverride);

  static CampusSpriteExpression? _spriteExpressionFromName(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final exp in CampusSpriteExpression.values) {
      if (exp.name == raw) return exp;
    }
    return null;
  }

  CampusSpriteExpression? _overrideSpriteExpressionFor(String actorId) =>
      _spriteExpressionFromName(
        resolveCampusLoungeActorValue(widget.expressionOverride, actorId),
      );

  static bool _stringListsEqual(List<String>? a, List<String>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _applyResidentSelection();
    _syncRosterAndActors(resetDefaultSelection: widget.residentIds == null);
    _cat = _spawnRandomCat();
  }

  _LoungeCatState _spawnRandomCat() {
    const coats = CampusAmbientCatCoat.values;
    final coat = coats[_rng.nextInt(coats.length)];
    final x = 0.16 + _rng.nextDouble() * 0.68;
    final facingLeft = _rng.nextBool();
    return _LoungeCatState(
      coat: coat,
      x: x,
      targetX: x,
      facingLeft: facingLeft,
      modeTimer: 2.2 + _rng.nextDouble() * 2.5,
    );
  }

  void _applyResidentSelection() {
    _stationedIds.clear();
    final ids = widget.residentIds;
    if (ids != null && ids.isNotEmpty) {
      _stationedIds.addAll(ids.take(_maxPartners));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(CampusLoungeStagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    final residentsChanged =
        !_stringListsEqual(oldWidget.residentIds, widget.residentIds);
    final runSwitched = oldWidget.run != widget.run;
    if (residentsChanged || runSwitched) {
      _applyResidentSelection();
    }
    _syncRosterAndActors(
      resetDefaultSelection:
          widget.residentIds == null && (runSwitched || residentsChanged),
    );
    if (runSwitched) {
      _cat = _spawnRandomCat();
    }
    if (residentsChanged ||
        runSwitched ||
        !campusLoungeHasAmbientActors(oldWidget.activityOverride)) {
      _activeEncounter = null;
      _encounterCooldowns.clear();
      for (final actor in _actors) {
        if (actor.mode == _LoungeActorMode.greeting) {
          actor
            ..mode = _LoungeActorMode.resting
            ..greetingExpression = null
            ..modeTimer = 0;
        }
      }
    }
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frameTick.dispose();
    super.dispose();
  }

  void _syncTicker() {
    final active = TickerMode.of(context) && _usesAmbientActors;
    if (active && !_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else if (!active && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _syncRosterAndActors({required bool resetDefaultSelection}) {
    _roster = buildCampusLoungeRoster(widget.run);
    final validIds = {for (final p in _roster) p.id};
    _stationedIds.removeWhere((id) => !validIds.contains(id));

    if (resetDefaultSelection &&
        widget.residentIds == null &&
        _stationedIds.isEmpty &&
        _roster.isNotEmpty) {
      _stationedIds.add(_roster.first.id);
    }
    if (_stationedIds.length > _maxPartners) {
      _stationedIds.removeRange(_maxPartners, _stationedIds.length);
    }
    _rebuildActors();
  }

  void _rebuildActors() {
    final existingById = {for (final actor in _actors) actor.id: actor};
    final rosterById = {for (final person in _roster) person.id: person};

    final nextActors = <_LoungeActorState>[];

    final existingPlayer = existingById['player'];
    nextActors.add(
      existingPlayer ??
          _LoungeActorState(
            id: 'player',
            isPlayer: true,
            x: 0.34,
            depth: 0.56,
            targetX: 0.56,
            facingRight: true,
            phaseOffset: 0.0,
            speed: 0.085,
          ),
    );

    const partnerSeeds = [
      (x: 0.72, depth: 0.34, targetX: 0.42, facingRight: false, phase: 0.9, speed: 0.068),
      (x: 0.20, depth: 0.72, targetX: 0.48, facingRight: true, phase: 1.8, speed: 0.074),
      (x: 0.82, depth: 0.18, targetX: 0.60, facingRight: false, phase: 2.7, speed: 0.063),
    ];

    for (var i = 0; i < _stationedIds.length && i < _maxPartners; i++) {
      final id = _stationedIds[i];
      final person = rosterById[id];
      if (person == null) continue;
      final style = campusPersonStyle(widget.run, person.styleKey);
      final existing = existingById[id];
      if (existing != null) {
        existing
          ..person = person
          ..npcStyle = style;
        nextActors.add(existing);
      } else {
        final seed = partnerSeeds[i];
        nextActors.add(
          _LoungeActorState(
            id: id,
            isPlayer: false,
            person: person,
            npcStyle: style,
            x: seed.x,
            depth: seed.depth,
            targetX: seed.targetX,
            facingRight: seed.facingRight,
            phaseOffset: seed.phase,
            speed: seed.speed,
          ),
        );
      }
    }

    nextActors.sort((a, b) => a.depth.compareTo(b.depth));
    _actors
      ..clear()
      ..addAll(nextActors);
    if (_cat?.carriedByActorId != null &&
        !_actors.any((a) => a.id == _cat!.carriedByActorId)) {
      _cat!.carriedByActorId = null;
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }
    final rawDt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final dt = rawDt.clamp(0.0, 0.06);
    if (dt <= 0) return;

    _elapsedSeconds += dt;

    for (final actor in _actors) {
      if (actor.pokeTimer > 0) {
        actor.pokeTimer = math.max(0.0, actor.pokeTimer - dt);
      }
      if (actor.isDragging) continue;

      switch (actor.mode) {
        case _LoungeActorMode.walking:
          final dx = actor.targetX - actor.x;
          final step = actor.speed * dt;
          if (dx.abs() <= step) {
            actor.x = actor.targetX;
            actor.stride = 0;
            actor.mode = _LoungeActorMode.resting;
            actor.modeTimer = 2.4 + _rng.nextDouble() * 2.2;
          } else {
            actor.facingRight = dx > 0;
            actor.x += dx.sign * step;
            actor.walkPhase += dt * 7.2;
            actor.stride = math.sin(actor.walkPhase) * 0.56;
          }
        case _LoungeActorMode.resting:
          actor.stride *= 0.82;
          actor.modeTimer -= dt;
          if (actor.modeTimer <= 0) {
            actor.targetX =
                _staggeredWaypoint(actor.x, _actors, selfId: actor.id);
            actor.facingRight = actor.targetX >= actor.x;
            actor.mode = _LoungeActorMode.walking;
          }
        case _LoungeActorMode.greeting:
          actor.stride *= 0.78;
          actor.modeTimer -= dt;
          if (actor.modeTimer <= 0) {
            actor.greetingExpression = null;
            actor.mode = _LoungeActorMode.resting;
            actor.modeTimer = 1.4 + _rng.nextDouble() * 1.6;
          }
      }
    }

    _updateCat(dt);
    _updateEncounter(dt);
    _frameTick.value++;
  }

  _LoungeActorState? _actorById(String? id) {
    if (id == null) return null;
    for (final actor in _actors) {
      if (actor.id == id) return actor;
    }
    return null;
  }

  _LoungeActorState? _catchTargetForCat(_LoungeCatState cat) {
    if (!cat.isDragging || cat.dragYOffset < 8.0) return null;
    _LoungeActorState? closest;
    var bestDist = 0.11;
    for (final actor in _actors) {
      final dist = (actor.x - cat.x).abs();
      if (dist < bestDist) {
        bestDist = dist;
        closest = actor;
      }
    }
    return closest;
  }

  void _releaseCatToFloor(_LoungeCatState cat) {
    cat.carriedByActorId = null;
    cat.isDragging = false;
    cat.dragYOffset = 0;
    cat.pokeTimer = CampusSceneCueTiming.duration;
    cat.modeTimer = 2.0 + _rng.nextDouble() * 2.0;
  }

  void _finishCatDrag(_LoungeCatState cat) {
    final target = _catchTargetForCat(cat);
    if (target != null) {
      cat.carriedByActorId = target.id;
      cat.x = target.x;
      cat.facingLeft = !target.facingRight;
      cat.isDragging = false;
      cat.isWalking = false;
      cat.dragYOffset = 0;
      cat.pokeTimer = CampusSceneCueTiming.duration;
      target.pokeTimer = CampusSceneCueTiming.duration;
      target.isComboPoke = true;
    } else {
      _releaseCatToFloor(cat);
    }
    _frameTick.value++;
  }

  void _updateCat(double dt) {
    final cat = _cat;
    if (cat == null) return;
    if (cat.pokeTimer > 0) {
      cat.pokeTimer = math.max(0.0, cat.pokeTimer - dt);
    }
    if (cat.carriedByActorId != null) {
      final carrier = _actorById(cat.carriedByActorId);
      if (carrier == null) {
        _releaseCatToFloor(cat);
      } else {
        cat.x = carrier.x;
        cat.facingLeft = !carrier.facingRight;
        cat.isWalking = false;
      }
      return;
    }
    if (cat.isDragging) return;

    if (cat.isWalking) {
      final dx = cat.targetX - cat.x;
      final step = 0.042 * dt;
      if (dx.abs() <= step) {
        cat.x = cat.targetX;
        cat.isWalking = false;
        cat.modeTimer = 2.8 + _rng.nextDouble() * 3.0;
      } else {
        cat.facingLeft = dx < 0;
        cat.x += dx.sign * step;
      }
    } else {
      cat.modeTimer -= dt;
      if (cat.modeTimer <= 0) {
        final nextX = 0.14 + _rng.nextDouble() * 0.72;
        if ((nextX - cat.x).abs() > 0.10) {
          cat.targetX = nextX;
          cat.facingLeft = nextX < cat.x;
          cat.isWalking = true;
        } else {
          cat.modeTimer = 2.0 + _rng.nextDouble() * 2.0;
        }
      }
    }
  }

  void _updateEncounter(double dt) {
    if (_encounterCooldowns.isNotEmpty) {
      final keys = _encounterCooldowns.keys.toList();
      for (final key in keys) {
        final remaining = _encounterCooldowns[key]! - dt;
        if (remaining <= 0) {
          _encounterCooldowns.remove(key);
        } else {
          _encounterCooldowns[key] = remaining;
        }
      }
    }

    final current = _activeEncounter;
    if (current != null) {
      final nextAge = current.age + dt;
      if (nextAge < CampusSceneCueTiming.duration) {
        _activeEncounter = (
          aId: current.aId,
          bId: current.bId,
          age: nextAge,
          isWarm: current.isWarm,
        );
      } else {
        _activeEncounter = null;
      }
      return;
    }

    if (_actors.length < 2) return;

    for (var i = 0; i < _actors.length; i++) {
      final a = _actors[i];
      if (a.isDragging ||
          a.pokeTimer > 0 ||
          a.mode == _LoungeActorMode.greeting) {
        continue;
      }
      for (var j = i + 1; j < _actors.length; j++) {
        final b = _actors[j];
        if (b.isDragging ||
            b.pokeTimer > 0 ||
            b.mode == _LoungeActorMode.greeting) {
          continue;
        }
        if ((a.x - b.x).abs() >= 0.13) continue;

        final pairKey = a.id.compareTo(b.id) <= 0
            ? '${a.id}|${b.id}'
            : '${b.id}|${a.id}';
        if (_encounterCooldowns.containsKey(pairKey)) continue;

        _encounterCooldowns[pairKey] = 10.0;
        final person =
            a.isPlayer ? b.person : (b.isPlayer ? a.person : (a.person ?? b.person));
        final isWarm = person?.isDating == true || person?.isCrush == true;
        final isMentor =
            person?.isProfessor == true || person?.isResearchMentor == true;
        final exp = isWarm
            ? CampusSpriteExpression.squeeze
            : isMentor
                ? CampusSpriteExpression.talk
                : CampusSpriteExpression.grin;

        a
          ..mode = _LoungeActorMode.greeting
          ..modeTimer = CampusSceneCueTiming.duration
          ..greetingExpression = exp
          ..stride = 0
          ..facingRight = b.x >= a.x;
        b
          ..mode = _LoungeActorMode.greeting
          ..modeTimer = CampusSceneCueTiming.duration
          ..greetingExpression = exp
          ..stride = 0
          ..facingRight = a.x > b.x;
        _activeEncounter = (
          aId: a.id,
          bId: b.id,
          age: 0.0,
          isWarm: isWarm,
        );
        return;
      }
    }
  }

  double _staggeredWaypoint(
    double currentX,
    List<_LoungeActorState> existingActors, {
    String? selfId,
  }) {
    const waypoints = [0.12, 0.22, 0.33, 0.44, 0.55, 0.66, 0.77, 0.87];
    final candidates =
        waypoints.where((w) => (w - currentX).abs() > 0.13).toList();
    if (candidates.isEmpty) return 0.50;
    candidates.sort((a, b) {
      double minDist(double w) {
        var best = 1.0;
        for (final other in existingActors) {
          if (other.id == selfId) continue;
          final d = math.min((other.x - w).abs(), (other.targetX - w).abs());
          if (d < best) best = d;
        }
        return best;
      }

      return minDist(b).compareTo(minDist(a));
    });
    final topCount = math.min(3, candidates.length);
    return candidates[_rng.nextInt(topCount)];
  }

  bool _isBlinking(_LoungeActorState actor) {
    final t = (_elapsedSeconds + actor.phaseOffset) % 3.8;
    return t >= 2.15 && t < 2.28;
  }

  CampusSpriteExpression _expressionFor(_LoungeActorState actor) {
    final manual = _overrideSpriteExpressionFor(actor.id);
    if (manual != null) return manual;
    if (actor.pokeTimer > 0) {
      return actor.isComboPoke
          ? CampusSpriteExpression.bright
          : CampusSpriteExpression.surprise;
    }
    if (_cat?.carriedByActorId == actor.id) {
      return CampusSpriteExpression.smile;
    }
    return switch (actor.mode) {
      _LoungeActorMode.greeting =>
        actor.greetingExpression ?? CampusSpriteExpression.grin,
      _LoungeActorMode.walking => CampusSpriteExpression.smile,
      _LoungeActorMode.resting => CampusSpriteExpression.calm,
    };
  }

  double _handMotionFor(_LoungeActorState actor) {
    if (_cat?.carriedByActorId == actor.id) {
      return 0.5 + 0.18 * math.sin(_elapsedSeconds * 3.0 + actor.phaseOffset);
    }
    return (actor.mode == _LoungeActorMode.greeting ||
            actor.pokeTimer > 0 ||
            actor.isDragging)
        ? 0.5 + 0.5 * math.sin(_elapsedSeconds * 11.5 + actor.phaseOffset)
        : 0;
  }

  double _headTiltFor(_LoungeActorState actor, List<double> hotspots) {
    if (actor.isDragging) return 0.08;
    if (_cat?.carriedByActorId == actor.id) {
      return 0.06 + 0.03 * math.sin(_elapsedSeconds * 2.4 + actor.phaseOffset);
    }
    if (actor.mode == _LoungeActorMode.greeting) {
      return math.sin(_elapsedSeconds * 6.0 + actor.phaseOffset) * 0.06;
    }
    if (actor.mode == _LoungeActorMode.resting) {
      for (final h in hotspots) {
        if ((actor.x - h).abs() < 0.08) {
          return math.sin(_elapsedSeconds * 2.2 + actor.phaseOffset) * 0.04;
        }
      }
    }
    return 0;
  }

  double _pokeJumpFor(_LoungeActorState actor) {
    if (actor.pokeTimer <= 0) return 0;
    final age = CampusSceneCueTiming.duration - actor.pokeTimer;
    if (age < 0 || age >= 0.45) return 0;
    return math.sin(age / 0.45 * math.pi) * (actor.isComboPoke ? 10.0 : 6.0);
  }

  void _handleActorPoke(_LoungeActorState actor) {
    widget.onActorSelected?.call(actor.id);
    if (_elapsedSeconds - actor.lastPokeElapsed <= 1.6) {
      actor.pokeCount++;
    } else {
      actor.pokeCount = 1;
    }
    actor.lastPokeElapsed = _elapsedSeconds;
    actor.isComboPoke = actor.pokeCount >= 3;
    actor.pokeTimer = CampusSceneCueTiming.duration;
    actor.mode = _LoungeActorMode.resting;
    actor.modeTimer = math.max(actor.modeTimer, 1.4);
    actor.stride = 0;
    _frameTick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final partner = _primaryPartner;
    final plan = resolveCampusLoungeScenePlan(
      sceneId: widget.sceneId,
      activityOverride: widget.activityOverride,
      hasPartner: partner != null,
    );

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Container(
          key: const ValueKey('campus-lounge-stage'),
          height: widget.height,
          decoration: BoxDecoration(
            border: Border.all(color: borderSubtle, width: 0.8),
            borderRadius: BorderRadius.circular(11),
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onBackdropTap,
            child: _usesAmbientActors
                ? _buildAmbientStage(plan.backdrop)
                : _buildCampusSceneStage(plan, partner),
          ),
        ),
      ),
    );
  }

  Widget _buildCampusSceneStage(
    CampusLoungeScenePlan plan,
    _LoungeActorState? partner,
  ) {
    final expOverride = _overrideSpriteExpressionFor('player');
    final playerFx = findCampusLoungeFx(
      resolveCampusLoungeActorValue(widget.fxOverride, 'player'),
    );
    final partnerFx = partner != null
        ? findCampusLoungeFx(
            resolveCampusLoungeActorValue(widget.fxOverride, partner.id),
          )
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final fxTop =
            (height * 0.22).clamp(8.0, math.max(8.0, height - 44.0)).toDouble();

        return Stack(
          fit: StackFit.expand,
          children: [
            CampusLoungeSceneViewport(
              plan: plan,
              run: widget.run,
              appearance: widget.appearance,
              npc: partner?.npcStyle,
              playerFace: expOverride,
              partnerFace:
                  partner == null ? null : _overrideSpriteExpressionFor(partner.id),
            ),
            if (playerFx != null)
              Positioned(
                left: (partner != null ? width * 0.38 : width * 0.54)
                    .clamp(4.0, math.max(4.0, width - 46.0)),
                top: fxTop,
                width: 42,
                height: 36,
                child: IgnorePointer(
                  child: CampusLoungeFxOverlay(
                    fxOption: playerFx,
                    size: 42,
                  ),
                ),
              ),
            if (partner != null && partnerFx != null)
              Positioned(
                left: (width * 0.62).clamp(4.0, math.max(4.0, width - 46.0)),
                top: fxTop,
                width: 42,
                height: 36,
                child: IgnorePointer(
                  child: CampusLoungeFxOverlay(
                    fxOption: partnerFx,
                    size: 42,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAmbientStage(CampusSceneSpec spec) {
    final hotspots = campusLoungeSettingHotspots(spec.setting);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CampusSceneBackdrop(spec: spec)),
            ValueListenableBuilder<int>(
              valueListenable: _frameTick,
              builder: (context, _, __) {
                final enc = _activeEncounter;
                _LoungeActorState? encA;
                _LoungeActorState? encB;
                if (enc != null) {
                  for (final actor in _actors) {
                    if (actor.id == enc.aId) encA = actor;
                    if (actor.id == enc.bId) encB = actor;
                  }
                }
                final cat = _cat;

                return Stack(
                  children: [
                    for (final actor in _actors) ...[
                      _buildActorWidget(actor, width, hotspots),
                      if (findCampusLoungeFx(
                        resolveCampusLoungeActorValue(
                          widget.fxOverride,
                          actor.id,
                        ),
                      )
                          case final actorFx?)
                        Positioned(
                          left: (actor.x * width + 10)
                              .clamp(4.0, math.max(4.0, width - 46.0)),
                          bottom: (10.0 +
                                  (1.0 - actor.depth) * 24.0 +
                                  (actor.isDragging ? 6.0 : 0.0)) +
                              _actorSpriteSize -
                              10,
                          width: 42,
                          height: 36,
                          child: IgnorePointer(
                            child: CampusLoungeFxOverlay(
                              fxOption: actorFx,
                              size: 42,
                            ),
                          ),
                        ),
                    ],
                    if (cat != null) _buildCatWidget(cat, width),
                    if (enc != null && encA != null && encB != null)
                      Positioned(
                        key: const ValueKey('campus-lounge-encounter'),
                        left: (encA.x + encB.x) * width / 2 - 16,
                        bottom: _actorSpriteSize + 16,
                        child: IgnorePointer(
                          child: CustomPaint(
                            size: const Size(32, 24),
                            painter: _LoungeCuePainter(
                              age: enc.age,
                              isWarm: enc.isWarm,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildActorWidget(
    _LoungeActorState actor,
    double stageWidth,
    List<double> hotspots,
  ) {
    final centerX = actor.x * stageWidth;
    final bottomOffset =
        10.0 + (1.0 - actor.depth) * 24.0 + (actor.isDragging ? 6.0 : 0.0);
    final isSelected = widget.selectedActorId == actor.id;
    final cat = _cat;
    final holdingCat = cat != null && cat.carriedByActorId == actor.id;
    final canCatchCat =
        cat != null && cat.isDragging && _catchTargetForCat(cat)?.id == actor.id;
    final handPose = holdingCat
        ? CampusHandPose.hold
        : (actor.mode == _LoungeActorMode.greeting ||
                actor.pokeTimer > 0 ||
                actor.isDragging)
            ? CampusHandPose.raise
            : null;
    final jump = _pokeJumpFor(actor);
    final headTilt = _headTiltFor(actor, hotspots);
    final Widget sprite = actor.isPlayer
        ? CampusPlayerSpritePreview(
            appearance: widget.appearance,
            size: _actorSpriteSize,
            facingLeft: !actor.facingRight,
            expression: _expressionFor(actor),
            stride: actor.stride,
            jump: jump,
            headTilt: headTilt,
            isBlinking: _isBlinking(actor),
            frontHand: handPose,
            handMotion: _handMotionFor(actor),
            showBag: false,
            paintGroundShadow: false,
          )
        : CampusContactAvatar(
            actor.person?.isProfessor == true
                ? CampusBond.mentor
                : (actor.person?.isDating == true ||
                        actor.person?.isCrush == true)
                    ? CampusBond.romance
                    : CampusBond.friendship,
            size: _actorSpriteSize,
            npc: actor.npcStyle,
            facingLeft: !actor.facingRight,
            expression: _expressionFor(actor),
            stride: actor.stride,
            jump: jump,
            headTilt: headTilt,
            isBlinking: _isBlinking(actor),
            frontHand: handPose,
            handMotion: _handMotionFor(actor),
            showBag: false,
            paintGroundShadow: false,
          );

    return Positioned(
      key: ValueKey('campus-lounge-actor-${actor.id}'),
      left: centerX - _actorSpriteSize / 2,
      bottom: bottomOffset,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _handleActorPoke(actor),
        onHorizontalDragStart: (_) {
          actor.isDragging = true;
          actor.stride = 0;
          widget.onActorSelected?.call(actor.id);
          _frameTick.value++;
        },
        onHorizontalDragUpdate: (details) {
          if (stageWidth <= 0) return;
          actor.x = (actor.x + details.delta.dx / stageWidth).clamp(0.10, 0.88);
          if (details.delta.dx.abs() > 0.2) {
            actor.facingRight = details.delta.dx > 0;
          }
          _frameTick.value++;
        },
        onHorizontalDragEnd: (_) {
          actor.isDragging = false;
          actor.mode = _LoungeActorMode.resting;
          actor.modeTimer = 1.6 + _rng.nextDouble() * 1.4;
          _frameTick.value++;
        },
        onHorizontalDragCancel: () {
          actor.isDragging = false;
          actor.mode = _LoungeActorMode.resting;
          actor.modeTimer = 1.6 + _rng.nextDouble() * 1.4;
          _frameTick.value++;
        },
        child: SizedBox(
          width: _actorSpriteSize,
          height: _actorSpriteSize + 24,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 5,
                child: Container(
                  width: 30,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0x2878634B),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              if (isSelected || canCatchCat)
                Positioned(
                  bottom: 3.5,
                  child: Container(
                    width: 34,
                    height: 9,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: canCatchCat ? energyAccent : seafoam,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              Positioned(bottom: 2, child: sprite),
              if (actor.pokeTimer > 0)
                Positioned(
                  top: 0,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(36, 24),
                      painter: _LoungeCuePainter(
                        age: CampusSceneCueTiming.duration - actor.pokeTimer,
                        isWarm: actor.isComboPoke,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatWidget(_LoungeCatState cat, double stageWidth) {
    final carrier = _actorById(cat.carriedByActorId);
    final carried = carrier != null;
    final rawCenterX = carried
        ? carrier.x * stageWidth + (carrier.facingRight ? 8.0 : -8.0)
        : cat.x * stageWidth;
    final centerX = rawCenterX.clamp(
      math.min(22.0, stageWidth / 2),
      math.max(22.0, stageWidth - 22),
    );
    final bottomOffset = carried
        ? 10.0 +
            (1.0 - carrier.depth) * 24.0 +
            (carrier.isDragging ? 6.0 : 0.0) +
            18.0 +
            _pokeJumpFor(carrier)
        : 10.0 + cat.dragYOffset;
    final tailBeat = math.sin(_elapsedSeconds * (carried ? 3.4 : 3.0));
    final isBlinking = (_elapsedSeconds % 4.6) > 4.45;
    final headTilt =
        cat.pokeTimer > 0 ? 0.14 : (cat.isDragging ? -0.10 : 0.0);

    return Positioned(
      key: const ValueKey('campus-lounge-cat'),
      left: centerX - 22,
      bottom: bottomOffset,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          cat.pokeTimer = CampusSceneCueTiming.duration;
          if (carrier != null) {
            carrier.pokeTimer = CampusSceneCueTiming.duration;
            carrier.isComboPoke = true;
          }
          _frameTick.value++;
        },
        onPanStart: (_) {
          if (carrier != null) {
            cat.x = carrier.x;
            cat.dragYOffset =
                (1.0 - carrier.depth) * 24.0 + 18.0;
            cat.carriedByActorId = null;
          }
          cat.isDragging = true;
          cat.isWalking = false;
          _frameTick.value++;
        },
        onPanUpdate: (details) {
          if (stageWidth <= 0) return;
          cat.x = (cat.x + details.delta.dx / stageWidth).clamp(0.10, 0.88);
          cat.dragYOffset =
              (cat.dragYOffset - details.delta.dy).clamp(0.0, 56.0);
          if (details.delta.dx.abs() > 0.2) {
            cat.facingLeft = details.delta.dx < 0;
          }
          _frameTick.value++;
        },
        onPanEnd: (_) => _finishCatDrag(cat),
        onPanCancel: () => _finishCatDrag(cat),
        child: SizedBox(
          width: 44,
          height: 46,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 0,
                child: CampusAmbientCatSprite(
                  coat: cat.coat,
                  size: carried ? 30 : 38,
                  facingLeft: carried ? !carrier.facingRight : cat.facingLeft,
                  tailBeat: tailBeat,
                  headTilt: headTilt,
                  isBlinking: isBlinking,
                  paintGroundShadow: !cat.isDragging && !carried,
                ),
              ),
              if (cat.pokeTimer > 0)
                Positioned(
                  top: 0,
                  child: IgnorePointer(
                    child: CustomPaint(
                      size: const Size(32, 22),
                      painter: _LoungeCuePainter(
                        age: CampusSceneCueTiming.duration - cat.pokeTimer,
                        isWarm: true,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoungeCuePainter extends CustomPainter {
  const _LoungeCuePainter({required this.age, this.isWarm = false});

  final double age;
  final bool isWarm;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final opacity = CampusSceneCueTiming.opacity(age);
    if (opacity <= 0) return;
    final rise = campusSceneCueRise(age);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1.28);
    drawCampusSceneSmileCue(
      canvas,
      Offset(0, -rise),
      towardActor: 1,
      opacity: opacity,
    );
    if (isWarm) {
      final tint = CampusScenePalette.warmStar.withValues(alpha: opacity * 0.85);
      paintCampusSceneGlint(canvas, Offset(-8, -rise - 3), 2.8, tint);
      paintCampusSceneGlint(canvas, Offset(8, -rise - 4), 2.4, tint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LoungeCuePainter old) =>
      old.age != age || old.isWarm != isWarm;
}

class CampusLoungeFxOverlay extends StatefulWidget {
  const CampusLoungeFxOverlay({
    super.key,
    required this.fxOption,
    this.size = 44,
  });

  final CampusLoungeFxOption fxOption;
  final double size;

  @override
  State<CampusLoungeFxOverlay> createState() => _CampusLoungeFxOverlayState();
}

class _CampusLoungeFxOverlayState extends State<CampusLoungeFxOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(CampusLoungeFxOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fxOption.chibiFx != widget.fxOption.chibiFx) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final active = widget.fxOption.chibiFx != CampusChibiFx.none;
    if (active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fxOption.chibiFx == CampusChibiFx.none) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: widget.size,
      height: widget.size * 36 / 42,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ChibiFxPainter(
              fx: widget.fxOption.chibiFx,
              t: _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _ChibiFxPainter extends CustomPainter {
  const _ChibiFxPainter({
    required this.fx,
    required this.t,
  });

  final CampusChibiFx fx;
  final double t;

  static double _envelope(double u) {
    if (u < 0.14) return Curves.easeOut.transform(u / 0.14);
    if (u < 0.68) return 1.0;
    return 1.0 - Curves.easeInOut.transform((u - 0.68) / 0.32);
  }

  static void _stroke(Canvas canvas, Path path, Color color, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static void _line(
    Canvas canvas,
    double x1,
    double y1,
    double x2,
    double y2,
    Color color,
    double width,
  ) {
    canvas.drawLine(
      Offset(x1, y1),
      Offset(x2, y2),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSpeechBubble(Canvas canvas, String mark, double u) {
    final alpha = _envelope(u);
    if (alpha <= 0.01) return;
    final pop = u < 0.16
        ? 0.84 + 0.16 * Curves.easeOutBack.transform((u / 0.16).clamp(0.0, 1.0))
        : 1.0;
    final bob = -1.8 * math.sin(u * math.pi);
    final border =
        CampusScenePalette.bubbleOutline.withValues(alpha: alpha * 0.92);
    final ink = const Color(0xff485863).withValues(alpha: alpha);

    canvas.save();
    canvas.translate(21, 18 + bob);
    canvas.scale(pop * 1.15);

    canvas.save();
    canvas.scale(-1, 1);
    const round = Rect.fromLTWH(-10, -10, 20, 20);
    final shape = Path()
      ..arcTo(round, 1.25, 2 * math.pi - 0.55, true)
      ..quadraticBezierTo(8, 9.5, 8.5, 12)
      ..quadraticBezierTo(
          5.7, 11.5, 10 * math.cos(1.25), 10 * math.sin(1.25))
      ..close();
    canvas.drawPath(shape, Paint()..color = Colors.white.withValues(alpha: alpha));
    _stroke(canvas, shape, border, 0.72);
    canvas.restore();

    switch (mark) {
      case '!':
        _line(canvas, 0, -4.9, 0, 1.5, ink, 1.55);
        canvas.drawCircle(const Offset(0, 4.0), 0.95, Paint()..color = ink);
      case '?':
        _stroke(
          canvas,
          Path()
            ..moveTo(-2.7, -2.1)
            ..cubicTo(-2.8, -6.0, 3.7, -6.0, 2.5, -2.0)
            ..quadraticBezierTo(1.8, -0.5, 0, 0.3)
            ..lineTo(0, 1.65),
          ink,
          1.4,
        );
        canvas.drawCircle(const Offset(0, 4.0), 0.95, Paint()..color = ink);
      case '…':
        for (var i = 0; i < 3; i++) {
          final dx = -3.8 + i * 3.8;
          final bounce = -0.9 *
              math.max(0.0, math.sin((u * 2.5 - i * 0.22) * math.pi));
          canvas.drawCircle(
            Offset(dx, 0.65 + bounce),
            1.1,
            Paint()..color = ink,
          );
        }
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (fx == CampusChibiFx.none) return;
    final scale = math.min(size.width / 42.0, size.height / 36.0);
    canvas.save();
    canvas.translate(
      (size.width - 42.0 * scale) / 2,
      (size.height - 36.0 * scale) / 2,
    );
    canvas.scale(scale);

    switch (fx) {
      case CampusChibiFx.none:
        break;
      case CampusChibiFx.smile:
        final alpha = _envelope(t);
        if (alpha > 0.01) {
          final rise = t * 6.0;
          canvas.save();
          canvas.translate(18, 22 - rise);
          canvas.scale(1.38);
          drawCampusSceneSmileCue(
            canvas,
            Offset.zero,
            towardActor: -1,
            opacity: alpha,
          );
          canvas.restore();
        }
        final u2 = (t + 0.42) % 1.0;
        final a2 = _envelope(u2);
        if (a2 > 0.01) {
          paintCampusSceneGlint(
            canvas,
            Offset(30, 16 - u2 * 5.0),
            3.2,
            CampusScenePalette.warmStar.withValues(alpha: a2 * 0.85),
          );
        }
      case CampusChibiFx.exclaim:
        _drawSpeechBubble(canvas, '!', t);
      case CampusChibiFx.question:
        _drawSpeechBubble(canvas, '?', t);
      case CampusChibiFx.ellipsis:
        _drawSpeechBubble(canvas, '…', t);
      case CampusChibiFx.music:
        for (var i = 0; i < 2; i++) {
          final q = (t + i * 0.48) % 1.0;
          final alpha = _envelope(q);
          if (alpha <= 0.01) continue;
          final x = 12.0 + i * 13.0 + 4.5 * q;
          final y = 27.0 - 15.0 * q;
          final ink = CampusScenePalette.accent(
            i.isEven ? const Color(0xffc9811c) : const Color(0xff357fac),
          ).withValues(alpha: alpha * 0.94);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 6.0, height: 4.3),
            Paint()..color = ink,
          );
          _line(canvas, x + 2.4, y, x + 2.4, y - 10.5, ink, 1.45);
          _stroke(
            canvas,
            Path()
              ..moveTo(x + 2.4, y - 10.5)
              ..quadraticBezierTo(x + 7.2, y - 10.2, x + 8.4, y - 5.8),
            ink,
            1.45,
          );
        }
      case CampusChibiFx.sleep:
        for (var i = 0; i < 2; i++) {
          final q = (t + i * 0.48) % 1.0;
          final alpha = _envelope(q);
          if (alpha <= 0.01) continue;
          final zx = 11.0 + q * 16.0;
          final zy = 27.0 - q * 17.0;
          final s = 2.6 + q * 2.1;
          final ink = CampusScenePalette.accent(const Color(0xff7d95a6))
              .withValues(alpha: alpha * 0.88);
          _stroke(
            canvas,
            Path()
              ..moveTo(zx - s, zy - s * 0.9)
              ..lineTo(zx + s, zy - s * 0.9)
              ..lineTo(zx - s, zy + s * 0.9)
              ..lineTo(zx + s, zy + s * 0.9),
            ink,
            1.45,
          );
        }
      case CampusChibiFx.glint:
        final q1 = t;
        final a1 = _envelope(q1);
        if (a1 > 0.01) {
          final amber = CampusScenePalette.accent(const Color(0xffc18b39))
              .withValues(alpha: a1 * 0.92);
          paintCampusSceneGlint(
            canvas,
            Offset(15 + 5 * q1, 21 - 8 * q1),
            5.4 + 1.1 * math.sin(q1 * math.pi),
            amber,
          );
        }
        final q2 = (t + 0.36) % 1.0;
        final a2 = _envelope(q2);
        if (a2 > 0.01) {
          final teal = CampusScenePalette.accent(const Color(0xff679ba3))
              .withValues(alpha: a2 * 0.88);
          paintCampusSceneGlint(
            canvas,
            Offset(29 - 3 * q2, 16 - 7 * q2),
            3.8,
            teal,
          );
          canvas.drawCircle(
            Offset(23, 25 - 6 * q2),
            1.3,
            Paint()
              ..color = CampusScenePalette.warmStar
                  .withValues(alpha: a2 * 0.9),
          );
        }
      case CampusChibiFx.bubbles:
        for (var i = 0; i < 3; i++) {
          final q = (t + i * 0.33) % 1.0;
          final alpha = _envelope(q);
          if (alpha <= 0.01) continue;
          final bx = 12.0 + i * 9.0 + math.sin(q * math.pi * 2 + i) * 2.4;
          final by = 28.0 - q * 19.0;
          final r = 2.6 + (i % 2) * 1.1;
          final ring = CampusScenePalette.accent(const Color(0xff65b8ef))
              .withValues(alpha: alpha * 0.85);
          final fillTint = const Color(0xffd7edf0).withValues(alpha: alpha * 0.35);
          canvas.drawCircle(Offset(bx, by), r, Paint()..color = fillTint);
          _stroke(
            canvas,
            Path()..addOval(Rect.fromCircle(center: Offset(bx, by), radius: r)),
            ring,
            1.15,
          );
          canvas.drawCircle(
            Offset(bx - r * 0.35, by - r * 0.35),
            0.85,
            Paint()
              ..color = const Color(0xfffcf1cc).withValues(alpha: alpha * 0.92),
          );
        }
      case CampusChibiFx.steam:
        for (var i = 0; i < 2; i++) {
          final q = (t + i * 0.45) % 1.0;
          final alpha = _envelope(q);
          if (alpha <= 0.01) continue;
          final x = 15.0 + i * 11.0;
          final y = 25.0 - q * 11.0;
          final bend = 3.6 * math.sin(q * math.pi * 2 + i);
          final color = CampusScenePalette.accent(const Color(0xffefd9a8))
              .withValues(alpha: alpha * 0.92);
          _stroke(
            canvas,
            Path()
              ..moveTo(x, y + 6.5)
              ..cubicTo(x + bend, y + 1.5, x - bend, y - 2.0, x - 0.8, y - 6.5),
            color,
            1.8,
          );
        }
      case CampusChibiFx.motion:
        final alpha = _envelope(t);
        if (alpha > 0.01) {
          final shift = t * 8.0;
          final amber = CampusScenePalette.accent(const Color(0xffc18b39))
              .withValues(alpha: alpha * 0.88);
          final slate = CampusScenePalette.accent(const Color(0xff7d95a6))
              .withValues(alpha: alpha * 0.78);
          _line(canvas, 8 + shift, 12, 22 + shift, 10.5, amber, 1.5);
          _line(canvas, 12 + shift, 18, 29 + shift, 16.5, slate, 1.5);
          _line(canvas, 9 + shift, 24, 21 + shift, 23.0, amber, 1.35);
          canvas.drawCircle(
            Offset(6 + shift * 0.6, 18.5),
            1.5,
            Paint()..color = amber.withValues(alpha: alpha * 0.7),
          );
        }
      case CampusChibiFx.leaves:
        for (var i = 0; i < 2; i++) {
          final q = (t + i * 0.5) % 1.0;
          final alpha = _envelope(q);
          if (alpha <= 0.01) continue;
          final lx = 10.0 + i * 8.0 + q * 16.0;
          final ly = 10.0 + q * 17.0 + math.sin(q * math.pi * 2.5 + i) * 3.0;
          final leafColor = CampusScenePalette.accent(
            i.isEven ? const Color(0xff9dc18c) : const Color(0xffe6bc7a),
          ).withValues(alpha: alpha * 0.90);
          canvas.save();
          canvas.translate(lx, ly);
          canvas.rotate(math.sin(q * math.pi * 3 + i) * 0.65 - 0.3);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 8.4, height: 4.4),
            Paint()..color = leafColor,
          );
          _line(
            canvas,
            -3.0,
            0,
            3.0,
            0,
            CampusScenePalette.cuePaper.withValues(alpha: alpha * 0.7),
            0.7,
          );
          canvas.restore();
        }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChibiFxPainter old) => old.fx != fx || old.t != t;
}
