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

Future<({bool clear, String? name, CampusCustomPortrait? pack})?>
    showCampusCourseInstructorPicker(
  BuildContext context, {
  required CampusRun run,
  required String courseId,
}) async {
  final library = await CampusCustomPortraitService.loadPortraitLibrary();
  if (!context.mounted) return null;
  final packItems = [
    for (final item in library)
      if (item.isValid && (item.label?.trim().isNotEmpty ?? false)) item,
  ];
  final known = run.knownProfessors();
  final builtInNames = <String>[
    for (final sur in CampusFacultyRoster.chineseSurnames)
      for (final giv in CampusFacultyRoster.chineseGivenNames)
        CampusFacultyRoster.bilingualName('$sur$giv').$1,
    for (final giv in CampusFacultyRoster.internationalGivenGender.keys)
      for (final sur in CampusFacultyRoster.internationalSurnames)
        '$giv $sur',
  ];
  var query = '';
  return showDialog<({bool clear, String? name, CampusCustomPortrait? pack})>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) {
        final q = query.trim().toLowerCase();
        final filteredKnown = [
          for (final entry in known.entries)
            if (q.isEmpty ||
                entry.key.toLowerCase().contains(q) ||
                run
                    .professorDisplayName('professor:${entry.key}')
                    .$1
                    .toLowerCase()
                    .contains(q))
              entry.key,
        ];
        final filteredPack = [
          for (final item in packItems)
            if (q.isEmpty ||
                (item.label ?? '').toLowerCase().contains(q) ||
                (item.packName ?? '').toLowerCase().contains(q))
              item,
        ];
        final filteredBuiltIn = [
          for (final name in builtInNames)
            if (q.isEmpty || name.toLowerCase().contains(q)) name,
        ].take(40).toList(growable: false);
        return AlertDialog(
          title: Text(
            context.choose(
              'Assign Instructor · ${courseCode(courseId)}',
              '指定授课教授 · ${courseCode(courseId)}',
            ),
          ),
          content: SizedBox(
            width: 360,
            height: 380,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('course-prof-search'),
                  onChanged: (v) => setDialogState(() => query = v),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    hintText: packItems.isEmpty
                        ? context.choose('Search faculty', '搜索教授')
                        : context.choose(
                            'Search faculty or portrait pack...',
                            '搜索内置教授或角色包教授...',
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      ListTile(
                        key: const ValueKey('course-prof-default'),
                        dense: true,
                        leading: const Icon(Icons.shuffle_rounded, size: 18),
                        title: Text(
                          context.choose('Default (Random)', '恢复默认随机分配'),
                        ),
                        onTap: () => Navigator.of(dialogContext).pop(
                          (clear: true, name: null, pack: null),
                        ),
                      ),
                      if (filteredPack.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          child: Text(
                            context.choose(
                              'Portrait Library (.campuspack)',
                              '已导入角色包教授',
                            ),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: softInk,
                            ),
                          ),
                        ),
                        for (final item in filteredPack)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.badge_outlined, size: 18),
                            title: Text(
                              preferredProfessorPackName(item.label) ??
                                  item.label!.trim(),
                            ),
                            subtitle: (item.packName ?? '').isEmpty
                                ? null
                                : Text(
                                    item.packName!,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                            onTap: () => Navigator.of(dialogContext).pop((
                              clear: false,
                              name: preferredProfessorPackName(item.label) ??
                                  item.label!.trim(),
                              pack: item,
                            )),
                          ),
                      ],
                      if (filteredKnown.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          child: Text(
                            context.choose('Current Run Faculty', '当前存档教授'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: softInk,
                            ),
                          ),
                        ),
                        for (final key in filteredKnown)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.school_outlined, size: 18),
                            title: Text(
                              run.professorDisplayName('professor:$key').$1,
                            ),
                            onTap: () => Navigator.of(dialogContext).pop(
                              (clear: false, name: key, pack: null),
                            ),
                          ),
                      ],
                      if (filteredBuiltIn.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          child: Text(
                            context.choose('Built-in Faculty', '游戏内置教授'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: softInk,
                            ),
                          ),
                        ),
                        for (final name in filteredBuiltIn)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.person_outline_rounded, size: 18),
                            title: Text(name),
                            onTap: () => Navigator.of(dialogContext).pop(
                              (clear: false, name: name, pack: null),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.choose('Cancel', '取消')),
            ),
          ],
        );
      },
    ),
  );
}

class CampusCourseSelectionPanel extends StatefulWidget {
  const CampusCourseSelectionPanel({
    super.key,
    required this.run,
    required this.majorId,
    required this.sessionIndex,
    required this.initialCourseIds,
    required this.onComplete,
    this.onCompleteWithRoommate,
    this.onPickRoommateInCollection,
    this.allowEdits = false,
    this.prereqTreeOpened,
    this.onPrereqTreeOpened,
    this.onAssignInstructor,
  });

  final CampusRun run;
  final bool allowEdits;
  final String majorId;
  final int sessionIndex;
  final List<String> initialCourseIds;
  final Future<void> Function(List<String> courseIds) onComplete;
  final Future<void> Function(
    List<String> courseIds, {
    String? roommateId,
    bool randomNewRoommate,
  })? onCompleteWithRoommate;
  final void Function(Set<String> eligibleIds, ValueChanged<String> onSelected)?
      onPickRoommateInCollection;
  final bool? prereqTreeOpened;
  final VoidCallback? onPrereqTreeOpened;
  final Future<bool> Function(
    String courseId,
    String? professorName, {
    CampusCustomPortrait? packPortrait,
  })? onAssignInstructor;

  @override
  State<CampusCourseSelectionPanel> createState() =>
      _CampusCourseSelectionPanelState();
}

class _CampusCourseSelectionPanelState
    extends State<CampusCourseSelectionPanel> {
  static const _randomRoommateChoice = '__random__';

  late final Set<String> _selected = _initialSelection();
  late String _selectedRoommateChoice = _defaultRoommateChoice();
  var _busy = false;
  var _query = '';
  var _filter = 'all';
  var _showFilters = false;
  var _localPrereqTreeOpened = false;

  bool get _showRoommateSelector =>
      widget.run.courseSelectionOpen && widget.sessionIndex >= 2;

  List<String> get _eligibleRoommateFriends =>
      widget.run.eligibleSameSexRoommateFriendIds();

  String _defaultRoommateChoice() {
    final eligible = widget.run.eligibleSameSexRoommateFriendIds();
    final active = widget.run.activeRoommateId;
    if (eligible.contains(active)) return active;
    return _randomRoommateChoice;
  }

  Set<String> _initialSelection() => {
        for (final id in widget.initialCourseIds)
          if (!widget.run.courseSelectionOpen || !campusPassed(widget.run, id))
            id,
      };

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
        ..addAll(_initialSelection());
      _query = '';
      _filter = 'all';
      _showFilters = false;
      _selectedRoommateChoice = _defaultRoommateChoice();
    } else if (_selectedRoommateChoice != _randomRoommateChoice &&
        !_eligibleRoommateFriends.contains(_selectedRoommateChoice)) {
      _selectedRoommateChoice = _defaultRoommateChoice();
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
        if (!campusPassed(widget.run, id) &&
            campusGates(widget.run, id).isEmpty &&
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

  Future<void> _pickCourseInstructor(String courseId) async {
    final assign = widget.onAssignInstructor;
    if (assign == null || _busy) return;
    CampusAudio.playSoftTap();
    final result = await showCampusCourseInstructorPicker(
      context,
      run: widget.run,
      courseId: courseId,
    );
    if (result == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await assign(
        courseId,
        result.clear ? null : result.name,
        packPortrait: result.pack,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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

  Future<({String? roommateId, bool randomNewRoommate})?> _showRoommateDialog(
    BuildContext context,
  ) {
    final friends = _eligibleRoommateFriends;
    var selectedId = _selectedRoommateChoice;
    return showDialog<({String? roommateId, bool randomNewRoommate})>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final isRandom = selectedId == _randomRoommateChoice;
          final selectedName = isRandom
              ? dialogContext.choose('Random new roommate', '随机分配新舍友')
              : () {
                  final name = widget.run.classmateName(selectedId);
                  final display = dialogContext.choose(name.$1, name.$2);
                  return widget.run.isCurrentRoommate(selectedId)
                      ? '$display · ${dialogContext.choose('Current', '当前舍友')}'
                      : display;
                }();
          final npcStyle = isRandom
              ? null
              : campusPersonStyle(
                  widget.run,
                  widget.run.person(selectedId).styleKey,
                );
          return AlertDialog(
            key: const ValueKey('session-roommate-dialog'),
            backgroundColor: panelInk,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: cardLine),
            ),
            title: Row(
              children: [
                const Icon(Icons.bedroom_child_outlined,
                    size: 19, color: seafoam),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    dialogContext.choose(
                      'Session ${widget.sessionIndex} Roommate',
                      'Session ${widget.sessionIndex} 舍友',
                    ),
                    style: campusHeading.copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
            content: Column(
              key: const ValueKey('session-roommate-selector'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dialogContext.choose(
                    'Pick a same-gender friend you know or assign a random new same-gender roommate for Session ${widget.sessionIndex}.',
                    '为第 ${widget.sessionIndex} 个 Session 选择一位已认识的同性朋友当舍友，或随机分配新同性舍友。',
                  ),
                  style: const TextStyle(fontSize: 12.5, color: softInk),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: panelLift,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardLine),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: panelInk,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: cardLine),
                        ),
                        alignment: Alignment.center,
                        child: isRandom
                            ? const Icon(
                                Icons.shuffle_rounded,
                                size: 24,
                                color: seafoam,
                              )
                            : CampusContactPortraitView(
                                CampusBond.friendship,
                                size: 50,
                                borderRadius: 8,
                                npc: npcStyle,
                                character: campusPeerCharacter(selectedId),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selectedName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: campusHeading.copyWith(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (friends.isNotEmpty &&
                        widget.onPickRoommateInCollection != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey(
                            'session-roommate-pick-collection',
                          ),
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            widget.onPickRoommateInCollection!(
                              friends.toSet(),
                              (pickedId) {
                                if (!mounted) return;
                                setState(
                                  () => _selectedRoommateChoice = pickedId,
                                );
                              },
                            );
                          },
                          icon: const Icon(
                            Icons.people_outline_rounded,
                            size: 16,
                          ),
                          label: Text(
                            dialogContext.choose(
                              'Pick in Collection',
                              '去 Collection 选人',
                            ),
                          ),
                        ),
                      ),
                    if (!isRandom) ...[
                      if (friends.isNotEmpty &&
                          widget.onPickRoommateInCollection != null)
                        const SizedBox(width: 8),
                      TextButton.icon(
                        key: const ValueKey('session-roommate-option-random'),
                        onPressed: () => setDialogState(
                          () => selectedId = _randomRoommateChoice,
                        ),
                        icon: const Icon(Icons.shuffle_rounded, size: 16),
                        label: Text(
                          dialogContext.choose('Random', '随机新舍友'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                key: const ValueKey('session-roommate-cancel'),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(dialogContext.choose('Back to courses', '返回改课')),
              ),
              FilledButton(
                key: const ValueKey('session-roommate-confirm'),
                onPressed: () {
                  _selectedRoommateChoice = selectedId;
                  final useRandom = selectedId == _randomRoommateChoice;
                  Navigator.of(dialogContext).pop((
                    roommateId: useRandom ? null : selectedId,
                    randomNewRoommate: useRandom,
                  ));
                },
                child: Text(
                  dialogContext.choose('Start session', '开始当前 Session'),
                ),
              ),
            ],
          );
        },
      ),
    );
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
                            'Session ${widget.sessionIndex} 课程'),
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
                  isCourseCompleted: (id) => campusPassed(widget.run, id),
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
                  instructorLabelForCourse: (id) {
                    final key = widget.run.assignedFacultyKey(id);
                    if (key == null) return null;
                    return widget.run
                        .professorDisplayName('professor:$key')
                        .$1;
                  },
                  onAssignInstructor: widget.onAssignInstructor != null && _editable
                      ? _pickCourseInstructor
                      : null,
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
                          final saveWithRoommate =
                              widget.onCompleteWithRoommate;
                          if (saveWithRoommate != null &&
                              _showRoommateSelector) {
                            final choice = await _showRoommateDialog(context);
                            if (choice == null || !mounted) return;
                            setState(() => _busy = true);
                            try {
                              await saveWithRoommate(
                                List.unmodifiable(_selected),
                                roommateId: choice.roommateId,
                                randomNewRoommate: choice.randomNewRoommate,
                              );
                            } finally {
                              if (mounted) setState(() => _busy = false);
                            }
                            return;
                          }
                          setState(() => _busy = true);
                          try {
                            await widget.onComplete(
                              List.unmodifiable(_selected),
                            );
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: Text(widget.allowEdits && !widget.run.courseSelectionOpen
                      ? context.choose('Save courses', '保存选课')
                      : context.choose('Start session', '开始当前 Session')),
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
