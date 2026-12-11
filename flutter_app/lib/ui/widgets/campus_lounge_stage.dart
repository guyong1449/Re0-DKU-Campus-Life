import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../domain/engine/campus_catalog.dart' show CampusTask;
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_character_fx_bursts.dart' show drawCampusFxPresetBurst;
import 'campus_character_fx_settlement_failure.dart'
    show drawCampusSettlementFailureMood;
import 'campus_event_scene.dart'
    show
        CampusContactAvatar,
        CampusHandPose,
        CampusLiveEventViewport,
        CampusNpcStyle,
        CampusPlayerSpritePreview,
        CampusSpriteExpression,
        campusPersonStyle;
import 'campus_item_icon.dart' show CampusProductIcon;
import 'campus_lounge_catalog.dart';
import 'campus_lounge_studio_page.dart';
import 'scene/campus_scene_spec.dart';

enum _LoungeTheme { sunlit, bayDusk, lateLamp }

enum _LoungeActorMode { walking, resting, greeting, celebrating }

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
    required this.modeTimer,
    this.person,
    this.npcStyle,
  });

  final String id;
  final bool isPlayer;
  CampusPerson? person;
  CampusNpcStyle? npcStyle;

  double x; // normalized [0.12 .. 0.88]
  double depth; // normalized [0.0 .. 1.0] vertical floor band
  double targetX;
  bool facingRight;
  double phaseOffset;
  double speed;
  double stride = 0;
  double walkPhase = 0;
  double modeTimer;
  double greetCooldown = 0;
  int lineCursor = 0;
  _LoungeActorMode mode = _LoungeActorMode.resting;
}

class _LoungeBubble {
  const _LoungeBubble({
    required this.actorId,
    required this.text,
    required this.remainingSeconds,
  });

  final String actorId;
  final String text;
  final double remainingSeconds;
}

/// Compact Arknights-style DKU dorm lounge MVP shown on the home screen.
///
/// Reuses [CampusPlayerSpritePreview] and [CampusContactAvatar] so player and
/// NPC/professor sprites stay 100% consistent with the main campus scene rig.
typedef CampusLoungeChanged = void Function({
  required String? themeOverride,
  required List<String>? residentIds,
  String? sceneId,
  String? settingOverride,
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
    this.savedThemeOverride,
    this.savedResidentIds,
    this.savedSceneId,
    this.savedSettingOverride,
    this.savedActivityOverride,
    this.savedExpressionOverride,
    this.savedFxOverride,
    this.onLoungeChanged,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final String? savedThemeOverride;
  final List<String>? savedResidentIds;
  final String? savedSceneId;
  final String? savedSettingOverride;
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
          initialThemeOverride: savedThemeOverride,
          initialResidentIds: savedResidentIds,
          initialSceneId: savedSceneId,
          initialSettingOverride: savedSettingOverride,
          initialActivityOverride: savedActivityOverride,
          initialExpressionOverride: savedExpressionOverride,
          initialFxOverride: savedFxOverride,
          onChanged: ({
            required String? themeOverride,
            required List<String>? residentIds,
            String? sceneId,
            String? settingOverride,
            String? activityOverride,
            String? expressionOverride,
            String? fxOverride,
          }) {
            onLoungeChanged?.call(
              themeOverride: themeOverride,
              residentIds: residentIds,
              sceneId: sceneId,
              settingOverride: settingOverride,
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
    final isZh = context.isChinese;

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
                      isZh ? '宿舍会客厅' : 'Dorm Lounge',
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
            themeOverride: savedThemeOverride,
            residentIds: savedResidentIds,
            sceneId: savedSceneId,
            settingOverride: savedSettingOverride,
            activityOverride: savedActivityOverride,
            expressionOverride: savedExpressionOverride,
            fxOverride: savedFxOverride,
            height: 166.0,
            interactive: true,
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
    this.themeOverride,
    this.residentIds,
    this.sceneId,
    this.settingOverride,
    this.activityOverride,
    this.expressionOverride,
    this.fxOverride,
    this.height = 166.0,
    this.interactive = true,
    this.onBackdropTap,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final String? themeOverride;
  final List<String>? residentIds;
  final String? sceneId;
  final String? settingOverride;
  final String? activityOverride;
  final String? expressionOverride;
  final String? fxOverride;
  final double height;
  final bool interactive;
  final VoidCallback? onBackdropTap;

  @override
  State<CampusLoungeStagePreview> createState() =>
      _CampusLoungeStagePreviewState();
}

class _CampusLoungeStagePreviewState extends State<CampusLoungeStagePreview>
    with SingleTickerProviderStateMixin {
  static const double _actorSpriteSize = 64.0;

  late final Ticker _ticker;
  final ValueNotifier<int> _frameTick = ValueNotifier<int>(0);
  Duration _lastElapsed = Duration.zero;
  double _elapsedSeconds = 0;
  final math.Random _rng = math.Random(306);

  List<CampusPerson> _roster = const [];
  final List<String> _stationedIds = [];
  final List<_LoungeActorState> _actors = [];
  _LoungeBubble? _bubble;

  String? get _effectiveDormTheme =>
      dormThemeForLoungeSceneId(widget.sceneId) ?? widget.themeOverride;

  static _LoungeTheme? _parseTheme(String? key) => switch (key) {
        'sunlit' => _LoungeTheme.sunlit,
        'bayDusk' => _LoungeTheme.bayDusk,
        'lateLamp' => _LoungeTheme.lateLamp,
        _ => null,
      };

  static _LoungeTheme _autoThemeFor(CampusRun run) {
    final slot = run.counters.actionSlot;
    if (slot <= 2) return _LoungeTheme.sunlit;
    if (slot <= 4) return _LoungeTheme.bayDusk;
    return _LoungeTheme.lateLamp;
  }

  _LoungeTheme get _theme =>
      _parseTheme(_effectiveDormTheme) ?? _autoThemeFor(widget.run);

  CampusSpriteExpression? get _overrideSpriteExpression {
    final raw = widget.expressionOverride;
    if (raw == null || raw.isEmpty) return null;
    for (final exp in CampusSpriteExpression.values) {
      if (exp.name == raw) return exp;
    }
    return null;
  }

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
  }

  void _applyResidentSelection() {
    _stationedIds.clear();
    final ids = widget.residentIds;
    if (ids != null && ids.isNotEmpty) {
      _stationedIds.add(ids.first);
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
    if (oldWidget.themeOverride != widget.themeOverride ||
        oldWidget.sceneId != widget.sceneId ||
        oldWidget.settingOverride != widget.settingOverride ||
        oldWidget.activityOverride != widget.activityOverride ||
        oldWidget.expressionOverride != widget.expressionOverride ||
        oldWidget.fxOverride != widget.fxOverride ||
        runSwitched) {
      _frameTick.value++;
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
    final active = TickerMode.of(context);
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
    if (_stationedIds.length > 1) {
      _stationedIds.removeRange(1, _stationedIds.length);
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
            x: 0.36,
            depth: 0.55,
            targetX: 0.58,
            facingRight: true,
            phaseOffset: 0.0,
            speed: 0.085,
            modeTimer: 1.4,
          ),
    );

    if (_stationedIds.isNotEmpty) {
      final id = _stationedIds.first;
      final person = rosterById[id];
      if (person != null) {
        final style = campusPersonStyle(widget.run, person.styleKey);
        final existing = existingById[id];
        if (existing != null) {
          existing
            ..person = person
            ..npcStyle = style
            ..depth = 0.36;
          nextActors.add(existing);
        } else {
          final targetX = _staggeredWaypoint(0.72, nextActors);
          nextActors.add(
            _LoungeActorState(
              id: id,
              isPlayer: false,
              person: person,
              npcStyle: style,
              x: 0.72,
              depth: 0.36,
              targetX: targetX,
              facingRight: targetX >= 0.72,
              phaseOffset: 0.9,
              speed: 0.068,
              modeTimer: 1.4,
            ),
          );
        }
      }
    }

    _actors
      ..clear()
      ..addAll(nextActors);

    if (_bubble != null &&
        !_actors.any((actor) => actor.id == _bubble!.actorId)) {
      _bubble = null;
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

    // Update speech bubble lifetime.
    if (_bubble != null) {
      final nextRemaining = _bubble!.remainingSeconds - dt;
      _bubble = nextRemaining <= 0
          ? null
          : _LoungeBubble(
              actorId: _bubble!.actorId,
              text: _bubble!.text,
              remainingSeconds: nextRemaining,
            );
    }

    // Step each actor's autonomous state machine.
    for (final actor in _actors) {
      if (actor.greetCooldown > 0) {
        actor.greetCooldown = math.max(0, actor.greetCooldown - dt);
      }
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
            actor.targetX = _staggeredWaypoint(actor.x, _actors, selfId: actor.id);
            actor.facingRight = actor.targetX >= actor.x;
            actor.mode = _LoungeActorMode.walking;
          }
        case _LoungeActorMode.greeting:
        case _LoungeActorMode.celebrating:
          actor.stride *= 0.78;
          actor.modeTimer -= dt;
          if (actor.modeTimer <= 0) {
            actor.mode = _LoungeActorMode.resting;
            actor.modeTimer = 1.4 + _rng.nextDouble() * 1.6;
          }
      }
    }

    // Proximity encounter: when two actors come close, face each other and wave.
    for (var i = 0; i < _actors.length; i++) {
      final a = _actors[i];
      if (a.mode == _LoungeActorMode.greeting ||
          a.mode == _LoungeActorMode.celebrating ||
          a.greetCooldown > 0) {
        continue;
      }
      for (var j = i + 1; j < _actors.length; j++) {
        final b = _actors[j];
        if (b.mode == _LoungeActorMode.greeting ||
            b.mode == _LoungeActorMode.celebrating ||
            b.greetCooldown > 0) {
          continue;
        }
        if ((a.x - b.x).abs() < 0.145) {
          a
            ..mode = _LoungeActorMode.greeting
            ..modeTimer = 2.1
            ..greetCooldown = 9.0
            ..facingRight = b.x >= a.x;
          b
            ..mode = _LoungeActorMode.greeting
            ..modeTimer = 2.1
            ..greetCooldown = 9.0
            ..facingRight = a.x >= b.x;
          if (_bubble == null && mounted) {
            final speaker = b.isPlayer ? a : b;
            _bubble = _LoungeBubble(
              actorId: speaker.id,
              text: _nextEncounterLine(speaker, isZh: context.isChinese),
              remainingSeconds: 2.5,
            );
          }
          break;
        }
      }
    }

    _frameTick.value++;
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
    // Prefer less crowded waypoints so larger groups spread naturally across the floor.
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

  void _onActorTap(_LoungeActorState actor, {required bool isZh}) {
    actor
      ..mode = _LoungeActorMode.celebrating
      ..modeTimer = 1.65
      ..stride = 0;
    _bubble = _LoungeBubble(
      actorId: actor.id,
      text: _nextTapLine(actor, isZh: isZh),
      remainingSeconds: 3.6,
    );
    _frameTick.value++;
  }

  String _nextTapLine(_LoungeActorState actor, {required bool isZh}) {
    final pool = _tapLinePool(actor, isZh: isZh);
    final line = pool[actor.lineCursor % pool.length];
    actor.lineCursor++;
    return line;
  }

  String _nextEncounterLine(_LoungeActorState actor, {required bool isZh}) {
    final pool = _encounterLinePool(actor, isZh: isZh);
    final idx = (actor.lineCursor + widget.run.totalWeekPlayed) % pool.length;
    actor.lineCursor++;
    return pool[idx];
  }

  List<String> _tapLinePool(_LoungeActorState actor, {required bool isZh}) {
    if (actor.isPlayer) {
      return isZh
          ? const [
              '这周 DDL 排得比 AB 电梯还满。',
              '刚从 IB 出来，回宿舍喘口气再写代码。',
              '晚上去大渔湾吹吹风吧，脑子快冒烟了。',
              '食堂二楼今天的奶茶还行，明天再去。',
              '先歇十分钟，等会继续啃这周的 reading。',
            ]
          : const [
              'This week\'s DDLs are tighter than the AB elevator.',
              'Just got back from IB. Need five minutes before coding.',
              'Might walk over to Dayu Bay tonight to clear my head.',
              'Milk tea from the canteen actually hit the spot today.',
              'Short break first, then back to this week\'s readings.',
            ];
    }
    final person = actor.person;
    if (person != null && person.isProfessor) {
      return isZh
          ? const [
              '这周 office hour 还有空位，卡壳了直接过来。',
              '论文不用一口气读完，先把实验图看明白。',
              '刚才在 IB 走廊看到你们组讨论，进度挺好。',
              '写完 lab 记得早点休息，别在机房熬通宵。',
              '下周 presentation 的思路挺清楚，再收一下结尾就行。',
            ]
          : const [
              'Office hours still have open slots if you get stuck.',
              'No need to rush the whole paper—start with the main figures.',
              'Saw your group in the IB hallway earlier. Solid progress.',
              'Wrap up the lab early tonight and get some actual sleep.',
              'Your presentation flow is clear; just tighten the ending.',
            ];
    }
    if (person != null && (person.isDating || person.isCrush)) {
      return isZh
          ? const [
              '晚饭后去大渔湾走一圈？今天风挺舒服。',
              '你那份 presentation 改完没，我帮你顺一遍。',
              '刚路过食堂买了热饮，给你留了一杯。',
              '这周忙完咱们出去吃顿好的，别老点外卖了。',
            ]
          : const [
              'Walk by Dayu Bay after dinner? The breeze feels nice.',
              'Finished your slides yet? I can run through them with you.',
              'Grabbed warm drinks from the canteen—saved one for you.',
              'Once this week wraps up, let\'s eat out properly.',
            ];
    }
    return isZh
        ? const [
            'Library 三楼靠窗位今天好抢，明天早点去占？',
            '刚从 IB 出来，感觉这周 Session 过得飞快。',
            '大渔湾那边傍晚光线不错，晚点一起去溜达？',
            'CCTW 门口那只猫又在晒太阳，摸不得只能看看。',
            '你写完这周作业没？待会一起去食堂吃夜宵。',
          ]
        : const [
            'Window seats on Library 3F filled up fast today.',
            'Just walked out of IB—this Session is flying by.',
            'Light at Dayu Bay looks great around sunset. Wanna stroll?',
            'Spotted the campus cat sunbathing outside CCTW again.',
            'Done with this week\'s problem set? Late-night canteen run?',
          ];
  }

  List<String> _encounterLinePool(
    _LoungeActorState actor, {
    required bool isZh,
  }) {
    final person = actor.person;
    if (person != null && person.isProfessor) {
      return isZh
          ? const [
              '这周课业跟得上吗？',
              '刚路过宿舍区，顺路打个招呼。',
              '实验跑通了吗？',
            ]
          : const [
              'Keeping up with this week\'s coursework?',
              'Passing by the dorms—good to see you.',
              'Did the experiment run cleanly?',
            ];
    }
    return isZh
        ? const [
            '刚下课？',
            '晚上去大渔湾吗？',
            '这周 DDL 还行吧？',
            '待会去不去食堂？',
          ]
        : const [
            'Just got out of class?',
            'Dayu Bay later?',
            'Surviving this week\'s DDLs?',
            'Canteen run soon?',
          ];
  }

  List<CampusItem> _shelfItems() {
    final orderedIds = <String>[
      ...widget.run.equippedItemIds,
      ...widget.run.ownedItemIds,
    ];
    final seen = <String>{};
    final result = <CampusItem>[];
    for (final id in orderedIds) {
      if (seen.add(id)) {
        final item = campusItemsById[id];
        if (item != null) {
          result.add(item);
          if (result.length >= 4) break;
        }
      }
    }
    return result;
  }

  bool _isBlinking(_LoungeActorState actor) {
    final t = (_elapsedSeconds + actor.phaseOffset) % 3.8;
    return t >= 2.15 && t < 2.28;
  }

  CampusSpriteExpression _expressionFor(_LoungeActorState actor) {
    final manual = _overrideSpriteExpression;
    if (manual != null) return manual;
    return switch (actor.mode) {
      _LoungeActorMode.celebrating => CampusSpriteExpression.bright,
      _LoungeActorMode.greeting => CampusSpriteExpression.grin,
      _LoungeActorMode.walking => CampusSpriteExpression.smile,
      _LoungeActorMode.resting => CampusSpriteExpression.calm,
    };
  }

  double _jumpFor(_LoungeActorState actor) {
    if (actor.mode != _LoungeActorMode.celebrating) return 0;
    final u = (1.65 - actor.modeTimer).clamp(0.0, 0.55) / 0.55;
    return math.sin(u * math.pi) * 4.5;
  }

  CampusHandPose? _handPoseFor(_LoungeActorState actor) =>
      actor.mode == _LoungeActorMode.greeting ||
              actor.mode == _LoungeActorMode.celebrating
          ? CampusHandPose.raise
          : null;

  double _handMotionFor(_LoungeActorState actor) {
    if (actor.mode != _LoungeActorMode.greeting &&
        actor.mode != _LoungeActorMode.celebrating) {
      return 0;
    }
    return 0.5 + 0.5 * math.sin(_elapsedSeconds * 11.5 + actor.phaseOffset);
  }

  double _headTiltFor(_LoungeActorState actor) {
    if (actor.mode == _LoungeActorMode.greeting ||
        actor.mode == _LoungeActorMode.celebrating) {
      return math.sin(_elapsedSeconds * 6.0 + actor.phaseOffset) * 0.06;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final partner = _actors
        .where((a) => !a.isPlayer)
        .cast<_LoungeActorState?>()
        .firstWhere((_) => true, orElse: () => null);
    final customSpec = resolveCampusLoungeSceneSpec(
      sceneId: widget.sceneId,
      settingOverride: widget.settingOverride,
      activityOverride: widget.activityOverride,
      hasPartner: partner != null,
    );
    final fxOption = findCampusLoungeFx(widget.fxOverride);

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
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (customSpec != null)
                _buildCampusSceneStage(customSpec, partner)
              else
                _buildDormLoungeStage(isZh),
              if (fxOption != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CampusLoungeFxOverlay(
                      fxOption: fxOption,
                      appearance: widget.appearance,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCampusSceneStage(
    CampusSceneSpec spec,
    _LoungeActorState? partner,
  ) {
    final expOverride = _overrideSpriteExpression;
    final viewport = SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 300,
          height: 166,
          child: CampusLiveEventViewport(
            key: ValueKey((
              spec,
              partner?.id,
              expOverride,
              widget.appearance.look,
            )),
            task: const CampusTask(
              'lounge_studio',
              ('Lounge Studio', '场景工坊'),
              ('', ''),
              'academic',
              0,
              0,
            ),
            appearance: widget.appearance,
            npc: partner?.npcStyle,
            solo: partner == null,
            spec: spec,
            run: widget.run,
            resultExpression: expOverride != null
                ? campusExpressionFromSprite(expOverride)
                : null,
          ),
        ),
      ),
    );
    if (widget.onBackdropTap == null) return viewport;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onBackdropTap,
      child: viewport,
    );
  }

  Widget _buildDormLoungeStage(bool isZh) {
    final shelfItems = _shelfItems();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return ValueListenableBuilder<int>(
          valueListenable: _frameTick,
          builder: (context, _, __) {
            final sortedActors = [..._actors]
              ..sort((a, b) => a.depth.compareTo(b.depth));

            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onBackdropTap,
                    child: CustomPaint(
                      painter: _DormLoungeBackdropPainter(
                        theme: _theme,
                        elapsed: _elapsedSeconds,
                        hasShelfItems: shelfItems.isNotEmpty,
                      ),
                    ),
                  ),
                ),
                if (shelfItems.isNotEmpty)
                  Positioned(
                    top: 22,
                    right: 16,
                    child: _SouvenirShelfRow(
                      items: shelfItems,
                      theme: _theme,
                      isZh: isZh,
                    ),
                  ),
                for (final actor in sortedActors)
                  _buildActorWidget(actor, width, isZh),
                if (_bubble != null) _buildBubbleOverlay(_bubble!, width),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildActorWidget(
    _LoungeActorState actor,
    double stageWidth,
    bool isZh,
  ) {
    final centerX = actor.x * stageWidth;
    final bottomOffset = 10.0 + (1.0 - actor.depth) * 24.0;
    final shadowColor = _theme == _LoungeTheme.lateLamp
        ? const Color(0x45161310)
        : const Color(0x2878634B);
    final isGreetingOrTapped = actor.mode == _LoungeActorMode.greeting ||
        actor.mode == _LoungeActorMode.celebrating;

    final Widget sprite = actor.isPlayer
        ? CampusPlayerSpritePreview(
            appearance: widget.appearance,
            size: _actorSpriteSize,
            facingLeft: !actor.facingRight,
            expression: _expressionFor(actor),
            stride: actor.stride,
            jump: _jumpFor(actor),
            headTilt: _headTiltFor(actor),
            isBlinking: _isBlinking(actor),
            frontHand: _handPoseFor(actor),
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
            jump: _jumpFor(actor),
            headTilt: _headTiltFor(actor),
            isBlinking: _isBlinking(actor),
            frontHand: _handPoseFor(actor),
            handMotion: _handMotionFor(actor),
            showBag: false,
            paintGroundShadow: false,
          );

    return Positioned(
      left: centerX - _actorSpriteSize / 2,
      bottom: bottomOffset,
      child: GestureDetector(
        key: ValueKey('campus-lounge-actor-${actor.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.interactive
            ? () => _onActorTap(actor, isZh: isZh)
            : widget.onBackdropTap,
        child: SizedBox(
          width: _actorSpriteSize,
          height: _actorSpriteSize + 10,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // Soft floor shadow
              Positioned(
                bottom: 5,
                child: Container(
                  width: 30,
                  height: 6,
                  decoration: BoxDecoration(
                    color: shadowColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              // Existing sprite renderer
              Positioned(bottom: 2, child: sprite),
              // Subtle greeting sparkle dot when waving
              if (isGreetingOrTapped)
                Positioned(
                  top: 0,
                  right: 10,
                  child: Icon(
                    actor.mode == _LoungeActorMode.celebrating
                        ? Icons.auto_awesome_rounded
                        : Icons.waving_hand_rounded,
                    size: 11,
                    color: _theme == _LoungeTheme.lateLamp
                        ? const Color(0xFFF0CB80)
                        : seafoam,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubbleOverlay(_LoungeBubble bubble, double stageWidth) {
    final actor = _actors.cast<_LoungeActorState?>().firstWhere(
          (a) => a?.id == bubble.actorId,
          orElse: () => null,
        );
    if (actor == null) return const SizedBox.shrink();

    final maxBubbleWidth = math.min(208.0, stageWidth - 20.0);
    final anchorX = actor.x * stageWidth;
    final left = (anchorX - maxBubbleWidth / 2)
        .clamp(8.0, math.max(8.0, stageWidth - maxBubbleWidth - 8.0));
    final bottomOffset = 10.0 + (1.0 - actor.depth) * 24.0 + _actorSpriteSize + 4;
    final clampedBottom = bottomOffset.clamp(68.0, widget.height - 44.0);

    final isNight = _theme == _LoungeTheme.lateLamp;
    final fill = isNight ? const Color(0xF5FFF9EE) : surfaceCard;
    final border = isNight ? const Color(0xFFD8BE8F) : borderDefault;

    return Positioned(
      left: left.toDouble(),
      bottom: clampedBottom,
      child: IgnorePointer(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          child: Container(
            key: const ValueKey('campus-lounge-bubble'),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: border, width: 0.9),
            ),
            child: Text(
              bubble.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: gameInk,
                fontSize: 11,
                fontWeight: FontWeight.w400,
                height: 1.32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CampusLoungeFxOverlay extends StatefulWidget {
  const CampusLoungeFxOverlay({
    super.key,
    required this.fxOption,
    required this.appearance,
  });

  final CampusLoungeFxOption fxOption;
  final CampusAppearance appearance;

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
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _LoungeFxPainter(
            fxOption: widget.fxOption,
            appearance: widget.appearance,
            t: _controller.value,
          ),
        );
      },
    );
  }
}

class _LoungeFxPainter extends CustomPainter {
  _LoungeFxPainter({
    required this.fxOption,
    required this.appearance,
    required this.t,
  });

  final CampusLoungeFxOption fxOption;
  final CampusAppearance appearance;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final preset = fxOption.preset;
    if (preset != null) {
      drawCampusFxPresetBurst(
        canvas,
        size,
        look: appearance.look,
        appearance: appearance,
        preset: preset,
        t: t,
        seed: 306,
        foreground: false,
      );
      drawCampusFxPresetBurst(
        canvas,
        size,
        look: appearance.look,
        appearance: appearance,
        preset: preset,
        t: t,
        seed: 306,
        foreground: true,
      );
      return;
    }
    final failPreset = fxOption.failPreset;
    if (failPreset != null) {
      final unit = math.min(size.width, size.height);
      drawCampusSettlementFailureMood(
        canvas,
        size,
        t * 2.4,
        unit,
        failPreset,
      );
    }
  }

  @override
  bool shouldRepaint(_LoungeFxPainter old) =>
      old.fxOption.id != fxOption.id ||
      old.appearance.look != appearance.look ||
      old.t != t;
}

class _SouvenirShelfRow extends StatelessWidget {
  const _SouvenirShelfRow({
    required this.items,
    required this.theme,
    required this.isZh,
  });

  final List<CampusItem> items;
  final _LoungeTheme theme;
  final bool isZh;

  @override
  Widget build(BuildContext context) {
    final isNight = theme == _LoungeTheme.lateLamp;
    final slotFill =
        isNight ? const Color(0x30FFF5DF) : surfaceCard.withValues(alpha: 0.78);
    final slotBorder = isNight
        ? const Color(0x45E9C988)
        : borderDefault.withValues(alpha: 0.65);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Tooltip(
            message: isZh ? items[i].nameZh : items[i].nameEn,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: slotFill,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: slotBorder, width: 0.7),
              ),
              child: CampusProductIcon(
                item: items[i],
                size: 20,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DormLoungeBackdropPainter extends CustomPainter {
  _DormLoungeBackdropPainter({
    required this.theme,
    required this.elapsed,
    required this.hasShelfItems,
  });

  final _LoungeTheme theme;
  final double elapsed;
  final bool hasShelfItems;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final floorY = h * 0.66;
    final pulse = 0.5 + 0.5 * math.sin(elapsed * 2 * math.pi / 6.0);

    final (
      wallColor,
      wainscotColor,
      trimColor,
      floorColor,
      plankColor,
      woodColor,
      woodShadow,
    ) = switch (theme) {
      _LoungeTheme.sunlit => (
          const Color(0xFFFBF3E6),
          const Color(0xFFF3E6D2),
          const Color(0xFFE2CEB2),
          const Color(0xFFE7D3B6),
          const Color(0xFFD6BC9A),
          const Color(0xFFCFA981),
          const Color(0xFFB58E67),
        ),
      _LoungeTheme.bayDusk => (
          const Color(0xFFFAECE0),
          const Color(0xFFEED9C6),
          const Color(0xFFDEC1A8),
          const Color(0xFFDFC1A6),
          const Color(0xFFCBA789),
          const Color(0xFFC19776),
          const Color(0xFFA77E5E),
        ),
      _LoungeTheme.lateLamp => (
          const Color(0xFF31393D),
          const Color(0xFF293034),
          const Color(0xFF3E474C),
          const Color(0xFF473D35),
          const Color(0xFF3A312A),
          const Color(0xFF665243),
          const Color(0xFF514034),
        ),
    };

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Wall & lower wainscot
    fillPaint.color = wallColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, floorY), fillPaint);

    fillPaint.color = wainscotColor;
    canvas.drawRect(
      Rect.fromLTWH(0, floorY - 22, w, 22),
      fillPaint,
    );

    strokePaint.color = trimColor;
    canvas.drawLine(Offset(0, floorY - 22), Offset(w, floorY - 22), strokePaint);
    canvas.drawLine(Offset(0, floorY), Offset(w, floorY), strokePaint);

    // 2. Wooden floor & quiet plank lines
    fillPaint.color = floorColor;
    canvas.drawRect(Rect.fromLTWH(0, floorY, w, h - floorY), fillPaint);

    strokePaint
      ..color = plankColor.withValues(alpha: 0.55)
      ..strokeWidth = 0.8;
    for (final ratio in const [0.76, 0.87]) {
      final y = h * ratio;
      canvas.drawLine(Offset(0, y), Offset(w, y), strokePaint);
    }

    // Center soft dorm rug
    final rugRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.48, floorY + (h - floorY) * 0.52),
        width: w * 0.44,
        height: 22,
      ),
      const Radius.circular(8),
    );
    fillPaint.color = switch (theme) {
      _LoungeTheme.sunlit => const Color(0xFFD9E3D8),
      _LoungeTheme.bayDusk => const Color(0xFFE7CFC0),
      _LoungeTheme.lateLamp => const Color(0xFF574C44),
    };
    canvas.drawRRect(rugRect, fillPaint);

    // 3. Large dorm window (left-center)
    final winRect = Rect.fromLTWH(18, 16, math.min(118, w * 0.36), 66);
    _paintWindow(canvas, winRect, pulse);

    // 4. Wall display shelf (upper right)
    final shelfLeft = w - 128;
    const shelfY = 48.0;
    fillPaint.color = woodColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(shelfLeft, shelfY, 114, 5),
        const Radius.circular(2),
      ),
      fillPaint,
    );
    fillPaint.color = woodShadow;
    canvas.drawRect(Rect.fromLTWH(shelfLeft + 14, shelfY + 5, 4, 6), fillPaint);
    canvas.drawRect(Rect.fromLTWH(shelfLeft + 96, shelfY + 5, 4, 6), fillPaint);

    if (!hasShelfItems) {
      // Quiet decorative books & small potted plant when inventory is empty
      fillPaint.color = theme == _LoungeTheme.lateLamp
          ? const Color(0xFF5A7569)
          : const Color(0xFF7B9E89);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(shelfLeft + 14, shelfY - 14, 7, 14),
          const Radius.circular(1.5),
        ),
        fillPaint,
      );
      fillPaint.color = theme == _LoungeTheme.lateLamp
          ? const Color(0xFF9C7B5C)
          : const Color(0xFFC58C68);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(shelfLeft + 23, shelfY - 11, 6, 11),
          const Radius.circular(1.5),
        ),
        fillPaint,
      );
      // Small ceramic pot + leaf
      fillPaint.color = theme == _LoungeTheme.lateLamp
          ? const Color(0xFF8B7A69)
          : const Color(0xFFD5BE9E);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(shelfLeft + 84, shelfY - 8, 10, 8),
          const Radius.circular(2),
        ),
        fillPaint,
      );
      fillPaint.color = theme == _LoungeTheme.lateLamp
          ? const Color(0xFF567A63)
          : const Color(0xFF648D73);
      canvas.drawCircle(Offset(shelfLeft + 89, shelfY - 11), 4.5, fillPaint);
    }

    // 5. Study desk + desk lamp on the right side
    final deskW = math.min(82.0, w * 0.25);
    final deskLeft = w - deskW - 14;
    final deskTop = floorY - 26;
    fillPaint.color = woodColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(deskLeft, deskTop, deskW, 6),
        const Radius.circular(2),
      ),
      fillPaint,
    );
    fillPaint.color = woodShadow;
    canvas.drawRect(Rect.fromLTWH(deskLeft + 6, deskTop + 6, 5, 22), fillPaint);
    canvas.drawRect(
      Rect.fromLTWH(deskLeft + deskW - 11, deskTop + 6, 5, 22),
      fillPaint,
    );

    // Small open notebook on desk
    fillPaint.color = theme == _LoungeTheme.lateLamp
        ? const Color(0xFFE6DCC8)
        : const Color(0xFFFFFDF8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(deskLeft + 12, deskTop - 3, 20, 3),
        const Radius.circular(1),
      ),
      fillPaint,
    );

    // Desk lamp
    final lampBaseX = deskLeft + deskW - 18;
    strokePaint
      ..color = theme == _LoungeTheme.lateLamp
          ? const Color(0xFFBBA98B)
          : const Color(0xFF7B6B5C)
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(lampBaseX, deskTop),
      Offset(lampBaseX + 3, deskTop - 16),
      strokePaint,
    );
    canvas.drawLine(
      Offset(lampBaseX + 3, deskTop - 16),
      Offset(lampBaseX - 5, deskTop - 20),
      strokePaint,
    );
    fillPaint.color = theme == _LoungeTheme.lateLamp
        ? const Color(0xFFEDC97D)
        : const Color(0xFFE6D8BE);
    final shade = Path()
      ..moveTo(lampBaseX - 11, deskTop - 16)
      ..lineTo(lampBaseX - 2, deskTop - 22)
      ..lineTo(lampBaseX + 1, deskTop - 14)
      ..close();
    canvas.drawPath(shade, fillPaint);

    // Ambient lighting overlay (sunlight slant / sunset wash / warm night lamp cone)
    if (theme == _LoungeTheme.sunlit) {
      final beam = Path()
        ..moveTo(winRect.left + 8, winRect.bottom)
        ..lineTo(winRect.right, winRect.bottom)
        ..lineTo(winRect.right + 44, h)
        ..lineTo(winRect.left + 32, h)
        ..close();
      fillPaint.color = const Color(0xFFFFF8E4)
          .withValues(alpha: 0.24 + 0.08 * pulse);
      canvas.drawPath(beam, fillPaint);
    } else if (theme == _LoungeTheme.bayDusk) {
      final beam = Path()
        ..moveTo(winRect.left + 6, winRect.bottom)
        ..lineTo(winRect.right, winRect.bottom)
        ..lineTo(winRect.right + 52, h)
        ..lineTo(winRect.left + 36, h)
        ..close();
      fillPaint.color = const Color(0xFFF7CFA0)
          .withValues(alpha: 0.20 + 0.07 * pulse);
      canvas.drawPath(beam, fillPaint);
    } else {
      final cone = Path()
        ..moveTo(lampBaseX - 10, deskTop - 15)
        ..lineTo(lampBaseX, deskTop - 15)
        ..lineTo(lampBaseX + 24, floorY + 26)
        ..lineTo(lampBaseX - 52, floorY + 26)
        ..close();
      fillPaint.color = const Color(0xFFF5CC7A)
          .withValues(alpha: 0.14 + 0.06 * pulse);
      canvas.drawPath(cone, fillPaint);
    }
  }

  void _paintWindow(Canvas canvas, Rect rect, double pulse) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.save();
    canvas.clipRRect(rrect);

    final paint = Paint()..style = PaintingStyle.fill;

    switch (theme) {
      case _LoungeTheme.sunlit:
        paint.color = const Color(0xFFDCEBE4);
        canvas.drawRect(rect, paint);
        // Distant sunlit courtyard tree canopy
        paint.color = const Color(0xFFA2BDA6);
        canvas.drawCircle(Offset(rect.left + 26, rect.bottom - 6), 22, paint);
        paint.color = const Color(0xFF83A48B);
        canvas.drawCircle(Offset(rect.right - 24, rect.bottom - 2), 26, paint);
        // Quiet cloud drift
        paint.color = const Color(0xCCFFFDF8);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(rect.left + 16 + pulse * 4, rect.top + 13, 30, 8),
            const Radius.circular(4),
          ),
          paint,
        );
      case _LoungeTheme.bayDusk:
        paint.shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE2A681), Color(0xFFF5D0A9)],
        ).createShader(rect);
        canvas.drawRect(rect, paint);
        paint.shader = null;
        // Sunset sun over Dayu Bay
        paint.color = const Color(0xFFFCE2B0);
        canvas.drawCircle(
          Offset(rect.center.dx + 12, rect.bottom - 20),
          11,
          paint,
        );
        // Dayu Bay water horizon + shimmer
        paint.color = const Color(0xFFB59A92);
        canvas.drawRect(
          Rect.fromLTWH(rect.left, rect.bottom - 18, rect.width, 18),
          paint,
        );
        paint.color = const Color(0xFFFCE1B0)
            .withValues(alpha: 0.55 + 0.10 * pulse);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(rect.center.dx - 4, rect.bottom - 12, 30, 2.5),
            const Radius.circular(2),
          ),
          paint,
        );
      case _LoungeTheme.lateLamp:
        paint.color = const Color(0xFF212B34);
        canvas.drawRect(rect, paint);
        // Crescent moon
        final moonCenter = Offset(rect.right - 24, rect.top + 18);
        paint.color = const Color(0xFFF2DFB4);
        canvas.drawCircle(moonCenter, 7, paint);
        paint.color = const Color(0xFF212B34);
        canvas.drawCircle(moonCenter + const Offset(3, -1.5), 6, paint);
        // Subtle stars
        const stars = [
          Offset(0.18, 0.25),
          Offset(0.36, 0.42),
          Offset(0.55, 0.22),
          Offset(0.28, 0.68),
          Offset(0.68, 0.56),
        ];
        for (var i = 0; i < stars.length; i++) {
          final alpha = 0.42 + 0.12 * (i.isEven ? pulse : (1 - pulse));
          paint.color = const Color(0xFFF5E6C4).withValues(alpha: alpha);
          canvas.drawCircle(
            Offset(
              rect.left + rect.width * stars[i].dx,
              rect.top + rect.height * stars[i].dy,
            ),
            1.2,
            paint,
          );
        }
    }

    canvas.restore();

    // Window frame & mullions
    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = theme == _LoungeTheme.lateLamp
          ? const Color(0xFF535D63)
          : const Color(0xFFD8C2A6);
    canvas.drawRRect(rrect, framePaint);
    framePaint.strokeWidth = 1.2;
    canvas.drawLine(
      Offset(rect.center.dx, rect.top),
      Offset(rect.center.dx, rect.bottom),
      framePaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom - 18),
      Offset(rect.right, rect.bottom - 18),
      framePaint,
    );
  }

  @override
  bool shouldRepaint(_DormLoungeBackdropPainter old) =>
      old.theme != theme ||
      old.hasShelfItems != hasShelfItems ||
      (old.elapsed - elapsed).abs() > 0.04;
}
