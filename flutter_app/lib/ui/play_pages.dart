import 'package:flutter/material.dart';

import '../domain/engine/game_engine.dart';
import '../domain/engine/scheduler.dart';
import '../domain/engine/campus_catalog.dart';
import '../domain/models/course.dart';
import '../domain/models/game.dart';
import 'game_controller.dart';
import 'reference_content.dart';
import 'theme.dart';
import 'widgets/time_slice_strip.dart';
import 'language.dart';

const strategyHelp = {
  SchedulingStrategy.fcfs: '先到先服务。按选课顺序优先完成队头，队尾可能饥饿。',
  SchedulingStrategy.sjf: '短作业优先。先给剩余工作量低的课程分配时间片。',
  SchedulingStrategy.rr: '轮转调度。每门课轮流获得 1 AP，再进入下一轮。',
  SchedulingStrategy.mlfq: '多级反馈队列。高优先级获得更多 AP，持续落后会降级。',
};

const semesterPadding = EdgeInsets.fromLTRB(16, 8, 16, 20);
const _courseColors = [
  seafoam,
  sky,
  sand,
  Color(0xff6b5476),
  Color(0xff8f4f4a),
  Color(0xff5f6f3e)
];

class RunPage extends StatelessWidget {
  const RunPage(
      {super.key,
      required this.controller,
      required this.onHome,
      required this.onConcept});
  final GameController controller;
  final VoidCallback onHome;
  final ValueChanged<int> onConcept;

  @override
  Widget build(BuildContext context) {
    final run = controller.save!.run;
    if (run == null) {
      return Center(
          child: FilledButton(
              onPressed: onHome, child: const GameText('返回首页开始游戏')));
    }
    return switch (run.phase) {
      GamePhase.registration => RegistrationPage(
          key: ValueKey(run.semester), controller: controller, run: run),
      GamePhase.planner => PlannerPage(
          key: ValueKey((run.semester, run.turn, run.strategy)),
          controller: controller,
          run: run),
      GamePhase.event => EventPage(
          key: ValueKey((run.semester, run.turn)),
          controller: controller,
          run: run,
          onConcept: onConcept),
      GamePhase.summary => _SummaryPage(controller: controller, run: run),
      GamePhase.track => _TrackPage(controller: controller, run: run),
      GamePhase.ending => _EndingPage(run: run, onHome: onHome),
    };
  }
}

class PhaseLayout extends StatelessWidget {
  const PhaseLayout(
      {super.key,
      required this.children,
      this.actions,
      this.header,
      this.surface = pageInk,
      this.reverse = false});
  final List<Widget> children;
  final Widget? actions;
  final Widget? header;
  final Color surface;
  final bool reverse;

  @override
  Widget build(BuildContext context) => Column(children: [
        if (header != null) header!,
        Expanded(
            child: ColoredBox(
                color: surface,
                child: ListView(
                    reverse: reverse,
                    padding: semesterPadding,
                    children: children))),
        if (actions != null)
          DecoratedBox(
            decoration: BoxDecoration(
                color: surface,
                border: const Border(top: BorderSide(color: panelLift))),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: actions!),
          ),
      ]);
}

class TermHeader extends StatelessWidget {
  const TermHeader(this.run, {super.key, required this.title, this.subtitle});
  final RunState run;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameText(
              '${semesterNames[run.semester]} · 第 ${run.semester + 1} / 8 学期'
              '${run.track == null ? '' : ' · ${run.track!.name.toUpperCase()}'}',
              style:
                  const TextStyle(color: seafoam, fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          GameText(title,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .copyWith(fontWeight: FontWeight.w800)),
          if (subtitle != null) ...[
            const SizedBox(height: 7),
            GameText(subtitle!,
                style: const TextStyle(color: softInk, height: 1.35)),
          ],
        ],
      );
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage(
      {super.key, required this.controller, required this.run});
  final GameController controller;
  final RunState run;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _electives = <String>{};
  String? _required;

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final catalog = widget.controller.catalog;
    final plan = run.plan;
    final enabled = !widget.controller.busy &&
        _electives.length == run.electiveSlots &&
        (plan.choice.isEmpty || _required != null);
    return PhaseLayout(
      actions: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: enabled
              ? () => widget.controller.dispatch(GameAction.register, {
                    'requiredChoice': _required,
                    'electives': _electives.toList(),
                  })
              : null,
          icon: const Icon(Icons.chevron_right),
          label: const GameText('开始学期'),
        ),
      ),
      children: [
        TermHeader(run, title: '学期注册', subtitle: '选好课程后点「开始学期」，确认的课表会自动保存。'),
        const SizedBox(height: 12),
        TermTimeline(active: run.semester),
        const SizedBox(height: 16),
        if (plan.requiredCourses.isNotEmpty)
          _SelectionGroup(
            title: '自动加入的必修课',
            children: [
              for (final id in plan.requiredCourses)
                ListTile(
                  leading: const Icon(Icons.lock_outline, color: seafoam),
                  title: GameText(catalog.courses[id]!.name),
                  subtitle: _CourseDetails(catalog.courses[id]!),
                ),
            ],
          ),
        if (plan.choice.isNotEmpty)
          _SelectionGroup(
            title: '方向必修 · 任选 1 门',
            children: [
              for (final id in plan.choice)
                RadioListTile<String>(
                  value: id,
                  groupValue: _required,
                  onChanged: widget.controller.busy
                      ? null
                      : (value) => setState(() => _required = value),
                  title: GameText(catalog.courses[id]!.name),
                  subtitle: _CourseDetails(catalog.courses[id]!),
                ),
            ],
          ),
        if (run.nextRetake case final id?)
          _SelectionGroup(
            title: '重修 · 占 1 个选修位',
            children: [
              ListTile(
                  leading: const Icon(Icons.replay),
                  title: GameText(catalog.courses[id]!.name),
                  subtitle: _CourseDetails(catalog.courses[id]!))
            ],
          ),
        if (run.electiveSlots > 0)
          _SelectionGroup(
            title: '选修 · 已选 ${_electives.length} / ${run.electiveSlots}',
            children: [
              for (final id in run.offered)
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  title: GameText(catalog.courses[id]!.name),
                  subtitle: _CourseDetails(catalog.courses[id]!),
                  value: _electives.contains(id),
                  onChanged: widget.controller.busy ||
                          (!_electives.contains(id) &&
                              _electives.length == run.electiveSlots)
                      ? null
                      : (value) => setState(() => value == true
                          ? _electives.add(id)
                          : _electives.remove(id)),
                ),
            ],
          ),
      ],
    );
  }
}

class _CourseDetails extends StatelessWidget {
  const _CourseDetails(this.course);
  final CourseDefinition course;

  @override
  Widget build(BuildContext context) {
    final note = campusCoursework[course.id]?.classroom;
    return GameText(
      '${course.code} · ${course.credits} 学分 · W ${course.workload} · 难度 ${course.difficulty}'
      '${course.group ? ' · 小组课' : ''}'
      '${note == null ? '' : '\n${context.choose(note.$1, note.$2)}'}',
      style: const TextStyle(color: softInk, height: 1.28),
    );
  }
}

class _SelectionGroup extends StatelessWidget {
  const _SelectionGroup({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Panel(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 12, 5),
                child: GameText(title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(color: seafoam))),
            ...children,
          ]),
        ),
      );
}

class TermTimeline extends StatelessWidget {
  const TermTimeline({super.key, this.active});
  final int? active;

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const GameText('AMCS 课程序列',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (i, name) in semesterNames.indexed)
                Container(
                  decoration: BoxDecoration(
                    color: i == active ? seafoam : panelLift,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  child: GameText(name,
                      style: TextStyle(
                          color: i == active ? pageInk : softInk,
                          fontSize: 12,
                          fontWeight:
                              i == active ? FontWeight.w700 : FontWeight.w400)),
                ),
            ],
          ),
          const SizedBox(height: 7),
          const GameText('大一下结束分流 · CS / MATH · 大四完成 Signature Work',
              style: TextStyle(color: softInk, fontSize: 12)),
        ]),
      );
}

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key, required this.controller, required this.run});
  final GameController controller;
  final RunState run;

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  Map<String, int> _draft = {};

  bool _canAdd(RunState run, CourseProcess course, Map<String, int> counts) {
    if ((counts[course.id] ?? 0) >= (run.caps[course.id] ?? 3)) return false;
    try {
      GameEngine.applyManualPlan(
          run, {...counts, course.id: (counts[course.id] ?? 0) + 1});
      return true;
    } on FormatException {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final controller = widget.controller;
    final slices = GameEngine.applyManualPlan(run, _draft);
    final counts = GameEngine.countSlices(slices);
    final palette = {
      for (final (index, c) in run.courses.indexed)
        c.id: _courseColors[index % _courseColors.length],
    };
    final label = {for (final c in run.courses) c.id: c.code};
    final abbreviations = {
      for (final (index, c) in run.courses.indexed)
        c.code: String.fromCharCode(65 + index),
    };
    final busy = controller.busy;
    return PhaseLayout(
      actions: Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.end,
          children: [
            OutlinedButton(
                onPressed: busy
                    ? null
                    : () => controller.dispatch(
                        GameAction.fastForward, {'allocation': _draft}),
                child: const GameText('快进本学期')),
            FilledButton.icon(
                onPressed: busy
                    ? null
                    : () => controller
                        .dispatch(GameAction.advance, {'allocation': _draft}),
                icon: const Icon(Icons.navigate_next),
                label: const GameText('执行本回合')),
          ]),
      children: [
        TermHeader(run,
            title: 'Scheduler Lab',
            subtitle: '第 ${run.turn} / 4 回合 · 每回合 8 AP'),
        if (run.deadline case final deadline?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ValueListenableBuilder<int>(
              valueListenable: controller.clock,
              builder: (context, now, child) => GameText(
                  '提交倒计时 · ${controller.secondsLeft(deadline, now)} 秒',
                  style: const TextStyle(
                      color: sand, fontWeight: FontWeight.w700)),
            ),
          ),
        const SizedBox(height: 12),
        Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 6, runSpacing: 2, children: [
              for (final strategy in SchedulingStrategy.values)
                ChoiceChip(
                  showCheckmark: false,
                  label: CampusChipLabel(
                    strategy.name.toUpperCase(),
                    selected: run.strategy == strategy,
                  ),
                  selected: run.strategy == strategy,
                  onSelected: busy || run.strategy == strategy
                      ? null
                      : (_) => controller.dispatch(GameAction.strategy, {
                            'strategy': strategy.name,
                          }),
                ),
            ]),
            GameText(strategyHelp[run.strategy]!,
                style: const TextStyle(color: softInk, height: 1.3)),
            if (_draft.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: GameText('切换策略会重新排课。执行回合时保存手动分配。',
                    style: TextStyle(color: sand)),
              ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xffede6d7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cardLine),
              ),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: TimeSliceStrip(
                  slices: [for (final id in slices) (label[id]!, palette[id]!)],
                  abbreviations: abbreviations,
                  totalAp: 8,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Wrap(spacing: 13, runSpacing: 3, children: [
              for (final c in run.courses)
                GameText('${abbreviations[c.code]} · ${c.code}',
                    style: TextStyle(color: palette[c.id], fontSize: 11)),
            ]),
          ]),
        ),
        const SizedBox(height: 13),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: GameText('课程进度', style: sectionStyle(context))),
          TextButton(
            onPressed: busy || _draft.isEmpty
                ? null
                : () => setState(() => _draft = {}),
            child: const GameText('恢复自动排课'),
          ),
        ]),
        for (final course in run.courses)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _CourseProgress(
              course: course,
              count: counts[course.id] ?? 0,
              color: palette[course.id]!,
              onRemove: busy || (counts[course.id] ?? 0) == 0
                  ? null
                  : () => setState(() {
                        _draft = {...counts, course.id: counts[course.id]! - 1};
                      }),
              onAdd: busy || !_canAdd(run, course, counts)
                  ? null
                  : () => setState(() {
                        _draft = {
                          ...counts,
                          course.id: (counts[course.id] ?? 0) + 1
                        };
                      }),
            ),
          ),
        GameText(
            '睡眠 ${run.sleep} · 理智 ${run.sanity} · 按当前进度折算 GPA ${run.forecast.toStringAsFixed(2)}',
            style: const TextStyle(color: softInk)),
      ],
    );
  }
}

class _CourseProgress extends StatelessWidget {
  const _CourseProgress({
    required this.course,
    required this.count,
    required this.color,
    required this.onRemove,
    required this.onAdd,
  });
  final CourseProcess course;
  final int count;
  final Color color;
  final VoidCallback? onRemove;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final forecast = (course.progress + GameEngine.gain(course, count))
        .clamp(0, 120)
        .floor();
    final removeLabel =
        context.choose('${course.code}: remove 1 AP', '${course.code} 减少 1 AP');
    final addLabel =
        context.choose('${course.code}: add 1 AP', '${course.code} 增加 1 AP');
    return Panel(
      padding: const EdgeInsets.fromLTRB(12, 9, 3, 9),
      child: Row(children: [
        Container(
          width: 4,
          height: 30,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(4)),
        ),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GameText(course.name,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          GameText(
              '${course.progress.floor()}% → $forecast% · L${course.mlfqLevel}'
              '${course.zeroStreak >= 2 ? ' · 饥饿预警' : ''}',
              style: TextStyle(
                  color: course.zeroStreak >= 2 ? sand : softInk,
                  fontSize: 12)),
          const SizedBox(height: 5),
          LinearProgressIndicator(
              value: forecast / 120,
              color: color,
              backgroundColor: panelLift,
              borderRadius: BorderRadius.circular(4)),
        ])),
        IconButton(
            tooltip: removeLabel,
            onPressed: onRemove,
            icon:
                Icon(Icons.remove_circle_outline, semanticLabel: removeLabel)),
        GameText('$count',
            style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        IconButton(
            tooltip: addLabel,
            onPressed: onAdd,
            icon: Icon(Icons.add_circle_outline, semanticLabel: addLabel)),
      ]),
    );
  }
}

class EventPage extends StatefulWidget {
  const EventPage(
      {super.key,
      required this.controller,
      required this.run,
      required this.onConcept});
  final GameController controller;
  final RunState run;
  final ValueChanged<int> onConcept;

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final run = widget.run;
    final card = controller.catalog.events[run.event]!;
    final alternatives = eventChoices[card.id];
    final quote = classroomLines[card.id];
    return PhaseLayout(
      actions: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            if (alternatives != null)
              OutlinedButton(
                  onPressed: controller.busy
                      ? null
                      : () => controller
                          .dispatch(GameAction.resolve, {'accept': false}),
                  child: GameText(alternatives.$2)),
            FilledButton(
                onPressed: controller.busy
                    ? null
                    : () => controller
                        .dispatch(GameAction.resolve, {'accept': true}),
                child: GameText(alternatives?.$1 ?? '确认并结算')),
          ]),
      children: [
        TermHeader(run,
            title: '校园事件',
            subtitle: '第 ${run.turn} / 4 回合 · ${run.slices.length} AP 等待结算'),
        const SizedBox(height: 16),
        Panel(
          color: panelLift,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.bolt, color: sand, size: 34),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 230),
              child: Column(
                key: ValueKey(_flipped),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextBlock(_flipped ? card.concept : card.name,
                      _flipped ? eventNotes[card.id]! : card.effect),
                  if (!_flipped && quote != null) ...[
                    const SizedBox(height: 10),
                    Text(context.choose(quote.$1, quote.$2),
                        style: const TextStyle(color: sand)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              TextButton.icon(
                  onPressed: () => setState(() => _flipped = !_flipped),
                  icon: const Icon(Icons.flip),
                  label: GameText(_flipped ? '查看事件效果' : '翻看 OS 概念')),
              if (_flipped)
                TextButton(
                    onPressed: () => widget.onConcept(card.id),
                    child: const GameText('打开知识库')),
            ]),
          ]),
        ),
        if (run.difficulty == GameDifficulty.hell)
          const Padding(
              padding: EdgeInsets.only(top: 13),
              child: GameText('地狱模式 · 事件负面数值增加 50%',
                  style: TextStyle(color: sand))),
      ],
    );
  }
}

class _SummaryPage extends StatelessWidget {
  const _SummaryPage({required this.controller, required this.run});
  final GameController controller;
  final RunState run;

  @override
  Widget build(BuildContext context) {
    final term = run.history.last;
    final advance = run.semester == 7
        ? '查看最终结局'
        : run.semester == 1
            ? '选择专业方向'
            : '进入下一学期';
    return PhaseLayout(
      actions: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: controller.busy
                ? null
                : () => controller.dispatch(GameAction.next),
            child: GameText(advance),
          )),
      children: [
        TermHeader(run, title: '学期结算', subtitle: '成绩按学分加权。每次期中警告会降低该门课的绩点。'),
        const SizedBox(height: 13),
        Panel(
            child: Wrap(spacing: 24, runSpacing: 11, children: [
          StatTile('学期 GPA', term.gpa.toStringAsFixed(2)),
          StatTile('累计 GPA', run.cumulativeGpa.toStringAsFixed(2)),
          StatTile('目标 GPA', run.targetGpa.toStringAsFixed(1)),
          StatTile('完成回合', '${run.rounds} / 32'),
        ])),
        const SizedBox(height: 12),
        for (final grade in term.grades)
          ListTile(
            title: GameText(grade.name),
            subtitle: GameText(
                '${grade.progress.floor()}% · ${grade.credits} 学分'
                '${grade.warning ? ' · 期中警告' : ''}${grade.requiredCourse && grade.letter == 'F' ? ' · 进入重修队列' : ''}'),
            trailing: GameText(grade.letter,
                style: TextStyle(
                    color: grade.letter == 'F' ? alert : seafoam,
                    fontSize: 23)),
          ),
      ],
    );
  }
}

class _TrackPage extends StatelessWidget {
  const _TrackPage({required this.controller, required this.run});
  final GameController controller;
  final RunState run;

  @override
  Widget build(BuildContext context) => PhaseLayout(children: [
        TermHeader(run,
            title: '选择 AMCS Track', subtitle: '专业方向将改变后六学期的必修与选修池。'),
        const SizedBox(height: 14),
        for (final (track, title, detail) in const [
          (Track.cs, 'CS · 计算机科学', '离散数学、计算机组成、算法，随后从操作系统、数据库和网络中三选一。'),
          (Track.math, 'MATH · 数学', '高等微积分、ODE、复分析和实分析，随后进入理论与应用数学两组选择。'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Panel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  TextBlock(title, detail),
                  const SizedBox(height: 9),
                  FilledButton(
                      onPressed: controller.busy
                          ? null
                          : () => controller.dispatch(
                              GameAction.chooseTrack, {'track': track.name}),
                      child: GameText('选择 ${track.name.toUpperCase()}')),
                ])),
          ),
        TextButton(
            onPressed: controller.busy ? null : () => confirmDecline(context),
            child: const GameText('转专业，结束本局')),
      ]);

  Future<void> confirmDecline(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const GameText('结束当前学业？'),
        content: const GameText('本局会进入「转专业跑路」结局，已获得的图鉴会保留。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const GameText('继续选择')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const GameText('确认结束')),
        ],
      ),
    );
    if (confirm == true) {
      await controller.dispatch(GameAction.chooseTrack, {'track': null});
    }
  }
}

class _EndingPage extends StatelessWidget {
  const _EndingPage({required this.run, required this.onHome});
  final RunState run;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final ending = endingText[run.ending]!;
    return PhaseLayout(
      actions: SizedBox(
          width: double.infinity,
          child:
              FilledButton(onPressed: onHome, child: const GameText('返回主页'))),
      children: [
        Panel(
            color: panelLift,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Image.asset('assets/ui/reward_star.png',
                  width: 44,
                  height: 44,
                  filterQuality: FilterQuality.none,
                  excludeFromSemantics: true),
              const SizedBox(height: 14),
              GameText(ending.$1,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 9),
              GameText(ending.$2,
                  style: const TextStyle(color: softInk, height: 1.45)),
            ])),
        const SizedBox(height: 12),
        Panel(
            child: Wrap(spacing: 24, runSpacing: 16, children: [
          StatTile('累计 GPA', run.cumulativeGpa.toStringAsFixed(2)),
          StatTile('获得记忆点', '+${run.reward} MP'),
          StatTile('完成回合', '${run.rounds} / 32'),
          StatTile('分配 AP', '${run.apTotal}'),
          StatTile('事件卡', '${run.eventsSeen}'),
          StatTile('饥饿警告', '${run.starvations}', color: sand),
        ])),
      ],
    );
  }
}
