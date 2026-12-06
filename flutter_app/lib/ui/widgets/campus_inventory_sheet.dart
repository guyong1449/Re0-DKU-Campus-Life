import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';

class CampusInventorySheet extends StatefulWidget {
  const CampusInventorySheet({super.key, required this.run, this.onChanged});

  final CampusRun run;
  final VoidCallback? onChanged;

  @override
  State<CampusInventorySheet> createState() => _CampusInventorySheetState();
}

class _CampusInventorySheetState extends State<CampusInventorySheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .76,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(children: [
              Align(
                  alignment: Alignment.centerLeft,
                  child: Text(context.choose('Bag and loadout', '背包与佩戴'),
                      style: campusHeading)),
              const SizedBox(height: 10),
              CampusEquippedSlots(
                run: widget.run,
                onChanged: _changed,
              ),
              if (widget.run.itemLoadoutLocked)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                      context.choose(
                          'Loadout locked for this week', '本周行动已经开始，佩戴槽暂时锁定'),
                      key: const ValueKey('inventory-locked'),
                      style: const TextStyle(color: alert)),
                ),
              TabBar(
                controller: _tabs,
                tabs: [
                  Tab(text: context.choose('Items', '随身物品')),
                  Tab(text: context.choose('Consumables', '消耗品')),
                ],
              ),
              Expanded(
                child: TabBarView(controller: _tabs, children: [
                  CampusOwnedItemGrid(
                    run: widget.run,
                    onChanged: _changed,
                  ),
                  CampusConsumableGrid(
                    run: widget.run,
                    onChanged: _changed,
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }
}

class CampusEquippedSlots extends StatelessWidget {
  const CampusEquippedSlots({
    super.key,
    required this.run,
    this.onChanged,
    this.onUnequip,
    this.keyPrefix = 'inventory-slot',
  });

  final CampusRun run;
  final VoidCallback? onChanged;
  final Future<bool> Function(String)? onUnequip;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var slot = 0; slot < CampusRun.maxEquippedItems; slot++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  right: slot == CampusRun.maxEquippedItems - 1 ? 0 : 8),
              child: _EquippedSlotCard(
                key: ValueKey('$keyPrefix-$slot'),
                itemId: slot < run.equippedItemIds.length
                    ? run.equippedItemIds[slot]
                    : null,
                onTap: slot < run.equippedItemIds.length
                    ? () async {
                        final id = run.equippedItemIds[slot];
                        final changed = onUnequip == null
                            ? CampusShopEngine.unequip(run, id)
                            : await onUnequip!(id);
                        if (!context.mounted) return;
                        if (changed) {
                          onChanged?.call();
                        } else {
                          _showLoadoutMessage(context, run, slotFull: false);
                        }
                      }
                    : null,
              ),
            ),
          ),
      ]);
}

class CampusOwnedItemGrid extends StatelessWidget {
  const CampusOwnedItemGrid({
    super.key,
    required this.run,
    this.onChanged,
    this.onEquip,
    this.shrinkWrap = false,
    this.keyPrefix = 'inventory-item',
  });

  final CampusRun run;
  final VoidCallback? onChanged;
  final Future<bool> Function(String)? onEquip;
  final bool shrinkWrap;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final ids = [
      for (final id in run.ownedItemIds)
        if (campusItemsById.containsKey(id)) id,
    ];
    if (ids.isEmpty) {
      return Center(
        child: Text(context.choose('No wearable items yet', '还没有永久道具'),
            style: const TextStyle(color: softInk)),
      );
    }
    return GridView.count(
      key: ValueKey('$keyPrefix-grid'),
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: .83,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      children: [
        for (final id in ids)
          _InventoryItemCard(
            key: ValueKey('$keyPrefix-$id'),
            itemId: id,
            equipped: run.equippedItemIds.contains(id),
            onTap: run.equippedItemIds.contains(id)
                ? null
                : () async {
                    final changed = onEquip == null
                        ? CampusShopEngine.equip(run, id)
                        : await onEquip!(id);
                    if (!context.mounted) return;
                    if (changed) {
                      onChanged?.call();
                    } else {
                      _showLoadoutMessage(context, run, slotFull: true);
                    }
                  },
          ),
      ],
    );
  }
}

class CampusConsumableGrid extends StatelessWidget {
  const CampusConsumableGrid({
    super.key,
    required this.run,
    this.onChanged,
    this.onUse,
    this.shrinkWrap = false,
    this.keyPrefix = 'consumable',
  });

  final CampusRun run;
  final VoidCallback? onChanged;
  final Future<bool> Function(String)? onUse;
  final bool shrinkWrap;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById.containsKey(entry.key)) entry,
    ];
    if (entries.isEmpty) {
      return Center(
        child: Text(context.choose('No consumables yet', '还没有消耗品'),
            style: const TextStyle(color: softInk)),
      );
    }
    return GridView.count(
      key: ValueKey('$keyPrefix-grid'),
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: .83,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      children: [
        for (final entry in entries)
          _InventoryItemCard(
            key: ValueKey('$keyPrefix-${entry.key}'),
            itemId: entry.key,
            count: entry.value,
            actionLabel: context.choose('Use', '使用'),
            onTap: () async {
              final changed = onUse == null
                  ? CampusShopEngine.useConsumable(run, entry.key)
                  : await onUse!(entry.key);
              if (!context.mounted) return;
              if (changed) {
                onChanged?.call();
              }
            },
          ),
      ],
    );
  }
}

class _EquippedSlotCard extends StatelessWidget {
  const _EquippedSlotCard({super.key, required this.itemId, this.onTap});

  final String? itemId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final item = itemId == null ? null : campusItemsById[itemId];
    final accent = item == null ? cardLine : campusItemAccentColor(item);
    return Material(
      color: item == null ? panelInk : campusItemCardColor(item),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: accent, width: item == null ? 1 : 1.3),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 112,
          child: item == null
              ? const Center(child: Icon(Icons.add_rounded, color: cardLine))
              : Padding(
                  padding: const EdgeInsets.all(7),
                  child: Column(children: [
                    CampusItemIcon.product(item.id, size: 27),
                    const SizedBox(height: 4),
                    Text(
                      context.isChinese ? item.nameZh : item.nameEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          height: 1.1),
                    ),
                    const Spacer(),
                    Text(
                      campusItemEffectLines(item, context.isChinese)
                          .first
                          .replaceAll('weekly AP', 'extra weekly actions')
                          .replaceAll('每周行动点', '次每周额外行动'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          height: 1.1),
                    ),
                  ]),
                ),
        ),
      ),
    );
  }
}

class _InventoryItemCard extends StatelessWidget {
  const _InventoryItemCard({
    super.key,
    required this.itemId,
    this.equipped = false,
    this.count,
    this.actionLabel,
    this.onTap,
  });

  final String itemId;
  final bool equipped;
  final int? count;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final item = campusItemsById[itemId]!;
    final accent = campusItemAccentColor(item);
    return Material(
      color: equipped
          ? Color.alphaBlend(
              accent.withValues(alpha: .09), campusItemCardColor(item))
          : campusItemCardColor(item),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: accent, width: equipped ? 1.7 : 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(children: [
              CampusItemIcon.product(itemId, size: 28),
              const SizedBox(height: 5),
              Text(
                '${context.isChinese ? item.nameZh : item.nameEn}'
                '${count == null ? '' : ' × $count'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w800, height: 1.1),
              ),
              const Spacer(),
              Text(
                actionLabel ??
                    (equipped
                        ? context.choose('Equipped', '已佩戴')
                        : campusItemEffectLines(item, context.isChinese)
                            .first
                            .replaceAll('weekly AP', 'extra weekly actions')
                            .replaceAll('每周行动点', '次每周额外行动')),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: accent,
                  fontSize: 10.5,
                  fontWeight: equipped ? FontWeight.w800 : FontWeight.w500,
                  height: 1.1,
                ),
              ),
            ]),
          ),
          if (equipped)
            Positioned(
              right: 5,
              top: 5,
              child: Icon(Icons.check_circle_rounded, size: 15, color: accent),
            ),
        ]),
      ),
    );
  }
}

void _showLoadoutMessage(
  BuildContext context,
  CampusRun run, {
  required bool slotFull,
}) {
  final message = run.itemLoadoutLocked
      ? context.choose('Loadout is locked this week', '本周行动已开始，暂时不能调整')
      : slotFull
          ? context.choose('Tap a slot above to remove one first', '先点上方槽位卸下一件')
          : context.choose('Unable to remove this item', '暂时无法卸下这件道具');
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
