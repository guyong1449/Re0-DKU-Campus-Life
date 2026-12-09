import 'dart:async';
import 'package:flutter/material.dart';

import '../domain/engine/game_engine.dart';

import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_onboarding_flow.dart';
import 'game_controller.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_home_profile.dart';
import 'widgets/campus_title_mark.dart';
import 'widgets/campus_save_slots_card.dart';
import 'widgets/campus_isolate_monitor_card.dart';

import 'widgets/campus_paper.dart';
import 'campus_page_contract.dart';

enum _CampusMode { quick, career }

class CampusHome extends StatefulWidget {
  const CampusHome(
      {super.key,
      required this.controller,
      required this.onPlay,
      this.onEditProfile,
      this.onEditCourses,
      this.onToggleLanguage,
      VoidCallback? onSession});
  final GameController controller;
  final ValueChanged<CampusStart?> onPlay;
  final VoidCallback? onEditProfile;
  final VoidCallback? onEditCourses;
  final VoidCallback? onToggleLanguage;

  @override
  State<CampusHome> createState() => _CampusHomeState();
}

class _CampusHomeState extends State<CampusHome> {
  _CampusMode? _pickedMode;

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
  }) async {
    if (!await _showAiNotice()) return;
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (routeContext) => CampusOnboardingFlow(
        initialStudentName: controller.save!.studentName,
        initialAppearance: controller.save!.appearance,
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
            'studentName': selection.studentName,
            'gender': selection.gender,
            'pronouns': selection.pronouns,
            'appearance': selection.appearance.toJson(),
            'endingHintsEnabled': selection.endingHintsEnabled,
          });
          if (saved && mounted) widget.onPlay(null);
          if (routeContext.mounted) Navigator.pop(routeContext);
        },
      ),
    ));
  }

  Future<void> _restartSlot(String slotId) async {
    final run = controller.save?.campusSlots[slotId];
    if (run == null || controller.busy) return;
    final index = GameSave.campusSlotNumber(slotId);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('campus-restart-slot-confirmation'),
        title: Text('Restart slot $index?'),
        content: const Text(
          'Starting a new run will overwrite this save.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Restart'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final save = controller.save!;
    final run = save.campus;
    final selectedCampaignWeeks = _mode == _CampusMode.quick ? 7 : 24;
    final continuing = run?.campaignWeeks == selectedCampaignWeeks &&
        run?.phase != CampusPhase.finale;
    return ListView(padding: semesterPadding, children: [
      CampusPaper(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CampusTitleMark(),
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
                      ),
          icon: Icon(continuing
              ? Icons.play_arrow_rounded
              : Icons.arrow_forward_rounded),
          label: Text(continuing
              ? context.choose('Continue game', '继续游戏')
              : context.choose('Start game', '开始游戏'))),
      const SizedBox(height: 12),
      CampusSaveSlotsCard(
        save: save,
        busy: controller.busy,
        onSelectSlot: (slotId) async {
          final ok = await controller.dispatch(
            GameAction.campus,
            {'action': 'selectSlot', 'slotId': slotId},
          );
          if (!ok || !mounted) return;
          final nextRun = controller.save?.campus;
          if (nextRun != null) {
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
        onDeleteSlot: (slotId) async {
          final idx = GameSave.campusSlotNumber(slotId);
          final ok = await showDialog<bool>(
            context: context,
            builder: (d) => AlertDialog(
              title: Text('Delete slot $idx?'),
              content: const Text(
                'This clears the run in this slot. Achievements and collection data are kept.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(d, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(d, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          if (ok == true && mounted) {
            await controller.dispatch(
              GameAction.campus,
              {'action': 'deleteSlot', 'slotId': slotId},
            );
          }
        },
      ),
      const SizedBox(height: 12),
      CampusIsolateMonitorCard(controller: controller),
      if (widget.onToggleLanguage != null) ...[
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            key: const ValueKey('campus-language-toggle'),
            onPressed: controller.busy ? null : widget.onToggleLanguage,
            style: TextButton.styleFrom(
              foregroundColor: softInk,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            icon: const Icon(Icons.language_rounded, size: 17),
            label: const Text(
              'EN / ZH',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ]);
  }
}
