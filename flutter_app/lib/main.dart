import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/engine/game_engine.dart';
import 'ui/campus_pages.dart';
import 'ui/game_controller.dart';
import 'ui/language.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DkuAmcsApp());
}

class DkuAmcsApp extends StatefulWidget {
  const DkuAmcsApp({super.key, this.controller});

  final GameController? controller;

  @override
  State<DkuAmcsApp> createState() => _DkuAmcsAppState();
}

class _DkuAmcsAppState extends State<DkuAmcsApp> {
  late String _language;

  @override
  void initState() {
    super.initState();
    _language = widget.controller?.save?.language ?? 'en';
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        locale: Locale(_language),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        onGenerateTitle: (context) => context.gameTitle,
        theme: appTheme,
        debugShowCheckedModeBanner: false,
        home: _CampusApp(
          controller: widget.controller,
          language: _language,
          onLanguage: (language) => setState(() => _language = language),
        ),
      );
}

class _CampusApp extends StatefulWidget {
  const _CampusApp({
    required this.language,
    required this.onLanguage,
    this.controller,
  });

  final GameController? controller;
  final String language;
  final ValueChanged<String> onLanguage;

  @override
  State<_CampusApp> createState() => _CampusAppState();
}

class _CampusAppState extends State<_CampusApp> with WidgetsBindingObserver {
  late final GameController _controller;
  late final bool _ownsController;
  bool _playing = false;
  String? _lastError;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? GameController();
    _ownsController = widget.controller == null;
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_changed);
    if (_controller.save == null) unawaited(_controller.boot());
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final language = _controller.save?.language;
    if (language != null && language != widget.language) {
      widget.onLanguage(language);
    }
    final error = _controller.actionError;
    if (_lastError != error && error != null) {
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

  void _showHome() {
    _controller.playVisible = false;
    setState(() => _playing = false);
  }

  void _showGame() {
    if (_controller.save?.campus == null) return;
    _controller.playVisible = true;
    setState(() => _playing = true);
  }

  Future<void> _toggleLanguage() async {
    final language = widget.language == 'en' ? 'zh' : 'en';
    await _controller.dispatch(GameAction.language, {'language': language});
  }

  Future<bool> _campusAction(
    String action, [
    Map<String, dynamic> arguments = const {},
  ]) =>
      _controller.dispatch(GameAction.campus, {
        ...arguments,
        'action': action,
        'demo': _controller.save?.campus?.demo ?? false,
      });

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_changed);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final save = _controller.save;
    if (save == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: _controller.loadError == null
                  ? const CircularProgressIndicator()
                  : Column(mainAxisSize: MainAxisSize.min, children: [
                      GameText(_controller.loadError!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _controller.busy ? null : _controller.boot,
                        child: const GameText('重试读取'),
                      ),
                    ]),
            ),
          ),
        ),
      );
    }

    final run = save.campus;
    final playing = _playing && run != null;
    return PopScope(
      canPop: !playing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && playing) _showHome();
      },
      child: playing
          ? CampusRoguelikeDashboard(
              run: run,
              appearance: save.appearance,
              onHome: _showHome,
              onAction: (taskId) =>
                  _campusAction('roguelikeAction', {'taskId': taskId}),
              onSettleAction: _controller.dispatchCampusSettlement,
              onRiskInsight: (item, scene, choice) =>
                  _campusAction('roguelikeRiskInsight', {
                    'itemId': item, 'sceneId': scene, 'choiceId': choice,
                  }),
              readSettledRun: () => _controller.save?.campus,
              onCourses: (courseIds) =>
                  _campusAction('roguelikeCourses', {'courseIds': courseIds}),
              onWeekendShopPromptSeen: () =>
                  _campusAction('ackWeekendShopPrompt'),
              onShopAction: (action, id) => _campusAction(action, {'itemId': id}),
            )
          : Scaffold(
              backgroundColor: pageInk,
              body: SafeArea(
                child: Stack(children: [
                  Positioned.fill(
                    top: 52,
                    child: CampusHome(
                      controller: _controller,
                      onPlay: (_) => _showGame(),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 12,
                    child: OutlinedButton.icon(
                      key: const ValueKey('campus-language-toggle'),
                      onPressed: _controller.busy ? null : _toggleLanguage,
                      icon: const Icon(Icons.language_rounded, size: 19),
                      label: Text(widget.language == 'en' ? '中文' : 'EN'),
                    ),
                  ),
                ]),
              ),
            ),
    );
  }
}
