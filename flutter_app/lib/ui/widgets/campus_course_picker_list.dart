import 'package:flutter/material.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import 'campus_course_toolbar.dart';
import '../campus_tree.dart';
import '../language.dart';
import '../theme.dart';

const campusCourseFilterIds = <String>[
  'all',
  'major',
  'general',
  'natural_applied',
  'social_sciences',
  'arts_humanities',
];

bool campusCourseMatchesFilter(
  String courseId,
  String filterId,
  String majorId,
) {
  return switch (filterId) {
    'major' => {
        ...majorPack(majorId).coreCourseIds,
        ...majorPack(majorId).electiveCourseIds,
      }.contains(courseId),
    'general' => sharedGeneralCourseIds.contains(courseId),
    'natural_applied' ||
    'social_sciences' ||
    'arts_humanities' =>
      courseIdsForDivision(filterId).contains(courseId),
    _ => true,
  };
}

String campusCourseFilterLabel(BuildContext context, String filterId) =>
    switch (filterId) {
      'major' => context.choose('Major', '本专业'),
      'general' => context.choose('General', '通识课'),
      'natural_applied' => context.choose('Natural & Applied', '自然与应用'),
      'social_sciences' => context.choose('Social Sciences', '社会科学'),
      'arts_humanities' => context.choose('Arts & Humanities', '艺术与人文'),
      _ => context.choose('All', '全部'),
    };

String campusCourseGateSummary(BuildContext context, List<CourseGate> gates) {
  String coursesFor(GateKind kind) {
    final matching = gates.where((gate) => gate.kind == kind).toList();
    return matching
        .map((gate) {
          final ids = gate.ids.where(campusCourseCatalog.containsKey).toList();
          final codes = ids.map(courseCode).join(' or ');
          return matching.length > 1 && ids.length > 1 ? '($codes)' : codes;
        })
        .where((text) => text.isNotEmpty)
        .join(' + ');
  }

  final before = coursesFor(GateKind.before);
  final together = coursesFor(GateKind.together);
  final excluded = coursesFor(GateKind.excluded);
  return [
    if (before.isNotEmpty) 'Pre: $before',
    if (together.isNotEmpty) 'Pre/Co: $together',
    if (excluded.isNotEmpty) 'Credit conflict: $excluded',
    for (final gate in gates.where((gate) => gate.kind == GateKind.year))
      'Year ${gate.year}+',
  ].join(' · ');
}

class CampusCoursePickerList extends StatelessWidget {
  const CampusCoursePickerList({
    super.key,
    required this.majorId,
    required this.sessionIndex,
    required this.visibleCourses,
    required this.selectedCourses,
    required this.gatesForCourse,
    required this.showFilters,
    required this.selectedFilter,
    required this.onQueryChanged,
    required this.onFilterChanged,
    required this.onSelectionChanged,
    required this.searchFieldKey,
    required this.filterKeyPrefix,
    required this.courseKeyPrefix,
    this.query = '',
    this.onResetFilters,
    this.editable = true,
    this.isCourseCompleted,
    this.styledCards = false,
    this.onInspectCourse,
    this.instructorLabelForCourse,
    this.onAssignInstructor,
    this.filterIds = campusCourseFilterIds,
  });

  final String majorId;
  final int sessionIndex;
  final List<String> visibleCourses;
  final Set<String> selectedCourses;
  final List<CourseGate> Function(String courseId) gatesForCourse;
  final bool Function(String courseId)? isCourseCompleted;
  final bool showFilters;
  final String selectedFilter;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback? onResetFilters;
  final ValueChanged<Set<String>> onSelectionChanged;
  final Key searchFieldKey;
  final String filterKeyPrefix;
  final String courseKeyPrefix;
  final bool editable;
  final bool styledCards;
  final ValueChanged<String>? onInspectCourse;
  final String? Function(String courseId)? instructorLabelForCourse;
  final ValueChanged<String>? onAssignInstructor;
  final List<String> filterIds;

  bool get _hasActiveFilter =>
      selectedFilter != 'all' || query.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CampusCourseFilterPanel(
          showFilters: showFilters,
          majorId: majorId,
          selectedFilter: selectedFilter,
          query: query,
          filterIds: filterIds,
          searchFieldKey: searchFieldKey,
          filterKeyPrefix: filterKeyPrefix,
          onQueryChanged: onQueryChanged,
          onFilterChanged: onFilterChanged,
          onResetFilters: onResetFilters,
        ),
        const SizedBox(height: 10),
        if (visibleCourses.isEmpty)
          CampusCourseEmptyState(
            hasActiveFilter: _hasActiveFilter,
            onResetFilters: onResetFilters,
          )
        else
          for (final id in visibleCourses) _buildCourseRow(context, id),
      ],
    );
  }

  Widget _buildCourseRow(BuildContext context, String id) {
    final gates = gatesForCourse(id);
    final selected = selectedCourses.contains(id);
    final completed = isCourseCompleted?.call(id) ?? false;
    final locked = !selected && (completed || gates.isNotEmpty);
    final next = campusCoursesAfterTap(selectedCourses, id, sessionIndex);
    final blockedByLimit = !selected &&
        !fitsCampusCourseLoad(
          next,
          sessionIndex: sessionIndex,
        );
    final enabled = editable && !locked && !blockedByLimit;
    void select() => onSelectionChanged(next);

    final profLabel = instructorLabelForCourse?.call(id);
    final canAssignProf = onAssignInstructor != null && !locked && !completed;
    final subtitleText = Text([
      '${courseCode(id)} · '
          '${formatCourseCredits(courseCredits(id))} '
          '${context.choose('credits', '学分')}',
      if (completed) context.choose('Completed', '已修完'),
      if (locked && gates.isNotEmpty) campusCourseGateSummary(context, gates),
      if (!locked && editable && blockedByLimit)
        context.choose('Exceeds the credit limit', '超过当前 Session 学分上限'),
    ].join('\n'));
    final Widget subtitle = !canAssignProf
        ? subtitleText
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              subtitleText,
              const SizedBox(height: 4),
              InkWell(
                key: ValueKey('${courseKeyPrefix}prof-$id'),
                onTap: () => onAssignInstructor!(id),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: panelLift,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: cardLine),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 13, color: softInk),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          profLabel != null && profLabel.isNotEmpty
                              ? profLabel
                              : context.choose('Assign prof', '指定教授'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: gameInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );

    if (!styledCards) {
      return Material(
        type: MaterialType.transparency,
        child: ListTile(
          key: ValueKey('$courseKeyPrefix$id'),
          enabled: enabled,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          onTap: enabled ? select : null,
          title: Text(
            context.choose(courseTitleEn(id), courseTitleZh(id)),
            style: campusHeading,
          ),
          subtitle: subtitle,
          trailing: locked
              ? const Icon(Icons.lock_outline_rounded)
              : Checkbox(
                  value: selected,
                  onChanged: enabled ? (_) => select() : null,
                ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: locked
            ? courseLockedFill
            : selected
                ? selectedCourseFill
                : surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected
                ? seafoam.withValues(alpha: .48)
                : locked
                    ? Colors.transparent
                    : borderSubtle,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: ValueKey('$courseKeyPrefix$id'),
          tileColor: Colors.transparent,
          contentPadding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
          onTap: enabled
              ? select
              : (locked || !editable) && onInspectCourse != null
                  ? () => onInspectCourse!(id)
                  : null,
          title: Text(
            context.choose(courseTitleEn(id), courseTitleZh(id)),
            style: campusHeading,
          ),
          subtitle: subtitle,
          trailing: locked
              ? const SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 19,
                      color: courseLockedInk,
                    ),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onInspectCourse != null)
                      IconButton(
                        onPressed: () => onInspectCourse!(id),
                        tooltip: context.choose('Course details', '课程详情'),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.info_outline_rounded, size: 19),
                      ),
                    if (editable)
                      Checkbox(
                        value: selected,
                        visualDensity: VisualDensity.compact,
                        onChanged: enabled ? (_) => select() : null,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
