import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../language.dart';
import '../theme.dart';

class CampusMiniGameDialog extends StatefulWidget {
  const CampusMiniGameDialog(
      {super.key, required this.game, required this.variant});
  final CampusMiniGame game;
  final int variant;
  @override
  State<CampusMiniGameDialog> createState() => _CampusMiniGameDialogState();
}

class _CampusMiniGameDialogState extends State<CampusMiniGameDialog> {
  final moves = <int>[];
  Timer? timer;
  late int direction = widget.variant.isEven ? 1 : 3;
  Offset drag = Offset.zero;
  ArcadeBoard get board => widget.game.play(moves, widget.variant);
  void step(int d) {
    if (board.over) return;
    setState(() => moves.add(d));
    if (board.over) timer?.cancel();
  }

  void turn(int d) {
    if (board.over) return;
    if (!widget.game.snake) {
      step(d);
      return;
    }
    if (board.body.length > 1 && (direction + 2) % 4 == d) return;
    direction = d;
    if (timer == null) {
      step(direction);
      if (!board.over) {
        timer = Timer.periodic(
            const Duration(milliseconds: 720), (_) => step(direction));
      }
    }
  }

  void restart() {
    timer?.cancel();
    timer = null;
    setState(() {
      moves.clear();
      direction = widget.variant.isEven ? 1 : 3;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final state = board;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final instructions = game.snake
        ? context.choose(
            'Steer with the arrows. Eat three apples and avoid walls and your tail.',
            '点方向键开动，吃三颗苹果。别撞墙，也别咬到尾巴。')
        : context.choose('Move with the arrows or swipe to collect three keys.',
            '用方向键或滑动移动小人，捡齐三把钥匙');
    return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(
                      child: SingleChildScrollView(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(context.choose(game.title.$1, game.title.$2),
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(state.over
                        ? (state.points == 3
                            ? context.choose('All three collected!', '全收集！')
                            : context.choose('Round over', '本局结束'))
                        : instructions),
                    const SizedBox(height: 6),
                    Text(
                        context.choose(
                            '${state.points}/3 · Life +${state.points}',
                            '${state.points}/3 · 生活 +${state.points}'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    GestureDetector(
                        onPanStart: (_) => drag = Offset.zero,
                        onPanUpdate: (e) => drag += e.delta,
                        onPanEnd: (_) {
                          if (drag.distance < 10) return;
                          turn(drag.dx.abs() > drag.dy.abs()
                              ? (drag.dx > 0 ? 1 : 3)
                              : (drag.dy > 0 ? 2 : 0));
                        },
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 230),
                            child: AspectRatio(
                                aspectRatio: 1,
                                child: Stack(children: [
                                  for (var cell = 0; cell < 25; cell++)
                                    Align(
                                        alignment: Alignment((cell % 5) / 2 - 1,
                                            (cell ~/ 5) / 2 - 1),
                                        child: FractionallySizedBox(
                                            widthFactor: .2,
                                            heightFactor: .2,
                                            child: Container(
                                                margin: const EdgeInsets.all(1),
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    color: state.walls
                                                            .contains(cell)
                                                        ? const Color(
                                                            0xff42644d)
                                                        : state.body
                                                                .skip(1)
                                                                .contains(cell)
                                                            ? const Color(
                                                                0xff66a346)
                                                            : const Color(
                                                                0xffe9f2e0)),
                                                child: state.target == cell
                                                    ? Icon(
                                                        game.snake
                                                            ? Icons.apple
                                                            : Icons
                                                                .vpn_key_rounded,
                                                        color: const Color(
                                                            0xffb55a20))
                                                    : null))),
                                  AnimatedAlign(
                                      duration: reduced
                                          ? Duration.zero
                                          : const Duration(milliseconds: 130),
                                      alignment: Alignment(
                                          (state.body.first % 5) / 2 - 1,
                                          (state.body.first ~/ 5) / 2 - 1),
                                      child: FractionallySizedBox(
                                          widthFactor: .2,
                                          heightFactor: .2,
                                          child: Icon(
                                              game.snake
                                                  ? Icons.pets
                                                  : Icons
                                                      .directions_walk_rounded,
                                              color: const Color(0xff115d47),
                                              size: 30))),
                                ])))),
                  ]))),
                  Wrap(alignment: WrapAlignment.center, children: [
                    for (final d in [3, 0, 2, 1])
                      IconButton(
                          key: ValueKey('arcade-move-$d'),
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                          tooltip: context.choose(
                              ['Up', 'Right', 'Down', 'Left'][d],
                              ['向上', '向右', '向下', '向左'][d]),
                          onPressed: state.over ? null : () => turn(d),
                          icon: Icon([
                            Icons.arrow_upward,
                            Icons.arrow_forward,
                            Icons.arrow_downward,
                            Icons.arrow_back
                          ][d])),
                  ]),
                  Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.choose('Skip', '跳过'))),
                    if (state.over && state.points < 3)
                      TextButton(
                          onPressed: restart,
                          child: Text(context.choose('Retry', '再来一次'))),
                    FilledButton(
                        onPressed: state.points == 0
                            ? null
                            : () => Navigator.pop(context, List.of(moves)),
                        child: Text(context.choose('Keep result', '收下奖励'))),
                  ]),
                ]))));
  }
}

class CampusSeatSprint extends StatefulWidget {
  const CampusSeatSprint({super.key, required this.courses, this.crowded});
  final List<(String, String)> courses;
  final String? crowded;

  @override
  State<CampusSeatSprint> createState() => _CampusSeatSprintState();
}

class _CampusSeatSprintState extends State<CampusSeatSprint> {
  Timer? _timer;
  int _beat = 0;
  bool _started = false;
  String? _priority;
  final _captures = <String, int>{};

  void _start() {
    _timer?.cancel();
    setState(() {
      _captures.clear();
      _beat = 0;
      _started = true;
    });
    _claimPriority();
    if (_ended) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _beat++;
        _claimPriority();
      });
      if (_ended) timer.cancel();
    });
  }

  void _claimPriority() {
    final index = widget.courses.indexWhere((course) => course.$1 == _priority);
    if (index >= 0 &&
        campusSeatOpen(index, _beat, crowded: _priority == widget.crowded)) {
      _captures.putIfAbsent(_priority!, () => _beat);
    }
  }

  int? _nextOpening(int index, bool hot) {
    for (var next = _beat + 1; next < campusSeatSeconds; next++) {
      if (campusSeatOpen(index, next, crowded: hot)) return next - _beat;
    }
    return null;
  }

  bool get _ended =>
      _beat >= campusSeatSeconds || _captures.length == widget.courses.length;

  void _catch(String id, int index) {
    if (!_started ||
        _ended ||
        _captures.containsKey(id) ||
        !campusSeatOpen(index, _beat, crowded: widget.crowded == id)) {
      return;
    }
    setState(() => _captures[id] = _beat);
    if (_ended) _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(context.choose('Course seat rush', '限时抢课')),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  !_started
                      ? context.choose(
                          'You have 9 seconds. Queue for one course to claim its first opening automatically. Tap other courses as seats appear.',
                          '你有 9 秒。可以先排一门优先课，放位时自动拿下；倒计时中自己点抢其他课程。')
                      : _ended
                          ? context.choose('Seats secured: ${_captures.length}',
                              '本轮抢到 ${_captures.length} 门')
                          : context.choose(
                              '${campusSeatSeconds - _beat}s left · ${_captures.length} secured',
                              '剩 ${campusSeatSeconds - _beat} 秒 · 已抢 ${_captures.length} 门'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              if (!_started)
                Wrap(spacing: 6, children: [
                  for (final course in widget.courses)
                    ChoiceChip(
                        key: ValueKey('seat-priority-${course.$1}'),
                        showCheckmark: false,
                        label: CampusChipLabel(
                          context.choose(
                              'Queue: ${course.$2}', '优先排 ${course.$2}'),
                          selected: _priority == course.$1,
                        ),
                        selected: _priority == course.$1,
                        onSelected: (selected) => setState(
                            () => _priority = selected ? course.$1 : null)),
                ]),
              if (_started && !_ended) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(value: 1 - _beat / campusSeatSeconds),
              ],
              for (final (index, course) in widget.courses.indexed)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Builder(builder: (context) {
                      final caught = _captures.containsKey(course.$1);
                      final hot = widget.crowded == course.$1;
                      final open = _started &&
                          !_ended &&
                          !caught &&
                          campusSeatOpen(index, _beat, crowded: hot);
                      final next = _nextOpening(index, hot);
                      final status = caught
                          ? context.choose('Secured', '已抢到')
                          : open
                              ? context.choose('Open!', '有位，抢！')
                              : _ended
                                  ? context.choose('Missed', '未抢到')
                                  : !_started
                                      ? (hot
                                          ? context.choose('Popular', '热门')
                                          : context.choose('Ready', '就绪'))
                                      : next == null
                                          ? context.choose('Closed', '本轮已满')
                                          : context.choose('Opens in ${next}s',
                                              '$next 秒后放位');
                      return FilledButton.tonalIcon(
                        key: ValueKey('seat-grab-${course.$1}'),
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            backgroundColor: const Color(0xff176b50),
                            foregroundColor: Colors.white,
                            disabledForegroundColor:
                                caught ? const Color(0xff28583f) : null,
                            disabledBackgroundColor:
                                caught ? const Color(0xffc9eeda) : null),
                        onPressed: open ? () => _catch(course.$1, index) : null,
                        icon: Icon(caught
                            ? Icons.check_circle
                            : open
                                ? Icons.touch_app
                                : Icons.event_seat_outlined),
                        label: Text(_started &&
                                !caught &&
                                !_ended &&
                                _priority == course.$1
                            ? context.choose('${course.$2} · Queued · $status',
                                '${course.$2} · 优先排队 · $status')
                            : '${course.$2} · $status'),
                      );
                    })),
            ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.choose('Back', '返回'))),
          if (!_started || _ended && _captures.isEmpty)
            FilledButton(
                key: const ValueKey('seat-start'),
                onPressed: _start,
                child: Text(!_started
                    ? context.choose('Start countdown', '开始倒计时')
                    : context.choose('Try again', '再抢一次'))),
          if (_started && _captures.isNotEmpty)
            FilledButton(
                key: const ValueKey('seat-choose'),
                onPressed: () => Navigator.pop(context, Map.of(_captures)),
                child: Text(context.choose('Choose timetable', '挑选课表'))),
        ],
      );
}
