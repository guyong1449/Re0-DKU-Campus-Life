import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/engine/campus_weekly_rewards.dart'
    show unreadCampusAchievementCount;
import 'domain/engine/game_engine.dart';
import 'domain/models/campus_run.dart';
import 'domain/models/game.dart';
import 'platform/portrait_io.dart' show initializePortraitStorage;
import 'platform/site_language_stub.dart'
    if (dart.library.js_interop) 'platform/site_language_web.dart';
import 'ui/campus_audio.dart';
import 'ui/campus_onboarding_flow.dart';
import 'ui/campus_pages.dart';
import 'ui/game_controller.dart';
import 'ui/language.dart';
import 'ui/theme.dart';
import 'ui/widgets/campus_profile_editor.dart';
import 'ui/widgets/campus_save_backup_controls.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled platform error: $error\n$stack');
    return true;
  };
  if (kIsWeb) {
    try {
      await initializePortraitStorage();
    } catch (error) {
      // A blocked portrait database must not keep the game from opening.
      debugPrint('Cannot open the local portrait library: $error');
    }
  }
  runApp(kIsWeb
      ? Listener(
          onPointerDown: (_) => unawaited(CampusAudio.ensureBgmStarted()),
          child: const DkuAmcsApp(),
        )
      : const DkuAmcsApp());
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
    _language = widget.controller?.save?.language ?? GameSave.defaultLanguage;
    setSiteLanguage(_language);
  }

  void _changeLanguage(String language) {
    setSiteLanguage(language);
    setState(() => _language = language);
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
          onLanguage: _changeLanguage,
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
  (String, String)? _lastError;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? GameController();
    _ownsController = widget.controller == null;
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_changed);
    if (_controller.save == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.save == null) {
          unawaited(_controller.boot());
        }
      });
    }
    if (kIsWeb) return; // Wait for the first user gesture before audio.
    unawaited(
      CampusAudio.ensureBgmStarted().catchError((Object e, StackTrace st) {
        debugPrint('CampusAudio.ensureBgmStarted failed: $e\n$st');
      }),
    );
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
          final message = context.choose(error.$1, error.$2);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      });
    }
    _lastError = error;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    _controller.foreground = active;
    unawaited(
      CampusAudio.setAppForeground(active)
          .catchError((Object e, StackTrace st) {
        debugPrint('CampusAudio.setAppForeground failed: $e\n$st');
      }),
    );
  }

  void _showHome() {
    _controller.playVisible = false;
    setState(() {
      _playing = false;
      _requestedTab = null;
      _editCoursesOnOpen = false;
    });
  }

  CampusTab? _requestedTab;

  bool _editCoursesOnOpen = false;

  void _showGame({CampusTab? tab, bool editCourses = false}) {
    if (_controller.save?.campus == null) return;
    _controller.playVisible = true;
    setState(() {
      _requestedTab = tab;
      _editCoursesOnOpen = editCourses;
      _playing = true;
    });
  }

  Future<void> _editActiveProfile() async {
    final save = _controller.save;
    final run = save?.campus;
    if (save == null || run == null || _controller.busy) return;
    final result = await showCampusProfileEditor(
      context,
      name: save.studentName,
      appearance: save.appearance,
      pronouns: run.pronouns,
      initialGender: run.gender,
    );
    if (!mounted || result == null) return;
    final currentName = CampusRun.validStudentName(save.studentName) ?? 'Alex';
    if (result.name != currentName ||
        result.appearance != save.appearance ||
        result.gender != run.gender ||
        result.pronouns != run.pronouns) {
      await _campusAction('editCampusProfile', {
        'studentName': result.name,
        'appearance': result.appearance.toJson(),
        'gender': result.gender,
        'pronouns': result.pronouns,
      });
    }
  }

  Future<void> _toggleLanguage() async {
    final language = widget.language == 'en' ? 'zh' : 'en';
    await _controller.dispatch(GameAction.language, {'language': language});
  }

  bool _startingRoguelike = false;

  Future<void> _startNewRoguelike() async {
    if (_startingRoguelike || _controller.busy) return;
    _startingRoguelike = true;
    try {
      await _startNewRoguelikeFlow();
    } finally {
      _startingRoguelike = false;
    }
  }

  Future<void> _startNewRoguelikeFlow() async {
    final save = _controller.save;
    final previousRun = save?.campus;
    if (save == null || previousRun == null) return;
    final targetWeeks = await showDialog<int>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('campus-new-run-mode-dialog'),
        title: Text(context.choose('Start a new run', '开启新局')),
        content: Text(context.choose(
          'Choose the length for your new run in this save slot. 7-week sprint is a quick run; 24 weeks plays through the full story.',
          '选一下这档的节奏：7 周轻快体验一学期，24 周完整走完多条主线和隐藏线。',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(context.choose('Cancel', '取消')),
          ),
          OutlinedButton(
            key: const ValueKey('campus-new-run-7w'),
            onPressed: () => Navigator.pop(dialog, 7),
            child: Text(context.choose('7-Week Sprint', '7 周快局')),
          ),
          FilledButton(
            key: const ValueKey('campus-new-run-24w'),
            onPressed: () => Navigator.pop(dialog, 24),
            child: Text(context.choose('24-Week Full', '24 周完整')),
          ),
        ],
      ),
    );
    if (targetWeeks == null || !mounted) return;
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (routeContext) => CampusOnboardingFlow(
        initialStudentName: save.studentName,
        initialAppearance: save.appearance,
        initialPronouns: previousRun.pronouns,
        onComplete: (selection) async {
          final saved = await _campusAction('start', {
            'goal': 'open',
            'campaignWeeks': targetWeeks,
            'majorId': selection.majorId,
            'traitId': selection.traitId,
            'courseIds': selection.courseIds,
            if (selection.courseInstructors.isNotEmpty)
              'courseInstructors': {
                for (final entry in selection.courseInstructors.entries)
                  entry.key: {
                    'professorName': entry.value.professorName,
                    if (entry.value.packPortrait != null)
                      'packPortrait': entry.value.packPortrait!.toJson(),
                  },
              },
            'studentName': selection.studentName,
            'gender': selection.gender,
            'pronouns': selection.pronouns,
            'appearance': selection.appearance.toJson(),
            'endingHintsEnabled': selection.endingHintsEnabled,
          });
          if (!saved) return;
          if (mounted) _showGame();
          if (routeContext.mounted) Navigator.pop(routeContext);
        },
      ),
    ));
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
                      Text(switch (_controller.loadError!) {
                        GameLoadFailure.newerSave => context.choose(
                          'This save was created by a newer version. Open it with that version.',
                          '此存档由较新的版本创建。请用对应版本打开。',
                        ),
                        GameLoadFailure.unreadableData => context.choose(
                          'Could not load local game data or your save.',
                          '无法加载本地资料或存档。',
                        ),
                      }),
                      const SizedBox(height: 12),
                      if (_controller.canStartFreshSave) ...[
                        FilledButton(
                          key: const ValueKey('campus-start-fresh-save'),
                          onPressed: _controller.busy
                              ? null
                              : _controller.startFreshSave,
                          child: Text(
                            context.choose('Start fresh', '直接开始新游戏'),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      OutlinedButton(
                        onPressed: _controller.busy ? null : _controller.boot,
                        child: Text(context.choose('Retry', '重试读取')),
                      ),
                      if (_controller.canRestoreBackup) ...[
                        const SizedBox(height: 8),
                        CampusSaveBackupControls(controller: _controller),
                      ],
                    ]),
            ),
          ),
        ),
      );
    }

    final run = save.campus;
    final playing = _playing && run != null;
    return playing
        ? CampusRoguelikeDashboard(
              key: ValueKey(run.achievementRunId ?? (save.activeCampusSlot, run.seed)),
              run: run,
              initialTab: _requestedTab,
              editCoursesOnOpen: _editCoursesOnOpen,
              onEditProfile: _editActiveProfile,
              appearance: save.appearance,
              achievementStateJson: save.campusAchievementState,
              catalog: _controller.catalog,
              onHome: _showHome,
              onNewRun: _startNewRoguelike,
              onSettleAction: _controller.dispatchCampusSettlement,
              onSaveHintPreference: _controller.saveHintPreference,
              onDiscoverScene: (id, source, event, key, week) =>
                  _campusAction('roguelikeDiscoverScene', {'actionId': id,
                    'source': source, 'eventId': event, 'sceneKey': key, 'week': week}),
              onSocialAction: _campusAction,
              onRenameContact: (id, name) => _campusAction(
                  'renameCampusContact', {'contactId': id, 'name': name}),
              onCustomizeContact: (id, patch) => _campusAction('customizeCampusContact', {
                'id': id,
                ...patch.toJson(),








              }),
              readSettledRun: () => _controller.save?.campus,
              readActiveCampusSlot: () => _controller.save?.activeCampusSlot,
              readAchievementState: () => _controller.save?.campusAchievementState,
              onCourses: (courseIds) => _campusAction(
                  'roguelikeEditCourses', {'courseIds': courseIds}),
              onSaveCoursesAndRoommate: (courseIds,
                      {roommateId, randomNewRoommate = false}) =>
                  _campusAction('roguelikeEditCourses', {
                'courseIds': courseIds,
                if (roommateId != null) 'roommateId': roommateId,
                if (randomNewRoommate) 'randomNewRoommate': true,
              }),
              onWeekendShopPromptSeen: (recap) =>
                  _campusAction('ackWeekendShopPrompt', {'recap': recap}),
              onShopAction: (action, id) =>
                  _campusAction(action, {'itemId': id}),
            )
        : Scaffold(
            backgroundColor: pageInk,
            bottomNavigationBar: CampusBottomNavigation(
              unreadAchievements:
                  run == null ? 0 : unreadCampusAchievementCount(run),
              onSelect: _controller.busy
                  ? null
                  : (tab) {
                      if (run != null) {
                        _showGame(tab: tab);
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: Text(context.choose(
                              'Select a save or start a new run.',
                              '请先选择存档或开始新游戏。',
                            )),
                          ));
                      }
                    },
            ),
            body: SafeArea(
              child: CampusHome(
                controller: _controller,
                onPlay: (_) => _showGame(),
                onEditProfile: _editActiveProfile,
                onEditCourses: () => _showGame(
                  tab: CampusTab.courses,
                  editCourses: true,
                ),
                onToggleLanguage: _toggleLanguage,
              ),
            ),
          );
  }
}
