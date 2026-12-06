import 'campus_portrait.dart';
import 'campus_item_icon.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/engine/campus_expression.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../../domain/models/campus_relationship.dart';

part 'campus_npc_style.dart';
part 'campus_person_sprite.dart';
part 'campus_sprite_wardrobe.dart';
part 'campus_event_sets.dart';
part 'campus_learning_spaces.dart';
part 'campus_teaching_rooms.dart';
part 'campus_event_interaction.dart';
part 'campus_scene_motion.dart';
part 'campus_landmarks.dart';
part 'campus_academic_actions.dart';
part 'campus_dining_art.dart';
part 'campus_social_actions.dart';
part 'campus_daily_actions.dart';
part 'campus_piano_completion.dart';
part 'campus_jogging_path.dart';
part 'campus_choreography.dart';
part 'campus_ending_backdrops.dart';
part 'campus_mini_walk.dart';

enum EventAct {
  homework,
  chat,
  lab,
  date,
  music,
  game,
  meal,
  repair,
  walk,
  laundry,
  talk,
  cat,
  hunt,
  readRiddle
}

EventAct eventAct(CampusTask task) => switch (task.id) {
      final id when id.startsWith('dining:') => EventAct.meal,
      final id when id.startsWith('peerMeal:') => EventAct.meal,
      final id when id.startsWith('peerInvite:') => switch (task.sceneSource) {
          'theatre' => EventAct.music,
          'stalls' => EventAct.meal,
          _ => EventAct.walk
        },
      final id when id.startsWith('peerStudy:') =>
        id.endsWith(':research') ? EventAct.lab : EventAct.talk,
      final id when id.startsWith('outing:') => switch (id.split(':').last) {
          '0' || '1' || '3' => EventAct.meal,
          '4' => EventAct.music,
          '5' => EventAct.talk,
          _ => EventAct.walk
        },
      'algoRelay' || 'mathModel' => EventAct.homework,
      'nyuChallenge' => EventAct.lab,
      'moonCake' || 'thanksKitchen' => EventAct.meal,
      'pumpkinCarve' || 'couplets' => EventAct.repair,
      'courseShowcase' => EventAct.talk,
      'countdown' || 'gradPhoto' => EventAct.chat,
      'midAutumn' => EventAct.readRiddle,
      'halloween' || 'greenTrail' => EventAct.hunt,
      'newYearTable' || 'friendsgiving' || 'dragonBoat' => EventAct.meal,
      'theatreNight' => EventAct.music,
      'speakerQuestion' ||
      'hangPrints' ||
      'projectInterview' ||
      'majorMixer' ||
      'readingCircle' ||
      'friendPhoto' =>
        EventAct.talk,
      'source' ||
      'dateMeet' ||
      'swapNotes' ||
      'boothShift' ||
      'peerChat' ||
      'winterBreak' =>
        EventAct.chat,
      'dateInvite' ||
      'dateWalk' ||
      'dateTogether' ||
      'arcadeDate' =>
        EventAct.date,
      'contact' ||
      'referral' ||
      'profCoffee' ||
      'profLunch' ||
      'friendTea' ||
      'mentor' ||
      'clubWelcome' ||
      'family' =>
        EventAct.chat,
      'pitch' ||
      'visit' ||
      'share' ||
      'poster' ||
      'posterBlank' ||
      'guestLecture' ||
      'seminar' ||
      'clubShowcase' ||
      'teachBack' ||
      'innovation' =>
        EventAct.talk,
      'soundCheck' ||
      'club' ||
      'clubMusical' ||
      'micEncore' ||
      'music' ||
      'band' =>
        EventAct.music,
      'social' || 'online' || 'diceThesis' => EventAct.game,
      'arcadeSnake' ||
      'shareTable' ||
      'lakePicnic' ||
      'dumplingAlibi' ||
      'dinner' ||
      'canteen' ||
      'takeout' =>
        EventAct.meal,
      'demoRehearsal' ||
      'hackTeam' ||
      'cloudHold' ||
      'lessonOffline' ||
      'help' ||
      'gcc' ||
      'ac' =>
        EventAct.repair,
      'washer' || 'washerUnion' || 'dryer' => EventAct.laundry,
      'commonsMaze' || 'sortRush' || 'boardLost' => EventAct.hunt,
      'cat' => EventAct.cat,
      _ when task.metric == 'academic' => EventAct.homework,
      _ when task.metric == 'research' => EventAct.lab,
      _ => EventAct.walk,
    };

const _resultStart = .70;
const _eventPlaybackRate = 1.2;
Duration campusEventDuration(int originalMilliseconds, {int occurrence = 1}) {
  if (originalMilliseconds >= 1000) {
    return Duration(milliseconds: switch (occurrence) {
      <= 1 => 3000,
      2 => 2500,
      _ => 1620,
    });
  }
  final multiplier = switch (occurrence) {
    >= 6 => 3.0,
    5 => 2.0,
    >= 3 => 1.5,
    _ => 1.0,
  };
  return Duration(microseconds:
      (originalMilliseconds * 1000 / (_eventPlaybackRate * multiplier)).round());
}

Duration campusEventTotalDuration(int originalMilliseconds,
    {int occurrence = 1, bool reduced = false}) {
  if (reduced) return const Duration(milliseconds: 180);
  if (originalMilliseconds >= 1000) {
    return Duration(milliseconds: switch (occurrence) {
      <= 1 => 4000,
      2 => 3000,
      _ => 1800,
    });
  }
  return campusEventDuration(originalMilliseconds, occurrence: occurrence);
}

double campusEventProgress(double elapsed, {required int occurrence}) {
  final playback =
      campusEventDuration(4400, occurrence: occurrence).inMicroseconds;
  final total = campusEventTotalDuration(4400, occurrence: occurrence)
      .inMicroseconds;
  final pause = total - playback;
  final actionEnd = _resultStart * playback / total;
  final resultStart = (_resultStart * playback + pause) / total;
  if (elapsed < actionEnd) {
    return elapsed / actionEnd * _resultStart;
  }
  if (elapsed < resultStart) return _resultStart - .000001;
  return _resultStart +
      (elapsed - resultStart) / (1 - resultStart) * (1 - _resultStart);
}
class CampusEventScene extends StatelessWidget {
  const CampusEventScene(
      {super.key,
      required this.task,
      required this.title,
      required this.reward,
      required this.appearance,
      this.scoreChange,
      this.companion,
      this.motion,
      this.npc,
      this.interactive = false,
      this.occurrence = 1,
      required this.index,
      required this.total,
      required this.reduced,
      required this.onEnd,
      required this.onSkip});
  final CampusTask task;
  final String title, reward;
  final int? scoreChange;
  final CampusAppearance appearance;
  final CampusCharacter? companion;
  final CampusEntrance? motion;
  final int index, total;
  final int occurrence;
  final CampusNpcStyle? npc;
  final bool reduced, interactive;
  final VoidCallback onEnd, onSkip;

  @override
  Widget build(BuildContext context) {
    final showResult = reward.trim().isNotEmpty || scoreChange != null;
    return _EventPlayback(
        key: ValueKey((task.id, index)),
        occurrence: occurrence,
        steps: interactive
            ? campusInteractionSteps[task.id] ?? const []
            : const [],
        reduced: reduced,
        onEnd: onEnd,
        builder: (value, pending, clue, controls) {
          final finished = !pending && (reduced || value >= _resultStart);
          return Material(
              color: const Color(0xfffaf8ef),
              shape: showResult
                  ? RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xffb4cbb5)))
                  : null,
              clipBehavior: Clip.antiAlias,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Row(children: [
                      if (total > 0) ...[
                        Text('${index + 1}/$total',
                            style: const TextStyle(
                                color: Color(0xff426454),
                                fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                          child: Text(clue ?? title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xff25443d)))),
                      IconButton(
                          tooltip: context.choose('Skip animations', '跳过本次动画'),
                          onPressed: pending ? null : onSkip,
                          icon: const Icon(Icons.fast_forward_rounded)),
                    ])),
                SizedBox(
                    height: 128,
                    width: double.infinity,
                    child: Stack(fit: StackFit.expand, children: [
                      ExcludeSemantics(
                          excluding: finished && showResult,
                          child: Semantics(
                              image: true,
                              label:
                                  context.choose(task.title.$1, task.title.$2),
                              child: RepaintBoundary(
                                  child: _SceneDrawing(
                                      key: ValueKey((task.id, index)),
                                      npc: npc ?? campusSceneNpc(null, task),
                                      task: task,
                                      motion: motion,
                                      appearance: appearance,
                                      scoreChange: scoreChange,
                                      companion:
                                          companion ?? _namedCompanion(task),
                                      progress: reduced
                                          ? _resultStart
                                          : math.min(value, _resultStart))))),
                      if (finished && showResult)
                        _SceneResult(
                            key: const ValueKey('event-completion'),
                            task: task,
                            appearance: appearance,
                            reward: reward,
                            scoreChange: scoreChange,
                            progress: value,
                            reduced: reduced)
                    ])),
                if (task.id.startsWith('classroom:') || campusWorkshopEditions.containsKey(task.id) || campusLocalOutings.containsKey(task.id))
                  Padding(padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
                      child: Text(context.choose(task.detail.$1, task.detail.$2),
                          style: const TextStyle(fontSize: 13, height: 1.35,
                              color: Color(0xff374d55)))),
                if (controls != null) controls,
              ]));
        });
  }
}

class _SceneResult extends StatelessWidget {
  const _SceneResult(
      {super.key,
      required this.task,
      required this.appearance,
      required this.reward,
      required this.scoreChange,
      required this.progress,
      required this.reduced});
  final CampusTask task;
  final CampusAppearance appearance;
  final String reward;
  final int? scoreChange;
  final double progress;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final location = eventSetting(task);
    final item = CampusItem.food(task.id) ??
        (location == CampusSetting.chicken ? CampusItem.chicken : null);
    final storyFace = campusActionExpression(task.id, task.metric,
        character: appearance.character);
    final face = scoreChange == null
        ? storyFace
        : campusDeltaExpression({task.metric: scoreChange!},
            fallback: scoreChange == 0 ? appearance.restingFace : storyFace);
    if (location == CampusSetting.catLane && scoreChange == null) {
      return Align(
          alignment: Alignment.topLeft,
          child: Padding(
              padding: const EdgeInsets.all(4),
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: const Color(0xfffaf3df),
                      borderRadius: BorderRadius.circular(7)),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      child: Text(reward,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xff385849)))))));
    }
    final (icon, accent) = switch (location) {
      CampusSetting.pianoRoom => (Icons.piano_rounded, const Color(0xff916245)),
      CampusSetting.kitchen || CampusSetting.workshop => (
          Icons.celebration_rounded,
          const Color(0xffb26242)
        ),
      CampusSetting.theatre => (
          Icons.music_note_rounded,
          const Color(0xff865880)
        ),
      CampusSetting.gallery => (
          Icons.photo_camera_outlined,
          const Color(0xff596e83)
        ),
      CampusSetting.pizzeria => (
          Icons.local_pizza_outlined,
          const Color(0xffa4573c)
        ),
      CampusSetting.chicken || CampusSetting.dining => (
          Icons.restaurant_rounded,
          const Color(0xff985d40)
        ),
      CampusSetting.foodCart || CampusSetting.market => (
          Icons.storefront_outlined,
          const Color(0xffa16d39)
        ),
      CampusSetting.lake || CampusSetting.pool => (
          Icons.water_rounded,
          const Color(0xff507b86)
        ),
      CampusSetting.lanterns => (
          Icons.nightlight_round,
          const Color(0xff9c6740)
        ),
      CampusSetting.wuhanCherryLane => (
          Icons.local_florist_outlined,
          const Color(0xffa26078)
        ),
      CampusSetting.garden => (Icons.eco_outlined, const Color(0xff517955)),
      CampusSetting.lab || CampusSetting.hackathon => (
          Icons.laptop_mac_rounded,
          const Color(0xff42736d)
        ),
      CampusSetting.tieredHall || CampusSetting.seminarRoom || CampusSetting.hybridForum ||
      CampusSetting.lecture => (Icons.slideshow_outlined, _campusBlue),
      CampusSetting.computerClass || CampusSetting.cubicles || CampusSetting.digitalHub =>
        (Icons.desktop_windows_outlined, _campusBlue),
      CampusSetting.mediaClass || CampusSetting.screeningRoom => (Icons.movie_outlined,_campusGreen),
      CampusSetting.library => (
          Icons.menu_book_rounded,
          const Color(0xff686385)
        ),
      CampusSetting.cafe => (
          Icons.local_cafe_outlined,
          const Color(0xff896951)
        ),
      CampusSetting.haunted => (Icons.flashlight_on, const Color(0xff71597e)),
      CampusSetting.arcade => (
          Icons.sports_esports_outlined,
          const Color(0xff806397)
        ),
      CampusSetting.laundry => (
          Icons.local_laundry_service_outlined,
          const Color(0xff557e84)
        ),
      _ => (Icons.bookmark_outline_rounded, const Color(0xff5d806d))
    };
    final reveal =
        reduced ? 1.0 : ((progress - _resultStart) / .13).clamp(0.0, 1.0);
    final ease = Curves.easeInOut.transform(reveal);
    final paper = Color.lerp(const Color(0xfffffbef), accent, .045)!;
    return Opacity(
        opacity: ease,
        child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: paper.withAlpha(116)),
          Positioned(
              left: 12,
              right: 111,
              top: 10,
              bottom: 10,
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: Transform.translate(
                      offset: Offset(0, 4 * (1 - ease)),
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: paper,
                              border: Border(
                                  left: BorderSide(color: accent, width: 3)),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x33776248),
                                    blurRadius: 4,
                                    offset: Offset(1, 2))
                              ]),
                          child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (item != null)
                                      CampusItemIcon(item, size: 18, color: accent)
                                    else
                                      ExcludeSemantics(
                                          child: Icon(icon,
                                              size: 18, color: accent)),
                                    const SizedBox(width: 7),
                                    Flexible(
                                        child: Semantics(
                                            liveRegion: true,
                                            child: Text(reward,
                                                style: const TextStyle(
                                                    fontSize: 15,
                                                    height: 1.22,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xff304b40)))))
                                  ])))))),
          Positioned(
              right: 0,
              bottom: 0,
              child: Transform.translate(
                  offset: Offset(4 * (1 - ease), 0),
                  child: CampusPortrait(
                      size: 103,
                      appearance: appearance,
                      expression: scoreChange == 0 ? null : face))),
          Positioned(
              right: 88,
              bottom: 80,
              width: 48,
              height: 36,
              child: ExcludeSemantics(
                  child: _CompletionFlourish(
                      setting: location,
                      act: eventAct(task),
                      accent: accent,
                      progress: ((progress - _resultStart) / (1 - _resultStart))
                          .clamp(0.0, 1.0),
                      reduced: reduced))),
        ]));
  }
}

CampusCharacter? _namedCompanion(CampusTask task) {
  if (!isCampusPeerPlan(task.id)) return null;
  return campusPeerCharacter(task.id.split(':')[2]);
}

CampusCharacter? campusPeerCharacter(String who) {
  return switch (who) {
    'maya' => CampusCharacter.bubblegum,
    'he' => CampusCharacter.tan,
    'zhou' => CampusCharacter.brunet,
    'yan' => CampusCharacter.black,
    'che' => CampusCharacter.blond,
    _ => null,
  };
}

/// A still frame from the same artwork used during the event.
class CampusSceneStill extends StatelessWidget {
  const CampusSceneStill({super.key, required this.task, required this.run,
    required this.appearance});
  final CampusTask task;
  final CampusRun run;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: AspectRatio(
    aspectRatio: 300 / 128,
    child: _SceneDrawing(task: task, npc: campusSceneNpc(run, task),
      motion: CampusEntrance.meetAcross, appearance: appearance,
      companion: _namedCompanion(task), progress: .62),
  ));
}

class _SceneDrawing extends StatefulWidget {
  const _SceneDrawing(
      {super.key,
      required this.motion,
      required this.npc,
      required this.task,
      required this.appearance,
      this.companion,
      this.scoreChange,
      required this.progress});
  final CampusTask task;
  final CampusAppearance appearance;
  final CampusNpcStyle npc;
  final CampusCharacter? companion;
  final int? scoreChange;
  final CampusEntrance? motion;
  final double progress;

  @override
  State<_SceneDrawing> createState() => _SceneDrawingState();
}

class _SceneDrawingState extends State<_SceneDrawing> {
  late final entrance = widget.motion ?? _nextCampusEntrance();
  @override
  Widget build(BuildContext context) {
    final bond = widget.task.id == 'contact'
        ? CampusBond.mentor
        : widget.task.contactBond;
    return CustomPaint(
      painter: _EventPainter(
        eventAct(widget.task),
        eventSetting(widget.task),
        widget.task.id,
        widget.task.sceneSource,
        widget.motion ?? entrance,
        widget.appearance.character,
        widget.companion,
        widget.progress,
        widget.npc,
        bond,
        widget.appearance.look,
        widget.scoreChange,
      ),
    );
  }
}

CampusNpcStyle campusDialogueSpeakerStyle(
    CampusRun run, String nameEn, String nameZh) {
  String normalize(String name) => name.trim().toLowerCase();
  bool matches((String, String) name) =>
      normalize(name.$1) == normalize(nameEn) ||
      normalize(name.$2) == normalize(nameZh);
  for (final entry in campusPeers.entries) {
    if (matches(entry.value.name)) {
      return campusPersonStyle(run, 'peer:${entry.key}');
    }
  }
  for (final course in <String>{...run.enrolledCourseIds, ...run.courses}) {
    final name = run.instructor(course);
    if (matches(name)) return campusPersonStyle(run, 'professor:${name.$2}');
  }
  for (final name in run.professorEncounters.values) {
    if (matches(name)) return campusPersonStyle(run, 'professor:${name.$2}');
  }
  final speaker = normalize(nameEn);
  if (RegExp(r'^(prof(?:essor)?\b|research mentor\b|instructor\b)')
      .hasMatch(speaker)) {
    return campusPersonStyle(run, 'professor:${nameZh.trim()}');
  }
  if (RegExp(r'^(ta\b|teaching assistant\b)').hasMatch(speaker)) {
    return campusPersonStyle(run, 'ta:$speaker');
  }
  return campusPersonStyle(run,
      'speaker:${speaker.isNotEmpty ? speaker : normalize(nameZh)}');
}

_SpriteExpression _conversationFace(String tag) {
  final key = tag.toLowerCase();
  if (key.contains('risk') || key.contains('pressure')) {
    return _SpriteExpression.stern;
  }
  if (key.contains('surprise')) return _SpriteExpression.surprise;
  if (key.contains('tired') || key.contains('rest')) return _SpriteExpression.tired;
  if (key.contains('cheer') || key.contains('bond') || key.contains('social') ||
      key.contains('warm') || key.contains('romance')) {
    return _SpriteExpression.smile;
  }
  return _SpriteExpression.calm;
}

class CampusContactAvatar extends StatelessWidget {
  const CampusContactAvatar(this.bond,
      {super.key,
      this.size = 66,
      this.character,
      this.npc,
      this.facingLeft = false,
      this.expressionTag = 'normal'});
  final CampusNpcStyle? npc;
  final bool facingLeft;
  final String expressionTag;
  final CampusBond bond;
  final double size;
  final CampusCharacter? character;

  /// Static full-body sprite preview for a relationship-card contact.
  ///
  /// The scene rig, wardrobe, palette and hairstyle are reused through
  /// [_ContactSpritePainter]; no event playback state (progress, entrance
  /// animation, blink, mood beat, crowd seed) leaks into the panel.
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
          painter: _ContactSpritePainter(
              bond: bond,
              style: npc,
              facingLeft: facingLeft,
              expression: _conversationFace(expressionTag),
              character: character ?? CampusCharacter.blond)));
}

/// Paints a still contact sprite with the shared scene rig, decoupled from the
/// event painter's playback state. Style, character, bond and face are passed
/// in explicitly; the scene-derived mixin getters are fixed to static values.
class _ContactSpritePainter extends CustomPainter
    with _CampusBrushes, _CampusPersonSprite {
  _ContactSpritePainter(
      {required this.bond,
      required this.style,
      required this.facingLeft,
      required this.character,
      _SpriteExpression? expression})
      : expression = expression ?? _SpriteExpression.smile;

  final CampusBond bond;
  final CampusNpcStyle? style;
  final bool facingLeft;
  final CampusCharacter character;
  final _SpriteExpression expression;

  // Static preview: fixed overrides for the scene painter's state getters.
  @override
  CampusNpcStyle? get npcStyle => style;
  @override
  CampusPortraitLook? get playerLook => null;
  @override
  bool get showSpriteBags => true;
  @override
  bool spriteBlink(bool companion) => false;
  @override
  _SpriteExpression spriteExpression(bool companion) => expression;

  // Conservative local rig bounds: feet anchor at the origin, y grows upward.
  static const _localHalfWidth = 20.0;
  static const _localTop = -56.0;
  static const _localBottom = 6.0;

  @override
  void paint(Canvas c, Size size) {
    const localHeight = _localBottom - _localTop;
    final fit =
        math.min(size.width / (_localHalfWidth * 2), size.height / localHeight);
    c.translate(size.width / 2, size.height / 2);
    c.scale(fit);
    // Center the sprite bounding box in the card instead of anchoring feet.
    c.translate(0, -(_localTop + _localBottom) / 2);
    runner(c, Offset.zero, true, !facingLeft, 0, false, character,
        bond: bond, expression: expression);
  }

  @override
  bool shouldRepaint(_ContactSpritePainter old) =>
      old.bond != bond ||
      old.style != style ||
      old.facingLeft != facingLeft ||
      old.character != character ||
      old.expression != expression;
}

mixin _CampusBrushes {
  CampusNpcStyle? get npcStyle => null;
  CampusPortraitLook? get playerLook => null;
  int get _crowdSeed => 306;
  bool get showSpriteBags => true;
  _SpriteExpression spriteExpression(bool companion) => _SpriteExpression.calm;
  final _ink = const Color(0xff354840);
  final _paint = Paint()..isAntiAlias = true;
  void fill(Canvas c, Path path, Color color) => c.drawPath(
      path,
      _paint
        ..style = PaintingStyle.fill
        ..color = color);
  void outline(Canvas c, Path path, Color color, double width) => c.drawPath(
      path,
      _paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color);
  void dot(Canvas c, double x, double y, double r, Color color) => c.drawCircle(
      Offset(x, y),
      r,
      _paint
        ..style = PaintingStyle.fill
        ..color = color);
  void oval(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          _paint
            ..style = PaintingStyle.fill
            ..color = color);
  void box(Canvas c, double x, double y, double w, double h, double r,
          Color color) =>
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          _paint
            ..style = PaintingStyle.fill
            ..color = color);
  void line(Canvas c, double x, double y, double a, double b, Color color,
          double width) =>
      outline(
          c,
          Path()
            ..moveTo(x, y)
            ..lineTo(a, b),
          color,
          width);

}

class _EventPainter extends CustomPainter with _CampusBrushes, _CampusPersonSprite {
  _EventPainter(this.act, this.setting, this.id, this.source, this.entrance,
      this.character, this.companion, this.progress, this.npcStyle, this.bond,
      this.playerLook, this.scoreChange);
  @override
  final CampusPortraitLook playerLook;
  final int? scoreChange;
  @override
  final CampusNpcStyle npcStyle;
  final CampusBond? bond;
  final CampusCharacter? companion;
  final EventAct act;
  final CampusEntrance entrance;
  final CampusSetting setting;
  final String id;
  final String? source;
  final CampusCharacter character;
  final double progress;
  @override
  double? get eventMicroTime =>
      progress < _resultStart ? progress / _resultStart : null;
  @override
  int get eventMicroVariant =>
      id.codeUnits.fold<int>(0, (sum, code) => sum + code) % 3;
  @override
  int get _crowdSeed => _castHash(id) ^ npcStyle.code;
  @override
  bool get showSpriteBags => switch (setting) {
        CampusSetting.pool || CampusSetting.track || CampusSetting.badmintonHall ||
        CampusSetting.sportsLawn || CampusSetting.bayBikePath => false,
        _ => switch (act) {
            EventAct.meal || EventAct.music || EventAct.laundry || EventAct.repair =>
              progress < campusEntranceEnd,
            _ => true,
          },
      };

  @override
  _SpriteExpression spriteExpression(bool companion) {
    if (!companion && progress >= _resultStart && scoreChange != null) {
      return switch (scoreChange!) {
        < -3 => _SpriteExpression.squeeze,
        < 0 => _SpriteExpression.tired,
        > 3 => _SpriteExpression.grin,
        _ => _SpriteExpression.smile,
      };
    }
    final beat = (progress * 100).round() + (companion ? 7 : 0);
    if (beat % 33 == 12) return _SpriteExpression.blink;
    if (progress < campusEntranceEnd) return _SpriteExpression.calm;
    return switch (act) {
      EventAct.chat || EventAct.talk =>
        beat % 14 < 6 ? _SpriteExpression.talk : _SpriteExpression.smile,
      EventAct.date || EventAct.music => beat % 20 < 10
          ? _SpriteExpression.bright
          : _SpriteExpression.smirk,
      EventAct.cat || EventAct.hunt => _SpriteExpression.surprise,
      EventAct.lab || EventAct.repair || EventAct.homework || EventAct.readRiddle =>
        switch (beat % 18) {
          < 5 => _SpriteExpression.tired,
          < 10 => _SpriteExpression.bright,
          _ => _SpriteExpression.stern,
        },
      EventAct.game =>
        beat % 14 < 6 ? _SpriteExpression.squeeze : _SpriteExpression.smile,
      EventAct.laundry => _SpriteExpression.tired,
      _ => _SpriteExpression.calm,
    };
  }
  void courtyard(Canvas c) {
    box(c, 0, 0, 300, 210, 0, const Color(0xffc9e9e7));
    dot(c, 249, 28, 15, const Color(0xffffefb6));
    for (final x in [16.0, 129.0, 268.0]) {
      oval(c, x, 24, 39, 6, const Color(0xffe8f5e7));
      oval(c, x + 8, 21, 18, 8, const Color(0xffe8f5e7));
    }
    for (var i = 0; i < 14; i++) {
      oval(c, i * 24.0, 80, 51, 31 + (i % 3) * 9.0, const Color(0xffa9ccab));
    }
    box(c, 63, 39, 167, 46, 0, const Color(0xffdbc9a2));
    box(c, 67, 42, 159, 37, 0, const Color(0xfff7ebce));
    for (var i = 0; i < 13; i++) {
      final x = 72.0 + i * 12;
      box(c, x, 48, 7, 11, 1, const Color(0xff78a7af));
      box(c, x, 49, 2, 9, 0, const Color(0xffb6d8d6));
      box(c, x, 65, 7, 11, 1, const Color(0xff83a3a0));
    }
    fill(
        c,
        Path()
          ..moveTo(57, 40)
          ..lineTo(71, 34)
          ..lineTo(225, 34)
          ..lineTo(237, 40)
          ..lineTo(234, 42)
          ..lineTo(59, 42)
          ..close(),
        const Color(0xff658181));
    box(c, 122, 47, 28, 34, 0, const Color(0xff819c94));
    for (final x in [119.0, 133.0, 147.0]) {
      box(c, x, 46, 4, 36, 0, const Color(0xfff8f1d8));
    }
    box(c, 115, 43, 40, 4, 1, const Color(0xffa49579));
    for (final x in [25.0, 279.0]) {
      box(c, x - 2, 51, 4, 39, 1, const Color(0xff937f62));
      for (final a in [(-10.0, 0.0), (7.0, 0.0), (0.0, -11.0)]) {
        oval(c, x + a.$1, 56 + a.$2, 30, 31, const Color(0xff6ea895));
      }
      oval(c, x - 8, 46, 20, 15, const Color(0xff90baa3));
    }
    box(c, 0, 83, 300, 127, 0, const Color(0xffa0c79a));
    fill(
        c,
        Path()
          ..moveTo(88, 84)
          ..lineTo(196, 84)
          ..lineTo(365, 210)
          ..lineTo(-68, 210)
          ..close(),
        const Color(0xfff2dfb5));
    for (final y in [99.0, 123.0, 155.0, 193.0]) {
      final d = (y - 84);
      line(c, 88 - d * 1.23, y, 196 + d * 1.34, y, const Color(0xffdeccaa), 1);
    }
    for (final x in [-40.0, 57.0, 188.0, 310.0]) {
      line(c, 138 + (x - 138) * .28, 86, x, 210, const Color(0xffe5d0aa), .8);
    }
    for (final x in [39.0, 237.0]) {
      box(c, x, 82, 22, 3, 1, const Color(0xffa57d57));
      box(c, x, 88, 22, 2, 1, const Color(0xff8c7152));
      line(c, x + 3, 85, x + 3, 92, _ink, 1.5);
      line(c, x + 18, 85, x + 18, 92, _ink, 1.5);
    }
    for (var i = 0; i < 8; i++) {
      final x = i * 41.0 + 4;
      dot(c, x, 86 + (i % 3) * 2, 1.3, const Color(0xfff9e5a1));
    }
  }

  void glyph(
      Canvas c, IconData icon, double x, double y, double size, Color color) {
    final text = TextPainter(
        text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontSize: size,
                color: color,
                height: 1)),
        textDirection: TextDirection.ltr)
      ..layout();
    text.paint(c, Offset(x - text.width / 2, y - text.height / 2));
  }

  void balloon(Canvas c, double x, double y, IconData symbol, Color tone) {
    final shape = Path()
      ..moveTo(x - 9, y + 6)
      ..lineTo(x - 10, y + 14)
      ..lineTo(x - 2, y + 8)
      ..close();
    fill(c, shape, const Color(0xfffffbdf));
    box(c, x - 17, y - 11, 34, 21, 8, const Color(0xfffffbdf));
    glyph(c, symbol, x, y, 17, tone);
  }

  void _drawSwimmers(Canvas c, double t) {
    // The waterline occludes the body. Only a head, a stroke and a wake are visible.
    for (final friend in [true, false]) {
      final right =
          friend ? entrance.walkDirection < 0 : entrance.walkDirection > 0;
      final u = Curves.easeInOut.transform((t / _resultStart).clamp(0.0, 1.0));
      final x = right ? 58 + 151 * u : 242 - 151 * u;
      final y = friend ? 99.0 : 119.0;
      final stroke = math.sin(t * 26 + (friend ? 1.8 : 0));
      c.save();
      c.clipRect(Rect.fromLTWH(x - 20, y - 26, 40, 26));
      runner(c, Offset(x, y + 25 + stroke), friend, right, 0, false,
          friend ? companion ?? character : character,
          bond: bond, castFriend: friend && companion != null,
          frontHand: Offset(8 + stroke, -26.5 - stroke - stroke.abs()));
      c.restore();
      final sign = right ? 1.0 : -1.0;
      line(c, x - sign * 13, y + 1, x - sign * 23, y + 2,
          const Color(0xffdcf2ec), 1.4);
    }
  }

  @override
  void paint(Canvas c, Size size) {
    final t = progress, end = t >= _resultStart;
    final wave = math.sin(t * math.pi * 8);
    // Keep heads, props and the catch in view on narrow and wide layouts.
    c.save();
    c.clipRect(Offset.zero & size);
    final scale = math.min(size.width / 300, size.height / 128);
    box(c, 0, 0, size.width, size.height, 0, const Color(0xffdde9d7));
    c.translate(
        (size.width - 300 * scale) / 2, (size.height - 128 * scale) / 2);
    c.scale(scale);
    c.translate(0, -34);
    if (_drawEndingBackdrop(c)) {
      c.restore();
      return;
    }
    // Scenery may bleed past its horizon, but never into the letterbox.
    c.clipRect(const Rect.fromLTWH(0, 34, 300, 128));
    drawSetting(c, setting, t);
    if (setting == CampusSetting.pool && act == EventAct.walk) {
      _drawSwimmers(c, t);
      c.restore();
      return;
    }
    if (setting == CampusSetting.badmintonHall && id.startsWith('classroom:')) {
      final beat = (math.sin(t * 12) + 1) / 2;
      for(final other in [false,true]){
        final x=other?205.0:95.0, side=other?-1.0:1.0;
        runner(c,Offset(x,141),other,!other,0,false,character,gesture:beat*3);
        line(c,x+side*8,123-beat*3,x+side*16,116-beat*3,_ink,1.3);
        outline(c,Path()..addOval(Rect.fromCenter(center:Offset(x+side*18,113-beat*3),width:8,height:12)),_campusBlue,1.2);
      }
      dot(c,111+beat*78,108-19*math.sin(beat*math.pi),1.6,const Color(0xfffff4db));
      c.restore();return;
    }
    if (id.startsWith('classroom:')) {
      final phase = (t / _resultStart).clamp(0.0, 1.0);
      final point = 3 + 3 * math.sin(phase * math.pi * 4);
      box(c, 76, 135, 23, 5, 2, const Color(0xff9a745e));
      for (final x in [78.0, 95.0]) {
        line(c, x, 140, x, 149, _ink, 2);
      }
      runner(c, const Offset(87, 145), false, true, 0, false, character,
          seated: true);
      runner(c, const Offset(220, 127), true, false, 0, false, character,
          gesture: point);
      if (setting == CampusSetting.teachingLab) {
        // The demonstration equipment sits on the instructor's bench.
        box(c,167,114,41,3,1,const Color(0xff5d756f));
        for(final x in [170.0,202.0]){line(c,x,117,x,132,_ink,1.8);}
        if(id.endsWith('BIOL110')){
          line(c,181,112,187,98,_ink,2.7);line(c,184,97,192,101,_ink,3.2);
          box(c,178,112,15,2,1,_ink);box(c,180,106,10,2,.5,_ink);
        } else {
          fill(c,Path()..moveTo(182,101)..lineTo(187,101)..lineTo(187,105)..lineTo(192,113)..lineTo(177,113)..lineTo(182,105)..close(),const Color(0xffc1d9db));
          box(c,180,110,9,2,1,Color.lerp(const Color(0xffc3d9da),const Color(0xffdf99ab),t)!);
        }
      }
      // A short slide clicker stays in the lecturer's hand.
      if(setting != CampusSetting.teachingLab) {box(c,208.5,110-point,4,2,1,const Color(0xff3f515e));}
      box(c, 98, 124, 38, 4, 1, const Color(0xffb58a66));
      for (final x in [101.0, 131.0]) {
        line(c, x, 128, x, 149, const Color(0xff856751), 2);
      }
      box(c, 104, 122, 17, 2, 0, const Color(0xfff8eed1));
      c.restore();
      return;
    }
    if (_drawEventActivity(c, t)) {
      c.restore();
      return;
    }
    // Unscripted walks and conversations use the scenery's walkable floor.
    final floor = campusFloorFor(setting);
    final walking = act == EventAct.walk;
    Offset footAt(double time, bool other) {
      final step = Curves.easeInOut.transform((time / .58).clamp(0.0, 1.0));
      final x = walking
          ? (other ? 112.0 : 147.0) + entrance.walkDirection * 36 * (step - .5)
          : (other ? 180.0 : 120.0);
      return entrance.footPosition(time,
          target: Offset(x, other ? 139 : 142),
          companion: other,
          floor: floor,
          seated: false);
    }

    for (final other in [true, false]) {
      final foot = footAt(t, other);
      final delta = foot - footAt(math.max(0.0, t - .012), other);
      final stride = end ? 0.0 : wave * (delta.distance / 1.4).clamp(0.0, 1.0);
      final right = delta.dx.abs() > .15
          ? delta.dx > 0
          : walking
              ? entrance.walkDirection > 0
              : !other;
      runner(c, foot, other, right, other ? -stride : stride, false,
          other ? companion ?? character : character,
          bond: other ? bond : null, castFriend: other && companion != null);
    }
    if (t >= campusEntranceEnd) {
      if (act == EventAct.date) {
        glyph(c, Icons.favorite_rounded, 148, 91 - wave, 13,
            const Color(0xffd77181));
      }
      if (act == EventAct.chat) {
        balloon(c, footAt(t, t > .47).dx, 76, Icons.more_horiz_rounded,
            const Color(0xff637e89));
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_EventPainter old) =>
      progress != old.progress ||
      entrance != old.entrance ||
      npcStyle != old.npcStyle ||
      source != old.source ||
      act != old.act ||
      setting != old.setting ||
      bond != old.bond ||
      character != old.character ||
      companion != old.companion ||
      playerLook != old.playerLook ||
      scoreChange != old.scoreChange ||
      id != old.id;
}
