import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'language.dart';
import 'theme.dart';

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
      this.offer,
      this.courseIds,
      this.startAt,
      this.newlyUnlocked = const {},
      this.selectedCourseIds = const [],
      this.creditLimit,
      this.selectionSessionIndex,
      this.onSelectionChanged});

  final CampusRun run;
  final GameCatalog? catalog;
  final CampusOffer? offer;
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
    _majorId = majorIds.contains(_run.majorId) ? _run.majorId : majorIds.first;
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
    return entry == null ? _code(id) : context.tr(entry.name);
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
        ...?widget.offer?.choices,
        ...?widget.offer?.locked,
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
    final missing = campusGates(_run, id);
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
    if (widget.offer?.plans.containsKey(id) ?? false) {
      return (
        label: context.choose('Seat open', '本段可选'),
        icon: Icons.local_activity_outlined,
        color: _leaf,
        ink: seafoam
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

  Widget _compactMap(List<String> courses) {
    final columns = courses.map(_courseColumn).toSet().toList()..sort();
    const columnWidth = 134.0;
    return DecoratedBox(
      key: const ValueKey('course-tree-compact-view'),
      decoration: BoxDecoration(
        color: const Color(0xffe9ecd9),
        border: Border.all(color: _trailInk),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomPaint(
        painter: const _MapPaper(),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(8),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const SizedBox(width: 52),
              for (final column in columns)
                SizedBox(
                  width: columnWidth,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Text(column,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
            ]),
            for (var level = 1; level <= 4; level++)
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 52,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 17),
                          child: Text('${level}00',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: softInk, fontWeight: FontWeight.w900)),
                        ),
                      ),
                      for (final column in columns)
                        SizedBox(
                          width: columnWidth,
                          child: Column(children: [
                            for (final id in courses.where((id) =>
                                _courseLevel(id) == level &&
                                _courseColumn(id) == column))
                              Padding(
                                padding: const EdgeInsets.all(3),
                                child: _mapNode(id),
                              ),
                          ]),
                        ),
                    ]),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _details(String id) {
    final selectionEnabled = widget.onSelectionChanged != null;
    final rule = campusRules[id] ?? const CampusRule();
    final enrolled = selectionEnabled
        ? campusCoursesAfterTap(_selectedCourses, id, widget.selectionSessionIndex ?? 0)
            .where((course) => course != id)
        : widget.offer?.plans[id] ?? const <String>[];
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

  Widget _mapNode(String id) {
    final badge = _badge(id);
    final focus = id == _focus;
    final selected = _selectedCourses.contains(id);
    final passed = campusPassed(_run, id);
    final locked = _known(id) && campusGates(_run, id).isNotEmpty;
    final related = _focusBefore.contains(id) || _focusAfter.contains(id);
    final highlighted = widget.newlyUnlocked.contains(id);
    final color = selected
        ? _selectedFill
        : passed
            ? _leaf
            : locked
                ? courseLockedFill
                : focus
                    ? _gold
                    : related
                        ? _mist
                        : badge.color;
    final ink = selected
        ? _selectedInk
        : locked
            ? courseLockedInk
            : badge.ink;
    return Tooltip(
      message: _name(id),
      child: Material(
        key: ValueKey('course-node:$id'),
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: focus
                ? _focusInk
                : related
                    ? seafoam
                    : ink.withValues(alpha: .72),
            width: focus
                ? 3
                : related
                    ? 2
                    : 1,
          ),
        ),
        elevation: focus ? 3 : 1,
        shadowColor: const Color(0xff4d6650),
        child: Semantics(
          button: true,
          selected: focus,
          label: '${_code(id)} ${badge.label}',
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _select(id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: 112,
                minHeight: 58,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                child: Row(children: [
                  if (highlighted)
                    const SizedBox(
                      width: 27,
                      height: 25,
                      child: FittedBox(child: CourseUnlockMark()),
                    )
                  else
                    Icon(badge.icon, size: 18, color: ink),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_code(id),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: selected ? _selectedInk : gameInk,
                                fontSize: 13,
                                fontWeight: FontWeight.w900)),
                        Text(badge.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 10.5,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                color: ink)),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _mist = Color(0xffe4edf4);
const _subjectCopy = <String, (String, String)>{
  'MATH105': ('Limits, derivatives, and integrals.', '极限、导数和积分。'),
  'MATH202': ('Matrices, vector spaces, and eigenvalues.', '矩阵、向量空间和特征值。'),
  'CS101': ('Write and debug short programs.', '编写和调试小程序。'),
  'CS201': ('Data structures, algorithms, and running time.', '数据结构、算法和运行时间。'),
  'CS306': ('Processes, memory, scheduling, and files.', '进程、内存、调度和文件。'),
};
const _focusInk = Color(0xff6e6142);

class _MapPaper extends CustomPainter {
  const _MapPaper();

  @override
  void paint(Canvas canvas, Size size) {
    final pale = Paint()..color = const Color(0xffd3dbbf);
    for (double y = 13; y < size.height - 8; y += 19) {
      final stagger = (y ~/ 19).isEven ? 0 : 8;
      for (double x = 12 + stagger.toDouble(); x < size.width - 9; x += 17) {
        canvas.drawCircle(Offset(x, y), 1.2, pale);
      }
    }
  }

  @override
  bool shouldRepaint(_MapPaper oldDelegate) => false;
}

class CourseUnlockMark extends StatelessWidget {
  const CourseUnlockMark({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 620),
        builder: (context, progress, _) {
          final opened = progress >= .28;
          final pop = Curves.easeOutBack.transform(progress);
          return SizedBox(
            height: 39,
            width: 42,
            child: Stack(alignment: Alignment.center, children: [
              Transform.scale(
                scale: .76 + pop * .24,
                child: Icon(
                    opened ? Icons.lock_open_rounded : Icons.lock_rounded,
                    key: ValueKey(opened),
                    size: 27,
                    color: seafoam),
              ),
              if (opened)
                Positioned(
                  right: 1,
                  top: 1,
                  child: Transform.scale(
                    scale: pop,
                    child: const Icon(Icons.auto_awesome,
                        size: 15, color: _focusInk),
                  ),
                ),
            ]),
          );
        },
      );
}
