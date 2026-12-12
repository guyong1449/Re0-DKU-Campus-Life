part of 'campus_event_scene.dart';

Widget _sceneResult({
  required Key key,
  required CampusTask task,
  required CampusAppearance appearance,
  required int reactionVariant,
  required String reward,
  required int? scoreChange,
  required double progress,
}) =>
    CampusSceneResult(
      key: key,
      task: task,
      appearance: appearance,
      reward: reward,
      scoreChange: scoreChange,
      progress: progress,
      resultStart: _resultStart,
      resultSceneHeight: _resultSceneHeight,
      classroomAccent: _campusBlue,
      mediaAccent: _campusGreen,
      resolveFace: (act) => _sceneResultFace(
        _sceneMood(task.id, task.sceneSource, act),
        reactionVariant,
        scoreChange,
      ),
    );

CampusCharacter? campusPeerCharacter(String who) {
  return switch (who) {
    'maya' => CampusCharacter.bubblegum,
    'he' => CampusCharacter.tan,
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
      required this.appearance,
      this.npc,
      this.guest,
      this.spec,
      this.settledChoiceId});
  final CampusTask task;
  final CampusRun run;
  final CampusAppearance appearance;
  final CampusNpcStyle? npc;
  final CampusNpcStyle? guest;
  final CampusSceneSpec? spec;
  final String? settledChoiceId;

  @override
  Widget build(BuildContext context) {
    final spec =
        this.spec ?? campusSceneSpec(task, run: run, choiceId: settledChoiceId);
    final speaker = !spec.isSolo
        ? (npc ??
            (spec.visualContactId != null
                ? campusPersonStyle(run, spec.visualContactId!)
                : CampusFallbackPolicy.failMissingConfig(
                    'scene_still',
                    'Non-solo CampusSceneStill for "${task.id}" requires resolved npc or spec.visualContactId.',
                  )))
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
          guest: speaker == null ? null : guest,
          motion: CampusEntrance.meetAcross,
          appearance: appearance,
          companion: null,
          progress: settledChoiceId == null ? .62 : _resultStart,
          storyChoice: settledChoiceId == null
              ? null
              : (id: settledChoiceId!, phase: .52)),
    ));
  }
}

/// Draws the shared campus setting behind independently animated actors.
class CampusSceneBackdrop extends StatelessWidget {
  const CampusSceneBackdrop({super.key, required this.spec});

  final CampusSceneSpec spec;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: 300,
            height: 128,
            child: _SceneDrawing(
              spec: spec,
              task: const CampusTask(
                'lounge_backdrop',
                ('', ''),
                ('', ''),
                'academic',
                0,
                0,
              ),
              appearance: const CampusAppearance(),
              npc: null,
              motion: CampusEntrance.leftTogether,
              progress: 0,
              settingOnly: true,
            ),
          ),
        ),
      );
}

class _SceneDrawing extends StatefulWidget {
  const _SceneDrawing(
      {required this.motion,
      required this.npc,
      required this.spec,
      required this.task,
      required this.appearance,
      this.guest,
      this.catCoat,
      this.timelineMilliseconds = 0,
      this.motionSpeed = 1,
      this.reactionVariant = 0,
      this.companion,
      this.scoreChange,
      this.resultExpression,
      this.resultBeat,
      this.storyChoice,
      this.ambientPhase,
      this.eyeTracks,
      this.eyeSeconds,
      this.ambientActor,
      this.actorReaction,
      this.orientationTravel,
      this.previewInteraction,
      this.friendlyOpening = false,
      this.settingOnly = false,
      this.previewLayers,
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
  final CampusScenePreviewInteraction? previewInteraction;
  final bool friendlyOpening;
  final bool settingOnly;
  final CampusScenePreviewLayers? previewLayers;
  final CampusNpcStyle? npc;
  final CampusNpcStyle? guest;
  final CampusCharacter? companion;
  final int? scoreChange;
  final CampusExpression? resultExpression;
  final CampusFaceBeat? resultBeat;
  final ({String id, double phase})? storyChoice;
  final CampusEntrance? motion;
  final double progress;

  @override
  State<_SceneDrawing> createState() => _SceneDrawingState();
}

class _SceneDrawingState extends State<_SceneDrawing> {
  late final entrance = widget.motion ?? nextCampusEntrance();
  final _travel = <_SpriteMotionIdentity, _SpriteTravel>{};
  (String, String?, CampusSceneSpec)? _motionKey;
  (String, CampusPortraitLook, CampusSpriteCustomization?, CampusNpcStyle?, CampusCharacter?, bool, Color?)?
      _wardrobeKey;
  late CampusSceneWardrobe _wardrobe;

  @override
  Widget build(BuildContext context) {
    final look = widget.appearance.look;
    final customSprite = widget.appearance.effectiveSprite;
    final motionKey = (widget.task.visualKey, widget.task.sceneSource, widget.spec);
    final partner = widget.previewInteraction == null
        ? widget.npc?.avoidingPlayerLook(look) : widget.npc;
    final hasPartner =
        !widget.spec.isSolo && (partner != null || widget.companion != null);
    final wardrobeKey = (widget.task.visualKey, look, customSprite, partner, widget.companion,
        hasPartner, widget.spec.matchingUniformShirt);
    if (_motionKey != motionKey || _wardrobeKey != wardrobeKey) {
      _travel.clear();
      _motionKey = motionKey;
    }
    // A choice can change the lens, playback or blocking, not what the actors
    // are already wearing. Keep existing crowd reservations across that cut.
    if (_wardrobeKey != wardrobeKey) {
      _wardrobeKey = wardrobeKey;
      _wardrobe = CampusSceneWardrobe(
        player: customSprite?.shirtColorHex != null
            ? Color(customSprite!.shirtColorHex!)
            : _sceneActorShirt(look, null),
        partner: hasPartner
            ? _sceneActorShirt(
                partner?.portrait ??
                    CampusAppearance(
                      character: widget.companion ??
                          CampusCharacter.values[
                              partner!.code.abs() %
                                  CampusCharacter.values.length],
                    ).look,
                partner,
              )
            : null,
        alternatives: _sceneShirtAlternatives,
        matchingUniformShirt: widget.spec.matchingUniformShirt,
      );
    }
    final bond = widget.task.id == 'contact'
        ? CampusBond.mentor
        : widget.task.contactBond;
    return CustomPaint(
      painter: _EventPainter(
        widget.spec,
        widget.task.visualKey,
        campusSceneRegistry.containsKey(widget.task.visualKey)
            ? null
            : widget.task.sceneSource,
        widget.motion ?? entrance,
        widget.appearance.character,
        widget.companion,
        widget.progress,
        partner,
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
        _wardrobe,
        widget.motionSpeed,
        widget.spec.lighting,
        widget.catCoat,
        widget.resultBeat,
        widget.eyeTracks,
        widget.eyeSeconds,
        widget.orientationTravel,
        widget.storyChoice,
        context.isChinese,
        customSprite,
        widget.previewInteraction,
        widget.friendlyOpening,
        widget.settingOnly,
        widget.previewLayers,
        widget.guest,
      ),
    );
  }
}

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
      variant == 0 ? CampusExpression.smile : CampusExpression.happySmile,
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

