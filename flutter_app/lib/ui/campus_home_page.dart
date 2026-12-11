import 'dart:async';
import 'package:flutter/foundation.dart';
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
import 'widgets/campus_save_backup_controls.dart';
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

  Future<void> _renameCharacter() async {
    final save = controller.save;
    if (save == null || controller.busy) return;
    final form = GlobalKey<FormState>();
    var name = save.studentName;
    final changed = await showDialog<String>(
      context: context,
      builder: (dialog) {
        void submit() {
          if (form.currentState!.validate()) {
            Navigator.pop(dialog, CampusRun.validStudentName(name));
          }
        }

        return AlertDialog(
          title: Text(dialog.choose('Rename character', '修改角色名')),
          content: Form(
            key: form,
            child: TextFormField(
              key: const ValueKey('campus-rename-character-field'),
              autofocus: true,
              initialValue: name,
              maxLength: 24,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: dialog.choose('Character name', '角色名'),
              ),
              validator: (value) => CampusRun.validStudentName(value) == null
                  ? dialog.choose('Enter a name', '请输入角色名')
                  : null,
              onChanged: (value) => name = value,
              onFieldSubmitted: (_) => submit(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(dialog.choose('Cancel', '取消')),
            ),
            FilledButton(
              key: const ValueKey('campus-rename-character-save'),
              onPressed: submit,
              child: Text(dialog.choose('Save', '保存')),
            ),
          ],
        );
      },
    );
    if (!mounted || changed == null || changed == save.studentName ||
        !identical(controller.save, save)) {
      return;
    }
    await controller.dispatch(GameAction.studentName, {'studentName': changed});
  }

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
          if (!saved) return;
          if (mounted) widget.onPlay(null);
          if (routeContext.mounted) Navigator.pop(routeContext);
        },
      ),
    ));
  }

  Future<void> _restartSlot(String slotId) async {
    final run = controller.save?.campusSlots[slotId];
    if (run == null || controller.busy) return;
    final index = GameSave.campusSlotNumber(slotId);
    final ok = await showCampusConfirmDialog(
      context,
      dialogKey: const ValueKey('campus-restart-slot-confirmation'),
      title: 'Restart slot $index?',
      message: 'Starting a new run will overwrite this save.',
      confirmLabel: 'Restart',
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

  @override
  Widget build(BuildContext context) {
    final save = controller.save!;
    final run = save.campus;
    final selectedCampaignWeeks = _mode == _CampusMode.quick ? 7 : 24;
    final viewingFinale = run?.campaignWeeks == selectedCampaignWeeks &&
        run?.phase == CampusPhase.finale;
    final continuing = run?.campaignWeeks == selectedCampaignWeeks &&
        (run?.phase != CampusPhase.finale || viewingFinale);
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
          onRename: controller.busy ? null : _renameCharacter,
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
                        slotId: save.nextAvailableCampusSlotId(),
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
      const SizedBox(height: 12),
      CampusSaveSlotsCard(
        backupControls: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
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
            title: 'Delete slot $idx?',
            message:
                'This clears the run in this slot. Achievements and collection data are kept.',
            confirmLabel: 'Delete',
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
