part of 'campus_tree.dart';

extension _CampusTreeMap on _CampusTreeState {
  Widget _compactMap(List<String> courses) {
    final generalLabel = context.choose('General', '通识');
    final columns = courses.map(_courseColumn).toSet().toList()
      ..sort((a, b) {
        if (a == generalLabel) return 1;
        if (b == generalLabel) return -1;
        return a.compareTo(b);
      });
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

  Widget _mapNode(String id) {
    final badge = _badge(id);
    final focus = id == _focus;
    final selected = _selectedCourses.contains(id);
    final passed = campusPassed(_run, id);
    final locked = _known(id) && campusGates(_run, id, _selectedCourses.where((other) => other != id)).isNotEmpty;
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
