part of 'campus_onboarding_flow.dart';

extension _OnboardingAcademicSteps on _CampusOnboardingFlowState {
  Widget _majorStep() => ListView(
        key: const ValueKey('onboarding-major-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _MajorCard(
            pack: majorPack('undecided'),
            selected: _majorId == 'undecided',
            onTap: () => _selectMajor('undecided'),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final entry in _CampusOnboardingFlowState._divisionNames.entries)
              CampusChoiceChip(
                key: ValueKey('division-${entry.key}'),
                label: entry.value.$1,
                selected: _division == entry.key,
                onSelected: (_) => _updateOnboarding(() {
                  _division = entry.key;
                  _majorId = majorDivisionIds[entry.key]!.first;
                  _courseProgress.majorId = _majorId;
                  _courses
                    ..clear()
                    ..addAll(presetCourseIdsForMajor(
                      _majorId,
                      sessionIndex: 1,
                      progress: _courseProgress,
                    ));
                  _courseQuery = '';
                  _courseFilter = 'all';
                  _showCourseFilters = false;
                }),
              ),
          ]),
          const SizedBox(height: 12),
          for (final id in majorDivisionIds[_division]!)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _MajorCard(
                pack: majorPack(id),
                selected: _majorId == id,
                onTap: () => _selectMajor(id),
              ),
            ),
        ],
      );

  Widget _traitStep() => ListView(
        key: const ValueKey('onboarding-trait-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final trait in _CampusOnboardingFlowState._traits)
            Card(
              color: _traitId == trait.id ? panelLift : panelInk,
              child: RadioListTile<String>(
                key: ValueKey('trait-${trait.id}'),
                value: trait.id,
                groupValue: _traitId,
                onChanged: (value) => _updateOnboarding(() => _traitId = value!),
                title: Text(trait.nameEn, style: campusHeading),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.choose(
                        trait.effectSummaryEn, trait.effectSummaryZh)),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final stat in trait.initialStatsMap.entries)
                          if (CampusStatMark.forKey(stat.key) case final mark?)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(mark.icon, size: 13, color: mark.color),
                                const SizedBox(width: 2.5),
                                Text(
                                  stat.key == 'money'
                                      ? '¥${stat.value}'
                                      : '${stat.value}',
                                  style: TextStyle(
                                    color: mark.color,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            color: panelInk,
            child: SwitchListTile(
              key: const ValueKey('onboarding-ending-hints'),
              value: _endingHintsEnabled,
              onChanged: (value) => _updateOnboarding(() => _endingHintsEnabled = value),
              title: Text(
                context.choose('${CampusTerms.keyChoice} Hints', '${CampusTerms.keyChoice} 提示'),
                style: campusHeading,
              ),
              subtitle: Text(context.choose(
                'Shows a light hint before choices that may shape an ending.',
                '在可能影响结局的选项前给出提示',
              )),
            ),
          ),
        ],
      );

  Future<void> _pickCourseInstructor(String courseId) async {
    CampusAudio.playSoftTap();
    final result = await showCampusCourseInstructorPicker(
      context,
      run: _courseProgress,
      courseId: courseId,
    );
    if (result == null || !mounted) return;
    _updateOnboarding(() {
      if (result.clear) {
        _courseProgress.assignCourseInstructor(courseId, null);
        _courseInstructors.remove(courseId);
      } else {
        _courseProgress.assignCourseInstructor(
          courseId,
          result.name,
          packPortrait: result.pack,
        );
        _courseInstructors[courseId] = (
          professorName: result.name,
          packPortrait: result.pack,
        );
      }
    });
  }

  Widget _courseStep() => ListView(
        key: const ValueKey('onboarding-course-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Row(children: [
            Expanded(
              child: Text(context.choose('Choose courses', '选择课程'), style: campusHeading),
            ),
            const SizedBox(width: 8),
            Text(
                '${formatCourseCredits(_selectedCredits)} / '
                '${formatCourseCredits(_creditLimit)} ${context.choose('credits', '学分')}',
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          CampusCourseToolbar(
            treeButtonKey: const ValueKey('onboarding-course-tree'),
            filterButtonKey:
                const ValueKey('onboarding-course-filter-toggle'),
            onOpenTree: _openCourseTree,
            onToggleFilter: () => _updateOnboarding(
                () => _showCourseFilters = !_showCourseFilters),
            highlightTree: !_prereqTreeOpened,
            filtersVisible: _showCourseFilters,
            hasActiveFilter:
                _courseFilter != 'all' || _courseQuery.trim().isNotEmpty,
          ),
          CampusCoursePickerList(
            majorId: _majorId,
            sessionIndex: 1,
            visibleCourses: _visibleCourses,
            selectedCourses: _courses,
            gatesForCourse: _courseGates,
            showFilters: _showCourseFilters,
            selectedFilter: _courseFilter,
            query: _courseQuery,
            filterIds: _courseFilterIds,
            onQueryChanged: (value) =>
                _updateOnboarding(() => _courseQuery = value),
            onFilterChanged: (filterId) =>
                _updateOnboarding(() => _courseFilter = filterId),
            onResetFilters: () => _updateOnboarding(() {
              _courseQuery = '';
              _courseFilter = 'all';
            }),
            onSelectionChanged: (next) => _updateOnboarding(
              () => _courses
                ..clear()
                ..addAll(next),
            ),
            searchFieldKey: const ValueKey('onboarding-course-search'),
            filterKeyPrefix: 'onboarding-course-filter-',
            courseKeyPrefix: 'course-',
            instructorLabelForCourse: (id) {
              final key = _courseProgress.assignedFacultyKey(id);
              if (key == null) return null;
              final name = _courseProgress.professorDisplayName('professor:$key');
              return context.choose(name.$1, name.$2);
            },
            onAssignInstructor: _pickCourseInstructor,
          ),
        ],
      );
}
