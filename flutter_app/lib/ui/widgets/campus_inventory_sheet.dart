import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_inventory_cards.dart';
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
            CampusTag(
              key: ValueKey('synergy-badge-${synergy.id}'),
              style: CampusTagStyle.fromColors(
                ink: moneyAccent,
                mist: Color.lerp(panelInk, moneyAccent, .10)!,
                fillAlpha: 1,
                outlineAlpha: .42,
              ),
              margin: const EdgeInsets.only(bottom: 5),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
                          context.choose(
                              synergy.nameEn, '词条联动 · ${synergy.nameZh}'),
                          style: const TextStyle(
                            color: gameInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        CampusSynergyEffects(
                          synergy: synergy,
                          iconSize: 12.5,
                          fontSize: 11,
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
              child: CampusInventoryEquippedSlotCard(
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

class CampusOwnedItemGrid extends StatefulWidget {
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
  State<CampusOwnedItemGrid> createState() => _CampusOwnedItemGridState();
}

class _CampusOwnedItemGridState extends State<CampusOwnedItemGrid> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final ids = [
      for (final id in run.ownedItemIds)
        if (campusItemsById.containsKey(id)) id,
    ];
    if (ids.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView(
      key: ValueKey('${widget.keyPrefix}-grid'),
      shrinkWrap: widget.shrinkWrap,
      physics: widget.shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      children: [
        for (final id in ids)
          CampusInventoryItemCard(
            key: ValueKey('${widget.keyPrefix}-$id'),
            itemId: id,
            equipped: run.equippedItemIds.contains(id),
            expandable: true,
            expanded: _selectedId == id,
            onExpandedChanged: (expanded) =>
                setState(() => _selectedId = expanded ? id : null),
            onTap: run.equippedItemIds.contains(id)
                ? null
                : () async {
                    final changed = widget.onEquip == null
                        ? CampusShopEngine.equip(run, id)
                        : await widget.onEquip!(id);
                    if (!context.mounted) return;
                    if (changed) {
                      if (_selectedId == id) {
                        setState(() => _selectedId = null);
                      }
                      CampusAudio.feedbackForEquip();
                      widget.onChanged?.call();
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

class CampusConsumableGrid extends StatefulWidget {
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
  State<CampusConsumableGrid> createState() => _CampusConsumableGridState();
}

class _CampusConsumableGridState extends State<CampusConsumableGrid> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final entries = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById.containsKey(entry.key)) entry,
    ];
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView(
      key: ValueKey('${widget.keyPrefix}-grid'),
      shrinkWrap: widget.shrinkWrap,
      physics: widget.shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      children: [
        for (final entry in entries)
          CampusInventoryItemCard(
            key: ValueKey('${widget.keyPrefix}-${entry.key}'),
            itemId: entry.key,
            count: entry.value,
            expanded: _selectedId == entry.key,
            onExpandedChanged: (expanded) =>
                setState(() => _selectedId = expanded ? entry.key : null),
            actionLabel: context.choose('Use', '使用'),
            onTap: !CampusShopEngine.canUseConsumable(run, entry.key)
                ? null
                : () async {
                    final changed = widget.onUse == null
                        ? CampusShopEngine.useConsumable(run, entry.key)
                        : await widget.onUse!(entry.key);
                    if (!context.mounted) return;
                    if (changed) {
                      if (_selectedId == entry.key &&
                          (run.consumables[entry.key] ?? 0) <= 0) {
                        setState(() => _selectedId = null);
                      }
                      CampusAudio.feedbackForEquip();
                      widget.onChanged?.call();
                    }
                  },
          ),
      ],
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
