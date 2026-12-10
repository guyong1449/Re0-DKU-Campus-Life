import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/models/campus_item.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_bonuses.dart';
import 'campus_item_icon.dart';

mixin _InventoryCommit<T extends StatefulWidget> on State<T> {
  bool _submitting = false;

  VoidCallback? guardInventoryAction(Future<void> Function()? action) {
    if (action == null || _submitting) return null;
    return () async {
      if (_submitting) return;
      setState(() => _submitting = true);
      try {
        await action();
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
    };
  }
}

class CampusInventoryEquippedSlotCard extends StatefulWidget {
  const CampusInventoryEquippedSlotCard(
      {super.key,
      required this.itemId,
      required this.slot,
      this.compact = false,
      this.onTap});

  final int slot;
  final bool compact;

  final String? itemId;
  final Future<void> Function()? onTap;

  @override
  State<CampusInventoryEquippedSlotCard> createState() =>
      _EquippedSlotCardState();
}

class _EquippedSlotCardState extends State<CampusInventoryEquippedSlotCard>
    with _InventoryCommit<CampusInventoryEquippedSlotCard> {
  @override
  Widget build(BuildContext context) {
    final itemId = widget.itemId;
    final onTap = guardInventoryAction(widget.onTap);
    final item = itemId == null ? null : campusItemsById[itemId];
    final name = context.isChinese ? item?.nameZh : item?.nameEn;
    final rarityAccent =
        item == null ? null : campusItemRarityAccent(item.rarity);
    final isEpic = item?.rarity == CampusItemRarity.epic;
    final slot = widget.slot;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      onTap: onTap,
      label: name == null
          ? context.choose('Equipment slot $slot, empty', '装备槽 $slot，空')
          : context.choose(
              'Equipment slot $slot: $name. Unequip', '装备槽 $slot：$name。卸下'),
      button: item != null,
      enabled: item == null ? null : onTap != null,
      child: Material(
        color: rarityAccent == null
            ? panelInk
            : Color.lerp(panelInk, rarityAccent, isEpic ? .09 : .05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: rarityAccent == null
                ? cardLine
                : rarityAccent.withValues(alpha: isEpic ? .65 : .48),
            width: isEpic ? 1.4 : 1.1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          excludeFromSemantics: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.compact ? 70 : 100),
            child: item == null
                ? const Center(child: Icon(Icons.add_rounded, color: seafoam))
                : Padding(
                    padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(clipBehavior: Clip.none, children: [
                          CampusProductIcon(item: item, size: 34),
                          PositionedDirectional(
                            top: -3,
                            end: -8,
                            child: Icon(Icons.check_circle_rounded,
                                size: 15, color: rarityAccent ?? seafoam),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            name!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: eventInk,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        CampusItemBonuses(item: item, compact: true),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class CampusInventoryItemCard extends StatefulWidget {
  const CampusInventoryItemCard({
    super.key,
    required this.itemId,
    this.equipped = false,
    this.expandable = false,
    this.expanded,
    this.onExpandedChanged,
    this.count,
    this.actionLabel,
    this.onTap,
  });

  final String itemId;
  final bool equipped;
  final bool expandable;
  final bool? expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final int? count;
  final String? actionLabel;
  final Future<void> Function()? onTap;

  @override
  State<CampusInventoryItemCard> createState() => _InventoryItemCardState();
}

class _InventoryItemCardState extends State<CampusInventoryItemCard>
    with _InventoryCommit<CampusInventoryItemCard> {
  bool _expanded = false;

  void _setExpanded(bool value) {
    if (widget.onExpandedChanged != null) {
      widget.onExpandedChanged!(value);
      return;
    }
    setState(() => _expanded = value);
  }

  @override
  Widget build(BuildContext context) {
    final itemId = widget.itemId;
    final equipped = widget.equipped;
    final count = widget.count;
    final onTap = guardInventoryAction(widget.onTap);
    final item = campusItemsById[itemId]!;
    final name = context.isChinese ? item.nameZh : item.nameEn;
    final isEpic = item.rarity == CampusItemRarity.epic;
    final rarityAccent = campusItemRarityAccent(item.rarity);
    final stripeColor = Color.lerp(panelInk, rarityAccent, .22)!;
    final flavor = context.choose(item.flavorTextEn, item.flavorTextZh);
    final selected = widget.expanded ?? _expanded;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Card(
        key: ValueKey('owned-expand-$itemId'),
        color: selected
            ? surfaceCard
            : isEpic
                ? campusEpicCardFill()
                : panelInk,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected
                ? eventSage
                : equipped
                    ? eventSage
                    : isEpic
                        ? moneyAccent.withValues(alpha: .55)
                        : cardLine,
            width: (selected || isEpic) ? 1.3 : 1.0,
          ),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            CampusAudio.playSoftTap();
            _setExpanded(!selected);
          },
          child: Stack(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CampusProductIcon(item: item, size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (isEpic) ...[
                                  const Icon(Icons.auto_awesome_rounded,
                                      size: 13, color: moneyAccent),
                                  const SizedBox(width: 4),
                                ],
                                Expanded(
                                  child: Text(
                                    '$name${count == null ? '' : ' × $count'}',
                                    style: TextStyle(
                                      color: isEpic ? moneyAccent : eventInk,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CampusItemBonuses(item: item, compact: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (equipped)
                        Tooltip(
                          message: context.choose('Equipped', '已佩戴'),
                          child: Container(
                            width: 56,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: surfaceCardMuted,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 17, color: softInk),
                          ),
                        )
                      else
                        FilledButton.tonal(
                          key: ValueKey(widget.expandable
                              ? 'equip-$itemId'
                              : 'use-$itemId'),
                          onPressed: onTap == null
                              ? null
                              : () {
                                  if (!selected) {
                                    CampusAudio.playSoftTap();
                                    _setExpanded(true);
                                    return;
                                  }
                                  onTap();
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                selected ? academicMist : surfaceCard,
                            foregroundColor: selected ? seafoam : eventInk,
                            disabledBackgroundColor: surfaceCardMuted,
                            disabledForegroundColor: softInk,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: selected ? eventSage : borderDefault,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: const Size(56, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            widget.actionLabel ??
                                (widget.expandable
                                    ? context.choose('Equip', '装备')
                                    : context.choose('Use', '使用')),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (selected && flavor.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Divider(color: borderSubtle, height: 1),
                    Padding(
                      key: ValueKey('owned-flavor-$itemId'),
                      padding: const EdgeInsets.only(top: 7),
                      child: Text(
                        flavor,
                        style: const TextStyle(
                          color: eventInk,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: -1,
              height: 6,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        stripeColor.withValues(alpha: .24),
                        stripeColor.withValues(alpha: .06),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
