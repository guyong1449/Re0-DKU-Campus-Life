part of '../campus_roguelike_dashboard.dart';

extension _DashboardCoursesController on _CampusRoguelikeDashboardState {
  void _startCourseEditor() {
    if (_busy || !run.canEditCurrentCourses) return;
    _openCourses();
    _updateDashboard(() => _chromeSession.editingCourses = true);
  }

  Future<void> _saveCourses(List<String> courseIds) async {
    final requiredSelection = _courseSelectionRequired;
    if (!requiredSelection &&
        (!_chromeSession.editingCourses || !run.canEditCurrentCourses)) {
      return;
    }
    final save = widget.onCourses;
    if (save == null) {
      _updateDashboard(() {
        run
          ..enrolledCourseIds = List.of(courseIds)
          ..counters.courseSelectionRequired = false;
        _chromeSession.editingCourses = false;
        if (requiredSelection) _chromeSession.selectedTab = CampusTab.campus;
      });
      return;
    }
    final saved = await save(courseIds);
    if (mounted && saved) {
      _updateDashboard(() {
        _chromeSession.editingCourses = false;
        if (requiredSelection && !_courseSelectionRequired) {
          _chromeSession.selectedTab = CampusTab.campus;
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
                      context.choose('Course Schedule', '课表'),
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
                    editing
                        ? context.choose('Cancel edits', '取消编辑')
                        : context.choose('Edit courses', '调整课表')),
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
