import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart' show campusDiningTasks;
import '../domain/engine/campus_expression.dart';
import '../domain/engine/campus_session_engine.dart';
import '../domain/engine/game_engine.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/campus_session.dart';
import '../domain/models/game.dart';
import 'campus_session_text.dart';
import 'game_controller.dart';
import 'language.dart';
import 'play_pages.dart' show PhaseLayout;
import 'theme.dart';
import 'widgets/campus_item_icon.dart';
import 'widgets/campus_portrait.dart';

class CampusSessionPage extends StatelessWidget {
  const CampusSessionPage(this.controller, {super.key});

  final GameController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final session = controller.save!.campusSession;
          return Scaffold(
            appBar: AppBar(
              title: Text(context.choose('Seven-week Session', '七周 Session')),
            ),
            body: SafeArea(
              child: _SessionStep(
                key: ValueKey((session?.id, session?.week, session?.phase)),
                controller: controller,
                session: session,
              ),
            ),
          );
        },
      );
}

class _SessionStep extends StatefulWidget {
  const _SessionStep({
    super.key,
    required this.controller,
    required this.session,
  });

  final GameController controller;
  final CampusSession? session;

  @override
  State<_SessionStep> createState() => _SessionStepState();
}

class _SessionStepState extends State<_SessionStep> {
  late SessionFocus? _focus = widget.session?.focus;
  final _activities = <SessionActivity>[];
  bool _takeOpportunity = false;
  bool _showDining = false;
  String? _mealId;
  bool _newSession = false;
  bool _failed = false;
  SessionReadingChoice? _readingChoice;
  Timer? _reviewTapGuard;

  CampusSession get _session => widget.session!;
  bool get _busy => widget.controller.busy;
  int get _used => _activities.length + (_takeOpportunity ? 1 : 0);
  int get _remaining => _session.weekBudget - _used;

  @override
  void initState() {
    super.initState();
    if (widget.session?.phase == SessionPhase.review) {
      // The second tap on Confirm must not hit Next at the same location.
      _reviewTapGuard = Timer(const Duration(milliseconds: 350), () {
        setState(() => _reviewTapGuard = null);
      });
    }
  }

  @override
  void dispose() {
    _reviewTapGuard?.cancel();
    super.dispose();
  }

  Future<void> _send(String action, [Json args = const {}]) async {
    if (_busy) return;
    setState(() => _failed = false);
    final saved = await widget.controller.dispatch(GameAction.campusSession, {
      'action': action,
      if (widget.session case final session?) ...{
        'id': session.id,
        'week': session.week,
      },
      ...args,
    });
    if (mounted && !saved) setState(() => _failed = true);
  }

  Widget _title(String text) => Text(text, style: sectionStyle(context));

  Widget _footer(String label, VoidCallback? action, {String? hint}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hint != null) Text(hint, textAlign: TextAlign.center),
          if (_failed)
            Text(
              context.choose(
                  'Progress could not be saved. Try again.', '进度保存失败，请重试'),
              textAlign: TextAlign.center,
            ),
          FilledButton(
            key: const ValueKey('session-primary'),
            onPressed: _busy ? null : action,
            child: Text(label, textAlign: TextAlign.center),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (_newSession || widget.session == null) return _setup();
    return switch (_session.phase) {
      SessionPhase.planning => _planning(),
      SessionPhase.review => _review(),
      SessionPhase.readingDay => _readingDay(),
      SessionPhase.finished => _finals(),
    };
  }

  Widget _setup() => PhaseLayout(
        actions: _footer(
          context.choose('Start Session', '开始 Session'),
          _focus == null ? null : () => _send('start', {'focus': _focus!.name}),
        ),
        children: [
          _title(context.choose('Pick your starting goal', '选择开局目标')),
          const SizedBox(height: 6),
          Text(context.choose(
            'This is one of DKU’s two seven-week Sessions in a semester. You can change your focus each week.',
            '一个学期有两个七周 Session。每周都可以调整重心。',
          )),
          const SizedBox(height: 12),
          for (final focus in SessionFocus.values)
            _choice(
              key: ValueKey('session-start-${focus.name}'),
              title: sessionFocusLabel(context, focus),
              detail: sessionFocusDetail(context, focus),
              selected: _focus == focus,
              onTap: () => setState(() => _focus = focus),
            ),
        ],
      );

  Widget _choice({
    required Key key,
    required String title,
    required String detail,
    required bool selected,
    required VoidCallback onTap,
    bool enabled = true,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OutlinedButton(
          key: key,
          onPressed: _busy || !enabled ? null : onTap,
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: selected ? panelLift : null,
            side: BorderSide(color: selected ? seafoam : panelLift, width: 2),
            padding: const EdgeInsets.all(12),
          ),
          child: Semantics(
            selected: selected,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(detail),
              ],
            ),
          ),
        ),
      );

  String get _weekTitle => context.choose(
        'Week ${_session.week} / ${CampusSession.weeks}',
        '第 ${_session.week} / ${CampusSession.weeks} 周',
      );

  Widget _planning() {
    final deadline = CampusSessionEngine.deadline(_session.week);
    final opportunity =
        CampusSessionEngine.opportunity(_session, _session.week);
    final budget = _session.weekBudget;
    final surprise = CampusSessionEngine.surprises.contains(opportunity);
    final option = opportunity == null
        ? null
        : _choice(
            key: ValueKey('session-opportunity-${opportunity.name}'),
            title: sessionOpportunityLabel(context, opportunity),
            detail: sessionOpportunityDetail(context, opportunity),
            selected: _takeOpportunity,
            enabled: _remaining > 0 || _takeOpportunity,
            onTap: () => setState(() => _takeOpportunity = !_takeOpportunity),
          );
    return PhaseLayout(
      actions: _footer(
        context.choose('Confirm week', '确认本周'),
        _used < CampusSession.minAllocation
            ? null
            : () => _send('confirm', {
                  'focus': _focus!.name,
                  'activities':
                      _activities.map((activity) => activity.name).toList(),
                  if (_takeOpportunity) 'opportunity': opportunity!.name,
                  if (_mealId != null) 'mealId': _mealId,
                }),
        hint: budget == CampusSession.timeSlots
            ? context.choose(
                '$_remaining of $budget slots left · Use 2–3',
                '剩余 $_remaining / $budget 格 · 分配 2–3 格',
              )
            : context.choose(
                '$_remaining of $budget slots left · Use both',
                '剩余 $_remaining / $budget 格 · 分配 2 格',
              ),
      ),
      children: [
        _title(_weekTitle),
        const SizedBox(height: 4),
        if (deadline != null)
          _deadline(deadline)
        else
          Text(context.choose('No deadline this week', '本周无截止事项')),
        if (budget < CampusSession.timeSlots)
          Text(context.choose(
              'Last week’s extra lab work leaves you two slots this week.',
              '上周加测的收尾占了一格。本周还可安排两格。')),
        if (surprise && option != null) ...[
          const SizedBox(height: 10),
          _title(context.choose('Unexpected opening', '本周临时机会')),
          option,
        ],
        const SizedBox(height: 10),
        Text(context.choose('This week’s focus', '本周重心')),
        Wrap(
          spacing: 6,
          children: [
            for (final focus in SessionFocus.values)
              ChoiceChip(
                key: ValueKey('session-focus-${focus.name}'),
                label: Text(sessionFocusLabel(context, focus)),
                showCheckmark: false,
                selected: _focus == focus,
                onSelected:
                    _busy ? null : (_) => setState(() => _focus = focus),
              ),
          ],
        ),
        if (_session.energy < CampusSessionEngine.steadyEnergy)
          Text(context.choose(
            'Low energy slows study and project work this week.',
            '本周精力偏低。补课和项目推进都会慢一些。',
          ))
        else
          Text(context.choose(
            'Energy ${_session.energy}/${CampusRun.maxEnergy}',
            '精力 ${_session.energy}/${CampusRun.maxEnergy}',
          )),
        for (final activity in SessionActivity.values) _actionRow(activity),
        if (_activities.contains(SessionActivity.rest)) _diningChoice(),
        if (option != null && !surprise)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: option,
          ),
      ],
    );
  }

  Widget _diningChoice() => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton(
              key: const ValueKey('session-dining'),
              onPressed: _busy
                  ? null
                  : () => setState(() {
                        _showDining = !_showDining;
                        if (!_showDining) _mealId = null;
                      }),
              child: Text(_showDining
                  ? context.choose('Use regular rest', '改为普通休息')
                  : context.choose('Eat at the dining hall', '去食堂吃饭')),
            ),
            if (_showDining) ...[
              Text(context.choose(
                'This meal uses one planned recovery slot and restores the same energy as rest.',
                '这餐使用已安排的一格恢复。效果和普通休息相同。',
              )),
              Wrap(
                spacing: 6,
                children: [
                  for (final dish in campusDiningTasks)
                    ChoiceChip(
                      key: ValueKey('session-dish-${dish.id}'),
                      avatar: switch (CampusItem.food(dish.id)) {
                        final item? => CampusItemIcon(item),
                        null => null,
                      },
                      label: Text(context.choose(dish.title.$1, dish.title.$2)),
                      selected: _mealId == dish.id,
                      onSelected: _busy
                          ? null
                          : (selected) => setState(
                              () => _mealId = selected ? dish.id : null),
                    ),
                ],
              ),
            ],
          ],
        ),
      );

  Widget _deadline(SessionDeadline deadline) => Text(switch (deadline) {
        SessionDeadline.firstAssignment => context.choose(
            '${sessionDeadlineLabel(context, deadline)} · Prep ${_session.preparation}/${CampusSessionEngine.assignmentTarget}',
            '${sessionDeadlineLabel(context, deadline)} · 准备度 ${_session.preparation}/${CampusSessionEngine.assignmentTarget}',
          ),
        SessionDeadline.milestone => context.choose(
            '${sessionDeadlineLabel(context, deadline)} · Progress ${_session.project}/${CampusSessionEngine.milestoneTarget}',
            '${sessionDeadlineLabel(context, deadline)} · 进度 ${_session.project}/${CampusSessionEngine.milestoneTarget}',
          ),
        _ => sessionDeadlineLabel(context, deadline),
      });

  Widget _actionRow(SessionActivity activity) {
    final count = _activities.where((value) => value == activity).length;
    final label = sessionActivityLabel(context, activity);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$label · ${context.choose('1 slot', '1 格')}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(sessionActivityDetail(context, activity)),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('session-remove-${activity.name}'),
            tooltip: context.choose('Remove $label', '减少$label'),
            onPressed: _busy || count == 0
                ? null
                : () => setState(() {
                      _activities.remove(activity);
                      if (!_activities.contains(SessionActivity.rest)) {
                        _showDining = false;
                        _mealId = null;
                      }
                    }),
            icon: const Text('−', style: TextStyle(fontSize: 22)),
          ),
          Text('$count'),
          IconButton(
            key: ValueKey('session-add-${activity.name}'),
            tooltip: context.choose('Add $label', '增加$label'),
            onPressed: _busy || _remaining == 0
                ? null
                : () => setState(() => _activities.add(activity)),
            icon: const Text('+', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
  }

  String _nextUp() {
    final nextWeek = _session.week + 1;
    if (_session.shortenedWeek == nextWeek) {
      return context.choose(
          'Wrapping up the extra lab work leaves two slots next week.',
          '加测后的收尾会占一格。下周可安排两格。');
    }
    if (_session.week == CampusSession.weeks) {
      return context.choose(
          'Reading days and finals come next.', '接下来是阅读日和期末考试。');
    }
    final opportunity = CampusSessionEngine.opportunity(_session, nextWeek);
    return switch (opportunity) {
      SessionOpportunity.showcase => context.choose(
          'Your demo is ready. A showcase slot opens next week.',
          'demo 已经准备好。下周可以报名展示。'),
      SessionOpportunity.studyTogether => context.choose(
          'Your club peers can review with you next week.', '下周可以和社团伙伴一起复习。'),
      null when nextWeek == 2 =>
        context.choose('The first assignment is due next week.', '下周要交首个小作业。'),
      null when nextWeek == 5 && !_session.assignmentSubmitted =>
        context.choose('Studying next week gives you extra catch-up progress.',
            '下周补课可以额外追回一些准备度。'),
      null when nextWeek == 6 => context.choose(
          'The project milestone is due next week.', '下周是项目里程碑截止周。'),
      _ when _session.energy < CampusSessionEngine.steadyEnergy =>
        context.choose('Low energy will slow study and project work next week.',
            '当前精力偏低。下周补课和推进项目都会慢一些。'),
      _ => context.choose(
          'Your progress and energy carry into next week.', '现有进度和精力会带入下周。'),
    };
  }

  Widget _review() {
    final report = _session.lastResult!;
    final meal =
        campusDiningTasks.where((dish) => dish.id == report.mealId).firstOrNull;
    final change = report.change;
    final lastWeek = _session.week == CampusSession.weeks;
    final appearance = widget.controller.save!.appearance;
    final face = campusDeltaExpression({
      'academic': change.preparation,
      'research': change.project,
      'life': change.support,
      'energy': change.energy,
    }, energyAfter: _session.energy, fallback: appearance.restingFace);
    final changes = [
      if (change.preparation != 0)
        _delta(context.choose('Finals prep', '期末准备度'), change.preparation),
      if (change.project != 0)
        _delta(context.choose('Project', '项目进度'), change.project),
      if (change.support != 0)
        _delta(context.choose('Peer support', '同伴支持'), change.support),
      if (change.energy != 0)
        _delta(context.choose('Energy', '精力'), change.energy),
    ];
    return PhaseLayout(
      actions: _footer(
        lastWeek
            ? context.choose('Go to reading days', '进入阅读日')
            : context.choose('Next week', '进入下周'),
        _reviewTapGuard == null ? () => _send('next') : null,
      ),
      children: [
        Row(
          children: [
            Expanded(child: _title(context.choose('$_weekTitle recap', '$_weekTitle小结'))),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                    offset: Offset(0, 6 * (1 - value)), child: child),
              ),
              child: CampusPortrait(
                key: const ValueKey('session-review-reaction'),
                appearance: appearance,
                expression: face,
                size: 94,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _title(context.choose('What you did', '本周安排')),
        for (final activity in report.activities.toSet())
          if (report.activities.where((value) => value == activity).length -
                  (activity == SessionActivity.rest && meal != null ? 1 : 0)
              case final count when count > 0)
            _line('${sessionActivityLabel(context, activity)} ×$count'),
        if (meal != null)
          _line(context.choose(
            'Recovery at the dining hall · ${meal.title.$1}',
            '在食堂吃了${meal.title.$2}',
          )),
        if (report.opportunity case final opportunity?)
          _line(sessionOpportunityLabel(context, opportunity)),
        const SizedBox(height: 10),
        _title(context.choose('What changed', '本周变化')),
        for (final change in changes) _line(change),
        if (changes.isEmpty)
          _line(context.choose(
              'Progress and energy stayed steady.', '进度和精力保持原状。')),
        if (_session.week == 2)
          _line(_session.assignmentSubmitted
              ? context.choose(
                  'You submitted the first assignment.', '首个小作业已交。')
              : context.choose('You missed the first assignment.', '首个小作业未交。')),
        if (_session.week == 4 && _session.project > 0)
          _line(_session.project >= CampusSessionEngine.milestoneTarget
              ? context.choose('Project feedback: your demo is ready to show.',
                  '项目反馈：demo 已具备展示条件。')
              : context.choose(
                  'Project feedback: build out the demo before the Week 6 milestone.',
                  '项目反馈：第 6 周截止前还要继续推进 demo。')),
        if (_session.week == 6)
          _line(_session.milestoneMet
              ? context.choose('You met the project milestone.', '项目里程碑已达成。')
              : context.choose(
                  'You missed the project milestone.', '项目里程碑未达成。')),
        const SizedBox(height: 10),
        _title(context.choose('What comes next', '接下来')),
        _line(_nextUp()),
      ],
    );
  }

  String _delta(String label, int amount) =>
      '$label ${amount > 0 ? '+' : ''}$amount';

  Widget _line(String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      );

  Widget _readingDay() => PhaseLayout(
        actions: _footer(
          context.choose('See finals result', '查看期末结果'),
          _readingChoice == null
              ? null
              : () => _send('finish', {'choice': _readingChoice!.name}),
        ),
        children: [
          _title(context.choose('Reading days', '阅读日')),
          const SizedBox(height: 6),
          Text(context.choose(
              'Finals prep ${_session.preparation} · Energy ${_session.energy}',
              '期末准备度 ${_session.preparation} · 精力 ${_session.energy}')),
          const SizedBox(height: 12),
          for (final choice in SessionReadingChoice.values)
            _choice(
              key: ValueKey('session-reading-${choice.name}'),
              title: choice == SessionReadingChoice.revise
                  ? context.choose('Review notes', '复习笔记')
                  : context.choose('Get some sleep', '补眠休息'),
              detail: choice == SessionReadingChoice.revise
                  ? context.choose('Finals prep +3', '期末准备度 +3')
                  : context.choose('Recover up to 3 energy', '最多恢复 3 点精力'),
              selected: _readingChoice == choice,
              onTap: () => setState(() => _readingChoice = choice),
            ),
        ],
      );

  Widget _finals() => PhaseLayout(
        actions: _footer(
          context.choose('Back to campus home', '返回校园首页'),
          () => Navigator.of(context).pop(),
        ),
        children: [
          _title(context.choose('Session results', 'Session 结算')),
          const SizedBox(height: 10),
          _line(context.choose(
            'Final exam ${_session.finalsMark}/100',
            '期末考试 ${_session.finalsMark}/100',
          )),
          _line(_session.showcased
              ? context.choose('You presented your demo.', '你完成了 demo 展示。')
              : _session.milestoneMet
                  ? context.choose(
                      'You completed the project milestone.', '你完成了项目里程碑。')
                  : context.choose(
                      'Project progress ${_session.project}/${CampusSessionEngine.milestoneTarget}',
                      '项目进度 ${_session.project}/${CampusSessionEngine.milestoneTarget}')),
          _line(_session.studiedTogether
              ? context.choose(
                  'You reviewed with your club peers.', '你和社团伙伴一起复习了。')
              : context.choose('Peer support ${_session.support}',
                  '同伴支持 ${_session.support}')),
          _line('${sessionFocusLabel(context, _session.focus)} · '
              '${_session.goalMet ? context.choose('Goal met', '目标达成') : context.choose('Goal missed', '目标未达成')}'),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                      _focus = null;
                      _newSession = true;
                    }),
            child:
                Text(context.choose('Start another Session', '开启新的 Session')),
          ),
        ],
      );
}
