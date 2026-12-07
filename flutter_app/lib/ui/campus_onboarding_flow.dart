import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_balance_config.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/major_pack.dart';
import 'campus_tree.dart';
import 'campus_audio.dart';
import 'campus_orientation_week.dart';
import 'widgets/campus_character_fx_palette.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_stat_value.dart';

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
    if (excluded.isNotEmpty)
      context.choose('Credit conflict: $excluded', '学分互斥 $excluded'),
    for (final gate in gates.where((gate) => gate.kind == GateKind.year))
      context.choose('Year ${gate.year}+', '第 ${gate.year} 学年开放'),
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
  });

  final String studentName;
  final CampusAppearance appearance;
  final String majorId;
  final String traitId;
  final List<String> courseIds;
  final bool endingHintsEnabled;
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
  CampusPortraitLook? _smilingLook;
  CampusPortraitLook? _lookReactionLook;
  Timer? _lookReactionTimer;
  int _lookPickPulseToken = 0;
  bool _greetingSmiling = false;
  Timer? _greetingSmileTimer;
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
    _greetingSmileTimer?.cancel();
    _lookReactionTimer?.cancel();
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
    _smileTimer?.cancel();
    CampusAudio.playHeadPat();
    setState(() {
      _appearance = _appearance
          .withPortrait(look)
          .withIdleFace(look.welcomeSmileFrame);
      _lookPickPulseToken++;
      _lookReactionLook = look;
      _lookReactionTimer?.cancel();
      _lookReactionTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted && _lookReactionLook == look) {
          setState(() => _lookReactionLook = null);
        }
      });
      _smilingLook = null;
    });
    _smileTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && _smilingLook == look) {
        setState(() {
          _smilingLook = null;
          // Advance only when Next is tapped.
        });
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
    if (_submitted || _smilingLook != null) return;
    if (_step < 3) {
      if (_step == 0) {
        _smileTimer?.cancel();
        final look = _appearance.look;
        _greetingSmileTimer?.cancel();
        setState(() {
          _smilingLook = look;
          _greetingSmiling = false;
        });
        _greetingSmileTimer = Timer(const Duration(milliseconds: 280), () {
          if (mounted && _smilingLook == look) {
            setState(() => _greetingSmiling = true);
          }
        });
        _smileTimer = Timer(const Duration(milliseconds: 1100), () {
          if (mounted && _smilingLook == look) {
            setState(() {
              _smilingLook = null;
              if (_step == 0) {
                if (_orientationSeen) {
                  _step = 1;
                } else {
                  _orientationOpen = true;
                }
              }
            });
          }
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
              1 => context.choose('Major', '选专业'),
              2 => context.choose('Trait', '选性格'),
              _ => context.choose('Courses', '选课'),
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
                  onPressed: _smilingLook != null || (_step == 3 && !_validCourses) ? null : _next,
                  child: Text(_step == 3
                      ? context.choose('Start', '开始游戏')
                      : context.choose('Next', '下一步')),
                ),
              ),
            ),
          ]),
        ),
      ));

  Widget _characterStep() => LayoutBuilder(builder: (context, bounds) {
        final compact = bounds.maxWidth < 520;
        final previewHeight =
            compact ? (bounds.maxHeight * .36).clamp(112.0, 184.0) : 210.0;
        final fxTriad = campusCharacterFxTriad(_appearance.look);
        final fxPrimary = fxTriad[0];
        final fxAccent = fxTriad[1];
        final preview = TweenAnimationBuilder<double>(
          key: ValueKey('onboarding-preview-fx:$_lookPickPulseToken'),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 560),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: _lookPickPulseToken == 0 ? 1.0 : 0.0, end: 1.0),
          builder: (_, p, child) {
            final pulse = (1.0 - (2.0 * p - 1.0).abs()).clamp(0.0, 1.0);
            final discSize = previewHeight * (0.72 + 0.16 * p);
            return Stack(
              alignment: Alignment.center,
              children: [
                if (pulse > 0.02) ...[
                  Container(
                    width: discSize * 1.14,
                    height: discSize * 1.14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: fxAccent.withValues(alpha: 0.45 * pulse),
                        width: 1.8,
                      ),
                    ),
                  ),
                  Container(
                    width: discSize,
                    height: discSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(Colors.white, fxPrimary, 0.55)!
                          .withValues(alpha: 0.48 * pulse),
                      border: Border.all(
                        color: fxPrimary.withValues(alpha: 0.62 * pulse),
                        width: 2.0,
                      ),
                    ),
                  ),
                ],
                Transform.scale(
                  scale: 1.0 + 0.065 * pulse,
                  child: child,
                ),
              ],
            );
          },
          child: CampusPortrait(
            key: ValueKey('onboarding-preview:${_appearance.look.name}'),
            appearance: _appearance,
            frame: (_smilingLook == _appearance.look ||
                    _lookReactionLook == _appearance.look)
                ? _appearance.look.welcomeSmileFrame
                : _appearance.preferredIdleFace,
            size: previewHeight,
            fullBody: true,
            resultHeight: previewHeight,
          ),
        );
        final faceEntries = _appearance.look.idleFaceChoices.entries.toList();
        final facePicker = Padding(
          key: const ValueKey('onboarding-idle-face-picker'),
          padding: const EdgeInsets.only(top: 2, bottom: 2),
          child: Row(
            children: [
              for (var i = 0; i < faceEntries.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: Builder(builder: (context) {
                    final entry = faceEntries[i];
                    final selected = _appearance.preferredIdleFace == entry.key;
                    return Material(
                      color: selected
                          ? Color.lerp(panelInk, seafoam, .20)
                          : surfaceCard,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: selected ? seafoam : cardLine,
                          width: selected ? 1.5 : 1.0,
                        ),
                      ),
                      child: InkWell(
                        key: ValueKey('onboarding-idle-face:${entry.key.name}'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          CampusAudio.playSoftTap();
                          setState(() {
                            _appearance = _appearance.withIdleFace(entry.key);
                            _lookReactionLook = null;
                            _lookPickPulseToken++;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 7),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              context.choose(entry.value.$1, entry.value.$2),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected ? seafoam : gameInk,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
        );
        final name = TextField(
          key: const ValueKey('onboarding-student-name'),
          controller: _nameController,
          textInputAction: TextInputAction.done,
          maxLength: 24,
          decoration: InputDecoration(
            labelText: context.choose('Name', '姓名'),
            hintText: context.choose('Alex (default)', 'Alex（默认）'),
          ),
        );
        if (_smilingLook != null) {
          final studentName =
              CampusRun.validStudentName(_nameController.text) ?? 'Alex';
          return Center(
            key: const ValueKey('onboarding-character-greeting'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CampusPortrait(
                  appearance: _appearance,
                  frame: _greetingSmiling
                      ? _appearance.look.welcomeSmileFrame
                      : _appearance.preferredIdleFace,
                  size: 300,
                  fullBody: true,
                  resultHeight: 300,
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
                  ? Column(children: [preview, name, facePicker])
                  : Row(children: [
                      preview,
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [name, facePicker])),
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
                          appearance: CampusAppearance(portraitLook: look),
                          expression: _smilingLook == look
                              ? CampusExpression.smile
                              : CampusExpression.neutral,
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
          for (final trait in _traits)
            Card(
              color: _traitId == trait.id ? panelLift : panelInk,
              child: RadioListTile<String>(
                key: ValueKey('trait-${trait.id}'),
                value: trait.id,
                groupValue: _traitId,
                onChanged: (value) => setState(() => _traitId = value!),
                title: Text(
                    context.choose(trait.nameEn, trait.nameZh),
                    style: campusHeading),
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
              title: Text(
                context.choose('Hints for key choices', '关键选项提示'),
                style: campusHeading,
              ),
              subtitle: Text(context.choose(
                'Shows a light hint before choices that may shape an ending.',
                '在可能影响结局的选项前给出轻提示',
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

                style: _courseToolbarStyle(context),
                onPressed: _majorId == 'undecided' ? null : _usePreset,
                child: Text(context.choose('Preset', '用预设')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('onboarding-course-tree'),

                style: _courseToolbarStyle(context),
                onPressed: _openCourseTree,
                child: Text(context.choose('Prereqs', '先修图')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('onboarding-course-filter-toggle'),

                style: _courseToolbarStyle(context),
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
                  if (false)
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

                      style: _courseToolbarStyle(context),
                      onPressed: _openCourseTree,
                      child: Text(context.choose('Prereqs', '先修图')),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('session-course-filter-toggle'),

                      style: _courseToolbarStyle(context),
                      onPressed: () =>
                          setState(() => _showFilters = !_showFilters),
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
                      hintText:
                          context.choose('Course code or title', '搜课程代码或中英文名'),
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
                  Text(context.choose('No matching courses', '没有找到课程')),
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
                          context.isChinese
                              ? courseTitleZh(id)
                              : courseTitleEn(id),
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
                            : (false ? const Icon(Icons.lock_outline_rounded,
                                color: courseLockedInk)
                            : Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(
                                  onPressed: () => _openCourseTree(focus: id),
                                  tooltip:
                                      context.choose('Course details', '课程详情'),
                                  icon: const Icon(Icons.info_outline_rounded,
                                      size: 19),
                                ),
                                if (_editable)
                                  Checkbox(
                                    value: selected,
                                    onChanged: enabled ? (_) => select() : null,
                                  ),
                              ])),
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
                          ? context.choose('Save courses', '保存课程')
                          : context.choose('Start session', '开始本期')),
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
