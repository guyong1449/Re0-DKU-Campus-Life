import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_item_catalog.dart';
import '../domain/engine/campus_shop_engine.dart';
import '../domain/models/campus_run.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_network_sheet.dart';

class CampusAchievementItemsPage extends StatefulWidget {
  const CampusAchievementItemsPage({
    super.key,
    required this.run,
    required this.achievementState,
    this.onChanged,
    this.showItems = true,
    this.showNetwork = false,
    this.showAchievements = true,
    this.showEndings = false,
    this.embedded = false,
  });

  final CampusRun run;
  final AchievementState achievementState;
  final VoidCallback? onChanged;
  final bool showItems;
  final bool showNetwork;
  final bool showAchievements;
  final bool showEndings;
  final bool embedded;

  @override
  State<CampusAchievementItemsPage> createState() =>
      _CampusAchievementItemsPageState();
}

class _CampusAchievementItemsPageState
    extends State<CampusAchievementItemsPage> {
  @override
  Widget build(BuildContext context) {
    final achievements = buildVisibleAchievements(widget.achievementState);
    final children = <Widget>[
      if (widget.showItems) ...[
        Text(
          context.choose('Wearing now (up to 3)', '正在佩戴（最多 3 件）'),
          style: campusHeading,
        ),
        const SizedBox(height: 9),
        Row(children: [
          for (var slot = 0; slot < CampusRun.maxEquippedItems; slot++)
            Expanded(
              child: Container(
                key: ValueKey('achievement-item-slot-$slot'),
                height: 66,
                margin: EdgeInsets.only(
                    right: slot == CampusRun.maxEquippedItems - 1 ? 0 : 8),
                decoration: BoxDecoration(
                  color: panelInk,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardLine),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: slot < widget.run.equippedItemIds.length
                    ? Text(
                        _itemName(widget.run.equippedItemIds[slot]),
                        textAlign: TextAlign.center,
                      )
                    : const Icon(Icons.add_rounded, color: cardLine),
              ),
            ),
        ]),
        const SizedBox(height: 6),
        for (final id in widget.run.ownedItemIds)
          if (campusItemsById[id] case final item?)
            SwitchListTile(
              key: ValueKey('achievement-item-$id'),
              contentPadding: EdgeInsets.zero,
              value: widget.run.equippedItemIds.contains(id),
              onChanged: widget.run.itemLoadoutLocked
                  ? null
                  : (equipped) {
                      final changed = equipped
                          ? CampusShopEngine.equip(widget.run, id)
                          : CampusShopEngine.unequip(widget.run, id);
                      if (changed) {
                        setState(() {});
                        widget.onChanged?.call();
                      }
                    },
              title: Text(_itemName(id)),
              subtitle: Text(context.isChinese
                  ? item.flavorTextZh
                  : 'Equip it in an open slot.'),
            ),
        const SizedBox(height: 16),
        Text(context.choose('Bag items', '背包小物'), style: campusHeading),
        const SizedBox(height: 6),
        for (final entry in widget.run.consumables.entries)
          if (campusItemsById[entry.key] case final item?)
            ListTile(
              key: ValueKey('achievement-consumable-${entry.key}'),
              contentPadding: EdgeInsets.zero,
              title: Text('${_itemName(entry.key)} × ${entry.value}'),
              subtitle: Text(context.isChinese
                  ? item.flavorTextZh
                  : 'Use it when you need it.'),
              trailing: TextButton(
                onPressed: () {
                  if (CampusShopEngine.useConsumable(widget.run, entry.key)) {
                    setState(() {});
                    widget.onChanged?.call();
                  }
                },
                child: Text(context.choose('Use', '使用')),
              ),
            ),
      ],
      if (widget.showNetwork) ...[
        if (widget.showItems) const SizedBox(height: 16),
        Text(context.choose('Relationships', '人际关系'), style: campusHeading),
        const SizedBox(height: 8),
        CampusNetworkSheet(run: widget.run, embedded: true),
      ],
      if (widget.showAchievements) ...[
        if (widget.showItems || widget.showNetwork) const SizedBox(height: 16),
        Text(context.choose('Campus achievements', '校园成就'),
            style: campusHeading),
        const SizedBox(height: 8),
        for (final achievement in achievements)
          Card(
            key: ValueKey('achievement-item-${achievement.id}'),
            color: panelInk,
            child: ListTile(
              leading: Icon(
                achievement.isHidden
                    ? Icons.help_outline_rounded
                    : Icons.emoji_events_outlined,
                color: achievement.isHidden ? softInk : seafoam,
              ),
              title: Text(
                context.isChinese
                    ? achievement.titleZh
                    : _englishId(achievement.id),
                style: campusHeading,
              ),
              subtitle: achievement.nextTier == null
                  ? null
                  : Text(
                      '${context.choose('Next', '下一档')} Lv${achievement.nextTier!.level} · '
                      '${context.choose('Target', '目标')} ${achievement.nextTier!.targetValue}',
                    ),
              trailing: Text('Lv${achievement.unlockedLevel}'),
            ),
          ),
      ],
      if (widget.showEndings) ...[
        if (widget.showItems || widget.showNetwork || widget.showAchievements)
          const SizedBox(height: 16),
        Text(context.choose('Ending collection', '结局收集图鉴'),
            style: campusHeading),
        const SizedBox(height: 8),
        CampusEndingGallery(run: widget.run),
      ],
    ];
    if (widget.embedded) {
      return Padding(
        key: const ValueKey('shop-items-page'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }
    return ListView(
      key: ValueKey(widget.showNetwork
          ? 'achievement-network-page'
          : 'achievement-items-page'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: children,
    );
  }

  String _itemName(String id) {
    final item = campusItemsById[id];
    if (item == null) return id;
    return context.isChinese ? item.nameZh : item.nameEn;
  }

  String _englishId(String id) => id
      .split('_')
      .map((word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
