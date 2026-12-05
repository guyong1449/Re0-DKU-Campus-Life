import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';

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
          height: MediaQuery.sizeOf(context).height * .72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(children: [
              Align(
                  alignment: Alignment.centerLeft,
                  child: Text(context.choose('Bag and loadout', '背包与佩戴'),
                      style: campusHeading)),
              const SizedBox(height: 10),
              Row(children: [
                for (var slot = 0; slot < CampusRun.maxEquippedItems; slot++)
                  Expanded(
                    child: Container(
                      key: ValueKey('inventory-slot-$slot'),
                      height: 62,
                      margin: EdgeInsets.only(right: slot == 2 ? 0 : 8),
                      decoration: BoxDecoration(
                        color: panelInk,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: cardLine,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Center(
                        child: slot < widget.run.equippedItemIds.length
                            ? Text(
                                context.isChinese
                                    ? campusItemsById[widget
                                                .run.equippedItemIds[slot]]
                                            ?.nameZh ??
                                        widget.run.equippedItemIds[slot]
                                    : campusItemsById[widget
                                                .run.equippedItemIds[slot]]
                                            ?.nameEn ??
                                        widget.run.equippedItemIds[slot],
                                textAlign: TextAlign.center,
                              )
                            : const Icon(Icons.add_rounded, color: cardLine),
                      ),
                    ),
                  ),
              ]),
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
                  ListView(children: [
                    for (final id in widget.run.ownedItemIds)
                      if (campusItemsById[id] case final item?)
                        SwitchListTile(
                          key: ValueKey('inventory-item-$id'),
                          value: widget.run.equippedItemIds.contains(id),
                          onChanged: widget.run.itemLoadoutLocked
                              ? null
                              : (equipped) {
                                  final changed = equipped
                                      ? CampusShopEngine.equip(widget.run, id)
                                      : CampusShopEngine.unequip(
                                          widget.run, id);
                                  if (changed) {
                                    setState(() {});
                                    widget.onChanged?.call();
                                  }
                                },
                          title: Text(
                              context.isChinese ? item.nameZh : item.nameEn),
                          subtitle: Text(context.choose(
                              'Equip it in an open slot.', item.flavorTextZh)),
                        ),
                  ]),
                  ListView(children: [
                    for (final entry in widget.run.consumables.entries)
                      if (campusItemsById[entry.key] case final item?)
                        ListTile(
                          key: ValueKey('consumable-${entry.key}'),
                          title: Text(
                              '${context.isChinese ? item.nameZh : item.nameEn} × ${entry.value}'),
                          subtitle: Text(
                              context.choose('Use it now.', item.flavorTextZh)),
                          trailing: TextButton(
                            onPressed: () {
                              if (CampusShopEngine.useConsumable(
                                  widget.run, entry.key)) {
                                setState(() {});
                                widget.onChanged?.call();
                              }
                            },
                            child: Text(context.choose('Use', '使用')),
                          ),
                        ),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      );
}
