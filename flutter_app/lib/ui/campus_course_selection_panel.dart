part of 'campus_onboarding_flow.dart';

bool _matchesCourseFilter(String courseId, String filterId, String majorId) =>
    campusCourseMatchesFilter(courseId, filterId, majorId);

List<String> _courseMapIds(String majorId) {
  if (majorId == 'undecided') {
    return {
      for (final pack in majorPacks.values)
        if (pack.id != 'undecided') ...pack.coreCourseIds,
      for (final pack in majorPacks.values)
        if (pack.id != 'undecided') ...pack.electiveCourseIds,
      ...sharedGeneralCourseIds,
    }.toList();
  }
  final pack = majorPack(majorId);
  return {
    ...pack.coreCourseIds,
    ...pack.electiveCourseIds,
    ...sharedGeneralCourseIds,
  }.toList();
}

class CampusCourseSelectionPanel extends StatefulWidget {
  const CampusCourseSelectionPanel({
    super.key,
    required this.run,
    required this.majorId,
    required this.sessionIndex,
    required this.initialCourseIds,
    required this.onComplete,
    this.allowEdits = false,
    this.prereqTreeOpened,
    this.onPrereqTreeOpened,
  });

  final CampusRun run;
  final bool allowEdits;
  final String majorId;
  final int sessionIndex;
  final List<String> initialCourseIds;
  final Future<void> Function(List<String> courseIds) onComplete;
  final bool? prereqTreeOpened;
  final VoidCallback? onPrereqTreeOpened;

  @override
  State<CampusCourseSelectionPanel> createState() =>
      _CampusCourseSelectionPanelState();
}

class _CampusCourseSelectionPanelState
    extends State<CampusCourseSelectionPanel> {
  late final Set<String> _selected = widget.initialCourseIds.toSet();
  var _busy = false;
  var _query = '';
  var _filter = 'all';
  var _showFilters = false;
  var _localPrereqTreeOpened = false;

  bool _sameSelection(List<String> ids) =>
      _selected.length == ids.length && ids.every(_selected.contains);

  @override
  void didUpdateWidget(covariant CampusCourseSelectionPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionIndex != widget.sessionIndex ||
        oldWidget.majorId != widget.majorId ||
        oldWidget.run.seed != widget.run.seed ||
        (!_editable && !_sameSelection(widget.initialCourseIds))) {
      _selected
        ..clear()
        ..addAll(widget.initialCourseIds);
      _query = '';
      _filter = 'all';
      _showFilters = false;
    }
  }

  bool get _prereqTreeOpened =>
      (widget.prereqTreeOpened ?? false) || _localPrereqTreeOpened;

  bool get _editable => widget.run.courseSelectionOpen || widget.allowEdits;
  double get _limit => campusRoguelikeCreditLimit(widget.sessionIndex);
  double get _credits => selectedCourseCredits(_selected);
  bool get _valid => isValidCourseSelection(
        widget.majorId,
        _selected,
        sessionIndex: widget.sessionIndex,
        progress: widget.run,
      );
  List<CourseGate> _courseGates(String id) => campusGates(
        widget.run,
        id,
        campusCoursesAfterTap(_selected, id, widget.sessionIndex)
            .where((other) => other != id),
      );
  List<String> get _visibleCourses =>
      selectableCourseIdsForMajor(widget.majorId)
          .where((id) => courseMatchesQuery(id, _query))
          .where((id) => _matchesCourseFilter(id, _filter, widget.majorId))
          .toList();

  Set<String> get _newlyUnlocked {
    final completedThisSession = widget.run.enrolledCourseIds.toSet();
    return {
      for (final id in majorPack(widget.majorId).coreCourseIds)
        if (campusGates(widget.run, id).isEmpty &&
            _dependsOnAny(id, completedThisSession))
          id,
    };
  }

  bool _dependsOnAny(String id, Set<String> completed) {
    final rule = campusRules[id];
    if (rule == null) return false;
    return [...rule.before, ...rule.withCourse]
        .expand((group) => group)
        .any(completed.contains);
  }

  void _openCourseTree({String? focus}) {
    if (!_prereqTreeOpened) {
      widget.onPrereqTreeOpened?.call();
      setState(() => _localPrereqTreeOpened = true);
    }
    final courses = _courseMapIds(widget.majorId);
    final unlocked = _newlyUnlocked;
    Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => CampusTree(
        run: widget.run,
        courseIds: courses,
        startAt: focus,
        newlyUnlocked: unlocked,
        selectedCourseIds: _selected,
        creditLimit: _limit,
        selectionSessionIndex: widget.sessionIndex,
        onSelectionChanged: _editable
            ? (courseIds) => setState(() {
                  _selected
                    ..clear()
                    ..addAll(courseIds);
                })
            : null,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => Column(
        key: const ValueKey('session-course-selection'),
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                        context.choose('Session ${widget.sessionIndex} courses',
                            '第 ${widget.sessionIndex} 学段课程'),
                        style: campusHeading),
                    Text(
                      '${formatCourseCredits(_credits)} / '
                      '${formatCourseCredits(_limit)} '
                      '${context.choose('credits', '学分')}',
                      key: const ValueKey('session-course-credit-total'),
                      style: const TextStyle(
                          color: seafoam, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_selected.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(_selected.map(courseCode).join(' · '),
                      key: const ValueKey('session-selected-course-list')),
                  const SizedBox(height: 9),
                ],
                CampusCourseToolbar(
                  treeButtonKey: const ValueKey('session-course-tree'),
                  filterButtonKey:
                      const ValueKey('session-course-filter-toggle'),
                  onOpenTree: _openCourseTree,
                  onToggleFilter: () =>
                      setState(() => _showFilters = !_showFilters),
                  highlightTree: !_prereqTreeOpened,
                  filtersVisible: _showFilters,
                  hasActiveFilter:
                      _filter != 'all' || _query.trim().isNotEmpty,
                ),
                CampusCoursePickerList(
                  majorId: widget.majorId,
                  sessionIndex: widget.sessionIndex,
                  visibleCourses: _visibleCourses,
                  selectedCourses: _selected,
                  gatesForCourse: _courseGates,
                  showFilters: _showFilters,
                  selectedFilter: _filter,
                  query: _query,
                  filterIds: _courseFilterIds,
                  onQueryChanged: (value) => setState(() => _query = value),
                  onFilterChanged: (filterId) =>
                      setState(() => _filter = filterId),
                  onResetFilters: () => setState(() {
                    _query = '';
                    _filter = 'all';
                  }),
                  onSelectionChanged: (next) => setState(
                    () => _selected
                      ..clear()
                      ..addAll(next),
                  ),
                  searchFieldKey: const ValueKey('session-course-search'),
                  filterKeyPrefix: 'session-course-filter-',
                  courseKeyPrefix: 'session-course-',
                  editable: _editable,
                  styledCards: true,
                  onInspectCourse: (id) => _openCourseTree(focus: id),
                ),
              ],
            ),
          ),
          if (_editable)
            CampusBottomActionBar(
              elevated: true,
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('session-course-confirm'),
                  onPressed: !_valid || _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          try {
                            await widget.onComplete(List.unmodifiable(_selected));
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: Text(widget.allowEdits && !widget.run.courseSelectionOpen
                      ? context.choose('Save courses', '保存选课')
                      : context.choose('Start session', '开始本阶段')),
                ),
              ),
            ),
        ],
      );
}

class _MajorCard extends StatelessWidget {
  const _MajorCard({
    required this.pack,
    required this.selected,
    required this.onTap,
  });

  final MajorPack pack;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? panelLift : panelInk,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: selected ? seafoam : cardLine),
        ),
        child: InkWell(
          key: ValueKey('major-${pack.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pack.nameEn, style: campusHeading),
                const SizedBox(height: 5),
                Text(pack.starterHintEn),
              ],
            ),
          ),
        ),
      );
}
