import '../../domain/engine/campus_weekly_class.dart';
import 'package:flutter/material.dart';

import '../../domain/engine/campus_approved_events.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/engine/campus_catalog.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';

const _groups = [
  ('Major & workshops', '专业与工坊'),
  ('Cross-major', '跨专业活动'),
  ('Seasons & festivals', '季节与风物'),
  ('Campus life', '校园日常'),
];

int _group(String id) {
  if (id.startsWith('festival:') || id.startsWith('legacyFestival:')) {
    return 2;
  }
  if (const {
    'acad:majorMixer',
    'acad:ecoHumanities',
    'outing:nyuQiantan',
    'outing:xjtluCup',
    'outing:wuhanCherry'
  }.contains(id)) {
    return 1;
  }
  return id.startsWith('outing:') ? 3 : 0;
}

class CampusFootprints extends StatelessWidget {
  const CampusFootprints(
      {super.key, required this.run, required this.appearance});
  final CampusRun run;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(context.choose('Campus Footprints', '校园足迹'), style: campusHeading),
      for (final (index, group) in _groups.indexed)
        _section(context, index, context.choose(group.$1, group.$2)),
    ]);
  }

  Widget _section(BuildContext context, int index, String label) {
    final all = [
      for (final event in [
        ...approvedCampusEvents,
        ...approvedLegacyFestivalEvents
      ])
        if (_group(event.id) == index)
          for (final key in event.sceneKeys) (event, key),
    ];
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
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      leading: const Icon(Icons.map_outlined, color: softInk),
      title: Text(label, style: campusHeading),
      subtitle: Text(
          '${seen.length + seenCourses.length} / ${all.length + courses.length}'),
      children: [
        if (seen.isEmpty && seenCourses.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(context.choose('No scenes yet', '还没有点亮场景')),
          ),
        for (final (event, key) in seen) _card(context, event, key),
        for (final course in seenCourses)
          _sceneCard(
              context,
              CampusTask(
                  'classroom:$course',
                  ('Weekly class · $course', '每周开场课 · $course'),
                  ('', ''),
                  'academic',
                  1,
                  1,
                  course: course),
              context.choose('Weekly class · $course', '每周开场课 · $course'),
              'footprint:weekly_class:$course'),
      ],
    );
  }

  Widget _card(BuildContext context, ApprovedCampusEvent event, String key) {
    final task = CampusTask(key, event.title, event.body, 'life', 1, 1,
        sceneSource: key);
    final title = context.choose(event.title.$1, event.title.$2);
    final caption =
        event.workshop ? '$title · ${event.sceneKeys.indexOf(key) + 1}' : title;
    return _sceneCard(context, task, caption, 'footprint:${event.id}:$key');
  }

  Widget _sceneCard(
      BuildContext context, CampusTask task, String caption, String key) {
    final spec = campusSceneSpec(task);
    final authoredSpeaker = spec.speaker;
    final speaker = !spec.isSolo && authoredSpeaker != null
        ? campusDialogueSpeakerStyle(
            run, authoredSpeaker.$1, authoredSpeaker.$2)
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: ValueKey(key),
        borderRadius: BorderRadius.circular(12),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            title: Text(caption),
            content: SingleChildScrollView(
                child: SizedBox(
              width: 380,
              child: CampusEventScene(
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
                reduced: MediaQuery.disableAnimationsOf(context),
                onEnd: () {},
                onSkip: () {},
              ),
            )),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.choose('Close', '关闭'))),
            ],
          ),
        ),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CampusSceneStill(
                  task: task, run: run, appearance: appearance)),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(caption)),
        ]),
      ),
    );
  }
}
