part of 'campus_pages.dart';

enum _CampusMode { quick, career }

class CampusHome extends StatefulWidget {
  const CampusHome(
      {super.key,
      required this.controller,
      required this.onPlay,
      this.onEditProfile,
      this.onEditCourses,
      VoidCallback? onSession});
  final GameController controller;
  final ValueChanged<CampusStart?> onPlay;
  final VoidCallback? onEditProfile;
  final VoidCallback? onEditCourses;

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
      if (slotId != null) 'slotId': slotId,
      'goal': 'open',
      'campaignWeeks': campaignWeeks,
      'majorId': selection.majorId,
      'traitId': selection.traitId,
      'courseIds': selection.courseIds,
      'studentName': selection.studentName,
      'gender': selection.appearance.look.isWoman ? 'woman' : 'man',
      'pronouns': 'name',
      'appearance': selection.appearance.toJson(),
      'endingHintsEnabled': selection.endingHintsEnabled,
    });
    if (saved && context.mounted) widget.onPlay(null);
  }

  Future<void> _restartSlot(String slotId) async {
    final run = controller.save?.campusSlots[slotId];
    if (run == null || controller.busy) return;
    final index = GameSave.campusSlotNumber(slotId);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('campus-restart-slot-confirmation'),
        title: Text(context.choose('Restart Slot $index?', '重开档位 $index？')),
        content: Text(context.choose(
          'Starting a new run will overwrite this save.',
          '开新局将覆盖当前存档。',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(context.choose('Restart', '重开')),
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
      const _Paper(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CampusTitleMark(),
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
            '10 Sessions (4 wks × 2, then 2 wks × 8) · Freshman to Junior Fall',
            '共 10 个 Session（前 2 期各 4 周，后 8 期各 2 周），模拟大一至大三上',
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
              title: Text(context.choose('Delete Slot $idx?', '删除档位 $idx？')),
              content: Text(context.choose(
                'Clear this save slot (achievements & collection stay saved).',
                '清空本档进度（保留成就 / 图鉴）。',
              )),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(d, false),
                  child: Text(context.choose('Cancel', '取消')),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(d, true),
                  child: Text(context.choose('Delete', '确认删档')),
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
    ]);
  }
}

