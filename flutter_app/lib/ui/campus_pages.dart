import 'dart:async';
import 'package:flutter/material.dart';
import '../domain/engine/amcs_courses.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_engine.dart';
import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_dialogue_engine.dart';
import '../domain/engine/campus_expression.dart';
import '../domain/engine/campus_extra_events.dart';
import '../domain/engine/campus_item_catalog.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/game_engine.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_dialogue.dart';
import '../domain/models/campus_relationship.dart';
import '../domain/models/campus_run.dart';
import 'campus_tree.dart';
import 'campus_achievement_items_page.dart';
import 'campus_onboarding_flow.dart';
import 'game_controller.dart';
import 'language.dart';
import 'play_pages.dart' show PhaseLayout, semesterPadding;
import 'theme.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_home_profile.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_ending_export.dart';
import 'widgets/campus_mini_game.dart';
import 'widgets/campus_relationship_panel.dart';
import 'widgets/campus_scene_card.dart';
import 'widgets/campus_title_mark.dart';
import 'widgets/campus_event_scene.dart';
import 'widgets/campus_dialogue_overlay.dart';
import 'widgets/campus_inventory_sheet.dart';
import 'widgets/campus_item_icon.dart';
import 'widgets/campus_mini_shop_sheet.dart';
import 'widgets/campus_weekly_rewards_dialog.dart';

String _campusMark(int score) => '${campusGrade(score).letter} · $score/100';

String _say(BuildContext context, CampusCopy copy) =>
    context.choose(copy.$1, copy.$2);
String _signed(int n) => n > 0 ? '+$n' : '$n';

const _mint = Color(0xffe2edda);
const _peach = Color(0xfff6e1d5);
const _butter = Color(0xfff7ebca);
const _lilac = Color(0xffebe4f3);
const _mist = Color(0xffe4edf4);
const _paperLine = Color(0xffc7caba);

class _Paper extends StatelessWidget {
  const _Paper(
      {super.key,
      required this.child,
      this.color = panelInk,
      this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: _paperLine, width: 1.2),
          borderRadius: BorderRadius.circular(17),
          boxShadow: const [
            BoxShadow(color: Color(0x28667255), offset: Offset(0, 3))
          ],
        ),
        child: child,
      );
}

class ChipSticker extends StatelessWidget {
  const ChipSticker(
      {super.key, required this.icon, required this.color, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * .29),
            border: Border.all(color: _paperLine)),
        child: Icon(icon, size: size * .59, color: gameInk),
      );
}

const _metrics = {
  'romance': (('Romance', '恋爱'), Icons.favorite_outline, Color(0xff92445b)),
  'research': (('Research', '科研'), Icons.science_outlined, sky),
  'life': (('Life', '生活'), Icons.celebration_outlined, Color(0xff79527b)),
  'academic': (('Study', '学业'), Icons.school_outlined, seafoam),
  'energy': (('Energy', '行动格'), Icons.bolt_rounded, Color(0xff805623)),
  'sanity': (('Sanity', '理智'), Icons.psychology_outlined, Color(0xff5d4b80)),
};
const _metricColors = {
  'romance': _peach,
  'research': _mist,
  'life': _peach,
  'academic': _mint,
  'energy': _butter,
  'sanity': _lilac,
};

typedef _CampusTone = (CampusCopy label, Color accent, Color tint);

_CampusTone _campusTone(CampusTask task) {
  if (task.contactBond == CampusBond.romance) {
    return (('Romance', '恋爱'), const Color(0xff92445b), _peach);
  }
  return switch (task.metric) {
    'academic' => (('Coursework', '学业'), seafoam, _mint),
    'research' => (('Research', '科研'), sky, _mist),
    'life' => (('Campus life', '校园'), const Color(0xff8b5042), _peach),
    _ => (('Break', '休息'), const Color(0xff805623), _butter),
  };
}

class _CampusVitals extends StatelessWidget {
  const _CampusVitals(this.run, {this.changes, this.forecast = false});

  final CampusRun run;
  final Map<String, int>? changes;
  final bool forecast;

  @override
  Widget build(BuildContext context) {
    final values = run.metrics;
    final visible = run.visibleMetrics;
    if (visible.isEmpty) return const SizedBox.shrink();
    final entries =
        _metrics.entries.where((entry) => visible.contains(entry.key));
    final strip = Padding(
        padding: const EdgeInsets.fromLTRB(12, 3, 12, 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, entry) in entries.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
                child: Semantics(
                    container: true,
                    label: forecast ? context.choose('Preview', '预计') : null,
                    child: Container(
                        key: ValueKey('vital:${entry.key}'),
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 2),
                        decoration: BoxDecoration(
                            color: _metricColors[entry.key],
                            borderRadius: BorderRadius.circular(9)),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(entry.value.$2,
                                        size: 13, color: entry.value.$3),
                                    const SizedBox(width: 3),
                                    Text(_say(context, entry.value.$1),
                                        style: TextStyle(
                                            color: entry.value.$3,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11))
                                  ])),
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text('${values[entry.key]}',
                                        style: const TextStyle(
                                            color: gameInk,
                                            fontSize: 22,
                                            height: 1.2,
                                            fontWeight: FontWeight.w800)),
                                    if ((changes?[entry.key] ?? 0) != 0) ...[
                                      const SizedBox(width: 2),
                                      _ScoreBadge(changes![entry.key]!)
                                    ]
                                  ]))
                        ])))),
          ]
        ]));
    if (!forecast || changes == null) return strip;
    return InkWell(
        onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (sheet) => SafeArea(
                    child: ListView(shrinkWrap: true, children: [
                  ListTile(
                      title: Text(
                          sheet.choose('This week · current → projected',
                              '本周安排 · 当前 → 预计'),
                          style: sectionStyle(sheet))),
                  for (final e in _metrics.entries.where((e) =>
                      visible.contains(e.key) || (changes![e.key] ?? 0) != 0))
                    ListTile(
                        leading: Icon(e.value.$2, color: e.value.$3),
                        title: Text(_say(sheet, e.value.$1)),
                        trailing: Text(
                            '${values[e.key]} → ${values[e.key]! + (changes![e.key] ?? 0)}')),
                ]))),
        child: strip);
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge(this.value);
  final int value;

  @override
  Widget build(BuildContext context) {
    final color = value < 0 ? const Color(0xff963d36) : const Color(0xff186045);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
              scale: Tween<double>(begin: .82, end: 1).animate(anim),
              child: child)),
      child: Container(
          key: ValueKey(value),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          decoration: BoxDecoration(
              color: value == 0 ? Colors.transparent : color,
              borderRadius: BorderRadius.circular(8)),
          child: Text(_signed(value),
              style: TextStyle(
                  color: value == 0 ? softInk : Colors.white,
                  fontSize: 11,
                  height: 1.12,
                  fontWeight: FontWeight.w900))),
    );
  }
}

const _goals = {
  'open': ('No starting goal', '不设目标'),
  'balanced': ('Balanced campus', '平和校园'),
  'gpa': ('Chase GPA', '冲 GPA'),
  'research': ('Chase research', '冲科研'),
  'romance': ('Fall in love', '谈一场恋爱'),
  'life': ('Free-spirited life', '随性生活'),
};

const _grading = {
  'balanced': ('Balanced grading', '均衡评分'),
  'projects': ('Project-heavy', '项目占比高'),
  'exam': ('Exam-heavy', '考试占比高'),
};

typedef CampusStart = ({
  String goal,
  String studentName,
  String gender,
  String pronouns,
  CampusAppearance appearance
});

typedef _CampusStudentSetup = ({
  String name,
  String gender,
  String pronouns,
  CampusAppearance appearance,
});

Future<CampusStart?> chooseCampusStart(
    BuildContext context, CampusAppearance current, String goal,
    {String studentName = ''}) async {
  final student = await _chooseStudentSetup(context, studentName, current);
  if (student == null || !context.mounted) return null;
  return (
    goal: goal,
    studentName: student.name,
    gender: student.gender,
    pronouns: student.pronouns,
    appearance: student.appearance,
  );
}

Future<_CampusStudentSetup?> _chooseStudentSetup(
        BuildContext context, String current,
        [CampusAppearance appearance = const CampusAppearance()]) =>
    showDialog<_CampusStudentSetup>(
        context: context,
        builder: (_) => _StudentNameDialog(
              initial: current,
              appearance: appearance,
              preferences: true,
            ));

class _StudentNameDialog extends StatefulWidget {
  const _StudentNameDialog({
    required this.initial,
    required this.appearance,
    this.preferences = false,
  });
  final String initial;
  final CampusAppearance appearance;
  final bool preferences;

  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.initial.trim().isEmpty ? 'Alex' : widget.initial;
  late CampusAppearance _appearance = widget.appearance;

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      name: CampusRun.validStudentName(_name)!,
      gender: 'unspecified',
      pronouns: 'name',
      appearance: _appearance,
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(widget.preferences
            ? context.choose('Your character', '你的角色')
            : context.choose('Set your name', '修改姓名')),
        content: Form(
          key: _form,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const ValueKey('campus-student-name'),
                  autofocus: true,
                  initialValue: _name,
                  textInputAction: TextInputAction.done,
                  decoration:
                      InputDecoration(labelText: context.choose('Name', '姓名')),
                  onChanged: (value) => _name = value,
                  validator: (value) =>
                      CampusRun.validStudentName(value) == null
                          ? context.choose('Enter a name of 1–24 characters.',
                              '请输入 1 到 24 个字符的名字')
                          : null,
                ),
                if (widget.preferences) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    CampusPortrait(size: 68, appearance: _appearance),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('campus-start-appearance'),
                        onPressed: () async {
                          final appearance = await chooseCampusAppearance(
                            context,
                            _appearance,
                            starting: true,
                          );
                          if (appearance != null && mounted) {
                            setState(() => _appearance = appearance);
                          }
                        },
                        child: Text(
                            context.choose('Customize appearance', '自定义造型')),
                      ),
                    ),
                  ]),
                ],
                const SizedBox(height: 8),
              ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.choose('Cancel', '取消'))),
          FilledButton(
              onPressed: _submit,
              child: Text(widget.preferences
                  ? context.choose('Start', '开始')
                  : context.choose('Confirm name', '确认名字'))),
        ],
      );
}

enum _CampusMode { quick, career }

class CampusHome extends StatefulWidget {
  const CampusHome(
      {super.key,
      required this.controller,
      required this.onPlay,
      VoidCallback? onSession});
  final GameController controller;
  final ValueChanged<CampusStart?> onPlay;

  @override
  State<CampusHome> createState() => _CampusHomeState();
}

class _CampusHomeState extends State<CampusHome> {
  _CampusMode _mode = _CampusMode.quick;

  GameController get controller => widget.controller;

  Future<void> _startRoguelike(
    BuildContext context, {
    required int campaignWeeks,
  }) async {
    if (!await _showAiNotice()) return;
    if (!context.mounted) return;
    final selection = await Navigator.of(context)
        .push<CampusOnboardingSelection>(MaterialPageRoute(
      builder: (_) => CampusOnboardingFlow(
        initialStudentName: controller.save!.studentName,
        initialAppearance: controller.save!.appearance,
        onComplete: (value) => Navigator.pop(context, value),
      ),
    ));
    if (selection == null || !context.mounted) return;
    final saved = await controller.dispatch(GameAction.campus, {
      'action': 'start',
      'goal': 'open',
      'campaignWeeks': campaignWeeks,
      'majorId': selection.majorId,
      'traitId': selection.traitId,
      'courseIds': selection.courseIds,
      'studentName': selection.studentName,
      'gender': 'unspecified',
      'pronouns': 'name',
      'appearance': selection.appearance.toJson(),
    });
    if (saved && context.mounted) widget.onPlay(null);
  }

  Future<void> _continueRoguelike() async {
    if (await _showAiNotice() && mounted) widget.onPlay(null);
  }

  Future<bool> _showAiNotice() async {
    if (controller.save!.seenAiNotice) return true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('campus-ai-collaboration-notice'),
        content: Text(context.choose(
          'This game was made entirely with AI collaboration and contains many AI assets. Please keep your expectations low.',
          '本作完全由AI协作制作，内含大量AI素材，请勿抱有过高期待。',
        )),
        actions: [
          FilledButton(
            key: const ValueKey('campus-ai-notice-confirm'),
            onPressed: () => Navigator.pop(dialog),
            child: Text(context.choose('Got it, let\'s play', '知道了，开玩')),
          ),
        ],
      ),
    );
    if (!mounted) return false;
    return controller.dispatch(GameAction.aiNotice);
  }

  @override
  Widget build(BuildContext context) {
    final save = controller.save!;
    final run = save.campus;
    final selectedCampaignWeeks = _mode == _CampusMode.quick ? 7 : 24;
    final continuing = run?.campaignWeeks == selectedCampaignWeeks;
    return ListView(padding: semesterPadding, children: [
      const _Paper(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: CampusTitleMark()),
      const SizedBox(height: 16),
      SegmentedButton<_CampusMode>(
        key: const ValueKey('campus-mode-selector'),
        segments: [
          ButtonSegment(
            value: _CampusMode.quick,
            label: Text(context.choose('7-Week Sprint', '7 周快局')),
          ),
          ButtonSegment(
            value: _CampusMode.career,
            label: Text(context.choose('24 weeks', '24 周模式')),
          ),
        ],
        selected: {_mode},
        onSelectionChanged: controller.busy
            ? null
            : (value) => setState(() => _mode = value.single),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
          key: const ValueKey('campus-home-primary'),
          onPressed: controller.busy
              ? null
              : continuing
                  ? _continueRoguelike
                  : () => _startRoguelike(
                        context,
                        campaignWeeks: selectedCampaignWeeks,
                      ),
          icon: Icon(continuing
              ? Icons.play_arrow_rounded
              : Icons.arrow_forward_rounded),
          label: Text(continuing
              ? context.choose('Continue game', '继续游戏')
              : context.choose('Start game', '开始游戏'))),
      if (run != null) ...[
        const SizedBox(height: 14),
        CampusHomeProfile(
          run: run,
          catalog: controller.catalog,
          name: save.studentName,
          appearance: save.appearance,
        ),
      ],
    ]);
  }
}

String _when(BuildContext context, CampusRun run) => run.demo
    ? context.choose('CS-306', 'CS-306')
    : context.choose(
        'Year ${run.year} · ${run.session % 4 < 2 ? 'Fall' : 'Spring'} · S${run.session % 4 + 1}',
        '大${const [
          '一',
          '二',
          '三'
        ][run.year - 1]}${run.session % 4 < 2 ? '上' : '下'} · S${run.session % 4 + 1}');

String _weekWhen(BuildContext context, CampusRun run) => run.demo
    ? _when(context, run)
    : '${_when(context, run)} · ${_say(context, campusMonthLabel(run))}';

class CampusPage extends StatefulWidget {
  const CampusPage(
      {super.key,
      required this.controller,
      required this.run,
      required this.onHome});
  final GameController controller;
  final CampusRun run;
  final VoidCallback onHome;

  @override
  State<CampusPage> createState() => _CampusPageState();
}

class _CampusPageState extends State<CampusPage> {
  String? _main;
  List<String>? _requests;
  Map<String, int>? _captures;
  String? _companion;
  bool _browseSeats = false;
  bool _allCourses = false;
  String _query = '';
  final bool _pe = true;
  final String _gradingStyle = 'balanced';
  String _path = 'personal';
  bool _showcase = false;
  final _selected = <String, int>{};
  String? _capacityNotice;
  String? _focusedTask;

  CampusRun get run => widget.run;
  GameController get controller => widget.controller;
  CampusAppearance get appearance =>
      controller.save?.appearance ?? const CampusAppearance();
  Set<String>? _clearing;
  CampusTask? _performing;
  String _performanceTitle = '', _performanceReward = '';
  int _performanceChange = 0;
  int _performanceIndex = 0, _performanceCount = 0;
  int _performanceOccurrence = 1;
  Duration get _clearActionDuration =>
      campusEventDuration(330, occurrence: _performanceOccurrence);
  Completer<void>? _sceneEnd;
  bool _skipScenes = false;
  bool _finalShopPromptScheduled = false;

  void _finishScene() {
    final end = _sceneEnd;
    if (end != null && !end.isCompleted) end.complete();
  }

  @override
  void dispose() {
    _finishScene();
    super.dispose();
  }

  bool get busy => controller.busy || _clearing != null;

  @override
  void initState() {
    super.initState();
    _scheduleFinalShopPrompt();
    if (run.phase != CampusPhase.message) return;
    final tasks = CampusEngine.tasks(run);
    for (final id in run.schedule.toSet()) {
      final task = tasks.where((task) => task.id == id).firstOrNull ??
          campusRouteTasks[id];
      if (task == null ||
          run.schedule.where((slot) => slot == id).length < task.ap) {
        continue;
      }
      final candidate = {..._selected, id: task.ap};
      if (CampusEngine.fitSelections(run, candidate) != null) {
        _selected[id] = task.ap;
      }
    }
  }

  @override
  void didUpdateWidget(covariant CampusPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleFinalShopPrompt();
  }

  void _scheduleFinalShopPrompt() {
    if (_finalShopPromptScheduled ||
        run.phase != CampusPhase.finale ||
        run.roguelikeCounters['weekendShopPromptPending'] != 1) {
      return;
    }
    _finalShopPromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showFinalShopPrompt();
    });
  }

  Future<void> _showFinalShopPrompt() async {
    await showCampusWeeklyRewardsDialog(context, run);
    if (!mounted) return;
    final goShop = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialog) => AlertDialog(
            key: const ValueKey('weekend-shop-prompt'),
            title: Text(context.choose(
                'Weekend evening · New arrivals', '周末晚间 · 小卖部上新了')),
            content: Text(context.choose(
              'The week just wrapped up. Want to pick up a couple of useful things on the way back?',
              '这周刚过完，顺路挑两件趁手的家伙？',
            )),
            actions: [
              TextButton(
                key: const ValueKey('weekend-shop-later'),
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(context.choose('Back to the dorm', '先回寝室')),
              ),
              FilledButton(
                key: const ValueKey('weekend-shop-go'),
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(context.choose('Browse shop', '去逛逛')),
              ),
            ],
          ),
        ) ??
        false;
    if (!mounted) return;
    final saved = await _send('ackWeekendShopPrompt');
    if (!mounted || !saved || !goShop) return;
    final latest = controller.save?.campus ?? run;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => CampusMiniShopSheet(run: latest),
    );
  }

  Future<bool> _send(String action, [Map<String, dynamic> args = const {}]) =>
      controller.dispatch(
          GameAction.campus, {...args, 'action': action, 'demo': run.demo});

  String _courseName(String id) {
    final name =
        campusCore[id]?.$2.$2 ?? controller.catalog.courses[id]?.name ?? id;
    return context.choose(
        amcsCourses[id]?.title ?? campusCore[id]?.$2.$1 ?? context.tr(name),
        name);
  }

  Widget _timetableCard(List<String> courses, String title) {
    final total = campusLoad(controller.catalog, courses);
    const font = TextStyle(
        fontFamily: 'CampusTitle', fontWeight: FontWeight.w900, height: 1.36);
    return _Paper(
        color: _mint,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(title, style: font.copyWith(fontSize: 22)),
                Text(context.choose('$total credits', '$total 学分'),
                    style: font.copyWith(fontSize: 18)),
              ]),
          const SizedBox(height: 6),
          for (final id in courses) ...[
            const Divider(height: 1, color: Color(0xffc7d5c2)),
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(_courseName(id),
                                style: font.copyWith(fontSize: 18)),
                            const SizedBox(height: 3),
                            Text(_shortCode(id),
                                style: const TextStyle(
                                    color: softInk, fontSize: 14, height: 1.4)),
                          ])),
                      const SizedBox(width: 12),
                      Text(
                          context.choose(
                              '${campusCredits(controller.catalog, id)} credits',
                              '${campusCredits(controller.catalog, id)} 学分'),
                          style: const TextStyle(fontSize: 16, height: 1.4)),
                    ])),
          ],
        ]));
  }

  String _catalogText(String id) {
    final item = amcsCourses[id];
    final core = campusCore[id];
    return [
      id,
      item?.codes,
      item?.title,
      core?.$2.$1,
      core?.$2.$2,
      controller.catalog.courses[id]?.name,
      _shortCode(id)
    ]
        .whereType<String>()
        .join(' ')
        .toLowerCase()
        .replaceAll('compsci', 'cs')
        .replaceAll(RegExp(r'\s+'), '');
  }

  String _code(String id) => campusCode(controller.catalog, id);
  String _shortCode(String id) => _code(id).replaceFirst('COMPSCI ', 'CS ');

  Widget _heading(String title,
          [String? detail, IconData? icon, Color sticker = _mint]) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_when(context, run),
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Row(children: [
              if (icon != null) ...[
                Transform.rotate(
                    angle: -0.12,
                    child: ChipSticker(icon: icon, color: sticker)),
                const SizedBox(width: 10),
              ],
              Expanded(
                  child: Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall!
                          .copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.45))),
            ]),
            if (detail != null)
              Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Text(detail,
                      style: const TextStyle(color: softInk, height: 1.35))),
          ]));

  Widget _button(String text, VoidCallback onPressed,
          {IconData icon = Icons.arrow_forward_rounded}) =>
      SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
              onPressed: busy ? null : onPressed,
              icon: Icon(icon),
              label: Text(text)));

  @override
  Widget build(BuildContext context) {
    if (run.enrolledCourseIds.isNotEmpty &&
        run.phase != CampusPhase.finale) {
      return CampusRoguelikeDashboard(
        run: run,
        appearance: appearance,
        onHome: widget.onHome,
        onAction: (taskId) => _send('roguelikeAction', {'taskId': taskId}),
        readSettledRun: () => controller.save?.campus,
        onCourses: (courseIds) =>
            _send('roguelikeCourses', {'courseIds': courseIds}),
        onWeekendShopPromptSeen: () => _send('ackWeekendShopPrompt'),
      );
    }
    if (run.phase == CampusPhase.plan || run.phase == CampusPhase.message) {
      return _eventTimeline();
    }
    return Column(children: [
      if (run.phase != CampusPhase.enroll &&
          (run.phase != CampusPhase.finale || run.demo))
        _CampusVitals(run,
            changes: run.phase == CampusPhase.receipt ||
                    (run.demo && run.phase == CampusPhase.finale)
                ? run.settledChanges
                : null),
      Expanded(
        child: switch (run.phase) {
          CampusPhase.enroll => _enroll(),
          CampusPhase.receipt => _receipt(),
          CampusPhase.sessionEnd => _sessionEnd(),
          CampusPhase.summer => _summer(),
          CampusPhase.finale => _finale(),
          _ => throw StateError('Planning phases manage their own header.'),
        },
      ),
    ]);
  }

  void _chooseMain(String id, Map<String, int> captures, CampusOffer offer) {
    _main = id;
    _companion = captures.keys
        .where((other) =>
            other != id &&
            campusSeatPlan(run, offer, id, companion: other) != null)
        .firstOrNull;
  }

  Widget _enroll() {
    final offer = campusOffer(run);
    final requests = _requests ?? offer.choices.take(3).toList();
    final captures = _captures;
    final main = _main ?? captures?.keys.firstOrNull;
    final roster = main == null
        ? null
        : campusSeatPlan(run, offer, main, companion: _companion)!;
    final crowded = CampusEngine.fullSection(run, offer);
    final standard = offer.choices.firstWhere((id) => id != crowded);
    final standardPlan = offer.plans[standard]!;
    final partners = main == null
        ? const <String>[]
        : captures!.keys
            .where((id) =>
                id != main &&
                campusSeatPlan(run, offer, main, companion: id) != null)
            .toList();
    final needle = _query
        .trim()
        .toLowerCase()
        .replaceAll('compsci', 'cs')
        .replaceAll(RegExp(r'\s+'), '');
    final visible = needle.isNotEmpty || _allCourses
        ? {...offer.choices, ...amcsCourses.keys}
            .where((id) => _catalogText(id).contains(needle))
            .toList()
        : {...offer.choices.take(4), ...requests}.toList();
    return PhaseLayout(
        surface: Colors.white,
        actions: !_browseSeats
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                    OutlinedButton.icon(
                        key: const ValueKey('browse-seats'),
                        onPressed: busy
                            ? null
                            : () => setState(() => _browseSeats = true),
                        icon: const Icon(Icons.event_seat_outlined),
                        label: Text(
                            context.choose('Choose my own courses', '自选抢位'))),
                    FilledButton.icon(
                        key: const ValueKey('use-suggested-timetable'),
                        icon: const Icon(Icons.check),
                        onPressed: busy
                            ? null
                            : () => _send('enroll', {
                                  'main': standard,
                                  'pe': _pe,
                                  'grading': _gradingStyle,
                                }),
                        label: Text(
                            context.choose('Use this timetable', '采用推荐课表')))
                  ])
            : FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                icon: Icon(captures == null ? Icons.touch_app : Icons.check),
                onPressed: busy || requests.isEmpty
                    ? null
                    : () async {
                        if (captures == null) {
                          final won = await showDialog<Map<String, int>>(
                              context: context,
                              builder: (_) => CampusSeatSprint(
                                      courses: [
                                        for (final id in requests)
                                          (id, _shortCode(id))
                                      ],
                                      crowded: CampusEngine.fullSection(
                                          run, offer)));
                          if (mounted && won != null && won.isNotEmpty) {
                            setState(() {
                              _requests = List.of(requests);
                              _captures = won;
                              _chooseMain(won.keys.first, won, offer);
                            });
                          }
                        } else {
                          await _send('enroll', {
                            'main': main,
                            'requests': requests,
                            'captures': captures,
                            'companion': _companion,
                            'pe': _pe,
                            'grading': _gradingStyle
                          });
                        }
                      },
                label: Text(captures == null
                    ? context.choose('Rush for ${requests.length} courses',
                        '去抢这 ${requests.length} 门课')
                    : context.choose('Confirm timetable', '确认这张课表')),
              ),
        children: [
          _heading(
              captures != null
                  ? context.choose('Confirm timetable', '确认课表')
                  : _browseSeats
                      ? context.choose('Choose courses', '选择抢位课程')
                      : context.choose('Registration', '本段选课'),
              !_browseSeats
                  ? null
                  : captures == null
                      ? context.choose('Pick up to four courses.', '最多选 4 门')
                      : context.choose('Select your main course.', '选一门主课'),
              Icons.event_seat_outlined,
              _butter),
          if (!_browseSeats) ...[
            _timetableCard(
                standardPlan, context.choose('Suggested timetable', '推荐课表')),
          ] else if (captures == null) ...[
            TextButton(
                onPressed: () => setState(() => _browseSeats = false),
                child: Text(
                    context.choose('Back to suggested timetable', '返回推荐课表'))),
            TextField(
                key: const ValueKey('course-search'),
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText:
                        context.choose('Course code or title', '搜课号或中英文课名'),
                    border: const OutlineInputBorder())),
            if (visible.isEmpty)
              Text(context.choose('No matching courses', '没有找到这门课')),
            for (final id in visible)
              CheckboxListTile(
                  key: ValueKey('seat-wish-$id'),
                  value: requests.contains(id),
                  onChanged: busy ||
                          !offer.choices.contains(id) ||
                          !requests.contains(id) && requests.length >= 4
                      ? null
                      : (checked) => setState(() {
                            _requests = checked == true
                                ? [...requests, id]
                                : requests.where((item) => item != id).toList();
                          }),
                  title: Text(_courseName(id), style: campusHeading),
                  subtitle: Text(
                    '${_shortCode(id)} · ${campusCredits(controller.catalog, id)} ${context.choose('credits', '学分')}',
                  )),
            if (needle.isEmpty && offer.choices.length > 4)
              TextButton(
                  onPressed: () => setState(() => _allCourses = !_allCourses),
                  child: Text(_allCourses
                      ? context.choose('Show fewer', '收起课程')
                      : context.choose('Browse course catalog', '浏览全部课程'))),
          ] else ...[
            for (final id in captures.keys)
              RadioListTile<String>(
                  key: ValueKey('seat-keep-$id'),
                  value: id,
                  groupValue: main,
                  onChanged: busy
                      ? null
                      : (value) => setState(() {
                            _chooseMain(value!, captures, offer);
                          }),
                  title: Text(_courseName(id)),
                  subtitle: Text(_shortCode(id))),
            if (partners.isNotEmpty) ...[
              Text(context.choose('Second course', '第二门课'),
                  style: sectionStyle(context)),
              Wrap(spacing: 6, children: [
                ChoiceChip(
                    showCheckmark: false,
                    label: CampusChipLabel(
                      context.choose('Keep assigned course', '保留自动搭配课'),
                      selected: _companion == null,
                    ),
                    selected: _companion == null,
                    onSelected: (_) => setState(() => _companion = null)),
                for (final id in partners)
                  ChoiceChip(
                      showCheckmark: false,
                      label: CampusChipLabel(
                        _shortCode(id),
                        selected: _companion == id,
                      ),
                      selected: _companion == id,
                      onSelected: (_) => setState(() => _companion = id)),
              ]),
            ],
            if (roster != null)
              _timetableCard(roster, context.choose('My timetable', '我的课表')),
            if (requests.any((id) => !captures.containsKey(id)))
              Text(context.choose('Missed: ', '本轮未抢到：') +
                  requests
                      .where((id) => !captures.containsKey(id))
                      .map(_shortCode)
                      .join(' · ')),
            TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                          _captures = null;
                          _main = null;
                          _companion = null;
                        }),
                child: Text(
                    context.choose('Release seats and try again', '重新抢课'))),
          ],
        ]);
  }

  Future<void> _showRoutes(CampusOffer offer,
          {CampusRun? completed, List<String> unlocked = const []}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
            builder: (_) => CampusTree(
                run: completed ?? run,
                catalog: controller.catalog,
                offer: offer,
                startAt: unlocked.firstOrNull,
                newlyUnlocked: unlocked.toSet())),
      );

  List<String> get _routeTargets => majorPack(run.majorId).coreCourseIds;

  List<String> _newRoutes(Map<String, int> grades) {
    final after = CampusRun(run.seed)
      ..session = run.session
      ..transcript = {...run.transcript, ...grades};
    return {..._routeTargets, ...campusRules.keys}
        .where((id) =>
            (controller.catalog.courses.containsKey(id) ||
                campusCore.containsKey(id)) &&
            !campusPassed(after, id) &&
            campusGates(run, id).isNotEmpty &&
            campusGates(after, id).isEmpty)
        .toList();
  }

  int _total(List<(String, String, int)> rows, String key) =>
      rows.where((row) => row.$2 == key).fold(0, (sum, row) => sum + row.$3);

  Future<bool> _researchSetup() async {
    final courses = campusMentorCourses(run);
    String topic = run.researchTopic ?? '';
    String? course = run.mentorCourse ?? courses.firstOrNull;
    String mentor =
        run.mentorName ?? run.relationships.contacts[CampusBond.mentor] ?? '';
    final pinned = campusLabMember(run) && run.mentorCourse != null;
    if (pinned) mentor = run.mentorName ?? '';
    final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (sheet) => StatefulBuilder(
            builder: (sheet, refresh) => AlertDialog(
                  title: Text(sheet.choose('My research direction', '我的研究方向')),
                  content: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextFormField(
                        key: const ValueKey('research-topic'),
                        initialValue: topic,
                        autofocus: topic.isEmpty,
                        maxLength: 80,
                        maxLines: 2,
                        decoration: InputDecoration(
                            labelText: sheet.choose(
                                'What would you like to study?', '你想研究什么？')),
                        onChanged: (v) => refresh(() => topic = v)),
                    if (!pinned && courses.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                          value: course,
                          isExpanded: true,
                          decoration: InputDecoration(
                              labelText: sheet.choose(
                                  'Instructor’s course', '导师所授课程')),
                          items: [
                            for (final id in courses)
                              DropdownMenuItem(
                                  value: id,
                                  child: Text(_shortCode(id),
                                      overflow: TextOverflow.ellipsis))
                          ],
                          onChanged: (v) => refresh(() => course = v)),
                      const SizedBox(height: 12),
                      TextFormField(
                          initialValue: mentor,
                          maxLength: 24,
                          decoration: InputDecoration(
                              labelText: sheet.choose(
                                  'Instructor name (optional)', '老师姓名（可选）')),
                          onChanged: (v) => mentor = v),
                    ] else if (pinned)
                      Text(
                          '${_shortCode(course!)} · ${_say(sheet, run.contact(CampusBond.mentor))}'),
                  ])),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(sheet),
                        child: Text(sheet.choose('Cancel', '取消'))),
                    FilledButton(
                        onPressed: relationshipText(topic, 80) == null
                            ? null
                            : () => Navigator.pop(sheet, {
                                  'topic': topic.trim(),
                                  'course': course,
                                  'mentor': mentor.trim()
                                }),
                        child: Text(sheet.choose('Save', '保存'))),
                  ],
                )));
    if (result == null || !mounted) return false;
    return _send('researchSetup', result);
  }

  Future<void> _toggleTask(CampusTask task, int cost) async {
    if (task.id == 'visit' &&
        _selected[task.id] == null &&
        run.researchTopic == null) {
      if (!await _researchSetup() || !mounted) return;
    }

    final next = {..._selected};
    if (next[task.id] == cost) {
      next.remove(task.id);
    } else {
      next[task.id] = cost;
    }
    setState(() {
      if (CampusEngine.fitSelections(run, next) == null) {
        _capacityNotice = context.choose('Not enough time', '时间不够啦');
      } else {
        _capacityNotice = null;
        _focusedTask = next.containsKey(task.id) ? task.id : null;
        _selected
          ..clear()
          ..addAll(next);
      }
    });
  }

  Future<void> _chooseMeal(List<CampusTask> meals) async {
    final chosen = await showModalBottomSheet<CampusTask>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (sheet) => ListView(shrinkWrap: true, children: [
              for (final task in meals)
                ListTile(
                    leading: switch (CampusItem.food(task.id)) {
                      final item? => CampusItemIcon(item, size: 24),
                      null => null,
                    },
                    title: Text(_say(sheet, task.title)),
                    subtitle: Text(_say(sheet, task.detail)),
                    onTap: () => Navigator.pop(sheet, task))
            ]));
    if (chosen != null && mounted) await _toggleTask(chosen, chosen.ap);
  }

  Widget _eventTimeline() {
    final event = run.phase == CampusPhase.message ? campusMessage(run) : null;
    final tasks = CampusEngine.tasks(run, includeMessage: event != null);
    final meals = tasks.where((t) => t.id.startsWith('peerMeal:')).toList();
    final request = controller.requestedMeal;
    if (request != null && !run.demo) {
      controller.requestedMeal = null;
      final task = meals.where((t) => t.id == request).firstOrNull;
      if (task != null && !_selected.containsKey(task.id)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _toggleTask(task, task.ap);
        });
      }
    }
    final locked = CampusEngine.locked(run);
    final plan = CampusEngine.fitSelections(run, _selected)!;
    final remaining = plan.schedule
        .skip(locked.length)
        .where((id) => id == restTask.id)
        .length;
    final activity = campusWeeklyActivity(run);
    final taskOrder = [
      if (event != null) event.task,
      activity,
      ...tasks.where((task) => task.course != null),
      ...tasks
          .where((task) =>
              task.course == null &&
              (!(task.id.startsWith('peerMeal:') ||
                      task.id.startsWith('dining:')) ||
                  _selected.containsKey(task.id)) &&
              task.id != activity.id &&
              task.id != event?.id)
          .toList()
          .reversed,
    ];
    final forecast = CampusEngine.outcome(run, tasks, plan.schedule);
    final goalProgress = CampusEngine.projectedDeadline(run, plan.schedule);
    final assignments = CampusEngine.homeworkCourses(run).toList();
    final homeworkCost = assignments.fold<int>(
        0, (sum, course) => sum + CampusEngine.homeworkCost(run, course));
    return PhaseLayout(
      reverse: true,
      surface: Colors.white,
      header: Column(
        children: [
          _CampusVitals(run,
              changes: CampusEngine.metricChanges(run, forecast),
              forecast: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 16, 2),
            child: _performing != null
                ? CampusEventScene(
                    key: ValueKey('perform:${_performing!.id}'),
                    npc: campusSceneNpc(run, _performing!),
                    task: _performing!,
                    occurrence: _performanceOccurrence,
                    title: _performanceTitle,
                    reward: _performanceReward,
                    scoreChange: _performanceChange,
                    appearance: appearance,
                    index: _performanceIndex,
                    total: _performanceCount,
                    interactive: true,
                    reduced:
                        _skipScenes || MediaQuery.disableAnimationsOf(context),
                    onEnd: _finishScene,
                    onSkip: () {
                      _skipScenes = true;
                      _finishScene();
                    })
                : CampusSceneCard(
                    icon: Icons.calendar_today_outlined,
                    eventId: event?.id,
                    eyebrow: _weekWhen(context, run),
                    title: event == null
                        ? context.choose('Plan the week', '本周安排')
                        : context.choose('New arrival', '新事件'),
                    message: campusPeak(run)
                        ? context.choose(
                            'Midterms and lab work overlap this week.',
                            '这周几门课都要期中，组会也得准备')
                        : '',
                    appearance: appearance,
                    expression: event == null
                        ? null
                        : campusOpeningExpression(event.id,
                            character: appearance.character),
                  ),
          ),
        ],
      ),
      actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_capacityNotice case final notice?)
              Text(notice, style: const TextStyle(color: alert, fontSize: 12)),
            Row(children: [
              Expanded(
                  child: Semantics(
                      label: context.choose('Spare time is rest', '空余时间自动休息'),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.bolt_rounded, size: 16, color: sand),
                        const SizedBox(width: 5),
                        Flexible(
                            child: Text('$remaining / ${run.energy}',
                                key: const ValueKey('timeline-action-budget'),
                                style: const TextStyle(
                                    color: gameInk,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14))),
                      ]))),
              const SizedBox(width: 8),
              Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () => _advanceTimeline(
                              event, tasks, plan.draft, plan.schedule),
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 48)),
                      icon: const Icon(Icons.play_arrow_rounded, size: 17),
                      label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(event == null
                              ? context.choose('Advance time', '推进时间')
                              : context.choose('Finish the week', '推进到结算'))))),
            ]),
          ]),
      children: [
        if (!run.demo)
          ExpansionTile(
            leading: const Icon(Icons.menu_book_rounded),
            title: Text(context.choose('This week’s coursework', '本周课业')),
            subtitle: Text(context.choose('0 slots · Sanity −$homeworkCost',
                '0 行动格 · 理智 −$homeworkCost')),
            children: [
              for (final course in assignments)
                ListTile(
                  title:
                      Text(_say(context, campusAssignment(course, run.round))),
                  subtitle: Text(
                      '${_shortCode(course)} · ${context.choose('Sanity', '理智')} −${CampusEngine.homeworkCost(run, course)}'),
                ),
            ],
          ),
        if (!run.demo &&
            (run.memories.contains('lab:contact') || campusLabMember(run)))
          ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text(run.researchTopic ??
                  context.choose('Enter my research direction', '填写我的研究方向')),
              onTap: busy || run.memories.contains('work:topicExperiment')
                  ? null
                  : _researchSetup),
        if (!run.demo)
          ListTile(
              title: Text(context.choose('Eat at the dining hall', '去食堂吃饭')),
              onTap: busy ? null : () => _chooseMeal(campusDiningTasks)),
        if (meals.isNotEmpty)
          ListTile(
              leading: const Icon(Icons.restaurant_outlined),
              title: Text(
                  context.choose('Invite a friend to Dayu Bay', '约朋友去大渔湾')),
              onTap: busy ? null : () => _chooseMeal(meals)),
        for (final task in taskOrder)
          if (locked.where((id) => id == task.id).length < task.ap)
            _eventRow(
              task,
              locked.where((id) => id == task.id).length,
              isNew: task.id == event?.id,
              event: task.id == event?.id ? event : null,
              goalProgress:
                  task.course == run.courses.first ? goalProgress : null,
            ),
        if (event == null && run.waitlist != null) _waitlist(),
      ],
    );
  }

  Future<void> _advanceTimeline(CampusMessage? event, List<CampusTask> tasks,
      List<String> draft, List<String> schedule) async {
    if (busy) return;
    final prefix = CampusEngine.locked(run);
    final applied = event == null && CampusEngine.hasInterruption(run)
        ? schedule.take(CampusEngine.interruptionSlot(run)).toList()
        : schedule;
    final pointsByTask = {
      for (final (id, _, points) in CampusEngine.outcome(run, tasks, applied))
        id: points,
    };
    final byId = {for (final task in tasks) task.id: task};
    final counts = <String, int>{};
    for (final id in prefix) {
      counts.update(id, (n) => n + 1, ifAbsent: () => 1);
    }
    final reached = <CampusTask>[];
    for (final id in applied.skip(prefix.length)) {
      final count = counts.update(id, (n) => n + 1, ifAbsent: () => 1);
      if (count == _selected[id] && byId.containsKey(id)) {
        reached.add(byId[id]!);
      }
    }
    final args = {
      'draft': draft,
      'strategy': run.strategy.name,
      if (event != null)
        'reply': switch (_selected[event.id]) {
          null => 'skip',
          _ => 'take',
        }
    };
    final reduced = MediaQuery.disableAnimationsOf(context);
    _skipScenes = false;
    setState(() {
      _clearing = {};
      _performanceCount = reached.length;
    });
    try {
      for (final (index, task) in reached.indexed) {
        if (_skipScenes && !campusInteractionSteps.containsKey(task.id)) {
          continue;
        }
        final metric = task.course == null
            ? _say(
                context,
                task.metric == 'life' && run.dailyLife != null
                    ? ('activity points', '校园经历点')
                    : _metrics[task.metric]!.$1)
            : context.choose('course points', '课程分');
        _sceneEnd = Completer<void>();
        setState(() {
          _performing = task;
          _performanceOccurrence = run.sceneOccurrence(task.id,
              earlier: [...prefix, ...reached.take(index).map((t) => t.id)]);
          _performanceIndex = index;
          _performanceTitle = task.id == event?.id
              ? _say(context, event!.title)
              : task.course == null
                  ? _taskLabel(task.id, [task])
                  : '${_shortCode(task.course!)} · ${_say(context, task.title)}';
          _performanceChange = pointsByTask[task.id] ?? 0;
          final signed = _performanceChange > 0
              ? '+$_performanceChange'
              : '$_performanceChange';
          _performanceReward = context.choose(
              '✓ Handled · $signed $metric', '✓ 已处理 · $metric $signed');
        });
        await _sceneEnd!.future;
        if (!mounted) return;
        setState(() => _clearing!.add(task.id));
      }
      if (!_skipScenes && !reduced && reached.isNotEmpty) {
        await Future<void>.delayed(_clearActionDuration);
      }
      if (mounted) await _send(event == null ? 'run' : 'reply', args);
    } finally {
      _sceneEnd = null;
      if (mounted) {
        setState(() {
          _performing = null;
          _clearing = null;
        });
      }
    }
  }

  Widget _eventRow(CampusTask task, int started,
      {required bool isNew, CampusMessage? event, int? goalProgress}) {
    final tone = _campusTone(task);
    final selected = _selected[task.id];
    final done = started >= task.ap;
    final cost = task.ap - started;
    final name = event != null
        ? _say(context, event.title)
        : task.course == null
            ? _taskLabel(task.id, [task])
            : '${_shortCode(task.course!)} · ${_say(context, task.title)}';
    final midtermCourse = task.course != null && campusHasMidterm(task.course!);
    final status = switch (task) {
      _ when done => context.choose('Already handled', '已处理'),
      _ when midtermCourse && campusPeak(run) => context.choose(
          'Midterms + lab · review recommended', '期中、重课与实验撞期 · 建议备考'),
      _ when midtermCourse && campusExamWeek(run) =>
        context.choose('Exam week · optional review', '期中周 · 自选复习'),
      _ when task.course != null => '',
      _ => '',
    };
    final expiresThisWeek = !done &&
        task.course == null &&
        !task.id.startsWith(CampusEngine.makeupPrefix) &&
        !(task.id == plannedLabTask.id && !run.deferredLab);
    final (metricEn, metricZh) = task.course == null
        ? (task.metric == 'life' && run.dailyLife != null
            ? ('activity points', '校园经历点')
            : _metrics[task.metric]!.$1)
        : ('course points', '课程分');
    final takeLabel =
        event?.relationship?.action ?? campusPunchlines[event?.id]?.take;
    final focused = _focusedTask == task.id && selected != null;
    final checked = selected != null || done;
    final details = [
      if (event != null)
        _say(context, event.message)
      else if (task.detail != task.title)
        _say(context, task.detail),
      if (status.isNotEmpty) status,
      if (started > 0 && !done)
        context.choose('$started slots already spent', '已投入 $started 格'),
      if (midtermCourse && goalProgress != null)
        context.choose(
            'Exam review $goalProgress/${CampusEngine.requiredSlots}',
            '期中复习 $goalProgress/${CampusEngine.requiredSlots}'),
    ];
    final card = Padding(
        key: ValueKey('timeline:${task.id}'),
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
            color: tone.$3,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                    color: checked ? tone.$2 : tone.$2.withValues(alpha: .35))),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  color: expiresThisWeek ? alert : tone.$2,
                  child: const SizedBox(width: 6),
                ),
              ),
              Semantics(
                  selected: checked,
                  child: InkWell(
                      onTap: busy || done
                          ? null
                          : () => _toggleTask(task, task.ap),
                      onLongPress: () => showModalBottomSheet<void>(
                          context: context,
                          showDragHandle: true,
                          builder: (sheet) => SafeArea(
                              child: SingleChildScrollView(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 0, 20, 22),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(name,
                                            style: Theme.of(sheet)
                                                .textTheme
                                                .titleLarge),
                                        const SizedBox(height: 8),
                                        for (final line in details)
                                          Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 8),
                                              child: Text(line)),
                                        Text(context.choose(
                                            '$cost · +${task.points} $metricEn',
                                            '$cost · $metricZh +${task.points}')),
                                      ])))),
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 11, 12, 11),
                          child: Row(children: [
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Row(children: [
                                    if (expiresThisWeek) ...[
                                      const Icon(Icons.schedule_rounded,
                                          color: alert, size: 15),
                                      const SizedBox(width: 5),
                                    ],
                                    Flexible(
                                        child: Text(name, style: campusAction)),
                                  ]),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 5,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (isNew)
                                        Text(context.choose('New', '新')),
                                      Text(_say(context, tone.$1)),
                                      Icon(
                                        checked
                                            ? Icons.bolt_rounded
                                            : Icons.bolt_outlined,
                                        size: 15,
                                        color: tone.$2,
                                      ),
                                      Text('$cost'),
                                      if (checked)
                                        Text(context.choose(
                                            '+${task.points} $metricEn',
                                            '$metricZh +${task.points}')),
                                    ],
                                  ),
                                  if (takeLabel != null &&
                                      _say(context, takeLabel) != name)
                                    Text(
                                      _say(context, takeLabel),
                                      style: const TextStyle(
                                          color: softInk, fontSize: 12),
                                    ),
                                  if (focused)
                                    Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(details.join('\n'),
                                            style: const TextStyle(
                                                color: softInk, fontSize: 12))),
                                ])),
                            const SizedBox(width: 6),
                            Icon(
                                checked
                                    ? Icons.bolt_rounded
                                    : Icons.bolt_outlined,
                                color:
                                    checked ? tone.$2 : const Color(0xff819286),
                                size: 22),
                          ])))),
            ])));
    final clearing = _clearing?.contains(task.id) == true;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final entry = !isNew || !motion
        ? card
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 240),
            child: card,
            builder: (_, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                    offset: Offset(0, (1 - t) * 18), child: child)));
    if (!motion || !clearing) return entry;
    return TweenAnimationBuilder<double>(
        key: ValueKey('timeline-motion:${task.id}'),
        tween: Tween(begin: 0, end: clearing ? 1 : 0),
        duration: _clearActionDuration,
        curve: Curves.easeInOut,
        child: entry,
        builder: (_, t, child) => Stack(alignment: Alignment.center, children: [
              Opacity(
                  opacity: 1 - t,
                  child: FractionalTranslation(
                      translation: Offset(-.9 * t, 0), child: child)),
              if (t > 0 && t < 1)
                IgnorePointer(
                    child: Opacity(
                        opacity: 4 * t * (1 - t),
                        child: Transform.translate(
                            offset: Offset(0, -18 * t),
                            child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome, color: tone.$2),
                                      const SizedBox(width: 6),
                                      Text(
                                          context.choose(
                                              '✓ +${task.points} $metricEn',
                                              '✓ $metricZh +${task.points}'),
                                          style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 20,
                                              color: tone.$2)),
                                    ]))))),
            ]));
  }

  Widget _requiredPanel() {
    final remaining = run.pendingDeadlines.length;
    final progress = run.requiredProgress;
    if (progress == null && remaining == 0) return const SizedBox.shrink();
    const target = CampusEngine.requiredSlots;
    final expired = run.week == 1 && progress != null && progress < target;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Paper(
        key: const ValueKey('campus-required-deadline'),
        color: expired ? _peach : _butter,
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (progress != null) ...[
              Row(
                children: [
                  const Icon(Icons.assignment_outlined,
                      size: 19, color: seafoam),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(
                          context.choose(
                              'Midterm review across courses', '多门课期中复习'),
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  Text('$progress/$target'),
                ],
              ),
              const SizedBox(height: 5),
              LinearProgressIndicator(value: progress / target),
              const SizedBox(height: 5),
              Text(
                  expired
                      ? context.choose(
                          'Makeup added to the weekly plan', '补交任务已加入周计划')
                      : context.choose(
                          'Due at the end of week 2', '第 2 周结束时截止'),
                  style: const TextStyle(fontSize: 12, color: softInk)),
            ],
            if (remaining > 0)
              Text(
                  context.choose(
                      'Pending makeups: $remaining', '待补交 $remaining 项'),
                  style: const TextStyle(fontSize: 12, color: alert)),
          ],
        ),
      ),
    );
  }

  Widget _waitlist() {
    final waiting = run.waitlist!;
    final plan = campusOffer(run).plans[waiting];
    final can = CampusEngine.seatOpens(run) && plan != null;
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              context.choose(
                  '${_code(waiting)} was full. Enrolled in ${_shortCode(run.courses.first)}.',
                  '${_code(waiting)} 满班，已先选入 ${_shortCode(run.courses.first)}。'),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(context.choose(
              can
                  ? 'A seat opened. Switching gives: ${plan.map(_shortCode).join(' · ')}'
                  : 'Waitlist #2 · No seat opened this session.',
              can
                  ? '有人退课。换入后：${plan.map(_shortCode).join(' · ')}'
                  : '候补第 2 位，本段没有空位')),
          Wrap(spacing: 8, children: [
            if (can)
              TextButton(
                  onPressed: busy ? null : () => _send('swap', {'swap': true}),
                  child: Text(context.choose('Take the seat', '换入这门课'))),
            TextButton(
                onPressed: busy ? null : () => _send('swap', {'swap': false}),
                child: Text(context.choose('Keep backup', '保留备选'))),
          ]),
        ])));
  }

  String _taskLabel(String id, List<CampusTask> tasks) {
    if (id.startsWith('relationship:')) {
      final event = run.studentHistory[id.split(':')[1]]
          ?.where((e) => e.id == id)
          .firstOrNull;
      if (event != null) return _say(context, event.title);
    }
    if (id == restTask.id) return _say(context, restTask.title);
    if (isCampusPeerPlan(id)) {
      final past = run.studentHistory[id.split(':')[2]]
          ?.where((e) => e.id == id)
          .firstOrNull;
      if (past != null) return _say(context, past.title);
    }
    final task = tasks.where((task) => task.id == id).firstOrNull ??
        campusRouteTasks[id];
    if (run.completedCustomInvites[id] case final outing?
        when id.startsWith('outing:')) {
      return _say(context, outing.title);
    }
    if (task?.course case final String course) return _shortCode(course);
    if (id == plannedLabTask.id) return _say(context, plannedLabTask.title);
    if (id.startsWith(CampusEngine.makeupPrefix)) {
      final session =
          int.parse(id.substring(CampusEngine.makeupPrefix.length)) + 1;
      return context.choose('Session $session makeup', '第 $session 段补交');
    }
    return task == null ? id : _say(context, task.title);
  }

  Widget _studentConversation(StudentEncounter encounter) {
    final person = campusPeers[encounter.person]!.name;
    final history = run.studentHistory[encounter.person] ?? [];
    final logged = history.where((e) => e.id == encounter.id).firstOrNull;
    return _Paper(
        color: _mint,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_say(context, encounter.title)} · ${_say(context, person)}',
              style: sectionStyle(context)),
          Text(_say(context, encounter.greeting)),
          if (logged != null)
            Text(_say(context, logged.success))
          else
            TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        final task = CampusTask('peerChat', encounter.title,
                            encounter.greeting, 'life', 0, 0,
                            contactBond: CampusBond.club,
                            sceneSource:
                                encounter.id.split(':').skip(2).join(':'));
                        if (await _playSocialScene(task, _say(context, person),
                            context.choose('We stayed to talk', '留下来聊了一会儿'),
                            person: encounter.person,
                            companion: campusPeerCharacter(encounter.person))) {
                          await _send('talkToStudent', {'id': encounter.id});
                        }
                      },
                child: Text(history.isEmpty
                    ? context.choose('Chat and exchange contacts', '聊两句，加个微信')
                    : context.choose('Stay and catch up', '留下来聊聊'))),
        ]));
  }

  Widget _receipt() {
    final tasks =
        CampusEngine.tasks(run, includeMessage: run.messageId != null);
    final life = _total(run.ledger, 'life');
    final grades =
        !run.demo && run.week == 1 ? CampusEngine.sessionGrades(run) : null;
    final mini = campusMiniGameFor(run);
    final showMini = mini != null &&
        !run.memories.contains('activity:${mini.id}:${run.round}');
    final unlocked = grades == null ? const <String>[] : _newRoutes(grades);
    final event = run.messageId == null ? null : campusMessage(run);
    final story = run.ledger
        .where((r) =>
            const {
              'topicExperiment',
              'paperDraft',
              'paperSubmit',
              'paperReply',
              'paperDecision',
              'conference',
              'mentorJunior',
              'studyBuddy',
              'teachBack'
            }.contains(r.$1) &&
            r.$3 > 0)
        .firstOrNull;
    final storyNote = switch (story?.$1) {
      'topicExperiment' => context.choose(
          'My results for “${run.researchTopic}” are ready for the first draft.',
          '「${run.researchTopic}」的对照结果已经可以写进初稿。'),
      'paperDraft' => context.choose(
          'The draft has a question, a comparison and limitations.',
          '初稿里有了问题、对照图，也写下了实验的局限'),
      'paperSubmit' => context.choose(
          'Submission receipt saved. Reviewer comments are next.',
          '收到投稿编号了。接下来看审稿人会追问什么。'),
      'paperReply' => context.choose(
          'Response sent with the new measurements. Watch for the decision.',
          '复跑数据和逐条回复已发回。接下来留意决定信。'),
      'paperDecision' => context.choose(
          'Accepted! Camera-ready copy sent. Your talk is next.',
          '论文录用了！终稿已交，接下来可以去会议讲这项工作。'),
      'conference' => context.choose(
          'Someone asked for the figure after the talk. Back on campus, a new member wants to reproduce it.',
          '散场后有人来要报告里的图。回到学校，社团新人也想试着复现。'),
      'mentorJunior' => context.choose(
          'The new member reproduced the curve and can run the next comparison independently.',
          '新人自己复现了曲线，还提出了下一组要做的对照'),
      'studyBuddy' => context.choose(
          'Your new study partner wants to host a whiteboard session together.',
          '学习搭子加了你好友，约好下次一起讲题'),
      'teachBack' => context.choose(
          'Your classmates used your example on the problem set.',
          '同学们拿你画的例子解出了习题'),
      _ => null,
    };
    final complete =
        event != null && run.ledger.any((row) => row.$1 == event.id);
    final scene = campusPunchlines[event?.id];
    final lateWork = run.ledger.any((row) => row.$1.startsWith('late:'));
    final expression = campusWeekReaction(run, character: appearance.character);
    final diary = event != null
        ? _eventResult(event, complete, lateWork)
        : lateWork
            ? context.choose(
                'Oops—I missed that deadline for real.', '坏了，还是有份作业没赶上')
            : life > 0
                ? context.choose(
                    'I finished my coursework and still made time for myself.',
                    '作业交了，也抽空做了点自己喜欢的事')
                : context.choose('I wrapped up another week and packed my bag.',
                    '这周的事忙完了，收拾书包回宿舍');
    final next = run.demo
        ? context.choose('Finish week', '结束本周')
        : switch (run.session) {
            3 when grades != null => context.choose('Summer break!', '放暑假啦！'),
            7 when grades != null => context.choose('Summer break!', '放暑假啦！'),
            9 when grades != null => context.choose('Open scrapbook', '翻开纪念册'),
            _ => grades != null
                ? context.choose('Next session', '进入下一段')
                : context.choose('Next week', '下一周'),
          };
    return PhaseLayout(
      surface: Colors.white,
      children: [
        CampusSceneCard(
          icon: Icons.celebration_outlined,
          eventId: event?.id,
          eyebrow: _weekWhen(context, run),
          title: context.choose('Sunday recap', '周日小结'),
          message: diary,
          appearance: appearance,
          expression: expression,
          trailing: TextButton.icon(
            key: const ValueKey('recap-next'),
            onPressed: busy ? null : () => _send('next', {'quick': true}),
            style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                foregroundColor: seafoam),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text(next),
          ),
        ),
        const SizedBox(height: 14),
        for (final encounter in campusStudentEncounters(run))
          _studentConversation(encounter),
        for (final who in run.studentHistory.keys)
          if (campusCanChooseRelationship(run, who) &&
              run.ledger
                  .any((r) => r.$1.startsWith('peerInvite:${run.round}:$who:')))
            _Paper(
                color: _peach,
                child: PeerRelationshipChoice(
                    person: who,
                    onChoice: (choice) => _send('peerRelationship',
                        {'person': who, 'choice': choice}))),
        _requiredPanel(),
        if (storyNote != null) _Paper(color: _mint, child: Text(storyNote)),
        if (showMini)
          _Paper(
            color: mini.snake ? _lilac : _mint,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(mini.snake ? Icons.sports_esports : Icons.vpn_key,
                  color: seafoam),
              title: Text(_say(context, mini.title),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(context.choose(
                  'Tap to play · up to +3 Life', '点开玩一局 · 最多生活 +3')),
              trailing: const Icon(Icons.play_arrow_rounded),
              onTap: busy ? null : () => _playMiniGame(mini),
            ),
          ),
        if (event?.relationship case final relationship?)
          if (run.relationshipChange != 0)
            Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Row(children: [
                  const Icon(Icons.favorite_rounded, color: alert, size: 17),
                  const SizedBox(width: 5),
                  Text(context.choose(
                      '${relationship.contact.$1} · ${_signed(run.relationshipChange)}',
                      '${relationship.contact.$2} · ${_signed(run.relationshipChange)}')),
                ])),
        if (event != null &&
            scene != null &&
            run.memories.contains('keepsake:${event.id}'))
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: CampusItemIcon(CampusItem.keepsake(event.id)),
              label: Text(_say(context, scene.keepsake)),
            ),
          ),
        const SizedBox(height: 9),
        if (unlocked.isNotEmpty) ...[
          _Paper(
              color: _butter,
              padding: const EdgeInsets.all(9),
              child: Row(children: [
                const CourseUnlockMark(),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.choose('New routes unlocked!', '解锁新路线！'),
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    Text(unlocked.take(3).map(_shortCode).join(' · ')),
                    TextButton.icon(
                      onPressed: () {
                        final completed = CampusRun.fromJson(run.toJson())
                          ..transcript.addAll(grades!);
                        _showRoutes(campusOffer(completed),
                            completed: completed, unlocked: unlocked);
                      },
                      icon: const Icon(Icons.alt_route_rounded, size: 18),
                      label: Text(context.choose('See new routes', '看新路线')),
                    ),
                  ],
                )),
              ])),
          const SizedBox(height: 8),
        ],
        if (grades != null)
          ExpansionTile(
              title: Text(context.choose('Session grades', '本段成绩')),
              subtitle: Text(
                  '${_code(run.courses.first)} · ${_campusMark(grades[run.courses.first]!)}'),
              tilePadding: const EdgeInsets.symmetric(horizontal: 6),
              children: [
                for (final entry in grades.entries)
                  ListTile(
                      dense: true,
                      title: Text(_courseName(entry.key)),
                      subtitle: Text(_campusMark(entry.value))),
              ]),
        const SizedBox(height: 12),
        Text(context.choose('Weekly breakdown', '本周明细'),
            style: sectionStyle(context)),
        for (final row in run.ledger)
          if (!row.$1.startsWith('homework:')) _ledgerRow(row, tasks),
        if (run.checkpoint != null) _rewindButton(),
      ],
    );
  }

  Future<void> _playMiniGame(CampusMiniGame game) async {
    final answers = await showDialog<List<int>>(
      context: context,
      builder: (_) =>
          CampusMiniGameDialog(game: game, variant: run.seed + run.round),
    );

    if (mounted && answers != null) {
      await _send('activity', {'id': game.id, 'moves': answers});
    }
  }

  Widget _rewindButton() => TextButton.icon(
      onPressed: busy
          ? null
          : () async {
              final rewind = await showDialog<bool>(
                context: context,
                builder: (sheet) => AlertDialog(
                  title: Text(sheet.choose(
                      'Return to the last checkpoint?', '回到上个检查点？')),
                  content: Text(sheet.choose(
                      'Replay from the latest choice or weekly plan. Progress after it will be replaced.',
                      '回到最近一次选择或排程之前。此后的校园进度会被替换。')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(sheet, false),
                        child: Text(sheet.choose('Keep progress', '保留进度'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(sheet, true),
                        child: Text(sheet.choose('Return', '回档'))),
                  ],
                ),
              );
              if (mounted && rewind == true) await _send('rewind');
            },
      icon: const Icon(Icons.history),
      label: Text(context.choose('Last checkpoint', '回到上个检查点')));

  String _eventResult(CampusMessage event, bool complete, bool lateWork) {
    final scene = campusPunchlines[event.id];
    final title = _say(context, event.title);
    final savedSample = run.ledger.any((row) => row.$1 == 'sample:${event.id}');
    final result = switch ((complete, savedSample, run.reply)) {
      (true, _, _) when event.relationship != null =>
        _say(context, event.relationship!.success),
      (true, _, _) when run.demo => context.choose(
          'I finished the full run and saved my baseline plot.',
          '我跑完了完整实验，把基线图存了下来'),
      (true, _, _) when campusEventResults.containsKey(event.id) =>
        _say(context, campusEventResults[event.id]!),
      (true, _, _) => scene == null
          ? context.choose(
              'I made time for “$title” and finished it.', '这周腾出了时间，这件事也忙完了')
          : _say(context, scene.success),
      (_, true, _) => context.choose(
          'My notes from this earlier run are in the diary.', '这次实验的旧记录保存在日记里'),
      (_, _, 'skip') when run.demo =>
        context.choose('I left the GPU for another week.', '这次没排显卡，实验下回再跑'),
      (_, _, 'skip') => scene == null
          ? context.choose('I stuck to my plan and passed on “$title”.',
              '我看了眼这周的安排，还是先忙手头的事')
          : _say(context, scene.decline),
      _ => context.choose('I ran out of time before I could finish “$title”.',
          '后来还有别的事，这次没来得及忙完'),
    };
    final details = [
      result,
      if (run.demo)
        run.ledger.any((row) => row.$1 == conTask.id)
            ? context.choose('I made it to the exhibition.', '我赶上了美术展检票')
            : context.choose('I missed the exhibition this week.', '这周我没去成美术展'),
      if (lateWork)
        context.choose('I missed a coursework deadline.', '还有份作业没赶上提交'),
    ];
    return details.join(' ');
  }

  Widget _ledgerRow((String, String, int) row, List<CampusTask> tasks) {
    final (id, metric, value) = row;
    final expired = id.startsWith('expired:') ||
        id.startsWith('missed:') ||
        id.startsWith('late:');
    const muted = Color(0xff666966);
    final shown = metric == 'sanity'
        ? CampusEngine.ledgerSanityPoints(run, id, value)
        : value;
    if (id.startsWith('routine:course:')) {
      final course = id.substring(15);
      final fee =
          run.ledger.where((r) => r.$1 == 'homework:$course').firstOrNull;
      return ListTile(
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(fee == null
            ? _shortCode(course)
            : _say(context, campusAssignment(course, run.round))),
        subtitle: Text([
          if (fee != null) _shortCode(course),
          context.choose('Course points +$value', '课程分 +$value'),
          if (fee != null)
            context.choose('Sanity −${-fee.$3}', '理智 −${-fee.$3}'),
        ].join(' · ')),
      );
    }
    return ListTile(
        minVerticalPadding: 10,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
        leading: Icon(
            expired ? Icons.event_busy_outlined : _metrics[metric]!.$2,
            color: expired ? muted : _metrics[metric]!.$3,
            size: 21,
            semanticLabel: expired ? context.choose('Expired', '已过期') : null),
        title: Text(
            expired
                ? _taskLabel(id.substring(id.indexOf(':') + 1), tasks)
                : _reason(id, tasks),
            style: campusAction.copyWith(
                fontSize: 16, color: expired ? muted : gameInk)),
        trailing: shown == 0 ? null : _ScoreBadge(shown));
  }

  String _reason(String id, List<CampusTask> tasks) {
    if (id == 'sanity:study') {
      return context.choose('Study and research', '学习与科研消耗');
    }
    if (id == 'sanity:workload') {
      return context.choose('Sustained coursework and research', '课业与科研占用大半周');
    }
    if (id == 'sanity:peak') {
      return context.choose('Midterms overlap with lab work', '期中与实验室任务撞期');
    }
    if (id == 'deadline:checkpoint') {
      return context.choose('Required submission overdue', '必做提交逾期');
    }
    if (id == 'sanity:combo') {
      return context.choose('Coursework → rest combo', '作业后休息 · 连携加成');
    }
    if (id.startsWith('activity:')) {
      return context.choose('Past activity bonus', '旧存档活动奖励');
    }
    if (id == 'rest') return context.choose('Time set aside for rest', '留时间补觉');
    if (id == 'tired') return context.choose('No rest this week', '这周没留休息时间');
    if (id == 'board') return context.choose('Solved the board game', '解开桌游挑战');
    if (id == 'sanity:deadlines') {
      return context.choose('Deadline stress', '逾期压力');
    }
    if (id == 'sanity:rest') {
      return context.choose('Rest and recovery', '休息恢复');
    }
    if (id == 'sanity:overload') {
      return context.choose('No time to unwind', '没有放松时间');
    }
    if (id == 'sanity:social') {
      return context.choose('Completed a social activity', '完成一次社交活动');
    }
    if (id.startsWith('partial:')) {
      return context.choose(
          '${_taskLabel(id.substring(8), tasks)} · partial credit',
          '${_taskLabel(id.substring(8), tasks)} · 部分分');
    }
    if (id.startsWith('affinity:')) {
      return context.choose('Affinity', '好感度');
    }
    if (id.startsWith('sample:')) {
      return context.choose('Previous experiment notes', '旧实验记录');
    }
    if (id.startsWith('carry:')) {
      final name = _taskLabel(id.substring(6), tasks);
      return context.choose('$name · moved to next week', '$name · 留到下周');
    }
    if (id.startsWith('pending:')) {
      final name = _taskLabel(id.substring(8), tasks);
      return context.choose('$name · still pending', '$name · 继续待补交');
    }
    return _taskLabel(id, tasks);
  }

  Widget _sessionEnd() => PhaseLayout(
          actions:
              _button(context.choose('Continue', '继续'), () => _send('next')),
          children: [
            _heading(
                context.choose('Session grades', '本段成绩'),
                context.choose(
                    'Main section: ${_say(context, _grading[run.grading]!)}',
                    '主课班型：${_say(context, _grading[run.grading]!)}')),
            for (final id in run.courses)
              ListTile(
                  title: Text(_courseName(id)),
                  subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${_code(id)} · ${campusCredits(controller.catalog, id)} ${context.choose('credits', '学分')}'),
                        if (run.transcript[id] case final mark?)
                          Text(_campusMark(mark), style: sectionStyle(context)),
                      ])),
            if (run.doingPe)
              ListTile(
                  leading:
                      const Icon(Icons.check_circle_outline, color: softInk),
                  title: Text(
                      context.choose('PE ${run.pe}/8', '体育章 ${run.pe}/8'))),
          ]);

  Future<bool> _playSocialScene(CampusTask task, String title, String reward,
      {CampusCharacter? companion, String? person}) async {
    final completed = await showDialog<bool>(
        context: context,
        builder: (dialog) {
          void finish() {
            if (ModalRoute.of(dialog)?.isCurrent == true) {
              Navigator.pop(dialog, true);
            }
          }

          return Dialog(
              child: CampusEventScene(
                  task: task,
                  title: title,
                  reward: reward,
                  companion: companion,
                  occurrence: run.sceneOccurrence(task.id),
                  npc: campusSceneNpc(run, task, person: person),
                  appearance: appearance,
                  index: 0,
                  total: 1,
                  reduced: MediaQuery.disableAnimationsOf(context),
                  onEnd: finish,
                  onSkip: finish));
        });
    return completed == true && mounted;
  }

  Future<void> _summerFestival() async {
    final task = festivalTasks['dragonBoat']!;
    if (await _playSocialScene(task, _say(context, task.title),
        context.choose('Shared lunch', '一起吃了粽子'))) {
      await _send('summerFestival');
    }
  }

  Widget _summer() => PhaseLayout(
          actions: _button(context.choose('Confirm summer plan', '确认暑假计划'),
              () => _send('summer', {'path': _path, 'showcase': _showcase})),
          children: [
            _heading(
                context.choose('How will you spend summer?', '这个暑假怎么过？'),
                context.choose(
                    'Choose one main plan and bring something back in fall.',
                    '选一个主要安排，开学带回一件成果')),
            if (summerDragonBoat[campusCalendarYear(run)] case (6, final day))
              ListTile(
                  leading: const Icon(Icons.restaurant),
                  title:
                      Text(_say(context, festivalTasks['dragonBoat']!.title)),
                  subtitle: Text(context.choose(
                      'Jun $day · Dragon Boat Festival', '6月$day日 · 端午')),
                  onTap: busy ||
                          run.memories.contains('summerFestival:${run.year}')
                      ? null
                      : _summerFestival),
            for (final (id, title, detail, available) in [
              (
                'srs',
                ('SRS research', '暑期科研项目'),
                ('+10 research · baseline or poster', '+10 科研 · 实验或海报'),
                CampusEngine.canTakeSummerPath(run, 'srs')
              ),
              (
                'intern',
                ('Internship', '暑期实习'),
                (
                  '+8 campus experience · mentor or portfolio',
                  '+8 校园经历 · 导师或作品集'
                ),
                CampusEngine.canTakeSummerPath(run, 'intern')
              ),
              (
                'personal',
                ('Personal project or break', '个人项目或休整'),
                run.dailyLife == null
                    ? (
                        'Restore action slots to 8 · +2 Sanity',
                        '行动格恢复到 8 · 理智 +2'
                      )
                    : (
                        'Restore action slots to 8 · +4 Sanity',
                        '行动格恢复到 8 · 理智 +4'
                      ),
                true
              ),
            ])
              RadioListTile<String>(
                  value: id,
                  groupValue: _path,
                  onChanged: busy || !available
                      ? null
                      : (value) => setState(() {
                            _path = value!;
                            _showcase = false;
                          }),
                  title: Text(_say(context, title)),
                  subtitle: Text(available
                      ? _say(context, detail)
                      : id == 'srs'
                          ? context.choose(
                              'Contact a mentor and earn 8 research',
                              '联系导师、积累 8 点科研')
                          : context.choose('Needs 8 life', '需要 8 生活'))),
            SwitchListTile(
                title: Text(switch (_path) {
                  'srs' => context.choose('Prepare a poster', '准备一张海报'),
                  'intern' =>
                    context.choose('Build a portfolio case', '整理进作品集'),
                  _ => context.choose('Make a small project', '做一个小项目'),
                }),
                value: _showcase,
                onChanged:
                    busy ? null : (value) => setState(() => _showcase = value)),
          ]);

  Widget _finale() => PhaseLayout(
          actions: _button(
              context.choose('Back to campus desk', '回到校园书桌'), widget.onHome),
          children: [
            if (run.demo)
              _heading(
                  context.choose('One week, three decisions', '一周，三种选择'),
                  context.choose(
                      'Try the same interruption with a different plan.',
                      '用同一个存档换另一种排法')),
            if (!run.demo)
              CampusStatus(controller: controller, run: run, inline: true),
            if (run.checkpoint != null) _rewindButton(),
            if (run.demo) ...[
              _Paper(
                  color: _mint,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          context.choose(
                              'What carries into next week', '带进下一周的差别'),
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      ..._demoConsequences().map((line) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(line),
                          )),
                    ],
                  )),
            ],
          ]);

  List<String> _demoConsequences() {
    final srs = CampusEngine.canTakeSummerPath(run, 'srs');
    final intern = CampusEngine.canTakeSummerPath(run, 'intern');
    return [
      if (srs)
        context.choose(
            'Research ${run.research} · I met the 8-point threshold for Summer SRS.',
            '科研 ${run.research} · 我有了导师联系和申请暑期科研项目的研究准备。'),
      if (intern)
        context.choose(
            'Life ${run.life} · I met the 8-point threshold for a summer internship.',
            '生活 ${run.life} · 我达到了暑期实习的 8 点门槛。'),
      if (!srs && !intern)
        context.choose(
            'I ended this week without unlocking a summer opportunity.',
            '这周过完了，我还没解锁新的暑期机会'),
    ];
  }
}

typedef _RoguelikePreviewPart = ({String text, Color color});

typedef _RoguelikeActionOption = ({
  String actionId,
  String title,
  String detail,
  List<_RoguelikePreviewPart> preview,
  IconData icon,
  String sceneSource,
  Color color,
  Color fillColor,
  String? eventId,
});

class CampusRoguelikeDashboard extends StatefulWidget {
  const CampusRoguelikeDashboard({
    super.key,
    required this.run,
    required this.appearance,
    required this.onHome,
    required this.onAction,
    this.readSettledRun,
    this.onCourses,
    this.onWeekendShopPromptSeen,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final VoidCallback onHome;
  final Future<bool> Function(String taskId) onAction;
  final CampusRun? Function()? readSettledRun;
  final Future<bool> Function(List<String> courseIds)? onCourses;
  final Future<bool> Function()? onWeekendShopPromptSeen;

  @override
  State<CampusRoguelikeDashboard> createState() =>
      _CampusRoguelikeDashboardState();
}

enum _CampusTab { campus, courses, shop, collection }

class _CampusRoguelikeDashboardState extends State<CampusRoguelikeDashboard> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _achievementState = AchievementState();
  CampusTask? _activeTask;
  DialogueScene? _dialogue;
  String? _pendingActionId;
  String? _pendingEventId;
  Color? _pendingActionColor;
  int _activeSceneOccurrence = 1;
  late List<Color> _spentApColors;
  bool _busy = false;
  bool _weekendPromptScheduled = false;
  late _CampusTab _selectedTab;

  bool get _courseSelectionRequired => run.enrolledCourseIds.isEmpty ||
      run.roguelikeCounters['courseSelectionRequired'] == 1;

  CampusRun get run => widget.run;
  int get _actionSlot => run.roguelikeCounters['actionSlot'] ?? 1;

  @override
  void initState() {
    super.initState();
    _selectedTab =
        _courseSelectionRequired ? _CampusTab.courses : _CampusTab.campus;
    final actionPointLimit = CampusRoguelikeEngine.weeklyActionPointLimit(run);
    _spentApColors = List<Color>.generate(
      (_actionSlot - 1).clamp(0, actionPointLimit),
      (index) =>
          const [seafoam, sky, alert, sand, energyMint, sky, alert][index % 7],
    );
    updateAchievements(_achievementState, run);
    _scheduleWeekendShopPrompt();
  }

  @override
  void didUpdateWidget(covariant CampusRoguelikeDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final expectedSpent = (_actionSlot - 1).clamp(
      0,
      CampusRoguelikeEngine.weeklyActionPointLimit(run),
    );
    if (_spentApColors.length > expectedSpent) {
      _spentApColors.removeRange(expectedSpent, _spentApColors.length);
    } else {
      const restoredColors = [
        seafoam,
        sky,
        alert,
        sand,
        energyMint,
        sky,
        alert,
      ];
      while (_spentApColors.length < expectedSpent) {
        _spentApColors
            .add(restoredColors[_spentApColors.length % restoredColors.length]);
      }
    }
    updateAchievements(_achievementState, run);
    _scheduleWeekendShopPrompt();
  }

  void _scheduleWeekendShopPrompt() {
    if (_weekendPromptScheduled ||
        run.roguelikeCounters['weekendShopPromptPending'] != 1) {
      return;
    }
    _weekendPromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showWeekendShopPrompt();
    });
  }

  Future<void> _showWeekendShopPrompt() async {
    await showCampusWeeklyRewardsDialog(context, run);
    if (!mounted) return;
    final goShop = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialog) => AlertDialog(
            key: const ValueKey('weekend-shop-prompt'),
            title: Text(context.choose(
                'Weekend evening · New arrivals', '周末晚间 · 小卖部上新了')),
            content: Text(context.choose(
              'The week just wrapped up. Want to pick up a couple of useful things on the way back?',
              '这周刚过完，顺路挑两件趁手的家伙？',
            )),
            actions: [
              TextButton(
                key: const ValueKey('weekend-shop-later'),
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(context.choose('Back to the dorm', '先回寝室')),
              ),
              FilledButton(
                key: const ValueKey('weekend-shop-go'),
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(context.choose('Browse shop', '去逛逛')),
              ),
            ],
          ),
        ) ??
        false;
    if (!mounted) return;
    final acknowledge = widget.onWeekendShopPromptSeen;
    if (acknowledge == null) {
      run.roguelikeCounters.remove('weekendShopPromptPending');
    } else {
      await acknowledge();
    }
    if (mounted) {
      setState(() {
        _weekendPromptScheduled = false;
        if (goShop) {
          _selectedTab = _CampusTab.shop;
        }
      });
    }
  }

  List<_RoguelikeActionOption> _weeklyActions(BuildContext context) {
    final courseId = run.enrolledCourseIds.first;
    final extras = campusExtraEventsForWeek(run);
    final major = majorPack(run.majorId);
    final techLabel = context.isChinese ? major.techLabelZh : major.techLabelEn;
    return [
      (
        actionId: 'class',
        title: context.isChinese
            ? courseTitleZh(courseId)
            : courseTitleEn(courseId),
        detail: '${courseCode(courseId)} · '
            '${context.choose('Core coursework', '核心课业')}',
        preview: _actionPreview('class', techLabel),
        icon: Icons.menu_book_outlined,
        sceneSource: 'gcc',
        color: seafoam,
        fillColor: academicMist,
        eventId: null,
      ),
      (
        actionId: 'research',
        title: context.choose('Research and projects', '科研与项目'),
        detail: context.choose(
            'Advance an experiment, model, or creative work', '推进实验、模型或作品'),
        preview: _actionPreview('research', techLabel),
        icon: Icons.science_outlined,
        sceneSource: 'lab',
        color: sky,
        fillColor: professionalMist,
        eventId: null,
      ),
      for (final extra in extras)
        (
          actionId: extra.actionId,
          title: context.choose(extra.titleEn, extra.titleZh),
          detail: context.choose(extra.lineEn, extra.lineZh),
          preview: _actionPreview(extra.actionId, techLabel),
          icon: switch (extra.pool) {
            CampusEventPool.opportunity => Icons.auto_awesome_outlined,
            CampusEventPool.pressure => Icons.schedule_rounded,
            CampusEventPool.turnaround => Icons.wb_sunny_outlined,
          },
          sceneSource: extra.sceneSource,
          color: _actionColor(extra.actionId),
          fillColor: _actionFillColor(extra.actionId),
          eventId: extra.id,
        ),
      (
        actionId: 'social',
        title: context.choose('Invitations and romance', '人脉邀约与心动'),
        detail: context.choose(
            'Meals, meetups, and relationship events', '食堂、约饭与关系事件'),
        preview: _actionPreview('social', techLabel),
        icon: Icons.favorite_border_rounded,
        sceneSource: 'peerMeal',
        color: alert,
        fillColor: socialClayMist,
        eventId: null,
      ),
      (
        actionId: 'work',
        title: context.choose('Part-time work', '副业与打工'),
        detail: context.choose('Earn some spending money', '赚点生活费'),
        preview: _actionPreview('work', techLabel),
        icon: Icons.payments_outlined,
        sceneSource: 'fair',
        color: sand,
        fillColor: moneySandMist,
        eventId: null,
      ),
      (
        actionId: 'rest',
        title: context.choose('Life and rest', '生活与休息'),
        detail: context.choose('Use a slot to recover energy', '留一格恢复精力'),
        preview: _actionPreview('rest', techLabel),
        icon: Icons.bedtime_outlined,
        sceneSource: 'lessonOffline',
        color: energyMint,
        fillColor: energyMintMist,
        eventId: null,
      ),
    ];
  }

  List<_RoguelikePreviewPart> _actionPreview(
          String actionId, String techLabel) =>
      switch (actionId) {
        'class' => [
            (text: context.choose('+3 Academic', '+3 学业'), color: seafoam),
            (text: context.choose('-10 Energy', '-10 精力'), color: energyMint),
          ],
        'research' => [
            (text: '+3 $techLabel', color: sky),
            (text: context.choose('-10 Energy', '-10 精力'), color: energyMint),
          ],
        'social' || 'meal' => [
            (text: context.choose('+3 Social', '+3 人际'), color: alert),
            (text: context.choose('-10 Energy', '-10 精力'), color: energyMint),
          ],
        'work' => [
            (text: '+¥50', color: sand),
            (text: context.choose('-10 Energy', '-10 精力'), color: energyMint),
          ],
        'rest' => [
            (text: context.choose('+18 Energy', '+18 精力'), color: energyMint),
          ],
        _ => [
            (text: context.choose('-10 Energy', '-10 精力'), color: energyMint),
            (
              text: context.choose('Outcome varies', '结果随选择变化'),
              color: _actionColor(actionId),
            ),
          ],
      };

  Color _actionColor(String actionId) => switch (actionId) {
        'class' => seafoam,
        'research' => sky,
        'social' || 'meal' => alert,
        'work' => sand,
        'rest' => energyMint,
        _ => seafoam,
      };

  Color _actionFillColor(String actionId) => switch (actionId) {
        'class' => academicMist,
        'research' => professionalMist,
        'social' || 'meal' => socialClayMist,
        'work' => moneySandMist,
        'rest' => energyMintMist,
        _ => academicMist,
      };

  void _startAction(_RoguelikeActionOption selected) {
    if (_busy) return;
    setState(() {
      _busy = true;
      _pendingActionId = selected.actionId;
      _pendingEventId = selected.eventId;
      _pendingActionColor = selected.color;
      _activeSceneOccurrence = run.markSceneSeen(selected.sceneSource);
      _activeTask = CampusTask(
        selected.eventId ?? selected.sceneSource,
        (selected.title, selected.title),
        ('', ''),
        switch (selected.actionId) {
          'class' => 'academic',
          'research' => 'research',
          _ => 'life',
        },
        1,
        1,
        sceneSource: selected.sceneSource,
      );
    });
  }

  Future<void> _chooseSocialAction() async {
    if (_busy) return;
    final options = <_RoguelikeActionOption>[
      (
        actionId: 'meal',
        title: context.choose('Grab Canteen Food', '去食堂吃饭'),
        detail: context.choose('Quick meal', '快速吃一顿'),
        preview: _actionPreview('meal', ''),
        icon: Icons.ramen_dining_outlined,
        sceneSource: 'noodlePickup',
        color: alert,
        fillColor: socialClayMist,
        eventId: null,
      ),
      (
        actionId: 'meal',
        title: context.choose('Eat Out & Hang Out', '约人吃饭与邀约'),
        detail: context.choose('Friends or your crush', '约同学或心动对象'),
        preview: _actionPreview('meal', ''),
        icon: Icons.people_outline_rounded,
        sceneSource: run.crushTargets.isNotEmpty && _actionSlot.isEven
            ? 'dateMeet'
            : 'peerMeal',
        color: alert,
        fillColor: socialClayMist,
        eventId: null,
      ),
    ];
    final selected = await showModalBottomSheet<_RoguelikeActionOption>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(context.choose('Meals & Hangouts', '吃饭与邀约'),
                  style: campusHeading),
            ),
            for (final option in options)
              ListTile(
                key: ValueKey('roguelike-social-${option.sceneSource}'),
                leading: Icon(option.icon, color: option.color),
                title: Text(option.title),
                subtitle: Text(option.detail),
                trailing: const _ApCostBadge(),
                onTap: () => Navigator.pop(sheet, option),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) _startAction(selected);
  }

  void _finishAnimation() {
    final task = _activeTask;
    if (task == null) return;
    final extra = campusExtraEventsById[_pendingEventId];
    final scene = extra?.dialogueFor(run) ??
        resolvePostAnimationDialogue(run, task.sceneSource ?? task.id);
    setState(() => _dialogue = scene);
  }

  Future<void> _applyChoice(
    DialogueChoice choice,
    DialogueRiskResolution? risk,
  ) async {
    final scene = _dialogue;
    final actionId = _pendingActionId;
    final actionColor = _pendingActionColor;
    if (scene == null || actionId == null) return;
    final previousRun = run;
    final before = _actionStats(previousRun);
    final readSettledRun = widget.readSettledRun;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final labels = [
      context.choose('Academic', '学业'),
      context.choose(majorPack(run.majorId).techLabelEn,
          majorPack(run.majorId).techLabelZh),
      context.choose('Social', '人际'),
      context.choose('Energy', '精力'),
      context.choose('Money', '金钱'),
    ];
    final unchanged = context.choose('No stat change', '本次数值无变化');
    applyDialogueChoice(run, scene, choice, riskResolution: risk);
    if (_pendingEventId case final eventId?) {
      run.memories.add('extraEvent:$eventId');
    }
    final weekBeforeAction = run.totalWeekPlayed;
    final saved = await widget.onAction(actionId);
    final settled = readSettledRun?.call() ?? previousRun;
    if (saved && messenger != null && messenger.mounted) {
      final after = _actionStats(settled);
      final deltas = [
        for (var i = 0; i < labels.length; i++)
          if (after[i] != before[i])
            '${labels[i]} ${i == 4 ? '¥' : ''}${_signed(after[i] - before[i])}',
      ];
      messenger
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            key: const ValueKey('campus-action-delta'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xfff3eee2),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: cardLine),
            ),
            duration: const Duration(milliseconds: 1800),
            content: Wrap(
              spacing: 8,
              runSpacing: 5,
              children: [
                for (final text in deltas.isEmpty ? [unchanged] : deltas)
                  Text(text,
                      style: const TextStyle(
                          color: gameInk, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          snackBarAnimationStyle: reduce
              ? AnimationStyle.noAnimation
              : const AnimationStyle(
                  duration: Duration(milliseconds: 210),
                  reverseDuration: Duration(milliseconds: 130),
                ),
        );
    }
    if (!mounted) return;
    setState(() {
      _activeTask = null;
      _dialogue = null;
      _pendingActionId = null;
      _pendingEventId = null;
      _pendingActionColor = null;
      _busy = false;
      if (saved && _courseSelectionRequired) _selectedTab = _CampusTab.courses;
      if (saved && settled.totalWeekPlayed != weekBeforeAction) {
        _spentApColors = [];
      } else if (saved &&
          actionColor != null &&
          _spentApColors.length <
              CampusRoguelikeEngine.weeklyActionPointLimit(run)) {
        _spentApColors.add(actionColor);
      }
    });
    if (saved) {
      updateAchievements(_achievementState, run);
      _scheduleWeekendShopPrompt();
    }
  }

  static List<int> _actionStats(CampusRun run) =>
      [run.academic, run.tech, run.social, run.energy, run.money];

  Future<void> _saveCourses(List<String> courseIds) async {
    final save = widget.onCourses;
    if (save == null) {
      setState(() {
        run
          ..enrolledCourseIds = List.of(courseIds)
          ..roguelikeCounters.remove('courseSelectionRequired');
        _selectedTab = _CampusTab.campus;
      });
      return;
    }
    final saved = await save(courseIds);
    if (mounted && saved && !_courseSelectionRequired) {
      setState(() {
        _selectedTab = _CampusTab.campus;
      });
    }
  }

  void _selectTab(int index) =>
      setState(() => _selectedTab = _CampusTab.values[index]);

  void _openCourses() => _selectTab(_CampusTab.courses.index);

  void _openInventory() => _scaffoldKey.currentState?.openEndDrawer();

  @override
  Widget build(BuildContext context) {
    final major = majorPack(run.majorId);
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: pageInk,
      endDrawer: Drawer(
        key: const ValueKey('campus-inventory-drawer'),
        backgroundColor: pageInk,
        child: CampusInventorySheet(
          run: run,
          onChanged: () => setState(() {}),
        ),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab.index,
          children: [
            Column(children: [
              if (_activeTask == null)
                _RoguelikeHud(
                  run: run,
                  techLabel:
                      context.isChinese ? major.techLabelZh : major.techLabelEn,
                  timeLabel: _timeLabel(),
                  onCourses: _openCourses,
                  onInventory: _openInventory,
                  onHome: widget.onHome,
                ),
              Expanded(child: _campusPage()),
            ]),
            _coursePage(canClose: !_courseSelectionRequired),
            _shopPage(),
            _collectionPage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        key: const ValueKey('campus-play-navigation'),
        selectedIndex: _selectedTab.index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: _busy ? null : _selectTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.location_city_outlined),
            selectedIcon: const Icon(Icons.location_city_rounded),
            label: context.choose('Campus', '校园'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: context.choose('Courses', '课表'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront_rounded),
            label: context.choose('Shop', '小卖部'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.collections_bookmark_outlined),
            selectedIcon: const Icon(Icons.collections_bookmark_rounded),
            label: context.choose('Collection', '收藏'),
          ),
        ],
      ),
    );
  }

  Widget _campusPage() {
    if (_courseSelectionRequired) {
      return Center(
        child: FilledButton(
          onPressed: _openCourses,
          child: Text(context.choose('Choose this session’s courses', '先选本期课程')),
        ),
      );
    }
    final options = _weeklyActions(context);
    final daily = options.where((option) => option.eventId == null).toList();
    final events = options.where((option) => option.eventId != null).toList();
    final major = majorPack(run.majorId);
    return ListView(
      key: const ValueKey('campus-daily-page'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        if (_activeTask == null)
          SizedBox(
            height: 90,
            child: Panel(
              key: const ValueKey('campus-avatar-status-summary'),
              color: panelLift,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: CampusPortrait(
                      size: 74,
                      appearance: widget.appearance,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            flex: 4,
                            child: Text(
                              run.studentName.trim().isEmpty
                                  ? context.choose('Alex', 'Alex')
                                  : run.studentName,
                              key: const ValueKey('campus-status-summary'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: campusHeading.copyWith(fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 6,
                            child: Text(
                              context.isChinese ? major.nameZh : major.nameEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: softInk, fontSize: 10.5),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Row(
                          key: const ValueKey('campus-equipped-items'),
                          children: [
                            for (var slot = 0;
                                slot < CampusRun.maxEquippedItems;
                                slot++) ...[
                              _equippedItemSlot(slot),
                              if (slot < CampusRun.maxEquippedItems - 1)
                                const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('campus-course-entry'),
                    tooltip:
                        context.choose('Courses and prerequisites', '课表与先修图'),
                    onPressed: _busy ? null : _openCourses,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.calendar_month_outlined, size: 21),
                  ),
                ],
              ),
            ),
          ),
        if (_activeTask == null) const SizedBox(height: 8),
        if (_activeTask case final task?)
          CampusEventScene(
            key: ValueKey('roguelike-scene-${task.id}'),
            task: task,
            title: task.title.$2,
            reward: context.choose(
                'Action complete. See what happens next.', '行动结束。看看接下来发生了什么。'),
            appearance: widget.appearance,
            occurrence: _activeSceneOccurrence,
            index: _actionSlot - 1,
            total: CampusRoguelikeEngine.weeklyActionPointLimit(run),
            reduced: MediaQuery.disableAnimationsOf(context),
            onEnd: _finishAnimation,
            onSkip: _finishAnimation,
          ),
        if (_dialogue case final scene?)
          CampusDialogueOverlay(
            scene: scene,
            run: run,
            appearance: widget.appearance,
            onChoice: _applyChoice,
          ),
        if (_activeTask == null) ...[
          _ActionPoints(run: run, spentColors: _spentApColors),
          const SizedBox(height: 7),
          if (events.isNotEmpty) ...[
            Text(context.choose('Today\'s surprise', '今日突发'),
                style: campusHeading),
            const SizedBox(height: 6),
            Column(
              key: const ValueKey('campus-event-actions'),
              children: [
                for (final option in events)
                  _actionCard(option, highlighted: true),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Text(context.choose('Everyday actions', '日常行动'),
              style: campusHeading),
          const SizedBox(height: 6),
          GridView.builder(
            key: const ValueKey('campus-daily-action-grid'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daily.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 80,
            ),
            itemBuilder: (context, index) =>
                _actionCard(daily[index], compact: true),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _actionCard(
    _RoguelikeActionOption option, {
    bool compact = false,
    bool highlighted = false,
  }) =>
      Padding(
        padding: EdgeInsets.only(bottom: compact ? 0 : 8),
        child: _WeeklyActionCard(
          option: option,
          compact: compact,
          highlighted: highlighted,
          enabled: !_busy,
          onTap: option.actionId == 'social'
              ? _chooseSocialAction
              : () => _startAction(option),
        ),
      );

  Widget _equippedItemSlot(int slot) {
    final itemId =
        slot < run.equippedItemIds.length ? run.equippedItemIds[slot] : null;
    final item = itemId == null ? null : campusItemsById[itemId];
    final name = item == null
        ? context.choose('Not equipped', '未佩戴')
        : context.isChinese
            ? item.nameZh
            : item.nameEn;
    return Tooltip(
      message: name,
      child: Material(
        color: item == null ? panelInk : campusItemCardColor(item),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(
            color: item == null ? cardLine : campusItemAccentColor(item),
            width: item == null ? 1 : 1.2,
          ),
        ),
        child: InkWell(
          key: ValueKey('campus-equipped-item-slot-$slot'),
          onTap: _openInventory,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 31,
            height: 31,
            child: item == null
                ? const Icon(Icons.add_rounded, color: cardLine, size: 18)
                : Icon(
                    _equippedItemIcon(item.id),
                    color: campusItemAccentColor(item),
                    size: 19,
                  ),
          ),
        ),
      ),
    );
  }

  IconData _equippedItemIcon(String itemId) =>
      switch (campusItemsById[itemId]?.category) {
        'ai_efficiency' => Icons.auto_awesome_outlined,
        'hardware_compute' => Icons.headphones_outlined,
        'life_endurance' => Icons.battery_charging_full_outlined,
        'aesthetics_traffic' => Icons.photo_camera_outlined,
        'social_romance' => Icons.favorite_border_rounded,
        'home_side_hustle' => Icons.sports_esports_outlined,
        _ => Icons.inventory_2_outlined,
      };

  Widget _collectionPage() => Column(
        key: const ValueKey('collection-page-with-course-entry'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('collection-course-entry'),
                onPressed: _busy ? null : _openCourses,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(context.choose(
                  'My courses and prerequisites',
                  '我的课表与先修图',
                )),
              ),
            ),
          ),
          Expanded(
            child: CampusAchievementItemsPage(
              run: run,
              achievementState: _achievementState,
              onChanged: () => setState(() {}),
              showNetwork: true,
              showEndings: true,
            ),
          ),
        ],
      );

  Widget _coursePage({required bool canClose}) => Column(
        children: [
          if (canClose)
            Material(
              color: panelInk,
              child: Row(children: [
                IconButton(
                  key: const ValueKey('campus-course-close'),
                  tooltip: context.choose('Back to campus', '返回校园'),
                  onPressed: () => _selectTab(_CampusTab.campus.index),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      context.choose('Courses and prerequisites', '课表与先修图'),
                      style: campusHeading.copyWith(fontSize: 17),
                    ),
                  ),
                ),
              ]),
            ),
          Expanded(child: _courseSelection()),
        ],
      );

  Widget _courseSelection() => CampusCourseSelectionPanel(
        key: ValueKey((
          run.sessionIndex,
          run.majorId,
          run.enrolledCourseIds.join(','),
        )),
        run: run,
        majorId: run.majorId,
        sessionIndex: run.sessionIndex,
        initialCourseIds: run.enrolledCourseIds,
        onComplete: _saveCourses,
      );

  Widget _shopPage() => ListView(
        key: const ValueKey('shop-page'),
        children: [
          CampusMiniShopSheet(
            run: run,
            onChanged: () => setState(() {}),
          ),
        ],
      );

  String _timeLabel() {
    final day = _actionSlot <= 3
        ? context.choose('Monday', '周一')
        : context.choose('Weekend', '周末');
    final period = switch ((_actionSlot - 1) % 3) {
      0 => context.choose('Morning', '上午'),
      1 => context.choose('Afternoon', '下午'),
      _ => context.choose('Evening', '晚上'),
    };
    return context.choose(
      'Week ${run.totalWeekPlayed} · $day · $period',
      '第 ${run.totalWeekPlayed} 周 · $day · $period',
    );
  }
}

class _RoguelikeHud extends StatelessWidget {
  const _RoguelikeHud({
    required this.run,
    required this.techLabel,
    required this.timeLabel,
    required this.onCourses,
    required this.onInventory,
    required this.onHome,
  });

  final CampusRun run;
  final String techLabel;
  final String timeLabel;
  final VoidCallback onCourses;
  final VoidCallback onInventory;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('roguelike-double-hud'),
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 7),
      decoration: const BoxDecoration(
        color: panelInk,
        border: Border(bottom: BorderSide(color: cardLine)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Flexible(
            child: Text(timeLabel,
                maxLines: 1,
                style: campusHeading.copyWith(fontSize: 12.5),
                overflow: TextOverflow.ellipsis),
          ),
          const Spacer(),
          TextButton.icon(
            key: const ValueKey('campus-top-course-entry'),
            onPressed: onCourses,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 7),
              visualDensity: VisualDensity.compact,
              foregroundColor: gameInk,
              backgroundColor: academicMist,
              side: const BorderSide(color: seafoam),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: Text(context.choose('Timetable', '查看课表')),
          ),
          IconButton(
            key: const ValueKey('campus-inventory-action'),
            tooltip: context.choose('Quick bag', '快捷背包'),
            onPressed: onInventory,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            icon: const Icon(Icons.backpack_outlined, size: 20),
          ),
          IconButton(
            key: const ValueKey('campus-home-action'),
            tooltip: context.choose('Home', '首页'),
            onPressed: onHome,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            icon: const Icon(Icons.home_outlined, size: 20),
          ),
        ]),
        Align(
          alignment: Alignment.centerRight,
          child: Text('¥${run.money}',
              style: const TextStyle(
                  color: sand, fontSize: 12, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(
              child: _GrowthStat(Icons.school_outlined,
                  context.choose('Academic', '学业'), run.academic, academicMist)),
          const SizedBox(width: 5),
          Expanded(
              child: _GrowthStat(
                  Icons.auto_awesome_outlined, techLabel, run.tech, professionalMist)),
          const SizedBox(width: 5),
          Expanded(
              child: _GrowthStat(Icons.favorite_border_rounded,
                  context.choose('Social', '人际'), run.social, socialClayMist)),
          const SizedBox(width: 5),
          Expanded(
            child: _GrowthStat(Icons.battery_charging_full_rounded,
                context.choose('Energy', '精力'), run.energy, energyMist,
                key: const ValueKey('campus-energy-bar')),
          ),
        ]),
      ]),
    );
  }
}

class _ActionPoints extends StatelessWidget {
  const _ActionPoints({required this.run, required this.spentColors});

  final CampusRun run;
  final List<Color> spentColors;

  @override
  Widget build(BuildContext context) {
    final total = CampusRoguelikeEngine.weeklyActionPointLimit(run);
    final spent = ((run.roguelikeCounters['actionSlot'] ?? 1) - 1).clamp(0, total);
    return Wrap(
      key: const ValueKey('campus-action-points'),
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        Text(
          '${total - spent} / $total AP',
          key: const ValueKey('campus-ap-counter'),
          style: const TextStyle(
              color: gameInk, fontSize: 12, fontWeight: FontWeight.w900),
        ),
        const SizedBox(width: 3),
        for (var i = 0; i < total; i++)
          _ApDot(color: i < spentColors.length ? spentColors[i] : null),
      ],
    );
  }
}

class _ApDot extends StatelessWidget {
  const _ApDot({required this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        key: ValueKey(color == null ? 'ap-unused' : 'ap-used'),
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? Colors.transparent,
          border: Border.all(color: color ?? cardLine, width: 1.6),
        ),
      );
}

class _GrowthStat extends StatelessWidget {
  const _GrowthStat(this.icon, this.label, this.value, this.fill, {super.key});

  final IconData icon;
  final String label;
  final int value;
  final Color fill;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 14, color: gameInk),
          const SizedBox(width: 3),
          Flexible(
            child: Text('$label $value',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 10.5,
                    color: gameInk,
                    fontWeight: FontWeight.w800)),
          ),
        ]),
      );
}

class _WeeklyActionCard extends StatelessWidget {
  const _WeeklyActionCard({
    required this.option,
    required this.compact,
    required this.highlighted,
    required this.enabled,
    required this.onTap,
  });

  final _RoguelikeActionOption option;
  final bool compact;
  final bool highlighted;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        key: ValueKey(option.eventId == null
            ? 'weekly-action-card-${option.actionId}'
            : 'weekly-event-card-${option.eventId}'),
        color: highlighted
            ? Color.alphaBlend(
                option.color.withValues(alpha: .07), option.fillColor)
            : option.fillColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: option.color, width: highlighted ? 1.6 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: compact ? _compactContent(context) : _wideContent(context),
        ),
      );

  Widget _compactContent(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(9, 8, 9, 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(option.icon, color: option.color, size: 19),
              const Spacer(),
              _ApCostBadge(color: enabled ? option.color : cardLine),
            ]),
            const SizedBox(height: 3),
            Expanded(
              child: Text(option.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: campusAction.copyWith(fontSize: 13, height: 1.05)),
            ),
            _ActionPreview(parts: option.preview, fontSize: 10.5),
          ],
        ),
      );

  Widget _wideContent(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        child: Row(children: [
          Icon(option.icon, color: option.color, size: 23),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: campusAction),
                const SizedBox(height: 2),
                _ActionPreview(parts: option.preview, fontSize: 11.5),
                Text(option.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: softInk, fontSize: 11)),
              ],
            ),
          ),
          _ApCostBadge(color: enabled ? option.color : cardLine),
        ]),
      );
}

class _ActionPreview extends StatelessWidget {
  const _ActionPreview({required this.parts, required this.fontSize});

  final List<_RoguelikePreviewPart> parts;
  final double fontSize;

  @override
  Widget build(BuildContext context) => RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800),
          children: [
            for (final (index, part) in parts.indexed) ...[
              if (index > 0)
                const TextSpan(
                  text: ' · ',
                  style: TextStyle(color: softInk),
                ),
              TextSpan(text: part.text, style: TextStyle(color: part.color)),
            ],
          ],
        ),
      );
}

class _ApCostBadge extends StatelessWidget {
  const _ApCostBadge({this.color = seafoam});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('action-ap-cost'),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .54),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Text(
          '1 AP',
          style: TextStyle(
            color: color,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

class CampusStatus extends StatelessWidget {
  const CampusStatus(
      {super.key,
      required this.controller,
      this.run,
      this.inline = false,
      this.onOpenWeek});
  final VoidCallback? onOpenWeek;
  final GameController controller;
  final CampusRun? run;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final state = run ?? controller.save?.campus;
    if (state == null) {
      return Center(
          child: Text(context.choose(
              'Start a campus run to see your records.', '开始校园生涯后查看记录')));
    }
    final keepsakes = [
      for (final id in state.memories)
        if (_keepsakeLabel(id) case final label?)
          (label: label, item: CampusItem.keepsake(id)),
    ];
    if (state.phase == CampusPhase.finale && !state.demo) {
      final endingTitle =
          campusEnding(controller.catalog, state).titleFor(state);
      final report = CampusEndingExportView(
          title: _say(context, endingTitle),
          builder: (cardEnd) => CampusCareerReport(
                  run: state,
                  catalog: controller.catalog,
                  cardEndKey: cardEnd,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  keepsakes: [
                    for (final keepsake in keepsakes) keepsake.label
                  ],
                  keepsakeIcons: {
                    for (final keepsake in keepsakes)
                      keepsake.label: keepsake.item,
                  }));
      return inline
          ? report
          : ListView(padding: semesterPadding, children: [report]);
    }
    final transcript = state.transcript;
    final summary = campusRouteSummary(controller.catalog, state);
    final finalMilestones =
        summary.milestones.where((item) => item.id != 'balance');
    final ending = state.phase == CampusPhase.finale
        ? campusEnding(controller.catalog, state)
        : null;
    final gpa = summary.gpa;
    final progress = [
      if (!inline) _CampusVitals(state),
      if (!inline) ...[
        const SizedBox(height: 10),
        CampusRelationshipPanel(
            run: state, controller: controller, onOpenWeek: onOpenWeek),
        const SizedBox(height: 10),
      ],
      Panel(
          color: panelLift,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          state.studentName.isEmpty
                              ? _when(context, state)
                              : state.studentName,
                          style: sectionStyle(context)),
                      if (state.studentName.isNotEmpty)
                        Text(_when(context, state)),
                      const SizedBox(height: 6),
                      Text(_say(context, _goals[state.goal]!),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('GPA ${gpa == null ? '—' : gpa.toStringAsFixed(2)}'),
                    ]),
              ),
              const SizedBox(width: 8),
              CampusPortrait(
                  size: 68,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  expression: ending == null
                      ? CampusExpression.neutral
                      : campusFinaleExpression(
                          reached: ending != CampusEnding.open)),
            ],
          )),
      if (ending != null) ...[
        const SizedBox(height: 10),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_say(context, ending.titleFor(state)),
                  style: sectionStyle(context)),
              if (finalMilestones.isNotEmpty) ...[
                const SizedBox(height: 9),
                Text(
                  summary.reached
                      ? context.choose('Starting goal reached', '开局目标已达成')
                      : context.choose('Starting goal progress', '开局目标完成进度'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
              ],
              for (final item in finalMilestones)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: item.done
                            ? Semantics(
                                label: context.choose('Completed', '已达成'),
                                child: CampusItemIcon(
                                    CampusItem.milestone(item.id),
                                    size: 20))
                            : Semantics(
                                label: context.choose('Incomplete', '未达成'),
                                child: const Icon(
                                    Icons.radio_button_unchecked_rounded,
                                    size: 20,
                                    color: softInk)),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_say(context, item.label),
                                style: campusHeading.copyWith(fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(_say(context, item.detail),
                                style: const TextStyle(color: softInk)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (summary.bonus.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final extra in summary.bonus)
                      Chip(
                        avatar: const Icon(Icons.star_rounded, size: 16),
                        label: Text(_say(context, extra)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
      const SizedBox(height: 10),
      ExpansionTile(
        title: Text(context.choose('How scores affect the route', '数值如何影响路线')),
        children: [
          ListTile(
              title: Text(context.choose(
                  'Energy is this week’s action slots (4–8). Rest restores slots for next week. Study and research use Sanity. Rest restores it.',
                  '每周有 4–8 格行动时间。学习和科研消耗理智。休息能恢复理智和下周行动格。'))),
          ListTile(
              title: Text(context.choose(
                  'Research and accumulated campus activity points are divided by 32, Romance by 8, and Study above 75 by 20. A route needs a lead of at least 0.20 and at least 20% of the runner-up’s score. With a smaller lead and all six stats at zero or above, you get ${CampusEnding.balanced.titleFor(state).$1}.',
                  '科研和历次校园活动累计的生活分各除以 32，恋爱除以 8，学业超过 75 的部分除以 20。第一名要同时领先 0.20 和第二名得分的 20%，才会触发专线结局。领先不足且六项数值均非负，结局为“${CampusEnding.balanced.titleFor(state).$2}”。'))),
          for (final result
              in CampusEnding.values.where((item) => item != CampusEnding.open))
            ListTile(
                title: Text(_say(context, result.titleFor(state))),
                subtitle: Text(_say(context, result.detail))),
        ],
      ),
      Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.choose('Milestones', '阶段进度'),
            style: sectionStyle(context)),
        const SizedBox(height: 7),
        Wrap(spacing: 14, runSpacing: 6, children: [
          for (final (item, label) in [
            (
              CampusItem.books,
              'EAP ${transcript.entries.where((entry) => entry.key.startsWith('EAP') && entry.value >= 60).length}/4'
            ),
            (
              CampusItem.degree,
              'Common Core ${transcript.entries.where((entry) => entry.key.startsWith('CCORE') && entry.value >= 60).length}/3'
            ),
            (CampusItem.medal, 'PE ${state.pe}/8'),
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [
              CampusItemIcon(item, size: 21),
              const SizedBox(width: 5),
              Text(label),
            ]),
        ]),
      ])),
      if (keepsakes.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Panel(
                child: Wrap(spacing: 7, runSpacing: 4, children: [
              for (final keepsake in keepsakes)
                Chip(
                  avatar: CampusItemIcon(keepsake.item),
                  label: Text(_say(context, keepsake.label)),
                ),
            ]))),
      const SizedBox(height: 12),
      Text(context.choose('Course record', '课程记录'),
          style: sectionStyle(context)),
      for (final row in transcript.entries)
        ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(campusCode(controller.catalog, row.key)),
            subtitle: Text(_campusMark(row.value))),
    ];
    return inline
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: progress)
        : ListView(padding: semesterPadding, children: progress);
  }
}

CampusCopy? _keepsakeLabel(String id) =>
    _keepsakes[id] ??
    (id.startsWith('keepsake:')
        ? campusPunchlines[id.substring(9)]?.keepsake
        : null);

const _keepsakes = {
  'roommate': ('Roommate game night', '室友桌游夜'),
  'poster': ('Research poster', '研究海报'),
  'sample': ('Previous experiment notes', '旧实验记录'),
  'replicatedSample': ('Replicated lab result', '复跑验证成果'),
  'keepsake:sortRush': ('Club booth shift', '社团服务台'),
  'keepsake:micEncore': ('Open mic soundcheck', '开放麦试音'),
  'keepsake:cultureBooth': ('Culture expo stall', '文化展摊位'),
  'mentor': ('Internship mentor', '实习导师'),
  'portfolio': ('Portfolio case', '作品集案例'),
  'project': ('Personal project', '个人项目'),
  'holiday': ('Summer postcard', '暑假明信片'),
};
