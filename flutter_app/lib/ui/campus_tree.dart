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

typedef _Badge = ({String label, IconData icon, Color color, Color ink});

class CampusTree extends StatefulWidget {
  const CampusTree(
      {super.key,
      required this.run,
      this.catalog,
      this.offer,
      this.courseIds,
      this.startAt,
      this.newlyUnlocked = const {}});

  final CampusRun run;
  final GameCatalog? catalog;
  final CampusOffer? offer;
  final List<String>? courseIds;
  final String? startAt;
  final Set<String> newlyUnlocked;

  @override
  State<CampusTree> createState() => _CampusTreeState();
}

class _CampusTreeState extends State<CampusTree> {
  final _history = <String>[];
  final _bodyScroll = ScrollController();
  late String _focus;

  CampusRun get _run => widget.run;

  @override
  void initState() {
    super.initState();
    final core = majorPack(_run.majorId).coreCourseIds;
    _focus = widget.startAt ?? (core.isEmpty ? 'MATH105' : core.first);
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
    if (id == _focus) return;
    HapticFeedback.selectionClick();
    setState(() {
      _history.add(_focus);
      _focus = id;
    });
    _top();
  }

  void _back() {
    if (_history.isEmpty) return;
    setState(() {
      _focus = _history.removeLast();
    });
    _top();
  }

  void _top() {
    if (_bodyScroll.hasClients) _bodyScroll.jumpTo(0);
  }

  List<String> _dependingOn(String id) => [
        for (final entry in campusRules.entries)
          if ((widget.courseIds == null ||
                  widget.courseIds!.contains(entry.key)) &&
              [...entry.value.before, ...entry.value.withCourse]
                  .any((group) => group.contains(id)))
            entry.key,
      ];

  List<String> get _index => {
        if (widget.courseIds case final courses?) ...courses,
        if (widget.courseIds == null) ...campusRules.keys,
        if (widget.courseIds == null)
          ...campusRules.values.expand((rule) => [
                ...rule.before.expand((group) => group),
                ...rule.withCourse.expand((group) => group),
                ...rule.excludes
              ]),
        ...?widget.offer?.choices,
        ...?widget.offer?.locked,
      }.toList()
        ..sort((a, b) => _code(a).compareTo(_code(b)));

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

  String _blocker(CourseGate gate) {
    final names = gate.ids.map(_code).join(context.choose(' or ', ' 或 '));
    return switch (gate.kind) {
      GateKind.before => context.choose('Pass $names first', '先通过 $names'),
      GateKind.together =>
        context.choose('Pass or take $names alongside', '先修或同修 $names'),
      GateKind.excluded =>
        context.choose('Conflicts with credit for $names', '与 $names 学分互斥'),
      GateKind.year =>
        context.choose('Opens in Year ${gate.year}', '第 ${gate.year} 学年起可选'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final rule = campusRules[_focus] ?? const CampusRule();
    final before = rule.before.expand((group) => group).toSet().toList();
    final together = rule.withCourse.expand((group) => group).toSet().toList();
    final after = CampusRun(_run.seed)
      ..session = _run.session
      ..sessionIndex = _run.sessionIndex
      ..completedCourseIds = {..._run.completedCourseIds, _focus}
      ..transcript = {..._run.transcript, _focus: 100};
    final next = _dependingOn(_focus);
    final downstream = {
      if (next.contains(_history.lastOrNull)) _history.last,
      ...next.where((id) => campusGates(after, id).isEmpty),
      ...next.where((id) => campusGates(after, id).isNotEmpty),
    }.toList();
    final plan = widget.offer?.plans[_focus] ?? const <String>[];
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 210);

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
        child: ListView(
          controller: _bodyScroll,
          padding: const EdgeInsets.fromLTRB(13, 5, 13, 24),
          children: [
            if (_history.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _back,
                  icon: const Icon(Icons.undo_rounded, size: 19),
                  label: Text(context.choose('Back to ${_code(_history.last)}',
                      '回到 ${_code(_history.last)}')),
                ),
              ),
            AnimatedSwitcher(
              duration: duration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                key: ValueKey(_focus),
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xffe9ecd9),
                      border: Border.all(color: _trailInk),
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: CustomPaint(
                      painter: const _MapPaper(),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 11, 8, 13),
                        child: Column(children: [
                          if (before.isNotEmpty)
                            _branch(
                              before,
                              context.choose('Pass first', '先修'),
                              incoming: true,
                              tile: (id) => _node(id, _badge(id)),
                            ),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: together.length > 1
                                    ? _partner(together[1], plan, left: true)
                                    : const SizedBox.shrink(),
                              ),
                              Expanded(
                                flex: 5,
                                child:
                                    _node(_focus, _badge(_focus), focus: true),
                              ),
                              Expanded(
                                flex: 3,
                                child: together.isNotEmpty
                                    ? _partner(together.first, plan)
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                          if (downstream.isNotEmpty)
                            _branch(
                              downstream,
                              context.choose('Leads to', '后续'),
                              incoming: false,
                              tile: (id) =>
                                  _node(id, _badge(id, projection: after)),
                            ),
                          if (together.isNotEmpty)
                            _caption(
                                Icons.link_rounded,
                                context.choose(
                                    'Linked course: before or together',
                                    '连线表示先修或同修'),
                                _lilacInk),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _details(
                    rule,
                    before.isEmpty && together.isEmpty && downstream.isEmpty,
                    downstream,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caption(IconData icon, String label, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          )
        ]),
      );

  Widget _partner(String id, List<String> plan, {bool left = false}) {
    const link = SizedBox(
      width: 13,
      height: 12,
      child: CustomPaint(painter: _CourseLinks(1, horizontal: true)),
    );
    return Row(children: [
      if (!left) link,
      Expanded(
          child: _node(id, _badge(id, connected: plan.contains(id)),
              compact: true)),
      if (left) link,
    ]);
  }

  Widget _branch(
    List<String> ids,
    String title, {
    required bool incoming,
    required Widget Function(String) tile,
  }) {
    final visible = ids.length <= 3 ? ids : ids.take(2).toList();
    final count = ids.length <= 3 ? ids.length : 3;
    final legend = _caption(
        incoming ? Icons.flag_outlined : Icons.alt_route_rounded,
        title,
        seafoam);
    final links = SizedBox(
      width: double.infinity,
      height: 26,
      child: CustomPaint(painter: _CourseLinks(count, incoming: incoming)),
    );
    return Column(children: [
      if (incoming) legend else links,
      Row(
        crossAxisAlignment:
            incoming ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          for (final id in visible)
            Expanded(
                child: Center(
                    child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 137),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: tile(id),
              ),
            ))),
          if (ids.length > 3)
            Expanded(
              child: Center(
                child: OutlinedButton(
                  onPressed: () => _openIndex(courses: ids),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: panelInk,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                  ),
                  child: Text(
                      context.choose(
                          '+${ids.length - 2} more', '另有 ${ids.length - 2} 门'),
                      textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
      if (incoming) links else legend,
    ]);
  }

  Widget _details(CampusRule rule, bool isolated, List<String> downstream) {
    final gates =
        campusGates(_run, _focus, widget.offer?.plans[_focus] ?? const []);
    String alternatives(List<List<String>> groups) => groups.map((group) {
          final names = group.map(_code).join(context.choose(' or ', ' 或 '));
          return group.length > 1 && groups.length > 1 ? '($names)' : names;
        }).join(context.choose(' + ', ' ＋ '));
    final requirements = [
      if (gates.isNotEmpty && !campusPassed(_run, _focus))
        _blocker(gates.first),
      if (rule.before.isNotEmpty)
        context.choose('Prerequisites: ${alternatives(rule.before)}',
            '前置课程：${alternatives(rule.before)}'),
      if (rule.withCourse.isNotEmpty)
        context.choose(
            'Prerequisite or corequisite: ${alternatives(rule.withCourse)}',
            '先修或并修：${alternatives(rule.withCourse)}'),
      if (downstream.isNotEmpty)
        context.choose('Unlocks: ${downstream.map(_code).join(', ')}',
            '解锁后置课：${downstream.map(_code).join('、')}'),
      if (isolated && gates.isEmpty)
        context.choose('No linked courses', '这门课没有相连的路线'),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: _trailInk),
        borderRadius: BorderRadius.circular(16),
        color: panelInk,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_name(_focus),
              style: const TextStyle(fontWeight: FontWeight.w900)),
          for (final hint in requirements.toSet())
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(hint, style: const TextStyle(color: softInk)),
            ),
        ]),
      ),
    );
  }

  Widget _node(String id, _Badge badge,
      {bool focus = false, bool compact = false}) {
    final highlighted = widget.newlyUnlocked.contains(id);
    final portrait = focus
        ? id.startsWith('CS')
            ? Icons.terminal_rounded
            : id.startsWith('MATH') || id.startsWith('STAT')
                ? Icons.functions_rounded
                : Icons.auto_stories_rounded
        : badge.icon;
    return Material(
      key: ValueKey('course-node:$id'),
      color: focus ? _gold : badge.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(focus ? 23 : 14),
        side: BorderSide(
            color: focus ? _focusInk : badge.ink.withValues(alpha: .58),
            width: focus ? 2 : 1),
      ),
      elevation: focus ? 3 : 1,
      shadowColor: const Color(0xff4d6650),
      child: Semantics(
        button: !focus,
        selected: focus,
        label: compact ? badge.label : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(focus ? 23 : 14),
          onTap: focus ? null : () => _select(id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 68, minHeight: 50),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: compact ? 3 : 5, vertical: focus ? 7 : 5),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (highlighted)
                  const CourseUnlockMark()
                else if (focus)
                  Transform.rotate(
                    angle: -.11,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: panelInk,
                        border: Border.all(color: _focusInk),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(portrait, size: 27, color: _focusInk),
                    ),
                  )
                else
                  Icon(portrait, size: 20, color: badge.ink),
                const SizedBox(height: 3),
                Text(_code(id),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: focus ? 19 : 14,
                        fontWeight: FontWeight.w900)),
                if (!compact)
                  Text(badge.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: badge.ink))
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

const _mist = Color(0xffe4edf4);
const _focusInk = Color(0xff6e6142);

class _CourseLinks extends CustomPainter {
  const _CourseLinks(this.count,
      {this.incoming = false, this.horizontal = false});

  final int count;
  final bool incoming;
  final bool horizontal;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = horizontal ? _lilacInk : seafoam
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final middle = size.height / 2;
    if (horizontal) {
      canvas.drawLine(Offset(1, middle), Offset(size.width - 1, middle), ink);
      return;
    }
    final center = size.width / 2;
    final hub = Offset(center, middle);
    final spineEnd = Offset(center, incoming ? size.height : 0);
    canvas.drawLine(spineEnd, hub, ink);
    for (var i = 0; i < count; i++) {
      final x = size.width * (i + .5) / count;
      final edge = incoming ? 0.0 : size.height;
      canvas.drawPath(
        Path()
          ..moveTo(center, middle)
          ..cubicTo((center + x) / 2, middle, x, middle, x, edge),
        ink,
      );
    }
    canvas.drawCircle(hub, 3, Paint()..color = seafoam);
  }

  @override
  bool shouldRepaint(_CourseLinks oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.incoming != incoming ||
      oldDelegate.horizontal != horizontal;
}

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
