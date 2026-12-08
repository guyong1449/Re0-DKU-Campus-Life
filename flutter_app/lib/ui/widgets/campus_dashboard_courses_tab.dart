part of '../campus_pages.dart';

extension _DashboardCoursesController on _CampusRoguelikeDashboardState {
  void _startCourseEditor() {
    if (_busy || !run.canEditCurrentCourses) return;
    _openCourses();
    _updateDashboard(() => _editingCourses = true);
  }

  Future<void> _saveCourses(List<String> courseIds) async {
    final requiredSelection = _courseSelectionRequired;
    if (!requiredSelection &&
        (!_editingCourses || !run.canEditCurrentCourses)) {
      return;
    }
    final save = widget.onCourses;
    if (save == null) {
      _updateDashboard(() {
        run
          ..enrolledCourseIds = List.of(courseIds)
          ..counters.courseSelectionRequired = false;
        _editingCourses = false;
        if (requiredSelection) _selectedTab = CampusTab.campus;
      });
      return;
    }
    final saved = await save(courseIds);
    if (mounted && saved) {
      _updateDashboard(() {
        _editingCourses = false;
        if (requiredSelection && !_courseSelectionRequired) {
          _selectedTab = CampusTab.campus;
          _openWeeklyRoutineIntroOrClass();
        }
      });
    }
  }
}

class _DashboardCoursesTab extends StatelessWidget {
  const _DashboardCoursesTab({
    required this.run,
    required this.canClose,
    required this.busy,
    required this.editing,
    required this.selectionRequired,
    required this.onToggleEdit,
    required this.onSave,
  });

  final CampusRun run;
  final bool canClose, busy, editing, selectionRequired;
  final VoidCallback onToggleEdit;
  final Future<void> Function(List<String>) onSave;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (canClose)
            Material(
              key: const ValueKey('campus-course-page-header'),
              color: pageInk,
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Text(
                      'Course Schedule',
                      style: campusHeading.copyWith(fontSize: 17),
                    ),
                  ),
                ),
                if (run.canEditCurrentCourses)
                  TextButton.icon(
                    key: const ValueKey('campus-course-edit-toggle'),
                    onPressed: busy ? null : () => onToggleEdit(),
                    icon: Icon(editing ? Icons.close : Icons.edit_outlined,
                        size: 16),
                    label: Text(
                        editing ? context.choose('Cancel edits', '取消编辑') : ''),
                  ),
              ]),
            ),
          Expanded(child: _courseSelection()),
        ],
      );

  Widget _courseSelection() => CampusCourseSelectionPanel(
        key: ValueKey((
          run.sessionIndex,
          run.majorId,
          run.enrolledCourseIds.join(','),
          selectionRequired,
          editing,
        )),
        run: run,
        allowEdits: editing && run.canEditCurrentCourses,
        majorId: run.majorId,
        sessionIndex: run.sessionIndex,
        initialCourseIds: run.enrolledCourseIds,
        onComplete: onSave,
      );
}
