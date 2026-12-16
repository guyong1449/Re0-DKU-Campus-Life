import 'package:flutter/material.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

class CampusSaveSlotsCard extends StatefulWidget {
  const CampusSaveSlotsCard({
    super.key,
    required this.save,
    required this.busy,
    required this.onSelectSlot,
    required this.onRestartSlot,
    required this.onDeleteSlot,
    this.onSaveAsNewSlot,
    this.onRenameSlot,
    this.onReorderSlots,
    this.onViewEnding,
    this.backupControls,
  });

  final GameSave save;
  final bool busy;
  final ValueChanged<String> onSelectSlot;
  final ValueChanged<String> onRestartSlot;
  final ValueChanged<String> onDeleteSlot;
  final ValueChanged<String>? onSaveAsNewSlot;
  final void Function(String slotId, String name)? onRenameSlot;
  final ValueChanged<List<String>>? onReorderSlots;
  final ValueChanged<String>? onViewEnding;
  final Widget? backupControls;

  @override
  State<CampusSaveSlotsCard> createState() => _CampusSaveSlotsCardState();
}

class _CampusSaveSlotsCardState extends State<CampusSaveSlotsCard> {
  String? _expandedSlotId;
  final List<String> _extraEmptySlotIds = [];

  List<String> _visibleSlotIds() {
    final ids = <String>[...widget.save.orderedCampusSlotIds];
    for (final extra in _extraEmptySlotIds) {
      if (!ids.contains(extra)) ids.add(extra);
    }
    return ids;
  }

  Future<void> _promptRenameSlot(BuildContext context, String slotId) async {
    final rename = widget.onRenameSlot;
    if (rename == null || widget.busy) return;
    final slotNumber = GameSave.campusSlotNumber(slotId);
    final current = widget.save.campusSlotNames[slotId] ?? '';
    final controller = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          context.choose('Rename slot $slotNumber', '重命名存档 $slotNumber'),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 24,
          decoration: InputDecoration(
            hintText: context.choose(
              'Leave blank for character name + ending',
              '留空则默认显示角色名与结局',
            ),
          ),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(context.choose('Save', '保存')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && mounted) {
      rename(slotId, result.trim());
    }
  }

  void _addEmptySlot() {
    final nextId = widget.save.nextNewCampusSlotId(
      additionalSlotIds: _extraEmptySlotIds,
    );
    setState(() {
      _extraEmptySlotIds.add(nextId);
    });
    widget.onSelectSlot(nextId);
  }

  ({String label, bool isHiddenIf})? _endingInfoForRun(
    BuildContext context,
    CampusRun slotRun,
  ) {
    if (slotRun.phase != CampusPhase.finale) return null;
    final composite = evaluateCompositeRoguelikeEnding(slotRun);
    final primaryTitle = context
        .choose(
          composite.primaryEnding.titleEn,
          composite.primaryEnding.titleZh,
        )
        .trim();
    if (primaryTitle.isEmpty) return null;
    final extraCount = composite.allAchievedEndings.length - 1;
    final label =
        extraCount > 0 ? '$primaryTitle +$extraCount' : primaryTitle;
    return (
      label: label,
      isHiddenIf: composite.primaryEnding.isHiddenIf,
    );
  }

  @override
  Widget build(BuildContext context) {
    final slotIds = _visibleSlotIds();
    return Container(
      key: const ValueKey('campus-save-slots-card'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: surfacePanel,
        border: Border.all(color: borderDefault),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6, end: 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.choose(
                      'Save slots (${slotIds.length})',
                      '存档槽位 (${slotIds.length})',
                    ),
                    style: campusHeading.copyWith(
                      color: gameInk,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('campus-add-save-slot'),
                  tooltip: context.choose('New slot', '新建存档'),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  color: seafoam,
                  onPressed: widget.busy ? null : _addEmptySlot,
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: seafoam,
                  ),
                ),
              ],
            ),
          ),
          if (widget.backupControls case final controls?)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 2, 6),
              child: controls,
            ),
          const SizedBox(height: 6),
          if (widget.onReorderSlots != null && slotIds.length > 1)
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: slotIds.length,
              onReorder: (oldIndex, newIndex) {
                if (widget.busy) return;
                var target = newIndex;
                if (oldIndex < target) target -= 1;
                if (oldIndex == target) return;
                final updated = List<String>.from(slotIds);
                final moved = updated.removeAt(oldIndex);
                updated.insert(target, moved);
                widget.onReorderSlots!(updated);
              },
              itemBuilder: (context, i) => Padding(
                key: ValueKey('campus-save-slot-item-${slotIds[i]}'),
                padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                child: _slotRow(slotIds[i], dragIndex: i),
              ),
            )
          else
            for (final (i, slotId) in slotIds.indexed) ...[
              if (i > 0) const SizedBox(height: 6),
              _slotRow(slotId),
            ],
        ],
      ),
    );
  }

  Widget _slotRow(String slotId, {int? dragIndex}) {
    final slotRun = widget.save.campusSlots[slotId];
    final selected = widget.save.activeCampusSlot == slotId;
    final expanded = _expandedSlotId == slotId && slotRun != null;
    final slotNumber = GameSave.campusSlotNumber(slotId);
    final statusText = slotRun == null
        ? selected
            ? context.choose('Selected · Use Start game', '已选中，点上方“开始游戏”')
            : context.choose('Tap to select', '点击选择')
        : slotRun.phase == CampusPhase.finale
            ? context.choose(
                'S${slotRun.sessionIndex} · ${slotRun.campaignWeeks}w · Finished',
                'S${slotRun.sessionIndex} · ${slotRun.campaignWeeks}周 · 已结业',
              )
            : context.choose(
                'S${slotRun.sessionIndex} · Week ${slotRun.totalWeekPlayed}/${slotRun.campaignWeeks}',
                'S${slotRun.sessionIndex} · 第 ${slotRun.totalWeekPlayed}/${slotRun.campaignWeeks} 周',
              );
    final customLabel = widget.save.campusSlotNames[slotId]?.trim() ?? '';
    final studentName = slotRun?.studentName.trim() ?? '';
    final name = customLabel.isNotEmpty
        ? customLabel
        : studentName.isNotEmpty
            ? studentName
            : context.choose('Empty slot', '空槽位');
    final endingInfo = slotRun == null
        ? null
        : _endingInfoForRun(context, slotRun);
    final endingLine = endingInfo == null
        ? null
        : context.choose(
            'Ending · ${endingInfo.label}',
            '结局 · ${endingInfo.label}',
          );
    final endingAccent =
        endingInfo != null && endingInfo.isHiddenIf ? ifRouteInk : seafoam;
    final endingFill = endingInfo != null && endingInfo.isHiddenIf
        ? ifRouteInk.withValues(alpha: 0.10)
        : academicMist;
    final nameSuffix = name.isEmpty ? '' : ' · $name';
    final activeIfCount = slotRun == null
        ? 0
        : slotRun.ifProgress.values.where((p) => p.stage > 0).length;
    final expandedActions = slotRun == null
        ? const <Widget>[]
        : <Widget>[
            if (widget.onRenameSlot != null)
              _slotActionIconButton(
                key: ValueKey('campus-rename-slot-$slotId'),
                tooltip: context.choose('Rename', '重命名'),
                icon: Icons.edit_outlined,
                onPressed: widget.busy
                    ? null
                    : () => _promptRenameSlot(context, slotId),
              ),
            _slotActionIconButton(
              key: ValueKey('campus-restart-slot-$slotId'),
              tooltip: context.choose('Restart', '重开'),
              icon: Icons.replay_rounded,
              onPressed:
                  widget.busy ? null : () => widget.onRestartSlot(slotId),
            ),
            if (slotRun.phase == CampusPhase.finale &&
                widget.onViewEnding != null)
              _slotActionIconButton(
                key: ValueKey('campus-view-ending-slot-$slotId'),
                tooltip: context.choose('View ending', '查看结算'),
                icon: Icons.auto_stories_outlined,
                onPressed:
                    widget.busy ? null : () => widget.onViewEnding!(slotId),
              ),
          ];

    return Material(
      color: slotRun == null
          ? slotEmptyFill
          : selected
              ? slotSelectedFill
              : surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(
          color: selected ? seafoam.withValues(alpha: 0.52) : borderSubtle,
          width: selected ? 1.3 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('campus-save-slot-$slotId'),
            borderRadius: BorderRadius.circular(13),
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
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 4, 8),
              child: Row(
                children: [
                  if (dragIndex != null)
                    ReorderableDragStartListener(
                      index: dragIndex,
                      enabled: !widget.busy,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          size: 15,
                          color: softInk.withValues(alpha: .42),
                        ),
                      ),
                    ),
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? academicMist : surfaceCardMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$slotNumber',
                      key: ValueKey('campus-slot-number-$slotId'),
                      style: campusHeading.copyWith(
                        color: selected ? seafoam : softInk,
                        fontSize: 12,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Semantics(
                      label: [
                        context.choose('Slot $slotNumber', '存档 $slotNumber') +
                            nameSuffix,
                        statusText,
                        if (endingLine != null) endingLine,
                      ].join(', '),
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: campusHeading.copyWith(
                              color: slotRun == null ? softInk : gameInk,
                              fontSize: 13.5,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            statusText,
                            maxLines: slotRun == null ? null : 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 11.5,
                              height: 1.2,
                            ),
                          ),
                          if (endingLine != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              key: ValueKey('campus-slot-ending-label-$slotId'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: endingFill,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: endingAccent.withValues(alpha: 0.28),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _FourPointStar(
                                    size: 9.5,
                                    color: endingAccent,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      endingLine,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: endingAccent,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w400,
                                        height: 1.15,
                                        leadingDistribution:
                                            TextLeadingDistribution.even,
                                      ),
                                      strutStyle: const StrutStyle(
                                        fontSize: 10.5,
                                        height: 1.15,
                                        leadingDistribution:
                                            TextLeadingDistribution.even,
                                        forceStrutHeight: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (slotRun != null) ...[
                    if (widget.onSaveAsNewSlot != null) ...[
                      _slotActionIconButton(
                        key: ValueKey('campus-duplicate-slot-$slotId'),
                        tooltip: context.choose('Copy save', '复制存档'),
                        icon: Icons.copy_all_rounded,
                        onPressed: widget.busy
                            ? null
                            : () => widget.onSaveAsNewSlot!(slotId),
                      ),
                      _slotActionDivider(
                        key: ValueKey('campus-slot-actions-divider-$slotId'),
                      ),
                    ],
                    _slotActionIconButton(
                      key: ValueKey('campus-delete-slot-$slotId'),
                      tooltip: context.choose('Delete save', '删除存档'),
                      icon: Icons.delete_outline_rounded,
                      onPressed: widget.busy
                          ? null
                          : () => widget.onDeleteSlot(slotId),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Icon(
                        expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 18,
                        color: softInk.withValues(alpha: .7),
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
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              decoration: const BoxDecoration(
                color: surfaceCard,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                border: Border(
                  top: BorderSide(
                    color: borderSubtle,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final stat in [
                        ('academic', '${slotRun.academic}'),
                        ('tech', '${slotRun.tech}'),
                        ('social', '${slotRun.social}'),
                        ('energy', '${slotRun.energy}'),
                        ('money', '¥${slotRun.money}'),
                      ])
                        if (CampusStatMark.forKey(stat.$1) case final mark?)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(mark.icon, size: 14, color: mark.color),
                              const SizedBox(width: 3),
                              Text(
                                stat.$2,
                                style: TextStyle(
                                  color: mark.color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                      if (activeIfCount > 0)
                        Text(
                          context.choose(
                            'IF routes: $activeIfCount',
                            'IF 路线: $activeIfCount',
                          ),
                          style: const TextStyle(
                            color: seafoam,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, action) in expandedActions.indexed) ...[
                        if (i > 0) _slotActionDivider(),
                        action,
                      ],
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _slotActionIconButton({
    required Key key,
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      key: key,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(
        minWidth: 32,
        minHeight: 36,
      ),
      padding: EdgeInsets.zero,
      color: seafoam,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 18,
        color: seafoam,
      ),
    );
  }

  Widget _slotActionDivider({Key? key}) {
    return Container(
      key: key,
      width: 1,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: borderDefault,
    );
  }
}

class _FourPointStar extends StatelessWidget {
  const _FourPointStar({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _FourPointStarPainter(color),
    );
  }
}

class _FourPointStarPainter extends CustomPainter {
  const _FourPointStarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final path = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx, cy, w, cy)
      ..quadraticBezierTo(cx, cy, cx, h)
      ..quadraticBezierTo(cx, cy, 0, cy)
      ..quadraticBezierTo(cx, cy, cx, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _FourPointStarPainter oldDelegate) =>
      oldDelegate.color != color;
}
