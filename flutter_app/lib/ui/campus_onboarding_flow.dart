import 'package:flutter/material.dart';

import '../domain/engine/major_catalog.dart';
import '../domain/models/major_pack.dart';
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
  static const _divisionNames = {
    'natural_applied': '自然科学与应用科学',
    'social_sciences': '社会科学',
    'arts_humanities': '艺术与人文',
  };
  static const _traits = {
    'perfect_gpa': ('满绩梦', '学业行动 +15%'),
    'tech_lover': ('技术党', '专业技术行动 +20%'),
    'have_fun': ('耍起耍起', '精力上限 110，周末多回 8'),
    'popular_maybe': ('好像很受欢迎？', '人际消费 -25%'),
  };

  var _step = 0;
  var _division = 'natural_applied';
  var _majorId = 'amcs';
  var _traitId = 'perfect_gpa';
  final _courses = <String>{};

  MajorPack get _major => majorPack(_majorId);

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
    if (_courses.length == 3) {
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
          title: const Text('开启 24 周校园生涯', style: campusHeading),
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
                  onPressed: _step == 2 && _courses.length != 3 ? null : _next,
                  child: Text(_step == 2 ? '带着这三门课出发' : '下一步'),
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
          const Text('先选专业', style: campusHeading),
          const SizedBox(height: 5),
          const Text('按学部浏览 15 个专业，核心课会跟着切换。',
              style: TextStyle(color: softInk)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final entry in _divisionNames.entries)
              ChoiceChip(
                key: ValueKey('division-${entry.key}'),
                label: Text(entry.value),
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
                Text('${_major.nameZh} · 核心课预览', style: campusHeading),
                const SizedBox(height: 7),
                for (final id in _major.coreCourseIds.take(4))
                  Text('• ${courseTitleZh(id)}  ${courseCode(id)}'),
              ],
            ),
          ),
        ],
      );

  Widget _traitStep() => ListView(
        key: const ValueKey('onboarding-trait-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const Text('再定开局性格', style: campusHeading),
          const SizedBox(height: 6),
          const Text('性格决定第一周的手感，不锁死后面的玩法。', style: TextStyle(color: softInk)),
          const SizedBox(height: 14),
          for (final entry in _traits.entries)
            Card(
              color: _traitId == entry.key ? panelLift : panelInk,
              child: RadioListTile<String>(
                key: ValueKey('trait-${entry.key}'),
                value: entry.key,
                groupValue: _traitId,
                onChanged: (value) => setState(() => _traitId = value!),
                title: Text(entry.value.$1, style: campusHeading),
                subtitle: Text(entry.value.$2),
              ),
            ),
        ],
      );

  Widget _courseStep() => ListView(
        key: const ValueKey('onboarding-course-step'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Row(children: [
            const Expanded(child: Text('自由勾选 3 门课', style: campusHeading)),
            Text('${_courses.length}/3',
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          for (final id in _visibleCourses)
            CheckboxListTile(
              key: ValueKey('course-$id'),
              value: _courses.contains(id),
              onChanged: _courses.length >= 3 && !_courses.contains(id)
                  ? null
                  : (selected) => setState(() {
                        selected == true
                            ? _courses.add(id)
                            : _courses.remove(id);
                      }),
              title: Row(children: [
                Expanded(
                  child: Text(courseTitleZh(id), style: campusHeading),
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
                    child: const Text('跨界',
                        style: TextStyle(
                            color: panelInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ),
              ]),
              subtitle: Text('${courseCode(id)} · ${courseCredits(id)} 学分'),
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
                Text(pack.nameZh, style: campusHeading),
                Text(pack.nameEn,
                    style: const TextStyle(color: softInk, fontSize: 12)),
                const SizedBox(height: 5),
                Text(pack.starterHintZh),
              ],
            ),
          ),
        ),
      );
}
