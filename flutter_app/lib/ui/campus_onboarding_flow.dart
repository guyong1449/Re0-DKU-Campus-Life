import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_balance_config.dart';

import '../domain/engine/campus_copy_config.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_appearance.dart';

import '../domain/models/campus_relationship.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/major_pack.dart';
import '../platform/web_fonts.dart';
import 'campus_tree.dart';
import 'campus_audio.dart';
import 'campus_orientation_week.dart' deferred as orientation;
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_character_studio.dart';
import 'widgets/campus_course_picker_list.dart';
import 'widgets/campus_course_toolbar.dart';
import 'widgets/campus_event_scene.dart';
import 'widgets/campus_faculty_picker.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_stat_value.dart';
import 'widgets/campus_step_progress.dart';

part 'campus_course_selection_panel.dart';
part 'campus_onboarding_character_step.dart';
part 'campus_onboarding_academic_steps.dart';


const _courseFilterIds = <String>[
  'all',
  'major',
  'general',
  'natural_applied',
  'social_sciences',
  'arts_humanities',
];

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
    this.courseInstructors = const {},
  });

  final String studentName;
  final CampusAppearance appearance;
  final String majorId;
  final String traitId;
  final List<String> courseIds;
  final bool endingHintsEnabled;
  final String gender;
  final String pronouns;
  final Map<String, ({String? professorName, CampusCustomPortrait? packPortrait})>
      courseInstructors;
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
  var _prereqTreeOpened = false;
  final _characterFormKey = GlobalKey<FormState>();
  final _characterEditorKey = GlobalKey<CampusProfileStudioEditorState>();
  final Map<String, ({String? professorName, CampusCustomPortrait? packPortrait})>
      _courseInstructors = {};
  late CampusAppearance _appearance = () {
    final base = widget.initialAppearance;
    return !base.hasCustomPortrait && base.idleFaceFrame == null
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
    unawaited(orientation.loadLibrary().catchError((Object _) {}));
    final initial = widget.initialPronouns?.trim() ?? '';
    final lookDefault = _appearance.look.isWoman ? 'she' : 'he';
    if (initial == 'he' || initial == 'she') {
      _pronounChoice = initial;
      _pronounTouched = initial != lookDefault;
    } else if (initial.isNotEmpty &&
        !const {'he', 'she', 'they', 'name'}.contains(initial)) {
      _pronounChoice = 'custom';
      _pronounController.text = initial;
      _pronounTouched = true;
    } else {
      _pronounChoice = lookDefault;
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
        _showCourseFilters = false;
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
    if (_appearance.look == look && !_appearance.hasCustomPortrait) return;
    setState(() {
      _appearance = _appearance
          .withPortrait(look, null, true)
          .withIdleFace(look.welcomeSmileFrame);
      if (!_pronounTouched) {
        _pronounChoice = look.isWoman ? 'she' : 'he';
      }
    });
  }

  void _openCourseTree() {
    if (!_prereqTreeOpened) {
      setState(() => _prereqTreeOpened = true);
    }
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

  Future<void> _next() async {
    if (_submitted || _showingCharacterGreeting) return;
    if (_step < 3) {
      if (_step == 0) {
        final valid = _characterEditorKey.currentState?.validateAndRevealError() ??
            (_characterFormKey.currentState?.validate() ?? true);
        if (!valid) {
          return;
        }
        setState(() => _showingCharacterGreeting = true);
        _greetingTimer = Timer(const Duration(milliseconds: 1100), () async {
          if (!mounted) return;
          try {
            await Future.wait([orientation.loadLibrary(), ensureGameFonts()]);
          } catch (_) {
            if (!mounted) return;
            setState(() => _showingCharacterGreeting = false);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(context.choose(
                'Could not load game files. Please try again.',
                '游戏资源加载失败，请重试。',
              )),
            ));
            return;
          }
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
      if (_step == 3) await explainFacultyPortraits(context, once: true);
      return;
    }
    if (_validCourses) {
      setState(() => _submitted = true);
      try {
        await widget.onComplete(CampusOnboardingSelection(
          studentName: CampusRun.validStudentName(_nameController.text) ?? 'Alex',
          appearance: _appearance,
          majorId: _majorId,
          traitId: _traitId,
          courseIds: List.unmodifiable(_courses),
          endingHintsEnabled: _endingHintsEnabled,
          gender: _resolvedGender,
          pronouns: _resolvedPronouns,
          courseInstructors: Map.unmodifiable({
            for (final entry in _courseInstructors.entries)
              if (_courses.contains(entry.key)) entry.key: entry.value,
          }),
        ));
      } finally {
        if (mounted) setState(() => _submitted = false);
      }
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
      ? orientation.CampusOrientationWeek(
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
        if (!didPop && _step > 0 && !_submitted) {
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
              2 => context.choose('Route', '选路线'),
              _ => context.choose('Courses', '选课程'),
            },
            style: campusHeading,
          ),
          leading: _step == 0
              ? const BackButton()
              : IconButton(
                  onPressed: _submitted ? null : _stepBack,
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
                  onPressed: _submitted ||
                          _showingCharacterGreeting ||
                          (_step == 3 && !_validCourses)
                      ? null
                      : _next,
                  child: Text(_submitted
                      ? context.choose('Saving…', '正在保存…')
                      : _step == 3
                          ? context.choose('Start', '开始')
                          : context.choose('Next', '下一步')),
                ),
              ),
            ),
          ]),
        ),
      ));

  void _updateOnboarding(VoidCallback update) => setState(update);
}
