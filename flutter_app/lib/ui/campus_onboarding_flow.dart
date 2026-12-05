import 'package:flutter/material.dart';

import '../domain/engine/major_catalog.dart';
import '../domain/models/major_pack.dart';
import 'language.dart';
import 'theme.dart';

class CampusOnboardingSelection {
  const CampusOnboardingSelection({
    required this.majorId,
    required this.traitId,
    required this.courseIds,
  });

  final String majorId;
  final String traitId;
  final List<String> courseIds;
}

class CampusOnboardingFlow extends StatefulWidget {
  const CampusOnboardingFlow({super.key, required this.onComplete});

  final ValueChanged<CampusOnboardingSelection> onComplete;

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

  MajorPack get _major => majorPack(_majorId);
  double get _creditLimit => campusRoguelikeCreditLimit(1);
  double get _selectedCredits => selectedCourseCredits(_courses);
  bool get _validCourses => isValidCourseSelection(
        _majorId,
        _courses,
        sessionIndex: 1,
      );

  bool _isCrossMajor(String courseId) {
    final own = {..._major.coreCourseIds, ..._major.electiveCourseIds};
    return !own.contains(courseId) &&
        !sharedGeneralCourseIds.contains(courseId);
  }

  List<String> get _visibleCourses {
    final own = [..._major.coreCourseIds, ..._major.electiveCourseIds];
    final cross = majorPacks.values
        .where((pack) => pack.id != _majorId)
        .expand((pack) => pack.coreCourseIds.take(2));
    return <String>{...own, ...sharedGeneralCourseIds, ...cross}.toList();
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    if (_validCourses) {
      widget.onComplete(CampusOnboardingSelection(
        majorId: _majorId,
        traitId: _traitId,
        courseIds: List.unmodifiable(_courses),
      ));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
              context.choose('Start a 24-week campus life', '开启 24 周校园生涯'),
              style: campusHeading),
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
                for (var index = 0; index < 3; index++) ...[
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
                  if (index < 2) const SizedBox(width: 7),
                ],
              ]),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: switch (_step) {
                  0 => _majorStep(),
                  1 => _traitStep(),
                  _ => _courseStep(),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: ValueKey('onboarding-next-$_step'),
                  onPressed: _step == 2 && !_validCourses ? null : _next,
                  child: Text(_step == 2
                      ? context.choose('Start with these courses', '带着这些课出发')
                      : context.choose('Next', '下一步')),
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _majorStep() => ListView(
        key: const ValueKey('onboarding-major-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Text(context.choose('Choose a major', '先选专业'), style: campusHeading),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final entry in _divisionNames.entries)
              ChoiceChip(
                key: ValueKey('division-${entry.key}'),
                label: Text(context.choose(entry.value.$1, entry.value.$2)),
                selected: _division == entry.key,
                onSelected: (_) => setState(() {
                  _division = entry.key;
                  _majorId = majorDivisionIds[entry.key]!.first;
                  _courses.clear();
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
                onTap: () => setState(() {
                  _majorId = id;
                  _courses.clear();
                }),
              ),
            ),
          Panel(
            color: panelLift,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    '${context.isChinese ? _major.nameZh : _major.nameEn} · '
                    '${context.choose('Core course preview', '核心课预览')}',
                    style: campusHeading),
                const SizedBox(height: 7),
                for (final id in _major.coreCourseIds.take(4))
                  Text(
                      '• ${context.isChinese ? courseTitleZh(id) : courseTitleEn(id)}  ${courseCode(id)}'),
              ],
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
          for (final id in _visibleCourses)
            CheckboxListTile(
              key: ValueKey('course-$id'),
              value: _courses.contains(id),
              onChanged: !_courses.contains(id) &&
                      _selectedCredits + courseCredits(id) > _creditLimit
                  ? null
                  : (selected) => setState(() {
                        selected == true
                            ? _courses.add(id)
                            : _courses.remove(id);
                      }),
              title: Row(children: [
                Expanded(
                  child: Text(
                      context.isChinese ? courseTitleZh(id) : courseTitleEn(id),
                      style: campusHeading),
                ),
                if (_isCrossMajor(id))
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: seafoam,
                      border: Border.all(color: seafoam),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(context.choose('Cross-major', '跨界'),
                        style: const TextStyle(
                            color: panelInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ),
              ]),
              subtitle: Text('${courseCode(id)} · '
                  '${formatCourseCredits(courseCredits(id))} '
                  '${context.choose('credits', '学分')}'),
            ),
        ],
      );
}

class CampusCourseSelectionPanel extends StatefulWidget {
  const CampusCourseSelectionPanel({
    super.key,
    required this.majorId,
    required this.sessionIndex,
    required this.initialCourseIds,
    required this.onComplete,
  });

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

  double get _limit => campusRoguelikeCreditLimit(widget.sessionIndex);
  double get _credits => selectedCourseCredits(_selected);
  bool get _valid => isValidCourseSelection(
        widget.majorId,
        _selected,
        sessionIndex: widget.sessionIndex,
      );

  @override
  Widget build(BuildContext context) => ListView(
        key: const ValueKey('session-course-selection'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(children: [
            Expanded(
              child: Text(
                context.choose(
                  'Session ${widget.sessionIndex} courses',
                  '第 ${widget.sessionIndex} 段选课',
                ),
                style: campusHeading,
              ),
            ),
            Text(
              '${formatCourseCredits(_credits)} / '
              '${formatCourseCredits(_limit)} '
              '${context.choose('credits', '学分')}',
              key: const ValueKey('session-course-credit-total'),
              style:
                  const TextStyle(color: seafoam, fontWeight: FontWeight.w800),
            ),
          ]),
          const SizedBox(height: 10),
          for (final id in selectableCourseIdsForMajor(widget.majorId))
            CheckboxListTile(
              key: ValueKey('session-course-$id'),
              value: _selected.contains(id),
              onChanged: !_selected.contains(id) &&
                      _credits + courseCredits(id) > _limit
                  ? null
                  : (selected) => setState(() {
                        selected == true
                            ? _selected.add(id)
                            : _selected.remove(id);
                      }),
              title: Text(
                context.isChinese ? courseTitleZh(id) : courseTitleEn(id),
                style: campusHeading,
              ),
              subtitle: Text(
                '${courseCode(id)} · '
                '${formatCourseCredits(courseCredits(id))} '
                '${context.choose('credits', '学分')}',
              ),
            ),
          const SizedBox(height: 10),
          FilledButton(
            key: const ValueKey('session-course-confirm'),
            onPressed: !_valid || _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    await widget.onComplete(List.unmodifiable(_selected));
                    if (mounted) setState(() => _busy = false);
                  },
            child: Text(context.choose('Confirm courses', '确认选课')),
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
              ],
            ),
          ),
        ),
      );
}
