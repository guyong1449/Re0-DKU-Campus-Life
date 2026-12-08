import 'campus_portrait.dart';
import 'campus_event_contact.dart' show campusMilestoneContactId;
import 'campus_item_icon.dart';
import '../../domain/models/campus_run.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../domain/engine/campus_weekly_class.dart';
import 'package:flutter/scheduler.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../language.dart';
import '../../domain/models/campus_relationship.dart';

import 'campus_sprite_expression.dart';

export 'campus_sprite_expression.dart';

part 'campus_npc_style.dart';
part 'campus_person_sprite.dart';
part 'campus_sprite_wardrobe.dart';
part 'campus_event_sets.dart';
part 'campus_scene_registry.dart';
part 'campus_scene_live.dart';
part 'campus_learning_spaces.dart';
part 'campus_teaching_rooms.dart';
part 'campus_event_interaction.dart';
part 'campus_scene_motion.dart';
part 'campus_landmarks.dart';
part 'campus_dku_photo_sets.dart';
part 'campus_academic_actions.dart';
part 'campus_dining_art.dart';
part 'campus_social_actions.dart';
part 'campus_daily_actions.dart';
part 'campus_piano_completion.dart';
part 'campus_jogging_path.dart';
part 'campus_choreography.dart';
part 'campus_ending_backdrops.dart';
part 'campus_mini_walk.dart';
part 'campus_ambient_actor.dart';
part 'campus_time_staging.dart';
part 'campus_additional_story.dart';
part 'campus_lake_scene_fix.dart';
part 'campus_story_specific_props.dart';
part 'campus_phone_story_props.dart';
part 'campus_story_action_fixes.dart';
part 'campus_anchor_expansion_scenes.dart';
part 'campus_online_meeting_scene.dart';
part 'campus_location_revamps.dart';
part 'campus_ambient_cat.dart';
part 'campus_research_scene_props.dart';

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

EventAct eventAct(CampusTask task) => campusSceneSpec(task).act;

const _resultStart = .70;
const _sceneHeight = 128.0;
const _resultSceneHeight = 194.0;
const _eventPlaybackRate = 1.2;

enum _SceneMood { gentle, cheerful, playful }

_SceneMood _sceneMood(String id, String? source, EventAct act) =>
    switch ((id, source, act)) {
      ('arcadeSnake' || 'hackSprint' || 'dumplingAlibi', _, _) ||
      (_, 'arcadeSnake', _) ||
      (_, _, EventAct.game || EventAct.hunt || EventAct.readRiddle) =>
        _SceneMood.playful,
      (
        'clubShowcase' ||
            'countdown' ||
            'gradPhoto' ||
            'lakePicnic' ||
            'newYearTable' ||
            'friendsgiving' ||
            'farewell' ||
            'travel',
        _,
        _
      ) ||
      (_, _, EventAct.date || EventAct.music || EventAct.cat) =>
        _SceneMood.cheerful,
      _ => _SceneMood.gentle,
    };

double campusEventSpeedMultiplier(int occurrence) => switch (occurrence) {
      <= 1 => 1.0,
      2 => 1.5,
      _ => 2.0,
    };

Duration campusEventDuration(int originalMilliseconds, {int occurrence = 1}) =>
    Duration(
        microseconds: ((originalMilliseconds >= 1000
                    ? 3000000
                    : originalMilliseconds * 1000 / _eventPlaybackRate) /
                campusEventSpeedMultiplier(occurrence))
            .round());

/// Total playback time, including the final-frame pause before the result.
Duration campusEventTotalDuration(int originalMilliseconds,
    {int occurrence = 1, bool reduced = false}) {
  if (reduced) return const Duration(milliseconds: 180);
  if (originalMilliseconds < 1000) {
    return campusEventDuration(originalMilliseconds, occurrence: occurrence);
  }
  return Duration(
      microseconds: (4000000 / campusEventSpeedMultiplier(occurrence)).round());
}

/// Standalone live ambient/settlement viewport used by dialogue & roguelike cards.
class CampusLiveEventViewport extends StatelessWidget {
  const CampusLiveEventViewport({
    super.key,
    required this.task,
    required this.appearance,
    this.scoreChange,
    this.companion,
    this.motion,
    this.npc,
    this.resultExpression,
    this.resultBeat,
    this.spec,
    this.active = true,
    this.solo = false,
    this.requirePairedCast = false,
    this.occurrence = 1,
    this.reduced = false,
    this.orientationTravel,
  });

  final CampusTask task;
  final int? scoreChange;
  final CampusAppearance appearance;
  final CampusCharacter? companion;
  final CampusEntrance? motion;
  final int occurrence;
  final CampusNpcStyle? npc;
  final bool reduced, active, solo;
  final bool requirePairedCast;
  final CampusExpression? resultExpression;
  final CampusFaceBeat? resultBeat;
  final CampusSceneSpec? spec;
  final double? orientationTravel;

  bool get settled => resultExpression != null || resultBeat != null;

  @override
  Widget build(BuildContext context) {
    final spec = this.spec ?? campusSceneSpec(task);
    final paired = !solo && !spec.isSolo;
    if (paired && requirePairedCast && npc == null && companion == null) {
      throw StateError('Missing resolved cast for campus scene ${task.id}');
    }
    final hasPartner = paired && (npc != null || companion != null);
    final moving = !reduced && !MediaQuery.disableAnimationsOf(context);
    final flavor = (_castHash(task.id) + occurrence) % 3;
    final speed = campusEventSpeedMultiplier(occurrence);
    return Semantics(
      image: true,
      label: context.choose(task.title.$1, task.title.$2),
      child: SizedBox(
        key: ValueKey(
            hasPartner ? 'campus-scene-cast-pair' : 'campus-scene-cast-solo'),
        height: orientationTravel == null ? _sceneHeight : double.infinity,
        width: double.infinity,
        child: _SceneAmbient(
          key: ValueKey((task.id, occurrence, appearance.look)),
          kind: spec.ambientLoop,
          active: active && moving,
          speed: speed,
          actorSeed: !settled &&
                  spec.act == EventAct.chat &&
                  spec.ambientLoop == CampusAmbientLoop.breathing
              ? _castHash(task.id) + occurrence
              : null,
          builder: (phase, actor, seconds, eyes) {
            final progress = settled ||
                    (phase == null &&
                        spec.activity == CampusSceneActivity.wakeRush)
                ? _resultStart
                : phase != null && spec.playback == CampusScenePlayback.forward
                    ? campusEntranceEnd +
                        .01 +
                        campusLiveForwardProgress(
                                spec.ambientLoop, seconds ?? 0) *
                            (_resultStart - campusEntranceEnd - .02)
                    : campusLiveScenePose(spec.playback, phase);
            Widget draw([_ActorReaction? reaction]) => _SceneDrawing(
                  spec: spec,
                  motion: motion,
                  task: task,
                  appearance: appearance,
                  npc: hasPartner ? npc : null,
                  catCoat:
                      campusAmbientCatCoat(task.id, spec.setting, occurrence),
                  companion: hasPartner ? companion : null,
                  progress: progress,
                  ambientPhase: phase,
                  eyeTracks: eyes,
                  reactionVariant: flavor,
                  timelineMilliseconds: (seconds ?? 0) * 1000,
                  motionSpeed: speed,
                  scoreChange: scoreChange,
                  resultExpression: resultExpression,
                  resultBeat: resultBeat,
                  ambientActor: actor,
                  actorReaction: reaction,
                  orientationTravel: orientationTravel,
                );
            if (settled) {
              final beat = resultBeat;
              if (!moving || !active || beat == null) return draw();
              return TweenAnimationBuilder<double>(
                key: const ValueKey('scene-result-actor-motion'),
                duration: Duration(milliseconds: (760 / speed).round()),
                tween: Tween(begin: 0, end: 1),
                builder: (_, p, __) => draw(_actorReactionFor(beat, p)),
              );
            }
            return draw();
          },
        ),
      ),
    );
  }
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
      this.live = false,
      this.resultExpression,
      this.resultBeat,
      this.spec,
      this.active = true,
      this.solo = false,
      this.requirePairedCast = false,
      this.occurrence = 1,
      this.orientationTravel,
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
  final double? orientationTravel;
  final CampusNpcStyle? npc;
  final bool reduced, live, active, solo;
  final bool requirePairedCast;
  final CampusExpression? resultExpression;
  final CampusFaceBeat? resultBeat;
  bool get settled => resultExpression != null || resultBeat != null;
  final CampusSceneSpec? spec;
  final VoidCallback onEnd, onSkip;

  @override
  Widget build(BuildContext context) {
    if (live) {
      return CampusLiveEventViewport(
        task: task,
        appearance: appearance,
        scoreChange: scoreChange,
        companion: companion,
        motion: motion,
        npc: npc,
        resultExpression: resultExpression,
        resultBeat: resultBeat,
        spec: this.spec,
        active: active,
        solo: solo,
        requirePairedCast: requirePairedCast,
        occurrence: occurrence,
        reduced: reduced,
        orientationTravel: orientationTravel,
      );
    }
    final spec = this.spec ?? campusSceneSpec(task);
    final paired = !solo && !spec.isSolo;
    if (paired && requirePairedCast && npc == null && companion == null) {
      throw StateError('Missing resolved cast for campus scene ${task.id}');
    }
    final hasPartner = paired && (npc != null || companion != null);
    Widget sceneDrawing(
      double progress, [
      double? phase,
      int variant = 0,
      double ms = 0,
      CampusActorPose? actor,
      _ActorReaction? reaction,
      _SpriteEyeTracks? eyes,
      double? eyeSeconds,
    ]) =>
        _SceneDrawing(
          spec: spec,
          motion: motion,
          task: task,
          appearance: appearance,
          npc: hasPartner ? npc : null,
          catCoat: campusAmbientCatCoat(task.id, spec.setting, occurrence),
          companion: hasPartner ? companion : null,
          progress: progress,
          ambientPhase: phase,
          eyeTracks: eyes,
          eyeSeconds: eyeSeconds,
          reactionVariant: variant,
          timelineMilliseconds: ms,
          scoreChange: scoreChange,
          resultExpression: resultExpression,
          resultBeat: resultBeat,
          ambientActor: actor,
          actorReaction: reaction,
        );
    final walking = spec.interaction;
    final reduce = reduced || MediaQuery.disableAnimationsOf(context);
    final milliseconds = walking == null ? 4400 : 7600;
    final baseUs = campusEventDuration(milliseconds, occurrence: occurrence)
        .inMicroseconds;
    final totalUs = campusEventTotalDuration(milliseconds,
            occurrence: occurrence, reduced: reduce)
        .inMicroseconds;
    final pauseUs = totalUs - baseUs;
    final actionEndUs = baseUs * _resultStart;
    final resultStartUs = actionEndUs + pauseUs;
    // Choose once per performance so a held frame keeps its expression.
    final reactionVariant =
        (_castHash('${task.id}:$index:${appearance.look.name}') + occurrence) %
            3;
    final showResult = reward.trim().isNotEmpty || scoreChange != null;
    return _EventPlayback(
        key: ValueKey((task.id, index)),
        occurrence: occurrence,
        reduced: reduce,
        milliseconds: milliseconds,
        onEnd: onEnd,
        builder: (value, eyes) {
          final elapsedUs = value * totalUs;
          final finished = reduce || elapsedUs >= resultStartUs;
          final sceneProgress =
              reduce ? _resultStart : math.min(elapsedUs, actionEndUs) / baseUs;
          final resultProgress =
              reduce ? value : (elapsedUs - pauseUs) / baseUs;
          final reveal = !showResult
              ? 0.0
              : reduce
                  ? 1.0
                  : ((resultProgress - _resultStart) / .13).clamp(0.0, 1.0);
          final sceneHeight = _sceneHeight +
              (_resultSceneHeight - _sceneHeight) *
                  Curves.easeOutCubic.transform(reveal);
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
                          child: Text(title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xff25443d)))),
                      IconButton(
                          tooltip: context.choose('Skip animations', '跳过本次动画'),
                          onPressed: onSkip,
                          icon: const Icon(Icons.fast_forward_rounded)),
                    ])),
                SizedBox(
                    height: sceneHeight,
                    width: double.infinity,
                    child: Stack(fit: StackFit.expand, children: [
                      ExcludeSemantics(
                          excluding: finished && showResult,
                          child: Semantics(
                              image: true,
                              label:
                                  context.choose(task.title.$1, task.title.$2),
                              child: finished
                                  ? _SceneAmbient(
                                      kind: spec.ambientLoop,
                                      active: active && !reduce,
                                      speed: campusEventSpeedMultiplier(
                                          occurrence),
                                      builder: (phase, _, seconds, __) =>
                                          sceneDrawing(
                                        _resultStart,
                                        phase,
                                        reactionVariant,
                                        (seconds ?? 0) * 1000,
                                        null,
                                        null,
                                        eyes,
                                        seconds == null
                                            ? null
                                            : resultStartUs / 1000000 + seconds,
                                      ),
                                    )
                                  : RepaintBoundary(
                                      child: sceneDrawing(
                                      sceneProgress,
                                      null,
                                      reactionVariant,
                                      baseUs / 1000,
                                      null,
                                      null,
                                      eyes,
                                      elapsedUs / 1000000,
                                    )))),
                      if (finished && showResult)
                        _SceneResult(
                            key: const ValueKey('event-completion'),
                            task: task,
                            appearance: appearance,
                            reactionVariant: reactionVariant,
                            reward: reward,
                            scoreChange: scoreChange,
                            progress: resultProgress,
                            reduced: reduce)
                    ])),
                if (task.id.startsWith('classroom:') ||
                    campusWorkshopEditions.containsKey(task.id) ||
                    campusLocalOutings.containsKey(task.id))
                  Padding(
                      padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
                      child: Text(
                          context.choose(task.detail.$1, task.detail.$2),
                          style: const TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: Color(0xff374d55)))),
              ]));
        });
  }
}

class _SceneResult extends StatelessWidget {
  const _SceneResult(
      {super.key,
      required this.task,
      required this.appearance,
      required this.reactionVariant,
      required this.reward,
      required this.scoreChange,
      required this.progress,
      required this.reduced});
  final CampusTask task;
  final CampusAppearance appearance;
  final int reactionVariant;
  final String reward;
  final int? scoreChange;
  final double progress;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final location = eventSetting(task);
    final item = CampusItemArt.food(task.id) ??
        (location == CampusSetting.chicken ? CampusItemArt.chicken : null);
    final act = eventAct(task);
    final mood = _sceneMood(task.id, task.sceneSource, act);
    final resultFace = _sceneResultFace(mood, reactionVariant, scoreChange);
    if (location == CampusSetting.catLane && scoreChange == null) {
      final sceneReveal = ((progress - _resultStart) / .13).clamp(0.0, 1.0);
      final slide = reduced
          ? 0.0
          : -90 * (1 - Curves.easeOutCubic.transform(sceneReveal));
      return Align(
          alignment: Alignment.topCenter,
          child: Transform.translate(
              offset: Offset(slide, 0),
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
                                  fontSize: 12, color: Color(0xff385849))))))));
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
      CampusSetting.chicken ||
      CampusSetting.bayBistro ||
      CampusSetting.dining ||
      CampusSetting.trayReturn =>
        (Icons.restaurant_rounded, const Color(0xff985d40)),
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
      CampusSetting.tieredHall ||
      CampusSetting.seminarRoom ||
      CampusSetting.hybridForum ||
      CampusSetting.lecture =>
        (Icons.slideshow_outlined, _campusBlue),
      CampusSetting.computerClass ||
      CampusSetting.cubicles ||
      CampusSetting.digitalHub =>
        (Icons.desktop_windows_outlined, _campusBlue),
      CampusSetting.mediaClass || CampusSetting.screeningRoom => (
          Icons.movie_outlined,
          _campusGreen
        ),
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
    final ease = Curves.easeOutCubic.transform(reveal);
    final slide = reduced ? 0.0 : 92 * (1 - ease);
    final paper = Color.lerp(const Color(0xfffffbef), accent, .045)!;
    return Opacity(
        opacity: reduced ? 1 : (reveal * 2).clamp(0.0, 1.0),
        child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: paper.withAlpha(116)),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: LayoutBuilder(builder: (context, limits) {
                // Keep room for reward text on narrow result cards.
                final portraitSize = math.min(200.0, limits.maxWidth * .46);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Transform.translate(
                          offset: Offset(-slide, 0),
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  color: paper,
                                  border: Border(
                                      left:
                                          BorderSide(color: accent, width: 3)),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Color(0x33776248),
                                        blurRadius: 4,
                                        offset: Offset(1, 2))
                                  ]),
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 9, 10, 9),
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (item != null)
                                          CampusItemIcon(item,
                                              size: 18, color: accent)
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
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Color(
                                                            0xff304b40)))))
                                      ])))),
                    ),
                    const SizedBox(width: 9),
                    Transform.translate(
                      offset: Offset(slide, 0),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          SizedBox(
                            height: _resultSceneHeight,
                            width: portraitSize,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: MediaQuery(
                                data: MediaQuery.of(context).copyWith(
                                  disableAnimations: reduced ||
                                      MediaQuery.disableAnimationsOf(context),
                                ),
                                child: CampusHalfPortrait(
                                  size: portraitSize,
                                  resultHeight: portraitSize,
                                  appearance: appearance,
                                  interactive: false,
                                  baseFrame: appearance.frameFor(resultFace),
                                  variationFrames: [
                                    appearance.look.frameForMood(
                                      CampusPortraitMood.fromExpression(resultFace),
                                    ),
                                  ]),
                              ),
                            ),
                          ),
                          Positioned(
                              left: -15,
                              top: -8,
                              width: 40,
                              height: 34,
                              child: ExcludeSemantics(
                                  child: _CompletionFlourish(
                                      setting: location,
                                      act: act,
                                      accent: accent,
                                      progress: ((progress - _resultStart) /
                                              (1 - _resultStart))
                                          .clamp(0.0, 1.0),
                                      reduced: reduced))),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ]));
  }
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
  const CampusSceneStill(
      {super.key,
      required this.task,
      required this.run,
      required this.appearance});
  final CampusTask task;
  final CampusRun run;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final spec = campusSceneSpec(task);
    final authoredSpeaker = spec.speaker;
    final speaker = !spec.isSolo && authoredSpeaker != null
        ? campusDialogueSpeakerStyle(
            run, authoredSpeaker.$1, authoredSpeaker.$2)
        : null;
    return ExcludeSemantics(
        child: AspectRatio(
      key: ValueKey(speaker == null
          ? 'campus-scene-still-solo'
          : 'campus-scene-still-pair'),
      aspectRatio: 300 / 128,
      child: _SceneDrawing(
          task: task,
          spec: spec,
          npc: speaker,
          motion: CampusEntrance.meetAcross,
          appearance: appearance,
          companion: null,
          progress: .62),
    ));
  }
}

class _SceneDrawing extends StatefulWidget {
  const _SceneDrawing(
      {required this.motion,
      required this.npc,
      required this.spec,
      required this.task,
      required this.appearance,
      this.catCoat,
      this.timelineMilliseconds = 0,
      this.motionSpeed = 1,
      this.reactionVariant = 0,
      this.companion,
      this.scoreChange,
      this.resultExpression,
      this.resultBeat,
      this.ambientPhase,
      this.eyeTracks,
      this.eyeSeconds,
      this.ambientActor,
      this.actorReaction,
      this.orientationTravel,
      required this.progress});
  final CampusTask task;
  final CampusAmbientCatCoat? catCoat;
  final CampusAppearance appearance;
  final double timelineMilliseconds;
  final double motionSpeed;
  final int reactionVariant;
  final CampusSceneSpec spec;
  final double? ambientPhase;
  final _SpriteEyeTracks? eyeTracks;
  final double? eyeSeconds;
  final CampusActorPose? ambientActor;
  final _ActorReaction? actorReaction;
  final double? orientationTravel;
  final CampusNpcStyle? npc;
  final CampusCharacter? companion;
  final int? scoreChange;
  final CampusExpression? resultExpression;
  final CampusFaceBeat? resultBeat;
  final CampusEntrance? motion;
  final double progress;

  @override
  State<_SceneDrawing> createState() => _SceneDrawingState();
}

class _SceneDrawingState extends State<_SceneDrawing> {
  late final entrance = widget.motion ?? _nextCampusEntrance();
  final _travel = <_SpriteMotionIdentity, _SpriteTravel>{};
  String? _taskId;
  @override
  Widget build(BuildContext context) {
    if (_taskId != widget.task.id) {
      _travel.clear();
      _taskId = widget.task.id;
    }
    final bond = widget.task.id == 'contact'
        ? CampusBond.mentor
        : widget.task.contactBond;
    return CustomPaint(
      painter: _EventPainter(
        widget.spec,
        widget.task.id,
        campusSceneRegistry.containsKey(widget.task.id) &&
                widget.task.id != 'dateMeet'
            ? null
            : widget.task.sceneSource,
        widget.motion ?? entrance,
        widget.appearance.character,
        widget.companion,
        widget.progress,
        widget.npc,
        bond,
        widget.appearance.look,
        widget.scoreChange,
        widget.reactionVariant,
        widget.timelineMilliseconds,
        widget.ambientPhase,
        widget.resultExpression,
        widget.ambientActor,
        widget.actorReaction,
        _travel,
        widget.motionSpeed,
        widget.spec.lighting,
        widget.catCoat,
        widget.resultBeat,
        widget.eyeTracks,
        widget.eyeSeconds,
        widget.orientationTravel,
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
  // Pass 1: match active seed-assigned / renamed classmate names first (unique per seed).
  for (final id in campusPeers.keys) {
    if (matches(campusPeerName(run, id))) {
      return campusPersonStyle(run, 'peer:$id');
    }
  }
  // Every identity assigned in this run must win before authored catalog
  // names. Otherwise a renamed roommate or crush can collide with a canonical
  // peer name and silently render the wrong actor.
  for (final id in campusRecurringContacts.keys) {
    if (matches(run.classmateName(id))) {
      return campusPersonStyle(run, 'contact-$id');
    }
  }
  for (final id in {...run.crushIds, ...CampusClassmateRoster.crushSlots}) {
    if (matches(run.classmateName(id))) {
      final canonical = CampusClassmateRoster.normalizeCrushId(id);
      return campusPersonStyle(run, 'contact-$canonical');
    }
  }
  // Authored dialogue may retain the catalog name even when this run assigns
  // the peer a localized or seed-specific display name.
  for (final entry in campusPeers.entries) {
    if (matches(entry.value.name)) {
      return campusPersonStyle(run, 'peer:${entry.key}');
    }
  }
  for (final course in <String>{...run.enrolledCourseIds, ...run.courses}) {
    final name = run.instructor(course);
    final key = 'professor:${name.$2}';
    if (matches(name) || matches(run.contactDisplayName(key, name))) {
      return campusPersonStyle(run, key);
    }
  }
  for (final name in run.professorEncounters.values) {
    final key = 'professor:${name.$2}';
    if (matches(name) || matches(run.contactDisplayName(key, name))) {
      return campusPersonStyle(run, key);
    }
  }
  final speaker = normalize(nameEn);
  if (RegExp(r'^(prof(?:essor)?\b|research mentor\b|instructor\b)')
      .hasMatch(speaker)) {
    return campusPersonStyle(run, 'professor:${nameZh.trim()}');
  }
  if (RegExp(r'^(ta\b|teaching assistant\b)').hasMatch(speaker)) {
    return campusPersonStyle(run, 'ta:$speaker');
  }
  return campusPersonStyle(
      run, 'speaker:${speaker.isNotEmpty ? speaker : normalize(nameZh)}');
}

CampusExpression _sceneResultFace(
    _SceneMood mood, int variant, int? scoreChange) {
  if ((scoreChange ?? 0) < 0) return CampusExpression.resignedSmile;
  return switch (mood) {
    _SceneMood.playful => variant == 1
        ? CampusExpression.challengingLaugh
        : CampusExpression.challengingSmile,
    _SceneMood.cheerful =>
      variant == 0 ? CampusExpression.happyLaugh : CampusExpression.triumphant,
    _SceneMood.gentle =>
      variant == 0 ? CampusExpression.smile : CampusExpression.challengingSmile,
  };
}

CampusSpriteExpression _conversationFace(String tag) {
  final key = tag.toLowerCase();
  final expression = switch (key) {
    _ when key.contains('risk') || key.contains('pressure') =>
      CampusExpression.angry,
    _ when key.contains('surprise') => CampusExpression.surprised,
    _ when key.contains('tired') || key.contains('rest') =>
      CampusExpression.tired,
    _
        when const ['cheer', 'bond', 'social', 'warm', 'romance']
            .any(key.contains) =>
      CampusExpression.smile,
    _ => CampusExpression.neutral,
  };
  return spriteExpressionFor(expression);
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

class _ContactSpritePainter extends CustomPainter
    with _CampusBrushes, _CampusPersonSprite {
  _ContactSpritePainter(
      {required this.bond,
      required this.style,
      required this.facingLeft,
      required this.character,
      CampusSpriteExpression? expression})
      : expression = expression ?? CampusSpriteExpression.smile;

  final CampusBond bond;
  final CampusNpcStyle? style;
  final bool facingLeft;
  final CampusCharacter character;
  final CampusSpriteExpression expression;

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
  CampusSpriteExpression spriteExpression(bool companion) => expression;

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
  bool spriteBlink(bool companion) => false;
  CampusSpriteExpression spriteExpression(bool companion) =>
      CampusSpriteExpression.calm;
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

class _EventPainter extends CustomPainter
    with _CampusBrushes, _CampusPersonSprite {
  _EventPainter(
    this.spec,
    this.id,
    this.source,
    this.entrance,
    this.character,
    this.companion,
    this.progress,
    this.npcStyle,
    this.bond,
    this.playerLook,
    this.scoreChange,
    this.reactionVariant,
    this.timelineMilliseconds,
    this.sceneAmbientPhase,
    this.resultExpression,
    this.ambientActor,
    this.actorReaction,
    this.spriteTravel,
    this.spriteMotionSpeed, [
    this.sceneLighting = CampusSceneLighting.daylight,
    this.catCoat,
    this.resultBeat,
    this.eyeTracks,
    this.eyeSeconds,
    this.orientationTravel,
  ]);
  @override
  final _SpriteEyeTracks? eyeTracks;

  final double? eyeSeconds;
  final double? orientationTravel;

  @override
  double? get eyeTime =>
      eyeSeconds ??
      (sceneAmbientPhase == null ? null : timelineMilliseconds / 1000);

  final CampusFaceBeat? resultBeat;
  int paintedActorCount = 0;
  int paintedNonPlayerCount = 0;
  int paintedResolvedPartnerCount = 0;

  @override
  void recordSpriteActor(
      {required bool friend,
      CampusNpcStyle? actorStyle,
      CampusNpcStyle? crowdStyle}) {
    paintedActorCount++;
    if (friend || actorStyle != null || crowdStyle != null) {
      paintedNonPlayerCount++;
    }
    if (friend && actorStyle == null && crowdStyle == null) {
      paintedResolvedPartnerCount++;
    }
  }

  final CampusSceneLighting sceneLighting;
  final CampusAmbientCatCoat? catCoat;
  final CampusExpression? resultExpression;
  @override
  final CampusActorPose? ambientActor;
  @override
  final _ActorReaction? actorReaction;
  @override
  CampusSpriteExpression? get settledPlayerFace =>
      progress >= _resultStart && resultExpression != null
          ? spriteExpressionFor(resultExpression!)
          : null;
  @override
  CampusSpriteExpression? get settledCompanionFace => progress < _resultStart
      ? null
      : resultBeat != null
          ? campusCompanionResultFace(resultBeat!, reactionVariant)
          : resultExpression != null
              ? spriteExpressionFor(resultExpression!)
              : null;
  @override
  final CampusPortraitLook playerLook;
  final int? scoreChange;
  final int reactionVariant;
  final double timelineMilliseconds;
  @override
  final CampusNpcStyle? npcStyle;
  @override
  final double? sceneAmbientPhase;
  @override
  bool get hasScenePartner =>
      !spec.isSolo && (npcStyle != null || companion != null);
  final CampusBond? bond;
  final CampusCharacter? companion;
  @override
  final Map<_SpriteMotionIdentity, _SpriteTravel> spriteTravel;
  @override
  final double spriteMotionSpeed;
  @override
  double get spriteLoopSeconds => spec.ambientLoop.milliseconds / 1000;
  @override
  double? get spriteMotionSeconds =>
      sceneAmbientPhase != null ? timelineMilliseconds / 1000 : eyeSeconds;

  double castSeconds(int slot) =>
      campusActorBeatSeconds(timelineMilliseconds / 1000, slot,
          speed: spriteMotionSpeed);

  double castPhase(double phase, int slot) =>
      (phase -
          slot *
              campusActorBeatGapSeconds *
              spriteMotionSpeed /
              spriteLoopSeconds) %
      1;

  final CampusSceneSpec spec;
  EventAct get act => spec.act;
  final CampusEntrance entrance;
  CampusSetting get setting => spec.setting;
  final String id;
  final String? source;
  bool get isDiceThesisScene => id == 'diceThesis' || source == 'diceThesis';
  final CampusCharacter character;
  final double progress;
  @override
  double? get eventMicroTime =>
      progress < _resultStart ? progress / _resultStart : null;
  @override
  int get eventMicroVariant =>
      id.codeUnits.fold<int>(0, (sum, code) => sum + code) % 3;
  @override
  int get _crowdSeed => _castHash(id) ^ (npcStyle?.code ?? 0);
  @override
  bool get showSpriteBags => switch (setting) {
        CampusSetting.pool ||
        CampusSetting.track ||
        CampusSetting.badmintonHall ||
        CampusSetting.sportsLawn ||
        CampusSetting.bayBikePath =>
          false,
        _ => switch (act) {
            EventAct.meal ||
            EventAct.music ||
            EventAct.laundry ||
            EventAct.repair =>
              progress < campusEntranceEnd,
            _ => true,
          },
      };

  CampusSpriteExpression finishFace(bool companion) {
    if (companion && settledCompanionFace != null) return settledCompanionFace!;
    final mood = _sceneMood(id, source, act);
    if (!companion) {
      return spriteExpressionFor(
          _sceneResultFace(mood, reactionVariant, scoreChange));
    }
    final variant = (reactionVariant + 1) % 3;
    return switch (mood) {
      _SceneMood.playful || _SceneMood.cheerful => switch (variant) {
          0 => CampusSpriteExpression.squeeze,
          1 => CampusSpriteExpression.grin,
          _ => CampusSpriteExpression.smile,
        },
      _SceneMood.gentle => CampusSpriteExpression.smile,
    };
  }

  @override
  double mouthArticulation(bool companion, CampusSpriteExpression face) {
    if (timelineMilliseconds <= 0 || progress >= _resultStart) return 0;
    // Quiet smiles and reactions hold their mouth shape. Only a speaker
    // articulates; bite animation still runs in the sprite itself.
    if (face != CampusSpriteExpression.talk) return 0;
    final elapsed = sceneAmbientPhase != null
        ? timelineMilliseconds
        : timelineMilliseconds * (progress / _resultStart).clamp(0.0, 1.0);
    final phase = campusActorBeatSeconds(elapsed / 1000, companion ? 1 : 0,
        speed: spriteMotionSpeed);
    if (phase < 0) return 0;
    final syllable = (phase * 3.0) % 1;
    return math.sin(math.pi * syllable) * .78;
  }

  @override
  bool spriteBlink(bool companion) {
    if (sceneAmbientPhase != null) {
      final cycle = (timelineMilliseconds +
              (companion ? 1340 : 720) +
              reactionVariant * 251) %
          3380;
      return cycle >= 2350 && cycle < 2460;
    }
    if (timelineMilliseconds == 0 || progress >= _resultStart) return false;
    final offset = reactionVariant * .026 + (companion ? .065 : 0);
    final sinceBlink = (progress - .27 - offset) * timelineMilliseconds;
    if (sinceBlink >= 0 && sinceBlink < 105) return true;
    final sinceSecond = (progress - .54 - offset / 2) * timelineMilliseconds;
    return timelineMilliseconds >= 3000 && sinceSecond >= 0 && sinceSecond < 90;
  }

  @override
  CampusSpriteExpression spriteExpression(bool companion) {
    if (!companion) {
      if (settledPlayerFace case final face?) return face;
    }
    if (sceneAmbientPhase case final ambient?) {
      if (progress >= _resultStart) return finishFace(companion);
      final age = castSeconds(companion ? 1 : 0);
      if (age < 0) return CampusSpriteExpression.calm;
      return campusLiveSceneFace(
          spec.activity, castPhase(ambient, companion ? 1 : 0),
          variant: reactionVariant,
          companion: companion,
          timelineMilliseconds: age * 1000,
          preStaggered: true);
    }
    if (progress < campusEntranceEnd) return CampusSpriteExpression.calm;
    final beat =
        (progress - campusEntranceEnd) / (_resultStart - campusEntranceEnd);
    if (beat >= .78) return finishFace(companion);
    final accentAt = companion ? .56 : .29;
    if (beat >= accentAt && beat < accentAt + .13) {
      final mood = _sceneMood(id, source, act);
      return switch ((reactionVariant + (companion ? 1 : 0)) % 3) {
        0 => CampusSpriteExpression.surprise,
        1 => mood == _SceneMood.gentle
            ? CampusSpriteExpression.smile
            : CampusSpriteExpression.grin,
        _ => mood == _SceneMood.playful
            ? CampusSpriteExpression.smirk
            : CampusSpriteExpression.bright,
      };
    }
    return switch (act) {
      EventAct.chat || EventAct.talk => companion == (beat >= .45)
          ? CampusSpriteExpression.talk
          : CampusSpriteExpression.smile,
      EventAct.date ||
      EventAct.music ||
      EventAct.meal =>
        CampusSpriteExpression.smile,
      EventAct.cat || EventAct.hunt => beat < .30
          ? CampusSpriteExpression.surprise
          : CampusSpriteExpression.smile,
      EventAct.game => companion || beat < .40
          ? CampusSpriteExpression.smile
          : CampusSpriteExpression.smirk,
      EventAct.lab ||
      EventAct.repair ||
      EventAct.homework ||
      EventAct.readRiddle ||
      EventAct.laundry =>
        beat < .28
            ? CampusSpriteExpression.calm
            : beat < .48 && (reactionVariant + (companion ? 1 : 0)).isEven
                ? CampusSpriteExpression.tired
                : beat < .65
                    ? CampusSpriteExpression.bright
                    : CampusSpriteExpression.smile,
      EventAct.walk => CampusSpriteExpression.smile,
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

  void _drawSwimmers(Canvas c, double t) {
    // One continuous lane. The only clip is the horizontal waterline plus
    // the scene's actual edges; the locomotion rig must not replace our x.
    for (final friend in [if (hasScenePartner) true, false]) {
      final principalRight = switch (id) {
        'swim' => false,
        'poolSwim' => true,
        _ => entrance.walkDirection > 0,
      };
      final right = friend ? !principalRight : principalRight;
      final moving = sceneAmbientPhase != null && t < _resultStart;
      final x = moving
          ? campusSwimLaneX(timelineMilliseconds / 1000,
              period: spriteLoopSeconds,
              right: right,
              companion: friend,
              speed: spriteMotionSpeed)
          : (right ? 174.0 : 122.0);
      final y = friend ? 99.0 : 119.0;
      final seconds = castSeconds(friend ? 1 : 0);
      final stroke = moving ? math.sin(seconds * 8) : 0.0;
      c.save();
      c.clipRect(Rect.fromLTRB(0, y - 43, 300, y + .25));
      runner(c, Offset(x, y + 25 + stroke), friend, right, 0, false,
          friend ? companion ?? character : character,
          bond: bond,
          castFriend: friend && companion != null,
          lockPosition: true,
          paintGroundShadow: false,
          frontHand: Offset(8 + stroke, -26.5 - stroke - stroke.abs()));
      c.restore();
      final sign = right ? 1.0 : -1.0;
      c.save();
      c.clipRect(const Rect.fromLTRB(0, 79, 300, 141));
      line(c, x - sign * 13, y + 1, x - sign * 23, y + 2,
          const Color(0xffdcf2ec), 1.4);
      c.restore();
    }
  }

  final _bubbleActors = <Rect>[];
  final _sceneBubbles = <(Rect, bool, String, double)>[];
  late Matrix4 _bubbleSceneInverse;

  Rect _bubbleBounds(Canvas c, Rect local) => MatrixUtils.transformRect(
        _bubbleSceneInverse.clone()
          ..multiply(Matrix4.fromFloat64List(c.getTransform())),
        local,
      );

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    _bubbleActors.clear();
    _sceneBubbles.clear();
    _paintScene(c, size);
    if (_sceneBubbles.isEmpty) return;
    final scale = math.min(size.width / 300, size.height / 128);
    c.save();
    c.clipRect(Offset.zero & size);
    c.translate(
        (size.width - 300 * scale) / 2, (size.height - 128 * scale) / 2);
    c.scale(scale);
    c.translate(0, -34);
    c.clipRect(const Rect.fromLTWH(0, 34, 300, 128));
    final occupied = [..._bubbleActors];
    for (final (actor, right, mark, opacity) in _sceneBubbles) {
      final center = campusStoryBubbleCenter(actor, occupied, right: right);
      if (center == null) continue;
      _drawActorBubble(c, center, actor.center.dx, mark, opacity);
      occupied.add(_storyBubbleBounds(center));
    }
    c.restore();
  }

  void _paintScene(Canvas c, Size size) {
    beginSpriteEyeFrame();
    beginSpriteMotionFrame();
    paintedActorCount = 0;
    paintedNonPlayerCount = 0;
    paintedResolvedPartnerCount = 0;
    final t = progress, end = t >= _resultStart;
    final wave = math.sin(t * math.pi * 8);
    // Keep heads, props and the catch in view on narrow and wide layouts.
    c.save();
    c.clipRect(Offset.zero & size);
    final scale = math.min(size.width / 300, size.height / 128);
    final margin = switch (sceneLighting) {
      CampusSceneLighting.midnight => const Color(0xff263854),
      CampusSceneLighting.evening => const Color(0xffe6d4c0),
      _ when setting == CampusSetting.gallery => const Color(0xfff3dfbd),
      _ => const Color(0xffeee3d0),
    };
    box(c, 0, 0, size.width, size.height, 0, margin);
    c.translate(
        (size.width - 300 * scale) / 2, (size.height - 128 * scale) / 2);
    c.scale(scale);
    c.translate(0, -34);
    _bubbleSceneInverse =
        Matrix4.inverted(Matrix4.fromFloat64List(c.getTransform()));
    if (_drawEndingBackdrop(c)) {
      c.restore();
      return;
    }
    // Scenery may bleed past its horizon, but never into the letterbox.
    c.clipRect(const Rect.fromLTWH(0, 34, 300, 128));
    if (_drawCourseFieldTrip(c, t)) {
      c.restore();
      return;
    }
    if (_drawDkuOrientation(c, t) ||
        _drawDkuPhotoEvent(c, t) ||
        _drawPhotoAcademicEvent(c, t)) {
      c.restore();
      return;
    }
    if (_drawAnchorExpansion(c, t)) {
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    if (id == 'rest' && setting == CampusSetting.dorm) {
      _drawReturnToDorm(c);
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    drawSetting(c, setting, t);
    _drawTimedEnvironment(c);
    if (setting == CampusSetting.theatre &&
        spec.activity == CampusSceneActivity.audience) {
      _drawSeatingEntrance(c, sceneAmbientPhase ?? 0);
      c.restore();
      return;
    }
    if (id == 'ev_sleepless_friday' ||
        id == 'lateNightMicStream' ||
        source == 'lateNightMicStream') {
      _drawLateNightDm(c);
      // Park the unused mic at the desk corner; the phone is the scene beat.
      box(c, 143, 128, 8, 2, 1, const Color(0xff52616e));
      line(c, 147, 128, 147, 123, const Color(0xff52616e), 1);
      oval(c, 147, 122, 4.8, 3.8, const Color(0xff7e8e9b));
      c.restore();
      return;
    }
    if (id == 'podcastLive' || source == 'podcastLive') {
      _drawCompactRecordingStation(c);
      c.restore();
      return;
    }
    if (isDiceThesisScene) {
      _fixedMahjong(c, sceneAmbientPhase ?? t, tabletopRpg: true);
      c.restore();
      return;
    }
    if (id == 'boardLost') {
      _drawMissingSkateboard(c);
      c.restore();
      return;
    }
    if (id == 'dryer') {
      _drawDampHoodie(c);
      c.restore();
      return;
    }
    if (id == 'ev_midnight_dm' && spec.activity == CampusSceneActivity.phone) {
      _drawLateNightDm(c);
      c.restore();
      return;
    }
    if (setting == CampusSetting.dining &&
        spec.activity == CampusSceneActivity.microwave) {
      _drawCounterMicrowave(c, sceneAmbientPhase ?? (t / _resultStart));
      c.restore();
      return;
    }
    // Pickups are physical-location actions, never shared scenery props.
    if (spec.activity == CampusSceneActivity.pickup) {
      switch (setting) {
        case CampusSetting.trayReturn:
          _drawTrayReturn(c, (t / _resultStart).clamp(0.0, 1.0));
        case CampusSetting.deliveryLocker:
          _drawPickupCabinetWithInset(c, t);
        default:
          throw StateError(
              'Pickup scene "$id" has incompatible setting $setting');
      }
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    if (setting == CampusSetting.academicWaterCourt) {
      _drawAbWaterCourtCast(c);
      c.restore();
      return;
    }
    if (spec.activity == CampusSceneActivity.viewPhoto &&
        (setting == CampusSetting.gallery ||
            _isPhotographyWorkshop(id, source))) {
      _drawFoldingGalleryVisit(c);
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    if (_drawV3Scene(c, t) ||
        _drawLocationRevamp(c, t) ||
        drawResearchSceneProps(c, t) ||
        drawSpecificStoryScene(c, t) ||
        drawSpecificPhoneScene(c, t) ||
        drawStoryActionFix(c, t) ||
        drawOnlineMeetingScene(c, t) ||
        drawTutoringArrivalScene(c, t) ||
        drawLakeSceneFix(c, t) ||
        drawAdditionalStoryAction(c, t)) {
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    if (id == 'mock' && spec.activity == CampusSceneActivity.interview) {
      _drawSeatedMockInterview(c, t);
      c.restore();
      return;
    }
    if (setting == CampusSetting.clubroom &&
        (spec.activity == CampusSceneActivity.perform ||
            spec.activity == CampusSceneActivity.soundcheck)) {
      _drawLoopingRoomSoundcheck(c, t);
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    if (spec.activity == CampusSceneActivity.jog ||
        setting == CampusSetting.track) {
      _drawOneWayTrackRun(c);
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    if (spec.activity == CampusSceneActivity.ride) {
      _drawOneWayBayRide(c);
      _drawAmbientCat(c);
      c.restore();
      return;
    }
    _drawAmbientDetail(c);
    void finishScene() {
      _drawActivityAccent(c);
      _drawAmbientCat(c);
      c.restore();
    }

    final phase = (t / _resultStart).clamp(0.0, 1.0);
    if (id == 'relationship:zhou:dating') {
      _drawCafeRelationshipDate(c, phase);
      finishScene();
      return;
    }
    if (id == 'dateMeet' && source == 'teachBack' ||
        id == 'amcs_counterexample') {
      c.save();
      c.translate(0, -16);
      _drawRollingWhiteboardScene(c, phase);
      c.restore();
      runner(c, const Offset(79, 150), false, true, 0, false, character);
      runner(c, const Offset(222, 150), true, false, 0, false,
          companion ?? character,
          gesture: 2 + wave * 2);
      finishScene();
      return;
    }
    if (setting == CampusSetting.biologyLab ||
        setting == CampusSetting.physicsLab ||
        setting == CampusSetting.materialsLab) {
      runner(c, const Offset(88, 148), false, true, 0, false, character);
      runner(c, const Offset(220, 127), true, false, 0, false,
          companion ?? character,
          gesture: 3 + phase * 2);
      switch (setting) {
        case CampusSetting.biologyLab:
          _biologyLabAction(c, phase);
        case CampusSetting.physicsLab:
          _physicsLabAction(c, phase);
        case CampusSetting.materialsLab:
          _materialsSemAction(c, phase);
        default:
          break;
      }
      finishScene();
      return;
    }
    if (spec.activity == CampusSceneActivity.catMeet &&
        setting == CampusSetting.computerClass) {
      _drawKeyboardCat(c, phase);
      finishScene();
      return;
    }
    if (setting == CampusSetting.garden &&
        (id == 'sortRush' || id == 'commonsMaze')) {
      _drawGardenSearch(c, phase);
      finishScene();
      return;
    }
    if (setting == CampusSetting.pool && act == EventAct.walk) {
      _drawSwimmers(c, t);
      finishScene();
      return;
    }
    if (setting == CampusSetting.badmintonHall &&
        (id.startsWith('classroom:') || id.startsWith('weekly_class:'))) {
      final beat = (math.sin(t * 12) + 1) / 2;
      for (final other in [false, if (hasScenePartner) true]) {
        final x = other ? 205.0 : 95.0, side = other ? -1.0 : 1.0;
        runner(c, Offset(x, 141), other, !other, 0, false, character,
            gesture: beat * 3);
        line(c, x + side * 8, 123 - beat * 3, x + side * 16, 116 - beat * 3,
            _ink, 1.3);
        outline(
            c,
            Path()
              ..addOval(Rect.fromCenter(
                  center: Offset(x + side * 18, 113 - beat * 3),
                  width: 8,
                  height: 12)),
            _campusBlue,
            1.2);
      }
      dot(c, 111 + beat * 78, 108 - 19 * math.sin(beat * math.pi), 1.6,
          const Color(0xfffff4db));
      finishScene();
      return;
    }
    if (id.startsWith('classroom:') || id.startsWith('weekly_class:')) {
      final phase = (t / _resultStart).clamp(0.0, 1.0);
      final point = 3 + 3 * math.sin(phase * math.pi * 4);
      final lecturer = companion ?? character;
      final leftPodium = setting == CampusSetting.tieredHall;
      if (leftPodium) {
        // Tiered hall has the podium at front-left (x=33) and student desk on the right.
        runner(c, const Offset(36, 126), true, true, 0, false, lecturer,
            gesture: point);
        box(c, 45.5, 109 - point, 4, 2, 1, const Color(0xff3f515e));
        box(c, 186, 135, 23, 5, 2, const Color(0xff9a745e));
        for (final x in [188.0, 205.0]) {
          line(c, x, 140, x, 149, _ink, 2);
        }
        runner(c, const Offset(197, 145), false, false, 0, false, character,
            seated: true);
        box(c, 150, 124, 38, 4, 1, const Color(0xffb58a66));
        for (final x in [153.0, 183.0]) {
          line(c, x, 128, x, 149, const Color(0xff856751), 2);
        }
        box(c, 165, 122, 17, 2, 0, const Color(0xfff8eed1));
      } else {
        box(c, 76, 135, 23, 5, 2, const Color(0xff9a745e));
        for (final x in [78.0, 95.0]) {
          line(c, x, 140, x, 149, _ink, 2);
        }
        runner(c, const Offset(87, 145), false, true, 0, false, character,
            seated: true);
        runner(c, const Offset(220, 127), true, false, 0, false, lecturer,
            gesture: point);
        if (setting == CampusSetting.teachingLab) {
          // The demonstration equipment sits on the instructor's bench.
          box(c, 167, 114, 41, 3, 1, const Color(0xff5d756f));
          for (final x in [170.0, 202.0]) {
            line(c, x, 117, x, 132, _ink, 1.8);
          }
          if (id.endsWith('BIOL110')) {
            line(c, 181, 112, 187, 98, _ink, 2.7);
            line(c, 184, 97, 192, 101, _ink, 3.2);
            box(c, 178, 112, 15, 2, 1, _ink);
            box(c, 180, 106, 10, 2, .5, _ink);
          } else {
            fill(
                c,
                Path()
                  ..moveTo(182, 101)
                  ..lineTo(187, 101)
                  ..lineTo(187, 105)
                  ..lineTo(192, 113)
                  ..lineTo(177, 113)
                  ..lineTo(182, 105)
                  ..close(),
                const Color(0xffc1d9db));
            box(
                c,
                180,
                110,
                9,
                2,
                1,
                Color.lerp(
                    const Color(0xffc3d9da), const Color(0xffdf99ab), t)!);
          }
        }
        // A short slide clicker stays in the lecturer's hand.
        if (setting != CampusSetting.teachingLab) {
          box(c, 208.5, 110 - point, 4, 2, 1, const Color(0xff3f515e));
        }
        box(c, 98, 124, 38, 4, 1, const Color(0xffb58a66));
        for (final x in [101.0, 131.0]) {
          line(c, x, 128, x, 149, const Color(0xff856751), 2);
        }
        box(c, 104, 122, 17, 2, 0, const Color(0xfff8eed1));
      }
      finishScene();
      return;
    }
    final chase = spec.interaction;
    if (chase != null) {
      _drawWalkingInteraction(c, chase, (t / _resultStart).clamp(0.0, 1.0));
      finishScene();
      return;
    }
    if (_drawEventActivity(c, t)) {
      finishScene();
      return;
    }
    // Unscripted walks and conversations use the scenery's walkable floor.
    final floor = campusFloorFor(setting);
    final walking = act == EventAct.walk;
    if (walking && sceneAmbientPhase != null && !end) {
      final right = entrance.walkDirection > 0;
      for (final other in [if (hasScenePartner) true, false]) {
        final phase = castPhase(sceneAmbientPhase ?? 0, other ? 1 : 0);
        final from = other ? 58.0 : 92.0;
        final to = other ? 203.0 : 244.0;
        final walk = campusWalkingLoopPose(phase,
            from: right ? from : to, to: right ? to : from);
        runner(c, Offset(walk.x, other ? 137 : 147), other, walk.right,
            walk.stride, false, other ? companion ?? character : character,
            castFriend: other && companion != null, lockPosition: true);
      }
      finishScene();
      return;
    }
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

    for (final other in [if (hasScenePartner) true, false]) {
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
    finishScene();
  }

  @override
  bool shouldRepaint(_EventPainter old) =>
      progress != old.progress ||
      spec != old.spec ||
      sceneAmbientPhase != old.sceneAmbientPhase ||
      sceneLighting != old.sceneLighting ||
      catCoat != old.catCoat ||
      ambientActor != old.ambientActor ||
      actorReaction != old.actorReaction ||
      entrance != old.entrance ||
      npcStyle != old.npcStyle ||
      source != old.source ||
      act != old.act ||
      setting != old.setting ||
      bond != old.bond ||
      character != old.character ||
      companion != old.companion ||
      playerLook != old.playerLook ||
      reactionVariant != old.reactionVariant ||
      timelineMilliseconds != old.timelineMilliseconds ||
      scoreChange != old.scoreChange ||
      resultExpression != old.resultExpression ||
      resultBeat != old.resultBeat ||
      orientationTravel != old.orientationTravel ||
      id != old.id;
}
