import '../../domain/models/campus_run.dart';
import 'dart:io' show File;
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/engine/campus_portrait_reactions.dart';
import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../../domain/models/campus_relationship.dart';

import 'campus_actor_action_gestures.dart';
import 'campus_character_fx_palette.dart'
    show campusAppearanceFxTriad, drawCampusFxStar;
import 'campus_npc_style.dart';
import 'campus_scene_result.dart';
import 'campus_scene_timeline.dart';
import 'campus_sprite_expression.dart';

export 'campus_actor_action_gestures.dart'
    show campusSceneUsesAmbientLocomotion, campusSceneTaskGesture;
export 'campus_npc_style.dart'
    show CampusClassmateShirt, CampusNpcStyle, campusPersonStyle, campusSceneNpc;
export 'campus_sprite_expression.dart';

import 'scene/campus_actor_rig.dart';
import 'scene/campus_ambient_actor_motion.dart';
import 'scene/campus_canvas_brushes.dart';
import 'scene/campus_event_playback_timing.dart';
import 'scene/campus_glasses_outline.dart';
import 'scene/campus_live_scene_motion.dart';
import 'scene/campus_scene_character_poses.dart';
import 'scene/campus_scene_clock.dart';
import 'scene/campus_scene_door.dart';
import 'campus_scene_registry.dart';
import 'scene/campus_actor_placement.dart';
import 'scene/campus_scene_spec.dart';
import 'scene/campus_cue_placement.dart';
import 'scene/campus_scene_cue_art.dart';
import 'scene/campus_scene_cue_timing.dart';
import 'scene/campus_scene_palette.dart';
import 'scene/campus_scene_wardrobe.dart';
import 'scene/campus_sprite_palette.dart';
import 'scene/campus_walk_motion.dart';

export 'scene/campus_actor_placement.dart' hide nextCampusEntrance;
export 'scene/campus_scene_spec.dart';
export 'scene/campus_event_playback_timing.dart' hide campusSceneResultStart;
export 'scene/campus_ambient_actor_motion.dart'
    show
        CampusActorBounds,
        CampusActorPhase,
        CampusActorPose,
        campusHomeRoamBounds,
        CampusAmbientActorController;
export 'scene/campus_live_scene_motion.dart'
    show
        campusPavilionWalkPose,
        campusLiveScenePose,
        campusLiveForwardProgress,
        campusPhotographyWorkshopWalk,
        campusCompanionResultFace,
        campusTrackLaneY,
        campusSportLaneX,
        campusSwimLaneX,
        CampusClassroomCue,
        campusClassroomCue,
        campusRainDoorBlocking;
export 'scene/campus_scene_character_poses.dart'
    show
        campusWakeSpriteScale,
        campusDormArrival,
        CampusWakePose,
        campusWakePose,
        campusLiveSceneFace;
export 'scene/campus_cue_placement.dart' show campusFreeSceneCue;
export 'campus_scene_registry.dart';
export 'scene/campus_actor_rig.dart' show CampusHandPose, campusActorTravelStride;
export 'scene/campus_scene_cue_timing.dart';
export 'scene/campus_walk_motion.dart';

part 'campus_event_painter.dart';
part 'campus_scene_brushes.dart';
part 'campus_scene_shared_activity.dart';
part 'campus_person_sprite.dart';
part 'campus_sprite_wardrobe.dart';
part 'campus_event_sets.dart';
part 'campus_event_sets_interiors.dart';
part 'campus_event_sets_dining.dart';
part 'campus_event_sets_outdoors.dart';
part 'campus_event_sets_r101.dart';
part 'scene_registry/drawer_helpers.dart';
part 'scene_registry/authored_drawers.dart';
part 'campus_scene_live.dart';
part 'campus_learning_spaces.dart';
part 'campus_teaching_rooms.dart';
part 'campus_landmarks.dart';
part 'campus_venue_event_art.dart';
part 'campus_dku_photo_sets.dart';
part 'campus_academic_actions.dart';
part 'campus_dining_art.dart';
part 'campus_social_actions.dart';
part 'campus_daily_actions.dart';
part 'campus_piano_completion.dart';
part 'campus_choreography.dart';
part 'campus_ending_motion.dart';
part 'campus_mini_walk.dart';
part 'campus_ambient_actor.dart';
part 'campus_time_staging.dart';
part 'campus_additional_story.dart';
part 'campus_story_variant_art.dart';
part 'campus_story_specific_props.dart';
part 'campus_story_activity_props.dart';
part 'campus_story_phone_art.dart';
part 'campus_anchor_expansion_scenes.dart';
part 'campus_research_scene_props.dart';
part 'campus_if_story_beats.dart';
part 'campus_milestone_motion.dart';
part 'campus_if_scene_art.dart';
part 'campus_if_transit_art.dart';
part 'campus_featured_event_art.dart';
part 'campus_featured_food_and_fair_art.dart';
part 'campus_featured_study_and_research_art.dart';
part 'campus_featured_social_event_art.dart';
part 'campus_story_keyframes.dart';
part 'campus_scene_furniture.dart';
part 'campus_scene_running_path.dart';
part 'campus_familymart_oden_motion.dart';
part 'campus_story_screen_keyframes.dart';
part 'campus_story_interaction_keyframes.dart';

part 'campus_story_detail_props.dart';
part 'campus_scene_widgets.dart';
part 'campus_scene_preview_interaction.dart';
part 'campus_contact_avatar.dart';
part 'campus_learning_spaces_extended.dart';
part 'campus_scene_live_actions.dart';
part 'campus_scene_live_cues.dart';
part 'campus_dku_photo_events.dart';
part 'campus_person_sprite_face.dart';

EventAct eventAct(CampusTask task) => campusSceneSpec(task).act;

int _castHash(String text) => campusCastHash(text);

const _resultStart = campusSceneResultStart;
const _sceneHeight = 128.0;
const _resultSceneHeight = 194.0;

/// Standalone live ambient/settlement viewport used by dialogue & roguelike cards.
WeeklyClassBuff? _weeklyClassVisualChoice(String? id) {
  for (final choice in WeeklyClassBuff.values) {
    if (choice.choiceId == id) return choice;
  }
  return null;
}

int? _sceneResultMotionMilliseconds(CampusSceneSpec spec, String? choice) =>
    spec.resultMotionMilliseconds ??
    (_weeklyClassVisualChoice(choice)?.isSkip == true ? 2250 : null);

/// Duration of the settled scene motion at the current occurrence speed.
Duration campusSceneReplayDuration(
  CampusSceneSpec spec,
  String? choiceId,
  int occurrence,
) {
  final milliseconds = _sceneResultMotionMilliseconds(spec, choiceId) ?? 760;
  return Duration(
    milliseconds: (milliseconds / campusEventSpeedMultiplier(occurrence))
        .round(),
  );
}

typedef CampusScenePreviewLayers = ({
  CampusSetting backdropSetting,
  bool foregroundOnly,
  CampusSpriteExpression? playerFace,
  CampusSpriteExpression? partnerFace,
});

bool campusSceneOwnsBackdrop(String id, CampusSceneSpec spec) =>
    _resolveSceneDrawer(id, spec)?.$1 == _AuthoredBackdrop.venueSequence;

class CampusLiveEventViewport extends StatelessWidget {
  const CampusLiveEventViewport({
    super.key,
    required this.task,
    required this.appearance,
    this.scoreChange,
    this.companion,
    this.motion,
    this.npc,
    this.guest,
    this.resultExpression,
    this.resultBeat,
    this.settledChoiceId,
    this.run,
    this.variant,
    this.spec,
    this.active = true,
    this.solo = false,
    this.requirePairedCast = false,
    this.friendlyOpening = false,
    this.occurrence = 1,
    this.orientationTravel,
    this.playOnce = false,
    this.stopAtHighlight = 0.57,
    this.previewInteraction,
    this.previewLayers,
  });

  final CampusTask task;
  final int? scoreChange;
  final CampusAppearance appearance;
  final CampusCharacter? companion;
  final CampusEntrance? motion;
  final int occurrence;
  final CampusNpcStyle? npc;
  final CampusNpcStyle? guest;
  final bool active, solo;
  final bool requirePairedCast;
  final bool friendlyOpening;
  final CampusExpression? resultExpression;
  final CampusFaceBeat? resultBeat;
  final String? settledChoiceId;
  final CampusRun? run;
  final String? variant;
  final CampusSceneSpec? spec;
  final double? orientationTravel;
  final bool playOnce;
  final double stopAtHighlight;
  final CampusScenePreviewInteraction? previewInteraction;
  final CampusScenePreviewLayers? previewLayers;

  bool get settled =>
      resultExpression != null || resultBeat != null || settledChoiceId != null;

  @override
  Widget build(BuildContext context) {
    final spec = this.spec ??
        campusSceneSpec(task,
            run: run, choiceId: settledChoiceId, variant: variant);
    final catCoat =
        previewLayers != null && spec.activity == CampusSceneActivity.catMeet
            ? null
            : campusAmbientCatCoat(
                task.id, previewLayers?.backdropSetting ?? spec.setting, occurrence);
    final paired = !solo && !spec.isSolo;
    if (paired && requirePairedCast && npc == null && companion == null) {
      CampusFallbackPolicy.failMissingConfig('scene.cast', 'Missing resolved cast for campus scene ${task.id}');
    }
    final hasPartner = paired && (npc != null || companion != null);
    final flavor = (_castHash(task.id) + occurrence) % 3;
    final speed = campusEventSpeedMultiplier(occurrence);
    final choiceTravel = settledChoiceId != null && spec.loopsOnChoice;
    if (playOnce && !settled) {
      final targetSpan = stopAtHighlight.clamp(0.0, 1.0);
      final durationMs = ((spec.primaryMotionMilliseconds * targetSpan) / speed)
          .round()
          .clamp(400, 10000);
      final periodSec = spec.ambientLoop.period.inMilliseconds / 1000;
      return Semantics(
        image: true,
        label: context.choose(task.title.$1, task.title.$2),
        child: SizedBox(
          key: ValueKey(
              hasPartner ? 'campus-scene-cast-pair' : 'campus-scene-cast-solo'),
          height: orientationTravel == null ? _sceneHeight : double.infinity,
          width: double.infinity,
          child: RepaintBoundary(
            child: active
                ? CampusSceneClock(
                    key: ValueKey((task.id, occurrence, appearance.look, 'once')),
                    duration: Duration(milliseconds: durationMs),
                    builder: (u) {
                      final done = u >= 1.0;
                      final p = u * targetSpan;
                      final progress = campusEntranceEnd +
                          .01 +
                          p * (_resultStart - campusEntranceEnd - .02);
                      final elapsedMs = u * durationMs;
                      final phase = done
                          ? null
                          : ((elapsedMs / 1000) % periodSec) / periodSec;
                      return _SceneDrawing(
                        spec: spec,
                        motion: motion,
                        task: task,
                        appearance: appearance,
                        npc: hasPartner ? npc : null,
                        guest: hasPartner ? guest : null,
                        catCoat: catCoat,
                      previewLayers: previewLayers,
                        companion: hasPartner ? companion : null,
                        progress: progress,
                        ambientPhase: phase,
                        reactionVariant: flavor,
                        timelineMilliseconds: done ? 0 : elapsedMs,
                        motionSpeed: speed,
                        scoreChange: scoreChange,
                        resultExpression: resultExpression,
                        resultBeat: resultBeat,
                        orientationTravel: orientationTravel,
                        previewInteraction: previewInteraction,
                        friendlyOpening: friendlyOpening && !settled,
                      );
                    },
                  )
                : _SceneDrawing(
                    spec: spec,
                    motion: motion,
                    task: task,
                    appearance: appearance,
                    npc: hasPartner ? npc : null,
                    guest: hasPartner ? guest : null,
                    catCoat: catCoat,
                      previewLayers: previewLayers,
                    companion: hasPartner ? companion : null,
                    progress: campusEntranceEnd +
                        .01 +
                        targetSpan * (_resultStart - campusEntranceEnd - .02),
                    reactionVariant: flavor,
                    motionSpeed: speed,
                    scoreChange: scoreChange,
                    resultExpression: resultExpression,
                    resultBeat: resultBeat,
                    orientationTravel: orientationTravel,
                    previewInteraction: previewInteraction,
                    friendlyOpening: friendlyOpening && !settled,
                  ),
          ),
        ),
      );
    }
    return Semantics(
      image: true,
      label: context.choose(task.title.$1, task.title.$2),
      child: SizedBox(
        key: ValueKey(
            hasPartner ? 'campus-scene-cast-pair' : 'campus-scene-cast-solo'),
        height: orientationTravel == null ? _sceneHeight : double.infinity,
        width: double.infinity,
        child: _SceneAmbient(
          key: ValueKey((task.id, occurrence, appearance.look,
              choiceTravel ? settledChoiceId : null)),
          kind: spec.ambientLoop,
          active: active,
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
                                spec, seconds ?? 0) *
                            (_resultStart - campusEntranceEnd - .02)
                    : campusLiveScenePose(spec.playback, phase);
            Widget draw([_ActorReaction? reaction, double choicePhase = 1]) =>
                _SceneDrawing(
                  spec: spec,
                  motion: motion,
                  task: task,
                  appearance: appearance,
                  npc: hasPartner ? npc : null,
                  guest: hasPartner ? guest : null,
                  catCoat: catCoat,
                      previewLayers: previewLayers,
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
                  storyChoice: settledChoiceId == null
                      ? null
                      : (id: settledChoiceId!, phase: choicePhase),
                  ambientActor: actor,
                  actorReaction: reaction,
                  orientationTravel: orientationTravel,
                  previewInteraction: previewInteraction,
                  friendlyOpening: friendlyOpening && !settled,
                );
            if (settled) {
              final beat = resultBeat;
              if (!active) return draw();
              final choice = settledChoiceId;
              return CampusSceneClock(
                key: ValueKey(('scene-result-actor-motion', choice)),
                duration: campusSceneReplayDuration(spec, choice, occurrence),
                builder: (p) =>
                    draw(beat == null ? null : _actorReactionFor(beat, p), p),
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
      this.guest,
      this.live = false,
      this.resultExpression,
      this.resultBeat,
      this.settledChoiceId,
      this.run,
      this.variant,
      this.spec,
      this.active = true,
      this.solo = false,
      this.requirePairedCast = false,
      this.occurrence = 1,
      this.orientationTravel,
      required this.index,
      required this.total,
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
  final CampusNpcStyle? guest;
  final bool live, active, solo;
  final bool requirePairedCast;
  final CampusExpression? resultExpression;
  final CampusFaceBeat? resultBeat;
  final String? settledChoiceId;
  final CampusRun? run;
  final String? variant;
  bool get settled =>
      resultExpression != null || resultBeat != null || settledChoiceId != null;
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
        guest: guest,
        resultExpression: resultExpression,
        resultBeat: resultBeat,
        settledChoiceId: settledChoiceId,
        run: run,
        variant: variant,
        spec: this.spec,
        active: active,
        solo: solo,
        requirePairedCast: requirePairedCast,
        occurrence: occurrence,
        orientationTravel: orientationTravel,
      );
    }
    final spec = this.spec ??
        campusSceneSpec(task,
            run: run, choiceId: settledChoiceId, variant: variant);
    final paired = !solo && !spec.isSolo;
    if (paired && requirePairedCast && npc == null && companion == null) {
      CampusFallbackPolicy.failMissingConfig('scene.cast', 'Missing resolved cast for campus scene ${task.id}');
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
          guest: hasPartner ? guest : null,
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
          storyChoice: settledChoiceId == null
              ? null
              : (
                  id: settledChoiceId!,
                  phase: ((progress - _resultStart) / (1 - _resultStart))
                      .clamp(0.0, 1.0),
                ),
          ambientActor: actor,
          actorReaction: reaction,
        );
    final walking = spec.interaction;
    final milliseconds = walking == null ? 4400 : 7600;
    final baseUs = campusEventDuration(milliseconds, occurrence: occurrence)
        .inMicroseconds;
    final totalUs = campusEventTotalDuration(milliseconds,
            occurrence: occurrence)
        .inMicroseconds;
    final pauseUs = totalUs - baseUs;
    final actionEndUs = baseUs * _resultStart;
    final resultStartUs = actionEndUs + pauseUs;
    // Choose once per performance so a held frame keeps its expression.
    final reactionVariant =
        (_castHash('${task.id}:$index:${appearance.look.name}') + occurrence) %
            3;
    final showResult = reward.trim().isNotEmpty || scoreChange != null;
    return CampusEventPlayback<_SpriteEyeTracks>(
        createCache: () => {},
        key: ValueKey((task.id, index)),
        occurrence: occurrence,
        milliseconds: milliseconds,
        onEnd: onEnd,
        builder: (value, eyes) {
          final elapsedUs = value * totalUs;
          final finished = elapsedUs >= resultStartUs;
          final sceneProgress = math.min(elapsedUs, actionEndUs) / baseUs;
          final resultProgress = (elapsedUs - pauseUs) / baseUs;
          final reveal = !showResult
              ? 0.0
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
                                      active: active,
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
                        _sceneResult(
                            key: const ValueKey('event-completion'),
                            task: task,
                            appearance: appearance,
                            reactionVariant: reactionVariant,
                            reward: reward,
                            scoreChange: scoreChange,
                            progress: resultProgress)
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
