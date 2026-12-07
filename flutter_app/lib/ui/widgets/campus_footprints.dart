import '../../domain/engine/campus_weekly_class.dart';
import 'package:flutter/material.dart';

import '../../domain/engine/campus_approved_events.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/engine/campus_catalog.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';

const _groups = <(String, String, IconData, Color)>[
  ('Major & workshops', '专业与工坊', Icons.school_outlined, seafoam),
  ('Cross-major', '跨专业活动', Icons.hub_outlined, sky),
  ('Seasons & festivals', '季节与风物', Icons.local_florist_outlined, alert),
  ('Campus life', '校园日常', Icons.park_outlined, actionLifeAccent),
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
    List<(ApprovedCampusEvent, String)> all,
    List<(ApprovedCampusEvent, String)> seen,
    Iterable<String> seenCourses,
    int totalCount,
  }) _groupData(int index) {
    final all = [
      for (final event in [
        ...approvedCampusEvents,
        ...approvedLegacyFestivalEvents
      ])
        if (_group(event.id) == index)
          for (final key in event.sceneKeys) (event, key),
    ];
    final seenVisuals = <(CampusSetting, CampusSceneActivity)>{};
    final seen = <(ApprovedCampusEvent, String)>[];
    for (final (event, key) in all) {
      if (run.sceneSeenCount(event.workshop ? key : event.id) <= 0) continue;
      final task = CampusTask(
          key, event.title, event.bodyFor(run), 'life', 1, 1,
          sceneSource: key);
      final spec = campusSceneSpec(task);
      if (seenVisuals.add((spec.setting, spec.activity))) {
        seen.add((event, key));
      }
    }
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
    return (
      all: all,
      seen: seen,
      seenCourses: seenCourses,
      totalCount: all.length + courses.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedGroup case final idx?) {
      final group = _groups[idx];
      final label = context.choose(group.$1, group.$2);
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
                label: Text(context.choose('Back', '返回')),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: campusHeading,
                ),
              ),
              Text(
                '${data.seen.length + data.seenCourses.length} / ${data.totalCount}',
                style: const TextStyle(
                  color: softInk,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (data.seen.isEmpty && data.seenCourses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                context.choose('No scenes yet', '还没有点亮场景'),
                style: const TextStyle(color: softInk),
              ),
            ),
          for (final (event, key) in data.seen) _card(context, event, key),
          for (final course in data.seenCourses)
            _sceneCard(
              context,
              CampusTask(
                'classroom:$course',
                ('Weekly class · $course', '每周开场课 · $course'),
                ('', ''),
                'academic',
                1,
                1,
                course: course,
              ),
              context.choose('Weekly class · $course', '每周开场课 · $course'),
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
        Text(context.choose('Campus Footprints', '校园足迹'),
            style: campusHeading),
        const SizedBox(height: 10),
        for (final (index, group) in _groups.indexed)
          Builder(builder: (context) {
            final label = context.choose(group.$1, group.$2);
            final data = _groupData(index);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: panelInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: cardLine),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('campus-footprints-group-$index'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selectedGroup = index),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: group.$4, width: 3.5),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(group.$3, color: group.$4, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: campusHeading),
                              const SizedBox(height: 2),
                              Text(
                                '${data.seen.length + data.seenCourses.length} / ${data.totalCount}',
                                style: const TextStyle(
                                    color: softInk, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: softInk),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
  Widget _card(BuildContext context, ApprovedCampusEvent event, String key) {
    final (nameEn, nameZh) = event.title;
    final task = CampusTask(key, (nameEn, nameZh), event.bodyFor(run), 'life', 1, 1,
        sceneSource: key);
    final title = context.choose(nameEn, nameZh);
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
