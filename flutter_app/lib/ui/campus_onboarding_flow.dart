import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_balance_config.dart';
import '../domain/engine/campus_copy_config.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/major_pack.dart';
import 'campus_tree.dart';
import 'campus_audio.dart';
import 'campus_orientation_week.dart';
import 'widgets/campus_idle_face_picker.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_stat_value.dart';
import 'widgets/campus_step_progress.dart';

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

ButtonStyle? _courseToolbarStyle(BuildContext context) =>
    MediaQuery.sizeOf(context).width <= 390
        ? OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
          )
        : null;

String _courseFilterLabel(BuildContext context, String filterId) =>
    switch (filterId) {
      'major' => 'Major',
      'general' => 'General',
      'natural_applied' => 'Natural & Applied',
      'social_sciences' => 'Social Sciences',
      'arts_humanities' => 'Arts & Humanities',
      _ => 'All',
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

String _courseGateSummary(BuildContext context, List<CourseGate> gates) {
  String coursesFor(GateKind kind) {
    final matching = gates.where((gate) => gate.kind == kind).toList();
    return matching.map((gate) {
      final codes = gate.ids.map(courseCode).join(' or ');
      return matching.length > 1 && gate.ids.length > 1 ? '($codes)' : codes;
    }).join(' + ');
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

class CampusOnboardingSelection {
  const CampusOnboardingSelection({
    required this.studentName,
    required this.appearance,
    required this.majorId,
    required this.traitId,
    required this.courseIds,
    required this.endingHintsEnabled,
    this.gender = 'unspecified',
    this.pronouns = 'name',
  });

  final String studentName;
  final CampusAppearance appearance;
  final String majorId;
  final String traitId;
  final List<String> courseIds;
  final bool endingHintsEnabled;
  final String gender;
  final String pronouns;
}

class CampusOnboardingFlow extends StatefulWidget {
  const CampusOnboardingFlow({
    super.key,
    required this.onComplete,
    this.initialStudentName = 'Alex',
    this.initialAppearance = const CampusAppearance(),
    this.initialPronouns,
  });

  final FutureOr<void> Function(CampusOnboardingSelection) onComplete;
  final String initialStudentName;
  final CampusAppearance initialAppearance;
  final String? initialPronouns;

  @override
  State<CampusOnboardingFlow> createState() => _CampusOnboardingFlowState();
}

class _CampusOnboardingFlowState extends State<CampusOnboardingFlow> {
  static const _divisionNames = <String, (String, String)>{
    'natural_applied': ('Natural and Applied Sciences', '自然科学与应用科学'),
    'social_sciences': ('Social Sciences', '社会科学'),
    'arts_humanities': ('Arts and Humanities', '艺术与人文'),
  };
  static Iterable<CampusTraitConfig> get _traits => campusTraitConfigs.values;

  var _step = 0;
  bool _orientationOpen = false;
  bool _orientationSeen = false;
  var _division = 'natural_applied';
  var _majorId = 'amcs';
  var _traitId = 'perfect_gpa';
  var _endingHintsEnabled = true;
  final _courses = <String>{};
  final _courseProgress = CampusRun.fresh(0);
  var _courseQuery = '';
  var _courseFilter = 'all';
  var _showCourseFilters = false;
  static final _playerLooks = CampusPortraitLook.values
      .where((look) => !campusReservedPortraitLooks.contains(look))
      .toList(growable: false);
  late CampusAppearance _appearance = () {
    final base = campusReservedPortraitLooks.contains(widget.initialAppearance.look)
        ? widget.initialAppearance.withPortrait(widget.initialAppearance.look.isWoman
            ? CampusPortraitLook.f01 : CampusPortraitLook.m03)
        : widget.initialAppearance;
    return base.idleFaceFrame == null
        ? base.withIdleFace(base.look.welcomeSmileFrame)
        : base;
  }();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialStudentName.trim().isEmpty
        ? 'Alex'
        : widget.initialStudentName.trim(),
  );
  final TextEditingController _pronounController = TextEditingController();
  late String _pronounChoice;
  bool _pronounTouched = false;
  bool _showingCharacterGreeting = false;
  Timer? _greetingTimer;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPronouns?.trim() ?? '';
    if (initial == 'he' || initial == 'she') {
      _pronounChoice = initial;
      _pronounTouched = true;
    } else if (initial.isNotEmpty &&
        !const {'he', 'she', 'they', 'name'}.contains(initial)) {
      _pronounChoice = 'custom';
      _pronounController.text = initial;
      _pronounTouched = true;
    } else {
      _pronounChoice = _appearance.look.isWoman ? 'she' : 'he';
    }
    _courseProgress.majorId = _majorId;
    _courses.addAll(presetCourseIdsForMajor(
      _majorId,
      sessionIndex: 1,
      progress: _courseProgress,
    ));
  }

  @override
  void dispose() {
    _greetingTimer?.cancel();
    _nameController.dispose();
    _pronounController.dispose();
    super.dispose();
  }

  String get _resolvedPronouns => switch (_pronounChoice) {
        'he' => 'he',
        'she' => 'she',
        _ => CampusRun.validPronouns(_pronounController.text),
      };

  String get _resolvedGender => switch (_pronounChoice) {
        'he' => 'man',
        'she' => 'woman',
        _ => 'other',
      };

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
        campusCoursesAfterTap(_courses, id, 1).where((other) => other != id),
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
    FocusScope.of(context).unfocus();
    CampusAudio.feedbackForHeadPat();
    if (_appearance.look == look) return;
    setState(() {
      _appearance = _appearance
          .withPortrait(look)
          .withIdleFace(look.welcomeSmileFrame);
      if (!_pronounTouched) {
        _pronounChoice = look.isWoman ? 'she' : 'he';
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
        selectionSessionIndex: 1,
        onSelectionChanged: (courseIds) => setState(() {
          _courses
            ..clear()
            ..addAll(courseIds);
        }),
      ),
    ));
  }

  bool _submitted = false;

  void _next() {
    if (_submitted || _showingCharacterGreeting) return;
    if (_step < 3) {
      if (_step == 0) {
        setState(() => _showingCharacterGreeting = true);
        _greetingTimer = Timer(const Duration(milliseconds: 1100), () {
          if (!mounted) return;
          setState(() {
            _showingCharacterGreeting = false;
            if (_orientationSeen) {
              _step = 1;
            } else {
              _orientationOpen = true;
            }
          });
        });
        return;
      }
      setState(() => _step++);
      return;
    }
    if (_validCourses) {
      _submitted = true;
      widget.onComplete(CampusOnboardingSelection(
        studentName: CampusRun.validStudentName(_nameController.text) ?? 'Alex',
        appearance: _appearance,
        majorId: _majorId,
        traitId: _traitId,
        courseIds: List.unmodifiable(_courses),
        endingHintsEnabled: _endingHintsEnabled,
        gender: _resolvedGender,
        pronouns: _resolvedPronouns,
      ));
    }
  }

  void _stepBack() {
    setState(() {
      if (_step == 1) {
        _orientationOpen = true;
      } else if (_step > 0) {
        _step--;
      }
    });
  }

  @override
  Widget build(BuildContext context) => _orientationOpen
      ? CampusOrientationWeek(
          appearance: _appearance,
          onBack: () => setState(() {
            _orientationOpen = false;
            _step = 0;
          }),
          onComplete: () => setState(() {
            _orientationOpen = false;
            _orientationSeen = true;
            _step = 1;
          }),
        )
      : PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) {
          _stepBack();
        }
      },
      child: Scaffold(
        backgroundColor: pageInk,
        appBar: AppBar(
          title: Text(
            switch (_step) {
              0 => context.choose('Character', '选角色'),
              1 => 'Major',
              2 => context.choose('Route', '选路线'),
              _ => 'Courses',
            },
            style: campusHeading,
          ),
          leading: _step == 0
              ? const BackButton()
              : IconButton(
                  onPressed: _stepBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
        ),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: CampusStepProgress(
                key: const ValueKey('onboarding-progress'),
                steps: 4,
                current: _step,
              ),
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
                  onPressed:
                      _showingCharacterGreeting || (_step == 3 && !_validCourses)
                          ? null
                          : _next,
                  child: Text(_step == 3 ? 'Start' : 'Next'),
                ),
              ),
            ),
          ]),
        ),
      ));

  Widget _characterStep() => LayoutBuilder(builder: (context, bounds) {
        final compact = bounds.maxWidth < 520;
        final previewHeight =
            compact ? (bounds.maxHeight * .26).clamp(108.0, 170.0) : 240.0;
        final preview = CampusHalfPortrait(
          key: ValueKey('onboarding-preview:${_appearance.look.name}'),
          appearance: _appearance,
          size: previewHeight,
          headshot: true,
          interactive: false,
        );
        final name = TextField(
          key: const ValueKey('onboarding-student-name'),
          controller: _nameController,
          textInputAction: TextInputAction.done,
          maxLength: 24,
          decoration: InputDecoration(
            isDense: compact,
            counterText: '',
            labelText: context.choose('Name', '姓名'),
            hintText: context.choose('Alex (default)', 'Alex（默认）'),
          ),
        );
        final pronounsSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.choose('What should we call you?', '希望被称呼为？'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  key: const ValueKey('onboarding-pronoun-he'),
                  showCheckmark: false,
                  label: const Text('he/him'),
                  selected: _pronounChoice == 'he',
                  onSelected: (_) => setState(() {
                    _pronounChoice = 'he';
                    _pronounTouched = true;
                  }),
                ),
                ChoiceChip(
                  key: const ValueKey('onboarding-pronoun-she'),
                  showCheckmark: false,
                  label: const Text('she/her'),
                  selected: _pronounChoice == 'she',
                  onSelected: (_) => setState(() {
                    _pronounChoice = 'she';
                    _pronounTouched = true;
                  }),
                ),
                ChoiceChip(
                  key: const ValueKey('onboarding-pronoun-custom'),
                  showCheckmark: false,
                  label: Text(context.choose('Other', '其他')),
                  selected: _pronounChoice == 'custom',
                  onSelected: (_) => setState(() {
                    _pronounChoice = 'custom';
                    _pronounTouched = true;
                  }),
                ),
              ],
            ),
            if (_pronounChoice == 'custom') ...[
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('onboarding-pronoun-custom-input'),
                controller: _pronounController,
                textInputAction: TextInputAction.done,
                maxLength: 20,
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  labelText: context.choose('Custom pronoun / label', '自定义称呼'),
                  hintText: context.choose(
                    'Type how you want to be called',
                    '输入你想用的称呼',
                  ),
                ),
              ),
            ],
          ],
        );
        final characterControls = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            name,
            SizedBox(height: compact ? 8 : 12),
            pronounsSection,
            SizedBox(height: compact ? 8 : 12),
            CampusIdleFacePicker(
              appearance: _appearance,
              keyPrefix: 'onboarding-idle-face',
              onSelected: (frame) {
                setState(() => _appearance = _appearance.withIdleFace(frame));
              },
            ),
          ],
        );
        if (_showingCharacterGreeting) {
          final greetingHeight = (bounds.maxHeight - 64).clamp(0.0, 520.0);
          final greetingWidth = bounds.maxWidth.clamp(0.0, 360.0);
          final studentName =
              CampusRun.validStudentName(_nameController.text) ?? 'Alex';
          return Center(
            key: const ValueKey('onboarding-character-greeting'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: 0.0),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  builder: (context, progress, child) => Transform.translate(
                    offset: Offset(0, 12 * progress),
                    child: child,
                  ),
                  child: CampusHalfPortrait(
                    appearance: _appearance,
                    baseFrame: _appearance.look.welcomeSmileFrame,
                    size: greetingWidth,
                    resultHeight: greetingHeight,
                    fullBody: true,
                    interactive: false,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  studentName,
                  style: campusHeading.copyWith(fontSize: 22, color: gameInk),
                ),
              ],
            ),
          );
        }
        return Column(
          key: const ValueKey('onboarding-character-step'),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: compact && bounds.maxHeight >= 340
                   ? Column(children: [
                       preview,
                       const SizedBox(height: 12),
                       characterControls,
                     ])
                  : Row(children: [
                      preview,
                      const SizedBox(width: 12),
                       Expanded(child: characterControls),
                    ]),
            ),
            Expanded(
              child: GridView.builder(
                key: const ValueKey('onboarding-character-grid'),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 108,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _playerLooks.length,
                itemBuilder: (context, index) {
                  final look = _playerLooks[index];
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
                          appearance: selected
                              ? _appearance
                              : CampusAppearance(portraitLook: look),
                          frame: selected
                              ? _appearance.preferredIdleFace
                              : look.welcomeSmileFrame,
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
      });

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
                  entry.value.$1,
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
          for (final trait in _traits)
            Card(
              color: _traitId == trait.id ? panelLift : panelInk,
              child: RadioListTile<String>(
                key: ValueKey('trait-${trait.id}'),
                value: trait.id,
                groupValue: _traitId,
                onChanged: (value) => setState(() => _traitId = value!),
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
              onChanged: (value) => setState(() => _endingHintsEnabled = value),
              title: const Text(
                '${CampusTerms.keyChoice} Hints',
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

  Widget _courseStep() => ListView(
        key: const ValueKey('onboarding-course-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Row(children: [
            const Expanded(
              child: Text('Choose courses', style: campusHeading),
            ),
            Text(
                '${formatCourseCredits(_selectedCredits)} / '
                '${formatCourseCredits(_creditLimit)} credits',
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('use-major-preset'),

                style: _courseToolbarStyle(context),
                onPressed: _majorId == 'undecided' ? null : _usePreset,
                child: const Text('Preset'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('onboarding-course-tree'),

                style: _courseToolbarStyle(context),
                onPressed: _openCourseTree,
                child: const Text('Prereqs'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('onboarding-course-filter-toggle'),

                style: _courseToolbarStyle(context),
                onPressed: () =>
                    setState(() => _showCourseFilters = !_showCourseFilters),
                child: const Text('Search'),
              ),
            ),
          ]),
          if (_showCourseFilters || _majorId == 'undecided') ...[
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('onboarding-course-search'),
              onChanged: (value) => setState(() => _courseQuery = value),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Course code or title',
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
            const Text('No matching courses'),
          for (final id in _visibleCourses)
            Builder(builder: (context) {
              final gates = _courseGates(id);
              final locked = !_courses.contains(id) && gates.isNotEmpty;
              final selected = _courses.contains(id);
              final next = campusCoursesAfterTap(_courses, id, 1);
              final blockedByLimit = !selected &&
                  !fitsCampusCourseLoad(next, sessionIndex: 1);
              final enabled = !locked && !blockedByLimit;
              void select() => setState(() => _courses..clear()..addAll(next));
              return ListTile(
                key: ValueKey('course-$id'),
                enabled: enabled,
                onTap: enabled ? select : null,
                title: Text(
                  courseTitleEn(id),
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
                        onChanged: enabled ? (_) => select() : null,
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
    this.allowEdits = false,
  });

  final CampusRun run;
  final bool allowEdits;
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
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('session-course-tree'),

                      style: _courseToolbarStyle(context),
                      onPressed: _openCourseTree,
                      child: const Text('Prereqs'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('session-course-filter-toggle'),

                      style: _courseToolbarStyle(context),
                      onPressed: () =>
                          setState(() => _showFilters = !_showFilters),
                      child: const Text('Search'),
                    ),
                  ),
                ]),
                if (_showFilters || widget.majorId == 'undecided') ...[
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey('session-course-search'),
                    onChanged: (value) => setState(() => _query = value),
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Course code or title',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final filterId in _courseFilterIds)
                        if (filterId != 'major' ||
                            widget.majorId != 'undecided')
                          ChoiceChip(
                            key: ValueKey('session-course-filter-$filterId'),
                            showCheckmark: false,
                            label: CampusChipLabel(
                              _courseFilterLabel(context, filterId),
                              selected: _filter == filterId,
                            ),
                            selected: _filter == filterId,
                            onSelected: (_) =>
                                setState(() => _filter = filterId),
                          ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                if (_visibleCourses.isEmpty)
                  const Text('No matching courses'),
                for (final id in _visibleCourses)
                  Builder(builder: (context) {
                    final gates = _courseGates(id);
                    final locked = !_selected.contains(id) && gates.isNotEmpty;
                    final selected = _selected.contains(id);
                    final next =
                        campusCoursesAfterTap(_selected, id, widget.sessionIndex);
                    final blockedByLimit = !selected &&
                        !fitsCampusCourseLoad(
                          next,
                          sessionIndex: widget.sessionIndex,
                        );
                    final enabled = _editable && !locked && !blockedByLimit;
                    void select() => setState(() => _selected..clear()..addAll(next));
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        key: ValueKey('session-course-$id'),
                        tileColor: locked
                            ? courseLockedFill
                            : selected ? selectedCourseFill : surfaceCard,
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
                        onTap: enabled
                            ? select
                            : locked || !_editable
                                ? () => _openCourseTree(focus: id)
                                : null,
                        title: Text(
                          courseTitleEn(id),
                          style: campusHeading,
                        ),
                        subtitle: Text([
                          '${courseCode(id)} · '
                              '${formatCourseCredits(courseCredits(id))} '
                              '${context.choose('credits', '学分')}',
                          if (locked) _courseGateSummary(context, gates),
                        ].join('\n')),
                        trailing: locked
                            ? const SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 19,
                                    color: courseLockedInk,
                                  ),
                                ),
                              )
                            : Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(
                                  onPressed: () => _openCourseTree(focus: id),
                                  tooltip: 'Course details',
                                  icon: const Icon(Icons.info_outline_rounded,
                                      size: 19),
                                ),
                                if (_editable)
                                  Checkbox(
                                    value: selected,
                                    onChanged: enabled ? (_) => select() : null,
                                  ),
                              ]),
                      ),
                    );
                  }),
              ],
            ),
          ),
          if (_editable)
            DecoratedBox(
              decoration: BoxDecoration(
                color: panelInk,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xff8a5a2b).withValues(alpha: .08),
                    blurRadius: 18,
                    spreadRadius: 1,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
              top: false,
              child: Material(
                color: panelInk,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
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
                          ? 'Save courses'
                          : 'Start session'),
                    ),
                  ),
                ),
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
