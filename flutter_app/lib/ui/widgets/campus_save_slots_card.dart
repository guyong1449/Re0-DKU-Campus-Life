import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';

class CampusSaveSlotsCard extends StatelessWidget {
  const CampusSaveSlotsCard({
    super.key,
    required this.save,
    required this.busy,
    required this.onSelectSlot,
    required this.onRestartSlot,
    required this.onDeleteSlot,
  });

  final GameSave save;
  final bool busy;
  final ValueChanged<String> onSelectSlot;
  final ValueChanged<String> onRestartSlot;
  final ValueChanged<String> onDeleteSlot;

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Text(
              context.choose('Save slots', '存档'),
              style: const TextStyle(
                color: gameInk,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, slotId) in GameSave.campusSlotIds.indexed) ...[
            if (i > 0) const SizedBox(height: 3),
            _slotRow(context, i, slotId),
          ],
        ],
      ),
    );
  }

  Widget _slotRow(BuildContext context, int index, String slotId) {
    final slotRun = save.campusSlots[slotId];
    final selected = save.activeCampusSlot == slotId;
    final statusText = slotRun == null
        ? context.choose('Empty', '空档')
        : slotRun.phase == CampusPhase.finale
            ? context.choose(
                '${slotRun.campaignWeeks}w · Finished',
                '${slotRun.campaignWeeks} 周 · 已结算',
              )
            : context.choose(
                'Week ${slotRun.totalWeekPlayed}/${slotRun.campaignWeeks}',
                '${slotRun.totalWeekPlayed}/${slotRun.campaignWeeks} 周',
              );
    final name = slotRun?.studentName.trim() ?? '';
    final nameSuffix = name.isEmpty ? '' : ' · $name';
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
      child: InkWell(
        key: ValueKey('campus-save-slot-$slotId'),
        borderRadius: BorderRadius.circular(12),
        onTap: busy ? null : () => onSelectSlot(slotId),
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
                      'Slot ${index + 1}$nameSuffix, $statusText',
                      '档 ${index + 1}$nameSuffix，$statusText',
                    ),
                    excludeSemantics: true,
                    child: Wrap(
                      spacing: 9,
                      runSpacing: 3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${index + 1}',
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
                            style:
                                const TextStyle(color: softInk, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
              if (slotRun == null)
                const SizedBox(height: 44)
              else ...[
                IconButton(
                  key: ValueKey('campus-restart-slot-$slotId'),
                  tooltip: context.choose('Restart this save', '重开此档'),
                  onPressed: busy ? null : () => onRestartSlot(slotId),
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
                  onPressed: busy ? null : () => onDeleteSlot(slotId),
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
    );
  }
}
