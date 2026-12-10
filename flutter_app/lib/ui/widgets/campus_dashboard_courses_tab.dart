import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../campus_onboarding_flow.dart';
import '../language.dart';
import '../theme.dart';

class CampusDashboardCoursesTab extends StatelessWidget {
  const CampusDashboardCoursesTab({
    super.key,
    required this.run,
    required this.canClose,
    required this.busy,
    required this.editing,
    required this.selectionRequired,
    required this.onToggleEdit,
    required this.onSave,
    this.prereqTreeOpened = false,
    this.onPrereqTreeOpened,
  });

  final CampusRun run;
  final bool canClose, busy, editing, selectionRequired;
  final VoidCallback onToggleEdit;
  final Future<void> Function(List<String>) onSave;
  final bool prereqTreeOpened;
  final VoidCallback? onPrereqTreeOpened;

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
        allowEdits: false,
        majorId: run.majorId,
        sessionIndex: run.sessionIndex,
        initialCourseIds: run.enrolledCourseIds,
        prereqTreeOpened: prereqTreeOpened,
        onPrereqTreeOpened: onPrereqTreeOpened,
        onComplete: onSave,
      );
}
