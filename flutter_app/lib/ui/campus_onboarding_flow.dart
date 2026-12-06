import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_requirements.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/major_pack.dart';
import 'campus_tree.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_portrait.dart';

const _courseFilterIds = <String>[
  'all',
  'major',
  'general',
  'natural_applied',
  'social_sciences',
  'arts_humanities',
];

bool _matchesCourseFilter(String courseId, String filterId, String majorId) {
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

String _courseFilterLabel(BuildContext context, String filterId) =>
    switch (filterId) {
      'major' => context.choose('Major', '专业'),
      'general' => context.choose('General', '通识'),
      'natural_applied' => context.choose('Natural & Applied', '自然与应用'),
      'social_sciences' => context.choose('Social Sciences', '社会科学'),
      'arts_humanities' => context.choose('Arts & Humanities', '艺术与人文'),
      _ => context.choose('All', '全部'),
    };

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

String _courseGateSummary(BuildContext context, List<CourseGate> gates) =>
    gates.map((gate) {
      final courses =
          gate.ids.map(courseCode).join(context.choose(' or ', ' 或 '));
      return switch (gate.kind) {
        GateKind.before => context.choose('Prereq: $courses', '需先修 $courses'),
        GateKind.together =>
          context.choose('Prereq/coreq: $courses', '需先修或并修 $courses'),
        GateKind.excluded =>
          context.choose('Credit conflict: $courses', '学分互斥 $courses'),
        GateKind.year =>
          context.choose('Year ${gate.year}+', '第 ${gate.year} 学年开放'),
      };
    }).join(context.choose(' · ', ' · '));

class CampusOnboardingSelection {
  const CampusOnboardingSelection({
    required this.studentName,
    required this.appearance,
    required this.majorId,
    required this.traitId,
    required this.courseIds,
  });

  final String studentName;
  final CampusAppearance appearance;
  final String majorId;
  final String traitId;
  final List<String> courseIds;
}

class CampusOnboardingFlow extends StatefulWidget {
  const CampusOnboardingFlow({
    super.key,
    required this.onComplete,
    this.initialStudentName = 'Alex',
    this.initialAppearance = const CampusAppearance(),
  });

  final ValueChanged<CampusOnboardingSelection> onComplete;
  final String initialStudentName;
  final CampusAppearance initialAppearance;

  @override
  State<CampusOnboardingFlow> createState() => _CampusOnboardingFlowState();
}

class _CampusOnboardingFlowState extends State<CampusOnboardingFlow> {
  static const _divisionNames = <String, (String, String)>{
    'natural_applied': ('Natural and Applied Sciences', '自然科学与应用科学'),
    'social_sciences': ('Social Sciences', '社会科学'),
    'arts_humanities': ('Arts and Humanities', '艺术与人文'),
  };
  static const _traits = <String, ((String, String), (String, String))>{
    'perfect_gpa': (
      ('GPA focused', '满绩梦'),
      ('Academic actions +15%', '学业行动 +15%')
    ),
    'tech_lover': (
      ('Tech enthusiast', '技术党'),
      ('Major tech actions +20%', '专业技术行动 +20%')
    ),
    'have_fun': (
      ('Enjoy campus life', '耍起耍起'),
      ('110 max energy · weekend recovery +8', '精力上限 110，周末多回 8')
    ),
    'popular_maybe': (
      ('People person', '好像很受欢迎？'),
      ('Social costs -25%', '人际消费 -25%')
    ),
  };

  var _step = 0;
  var _division = 'natural_applied';
  var _majorId = 'amcs';
  var _traitId = 'perfect_gpa';
  final _courses = <String>{};
  final _courseProgress = CampusRun.fresh(0);
  var _courseQuery = '';
  var _courseFilter = 'all';
  var _showCourseFilters = false;
  late CampusAppearance _appearance = widget.initialAppearance;
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialStudentName.trim().isEmpty
        ? 'Alex'
        : widget.initialStudentName.trim(),
  );
  CampusPortraitLook? _smilingLook;
  Timer? _smileTimer;

  @override
  void initState() {
    super.initState();
    _courseProgress.majorId = _majorId;
    _courses.addAll(presetCourseIdsForMajor(
      _majorId,
      sessionIndex: 1,
      progress: _courseProgress,
    ));
  }

  @override
  void dispose() {
    _smileTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  double get _creditLimit => campusRoguelikeCreditLimit(1);
  double get _selectedCredits => selectedCourseCredits(_courses);
  bool get _validCourses => isValidCourseSelection(
        _majorId,
        _courses,
        sessionIndex: 1,
        progress: _courseProgress,
      );

  List<CourseGate> _courseGates(String id) => campusGates(
        _courseProgress,
        id,
        _courses.where((other) => other != id),
      );

  List<String> get _visibleCourses {
    return selectableCourseIdsForMajor(_majorId)
        .where((id) => courseMatchesQuery(id, _courseQuery))
        .where((id) => _matchesCourseFilter(id, _courseFilter, _majorId))
        .toList();
  }

  void _selectMajor(String majorId) => setState(() {
        _majorId = majorId;
        _courseProgress.majorId = majorId;
        _courses.clear();
        _courseQuery = '';
        _courseFilter = 'all';
        _showCourseFilters = majorId == 'undecided';
        if (majorId != 'undecided') {
          _courses.addAll(presetCourseIdsForMajor(
            majorId,
            sessionIndex: 1,
            progress: _courseProgress,
          ));
        }
      });

  void _selectLook(CampusPortraitLook look) {
    _smileTimer?.cancel();
    setState(() {
      _appearance = _appearance.withPortrait(look);
      _smilingLook = look;
    });
    _smileTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && _smilingLook == look) {
        setState(() => _smilingLook = null);
      }
    });
  }

  void _usePreset() => setState(() {
        _courses
          ..clear()
          ..addAll(presetCourseIdsForMajor(
            _majorId,
            sessionIndex: 1,
            progress: _courseProgress,
          ));
      });

  void _openCourseTree() {
    Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => CampusTree(
        run: _courseProgress,
        courseIds: _courseMapIds(_majorId),
        selectedCourseIds: _courses,
        creditLimit: _creditLimit,
        onSelectionChanged: (courseIds) => setState(() {
          _courses
            ..clear()
            ..addAll(courseIds);
        }),
      ),
    ));
  }

  void _next() {
    if (_step < 3) {
      setState(() => _step++);
      return;
    }
    if (_validCourses) {
      widget.onComplete(CampusOnboardingSelection(
        studentName: CampusRun.validStudentName(_nameController.text) ?? 'Alex',
        appearance: _appearance,
        majorId: _majorId,
        traitId: _traitId,
        courseIds: List.unmodifiable(_courses),
      ));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: pageInk,
        appBar: AppBar(
          title: Text(
            switch (_step) {
              0 => context.choose('Character', '选角色'),
              1 => context.choose('Major', '选专业'),
              2 => context.choose('Trait', '选性格'),
              _ => context.choose('Courses', '选课'),
            },
            style: campusHeading,
          ),
          leading: _step == 0
              ? const BackButton()
              : IconButton(
                  onPressed: () => setState(() => _step--),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
        ),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(children: [
                for (var index = 0; index < 4; index++) ...[
                  Expanded(
                    child: AnimatedContainer(
                      key: ValueKey('onboarding-progress-$index'),
                      duration: const Duration(milliseconds: 180),
                      height: 6,
                      decoration: BoxDecoration(
                        color: index <= _step ? seafoam : cardLine,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                  if (index < 3) const SizedBox(width: 7),
                ],
              ]),
            ),
            Expanded(
              child: switch (_step) {
                0 => _characterStep(),
                1 => _majorStep(),
                2 => _traitStep(),
                _ => _courseStep(),
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: ValueKey('onboarding-next-$_step'),
                  onPressed: _step == 3 && !_validCourses ? null : _next,
                  child: Text(_step == 3
                      ? context.choose('Start', '开始游戏')
                      : context.choose('Next', '下一步')),
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _characterStep() => Column(
        key: const ValueKey('onboarding-character-step'),
        children: [
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(children: [
                Expanded(
                  child: CampusPortrait(
                    key:
                        ValueKey('onboarding-preview:${_appearance.look.name}'),
                    appearance: _appearance,
                    expression: _smilingLook == _appearance.look
                        ? CampusExpression.smile
                        : CampusExpression.neutral,
                    size: 240,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const ValueKey('onboarding-student-name'),
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    maxLength: 24,
                    decoration: InputDecoration(
                      labelText: context.choose('Name', '姓名'),
                      hintText: context.choose('Alex (default)', 'Alex（默认）'),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          Expanded(
            flex: 5,
            child: GridView.builder(
              key: const ValueKey('onboarding-character-grid'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 108,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: CampusPortraitLook.values.length,
              itemBuilder: (context, index) {
                final look = CampusPortraitLook.values[index];
                final selected = look == _appearance.look;
                return Material(
                  color: panelLift,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: selected ? seafoam : cardLine,
                      width: selected ? 2.5 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('onboarding-look:${look.name}'),
                    onTap: () => _selectLook(look),
                    child: LayoutBuilder(
                      builder: (context, bounds) => CampusPortrait(
                        appearance: CampusAppearance(portraitLook: look),
                        expression: CampusExpression.neutral,
                        size: bounds.maxHeight,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );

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
            for (final entry in _divisionNames.entries)
              ChoiceChip(
                key: ValueKey('division-${entry.key}'),
                showCheckmark: false,
                label: CampusChipLabel(
                  context.choose(entry.value.$1, entry.value.$2),
                  selected: _division == entry.key,
                ),
                selected: _division == entry.key,
                onSelected: (_) => setState(() {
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
          Text(context.choose('Choose a starting trait', '再定开局性格'),
              style: campusHeading),
          const SizedBox(height: 14),
          for (final entry in _traits.entries)
            Card(
              color: _traitId == entry.key ? panelLift : panelInk,
              child: RadioListTile<String>(
                key: ValueKey('trait-${entry.key}'),
                value: entry.key,
                groupValue: _traitId,
                onChanged: (value) => setState(() => _traitId = value!),
                title: Text(
                    context.choose(entry.value.$1.$1, entry.value.$1.$2),
                    style: campusHeading),
                subtitle:
                    Text(context.choose(entry.value.$2.$1, entry.value.$2.$2)),
              ),
            ),
        ],
      );

  Widget _courseStep() => ListView(
        key: const ValueKey('onboarding-course-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Row(children: [
            Expanded(
              child: Text(context.choose('Choose courses', '选择课程'),
                  style: campusHeading),
            ),
            Text(
                '${formatCourseCredits(_selectedCredits)} / '
                '${formatCourseCredits(_creditLimit)} '
                '${context.choose('credits', '学分')}',
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('use-major-preset'),
                onPressed: _majorId == 'undecided' ? null : _usePreset,
                child: Text(context.choose('Preset', '用预设')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('onboarding-course-tree'),
                onPressed: _openCourseTree,
                child: Text(context.choose('Prereqs', '先修图')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('onboarding-course-filter-toggle'),
                onPressed: () =>
                    setState(() => _showCourseFilters = !_showCourseFilters),
                child: Text(context.choose('Search', '搜课筛选')),
              ),
            ),
          ]),
          if (_showCourseFilters || _majorId == 'undecided') ...[
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('onboarding-course-search'),
              onChanged: (value) => setState(() => _courseQuery = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: context.choose('Course code or title', '搜课程代码或中英文名'),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final filterId in _courseFilterIds)
                  if (filterId != 'major' || _majorId != 'undecided')
                    ChoiceChip(
                      key: ValueKey('onboarding-course-filter-$filterId'),
                      showCheckmark: false,
                      label: CampusChipLabel(
                        _courseFilterLabel(context, filterId),
                        selected: _courseFilter == filterId,
                      ),
                      selected: _courseFilter == filterId,
                      onSelected: (_) =>
                          setState(() => _courseFilter = filterId),
                    ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          if (_visibleCourses.isEmpty)
            Text(context.choose('No matching courses', '没有找到课程')),
          for (final id in _visibleCourses)
            Builder(builder: (context) {
              final gates = _courseGates(id);
              final locked = !_courses.contains(id) && gates.isNotEmpty;
              final selected = _courses.contains(id);
              final blockedByLimit = !selected &&
                  _selectedCredits + courseCredits(id) > _creditLimit;
              final enabled = !locked && !blockedByLimit;
              return ListTile(
                key: ValueKey('course-$id'),
                enabled: enabled,
                onTap: enabled
                    ? () => setState(
                        () => selected ? _courses.remove(id) : _courses.add(id))
                    : null,
                title: Text(
                  context.isChinese ? courseTitleZh(id) : courseTitleEn(id),
                  style: campusHeading,
                ),
                subtitle: Text([
                  '${courseCode(id)} · '
                      '${formatCourseCredits(courseCredits(id))} '
                      '${context.choose('credits', '学分')}',
                  if (locked) _courseGateSummary(context, gates),
                ].join('\n')),
                trailing: locked
                    ? const Icon(Icons.lock_outline_rounded)
                    : Checkbox(
                        value: selected,
                        onChanged: enabled
                            ? (_) => setState(() => selected
                                ? _courses.remove(id)
                                : _courses.add(id))
                            : null,
                      ),
              );
            }),
        ],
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
  });

  final CampusRun run;
  final String majorId;
  final int sessionIndex;
  final List<String> initialCourseIds;
  final Future<void> Function(List<String> courseIds) onComplete;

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
  late var _showFilters = widget.majorId == 'undecided';

  bool get _editable => widget.run.courseSelectionOpen;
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
        _selected.where((other) => other != id),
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
  Widget build(BuildContext context) => ListView(
        key: const ValueKey('session-course-selection'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                  context.choose(
                    'Session ${widget.sessionIndex} courses',
                    _editable
                        ? '第 ${widget.sessionIndex} 段选课'
                        : '第 ${widget.sessionIndex} 段课表',
                  ),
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
            Text(context.choose('Selected courses', '已选课程'),
                style: campusHeading.copyWith(fontSize: 14)),
            const SizedBox(height: 3),
            Text(_selected.map(courseCode).join(' · '),
                key: const ValueKey('session-selected-course-list')),
            const SizedBox(height: 9),
          ],
          Row(children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('session-course-tree'),
                onPressed: _openCourseTree,
                child: Text(context.choose('Prereqs', '先修图')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('session-course-filter-toggle'),
                onPressed: () => setState(() => _showFilters = !_showFilters),
                child: Text(context.choose('Search', '搜课筛选')),
              ),
            ),
          ]),
          if (_showFilters || widget.majorId == 'undecided') ...[
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('session-course-search'),
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: context.choose('Course code or title', '搜课程代码或中英文名'),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final filterId in _courseFilterIds)
                  if (filterId != 'major' || widget.majorId != 'undecided')
                    ChoiceChip(
                      key: ValueKey('session-course-filter-$filterId'),
                      showCheckmark: false,
                      label: CampusChipLabel(
                        _courseFilterLabel(context, filterId),
                        selected: _filter == filterId,
                      ),
                      selected: _filter == filterId,
                      onSelected: (_) => setState(() => _filter = filterId),
                    ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          if (_visibleCourses.isEmpty)
            Text(context.choose('No matching courses', '没有找到课程')),
          for (final id in _visibleCourses)
            Builder(builder: (context) {
              final gates = _courseGates(id);
              final locked = !_selected.contains(id) && gates.isNotEmpty;
              final selected = _selected.contains(id);
              final blockedByLimit =
                  !selected && _credits + courseCredits(id) > _limit;
              final enabled = _editable && !locked && !blockedByLimit;
              return Padding(
                padding: EdgeInsets.symmetric(vertical: locked ? 3 : 0),
                child: ListTile(
                  key: ValueKey('session-course-$id'),
                  tileColor: locked ? courseLockedFill : null,
                  shape: locked
                      ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                      : null,
                  onTap: enabled
                      ? () => setState(() =>
                          selected ? _selected.remove(id) : _selected.add(id))
                      : locked || !_editable
                          ? () => _openCourseTree(focus: id)
                          : null,
                  title: Text(
                    context.isChinese ? courseTitleZh(id) : courseTitleEn(id),
                    style: campusHeading,
                  ),
                  subtitle: Text([
                    '${courseCode(id)} · '
                        '${formatCourseCredits(courseCredits(id))} '
                        '${context.choose('credits', '学分')}',
                  ].join('\n')),
                  trailing: locked
                      ? const Icon(Icons.lock_outline_rounded,
                          color: courseLockedInk)
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            onPressed: () => _openCourseTree(focus: id),
                            tooltip: context.choose('Course details', '课程详情'),
                            icon:
                                const Icon(Icons.info_outline_rounded, size: 19),
                          ),
                          if (_editable)
                            Checkbox(
                              value: selected,
                              onChanged: enabled
                                  ? (_) => setState(() => selected
                                      ? _selected.remove(id)
                                      : _selected.add(id))
                                  : null,
                            ),
                        ]),
                ),
              );
            }),
          const SizedBox(height: 10),
          if (_editable)
            FilledButton(
              key: const ValueKey('session-course-confirm'),
              onPressed: !_valid || _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      await widget.onComplete(List.unmodifiable(_selected));
                      if (mounted) setState(() => _busy = false);
                    },
              child: Text(context.choose('Start session', '开始本期')),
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
                Text(context.isChinese ? pack.nameZh : pack.nameEn,
                    style: campusHeading),
                const SizedBox(height: 5),
                Text(
                  context.isChinese ? pack.starterHintZh : pack.starterHintEn,
                ),
              ],
            ),
          ),
        ),
      );
}
