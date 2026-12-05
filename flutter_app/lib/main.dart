import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/engine/game_engine.dart';
import 'domain/models/campus_session.dart';
import 'domain/models/game.dart';
import 'ui/campus_pages.dart';
import 'ui/campus_session_page.dart';
import 'ui/game_controller.dart';
import 'ui/language.dart';
import 'ui/library_pages.dart';
import 'ui/play_pages.dart';
import 'ui/reference_content.dart';
import 'ui/theme.dart';
import 'ui/widgets/campus_desk_hero.dart';
import 'ui/widgets/campus_portrait.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DkuAmcsApp());
}

class DkuAmcsApp extends StatefulWidget {
  const DkuAmcsApp({super.key});

  @override
  State<DkuAmcsApp> createState() => _DkuAmcsAppState();
}

class _DkuAmcsAppState extends State<DkuAmcsApp> {
  String _language = 'en';

  @override
  Widget build(BuildContext context) => MaterialApp(
        locale: Locale(_language),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        onGenerateTitle: (context) => context.gameTitle,
        theme: appTheme,
        debugShowCheckedModeBanner: false,
        home: _GameShell(
          language: _language,
          onLanguage: (language) => setState(() => _language = language),
        ),
      );
}

class _GameShell extends StatefulWidget {
  const _GameShell({required this.language, required this.onLanguage});
  final String language;
  final ValueChanged<String> onLanguage;

  @override
  State<_GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<_GameShell> with WidgetsBindingObserver {
  final _controller = GameController();
  int _index = 0;
  bool _classic = false;
  bool _sessionOpen = false;
  String? _lastError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_changed);
    unawaited(_boot());
  }

  Future<void> _boot() => _controller.boot();

  Future<void> _campus([CampusStart? setup]) async {
    final save = _controller.save!;
    if (save.campus == null && setup == null) {
      setup = await chooseCampusStart(context, save.appearance, 'open',
          studentName: save.studentName);
      if (!mounted || setup == null) return;
    }
    if (setup != null) {
      final ready = await _controller.dispatch(GameAction.campus, {
        'action': 'start',
        'goal': setup.goal,
        'appearance': setup.appearance.toJson(),
        'studentName': setup.studentName,
        'gender': setup.gender,
        'pronouns': setup.pronouns,
      });
      if (!mounted || !ready) return;
    }
    _classic = false;
    _select(1);
  }

  Future<void> _openSession() async {
    if (_sessionOpen || _controller.busy) return;
    _sessionOpen = true;
    _controller.playVisible = false;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => CampusSessionPage(_controller)),
    );
    _sessionOpen = false;
    if (mounted) _controller.playVisible = _classic && _index == 1;
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final language = _controller.save?.language;
    if (language != null && language != widget.language) {
      widget.onLanguage(language);
    }
    final error = _controller.actionError;
    if (!_sessionOpen && _lastError != error && error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: GameText(error)));
        }
      });
    }
    _lastError = error;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.foreground = state == AppLifecycleState.resumed;
  }

  void _select(int index) {
    _controller.playVisible = _classic && index == 1;
    setState(() => _index = index);
  }

  Future<void> _open(String title, Widget page) async {
    _controller.playVisible = false;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => Scaffold(
          appBar: AppBar(title: GameText(title)), body: SafeArea(child: page)),
    ));
    if (mounted) _controller.playVisible = _classic && _index == 1;
  }

  void _knowledge(int? id) =>
      unawaited(_open('OS 知识库', KnowledgePage(_controller.catalog, focus: id)));

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_changed);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final save = _controller.save;
    if (save == null) {
      return Scaffold(
        appBar: AppBar(title: const GameText('DKU AMCS')),
        body: Center(
            child: Padding(
          padding: const EdgeInsets.all(22),
          child: _controller.loadError == null
              ? const CircularProgressIndicator()
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  GameText(_controller.loadError!),
                  const SizedBox(height: 12),
                  FilledButton(
                      onPressed: _controller.busy ? null : _boot,
                      child: const GameText('重试读取')),
                ]),
        )),
      );
    }
    final campus = save.campus;
    final focused = !_classic && _index == 1 && campus != null;
    final pages = [
      if (_classic)
        Column(children: [
          TextButton(
              onPressed: () => setState(() => _classic = false),
              child: Text(context.choose('Back to campus life', '返回校园生涯'))),
          Expanded(
              child: _HomePage(
                  controller: _controller,
                  onContinue: () => _select(1),
                  onLibrary: () => _select(3))),
        ])
      else
        CampusHome(
            controller: _controller,
            sessionAction: FilledButton(
              key: const ValueKey('open-campus-session'),
              onPressed: _controller.busy ? null : _openSession,
              child: Text(switch (save.campusSession?.phase) {
                null => context.choose('Play a seven-week Session', '开始七周 Session'),
                SessionPhase.finished =>
                  context.choose('View Session results', '查看 Session 结算'),
                _ => context.choose('Continue Session', '继续七周 Session'),
              }),
            ),
            onPlay: (setup) => unawaited(_campus(setup)),
            onLegacy: () {
              _classic = true;
              _select(1);
            }),
      if (_classic)
        RunPage(
            key: ValueKey(save.run?.seed),
            controller: _controller,
            onHome: () => _select(0),
            onConcept: _knowledge)
      else if (campus != null)
        CampusPage(
            key: ValueKey((
              campus.demo,
              campus.seed,
              campus.session,
              campus.week,
              campus.phase,
              campus.courses.firstOrNull
            )),
            controller: _controller,
            run: campus,
            onHome: () => _select(0))
      else
        Center(
            child: FilledButton(
                onPressed: _controller.busy ? null : () => _campus(),
                child: Text(context.choose('Start freshman year', '开始大一生活')))),
      if (_classic)
        StatusPage(_controller)
      else
        CampusStatus(
            controller: _controller,
            run: campus,
            onOpenWeek: () => _campus()),
      LibraryPage(
          controller: _controller, open: _open, openKnowledge: _knowledge),
    ];
    return PopScope(
        canPop: !focused,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && focused) _select(0);
        },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: focused ? 50 : null,
            leading: focused
                ? IconButton(
                    onPressed: () => _select(0),
                    tooltip: context.choose('Home', '首页'),
                    icon: const Icon(Icons.arrow_back_rounded))
                : null,
            title: focused
                ? Text(
                    campus.studentName.isEmpty
                        ? context.choose('Campus diary', '校园日记')
                        : context.choose("${campus.studentName}’s diary",
                            '${campus.studentName}的校园日记'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: campusHeading.copyWith(
                        letterSpacing: .1,
                        fontSize: 19))
                : GameText(const ['DKU AMCS', '学期模拟', '状态面板', '本机档案'][_index],
                    style: campusHeading),
            actions: [
              if (_controller.busy)
                const Padding(
                    padding: EdgeInsets.only(right: 19),
                    child: SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2))),
              PopupMenuButton<String>(
                enabled: !_controller.busy,
                tooltip: focused
                    ? context.choose('Career menu', '生涯菜单')
                    : context.choose('Language', '语言'),
                onSelected: (choice) async {
                  if (choice == 'records') {
                    _select(2);
                    return;
                  }
                  if (choice == 'outfit') {
                    final appearance = await chooseCampusAppearance(
                        context, _controller.save!.appearance,
                        starting: false);
                    if (appearance != null && mounted) {
                      await _controller.dispatch(GameAction.appearance,
                          {'appearance': appearance.toJson()});
                    }
                    return;
                  }
                  if (choice != widget.language) {
                    await _controller
                        .dispatch(GameAction.language, {'language': choice});
                  }
                },
                itemBuilder: (_) => [
                  if (focused)
                    PopupMenuItem(
                        value: 'outfit',
                        child: Text(context.choose(
                            'Appearance', '造型'))),
                  if (focused)
                    PopupMenuItem(
                        value: 'records',
                        child: Text(context.choose('Campus records', '校园记录'))),
                  if (focused) const PopupMenuDivider(),
                  const PopupMenuItem(value: 'en', child: Text('English')),
                  const PopupMenuItem(value: 'zh', child: Text('简体中文')),
                ],
                child: focused
                    ? const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.more_horiz_rounded))
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.language, size: 19),
                          const SizedBox(width: 5),
                          Text(context.choose('EN', '中文'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ]),
                      ),
              ),
            ],
          ),
          body: SafeArea(
              bottom: focused,
              child: IndexedStack(index: _index, children: pages)),
          bottomNavigationBar: focused
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  height: 68,
                  destinations: [
                    NavigationDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: const Icon(Icons.home),
                        label: context.tr('首页')),
                    NavigationDestination(
                        icon: const Icon(Icons.view_timeline_outlined),
                        selectedIcon: const Icon(Icons.view_timeline),
                        label: context.tr('学期')),
                    NavigationDestination(
                        icon: const Icon(Icons.monitor_heart_outlined),
                        selectedIcon: const Icon(Icons.monitor_heart),
                        label: context.tr('状态')),
                    NavigationDestination(
                        icon: const Icon(Icons.inventory_2_outlined),
                        selectedIcon: const Icon(Icons.inventory_2),
                        label: context.tr('档案')),
                  ],
                ),
        ));
  }
}

class _HomePage extends StatefulWidget {
  const _HomePage(
      {required this.controller,
      required this.onContinue,
      required this.onLibrary});
  final GameController controller;
  final VoidCallback onContinue;
  final VoidCallback onLibrary;

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  bool _setup = false;
  GameDifficulty? _difficulty;
  double _target = 3.5;
  final _bonuses = <String>{};

  Future<void> _prepare() async {
    final active = widget.controller.save?.run;
    if (active != null && active.phase != GamePhase.ending) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const GameText('替换当前学期进度？'),
          content: const GameText('确认开局后，当前游戏会被替换。个人档案、记忆点和图鉴会保留。'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const GameText('取消')),
            FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const GameText('设置新局')),
          ],
        ),
      );
      if (!mounted || replace != true) return;
    }
    setState(() => _setup = true);
  }

  Future<void> _start() async {
    final result = await widget.controller.dispatch(GameAction.start, {
      'difficulty': _difficulty!.name,
      'target': _target,
      'bonuses': _bonuses.toList(),
    });
    if (mounted && result) {
      setState(() {
        _setup = false;
        _difficulty = null;
        _bonuses.clear();
      });
      widget.onContinue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final save = widget.controller.save!;
    final run = save.run;
    if (_setup) {
      final eligible = save.bonuses.entries
          .where((entry) => entry.value > 0)
          .map((e) => e.key);
      return PhaseLayout(
        actions: Wrap(spacing: 10, alignment: WrapAlignment.end, children: [
          TextButton(
              onPressed: widget.controller.busy
                  ? null
                  : () => setState(() => _setup = false),
              child: const GameText('返回')),
          FilledButton(
              onPressed:
                  _difficulty == null || widget.controller.busy ? null : _start,
              child: const GameText('确认入学')),
        ]),
        children: [
          const TextBlock('学期目标', '选择难度和 GPA 目标。大一下结束后可选择 CS 或 MATH。'),
          const SizedBox(height: 16),
          Panel(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                RadioListTile<GameDifficulty>(
                  title: const GameText('普通模式'),
                  subtitle: const GameText('按自己的节奏分配 AP。'),
                  value: GameDifficulty.normal,
                  groupValue: _difficulty,
                  onChanged: (d) => setState(() => _difficulty = d),
                ),
                RadioListTile<GameDifficulty>(
                  title: const GameText('地狱模式'),
                  subtitle: const GameText('60 秒 DDL，负面数值提高 50%。'),
                  value: GameDifficulty.hell,
                  groupValue: _difficulty,
                  onChanged: (d) => setState(() => _difficulty = d),
                ),
              ])),
          const SizedBox(height: 12),
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                GameText('目标 GPA · ${_target.toStringAsFixed(1)}',
                    style: sectionStyle(context)),
                Slider(
                    value: _target,
                    min: 2,
                    max: 4,
                    divisions: 20,
                    label: _target.toStringAsFixed(1),
                    onChanged: (value) => setState(() => _target = value)),
              ])),
          if (eligible.isNotEmpty) ...[
            const SizedBox(height: 12),
            GameText('携带加成 · ${_bonuses.length} / 2',
                style: sectionStyle(context)),
            for (final id in eligible)
              CheckboxListTile(
                  title: GameText(bonusText[id]!.$1),
                  subtitle: GameText(bonusText[id]!.$2),
                  value: _bonuses.contains(id),
                  onChanged: !_bonuses.contains(id) && _bonuses.length >= 2
                      ? null
                      : (value) => setState(() => value == true
                          ? _bonuses.add(id)
                          : _bonuses.remove(id))),
          ],
        ],
      );
    }
    return ListView(
      padding: semesterPadding,
      children: [
        const CampusDeskHero(),
        const SizedBox(height: 14),
        if (run == null)
          OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: panelLift,
                foregroundColor: gameInk,
                side: const BorderSide(color: seafoam, width: 1.5),
              ),
              onPressed: widget.controller.busy ? null : _prepare,
              icon: const Icon(Icons.play_arrow),
              label: const GameText('开始新一局'))
        else if (run.phase != GamePhase.ending)
          FilledButton.icon(
              onPressed: widget.controller.busy ? null : widget.onContinue,
              icon: const Icon(Icons.play_arrow),
              label: const GameText('继续游戏'))
        else
          OutlinedButton.icon(
              onPressed: widget.onContinue,
              icon: const Icon(Icons.flag_outlined),
              label: const GameText('查看上局结局')),
        const SizedBox(height: 8),
        if (run == null)
          const OutlinedButton(onPressed: null, child: GameText('继续游戏'))
        else
          OutlinedButton.icon(
              onPressed: widget.controller.busy ? null : _prepare,
              icon: const Icon(Icons.add),
              label: const GameText('开始新一局')),
        const SizedBox(height: 11),
        if (run != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Panel(
                child: GameText(
                    '${semesterNames[run.semester]} · ${run.rounds} / 32 回合 · '
                    '${run.track?.name.toUpperCase() ?? '待分流'}',
                    style: const TextStyle(color: seafoam))),
          ),
        if (run?.bonuses.contains('guide') == true)
          const Panel(
              child: TextBlock('开局攻略', '第二回合结束前，优先把每门课推过 40%，可以避免期中警告。')),
        TextButton.icon(
            onPressed: widget.onLibrary,
            icon: const Icon(Icons.menu_book_outlined),
            label: const GameText('查看档案与玩法')),
      ],
    );
  }
}
