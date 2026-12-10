import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'language.dart';
import 'theme.dart';

part 'campus_tree_map.dart';
part 'campus_course_unlock_mark.dart';

const _trailInk = Color(0xffa4ad90);
const _leaf = Color(0xffe3edd8);
const _plum = Color(0xffeae4f2);
const _gold = Color(0xfff7ebc8);
const _lilacInk = Color(0xff63536e);
const _selectedFill = Color(0xff3f624d);
const _selectedInk = Color(0xfffffbf1);
const courseLockedFill = Color(0xffe8e3eb);
const courseLockedInk = Color(0xff645a6b);

typedef _Badge = ({String label, IconData icon, Color color, Color ink});

class CampusTree extends StatefulWidget {
  const CampusTree(
      {super.key,
      required this.run,
      this.catalog,
      this.courseIds,
      this.startAt,
      this.newlyUnlocked = const {},
      this.selectedCourseIds = const [],
      this.creditLimit,
      this.selectionSessionIndex,
      this.onSelectionChanged});

  final CampusRun run;
  final GameCatalog? catalog;
  final List<String>? courseIds;
  final String? startAt;
  final Set<String> newlyUnlocked;
  final Iterable<String> selectedCourseIds;
  final double? creditLimit;
  final int? selectionSessionIndex;
  final ValueChanged<List<String>>? onSelectionChanged;

  @override
  State<CampusTree> createState() => _CampusTreeState();
}

class _CampusTreeState extends State<CampusTree> {
  final _bodyScroll = ScrollController();
  late final Set<String> _selectedCourses;
  late String _majorId;
  String? _focus;

  CampusRun get _run => widget.run;

  @override
  void initState() {
    super.initState();
    final majorIds = _majorIds;
    _majorId = _initialMajorId(majorIds, widget.startAt);
    _focus = widget.startAt;
    _selectedCourses = widget.selectedCourseIds.toSet();
  }

  @override
  void dispose() {
    _bodyScroll.dispose();
    super.dispose();
  }

  bool _known(String id) =>
      campusCourseCatalog.containsKey(id) ||
      (widget.catalog?.courses.containsKey(id) ?? false) ||
      campusCore.containsKey(id);
  String _code(String id) {
    final majorCode = campusCourseCatalog[id]?.code;
    final legacyCode =
        widget.catalog == null ? null : campusCode(widget.catalog!, id);
    return (majorCode ?? legacyCode ?? id).replaceFirst('COMPSCI ', 'CS ');
  }

  String _name(String id) {
    if (campusCore[id] case final value?) {
      return context.choose(value.$2.$1, value.$2.$2);
    }
    if (campusCourseCatalog[id] case final entry?) {
      return context.choose(entry.titleEn, entry.titleZh);
    }
    final entry = widget.catalog?.courses[id];
    return entry == null ? _code(id) : context.choose(entry.nameEn, entry.name);
  }

  void _select(String id) {
    HapticFeedback.selectionClick();
    setState(() => _focus = id == _focus ? null : id);
    _top();
  }

  void _switchMajor(String? majorId) {
    if (majorId == null || majorId == _majorId) return;
    HapticFeedback.selectionClick();
    setState(() {
      _majorId = majorId;
      _focus = null;
    });
    _top();
  }

  void _top() {
    if (_bodyScroll.hasClients) _bodyScroll.jumpTo(0);
  }

  String _initialMajorId(List<String> majorIds, String? startAt) {
    final fallback =
        majorIds.contains(_run.majorId) ? _run.majorId : majorIds.first;
    if (startAt == null || sharedGeneralCourseIds.contains(startAt)) {
      return fallback;
    }
    bool containsCourse(String majorId) {
      final pack = majorPack(majorId);
      return pack.coreCourseIds.contains(startAt) ||
          pack.electiveCourseIds.contains(startAt);
    }
    if (containsCourse(fallback)) return fallback;
    final defaultMajor = campusCourseCatalog[startAt]?.defaultMajorId;
    if (defaultMajor != null &&
        majorIds.contains(defaultMajor) &&
        containsCourse(defaultMajor)) {
      return defaultMajor;
    }
    for (final majorId in majorIds) {
      if (containsCourse(majorId)) return majorId;
    }
    return fallback;
  }

  List<String> get _majorIds => [
        for (final pack in majorPacks.values)
          if (pack.id != 'undecided') pack.id,
      ];

  List<String> get _visibleCourseIds {
    final pack = majorPack(_majorId);
    return {
      ...pack.coreCourseIds,
      ...pack.electiveCourseIds,
      ...sharedGeneralCourseIds,
    }.toList();
  }

  List<String> _dependingOn(String id) => [
        for (final entry in campusRules.entries)
          if (_visibleCourseIds.contains(entry.key) &&
              [...entry.value.before, ...entry.value.withCourse]
                  .any((group) => group.contains(id)))
            entry.key,
      ];

  List<String> get _index => {
        ..._visibleCourseIds,
      }.toList()
        ..sort((a, b) => _code(a).compareTo(_code(b)));

  List<String> get _mapCourses {
    final result = <String>{..._index};
    for (final id in [...result]) {
      final rule = campusRules[id];
      if (rule == null) continue;
      result.addAll(rule.before.expand((group) => group).where(_known));
      result.addAll(rule.withCourse.expand((group) => group).where(_known));
    }
    return result.toList()
      ..sort((a, b) {
        final level = _courseLevel(a).compareTo(_courseLevel(b));
        return level != 0 ? level : _code(a).compareTo(_code(b));
      });
  }

  int _courseLevel(String id) {
    final match = RegExp(r'(\d{3})').firstMatch(_code(id));
    final number = int.tryParse(match?.group(1) ?? '') ?? 100;
    return (number ~/ 100).clamp(1, 4);
  }

  String _courseColumn(String id) {
    if (sharedGeneralCourseIds.contains(id)) {
      return context.choose('General', '通识');
    }
    final match = RegExp(r'^[A-Z]+').firstMatch(_code(id).replaceAll(' ', ''));
    return match?.group(0) ?? context.choose('Core', '专业核心');
  }

  Set<String> get _focusBefore {
    final rule = campusRules[_focus] ?? const CampusRule();
    return {
      ...rule.before.expand((group) => group),
      ...rule.withCourse.expand((group) => group),
    };
  }

  Set<String> get _focusAfter =>
      _focus == null ? {} : _dependingOn(_focus!).toSet();

  Future<void> _openIndex({List<String>? courses}) async {
    var query = '';
    final available = courses ?? _index;
    final result = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheet) => StatefulBuilder(
            builder: (context, setSheetState) => SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(sheet).bottom),
                    child: FractionallySizedBox(
                        heightFactor: .90,
                        child: Column(children: [
                          Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: TextField(
                                onChanged: (value) => setSheetState(
                                    () => query = value.toLowerCase().trim()),
                                decoration: InputDecoration(
                                    prefixIcon:
                                        const Icon(Icons.search_rounded),
                                    hintText: context.choose(
                                        'Find a course', '找一门课')),
                              )),
                          Expanded(
                              child: ListView(children: [
                            for (final id in available)
                              if (query.isEmpty ||
                                  _code(id).toLowerCase().contains(query) ||
                                  id
                                      .toLowerCase()
                                      .contains(query.replaceAll(' ', '')) ||
                                  _name(id).toLowerCase().contains(query))
                                ListTile(
                                    leading: const Icon(Icons.alt_route_rounded,
                                        color: seafoam),
                                    title: Text(_code(id)),
                                    subtitle:
                                        _known(id) ? Text(_name(id)) : null,
                                    onTap: () => Navigator.pop(sheet, id)),
                          ])),
                        ])),
                  ),
                )));
    if (mounted && result != null) _select(result);
  }

  _Badge _badge(String id, {bool connected = false, CampusRun? projection}) {
    if (campusPassed(_run, id)) {
      return (
        label: context.choose('Cleared', '已修完'),
        icon: Icons.verified_rounded,
        color: _leaf,
        ink: seafoam
      );
    }
    if (_selectedCourses.contains(id)) {
      return (
        label: context.choose('Selected', '本期已选'),
        icon: Icons.check_circle_rounded,
        color: _leaf,
        ink: seafoam
      );
    }
    if (!_known(id)) {
      return (
        label: context.choose('Reference', '课表参考'),
        icon: Icons.bookmark_outline,
        color: panelInk,
        ink: softInk
      );
    }
    final missing =
        campusGates(_run, id, _selectedCourses.where((other) => other != id));
    if (projection != null &&
        missing.isNotEmpty &&
        campusGates(projection, id).isEmpty) {
      return (
        label: context.choose('Unlocks next', '修完即解锁'),
        icon: Icons.lock_open_rounded,
        color: _gold,
        ink: seafoam
      );
    }
    if (missing.isNotEmpty) {
      return (
        label: context.choose('Locked', '待解锁'),
        icon: Icons.lock_outline_rounded,
        color: _plum,
        ink: _lilacInk
      );
    }
    if (connected) {
      return (
        label: context.choose('Can pair', '可配对'),
        icon: Icons.link_rounded,
        color: _leaf,
        ink: seafoam
      );
    }
    return (
      label: context.choose('Requirements met', '条件已满足'),
      icon: Icons.lock_open_rounded,
      color: _mist,
      ink: sky
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.choose('Course skill tree', '课程技能树'),
            style: const TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
              onPressed: _openIndex,
              tooltip: context.choose('Find a course', '找一门课'),
              icon: const Icon(Icons.search_rounded)),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(children: [
          _majorSwitcher(),
          Expanded(
            child: ListView(
              controller: _bodyScroll,
              padding: const EdgeInsets.fromLTRB(13, 5, 13, 24),
              children: [
                if (_focus case final id?) ...[
                  _details(id),
                  const SizedBox(height: 12),
                ],
                _compactMap(_mapCourses),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _majorSwitcher() {
    String label(String id) {
      final pack = majorPack(id);
      return context.choose(pack.nameEn, pack.nameZh);
    }

    return Container(
      key: const ValueKey('course-tree-major-switcher'),
      margin: const EdgeInsets.fromLTRB(13, 7, 13, 5),
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
      decoration: BoxDecoration(
        color: panelInk,
        border: Border.all(color: cardLine),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.explore_rounded, color: seafoam, size: 22),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.choose('Explore majors', '跨专业探索'),
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const ValueKey('course-tree-major-selector'),
                  value: _majorId,
                  isExpanded: true,
                  isDense: true,
                  borderRadius: BorderRadius.circular(14),
                  items: [
                    for (final id in _majorIds)
                      DropdownMenuItem<String>(
                        value: id,
                        child: Text(
                          label(id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                  ],
                  onChanged: _switchMajor,
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _details(String id) {
    final selectionEnabled = widget.onSelectionChanged != null;
    final rule = campusRules[id] ?? const CampusRule();
    final enrolled = selectionEnabled
        ? campusCoursesAfterTap(_selectedCourses, id, widget.selectionSessionIndex ?? 0)
            .where((course) => course != id)
        : const <String>[];
    final gates = campusGates(_run, id, enrolled);
    final selected = _selectedCourses.contains(id);
    final cannotAddCourse = !selected && !_fitsCourse(id);
    String alternatives(List<List<String>> groups) => groups.map((group) {
          final names = group.map(_code).join(' or ');
          return group.length > 1 && groups.length > 1 ? '($names)' : names;
        }).join(' + ');
    final requirements = [
      if (rule.before.isNotEmpty)
        'Pre: ${alternatives(rule.before)}',
      if (rule.withCourse.isNotEmpty)
        'Pre/Co: ${alternatives(rule.withCourse)}',
    ];
    return DecoratedBox(
      key: const ValueKey('course-tree-details'),
      decoration: BoxDecoration(
        border: Border.all(color: _trailInk),
        borderRadius: BorderRadius.circular(16),
        color: panelInk,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_name(id), style: campusHeading),
          const SizedBox(height: 4),
          Text(
            '${_code(id)} · ${formatCourseCredits(courseCredits(id))} '
            '${context.choose('credits', '学分')}',
            style: const TextStyle(color: softInk, fontWeight: FontWeight.w700),
          ),
          if (_subjectCopy[id] case final copy?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(context.choose(copy.$1, copy.$2)),
            ),
          if (requirements.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(context.choose('No prerequisites', '无先修要求'),
                  style: const TextStyle(color: softInk)),
            ),
          for (final hint in requirements.toSet())
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(hint, style: const TextStyle(color: softInk)),
            ),
          if (selectionEnabled) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('course-tree-toggle-course'),
                onPressed: selected
                    ? () => _toggleFocusCourse(id)
                    : campusPassed(_run, id) ||
                            gates.isNotEmpty ||
                            cannotAddCourse
                        ? null
                        : () => _toggleFocusCourse(id),
                icon: Icon(selected
                    ? Icons.remove_circle_outline_rounded
                    : Icons.add_circle_outline_rounded),
                label: Text(selected
                    ? context.choose('Remove from this session', '移出本期课表')
                    : context.choose('Add to this session', '选入本期课表')),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  bool _fitsCourse(String id) {
    final proposal = campusCoursesAfterTap(
        _selectedCourses, id, widget.selectionSessionIndex ?? 0);
    if (widget.selectionSessionIndex case final sessionIndex?) {
      return fitsCampusCourseLoad(
        proposal,
        sessionIndex: sessionIndex,
        creditLimit: widget.creditLimit,
      );
    }
    return widget.creditLimit == null ||
        selectedCourseCredits(proposal) <= widget.creditLimit!;
  }

  void _toggleFocusCourse(String id) {
    if (!_selectedCourses.contains(id) && !_fitsCourse(id)) return;
    HapticFeedback.selectionClick();
    setState(() {
      final next = campusCoursesAfterTap(
          _selectedCourses, id, widget.selectionSessionIndex ?? 0);
      _selectedCourses..clear()..addAll(next);
    });
    widget.onSelectionChanged!(List.unmodifiable(_selectedCourses));
  }

}
