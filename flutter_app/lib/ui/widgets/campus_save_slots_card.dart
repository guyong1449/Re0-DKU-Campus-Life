import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';

class CampusSaveSlotsCard extends StatefulWidget {
  const CampusSaveSlotsCard({
    super.key,
    required this.save,
    required this.busy,
    required this.onSelectSlot,
    required this.onRestartSlot,
    required this.onDeleteSlot,
    this.onSaveAsNewSlot,
  });

  final GameSave save;
  final bool busy;
  final ValueChanged<String> onSelectSlot;
  final ValueChanged<String> onRestartSlot;
  final ValueChanged<String> onDeleteSlot;
  final ValueChanged<String>? onSaveAsNewSlot;

  @override
  State<CampusSaveSlotsCard> createState() => _CampusSaveSlotsCardState();
}

class _CampusSaveSlotsCardState extends State<CampusSaveSlotsCard> {
  String? _expandedSlotId;
  final List<String> _extraEmptySlotIds = [];

  List<String> _visibleSlotIds() {
    final ids = <String>{
      ...widget.save.orderedCampusSlotIds,
      ..._extraEmptySlotIds,
    }.toList()
      ..sort(
        (a, b) =>
            GameSave.campusSlotNumber(a).compareTo(GameSave.campusSlotNumber(b)),
      );
    return ids;
  }

  void _addEmptySlot() {
    final visible = _visibleSlotIds();
    final maxNum = visible
        .map(GameSave.campusSlotNumber)
        .fold(0, (a, b) => a > b ? a : b);
    final nextId = 'slot_${maxNum + 1}';
    setState(() {
      _extraEmptySlotIds.add(nextId);
    });
    widget.onSelectSlot(nextId);
  }

  @override
  Widget build(BuildContext context) {
    final slotIds = _visibleSlotIds();
    return Container(
      key: const ValueKey('campus-save-slots-card'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
      decoration: BoxDecoration(
        color: panelInk,
        border: Border.all(color: const Color(0xffc7caba), width: 1.2),
        borderRadius: BorderRadius.circular(17),
        boxShadow: const [
          BoxShadow(color: Color(0x28667255), offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, end: 2),
            child: Row(
              children: [
                Text(
                  context.choose(
                    'Save slots (${slotIds.length})',
                    '存档（${slotIds.length} 档）',
                  ),
                  style: const TextStyle(
                    color: gameInk,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  key: const ValueKey('campus-add-save-slot'),
                  onPressed: widget.busy ? null : _addEmptySlot,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    foregroundColor: seafoam,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    context.choose('New slot', '新建档位'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, slotId) in slotIds.indexed) ...[
            if (i > 0) const SizedBox(height: 3),
            _slotRow(context, slotId),
          ],
        ],
      ),
    );
  }

  Widget _slotRow(BuildContext context, String slotId) {
    final slotRun = widget.save.campusSlots[slotId];
    final selected = widget.save.activeCampusSlot == slotId;
    final expanded = _expandedSlotId == slotId && slotRun != null;
    final slotNumber = GameSave.campusSlotNumber(slotId);
    final statusText = slotRun == null
        ? context.choose('Empty', '空档')
        : slotRun.phase == CampusPhase.finale
            ? context.choose(
                'S${slotRun.sessionIndex} · ${slotRun.campaignWeeks}w · Finished',
                '第 ${slotRun.sessionIndex} 季 · ${slotRun.campaignWeeks} 周 · 已结算',
              )
            : context.choose(
                'S${slotRun.sessionIndex} · Week ${slotRun.totalWeekPlayed}/${slotRun.campaignWeeks}',
                '第 ${slotRun.sessionIndex} 季 · ${slotRun.totalWeekPlayed}/${slotRun.campaignWeeks} 周',
              );
    final name = slotRun?.studentName.trim() ?? '';
    final nameSuffix = name.isEmpty ? '' : ' · $name';
    final activeIfCount = slotRun == null
        ? 0
        : slotRun.ifProgress.values.where((p) => p.stage > 0).length;

    return Material(
      color: slotRun == null
          ? const Color(0xfff8f5ec)
          : selected
              ? const Color(0xffe2edda)
              : panelLift,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? seafoam : const Color(0xffc7caba),
          width: selected ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('campus-save-slot-$slotId'),
            borderRadius: BorderRadius.circular(12),
            onTap: widget.busy
                ? null
                : () {
                    widget.onSelectSlot(slotId);
                    if (slotRun != null) {
                      setState(() {
                        _expandedSlotId =
                            _expandedSlotId == slotId ? null : slotId;
                      });
                    }
                  },
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 9, end: 3),
              child: Row(
                children: [
                  Icon(
                    slotRun == null
                        ? Icons.save_outlined
                        : selected
                            ? Icons.save_rounded
                            : Icons.folder_open_rounded,
                    size: 18,
                    color: selected ? seafoam : softInk,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Semantics(
                        label: context.choose(
                          'Slot $slotNumber$nameSuffix, $statusText',
                          '档 $slotNumber$nameSuffix，$statusText',
                        ),
                        excludeSemantics: true,
                        child: Wrap(
                          spacing: 9,
                          runSpacing: 3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '$slotNumber',
                              key: ValueKey('campus-slot-number-$slotId'),
                              style: const TextStyle(
                                color: gameInk,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            if (name.isNotEmpty)
                              Text(name,
                                  style: const TextStyle(
                                    color: gameInk,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  )),
                            Text(statusText,
                                style: const TextStyle(
                                    color: softInk, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (slotRun == null)
                    const SizedBox(height: 44)
                  else ...[
                    Icon(
                      expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 18,
                      color: softInk,
                    ),
                    IconButton(
                      key: ValueKey('campus-restart-slot-$slotId'),
                      tooltip: context.choose('Restart this save', '重开此档'),
                      onPressed: widget.busy
                          ? null
                          : () => widget.onRestartSlot(slotId),
                      icon: const Icon(Icons.replay_rounded,
                          size: 19, color: seafoam),
                    ),
                    Container(
                      key: ValueKey('campus-slot-actions-divider-$slotId'),
                      width: 1,
                      height: 18,
                      color: softInk.withValues(alpha: .28),
                    ),
                    IconButton(
                      key: ValueKey('campus-delete-slot-$slotId'),
                      tooltip: context.choose('Delete save', '删除此档'),
                      onPressed: widget.busy
                          ? null
                          : () => widget.onDeleteSlot(slotId),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: softInk,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (expanded)
            Container(
              key: ValueKey('campus-slot-summary-$slotId'),
              padding: const EdgeInsets.fromLTRB(12, 6, 10, 9),
              decoration: BoxDecoration(
                color: const Color(0xfff5f8f1),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(11),
                ),
                border: Border(
                  top: BorderSide(
                    color: seafoam.withValues(alpha: .25),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      Text(
                        context.choose(
                          'Acad ${slotRun.academic} · Tech ${slotRun.tech} · Social ${slotRun.social}',
                          '学业 ${slotRun.academic} · 科研 ${slotRun.tech} · 社交 ${slotRun.social}',
                        ),
                        style: const TextStyle(
                          color: gameInk,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        context.choose(
                          'Energy ${slotRun.energy} · ¥${slotRun.money}',
                          '精力 ${slotRun.energy} · ¥${slotRun.money}',
                        ),
                        style: const TextStyle(color: softInk, fontSize: 12),
                      ),
                      if (activeIfCount > 0)
                        Text(
                          context.choose(
                            'IF routes: $activeIfCount',
                            'IF 线进度：$activeIfCount 条',
                          ),
                          style: const TextStyle(
                            color: seafoam,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  if (widget.onSaveAsNewSlot != null) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        key: ValueKey('campus-duplicate-slot-$slotId'),
                        onPressed: widget.busy
                            ? null
                            : () => widget.onSaveAsNewSlot!(slotId),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        icon: const Icon(Icons.copy_all_rounded, size: 15),
                        label: Text(
                          context.choose('Save branch copy', '另存分支新档'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
