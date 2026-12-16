import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../domain/engine/game_engine.dart';

import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import '../platform/first_visit.dart' show FirstVisit;
import 'campus_onboarding_flow.dart';
import 'game_controller.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_home_profile.dart';
import 'widgets/campus_lounge_stage.dart' deferred as lounge;
import 'widgets/campus_title_mark.dart';
import 'widgets/campus_save_slots_card.dart';
import 'widgets/campus_save_backup_controls.dart';

import 'widgets/campus_paper.dart';
import 'campus_page_contract.dart';

enum _CampusMode { quick, career }

class CampusHome extends StatefulWidget {
  const CampusHome(
      {super.key,
      required this.controller,
      required this.onPlay,
      this.initialVisit,
      this.onPreparePlay,
      this.onEditProfile,
      this.onEditCourses,
      this.onToggleLanguage,
      VoidCallback? onSession});
  final GameController controller;
  final ValueChanged<CampusStart?> onPlay;
  final FirstVisit? initialVisit;
  final VoidCallback? onPreparePlay;
  final VoidCallback? onEditProfile;
  final VoidCallback? onEditCourses;
  final VoidCallback? onToggleLanguage;

  @override
  State<CampusHome> createState() => _CampusHomeState();
}

class _CampusHomeState extends State<CampusHome> {
  _CampusMode? _pickedMode;
  final _homeScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final visit = widget.initialVisit;
    if (visit == null) return;
    _pickedMode = visit.weeks == 24 ? _CampusMode.career : _CampusMode.quick;
    // The browser already owns the start screen. Build the editor as the
    // first visible Flutter route, keeping Home underneath for Back.
    final binding = WidgetsBinding.instance;
    binding.deferFirstFrame();
    binding.addPostFrameCallback((_) {
      try {
        if (!mounted || controller.busy || !identical(controller.save, visit.profile)) {
          return;
        }
        unawaited(_startRoguelike(context,
            campaignWeeks: visit.weeks,
            slotId: visit.profile.activeCampusSlot,
            visit: visit));
      } finally {
        binding.allowFirstFrame();
      }
    });
  }

  @override
  void dispose() {
    _homeScroll.dispose();
    super.dispose();
  }

  bool _hasPendingLoungeResidents = false;
  bool _hasPendingLoungeScene = false;
  bool _hasPendingLoungeActivity = false;
  bool _hasPendingLoungeExpression = false;
  bool _hasPendingLoungeFx = false;
  bool _flushingLounge = false;
  bool _loungeResidentsDirty = false;
  bool _loungeSceneDirty = false;
  bool _loungeActivityDirty = false;
  bool _loungeExpressionDirty = false;
  bool _loungeFxDirty = false;
  List<String>? _pendingLoungeResidentIds;
  String? _pendingLoungeSceneId;
  String? _pendingLoungeActivityOverride;
  String? _pendingLoungeExpressionOverride;
  String? _pendingLoungeFxOverride;

  void _saveLoungePreferences({
    required List<String>? residentIds,
    String? sceneId,
    String? activityOverride,
    String? expressionOverride,
    String? fxOverride,
  }) {
    if (residentIds != null) {
      _hasPendingLoungeResidents = true;
      _pendingLoungeResidentIds = residentIds;
      _loungeResidentsDirty = true;
    }
    _hasPendingLoungeScene = true;
    _pendingLoungeSceneId = sceneId;
    _loungeSceneDirty = true;
    _hasPendingLoungeActivity = true;
    _pendingLoungeActivityOverride = activityOverride;
    _loungeActivityDirty = true;
    _hasPendingLoungeExpression = true;
    _pendingLoungeExpressionOverride = expressionOverride;
    _loungeExpressionDirty = true;
    _hasPendingLoungeFx = true;
    _pendingLoungeFxOverride = fxOverride;
    _loungeFxDirty = true;
    unawaited(_flushPendingLounge());
  }

  bool get _hasAnyLoungeDirty =>
      _loungeResidentsDirty ||
      _loungeSceneDirty ||
      _loungeActivityDirty ||
      _loungeExpressionDirty ||
      _loungeFxDirty;

  Future<void> _flushPendingLounge() async {
    if (_flushingLounge) return;
    _flushingLounge = true;
    var waitCycles = 0;
    var timedOutWaiting = false;
    try {
      while (_hasAnyLoungeDirty && waitCycles < 80) {
        if (!mounted) {
          break;
        }
        if (controller.busy) {
          waitCycles++;
          await Future<void>.delayed(const Duration(milliseconds: 24));
          continue;
        }
        waitCycles = 0;
        final includeResidents = _loungeResidentsDirty;
        final includeScene = _loungeSceneDirty;
        final includeActivity = _loungeActivityDirty;
        final includeExpression = _loungeExpressionDirty;
        final includeFx = _loungeFxDirty;
        _loungeResidentsDirty = false;
        _loungeSceneDirty = false;
        _loungeActivityDirty = false;
        _loungeExpressionDirty = false;
        _loungeFxDirty = false;
        final residentIds = _pendingLoungeResidentIds;
        final sceneId = _pendingLoungeSceneId;
        final activityOverride = _pendingLoungeActivityOverride;
        final expressionOverride = _pendingLoungeExpressionOverride;
        final fxOverride = _pendingLoungeFxOverride;
        final ok = await controller.dispatch(GameAction.lounge, {
          if (includeResidents && residentIds != null)
            'loungeResidentIds': residentIds,
          if (includeScene) 'loungeBackdropId': sceneId,
          if (includeActivity) 'loungeActivityOverride': activityOverride,
          if (includeExpression) 'loungeExpressionOverride': expressionOverride,
          if (includeFx) 'loungeFxOverride': fxOverride,
        });
        if (includeResidents && !_loungeResidentsDirty) {
          _hasPendingLoungeResidents = false;
        }
        if (includeScene && !_loungeSceneDirty) {
          _hasPendingLoungeScene = false;
        }
        if (includeActivity && !_loungeActivityDirty) {
          _hasPendingLoungeActivity = false;
        }
        if (includeExpression && !_loungeExpressionDirty) {
          _hasPendingLoungeExpression = false;
        }
        if (includeFx && !_loungeFxDirty) {
          _hasPendingLoungeFx = false;
        }
        if (!mounted || !ok) {
          break;
        }
      }
      if (waitCycles >= 80 && _hasAnyLoungeDirty) {
        timedOutWaiting = true;
      }
    } finally {
      _flushingLounge = false;
      if (!mounted || timedOutWaiting) {
        _loungeResidentsDirty = false;
        _loungeSceneDirty = false;
        _loungeActivityDirty = false;
        _loungeExpressionDirty = false;
        _loungeFxDirty = false;
        _hasPendingLoungeResidents = false;
        _hasPendingLoungeScene = false;
        _hasPendingLoungeActivity = false;
        _hasPendingLoungeExpression = false;
        _hasPendingLoungeFx = false;
      }
      if (mounted) {
        setState(() {});
        if (!timedOutWaiting && _hasAnyLoungeDirty) {
          unawaited(_flushPendingLounge());
        }
      }
    }
  }

  _CampusMode get _mode =>
      _pickedMode ??
      ((controller.save?.campus?.campaignWeeks ?? 7) == 7
          ? _CampusMode.quick
          : _CampusMode.career);

  GameController get controller => widget.controller;

  Future<void> _startRoguelike(
    BuildContext context, {
    required int campaignWeeks,
    String? slotId,
    FirstVisit? visit,
  }) async {
    if (visit == null && !await _showAiNotice()) return;
    if (!context.mounted) return;
    widget.onPreparePlay?.call();
    Widget editor(BuildContext routeContext) => CampusOnboardingFlow(
        initialStudentName: visit?.name ?? controller.save!.studentName,
        initialAppearance: visit?.appearance ?? controller.save!.appearance,
        initialPronouns: controller.save!.campus?.pronouns,
        onComplete: (selection) async {
          final saved = await controller.dispatch(GameAction.campus, {
            'action': 'start',
            if (slotId != null) 'slotId': slotId,
            'goal': 'open',
            'campaignWeeks': campaignWeeks,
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
          if (mounted) widget.onPlay(null);
          if (routeContext.mounted) Navigator.pop(routeContext);
        },
      );
    await Navigator.of(context).push<void>(
      visit == null
          ? MaterialPageRoute<void>(builder: editor)
          : PageRouteBuilder<void>(
              pageBuilder: (context, _, __) => editor(context),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
    );
  }

  Future<void> _restartSlot(String slotId) async {
    final run = controller.save?.campusSlots[slotId];
    if (run == null || controller.busy) return;
    final index = GameSave.campusSlotNumber(slotId);
    final ok = await showCampusConfirmDialog(
      context,
      dialogKey: const ValueKey('campus-restart-slot-confirmation'),
      title: context.choose('Restart slot $index?', '重开存档 $index？'),
      message: context.choose(
          'Starting a new run will overwrite this save.', '开始新游戏会覆盖这个存档。'),
      cancelLabel: context.choose('Cancel', '取消'),
      confirmLabel: context.choose('Restart', '重开'),
    );
    if (!ok || !mounted) return;
    await _startRoguelike(
      context,
      campaignWeeks: run.campaignWeeks,
      slotId: slotId,
    );
  }

  Future<void> _continueRoguelike() async {
    if (await _showAiNotice() && mounted) widget.onPlay(null);
  }

  Future<bool> _showAiNotice() async {
    if (controller.save!.seenAiNotice) return true;
    return controller.dispatch(GameAction.aiNotice);
  }

  // Loading a new game should not require the animated lounge or its studio.
  late Future<void> _loungeReady = lounge.loadLibrary();

  Widget _loungeSection(CampusRun run, GameSave save) => FutureBuilder<void>(
        future: _loungeReady,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return OutlinedButton.icon(
              onPressed: () => setState(() => _loungeReady = lounge.loadLibrary()),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.choose('Reload lounge', '重新加载休息室')),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          return lounge.CampusLoungeCard(
            run: run,
            appearance: save.appearance,
            savedResidentIds: _hasPendingLoungeResidents
                ? _pendingLoungeResidentIds
                : save.loungeResidentIds,
            savedSceneId: _hasPendingLoungeScene
                ? _pendingLoungeSceneId
                : save.loungeBackdropId,
            savedActivityOverride: _hasPendingLoungeActivity
                ? _pendingLoungeActivityOverride
                : save.loungeActivityOverride,
            savedExpressionOverride: _hasPendingLoungeExpression
                ? _pendingLoungeExpressionOverride
                : save.loungeExpressionOverride,
            savedFxOverride: _hasPendingLoungeFx
                ? _pendingLoungeFxOverride
                : save.loungeFxOverride,
            onLoungeChanged: _saveLoungePreferences,
          );
        },
      );

  Widget _buildMasthead() {
    const title = CampusTitleMark();
    if (widget.onToggleLanguage == null) return title;
    final language = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton.icon(
        key: const ValueKey('campus-language-toggle'),
        onPressed: controller.busy ? null : widget.onToggleLanguage,
        style: TextButton.styleFrom(foregroundColor: softInk),
        icon: const Icon(Icons.language_rounded, size: 17),
        label: Text(context.choose('中文', 'English')),
      ),
    );
    return LayoutBuilder(builder: (context, constraints) {
      // Reserve equal side columns for both languages. If they don't fit,
      // the switch gets its own line and the mark keeps the full card width.
      final sideWidth = MediaQuery.textScalerOf(context).scale(116);
      if (constraints.maxWidth < CampusTitleMark.maxWidth + 2 * sideWidth) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          language,
          title,
        ]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          const SizedBox(width: CampusTitleMark.maxWidth, child: title),
          Expanded(child: language),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final save = controller.save!;
    final run = save.campus;
    final selectedCampaignWeeks = _mode == _CampusMode.quick ? 7 : 24;
    final viewingFinale = run?.campaignWeeks == selectedCampaignWeeks &&
        run?.phase == CampusPhase.finale;
    final continuing = run?.campaignWeeks == selectedCampaignWeeks &&
        (run?.phase != CampusPhase.finale || viewingFinale);
    final children = <Widget>[
      CampusPaper(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMasthead(),
              if (!save.seenAiNotice) ...const [
                SizedBox(height: 8),
                Text(
                  'DKU CS-306 Final Project',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: softInk,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Created with AI assistance',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: softInk,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ],
          )),
      if (run != null) ...[
        const SizedBox(height: 14),
        CampusHomeProfile(
          run: run,
          catalog: controller.catalog,
          name: save.studentName,
          appearance: save.appearance,
          onEdit: controller.busy ? null : widget.onEditProfile,
          onEditCourses: controller.busy || !run.canEditCurrentCourses
              ? null
              : widget.onEditCourses,
        ),
      ],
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
            : (value) => setState(() => _pickedMode = value.single),
      ),
      if (_mode == _CampusMode.career) ...[
        const SizedBox(height: 6),
        Text(
          context.choose(
            '10 sessions (2×4 + 8×2) | Freshman to Junior Fall',
            '10 sessions（2×4 + 8×2）| 大一 -- 大三上',
          ),
          key: const ValueKey('campus-career-calendar-note'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: softInk, fontSize: 11.5),
        ),
      ],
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
                        slotId:
                            !save.campusSlots.containsKey(save.activeCampusSlot)
                                ? save.activeCampusSlot
                                : save.nextAvailableCampusSlotId(),
                      ),
          icon: Icon(viewingFinale
              ? Icons.auto_stories_outlined
              : continuing
                  ? Icons.play_arrow_rounded
                  : Icons.arrow_forward_rounded),
          label: Text(viewingFinale
              ? context.choose('View ending report', '查看结算界面')
              : continuing
                  ? context.choose('Continue game', '继续游戏')
                  : context.choose('Start game', '开始游戏'))),
      if (viewingFinale) ...[
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const ValueKey('campus-home-new-run'),
          style: OutlinedButton.styleFrom(
            elevation: 0,
            backgroundColor: surfaceCard,
            foregroundColor: gameInk,
            side: const BorderSide(color: borderDefault, width: 1.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: campusHeading.copyWith(fontSize: 15),
          ),
          onPressed: controller.busy
              ? null
              : () => _startRoguelike(
                    context,
                    campaignWeeks: selectedCampaignWeeks,
                    slotId: save.nextAvailableCampusSlotId(),
                  ),
          icon: const Icon(Icons.replay_rounded, size: 18),
          label: Text(context.choose('Start new game', '开启新局')),
        ),
      ],
      if (run != null) ...[
        const SizedBox(height: 12),
        _loungeSection(run, save),
      ],
      const SizedBox(height: 12),
      CampusSaveSlotsCard(
        backupControls:
            kIsWeb || defaultTargetPlatform == TargetPlatform.android
                ? CampusSaveBackupControls(controller: controller)
                : null,
        onViewEnding: (slotId) async {
          if (controller.save?.activeCampusSlot != slotId) {
            final ok = await controller.dispatch(
              GameAction.campus,
              {'action': 'selectSlot', 'slotId': slotId},
            );
            if (!ok || !mounted) return;
          }
          await _continueRoguelike();
        },
        save: save,
        busy: controller.busy,
        onSelectSlot: (slotId) async {
          final ok = await controller.dispatch(
            GameAction.campus,
            {'action': 'selectSlot', 'slotId': slotId},
          );
          if (!ok || !mounted) return;
          final nextRun = controller.save?.campus;
          if (nextRun == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || !_homeScroll.hasClients) return;
              _homeScroll.animateTo(
                0,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
              );
            });
          } else {
            setState(() {
              _pickedMode = nextRun.campaignWeeks <= 7
                  ? _CampusMode.quick
                  : _CampusMode.career;
            });
          }
        },
        onRestartSlot: _restartSlot,
        onSaveAsNewSlot: (sourceSlotId) async {
          await controller.dispatch(
            GameAction.campus,
            {'action': 'saveAsNewSlot', 'sourceSlotId': sourceSlotId},
          );
        },
        onRenameSlot: (slotId, name) async {
          await controller.dispatch(
            GameAction.campus,
            {'action': 'renameSlot', 'slotId': slotId, 'name': name},
          );
        },
        onReorderSlots: (order) async {
          await controller.dispatch(
            GameAction.campus,
            {'action': 'reorderSlots', 'order': order},
          );
        },
        onDeleteSlot: (slotId) async {
          final idx = GameSave.campusSlotNumber(slotId);
          final ok = await showCampusConfirmDialog(
            context,
            title: context.choose('Delete slot $idx?', '删除存档 $idx？'),
            message: context.choose(
              'This clears the run in this slot. Achievements and collection data are kept.',
              '本局进度将被删除。成就和收藏会保留。',
            ),
            cancelLabel: context.choose('Cancel', '取消'),
            confirmLabel: context.choose('Delete', '删除'),
            destructive: true,
          );
          if (ok && mounted) {
            await controller.dispatch(
              GameAction.campus,
              {'action': 'deleteSlot', 'slotId': slotId},
            );
          }
        },
      ),
    ];
    return ListView(
      controller: _homeScroll,
      padding: semesterPadding,
      children: children,
    );
  }
}
