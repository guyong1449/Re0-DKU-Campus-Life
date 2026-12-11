import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_appearance.dart' show CampusCustomPortrait;
import '../campus_onboarding_flow.dart';
import '../language.dart';
import '../theme.dart';

class CampusDashboardCoursesTab extends StatefulWidget {
  const CampusDashboardCoursesTab({
    super.key,
    required this.run,
    required this.canClose,
    required this.busy,
    required this.editing,
    required this.selectionRequired,
    required this.onToggleEdit,
    required this.onSave,
    this.onSaveWithRoommate,
    this.onPickRoommateInCollection,
    this.onAssignInstructor,
    this.prereqTreeOpened = false,
    this.onPrereqTreeOpened,
  });

  final CampusRun run;
  final bool canClose, busy, editing, selectionRequired;
  final VoidCallback onToggleEdit;
  final Future<void> Function(List<String> courseIds) onSave;
  final Future<void> Function(
    List<String> courseIds, {
    String? roommateId,
    bool randomNewRoommate,
  })? onSaveWithRoommate;
  final void Function(Set<String> eligibleIds, ValueChanged<String> onSelected)? onPickRoommateInCollection;
  final Future<bool> Function(
    String courseId,
    String? professorName, {
    CampusCustomPortrait? packPortrait,
  })? onAssignInstructor;
  final bool prereqTreeOpened;
  final VoidCallback? onPrereqTreeOpened;

  @override
  State<CampusDashboardCoursesTab> createState() =>
      _CampusDashboardCoursesTabState();
}

class _CampusDashboardCoursesTabState extends State<CampusDashboardCoursesTab> {
  bool _saving = false;

  bool get _allowEdits => widget.editing && widget.run.canEditCurrentCourses;

  Future<void> _saveCourses(
    List<String> courseIds, {
    String? roommateId,
    bool randomNewRoommate = false,
  }) async {
    setState(() => _saving = true);
    try {
      final saveWithRoommate = widget.onSaveWithRoommate;
      if (saveWithRoommate != null) {
        await saveWithRoommate(
          courseIds,
          roommateId: roommateId,
          randomNewRoommate: randomNewRoommate,
        );
      } else {
        await widget.onSave(courseIds);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _cancelEdit() {
    if (!_saving) widget.onToggleEdit();
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (widget.canClose)
            Material(
              key: const ValueKey('campus-course-page-header'),
              color: pageInk,
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Text(
                      context.choose('Course Schedule', '课表'),
                      style: campusHeading.copyWith(fontSize: 17),
                    ),
                  ),
                ),
                if (_allowEdits && !widget.selectionRequired)
                  TextButton(
                    key: const ValueKey('campus-course-cancel-edit'),
                    onPressed: widget.busy || _saving ? null : _cancelEdit,
                    child: Text(context.choose('Cancel', '取消')),
                  ),
              ]),
            ),
          Expanded(child: _courseSelection()),
        ],
      );

  Widget _courseSelection() {
    final run = widget.run;
    return CampusCourseSelectionPanel(
      key: ValueKey((
        run.sessionIndex,
        run.majorId,
        run.enrolledCourseIds.join(','),
        widget.selectionRequired,
        _allowEdits,
      )),
      run: run,
      allowEdits: _allowEdits,
      majorId: run.majorId,
      sessionIndex: run.sessionIndex,
      initialCourseIds: run.enrolledCourseIds,
      prereqTreeOpened: widget.prereqTreeOpened,
      onPrereqTreeOpened: widget.onPrereqTreeOpened,
      onAssignInstructor: widget.onAssignInstructor,
      onComplete: _saveCourses,
      onCompleteWithRoommate: _saveCourses,
      onPickRoommateInCollection: widget.onPickRoommateInCollection,
    );
  }
}
