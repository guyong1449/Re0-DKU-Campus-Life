import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';
import 'campus_item_bonuses.dart';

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
              CampusActiveSynergyBar(run: widget.run),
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

class CampusActiveSynergyBar extends StatelessWidget {
  const CampusActiveSynergyBar({super.key, required this.run});

  final CampusRun run;

  @override
  Widget build(BuildContext context) {
    final synergies = ItemModifierPipeline.forRun(run).activeSynergies;
    if (synergies.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final synergy in synergies)
            Container(
              key: ValueKey('synergy-badge-${synergy.id}'),
              margin: const EdgeInsets.only(bottom: 5),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Color.lerp(panelInk, moneyAccent, .10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: moneyAccent.withValues(alpha: .42)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.auto_awesome_rounded,
                        size: 14, color: moneyAccent),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.choose(synergy.nameEn, '词条联动 · ${synergy.nameZh}'),
                          style: const TextStyle(
                            color: gameInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          context.choose(synergy.effectEn, synergy.effectZh),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CampusEquippedSlots extends StatelessWidget {
  const CampusEquippedSlots({
    super.key,
    required this.run,
    this.onChanged,
    this.onUnequip,
    this.keyPrefix = 'inventory-slot',
    this.compact = false,
  });

  final CampusRun run;
  final VoidCallback? onChanged;
  final Future<bool> Function(String)? onUnequip;
  final String keyPrefix;
  final bool compact;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var slot = 0; slot < CampusRun.maxEquippedItems; slot++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                  right: slot == CampusRun.maxEquippedItems - 1 ? 0 : 8),
              child: _EquippedSlotCard(
                key: ValueKey('$keyPrefix-$slot'),
                slot: slot + 1,
                compact: compact,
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
                          CampusAudio.feedbackForEquip();
                          onChanged?.call();
                        } else {
                          _showLoadoutMessage(context, slotFull: false);
                        }
                      }
                    : null,
              ),
            ),
          ),
      ]));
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
    return ListView(
      key: ValueKey('$keyPrefix-grid'),
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      children: [
        for (final id in ids)
          _InventoryItemCard(
            key: ValueKey('$keyPrefix-$id'),
            itemId: id,
            equipped: run.equippedItemIds.contains(id),
            expandable: true,
            onTap: run.equippedItemIds.contains(id)
                ? null
                : () async {
                    final changed = onEquip == null
                        ? CampusShopEngine.equip(run, id)
                        : await onEquip!(id);
                    if (!context.mounted) return;
                    if (changed) {
                      CampusAudio.feedbackForEquip();
                      onChanged?.call();
                    } else {
                      _showLoadoutMessage(context,
                          slotFull: run.equippedItemIds.length >=
                              CampusRun.maxEquippedItems);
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
    return ListView(
      key: ValueKey('$keyPrefix-grid'),
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      children: [
        for (final entry in entries)
          _InventoryItemCard(
            key: ValueKey('$keyPrefix-${entry.key}'),
            itemId: entry.key,
            count: entry.value,
            actionLabel: CampusTerms.use,
            onTap: !CampusShopEngine.canUseConsumable(run, entry.key) ? null : () async {
              final changed = onUse == null
                  ? CampusShopEngine.useConsumable(run, entry.key)
                  : await onUse!(entry.key);
              if (!context.mounted) return;
              if (changed) {
                CampusAudio.feedbackForEquip();
                onChanged?.call();
              }
            },
          ),
      ],
    );
  }
}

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

class _EquippedSlotCard extends StatefulWidget {
  const _EquippedSlotCard(
      {super.key, required this.itemId, required this.slot,
      this.compact = false, this.onTap});

  final int slot;
  final bool compact;

  final String? itemId;
  final Future<void> Function()? onTap;

  @override
  State<_EquippedSlotCard> createState() => _EquippedSlotCardState();
}

class _EquippedSlotCardState extends State<_EquippedSlotCard>
    with _InventoryCommit<_EquippedSlotCard> {
  @override
  Widget build(BuildContext context) {
    final itemId = widget.itemId;
    final onTap = guardInventoryAction(widget.onTap);
    final item = itemId == null ? null : campusItemsById[itemId];
    final name = context.isChinese ? item?.nameZh : item?.nameEn;
    final rarityAccent = item == null ? null : campusItemRarityAccent(item.rarity);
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

class _InventoryItemCard extends StatefulWidget {
  const _InventoryItemCard({
    super.key,
    required this.itemId,
    this.equipped = false,
    this.expandable = false,
    this.count,
    this.actionLabel,
    this.onTap,
  });

  final String itemId;
  final bool equipped;
  final bool expandable;
  final int? count;
  final String? actionLabel;
  final Future<void> Function()? onTap;

  @override
  State<_InventoryItemCard> createState() => _InventoryItemCardState();
}

class _InventoryItemCardState extends State<_InventoryItemCard>
    with _InventoryCommit<_InventoryItemCard> {
  bool _expanded = false;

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
    final selected = _expanded;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Card(
        key: ValueKey('owned-expand-$itemId'),
        color: selected
            ? campusSelectedCardFill()
            : isEpic
                ? campusEpicCardFill()
                : panelInk,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected
                ? rarityAccent
                : equipped
                    ? eventSage
                    : isEpic
                        ? moneyAccent.withValues(alpha: .55)
                        : cardLine,
            width: selected ? 1.6 : (isEpic ? 1.3 : 1.0),
          ),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            CampusAudio.playSoftTap();
            setState(() => _expanded = !_expanded);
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
                          key: ValueKey(
                              widget.expandable ? 'equip-$itemId' : 'use-$itemId'),
                          onPressed: onTap == null
                              ? null
                              : () {
                                  if (!selected) {
                                    CampusAudio.playSoftTap();
                                    setState(() => _expanded = true);
                                    return;
                                  }
                                  onTap();
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                selected ? rarityAccent : surfaceCard,
                            foregroundColor:
                                selected ? surfaceCard : eventInk,
                            disabledBackgroundColor: surfaceCardMuted,
                            disabledForegroundColor: softInk,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                              side: BorderSide(
                                color: selected
                                    ? rarityAccent
                                    : borderDefault,
                              ),
                            ),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: const Size(56, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            CampusTerms.use,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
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

void _showLoadoutMessage(
  BuildContext context, {
  required bool slotFull,
}) {
  final message = slotFull
      ? context.choose('Tap a slot above to remove one first', '先点上方槽位卸下一件')
      : context.choose('Unable to change this item', '这件道具暂时无法调整');
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
