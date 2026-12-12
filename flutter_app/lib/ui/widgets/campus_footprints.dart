import '../../domain/engine/campus_weekly_class.dart';
import '../../domain/engine/campus_portrait_reactions.dart' show CampusFaceBeat;
import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_dialogue_catalog.dart'
    show campusRegularDialogueScene;
import '../../domain/engine/campus_fallback_policy.dart';

import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_dialogue.dart';
import '../language.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/engine/campus_catalog.dart';
import '../theme.dart';
import 'campus_event_scene.dart';
import 'campus_event_contact.dart';

const _groups = <({String title, IconData icon, Color accent})>[
  (title: 'Major & Workshops', icon: Icons.school_outlined, accent: seafoam),
  (title: 'Cross-Major Events', icon: Icons.hub_outlined, accent: sky),
  (
    title: 'Seasons & Festivals',
    icon: Icons.local_florist_outlined,
    accent: alert
  ),
  (title: 'Campus Life', icon: Icons.park_outlined, accent: actionLifeAccent),
];

int _group(String id) {
  if (id.startsWith('festival:')) {
    return 2;
  }
  if (const {
    'acad:majorMixer',
    'acad:ecoHumanities',
    'outing:nyuQiantan',
    'outing:xjtluCup',
  }.contains(id)) {
    return 1;
  }
  return id.startsWith('outing:') ? 3 : 0;
}

class CampusFootprints extends StatefulWidget {
  const CampusFootprints(
      {super.key, required this.run, required this.appearance});
  final CampusRun run;
  final CampusAppearance appearance;

  @override
  State<CampusFootprints> createState() => _CampusFootprintsState();
}

class _CampusFootprintsState extends State<CampusFootprints> {
  int? _selectedGroup;

  CampusRun get run => widget.run;
  CampusAppearance get appearance => widget.appearance;

  ({
    List<(ScheduledCampusStory, String)> all,
    List<(ScheduledCampusStory, String)> seen,
    Iterable<String> seenCourses,
    List<CampusSceneReplay> replays,
    int totalCount,
  }) _groupData(int index) {
    final all = [
      for (final event in approvedCampusEvents)
        if (_group(event.id) == index)
          for (final key in event.sceneKeys) (event, key),
    ];
    // Two stories can share a location and motion without sharing a scene.
    final seen = [
      for (final (event, key) in all)
        if (run.sceneSeenCount(event.workshop ? key : event.id) > 0)
          (event, key),
    ];
    final courses = index == 0
        ? {
            ...run.enrolledCourseIds,
            for (final k in run.roguelikeCounters.keys)
              if (k.startsWith(
                  'sceneSeen:${CampusWeeklyClassEngine.scenePrefix}'))
                k.substring(
                    'sceneSeen:${CampusWeeklyClassEngine.scenePrefix}'.length),
          }
        : <String>{};
    final seenCourses = courses.where((course) =>
        run.sceneSeenCount(CampusWeeklyClassEngine.sceneKey(course)) > 0);
    final replays = index == 3 ? run.sceneReplays.values.toList() : <CampusSceneReplay>[];
    return (
      all: all,
      replays: replays,
      seen: seen,
      seenCourses: seenCourses,
      totalCount: all.length + courses.length + replays.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedGroup case final idx?) {
      final group = _groups[idx];
      final data = _groupData(idx);
      return Column(
        key: ValueKey('campus-footprints-page-$idx'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          Row(
            children: [
              TextButton.icon(
                key: const ValueKey('campus-footprints-back'),
                onPressed: () => setState(() => _selectedGroup = null),
                style: TextButton.styleFrom(
                  foregroundColor: seafoam,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(0, 34),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 17),
                label: const Text('Back'),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  group.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: campusHeading,
                ),
              ),
              Text(
                '${data.seen.length + data.seenCourses.length + data.replays.length} / ${data.totalCount}',
                style: const TextStyle(
                  color: softInk,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final (event, key) in data.seen) _card(context, event, key),
          for (final replay in data.replays)
            _sceneCard(
              context,
              CampusTask(_replayVisualKey(replay), replay.title, ('', ''), 'life', 0, 0),
              context.choose(replay.title.$1, replay.title.$2),
              'footprint:replay:${replay.key}',
              replay: replay,
            ),
          for (final course in data.seenCourses)
            _sceneCard(
              context,
              CampusTask(
                'classroom:$course',
                ('Weekly class · $course', 'Weekly class · $course'),
                ('', ''),
                'academic',
                1,
                1,
                course: course,
              ),
              'Weekly class · $course',
              'footprint:weekly_class:$course',
            ),
        ],
      );
    }

    return Column(
      key: const ValueKey('campus-footprints-overview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        const Text('Campus Visits', style: campusHeading),
        const SizedBox(height: 10),
        for (final (index, group) in _groups.indexed)
          Builder(builder: (context) {
            final data = _groupData(index);
            return CampusAccentCard(
              accent: group.accent,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 12),
              inkWellKey: ValueKey('campus-footprints-group-$index'),
              onTap: () => setState(() => _selectedGroup = index),
              child: Row(
                children: [
                  Icon(group.icon, color: group.accent, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(group.title, style: campusHeading),
                        const SizedBox(height: 2),
                        Text(
                          '${data.seen.length + data.seenCourses.length + data.replays.length} / ${data.totalCount}',
                          style: const TextStyle(
                              color: softInk, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: softInk),
                ],
              ),
            );
          }),
      ],
    );
  }

  DialogueScene? _replayDialogue(CampusSceneReplay replay) {
    final opening = replay.sceneKey;
    final story = campusEventRegistry.byId[opening] ??
        approvedCampusEvents.where((event) =>
            replay.choiceId.startsWith('${event.id}:') &&
            event.sceneKeys.contains(opening)).firstOrNull;
    return story?.dialogueFor(run) ?? campusRegularDialogueScene(opening);
  }

  String _replayVisualKey(CampusSceneReplay replay) {
    final dialogue = _replayDialogue(replay);
    return (dialogue == null
            ? null
            : campusOutcomeSceneKeyForChoice(dialogue, replay.choiceId)) ??
        replay.sceneKey;
  }

  Widget _card(BuildContext context, ScheduledCampusStory event, String key) {
    final title = event.title.$1;
    final task = CampusTask(
        key, (title, title), event.bodyFor(run), 'life', 1, 1,
        sceneSource: key);
    final caption =
        event.workshop ? '$title · ${event.sceneKeys.indexOf(key) + 1}' : title;
    return _sceneCard(context, task, caption, 'footprint:${event.id}:$key',
        story: event);
  }

  Widget _sceneCard(
      BuildContext context, CampusTask task, String caption, String key,
      {ScheduledCampusStory? story, CampusSceneReplay? replay}) {
    final spec = campusSceneSpec(task,
        variant: replay?.variant, choiceId: replay?.choiceId);
    final instructor = task.course == null ? null : run.instructor(task.course!);
    final contact = story != null
        ? campusResolveStoryCast(run, story.dialogueFor(run), story.cast,
            isSolo: spec.isSolo)
        : instructor == null
            ? null
            : campusContactById(run, 'professor:${instructor.$2}',
                fallbackName: instructor);
    final replayDialogue = replay == null ? null : _replayDialogue(replay);
    final resolvedStyleKey = replay?.styleKey ??
        spec.visualContactId ??
        contact?.styleKey ??
        (replayDialogue == null || spec.isSolo
            ? null
            : campusAuthoredEventContact(run, replayDialogue, spec.speaker)
                ?.styleKey);
    if (replay != null && !spec.isSolo && resolvedStyleKey == null) {
      CampusFallbackPolicy.failMissingConfig(
        'footprints',
        'Non-solo footprint replay "${task.id}" has no resolved replay/contact/spec cast.',
      );
    }
    final speaker = spec.isSolo
        ? null
        : resolvedStyleKey != null
            ? campusPersonStyle(run, resolvedStyleKey)
            : CampusFallbackPolicy.failMissingConfig(
                'footprints',
                'Non-solo footprint scene "${task.id}" has no resolved replay/contact/spec cast.',
              );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: ValueKey(key),
        borderRadius: BorderRadius.circular(12),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => KeyedSubtree(
            key: ValueKey('footprint-dialog-$key'),
            // Inherit active app locale so canvas scenes respect Chinese mode.
            child: AlertDialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              title: Text(caption),
              content: SingleChildScrollView(
                  child: SizedBox(
                width: 380,
                 child: replay != null
                     ? CampusLiveEventViewport(
                         task: task,
                         appearance: appearance,
                         spec: spec,
                         npc: speaker,
                         settledChoiceId: replay.choiceId,
                          occurrence: replay.occurrence,
                          resultExpression: replay.expression,
                          resultBeat: switch (replay.outcome) {
                            CampusReplayOutcome.success => CampusFaceBeat.success,
                            CampusReplayOutcome.nearMiss => CampusFaceBeat.nearMiss,
                            CampusReplayOutcome.miss => CampusFaceBeat.miss,
                            null => null,
                          },
                         requirePairedCast: !spec.isSolo,
                       )
                     : CampusEventScene(
                   task: task,
                  title: caption,
                  reward: '',
                  appearance: appearance,
                  spec: spec,
                  npc: speaker,
                  requirePairedCast: !spec.isSolo,
                  index: 0,
                  total: 0,
                  live: true,
                  onEnd: () {},
                  onSkip: () {},
                ),
              )),
              actions: [
                if (replay?.feedback case (final en, final zh))
                  if (en.isNotEmpty || zh.isNotEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(context.choose(en, zh)),
                    ),
                TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(CampusTerms.close)),
              ],
            ),
          ),
        ),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CampusSceneStill(
                  task: task, run: run, appearance: appearance, npc: speaker,
                   spec: spec, settledChoiceId: replay?.choiceId)),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(caption)),
        ]),
      ),
    );
  }
}
